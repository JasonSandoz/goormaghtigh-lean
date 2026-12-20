# Coleman p = 3 redesign — Branch B endgame disk

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean run, no git, no heavy CAS. Uncommitted until both
walls finished (Jason). Input: `drafts/coleman_c7_data_spec.md`
§8 fallback; consumed forms in
`drafts/wall2_coleman_bridge_draft.lean.txt`
(`AnnihilatorCert`, `ColemanLogCert`, `DiskSeriesCert`,
`ColemanBridgeCert`, `series_ne_zero`, assembly
`no_curve_sol_of_bridge`).

## 0. Headline: §8 as sketched is wrong in two places; corrected design

1. **`(y,x) = (2,90)` is not on `C_7`.** `90^2+90 = 8190 =
   2+...+2^12`; on `C_7`, `f_7(2) = 2+...+2^13 = 16382`. The
   point `(2,90)` is the `n = 13` Goormaghtigh solution, not a
   point of the `t = 7` curve. It is not in the endgame disk,
   not a verification point for `C_7`, and §8's
   `c1 = a0/(2·90+1) = a0/181` is void. (Also wrong in form:
   at a centre `(y0,x0)` the linear coefficient is
   `A(y0)/(2x0+1)`, `A = ∑ a_i y^i`, not `a0/(2x0+1)`; the
   `a0`-only form was special to the p = 2 centre `y0 = 0`.)
2. **The endgame disk mod 3 contains no known rational point**,
   for any `t ∈ {7,13,19}`. So unlike p = 2 (centre `(0,0)` is
   rational, `c0 = 0`, lead = `c1` unit), at p = 3 the series
   constant term `c0` is a genuine Coleman integral to a
   `Q_3`-point of the disk, and the lead condition is
   **`c0` a 3-adic unit for some annihilator row**. That is a
   finite gate to compute first (§4), not a formality. If it
   fails, §7 subdisk refinement is the continuation, not a
   different prime by default.
3. Everything else about p = 3 is favourable and tool-supported:
   good reduction, odd prime, odd-degree model, Sage BBK
   Coleman applies, disks identical for all three `t`, and the
   Lean assembly becomes *simpler* than p = 2 (one disk, one
   congruence). This design is therefore worth staffing as
   primary if the p = 2 route (Magma gate / formal-group log)
   stalls, per spec gate G2 — but only with the corrected
   lead condition.

## 1. Curve, model, basis, reduction mod 3 (all t ∈ {7,13,19})

- `C_t : x^2 + x = f_t(y)`, `f_t = y + ... + y^(2t-1)`,
  genus `g = t-1 ∈ {6,12,18}`, one point `∞`.
  Hyperelliptic model for Sage: `X^2 = g_t(y)`,
  `g_t = 4 f_t + 1`, `X = 2x+1`, degree `2t-1` odd, monic.
- Basis `ω_i = y^i dy/(2x+1) = y^i dy/X`, `i = 0..g-1`,
  as in the bridge draft. Sage's basis differentials are
  `y^i dy/(2X)`; **ours are exactly 2× Sage's**. Factor 2 is a
  3-adic unit so no valuation changes, but exports must state
  the factor or every log entry is off by 2 (kernel unchanged,
  `c0` scaled by 2 — lead gate unaffected, provenance wrong).
- Good reduction at 3: `gcd(g_t, g_t')` has degree 0 mod 3 and
  `resultant(g_t, g_t') ≡ 1 mod 3` for `t = 7,13,19`
  (sympy exact, this session; reproduce in export bundle).
  So `X^2 = g_t(y)` is a smooth model over `Z_3`, BBK
  hypotheses (odd p, good reduction, odd degree) all hold.
- Affine `F_3`-points, identical for the three `t`
  (exact enumeration, this session): `(y,x) ∈ {(0,0), (0,2),
  (2,1)}`; with `∞`, `#C_t(F_3) = 4`. Proof shape for Lean:
  `y=0 ⇒ f=0`; `y=1 ⇒ f = 2t-1 ≡ 1 mod 3` (all three `t ≡ 1
  mod 3`), and `x^2+x ∈ {0,2}` mod 3; `y=2 ⇒ f ≡ 2 mod 3`,
  `x ≡ 1` only. Elementary; no CAS needed in the proof.
