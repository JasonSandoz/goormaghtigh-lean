# swarm112 — Step 0+1: torsion+ledger, C13 3-saturation R3 design

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS run by author;
this file is the only write. Executes Step 0+1 of
`swarm112_saturation_next.md` (A/B/C split and R3/R5 pricing from
`swarm110_saturation_pricing.md`, not re-derived). Sources read:
swarm112_saturation_next, swarm110_saturation_pricing,
`swarm103_orbit_cond2_integration.md`, `orbit_coords.py` header,
`mw_generators_rank_gt1.md` §4, `coleman_c13_row_plan.md` §§1–4,
`sage_logD0_t13.py`, `coleman_t13_p3_logD0_export.json` (fields
only). No Magma (no licence). H2 OPEN; `delta_paid=0`, `closes=0`.

## 0. Headline verdict: K-design kill (R3 as priced is dead)

**Do not run Step 2 as priced. Fall back to R5 at C13
(`sat3_C13=UNKNOWN`), and do not fan R3 out to t15/t18.**
Two independent reasons, either sufficient:

1. **Wrong lattice.** The priced test — elementary divisors of the
   Γ-log lattice against a normalised integral basis of the dual
   of `H^0(X,Ω¹)` — tests primitivity in the lattice `L` below.
   The implication to global 3-saturation needs primitivity in
   `Λ := log J(Q_3)`, the actual image lattice. `Λ = L` is not
   known, not implied by normalising `L`, and in general false
   (§3). A primitivity verdict against `L` therefore proves
   nothing about claim C, in either direction.
2. **Already inconclusive on existing data.** Conditional on the
   §2 normalisation pin, the exported D0 log already satisfies
   `log D0 ∈ 3L` (all 12 holomorphic valuations ≥ 1). Hence the
   two log vectors are linearly dependent mod 3 in `L/3L`
   regardless of the D5 log, the elementary divisors are
   divisible by 3, and the priced pilot's verdict is
   pre-determined: `inconclusive_local_index_div3`. Computing
   `log D5` to learn this buys nothing. If the §2 pin's finite
   preflight instead fails, the normalisation is unpinned and
   K-design fires directly. Both branches kill Step 2 as priced.

This is exactly swarm112's K-design criterion: the
integral-lattice normalisation cannot be pinned to a checkable
statement *that implies 3-saturation* within the design slot.
What can be pinned (§2) is `L`; what is needed (§3) is `Λ`, whose
determination is unpriced work (§5), not a D5 log.

## 1. Step 0 — torsion convention + saturation ledger

No CAS in this slot, and no export read pins `J(Q)_tors` at any
of the five slices. Per swarm112 Step 0 ceiling:

- **`tors: UNPINNED` at C13, t15, t18, t17, C19.** No escalation
  to a torsion computation project. All saturation statements
  below and in S1c text are in `J(Q)/tors` explicitly.
- Partial pins that *are* on record and may be quoted as such:
  `J[2](Q)=0` (odd-degree model, `orbit_coords.py` header), so
  any rational torsion is odd-order, `δ(tors)=0`, and a basis
  generator with nonzero δ-coords is non-torsion. At C13 both
  basis generators qualify (`D0=[1,1]`, `D5=[1,0]` in the computed
  kernel, swarm103 §1); D0 is also non-torsion via its nonzero
  Coleman log. This pins nothing about odd torsion itself.
- Two-prime reduction pinning remains available as the ≤1 CAS
  slot priced in swarm112 Step 0 if main wants it; it is **not**
  needed for the `J(Q)/tors` formulation and does not affect
  the §0 verdict (the log map kills torsion either way).

Ledger (basis-only Γ; A/B/C verbatim per swarm112 §1; the
swarm110 §5 sentence rides every row: "2-saturation via span-full
+ Selmer identification (GRH-labelled; iso status per slice);
3-saturation UNKNOWN (R5)"):

| slice | Γ basis (basis-only) | A rank / B 2-sat | C 3-sat |
|---|---|---|---|
| C13 | `{D0, D5}`, span 2/2, isoUsed=0 | free given Selmer-id (GRH + omitted `[269]`-labelled) | UNKNOWN (R5); R3-as-priced killed §0 |
| t15 | `{D0,D3,D6,D9,D15}`, span 5/5, isoUsed=0 | free given Selmer-id (GRH-labelled) | UNKNOWN (R5) |
| t18 | s=11 basis per enlarged artefact (names not re-derived here), span 11/11, isoUsed=0, independent verifier owed | free given Selmer-id (GRH-labelled) | UNKNOWN (R5) |
| t17 | span 5/5 in computed kernel, **isoUsed=2, upper 7** | not bought (ISO-GATED) | UNKNOWN; spend 0 until iso=0 |
| C19 | span 5/6, **isoUsed=1, upper 7** | not bought (gap 1 + iso) | UNKNOWN; spend 0 until closing gen + iso=0 |

S1c sentence for C13 (draft, for the S1c restatement lane):
"Γ := ⟨D0, D5⟩ basis-only (D5: `u=Φ₅`, `v=1`, family A,
`Φ₅ | v²−f₁₃` exact over Z); saturation stated in `J(Q)/tors`,
`tors: UNPINNED`; 2-saturation via span-full + Selmer
identification (GRH-labelled, omitted `[269]` debt standing);
3-saturation UNKNOWN (R5)."

