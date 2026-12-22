# swarm128 crack102 cell3 half1 — KILL (piece only)

Repo `~/workspace/goormaghtigh-lean`, HEAD `3204691`.
Pre-run grep: no banked `RESULT crack102 ... cell=3 `, no
`crack102.py 3 1`, and no `drafts/crack102_cell3*` log existed —
cell3 half1 not previously killed (other crack43/crack70/
crack75/crack81 cell3 lanes are different boxes). Script
`drafts/crack102.py` (swarm122 construction, swarm123 review PASS).

Command (exactly once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 3 1`
Log: `drafts/crack102_cell3_half1.log`

```
RESULT crack102 c19_deg17_w7_abs3 cell=3 piece=half1 c0=-3 c_top=1 tested=31135104 hits=0 raising_hits=0 root_survivors=2659 norm_survivors=2 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=88.8s
```

- Shell EXIT:0, wall 94s (script elapsed 88.8s), under timeout 300.
- Cell3 = (c0,c_top)=(-3,1), endpoint-|3|, piece half1:
  supports=4004, per_support=7776, tested=31,135,104 exact as
  asserted; deferred_count=2,079,389,312.
- hits=0, raising_hits=0, root_survivors=2659, norm_survivors=2,
  exact_norm_pass=0. Kill applies to cell3 half1 only — not half0,
  not cell3 whole, not deg17 w7|3|.
- self_test partition_exact=1 known_hits_survive=1
  sparse_eq_brute=1.
- Span unchanged t19_span=5/6->5/6, isoUsed=1, kerDimUpper=7,
  delta_paid=0, closes=0, grh=1. No span raise; H2 still open.

## Friction
- Minor: parallel crack102 lanes (e.g. cell9 logs appearing
  mid-run) slowed self_test (11.8s vs ~4.6s in cell1 half1 log)
  but total 88.8s stayed well under the 300s cap; no rule change
  needed. Broad `grep crack102` is noisy (commit manifests);
  targeted `cell=3 ` / `crack102.py 3 1` greps were decisive.
