# R1.H2.R1.H2 exhaustive blocker synthesis (Wave 4, 7/8)

Date: 2026-12-19. No Lean run (per task). Sources audited:
`STATUS.md`, `OBLIGATIONS.md`, `dead_end.md`,
`drafts/h2_r1h2_assembly_v11_notes.md` + v11 structure,
`drafts/h2_alt_descent.md`, `drafts/h2_c13_pt_detector.md`,
`drafts/h2_c19_pt_detector.md`, `drafts/h2_c13_level4.md`,
`drafts/h2_c19_level4.md`, `drafts/h2_c13_kerpsi.md`,
`drafts/h2_c19_kerpsi.md`, `drafts/h2_c7_vanishes_design.md`,
`drafts/h2_c7_bridge_discharge.md`, wave-3 check logs.
Leaf OPEN. Nothing here discharges anything.

## 0. Verdict

**There is no known route to unconditional closure that is not
either dead-ended, proved insufficient by a consistency model, or
infeasible at quantified scale.** Exactly one partial route is
still GO and unexecuted: the C19 level-2 `T`-unit detector search
for mode (A) (§4.1) — and even success leaves mode (B) untouched.
Everything else remaining is one of two independent walls:

- **Wall 1 (mathematics, C13/C19 only):** existence of a
  good-pattern annihilator of the *full* `J(ℚ)`. This is
  GRH/`ker ψ = 0`-strength (C13) resp. `Cl_K[2] = 0`-strength
  (C19, where `ψ ≡ 0` makes the label exact). No feasible
  unconditional substitute is known; §3 lists every attempt and
  why it fails.
- **Wall 2 (formalisation, all three curves):** Coleman
  identification + Selmer/descent bridge in Lean. Mathlib has no
  Jacobian, Coleman integration, or 2-descent. C7's mathematics
  is unconditional (`bnfcertify = 1`, dim Sel = 1, rank 1), so C7
  is blocked *only* by Wall 2. C13/C19 are blocked by both walls
  independently: removing GRH would not close them in Lean, and
  formalising Coleman theory would not remove GRH.

Assembly v11 (12 fields) is, per wave-3 logs, checked clean
standard-3 conditional on `RemainingInputs`
(`h2_r1h2_assembly_v11_check_wave3.log`, no errors;
`h2_disk_weakened_check_wave3.log` likewise — the wave-2 omega
error in `dead_end.md` is superseded). STATUS/OBLIGATIONS still
describe v10/18 as current and are stale on this point; the
conditional theorem itself is in good shape. The blockers below
are entirely in *supplying* the 12 fields.

## 1. The 12 v11 fields, classified

Genuine core (v11 notes, confirmed): **3 vanishes fields (each
packaging identification + annihilation) + the C7 log pair**,
with annihilator data + weakened pattern as joint supplier
obligations. Jointness matters: the pattern fields alone are
satisfiable by the explicit `c ∈ U_F` (C13 `c mod 2 =
[1,0,…,0,1,1]`, C19 `c* = [1,0,1,1,0,1,0,…,0,1]`), but fixing
that explicit `c` would *strengthen* the vanishes field (some
other `c ∈ W` might work while `c* ∉ W`). The existential
package {coeff, pattern, vanishes} is the obligation; do not
"discharge" pattern fields by instantiation and report progress.

