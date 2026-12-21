# swarm108 — Coleman t8 true-annihilator promotion audit

Light audit only: grep/read of STATUS.md, OBLIGATIONS.md, drafts/.
No git/Lean/heavy/GHA/CAS run. H2 OPEN. Nothing in this sheet
moves a ceiling, percentage, or label.

## Verdict in one line

t8 is the closest Coleman row and still **not promoted**:
Stage-1 D0 row + cond2 finite layer + slice conjunction modulo
theory are banked; fused Lean true-Ann promotion is blocked
first on main-owned label text (`labels_missing=11`,
`lean_fused_ready=0`), then on the m/rKnown pins, fused
emission, serialized Lean check, axiom gate, and package
mutations — in that order. `true_ann=0`, `delta_paid=0`,
promotions=0, t8 not closed.

## What is actually banked (ceilings whole)

1. **Stage-1 export (swarm19, OBLIGATIONS P4).**
   `drafts/coleman_t8_p3_logD0_export_v2.json`
   sha256 `3beb4c57…a2c768`, RESULT exit=0
   schema=coleman_d0/v2 t=8 p=3 gate=alpha0_hol_mod3=1
   kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15
   stable=1 ortho=1 EXIT:0
   (`drafts/coleman_t8_p3_export_20261220.log`); self-test
   EXIT:0. Membership field literally "Stage-1 D0-only until
   cond2/Route-B promotion". Necessary-not-sufficient.
   Dimension guard: Stage-1 kernel_dim=13 (=2g-1, g=7) is
   **not** Selmer kerDim=3 (threshold 5, isoUsed=0,
   bnfcertify=1 unconditional ambient — lends nothing to
   GRH neighbours).
2. **Validator v2 PASS — Stage-1 only, by construction.**
   STATUS 2026-12-21 ~09:11 PST: "Coleman validator v2 PASS
   on t8 export (Stage-1, true_ann=0)". The validator
   (`drafts/coleman_validator_v2.py:602-605`) always prints
   `stage1=1 true_ann=0` with verdict PASS_ALL_DISKS /
   completeness FULL_STAGE1_EXPORT (or GATE_ONLY); original
   shape validator: PASS_ALPHA0_UNIT (α₀ mod3=1, primitive,
   K=10) / FULL_STAGE1_EXPORT EXIT:0
   (`drafts/coleman_t8_p3_validate_20261220.log`).
   A validator PASS can never be quoted as true-Ann
   (swarm93/95 landing audits). Gate is α₀-unit/c_e,
   discharged on the α₀-unit disjunct; c_e Newton polygon
   not computed/not needed on this disjunct; j0 unused and
   insufficient alone (no j0 constructor by design).
3. **Cond2 finite half.** Prod N=1280/1290 cond2=1 depth=4
   stable=1 calib=1 isoUsed=0 EXIT:0, Q-verifier ok=1
   (quote prod, never diag N=1400 pricing-only). Cond2
   landing does not by itself promote the Coleman row (P4).
   Bridge finite layer `cond2_t8`/`cond2_t8_excluded`
   Lean-checked EXIT:0, propext-only; S1a/S1b/S1c +
   Coleman/theory + curve_A wiring still owed.
4. **Coleman finite Lean layer CHECKED.**
   `drafts/h2_coleman_t8_finite.lean` sha256 `ba005bcd…3a78`,
   check EXIT:0 (`drafts/check_20261220_t8_finite.log`).
   Finite data only: alphaFull8 length-14, alphaHol8 prefix,
   ortho mod 3^10 shadow c=19980 (raw-dot; weighted
   49707/11880 rejected), pivot 44465, alpha0-unit.
   Not promotion, not true-Ann. Fused labelled field +
   assembly corollary NOT in this emission.
5. **Slice conjunction modulo theory.**
   `drafts/coleman_t8_promotion.py` recomputes Stage-1 row +
   cond1 (s=3, kerSigmaDim=0) + cond2 intersection
   ⊆ {0, sigmaD0} + pi2 + unconditional labels + pinned
   finite layer ⇒ `promoted_slice_modulo_theory=1`, but
   simultaneously `lean_fused_ready=0`, `labels_missing=11`
   (STATUS 09:11 fold; swarm93 assembly/LTS sheet same).
   Two strengths, one word "promoted" — never quote bare.
   Exact lift α = ω₀ + c·ω₁₃, c := -L₀/L₁₃, c ≡ 19980
   mod 3^10 shadow only; fused field asserts it, Lean does
   not construct it from the shadow.
6. **vKnownDim data half landed since swarm96 spec (swarm99).**
   `drafts/coleman_t8_vknown_basis_v1.json` sha256
   `3cd522e1…020b1d8c`, generator `--check` byte-identical
   EXIT:0, independent validator EXIT:0, mutations 19/19:
   vKnownDim=6 (=g-rKnown; hvKnown 6≤7, promotion
   1+2<6 ✓), jetRank=1 per disk (c₁=±a₀), pivot j*=2,
   coeff_prec=8, residuals mod 3^10 all 0. Ceiling in that
   sheet unchanged: true_ann=0, delta_paid=0; discharges at
   most C1 full_basis/jet_rank data half modulo the
   shadow=exact identification label (owed once at
   LogKernel/KnownPointC0). Validator+mutation harness are
   in /tmp only, not landed; main ratification that the
   header recording counts as swarm97 §6.1 ratification is
   still to confirm; docs supersession (§6.6) not done.