## 2. What can be pinned: the lattice L (normalisation)

C13 curve (Branch B, t=13): `W² = g₁₃(y) = 4·R₂₆(y) − 3`,
`W = 2x+1`, genus `g=12`, degree 25, one point at infinity.
`D0 = [(0,1) − ∞]` in `(y,W)`; `D5 = Σ_{ζ⁵=1,ζ≠1} (ζ,1) − 4∞`
(Mumford `u=Φ₅(y)`, `v=1`; `deg u = 4 = φ(5) < g`, no Mumford
reduction owed).

Normalisation pin, conditional on one finite preflight:

- **Preflight P1 (finite, checkable, not run here):** `g₁₃ mod 3`
  separable (i.e. `gcd(g₁₃, g₁₃') = 1` in `F₃[y]`; leading
  coefficient `4 ≡ 1 mod 3` is a unit, degree stays 25). The
  exported S-disk data (`r ≡ 448697 mod 3¹²`, `g₁₃'(r) ≡ 7 mod 9`,
  simple root at `y≡2`) is consistent with but does not prove P1.
- **If P1 passes:** the model is smooth proper over `Z₃`
  (char ≠ 2), `ω_j = y^j dy/W`, `j=0..11`, are integral and reduce
  to the standard `F₃`-basis of `H^0(X_{F₃},Ω¹)` for an
  odd-degree hyperelliptic curve, hence form a `Z₃`-basis of
  `H^0(X_{Z₃},Ω¹)` by Nakayama. Define
  `L := Hom_{Z₃}(H^0(X_{Z₃},Ω¹), Z₃) ⊂ H^0(X_{Q₃},Ω¹)^*`,
  dual basis `e_j`. For `D ∈ J(Q₃)`, log coordinates in this
  basis are the Coleman integrals `⟨ω_j, log D⟩ = ∫_D ω_j`.
  The export's basis factors `2·4^{i+1−13}` are 3-adic units, so
  exported valuations are valuations in this normalisation.
- **Holomorphic coordinates only.** Entries `i=12..23` of the
  exported 24-vector pair with second-kind differentials; they
  depend on the divisor representative, are not coordinates of
  `log D ∈ H^0^*`, and must not enter any saturation test. (Their
  negative valuations, min −2, are the source of the export's
  `log_scaling_exponents:[-2]`; the holomorphic part needs no
  scaling.)
- **Existing data in this normalisation:**
  `log_valuations[0][0..11] = [2,2,2,1,1,2,1,1,4,2,2,1]`, all ≥ 1,
  so `log D0 ∈ 3L`, `log D0 ≡ 0 (mod 3L)`, conditional on P1 and
  on the export. This is reason 2 in §0. Note `w0 := log D0 / 3
  ∈ L` is primitive in `L` (some coordinates units, e.g. j=3);
  primitivity of `w0, w5` in `L` would prove nothing about
  claim C (§4).

## 3. What is needed: the lattice Λ, and why L ≠ Λ is the content

Exact statement that *would* imply claim C (hypotheses whole):

> Let `Λ := log J(Q₃) ⊂ H^0(X_{Q₃},Ω¹)^*` (Coleman/formal-group
> log, kernel = torsion). If the images of `log D0, log D5` in
> `Λ/3Λ` are `F₃`-linearly independent — equivalently
> `Γ/3Γ → Λ/3Λ` injective, equivalently no combo
> `a·D0 + b·D5`, `(a,b) ≢ (0,0) mod 3`, lies in
> `3J(Q₃) + tors` — then Γ is 3-saturated in `J(Q)/tors`:
> `v₃([J(Q)/tors : Γ]) = 0` whenever the index is finite
> (claim A hypotheses: span-full + Selmer identification,
> GRH/`[269]`-labelled at C13, unchanged by this file).
> Proof: if `3D = m₀D0 + m₅D5` in `J(Q)`, then
> `m₀ log D0 + m₅ log D5 = 3 log D ∈ 3Λ`, so independence in
> `Λ/3Λ` forces `3 | m₀, m₅`; then `D` differs from an element
> of Γ by 3-torsion, i.e. `D ∈ Γ` in `J(Q)/tors`. ∎

