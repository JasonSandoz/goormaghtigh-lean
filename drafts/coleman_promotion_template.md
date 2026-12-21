# Coleman promotion template — t8 shape generalized to C7/C13/C19/t6 (swarm54 9/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. This sheet authorises
no run: main owns sequencing, Lean checks are main-only serialized
(one at a time, swarm quiesced), one heavy CAS at a time.

Sources of record: `drafts/t8_promotion_exec.md` (the template
instance; steps 3–5 exact), `drafts/coleman_trueann_v2.md`
(five-part assembly, ceilings, queue), `drafts/coleman_c7_gatecert3_next.md`,
`drafts/coleman_c13_row_plan.md`, `drafts/coleman_t6_real_row_exec.md`.
Per-curve sheets named in §5 stay authoritative for their curve's
numbers; this file fixes only the shared shape and the deltas.
Where a number below disagrees with a landed RESULT/EXIT log, the
log wins and this sheet is superseded in place, not stacked.

**Counts at writing: Coleman Stage-1 exports = 4 (C7, C13, C19,
t8); promotions / true-Ann assemblies = 0; curves closed by
Coleman = 0; H2 open.** t6 has no Coleman row yet (§5.4), so it
is a template *consumer-in-waiting*, not a fifth export. No second
promotion shape is staffed before the t8 instance lands or exits
as a logged shape defect (`t8_promotion_exec.md` §5); every curve
below copies that shape or records why it cannot.

## 1. The five parts (never substitutes)

Promotion of a curve = closing all five, in this order of
*dependence* (parts (i)/(iii) may land in either order):

- **(i) Stage-1 gate row.** Finite named row annihilating log D0
  to exported precision, gate certified **on the named row**
  (α₀-unit, A(2)-unit, or c_e Newton polygon per branch/prime —
  never j0 sets, never dimension counting). Ceiling alone:
  "Stage-1 row on disk, necessary-not-sufficient".
- **(ii) Exact lift.** One linear equation ⟨α, log D0⟩ = 0 over
  ℚ_p solved exactly via a **unit pivot** in the exported log row:
  α = α_hol^target + c·ω_pivot, c := −L_target/L_pivot, shadow
  c ≡ (exported last coefficient) mod p^prec. Designed ≠
  discharged: the lift is discharged only when part (v)'s fused
  field carries it. Never quote the shadow coefficient as the
  exact coefficient without "mod p^prec shadow" attached.
- **(iii) Stoll cond1/cond2 membership.** q_computed prod +
  Q-verifier ok=1, or the vacuity route where it genuinely applies
  (C7 only, §5.1). Ceiling alone: "cond2 PASS, Stage-1/halving
  not true-Ann" + per-curve labels whole. Diag rows are pricing
  data, never PASS.
- **(iv) Theory labels + shape.** L1/L2/L3, S1a/S1b/S1c, shape
  pins, B1/B2/C1/C2 disposition (§3) — main-supplied text, never
  swarm-filled, each with an OBLIGATIONS row.
- **(v) Lean instantiation.** Generator-transcribed finite layer +
  one fused labelled field + assembly corollary, serialized
  EXIT:0, axiom gate, pre-registered binding mutations (§4).

"Both halves landed, promotion owed" = (i)+(iii) on disk only.
"True-Ann-on-the-slice" requires (i)–(v) with labels stated in
the same sentence. "Curve closed" additionally needs bridge/LTS
wiring, outside every promotion slot. Unconditionality
(bnfcertify=1: C7, t6, t8) lends nothing to GRH neighbours;
no label is imported across curves, ever.

## 2. Preconditions before any curve's slot opens

1. **t8 instance landed or defect-logged.** A shape defect found
   at t8 reprices every consumer below before it starts.
2. **Pins re-verified by hash at consumption; drift = STOP.**
   Author-recomputed 2026-12-20 (main re-pins in the generator
   and check-log headers; never edit a pin to fit):
   - `drafts/coleman_t7_p3_logD0_export.json`
     `02a8a69115c52bb171e7f0158dd01a93877ec4a8eaff234e561b036a02d4701b`
   - `drafts/coleman_t13_p3_logD0_export.json`
     `8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f`
   - `drafts/coleman_t19_p3_logD0_export.json`
     `3b246734a49bcd7c03a8add400297ab85662c97d48aacc4888a7bb599ca587c3`
   - `drafts/h2_stoll_cond2_bridge.lean` (68 thm, header-gate fold
     landed) `f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`
     — note this supersedes the `dd0514a3…` pin inside
     `t8_promotion_exec.md` §1 (header-only change, bodies
     byte-identical); t8's slot must re-pin, not quote the stale sha.
   Plus, per curve: Selmer export, cond2 q-export, exporter,
   validator, and the curve's §5 sheet, hashed the same way.
