# swarm95 — C13 final acceptance slot spec (after C0 + gamma)

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/
downloads by author, no CAS run, nothing dispatched by
this file. This specifies the separate final-acceptance
slot named in `drafts/swarm95_c13_dispatch_brief.md` §5,
implementing `drafts/swarm95_c13_relaxed_check_design.md`
§§4–6. It runs only after C0 `ok=1` and light-gamma
`c2_ok=1` are both on record; it computes the one
remaining bit, `star_extra`, and prints exactly one of
the dim-2 PASS line set or the dim-3 STOP line set (or a
named inconsistency STOP). Until its lines print fresh,
labels verbatim: `[269]`, GRH, `delta_paid=0`,
`poitou_owed=1`, `grh=1`; ceiling `dim Sel_L ∈ {2,3}`
given GRH + B2a. H2 OPEN.

## 0. Entry gate — all machine-checked before any CAS

Slot is void / STOP `reason=input_pin` + `EXIT:1`, no
CAS, if any of the following is absent, placeholder, or
mismatched in the slot log header as recorded by main:

```
DECISION c13_final_acceptance cap=<N>s cap_name=<name> cap_source=<where named>
DECISION c13_final_acceptance signoff_dispatch_brief=<name/date> signoff_relaxed_design=<name/date>
DECISION c13_final_acceptance pins export_sha256=<full sha256> exporter_sha256=<full sha256>
DECISION c13_final_acceptance c0_artefact_sha256=<full sha256> gamma_artefact_sha256=<full sha256>
```

plus verbatim consumption lines, copied from the prior
slot's terminal output (not paraphrased, not stale from
any other run):

```
RESULT c13_269_primes c=<c> types=<[(e1,f1),...]> twin_idx=<t> twin_f=2 beta0_val_twin=1 beta0_val_other=0 factorpadic_degrees_match=1 ok=1
RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
```

- This slot sets no cap number and raises none; caps
  frozen. Unnamed cap = `input_pin` STOP. Timeout at
  the named cap = `reason=timeout` + `EXIT:124`, cost
  class, never converted, no retry at a higher cap,
  no escalation in-slot (no `bnfsunit`, no
  `bnfcertify` — its `EXIT:124 @3600s` stands).
- `P_twin` is consumed only by `twin_idx` + C0 artefact
  sha; `γ` only by coefficients/denominators in the
  gamma artefact (raw and, if adjusted, final) +
  artefact sha. Re-deriving `γ`, re-running extraction,
  or substituting `β₀ = 14 − θ` for `γ` voids the slot.
  In the vacuous branch on record `𝔰 = 𝔟 = 1`, so the
  C2 certificate consumed is `(γ) = P_twin` exactly in
  the maximal order, `|Nγ| = 269²`, `φ(γ) = e_twin`,
  `γ ∉ U_S`, `β₀` negative control rejected.
- Export consumed is pinned by `export_sha256`
  (expected prefix `b7140d91…`; exporter `2219851f…`).
  Prefix-only pins are unfilled. Sha re-verification
  opens the log; mismatch = `input_pin` STOP.
- Forbidden throughout, as before: Dedekind at 269
  (index prime, `index = 1101824 = 2^12·269`;
  `[(1,2),(23,1)]` is never the splitting type),
  power-basis reduction mod 269 anywhere (including
  the `γ` star entry), `θ`/`z = 1/θ` convention drift
  (`θ` a root of `g = x^25 + 4*sum(i=0,24,x^i)`).

## 1. Reproduced-`M` control (before any `γ` row value)

Pin the exported system: ambient `U_S` dim 45, basis
`a₀…a₄₄`, `M` 45×45, rank 43, `ker M = ⟨α₀, α₁⟩`,
`α₀ = a₀a₂`, `α₁ = a₆a₁₀a₁₁`. The same code path that
will evaluate rows on `γ` must first reproduce `M`
exactly from the `a_j`: entry-identical to the pinned
export, rank 43, ker supports `{0,2}` and `{6,10,11}`.
Any mismatch = STOP `reason=repro_mismatch` + `EXIT:1`
(stale-basis / machinery audit; ceiling unchanged, no
`γ` values computed or quoted). Row functionals, as in
`M`, nothing added or dropped:

- norm rows: `v_ℓ(N·) mod 2` for `ℓ ∈ S_fin =
  [2, 3, 538073, 1167482317, 3456875449,
  140841385373621]`, plus sign row;
- local rows at `v ∈ S_fin`: Cassels pairing against
  the exported beta spans (dims `12/8/5/5/3/5 =
  dim Im_v`, B2a).