Stale-count warning: STATUS 09:02/09:09 "Stage-1 exports 4,
promotions/true-Ann/closed 0" predates the t5/t6/t10/t11/t14
Stage-1 validator-v2 landings recorded in drafts
(coleman_results_0920, swarm95 rows patch, banked logs
5085514…–5085655…), all likewise `stage1=1 true_ann=0`.
The t8-relevant invariant is unchanged either way:
promotions=0 everywhere; do not quote "4" as current total
without a fresh count, and do not let newer Stage-1 rows
imply t8 moved.

## Exact remaining gates, in order

Gate 0 is already passed (items 1–6 above). Everything
below is owed; a later gate cannot substitute for an
earlier one, and partial credit is named per field.

1. **Main label text — the binding blocker
   (`labels_missing=11`).** `drafts/gen_t8_promotion.py:150-164`:
   MAIN_LABELS = {L1, L3, S1a, S1b, S1c, shape} all None
   (row=log D0/sign/basepoint/Γ=⟨D0⟩; pairing=plain dot in
   ω-coordinates; σ identification unconditional isoUsed=0;
   halving completeness depth 4, N=1280/1290; Stoll Thm 2.1
   + saturation ⇒ vanishing; C2/C3 shape/disk/sign/c0 pins)
   and MAIN_DECISIONS = {b1_b2_disposition,
   fused_field_name_statement, p0_gate_field_name,
   build_mechanism, lead_spec_source} all None.
   Main supplies verbatim text or records a dated STOP
   naming the unstatable label; swarm invents none
   (paraphrase = unowned theory text). Each labelled field
   gets an OBLIGATIONS row cited by name in the fused field
   doc comment at structure creation (P4 step 3,
   swarm96 §6.2). Factual-labels diff is ready and
   apply-verified on /tmp (`drafts/build_t8_labels_diff.md`
   step 1: dry-run/apply/AST EXIT:0, None count still 11) —
   applying it changes emitted header bytes, so finite sha
   ba005bcd… stops being current and Check A is re-owed at
   the new sha before any quote.
2. **Numeral pins swarm96 §6.1 remainder:** m pin artefact
   (Cantor double-and-add in Mumford coordinates mod 3
   naming the reduction-killing multiple m and verifying it
   kills every consumed class — #C₈(F₃)=6 is the curve
   count, NOT m; inventing m is numeral shopping) **or**
   main-ratified known-point disposition for
   ExtensionByM/ZeroPointC0/CantorPrecision stating its
   vacuity honestly for known-point disks only; plus
   rKnown=1 citation (where D0≠0 / rank≥1 is proved in
   Lean — no draft read in swarm96 proves it; if citation
   fails rKnown is main-owed, not 1 by assertion); plus
   landing the swarm99 validator/harness durably and
   confirming §6.1 ratification. coeffVal 0 dummy labelling
   (v₃(c₀)=∞ has no Nat value; dummy 0, consumed nowhere,
   never quoted as v₃(c₀)) rides the discharge header.
3. **Fused emission.** Extend `gen_t8_promotion.py` (or
   successor): implement emit_fused() only after gates 1–2,
   refuse-to-emit asserts before any write, `--check`
   byte-identical, single-row length-14 fused cert, two
   TrueAnnihilatorPackage terms (one per gate disk
   known_y0_W1 / known_y0_W-1, lead signs c1=+1/-1 — one
   package for both disks is a misquote), 15 Prop parameters
   each a concrete named definition (never True/trivial/
   empty-slice; grep emission for `:= True` as a named
   check), no sorry/admit/axiom/native_decide/#-commands,
   minimal Mathlib imports. Forbidden: vacuous Prop/log
   fill, bare mod-3^10 congruence field, c_e/j0 claim,
   second normalisation, hand-copied tables.
4. **Serialized Lean check (Check B).** Main only, swarm
   quiesced, mem gate logged at launch minute; log header
   file/sha256/Lean 4.34.1/UTC/free; EXIT:0 mandatory,
   missing EXIT = unchecked (phi-t10 precedent). Interface
   file is currently UNCHECKED — its check is part of this
   slot; any interface byte change re-owes it. (GHA
   heavy-slot per-target parallel is the standing
   alternative per build sheet; either way EXIT+RESULT in
   artefact, missing RESULT = failure.)
5. **Axiom gate.** Scratch `#print axioms` on both package
   terms + both consumption corollaries, EXIT:0. STOP on
   sorryAx, ofReduceBool, unexpected Classical.choice/
   Quot.sound, or a labelled field appearing in an axiom
   list (hypothesis in wrong shape). Expected: finite
   lemmas axiom-free/propext-only; state propext if
   cond2_t8 consumed.
