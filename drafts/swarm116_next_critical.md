# swarm116 — next 10 disjoint critical-path lanes (after crack97/100/101)

Date: 2026-12-21. Light audit only: read STATUS.md head (12:15 PST
headline, ~84% unconditional / ~58% LTS judgement, H2 OPEN, nothing
uploadable) + newest drafts notes named per lane. No git/Lean/GHA/
dispatch/CAS run; no cap raised; this file is the only write.
Caps frozen everywhere below; any raise = Jason decision, not a lane.

Crack context (not a lane): crack97 = C19 deg16 w7 |3| cell7
(-2,-2), 33,793,760, other 35 cells / 1,285,284,000 deferred;
crack100/101 = C19 deg14 w7 |3| c0=+1 half0/half1, 36,516,480 each,
together exhausting that 12-subcell partition nominally (caveat in
both headers: crack74/84/92 carry no in-file Result). This audit did
not re-verify their RESULT/EXIT lines; STATUS ceiling stands until
main folds them: C19 span 5/6 gap-1, missing c5+c6=1, isoUsed=1,
GRH whole, delta_paid=0, closes=0. A raising hit anywhere still owes
iso + saturation + Coleman + delta_class. Further crack cells are
moonshot filler, not critical path, and are excluded below.

## The 10 lanes (disjoint scopes; gates stated, not assumed)

### 1. Poitou gate — P1–P6 ratification + journal closure (main, light)
- Files: `drafts/swarm110_poitou_tier0.md` (P1–P6 recommendations,
  unratified), `drafts/swarm112_delta_next.md`,
  `drafts/swarm112_delta_journal.md`, `drafts/swarm112_poitou_linkage_draft.md` §0.
- Work: main ratifies/overrides each of P1–P6 in one recorded line;
  parallel light fetch closes BDF08 journal spot-check pp.1188–1197
  (eq.(3)/(16)/(21) journal forms UNVERIFIED; pp.1185–1187 match
  preprint) or records explicit waiver.
- Evidence owed: ratification line in repo (grep-able in swarm11*/STATUS);
  journal verdict or waiver. Until then `delta_paid=0 poitou_owed=1
  grh=1` at t10/t11/t12/C13 (numeric margins +9.544615/+3.777349/
  +2.183851/+8.647360, scorer 4/4) and lane 2 must not start.
- Cap: none (no machine). Overrides to P3 (d=2^(B+1)) or P6 (f-route)
  reprice lane 2 before it is written, never during.

### 2. PoitouLinkage.lean — statement-only Tier 1 (gated on lane 1)
- Files: new `drafts/PoitouLinkage.lean` (~200–280 lines, spec in
  `drafts/swarm112_poitou_linkage_draft.md` §§1–6); frozen
  `drafts/PoitouBDDFCert.lean` untouched; header-only fix to
  `drafts/bddf_poitou_lemma.lean` same pass.
- Work: `PoitouLinkage` structure (abstract `ClS`, no `SClassGroup`
  definition), bridge lemma statement, per-field literal rows.
  WEAK only: `deltaClass <= B`, never `=0`, never cond2
  de-conditioning / GRH removal.
