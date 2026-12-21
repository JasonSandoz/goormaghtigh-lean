# LTS theory fields B1/B2/C1/C2 — next artefacts (swarm76 10/10)

Date: 2026-12-21. Scope: this file only. No Lean, git, heavy
CAS, or commit by author; nothing pushed/submitted.
Consolidates `drafts/c1_field_design.md`,
`drafts/c2_field_design.md`, `drafts/b2a_field_design.md`,
`drafts/b2b_b3_field_design.md`, `drafts/finish_lts.md`.
Where `finish_lts.md` (2026-12-21) says "C1/C2 designs owed",
that is stale against the two 2026-12-20 design sheets above:
the designs exist; no instance of any field below is
discharged wholesale, and transcription ≠ discharge
(finish_lts finish-order step 4).

**Naming warnings (load-bearing, not pedantry).**
(i) "B2" is two fields, B2a (rows = local conditions) and
B2b (fake-to-true dimension); B3 (`rank ≤ selmerDim`) is a
sibling permanent labelled field, not part of B2, but the
rank route is incomplete without it. (ii) "C2" is triple-
overloaded: here C2 = GateCert3 `vanishes` (Branch B, p=3,
t∈{7,13,19}); in the p=5 bridge spelling `series_tail_bounds`
is C2 and `annihilator_vanishes` is C1 (numbering swaps);
Stoll cond2 is neither — it is a checked finite F2 inclusion.
(iii) C1-slice and C2-slice overlap: C2 is the Branch-B
GateCert3 spelling/instantiation of the same slice-vanishing
mathematics C1 states generally. They must not be counted as
two independent debts at C7/C13/C19, nor discharged twice.

**Hold-R3 (applies to every field below).** R3 is the last
reduction slot, spent only on Jason's explicit approval;
leaves H1–H4 are kept exactly, H2 shrink to t≤19 is rejected,
no R3 re-cut without Jason (finish_lts state + step 1/5).
Consequences per field: designing, carrying, or discharging a
field in drafts/bridge leaves does **not** spend R3; the final
R3 pass (imports 16→10, header/credits, v4.34.1→v4.33.1 pin
check, axiom scratch, byte lint, duplication diff vs R1/R2)
happens once, at the end, on approval, and stops if H2 closes
first. No field may be weakened, shrunk, or inlined (spectral
stays a labelled OAI leaf, never inlined) to fit an R3 shape;
if a field cannot be carried honestly inside H1–H4 as kept,
that is a Jason decision, not a silent re-cut. Forbidden-token
/ single-self-contained-file discipline (no sorry/axiom/
native_decide/macro/syntax/elab/attribute, no double-quote)
is a property of the eventual leaf statement, checked in the
R3 pass — it does not license dropping provenance fields now.

## 0. Summary table