- Endgame: `y % 36 = 20 ⇒ y ≡ 2 mod 9` (in particular mod 3),
  and the curve equation mod 3 then forces `x ≡ 1 mod 3`.
  So every Branch B endgame solution, every `t`, lies in the
  single residue disk `D_end` over `(y,x) ≡ (2,1) mod 3`.
  The other three disks need no series data at all — this is
  the structural simplification over p = 2 Exact-3, where two
  affine disks both occur. (Exact-3 is a p = 2 phenomenon;
  at p = 3 call this the endgame-disk bridge, not Exact-3.)

## 2. Disk centre, local parameter, series shape

- `(2,1)` mod 3: `∂/∂x (x^2+x-f_t) = 2x+1 ≡ 0`,
  `∂/∂y = -f_t'(2)`, and `f_t'(2) ≡ 1 mod 3` for
  `t = 7,13,19` (exact values mod 27: 25, 22, 19). So the
  point is smooth, **`v = x - 1` is a local parameter**
  (`y - 2` is not: `dy/dx = (2x+1)/f_t'(y) ≡ 0` at centre),
  and `ω_i = y^i dv / f_t'(y)` on the disk (from
  `(2x+1) dx = f_t'(y) dy`), regular with centre value
  `2^i / f_t'(2)`, a 3-adic unit times `2^i`.
- Centre `P* ∈ C(Q_3)`: take `x = 1` exactly and solve
  `f_t(y*) = 2` by Hensel (`f_t(2) - 2` has `v3 = 2,2,3` for
  `t = 7,13,19`; `f_t'(2)` a unit), giving `y* ≡ 2 mod 9`,
  `P* = (y*, 1)`, i.e. `(y*, X=3)` in Sage coordinates.
  `P*` is a `Q_3`-point, not rational; exports record `y*`
  to working precision as data with provenance.
- For a true annihilator `α = ∑ a_i ω_i` (`a ∈ Z_3^g`),
  `F_α(P) = ∫_∞^P α` vanishes at every rational point
  (given rank input, §3), and on `D_end`, in parameter `v`:
  `F_α = c0 + c1 v + c2 v^2 + ...` with
  `c0 = ∫_{(0,0)}^{P*} α` (using `F_α((0,0)) = 0`, since
  `[(0,0)-∞] = D0` is in the span `α` annihilates — for
  general `t`, `D0` plus the other supplied generators),
  `c1 = A(y*)/f_t'(y*)`, `A = ∑ a_i y^i`.
  Endgame points have `3 ∣ v` (`x ≡ 1 mod 3`).
- **Lead condition (consumed form): some exported row has
  `v3(c0) = 0`.** Then `F_α(P) ≡ c0 ≢ 0 mod 3` for every
  endgame `P`, contradiction with `F_α(P) = 0`. No zero-count,
  no Strassman, no known point in the disk needed. This is
  the exact analogue of the p = 2 `a0` odd gate, one
  coefficient earlier.
- Integer rows are reductions mod `3^prec` of true `Z_3`
  annihilators, exactly as spec §0.2 at p = 2; `c0, c1`
  exported are integer representatives mod `3^prec` of the
  true coefficients for the true row. Header honesty text
  from spec §0.2/§4 carries over verbatim with 2 ↦ 3.

## 3. Sage Coleman data to compute

Per `t`, in order; stop at any failed gate.

1. **Model/basis pinning.** `H : X^2 = g_t(y)` over
   `Q_3` at precision `prec + guard` (§5), basis conversion
   factor 2 recorded. Record Sage version; confirm installed
   version's `coleman_integrals_on_basis` supports genus
   `g ∈ {6,12,18}` at `p = 3` before planning around it
   (BBK is `p > 2` good-reduction hyperelliptic; Sage docs
   note endpoint restrictions — e.g. `S_to_Q` segfault warning
   for some input shapes — so endpoint choices below are
   deliberate, and the exact call used goes in the log).