3. **RESULT/EXIT lines present in their logs** (export, validator
   `--strict`, cond2 prod, Q-verifier). Missing RESULT = failure
   even on EXIT:0.
4. **Slot discipline:** no Lean/CAS job running; MemAvailable
   ≥ 300Mi gate computed and logged before any Lean slot (defer
   below, never lower to fit); `lean` by exact path
   `~/.elan/bin/lean`, echoed in every check-log header (bare
   `lean` died EXIT:127 once); gp/Sage likewise by exact path.
5. **Schema conformance decided before transcription.** Branch B
   rows (C7/C13/C19) predate `coleman_d0/v2`: they carry
   `annihilator_rows_mod`/`gate_row`/`A_full_mod3`, no
   `alpha_full`/`basis_factor` list/`membership` fields. Either
   a conforming re-export (one serialized CAS slot, cap 900s
   judgement, validator `--strict` + eyeball pins + sha256 in the
   same slot) or a generator that reads the legacy shape with
   refuse-to-emit asserts naming every field it consumes — main
   decides and records; hand-patching JSON is forbidden either way.

## 3. Theory labels (main-supplied; template fixes the list)

Same label set as `t8_promotion_exec.md` §2, instantiated per
curve. Each label: OBLIGATIONS row at structure creation, cited
by name in the fused field's doc comment, travels in the same
sentence as any claim it supports, discharged by no finite check,
verifier ok=1, or neighbouring curve's label.

- **L1 (row = log D0).** Exported log row is the common-scalar-
  scaled reduction mod p^prec of Coleman log D0 (sign/basepoint
  convention stated), Coleman D0 = Stoll Γ generator (d0Coords +
  `sigmaD0_<curve>_eq` evidence). Most consequential label: a
  unit-multiple mismatch leaves c defined but kills the wrong
  class. Common scalars (halving, p^s scaling) cannot affect c.
- **L2 (basis convention).** Pairing is the plain dot in
  ω-coordinates; `basis_factor` (2·4^(i+1−t)) folded into the log
  row exactly once, never re-applied. At t8 this is an audited
  code fact; **at every other curve it is an audit still owed**
  (precompute the weighted/inverse shadows first, then code-lookup
  decides — the t8 audit's rule; a fourth residue = STOP, never
  fit). Residual Sage-basis pin `X^i dX/(2V)` carried (common
  factor-2 error cancels in c; per-index discrepancy would not).
- **L3 (pairing form).** ⟨·, log D0⟩ is the plain dot; no
  cup-product/residue matrix intervening.
- **S1a (σ identification).** Exported σ is Stoll's σ (δ₂/B2a
  coordinates; ambient ⊇ Sel⁽²⁾ exhaustive), with the curve's
  GRH/isoUsed/depUsed status stated — never imported from a
  neighbour (t6's depUsed=1 and C19's isoUsed=1 are theirs alone).
- **S1b (halving completeness).** qSet ⊇ q(i(X)+Γ): depth, N/N+10
  stability, constancy modulus, loss-gate wording (exact /
  benign-tolerance / amended — quote the one that was met).
  State explicitly: Q-verifier PASS does not check
  constancy/residuals; `cond2_<curve>` is the finite intersection
  check only. **Vacuity curves (C7) have no S1b** — say so, and
  never let a validation artefact import one (§5.1).
- **S1c (Stoll Thm 2.1 + saturation ⇒ vanishing).** Exact form
  cited; cond1+cond2 ⇒ i(P) ∈ Γ̄ on the slice; saturation + log +
  pairing ⇒ F_α(P) = 0. Route B generator search only on a logged
  Route-A failure (precision EXIT:4 is not that failure; no Magma).
- **Shape pins.** Slice ⊆ Stoll disk written out; Coleman disks
  enumerated for the branch/prime (known vs unknown, ramified
  centres, slice-disjointness argued, not assumed); one row gates
  **all** unknown disks (intersection dimension reported before
  the named row where the gate is multi-disk); lead coefficients
  c₁ = ±α₀ sign-asserted per centre (finite check is
  sign-insensitive; the pin is theory); c₀ = 0 exactly where the
  shape needs it; tail/series identification labelled theory (no
  Mathlib Coleman library; Sage numerics are not a shape
  discharge); diskOf shrunk to proved lemma if possible, else
  labelled field. One normalisation shared by shape and vanishes;
  any rescale of α is a new sheet.
