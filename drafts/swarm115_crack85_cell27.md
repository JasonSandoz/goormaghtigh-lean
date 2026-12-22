# swarm115 crack85 cell27

Command: `timeout 300 python3 -u drafts/crack85.py 27` (repo `~/workspace/goormaghtigh-lean`, no git/Lean/GHA, script unedited)

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell27=(2, 1) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=24.1s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=2104 elapsed=142.8s rate=142011/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell27_c0_ctop=(2, 1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=2104 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell27_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=144.1s
```

Interpretation: subcell27 `(2,1)` killed as producer (`hits=0 raising_hits=0`, `kill_subcell27_as_producer=1`); t19 span unchanged `5/6->5/6`; `delta_paid=0 closes=0 grh=1`. 35 cells / 771,170,400 deferred.

Friction footer: copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
— Note: script's printed friction footer still references cell7 (stale template text); this run executed cell27 only. No other friction; completed within 300s cap (~144.1s script elapsed).