| # | Field | Class | Blocker |
|---|---|---|---|
| 1 | `c7_log_val4` | Coleman computation | Formal only. Explicit `L`, discharge path = exact-tsum `Lcert`, nine mod-16 obligations, affine chunk checked wave-3; ~1250–2000 lines total (cert design O2a–O2f). No GRH. |
| 2 | `c7_log_val_zero_add_five` | Coleman computation | Same as #1. |
| 3 | `c7_vanishes` | Identification + annihilation | Formal only. Annihilation math unconditional (dim Sel=1). Decomposed V1 (log `D₀` comps 0,4,5) / V2 (identification) / V3 (rank-one relation `∃n≠0, n•pt = m•D₀+T`, the Selmer bridge content). Saturation/generator/torsion inputs proved unnecessary. V1–V3 themselves need Jacobian/Coleman/descent theory absent from Mathlib. |
| 4–7 | `c13_ann_coeff`, `c13_ann_integral`, `c13_ann_c0_ne_zero`, `c13_ann_c0_val` | Pattern supplier (joint with #8) | GRH/`ker ψ=0` in provenance. Weakened pattern is just `c₀` odd + integrality (branch B `v₂(y)≥2`). Existence of such `c` in `Φ(Sel⁽²⁾)^⊥` is now unconditional (`Φ(Sel)=Φ(F)`, β=fu7 detector); existence in `W` is mode (ii), §2. |
| 8 | `c13_integral_vanishes_grh_ker_psi_eq_zero` | Identification + annihilation | **Both walls.** Identification: Coleman formula on affine disks (formal). Annihilation: `c ∈ W`, i.e. `e₀ ∉ W^⊥`; mode (i) extra Selmer class with `Φ(α)=e₀` **eliminated** by PT detector; mode (ii) saturation generator `ℓ(D)∈4ℤ₂¹²`, `ℓ(D)/4≡e₀` **open**, equivalent to Φ-injectivity failure, `ker ψ=0`-strength. |
| 9–11 | `c19_ann_coeff`, `c19_ann_c0_eq_one`, `c19_ann_integral` | Pattern supplier (joint with #12) | GRH/`Cl_K[2]=0` in provenance (`ψ≡0`, so `ker ψ = Cl_K[2]` exactly; label is sharp, not merely sufficient). |
| 12 | `c19_integral_vanishes_grh_ker_psi_eq_zero` | Identification + annihilation | **Both walls, strictly worse than C13.** Mode (A) level-2 extra MW class `Φ(extra)=e₀` **open** (fake-class detector proved blind; `T`-unit detector unexecuted, §4.1); mode (B) saturation generator **open** (same tower as C13 mode (ii)). |

Summary by class: GRH/`Cl_K[2]` — fields 4–12 jointly (the
annihilation halves of #8, #12); Coleman identification — the
identification halves of #3, #8, #12, plus computation fields
#1–2; Selmer bridge — V3 inside #3 (formal, math done), and
inside #8/#12 the descent formalism is labelled *in addition to*
the GRH content. No field is blocked by anything else: tail,
finite range, mod-4, closed-small, disk coefficients (weakened),
affine expansions are discharged/checked.

## 2. The two failure modes, precisely

For `W` = mod-2 annihilator lattice, good pattern ⟺ `e₀ ∉ W^⊥`,
`dim W^⊥ = rank`, `Φ(J(ℚ)/2) ⊆ W^⊥` with equality iff
`J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)` (Φ-injectivity on MW image).

- **Mode (i)/(A), level 2:** extra Selmer/MW class with
  `Φ(α) = e₀`. C13: **dead** — β = fu7 detector proves
  `Φ(Sel⁽²⁾) = Φ(F) ∌ e₀` unconditional modulo labelled Φ/local
  inputs. C19: **open** — PT detector with fake-Selmer test
  classes is identically trivial (`ψ ≡ 0` by reciprocity,
  `dim Sel = 6 + dim Cl_K[2]`); pattern dies iff `Φ(extra)` hits
  4 bad cosets among 4096, about which PT says nothing.
- **Mode (ii)/(B), saturation:** primitive `D ∈ J(ℚ)`,
  `ℓ(D) ∈ 4ℤ₂^g`, `ℓ(D)/4 ≡ e₀ (mod 2)`. Locally trivial at 2,
  invisible to every level-2 detector, both curves **open**.
  Level-4 analysis (both curves) proves known-point saturation
  (`⟨D₀,D₅⟩` / `⟨D₀,D₅,D₇⟩` 2- and 4-saturated in `J(ℚ₂)`) and
  Cassels–Tate on `F` (C13 forced ≡ 0; C19 rank 0 or 2) **cannot**
  exclude it: explicit consistency models satisfy all computed
  data (detector, `F`, CT matrix, known logs mod 8/32) with a bad
  generator present and all `c ∈ W` having `c₀ = 0`. A level-4
  detector is a dual-4-Selmer element: existence ⟺ statement to
  prove, search = 4-descent at genus 12/18, coefficient field at
  least `K(i)` (deg 50/74, Minkowski `6.04×10³¹` / `2.77×10⁶¹`),
  no fake-4-Selmer algebra or quartic Hilbert symbol available —
  and level 4 alone still misses level `2^k`, `k ≥ 3`. Full
  Φ-injectivity is the whole tower = a global `ker ψ`/rank
  statement.

## 3. Dead-end audit (nothing below may be retried as closure)

Grouped from `dead_end.md`, `h2_alt_descent.md` §4, kerpsi and
level-4 notes. Each entry: route — why dead.

**Class-group / `ker ψ` removal (Wall 1 direct):**
- Quotient bound `dim ker ψ ≤ dim Q_loc` — false inference
  (kernel vs codomain); `dim Sel = dim F + dim ker ψ`, no
  unconditional upper bound. Retracted everywhere.
- `bnfcertify` — C13 Minkowski `2.27×10¹⁴`, ETA ~3000 yr; C19
  `2.12×10²⁸`. Do not restart in any model/flag.
- Relation saturation / factor-base principality — C13: all
  prime ideals `p ≤ 10000` principal, genus part 0, unit index
  `m=1` or prime factors `>1009`; still missing generation bound
  (Minkowski vs GRH Bach/Grenié–Molteni, ratio `1.7×10⁹`). C19:
  640 relations, `F₂` rank 10/1296; `m=1` or `m≥103`. Relation
  data certifies χ trivial on small primes, never that no χ is
  detected only above the bound.
- Genus theory — genus part 0 both curves; no bound on general
  `Cl_K[2]` (C19 cubic counterexample in kerpsi note).
- Analytic `h/m`, Odlyzko, regulator bounds — orders of
  magnitude too weak; C19 would need residue precision `~10⁻²⁵`
  unconditional or false regulator lower bound. `ℓ`-saturation
  pushes `m` the wrong way.
- Threshold-only bounds `dim ker ψ ≤ 7/10` — even if proved, do
  not give the pattern (counterexample `W = {c∈U_F : c₀=0}` at
  any `k ≥ 1`). Rank bound alone likewise insufficient.
- PT/Greenberg–Wiles identities (C19) — `k − s ≤ 12` only; dual
  Selmer is same class-group type. CT gives parity only.
- Fake-Selmer PT detector (C19) — reciprocity blindness, §2.
- CT on `F`, known-point saturation, more MW generators —
  consistency models (§2); lower-bound/subgroup data cannot
  bound the quotient. Reconnaissance value only.
- Level-4 detector as feasible computation — dual 4-Selmer,
  `K(i)` scale, infinite tower (§2). Design recorded, not a
  dead end for the statement.

**Alternative descent / Chabauty variants (alt-descent §4):**
- Quadratic Chabauty — needs `r < g + ρ − 1` (itself
  GRH-conditional), finite-index MW (likely false for known
  span, parity ranks 3 and 4/6), `ρ=1` expected ⇒ no gain.
- Chabauty over number fields / twists / relative — rank and
  class group only worsen.
- MW sieve (odd-`p` or finite-index) — dead-ended; finite-index
  certification ⟺ exact rank, stronger than `ker ψ=0`.
- Selmer variety / Chabauty–Kim depth ≥2 — same dimension
  condition, no implementation at `g=12,18`, bad prime 2.
- Bilu–Hanrot–Tzanakis / primitive divisors / cyclotomic unit
  equation — fixed exponent, variable base; S-unit equation in
  degree 24/36 infeasible, no Lean path.
- Modular/Frey, odd-`ℓ`/isogeny descent, analytic rank/BSD —
  no perfect power, no rational isogeny expected
  (`Gal = S₃₇` certified C19), conductor huge.
- Multi-differential exact-3 — needs `dim Sel ≤ g−2`, i.e.
  `dim ker ψ ≤ 7/10`, itself unproved; and dimension alone
  doesn't force `e₀ ∉ W^⊥`.
- Independent points + fake Selmer ⇒ `rank < g` — inequalities
  point the wrong way (alt-descent §2). Finite-index absorption
  (C7 trick) promotes along known span only; rank ≥2/3 here.

**Earlier reductions (for completeness):** composite-`t`
pullback, Jacobian cyclotomic factorisation (irreducible),
`t=9` norm-only Thue, BHV as formalised (false, `Q=0`),
spectral `q=4`, `c5_mod3_sieve` order error, D₀-only annihilator
+ dimension count (degenerate `V_ann` mod 2 not excluded;
explicit D₀ examples are not full annihilators), PARI
`hyperellpadicfrobenius` on singular model, C7 Hilbert pairing
vs `{2,17}`, truncated-`L` / cubic-∞ series (wrong valuations),
C7 bridge shapes as written (sign/denominator/multiplicative/
perturbation/Minkowski-list errors — corrected forms recorded),
C7 `D₀` saturation chase (unnecessary), piecewise
`closed_small_B` (superseded by spectral cutoff), quoting
field-count drops as discharge.

## 4. Ranked remaining attacks, with costs

Costs are order-of-magnitude agent/compute effort; "payoff" is
what success actually buys toward unconditional closure.

### 4.1 C19 `T`-unit detector search for mode (A) — GO partial, only live math route
Implement ramified Hilbert pairing `H` on `K₂*/K₂*²` (dim 39)
by the C13 reciprocity method (basis + tame symbols, product-
formula validation mandatory — C13 analogue: 120 pairs, 0
failures), compute `λ₀ = Φ⁻¹(e₀)` and bad-coset targets, search
explicit `T`-unit ambient (units, ramified blocks, `π` at bad
primes, enlarged `T`) for β with local orthogonality at odd `p`
and `(λ₀,β)₂ = −1`. C13 precedent: detector was already a unit
(fu7), search 3.9 s once `H` existed; main cost is `H`
construction/validation at deg 37. **Cost:** days of agent work,
minutes–hours compute. **Payoff:** `e₀ ∉ Φ(Sel⁽²⁾)` (possibly
`Φ(Sel)=Φ(F)`) unconditional mod labelled inputs — kills mode
(A), parity with C13. **Does not** touch mode (B) or Wall 2.
Failure at a given bound is inconclusive, not a dead end;
escalation is larger relation bound / Magma S-unit machinery.
This is the only attack that can change the mathematical
status; run it first.

### 4.2 C7 log-pair discharge + vanishes decomposition wiring — GO, formal
Finish exact-tsum `Lcert` certificate (nine mod-16 obligations;
affine chunk checked wave-3, ∞-disk cert had wave-3 errors to
fix), wire V1/V2/V3 decomposition replacing `c7_vanishes`
one-for-one. **Cost:** ~1250–2000 lines total for log pair
(cert-design estimate), days. **Payoff:** fields #1–2 gone;
#3 reduced to three primitive, separately auditable labels
(computation / Coleman theory / Selmer). C7 surface minimal.
Does not remove V1–V3.

### 4.3 Selmer-bridge finite certs (C7 G1–G7 shrink) — GO, formal, diminishing
Corrected bridge shapes (additive vec2 identity, `eisP −12X³`,
restricted perturbation), Pratt primality, finite kernel certs
already checked; bridge discharge draft needs its wave-3
noncomputable-definition errors fixed before citing. **Cost:**
days. **Payoff:** shrinks labelled bridge to descent-description
+ class/unit completeness statements. The completeness content
(`bnfcertify=1` as a Lean-checkable certificate) has no current
format; Minkowski prime list (285405 ideals) is unusable as a
certificate. Diminishing returns vs 4.2.

### 4.4 Coleman identification formalisation — research-scale, Wall 2 core
Prove tiny-integral = disk series (elementary, partly done via
disk-coeffs), centre constants/sign (definitional), and the
remaining core: true Coleman integral on a residue disk equals
its series, `∫_∞^q ω = ω(log[q−∞])`. No Mathlib path; requires
building Jacobian + Coleman log (or a curve-specific Mumford/
Cantor Jacobian, which moves the label for the group part only
and still leaves log + descent). **Cost:** months-scale
formalisation project, not a swarm wave. **Payoff:** with 4.3/4.5,
closes C7 unconditionally in Lean; necessary but not sufficient
for C13/C19.

### 4.5 Descent/Selmer formalisation (2-descent description) — research-scale
Formalise `Sel⁽²⁾ ≅ {α ∈ K*/K*² : …}`, local conditions,
`δ : J(ℚ)/2 → Sel`, fake Selmer computation as Lean-checkable
certificates. **Cost:** months-scale, comparable to 4.4.
**Payoff:** V3 (C7) and the labelled descent inputs inside
#8/#12 become theorems; C13/C19 still GRH-blocked on Wall 1.

### 4.6 Level-4 detector search in explicit sub-ambient — NO-GO as closure, spec only
Search dual-4-Selmer candidates from units of `K`, `(1+i)`,
cyclotomic units in `K(i)` (deg 50/74). No quartic Hilbert
symbol implemented; ambient unknown exactly as `Cl_K[2]` is, in
a field with Minkowski bound `10¹⁷`–`10³³`× larger; failure
inconclusive; success at level 4 leaves levels `2^k, k≥3`.
**Cost:** weeks to build pairing, unbounded search. **Payoff:**
at most one level of mode (ii)/(B). Not recommended except as
exploratory research with eyes open.

### 4.7 New global input (targeted liftable-class bound, Prym/quotient descent, generation bound) — speculative
No formulation known: liftability is a `Sel⁽⁴⁾` condition, not
a condition in `K*/K*²`; `Gal=S₂₅/S₃₇`, `End⁰(J)=ℚ` expected
kill quotient/Prym hopes; unconditional generation bounds below
Minkowski scale do not exist in the literature (kerpsi §7).
**Cost:** unbounded research. **Payoff:** would break Wall 1.
This is the honest statement of what closure requires
mathematically, absent GRH.

### 4.8 Accept GRH-conditional closure as the deliverable — zero cost, not closure
v11 conditional on 12 fields is checked (wave-3). Restate
hypotheses minimally and honestly: C13 `ker ψ = 0` (mode (i)
already unconditional; only Φ-injectivity remains), C19
`Cl_K[2] = 0` (sharp), C7 V1–V3 + log pair. Per branch rules a
GRH-conditional result does not count as proving R1.H2.R1.H2
and must not be pushed/submitted as such; as a labelled theorem
it is complete and citable.

**Not ranked (dead, §3):** `bnfcertify`, relation/genus/analytic
`ker ψ` removal, QC, number-field Chabauty, MW sieve, Selmer
variety, BHT/unit equation, modular/Frey, odd-`ℓ` descent,
CT-on-`F`/saturation/generator hunts as closure (reconnaissance
only), multi-differential without `dim ker ψ` bound.

## 5. Bottom line for the coordinator

1. Run 4.1 (C19 detector) — the only unexecuted GO. Success
   equalises C13/C19 at "mode (B) only"; failure is
   inconclusive and escalates by relation bound, nothing else.
2. In parallel, 4.2 (C7 log pair + V1–V3 wiring) is the cheapest
   formal progress and finishes everything about C7 that is
   finishable without new theory.
3. After 4.1+4.2, the remaining surface is exactly: mode (B)
   Φ-injectivity (both curves, `ker ψ=0`/`Cl_K[2]=0`-strength,
   no feasible route), C19 mode (A) if 4.1 fails, and Wall 2
   Coleman/descent formalisation (research-scale). Further
   swarm waves on §3 routes will not change this; do not
   respawn them.
4. Update STATUS/OBLIGATIONS: v11/12 checked wave-3 supersedes
   v10/18; weakened-disk wave-2 error superseded; C13 label can
   be narrowed to Φ-injectivity/mode (ii) given the PT detector;
   C19 label is `Cl_K[2]=0` exactly (`ψ≡0`).