- **B1/B2/C1/C2 disposition.** Main records which apply, field
  names, or explicit not-applicable with reason, before part (v).
  Silence is not a disposition.

A label that cannot be stated exactly pauses promotion at that
gate; finite layers remain banked as finite data.

## 4. Lean instantiation (part v) — shared shape

File `drafts/h2_coleman_<curve>_promotion.lean` (main pins name;
`.lean.txt` staging acceptable if recorded). Minimal imports only,
never `import Mathlib` wholesale. Main records before generation
whether root/cond2 bridges are importable modules or standalone
(copy bodies, do not import, and say so) — a build-mechanism
question, not to be discovered mid-check.

**Shape decisions recorded in the header before generation**
(t8 §3.1, generalized):

1. **Full-length row mandatory.** Orthogonality shadow lives at
   full length 2g. Forbidden: holomorphic truncation instantiated
   as the log cert (dot ≢ 0 — fails), empty/genCount=0 fill
   (passes vacuously, destroys provenance).
2. **Single-row fused cert.** Rank dropped; one gate-unit row +
   vanishes + shape excludes the slice. Forbidden substitutes:
   vacuous log fill, two-row rank substitution, Selmer kerDim
   quoted as a rank bound, second kernel row without its own C1.
   (Branch B GateCert3 is the existing instance of this shape —
   §5.1 — reuse it, do not invent a parallel one.)
3. **kernel_dim = 2g−1 (D0-log) ≠ Selmer kerDim**, stated in the
   header with both numbers; conflating them voids the slot.

**Generator-transcribed finite layer** (cond2-bridge style:
refuse-to-emit asserts + `--check` byte-identical; no hand-copied
row tables). Asserts before any emission (exit 1, output
untouched): input shas = §2 pins; schema/t/p/g/prec/guard;
kernel_dim, gate flags, stability/ortho as exported; named row
length 2g and exact coefficients; log row length 2g and exact
coefficients; scaling exponent/min valuation; **raw dot ≡ 0
mod p^prec recomputed in the generator, weighted shadows refused**
(convention regression ⇒ back to the L2 audit, not a number
patch); pivot unit (¬p∣pivot, gcd with p^prec = 1); gate-unit
lemma value; Selmer side (kerDim/thr/kerDimUpper/isoUsed/depUsed/
d0Coords/certify status); q-export `selmer_json_sha256` = the
Selmer pin halving consumed (Gate T hash chain). Kernel basis
transcribed only if an ortho-of-basis claim is made — default no.

Finite lemmas `decide +kernel`, no `native_decide`, no
sorry/admit/axiom/macro/syntax/elab/attribute/#-commands in the
emitted file (`#print axioms` only in the scratch file): length/
prefix pins, `ortho_mod_<p>pow<prec>` (state the exact form the
doc comment quotes), `pivot_unit`, gate-unit lemma, per-disk lead
coefficients satisfying the shape's `lead_spec`.

**One fused labelled field** `annihilator_vanishes_of_stoll_<curve>`
(main pins name/statement): exact α ∈ H¹_dR⊗ℚ_p with the target
holomorphic part exactly, ⟨α, log D0⟩ = 0 exactly, F_α = 0 on the
slice — via c := −L_target/L_pivot, S1a/S1b/S1c (or vacuity,
§5.1), Γ=⟨D0⟩, saturation. Doc comment cites in order: exact-lift
ratio/shadow, L1–L3 with L2 audit outcome, S1a/S1b/S1c, cond2 tag
+ prod N + verifier log, GRH/certify status, iso/dep labels,
shape pins. Never a vacuous `Prop`, never sorry/axiom, never a
field asserting only the mod-p^prec congruence (the known failure
mode). Lean has no Coleman log: c ∈ ℚ_p is asserted, not
constructed in-Lean from the shadow, and the doc comment says so.

**Assembly corollary** `<CurveSol> → False` modulo the labelled
fields, via the branch's checked series lemma. Wiring into
`curve_A`/`curve_B` dispatch is a separate last gate.

