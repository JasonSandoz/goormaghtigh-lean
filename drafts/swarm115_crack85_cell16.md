# swarm115 crack85 cell16

Command (light, no git/Lean/GHA, script unedited):
`timeout 300 python3 -u drafts/crack85.py 16`

Cell: C19 deg15 w7 coeffs -3..3, |3| present, exact (c0,c_top) partition;
cell16 = (-1, 2), executed_count=20276256, deferred_cells=35,
deferred_count=771170400. Self-tests: partition_exact=1
known_hits_survive=1 sparse_eq_brute=1.

RESULT crack85 c19_deg15_w7_abs3_present_subcell16_c0_ctop=(-1, 2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=1905 norm_survivors=3 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell16_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=126.6s

Kill applies ONLY to cell16 (-1,2) as producer of the missing C19
generator (c5+c6=1); span stays 5/6, delta_paid=0, closes=0, GRH whole.
No hits, so no u+v+coords. Other 35 cells deferred, not killed.

Friction footer: none in execution; script's embedded friction/footer
text still describes its original cell7 run (hardcoded-7776 fix etc.) —
RESULT line above is the cell16 run's own output, verified by
tested=executed_count=20276256 and c0_ctop=(-1,2). Backgrounded after
~126s foreground yield cap; result collected via process completion.