2. **Log matrix.** Generators of `J(Q)` supplied by Wall 1
   (for `C_7`: `D0 = [(0,0)-∞]`, rank 1; for `C_13/C_19`:
   whatever generator set + rank bound Wall 1 imports —
   annihilator dimension needed is only `≥ 2`, i.e.
   `rank ≤ g - 2`, but rows must annihilate the *supplied*
   generators and C1 carries the span claim).
   Avoid the point at infinity as a Sage endpoint: compute
   `∫_{(0,-1)}^{(0,0)} ω_i = 2 L_i` (conjugate points,
   `[(0,-1)-∞] = -D0`), divide by 2 (3-adic unit, no
   precision loss). For other generators, affine endpoints
   in Mumford form; if a generator has no affine
   representative pair Sage accepts, that is a gate failure
   to log, not to work around silently.
   Primitivise each log row (scale by power of 3, record
   exponent) as in spec §2. Gate: `L ≢ 0 mod 3` after
   primitivisation (else generator/rank input wrong).
3. **Annihilator rows.** Kernel of the log matrix over
   `Z/3^prec`; export ≥ 2 rows, preferably a full basis of
   the annihilator lattice mod `3^prec` (dimension
   `g - rank`: 5 for `C_7`). Minor: named 2×2 minor with
   determinant **not divisible by 3** (independence mod 3,
   hence over `Z_3`) — replaces `minorDet_ne`.
   Orthogonality consumed form: `3^prec ∣ dot row gen` for
   every row/generator (spec §0.3 amendment, 2 ↦ 3); the
   bare `orthoBound` inequality is not consumed, drop it.
4. **Disk constant terms.** `c0` per row:
   `∫_{(0,0)}^{P*} α` via Sage Coleman integral between the
   affine `Q_3`-points `(0,0)` and `P* = (y*,1)`
   (`X`-coordinates `(0,1)` and `(y*,3)`), combined with the
   row coefficients; equivalently basis integrals
   `∫_{(0,0)}^{P*} ω_i` dotted with the row. Export `c0`
   (and `c1 = A(y*)/f_t'(y*)` for provenance; assembly
   consumes only `c0 mod 3`, §6).
   **Lead gate: some row `c0 ≢ 0 mod 3`.** Compute this at
   low precision first (mod 9 suffices to test the gate)
   before any high-precision run.
5. **Verification** (mirror spec §7): stability at
   `prec + guard`; rows annihilate mod `3^prec`; minor det
   prime to 3; known-point vanishing `F_α((0,-1)) ≡ 0`
   (equals `-∫_∞^{(0,0)} α`, a real test of rows+generator);
   independent Python verifier over the JSON (shapes, dots
   mod `3^prec`, minor, lead congruence). No `(2,90)` test —
   that point is not on the curve (§0.1).

Export JSON: spec §6 schema with `p: 3`, plus
`disk: {centre_mod3: [2,1], parameter: "v = x-1",
P_star: {x: 1, y_star_mod: ...}, fprime2_mod: ...}`,
`c0_per_row`, `lead_row`, `basis_factor_vs_sage: 2`.
Missing field = not data (agents.md provenance rule).

## 4. Precision

- Lead/minor/ortho gates need only mod 3 / mod `3^prec`
  consistency; the mathematical content is `v3(c0) = 0`.
  Precision is evidence quality, not correctness of the
  consumed congruence — but `c0 mod 3` must be *proved*
  correct by the computation, i.e. Sage's output precision
  (with its internal loss at small p, large genus) must
  exceed the digits exported. Record proved vs heuristic
  precision exactly as spec §5 R1 requires for Magma.
- Suggest `prec = 12` exported (mod `3^12`), compute at
  `3^20` internally, for `C_7`; scale guard digits with
  genus for `C_13/C_19` after a timing/precision-loss probe
  at `g = 12`. Kernel `decide` cost is trivial at these
  sizes (dots `≤ 18 · 3^24`).
- Risk: BBK Frobenius computation at `p = 3`, genus 18 is
  the expensive step (36×36 Monsky–Washnitzer matrix,
  precision loss growing with genus). Probe `g = 6` timing
  first, extrapolate, log; do not assume `C_19` runs because
  `C_7` did. One heavy CAS job at a time (agents.md).

## 5. Lean structure changes (consumed forms)

New file shape, e.g. `h2_coleman_p3_bridge.lean`, reusing
`CurveSol`, `entry`, `det2`, `dot`, `evalCoeffs` from the
p = 2 draft unchanged. Field-by-field mapping (agents.md
rule: superseding design includes mapping table):