Why substituting `L` for `Λ` is invalid: assuming P1 (good
reduction at 3), `0 → J₁ → J(Q₃) → J(F₃) → 0` with `J₁` the
kernel of reduction, and formal-group log gives
`log J₁ = 3L` (isomorphism `Ĵ(3Z₃) ≅ 3L`; convergence needs
`1 > 1/(3−1)`, holds). Hence
`Λ/3L ≅ J(Q₃)/(J₁ + tors) ≅ J(F₃)/red(tors)`, a finite group
whose order is `#J(F₃)` up to torsion image, while
`[L : 3L] = 3¹²`. So `Λ` is a lattice between `3L` and
`(1/3^a)L` for some `a ≥ 0` determined by the 3-part of
`J(F₃)` and the extension class — **not** determined by the
normalisation of `L`, and `Λ = L` would require the coincidence
`#J(F₃)/|red(tors)| = 3¹²`. In particular `log J(Q)` is not
known to lie in `L`: a rational point whose reduction has order
divisible by 9 can a priori have `log D ∈ (1/3)L ∖ L`. The
priced test therefore has no valid implication: primitivity in
`L` does not imply primitivity in `Λ` (a combo could lie in
`3Λ ∖ 3L`), and non-primitivity in `L` — the actual situation,
`log D0 ∈ 3L` — does not imply non-primitivity in `Λ`
(`w0 = log D0/3` may or may not lie in `Λ`; deciding that *is*
deciding whether `D0 ∈ 3J(Q₃) + tors`).

## 4. Pre-registered verdict tokens (disposition)

- `sat3_C13=1`: **not reachable** by the priced pilot; requires
  the §3 Λ-test. Not claimed.
- `inconclusive_local_index_div3`: the guaranteed verdict of the
  priced L-test (§0 reason 2), known before any D5 computation.
  Recorded here so Step 2 is not run to rediscover it.
- `design_failed`: **the verdict of this slot** (K-design).
  R3 as priced (1 CAS slot, D5 log, prec ≤ 12, elementary
  divisors vs integral basis) is dead. Fall back to R5 at C13;
  no fan-out to t15/t18; re-pricing R3 in any form needs a
  fresh Jason/main decision with this file in hand.

Discipline carried for any future log work (not authorised here):
basis-only Γ={D0,D5}; torsion convention §1; never primitivise
or rescale per-generator logs without recording the scaling
exponent; holomorphic coordinates only for saturation; α₀-unit /
`c_e` Newton gate discipline (never j0) applies to annihilator
row selection in Coleman fusion, not to the log computation
itself, and must not be conflated with a saturation verdict.

## 5. What a corrected R3 would actually cost (for re-pricing only)

Local 3-divisibility test, equivalent to the §3 Λ-test: for the
four lines `(a,b) ∈ P¹(F₃)`, decide whether
`C = a·D0 + b·D5 ∈ 3J(Q₃) + tors`. Necessary reduction condition
`C̄ ∈ 3J(F₃) + J(F₃)[3^∞]`; if it passes, lift and check the
`J₁`-remainder via `log ∈ 9L`. Ingredients, none priced in
swarm112's envelope: (i) P1 + good-reduction/Néron pin;
(ii) `J(F₃)` arithmetic at genus 12 (Mumford over `F₃`,
3-division / group structure — no repo precedent, Sage Jacobian
over finite fields at this genus is unscoped); (iii) lifts of
3-divisors and their logs; (iv) `log D5` at p=3 (trace over the
`Φ₅` orbit; crack17-style precedent exists for orbit logs, prec
needed for the `9L` check is small but export precedent is
prec10, cap 12 stands). This is a scoping problem before it is
a CAS slot. Alternatives unchanged from swarm110 §4: R5 default
(0 slots, conditional Coleman rows), R2 dead, R4/Sel⁽³⁾
infeasible. Even `sat3_C13=1` would close no slice/leaf/Branch;
it retires one conditional in C13 Coleman fusion only.

RESULT swarm112_c13_R3_design step0=tors_UNPINNED_all5,state_in_J(Q)/tors,J[2](Q)=0,D0D5_nontorsion ledger=C13:{D0,D5}2/2,t15:5/5,t18:11/11_verifier_owed,t17:5/5_iso2,C19:5/6_iso1 A_B=free_given_selmer_id_at_spanfull_GRH_labelled C_3sat=UNKNOWN_R5_all step1=K-design_kill L_pinned_conditional_on_P1_separability_mod3 logD0_in_3L_hol_vals>=1 L_test_guaranteed_inconclusive_local_index_div3 Lambda=logJ(Q3)_ne_L_unpinned sat3_C13=UNKNOWN step2_DO_NOT_RUN_as_priced no_fanout_t15_t18 reprice_needs_fresh_decision magma=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: swarm110/112's R3 statement ("elementary divisors
  prime to 3 against a normalised integral basis of the dual of
  H⁰") conflates `L` with `Λ = log J(Q₃)`; the design slot had
  to separate them before any pin/kill verdict was meaningful,
  and the existing D0 export already decides the L-test, which
  neither pricing note had checked against the holomorphic
  valuations.
- Guessed: P1 (separability of `g₁₃ mod 3`) not run in this
  light slot — the kill is stated so both P1 outcomes kill
  Step 2 as priced; `log J₁ = 3L` and `Λ/3L ≅ J(F₃)/red(tors)`
  are standard good-reduction/formal-group facts stated with
  hypotheses, not repo-verified; t18/t17/C19 basis names not
  re-derived, ledger rows cite swarm112 §1 status verbatim.
- Rule that would help: any R3/local-primitivity brief must name
  the target lattice (`L` vs `Λ = log J(Q_p)`) and check the
  already-exported basis logs' valuations against it before
  pricing a pilot — a pilot whose verdict is pre-determined by
  existing data should be killed at brief stage, not in a
  design slot.
