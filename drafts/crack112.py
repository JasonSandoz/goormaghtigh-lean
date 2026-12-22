#!/usr/bin/env python3
"""crack112 (lane9): delta t16 BDDF shards status auditor/scorer.

Scope: this file only. No git, no Lean, no GP/heavy CAS, no dispatch;
caps frozen (B0=6,000,000, cap900/shard). Reads on-disk state only:
  - producer scripts drafts/bddf_t16_shard<k>.gp, k=0..31
    (shard k covers primes (187500k, 187500(k+1)], cutoff 6,000,000)
  - producer logs  drafts/bddf_t16_shard<k>.log where present
Parses PAIRED records, dedupes on (p, r mod p), exact-verifies every
deduped record with the existing verifier (bddf_t16_shards.verify_record
-> bddf_prime_witness.verify, t=16, index=32768: p prime, p not in
S_fin, g(r)=0 mod p, alpha integral, alpha in (p,z-r), |N(alpha)|=p),
and recomputes plateau weight W at A=65, B_taper=60 from VERIFIED
records only. margin_incl_S = W + W_S - ceiling, W_S=9.1879288114,
ceiling=55.9937, need_nonS=46.8058. Priced full-range (swarm130):
412,437 deg1 candidates, W_deg1=49.0226, margin +2.2168 if every
candidate pairs and verifies; acceptance margin >= +1.0.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. A verified partial W pays no delta_class by itself; even a
full-32 verified margin >= +1 pays nothing until Poitou
formalisation/Lean consumption.

COMPLETENESS GATE: a shard counts complete only if its log exists,
carries a non-ABORT RESULT bddf_t16_pairing_gp line with matching
shard/lo/hi/cutoff/index, and RESULT paired/skipped/candidates counts
match the PAIRED/SKIP records actually parsed (producer counts never
trusted alone). Present log without RESULT = PARTIAL (tail missing,
however many records it holds); absent log = MISSING.
full32_accepted=1 requires all 32 shards complete AND every deduped
record VERIFIED AND margin_incl_S >= +1.0; otherwise acceptance is
explicitly refused with reasons, however good the partial W is.
EXIT presence/value is reported but not gated on (a timeout EXIT:124
log can still hold exact-verifiable records; a RESULT-less log is
partial even if EXIT:0). Default exit 0 = integrity of what is
present (all deduped records verified); --require-full32 exits 2
unless full32_accepted=1; --no-verify is a fast inventory only and
then W/margin are reported as unverified-weight, never acceptance.

SNAPSHOT (2026-12-22, swarm133): gp=32/32 emitted, complete=[],
partial=[0] (EXIT:124 at cap900 under 3-wide local GP contention,
15552 PAIRED, last_p=170707 < hi=187500, tail (170707,187500]
missing), missing=[1..31]. In that state the harness asserts those
counts; in any later state snapshot_check=na_state_changed and
scoring proceeds on records present.

Usage: python3 drafts/crack112.py [--jobs N] [--log-dir DIR]
       [--no-verify] [--require-full32]
Friction: (1) shard0's log is 10.5 MB / 15552 records and looks like
coverage; it is 1 partial shard of 32 with no RESULT -- file
existence and record count must never be quoted as shard completion.
(2) Verifier index defaults only for t=12 in bddf_prime_witness;
this harness pins t=16/index=32768 via bddf_t16_shards constants and
asserts the tuple, so omission cannot masquerade as mass UNVERIFIED.
(3) Host memory is balloon-tight (~0.5 GiB available at write time,
other lanes running): default --jobs=2, not cpu_count; exact verify
is the only cost here and it is embarrassingly parallel but each
worker re-imports the witness module. (4) No git in this lane, so
tracked-on-ref / dispatchability of the 32 .gp targets is NOT
checked here -- swarm132/133 say untracked, parent must push before
any GHA dispatch (wrong-ref/untracked runs are vacuous/REFUSED);
this script reports gp_present only, never dispatch_ready.
"""
import argparse
import hashlib
import os
import re
import sys
import time
from multiprocessing import Pool
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
import bddf_t16_shards as shards  # noqa: E402  (verifier + weight, reused)
import bddf_prime_witness as wit  # noqa: E402