| Field | Exact statement shape (consumed form) | Discharge route | Dependency: Coleman / delta / cond2 | Hold-R3 constraint | Next single artefact |
|---|---|---|---|---|---|
| B1 | Ambient identification: `toTrue : computed → K(S,2)`; **weak** = injection with defect `δ_class` within named budget (`kerDimUpper + δ_class ≤ t−3`); **strong** = identification at `δ_total = 0`. Strength, `S`, budget are parameters, never existentials; no GRH in type. (Semantic shape only — see §1 caveat.) | Certify (`bnfcertify=1`) ⇒ strong, unconditional (C7/t6/t8, t4/t5 backed); quotient-certify / `δ_class^hi ≤ B` ⇒ weak only; GRH-computed class group ⇒ labelled OPEN. Route A + immunity dead; remaining delta routes R2 (gated), R4 (Jason), R6. | Coleman: consumed at **strong** strength by C1/C2 membership (S1a). Delta: **is** the delta debt; weak budget shared once with B2b-upper. Cond2: finite cond2 is evidence only once B1-strong + B2a-rows identify σ (S1a). | Carry strength+budget in leaf statement; do not spend R3 to inline ambient tables or shrink H2 to curves where B1 is already strong. | C7 B1-strong calibration instance record (§1.5). |
| B2a | `LocalRowsExact S M toTrue trueMap` with separate `rows_sound`, `rows_complete`, `omitted_complete`; **ker** (kernel exactness, rank route) vs **rows** (row/pairing identification, σ route) are different strengths/structures; `isoCount`, `S` parameters; abstract `trueMap`. | Dedekind correspondence + local Hilbert identification (theory formalisation, incl. own v=2 / index-prime argument); iso-row replacement per curve; [269] justification or `S` enlargement at C13. Certify alone does **not** discharge B2a. | Coleman: via S1a (B2a-rows + B1-strong) into C1/C2 membership. Delta: none directly (sibling to B1; GRH is a property of the discharge ambient). Cond2: cond2 rows/pairings are exactly what B2a-rows identifies; cond2 PASS without B2a-rows is finite data only. | Iso/[269] flags travel in-statement (`kerDimUpper`, never bare `kerDim`); R3 pass must not strip them for byte count. | C7 B2a-rows writeup scoped to exported primes (§2.5). |
| B2b (+B3 sibling) | **Upper** (consumed): `FakeToTrueUpper`: `selmerDim ≤ fakeDimUpper + kerPsiBound`, budget explicit vs honest `B = threshold − kerDimUpper`. **Exact** only where exact dim consumed: `selmerDim = fakeDim + kerPsiDim`, normalisation N0–N6 + ψ source pinned. B3: `rank + torsionDim ≤ selmerDim`, `torsionDim` named, `rank` never defined from `selmerDim`. | B2b: certified `Cl_S(K)[2]=0` ⇒ exact at `kerPsiDim=0` modulo B1/B2a (C7/t6/t8); quotient certify ⇒ upper; `δ_class^hi ≤ B` ⇒ upper jointly with B1-weak; explicit `Cl_S[2]` reps ⇒ exact for enlarged ambient. B3: **no discharge route** (no Mathlib genus≥2 Jacobian/descent at pin) — labelled permanently on current knowledge. | Coleman: none (rank route is the alternative to Coleman closure; B2b discharge de-conditions neither σ nor C1/C2). Delta: `kerPsiDim = δ_class` modulo B1/B2a (ψ=0 by reciprocity) — one shared budget with B1-weak, never double-counted. Cond2: none; cond1=1/σ gates are S1a content, not a Selmer-dimension proof. | B3 carried labelled in every rank leaf inside H1–H4 as kept; never `decide`-filled (`1 ≤ 1` at C7 is arithmetic, not descent) to save R3 space. | Rank-bound leaf statement carrying B1-weak + B2a-ker + B2b-upper + B3 with the shared δ budget stated once (§3.5). |
| C1 | `AnnihilatorVanishes t p prec alpha slice value` with separate `exact_lift`, `membership`, `value_id`, `vanishes : ∀ s, slice s → value s = 0`. **Slice** (consumed) vs **global** (`α ∈ Ann`) strengths; `t/p/prec`/slice/disk set/row identity parameters; abstract Coleman data; no GRH/B1/B2a in type. Bare `vanishes` projection is not C1. | Stoll fused field `annihilator_vanishes_of_stoll` (slice; preferred, only route consuming existing data); Route B finite-index log matrix (global, per logged failure only, no Magma); GateCert3 writeup C7→C13 after Obligation-0 proxy pin. No immunity weakening. | Coleman: **is** the Coleman vanishing debt. Delta: membership consumes B1-strong + B2a-rows by name; B1-weak/δ slack never de-conditions a σ row. Cond2: finite cond1/cond2 kernel-basis checks are inputs to the Stoll discharge (V0 inclusion first), never a substitute: cond2 PASS ⇏ vanishes. | Provenance fields stay separate in the leaf; R3 must not collapse them into header prose or a bare `vanishes` to fit. C2/C3 (shape/disk) status named in every C1 claim; Coleman sizes unmeasured until one promotion lands. | t8 promotion steps 3–5 as the first fused C1-slice instance (§4.5). |
| C2 (GateCert3 vanishes) | `StollVanishes3 t cond2Tag J i D0 colemanValue pairLog` with upstream-only fields `alpha_annihilates_D0`, `pairing_add`, `pairing_zsmul`, `value_eq_pairing`, `saturation_of_stoll`; `vanishes` is **proved in-file** from them, never a field. **Slice** only; C2-Ann explicitly not claimed/needed. `cond2Tag` parameter (`im_eq_pi2Gamma` C7 / `q_computed` C13,C19); abstract `J/i/D0/pairLog`; no GRH/B1/B2a in type. | Obligation 0 first (full 2g row + value pin, recommended `ℚ_[3]`/`ℤ_[3]` restatement), then per curve C7→C13→C19: V1 exact-lift writeup, S1a/S1b/S1c writeup, serialized Lean consumption (main only). C19 additionally blocked on `ortho_mod_ok=false` re-export / pivot argument. | Coleman: Branch-B slice vanishing; shape (C1 in this spelling) separately owed — C2 alone closes no curve. Delta: S1a consumes B1-strong + B2a-rows; C13/C19 GRH-conditional ambient travels in-sentence. Cond2: finite halves checked (`cond1_*`, `cond2_*`, verifier ok=1, V0 done) and cited by theorem name in the discharge header — evidence, not fields, not discharge. | No placeholder `qSet`/`Y` at C7, no tag-stripping in R3 copy; a C7-shaped instance must never be read at C13 strength after R3 compression. | Obligation-0 decision record in OBLIGATIONS.md (§5.5). |

