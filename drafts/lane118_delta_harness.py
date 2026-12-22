#!/usr/bin/env python3
"""lane118-9 record-level rerun of lane117 delta harness on banked records.

Record sources (all in-repo, read-only except this lane's extracts):
  t15: drafts/bddf_t15_shard{0,1,2,3}.log complete + shard4 partial
       (banked) + lane118_delta_t15_records.txt (4tail+5..15 extracts
       streamed from GHA slot.logs, sha256-bound in lane118_delta_bank.log)
  t16: lane118_delta_t16_records.txt (shards 0..31 extracts; supersedes
       partial drafts/bddf_t16_shard0.log, cross-checked as subset)
Weight/plateau/RESULT verification imported unchanged from
lane117_delta_harness (single code path). Alpha witness fields are NOT
in the extracts and NOT re-verified here: exact alpha verification is
the banked lane114 (t15) / lane115-116 GP (t16) claim, bound to these
records by slot.log sha256. Record-level here = every (p,r,e) record
present, deduped, range/e-checked, W and margin recomputed from
records alone (no summary entries). Exit 0 iff both slices complete,
counts match RESULT paired per shard, no dupes/integrity problems,
and record-level margin >= +1 for both.
"""
import hashlib, re, sys
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lane117_delta_harness as L  # noqa: E402

DRAFTS = L.DRAFTS
KV = L.KV_RE


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def bank_entries(t):
    """shard label -> dict from lane118_delta_bank.log SHARD/RESULT_LINE."""
    out = {}
    for line in (DRAFTS / "lane118_delta_bank.log").read_text().splitlines():
        if line.startswith(f"SHARD t={t} "):
            kv = dict(KV.findall(line))
            out[kv["shard"]] = kv
        elif line.startswith(f"RESULT_LINE t={t} "):
            kv = dict(KV.findall(line.split("|", 1)[1]))
            shard = line.split("shard=")[1].split()[0]
            out[shard]["result_kv"] = kv
    return out


def extract_records(t):
    recs = {}
    for line in (DRAFTS / f"lane118_delta_t{t}_records.txt").read_text().splitlines():
        if line.startswith("#") or not line.strip():
            continue
        shard, p, r, e = line.split()
        recs.setdefault(shard, []).append((int(p), int(r), int(e)))
    return recs


def banked_log_records(t, k):
    path = DRAFTS / f"bddf_t{t}_shard{k}.log"
    if not path.exists():
        return None, None, "na", None
    recs, result, exit_line = [], None, "na"
    for line in path.read_text(errors="replace").splitlines():
        m = L.PAIRED_RE.match(line)
        if m:
            recs.append(tuple(int(m.group(i)) for i in (1, 2, 3)))
        elif line.startswith(f"RESULT bddf_t{t}_pairing_gp"):
            result = dict(KV.findall(line))
        elif line.startswith("EXIT:"):
            exit_line = line.split()[0]
    return recs, result, exit_line, path


