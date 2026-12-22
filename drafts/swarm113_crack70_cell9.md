# swarm113 crack70 cell9 — 2026-12-21

Executed light only: `timeout 300 python3 -u drafts/crack70.py 9` in
`~/workspace/goormaghtigh-lean`. No git/Lean/GHA; `drafts/crack70.py`
not edited.

Cell 9 is `(c0, c_top) = (-2, 1)` in the 36-cell exact partition of
the C19 deg12 w9 coeffs -3..3, |3| present box
(1,619,566,080 total). Neither endpoint has |3|, so a |3| is required
among the middle coefficients; cell size 43,486,080.

Self-tests passed: `partition36_exact=1 known_hits_survive=1
sparse_eq_brute=1` (39.1s). Full cell screened in 214.7s elapsed:
root_survivors=4,023, norm_survivors=6, exact_norm_pass=0.

**No hit at all in cell 9** (no u/v/coords exist to report).
C19 span stays 5/6; missing functional c5+c6=1 still missing.
Kill applies ONLY to executed cell 9 as producer. Note the script's
`deferred_cells` list is relative to this run and includes cell 0,
which was already executed/killed previously (see crack70.py header);
remaining unexecuted cells are those listed except 0 and 9.

```
RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=9 c0=-2 c_top=1 deferred_cells=[0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35] deferred_count=1576080000 tested=43486080 root_survivors=4023 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=214.7s
```

Friction footer: (c0,c_top) 36-cell partition makes the 1.62B deg12
w9 coeff-3 box lane-sized (43.5-46.2M/cell, all fit cap) where
c0-only partition gives 6 cells of ~260-277M that do not; dispatch
deferred cells one per lane by index in parallel, never serially —
but track already-killed cells (0 and now 9) outside the script,
since its deferred list is per-run only and re-lists cell 0.
Self-tests cost 39.1s of the 214.7s under contention (net
~203k/s); still comfortably inside timeout 300. Any future hit
still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus
saturation/Coleman/delta_class; delta_paid=0 closes=0, GRH labels
whole.