## 1. B1 — ambient identification (computed ambient = true `K(S,2)`)

### 1.1 Exact statement shape
Caveat first: the brief's source set contains no B1 design
sheet (`theory_fields_b1_design.md` is cited by B2a/B2b but
was not in scope), so the shape below is the semantic shape
fixed by cross-references in the four design sheets, **not**
a quoted Lean structure. Do not transcribe a B1 structure
from this section; instantiate from the B1 sheet or supersede
it in writing. Fixed points from the sources: B1's target is
the true ambient `K(S,2)`; `toTrue : computed → trueAmbient`
is B1's injection, and B1 (not B2a) asserts its injectivity
and defect bound (b2a §2.5); two strengths, named per use —
**B1-weak**: defect `δ_class` bounded by a named budget,
consumed as `kerDimUpper + δ_class ≤ t − 3` jointly with
B2b-upper (b2b §2.5, honest slack `B = threshold −
kerDimUpper`, b2b §2.2); **B1-strong**: identification at
`δ_total = 0`, consumed by σ/Stoll (S1a) and hence C1/C2
membership (c1 §1.2, c2 §1.2). `S` and budget are parameters,
not existentials (an `∃ budget` field closes at any budget);
enlarging `S` is a new instance (b2a §1.3, citing B1 §2.4);
no GRH in the type — GRH is a property of a discharge
(uncertified class/unit data behind the ambient); abstract
true data, finite tables never define it. Immunity-style
weakening is dead: immunity ⟺ `δ_class = 0` modulo B1/B2a
(b2b §0/§4), so there is no cheaper B1 field to design.

### 1.2 Discharge route
Certified class/unit data (`bnfcertify = 1`) discharges
B1-strong unconditionally at C7/t6/t8 (+ t4/t5 certify-backed)
(b2a §3.4, b2b §3.1). Quotient certify or any
`δ_class^hi ≤ B` bound discharges B1-weak only (jointly with
B2b-upper; GS-sourced bounds carry unproved 2-tower
finiteness in the same sentence, conditional-permanent,
b2b §3.3). Computed trivial class group under uncertified
`bnfinit` is GRH-conditional: B1 stays OPEN with the GRH
label in-sentence (b2b §3.5; current state C13/C19/t10–t18,
t9 computed clgp [2]). `δ_unit` sweep is done
(`dunit_hi = 0`, C13/C19/t9–t18); `δ_class` is unbounded
everywhere, σ needs `δ_class = 0`, rank needs
`δ_class^hi ≤ slack` (tightest t9/t12, slack 2) (finish_lts).
Route A (reciprocity forces shave = 0) and immunity are dead;
remaining delta routes R2 (gated), R4 (Jason decision), R6 —
longer certify caps are Jason machine-commitment decisions,
never silently extended (C13 EXIT:124 @3600s, t9–t12 @900s
stand).

### 1.3 Dependency (Coleman / delta / cond2)
Coleman: upstream of C1/C2 — membership (S1a σ identification)
consumes B1-strong + B2a-rows by name; a Stage-1/halving
annihilator stated without its B1/B2a strength is not
`annihilator_vanishes` (c1 §1.2). Delta: B1 **is** the delta
debt; the weak budget is one budget shared with B2b-upper
(`kerPsiDim = δ_class` modulo B1/B2a), stated once per leaf.
Cond2: checked cond1/cond2 finite layer (bridge 69 theorems)
identifies nothing true until B1-strong + B2a-rows land;
ambient-shrinkage is the dangerous direction for Route-A
robustness (exported kernel ⊇ true Selmer must be stated,
c1 §2.4).

### 1.4 Hold-R3 constraint
Leaf carries strength (weak/strong), `S`, and budget in its
statement inside H1–H4 as kept; R3 is not spent to inline
ambient/class tables, and H2 is not shrunk to the
certify-backed curves to make B1 look discharged. GRH label
travels in the statement if `δ_class` stands (finish_lts
step 4).

### 1.5 Next single artefact
**C7 B1-strong calibration instance record**: one sheet
instantiating B1 at C7 only (unconditional, `bnfcertify=1`,
`S_fin = [2, 3, 17, 30337082355658157]`, ambientDim 18,
normalisation verbatim from the C7 export), naming exactly
which fields the C7 calibration leaf carries and which it
does not — the template every GRH curve's B1-weak instance
is then diffed against. This is finish_lts step 2's first
closed-curve calibration, B1 slice only; it measures
statement size without claiming any GRH curve.

