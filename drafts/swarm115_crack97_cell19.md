# swarm115 crack97 cell19

Command: `timeout 300 python3 -u drafts/crack97.py 19` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script unedited).

Cell19 = `(c0,c_top)=(1,-2)`, C19 deg16 w7 coeffs -3..3, |3| present. Self-test: `partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=22.6s`. Progress: supports 5005/5005, tested 33,793,760, root_survivors_so_far 3,391 at elapsed 199.1s.

Ramified_square (7, all kernel_coords=[0,0,0,0,0,0]):
- u=[1, 0, 2, 0, 3, 0, 2, 0, -1, 0, -2, 0, -2, 0, 0, 0, 1]
- u=[1, 0, -2, 0, -1, 0, 2, 0, 3, 0, -2, 0, -2, 0, 0, 0, 1]
- u=[1, 0, -2, 0, 3, 0, -2, 0, -1, 0, 2, 0, -2, 0, 0, 0, 1]
- u=[1, 0, 2, 0, -1, 0, -2, 0, 3, 0, 2, 0, -2, 0, 0, 0, 1]
- u=[1, 0, 0, 0, -2, 0, -2, 0, 3, 0, 2, 0, -1, 0, -2, 0, 1]
- u=[1, 0, 0, 0, -2, 0, 2, 0, -1, 0, -2, 0, 3, 0, -2, 0, 1]
- u=[1, 0, 0, 0, 2, 0, -2, 0, 3, 0, -2, 0, 3, 0, -2, 0, 1]

RESULT crack97 c19_deg16_w7_abs3_present_subcell19_c0_ctop=(1, -2) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3391 norm_survivors=10 exact_norm_pass=7 hits=0 raising_hits=0 ramified_square=7 ramified_other=0 t19_span=5/6->5/6 kill_subcell19_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=201.6s

Verdict: no raising hit; kills exactly subcell19 (1,-2) as producer of the missing C19 generator (c5+c6=1). Span unchanged 5/6. Other 35 cells deferred, not killed. delta_paid=0 closes=0, GRH whole.

Friction footer: script docstring/friction text still names cell7 (-2,-2) as executed (stale template text; actual argv cell19 ran correctly and RESULT is cell19-derived). Run backgrounded after ~127s under the exec yield cap, so completion required waiting/polling; total 201.6s within timeout 300 but rate (~170k/s overall, slower early) leaves little headroom under parallel load — larger 38,918,880 cells may risk the 300s cap. No other friction; no files edited besides this note.
