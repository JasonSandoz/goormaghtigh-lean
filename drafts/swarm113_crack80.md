# swarm113 crack80 — EXECUTE

Command: `timeout 300 python3 -u drafts/crack80.py` (unedited; no git/Lean/GHA)

Cell: C19 deg13 w7, coeffs -3..3, |3| present, subcell c0=+2.

```
price cell_13_7_abs3=243522048 partition_by_c0={-3: 43110144, -2: 39325440, -1: 39325440, 1: 39325440, 2: 39325440, 3: 43110144} executing c0=+2 count=39325440 prior_done=86220288 deferred_after_this=117976320 deferred_subcells_c0=[-2, -1, 1]
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 elapsed=22.0s
  progress supports=924/924 tested=39325440 root_survivors_so_far=3793 elapsed=199.9s rate=196751/s
RESULT crack80 c19_deg13_w7_abs3_present_subcell_c0_eq_plus2=1 cell=243522048 partition_by_c0={-3: 43110144, -2: 39325440, -1: 39325440, 1: 39325440, 2: 39325440, 3: 43110144} executed_count=39325440 prior_done=86220288 deferred_count=117976320 deferred_subcells_c0=[-2, -1, 1] tested=39325440 root_survivors=3793 norm_survivors=4 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell_c0_plus2_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=200.4s
```

Verdict: NO HIT. hits=0, raising_hits=0, so no u+v+coords to report. C19 span stays 5/6; c0=+2 subcell killed as producer of the missing generator (c5+c6=1). Deferred subcells c0 in {-2,-1,+1} (117,976,320) untouched, not killed. Prior done c0=±3 (86,220,288, crack71/77 NO HIT). delta_paid=0 closes=0 grh=1.

Friction footer: exec backgrounded after ~127s despite yield_ms request (cap 120s), so completion arrived via background handoff + polling/sleep waits; total wall ~208s vs script elapsed 200.4s, within timeout 300. No other friction; script self-tests passed (partition_exact, known_hits_survive, sparse_eq_brute). Note-only edit as instructed.
