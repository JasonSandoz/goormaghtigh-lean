# Theory field C2 — GateCert3 `vanishes` (design)

Date: 2026-12-20 (H2 swarm72 3/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Design sheet only — it
authorises no run, no transcription, no label change, and
no Obligation 0 decision (main agent decides, §2).

Sources: `drafts/gatecert3_theory_next.md` §1 (Obligation 0)
+ §3 (V0–V7 vanishes chain; this sheet is the field type
that chain instantiates), `drafts/h2_coleman_gate_bridge.lean`
(checked finite GateCert3, `shape`/`vanishes` abstract),
`drafts/h2_stoll_cond2_bridge.lean` (checked cond1/cond2
finite layer C7/C13/C19), `drafts/coleman_c7_gatecert3_next.md`
(C7 instantiation), `drafts/lts_packaging_next2.md` §4
(C1/C2 binding, Obligation 0 blocks discharge),
`drafts/lts_packaging_after_t14.md` §1 (naming freeze),
`drafts/b2a_field_design.md` + `drafts/b2b_b3_field_design.md`
(sibling field discipline, adopted unchanged: strength named
per use, parameters not existentials, abstract true data,
no GRH in the type, per-curve recording), Stage-1 exports
`drafts/coleman_t{7,13,19}_p3_logD0_export.json`, q-verifier
logs `drafts/stoll_q_{c7,c13}_verify_20261220.log`,
`drafts/stoll_q_c19_verify.log` (all `ok=1`, V0 done).

## 0. What C2 is, and which C2 this is

**Naming freeze first, because "C2" is triple-overloaded.**
This sheet is **C2 = GateCert3 `vanishes`** (Branch B, p=3,
t∈{7,13,19}): the Coleman value of the exact annihilator
row α_t vanishes on every endgame solution. It is **not**
the p=5 bridge field C2 `series_tail_bounds` (Branch A
3∣t; that is shape-side, and there `annihilator_vanishes`
is C1 — the numbering swaps between spellings), **not**
Stoll cond2 (a finite F2 inclusion, already checked), and
not a class-group `C2`. Every header/STATUS/OBLIGATIONS
mention must name the spelling: "C2 (GateCert3 vanishes)".

The mathematics: α_t is a de Rham row annihilating
`log D0` exactly (V1); Stoll cond1+cond2 force every
rational endgame class `i(P)` into the saturation of
Γ=⟨D0⟩ (V2–V4, labels S1a/S1b/S1c); pairing with α_t then
gives `F_α(P)=0` (V5). Paired with `shape`
(`v_3(F_α(P))=m≥1`, C1 in this spelling) that is the
contradiction `no_curve_sol_of_gate3` assembles. Today
`vanishes : ∀ s, gateValue s = 0` is an abstract argument
to `gateCert7/13/19` with `gateValue` unpinned — a
placeholder of exactly the conclusion's shape. **The
design rule of this sheet: no subfield may restate the
conclusion.** Each field below is strictly upstream
(annihilates D0 only; saturation only; pairing identity
only), and `vanishes` itself is a theorem proved in-file
from them by elementary algebra (§3.3), so a leaf carrying
the fields is visibly conditional on named theory, never
on a renamed copy of what it proves.

## 1. Two strengths, five sub-debts — name which a leaf consumes

- **C2-slice (consumed form).** `F_α(P)=0` for endgame
  P only (slice `y%36=20`, Γ=⟨D0⟩ saturation route).
  This is all GateCert3 assembly needs, and all the
  Stoll route gives. α_t is a *slice* annihilator.
- **C2-Ann (not claimed, not needed).** α_t in the true
  annihilator of `log J(Q)` (vanishing on all rational
  points / full MW saturation). Stage-1 rows are
  necessary-not-sufficient for this
  (`saturation NOT certified` in every export
  provenance); no promotion/true-Ann assembly exists for
  any curve. A C2-slice discharge must never be quoted
  as "α ∈ Ann", "true-Ann row", or "curve closed"
  (shape is separately owed), and C2-Ann must never be
  demanded as a prerequisite for the slice leaf.

Within C2-slice, five sub-debts fail independently and
are separate fields, discharged by different routes:

1. **Exact row** (`alpha_annihilates_D0`, V1): exact
   α_t with `⟨α_t, log D0⟩=0` over Q_3. The exported
   row is mod 3^10; `ortho_mod_ok` is its finite
   shadow, not the field. Exactness rests on the pivot
   argument (last log entry a unit after exported
   scaling), re-derived per curve, never on precision.
2. **Cond1 identification** (S1a on checked finite
   data, V2): σ coordinates are `J(Q_2)/2J(Q_2)` via
   δ_2. Finite half checked (`cond1_c7/c13/c19`,
   `ker_sigma_*_trivial`, `sigmaD0_*_eq` in the cond2
   bridge); identification half is B2a-rows + B1-strong
   strength, consumed by name (b2a design §2.5).
3. **Cond2 identification** (S1b, V3): `Y ⊇ q(i(X)+Γ)`
   from halving completeness + Cor 3.2 constancy.
   Finite inclusion checked (`cond2_c7_im_eq_pi2Gamma`,
   `cond2_c13`, `cond2_c19` + excluded/enumeration
   companions); S1b is C13/C19 only — at C7 cond2 is
   vacuous (`im σ={0,sigmaD0}=π₂(Γ)`) and S1b is
   explicitly not-applicable, with the validation Y
   never promoted to an obligation.
4. **Stoll Thm 2.1** (S1c, V4): cond1+cond2 ⇒
   `i(P) ∈ Γ̄` (saturation, not Γ on the nose, not
   disk-empty). Labelled theory; the torsion-Γ form
   of the theorem is inapplicable here.
5. **Pairing/basepoint** (V5 + shape S4, one
   normalisation): `F_α(P)=⟨α, log[P−∞]⟩`, pairing
   Q_3-linear in the class, `[S−∞]` 2-torsion so
   `F_α(S)=0`. Stated once, cited by both `shape`
   and `vanishes`; two normalisations = gap.

## 2. Obligation 0 — the pin this field is stated against

No C2 instance is staffable until main records both
halves in OBLIGATIONS.md (gatecert3_theory_next §1).
This sheet recommends, with prices; it does not decide.

### 2.1 Full row, not truncation (no real choice)

α_t is the full 2g de Rham row
`α_t = ω_0 + c_t·ω_{2g−1}`, `c_t∈Z_3` exact,
`A_full(y)=1+c_t·y^{2g−1}`, basis `ω_i=y^i dy/W`,
Sage unit factor `2·4^(i+1−t)` carried explicitly.
GateCert3's checked `row=[1,0,…,0]` (length g) is the
holomorphic truncation and stays **finite-gate data
only**; `ω_0` alone does not annihilate `log D0`
(orthogonality uses the last coefficient: 45792 /
19476 / 28917 mod 3^10 at t=7/13/19). Compatibility
with the checked gate is the congruence
`b0 ≡ 2·A_full(2) ≡ 2·A_hol(2) = 2 (mod 3)`, which
needs exact `c_t≡0 mod 3` from V1 (all three exported
values are divisible by 3; verify from the exact lift,
not the print). If exact `c_t≢0 mod 3` at some curve:
stop, replace the checked row by the full-row
`A_full(2)` gate, serialized recheck — never absorb a
unit discrepancy into shape's `3K` tail. Restating
`row` as length-2g is a structure change + recheck,
not a transcription; default is keep the checked
structure and carry α_t in the discharge header.
`c_t` and its mod-3 congruence have **one source**
(the V1 writeup) consumed by both S3 (shape) and V5
(vanishes); duplicating the value in two sheets is how
they drift apart.

### 2.2 Value pin: recommend (a) Q_3/Z_3 restatement

`F_α(P)∈Q_3` is not an integer, so the checked
`gateValue : CurveSol t → ℤ` cannot be pinned to it
honestly by rounding/scaling: any ℤ proxy either
encodes the conclusion by cases (0 iff `F_α(P)=0`,
else a shape-factorised nonzero — circular, forbidden)
or loses exactly the valuation/unit information the
two fields split between them. Option (b) therefore
costs the same theory work as (a) plus an encoding
hack with no saving; it survives only if main prices
the Lean change in (a) as prohibitive, recorded as
such. **Recommended pin (a):**

- `gateValue := colemanValue : CurveSol t → ℚ_[3]`
  (α_t, basepoint, and pairing normalisation as in
  §1.5, named in the header; not forced common across t).
- `vanishes : ∀ s, colemanValue s = 0` — verbatim the
  §3 theorem conclusion, no coercion layer.
- `shape : ∀ s, ∃ K : ℤ_[3], colemanValue s =
  (2*s.x+1) * (2 * evalCoeffs row 2 + 3 * K)` with
  casts named; K ranges over ℤ_[3], not ℚ_[3] (over
  ℚ_[3] the factor `2+3K` can vanish, K=−2/3, and the
  assembly dies — the integrality of K *is* the gate).
- Assembly redo is small but real: `W≠0` in ℚ_[3]
  from `x:ℕ`; factor nonzero from K∈ℤ_[3] and
  `¬3∣evalCoeffs row 2` via reduction mod the maximal
  ideal (lemma owed, labelled until proved; it is the
  ℤ_[3] analogue of checked `gate_factor_ne_zero`,
  which does not transfer by cast). Exact PadicInt/
  Padic import modules named at transcription time
  under the minimal-import rule — verify against pin
  d13f23b7 then, do not guess module paths in briefs.
- Until the pin lands, every C2 statement below is
  about `F_α(P)` itself; it transfers to (a) verbatim
  and to (b) only through a pinned definition that
  does not yet exist. Discharging against an unpinned
  proxy is a silent non-proof (theory_next §1).

## 3. Statement shape (labelled field)

Design constraints as B1/B2a designs: single
self-contained LTS file, forbidden tokens (no
sorry/axiom/native_decide/macro/syntax/elab/attribute,
no double-quote character), field proved in-file or
carried explicitly in the leaf statement, stated
against **abstract** Jacobian/Coleman data (no genus≥2
Jacobian, Coleman integral, or `log` API exists in
Mathlib at pin — the finite tables must not bake the
identification in). `t`, the cond2 constructor, and
label flags are parameters, not existentials. Sketch
(names are design vocabulary, unchecked):

```lean
/-- C2-slice (GateCert3 vanishes), per curve.  Carrying
    this field makes the leaf conditional on S1a/S1c
    (+ S1b where `cond2Tag = qComputed`), the exact-row
    lift, and the pairing normalisation; it does not
    assert GRH, B1/B2a, C2-Ann, or shape. -/
structure StollVanishes3 (t : ℕ) (cond2Tag : Cond2Tag)
    (J : Type) [AddCommGroup J]
    (i : CurveSol t → J) (D0 : J)
    (colemanValue : CurveSol t → ℚ_[3])
    (pairLog : J → ℚ_[3]) where
  alpha_annihilates_D0 : pairLog D0 = 0
  pairing_add : ∀ a b, pairLog (a + b) =
      pairLog a + pairLog b
  pairing_zsmul : ∀ (n : ℤ) a, pairLog (n • a) =
      n * pairLog a
  value_eq_pairing : ∀ s, colemanValue s = pairLog (i s)
  saturation_of_stoll : ∀ s, ∃ n : ℤ, n ≠ 0 ∧
      ∃ m : ℤ, n • i s = m • D0
```

Notes on the shape (decisions, not guesses to silently
change at transcription time):

1. **`saturation_of_stoll` is the fused S1a+S1b+S1c
   field, and its doc comment carries the finite
   evidence by theorem name.** The checked finite
   halves (`cond1_*`, `cond2_*`, verifier `ok=1`) are
   hypotheses the *discharge* of this field consumes;
   they are not fields here, because re-stating F2
   inclusions inside the theory structure would let a
   transcription fill the theory field with finite
   data. The header must cite, per curve: cond2 tag
   (`im_eq_pi2Gamma` C7 / `q_computed` C13, C19),
   finite theorem names, S1b applicability, GRH/iso/
   [269] labels (§5). A `StollVanishes3` instance
   whose header omits the tag is incomplete on sight.
2. **Two cond2 constructors stay distinct upstream**
   (`Cond2Evidence := ImEqPi2Gamma | QSetInclusion`,
   theory_next V3): C7 instantiates the first with
   **no qSet field and no placeholder Y**; C13/C19
   instantiate the second with generator-transcribed
   Y. `cond2Tag` as a parameter prevents a C7-shaped
   instance being read at C13 strength or vice versa.
3. **`vanishes` is proved, not fielded.**
   `annihilator_vanishes_of_stoll : StollVanishes3 … →
   ∀ s, colemanValue s = 0` follows in-file: from
   `n • i s = m • D0`, apply `pairLog`, use
   `pairing_zsmul` + `alpha_annihilates_D0` to get
   `n * colemanValue s = 0`, conclude by `n≠0` in
   characteristic 0. This is the one piece formalisable
   today and it must be: if the saturation⇒vanishing
   step were also a labelled field, the structure
   would be the conclusion wearing a costume. No MW
   generators, saturation index, or 3-saturation
   question may enter this proof; a draft needing one
   has left the Stoll route — stop and re-brief.
4. **`alpha_annihilates_D0` is about D0 only.** It
   must not be strengthened to `pairLog` vanishing on
   Γ̄, on `i s`, or on all of J — each such
   strengthening smuggles V4/V5 or C2-Ann into V1.
   Conversely `pairLog` is α_t's pairing specifically
   (α_t pinned per §2.1 in the header, `c_t` exact
   value/congruence cited from the single V1 source);
   an instance for a different row is a different
   instance, owed its own gate congruence (§2.1).
5. **No GRH, B1, or B2a in the type.** GRH-conditionality
   is a property of the discharge (uncertified ambient
   behind σ at C13/C19); B1-strong + B2a-rows are
   sibling fields S1a consumes by name and strength.
   Baking any of them in would hide which curves are
   unconditional (C7) and which identification strength
   the leaf used. Labels travel in the header/claim
   sentence, flags in-sentence, per §5–§6.
6. **Abstract `J`/`i`/`D0`/`pairLog` are not defined
   by the exports.** Identifying them with the true
   Jacobian, Abel–Jacobi map, and Coleman pairing is
   the discharge construction (S1c + §1.5), not a
   definitional equality transcription may assume —
   the B1 failure mode, one field over.

## 4. What discharges C2, per route

A discharge is a proof of a named instance: curve,
cond2 tag, sub-debts §1.1–§1.5 covered, labels stated.
Order C7 → C13 → C19 (cleanest labels first;
calibration artefact before GRH instances):

1. **V1 exact-lift writeup (per curve, paper proof).**
   Pivot/unit argument from the Stage-1 export with
   basis factor accounted; exact `c_t∈Z_3`,
   `c_t mod 3^10` as exported, `c_t≡0 mod 3`. Failure
   routing: pivot not a unit after scaling ⇒ α with
   `a_0=1` fails as stated — stop, re-choose the gate
   row combination (φ|Ann test), never lower precision
   claims silently or queue a CAS rerun without a
   pre-registered cap and main-held slot.
2. **S1a/S1b/S1c writeup (per curve, labelled theory).**
   Cond1/cond2 finite evidence cited by checked
   theorem name + verifier log; identification and
   Thm 2.1 application written with Γ=⟨D0⟩, slice
   inclusion `y%36=20 ⇒ y≡4 mod 8` explicit, endgame
   class = σ(d0) cross-check cited. This discharges
   `saturation_of_stoll` as labelled theory — it does
   not become finite by being written next to finite
   theorems.
3. **Lean consumption (main, serialized).** Fused
   `StollVanishes3` instance + proved
   `annihilator_vanishes_of_stoll` (§3.3), minimal
   imports, generator-transcribed matrices only where
   finite evidence is restated, EXIT:0 + axioms
   scratch (standard only). A checked instance with
   S1a/S1b/S1c still labelled is progress, not closure;
   STATUS wording per §6. GateCert3 consumption waits
   on the §2.2 pin + shape; C2 alone closes no curve.

## 5. What does NOT discharge C2

- Cond2 PASS / verifier `ok=1` / checked cond2 bridge
  theorems: finite F2 inclusions; they are V2/V3
  evidence, and "cond2 PASS ⇒ vanishes" skips
  V1/V4/V5. (V0 is done for C7/C13/C19 — that
  unblocks the chain, it does not shorten it.)
- Stage-1 row, `ortho_mod_ok`, minor det=1, Sage
  series numerics: finite shadows of V1 at stated
  precision; the exact lift is the pivot argument.
- `gateCert7/13/19` instantiations: they take
  `vanishes` as an argument; quoting them as evidence
  for it is circular.
- Neighbouring curves' instances, t8 promotion (p=5
  spelling, different disk/prime — template for
  process, not for values), B1/B2a discharge at the
  same curve: each removes a different debt.
