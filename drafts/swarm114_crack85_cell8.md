# swarm114 crack85 cell8

Command: `timeout 300 python3 -u drafts/crack85.py 8` (no edit; no git/Lean/GHA)

RESULT crack85 c19_deg15_w7_abs3_present_subcell8_c0_ctop=(-2, -1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2130 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell8_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=169.2s (outer EXIT:0)

Self-tests: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.
No hits, so no u+v+coords. Kill applies only to cell8 (-2,-1); deferred 35 cells (771,170,400) not killed. C19 span remains 5/6, delta_paid=0, closes=0, GRH whole.

Friction footer: Script's printed friction footer still describes cell7 (-2,-2) as the executed cell (stale hardcoded text from the original run) — RESULT line itself correctly reports cell8 (-2,-1); do not quote that footer for cell identity. Otherwise clean run under timeout; backgrounded by harness after ~126s, completed 169.2s.
