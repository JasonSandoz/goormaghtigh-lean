# swarm112: crack36 deferred cell (13,8) — C19

Date: 2026-12-21. Light lane, no git/Lean/GHA.

## Setup

`drafts/crack36.py` does **not** support argv cell selection
(`assert len(sys.argv) == 1` in `main()`), so
`timeout 300 python3 -u drafts/crack36.py 19 13 8` would assert-fail.
Instead the deferred (13,8) cell only was run via a `/tmp` wrapper
importing crack36's machinery verbatim (`build_base`, `sparse_survivors`,
`norm_screen`, `verify_hit`, exact norm/square/separability/
`reconstruct_v_exact` loop, gap scoring); `crack36.py` unedited.
Command: `timeout 300 python3 -u /tmp/swarm112_run.py`.

Box: C19, monic Mumford `u` deg 13, weight 8, lower coeffs
{-2,-1,0,1,2}, `c_0 != 0`, at least one `|c_i| = 2`.
Count `C(12,7)*(4^8-2^8) = 51,701,760` (asserted).
Base: kerDim=6, base_span=5/6, gap=c5plusc6, isoUsed=1, kerDimUpper=7;
known calibration hits survive root+norm screens (asserted).

## Run output

```
price C19 cell=(13,8) count=51701760 argv_supported=0 (crack36 asserts len(sys.argv)==1) wrapper=/tmp reusing crack36 machinery
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test known_hits_survive=1 elapsed=8.8s
  t=19 m=13 w=8 tested=51701760 root_survivors=6204 elapsed=176.3s
  norm_survivors=7 elapsed=177.9s
RESULT crack36_deferred C19_deg13_w8_abs2_present=1 executed=[(13,8)] tested=51701760 root_survivors=6204 norm_survivors=7 exact_norm_pass=1 hits=0 raising_hits=0 ramified_square=0 ramified_other=1 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=178.2s
```

## Interpretation

No hit at all in (13,8) (1 exact-norm pass was ramified_other),
so no raising hit: C19 span stays **5/6 -> 5/6**, gap c5+c6=1 unfilled.
Kill applies to the (13,8) cell only as a producer. Remaining crack36
deferred cells, **not** killed: (16,7) 81,361,280; (14,8) 112,020,480;
(15,8) 224,040,960; (16,8) 420,076,800. Proves nothing re those cells,
w>=9 deg>=13, |c|>=3, deg17..18. delta_paid=0, closes=0, GRH whole.

Friction footer: crack36.py has no argv cell selector
(assert len(sys.argv)==1), so (13,8) ran via /tmp wrapper importing
its machinery verbatim, crack36.py unedited; root screen dominated
(176.3s of 178.2s, ~0.31M/s under contention vs 0.43-0.65M/s priced),
so (16,7) at 81.4M likely exceeds a contended 300s lane — re-price
before launching; kill applies to (13,8) only, remaining deferred
(16,7),(14,8),(15,8),(16,8) not killed; a hit would still owe iso
discharge (isoUsed=1), independence, saturation, Coleman, delta_class.
