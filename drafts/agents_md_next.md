# agents_md_next.md — next agents.md update sheet (2026-12-19 ~21:50 PST)

Apply-ready sheet for main agent. Supersedes stacking: apply this
instead of re-applying `agents_md_apply_1130.md` /
`agents_apply_1305.md` piecemeal; those remain source detail.
Evidence base: all Selmer RESULTs landed (Branch B ker 1/2/6;
Branch A t6=3,t8=3,t9=4,t10=2,t11=4,t12=7,t14=6,t15=5,t16=3,
t17=5,t18=11, all sigma full rank cond1=1); t6/t8 bnfcertify=1,
t9-t12 full certify EXIT:124 @900s; LTS bridge notes
`drafts/lts_*.md`; friction footers in status_2150,
stoll_cond2_c7/c13_design, certify_ladder_scripts,
grh_removal_plan, coleman_true_ann_plan,
iso_row_replacement_plan, gatecert3_lean_ready,
assembly_wiring_ready.

## 1. New trouble-log entries (paste verbatim)

- 2026-12-19: status sheets stacked (status_1805/1850/2040/2150)
  while STATUS.md lagged; agents re-derived state from sheets.
  Rule: one live status sheet max; main agent folds it into
  STATUS.md/plan.md/README.md same turn it lands and marks the
  sheet superseded in place. A sheet unapplied after one swarm
  expires: supersede, never stack.
- 2026-12-19: certify expiry logs stageless (C13 full+quotient,
  t9-t12 @900s improvised caps); rerun/quotient/give-up decided
  blind. Rule: certify runs use the one parametrised
  certify_one.gp (drafts/certify_ladder_scripts.md) with
  pre-registered cap, START/stage/RESULT lines, gp version,
  clgp/#fu provenance assert before certifying; brief states
  field size, slack vs threshold, target (full=class+units,
  quotient=class half only), cap, debug stage prints. Expiry =
  record and move up the ladder, never silently extend.
- 2026-12-19: GRH quoted as binary while slack absorbs defect.
  Rule: GRH claims state delta accounting: ambient defect
  (class half + unit 2-part) vs slack (t-3-kerDim); t6 slack 0
  needed delta=0 exactly (now certify=1). Quotient-certify pays
  class half only; never upgrade it to unconditional ambient.
- 2026-12-19: isoUsed>0 (C19=1,t16=2,t17=2, all v=2) carried as
  critical-path blocker though kerDimUpper=kerDim+isoUsed
  (7/5/7) is >=7 under threshold and sigma never reads M rows.
  Rule: RESULT/STATUS lines ship kerDimUpper + slack alongside
  kerDim; iso replacement staffed only for a named exactness
  consumer (parity/CT/generator search). Lean certs omit iso
  rows. When uncertifiedIndependent >= shortfall, strengthen
  the square certificate before widening the candidate pool.
- 2026-12-19: Stage-1 D0 Coleman rows ([1,0,...,0], A(2)=1)
  read as closure in two drafts; cond1 boolean quoted without
  kernel basis; iso-row curves' cond1 quoted as settled.
  Rule: every Ann claim states route (Stoll/generator), named
  row, per-disk gate, provenance (GRH/iso/norm-test) in the
  same sentence. RESULT booleans are reports, never
  certificates; only verifier-recomputed matrices certify.
  Dimension counting never yields a gate row.
- 2026-12-19: cond2 status scattered; C7 vacuity (rank sigma=1,
  sigmaD0!=0, im sigma = pi2(Gamma)) required reading JSON
  export directly; C13 halving blocked on un-emitted
  JSON/verifier so testCoeffs cannot be pinned. Rule: cond2
  briefs state s, kerSigmaDim, rank sigma, sigmaD0!=0 and
  justification tag (ImEqPi2Gamma | QSetInclusion) up front;
  run the vacuity screen before staffing halving; no halving
  slot before that curve's JSON+verifier exist. Degenerate-case
  evidence gets a sum-type constructor at design time, never a
  placeholder qSet.
- 2026-12-19: two assembly patches hours apart (curve_A <=21 vs
  <=19), three pronic19 copies, three equation forms (RawSol
  multiplied / repunit / adapter Sol), closed_small quoted
  DISCHARGED-ELSEWHERE while undischargable as stated.
  Rule: wiring briefs state input equation form, superseded
  patch, canonical definition owner, interim resting point;
  fields shrink to smallest open range (curve_A t<=19, proved
  t20/21/22 never re-labelled as hypothesis); undischargable
  fields restated same turn; repo-field shrink is free, R3
  leaf re-cut is a Jason decision (R3 is last slot, keep
  H1-H4).
- 2026-12-19: stale headers scheduled duplicate work (R3
  UNCHECKED after EXIT:0, p5 bridge t21 in scope after closure,
  GateCert placeholder row after Stage-1 exports existed).
  Rule: on check EXIT:0 or RESULT landing, update file header
  same turn (checked date/log, scope deletions); extraction
  sheets re-read export JSONs same turn, never ship placeholder
  when a named row exists, never upgrade provenance in
  transcription. Packaging plans carry a dated superseding
  update at top whenever a RESULT changes a leaf's data status.
