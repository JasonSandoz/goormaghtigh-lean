# Coleman C7 data spec — log matrix + annihilator rows (genus 6, rank 1)

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file only.
No Lean run, no git, no heavy CAS. Uncommitted until both walls
finished (Jason). Consumed forms: `drafts/wall2_coleman_bridge_draft.lean.txt`
(`AnnihilatorCert`, `ColemanLogCert`, `DiskSeriesCert`,
`ColemanBridgeCert`, layers A/B/C) and design
`drafts/wall2_coleman_bridge_design.md`.

## 0. Headline: three things that change the naive plan

1. **p = 2 is outside every off-the-shelf Coleman implementation.**
   Sage/BBK Coleman integration is for odd-degree hyperelliptic
   models at odd primes of good reduction (BBK10 algorithm is
   stated for `p > 2`); the Balakrishnan–Tuitman Magma package is
   the general-curve route but likewise must be checked for p = 2
   and for our singular plane model before assuming it runs.
   Sources in §9. So "run Magma Coleman at p = 2" is a research
   task with a go/no-go gate, not a command.
2. **Integer annihilator rows cannot exactly annihilate.**
   The annihilator space is a 5-dimensional `Q_2`-subspace of
   `Q_2^6` (kernel of pairing with the log vector `L`, §2); its
   intersection with `Q^6` is expected to be `{0}`. The Lean
   `rows : List (List ℤ)` must therefore be read as
   **reductions mod `2^prec` of true `Z_2` annihilator rows**,
   and the difference between the true series and the integer-row
   series is absorbed by the supplied `tail` function, with
   `series_tail_bounds` (amended, §4) controlling it. C1/C2
   jointly encode "a true annihilator congruent to this row
   mod `2^prec` exists"; the header of any instantiation must
   say exactly that, never "these rows annihilate J(Q)".
3. **The consumed tail form is false as stated; amend before
   instantiating.** Current C2: `tail d r s = (s.y)^2 * K`,
   `K : ℤ`. The true series (§3) has rational coefficients
   (e.g. `y^2` coefficient `-a0 + a1/2` on `zeroZero`), so the
   tail after `c0 + c1*y` is `y^2 * (half-integer)` in general,
   not `y^2 * ℤ`. Minimal amendment that Layer B still proves:
   `∃ K : ℤ, tail d r s = (s.y : ℤ) * K ∧ 2 ∣ K`, with
   `series_ne_zero` restated accordingly
   (`c0 = 0`, `c1` odd, `u` even nonzero, tail `= u*K`, `K` even
   ⇒ value `= u*(c1+K) ≠ 0`). Valuation check in §4. Likewise
   add `ortho_mod : ∀ a ∈ rows, ∀ gen ∈ logMatrix,
   2^prec ∣ dot a gen` to `ColemanLogCert`; the existing
   `ortho_check` bound alone is consistency theatre (any bound
   can be declared). `error_budget_forces_zero` is then not
   needed for orthogonality; keep it only if a future form
   needs forcing, else delete to avoid dead code.

## 1. Curve, model, basis, disks (pinned conventions)

- Curve `C_7 : x^2 + x = y + y^2 + ... + y^13`, genus `g = 6`,
  one point `∞` at infinity. Equivalent hyperelliptic model
  `X^2 = 4(y+...+y^13) + 1`, `X = 2x+1` (for tools that want
  `Y^2 = f`); note this model is singular mod 2, which is why
  odd-prime tools cannot simply be pointed at p = 2. The
  `x^2 + x = f(y)` model is smooth affine mod 2 (`∂/∂x = 1`);
  good reduction at 2 of the smooth projective model must be
  verified and recorded (gate G1, §8), not assumed.
- Differential basis, ordered, everywhere:
  `ω_i = y^i dy / (2x+1)`, `i = 0..5`. In `X`-model terms
  `ω_i = 2 y^i dy / X`; the factor 2 matters for integrality
  and for `c1` (§3), so exports must state which basis the
  numbers are in. This spec uses `ω_i` as above, matching the
  bridge draft header.
- Exact-3 disks at p = 2, `(y,x)` order: `infinity`,
  `zeroZero` centre `(0,0)`, `zeroNegOne` centre `(0,-1)`
  (draft lines 10–15; `ct_mod2_exact_three`). Endgame
  solutions (`y % 36 = 20`, `y > 2000`) land only in the two
  affine disks, local parameter `u = y`, `v2(y) ≥ 2`.