- Evidence owed: file + minimal imports (never wholesale Mathlib) +
  header carrying tier/WEAK/P1–P6-citation/journal-provenance lines;
  then one serialized/GHA Lean check with RESULT+EXIT in slot.log
  (dispatch is main's, `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`).
  Concrete certs, witness instantiation (148,992 records at t12),
  quotient/class-field proofs are later steps 6–12, not this lane.

### 3. Coleman t8 — adopt the 11 labels (main text, cheapest flip)
- Files: `drafts/gen_t8_promotion.py:150-164` (11 `None`s re-verified
  in swarm112), paste block `drafts/swarm110_coleman_labels_draft.md` §1,
  rKnown disposition `drafts/swarm110_coleman_rknown.md` §3,
  state sheet `drafts/swarm112_coleman_next.md`.
- Work: main adopts/edits/dated-STOPs the 11 texts, folds rKnown=1
  disposition in same edit, adds one OBLIGATIONS row per labelled field.
- Evidence owed: `coleman_t8_promotion.py` RESULT flips to
  `lean_fused_ready=1 labels_missing=0`. Until then
  `true_ann=0`, promotions=0, t8 not closed; no further Coleman
  design/label sheet is staffable (swarm93→108→110 pattern).
- Cap: none. m-pin already banked (m=374, swarm109 RESULT EXIT:0).

### 4. Coleman t8 — fused emission + Lean/axioms/mutations (gated on lane 3)
- Files: `drafts/gen_t8_promotion.py` `emit_fused()` (gate 3,
  unimplemented until lane 3 flips); emitted fused Lean target TBD
  by generator, named in its RESULT.
- Work: implement emission, then serialized Lean check, `#print
  axioms` gate (standard axioms only), mutation rejection run.
- Evidence owed: slot.log RESULT+EXIT:0 on the R1.H2 ref, axiom list,
  mutations rejected count; ceiling quoted whole (slice y≡0 mod 12,
  Stage-1 shadow c=19980 mod 3^10, theory fields labelled, not
  true-Ann discharged beyond them). No prec/cap change authorised.

### 5. Phi t10 — bank assembly (verify 11, dispatch 1)
- Files: `drafts/phi_t10_split/` (12 files, MANIFEST.sha256 12/12 OK
  per swarm112), assembly sha256 `ad4cde04…d3ec1` (fix2: set_option
  before doc comment; fix1 proof body verbatim),
  `drafts/swarm112_phi_next.md`, `drafts/swarm111_phi_assembly_fix2.md`.
- Work (main): first confirm from run artefacts that common+row0–row9
  are banked green post-prefix-fix at manifest shas (no fold sheet in
  drafts/ records this — unbanked files are still owed slots,
  cheap-first order in swarm108 §3); then assembly-only slot:
  kind=lean, target=`drafts/phi_t10_split/assembly.lean`,
  inner_timeout_seconds=600 (frozen), timeout_minutes=30,
  `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, oai=false.
  Precondition: fix2+manifest committed/pushed on that ref.
- Evidence owed: slot.log EXIT:0 + RESULT + RSS + head sha at the
  manifest sha. Prior failures on record: 50896158696 EXIT:1
  maxRecDepth, 50897891524 syntax; original shape EXIT:-9 OOM —
  never re-dispatch un-split shape. Ceiling: t10 φ finite layer only,
  δ/GRH unmoved, closes=0.

### 6. Enlarged-Γ bridge — axioms gate, then promotion (C13+t15)
- Files: staging `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`
  (1748 lines, sha256 `de60d0e1…6389`, generator `--check`
  byte-identical, 77 vs landed 69 theorems, mutations 51/51 per
  STATUS/memory; preflight `drafts/swarm108_enlarged_promotion_preflight.md`),
  scratch `drafts/cond2_enlarged_axioms_scratch.lean`
  (sha256 `a8e75ebe…be08`, staging + 8 `#print axioms`),
  prep `drafts/swarm110_enlarged_axioms_prep.md`; binding verifiers
  `drafts/swarm112_c13_enlarged_binding_verify.py`,
  `drafts/swarm112_t15_enlarged_binding_verify.py`.
- Work (main, serialized): axioms slot on scratch (inner 600s
  verbatim or 1800s headroom per prep sheet — main picks, recorded;
  not a CAS cap raise), then promote staging over landed bridge only
  on PASS. Bridge check already passed GHA 50894385955 EXIT:0
  (per swarm110, not re-verified here).
- Evidence owed: slot.log EXIT:0 + exactly 8 axiom reports, expected
  8× "does not depend on any axioms", any sorryAx = FAIL; promotion
  diff = enlarged rows only, existing rows byte-unchanged.
  Ceiling: `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1` (+[269] C13),
  cond2 vacuous at C13+t15 only; closes nothing. t17/t18/C19 enlarged
  is NO (span s−1, index-2) and t16 structurally NO — not this lane.

### 7. BDDF t14 — 32-shard pairing campaign (ready, undispatched)
- Files: `drafts/bddf_t14_shards.py` (B0=5,000,000, 32 shards,
  B=5, d=64, ceiling 45.9673, A=B_taper=32.5),
  `drafts/swarm109_t14_bddf_dispatch.md`.
- Work (main dispatch, parallel per shard): kind=gp,
  target=`drafts/bddf_t14_shard<K>.gp` K=0..31,
  inner_timeout_seconds=900 (frozen cap/shard), timeout_minutes=30,
  R1.H2 ref. Priced ~400s/shard at measured 37ms/principal.
- Evidence owed: per-shard slot.log EXIT:0 + RESULT (missing RESULT
  = failure, GP false-green), PAIRED records scored only via
  `--verify-log` exact verifier, (p,r) deduped across shards, margin
  quoted only as verified W + W_S + ceiling with (A,B_taper,B0,
  S-inclusion) label: expected excl-S −0.0706 / incl-S-odd +2.9419 —
  S gain load-bearing, so lane 2's S-quotient step is on t14's
  critical path. delta_paid=0 regardless until Poitou pays.

### 8. BDDF t15/t16 — actual-envelope pricing only (no dispatch yet)
- Files: `drafts/bddf_plateau_actual_t15_t16.py` (UNRUN),
  `drafts/swarm109_t15_t16_bddf_envelope.md`.
- Work: run actual-margin pricing at defaults (t15 B=7 d=256
  ceiling 47.8360 B0=3e6; t16 B=8 d=512 ceiling 55.7699 B0=6e6);
  build parameterised `bddf_t15_t16_shards.py` only if margin ≥ 0.
- Evidence owed: RESULT with W_all/margin/rho_needed/slope/crossing
  B0. Calibrated expectation: t15 ≈ −3.8 excl-S (crossing ~8.7e6,
  64-shard cap900 campaign priceable), t16 ≈ −9.2 excl-S / ≈−6
  incl-S (defer). Rules: margin<0 kills dispatch at that B0;
  B0>3e6 (t15) / >6e6 (t16), cap>900/shard, or a t16 campaign =
  Jason decision. Density B0 numbers are not prices.

### 9. BDDF t17/t18/C19 — slope/pricing only, no priced slot exists
- Files: `drafts/bddf_plateau_actual_t17_t19.py` (named in
  `drafts/swarm108_delta_decisions_update.md`), slack B t17=7,
  t18=4, C19=9, d=2^(B+1).
- Work: actual-envelope slope/crossing pricing per field; no shard
  generator, no dispatch. These three also carry the orbit span
  gap-1 (t17 4/5, t18 10/11, C19 5/6) — BDDF pricing must not be
  quoted as span/saturation/cond2 progress.
- Evidence owed: per-field margin RESULT or explicit no-live-slot
  verdict with crossing B0; any large-B0 campaign = Jason decision
  (R6 stays deferred unless Poitou dies / pre-R3, per defaults).
  delta_paid=0, grh=1 throughout.

### 10. Assembly — step 4 wire (8→7), then bridge check
- Files: `h2_spectral_bridge_full.lean` (sha256 `0b7fda05…e25a`,
  BridgeInputs 8 fields, steps 6+7 applied-unchecked),
  applier `drafts/assembly_step4_apply.py`, spec
  `drafts/assembly_fields_6_7_4.patch.txt`,
  sheet `drafts/swarm112_assembly_next.md`.
- Work: apply step 4 (`closed_mod4`, last wire-only field; dry-run
  PASS, out_sha256 must reproduce `4e3ea054…17b1c4c` or STOP; 4
  count-asserted hunks, sole new import `h2_y_mod4_eq2_kill`), then
  main folds bridge check covering steps 6+7+4 (separate attribution
  unless one EXIT:0 explicitly covers all).
- Evidence owed: applied sha = predicted out-sha; slot.log target
  EXIT:0 + RESULT + head sha (7× OAI EXIT:0 + sha256 OK ×7 if OAI
  shape used). Remaining 7 fields are real math debt (hg,
  closed_small_assembly, pronic_large_t, closed_small_t, curve_A,
  curve_B, curve_B_small), not wiring. Wiring moves neither %.

## Sequencing note
Lanes 1, 3, 5, 6, 7, 10 are startable now (1/3/6/10 main-held,
5/7 main dispatch); 2 gates on 1, 4 gates on 3, 8/9 are pricing-only
until margins say otherwise. Nothing above closes a leaf, pays
delta beyond t9 STRONG, or is LTS-uploadable; R3 held last, LTS
B1/B2/C1/C2 theory fields still owed after these lanes.

Friction footer: STATUS head is 12:15 while drafts/ has moved to
swarm115 crack cells — lane state above is only as fresh as the
swarm112 sheets cited, and crack97/100/101 RESULTs plus phi
common/rows banking and enlarged bridge-check 50894385955 were taken
from headers/sheets, not re-verified (read-only scope). Rule: main
folds RESULT/EXIT for crack97/100/101 and the phi 11 into STATUS
before quoting any lane as unblocked; a sheet citing a run id is not
the run.