**Serialized checks (main only):** Check A finite layer, Check B
fused+assembly (only after A EXIT:0 at the same finite bytes; any
byte change re-owes A), axiom-gate scratch (finite lemmas
axiom-free or propext-only stated per theorem; red flags
`sorryAx`/`ofReduceBool`/unexpected `Classical.choice`/`Quot.sound`
= STOP; the fused field appearing in an axiom list means the
shape is wrong), mutations on scratch copies with **pre-registered
binding labels, quoted per-mutation, never bare "mutations
EXIT:1"**. Mutation set, generalized from t8 §4.2: shadow
coefficient +1; shadow → weighted shadow; shadow → inverse-
weighted shadow; pivot entry +1 (unit lemma breaks); gate
coefficient → p·(unit) (gate-unit lemma breaks); holomorphic-
truncation dot stated ≡ 0 (proves full row load-bearing). A
mutation that passes is a logged shape defect: reprice before
quoting, never silently drop it. Log names
`drafts/check_<date>_<curve>_promotion_{finite,fused,axioms,mutations}.log`,
headers echoing file, lean_path, mutations_pre_registered, sha,
memory gate, EXIT, elapsed. Missing EXIT/RESULT line = failure
even on process exit 0.

**Exit, exactly one of:** Pass (A+B EXIT:0 at pinned shas, axiom
gate clean as pre-stated, mutations binding as pre-registered,
`--check` byte-identical, labels + OBLIGATIONS rows in place, docs
updated same turn — STATUS/plan/README/OBLIGATIONS/agents.md +
true-Ann sheet row, supersede in place) with the quotable-whole
string of §6; or logged shape defect repricing later promotions.
Anything short leaves the §1 ceilings and counts unchanged.
Nothing committed/pushed/submitted without Jason approval.

## 5. Per-curve deltas

### 5.1 C7 — calibration assembly (Branch B template; second after t8)

- Halves: Stage-1 row + cond2 **vacuous** (`im_eq_pi2Gamma`,
  s=1, kerSigmaDim=0, σ(D0)=e₁₁≠0). Unconditional (bnfcertify=1),
  isoUsed=0, GRH=0, cond1=1. Cleanest Branch B case; do not
  flatten with C13/C19.
- Row: `coleman_t7_p3_logD0_export.json`, g=6, nbasis=12,
  prec10/guard8, kernel_dim=11, gate row index 0 =
  `[1,0,…,0,45792]`, A_full(2)≡A_hol(2)≡1 mod 3, ortho_mod_ok=true,
  log row last entry 61 (scaling exponent −1), minor det_mod=1.
- **Shape already exists:** GateCert3 finite layer checked EXIT:0
  (`h2_coleman_gate_bridge.lean`, `gateCert7`, row `[1,0,0,0,0,0]`,
  A(2)=1); `shape`/`vanishes` are abstract fields, `gateValue`
  unpinned. Deltas vs template: (a) blocking decision first —
  pin `gateValue` (ℚ₃/ℤ₃ restatement vs explicit ℤ proxy; a proxy
  defined only up to its conclusions is circular, forbidden) and
  full-row vs truncation (exact c₇ ≡ 45792 mod 3¹⁰, c₇≡0 mod 3
  required for the checked gate's compatibility; if c₇≢0 mod 3,
  stop and restate the gate, never absorb a unit into the tail);
  (b) **no S1b** — vacuity is the membership proof; the validation
  artefact (`stoll_q_c7_export.json`, tag `q_computed_validation`)
  is plumbing licence only, never "proved by halving", and
  dropping its VALIDATION-ONLY tag imports S1b — refuse;
  (c) L2 audit owed (shadows from basis factors 2·4^(i+1−7)
  precomputed before lookup); (d) gate is A(2)-unit on the
  ramified S-disk (y≡2 mod 3, centre Hensel root r, w=W), not
  α₀-unit on known disks — lead lemma is b0=2A(2) unit.
- Ceiling until exit: "both halves landed, promotion owed;
  GateCert3 shape/vanishes abstract". Not C7 closed, not wired
  into `curve_B`.

### 5.2 C13 — GRH + [269] (promote on C7 template, label gates first)

- Halves: Stage-1 row + cond2 q_computed prod, Q-verifier PASS on
  record (ok=1, self-test PASS; bridge gate 1 C13 half discharged,
  gate 2 adjudicated — header fold landed, bridge sha §2).
  **GRH-conditional**; δ_unit=0, δ_class≤8 is the rank-bound debt
  (slack 8), separate from promotion.
- Row: `coleman_t13_p3_logD0_export.json`, g=12, nbasis=24,
  prec10/guard8, kernel_dim=23, gate row `[1,0,…,0,19476]`,
  A(2)≡1 mod 3, ortho_mod_ok=true, scaling exponent −2.
  Non-conforming legacy shape: conforming `coleman_d0/v2`
  re-export + Branch-B validator owed before transcription
  (`coleman_c13_row_plan.md`), or legacy-reading generator per
  §2.5 — main decides; no hand-patch either way.
