#!/usr/bin/env python3
"""crack104b: t15 BDDF full-16 shard scorer/verifier harness.

Scope: this file only. No git, no Lean, no GP/heavy CAS; caps frozen.
Reads drafts/bddf_t15_shard<k>.log for k=0..15 (shard k covers primes
(62500k, 62500(k+1)], cutoff 1,000,000), parses PAIRED records, dedupes
on (p, r mod p), exact-verifies every deduped record with the existing
verifier (bddf_t15_shards.verify_record -> bddf_prime_witness.verify,
t=15, index=49152: p prime, p not in S_fin, g(r)=0 mod p, alpha
integral, alpha in (p,z-r), |N(alpha)|=p), and recomputes the plateau
weight W at A=58, B_taper=60 from VERIFIED records only.
margin_incl_S = W + W_S - ceiling, W_S=6.1000125633, ceiling=48.2885.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. A verified margin pays no delta_class by itself.

COMPLETENESS GATE (the point of this harness): a shard counts complete
only if its log exists, carries a RESULT bddf_t15_pairing_gp line with
matching shard/lo/hi, and RESULT paired/skipped counts match the
PAIRED/SKIP records actually parsed (producer counts never trusted
alone). A present log without RESULT is PARTIAL (tail missing); an
absent log is MISSING. full16_accepted=1 requires all 16 shards
complete AND every deduped record VERIFIED AND margin_incl_S >= +1.0.
Until then acceptance is explicitly refused (full16_accepted=0,
acceptance_refused=1, reasons listed), however good the partial W is.
Default exit 0 = integrity of what is present (all deduped records
verified + snapshot reproduction below); --require-full16 additionally
exits 2 unless full16_accepted=1, for dispatch/acceptance callers.

SNAPSHOT REPRODUCTION: in the state complete=[0,1,2,3], partial=[4]
(no RESULT, last p=308951 < hi=312500, tail (308951,312500] missing),
missing=[5..15], deduped=26876, the harness asserts the cumulative
verified W reproduces 40.1267 and margin_incl_S -2.0618 within
rounding (5e-5). In any later state (more shards landed) that check
is reported repro_check=na_state_changed and scoring proceeds on the
records present; it never forces the old numbers onto new data.

Usage: python3 drafts/crack104b_t15_full16_scorer.py [--jobs N]
       [--log-dir DIR] [--require-full16]
Friction: shard1's log has RESULT but no EXIT line, shard4's has
neither RESULT nor EXIT; keying completeness on EXIT would mislabel
shard1, keying it on file existence would mislabel shard4. Rule:
completeness = RESULT present + parsed counts match RESULT; EXIT
presence is reported (exit_line=) but not gated on. Exact verify is
~15-25 ms/record at n=29, so 26,876 records is ~8 min serial; the
pool (--jobs, default min(4, cpu)) brings it to ~2-3 min while
imap order keeps the W sum deterministic.
"""
import argparse
import math
import os
import re
import sys
import time
from multiprocessing import Pool
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
import bddf_t15_shards as shards  # noqa: E402  (verifier + weight, reused)
import bddf_prime_witness as wit  # noqa: E402

T, INDEX = 15, 49152
A_PLAT, BT_PLAT, CEILING, W_S = 58.0, 60.0, 48.2885, 6.1000125633
NSHARD, WIDTH, CUTOFF = 16, 62500, 1000000
MARGIN_ACCEPT = 1.0
# Snapshot state this harness was built against (see docstring).
SNAP_COMPLETE, SNAP_PARTIAL = [0, 1, 2, 3], [4]
SNAP_DEDUPED, SNAP_W, SNAP_MARGIN = 26876, 40.1267, -2.0618
ROUND_TOL = 5e-5

PAIRED_RE = re.compile(r"^PAIRED\s+p=(\d+)\s+r=(\d+)\s+e=(\d+)\s+alpha=(.+)$")
SKIP_RE = re.compile(r"^SKIP\s+p=(\d+)\s+r=(\d+)")
KV_RE = re.compile(r"(\w+)=([^\s]+)")


