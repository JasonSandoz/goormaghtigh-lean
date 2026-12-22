# swarm133 crack102 cell17 half1

Repo: `~/workspace/goormaghtigh-lean` (HEAD 3204691 at lane start)

## Grep confirm (pre-run)
- `drafts/crack102.py` present; header defines argv `<cell 0..35> <0|1|q0|q1|q2|q3>`, half1 = `SUPPORTS[4004:]` (4,004 supports), CELLS lex order over `(-3,-2,-1,1,2,3)^2`.
- Grep for `crack102.*cell=17` / `crack102_cell17` in `drafts/*.md|*.log|*.py`: no hits; `drafts/crack102_cell17_half1.log` and this report absent before run; no `crack102.py 17` process running. Banked `RESULT crack102` lanes existed for other cells only.
- Cell 17 = `(c0,c_top)=(-1,3)` (endpoint, |c_top|=3), so expected tested = 4004 × 7776 = 31,135,104.

## Command (once, cap frozen)
```
timeout 300 python3 -u drafts/crack102.py 17 1
```
Log: `drafts/crack102_cell17_half1.log` (script elapsed 127.5s, wrapper wall 133s).

## RESULT + EXIT (verbatim from log)
```
RESULT crack102 c19_deg17_w7_abs3 cell=17 piece=half1 c0=-1 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2695 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=127.5s
```
Wrapper also recorded `EXIT:0 elapsed_wall=133s`. Self-test in log: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1`.

## Interpretation (ceiling unchanged)
- Bankable kill of exactly this piece: cell17 half1 (deg17, w7, |3| present, c0=-1, c_top=3, supports[4004:]) is not a producer of a c5+c6=1 raising generator. Tested count exact (31,135,104), hits=0, raising_hits=0.
- Does not kill cell17 half0, other cells, deg17 w7|3| as a whole, or any other box.
- `t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1` — C19 gap 1 remains; iso discharge, saturation, Coleman fusion, delta_class still owed. H2 open, closes=0.

## Friction
- None in lane execution: grep clean (no prior cell17 RESULT), single run, EXIT:0 well under 300s cap (127.5s script / 133s wall), no retries/cap change. Exec backgrounded after ~126s (yield cap) and completed via automatic delivery; log RESULT+EXIT intact. No Lean/GHA/git/commit in this lane.
