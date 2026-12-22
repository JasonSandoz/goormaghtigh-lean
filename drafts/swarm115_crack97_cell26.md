# swarm115 crack97 cell26

Command (unedited script, light only; no git/Lean/GHA):
`timeout 300 python3 -u drafts/crack97.py 26`

Cell: C19 deg16 w7, coeffs -3..3, |3| present, exact (c0,c_top) partition;
cell26=(2,-1), executed_count=33793760 of cell total 1319077760
(36 cells: 20x38918880 + 16x33793760); deferred 35 cells / 1285284000.
Self-tests: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.
Base: t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7.

RESULT crack97 c19_deg16_w7_abs3_present_subcell26_c0_ctop=(2, -1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3511 norm_survivors=5 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell26_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=231.3s

Verdict: no hits, no raising hit; kills exactly subcell26 (2,-1) as producer
of the missing C19 generator. Nothing about the deferred 35 cells or other
territory. delta_paid=0, closes=0, GRH whole (grh=1); span unchanged 5/6.

Friction footer: first attempt was interrupted by a service restart with no
result captured (no process/output left); idempotent rerun completed in
231.3s under the 300s cap. Script header still describes its original cell7
execution, but the argv index correctly selected cell26=(2,-1) and all
executed-derived counts/asserts matched (33793760). Other 35 cells remain
deferred/rerunnable by index, not killed. A raising hit would still owe iso
discharge (isoUsed=1), independence, saturation, Coleman, delta_class.