| p = 2 draft field | p = 3 consumed form | Why |
|---|---|---|
| `Exact3Disk` (3 disks) | `Prime3Disk`: `infinity \| zeroZero \| zeroNegOne \| endgame` | `#C(F_3)=4`; only `endgame` carries data |
| `AnnihilatorCert.minorDet_ne` | `minorDet_not_dvd_three : ¬ 3 ∣ det2 rows minorCols` | independence over `Z_3`, finite congruence |
| `ColemanLogCert.ortho_check` (bound) | `ortho_mod : ∀ a ∈ rows, ∀ gen ∈ logMatrix, 3^prec ∣ dot a gen`, `prec_pos : 0 < prec` | spec §0.3: bound alone is theatre |
| `DiskSeriesCert.lead_spec` (odd `c0`, or `c0=0` + odd `c1`, all disks) | `lead_spec : ∃ r, r < rowCount ∧ ¬ 3 ∣ ((coeffs endgame).getD r []).getD 0 0` | §2 lead condition; other disks no data |
| `DiskSeriesCert.coeffs` all disks | coeffs only meaningful at `endgame`, `truncLen = 2`, `coeffs endgame r = [c0_r, c1_r]` | `c1` provenance; assembly uses `c0` |
| `seriesValue` at `s.y` | `seriesValue3` at `v = (s.x : ℤ) - 1` | local parameter is `x-1`, not `y` |
| C2 `series_tail_bounds`: `tail = y^2 * K` | `tail = 3 * K` for some `K : ℤ` | true tail: `c1 v + O(v^2)`, `3 ∣ v`, plus row/coeff approximation error divisible by `3^prec`, `prec ≥ 1`; `v^2 * K` form is false here as at p = 2 (spec §0.3) |
| C3 `diskOf_spec` (≠ infinity, parity of x) | `diskOf s = endgame ∧ s.x % 3 = 1 ∧ s.y % 9 = 2` | endgame disk identification; both congruences are elementary from `hmod` + equation mod 3, so this field should shrink to a proved lemma quickly — state it as a field only until that lemma lands, per-field OBLIGATIONS row either way |
| C1 `annihilator_vanishes` | same shape, `seriesValue3 ... = 0` | unchanged packaging of labelled theory |
| Layer B `series_ne_zero` (parity) | `series_ne_zero_mod3 : ¬ 3 ∣ c0 → 3 ∣ v → c0 + c1 * v + 3 * K ≠ 0` | one-line mod-3 argument; `omega` after `Int.mod` facts, or `ZMod 3` cast — main agent picks at check time |
| assembly `no_curve_sol_of_bridge` | same signature per `t ∈ {7,13,19}`, `rank + 2 ≤ g` | disk case split disappears: `diskOf_spec` gives the disk directly |

Assembly proof skeleton: obtain lead row `r`; C1 vanishing
at `r`; decompose `seriesValue3` as `c0 + c1 * v + 3 * K`
(evalCoeffs length-2 decomposition + C2 tail, absorbing
`c1 * v` via `3 ∣ v` into the `3 * K` term — note this
needs `3 ∣ (s.x : ℤ) - 1` from `s.x % 3 = 1`, cast care);
contradict `series_ne_zero_mod3`. Shorter than p = 2
assembly; no `Odd`, no parity of `y`, no infinity case.

Honesty constraints carried over: C1+C2 jointly assert
existence of true `Z_3` annihilators congruent to the rows
mod `3^prec` with the stated `c0` valuations; integer
`seriesValue3` is packaging of labelled theory (spec §4
option (ii)), header must say so. Per-field OBLIGATIONS
rows for C1, C2, C3 at creation. Minimal imports: same
list as p = 2 draft; `ZMod` only if Layer B uses it.

## 6. General t (Branch B, y % 36 = 20)

- Disks, centre, parameter, lead condition: identical for
  `t = 7, 13, 19` (§1–2; `f_t'(2) ≡ 1 mod 3` and
  `#C_t(F_3) = 4` verified per `t`, elementary proof via
  `t ≡ 1 mod 3` covers all three — state the lemma for
  `t % 3 = 1`, instantiate).
- What changes with `t`: genus `6/12/18`, annihilator
  dimension `g - rank` (need `rank ≤ g - 2`: `4/10/16`,
  Wall 1 input), log matrix size (`genCount = rank`
  supplied generators — for `C_13/C_19` these are not yet
  in repo; p = 3 data cannot start before Wall 1 generator
  import, same dependency as p = 2), Sage cost/precision
  loss (§4), `v3(f_t(2)-2) = 2/2/3` (centre `y*` closer to
  2 for `t = 19`; no design change).
