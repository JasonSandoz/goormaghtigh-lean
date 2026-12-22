#!/usr/bin/env python3
"""t15 BDDF shard4 partial salvage: exact-verify every banked witness.

Context (2026-12-22): t15 pairing shards 0-3 landed and were exact-
verified complete by crack102b (22104/22104, W_paired=39.2888 at
A=58/B_taper=60, margin incl-S -2.8997 partial). Shard4 log is
partial: 4772 PAIRED records, no RESULT line, so as a *shard* it is
a failure and must never be scored by producer counts. But each
PAIRED record carries an explicit alpha witness; exact verification
(p prime, p not in S_fin, g30(r)=0 mod p, alpha integral, alpha in
(p,z-r), |N(alpha)|=p via bddf_prime_witness.verify(t=15,
index=49152)) is per-record and does not depend on the producer
finishing. This lane salvages that weight honestly: verify all 4772,
dedupe on (p, r mod p) internally and against shards 0-3, assert
bounds (250000, 312500], and report cumulative verified W/margin.

What this does NOT do: claim shard4 complete (tail p in
(max_p, 312500] unproduced, candidate count there unmeasured here),
score any unverified record, or move delta_paid. Acceptance
margin>=+1 applies only to the full deduped 16-shard set (priced
+2.4861); shards 5-15 plus shard4 tail still owed. Whole tuple:
ceiling=48.2885, W_S=6.1000125633, need_nonS=42.1885, envelope
B0=3e6 frozen, pairing cutoff 1e6. Labels whole: delta_paid=0,
poitou_owed=1, grh=1, certified=0, closes=0. No git/heavy/Lean/GHA.

Friction: "missing RESULT = failure" was read as "partial records
are worthless"; rule -- RESULT gates shard completeness claims, not
per-record exact witnesses. Salvage verified weight, label the
unproduced tail explicitly, never quote partial-shard margin as
full-set acceptance.
"""
import sys
import time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
import bddf_t15_shards as sh  # noqa: E402

BANKED_W_0_3 = 39.2888  # crack102b, rounded 4dp
EXPECTED_0_3 = 22104
EXPECTED_4 = 4772


def main():
    t0 = time.monotonic()
    sh.load_export()
    assert (sh.T, sh.INDEX) == (15, 49152)

    # Shards 0-3: weight recomputed from (p,r) keys only; alpha
    # verification already banked complete by crack102b.
    keys03, w03 = set(), 0.0
    for k in range(4):
        recs = sh.records_from_log(ROOT / "drafts" / f"bddf_t15_shard{k}.log")
        for p, r, e, _coeffs in recs:
            assert e == 0 and 62500 * k < p <= 62500 * (k + 1)
            key = (p, r % p)
            assert key not in keys03, key
            keys03.add(key)
            w03 += sh.plateau_weight(p)
    assert len(keys03) == EXPECTED_0_3, len(keys03)
    assert abs(w03 - BANKED_W_0_3) < 5e-5, w03
    print(f"PROGRESS shards0-3 records={len(keys03)} W={w03:.4f} "
          f"matches_crack102b=1 elapsed_s={time.monotonic()-t0:.1f}",
          flush=True)

    # Shard4 partial: no RESULT (asserted), salvage per-record.
    path4 = ROOT / "drafts" / "bddf_t15_shard4.log"
    txt4 = path4.read_text()
    assert "RESULT bddf_t15_pairing_gp" not in txt4
    recs4 = sh.records_from_log(path4)
    assert len(recs4) == EXPECTED_4, len(recs4)
    assert all(250000 < p <= 312500 for p, *_ in recs4)
    max_p = max(p for p, *_ in recs4)
    seen, uniq = set(), []
    for rec in recs4:
        key = (rec[0], rec[1] % rec[0])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    dupes = len(recs4) - len(uniq)
    overlap03 = len(seen & keys03)
    assert overlap03 == 0, overlap03

    # Negative controls on first shard4 record.
    p, r, e, coeffs = uniq[0]
    muts = [(p, r, 1, coeffs), (p, r, e, [2 * c for c in coeffs]),
            (p, (r + 1) % p, e, coeffs), (3, r, e, coeffs),
            (p, r, e, [Fraction(1)])]
    mut_rej = sum(sh.verify_record(mp, mr, me, mc, 1000000)[0] == "REJECTED"
                  for mp, mr, me, mc in muts)
    assert mut_rej == 5, mut_rej

    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    w4 = 0.0
    tv = time.monotonic()
    for done, (p, r, e, coeffs) in enumerate(uniq, 1):
        status, why = sh.verify_record(p, r, e, coeffs, 1000000)
        counts[status] += 1
        if status == "VERIFIED":
            w4 += sh.plateau_weight(p)
        else:
            print(f"{status} p={p} r={r % p} e={e} why={why}", flush=True)
        if done % 2000 == 0:
            el = time.monotonic() - tv
            print(f"PROGRESS shard4 verify done={done}/{len(uniq)} "
                  f"verified={counts['VERIFIED']} "
                  f"rejected={counts['REJECTED']} elapsed_s={el:.1f} "
                  f"ms_per_rec={el*1000/done:.2f}", flush=True)

    w_cum = w03 + w4
    margin = w_cum + sh.W_S - sh.CEILING
    ok = counts["VERIFIED"] == len(uniq)
    print(f"RESULT crack103_t15_shard4_salvage shard4_records={len(uniq)} "
          f"dupes_dropped={dupes} overlap_shards0_3={overlap03} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} mutations_rejected={mut_rej} "
          f"shard4_result_absent=1 shard4_complete=0 max_p={max_p} "
          f"tail_unproduced=({max_p},312500] W_shard4_partial={w4:.4f} "
          f"W_shards0_3={w03:.4f} W_cumulative_verified={w_cum:.4f} "
          f"A=58 B_taper=60 W_S={sh.W_S} ceiling={sh.CEILING} "
          f"need_nonS={sh.NEED_NON_S:.4f} "
          f"margin_incl_S_cumulative_partial={margin:+.4f} "
          f"still_needed_to_breakeven={max(0.0, -margin):.4f} "
          f"full16_acceptance_applies=0 pass={int(ok)} "
          f"elapsed_s={time.monotonic()-t0:.1f} "
          f"poitou_owed=1 delta_paid=0 grh=1 certified=0 closes=0",
          flush=True)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