- Dropping GRH/iso/[269]/tag labels in a downstream
  copy: silently upgrades the instance and reverts
  the claim to provisional on sight.

## 6. Per-curve status at writing (2026-12-20)

- **C2 discharged (either strength): no curve.** No
  `StollVanishes3` instance exists; Obligation 0
  (§2) is undecided and blocks every discharge.
- **C7 (first):** unconditional (bnfcertify=1,
  isoUsed=0, GRH=0), cond2 vacuous tag
  `im_eq_pi2Gamma`, S1b not-applicable, verifier
  `ok=1`, `ortho_mod_ok=true`, σ injective
  (kerSigmaDim=0), `c_7≡45792 mod 3^10`. Labels:
  S1a + S1c only. Cleanest calibration instance.
- **C13:** cond2 `q_computed` (depth 1, |Y|=4,
  N=170/180; the N=130 EXIT:4 trust-floor log is
  evidence, never quote its numbers), verifier
  `ok=1`, `ortho_mod_ok=true`, σ injective,
  `c_13≡19476 mod 3^10`. Labels: S1a + S1b + S1c +
  **GRH-CONDITIONAL ambient** + [269] B2a
  `omitted_complete` debt. Never quoted without the
  GRH label until δ≤slack removal or another
  unconditional ambient argument lands; certify
  reruns closed (EXIT:124 ×2, Jason decision).
