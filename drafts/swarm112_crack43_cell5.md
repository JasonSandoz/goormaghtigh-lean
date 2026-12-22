# swarm112 crack43 cell5

Command: `timeout 300 python3 -u drafts/crack43.py 5` (cell 5 only; script not edited; no git/Lean/GHA).

Cell: deg18, weight 7, sign(c0)=-1, top=False.
Tested 65,089,024; root_survivors=7,738; norm_survivors=14; hits=0; rate=425,996/s; elapsed=161.4s.

```
RESULT crack43 C19_deg15_18_w7_abs2_present=1 dead_deg15_16_crack27=130178048 new_deg17_18=331362304 executed_cells=[5] deferred_cells=[] tested=65089024 root_survivors=7738 norm_survivors=14 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0
```

No hit, so no u+v+coords to record. C19 span remains 5/6; delta_paid=0; closes=0.

Friction footer: none in execution — self-tests passed, cell completed well inside the 300s cap (161.4s), RESULT/EXIT unambiguous. Note the script's own pricing: briefed deg15..18 w7 overlaps crack27-dead deg15..16; cell 5 is in the genuinely-new deg17..18 remainder.