## 2. B2a — exported rows = true local conditions

### 2.1 Exact statement shape
`LocalRowsExact (S : Finset (Ideal (𝓞 K))) (computed
trueAmbient localTarget) (M : computed →ₗ[ZMod 2] (Fin
localRows → ZMod 2)) (toTrue) (trueMap : trueAmbient →ₗ[ZMod
2] localTarget)` with three separate fields: `rows_sound`
(`trueMap (toTrue x) = 0 → M x = 0`), `rows_complete`
(`M x = 0 → trueMap (toTrue x) = 0`), `omitted_complete`
(no further true condition at `v ∉ S`). Two strengths:
**B2a-ker** (above; rank route, with B1-weak + B2b + B3) and
**B2a-rows** (separate structure: rows factor through true
local maps via named target identifications, exported
Gram/pairing = Hilbert-symbol pairing; σ route via S1a).
Ker does not imply rows (same kernel, different pairings).
Where `isoCount > 0`, `rows_sound` for full `M` is **not**
available: honest instance drops the algebraic completion
rows, consumer quotes `kerDimUpper` (C19: 1 row, upper 7
never bare 6; t16: 2 rows, upper 5 vs 13; t17: 2 rows, upper
7 vs 14). `omitted_complete` at C13 carries the [269] debt
(269 divides poly disc, not field disc) as a named missing
instance, never a strippable comment. `isoUsed = 0` (t10/t11)
is not a discharge. No GRH/B1 in type; abstract `trueMap`.

### 2.2 Discharge route
(1) Dedekind correspondence + local Hilbert identification:
at primes not dividing the index, exported residue conditions
are the true local conditions; Hilbert identification gives
B2a-rows. Theory formalisation, not CAS; index-dividing
primes and v=2 rows (where all iso rows sit) need their own
per-curve local argument. (2) Iso-row replacement with proved
true rows (point/witness), `isoCount → 0`, per curve — until
then iso gate blocks quoting cond2 at C19/t16/t17 beyond
finite data. (3) [269]: justify under the 269 rule or enlarge
`S` (new B1+B2a instance pair). Certify curves: B1-strong
discharged there removes the ambient half only; B2a-rows
pairing identification remains THEORY-BRIDGE until route (1).
Not discharges: finite `ker M` checks, verifier/mutation PASS,
Gram calibration on representatives, maximal-isotropy counts,
iso-completion itself, neighbour instances, B1 discharge.

### 2.3 Dependency (Coleman / delta / cond2)
Coleman: upstream via S1a — C1 membership and C2 cond1
identification consume B2a-rows + B1-strong by name; iso
curves C19/t16/t17 additionally ALGEBRAIC-B2a-flagged until
iso rows are replaced (c1 §2.4). Delta: no direct delta
content; GRH-conditionality is a property of the ambient
behind the discharge, recorded per curve. Cond2: the cond2
matrices/pairings are built from these rows, so cond2 PASS
at iso/GRH curves is finite data modulo GRH + ALGEBRAIC-B2a
+ B2a/S1a identification, never bare (b2a §5).

### 2.4 Hold-R3 constraint
`isoCount`, `S`, strength, and sub-fields covered travel in
the leaf statement; the R3 byte-lint/compression pass must
not strip iso/[269]/THEORY-BRIDGE flags — dropping them in a
downstream copy reverts the claim to provisional on sight
(b2a §4). No R3 re-cut to excise iso curves from H2.

### 2.5 Next single artefact
**C7 B2a-rows writeup, exported primes only**: Dedekind +
Hilbert identification for C7's exported `S` (isoCount = 0,
unconditional ambient), with the v=2 row argument written
explicitly — the first B2a instance at rows strength and the
size calibration for every other curve's route-(1) work.
Paper artefact; no CAS, no Lean. If v=2 resists, the artefact
still lands as B2a-ker at C7 with the rows gap named, not
papered over.

## 3. B2b — fake-to-true dimension (and B3 sibling)

