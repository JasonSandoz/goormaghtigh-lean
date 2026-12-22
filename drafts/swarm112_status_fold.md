# swarm112 status fold (md-ready, do not auto-apply)

Date: 2026-12-21, consolidating swarm112 artefacts landed since 13:21 PST
(drafts mtimes 21:22–21:50 UTC). Sources: `drafts/swarm112_*.md`,
`drafts/crack32.py`–`crack51.py` docstring RESULTs (crack39/41/42 absent),
`drafts/swarm112_c19_R1{,_lll}.py`, `drafts/swarm112_t17_enlarged_recompute.py`.
This lane ran NO git/Lean/GHA/CAS/download and edited no STATUS/plan/README/
OBLIGATIONS; text below is paste-ready for main to fold. Ceilings whole
throughout: **H2 open, closes=0, delta_paid=0, promotions=0, GRH labels
whole, no headline % move quotable from swarm112 alone** (every gain is
iso-/verifier-/dispatch-gated below).

---

## Fold for STATUS.md

### swarm112 (2026-12-21 afternoon): t17 span full but iso-gated; C19 box
### territory largely killed, span still 5/6; dispatch queue = 3 items

**t17: span 5/5 computed, iso-gated (not a close).** crack30 deg8 hit
(coords [1,1,1,1,0], x4=1) independently audited
(`swarm112_crack30_audit.md`: hits_exact=3/3, separable=3/3,
mutations_break=6/6, coords_match=3/3, discrepancies=0, EXIT:0) and
recomputed (`swarm112_t17_enlarged_recompute.py`, EXIT:0, 3.6s, exact
v^2−f_17=u·q). Enlarged-Γ cond2 spec written
(`swarm112_t17_cond2_spec.md`): basis D0,D3,D11,crack21_deg16,
crack30_deg8; span_computed_kernel=5/5, pi2_eq_im=32, localDim=35,
selmer_v3 sha256=7c4f7f18…8769 — but **isoUsed=2, kerDim=5,
kerDimUpper=7, iso_gate_shut=1, emit_authorised=0, verifier_owed=1,
generator_owed=1, GRH=1**. Next move branches on the diag verdict
(`swarm112_t17_iso_next.md`): genuine_routeA_closed ⇒ Route B
(m5 then m6, cap400 decision owed); bug_localised ⇒ bug hunt, no Route B;
unexpected_exact_accept ⇒ confirm rerun before pin; diag fail ⇒ no move.
Route B prep spec'd, not dispatched (`swarm112_t17_routeB_prep.md`:
exporter/verifier/driver designs, cap400 priced 319–526 total vs baseline
70, **cap_raised=0, decision_owed=1**; kill = one cap400 tranche with <2
accepts ⇒ accept isoUsed=2). t17 cond2 emission stays unauthorised until
isoUsed=0 with span filled by certified rows.

**C19: span 5/6, c5+c6=1 still missing, isoUsed=1, kerDimUpper=7.**
Theory routes ranked (`swarm112_c19_theory.md`: staff R1,R4 then R2,R3;
do_not_staff=R5; ceiling 6 light + 2 med). R1 unit-reduction: α for the
e5 coset extracted and verified an explicit unit; greedy+pair+triple
unit-square reduction plateaus at height_bits=19, deg_z=36
(`swarm112_c19_R1.py`); LLL/CVP kill test K1a scripted
(`swarm112_c19_R1_lll.py`, kill if plateau ≥15 bits) — **no RESULT in
file yet, verdict unknown**. Box-search cells killed as producer (all
EXIT:0, hits=0/raising_hits=0 unless noted; kill = executed cells only,
absence proves nothing outside them):