- Known rational points: `∞`, `(0,0)`, `(0,-1)`, and
  `(y,x) = (2,90)` (the `n = 13` solution, on `C_7` since
  `90^2+90 = 2+...+2^13`; not in an endgame disk mod 2 since
  `y = 2` reduces to the `zeroZero` disk — useful as a
  verification point, §7).

## 2. What to compute: one log vector, its kernel mod 2^prec

Rank input: `rank = 1`, supplied by Wall 1 (Selmer dim 1
spanned by `D0`, `drafts/wall1_c7_selmer_pipeline.md`); this
spec does not re-prove it. Generator candidate:
`D0 = [(0,0) - ∞] ∈ J(Q)`. Required facts, in order:

- (a) `D0` has infinite order, equivalently `L ≠ 0` below
  (a torsion class has zero Coleman log). If `L = 0` to all
  computed precision, stop: wrong generator or rank input.
- (b) `J(Q) ⊗ Q = Q·D0`. This is Wall 1's rank bound plus
  (a); labelled, consumed by C1. No Coleman computation
  substitutes for it.
- (c) Log vector `L = (L_0,...,L_5) ∈ Q_2^6`,
  `L_i = ∫_∞^{(0,0)} ω_i` (Coleman integral; sign convention
  pinned here — flipping it flips `L` and does not change the
  kernel, but exports must not mix conventions).
- (d) Annihilator lattice
  `A = {a ∈ Z_2^6 : a·L = 0}`, rank 5 (given (a),(b)).
  Export 2 rows minimum (draft `rows_card`), preferably a
  full 5-row basis of `A / 2^prec` so later disks/primes can
  reuse it; row selection criteria in §5.

Normalisation of `L` for export: compute `v2(L_i)` for all i,
scale `L` by the power of 2 making it primitive
(`min v2 = 0`, at least one entry odd); kernel unchanged.
Record the scaling exponent. `logMatrix` is then the single
row (`genCount = 1`) of representatives of primitive `L`
mod `2^prec` in `[0, 2^prec)`. This redefines the draft
comment "scaled by `2^prec`": `prec` is the modulus exponent,
not a multiplier. Amend the draft comment on instantiation.

## 3. Disk series: only c0, c1 are consumed; truncLen = 2

On each affine disk the centre is a known rational point, so
for a true annihilator `α` the series
`F_α(y) = ∫_{centre}^{(y,x(y))} ω_α` has `c0 = 0` exactly and
`c1 = α_0 / (2x(centre)+1) = ±α_0` (`+` on `zeroZero`,
`-` on `zeroNegOne`), since `ω_i`, `i ≥ 1`, vanish at `y = 0`.
Hence `lead_spec` reduces to: **some exported row has `a0`
odd**. That is the whole finite check; higher coefficients
are not consumed and must not be exported as integers
(they are rational: on `zeroZero`,
`∫ω_0 = y - y^2 + (4/3)y^3 - (5/2)y^4 + ...`,
`∫ω_1 = y^2/2 - (2/3)y^3 + y^4 - ...`, from
`1/(2x+1) = 1 - 2y + 4y^2 - 10y^3 + 26y^4 - ...`;
computed by exact rational series recursion, reproducible
in 20 lines of Python — include that script in the export
bundle, §6).

Export therefore: `truncLen = 2`,
`coeffs zeroZero r = [0, a0_r]`,
`coeffs zeroNegOne r = [0, -a0_r]`,
`coeffs infinity r = [0, 1]` **labelled formal placeholder**:
the draft quantifies `lead_spec`/`series_tail_bounds` over
all disks but `seriesValue` evaluates at `s.y`, meaningless
at infinity, and C3 excludes infinity for endgame solutions.
Cleaner: amend `DiskSeriesCert` to affine disks only.
Either way the placeholder must never be described as data.

Gate: if every row of `A mod 2` has `a0` even — equivalently
`L mod 2` is proportional to `e_0` after primitivisation —
the mod-2 Exact-3 route fails at `lead_spec` and §8 fallback
(odd prime) becomes primary. Compute `L mod 2` first, before
any high-precision work.

