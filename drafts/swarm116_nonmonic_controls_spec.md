# swarm116 — C19 non-monic a=2: 7 controls, exact construction/assertions

Date: 2026-12-21. Light audit/spec only: no script created or
executed, no git/Lean/GHA/CAS run by author; this file is the only
write. Expands §5 of `swarm116_c19_nonmonic_a2_spec.md` (itself from
`swarm112_c19_R2.md` §5) into implementable constructions. Where §5
left a parameter open (random seed, sample sizes), this sheet fixes
it and says so; everything else is inherited verbatim. H2 OPEN;
`delta_paid=0`, `closes=0`, `grh=1 isoUsed=1 kerDimUpper=7`.
No Magma (no licence).

## 0. Common conventions (all 7 controls)

- Coefficients low→high everywhere. `f` coeffs `[1]+[4]*37`
  (deg 37, `f=1+4y+…+4y^37`, t=19). Exact arithmetic over Q
  (`Fraction`) for every division/resultant assertion; modular
  arithmetic only inside the screens being tested.
- Root-screen primes, exact list (24, crack32 `ROOT_PRIMES`):
  `[5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97,101]`.
  Norm-screen primes, exact list (10, crack19 `SCREEN_PRIMES`):
  `[101,103,107,109,113,127,131,137,139,149]`. Overlap at 101 is
  intended. `2` is in neither (asserted in control 7).
- Coordinate map under test, for `U` of degree `m`, leading coeff
  `a`, `revU` = reversed coeff list:
  `beta(U,a) = (-1)^m * a * z^m * revU(z)` as an integer coeff list
  (shift `revU` by `m`, scale by `(-1)^m*a`), fed to
  `mumford_gap.Slice(19).coords_of_beta`, which returns
  `(local, kernel_or_None)` via `orbit_coords` local log + exported
  pairing/sigma solve. Note `z^m ≡ z` mod squares iff `m` odd, `≡1`
  iff `m` even, matching `Slice.beta_of_u`'s monic convention; do
  not "simplify" the shift away in code — the un-simplified form is
  what control 3 mutates.
- Raising functional: `gap(c) = c[4] XOR c[5]` (c5+c6 mod 2,
  0-based indices 4,5).
- Gating: **each lane runs all 7 controls in-slot, before its
  RESULT line**; a pass borrowed from the other lane does not count
  (K2c is per-lane). Any assertion failure ⇒ print
  `CONTROL <i> FAIL <witness values>`, exit nonzero, no RESULT
  quotable from that lane, cell rerun from zero after fix. On pass
  print one line per control: `CONTROL <i> PASS <key values below>`.
- Randomness (fixed here, §5 left it open): single
  `numpy.random.default_rng(20261221)` per lane (crack32 seed),
  consumed in control order 4a then 4b then 4c, so both lanes draw
  identical samples and a failure reproduces from the seed alone.

## 1. Planted scaled knowns (screens + exact + coords + disjointness)

Construction (exact coeff lists):

| name | u (monic) | U = 2u | m | v | expected kernel coords |
|---|---|---|---|---|---|
| D14 | `[1,-1,1,-1,1,-1,1]` (=Φ₁₄, crack19 `D14_U`) | `[2,-2,2,-2,2,-2,2]` | 6 | `[1,0,2,0,2]` | `[1,1,0,1,0,0]` |
| crack20 | `[-1,0,0,0,0,0,-1,1]` (=y⁷−y⁶−1) | `[-2,0,0,0,0,0,-2,2]` | 7 | `[-29,-24,-18,-14,-10,-8,-34]` | `[1,1,1,1,1,1]` |
| D0 | `[0,1]` (=y) | `[0,2]` (=2y) | 1 | `[1]` | `Slice(19).d0_coords` (export value, not hard-coded here) |

Assertions, for each of the three, in this order:

1. **Disjointness:** the enumeration filter rejects U: not
   (c₀≠0 and ≥1 lower coeff odd). D14/crack20 fail odd-present
   (all lower coeffs even); D0 fails both (c₀=0, no odd lower
   coeff). Controls therefore bypass enumeration and are injected
   directly into screen/exact/scoring entry points; assert the
   injection path is the same code the enumerated candidates take
   (same functions, no control-only branch).
2. **Root screen:** passes at **every** root prime individually
   (24 separate pass booleans asserted, not just the conjunction),
   with leading term `2·r^m mod p`.
3. **Norm screen:** QR-or-0 pass at **every** norm prime
   individually (10 booleans), batch determinant on coeffs scaled
   by `inv2 mod p` (lower coeffs ×inv2, leading coeff 1).