- Deltas: (a) **[269] completeness debt travels** — omitted
  model-bad prime justified under the 269 rule before import;
  do NOT gate on `--canonical` (canonical FAIL is that known
  debt); exporter-asserted quadpair/divpoly certs labelled;
  (b) S1a carries GRH + [269]; S1b real (s=2, kerSigmaDim=0 —
  first real cond2 gate, not vacuity); (c) L2 audit owed;
  (d) A(2)-unit S-disk gate as C7, centre r≡448697 mod 3¹²,
  g′(r)≡7 mod 9; no c0 anywhere (present-empty, not absent);
  cond2 halving disk (y≡4 mod 8, p=2) never merged into p=3
  gate_disks.
- Ceiling: "both halves landed, promotion owed; GRH + [269]".
  Promotion does not remove GRH; δ_class≤8 (conditional on
  2-tower finiteness if GS-derived, same sentence) is its own gate.

### 5.3 C19 — GRH + iso row (last of the Branch B three)

- Halves: Stage-1 row + cond2 q_computed prod N=200/210, verifier
  ok=1. **GRH, isoUsed=1, quote kerDimUpper=7, never bare
  kerDim=6**; δ_unit=0, slack (honest) 9.
- Row: `coleman_t19_p3_logD0_export.json`, g=18, nbasis=36,
  prec10/guard8, kernel_dim=35, gate row `[1,0,…,0,28917]`,
  A(2)≡1 mod 3, scaling exponent −4 — **but `ortho_mod_ok=false`
  in the export as pinned**. That flag must be adjudicated before
  any transcription: either a conforming re-export whose ortho
  recomputes true, or a written derivation of which dot the flag
  tested and why the raw dot the generator recomputes (§4) is the
  right one. Transcribing past a false ortho flag on the strength
  of the gate row alone is forbidden.
- Deltas: (a) **iso-row trust gate first** — true row or B2a
  justification before cond2 is quoted beyond finite data; S1a
  carries GRH + ALGEBRAIC-B2a iso row; (b) legacy-shape decision
  as C13; (c) L2 audit owed; (d) A(2)-unit S-disk gate as C7/C13.
  Strength ordering C7 (vacuous-unconditional) > C13
  (q_computed-GRH-[269]) > C19 (q_computed-GRH-iso) is never
  flattened in quoting.
- Ceiling: "both halves landed, promotion owed; GRH + iso row,
  kerDimUpper=7".

### 5.4 t6 — no row yet (template consumer-in-waiting; Branch A p5)

- Halves: cond2 prod + verifier ok=1 landed; **no Coleman export
  exists** (`coleman_t6_p5_logD0_export.json` absent at writing).
  Unconditional (bnfcertify=1) **but depUsed=1**, kerDim=3=thr
  **zero slack**. Promotion cannot open until part (i) lands;
  this section pre-registers the deltas so the row, when it
  lands, is born template-shaped.
- Row slot (per `coleman_t6_real_row_exec.md`): p=5 (3∣t), g=5,
  nbasis=10, slice y≡0 mod 12, gate_disks = all 3 affine disks
  (known pair (0,±1) + ramified (1,0) mod 5), c0 disks = ramified
  only. Exporter does not exist yet (validator + spec do);
  schema decision pre-coding (validator-native v1 + additive v2
  metadata, deviation logged; do not patch validator mid-slot).
  Ramified endpoint P*=(r,0) integral expected-not-observed —
  probe gate inside the CAS slot, fallbacks pre-registered.
  **Clean intersection may be empty** (α₀ and c0 functionals
  jointly hitting units unknown until data exists): empty ⇒
  evidence JSON + routing, not a failed curve, not a prime switch
  (no backup prime at t6). Guard matching by unit scaling, drift
  ⇒ UNCERTIFIED_GUARD_DRIFT, never relax congruence to mod 5.
- Deltas vs t8 template once row lands: (a) gate is **joint**
  α₀≡c0≡1 mod 5 (multi-disk), not α₀-unit alone — finite lemmas
  include c0 unit + combo reproduction; mutations include c0
  coefficient flip (binding=c0-unit lemma); (b) L2 audit owed at
  p=5 (basis factors are 5-adic units; shadows precomputed);
  (c) S1a carries depUsed=1 + zero slack, quoted with every t6
  claim; S1b real; (d) p5 shape/diskOf_spec owed (no p3 bridge
  reuse); (e) exact lift pivot is in the length-10 row at p=5 —
  prec/guard as exported, never t8's 10/15 transplanted.