## 4. Precision and error budget (concrete numbers)

- Target `prec = 24` (modulus `2^24`), compute `L` to
  `2^32` internally (8 guard bits) and export mod `2^24`.
  Rationale: lead/minor checks need only mod 2; `prec = 24`
  makes accidental kernel membership (`a·L ≡ 0 mod 2^24`
  for a non-annihilator with small entries) negligible as
  evidence, keeps kernel-check dot products tiny
  (`|dot| ≤ 6·2^48`, trivial for `decide +kernel`), and
  leaves room for the division-by-`N` loss in §5 route R2
  (`v2(N)` bits) plus formal-log truncation.
- Rows: representatives in `[0, 2^24)` (or centred
  `(-2^23, 2^23]`, state which), `scale = 1`.
  `orthoBound := max_r |dot row_r logRow|` as computed;
  verifier additionally checks `2^24 ∣ dot` (§0.3).
- Minor: choose `minorCols` with `det2` **odd**, not merely
  nonzero (independence mod 2, hence over `Z_2`); export
  `minorDet` value. If no odd minor exists among exported
  rows, export more rows (full 5-row basis) before concluding.
- Tail budget (amended C2): true series minus integer-row
  series has coefficients divisible by `2^24` in the
  `α - a` part and rational coefficients with
  `v2(c_n) ≥ -v2(n)`-type denominators in the `n ≥ 2` part;
  at `v2(y) ≥ 2` every tail term has
  `v2 ≥ min(24 + 2, 2·v2(y) - 1) ≥ 3`, and `tail / y` is an
  even 2-adic integer. The Lean-facing statement
  `tail = y * K`, `2 ∣ K`, `K : ℤ` additionally needs the
  tail value at integer `y` to be a rational integer, not
  just 2-adic: it is, since `F_α(y)` for the true `α` is
  not a priori rational — **this is the one place the
  integer-valued `seriesValue` form is genuinely strained.**
  Honest fix options, in preference order:
  (i) restate C1/C2 over `Q_2`-valued series with valuation
  conclusions (`v2(F(y)) = v2(y)`), Layer B as valuation
  arithmetic — cleanest mathematically, more Lean work;
  (ii) keep integers but define `tail` to absorb everything
  and state C2 as the two properties Layer B consumes
  (`tail = y*K`, `2 ∣ K`) as part of the labelled field —
  acceptable only with header text saying C1+C2 together
  assert existence of the true annihilator and the valuation
  estimate, i.e. the integer form is a packaging of labelled
  theory, not finite data.
  Do not instantiate with the current `y^2 * K` form.

## 5. Computation routes for L, ranked

- **R1 (try first if Magma access exists): Balakrishnan–
  Tuitman Coleman package in Magma** (general curves, good
  reduction, precision bounds; §9). Gates before trusting:
  does it accept p = 2, our model (needs smooth model /
  integral bases input), genus 6, endpoints `∞`, `(0,0)`?
  Record Magma version, package commit, precision parameters,
  and whether output precision is proved or heuristic.
  A run at an odd prime (e.g. p = 3, §8) is still valuable
  as a cross-check of rank/generator/annihilator dimension,
  but does **not** produce mod-2 rows: annihilators depend
  on the prime.
- **R2 (no-Magma primary): formal-group logarithm via a
  multiple.** Steps: (1) compute `N = #J(F_2)` from point
  counts `#C(F_{2^k})`, `k ≤ 6` (finite-field counting,
  PARI/Sage/Magma or hand enumeration over `F_64` — small);
  (2) compute `D1 = N·D0` in Mumford representation over `Q`
  (Sage/Magma Jacobian arithmetic; Cantor algorithm —
  implementable in Python/PARI over `Z/2^k` if neither is
  available, genus 6 is small); (3) verify `D1` reduces to
  identity mod 2, so `D1 ∈ J(Q_2)_1`, the formal group;
  (4) compute `log(D1)` in the basis dual to `ω_i` via
  formal-group log series / tiny integrals from a divisor
  representation supported in residue disks, to `2^(32+v2(N))`;
  (5) `L = log(D1)/N`, primitivise, export mod `2^24`.
  Risks: step (4) is real implementation work (formal
  parameters on `J`, log series to genus-6 precision);
  budget it as a coding task with its own tests (§7), not
  a script. Precision loss `v2(N)` must be reported.
