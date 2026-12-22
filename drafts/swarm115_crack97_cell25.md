# swarm115 crack97 cell25

Command (light only, no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack97.py 25`

Cell: C19 deg16 w7, coeffs -3..3, |3| present, exact
(c0,c_top) partition cell25 = (2,-2), executed_count=33,793,760
of cell=1,319,077,760 (36 cells: 20x38,918,880 + 16x33,793,760;
deferred_cells=35, deferred_count=1,285,284,000).

Self-tests: partition_exact=1 known_hits_survive=1
sparse_eq_brute=1 (elapsed 9.4s). Base t=19 kerDim=6,
base_span=5/6, gap=c5plusc6, isoUsed=1, kerDimUpper=7.

Progress: supports=5005/5005 tested=33,793,760
root_survivors_so_far=3238 elapsed=218.5s rate=154661/s
(parallel swarm contention; well under the 300s cap).

RESULT crack97 c19_deg16_w7_abs3_present_subcell25_c0_ctop=(2, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3238 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell25_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=219.0s

Kill applies ONLY to subcell25 (c0,c_top)=(2,-2) as producer of
the missing C19 generator; nothing about the other 35 cells or
other territory. delta_paid=0 closes=0, GRH whole.

Friction footer: first foreground attempt was lost to a service
restart mid-run (no process/note remained; script is read-only,
so rerun was safe); exec yield caps at 120s so the 219s run
backgrounded and was collected via its log. Rate ~155k/s under
parallel contention vs ~0.28-0.35M/s quoted in-script — still
fits timeout<=300 for 33,793,760 cells, but |3|-endpoint cells
(38,918,880) under similar contention would be ~250s+, close to
cap. No script edits needed; executed-derived asserts held.
