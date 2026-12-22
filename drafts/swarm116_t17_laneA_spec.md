# swarm116 t17 Lane A — exact script adaptation spec (from crack33 shape)

Light read-only audit; this note only. No script created/executed,
no git/Lean/GHA. Source: `drafts/swarm116_t17_producer_next.md`
Lane A + `drafts/crack33.py` (C19, same box shape, EXIT:0 44.1s)
+ `drafts/crack30.py` (t17 base/hits). Implementer: copy crack33
to the next free crack number (≥102 at spec time; verify, don't
assume) and apply ONLY the deltas below. Everything not listed —
root screen primes 5..101, norm-QR 101..149, `assignments`
(base-6, vals −3..3∖0, some |c|=3 filter), `sparse_survivors`,
`verify_hit`, `TIME_BUDGET=270`, guarded-cell projection
`elapsed + 1.15*expect/rate` — is reused byte-identical.

## Box (unchanged from crack33, retargeted C19→t17)

Monic u, deg m=5..12, weight w∈{5,6} (w≤m), lower coeffs
−3..3, c0≠0, ≥1 coeff with |c|=3. Disjoint: |3| present vs
crack30 deg5..12 w5..8 coeffs −2..2; deg≤12 vs crack26/28/29
deg13..16 |3|; w≥5 vs crack20 sparse w≤4.

## Counts (exact, closed form C(m−1,w−1)·(6^w−4^w); assert in-script)

| m | w5 | w6 |
|---|---|---|
| 5 | 6,752 | — (w>m) |
| 6 | 33,760 | 42,560 |
| 7 | 101,280 | 255,360 |
| 8 | 236,320 | 893,760 |
| 9 | 472,640 | 2,383,360 |
| 10 | 850,752 | 5,362,560 |
| 11 | 1,417,920 | 10,725,120 |
| 12 | 2,228,160 | 19,662,720 |
| **cell** | **5,347,584** | **39,325,440** |

Total **44,673,024** (identical to crack33 — same box).
Keep crack33's asserts verbatim: `per_slice==44673024`,
`(w5,guarded)==(5347584,39325440)`, per-(m,w) `seen==box_count`.
Pricing: 89s at 0.5M/s planning rate, ~45s at crack33's realised
~1.0M/s, 165s even at 0.27M/s — inside 300s lane cap, no cap
raise. Cells: `[(17,5)]` core + `[(17,6)]` guarded; argv
`17 w` single-weight rerun (rename crack33's `19 6` strings).

## Scoring coords — the load-bearing delta (gap logic must go)

t17 computed-kernel span is already **5/5** (crack30), so
crack33's gap machinery is not just renamed, it is invalid:
`build_base`'s `all(gap(c)==0)`, the hit-branch
`assert (g==1)==(new_span==ker)`, and the ramified-square
`gap(kernel)==0` assert all break or mislead once an x4=1
vector is in the base. Replace, don't adapt:

- `SLICES = {17: dict(ker=5, span=5, iso=2, extras=[CRACK21,
  C30H1], calib=[CRACK21, C30H1, C30H2, C30NR])}`; delete
  `gap`/`gap_name` keys entirely (grep: zero `gap` refs left).
  - CRACK21 (crack33 constant, verbatim): coords [1,1,0,0,1].
  - C30H1 deg8 w6: u=[1,-1,-2,1,2,0,-1,0,1],
    v=[5,-4,-10,10,16,0,-8,-6], coords [1,1,1,1,0] (x4=1;
    this is the vector that closed 4/5→5/5).
  - C30H2 deg12 w8 (calib only): u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1],
    v=[-9,-6,-8,6,4,10,4,8,-4,-6,-10,-2], coords [1,0,1,1,1].
  - C30NR deg12 w8 (calib only): u=[2,2,1,1,1,0,-1,-1,0,1,0,0,1],
    v=[1,-2,-4,0,4,4,4,4,4,0,-4,-4], coords [1,1,1,0,1].
  - Delete D14/CRACK20/C25 constants (C19-only).