- Ceiling until row lands: "cond2 done, Coleman row owed".
  After: "both halves landed, promotion owed; depUsed=1, zero
  slack". Unconditionality sourced to certify log, never to a
  halving log's GRH tag.

## 6. Quotable-whole exit string (template)

> "<curve> true-Ann-on-the-slice (Route A/Stoll): exact
> α = <target> + c·ω_<pivot> ∈ H¹_dR⊗ℚ_<p>, c := −L_<target>/L_<pivot>,
> shadow c ≡ <coeff> mod <p>^<prec> (raw dot, basis-factor
> code-audited), ⟨α, log D0⟩ = 0 exactly, F_α vanishes on <slice>;
> <GRH/certify status>, <gate> unit, prec<prec>/guard<guard>
> stable, cond2 <tag> verifier ok=1 <or vacuity route>;
> <iso/dep/[269] labels>; modulo labelled L1/L3, S1a/S1b/S1c
> <or vacuity>, shape fields; finite layer EXIT:0, axioms as
> recorded; not wired into curve_<A/B>, <curve> not closed,
> H2 open."

Every bracket filled from the curve's pinned artefacts; a string
with a bracket left, a label dropped, or a neighbour's status
substituted is not quotable.

## 7. Failure routing (shared)

- Pin drift ⇒ STOP, re-issue the curve's sheet against the new
  artefact; never edit a pin, JSON, or Lean table to fit.
- Label unstatable / S1a–S1b audit defect ⇒ label travels,
  promotion pauses at that gate; finite layers stay banked.
  Enlarging Γ restates S1c + orthogonality target before use.
- Generator refusal ⇒ transcription/input bug until proved
  otherwise; fix generator or provenance, never weaken an assert.
  Weighted-shadow refusal = convention regression ⇒ L2 audit.
- `decide +kernel` failure ⇒ transcription bug until proved
  otherwise; regenerate byte-identically, never hand-merge.
- Axiom red flag / non-binding mutation ⇒ §4 shape-defect exit;
  do not quote the affected lemma; reprice remaining consumers.
- Coleman re-export (where §2.5/§5 requires one): single
  serialized CAS slot, cap 900s judgement, expiry = record +
  reprice, never silent extension; validator `--strict` + eyeball
  pins + sha256 same slot or it did not happen; fresh export
  under a new name, sheet re-issued against the new sha.
  Gate-failure routing: c_e polygon rows → subdisk refinement →
  backup prime (new bridge cost) → Route B only on logged
  Route-A failure. No silent cap extension on EXIT:4/124.

## Friction footer

- Trouble: a template sheet invites copy-paste promotion —
  t8's numbers (prec10/guard15, pivot 13, α₀-unit, unconditional,
  isoUsed=0) silently becoming C7/C13/C19/t6 defaults. Rule
  applied: shared shape in §§1–4 contains no curve numbers;
  every number lives in §5 under its curve, with the three
  traps named where they bite (C19 `ortho_mod_ok=false`, C7
  vacuity/no-S1b, t6 joint α₀+c0 gate + no row yet). Expected
  effect: a consumer slot that transplants a t8 value fails its
  own §2 pin/§4 assert instead of passing finite checks.
- Trouble: Branch B legacy exports look "landed" beside t8's
  v2 export, so schema conformance gets discovered mid-
  transcription. Rule applied: §2.5 forces the re-export-vs-
  legacy-generator decision before the slot opens, per curve.
  Expected effect: no hand-patched JSON, no generator quietly
  reading fields nobody asserted.
- Trouble: L2 was audited at t8 only, but the template language
  ("basis-factor code-audited") reads as if it were audited
  everywhere. Rule applied: §3 L2 states the audit is owed at
  every other curve, shadows precomputed before lookup, fourth
  residue = STOP. Expected effect: convention regression at
  C7/C13/C19/t6 surfaces as refusal/mutation failure, not a
  silent rescaling of c.
- Guessed: file names in §4 (main pins at staffing), log dates,
  B1/B2 dispositions, whether C13/C19 take re-export or legacy
  generator (§2.5). Nothing measured by author beyond hashing
  the §2 pins and reading the named sheets/exports; all counts,
  caps, congruences, and label strings inherited from sources
  and stale on the next landing.