4. **Exact decision:** returns a `v'` with `deg v' < m` and exact
   remainder of `v'^2 − f` on division by `U` over Q equal to the
   zero polynomial. Do **not** assert `v' = ±v`: sign/factor
   ambiguity is legitimate; exact division is the assertion.
   (Sanity, also asserted: the tabulated `v` itself satisfies
   `U | v^2−f` over Q — for D0 this is `(1−f)/(2y)`, a Q-division,
   not a Z-division; an implementation dividing over Z will fail
   here and that failure is the control working.)
5. **Coords:** `coords_of_beta(beta(U,2))` kernel part equals the
   expected coords exactly (D0: equals `Slice(19).d0_coords`, and
   separately `coords_of_beta([0,-1])` gives the same kernel
   coords — beta(2y,2) = −4z ≡ −z mod squares), and
   `gap(coords) = 0`.

Print: the three coord vectors and `root_pass=24/24 norm_pass=10/10`
per control.

## 2. a-generality (formula not a=2-hardcoded)

Construction: `U3 = 3·Φ₁₄ = [3,-3,3,-3,3,-3,3]`, `a=3`, `m=6`,
`revU3 = U3` (palindromic), so
`beta(U3,3) = [0,0,0,0,0,0, 9,-9,9,-9,9,-9,9]`
(shift by 6, scale by (+1)·3 applied to coeffs already carrying
the factor 3). Assert the constructed beta list equals that
literal list before scoring — this pins both the shift and the
double occurrence of `a` (once inside U, once as the §3(d) factor).

Assertions: kernel coords of `beta(U3,3)` equal D14 coords
`[1,1,0,1,0,0]`; `gap = 0`; exact Q-division `U3 | v^2−f` for
`v=[1,0,2,0,2]`.

Explicitly **not** asserted: root/norm screen passage for U3. The
screens hard-code `a=2` (leading term `2·r^m`, inv2 rescale); a=3
is not searched, and running U3 through them would test a code
path that must never execute. If a future a=3 lane is authorised,
its screens need their own control, not this one stretched.

## 3. Mutations (the a-factor bug surface + f-mutation)

3a. **Dropped a-factor.** For each planted U in control 1, construct
`beta_mut(U) = (-1)^m * z^m * revU(z)` (identical construction to
§0 with the factor `a=2` omitted — nothing else changed). Assert:
`beta(U,2) = 2 * beta_mut(U)` coefficientwise (the mutation is
exactly the intended one), and kernel coords of `beta_mut`
differ from the correct coords for **≥1** of the three controls,
where `kernel=None` (outside ambient span) counts as differing
but must be printed as `None`, not silently coerced. Print all
three (correct, mutant) coord pairs. If all three agree, the
control fails: either coords are insensitive to the factor 2 at
C19 (then §3(d)'s warning is moot and must be re-derived, not
assumed) or the mutation was not actually applied.

3b. **f-mutation at Φ₁₁** (crack32 verbatim). Construction:
`u11 = [1]*11` (Φ₁₁), `w_mut = (f mod u11)` with `w_mut[1] += 2`
— i.e. `(f + 2y) mod Φ₁₁`, remainder taken before the `+2y`, in
that order. Assertions: `norm_in_algebra(w_mut, u11) == 13573979`
(exact integer) and `is_square_int(13573979) is None`
(mumford_gap convention: returns the root or `None`; nonsquare).
This pins the exact-norm stage against a known nonsquare; do not
assert anything about unmutated `f mod Φ₁₁` (Φ₁₁ is not a C19
known hit).

## 4. Screen vs brute / exact (random in-box U)

Sampling (fixed here): in-box means `U = 2y^m + Σ c_i y^i`,
`c_i ∈ {−2,…,2}`, `c₀≠0`, exactly `w` nonzero lower coeffs, ≥1
odd — drawn by: support = `{0} ∪ (w−1 positions sampled without
replacement from 1..m−1)`, assignment uniform from the
`4^w − 2^w` odd-present assignments (same generator the search
uses; if the generator cannot be sampled uniformly, draw uniform
from all `4^w` nonzero assignments and reject all-even, printing
the rejection count — the distribution claim is not asserted,
only in-box membership of every drawn U, which is asserted
per draw).