- `build_base`: assert `ker_dim==5`, `isoUsed==2`, **add**
  `kerDimUpper==7` assert (crack33 only printed it; at t17 the
  upper is the quotable number, never bare 5), each extra's
  `verify_hit` + coords equality, span
  `f2_rank(base_kernel)==f2_rank(base_local)==5`. Print
  `base_span=5/5_computed_kernel_only isoUsed=2 kerDimUpper=7`.
- Hit branch: `raising` is identically impossible in current
  coords — do not compute a gap. Assert `new_span==5`, record
  and print full `u+v+kernel_coords` plus `x4=kernel[3]` for
  every hit (banked hedge material; re-scorable only if iso
  discharge moves/enlarges kernel, true s possibly 7).
  `kernel=None` hits likewise printed in full, never dropped.
- Ramified-square branch: drop the gap assert; count as
  crack33 does and, if `kernel is not None`, print u+coords
  (a nonzero-coords square would be new information, not an
  assert failure to hide). Ramified-other: unchanged.
- Combined span line stays `5/5->5/5` by construction; label
  `t17_span_computed_kernel=5/5->5/5 isoUsed=2 kerDimUpper=7`.

## Self-tests (crack33 set, retargeted)

Calib hits (all four above) survive root+norm screens and
`verify_hit` — note C30H1/H2/NR coeffs are −2..2, outside the
|3| box; calibration only, same status as crack33's C25.
Sparse=brute on random in-box rows at (m,w)=(9,6),(12,5);
batch-det vs exact norm at p=101,103; mutation f_17+2y at
Phi_11 norm 683 nonsquare (already t17 — verbatim). Crack33's
friction trap (leftover `idx % 4`) does not recur: generator
is already base-6; still grep `% 4`/`4 **` outside the
`6**w-4**w` count terms before first run.

## Kill criterion (pre-registered, per producer_next)

`kill_lane_as_producer=1` iff **hits=0 over both executed
cells** — kills deg5..12 w5..6 some-|3| as t17 hedge producer,
nothing more: no claim on w≥7 |3|, |c|≥4, deg13..16, iso
(isoUsed=2/kerDimUpper=7 untouched), cond2, saturation,
delta_class. Any hit (all non-raising by construction) ⇒
kill=0, value = banked basis-redundancy/log-height hedge only.
Guarded w6 deferred ⇒ kill=0 with `deferred=[(17,6)]` named
and w5-only sub-kill stated separately; never silently dropped.
Missing RESULT = failure even at EXIT:0.

RESULT template (single line, fields mandatory):
`RESULT crackNN t17_deg5_12_w5_6_abs3_present=1 executed=[...]
deferred=[...] tested=N root_survivors=N norm_survivors=N
exact_norm_pass=N hits=N raising_hits=0_impossible_current_coords
ramified_square=N ramified_other=N
t17_span_computed_kernel=5/5->5/5 isoUsed=2 kerDimUpper=7
kill_lane_as_producer=0/1 GRH=1 delta_paid=0 closes=0` + `EXIT:0`.
Header docstring must carry: hedge-only value, Route B cap400
decision still owed and outranking this lane, disjointness,
counts, kill criterion — before any run, results appended after.

RESULT swarm116_t17_laneA_spec box=t17_deg5_12_w5_6_abs3_present total=44673024 w5=5347584 w6_guarded=39325440 base=D0+orbit+CRACK21[1,1,0,0,1]+C30H1[1,1,1,1,0] span=5/5_computed_kernel_only isoUsed=2 kerDimUpper=7 gap_logic=deleted_not_renamed raising_possible=0 kill=hits0_both_cells_only value=hedge_only GRH=1 delta_paid=0 closes=0 EXIT:0

Friction footer: the crack33→t17 retarget looks like a
one-constant slice swap but isn't — crack33's three gap asserts
encode a gap-1 slice, and t17 stopped being gap-1 at crack30,
so a naive copy either crashes in build_base or, worse, if
extras are trimmed to dodge the crash, silently re-scores
against the stale 4/5 base and could report a phantom
"raising" hit. Rule: when reusing a producer script across
slices, grep every assert that mentions the gap functional and
re-derive it from the target slice's current span/iso state —
span value is part of the script's interface, not metadata.
No script created/executed; no git/Lean/GHA; this note only.
