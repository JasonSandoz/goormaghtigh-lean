# swarm126 status-fold draft — swarm121–125 state (for main to fold)

Date: 2026-12-22. FAST draft only. **Do not edit STATUS/README/plan/
OBLIGATIONS from this lane** — main folds. No Lean/GHA/git/CAS run here.
Head at draft time: `3204691` (Bank t18 bridge slot failure no artifact);
swarm121–125 artefacts below are mostly uncommitted drafts/ — verify
commit state before quoting any of them as banked.

## Headline (paste-ready)

**H2 OPEN. ~86% unconditional / ~60% LTS-submittable (judgement,
unchanged through swarm121–125).** No leaf/reduction fully closed,
closes=0, nothing uploadable. Swarm121–125 was fault-localisation,
emission, audit and piece-kills — real narrowing, no % movement:
C19 crack102 cells 15+23 killed whole (span still 5/6), t18 enlarged
bridge resplit into dispatchable shards (none yet Lean-checked),
PoitouLinkage emitted (unchecked, delta_paid still 0), delta t15/t16
both audited BLOCKED at frozen caps. Defaults authorised 2026-12-21
stand: `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`; caps frozen everywhere
below; no rerun/raise authorised.

## What landed swarm121–125, by lane

### C19 gap-1 / crack102 (span 5/6, c5+c6=1 missing, isoUsed=1, kerDimUpper=7, GRH=1)
- swarm121: killed-box audit + next box priced (deg17 w7 |3|-present,
  72 half-lanes, 2,110,524,416); iso half-discharged on paper
  (s∈{5,6}), discharge = one certified v=2 local row OR gap-1 hit +
  rule amendment, independent, do not serialise.
- swarm122: `drafts/crack102.py` constructed; swarm123 review PASS.
- swarm124 P1–P4, all `timeout 300`, EXIT:0, hits=0/raising=0,
  kill=1 piece-only: cell15 (-1,+1) half0 27,035,008 tested 95.3s,
  half1 27,035,008 84.8s; cell23 (+1,+3) half0 31,135,104 89.1s,
  half1 31,135,104 94.4s. Pilot total 116,340,224 tested.
  **Cells 15 and 23 dead whole; deg17/w7|3| not dead.**
- swarm125 queue: remaining 68 half-lanes / 1,994,184,192 deferred
  ≠ killed; next 8 lanes queued. Span 5/6→5/6 throughout.

### t18 enlarged bridge resplit (span 11/11 crack24; monolith GHA ~48min no artifact, do NOT re-dispatch same-shape)
- swarm121: resplit spec (t18 block = 91.5% of 5,968-line monolith;
  pre-t18 lines 1–1738 must not be rechecked in t18 slots).
- swarm122/123: `drafts/t18_chunk_gen.py`; B0–B7 chunks emitted,
  `--check` CHECK PASS EXIT:0.
- swarm124: A1 `swarm121_t18_core_span.lean` (106 lines, sha256
  `5ddb87a8…f88495b`) + C0 `swarm121_t18_shape_chunk0.lean`
  (540 lines, sha256 `afced44c…b2e91`) emitted, verbatim extraction.
- swarm125: A2 `swarm121_t18_cond1.lean` (106 lines, sha256
  `806603cd…6025384`; filename differs from swarm124's note
  `swarm121_t18_core_cond1.lean` — main pick one before dispatch)
  + generator extended to emit C1–C7 shape chunks (`--check` PASS;
  C1–C7 .lean not yet on disk, default mode emits).
- **None of A1/A2/B0–B7/C0 Lean-checked yet**; dispatchable once
  committed/pushed, parallel per-target on GHA, RESULT+EXIT required.

### Poitou / delta_class (delta_paid=0, poitou_owed=1, GRH=1; paid STRONG t9 only)
- swarm121: BDDF numeric gate closed t10/t11/t12/C13/t14 (t14 incl-S
  +2.1440, excl-S −0.8646, S gain load-bearing); ceiling WEAK
  `delta_class <= B` only, never `=0`, never cond2 de-conditioning.