## 2. `star_extra` computation

(★) row: `★(x) = ⟨x, β₀⟩_269 = ∏_{P|269}
nfhilbert(nf, x, β₀, P)`, `β₀ = 14 − θ` as local
witness / functional only — never a column.

1. Evaluate `★` on all 45 `a_j` (Hilbert product;
   tame-formula cross-check
   `Legendre(Norm_{F_269²/F_269}(x mod P_twin))` for
   units). Required: `★(α₀) = ★(α₁) = 0` exactly
   (audit §3 reproduced; in `F₂` row terms star row
   vanishes on `ker M`), and `★` nonzero somewhere on
   the ambient norm kernel (internal control that the
   row is not identically zero / vacuous).
2. Evaluate the §1 row functionals and `★(γ)` on the
   pinned `γ`. `γ` is not a unit at `P_twin`
   (`v_{P_twin}(γ) = 1`), so the tame shortcut does
   not apply to the `γ` entry: Hilbert product only.
   Record `m_γ` (45-vector) and `★(γ)` verbatim.
   Norm handling per consumed `norm=` value:
   `square|adjusted|unnormalized` are all
   acceptance-eligible; an unnormalized `γ` is never
   discarded for norm reasons — the norm rows decide
   which `γ·a` combinations have square norm.
3. Form `M_rel = [M | m_γ]` (45×46, relaxed system,
   no (★) row) and `M_true = M_rel` plus the (★) row
   (46×46). Exact `F₂` linear algebra; record ranks,
   kernel bases as explicit 46-coordinate supports,
   and the row/column ordering (exported order, `γ`
   last — no reordering that obscures the column).
4. Pre-registered expectations, all required before
   either decisive line may print: `rank_rel = 43`,
   `ker_rel = 3` with basis `α₀, α₁, ξ = γ·a` for
   explicit `a ∈ U_S` (record `a`'s support; `ξ`
   explicit as element, not just support), `★`
   vanishing on `ker M` (step 1). This is the
   Greenberg–Wiles strict/relaxed consistency control
   only; the discharge implication loads on quotient
   completeness + `ker M_true = Sel_L` (design §§2,
   4.2), not on Greenberg–Wiles or PT-269 (rejected,
   unused).
5. `star_extra := ★(ξ)` in `{0,1}` `F₂` terms
   (`1` = pairing `−1`, `ξ ∉ L`; `0` = pairing `+1`,
   `ξ ∈ L`). Well-definedness checks recorded, not
   assumed: `★(ξ)` unchanged under `ξ ↦ ξ·α₀` (i.e.
   choice of `ξ` mod `ker M`) and under `γ ↦ γ·α₀`
   (choice of `γ` mod `U_S`, column operation);
   `ker_true = ker_rel − star_extra` must come out
   `2` (dim-2) or `3` (dim-3) consistently from the
   computed `M_true` kernel, not by subtraction alone
   — record the `M_true` kernel basis explicitly.

Negative controls (design §5), all must fail correctly
and be on record before any PASS/STOP-decisive line:
mutation `α₀·a_j` with `⟨a_j, β₀⟩ = −1`
(norm-adjusted) rejected by `M_true`; `β₀`-as-column
already rejected by C2 (consumed, re-cited — if the
consumed artefact shows acceptance, STOP, all output
void); wrong-prime template (pretending ramified
`538073 ∈ S_fin` omitted) fails at kernel-pass/row
stage, failing line recorded; ambient element in place
of `γ` rejected by C2 parity; `β₀` vs `−β₀` and `θ`
vs `z = 1/θ` give same `★` on units and same
`star_extra`; Hilbert product over
`S_fin ∪ {269, ∞}` equals 1 on ambient norm-kernel
pairs and on `(ξ, β₀)`-type pairs. Any control
passing when it must fail (or vice versa) = STOP
`reason=control_fail` + `EXIT:1`, output void.

## 3. Dim-2 line set — `star_extra=1`

Prints verbatim, in order, exactly once each, fresh
run only (stale lines never carry over):

```
RESULT c13_269_relaxed gamma_parity=e_twin norm=<square|adjusted|unnormalized> ok=1
RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=1 ker_true=2 ok=1
RESULT c13_269_redundancy PASS
RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY
EXIT:0
```

