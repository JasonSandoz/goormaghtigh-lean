# swarm116 t18 next — premise superseded: span 11/11, Lean slot is the lane

Date: 2026-12-21. Light audit only: NO execution/git/Lean/GHA/dispatch
in this lane; this file is the only write. H2 OPEN, closes=0,
delta_paid=0 throughout.

## Verdict: do NOT launch a gap-1 producer

The brief's premise (t18 span 10/11, gap-1, next producer/diagnostic
to find the closing generator) is **superseded**. The closing
generator already exists and is independently verified:

- `drafts/crack24.py` — crack24 deg-14 Mumford generator,
  coords `[1,1,1,1,1,1,1,1,1,0,1]`, c11=1 (the missing coordinate;
  old span annihilator was e11).
- `drafts/swarm111_t18_enlarged_recompute.py` RESULT: span_old=10/11
  span_new=**11/11**, pi2_old=1024, pi2_new=im_sigma=2048,
  index_new=1, cond2_enlarged_vacuous=1, mutations=64/64
  (producer-side), basis
  `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24`, EXIT:0.
- `drafts/swarm112_t18_enlarged_independent_verify.log` RESULT:
  span=11/11, span_without_crack24=10, crack24_c11=1,
  mumford_exact=3/3, orbit_exact=11/11, coords_recomputed=15/15,
  pi2=im_sigma=2048, pi2_eq_im=1, cond1=1, lean_binding=1,
  imports_producer=0, **mutations=136/136**, GRH=1, stage1=1,
  q_computed=0, EXIT:0. Pins: selmer `4ae025ab3243…`,
  producer artefact `bfc8839c707b…`, Lean `afa126388405…`.
  So `independent_verifier_owed=1` in swarm111/112-preflight/
  saturation sheets is also superseded — verifier is DONE.
- Stale sheets still saying 10/11 / t18-enlarged-NO:
  `drafts/swarm116_next_critical.md` §9 (gap-1 t18 10/11) and
  `drafts/swarm116_enlarged_axioms_prep.md` ("t17/t18/C19 enlarged
  NO", 77-theorem C13+t15 file). Do not brief from them on t18.
  STATUS.md body likewise lags (10/11). Trust swarm111/112/113.

Ceiling unchanged: tag `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1
(not true-annihilator), q_computed=0, isoUsed=0, kerDimUpper=11,
localDim=37. Never bare "t18 cond2=1". Span-full buys cond2
vacuity in the computed (GRH-labelled) kernel only; delta_class/
GRH removal (certify at t18), saturation claim C (3-sat UNKNOWN
R5), Coleman logs of the 11 basis generators, S1a/S1c remain owed.

## Next lane (main-held, disjoint from all light lanes): 1 Lean slot

Exactly swarm113_dispatch_next item 1, still the t18 critical path:

- Target `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`,
  sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
  (re-hashed this lane, matches), 5,968 lines, 1,157,405 B,
  81 theorems/80 defs, imports=0, sorry/admit/axiom_decl/
  native_decide_code=0, generator `--check` byte-identical EXIT:0
  (swarm112 preflight). New quartet: `shape_t18_enlarged`,
  `span_gamma_t18_enlarged_eq_univ`, `cond1_t18_enlarged`,
  `cond2_t18_im_eq_pi2Gamma_enlarged` (all `decide +kernel`).
- Caps: inner_timeout_seconds=1800, timeout_minutes=60, oai=false,
  `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory.
  NOTE: 1800/60 is enlarged-bridge precedent, not a cap pinned in
  preflight — main confirms at dispatch; confirming is not a raise.
  No cap raise without Jason.
- Preconditions (main): sha verify (STOP on mismatch), commit/push
  within standing H2 scope + record pushed head (commit state of
  these bytes UNKNOWN to light lanes; GHA checks the ref, not the
  tree), `gh run list` dedupe for same kind+target before dispatch.
- Acceptance: banked slot.log with head=pushed head, EXIT:0,
  elapsed/RSS (kind=lean emits no RESULT; EXIT+RSS+head is the
  triple), jointly with the swarm112 verifier RESULT above.
- Fallback pre-registered: OOM/timeout (1.16 MB, two 2048×37 Bool
  literals; shape Nodup + cond2 equality are the risk) ⇒ split
  per-theorem/per-row, phi precedent; do NOT retry same shape,
  caps frozen.

## Disjoint light lane that can run in parallel (producer/diagnostic)

Axioms harness for the 81-theorem file — owed after EXIT:0 and not
yet built: the file has no `#print axioms`. One light lane writes
the scratch/spec only (no dispatch): append prints for the 4 t18
theorems minimum (all 81 if cheap), each ⊆ {propext,
Classical.choice, Quot.sound}; any sorryAx/Lean.ofReduceBool =
FAIL. Do NOT reuse `drafts/cond2_enlarged_axioms_scratch.lean`
(swarm116 axioms prep): that is the older 77-theorem C13+t15 file
`swarm107_..._enlarged.lean` sha `de60d0e1…6389`; dispatching it
and the 81-file both would duplicate the C13/t15 layer. Main picks
ONE enlarged bridge as canonical (recommendation: 81-file, it
strictly extends) and retires the other from the queue.

Explicitly NOT next for t18: saturation/R3 fan-out (deferred until
C13 pilot verdict, swarm112_saturation_next; 11 basis logs is the
largest bill, 1–2 CAS slots, prec≤12), Coleman t18 logs, delta/
certify pricing, halving diag (retired for cond2 by span-full once
Lean+axioms land; do not revive).

## Jason decisions flagged

1. None owed for the Lean slot itself if main confirms 1800/60 as
   precedent within standing approval; a cap raise, same-shape
   retry after OOM, or split-shape escalation beyond precedent
   would need Jason.
2. Canonical enlarged bridge choice (81 vs 77) is main's, recorded;
   escalate only if promotion over landed bridge is contested.
3. R3 fan-out to t15/t18, prec>12, certify/delta spend at t18:
   fresh Jason decision, not authorised by span-full.

RESULT swarm116_t18_next premise=superseded span=11/11 crack24_c11=1 verifier=done_mutations136 pi2_eq_im=2048 lean_target=swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e caps=inner1800_min60_oai_false_precedent_main_confirms next=main_lean_slot+parallel_axioms_scratch_spec stale=swarm116_next_critical,swarm116_enlarged_axioms_prep,STATUS GRH=1 stage1=1 q_computed=0 dispatched=0 lean_run=0 git_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: brief premise (10/11 gap-1) and two swarm116 sheets
  lagged crack24/verifier landing, so the lane first had to
  disprove its own assignment; two competing enlarged bridges
  (77 vs 81 thms) both carry dispatch-ready sheets.
- Rule that would help: a lane brief naming a span/gap must pin
  the RESULT line + date it was read from; when a slice closes,
  same-turn supersede banner on every sheet quoting the old span,
  and one canonical artefact per layer named in the queue.
- Measure: next t18 brief cites span=11/11 + verifier RESULT;
  zero dispatch-ready sheets for the retired 77-theorem file.