- swarm122: `drafts/PoitouLinkage.lean` emitted (313 lines, Tier-1
  named theory fields, NOT LTS-submittable) + header edit to
  `bddf_poitou_lemma.lean`. Unchecked — main serialized/GHA check owed.
- swarm123: spelling audit — flagged Mathlib names KEEP/unverified-
  in-repo, main check is arbiter; do not pre-emptively change.
- delta t15 (swarm121 audit + swarm122 harden): **BLOCKED for payment
  at frozen caps** (B0=3e6, cap900); only feasible step is priced
  actual-envelope measurement (main dispatch, buys margin/slope to
  price a Jason B0 decision, not payment). Script hardened: partial
  RESULTs at start/checkpoints so cap900 timeout yields data.
- delta t16 (swarm125): **BLOCKED, wider margin than t15** (B0=6e6,
  cap900); single gated envelope measurement strictly behind t15
  envelope RESULT (same kind+target, never co-dispatch); value is
  falsification/slope only. B0/cap raises, pairing shards, any t16
  campaign = Jason's, default do-not-run on silence.
- t17/C19 delta still open; Route A dead everywhere (shave=0).

### t12 gap-2 (span 5/7, GRH=1) / t17 iso / Coleman / assembly
- t12: swarm121 audit (no producer run, two distinct-e hits needed);
  swarm125 fold applied B2+B7 to dispatch spec (`signed=0` explicit)
  and B3 wrapper built (`t12_p2_wrapper.py`, self-test 17/17 PASS).
  **fold_ok still 0**: B1 main signature (E1/E2 accept-or-alternate)
  + legacy-field R3 decision remain; do not dispatch yet.
- t17 iso: not discharged, sole blocker to quotable t17 cond2 claim;
  quote kerDimUpper=7 never bare kerDim=5; Route B slot gated on
  Jason cap decision below.
- Coleman t8: labels_missing=11; swarm121 adoption package +
  swarm125 steps 3–8 emission prep READY, not adopted; execute only
  on Jason go for default combo, one edit set or STOP.
  true_ann=0, promotions=0.
- Assembly: BridgeInputs 8 fields, step4 `closed_mod4` gated;
  swarm125 exact `repo_deps` patch for heavy-slot.yml prepped
  (scratch-verified, workflow NOT edited; venue moves no %).

## Decisions owed from Jason (unchanged, do not re-ask settled defaults)
1. t17 Route B exact-test cap 120→400 (gates t17 iso discharge slot).
2. Poitou BDF08 journal visual waiver-vs-fetch (preprint 2005-12-05,
   journal spot-checked pp.1185–1187 only; cited in PoitouLinkage).
3. Coleman t8 labels adoption — default combo only, one edit set.
Plus main-internal (not Jason): t12 B1 signature + R3 legacy-field,
A2 filename pick, PoitouLinkage/t18-shard dispatch + commit of
swarm121–125 drafts, delta t15 envelope dispatch (within frozen caps).

## Suggested fold targets for main
- STATUS: headline block above verbatim; crack102 cells 15/23 dead,
  68 half-lanes deferred; t18 shards emitted-unchecked; PoitouLinkage
  emitted-unchecked; delta t15/t16 BLOCKED.
- README: % unchanged 86/60 judgement, closes=0, nothing uploadable.
- plan: next = crack102 next-8 queue, t18 A1/A2/B/C pilot dispatch,
  PoitouLinkage check, t15 envelope (then t16 gated), t12 B1 sign.
- OBLIGATIONS: iso t17/C19, saturation/Coleman fusion, delta
  formalisation t10–t18/C19, Coleman labels_missing=11 until adoption.

## Friction footer
- Friction: swarm121–125 state spread across ~35 draft files with no
  single index; several lanes re-state ceilings but none updates a
  shared headline, so status folds require re-auditing each lane.
  A2 filename drift (swarm124 note vs swarm125 brief) is the same
  class. Also large pycache deletions/modifications in git status
  noise the commit picture.
- Rule: each swarm's closing lane writes/updates one
  `drafts/swarmNNN_status_fold_draft.md` (this file's shape) and
  pins artefact filenames+sha256 there; main folds from that alone.
  Keep `__pycache__` out of git status (gitignore / exclude on add).
