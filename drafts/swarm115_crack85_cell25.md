# swarm115 crack85 cell25

Command: `timeout 300 python3 -u drafts/crack85.py 25` (repo `~/workspace/goormaghtigh-lean`; no git/Lean/GHA; script not edited)

## Output

```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell25=(2, -2) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=8.4s
  progress supports=500/3003 tested=3376000 root_survivors_so_far=285 elapsed=17.7s rate=190770/s
  progress supports=1000/3003 tested=6752000 root_survivors_so_far=589 elapsed=31.6s rate=213612/s
  progress supports=1500/3003 tested=10128000 root_survivors_so_far=888 elapsed=41.7s rate=242838/s
  progress supports=2000/3003 tested=13504000 root_survivors_so_far=1189 elapsed=51.0s rate=264797/s
  progress supports=2500/3003 tested=16880000 root_survivors_so_far=1483 elapsed=62.1s rate=271759/s
  progress supports=3000/3003 tested=20256000 root_survivors_so_far=1816 elapsed=73.6s rate=275283/s
  progress supports=3003/3003 tested=20276256 root_survivors_so_far=1816 elapsed=73.7s rate=275117/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell25_c0_ctop=(2, -2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=20276256 deferred_cells=35 deferred_count=771170400 tested=20276256 root_survivors=1816 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell25_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class.
EXIT:0 elapsed=74.8s
EXIT:0
```

## Interpretation

- Cell 25, `(c0, ctop) = (2, -2)`, executed in full: 20,276,256 tested.
- 1,816 root survivors, 4 norm survivors, 0 exact norm passes, 0 hits, 0 raising hits.
- `kill_subcell25_as_producer=1`; t19 span unchanged `5/6 -> 5/6`; `delta_paid=0 closes=0 grh=1`.
- Remaining 35 cells / 771,170,400 candidates deferred, not killed.

Friction footer: none in execution; script's own footer above refers to cell7 in its copied-text wording, but this run executed cell25 only. No git/Lean/GHA run, script unedited.