### 3.1 Exact statement shape
B2b-upper (consumed by rank route): `FakeToTrueUpper (t
fakeDimUpper kerPsiBound selmerDim)` with `selmer_le :
selmerDim ≤ fakeDimUpper + kerPsiBound`; `fakeDimUpper =
kerDimUpper` (iso rows deleted), budget explicit against
honest `B` (t9 = 2, t12 = 2, t11 = 4, t18 = 4, t10 = 5,
t14 = 5, t15 = 7, t17 = 7, t16 = 8, C13 = 8, C19 = 9).
Assembly needs only `fakeDimUpper + kerPsiBound ≤ t − 3`.
B2b-exact (exact-dim consumers only): `selmerDim = fakeDim +
kerPsiDim`, normalisation N0–N6 and ψ definition source
pinned in header — false as stated under a different
normalisation (restate, do not discharge); ψ ambiguity
(reconstruction: `ker ψ` possibly `< Cl_S[2]`; 4a audit:
ψ = 0 modulo B1/B2a, hence `kerPsiDim = δ_class`) recorded
per instance. B3 statement of record: `RankLeSelmer (rank
torsionDim selmerDim)`, `rank + torsionDim ≤ selmerDim`;
`torsionDim` named (expected 0 via N3, never silently 0);
`rank` never defined from `selmerDim`; `rank_ge_one` separate
field/provenance. Canonical name `fakeSelmerDim` vs landed
`fakeDim`: rename on integration, never both as synonyms;
bare `fake_selmer` banned where Bruin–Stoll/slice set could
be meant. No GRH in type.

### 3.2 Discharge route
B2b: (1) certified `Cl_S(K)[2] = 0` ⇒ exact at
`kerPsiDim = 0`, unconditional modulo B1/B2a identification
of fake itself — landed C7/t6/t8 (+ t4/t5 backed); t6 zero
slack makes its certify load-bearing. (2) Quotient certify ⇒
upper at `kerPsiBound = dim Cl_S[2]` (exact only with ψ = 0
identification or explicit ψ computation); unattempted where
caps expired, longer runs are Jason decisions. (3)
`δ_class^hi ≤ B` ⇒ upper jointly with B1-weak, never exact,
never σ. (4) Explicit `Cl_S[2]` representatives ⇒ exact for
enlarged ambient, GRH label travelling; iso-completion is a
flagged partial version and does not discharge B2b.
(5) GRH-computed trivial clgp ⇒ OPEN, label in-sentence
(C13/C19/t10–t18; t9 kerPsiDim ≤ 1 under computed data, not
asserted 0 or 1). B3: no route — no genus≥2 Jacobian / MW
rank / descent API in Mathlib at pin d13f23b7; carried
labelled at bound strength in every rank leaf. C7 calibration
(`fakeDim = 1, kerPsiDim = 0, selmerDim = 1, rank = 1`, slack
3) measures shapes/decide load only; it does not exercise
nonzero kerPsi, iso, GRH, δ-budget, or torsion paths — do not
extrapolate.

### 3.3 Dependency (Coleman / delta / cond2)
Coleman: none — B2b/B3 serve the rank-bound route, the
alternative to Coleman closure; a δ landing de-conditions
neither σ (needs δ = 0 total / B1-strong) nor B3, and B2b
discharge at a curve does not promote its Stage-1 Coleman
row. Delta: `kerPsiDim = δ_class` modulo B1/B2a, so B1-weak +
B2b-upper consume **one** shared budget; quoting both slacks
as independent is double-counting. Cond2: none — cond1 = 1,
σ rank gates, verifier PASS are computed-span/S1a facts, not
Selmer-dimension proofs; t9 is cond1 = 0-blocked on σ
regardless of B2b.

### 3.4 Hold-R3 constraint
B3 stays a labelled hypothesis inside H1–H4 as kept; the R3
pass must not `decide`-fill B2b/B3 numerics or drop
`torsionDim` to save bytes. A green C7 file with B2b/B3
carried labelled is the honest calibration outcome;
presenting it as C7/H3 closed is a spec violation.

### 3.5 Next single artefact
**Rank-bound leaf statement (one curve, tightest slack)**:
the assembled statement carrying B1-weak + B2a-ker +
B2b-upper + B3-bound with the shared δ budget stated once,
instantiated at t9 or t12 (honest B = 2) with GRH/iso/[269]
flags in-sentence — proving the four fields compose at
consumed strength before any delta landing is quoted against
them. Statement/design artefact only; discharge of the
budget itself remains R2/R4/R6.

## 4. C1 — Coleman annihilator vanishing (general spelling)

