# swarm115 crack70 cell18

Command: `timeout 300 python3 -u drafts/crack70.py 18` (no edit; no git/Lean/GHA)

## RESULT
- No RESULT line: timed out before cell completion.
- `EXIT:124`
- Price: `C19 deg12_w9_abs3 box=1619566080 cells=36 cell_counts=20x46189440+16x43486080 executing_cell=18 c0_ctop=(1, -3) count=46189440 deferred_count=1573376640`
- Deferred cells: all except 18 (0-17, 19-35).
- `t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7`
- `base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]`
- Self-test: `partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=70.1s`
- Progress: `supports=55/165 tested=15396480 root_survivors_so_far=1358 elapsed=153.0s rate=100630/s`
- Last progress: `supports=110/165 tested=30792960 root_survivors_so_far=2750 elapsed=239.5s rate=128566/s`
- Interpretation: cell 18 incomplete at 300s cap (~2/3 supports, 30,792,960/46,189,440 tested at last report); no survivor/gap conclusion quotable from this partial run.

## Friction footer
- Friction: 70.1s self-test overhead plus ~128k/s scan makes a 46.2M cell exceed 300s; partial progress only.
- Smallest fix: split cell 18 by support range / checkpoint survivors, or run with a larger authorised cap; do not quote partial root_survivors as final.