Meaning, and ceiling after: `dim Sel_L = 2`,
`Sel_L = ker M`, same representatives `α₀, α₁`,
modulo GRH + B2a; `[269]` discharged via the Option A
lines (Option C is an Option A discharge: export
byte-identical, `omittedModelBadPrimes == [269]`
stays, discharge record in the instantiation brief
cites C0 + gamma/C2 + this slot's artefacts;
metadata-only A2 re-export only with field-by-field
diff). σ/cond2/Slot V stand unchanged — no reopening,
no re-derivation owed by this outcome. Surviving
labels, undiminished: GRH (ambient `U_S = K(S,2)`
identification; `clgp=[1,[],[]]` GRH-conditional),
B2a, `delta_paid=0`, `poitou_owed=1`, `grh=1`. No
Poitou-row instantiation may be presented as
unconditional on those labels. Forbidden even after
PASS: "class group trivial unconditionally",
"`dim Sel_L = 2` unconditionally", dropping any
surviving label, claiming H2 progress beyond the C13
`[269]` discharge itself.

## 4. Dim-3 line set — `star_extra=0`, downstream reopen

Prints verbatim, in order, exactly once each:

```
RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=0 ker_true=3 ok=1
RESULT c13_269_relaxed STOP dimSel=3 exported_kerDim=2
EXIT:1
```

with `ξ = γ·a` explicit in the artefact (support,
`a` support, `γ` coefficients as consumed). This is a
result, not a failed check: `dim Sel_L = 3` modulo
GRH + B2a, exported kerDim 2 wrong, explicit extra
Selmer element in hand. It must not be reverted,
relabelled, retried with a different `γ`/column, or
converted to PASS by any in-slot reinterpretation.
No redundancy/`sfin_reconfirm` PASS line may print.

Downstream reopen list (main/Jason's call to execute;
this slot only names it, discharges/repairs nothing):

1. Exported C13 row: kerDim 2 → 3, representatives
   `α₀, α₁` incomplete; every artefact quoting C13
   kerDim 2 / `Sel_L = ker M` is stale pending audit.
2. σ / cond2 for C13: instantiated against the
   dim-2 kernel; reopen — which σ/cond2 statements
   survive with `ξ` adjoined is undecided until
   re-derived, none may be quoted as standing.
3. Slot V (C13 `rankV=32/kerVdim=13` on record):
   reopen on the same grounds; its input kernel
   changed dimension.
4. Poitou instantiation for C13: reopen; the owed
   BDDF row (`poitou_owed=1`, unchanged) now meets a
   dim-3 Selmer group, and no instantiation built on
   kerDim 2 may be presented as current.
5. `[269]` / redundancy status: not discharged by
   this outcome; `omittedModelBadPrimes == [269]`
   record and any draft assuming Option A discharge
   must be corrected to dim-3 STOP state.
6. Any H2 assembly step consuming C13 dim-2 (halving
   counts, kernel-dimension thresholds, LTS packaging
   fields citing C13) is blocked pending 1–5; main
   re-prices before any further C13 slot is briefed.

Labels after dim-3 STOP: GRH, B2a, `delta_paid=0`,
`poitou_owed=1`, `grh=1` all survive; `[269]` stands
undischarged. Forbidden: "`dim Sel_L = 3`
unconditionally", "exported kerDim 2 stands",
"check failed / inconclusive" (it decided), dropping
any label.

## 5. Inconsistency STOPs — neither decisive line

Any of: `rank_rel = 44` (relaxed dim 2, contradicting
strict/relaxed codimension); `ker_rel ≠ 3` at
`rank_rel = 43`; `★` identically zero on ambient;
`★(αᵢ) ≠ 0`; reproduced `M` ≠ exported `M`
(`repro_mismatch`, §1); `star_extra` not invariant
under §2 step 5 substitutions; `ker_true` from
`M_true` inconsistent with `ker_rel − star_extra`;
control failure (§2); missing/duplicated terminal
line; traceback. Each prints exactly one:

```
RESULT c13_269_relaxed STOP reason=<input_pin|repro_mismatch|rank_mismatch|star_vacuous|star_kernel_nonzero|invariance_fail|control_fail|timeout>
EXIT:1
```

(timeout: same STOP line + `EXIT:124`.) Meaning:
an input (ambient identification, B2a row
characterization, `γ`, machinery) is wrong in a way
that could also void `ker M_true = Sel_L`; ceiling
stays `dim Sel_L ∈ {2,3}` given GRH + B2a, `[269]`
and all labels stand, STOP-for-audit / fall through
to Option B (enlarged-S) or D per G1 §5 on main/
Jason's record — never decided or escalated in-slot,
never PASS-by-reinterpretation. In particular no
inconsistency branch is a discharge, and a no-`γ`
reading is unreachable here (`γ` is a consumed,
C2-verified input; its absence is `input_pin`).

