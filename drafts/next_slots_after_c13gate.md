# Next slots after bridge C13 gate fold

Date: 2026-12-20 (H2 swarm54 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself; each slot runs under its own
exec sheet, main-held, one heavy CAS / one Lean check at a
time, never concurrent.

## 0. Predecessors, with ceilings

- Bridge C13 header-gate fold LANDED via generator only:
  gate 1 C13 half discharged (stoll_q_verifier PASS ok=1 +
  self-test PASS on record), **C7 half OPEN**; gate 2
  adjudicated (generic Selmer verifier default PASS, 0
  errors / 4 warnings). Header-only diff, bodies
  byte-identical to bridge68, 68 theorems, bridge sha256
  `f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`,
  generator `0730899e…27b0`, `--check` PASS, serialized
  Lean EXIT:0 (`check_20261220_cond2_bridge_c13gate.log`),
  axioms total=68 none=50 propext=18 other=0. Ceilings:
  C13 GRH-ambient, [269] omitted-model-bad-prime
  completeness debt (never gate on `--canonical`),
  exporter-asserted quadpair/divpoly certs, Stage-1 not
  true-annihilator, `curve_B` must not shrink on logs
  alone, finite layer unwired, promotions 0, H2 open.
- φ sweep complete: δ_unit^hi = 0 on all 11
  GRH-conditional curves (rank φ = t, RESULT + EXIT:0,
  Pmax=2000/cap300s). δ_class unbounded everywhere; no GRH
  label moved. Honest slack budgets B = thr − kerDimUpper:
  C19 9, C13 8, t16 8, t15 7, t17 7, t10 5, t14 5, t11 4,
  t18 4, t12 2, t9 2. Rank-bound close needs proved
  δ_class^hi ≤ B and is provisional on B1/B2a; σ route
  still needs δ = 0 total or per-field immunity proof.
- δ_class queue (`delta_class_queue_v3.md`): GS shave
  needed C13=1, C19=1, t16=2, t15=2, t10=3, t17=3, t11=4,
  t14=4, t18=6, t9=6, t12=7 — **every GS number
  conditional on unproved 2-tower finiteness, hypothesis
  in the same sentence as any quote**. Queue by shave, not
  B. Certify caps unchanged; longer certify runs are a
  Jason machine-commitment decision, never queue pressure.
- t8 basis audit PASS raw-dot (c ≡ 19980 mod 3¹⁰, shadows
  49707/11880 rejected, no re-export); promotion steps
  3–5 owed, not true-Ann, t8 not closed.
- Estimate rejudge24 ~85% unconditional / ~57%
  LTS-submittable (judgement, scored 84.75/57.0).

## 1. Serial order

### Slot 1 — C13 Slot V (RUNNING at writing)

Main-held, cap 300s, nf-only, script
`drafts/c13_sgen_valuations.gp` (sha256 `83ff9116…2829`),
log `drafts/pari_20261220_c13_sgen_valuations.log`
(START 2026-12-20T15:11:48Z, gp_path pinned
`~/miniforge3/envs/sage/bin/gp` — bare `gp` is not on PATH,
first attempt EXIT:127 preserved as
`..._pathfail.log`, never overwritten).

- Expected: `RESULT c13_valuations rankV=32 kerVdim=13
  permBlock=1 unitValsZero=1 decPinned=1`, EXIT:0. Missing
  RESULT = failure even on EXIT:0.
- As expected ⇒ C13 S-unit identification discharged, dec
  order pinned for Slot GS; proceed down this list, Slot
  GS stays gated at Slot 5 position.
- Any deviation ⇒ record ker V basis verbatim from log,
  re-derive candidate count, **do not** proceed to Slot GS
  on the expected-space script; deviation handling becomes
  the next design slot, same swarm.
- Timeout EXIT:124 ⇒ Slot V undecided, not a kill; no
  silent cap extension — rerun at a larger cap is a fresh
  pre-registered decision with stage prints showing where
  time went.
- Ceiling: valuations/dec pinning only; no δ_class bound,
  no GRH label moves on Slot V alone.

### Slot 2 — C7 verifier + gate-1 fold-in

Per `drafts/c7_verifier_next.md`. Light Python, main-held,
`test ! -e`-guarded logs, sha-pin headers (q-export
`b8e14a1b…`, Selmer `8f82d438…`, verifier `0f864e91…` —
same verifier bytes as C13 PASS).

- Self-test → `stoll_q_verifier_selftest_c7_20261220.log`
  (or cite C13 self-test log, same sha — main's call,
  recorded in log header either way).
- Frozen-pair verify → `stoll_q_c7_verify_20261220.log`;
  expected (derived, not a run): `RESULT stoll_q_verifier
  t=7 s=1 rankSigma=1 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1`, VERIFY_EXIT:0.
- Mutations M1–M4 on /tmp copies, pre-registered binding
  labels, log `stoll_q_c7_mutations_20261220.log`; quote
  per-mutation, never bare. Y-flip is **non-binding at
  s=1** (the vacuity itself) and must not count toward
  gate-1 coverage. Any mutation surviving ⇒ verifier hole,
  gate stays open, stop and diagnose.
- PASS + M1–M4 all FAIL ⇒ fold-in via generator only:
  gate-1 text rewritten (discharged gate = rewrite header
  with surviving ceilings, never delete the gate),
  header-only diff verified against bridge sha
  `f2709ae3…84f4`, then serialized main Lean re-check +
  axiom gate re-owed (expect 68 thm, 50 none / 18 propext
  / 0 other), mutations not re-owed if bodies
  byte-identical. MemAvailable ≥ 300Mi gate logged;
  exact `~/.elan/bin/lean` path in log header.
- Ceilings: validation-only corroboration; vacuity
  (`cond2_c7_im_eq_pi2Gamma`) remains the proof route,
  S1b n/a only because Y unwired, GRH-free via certify,
  B2a/B2b/B3/S1a labels stand, no curve closed, `curve_B`
  must not shrink on logs alone. Dropping the
  VALIDATION-ONLY tag would be a route change importing
  S1b — refuse.

### Slot 3 — t8 promotion steps 3–5

Per `drafts/t8_promotion_exec.md`. Serialized main Lean,
one check at a time; swarm quiesced during checks.

- Step 3: main-supplied theory labels (L1/L2/L3, S1a/S1b/
  S1c, shape pins, B1/B2/C1/C2 disposition) — none
  invented by swarm agents; OBLIGATIONS row per label.
- Step 4: single-row fused cert, full length-14 row
  mandatory, generator-transcribed finite layer with
  refuse-to-emit asserts incl. weighted-shadow refusal
  (49707/11880 ⇒ convention regression), `--check`
  byte-identical; one fused labelled field, never vacuous
  Prop / mod-only congruence / sorry / axiom.
- Step 5: Check A finite / Check B fused+assembly,
  pre-registered log names, exact lean path, sha +
  MemAvailable ≥ 300Mi in headers; axiom gate (sorryAx /
  ofReduceBool / unexpected Classical/Quot = FAIL); 6
  pre-registered binding mutations, each expect
  MUT_EXIT:1, quoted per-mutation with binding theorem.
- Exit is exactly one of: Pass (true-Ann-on-the-slice
  quotable whole with all labels; still not t8-closed,
  H2 open; docs folded same turn) or logged shape defect
  (ceiling/counts unchanged). Re-export only as its own
  cap-900s slot if forced; none queued.

### Slot 4 — Assembly W1

Per `drafts/assembly_w1_exec.md`. Serialized main Lean,
timeout 900 per check, reqFree=300Mi memGate verdict
logged, sha-drift = STOP.

- Check A: copy dependency closure of the three discharge
  lemmas into `h2_spectral_bridge_full.lean` (copy bodies,
  do not import glue; glue marked superseded, not
  deleted); fields untouched.
- Check B: delete `prime_factor` +
  `exists_prime_two_mod_three` fields (10 → 8), ht6 arg
  deleted from `no_rawSol`, `conclusion_of_no_rawSol`,
  `branchB_t_mem`; acceptance greps incl. remaining-8
  field list.
- Check C: axioms scratch, 6 theorems, standard-three
  subset, sorryAx/ofReduceBool = FAIL.
- Check D: pre-registered binding mutations (conclusion
  flip per lemma, MUT_EXIT:1 with binding label) plus
  field-resurrection control explicitly non-binding in
  Lean, caught by field-count grep.
- One variable per check; docs fold same turn as Check B
  EXIT:0. Ceiling: closes no curve/branch/H2, remaining 8
  fields labelled, no estimate bump claimed, W2 not
  staffed until import cost is priced.

### Slot 5 — C13 Slot GS (gated)

Runs **only if** Slot 1 landed exactly as expected
(rankV=32, kerVdim=13, permBlock=1, unitValsZero=1) and
Slots 2–4 have not displaced it by a logged defect.
Per `gs_delta_class_c13_exec.md` §2 G0–G5 verbatim,
cap 600s, main-held, one heavy CAS at a time,
`test ! -e` log guard, no `bnfcertify` anywhere.

- G5 negative control at C7/t8 first if cheap, identical
  pipeline.
- Success ⇒ δ_class^hi ≤ 8 at C13 **conditional on
  2-tower finiteness (unproved)** — hypothesis in the same
  sentence as the number, every time; rank-bound leaf
  only, provisional B1/B2a, σ untouched, GRH label not
  removed. STATUS/OBLIGATIONS + queue row updated in the
  swarm that lands the RESULT.
- Timeout/failure ⇒ Route A at C13 dead-or-undecided as
  logged; no cap extension without fresh pre-registration;
  C19 mirror (`gs_delta_class_c19_exec.md`, shave 1,
  B = 9, own Slot V cap300s first) becomes the shave-1
  head, numbers never transplanted from C13.
- Behind GS, in shave order: Slot V diagnostics t16, t15,
  t10 (nf-only cap300s each, serialised; s ≥ 2 gated on
  ker V ⊋ units, dyadic cap); t11/t14 diagnostic only;
  t18/t9/t12 GS-dead — no δ_class slot beyond S-unit
  identification.

### Slot 6 — t15 fork (Jason decision, solicited now)

Per `drafts/t15_decision_brief.md`. Execution last in
this serial order; the decision itself should be asked
now so the slot is not idle-waiting later. Default held
until Jason decides: **B + C at cap 1800s** (worst-reps
diag reps 16,32, N=6200 ceiling, export discarded, plus
structural audit), no auto-rerun, no cap raise, no
tolerance widening.

Decisions that are Jason's, explicitly:
- cap hold 1800s vs raise 2700–3600s (full N ≥ 5900,
  option A′; A at N=5190/cap1800 priced <50%);
- B reps 16+32 vs structural sheet's rep16-only T1 first
  (ordering tension must be resolved in the decision,
  not by the runner);
- N ceiling and export-discard discipline;
- ordering vs Slots 2–5, or park (option D).
- Ceiling whatever is chosen: EXIT:4 = precision
  exhaustion, never cond2 failure; no t15 cond2 claim
  without prod RESULT + verifier ok=1; t16–t18 table Ns
  stale adverse, iso gates blocking, no full-tree diag
  at stale Ns.

## 2. Light lane (never concurrent with heavy CAS/Lean)

- t9 paircheck: cap300s, 38 nfhilbert, pins abort-on-
  drift, **MemAvailable ≥ 2GiB gate logged in START**
  (observed ~1.15GiB at writing — defer, never shrink
  parisize, never lower the gate to fit). Pairing-values-
  only ceiling; t9 cond1=0 defect is not δ work and is
  not repaired by paircheck alone.
- Literature checks (no CAS): finiteness threshold for
  t9/C13/t10 (expect kills; GRH-Odlyzko circular),
  Route B c ≥ 2 mechanism (c = 1 recorded useless, not
  half a shave), Shafarevich exact bound. Kill criteria
  stated before searching; a kill is recorded in the
  queue sheet in place, not stacked as a new version.

## 3. Non-authorisations

- No certify run at any cap is queued by this sheet;
  quotient certify (t10 cheapest δ_class = 0 test) stays
  Jason-gated with t9 diagnostic first.
- No δ_class slot for t18/t9/t12 beyond Slot V / S-unit
  identification; no GS slot for any s ≥ 2 field before
  its Slot V evidences ker V ⊋ units.
- No bridge byte change outside a generator fold-in slot
  with its Lean + axiom re-owe; no hand-edited header.
- Nothing committed/pushed/submitted without Jason
  approval for that specific action.

## Friction footer

- Trouble: Slot 1 was already running when this sheet was
  written, so its RESULT cannot be quoted here without
  racing the log; gate-1 "C13 discharged" invites reading
  the whole gate closed while the C7 half is the actual
  next slot; GS shave numbers sit one slot away from
  being quoted without the finiteness hypothesis; the t15
  decision is last in execution order but first in
  solicitation order, which reads as a contradiction if
  unstated.
- Rule: running slots are recorded as running with their
  expected RESULT shape and deviation rule, never with a
  predicted outcome; split gates are always quoted split
  (C13 discharged / C7 open); every GS number travels with
  "conditional on 2-tower finiteness (unproved)" in the
  same sentence; decision slots state solicitation order
  and execution order separately.
- Expected effect: the serial queue can be executed top
  to bottom without re-deriving gates, caps, or ceilings;
  a Slot V deviation reroutes to design instead of
  silently staffing GS; no GRH label, curve, or estimate
  moves on planning text alone.