def parse_shard(k, log_dir):
    """Return dict: status complete|partial|missing, records, audit."""
    lo, hi = WIDTH * k, WIDTH * (k + 1)
    path = log_dir / f"bddf_t15_shard{k}.log"
    info = {"k": k, "lo": lo, "hi": hi, "path": path, "records": [],
            "skips": 0, "result": None, "exit_line": 0, "start_ok": 0,
            "last_p": None, "problems": []}
    if not path.exists():
        info["status"] = "missing"
        return info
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
        elif line.startswith("START bddf_t15_pairing_gp"):
            kv = dict(KV_RE.findall(line))
            info["start_ok"] = int(
                kv.get("shard") == str(k) and kv.get("lo") == str(lo)
                and kv.get("hi") == str(hi))
        elif line.startswith("RESULT bddf_t15_pairing_gp"):
            info["result"] = dict(KV_RE.findall(line))
        elif line.startswith("EXIT:"):
            info["exit_line"] = 1
    res = info["result"]
    if res is None:
        info["status"] = "partial"
        info["problems"].append("no_RESULT_tail_missing")
        return info
    # RESULT present: audit it against what was actually parsed.
    checks = [
        ("shard", str(k)), ("lo", str(lo)), ("hi", str(hi)),
        ("paired", str(len(info["records"]))),
        ("skipped", str(info["skips"])),
        ("cutoff", str(CUTOFF)), ("index", str(INDEX)),
    ]
    for key, want in checks:
        if res.get(key) != want:
            info["problems"].append(f"RESULT_{key}={res.get(key)}!={want}")
    cand = res.get("candidates")
    if cand is None or int(cand) != len(info["records"]) + info["skips"]:
        info["problems"].append(f"RESULT_candidates={cand}_mismatch")
    if "ABORT" in res:
        info["problems"].append("RESULT_ABORT")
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
    ap.add_argument("--jobs", type=int,
                    default=min(4, os.cpu_count() or 1))
    ap.add_argument("--require-full16", action="store_true",
                    help="exit 2 unless full16_accepted=1")
    a = ap.parse_args()
    assert (shards.T, shards.INDEX, shards.A_PLAT, shards.BT_PLAT,
            shards.CEILING, shards.W_S) == \
        (T, INDEX, A_PLAT, BT_PLAT, CEILING, W_S), "tuple drift vs shards"
    t0 = time.monotonic()

    infos = [parse_shard(k, a.log_dir) for k in range(NSHARD)]
    complete = [i["k"] for i in infos if i["status"] == "complete"]
    partial = [i["k"] for i in infos if i["status"] == "partial"]
    missing = [i["k"] for i in infos if i["status"] == "missing"]
    for i in infos:
        tail = ""
        if i["status"] == "partial" and i["last_p"] is not None:
            tail = f" tail_missing=({i['last_p']},{i['hi']}]"
        print(f"SHARD k={i['k']} status={i['status']} "
              f"range=({i['lo']},{i['hi']}] records={len(i['records'])} "
              f"skips={i['skips']} result={int(i['result'] is not None)} "
              f"exit_line={i['exit_line']} start_ok={i['start_ok']} "
              f"last_p={i['last_p']}{tail} "
              f"problems={','.join(i['problems']) or 'none'}",
              flush=True)

    # Dedupe on (p, r mod p), first occurrence wins, order preserved.
    seen, uniq, dupes, dupe_conflicts = {}, [], 0, 0
    raw = 0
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

    # Exact-verify every deduped record; imap preserves order so the
    # W accumulation below is deterministic regardless of --jobs.
    if a.jobs > 1 and len(uniq) > 1:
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
        if status == "VERIFIED":
            wp = shards.plateau_weight(rec[0])
            w += wp
            per_shard_w[rec[4]] += wp
        else:
            print(f"{status} p={rec[0]} r={rec[1] % rec[0]} "
                  f"e={rec[2]} shard={rec[4]} why={why}", flush=True)
    margin = w + W_S - CEILING
    for k in range(NSHARD):
        if infos[k]["status"] != "missing":
            print(f"SHARD_W k={k} status={infos[k]['status']} "
                  f"W_verified={per_shard_w[k]:.4f}", flush=True)

    # Snapshot reproduction, only in the exact state it describes.
    snap_state = (complete == SNAP_COMPLETE and partial == SNAP_PARTIAL
                  and missing == list(range(5, 16))
                  and len(uniq) == SNAP_DEDUPED)
    if snap_state:
        repro_ok = (abs(w - SNAP_W) <= ROUND_TOL
                    and abs(margin - SNAP_MARGIN) <= ROUND_TOL
                    and counts["VERIFIED"] == len(uniq))
        repro = "pass" if repro_ok else "FAIL"
    else:
        repro_ok, repro = True, "na_state_changed"

    reasons = []
    if missing:
        reasons.append("missing_shards=" + ",".join(map(str, missing)))
    if partial:
        reasons.append("partial_shards=" + ",".join(map(str, partial))
                       + "_tail_missing")
    if counts["REJECTED"] or counts["UNVERIFIED"]:
        reasons.append(f"rejected={counts['REJECTED']}"
                       f"_unverified={counts['UNVERIFIED']}")
    if margin < MARGIN_ACCEPT:
        reasons.append(f"margin_incl_S={margin:+.4f}<+{MARGIN_ACCEPT}")
    full16_present = len(complete) == NSHARD
    full16_accepted = int(full16_present and not reasons)
    integrity_ok = (counts["VERIFIED"] == len(uniq) and uniq
                    and repro_ok and dupe_conflicts == 0)
    print(f"RESULT crack104b_t15_full16_scorer t={T} index={INDEX} "
          f"shards_complete={','.join(map(str, complete)) or 'none'} "
          f"shards_partial={','.join(map(str, partial)) or 'none'} "
          f"shards_missing={','.join(map(str, missing)) or 'none'} "
          f"raw={raw} deduped={len(uniq)} dupes_dropped={dupes} "
          f"dupe_conflicts={dupe_conflicts} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_verified={w:.4f} A={A_PLAT:g} B_taper={BT_PLAT:g} "
          f"W_S={W_S} ceiling={CEILING} "
          f"margin_incl_S={margin:+.4f} "
          f"repro_check={repro} repro_W={SNAP_W} "
          f"repro_margin={SNAP_MARGIN} "
          f"full16_present={int(full16_present)} "
          f"full16_accepted={full16_accepted} "
          f"acceptance_refused={int(not full16_accepted)} "
          f"refusal_reasons={';'.join(reasons) or 'none'} "
          f"jobs={a.jobs} elapsed_s={time.monotonic() - t0:.1f} "
          f"poitou_owed=1 delta_paid=0 grh=1 certified=0 closes=0",
          flush=True)
    if not integrity_ok:
        return 1
    if a.require_full16 and not full16_accepted:
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