- 2026-12-19: LTS lint found code-clean but text-dirty files
  (spectral #print axioms + header prose naming forbidden
  tokens; R3 16 copied imports, 6 zero-use). Rule: lint is
  textual on exact submission bytes, comments included;
  spectral stays a labelled leaf (OAI imports never inlined);
  import minimisation in serialized rechecked batches adding
  exact defining modules, never bundles; submission header +
  minimal imports land same turn as the green check.
- 2026-12-19: norm-test sets hand-copied wrong at t15/t18
  (least nonsquares printed but 2s used); spans still full,
  isoUsed=0, but audit flag owed. Rule: exporter generation
  asserts norm tests are least nonsquares programmatically
  (kronecker check in make_exporter), never hand-transcribed;
  per-place sets span Q_v*/squares ({-1,2,5} v=2, {least
  nonsquare,p} odd); fixed cross-place sets are a review flag.
- 2026-12-19: brief/expected dimensions and outcome asserts
  aborted valid runs (t9 clgp order 2 vs assert clgp==1;
  make_exporter amb wrong for t6). Rule: delete
  outcome-encoding template asserts on port; nontrivial clgp
  is a measurement inside ambient, not an abort; verify
  amb=t+|S_K| and targets programmatically before launch;
  expected dims are reports, never hard asserts.
- 2026-12-19: CAS cost surprises (C13 v=2 Gram nfhilbert
  3600s EXIT:124; t16/t18 P46-class places minutes each).
  Rule: CAS briefs state finite space factored through,
  call-count formula, measured per-call price at target
  degree/ramification before launch; over-cap estimate means
  redesign, not launch. Norm-image Gram mandatory at e>=13,
  nfhilbert at P2 banned there; cubic nonsquare family from
  start at residue degree f>=6; outlier fields get a staged
  probe (nfinit/idealprimedec/c3/subfields, timeboxed
  bnfinit with checkpoint) before the export slot.

## 2. Brief checklist (add as section; every swarm brief cites it)

Trigger: spawning any swarm agent. Brief must state, in order:
1. Disjoint file scope (one named file), no Lean/git/heavy CAS
   unless explicitly the main-agent slot; trust head/scope,
   do not run git status.
2. Exact claim forms: equation form, model/coordinate order,
   known-points pointer, S set + model bad-prime set,
   normalisation (ambient, D0 counting) for any dimension.
3. Provenance labels travelling with every number: GRH,
   isoUsed/kerDimUpper/slack, norm-test audit, certify status
   (full/quotient/none), Stage-1 vs true-Ann.
4. Certificate strength assembly consumes (exact gate:
   Branch B A(2) mod 3; Branch A alpha0-unit or c_e Newton
   polygon, j0 sets insufficient; one row gates all unknown
   disks), not just shape.
5. Installed tools/versions/PATH (Sage-env gp), install scope,
   known API traps inline (GP quit;/function-wrap/parse-fail
   exit-0, sympy factorint, K(p)**int not float powers).
6. Budget: call counts x measured per-call price, cap,
   RESULT/EXIT line, log path; missing RESULT = failure.
7. Superseded draft/patch named; canonical definition owner;
   sibling drafts cited, not redone.
8. Friction footer required: trouble, guess, one rule.
Expected effect: no re-derivation, no stale-header duplicate
work, no blind CAS launches. Measure: rework rounds per swarm.

## 3. Keep / revise / prune

- Keep: serialized Lean main-only; minimal imports (copy
  verbatim to first green, then minimise); false-quantification
  counterexample check at hypothesis creation and every repair;
  one heavy CAS at a time; quiesce/pre-flight memory before
  Lean; nothing committed/pushed/submitted without Jason.
- Revise: "update all md files" -> one live status sheet folded
  same turn (above); "10 agents" -> 10 disjoint scopes, but
  main-agent CAS/Lean slot counts as the critical path and
  swarm fills around it, never competes for RAM.
- Prune candidates: per-t exporter hand-copies (superseded by
  make_exporter.py + asserts); legacy nfhilbert exporters
  (do not run); placeholder-row GateCert drafts; BHV-conditional
  labels (BHV false as quantified, sequence kill unconditional;
  label names the owed lemma, e.g. pronic_large_t).

## 4. Next critical path (for briefs, not agents.md law)

Stoll cond2 halving C7 validation -> C13 gate (after C13
JSON/verifier) -> C19 -> Branch A by kerDim; certify ladder
quotient rungs t9+ class-half only; GateCert3 extraction check
serialized; assembly wiring curve_A<=19; pronic queue
(hensel rename -> general-k -> BHV Q!=0 repair -> u-order ->
one split -> bulk); small-t t3/t4/t5. GRH-conditional H2
fallback labelled in statement if ladder stalls; longer
certify = Jason machine-commitment decision.

## Friction footer

- Trouble: this sheet had to reconcile 10+ friction footers
  written the same evening, several restating the same rule
  (stale headers, three equation forms, stageless logs) because
  agents.md itself lagged and apply sheets stacked unapplied.
- Guessed: which 1130/1305 sheet content is already law vs
  pending; treated both as source detail superseded here.
- Rule: agents.md apply sheets expire like status sheets —
  one live sheet, folded same turn, superseded in place;
  friction footers cite the rule they amend so duplicates
  merge at write time, not integration time.
