# swarm115 crack97 cell27

Command (no git/Lean/GHA, script not edited):
`timeout 300 python3 -u drafts/crack97.py 27`

## Output summary
- price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell27=(2, 1) count=33793760 deferred_cells=35 deferred_count=1285284000
- t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7
- self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=17.5s
- progress final: supports=5005/5005 tested=33793760 root_survivors_so_far=3569 elapsed=245.0s rate=137943/s

RESULT crack97 c19_deg16_w7_abs3_present_subcell27_c0_ctop=(2, 1) cell=1319077760 partition=36cells_20x38918880_16x33793760 executed_count=33793760 deferred_cells=35 deferred_count=1285284000 tested=33793760 root_survivors=3569 norm_survivors=5 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell27_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=245.7s

## Friction footer
First attempt was interrupted by a service restart (no note file/process remained; verified before retry). Retry completed in 245.7s under the 300s cap. Script's own friction note: crack75 template adapted M=16, same (c0,c_top) 36-cell partition; other 35 cells (1,285,284,000) deferred/rerunnable by index, not killed; raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class. Cell27 itself: hits=0, kill_subcell27_as_producer=1, span unchanged 5/6, delta_paid=0, closes=0.
