# swarm115 crack70 cell 27

Command (no edits; no git/Lean/GHA):

```sh
cd ~/workspace/goormaghtigh-lean && timeout 300 python3 -u drafts/crack70.py 27
```

## Output

```text
price C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=27 c0_ctop=(2, 1) count=43486080 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=32.9s
  progress supports=55/165 tested=14495360 root_survivors_so_far=1422 elapsed=104.9s rate=138180/s
  progress supports=110/165 tested=28990720 root_survivors_so_far=2766 elapsed=157.0s rate=184658/s
  progress supports=165/165 tested=43486080 root_survivors_so_far=4334 elapsed=210.1s rate=206997/s
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=27 c0=2 c_top=1 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000 tested=43486080 root_survivors=4334 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where c0-only partition gives 6 cells of ~260-277M that do not; dispatch deferred cells one per lane by index (crack70.py 1..35) in parallel, never serially; u+v+coords recorded for every hit; any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus saturation/Coleman/delta_class.
EXIT:0 elapsed=211.0s
EXIT:0
```

## Verdict

- Cell 27 (`c0=2`, `c_top=1`) fully tested: 43,486,080 candidates.
- `root_survivors=4334`, `norm_survivors=4`, `exact_norm_pass=0`, `hits=0`, `raising_hits=0`.
- Cell 27 killed as a producer (`kill_executed_cell_as_producer=1`); C19/t19 span unchanged `5/6->5/6`.
- `delta_paid=0`, `closes=0`, `grh=1`. No H2 closure from this cell; other 35 cells deferred (1,576,080,000 candidates).

## Friction footer

- Exec backgrounded after ~125s despite a 300s yield request; completion arrived via background handoff (total 211.0s script elapsed, within the 300s cap). No retry/re-run was needed.
- Script's own friction note: the `(c0,c_top)` 36-cell partition makes the 1.62B box lane-sized (43.5–46.2M/cell); dispatch deferred cells one per lane in parallel, never serially; any hit remains iso-gated (C19 `isoUsed=1`, `kerDimUpper=7`) plus saturation/Coleman/delta_class.