- `C_7` first as pipeline test (rank 1, one generator,
  genus 6), then `C_13` (binds first, no height bound),
  then `C_19`, matching STATUS order. A `C_7` lead-gate
  failure does not predict `C_13/C_19` gates (different
  curves, different `c0` vectors); each gate is per-curve.

## 7. Risks and fallbacks

1. **Lead gate fails** (every annihilator row `c0 ≡ 0 mod 3`,
   i.e. the functional `α ↦ ∫_{(0,0)}^{P*} α` vanishes mod 3
   on the whole annihilator lattice). Continuation, in
   order: (a) subdisk refinement — centres `x = a`,
   `a ∈ {1,4,7}` mod 9, `P*_a = (y*_a, a)` Hensel
   `f_t(y*_a) = a^2+a`, parameter `x - a`, endgame points
   split by `x mod 9`; lead condition per subdisk
   `c0_a ≢ 0 mod 3` for some row (rows may differ per
   subdisk). Lean change: `coeffs` indexed by subdisk list
   with `diskOf_spec` giving `s.x % 9 = a`; assembly gains
   a 3-way case split. Iterate mod 27, 81, ... as needed;
   termination is Strassman finiteness in labelled-theory
   clothing — cap the depth in advance (suggest `3^4`) and
   log if exceeded. (b) If refinement stalls, p = 3 is
   demoted to cross-check (spec §7.6) and p = 2 routes
   R1/R2 become primary again. Decision is Jason's at gate
   G2, with gate values in hand.
2. **Sage endpoint/genus limits**: infinity avoided by
   design (§3.2); `P*` is a `Q_3`-point in a Weierstrass
   disk mod 3 (`X ≡ 0`), tiny-integral code paths for
   Weierstrass disks are exactly where implementations have
   restrictions. Probe with `C_7` at low precision first;
   record exact function calls that work. Fallback:
   Balakrishnan–Tuitman Magma package at p = 3 (supported
   prime, general curve) if access exists.
3. **Precision honesty**: exported `c0 mod 3` is only as
   good as Sage's proved precision at genus 18, p = 3.
   If precision is heuristic, the cert header and
   OBLIGATIONS rows say HEURISTIC, and C1 absorbs it as
   labelled theory — never silently upgraded.
4. **Rank/generator dependency**: p = 3 does not relax
   Wall 1. Rows annihilating supplied generators plus C1
   span claim is the same labelled content as p = 2; the
   gain is purely that the Coleman computation is
   tool-supported and the disk argument is one congruence.
5. **Basis factor 2 / sign conventions**: §1, §3.2;
   verifier checks `F_α((0,-1)) ≡ 0` catches sign/factor
   mixups that kernel checks cannot.

## 8. Gates

- G-p3-1: Sage probe `C_7`, low precision: log vector,
  annihilator basis, `c0` per row; lead gate value reported.
- G-p3-2: route decision (Jason): p = 3 primary vs p = 2
  R1/R2, with G-p3-1 numbers and p = 2 gate status.
- G-p3-3: full-precision export passes §3.5 verification;
  Lean instantiation checked serially by main agent;
  per-field OBLIGATIONS rows written at creation.

## Friction footer
- Slowed by: spec §8's fallback sketch contained a point not
  on the curve and a lead formula from the wrong centre;
  catching that required re-deriving the disk geometry
  (centre, parameter, `c0` vs `c1`) from scratch rather
  than redesigning around the sketch. Also no repo note on
  Sage availability/version, so §3 is conditional on a probe.
- Guessed: Sage endpoint behaviour for `P*` in a Weierstrass
  disk and genus-18 p = 3 precision loss — both flagged as
  probes/gates, none asserted. `f_t'(2) ≡ 1 mod 3` proof
  shape via `t ≡ 1 mod 3` stated, not formalised.
- Rule that would help: fallback sketches in specs must
  verify their named points lie on the curve and state the
  consumed lead condition in valuation form
  (`v_p(c_m) = ...` at a named centre/parameter) before a
  redesign brief is issued; a sketch with a wrong centre
  costs a full re-derivation downstream.
