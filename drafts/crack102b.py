#!/usr/bin/env python3
"""t15 BDDF pairing verify: exact-verify banked shards 0-3 to completion.

Context (2026-12-22): t15 pairing shards 0-3 landed PASS
(paired 6277+5526+5218+5083 = 22104, skipped=0, RESULT in each
log; shard1 RESULT present, EXIT line absent from local log copy),
shard4 partial (4772 PAIRED, no RESULT -- excluded here, missing
RESULT = failure, never scored). A prior verify pass stopped at
8000/22104 verified, 0 rejected, no final RESULT. This lane
completes exact verification of all 22104 deduped records.

Exact per record via bddf_t15_shards.verify_record ->
bddf_prime_witness.verify(t=15, index=49152): p prime, p not in
S_fin (double-count guard), g30(r)=0 mod p, alpha integral
(trace-Newton), alpha in (p,z-r), |N(alpha)|=p. Producer counts
never score; W_paired at A=58, B_taper=60 from VERIFIED only.
Whole tuple: ceiling=48.2885, W_S(p=2,3)=6.1000125633,
need_nonS=42.1885, envelope B0=3e6 frozen, pairing cutoff 1e6.
Priced checkpoint p<=2.5e5 (swarm129): 22104 cands,
W_deg1=39.2826, margin incl-S -2.9059 -- partial set is NOT
expected to close; acceptance margin>=+1 applies only to the
full 16-shard deduped set (priced +2.4861). Integrity exit 0 iff
every deduped record VERIFIED and mutations rejected.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. No git/heavy/Lean/GHA.

Friction: prior verify died mid-set with no RESULT, leaving
8000/22104 quotable only as partial; rule -- verifier lanes run
to a final RESULT in one invocation (progress lines are not a
result), and partial-shard logs without RESULT are excluded by
assert, not silently included or dropped.
"""
import re
import sys
import time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
import bddf_t15_shards as sh  # noqa: E402

SHARDS = [0, 1, 2, 3]
EXPECTED = {0: 6277, 1: 5526, 2: 5218, 3: 5083}
PRICED_W_250K = 39.2826


def main():
    t0 = time.monotonic()
    sh.load_export()
    assert (sh.T, sh.INDEX) == (15, 49152)
    # shard4 partial: no RESULT, must stay excluded
    s4 = (ROOT / "drafts" / "bddf_t15_shard4.log").read_text()
    assert "RESULT bddf_t15_pairing_gp" not in s4
    s4_paired = s4.count("\nPAIRED ") + s4.startswith("PAIRED ")
    recs = []
    for k in SHARDS:
        path = ROOT / "drafts" / f"bddf_t15_shard{k}.log"
        txt = path.read_text()
        m = re.search(r"RESULT bddf_t15_pairing_gp shard=(\d+) lo=(\d+) "
                      r"hi=(\d+) primes=\d+ candidates=(\d+) paired=(\d+) "
                      r"skipped=(\d+)", txt)
        assert m, f"shard{k} missing RESULT"
        assert int(m.group(1)) == k
        assert (int(m.group(2)), int(m.group(3))) == (62500 * k, 62500 * (k + 1))
        assert int(m.group(4)) == int(m.group(5)) == EXPECTED[k]
        assert int(m.group(6)) == 0
        got = sh.records_from_log(path)
        assert len(got) == EXPECTED[k], (k, len(got))
        assert all(62500 * k < p <= 62500 * (k + 1) for p, *_ in got)
        recs.extend(got)
        print(f"PROGRESS shard={k} records={len(got)} "
              f"elapsed_s={time.monotonic()-t0:.1f}", flush=True)
    seen, uniq = set(), []
    for rec in recs:
        key = (rec[0], rec[1] % rec[0])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    dupes = len(recs) - len(uniq)
    assert len(uniq) == 22104, len(uniq)
    # mutations on first record must reject (negative controls)
    p, r, e, coeffs = uniq[0]
    muts = [(p, r, 1, coeffs), (p, r, e, [2 * c for c in coeffs]),
            (p, (r + 1) % p, e, coeffs), (3, r, e, coeffs),
            (p, r, e, [Fraction(1)])]
    mut_rej = sum(sh.verify_record(mp, mr, me, mc, 1000000)[0] == "REJECTED"
                  for mp, mr, me, mc in muts)
    assert mut_rej == 5, mut_rej
    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    w = 0.0
    tv = time.monotonic()
    for done, (p, r, e, coeffs) in enumerate(uniq, 1):
        status, why = sh.verify_record(p, r, e, coeffs, 1000000)
        counts[status] += 1
        if status == "VERIFIED":
            w += sh.plateau_weight(p)
        else:
            print(f"{status} p={p} r={r % p} e={e} why={why}", flush=True)
        if done % 4000 == 0:
            el = time.monotonic() - tv
            print(f"PROGRESS verify done={done}/{len(uniq)} "
                  f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
                  f"elapsed_s={el:.1f} ms_per_rec={el*1000/done:.2f} "
                  f"eta_s={(len(uniq)-done)*el/done:.1f}", flush=True)
    margin = w + sh.W_S - sh.CEILING
    ok = counts["VERIFIED"] == len(uniq)
    print(f"RESULT crack102b_t15_verify shards=0-3 records={len(uniq)} "
          f"dupes_dropped={dupes} verified={counts['VERIFIED']} "
          f"rejected={counts['REJECTED']} unverified={counts['UNVERIFIED']} "
          f"mutations_rejected={mut_rej} shard4_partial_paired={s4_paired} "
          f"shard4_excluded_no_result=1 W_paired={w:.4f} "
          f"priced_W_250k={PRICED_W_250K} W_diff={w-PRICED_W_250K:+.4f} "
          f"A=58 B_taper=60 W_S={sh.W_S} ceiling={sh.CEILING} "
          f"need_nonS={sh.NEED_NON_S:.4f} margin_incl_S_partial={margin:+.4f} "
          f"full16_acceptance_applies=0 pass={int(ok)} "
          f"elapsed_s={time.monotonic()-t0:.1f} "
          f"poitou_owed=1 delta_paid=0 grh=1 certified=0 closes=0",
          flush=True)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
