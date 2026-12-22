# swarm115 crack85 cell33

Command (repo `~/workspace/goormaghtigh-lean`, no git/Lean/GHA, script unedited):

```sh
timeout 300 python3 -u drafts/crack85.py 33
```

## Output

```text
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell33=(3, 1) count=23351328 deferred_cells=35 deferred_count=768095328
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=16.0s
  progress supports=3003/3003 tested=23351328 root_survivors_so_far=2133 elapsed=151.1s rate=154537/s
RESULT crack85 c19_deg15_w7_abs3_present_subcell33_c0_ctop=(3, 1) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2133 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell33_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=151.9s
```

## Verdict

- RESULT: cell33 `(3, 1)` executed in full: tested=23351328, root_survivors=2133, norm_survivors=6, exact_norm_pass=0, hits=0, raising_hits=0.
- `kill_subcell33_as_producer=1`; t19 span unchanged `5/6->5/6`; delta_paid=0, closes=0, grh=1.
- Deferred: 35 cells, deferred_count=768095328 (not killed by this run).
- EXIT:0

## Friction footer

Script's own friction footer (verbatim from output): "copied crack75; hardcoded 7776 assert (valid only for |endpoint|=3 cells) fixed to executed//len(SUPPORTS) (=6,752 for cell7 (-2,-2), neither endpoint |3| so middle supplies |3|), and analogous hardcoded seen==23351328 relaxed to seen==executed; cell7 only executed, other 35 cells (771,170,400) deferred/rerunnable by index, not killed. Raising hit still iso-gated (isoUsed=1)+saturation/Coleman/delta_class."

Run friction: foreground yield capped below the 300s timeout, so the command backgrounded after ~128s and completed via background delivery (total duration ~157s wall, script elapsed 151.9s). No other friction; no git/Lean/GHA used, script not edited.