### 4.1 Exact statement shape
`AnnihilatorVanishes (t p prec : ℕ) (alpha : RowId) (slice :
CurveSol t → Prop) (value : CurveSol t → ℤ)` with fields
`exact_lift : ExactRow alpha prec`, `membership :
SliceVanishing alpha slice`, `value_id : ∀ s, slice s →
value s = colemanValue alpha s`, `vanishes : ∀ s, slice s →
value s = 0`. Strengths: **C1-slice** (`F_α(P) = 0` on the
named endgame slice/disk; consumed form, what Stoll proves)
vs **C1-global** (`α ∈ Ann`, vanishing on all `J(ℚ)`; owed
only by Route-B / multi-row / rank-Ann consumers). Slice
discharge never quoted as global; no transfer across
curve/prime/disk/row combination. Four sub-debts fail
independently: exact row (full 2g row, `α = ω_0 + c_t·ω_{2g−1}`,
basis/unit factor pinned, pivot a unit; truncation
`[1,0,…,0]` is not the row, `ortho_mod` is a shadow),
membership (Stoll S1a+S1b+S1c, saturation conclusion, Γ =
⟨D0⟩; or Route-B span status), value identification
(Obligation 0: abstract integer `gateValue` vs `F_α ∈ ℚ_3`;
proxy pinned before discharge, never defined up to the
conclusions; supplied `tail`/`diskOf` vacuity is the same
debt on C2/C3 side), row/gate compatibility (`same_alpha`;
α₀-unit or `c_e` Newton polygon, never refuted j0-only;
exact `c_t ≡ 0 mod 3` congruence chain). Precision budget
(`prec`, guard, scaling, pivot) explicit parameters. Slice/
prime are part of the statement (Branch B p=3; Branch A
3∤t two-disk p=3; 3∣t p=5 multi-disk are different instances).
No GRH/B1/B2a in type; abstract Coleman data.

### 4.2 Discharge route
(1) Stoll fused field (slice, preferred): finite cond1/cond2
kernel-basis checks (not RESULT booleans; V0 inclusion
recomputed before cond2 consumption) + V1 exact lift +
S1a/S1b/S1c labelled per curve (C7: S1a+S1c, cond2 vacuous,
no placeholder qSet; C13: S1a+S1b+S1c + GRH ambient). No MW
generators/saturation index. (2) Route B finite-index log
matrix (global; per logged failure only, never blanket; no
Magma licence — MW/saturation routes depending on it pruned).
(3) GateCert3 shape/vanishes writeup C7 then C13, Obligation-0
pin first. (4) Future Mathlib Jacobian/Coleman API: none at
pin, not a staffing route. Status: discharged at **no**
curve, either strength; four Stage-1 D0 rows (C7/C13/C19/t8),
zero promotions; cond2 landed t5/t6/t8 (certify-backed) +
C19/t10/t11/t12/t14 (GRH, Stage-1 not true-Ann) does not
change that. t9 cond1 = 0 blocks Stoll membership there;
t15–t18 cond2 owed (t16/t17 iso-gated), so no promotion-
strength C1 instance is stateable there yet.

### 4.3 Dependency (Coleman / delta / cond2)
Coleman: C1 is the Coleman debt; C2 (shape/tail in p=5
spelling) and C3 (`diskOf_spec`) travel with it but discharge
separately — C1 discharge with C2/C3 labelled is progress,
not closure. Delta: membership consumes B1-strong + B2a-rows
by name; δ slack / B1-weak never de-conditions σ; GRH/iso
flags are properties of the discharge (iso curves
ALGEBRAIC-B2a-flagged). Cond2: finite cond2/verifier PASS is
an input to route (1), never vanishing itself (skips V0–V5);
cond1 = 1 boolean without kernel basis likewise.

### 4.4 Hold-R3 constraint
Four provenance fields stay separate in the leaf inside
H1–H4; R3 compression must not collapse C1 to bare `vanishes`
+ header prose (reverts to Stage-1 on sight) nor absorb a
unit gate discrepancy into shape's tail constant `K`.
Coleman file sizes are unmeasured until one promotion lands
end-to-end — do not size R3 leaves from the 69-theorem cond2
bridge.

### 4.5 Next single artefact
**t8 promotion steps 3–5**: S1a/S1b/S1c labels main-supplied →
single-row fused cert with full length-14 row, then
serialized Lean + axioms (main only, serialized) — the first
end-to-end C1-slice instance and Coleman size calibration.
Steps 1–2 (raw-dot audit, `c ≡ 19980 mod 3^10` shadow,
α₀-unit) are done; exact lift is designed, not discharged.
Until this lands, every Coleman size/closure claim is an
estimate.

## 5. C2 — GateCert3 `vanishes` (Branch B spelling)

