# swarm115 crack97 cell20

Command: `timeout 300 python3 -u drafts/crack97.py 20` (no edit; no git/Lean/GHA)

Cell20 = (c0,c_top)=(1,-1), C19 deg16 w7 coeffs -3..3, |3| present.
Price: cell_16_7_abs3=1319077760, partition 36 cells (20x38918880 + 16x33793760), executed_count=33793760, deferred_cells=35, deferred_count=1285284000.
Self-tests: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.
Ramified_other: u=[1, -1, 0, 0, 0, -3, 3, 0, 0, 0, 3, -3, 0, 0, 0, -1, 1]

RESULT crack97 c19_deg16_w7_abs3_present_subcell20_c0_ctop=(1, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3586 norm_survivors=4 exact_norm_pass=1 hits=0 raising_hits=0 ramified_square=0 ramified_other=1 t19_span=5/6->5/6 kill_subcell20_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=162.5s

Kill applies ONLY to executed subcell20 (1,-1) as producer of missing C19 generator; other 35 cells deferred, not killed. delta_paid=0 closes=0, GRH whole, span 5/6 unchanged.

Friction footer: Script docstring/friction text still names cell7 (-2,-2) as executed (template default), but argv cell20 executed correctly with executed-derived counts (33793760) and RESULT naming subcell20 (1,-1); no edit made per brief. Rate ~210k/s late, self-test 23.7s, total 162.5s within 300s cap. Raising hit would still owe iso discharge (isoUsed=1), saturation, Coleman, delta_class.
