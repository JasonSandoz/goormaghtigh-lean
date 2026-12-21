# swarm102 t12 den2 kronecker x4 recheck — RESULT

H2 OPEN. Spec: `drafts/swarm101_t12_den2_checker_spec.md` §4 (mandatory
gate before chunk generation). Executor: `drafts/swarm102_t12_kron4.py`
(streaming python, one shard at a time, reusing
`drafts/t12_reduced_convert.py` `derive()`/`parse_gp_poly` exactly;
no git/Lean/heavy/GHA). Stats: `drafts/t12_reduced/kron4_stats.json`;
log: `drafts/t12_reduced/kron4_run.log`. delta_paid=0, grh=1 — this
closes a checker-shape gate, not delta, not GRH.

## Definitions (per record, exact integer arithmetic)

```
A := 2*alpha,  B := 2*alpha',  sign := -N(alpha)/p
Q := 23*maxAbs(A)*maxAbs(B)   (= 4x swarm100 kron quantity)
kron_fail_den2  iff  Q >= 2^127
pack_fail_X     iff  maxAbs(X) >= 2^63
margin          :=   floor_log2(2^127 / Q)
```
Scored set = all records minus the dropped S record
(p=1677323, shard13, r=1048324, sign=-1, den=denp=2,
pack_fail_B=0, kron_fail_den2=0, floor_log2_Q=38 — S is NOT in
either tail, resolving swarm101 §3's 91|92 ambiguity to **92**).

Self-tests before any record: converter p=3 test (sign=+1,
mutations sign_flip/alpha_x2/wrong_r/alphap_x2 rejected) and den2
extension (reduceModG(A*B)=4*sign*p=12; mutations A_x2,
B_sign_flip, forgotten-factor-4 rejected) — both passed first try.

## Headline numbers

- records=148992, scored=148991, s_dropped=1, parse_fail=0,
  norm_fail=0, dupes=0, degree_gt_22=0, shard counts all match
  EXPECTED_SHARD_RECORDS. den/denp dist: 1 on 107, 2 on 148885.
- **sign_plus=74379, sign_minus=74613** (raw; anchors reproduced
  exactly, no convention swap). Scored: 74379 / 74612 (S is sign=-1).
- **kron_fail_den2=0** (raw and scored; kron_fail_orig=0 cross-check).
  No fallback branch needed; §4 contingency not triggered.
- **pack_fail_A=0** raw/scored. **pack_fail_B=92 raw, 92 scored**
  (orig unscaled pack_fail_B=66 raw/scored, cross-check vs swarm100).
  The 92 (p,r,shard) are banked in kron4_stats.json
  `pack_fail_B_scored_records` for the overflow chunk.
- Reconciliation: 148992 = 1 S + 148899 pack-ok scored + 92 overflow;
  chunk arithmetic per swarm101 §5 stands: **292 chunks**
  (291 Int64 + 1 overflow of 92), witness_fit_scored=148991 modulo
  the §1 consumer-shape confirmation and §7 full per-record
  conditions 1–3 verification at chunk generation (this pass derived
  sign/alpha' exactly per record but did not re-run verify_record;
  that remains a chunk-generation gate, not discharged here).
- Maxima (scored): maxAbs(A)=20336812961790472 (floor_log2=54,
  p=160637 r=52279; note swarm101 §3 printed ...2976199072 — digit
  transposition, measured value is 2*10168406480895236),
  maxAbs(B)=2939348964210825361932 (floor_log2=71, p=1759133
  r=36512), max Q=12980165025955004798291712 (floor_log2=83, same
  p=1759133 record). Minimum margin = 43 bits: Q is at most
  ~2^83.4 against a 2^127 limit, so the x4 rescaling ate 2 of
  ~45.6 bits of headroom. Any future rescaling up to ~2^43 is
  priced from the histogram below with no new pass.
- Elapsed 867.4s wall under load/memory pressure (anchor was
  413.6s swarm100; see friction).

## floor-log2 histogram of Q (scored, sum=148991, range 13..83)

| bucket: count | | | | | |
|---|---|---|---|---|---|
| 13: 2 | 16: 1 | 17: 2 | 18: 1 | 19: 4 | 20: 9 |
| 21: 15 | 22: 30 | 23: 68 | 24: 104 | 25: 168 | 26: 319 |
| 27: 576 | 28: 1044 | 29: 1847 | 30: 2931 | 31: 4478 | 32: 6314 |
| 33: 7866 | 34: 9030 | 35: 9626 | 36: 9018 | 37: 8201 | 38: 7111 |
| 39: 6127 | 40: 5637 | 41: 4917 | 42: 4808 | 43: 4468 | 44: 4177 |
| 45: 4122 | 46: 3804 | 47: 3747 | 48: 3509 | 49: 3319 | 50: 3046 |
| 51: 2913 | 52: 2777 | 53: 2547 | 54: 2334 | 55: 2140 | 56: 1944 |
| 57: 1783 | 58: 1619 | 59: 1457 | 60: 1333 | 61: 1215 | 62: 995 |
| 63: 932 | 64: 776 | 65: 714 | 66: 577 | 67: 503 | 68: 457 |
| 69: 336 | 70: 293 | 71: 204 | 72: 176 | 73: 135 | 74: 97 |
| 75: 88 | 76: 65 | 77: 50 | 78: 35 | 79: 19 | 80: 17 |
| 81: 6 | 82: 5 | 83: 3 |

## floor-log2 margin histogram, floor_log2(2^127/Q) (scored, sum=148991, range 43..113)

| bucket: count | | | | | |
|---|---|---|---|---|---|
| 43: 3 | 44: 5 | 45: 6 | 46: 17 | 47: 19 | 48: 35 |
| 49: 50 | 50: 65 | 51: 88 | 52: 97 | 53: 135 | 54: 176 |
| 55: 204 | 56: 293 | 57: 336 | 58: 457 | 59: 503 | 60: 577 |
| 61: 714 | 62: 776 | 63: 932 | 64: 995 | 65: 1215 | 66: 1333 |
| 67: 1457 | 68: 1619 | 69: 1783 | 70: 1944 | 71: 2140 | 72: 2334 |
| 73: 2547 | 74: 2777 | 75: 2913 | 76: 3046 | 77: 3319 | 78: 3509 |
| 79: 3747 | 80: 3804 | 81: 4122 | 82: 4177 | 83: 4468 | 84: 4808 |
| 85: 4917 | 86: 5637 | 87: 6127 | 88: 7111 | 89: 8201 | 90: 9018 |
| 91: 9626 | 92: 9030 | 93: 7866 | 94: 6314 | 95: 4478 | 96: 2931 |
| 97: 1847 | 98: 1044 | 99: 576 | 100: 319 | 101: 168 | 102: 104 |
| 103: 68 | 104: 30 | 105: 15 | 106: 9 | 107: 4 | 108: 1 |
| 109: 2 | 110: 1 | 113: 2 |

Tail summary: Q>=2^84: 0 records; margin<=42: 0 records. The kron
bound is nowhere near binding for den2 — pack_fail_B=92 is the
only tail the checker shape must handle.

## RESULT

```
RESULT t12_kron4 records=148992 scored=148991 s_dropped=1 sign_plus=74379 sign_minus=74613 sign_plus_scored=74379 sign_minus_scored=74612 pack_fail_A_scored=0 pack_fail_B=92 pack_fail_B_scored=92 kron_fail_den2=0 kron_fail_den2_scored=0 kron_fail_orig=0 parse_fail=0 norm_fail=0 dupes=0 elapsed_sec=867.4 delta_paid=0 grh=1
EXIT:0
```

Gate verdict: swarm101 §4 kron gate **passed** (k=0, margin
histogram banked); §3 pack recount resolved to 92 scored.
Chunk generation may proceed subject to swarm101 §1 consumer-shape
confirmation and §7 acceptance (full conditions 1–3 per record).

## Friction footer

Friction: (i) This pass took 867.4s vs the 413.6s swarm100 anchor
despite skipping verify_record — derive() Bareiss dominates and the
box was memory-tight (MemAvailable ~278–546MB observed); the script
has no per-shard checkpoint, so a kill at shard 15 would restart
from zero. Smallest fixing rule: streaming stats passes append a
per-shard checkpoint line (counts + histograms) to the run log dir
and support resume-from-shard; measure = next recheck survives a
kill with at most one shard redone. (ii) swarm101 §3's maxAbs(A)
digit transposition (...2976199072 vs measured ...2961790472)
survived spec review because it was hand-arithmetic; rule: specs
quote maxima by copying from the stats JSON, never re-multiplying
by hand. (iii) Positive: banking raw+scored counts and the Q/margin
histograms (swarm101 friction rule) worked — the 91|92 ambiguity
and all future rescaling questions are now answered from
kron4_stats.json alone, zero further passes.