4a. **Root screen vs brute.** Cells `(m,w) ∈ {(13,6),(18,6),
(12,8),(5,4)}` (lane-A max, lane-A extreme, lane-B max, cell-C
max), 30 draws each, 120 total. Brute pass definition, exact:
for every root prime `p` and every `r ∈ 0..p−1`, NOT
(`U(r)≡0`, `U'(r)≢0`, `f(r)≢0`, `legendre(f(r),p)=−1` mod p),
with `U, U', f` evaluated directly from coeff lists (no sparse
support shortcut — that shortcut is part of what is being
tested). Assert screen verdict = brute verdict on all 120, and
print the brute pass count (expected small; a pass count of
120/120 or 0/120 with matching verdicts still passes the control
but must be printed, as it would mean the sample exercised only
one branch — main to judge, not auto-fail).

4b. **Batch determinant vs exact norm.** 25 draws at `(12,8)` and
25 at `(18,6)`. For `p ∈ {101,103}`: batch determinant on
inv2-scaled coeffs (control 1.3 construction) equals
`Norm(f mod U) mod p`, where the exact norm is computed over Z/Q
first and reduced mod p after. Assert all 100 equalities
individually. Also assert the exact identity behind the rescale:
`Norm_{Q[y]/(U)}(f) = Norm_{Q[y]/(u)}(f)` for `u=U/2` as
Fractions (both equal `Res(U,f)/2^37 = Res(u,f)`), on the same
50 draws — this is what licenses running the monic determinant
on scaled coeffs at all.

4c. **Norm identity + square equivalence (exact stage only).**
Same 50 draws as 4b (no new randomness). Assert as exact
Fractions/integers: `Norm(f mod U) == Res(U,f) / 2^37`, and
`is_square_Q(Norm) == (Res(U,f)*2 >= 0 and is_square_int(Res(U,f)*2) is not None)`,
where `is_square_Q` on a Fraction is numerator-and-denominator
both squares (denominator in lowest terms). The `>= 0` clause is
load-bearing: negative `Res(U,f)*2` must read nonsquare on both
sides. Resultants via exact integer arithmetic (sympy or own
Sylvester determinant), never via the batch screen.

## 5. Resultant identity (pins |Res(u,v)| = 2^m unit prediction)

Construction: D14 and crack20 `(u,v)` from control 1's table
(monic `u`, **not** `U=2u` — hit records carry `Res(u,v)` with
`u=U/2`; `Res(U,v) = 2^{deg v}·Res(u,v)` is a different number
and recording it is the bug this control exists to pre-empt).

Assertions, exact, for each: `Res(u,f) == Res(u,v)^2` (integers),
hence `Res(u,f)/4^m == Res(u,v)^2/4^m` as Fractions — i.e.
`N(δ) = Res(u,v)^2/4^m` under `δ=(−1)^m u(θ)`. Print `Res(u,v)`
and `m` for both. Explicitly **not** asserted:
`|Res(u,v)| = 2^m` for these two knowns — that equality is the
prediction for a *unit-only* representative (correcting R1's
`±2`), to be checked on any future a=2 hit against the K1a height
box; asserting it here would either fail spuriously or, worse,
be "fixed" by editing the identity. The control pins the
identity and the `u`-vs-`U` convention, nothing more.

## 6. Counts (generated = closed form; tested + deferred = total)

Sparse cells: for every dispatched `(m,w)` subcell, assert
generated count `== comb(m−1, w−1) * (4^w − 2^w)`, with the two
factors asserted separately where the generator exposes them
(support sets `comb(m−1,w−1)`; odd-present assignments
`4^w − 2^w`: w=1..8 → 2, 12, 56, 240, 992, 4032, 16256, 65280).
Dense cell C0 (`m=1..4`, c₀≠0, other `c_i ∈ {−2..2}` incl. 0,
≥1 odd): closed form `4·5^{m−1} − 2·3^{m−1}` (all c₀≠0 minus
all-even), asserting m=1..4 → 2, 14, 82, 446.

Cell/lane totals asserted as literals before enumeration starts:
A (deg13..18, w1..6) `= 79,488,304`; C0 `= 544`;
C (deg5..12, w1..4) `= 131,392`; B (deg5..12, w5..8)
`= 49,699,584`; lane B total `= 49,831,520`; dispatched total
`= 129,319,824`; strict A+B `= 129,187,888` (printed so the
C+C0 inclusion can never again be silent — swarm116 friction).
Per-degree subcell counts as tabulated in
`swarm116_c19_nonmonic_a2_spec.md` §2, asserted per degree, since
the degree is the deferral unit.

Accounting: per subcell and per lane, `tested + deferred ==
generated`, deferred subcells named with `(m,w)` and count in
RESULT; a subcell neither tested nor named deferred fails the
control even if the lane total happens to match (compensating
errors). `deferred=[]` is required for K2a; nonempty deferred is
K2b partial, never rounded up to a kill.