- coeff-2 present (|c|=2, coeffs −2..2): deg9–12 w9 (crack32, 57,559,040);
  deg10–12 w10 (crack34, 69,138,432); deg13–16 w5–6 re-kill confirming
  crack25 (crack40, 32,110,080); deg13/14/15 w7 (crack36, 91,732,608);
  (13,8) whole (crack36 deferred rerun, 51,701,760); (16,7) whole =
  crack48 c0<0 half + crack49 c0>0 half (81,361,280); deg17 w7 both signs
  (crack43 cell0+cell1, 130,178,048) and deg18 w7 cells 2,3,4
  (35,503,104 + 35,503,104 + 65,089,024) — **cell5 (deg18 w7 c0<0,
  17∉supp, 65,089,024) still owed**; unreduced sparse deg19–28 core
  w≤5 deg19–24 / w≤4 deg25–28 + w5 deg25,26,27 (crack45, 75,904,784;
  deferred (28,5),(19,6)).
- coeff-3 present (|c|=3, coeffs −3..3): deg5–12 w5–6 (crack33,
  44,673,024); deg7–11 w7 + deg8–10 w8 (crack35, EXIT:0 243.5s);
  (11,8)+(12,8) whole (crack38, 726,336,000, 480.6s — note this
  supersedes crack50's c0=+3 subcell of (11,8), 33,592,320, EXIT:0, and
  the crack35 single-cell (12,7) rerun EXIT:124/no RESULT, which killed
  nothing); all w7 deg7–12 incl. (12,7) (crack37, 208,733,184 — overlaps
  crack46 half0+half1 of (12,7), 121,761,024, both EXIT:0; do not
  double-count); deg13–16 w5 + (13,6),(14,6) (crack44) then (15,6)
  rerun (85,205,120, EXIT:0) and (16,6) whole = crack47 pos half +
  neg half (127,807,680) — so deg13–16 w5–6 coeff-3 is fully killed.
- In flight / unknown: crack51 (14,8) coeff-2 c0<0 half (56,010,240)
  scripted, no RESULT in file; c0>0 half owed regardless. Remaining
  named territory: crack43 cell5, (14,8) c0>0, (15,8)/(16,8) coeff-2,
  crack45 deferred (28,5)/(19,6), w≥9/|c|≥4/dense/non-monic boxes,
  R2 denominator-u and R4 orbit-variant routes.

**Saturation: C13 R3 as priced is dead (K-design kill).**
`swarm112_c13_R3_design.md`: torsion convention UNPINNED at all 5 slices,
state in J(Q)/tors, J[2](Q)=0; ledger C13 {D0,D5} 2/2, t15 5/5,
t18 11/11 (verifier owed), t17 5/5 iso2, C19 5/6 iso1; B (2-sat) free
given Selmer id at span-full (GRH-labelled), **C (3-sat)=UNKNOWN, R5
fallback at all slices; sat3_C13=UNKNOWN; step2 DO_NOT_RUN as priced;
no fanout to t15/t18; reprice needs fresh decision**. Supersedes
`swarm112_saturation_next.md` steps 1–2 staffing.

**Coleman true-annihilator: still 0.** `swarm112_coleman_next.md`:
true_ann=0, labels_missing=11 (verified at gen_t8_promotion.py:150-164),
stage1=10 artefact/4 in-tree, tierC_unlanded=5+t10json. Next = Step A
main adopts 11 labels + rKnown fold (1 main + 1 light check) → B emit
fused (1 light) → C serialized Lean Check B → D axioms+mutations →
E docs same turn. TierC t12+t5 landing inventoried, landed=0/2
(`swarm112_coleman_tierC.md`: t12 run50855166975 sha256=6c05ad93…0067,
t5 run50856229496 sha256=1f2e9941…8147, both EXIT:0 GRH-labelled as in
file; sha-mismatch = STOP row, no substitute JSON; price 1 light bundle,
named owner required; then t11+t14, then t6 adapter).

**delta_class: paid STRONG t9 only (1/11), unchanged.**
`swarm112_delta_next.md` + `swarm112_delta_journal.md` +
`swarm112_poitou_linkage_draft.md`: numeric-only t10/t11/t12/C13;
journal eq.(3)/(16)/(21) all UNVERIFIED (journal source not in repo,
AMS 403 beyond pp.1185–1187); cite preprint 2005-12-05 + pp.1185–1187
only; P1–P6 UNRATIFIED (blocking gate); PoitouLinkage statement-only
design ready (26 named fields, non-circularity audited, lean_emitted=0);
next cheapest = parent ratifies P1–P6, then emit PoitouLinkage.lean
(~3 light lanes + 1 serialized check, zero GHA/CAS/Jason).