### 5.1 Exact statement shape
`StollVanishes3 (t : ℕ) (cond2Tag : Cond2Tag) (J : Type)
[AddCommGroup J] (i : CurveSol t → J) (D0 : J) (colemanValue
: CurveSol t → ℚ_[3]) (pairLog : J → ℚ_[3])` with upstream-
only fields `alpha_annihilates_D0 : pairLog D0 = 0`,
`pairing_add`, `pairing_zsmul`, `value_eq_pairing`,
`saturation_of_stoll : ∀ s, ∃ n ≠ 0, ∃ m, n • i s = m • D0`.
Design rule: **no subfield restates the conclusion**;
`annihilator_vanishes_of_stoll` proves `∀ s, colemanValue s
= 0` in-file from saturation + pairing + exact row (the one
piece formalisable today; a draft needing MW generators or
3-saturation has left the Stoll route — stop, re-brief).
Strength: **C2-slice** only (endgame slice `y%36=20`,
Γ = ⟨D0⟩ saturation); C2-Ann not claimed, not needed, never
demanded as prerequisite. Five sub-debts: exact row (V1,
full 2g row `α_t = ω_0 + c_t·ω_{2g−1}`, `c_t ∈ ℤ_3` exact,
Sage unit factor `2·4^(i+1−t)` explicit; `c_7 ≡ 45792`,
`c_13 ≡ 19476`, `c_19 ≡ 28917 mod 3^10` as shadows),
cond1 identification (S1a = B2a-rows + B1-strong on checked
finite half), cond2 identification (S1b, C13/C19 only; C7
vacuous `im_eq_pi2Gamma`, no qSet field, no placeholder Y),
Stoll Thm 2.1 (S1c, saturation not Γ on the nose), pairing/
basepoint normalisation (one, cited by shape and vanishes).
`cond2Tag` parameter keeps constructors distinct; finite
evidence cited by theorem name in header, not re-fielded
(re-stating F2 inclusions would let transcription fill the
theory field). No GRH/B1/B2a in type; abstract `J/i/D0/
pairLog` never defined by exports.

### 5.2 Discharge route
Obligation 0 gates everything (§5.5). Then C7 → C13 → C19:
(1) V1 exact-lift writeup per curve (pivot/unit argument,
exact `c_t`, `c_t ≡ 0 mod 3` from the lift, single source
consumed by shape S3 and vanishes V5; pivot not a unit ⇒
stop, re-choose gate row, never silently lower precision or
queue CAS without pre-registered cap + main-held slot).
(2) S1a/S1b/S1c writeup per curve (finite evidence by checked
theorem name + verifier log; slice inclusion `y%36=20 ⇒
y≡4 mod 8` explicit). (3) Serialized Lean consumption (main
only): fused instance + proved `annihilator_vanishes_of_stoll`,
minimal imports, EXIT:0 + standard-axioms scratch. Status:
discharged at no curve; Obligation 0 undecided. C7 first
(unconditional, S1a+S1c, σ injective, verifier ok=1). C13
GRH-conditional ambient + [269] debt, never quoted without
GRH label; certify reruns closed (EXIT:124 ×2, Jason
decision). C19 last on every axis: cond2 landed
(`q_computed`, verifier ok=1) **but** Coleman export
`ortho_mod_ok=false` (scaling −4, prec 10/guard 8) so even
V1's finite shadow is missing; weak cond1 (ker σ =
⟨d0Coords⟩, not injective — do not template C7/C13 wording);
isoUsed=1, quote `kerDimUpper=7` never bare 6; GRH + iso
labels. Shape separately owed: C2 alone closes no curve.

### 5.3 Dependency (Coleman / delta / cond2)
Coleman: Branch-B slice vanishing, overlapping C1-slice at
these curves (count once); GateCert3 assembly
(`no_curve_sol_of_gate3`) additionally needs shape
(`v_3(F_α(P)) = m ≥ 1`, C1 in this spelling) under the same
Obligation-0 pin — `K ∈ ℤ_[3]` integrality is the gate
(over `ℚ_[3]`, `2+3K` can vanish). Delta: S1a consumes
B1-strong + B2a-rows; C13/C19 discharges inherit GRH ambient
until δ ≤ slack removal or another unconditional ambient
argument. Cond2: finite halves checked and V0 done for
C7/C13/C19 — that unblocks the chain, it does not shorten
it; "cond2 PASS ⇒ vanishes" skips V1/V4/V5 and is banned
wording, as are "C7/C13/C19 closed" and "Stage-1 row is
true-Ann".

### 5.4 Hold-R3 constraint
Spelling ("C2 (GateCert3 vanishes)"), curve, cond2 tag,
Obligation-0 pin status, and sub-debts covered named in every
mention, including after R3 copy/compression; no placeholder
Y at C7; tag/GRH/iso/[269] stripping reverts claim to
provisional. Restating `row` as length-2g is a structure
change + serialized recheck, not an R3 transcription tweak;
default keeps checked structure, α_t carried in discharge
header.

