# swarm133 crack102 cell17 half0 — KILL (piece only)

Pre-check: grep confirmed not killed — no `RESULT crack102 ... cell=17 piece=half0` in `drafts/` (grep exit 1), and `drafts/crack102_cell17_half0.log` / this report were absent before run. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head `3204691`.

Command (timeout 300 frozen, no raise):
`timeout 300 python3 -u drafts/crack102.py 17 0 > drafts/crack102_cell17_half0.log 2>&1`

Log: `drafts/crack102_cell17_half0.log`
- price: `box_17_7_abs3=2110524416 partition_cells=36 20x62270208+16x54070016 executing cell17=(-1, 3) piece=half0 supports=4004 per_support=7776 count=31135104 deferred_count=2079389312`
- self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1

```
RESULT crack102 c19_deg17_w7_abs3 cell=17 piece=half0 c0=-1 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2713 norm_survivors=0 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=144.2s
EXIT:0 elapsed_wall=150s
```

Verdict: cell17 half0 (c0=-1, c_top=+3, endpoint-|3|) exhausted exactly 31,135,104 tested, 0 hits / 0 raising hits; killed as producer of c5+c6=1 for this piece only (not half1, not cell17 whole, not deg17/w7|3|). Span unchanged 5/6->5/6, delta_paid=0, closes=0, grh=1. No u/v/coords to report.

Friction footer: none material. First broad grep's exit was masked by `head` pipeline; narrow grep re-run gave exit 1 cleanly — use narrow pattern + explicit `$?` without pipeline. Elapsed 144.2s (wall 150s) under 300s cap with concurrent swarm lanes (cell16 half1 was running at launch); log carries script `EXIT:0 elapsed=144.2s` plus wrapper `EXIT:0 elapsed_wall=150s`. Raising hit would still be iso-gated (isoUsed=1)+saturation/Coleman/delta_class; none found.