**Assembly: BridgeInputs 8 fields, steps 6+7 applied, EXIT unknown.**
`swarm112_bridge_banking.md`: bridge sha256=0b7fda05…98e25a, fields=8,
step6_exit=unknown, step7_exit=unknown, banked_bridge_logs=0/70,
t20/t22 oleans present locally (committed per draft only), kill olean
absent everywhere. Step 4 (closed_mod4, 8→7, out-sha 4e3ea054…17b1c)
spec'd (`swarm112_assembly_next.md`, apply=0, lean_checked=0) — must NOT
stack before the 8-field green + kill-olean venue.

**phi t10 split: banked 0/11 (common+rows), assembly fix2 unrun.**
`swarm112_phi_banking.md`/`swarm112_phi_next.md`: manifest 12/12 OK,
assembly sha ad4cde04…3ec1, prior shas known-RED; dispatch set is 12
unless main folds external green artefacts (run id/EXIT/RSS/head/sha per
target) into drafts first. Finite layer only, closes=0.

## Fold for plan.md (next steps, in order)

1. **Dispatch queue** (`swarm112_dispatch_queue.md`, items=3,
   dispatched=0): (1) t18 enlarged cond2 bridge, 1 slot, sha
   afa12638…d7e, 5,968 lines/81 thms, span 11/11, |pi2|=|im|=2048,
   dispatch_ready=1 (`swarm112_t18_enlarged_preflight.md`), independent
   verifier spec'd and owed (`swarm112_t18_verifier_spec.md`, mutation
   floor 64; `swarm112_t18_enlarged_independent_verify.py` scripted, no
   RESULT in file yet) — dispatch may precede verifier, quoting may not;
   tag stays im_eq_pi2Gamma_enlarged, never bare "t18 cond2=1".
   (2) Bridge 8-field, 1 slot, oai=true 3600s — first `gh run list` for an
   existing bridge run to bank instead of duplicating.
   (3) phi t10 split, 12 slots (or 1 if external artefacts folded),
   cheap-first order common,row2,row3,row6,row9,row0,row1,row7,row8,
   row5,row4,assembly. Global preconditions: commit state UNKNOWN for all
   three (verify sha, commit/push in standing scope, record head);
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory;
   acceptance = banked slot.log head+EXIT:0+elapsed+RSS (kind=lean emits
   no RESULT); caps frozen, timeout is headroom only.
2. t17: branch on diag verdict (above); Route B only on
   genuine_routeA_closed, cap400 decision first.
3. Coleman Step A label adoption (main), TierC t12+t5 landing in parallel.
4. delta: parent ratifies P1–P6 → PoitouLinkage.lean statement-only.
5. C19: finish crack43 cell5, crack51 halves, (15,8)/(16,8) coeff-2;
   R1 LLL verdict; then R4/R2 per theory ranking. No R5 staffing.
6. Saturation: do not staff C13 R3 pilot/fanout; reprice only on fresh
   decision.

## Fold for README.md (one paragraph)

swarm112 (2026-12-21): t17 known span reached 5/5 (crack30, audited) but
remains iso-gated (isoUsed=2, kerDimUpper=7, cond2 emission unauthorised);
C19 span stays 5/6 (c5+c6=1 missing) after killing the coeff-2/coeff-3
box cells listed in STATUS, with crack43 cell5 and (14,8)/(15,8)/(16,8)
coeff-2 territory still open; C13 3-saturation R3 design killed as priced
(sat3 UNKNOWN, R5 fallback); Coleman true-annihilator still 0
(labels_missing=11, main adoption owed); delta_class paid at t9 only
(P1–P6 ratification + PoitouLinkage emission owed); BridgeInputs at 8
fields unchecked; owed GHA dispatch queue = t18 enlarged bridge, bridge
8-field, phi t10 split (12-or-1). H2 open, closes=0, delta_paid=0.