### 5.5 Next single artefact
**Obligation-0 decision record in OBLIGATIONS.md** (main
decides; this sheet recommends): (i) full 2g row pin with
gate congruence `b0 ≡ 2·A_full(2) ≡ 2·A_hol(2) = 2 (mod 3)`
and stop/replace/recheck rule if exact `c_t ≢ 0 mod 3`;
(ii) value pin (a) `ℚ_[3]`/`ℤ_[3]` restatement of
`gateValue`/`shape`/`vanishes` (recommended) vs (b) integer
proxy (priced as encoding hack: same theory cost, circularity
risk, survives only if main records Lean-change cost as
prohibitive). No C2 (or C1 GateCert3) instance is staffable
until both halves are recorded; discharging against an
unpinned proxy is a silent non-proof.

## 6. Cross-field ordering / critical path

1. **Obligation-0 record (§5.5)** — cheapest unblock; gates
   C2 and the GateCert3 form of C1. Decision, not computation.
2. **C7 calibration bundle** — B1-strong record (§1.5) +
   B2a-rows writeup (§2.5) + C2 C7 instance (S1a+S1c only) +
   B2b-exact/B3 labelled: first curve end-to-end in one file,
   measures lines/decides/time before sizing H2/H3
   (finish_lts step 2). Honest outcome still carries B3 (and
   shape) labelled — calibration, not closure.
3. **t8 fused C1-slice (§4.5)** — first Coleman promotion,
   Branch-A size calibration; parallel-safe with (2) as
   design/paper, Lean consumption serialized main-only.
4. **Rank-bound leaf statement (§3.5)** — fields compose at
   consumed strength; actual close then waits on δ_class
   via R2/R4/R6 (R4 and certify caps are Jason decisions) or
   quotient certify. Tightest budgets t9/t12 (B = 2) price
   every delta claim.
5. **Math debts feeding leaves** (finish_lts step 3): cond2
   t15–t18 (t15 fork = Jason), t9 cond1 defect, C19 ortho
   re-export, φ t10 per-row Lean check (OOM shape, do not
   retry same shape), iso-row replacement C19/t16/t17,
   [269] adjudication. Each unblocks named instances only —
   none discharges a theory field by itself.
6. **R3 finish pass last, Jason approval only** (finish_lts
   step 5). Until then every field above is either discharged
   per curve/strength/sub-field in OBLIGATIONS or carried
   labelled with flags in-sentence; wholesale or neighbour-
   analogy recording is a ceiling-drop defect for all five.

Acceptance (all fields): artefact self-describes (curve,
strength, `S`/slice/prime/tag as applicable, sub-fields
covered, route, ceilings); claim sentence names sibling
strengths consumed (B1/B2a for C1/C2; shared δ budget for
B1-weak/B2b-upper), GRH/iso/[269]/S1a–S1c status, and
shape/C2/C3 status where Coleman is claimed; STATUS/
OBLIGATIONS updated in the landing swarm, rows split by
strength/curve/sub-field, never wholesale.

## Friction footer

- Trouble: five design sheets, three naming collisions
  (B2 = B2a+B2b with B3 adjacent; C2 triple-overloaded with
  numbering swap in p=5 spelling; C1-slice/C2-slice overlap
  at Branch-B curves), and `finish_lts.md` already stale on
  "C1/C2 designs owed" — a brief saying "B2/C2 next" can
  staff the wrong field, double-count the Coleman debt, or
  re-staff a landed finite cond2 check; B1's own design sheet
  was outside this brief's source set, so B1 could only be
  consolidated semantically from cross-references.
- Rule: every mention names field + spelling + strength +
  curve + sub-fields + sibling strengths consumed + GRH/iso/
  [269]/tag flags in the same sentence; next-artefact
  briefs cite §0/§6 of this sheet plus the field's own
  design sheet, and B1 briefs must include
  `theory_fields_b1_design.md` in scope; one live finish
  sheet superseded in place (finish_lts friction rule),
  every LTS claim dated with provenance in-line.
- Expected effect: Obligation 0 and C7 calibration become
  the staffed critical path instead of per-brief
  rediscovery; no leaf quotes cond2/gate/`ortho_mod`/decide
  numerics as theory discharge; R3 stays unspent and H1–H4
  unshrunk until Jason approves the finish pass.
- Guessed: next-artefact choices §1.5/§2.5/§3.5 (C7-first
  calibration and tightest-slack rank leaf are this sheet's
  pricing, not recorded decisions), and B1 semantic shape
  §1.1 pending its design sheet. Not guessed: statement
  shapes §2.1/§3.1/§4.1/§5.1, strengths, sub-debts, budgets,
  per-curve labels/numbers, discharge routes, and ceilings,
  all read from the five source sheets above.
