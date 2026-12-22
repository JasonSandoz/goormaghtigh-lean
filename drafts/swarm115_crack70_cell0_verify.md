# swarm115 crack70 cell0 verify

Independent rerun 2026-12-21: `timeout 300 python3 -u drafts/crack70.py 0`
(no edit to crack70.py; no git/Lean/GHA).

Cell0 = C19 deg12 w9 coeffs -3..3, |3| present, (c0,c_top)=(-3,-3),
one of 36 exact (c0,c_top) cells partitioning box=1,619,566,080
(20x46,189,440 + 16x43,486,080); deferred cells 1..35 = 1,573,376,640.

Self-tests: partition36_exact=1 known_hits_survive=1 sparse_eq_brute=1
(elapsed 17.8s). Base: t=19 kerDim=6 base_span=5/6 gap=c5plusc6
isoUsed=1 kerDimUpper=7.

Progress: 55/165 tested=15,396,480 root_survivors=1,316;
110/165 tested=30,792,960 root_survivors=2,619;
165/165 tested=46,189,440 root_survivors=3,942.

Matches docstring result exactly on all counts
(tested/root/norm/exact/hits/raising/ramified); only wall time
differs: 197.7s rerun vs 147.5s recorded (contention, ~234k/s).

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 box=1619566080 partition_cells=36 executed_cell=0 c0=-3 c_top=-3 deferred_count=1573376640 tested=46189440 root_survivors=3942 norm_survivors=6 exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0 ramified_other=0 t19_span=5/6->5/6 kill_executed_cell_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Verdict: cell0 verified, NO HIT; kill applies to cell0 only.
C19 span stays 5/6, c5+c6=1 still missing; delta_paid=0 closes=0,
GRH labels whole, isoUsed=1. Deferred cells 1..35 untouched.

Friction footer: rerun wall time 197.7s vs 147.5s recorded under
contention (~234k/s net) — still fits timeout<=300 but with less
headroom than docstring rate implies; keep one cell/lane, dispatch
1..35 in parallel never serially, and budget ~200s/cell when
lanes contend. Any future hit still iso-gated (isoUsed=1,
kerDimUpper=7) plus saturation/Coleman/delta_class.