- **R3 (Sage):** `coleman_integrals_on_basis` exists for
  hyperelliptic curves over p-adic fields, but the BBK
  algorithm assumes odd p / odd-degree model; expect it to
  refuse or silently misbehave at p = 2 on the `X^2 = f`
  model. Use Sage for: Jacobian/Mumford arithmetic (R2
  step 2), point counts, odd-prime cross-check (p = 3),
  kernel/LLL over `Z/2^prec`. Not for p = 2 Coleman values
  unless a current Sage version documents p = 2 support —
  verify against installed version docs, record version.
- **R4 (PARI/gp):** no Coleman integration / genus > 1
  Jacobian logarithm found in PARI documentation search;
  do not plan around it. PARI is for: point counts / zeta
  over `F_2`, power-series arithmetic for R2 step (4),
  `Z/2^k` linear algebra, independent verification (§7).
  (PARI 2.15.4 is on this machine per STATUS; Sage/Magma
  availability unconfirmed — confirm before assigning.)
- **R5 (last resort):** implement Frobenius on
  Monsky–Washnitzer / rigid cohomology for this
  Artin–Schreier-type curve at p = 2. Research-scale;
  only if R1/R2 both fail and Jason re-scopes.

## 6. Export format (one JSON + scripts + log)

File `drafts/coleman_c7_data.json` (data, not Lean), plus
the generating script and raw tool log beside it. Required
fields; a missing field means the export is not data
(agents.md provenance rule):

```json
{
  "curve": "x^2+x = y+...+y^13", "t": 7, "g": 6, "p": 2,
  "basis": "omega_i = y^i dy/(2x+1), i=0..5",
  "generator": "D0 = [(0,0) - infinity]",
  "rank_input": {"rank": 1, "source": "Wall 1 Selmer pipeline, labelled"},
  "tool": {"name": "...", "version": "...", "route": "R1|R2|...",
           "parameters": "...", "precision_proved": true},
  "prec": 24, "guard_bits": 8,
  "log_vector_mod": [6 integers in [0,2^24)],
  "log_scaling_exponent": 0,
  "v2_log_entries": [6 integers or "inf"],
  "annihilator_rows": [[6 ints], "... 2 to 5 rows"],
  "minor_cols": [i, j], "minor_det": 0,
  "ortho_dots": [0], "ortho_bound": 0,
  "lead_row": 0,
  "series_coeffs": {"zeroZero": [[0, 0]], "zeroNegOne": [[0, 0]],
                    "infinity": "formal placeholder [0,1]"},
  "checks": {"...": "see section 7, each true/false with values"}
}
```

Lean instantiation (main agent, serialized check) is then
mechanical: `scale = 1`, `rows`, `minorCols`, `prec`,
`genCount = 1`, `logMatrix = [log_vector_mod]`,
`orthoBound`, `truncLen = 2`, coeffs as above; C1/C2/C3
remain labelled fields with the §0.2/§4 header honesty text.
Per-field OBLIGATIONS rows for C1, C2, C3 at creation
(agents.md rule), naming this export as provenance.

## 7. Verification tests (all must pass before Lean import)

1. `L mod 2 ≠ 0` after primitivisation; `D0` infinite order
   corroborated independently (e.g. canonical height > 0 or
   reduction order at an odd prime unbounded under multiples
   — state method).
2. Every row: `dot row logRow ≡ 0 mod 2^24`; rows mod 2
   linearly independent (rank of row matrix mod 2 = number
   of rows exported, or ≥ 2 with odd minor).
3. Lead gate: some row `a0` odd (§3). Minor det odd (§4).
4. Stability: recompute `L` at `prec + 8`; exported rows
   still annihilate mod `2^24`, and kernel mod `2^32`
   reduces to the same row space mod `2^24`.
5. Known-point vanishing: series for each row at the known
   point `(2,90)` in the `zeroZero` disk: `F_a(2)` computed
   from the tiny-integral series to `2^24` must be
   `≡ 0 mod 2^24` up to the `α - a` error — wait, `(2,90)`
   represents `[(2,90)-∞]`, not a multiple of `D0` a priori;
   the correct test is `F_α` vanishes at every known rational
   point iff its class is in `Q·D0`, which is (b). Use this
   as a consistency test of (b) + rows jointly, and report
   the value; a nonzero value falsifies rank/generator/rows,
   it does not get averaged away.