## 6. Artefact and void conditions

Artefact (sha256 printed in log): §0 decision lines
and consumed C0/gamma terminal lines verbatim, pinned
shas and named cap; reproduced-`M` comparison outcome
(rank, ker supports); `★` values on all `a_j` with
tame cross-check outcomes, `★(α₀)`, `★(α₁)`, ambient
nonvanishing witness; `m_γ`, `★(γ)`, consumed `norm=`
value; `M_rel`/`M_true` ranks and explicit kernel
bases, `ξ` and `a` explicit, invariance checks;
all §2 control outcomes with failing lines; terminal
line set exactly as printed with matching `EXIT`.

Void (`EXIT:1`, hold stands, output void regardless of
other lines): §0 gate unfilled/mismatched at CAS
start; `γ` re-derived, substituted, or `β₀` used as
column; any `bnfsunit`/`bnfcertify`, Dedekind at 269,
or power-basis-mod-269 step; `★(γ)` by tame shortcut;
PASS line without reproduced-`M` control and controls
on record; dim-2 and dim-3 lines both printed, or
either printed with a §5 deviation present; stale
line carried over from a prior run; any label dropped
in the log's claim lines.

## 7. Ceilings — stated once

Before this slot's lines: "`ker M ⊆ Sel_L`,
`dim Sel_L ∈ {2,3}` given GRH + B2a, relaxed-class
bit undecided, `[269]` + GRH + `delta_paid=0
poitou_owed=1 grh=1` stand"; forbidden: "`[269]`
discharged", "`dim Sel_L = 2`", "dimension
invariance", "`β₀` column appended", "no `γ` so
complete". After dim-2 PASS: §3 ceiling only. After
dim-3 STOP: §4 ceiling only, reopen list owed.
After §5 STOP: pre-slot ceiling unchanged. Nothing in
any outcome removes GRH/B2a dependence, pays delta,
or discharges the Poitou row.

FOLD: final acceptance consumes C0 `ok=1` +
`c2_ok=1` artefacts by sha under a named frozen cap,
reproduces exported `M` (45×45, rank 43, ker
`⟨α₀,α₁⟩`) as control, evaluates norm/local rows and
(★) `⟨·,β₀⟩_269` (Hilbert product; tame cross-check
on units only, never on `γ`) on the pinned `γ` with
`(γ) = P_twin`, forms `M_rel` 45×46 / `M_true` 46×46,
requires `rank_rel=43 ker_rel=3` with explicit
`ξ = γ·a`, `★(α₀)=★(α₁)=0`, `★` nonvacuous, controls
failing correctly; `star_extra=★(ξ)=1` prints
`ker_true=2` + redundancy PASS +
`sfin_reconfirm PASS-WITH-269-REDUNDANCY` + `EXIT:0`
(`[269]` discharged, GRH/B2a/`delta_paid=0
poitou_owed=1 grh=1` survive, σ/cond2/Slot V stand);
`star_extra=0` prints `ker_true=3` + `STOP dimSel=3
exported_kerDim=2` + `EXIT:1` with explicit `ξ` and
the §4 reopen list (exported row, σ/cond2, Slot V,
Poitou, `[269]` record, H2 assembly consumers);
any deviation is a named inconsistency STOP,
ceiling `dim Sel_L ∈ {2,3}` unchanged.

Friction footer:
- Trouble: final acceptance is where three separately
  gated artefacts (export, C0, gamma) meet, so the
  failure mode is silent substitution — stale export,
  `γ` re-derived or replaced by `β₀`, tame shortcut
  applied to the non-unit `γ` entry, or `ker_true`
  asserted by subtraction `3 − star_extra` without
  computing the `M_true` kernel — each capable of
  printing a clean dim-2 PASS that decided nothing.
- Smallest fixing rule: consume everything by sha +
  verbatim terminal line, reproduce `M` before
  touching `γ`, pre-register `rank_rel=43/ker_rel=3/
  ★(αᵢ)=0`/nonvacuity and the invariance checks, and
  require explicit kernel bases for both `M_rel` and
  `M_true` before either decisive line set may print.
- Measure: log opens with filled §0 lines and sha
  re-verification, shows reproduced-`M` control before
  any `γ` row value, Hilbert-product `★(γ)`, explicit
  `ξ`, controls on record, artefact sha256, and
  exactly one §3/§4/§5 terminal set with matching
  `EXIT:0/1/124`; any PASS without those, a `β₀`
  column, or a dim-3 outcome without explicit `ξ` and
  the reopen list means the spec was not followed and
  output is void.