6. **Binding package mutations.** Scratch copies, original
   sha unchanged, per-mutation results quoted: six finite
   (19980→19981/→49707/→11880; d0LogRow8[13] 44465→44466;
   alpha[0] 1→3; length-7 truncation dot) plus gateE 1→2,
   vKnownDim:=13 (must fail hvKnown), deltaR:=0 (must fail
   hdeltaR), disk lead-sign swap. Any MUT_EXIT:0 = logged
   shape defect, reprice, never silently drop.
7. **Ceiling move + docs, same turn.** Only after 1–6:
   "t8 slice promotion banked, modulo labelled theory
   fields [named]" — still not "t8 closed" (C3/assembly
   corollary CurveSolA3 8 → False modulo labelled fields
   is a separate consumer; curve_A wiring, S1a/S1c
   identification for the bridge, and assembly fields
   remain). delta_paid moves only for delta actually
   discharged by the banked DeltaClassLe proof, quoted
   with its label. STATUS/plan/README/OBLIGATIONS/agents.md
   superseded in place same turn. Nothing
   committed/pushed/submitted without Jason approval
   (standing H2 scope as briefed by parent).

Pre-registered failure routing (swarm96 §6): basis dim <4
or jetRank breaking 1+2<vKnownDim would have killed e=1
promotion — swarm99 numbers (6, 1) pass, so this branch is
closed unless the identification label fails; m computation
contradicting known-point c₀ ⇒ stop, disk identification is
wrong, do not patch numerals; any acceptance item failing
leaves ceiling exactly at true_ann=0.

## Cheapest next executable step

Two different "nexts" — do not conflate:

- **Cheapest unblocking step overall (main, minutes, no
  compute):** supply the 11 MAIN_LABELS/MAIN_DECISIONS texts
  verbatim (gate 1), or dated STOP per unstatable label.
  Every swarm artefact since swarm93 has re-derived this
  same blocker; another design/label sheet pays nothing.
  Acceptance: `coleman_t8_promotion.py` RESULT flips to
  lean_fused_ready=1 labels_missing=0 (light python, pins
  unchanged) — that flip, not a sheet, is the measure.
- **Cheapest swarm-executable step while gate 1 waits
  (light python only, disjoint from labels):** the m-pin
  artefact (gate 2): Cantor double-and-add mod 3 naming m,
  verifying reduction-killing on consumed classes, with
  refuse-to-emit asserts, `--check` byte-identical,
  independent validator + mutations (m±1, wrong-disk,
  #C(F₃)=6-as-m trap must fail), RESULT+EXIT quoted.
  In parallel, land swarm99's /tmp validator+harness at a
  durable drafts/ path so §6.1 evidence survives. Neither
  moves true_ann; both remove gate-2 excuses so gate 1 is
  the sole critical path. Do NOT apply build step-1 factual
  diff before gate 1 lands unless main wants the Check A
  re-owed churn — it buys header text, not promotion.

Explicitly not next: re-running validator v2 / Stage-1
export (already PASS, true_ann=0 by construction), another
promotion-count or label-options sheet, raising prec/guard,
or starting t6/t10 promotion ahead of t8 (t8 is the pilot;
its label set is the template).

## Ceilings (quote whole or not at all)

t8 Stage-1 D0 row, α₀-unit gate PASS on known-pair disks
known_y0_W±1, slice y≡0 mod 12, prec10/guard15 stable,
kernel_dim=13 ≠ Selmer kerDim=3, unconditional ambient
(bnfcertify=1, isoUsed=0) lends nothing to GRH neighbours,
cond2 prod N=1280/1290 finite layer only, shadow c=19980
mod 3^10 only, vKnownDim=6/jetRank=1 data modulo
shadow=exact identification, slice-true-Ann modulo labelled
theory fields only, lean_fused_ready=0, labels_missing=11,
true_ann=0, delta_paid=0, promotions=0, t8 not closed,
H2 open, nothing uploadable to Left to Solve from t8.

## Friction footer

- Trouble: "promoted" names two strengths (slice modulo
  theory =1 vs fused Lean ready =0) and STATUS counts
  ("Stage-1 exports 4") go stale as new Stage-1 rows land,
  so grep audits keep re-litigating what moved. Rule:
  verdict fields always name strength
  (promoted_slice_modulo_theory / lean_fused_ready /
  labels_missing together), and any count quoted carries
  its fold date; measure = labels_missing flip, not sheets.
- Trouble: gates 1–2 are main-owned text/pins, yet swarm
  slots keep producing label-adjacent sheets (build diff,
  label options, queue exact) that cannot fill them.
  Rule: swarm t8 slots only on gate-2 executable artefacts
  (m pin, landed validator) until labels_missing=0;
  label sheets are STOP skeletons, next artefact must be
  main verbatim picks or the m-pin RESULT.
- Guessed: nothing factual. Measured: read/grep only this
  slot (STATUS 09:11 fold, OBLIGATIONS P4 + t8 finite
  delta, coleman_t8_promotion.py, gen_t8_promotion.py
  :150-164, coleman_validator_v2.py:602-605,
  build_t8_labels_diff.md, swarm96 §6, swarm99 result).
  No script was run; labels_missing=11 is as recorded in
  STATUS/drafts, not re-measured this slot.