## Fold for OBLIGATIONS.md

- [ ] Main: verify commit state + sha for all 3 dispatch-queue items,
      dispatch in order t18-enlarged / bridge-8field / phi-12-or-1,
      bank slot.logs, fold EXIT/RSS/head same turn. Check for duplicate
      bridge run first; fold external phi artefacts or dispatch all 12.
- [ ] t18 independent verifier RESULT (mutations ≥64, imports_producer=0)
      + axioms harness for 4 new theorems before quoting t18 enlarged.
- [ ] t17 diag verdict branch; if Route B, cap400 decision (Jason/main —
      cap raise, not authorised here) before any m5/m6 dispatch.
- [ ] Coleman Step A: main adopts 11 t8 labels + rKnown fold, or dated
      STOP; then fused emission → Check B → axioms/mutations → docs.
- [ ] Coleman TierC t12+t5 landing (sha-pinned, mismatch=STOP row),
      then t11+t14, t6 adapter.
- [ ] Parent: ratify P1–P6 (or not) and close delta journal step 2 by
      visual read of pp.1188–1197 or explicit waiver; then PoitouLinkage.
- [ ] C19: crack43 cell5; crack51 (14,8) both halves RESULT;
      (15,8)/(16,8) coeff-2; crack45 deferred (28,5)/(19,6);
      R1 LLL/CVP K1a verdict RESULT.
- [ ] Saturation reprice decision (fresh) before any C13 R3 pilot or
      t15/t18 fanout; torsion convention pin owed at all 5 slices.
- [ ] Assembly step 4 (8→7) only after bridge 8-field green + kill-olean
      venue; docs 10→8 same turn as green.

## Blockers / decisions owed (summary)

Jason/main decisions: t17 Route B cap400 raise (only if diag branch 1);
saturation R3 reprice (fresh decision, R3 hold stands); any cap raise
beyond frozen caps (e.g. unsplit >300s C19 cells — splits preferred, no
raise requested). Parent/main (no Jason needed): P1–P6 ratification,
delta journal read/waiver, Coleman label adoption, dispatch-queue commit
verification + dispatches, phi external-artefact fold-or-12 call.
Hard blockers: t17 isoUsed=2 gate; C19 c5+c6=1 generator absent;
Coleman labels_missing=11; bridge step6/7 EXIT unknown + kill olean
absent; phi banked 0/11; t18 verifier RESULT absent.

RESULT swarm112_status_fold sources=swarm112_md_23+crack32-51_docstrings t17_span=5/5_iso_gated_isoUsed2_kerDimUpper7_emit0 C19_span=5/6_cells_killed_listed_cell5+(14,8)c0pos+(15,8)+(16,8)_owed dispatch_queue=3_t18enlarged,bridge8,phi12or1_dispatched0 c13_R3=K-design_kill_sat3_UNKNOWN coleman_true_ann=0_labels_missing11 delta_paid=0_paid_t9_only bridge_fields=8_exit_unknown phi_banked=0/11 closes=0 grh=1 lean_run=0 gha_run=0 git_run=0 EXIT:0

## Friction footer

- Friction: overlapping lanes re-killed the same C19 territory
  (crack37 vs crack46 on (12,7); crack38 vs crack50 on (11,8)) and two
  scripts (crack51, R1-LLL, t18 verifier) sit in drafts with no RESULT
  in-file, so "landed" vs "in flight" must be inferred from docstrings.
  Smallest fix: before staffing a cell, grep drafts for its (m,w,coeff)
  key; require every crack/swarm script to carry its RESULT in the
  docstring (or an explicit `RESULT: pending` line) before the lane ends.
- Friction: this fold had to reconstruct state from 23 md files + 17
  docstrings because no single swarm112 index exists. Smallest fix: each
  swarm's first lane creates `drafts/swarmNNN_index.md` and lanes append
  one RESULT line each on completion.