## 7. Base recomputation (span, functional, p=2 exclusion)

Construction: `sl = Slice(19)` fresh in-slot (export reloaded,
orbit families recomputed from `orbit_coords.orbit_families(19)`,
nothing imported from a previous lane's state). Base kernel
coords = `[sl.d0_coords] + sl.orbit_kernel + [D14 coords,
crack20 coords]`, the last two recomputed via control 1's
`beta(U,2)` path, not copied from the table (table values are
the assertion target, control 1.5).

Assertions:

1. `sl.ker_dim == 6`; export labels `grh=1, isoUsed=1,
   kerDimUpper=7` read from the export and printed (K0 tripwire:
   if iso discharge has landed and these changed, control 7 fails
   loudly and the spec is re-derived, per K0 — do not update the
   literals to make it pass).
2. `f2_rank(base_kernel) == 5` and `f2_rank(base_local) == 5`
   (local and kernel ranks agree; crack19 pattern).
3. `gap(c) == 0` for every base coord vector `c`.
4. Raising equivalence, exhaustive: for all 64 `c ∈ F₂⁶`,
   `f2_rank(base_kernel + [c]) == 6 ⟺ gap(c) == 1`. (Cheap,
   exact, and strictly stronger than spot-checking D14/crack20:
   it proves the functional cuts out exactly the known span
   inside the computed kernel.)
5. Exact divisions `u | v^2 − f` over Q for D14 and crack20
   tabulated `(u,v)` (remainder zero; same assertion as 1.4's
   sanity clause, repeated here because §5.7 names it — one
   implementation, called from both controls).
6. `2 ∉ ROOT_PRIMES`, `2 ∉ NORM_PRIMES`, and both prime lists
   equal the §0 literals exactly (order included; a reordered or
   extended list is a spec change, not an optimisation).

## 8. What passing does and does not buy

All 7 passing in both lanes makes the two RESULT lines quotable
and K2a/K2b decidable as worded in the parent spec §6. It buys
nothing else: span stays 5/6 unless a raising hit lands, and
even then `grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0`
until iso discharge. A control failure is not partial progress
(K2c): counts from a broken screen are discarded, not banked.

RESULT swarm116_nonmonic_controls_spec spec_only=1 dispatched=0 controls=7_each_lane_in_slot_before_RESULT C1=planted_2Phi14_2crack20_2y_root24_norm10_exactQdiv_coords_gap0_disjoint C2=a3_Phi14_beta_literal_coords_D14_screens_not_asserted C3a=dropped_a_factor_differs_ge1_of3 C3b=f_plus_2y_Phi11_norm13573979_nonsquare C4=root_vs_brute120_det_vs_exactnorm100_norm_eq_Res_over_2p37_square_iff_Res_times2 seed=20261221 C5=Res_u_f_eq_Res_u_v_sq_u_not_U_unit_pred_absRes_eq_2pm_not_asserted_on_knowns C6=per_mw_comb_4w_minus_2w_C0_4_5pm1_minus_2_3pm1_tested_plus_deferred_eq_total total=129319824 C7=rank5_local_eq_kernel_gap0_base_exhaustive64_raising_iff_gap1_p2_excluded_lists_literal grh=1 isoUsed=1 kerDimUpper=7 span=5/6 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: §5's controls are one-liners whose exact objects live
  in three other files (D14/crack20 `(u,v,coords)` in crack32,
  prime lists in crack32/crack19, beta convention in
  mumford_gap `Slice.beta_of_u`, mutation in crack32 self-tests);
  each had to be pinned to a literal before assertions could be
  exact. D0's coords are deliberately asserted against the export
  rather than transcribed — the export JSON is a single huge line
  and transcribing from it by eye is exactly how identifier
  errors enter.
- Guessed: seed `20261221` and sample sizes (120 root-brute, 50
  norm draws) are fixed here, not inherited — §5 said "random"
  with no parameters, which would have made a control failure
  irreproducible across lanes. Sizes mirror crack32's self-test
  scale (30/cell, 25 rows) extended to the a=2 extreme cells;
  brute cost at these sizes is negligible against the 300s cap,
  but that is judgement, no run exists. Whether mutant coords in
  3a differ via `None` or via a genuine second vector is unknown
  until run; the spec prints which.
- Rule that would help: every control in a dispatch spec must
  carry its literal input objects (coeff lists, prime lists,
  seed, sample size) or a file+symbol pointer to them, in the
  spec itself; measure: next spec's controls are implementable
  without opening a third file, checked at write time.
