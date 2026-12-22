# swarm131 crack102 cell12 half1

Repo: `~/workspace/goormaghtigh-lean` (HEAD 3204691 at lane start)

## Grep confirm (pre-run)
- `drafts/crack102.py` present; header defines argv `<cell 0..35> <0|1|q0|q1|q2|q3>`, half1 = `SUPPORTS[4004:]` (4,004 supports).
- Grep for `crack102.*cell=12`, `crack102.py 12 1`, `crack102_cell12_half1` in `drafts/*.{md,log,py}`: no prior banked crack102 cell12 half1 RESULT (only unrelated crack46 cell12 half1). Log/report files absent before run.
- Cell 12 = `(c0,c_top)=(-1,-3)` (endpoint, |c_top|=3), so expected tested = 4004 × 7776 = 31,135,104.

## Command (once, cap frozen)
```
timeout 300 python3 -u drafts/crack102.py 12 1
```
Log: `drafts/crack102_cell12_half1.log`
Start 2026-12-22T11:38:23+00:00, end 2026-12-22T11:40:00+00:00 (script elapsed 94.9s).

## RESULT + EXIT (verbatim from log)
```
RESULT crack102 c19_deg17_w7_abs3 cell=12 piece=half1 c0=-1 c_top=-3 tested=31135104 hits=0 raising_hits=0 root_survivors=3089 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=94.9s
```
Wrapper also recorded `EXIT:0`. Self-test in log: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1`.

## Interpretation (ceiling unchanged)
- Bankable kill of exactly this piece: cell12 half1 (deg17, w7, |3| present, c0=-1, c_top=-3, supports[4004:]) is not a producer of a c5+c6=1 raising generator. Tested count exact (31,135,104).
- Does not kill cell12 half0, other cells, deg17 w7|3| as a whole, or any other box.
- `t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1` — C19 gap 1 remains; iso discharge, saturation, Coleman fusion, delta_class still owed. H2 open.

## Friction
- None in lane execution: grep clean, single run, EXIT:0 well under 300s cap (94.9s), no retries/cap change. Pre-existing dirty `drafts/__pycache__` deletions/modifications in worktree were present before run and untouched. No Lean/GHA/git/commit in this lane.
