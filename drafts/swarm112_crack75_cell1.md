# swarm112 crack75 cell1

Executed light only: `timeout 300 python3 -u drafts/crack75.py 1`
(no git/Lean/GHA, script unedited).

C19, deg15 w7, coeffs -3..3 with |3| present, exact
(c0,c_top) 36-cell partition of 791,446,656
(20x23,351,328 + 16x20,276,256). Executed subcell1
(c0,c_top)=(-3,-2) only; other 35 cells / 768,095,328
deferred, not killed. (Cell0 (-3,-3) previously killed
in crack75 docstring.)

Self-tests passed: partition_exact=1,
known_hits_survive=1, sparse_eq_brute=1.

RESULT crack75 c19_deg15_w7_abs3_present_subcell1_c0_ctop=(-3, -2) cell=791446656 partition=36cells_20x23351328_16x20276256 executed_count=23351328 deferred_cells=35 deferred_count=768095328 tested=23351328 root_survivors=2192 norm_survivors=2 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_subcell1_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=97.5s (shell exit 0)

No hits, so no u+v+coords. Kill applies exactly to
subcell1 (-3,-2) as producer of the missing C19
generator (c5+c6=1); span unchanged 5/6. Remaining
34 cells after cell0+cell1 (744,744,000) still open.
delta_paid=0 closes=0 grh=1.

Friction footer: script's printed friction footer and
docstring still name cell0 (-3,-3) as the executed cell
(stale for arg=1 runs); RESULT line itself correctly
reports subcell1 (-3,-2). Counts/asserts are generic
for |c0|=3 cells (7,776 rows/support, 23,351,328), so
cell1 ran unedited in 97.5s, well under the 300s cap;
note the 16 interior cells (neither endpoint |3|)
would trip the hardcoded 7,776 / 23,351,328 asserts
(6,752 rows/support there) if run unedited.
