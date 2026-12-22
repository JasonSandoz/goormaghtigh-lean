# swarm115 crack97 cell24

Command: `timeout 300 python3 -u drafts/crack97.py 24` (no edit; no git/Lean/GHA)

Cell24 = (c0,c_top)=(2,-3), C19 deg16 w7 coeffs -3..3, |3| present.
Price: cell_16_7_abs3=1319077760, partition 36 cells (20x38918880 + 16x33793760), executed_count=38918880, deferred_cells=35, deferred_count=1280158880.
Self-tests: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 (elapsed=22.3s).
Progress: supports=5005/5005 tested=38918880 root_survivors_so_far=3310 elapsed=234.6s rate=165917/s.

RESULT crack97 c19_deg16_w7_abs3_present_subcell24_c0_ctop=(2, -3) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=38918880 deferred_cells=35 deferred_count=1280158880 tested=38918880 root_survivors=3310 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell24_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=235.0s

Kill applies ONLY to executed subcell24 (2,-3) as producer of missing C19 generator; other 35 cells deferred, not killed. delta_paid=0 closes=0, GRH whole, span 5/6 unchanged.

Friction footer: First attempt was killed by a service restart with no output/note/process remaining (verified before retry); second identical run completed EXIT:0 in 235.0s under parallel swarm load (rate dipped to ~96k/s early, recovered to 165917/s; near-ish 300s cap for this 38,918,880 larger cell). Script docstring/friction text still names cell7 (-2,-2) as executed and deferred 1,285,284,000 (template defaults), but argv cell24 executed correctly: price/RESULT lines name cell24=(2,-3), executed_count=38918880, deferred_count=1280158880; no edit made per brief. Raising hit would still owe iso discharge (isoUsed=1), saturation, Coleman, delta_class.
