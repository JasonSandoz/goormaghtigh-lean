# swarm112 crack43 cell1 — C19 deg17 w7 c0<0

Command: `timeout 300 python3 -u drafts/crack43.py 1` (deferred cell1 only; crack43.py not edited; no git/Lean/GHA)
Date: 2026-12-21

Context: C19 span 5/6, gap functional c5+c6=1 (indices 4,5), isoUsed=1, kerDimUpper=7, GRH labels whole. Cell1 = monic u deg17, weight exactly 7, lower coeffs {-2,-1,0,1,2}, c0<0, at least one |c_i|=2. Together with prior cell0 (deg17 c0>0, 65,089,024 tested, 0 hits) this completes deg17 w7 coeff-2 box.

Output:
```
price briefed_deg15_18_w7=461540352 dead_deg15_16_crack27=130178048 new_deg17_18=331362304 cells=[((17, 1, None), 65089024), ((17, -1, None), 65089024), ((18, 1, True), 35503104), ((18, -1, True), 35503104), ((18, 1, False), 65089024), ((18, -1, False), 65089024)] run_order=[1]
C19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_counts=1 sign_halves=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm13573979=1 elapsed=15.9s
  cell1 deg17 w7 sign-1 top=None tested=65089024 root_survivors=7777 norm_survivors=10 hits=0 rate=309192/s elapsed=226.4s
RESULT crack43 C19_deg15_18_w7_abs2_present=1 dead_deg15_16_crack27=130178048 new_deg17_18=331362304 executed_cells=[1] deferred_cells=[] tested=65089024 root_survivors=7777 norm_survivors=10 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=226.4s
```

Verdict: NO HIT. No u+v+coords (hits=0, raising_hits=0). C19 span stays 5/6; c5+c6=1 still missing. Kill applies to cell1 only (deg17 w7 c0<0); combined cell0+cell1 kills all deg17 w7 coeff-2 as producer. Remaining in crack43 box: deg18 w7 cells 2–5, total 201,184,256 (cell2/3: 35,503,104 each; cell4/5: 65,089,024 each), rerunnable by index. Absence proves nothing about deg18, w>=8, |c|>=3, or dense boxes. delta_paid=0 closes=0 grh=1.

Friction footer: one-cell-per-lane dispatch worked as crack43's footer prescribed — cell1 (65M) finished in 226.4s at contended 309k/s, inside timeout 300 but with only ~74s headroom; self-tests cost 15.9s of that. Cells 2/3 (35.5M each) should fit comfortably (~125s at this rate); cells 4/5 are same size as cell1 and carry the same timeout risk under heavier contention — dispatch them singly, not paired, and prefer less-loaded windows. No script edits needed; deferred-cell-by-index interface is clean.