- **C19 (supersedes theory_next §0/§4 "not in plan"):**
  cond2 has since landed — `q_computed`, s=6,
  depth 1, |Y|=4, N=200/210, verifier `ok=1`, finite
  layer checked in the cond2 bridge — **but** the
  Coleman export has `ortho_mod_ok=false` (scaling
  exponent −4, prec 10/guard 8), so even V1's finite
  shadow is missing: exact lift is blocked until a
  precision/ortho re-export or a pivot argument that
  does not need it, main-held slot, pre-registered
  cap. Also cond1 is the weak form here
  (ker σ = ⟨d0Coords⟩, `d0Coords=[1,0,1,0,0,0]`, not
  injective as at C7/C13 — do not template the
  injective wording), isoUsed=1 (B2a-rows soundness
  debt, quote `kerDimUpper=7`, never bare 6),
  GRH-conditional, `c_19≡28917 mod 3^10` as printed
  only. Labels: S1a + S1b + S1c + GRH + iso.
  C19 is last in the §4 order on every axis.

## 7. Acceptance for a C2 discharge claim

Artefact self-describes (curve, spelling "GateCert3
vanishes", cond2 tag, Obligation 0 pin recorded,
α_t/`c_t` source, sub-debts §1.1–§1.5 covered);
claim sentence names S1a/S1b/S1c, B1/B2a strength
consumed, GRH/iso/[269] status in the same sentence;
STATUS/OBLIGATIONS updated in the landing swarm, C2
rows split by curve/sub-debt, never wholesale, never
by neighbour analogy. Correct interim wording:
"cond2 computed PASS C7 (vacuous) / C13 / C19
(q_computed, GRH-labelled), verifier ok=1 all three;
GateCert3 finite layer EXIT:0; C2 (vanishes) field
design in drafts/c2_field_design.md, Obligation 0
undecided, shape/vanishes discharge owed." Do not
write: "C7/C13/C19 closed", "GateCert3 closes H3",
"cond2 PASS ⇒ vanishes", "Stage-1 row is true-Ann",
"C13/C19 unconditional", any % bump from this sheet.