T, INDEX = 16, 32768
A_PLAT, BT_PLAT, CEILING, W_S = 65.0, 60.0, 55.9937, 9.1879288114
NEED_NON_S = CEILING - W_S  # 46.8058
NSHARD, WIDTH, CUTOFF = 32, 187500, 6000000
MARGIN_ACCEPT = 1.0
PRICED_CANDS, PRICED_W, PRICED_MARGIN = 412437, 49.0226, 2.2168
SNAP_PARTIAL, SNAP_RECORDS, SNAP_LAST_P = [0], 15552, 170707

PAIRED_RE = re.compile(r"^PAIRED\s+p=(\d+)\s+r=(\d+)\s+e=(\d+)\s+alpha=(.+)$")
SKIP_RE = re.compile(r"^SKIP\s+p=(\d+)\s+r=(\d+)")
KV_RE = re.compile(r"(\w+)=([^\s]+)")
GP_HDR_RE = re.compile(
    r"BDDF t16 PAIRING shard (\d+): primes \((\d+),(\d+)\], cutoff=(\d+)")


def audit_gp(k, log_dir):
    lo, hi = WIDTH * k, WIDTH * (k + 1)
    path = log_dir / f"bddf_t16_shard{k}.gp"
    if not path.exists():
        return {"k": k, "gp": 0, "gp_ok": 0, "gp_bytes": 0, "gp_sha": "-"}
    data = path.read_bytes()
    m = GP_HDR_RE.search(data.decode(errors="replace"))
    ok = bool(m) and (int(m.group(1)), int(m.group(2)),
                       int(m.group(3)), int(m.group(4))) == \
        (k, lo, hi, CUTOFF)
    return {"k": k, "gp": 1, "gp_ok": int(ok), "gp_bytes": len(data),
            "gp_sha": hashlib.sha256(data).hexdigest()[:12]}


def parse_shard(k, log_dir):
    lo, hi = WIDTH * k, WIDTH * (k + 1)
    path = log_dir / f"bddf_t16_shard{k}.log"
    info = {"k": k, "lo": lo, "hi": hi, "records": [], "skips": 0,
            "result": None, "exit_line": None, "start_ok": 0,
            "bnfinit_ok": 0, "heartbeats": 0, "last_p": None,
            "log_bytes": 0, "problems": []}
    info.update(audit_gp(k, log_dir))
    if not path.exists():
        info["status"] = "missing"
        return info
    info["log_bytes"] = path.stat().st_size
    for line in path.read_text(errors="replace").splitlines():
        m = PAIRED_RE.match(line)
        if m:
            p, r, e = int(m.group(1)), int(m.group(2)), int(m.group(3))
            info["records"].append(
                (p, r, e, wit.parse_gp_poly(m.group(4)), k))
            info["last_p"] = p if info["last_p"] is None \
                else max(info["last_p"], p)
            continue
        if SKIP_RE.match(line):
            info["skips"] += 1
        elif line.startswith("START bddf_t16_pairing_gp"):
            kv = dict(KV_RE.findall(line))
            info["start_ok"] = int(
                kv.get("shard") == str(k) and kv.get("lo") == str(lo)
                and kv.get("hi") == str(hi))
        elif line.startswith("stage bnfinit_done"):
            info["bnfinit_ok"] = int(
                "clgp=1" in line and "cyc=[]" in line and "fu=15" in line)
        elif line.startswith("heartbeat"):
            info["heartbeats"] += 1
        elif line.startswith("RESULT bddf_t16_pairing_gp"):
            info["result"] = dict(KV_RE.findall(line))
            if "ABORT" in line:
                info["result"]["ABORT"] = "1"
        elif line.startswith("EXIT:"):
            info["exit_line"] = line.strip()[5:]
    res = info["result"]
    if res is None:
        info["status"] = "partial"
        info["problems"].append("no_RESULT_tail_missing")
        return info
    if res.get("ABORT"):
        info["problems"].append("RESULT_ABORT_not_coverage")
    for key, want in [("shard", str(k)), ("lo", str(lo)),
                      ("hi", str(hi)), ("paired", str(len(info["records"]))),
                      ("skipped", str(info["skips"])),
                      ("cutoff", str(CUTOFF)), ("index", str(INDEX))]:
        if res.get(key) != want:
            info["problems"].append(f"RESULT_{key}={res.get(key)}!={want}")
    cand = res.get("candidates")
    if cand is None or int(cand) != len(info["records"]) + info["skips"]:
        info["problems"].append(f"RESULT_candidates={cand}_mismatch")
    info["status"] = "complete" if not info["problems"] else "partial"
    return info


