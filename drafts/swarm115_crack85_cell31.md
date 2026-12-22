# swarm115 crack85 cell31

Command: `timeout 300 python3 -u drafts/crack85.py 31` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script not edited)

## Output

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell31=(3, -2) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.3s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=1938 elapsed=97.5s rate=239448/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell31_c0_ctop=(3, -2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1938 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell31_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=97.9s
```

RESULT: `crack85 c19_deg15_w7_abs3_present_subcell31_c0_ctop=(3, -2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=1938 norm_survivors=1 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell31_as_producer=1 delta_paid=0 closes=0 grh=1`

EXIT:0 (script elapsed=97.9s; wall ~101.9s)

Interpretation: cell31=(3,-2) executed in full (23,351,328 tested), 0 hits / 0 raising hits, span unchanged 5/6, subcell31 killed as producer; 35 cells / 768,095,328 deferred. delta_paid=0, closes=0, grh=1.

Friction footer: Script's own footer (verbatim): "copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class." Note that footer text is stale w.r.t. this run (it describes cell7; this run executed cell31, deferred 768,095,328). No other friction: ran clean under the 300s cap, no edits, no git/Lean/GHA.