## Friction footer

- Trouble: "C2" names three different things (GateCert3
  vanishes here, p=5 `series_tail_bounds` with the
  numbering swapped, Stoll cond2 already checked), so a
  brief saying "C2 next" can staff the shape field or
  re-staff a landed finite check; and the current
  `vanishes` placeholder has exactly the conclusion's
  shape with `gateValue` unpinned, so the easiest
  "discharge" is renaming the assumption. Second
  trouble: C19's state moved under the older sheets
  (cond2 landed + verifier ok=1, superseding
  theory_next) while its Coleman export quietly has
  `ortho_mod_ok=false` — quoting either half alone
  misprices C19 in opposite directions.
- Rule: every C2 mention names spelling (GateCert3
  vanishes), curve, cond2 tag, Obligation 0 pin status,
  and sub-debts covered in the same sentence; the field
  type above (upstream subfields only, `vanishes`
  proved in-file from saturation + pairing + exact
  row, abstract J/pairLog, tag as parameter, no
  GRH/B1/B2a in the type) is the shape to instantiate
  or explicitly supersede in writing before first use;
  per-curve status re-read from exports/logs at
  staffing time, never templated from a neighbour.
- Expected effect: Obligation 0 becomes a priced
  decision (§2.2 (a) recommended, (b) priced as
  encoding hack) instead of a blocker rediscovered
  per brief; C7 can be staffed first with S1a+S1c
  labels only; C19's missing ortho shadow is visible
  before anyone templates C7/C13 onto it.
- Guessed: Lean vocabulary names (`StollVanishes3`,
  `Cond2Tag`, `pairLog` shape), whether
  `saturation_of_stoll` is cheaper fused or split
  S1a/S1b/S1c at transcription, exact Padic import
  modules (owed verification at pin). Not guessed:
  strengths, sub-debts, Obligation 0 content, per-curve
  tags/labels/numbers, and ceilings, all read from
  the sheets/exports/logs cited above.
