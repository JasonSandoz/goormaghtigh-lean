# Theory field C1 — Coleman annihilator vanishing (design)

Date: 2026-12-20 (H2 swarm72 2/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Design sheet only — it
authorises no run, no transcription, and no label change.

Sources: `drafts/lts_packaging_next2.md` §4 (C1 =
`annihilator_vanishes`, binding constraint; §4.3 this
sheet: annihilator stated against the true Selmer
annihilator, B1 strength consumed by name, precision
budget explicit, no field fillable by transcribing a D0
row), `drafts/wall2_coleman_bridge_design.md` §3–5
(Layer C C1/C2/C3, landed spellings), landed
`h2_coleman_exact3_bridge.lean` / `h2_coleman_p3_bridge.lean`
(`ColemanBridgeCert{,3}.annihilator_vanishes`),
`h2_coleman_gate_bridge.lean` (`GateCert3.vanishes` +
`shape`, abstract `gateValue`),
`drafts/coleman_true_ann_plan.md` §0–1, §5 (true Ann,
Stage-1 rows necessary-not-sufficient, Stoll route,
fused `annihilator_vanishes_of_stoll`, S1a/S1b/S1c),
`drafts/gatecert3_theory_next.md` §1, §3 (full 2g row vs
holomorphic truncation, integer-proxy pin / Obligation 0,
V0–V7 vanishes chain), `drafts/t8_promotion_exec.md` §0
(four Stage-1 rows, zero promotions, t8 steps 3–5 owed),
`drafts/b2a_field_design.md` / `drafts/b2b_b3_field_design.md`
(sibling field discipline, adopted unchanged: strength
named per use, parameters not existentials, abstract
true data, no GRH in the type, per-curve recording).
Where this sheet and older sheets differ on C1 spelling,
this sheet wins; C2 (`series_tail_bounds`) and C3
(`diskOf_spec`) are siblings, not designed here except
where C1 couples to them.

## 0. What C1 is, in one paragraph

The finite layer exhibits a **row** (Stage-1 D0-log row,
gate value `A(2) = 1`, `ortho_mod` shadow, cond1/cond2
matrices) and proves arithmetic about it. The mathematics
consumed downstream is that the differential `α` named by
that row **annihilates the rational points on the endgame
slice**: `F_α(P) = ⟨α, log[P−∞]⟩ = 0` for every rational
endgame point `P`, where `Ann = {α ∈ H⁰(C_t, Ω¹) over ℚ_p :
⟨α, log D⟩ = 0 ∀ D ∈ J(ℚ)}` (true-ann plan §0). **C1 is
that vanishing statement, for the exact `α`, at the named
prime and slice, with the value function identified.**
Until C1 is proved or carried as a labelled field, a
Stage-1 row is a necessary-not-sufficient D0-kernel row:
it annihilates the one known class `D0 = [(0,0)−∞]`, and
`dim Ann = g − rank J(ℚ)` counting never promotes it.
Transcribing the row, checking its gate, or verifying
cond2 does not discharge C1; a field filled by
transcription makes a leaf conditional while looking
proved (next2 §0 verdict, B1/B2a failure mode one field
over).

## 1. Two strengths, four sub-debts — name which a leaf consumes

Conflating strengths is the main overclaim risk, as at
B1/B2a:

- **C1-slice (consumed form).** `F_α(P) = 0` for rational
  `P` in the named endgame slice/disk only. This is all
  the gate assembly consumes (`GateCert3.vanishes`,
  `annihilator_vanishes` on the assigned disk), and it is
  what the Stoll route proves: slice points land in
  `saturation(⟨D0⟩)`, so a D0-annihilating row vanishes
  there without being in Ann globally. Quote it as
  slice-vanishing, never as "true-Ann row" unqualified
  (gatecert3 §4 do-not-write list).
- **C1-global (Ann membership).** `α ∈ Ann`, vanishing on
  all of `J(ℚ)`. Owed only by consumers that need it:
  Route B finite-index assemblies, multi-row exact-3
  forms where rows must annihilate off-slice classes,
  any rank/Ann-dimension claim. A C1-slice discharge
  (Stoll) must never be quoted as C1-global, and a
  C1-global row at one curve/prime never transfers to a
  neighbour, a different disk, or a different row
  combination (gate re-verified on the exhibited row,
  never inherited pass counts).

Within either strength, four sub-debts are separate
fields, because they fail independently and are
discharged by different routes:

1. **Exact row** (`exact_lift`): the `α` in C1 is an exact
   `ℚ_p` differential, not a mod-`p^prec` shadow. The
   exported row is length `2g` in basis
   `ω_i = y^i dy/W` with Sage unit factor carried
   explicitly; `GateCert3.row = [1,0,…,0]` is only its
   holomorphic truncation and `ω_0` alone does **not**
   annihilate `log D0` — orthogonality lives in the last
   coefficient (gatecert3 §1.1: `α = ω_0 + c_t·ω_{2g−1}`,
   `c_t ∈ ℤ_3` exact, pivot a unit after scaling, V1).
   Precision-to-exactness (pivot-unit argument, basis
   factor accounted once) is this sub-debt; `ortho_mod`
   at stated precision is its finite shadow, not its
   discharge. A shadow written without "mod `p^prec`
   shadow" attached (t8: `c ≡ 19980 mod 3^10`) is a
   ceiling-drop defect.
2. **Membership** (`membership`): why `α` vanishes on the
   slice (C1-slice) or on `J(ℚ)` (C1-global). Stoll form:
   S1a σ identification + S1b `qSet ⊇ q(i(X)+Γ)` halving/
   Cor 3.2 + S1c Stoll Thm 2.1 with `Γ = ⟨D0⟩`, saturation
   conclusion (not `i(P) ∈ Γ` on the nose, not disk-empty;
   torsion-Γ form inapplicable). Route B form: finite-index
   subgroup log matrix + span/saturation status stated.
   Membership consumes **B1-strong + B2a-rows by name**
   (σ identification rests on them; B1-weak / δ_class
   slack never de-conditions a σ row, next2 §4.3): a
   Stage-1 or halving annihilator stated without its
   B1/B2a strength is not `annihilator_vanishes`.
3. **Value identification** (`value_id`): the Lean value
   function in the field (`gateValue`, `seriesValue{,3}`)
   **is** `F_α`, with one basepoint normalisation
   (`F_α(P) = ⟨α, log[P−∞]⟩`, `[S−∞]` 2-torsion hence log
   zero) cited by both shape and vanishes. This is
   GateCert3 Obligation 0: `gateValue : CurveSol t → ℤ`
   is currently abstract supplied data while `F_α(P) ∈ ℚ_3`
   is not an integer; until the proxy is pinned
   (restate over `ℚ_3`/`ℤ_3`, or explicit scaling/rounding
   definition with both fields proved for it), C1 and
   shape are statements about different proxies and the
   assembly is a silent non-proof. A proxy defined only
   up to the two fields' conclusions is circular and
   forbidden. `tail`/`diskOf` supplied-data vacuity is
   the same debt on the C2/C3 side: C1 stated over a
   supplied `tail` that could be chosen to force the sum
   to zero is vacuous unless the tail is pinned to the
   Coleman series (C2) in the same instance.
4. **Row/gate compatibility** (`same_alpha`): the `α`
   whose series has the gate (shape/C2 side: `A(2) ≢ 0
   mod 3`, α₀-unit or `c_e` Newton polygon — never the
   refuted j0-only criterion) is the exact `α` of
   sub-debt 1, including the congruence chain absorbing
   truncation-vs-full-row difference (`b0 ≡ 2·A_full(2)
   ≡ 2·A_hol(2) mod 3` via exact `c_t ≡ 0 mod 3`,
   gatecert3 S3). If exact `c_t ≢ 0 mod 3`, the checked
   finite row must be replaced and rechecked; a unit
   discrepancy is never absorbed into the shape tail
   constant `K`.

## 2. Statement shape (labelled field)

Design constraints as B1-design §2: single self-contained
LTS file, forbidden tokens (no sorry/axiom/native_decide/
macro/syntax/elab/attribute, no double-quote character),
field proved in-file or carried explicitly in the leaf
statement, stated against **abstract** Coleman data so
the finite tables do not bake in the identification.
Curve `t`, prime `p`, slice/disk, row identity, and
precision budget are parameters; none existentially
hidden. The consumed vanishing stays one field (assembly
arithmetic unchanged); provenance is separate labelled
fields, never a comment a copy can strip.

```lean
/-- C1-slice, per curve.  `alpha` is the exact row identity
    (full 2g row, basis and unit factor pinned in header);
    `value` is the pinned Coleman value F_alpha under the
    Obligation-0 proxy definition; `slice` is the named
    endgame predicate at prime `p`.  Carrying this field
    makes the leaf conditional on slice-vanishing of this
    alpha at this prime, via the membership route named in
    the header; it does not assert Ann membership, GRH,
    shape, or tail bounds. -/
structure AnnihilatorVanishes (t p prec : ℕ)
    (alpha : RowId) (slice : CurveSol t → Prop)
    (value : CurveSol t → ℤ) where
  exact_lift : ExactRow alpha prec
  membership : SliceVanishing alpha slice
  value_id : ∀ s, slice s → value s = colemanValue alpha s
  vanishes : ∀ s, slice s → value s = 0
```

Notes on the shape (decisions, not guesses to silently
change at transcription time):

1. **`vanishes` alone is not C1.** The landed spellings
   (`GateCert3.vanishes`, `annihilator_vanishes` over
   supplied `tail`/`diskOf`) are the consumed projection;
   an instance quoting only that projection, with
   `exact_lift`/`membership`/`value_id` left in header
   prose, reverts to Stage-1 on sight. Conversely the
   three provenance fields without `vanishes` at the
   pinned proxy discharge nothing the assembly consumes.
2. **Precision budget is explicit.** `prec` (and guard,
   scaling exponent, pivot column/unit) travel as named
   parameters: `ortho_mod` forcing exact orthogonality
   is an error-budget argument (`prec ≥ 1` tail
   divisibility is C2's shadow, not C1's), and a field
   stated at unstated precision closes at any precision.
   Halving precision for S1b (`N ≥ 2e + guard`, stability
   at `N+10`, depth cap pre-registered) is part of the
   membership instance, cited from export flags, none of
   it recomputed by the finite check.
3. **Slice and prime are part of the statement.** Branch B
   `p = 3` S-centred slice, Branch A `3 ∤ t` two-disk
   `p = 3`, Branch A `3 ∣ t` `p = 5` multi-disk (one row
   gating all unknown disks simultaneously; intersection
   checked inside the D0 kernel before existence is
   assumed) are different C1 instances. A discharge at
   one prime/slice does not transfer; enlarging the slice
   or adding a disk is a new instance owed its own
   membership + compatibility discharge. Per-`t` endgame
   residues differ and are never templated.
4. **No GRH, no B1/B2a, in the type.** GRH-conditionality
   is a property of a discharge (uncertified ambient
   behind σ; Route A robustness needs the exported-kernel
   ⊇ true-Selmer direction stated, ambient-shrinkage is
   the dangerous direction). B1/B2a are sibling fields
   consumed by name and strength in the header (Stoll:
   B1-strong + B2a-rows + S1a/S1b/S1c; iso curves
   C19/t16/t17 additionally ALGEBRAIC-B2a-flagged until
   iso rows are replaced). Baking any of them into C1
   would hide which curves are unconditional (C7/t6/t8
   certify-backed) and which strength was used.
5. **True Coleman data is abstract in the finite leaf.**
   `colemanValue`/`ExactRow`/`SliceVanishing` are
   whatever vocabulary the fused field adopts; the
   exported D0 row never defines them. Identifying
   exported coordinates with `ω`-basis coefficients
   (basis factor folded exactly once, raw-dot reading)
   is part of a discharge construction (t8 step 1 audit
   is the template), not a definitional equality the
   transcription may assume.
6. **C1/C2/C3 travel together but discharge separately.**
   Shape/tail (C2) and disk reduction (C3 `diskOf_spec`)
   are named in every C1 claim sentence; a C1 discharge
   with C2/C3 still labelled is progress, not closure,
   and Coleman file sizes are unmeasured until one
   promotion lands end-to-end (the 68-theorem finite
   bridge measures cond2, not Coleman).

## 3. What discharges C1, per route

A discharge is a proof of a named instance: curve, prime,
slice/disk set, strength (slice/global), exact row,
precision budget, sub-fields covered, route, with
ceilings stated. Known routes, priced honestly:

1. **Stoll fused field (C1-slice; preferred).**
   `annihilator_vanishes_of_stoll` consuming finite
   cond1/cond2 checks (kernel basis, not RESULT booleans;
   verifier-recomputed inclusion `Y ∩ im σ ⊆ {0, σ(d0)}`,
   V0 before any cond2 consumption) + V1 exact lift +
   S1a/S1b/S1c labelled per curve (C7: S1a+S1c only,
   cond2 vacuous `ImEqPi2Gamma`, no placeholder `qSet`;
   C13: S1a+S1b+S1c + GRH-conditional ambient). No MW
   generators, no saturation index. This is the only
   route consuming existing data; t8 promotion steps 3–5
   (S1a/S1b/S1c labels main-supplied → single-row fused
   cert, full length-14 row → serialized Lean + axioms)
   is its first end-to-end template and size calibration.
2. **Route B finite-index log matrix (C1-global).**
   Independent classes spanning finite index in `J(ℚ)`,
   Ann = kernel of the log matrix, exhibited gate row
   re-verified, saturation status stated (2-saturation
   free at count `= s`, 3-saturation not). Staffed per
   logged cond1/cond2/gate failure only, never as a
   blanket programme; fewer than `s` classes is Route A
   with enlarged `Γ` or parity/CT, not dimension
   counting. No Magma licence: MW generator/saturation
   routes depending on it are pruned.
3. **GateCert3 shape/vanishes writeup (C7, then C13).**
   Obligation 0 proxy pin first, then V1–V7 + S1–S5
   against the pinned definition, C19 reusing the shapes
   once its `α_19`/cond2/iso replacement exist. A paper
   discharge in-repo counts as the labelled-field
   justification; Sage series numerics do not.
4. **Future Mathlib Jacobian/Coleman API (C1-global).**
   When/if it exists, C1 is the field it discharges and
   the statement shape above need not change. No such
   API at pin d13f23b7; not a staffing route today.
5. **No immunity-style weakening.** A field asserting
   conclusions are insensitive to row misidentification,
   ambient defect, or proxy choice would restate C1 at
   full strength under a weaker name (cf. B1 immunity
   ⟺ δ_class = 0). Exits are routes 1–3 discharge or
   explicit conditional carry with flags in-sentence.

## 4. What does NOT discharge C1

- Stage-1 D0-log row existence, kernel-dimension counts,
  gate pass counts, `A(2) = 1` on the truncation:
  necessary-not-sufficient; large D0 kernel can sit
  inside the gate hyperplane.
- cond2 production PASS / verifier ok=1 (t5/t6/t8
  certify-backed; C19/t10/t11/t12/t14 GRH-conditional
  Stage-1, not true-Ann), cond1 = 1 boolean without
  kernel basis: finite σ-layer facts; cond2 PASS does
  not imply vanishes (skips V0–V5).
- `ortho_mod` / minor-det finite shadows, basis audit
  PASS (retires convention shadow only), shadow
  congruences mod `p^prec` quoted as exact rows.
- Finite Lean checks of bridge assembly (`GateCert3`,
  exact-3, p3/p5 bridges EXIT:0): assembly arithmetic
  given C1/C2/C3, no relation to true Coleman values;
  supplied `gateValue`/`tail`/`diskOf` make the bare
  field vacuous until pinned (§2.1).
- Certify at the same curve (C7/t6/t8 unconditional
  ambient), B1/B2a discharge, neighbouring curves'
  instances, j0-pattern P₀ gate arguments (refuted;
  α₀-unit or `c_e` Newton polygon only).
- Dropping GRH / iso / S1a–S1c / Stage-1 flags in a
  downstream copy: silently upgrades the row and reverts
  the claim to provisional on sight.

## 5. Per-curve status at writing (2026-12-20)

- **C1 discharged (either strength): no curve.** Exactly
  four Stage-1 D0 rows (C7, C13, C19, t8), zero
  promotions / true-Ann assemblies, zero curves closed
  by Coleman. This sheet is the field type; no fused
  Lean instance exists.
- **First template:** t8 promotion steps 3–5 owed
  (steps 1–2 audit/design done: raw-dot reading,
  `c ≡ 19980 mod 3^10` shadow, α₀-unit; exact lift
  designed, not discharged). Until it lands, Coleman
  sizes are estimates.
- **GateCert3 curves:** C7/C13 shape/vanishes steps
  written (gatecert3 sheet) but Obligation 0 (pin
  `gateValue` + full row) blocks any discharge; C7
  first (unconditional, S1a+S1c), then C13 (GRH-labelled,
  S1a+S1b+S1c), C19 later (iso-row replacement first,
  `kerDimUpper = 7` never bare 6).
- **Cond2 landed ≠ C1:** t5/t6/t8 + C19/t10/t11/t12/t14
  cond2 finite layer done, all Stage-1 not true-Ann;
  C13 verifiers pass with bridge fold-in owed, C7 half
  open. t9 cond1 = 0 (`kerSigmaDim = 1`) blocks the
  Stoll membership route there regardless of cond2;
  t15–t18 cond2 still owed (t16/t17 iso-gated), so no
  C1 instance is even stateable at promotion strength
  there yet.
- **First consumers expected:** t8 fused cert
  (C1-slice, Branch A p3), C7 GateCert3 end-to-end
  calibration, then C13; C2 field-type sheet is the
  sibling next in queue if t8 promotion does not freeze
  both spellings.

## 6. Acceptance for a C1 discharge claim

Artefact self-describes (curve, prime, slice/disk set,
strength slice/global, exact row identity + basis/unit
factor, precision budget + pivot, sub-fields
exact/membership/value/compatibility covered, route
§3.1–3.3, proxy pin choice); claim sentence names B1/B2a
strength consumed, S1a/S1b/S1c or Route B span status,
GRH status, iso flags or their discharge, and C2/C3
status in the same sentence; STATUS/OBLIGATIONS updated
in the landing swarm, C1 rows split by
strength/curve/prime/slice, never wholesale, never by
neighbour analogy. A discharge recorded without strength,
exact row, or proxy pin is a ceiling-drop defect and
reverts to "Stage-1" on sight. Acceptance for "true Ann
done" per curve additionally requires the serialized
Lean field checked EXIT:0 with standard axioms in
scratch; anything less is Stage-1 and must be called
Stage-1.

## Friction footer

- Trouble: C1 currently exists as three landed spellings
  (`GateCert3.vanishes` over abstract integer `gateValue`,
  `annihilator_vanishes` over supplied `tail`/`diskOf` in
  two bridges) plus header prose, so the first fused
  transcription could bake row/value identification in
  definitionally — the B1/B2a failure mode again, with
  supplied-data vacuity on top; "true-Ann" also names two
  strengths (Stoll slice-vanishing vs Ann membership) and
  the Stage-1 truncation `[1,0,…,0]` reads as the row
  although orthogonality lives in the full 2g row, so a
  cond2 PASS or gate check invites being quoted as
  vanishing it does not touch.
- Rule: every C1 mention names strength (slice/global),
  curve, prime, slice/disk set, exact row (full vs
  truncation, basis factor, pivot unit, precision shadow
  labelled), membership route with S1a/S1b/S1c or span
  status, B1/B2a strength consumed, GRH/iso flags, and
  C2/C3 status in the same sentence; the field type above
  (exact/membership/value/compatibility as separate
  fields, `t`/`p`/`prec`/slice as parameters, abstract
  Coleman data, no GRH/B1 in the type, proxy pinned before
  discharge) is the shape to instantiate or explicitly
  supersede in writing before first use; discharges
  recorded per curve/strength/prime/slice in OBLIGATIONS,
  never wholesale.
- Expected effect: t8 promotion and C7 calibration have a
  field to carry instead of an implicit identification;
  Stage-1 rows keep their necessary-not-sufficient label
  until a named instance lands; no leaf quotes cond2,
  gate, or `ortho_mod` as Coleman closure while its C1
  provenance fields are still owed.
- Guessed: Lean vocabulary names (`AnnihilatorVanishes`,
  `ExactRow`, `SliceVanishing`, `colemanValue` target
  shape), whether `same_alpha` is a field or folded into
  `value_id` at transcription time, and which consumer
  (t8 fused cert vs C7 GateCert3) instantiates first.
  Not guessed: strengths, sub-debts, Stage-1/promotion
  counts, discharge routes, and ceilings, all read from
  the sheets and landed bridges cited above.