6. Cross-prime sanity (optional, cheap): Sage Coleman at
   p = 3 (§8) gives annihilator dimension 5 and a row with
   `a0` prime to 3; confirms pipeline conventions (basis,
   sign, generator) in a setting where tools are supported.
7. Independent verifier script (Python, exact integers,
   no CAS): reads JSON, rechecks shapes, dots mod `2^24`,
   minor det, lead parity, series coeff signs. This script
   is the artefact Lean `decide +kernel` fields mirror.

## 8. Fallback if no Magma / p = 2 route fails: odd prime redesign

Endgame `y % 36 = 20` gives `y ≡ 2 mod 3`, and mod 3 the
curve has affine points `(0,0), (0,2), (2,1)` (exact
enumeration; good reduction at 3 to verify — `gcd(g,g')`
deg 0 mod 3 for `g = 4f+1` by sympy). The endgame disk
mod 3 is `(y,x) ≡ (2,1)`, containing known point `(2,90)`.
So a p = 3 bridge variant needs: `L` at p = 3 via Sage
Coleman (supported: odd p, odd-degree model `X^2 = 4f+1`),
annihilator rows mod `3^prec`, lead condition
`c1 = a0/(2·90+1) = a0/181` a 3-adic unit iff `3 ∤ a0`,
local parameter `y - 2`, tail valuation at `v3(y-2) ≥ 2`
(since `y ≡ 20 mod 36 ⇒ y ≡ 2 mod 9`). This is a redesign
of `DiskSeriesCert`/C3 (disks, parameter, consumed
congruences), not a data swap — but every computation in it
is tool-supported today. Decision gate G2: if R1 refuses
p = 2 and R2 step (4) is not staffed, switch primary to
p = 3 and keep mod-2 Exact-3 as the combinatorial backup.
Gates: G1 good reduction at 2 + `L mod 2` lead gate;
G2 route selection R1/R2/p=3; G3 export passes §7.

## 9. Sources

- Balakrishnan–Bradshaw–Kedlaya, Explicit Coleman integration
  for hyperelliptic curves (Sage implementation, `p > 2`):
  https://arxiv.org/pdf/1004.4936
- Balakrishnan–Tuitman, Explicit Coleman integration for
  curves (Magma implementation, precision bounds):
  https://arxiv.org/pdf/1710.01673
- Sage hyperelliptic p-adic field / Coleman integrals docs:
  https://doc.sagemath.org/html/en/reference/arithmetic_curves/sage/schemes/hyperelliptic_curves/hyperelliptic_padic_field.html
- Sage Jacobian Mumford representation docs:
  https://doc.sagemath.org/html/en/reference/arithmetic_curves/sage/schemes/hyperelliptic_curves/jacobian_generic.html
- Chabauty–Coleman genus-3 experiments (Sage, odd p, odd
  model assumptions stated): https://par.nsf.gov/servlets/purl/10283232
- Repo: `drafts/wall2_coleman_bridge_draft.lean.txt`,
  `drafts/wall2_coleman_bridge_design.md`,
  `drafts/wall1_c7_selmer_pipeline.md`, STATUS.md.

## Friction footer
- Slowed by: the bridge draft's consumed forms look
  instantiable as-is, but three of them (integer rows,
  `y^2*K` tail, ortho bound without mod condition) are
  not honest finite data; discovering that required
  re-deriving the series coefficients and the annihilator
  lattice structure rather than reading a stated convention.
  Also: no repo note records Sage/Magma availability or
  versions on this machine, so route ranking is conditional.
- Guessed: good reduction at 2 of the smooth model, `ω_i`
  being a `Z_2`-basis of regular differentials (integrality
  of `L` up to the recorded scaling), BT package p = 2
  support — all flagged as gates, none asserted.
- Rule that would help: swarm briefs for data specs name
  the exact consumed Lean fields (structure + field names)
  and the installed CAS tools with versions, so the spec
  maps data to fields directly instead of reconstructing
  both sides; and any draft structure with labelled fields
  states in its header which fields are finite data vs
  packaging of theory.