def _verify_one(rec):
    p, r, e, coeffs, k = rec
    lo, hi = WIDTH * k, WIDTH * (k + 1)
    if not (lo < p <= hi):
        return "REJECTED", f"p_outside_shard{k}_range_({lo},{hi}]"
    return shards.verify_record(p, r, e, coeffs, CUTOFF)


def main():
    try:
        sys.stdout.reconfigure(line_buffering=True)
    except (AttributeError, ValueError):
        pass
    ap = argparse.ArgumentParser()
    ap.add_argument("--log-dir", type=Path, default=ROOT / "drafts")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--no-verify", action="store_true",
                    help="inventory only; W is unverified weight")
    ap.add_argument("--require-full32", action="store_true",
                    help="exit 2 unless full32_accepted=1")
    a = ap.parse_args()
    assert (shards.T, shards.INDEX, shards.A_PLAT, shards.BT_PLAT,
            shards.CEILING, shards.W_S, shards.NSHARD,
            shards.DEFAULT_B0) == \
        (T, INDEX, A_PLAT, BT_PLAT, CEILING, W_S, NSHARD, CUTOFF), \
        "tuple drift vs bddf_t16_shards"
    t0 = time.monotonic()

    infos = [parse_shard(k, a.log_dir) for k in range(NSHARD)]
    complete = [i["k"] for i in infos if i["status"] == "complete"]
    partial = [i["k"] for i in infos if i["status"] == "partial"]
    missing = [i["k"] for i in infos if i["status"] == "missing"]
    gp_present = sum(i["gp"] for i in infos)
    gp_ok = sum(i["gp_ok"] for i in infos)
    for i in infos:
        if i["status"] == "missing" and i["gp"]:
            continue  # summarised in RESULT; 31 identical lines is noise
        tail = ""
        if i["status"] == "partial" and i["last_p"] is not None:
            tail = f" tail_missing=({i['last_p']},{i['hi']}]"
        print(f"SHARD k={i['k']} status={i['status']} "
              f"range=({i['lo']},{i['hi']}] gp={i['gp']} gp_ok={i['gp_ok']} "
              f"gp_sha12={i['gp_sha']} log_bytes={i['log_bytes']} "
              f"records={len(i['records'])} skips={i['skips']} "
              f"result={int(i['result'] is not None)} "
              f"exit_line={i['exit_line']} start_ok={i['start_ok']} "
              f"bnfinit_ok={i['bnfinit_ok']} heartbeats={i['heartbeats']} "
              f"last_p={i['last_p']}{tail} "
              f"problems={','.join(i['problems']) or 'none'}", flush=True)
    print(f"INVENTORY gp_present={gp_present}/32 gp_header_ok={gp_ok}/32 "
          f"complete={complete} partial={partial} "
          f"missing_count={len(missing)} "
          f"missing_range={missing[0] if missing else '-'}.."
          f"{missing[-1] if missing else '-'}", flush=True)

    seen, uniq, dupes, dupe_conflicts, raw = {}, [], 0, 0, 0
    for i in infos:
        for rec in i["records"]:
            raw += 1
            key = (rec[0], rec[1] % rec[0])
            if key in seen:
                dupes += 1
                if seen[key][2:] != rec[2:]:
                    dupe_conflicts += 1
                continue
            seen[key] = rec
            uniq.append(rec)
    print(f"PROGRESS parse_done raw={raw} deduped={len(uniq)} "
          f"dupes_dropped={dupes} dupe_conflicts={dupe_conflicts} "
          f"elapsed_s={time.monotonic() - t0:.1f}", flush=True)

    if a.no_verify:
        results = [("UNVERIFIED", "no_verify_inventory_only")] * len(uniq)
    elif a.jobs > 1 and len(uniq) > 1:
        with Pool(a.jobs) as pool:
            results = []
            for done, res in enumerate(
                    pool.imap(_verify_one, uniq, chunksize=32), 1):
                results.append(res)
                if done % 5000 == 0 or done == len(uniq):
                    print(f"PROGRESS verify done={done}/{len(uniq)} "
                          f"elapsed_s={time.monotonic() - t0:.1f}",
                          flush=True)
    else:
        results = [_verify_one(rec) for rec in uniq]

    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    w = 0.0
    per_shard_w = {k: 0.0 for k in range(NSHARD)}
    for rec, (status, why) in zip(uniq, results):
        counts[status] += 1
        if status == "VERIFIED" or a.no_verify:
            wp = shards.plateau_weight(rec[0])
            w += wp
            per_shard_w[rec[4]] += wp
        if status == "REJECTED":
            print(f"REJECTED p={rec[0]} r={rec[1] % rec[0]} e={rec[2]} "
                  f"shard={rec[4]} why={why}", flush=True)
    margin = w + W_S - CEILING
    for k in range(NSHARD):
        if infos[k]["status"] != "missing":
            print(f"SHARD_W k={k} status={infos[k]['status']} "
                  f"W_{'unverified' if a.no_verify else 'verified'}="
                  f"{per_shard_w[k]:.4f}", flush=True)

    snap = (not complete and partial == SNAP_PARTIAL
            and len(uniq) == SNAP_RECORDS
            and infos[0]["last_p"] == SNAP_LAST_P)
    if snap:
        assert gp_present == gp_ok == 32 and len(missing) == 31
        assert infos[0]["exit_line"] == "124" and infos[0]["skips"] == 0
        snap_check = "pass"
    else:
        snap_check = "na_state_changed"

    reasons = []
    if len(complete) != NSHARD:
        reasons.append(f"complete_{len(complete)}_of_32")
    if counts["REJECTED"] or (counts["UNVERIFIED"] and not a.no_verify):
        reasons.append("records_not_all_verified")
    if a.no_verify:
        reasons.append("no_verify_inventory_only")
    if margin < MARGIN_ACCEPT:
        reasons.append(f"margin_{margin:+.4f}_below_+1")
    accepted = int(not reasons)
    integrity = int(counts["REJECTED"] == 0
                    and (a.no_verify or counts["UNVERIFIED"] == 0)
                    and dupe_conflicts == 0)
    print(f"RESULT crack112_t16_shards_status t=16 index={INDEX} "
          f"gp_present={gp_present} gp_header_ok={gp_ok} "
          f"complete={len(complete)} partial={len(partial)} "
          f"missing={len(missing)} complete_list={complete or 'none'} "
          f"partial_list={partial or 'none'} "
          f"raw={raw} deduped={len(uniq)} dupes_dropped={dupes} "
          f"dupe_conflicts={dupe_conflicts} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_{'unverified' if a.no_verify else 'verified'}={w:.4f} "
          f"A={A_PLAT:g} B_taper={BT_PLAT:g} W_S={W_S} ceiling={CEILING} "
          f"need_nonS={NEED_NON_S:.4f} "
          f"need_remaining={NEED_NON_S - w:.4f} "
          f"margin_incl_S={margin:+.4f} margin_ge_1={int(margin >= 1.0)} "
          f"priced_cands={PRICED_CANDS} priced_W={PRICED_W} "
          f"priced_margin={PRICED_MARGIN:+.4f} "
          f"records_frac_priced={len(uniq) / PRICED_CANDS:.4f} "
          f"cutoff={CUTOFF} shards=32 width={WIDTH} "
          f"full32_accepted={accepted} "
          f"acceptance_refused={int(not accepted)} "
          f"refusal_reasons={','.join(reasons) or 'none'} "
          f"snapshot_check={snap_check} integrity_pass={integrity} "
          f"dispatch_ready=not_checked_no_git "
          f"elapsed_s={time.monotonic() - t0:.1f} "
          f"poitou_owed=1 delta_paid=0 grh=1 certified=0 closes=0",
          flush=True)
    if a.require_full32 and not accepted:
        return 2
    return 0 if integrity else 1


if __name__ == "__main__":
    sys.exit(main())
