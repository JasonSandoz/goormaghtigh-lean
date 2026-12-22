# swarm132 crack102 cell13 half1

Repo: `~/workspace/goormaghtigh-lean` (HEAD 3204691 at lane start)

## Grep confirm (pre-run)
- `drafts/crack102.py` present; header defines argv `<cell 0..35> <0|1|q0|q1|q2|q3>`, half1 = `SUPPORTS[4004:]` (4,004 supports), CELLS lex order over `(-3,-2,-1,1,2,3)^2`.
- Grep `RESULT crack102` in `drafts/`: banked lanes found for cells 1,2,3,4,5,6,7,8,9,10,11,12,15,23 (various halves), none for cell=13; `drafts/crack102_cell13_half1.log` and this report absent before run.
- Cell 13 = `(c0,c_top)=(-1,-2)` (interior, neither |.|=3), so expected tested = 4004 × 6752 = 27,035,008.

## Command (once, cap frozen)
```
timeout 300 python3 -u drafts/crack102.py 13 1
```
Log: `drafts/crack102_cell13_half1.log`
Start 2026-12-22T11:41:19+00:00, end 2026-12-22T11:43:22+00:00 (script elapsed 120.6s).

## RESULT + EXIT (verbatim from log)
```
RESULT crack102 c19_deg17_w7_abs3 cell=13 piece=half1 c0=-1 c_top=-2 tested=27035008 hits=0 raising_hits=0 root_survivors=2812 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2083489408 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=120.6s
```
Wrapper also recorded `EXIT:0`. Self-test in log: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1`.

## Interpretation (ceiling unchanged)
- Bankable kill of exactly this piece: cell13 half1 (deg17, w7, |3| present, c0=-1, c_top=-2, supports[4004:]) is not a producer of a c5+c6=1 raising generator. Tested count exact (27,035,008), hits=0, raising_hits=0.
- Does not kill cell13 half0, other cells, deg17 w7|3| as a whole, or any other box.
- `t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1` — C19 gap 1 remains; iso discharge, saturation, Coleman fusion, delta_class still owed. H2 open, closes=0.

## Friction
- None in lane execution: grep clean (no prior cell13 RESULT), single run, EXIT:0 well under 300s cap (120.6s), no retries/cap change. No Lean/GHA/git/commit in this lane.
