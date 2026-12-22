# swarm130 crack102 cell11 half1

Repo: `~/workspace/goormaghtigh-lean`, HEAD `3204691`.
Pre-run grep: `drafts/crack102.py` present (sha256
`2d66b801cb0bf6a990782726c3a7f26ce7dbb754328ba6718374b7a6313f5b7a`,
matching swarm122/123 construction/review); no prior
`drafts/crack102_cell11_half1.log` and no banked crack102
cell11 result (cell11 hits in grep were crack70/85/97 only).
Cell11 = (c0,c_top)=(-2,3), endpoint-|3| cell.

Command (exactly once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 11 1`
Log: `drafts/crack102_cell11_half1.log`
(sha256 `7eb421d3c2f0c92a994d4be9c423ee19cfeaf03098800996871b327826876dfd`)

RESULT crack102 c19_deg17_w7_abs3 cell=11 piece=half1 c0=-2 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2570 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=99.7s

tested=31135104 exact for endpoint half (4004 supports x 7776).
Self-test passed: partition_exact=1 known_hits_survive=1
sparse_eq_brute=1. No hits, no raising hits, no exact-norm
pass; kill=1 for cell11 half1 only (not half0, not cell11
whole, not deg17 w7|3|). C19 span stays 5/6, c5+c6=1 still
missing, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0,
grh=1. H2 open.

## Friction footer
- Friction: none in execution; ~100s under the frozen 300s cap
  despite concurrent swarm lanes. Only pre-existing noise:
  dirty tree with many untracked crack102 logs/sheets and
  deleted/modified `__pycache__` entries (not touched).
- Rule suggestion: none new; disjoint cell/half lanes plus
  grep-confirm-before-run continue to work as designed.