def score(t, cfg):
    bank = bank_entries(t)
    extracts = extract_records(t)
    # Assemble per-shard record lists with provenance.
    shards = {}   # k -> (recs, source, result_kv, exit_line, run)
    if t == 15:
        for k in range(5):
            recs, result, exit_line, _ = banked_log_records(t, k)
            shards[k] = (recs, f"banked_bddf_t15_shard{k}.log"
                         + ("_partial" if k == 4 else ""),
                         result, exit_line, "banked")
        # 4tail extract completes shard 4.
        tail = extracts.pop("4tail")
        recs, src, _, _, _ = shards[4]
        shards[4] = (recs + tail, src + "+lane118_4tail_extract",
                     dict(bank["4tail"]["result_kv"]), "EXIT:0",
                     bank["4tail"]["run"])
        for k in range(5, 16):
            shards[k] = (extracts[str(k)], "lane118_extract",
                         dict(bank[str(k)]["result_kv"]),
                         bank[str(k)]["exit_line"], bank[str(k)]["run"])
    else:
        for k in range(32):
            shards[k] = (extracts[str(k)], "lane118_extract",
                         dict(bank[str(k)]["result_kv"]),
                         bank[str(k)]["exit_line"], bank[str(k)]["run"])
        # Cross-check partial banked shard0 is a subset of full extract.
        partial, _, pexit, _ = banked_log_records(t, 0)
        full = {(p, r % p) for p, r, e in shards[0][0]}
        sub = sum(1 for p, r, e in partial if (p, r % p) in full)
        print(f"SUBSET t=16 banked_partial_shard0 records={len(partial)} "
              f"exit={pexit} in_full_extract={sub} "
              f"subset_ok={int(sub == len(partial))}")

    seen, dupes, integrity = set(), 0, []
    total_recs, total_W = 0, Decimal(0)
    complete = []
    for k in range(cfg["nshard"]):
        recs, src, result, exit_line, run = shards[k]
        problems, shard_W, shard_dupes = [], Decimal(0), 0
        lo, hi = cfg["width"] * k, cfg["width"] * (k + 1)
        # t15 shard4 RESULT is the 4tail RESULT (lo=308951): verify
        # against frozen tuple minus lo/hi/shard-range, count separately.
        for p, r, e in recs:
            if e != 0:
                problems.append(f"e={e}_p={p}")
            if not lo < p <= hi:
                problems.append(f"p_out_of_range_p={p}")
            if (p, r % p) in seen:
                dupes += 1; shard_dupes += 1; continue
            seen.add((p, r % p))
            shard_W += L.weight(p, cfg["A"], cfg["B"])
        if result is not None:
            if t == 15 and k == 4:
                problems += [x for x in L.verify_result(result, cfg)
                             if not x.startswith(("lo=", "hi="))]
                expect = 4772 + int(result["paired"])
                if len(recs) != expect:
                    problems.append(f"records={len(recs)}!=4772+tail{expect}")
            else:
                problems += L.verify_result(result, cfg, shard=k)
                if result.get("paired") != str(len(recs)):
                    problems.append(f"RESULT_paired={result.get('paired')}"
                                    f"!=parsed={len(recs)}")
        else:
            problems.append("RESULT_missing")
        if exit_line != "EXIT:0" and not (t == 15 and k in (1, 4)):
            problems.append(f"exit_line={exit_line}")
        # t15 shard1 banked log lacks EXIT line, shard4 partial lacks
        # RESULT/EXIT: both noted, records complete via counts+tail.
        note = ""
        if t == 15 and k == 1:
            note = "banked_log_EXIT_line_absent"
        if t == 15 and k == 4:
            note = "partial_plus_4tail_RESULT_EXIT"
        ok = not problems
        if ok:
            complete.append(k)
        else:
            integrity.append(f"t{t}_shard{k}:" + ",".join(problems[:5]))
        total_recs += len(recs) - shard_dupes
        total_W += shard_W
        print(f"SHARD t={t} k={k} source={src} run={run} "
              f"records={len(recs)} dupes={shard_dupes} "
              f"W={shard_W:.6f} cum_W={total_W:.6f} "
              f"exit_line={exit_line} complete={int(ok)} "
              f"problems={','.join(problems) or 'none'} note={note or 'none'}")
    margin = total_W + cfg["W_S"] - cfg["ceiling"]
    accepted = int(len(complete) == cfg["nshard"] and margin >= 1
                   and dupes == 0 and not integrity
                   and total_recs == cfg["banked_records"])
    print(f"VERDICT t={t} shards_complete={len(complete)}/{cfg['nshard']} "
          f"records={total_recs} banked_records={cfg['banked_records']} "
          f"W_record_level={total_W:.6f} banked_W={cfg['banked_W']} "
          f"W_diff_vs_banked={total_W - cfg['banked_W']:+.6f} "
          f"margin_record_level={margin:+.6f} "
          f"banked_margin={cfg['banked_margin']} dupes={dupes} "
          f"integrity={','.join(integrity) or 'none'} "
          f"record_level_accepted={accepted} "
          f"alpha_reverified=0 alpha_bound_by_slotlog_sha256=1 "
          f"delta_paid=0 poitou_owed=1 grh=1 closes=0")
    return dict(t=t, complete=len(complete), records=total_recs,
                W=total_W, margin=margin, dupes=dupes,
                integrity=integrity, accepted=accepted)


def main():
    print("lane118_delta_harness verdict_first=H2_open closes=0 "
          "delta_paid=0 margin_ne_paid=1 poitou_owed=1 grh=1 "
          "caps_frozen=1 git=0 lean=0 magma=0 r3=0 "
          "weight_code=lane117_delta_harness_imported_unchanged")
    for name in ("lane118_delta_bank.log", "lane118_delta_t15_records.txt",
                 "lane118_delta_t16_records.txt",
                 "lane117_delta_harness.py"):
        p = DRAFTS / name
        print(f"MANIFEST path=drafts/{name} sha256={sha(p)} "
              f"bytes={p.stat().st_size}")
    cfgs = {c["t"]: c for c in L.CONFIGS}
    r15 = score(15, cfgs[15])
    r16 = score(16, cfgs[16])
    ok = r15["accepted"] and r16["accepted"]
    print(f"RESULT lane118_delta_harness "
          f"t15_complete={r15['complete']}/16 t15_records={r15['records']} "
          f"t15_W={r15['W']:.6f} t15_margin_record_level={r15['margin']:+.6f} "
          f"t16_complete={r16['complete']}/32 t16_records={r16['records']} "
          f"t16_W={r16['W']:.6f} t16_margin_record_level={r16['margin']:+.6f} "
          f"record_level_accepted_t15={r15['accepted']} "
          f"record_level_accepted_t16={r16['accepted']} "
          f"dupes={r15['dupes'] + r16['dupes']} "
          f"integrity_problems={len(r15['integrity']) + len(r16['integrity'])} "
          f"alpha_reverified=0 delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0" if ok else "EXIT:1")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
