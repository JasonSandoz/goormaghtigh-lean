# swarm116 — single ranked main-dispatch queue (audit)

Date: 2026-12-21. Light read-only audit; this note is the only write.
NO dispatch/git/Lean/GHA/CAS in this lane. H2 OPEN, closes=0,
delta_paid=0; nothing below is dispatched, banked, or quotable yet.
Sources: `swarm116_t18_axioms_spec.md`, `swarm116_phi_t10_verify.md`,
`swarm116_enlarged_axioms_prep.md`, `swarm116_bddf_t14_verifier_wrapper_spec.md`,
`swarm116_coleman_fused_prep.md`, `swarm116_assembly_step4_prep.md`,
`swarm116_assembly_venue_prep.md` (all in `drafts/`).
Existence re-checked this lane: t18 scratch, BDDF wrapper, and Coleman
fused file absent; enlarged-77 scratch, phi assembly, Coleman interface,
bridge present; Coleman labels still 11×`None`.

Universal preconditions (every Q item, main-held): target committed/pushed
on ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2` (GHA checks the ref,
not the working tree; wrong-ref runs are vacuous), pushed head recorded,
`gh run list` dedupe for same kind+target before dispatch (a running/queued
same kind+target = wait, never re-dispatch; concurrency group excludes
args/repo_deps), bank `slot.log` verbatim same turn. kind=lean emits no
RESULT: acceptance = EXIT+RSS+head+target. Caps frozen as listed; any
raise, or same-shape retry after OOM/timeout, is a Jason decision.

## Ranked queue

| Q | Dispatch (kind → target) | Cap (inner/min) | State |
|---|---|---|---|
| 1 | lean → `drafts/cond2_enlarged_t18_axioms_scratch.lean` (81 prints) | 1800/60, oai=false | build scratch, then dispatch |
| 2 | lean → `h2_spectral_bridge_full.lean` (8-field gate, oai=true) | 3600/180 | dispatch-ready modulo dedupe/head |
| 3 | lean → phi t10 split, 12 targets (see order) | 600/30 each, oai=false | dispatch set = 12 on repo evidence |
| 4 | python → `drafts/bddf_t14_verify_shard0.py` (verifier shard0) | 900/30, oai=false, args/env empty | create wrapper verbatim, then 1 dispatch |
| 5 | lean → `drafts/ColemanTrueAnnihilator.lean` (interface) | unpinned; main pins (600/30 precedent only) | HOLD — gated, see below |
| 6 | lean → `drafts/cond2_enlarged_axioms_scratch.lean` (77/8 prints) | — | RETIRED — do not dispatch |

Ranking basis: ready-now first, one slot banking the most slices first,
gated/retired last. Q1–Q4 are mutually independent (distinct kind+target)
and may run in parallel on GHA; rank is dispatch priority, not a serial
dependency, except where a gate is stated.

### Q1 — t18 81-theorem enlarged bridge + axioms (canonical enlarged slot)
- Build (main): copy `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
  (sha256 `afa12638…d7e`, STOP on mismatch) to the scratch target, append
  the 81-line `#print axioms` block from `swarm112_axioms_harness.md`
  verbatim; preflight: print count=81, diff = added lines only, name-set
  equality both directions. 81 recommended (honest floor 12, brief floor 4;
  main records reason if not 81). One slot total — do not also dispatch
  the plain 81-file unless already dispatched.
- Acceptance: EXIT:0 + exactly 81 axiom reports, name-set equal, every
  axiom ∈ {propext, Classical.choice, Quot.sound}; any `sorryAx` or
  `Lean.ofReduceBool` = hard FAIL, no promotion/hand patch. Predicted
  63 none / 18 propext; standard-axiom deviation named per theorem.
  Parser mutations (swarm112 harness, 10) all REJECTED before quoting.
- Ceiling: tag `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, q_computed=0;
  never bare "t18 cond2=1". Jason flag: only if promotion over the landed
  bridge is contested, or cap raise / OOM retry (else split, caps frozen).

### Q2 — Assembly 8-field bridge gate (NOT step-4 apply)
- Preconditions: `sha256sum h2_spectral_bridge_full.lean` =
  `0b7fda05…98e25a` (STOP otherwise); dedupe — no banked bridge log exists
  and steps 6+7 are applied-unchecked, so this one check covers 6+7
  combined attribution. Optional piggyback: if main first lands the
  venue workflow commit (repo_deps input+step, alone, YAML-checked), add
  `-f repo_deps=h2_y_mod4_eq2_kill.lean` to prove the dep-build step in
  situ (8-field bridge does not import kill, so import resolution is
  still first proven by step 4 or a smoke on
  `h2_eisenstein_inert_locks.lean`).
- Acceptance: slot.log + oai.log, 7× OAI EXIT:0, target EXIT:0, RSS,
  head; fields=8 recorded against that log.
- Step 4 (8→7, out-sha `4e3ea054…17b1c4c`) stays gated on BOTH this
  green fold (or a recorded main stacking waiver — default gate-first)
  AND the kill-olean venue; then same shape + repo_deps flag, axioms
  scratch ⊆ standard three. Jason flag: cap >3600/180, dep timeout
  >1800; waiver itself is a main decision, recorded as such.

### Q3 — Phi t10 split: 12 targets, not assembly-only
- Repo evidence: manifest 12/12 OK, banked 0/12. Assembly-only dispatch
  is valid ONLY if main first folds external green artefacts for
  common+row0–row9 (run id, EXIT, RSS, head, file sha = manifest sha).
  Otherwise dispatch all 12, cheap-first: common, row2, row3, row6,
  row9, row0, row1, row7, row8, row5, row4 (memory-risk, deg-17),
  assembly (`ad4cde04…d3ec1`, fix2 unrun) last. One dispatch per target;
  never the un-split shape (EXIT:-9 OOM precedent).
- Acceptance per target: EXIT:0 + RSS + head = pushed head carrying the
  manifest sha. 12/12 green then owes axioms scratch + mutations M1–M6.
  Ceiling: t10 φ finite layer only; δ_class/GRH unmoved.
  Jason flag: inner >600.

### Q4 — BDDF t14 verifier shard0 calibration (exactly one dispatch)
- Create `drafts/bddf_t14_verify_shard0.py` verbatim from the wrapper
  spec (16 lines, 544 B, sha256 `a1c6ecf8…962e`; hash-check before
  commit). Preconditions on ref: wrapper, patched
  `drafts/bddf_t14_shards.py` (`9aac97cb…4701`), its imports,
  `drafts/t14_selmer_fast_v3.json`, `drafts/banked_t14_shard0/slot.log`
  (paired=14165, EXIT:0). Bank log to
  `drafts/banked_t14_verify_shard0/slot.log`.
- Read branch from slot.log in precedence D-common, C, A, B (spec):
  A = EXIT:0 pass=1 verified=14165 rejected=0 → only then price shards
  1..31 (distinct wrappers, predicted ≤720s each); B = EXIT:124 with
  PROGRESS, r=u=0 (expected; completion needs ≤63.5 ms/rec) → STOP,
  reprice, no cap raise; C = any rejected/unverified >0 → STOP,
  diagnose; D = common-gate failure / no PROGRESS → void, fix and main
  decides on a fresh single dispatch. No branch moves
  delta_paid/poitou_owed/grh. Jason flag: cap >900, B0 >5e6, re-shard.

### Q5 — Coleman interface: HOLD (gated, do not dispatch yet)
- `drafts/ColemanTrueAnnihilator.lean` (sha256 `bea56a38…5cf`) is
  unchecked, but its check belongs with fused step C: labels still
  11×`None` (`labels_missing=11`, `lean_fused_ready=0`), so lane 3
  (main adopts/edits/dated-STOPs the 11 texts + rKnown fold +
  OBLIGATIONS rows) must flip first; any interface byte change re-owes
  the check, and if standalone-copy is adopted the interface check is a
  separate artefact, not a substitute for the fused slot.
- Sequence after flip: B implement `emit_fused()` + emission (1 light;
  FORBIDDEN-scan scope pinned, fused field + two package terms both
  named) → C fused Lean slot + separate interface slot (own EXIT:0
  each, verdicts never folded) → D axioms scratch + 10 mutations →
  E docs/ceiling same turn. Caps: prec=10/guard=15 frozen, no CAS
  re-export authorised; Lean inner/minutes unpinned in sheets — main
  pins and records at dispatch (600/30 is precedent, not a frozen cap).
  Jason flag: prec/guard/cap raise. Label adoption is main's, not Jason's.

### Q6 — Enlarged-Γ 77 axioms slot: RETIRED (canonical = Q1)
- `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean` (77 theorems,
  `de60d0e1…6389`) + scratch `drafts/cond2_enlarged_axioms_scratch.lean`
  (8 prints, `a8e75ebe…be08`) are strictly subsumed by Q1: first 77
  theorem lines identical in order, theorems 78–81 = t18 quartet, the
  8 prints ⊂ Q1's 12 enlarged prints. Keep on disk as provenance;
  do not delete, do not dispatch. The enlarged-axioms-prep sheet's
  600-vs-1800 cap ambiguity is moot once retired — Q1's single cap
  (1800/60) governs the enlarged layer.

## Dedupe warnings (read before any dispatch)
1. Q1 vs Q6: dispatching both re-elaborates C13/t15 twice and banks two
   competing enlarged bridges. Exactly one enlarged target: Q1 scratch.
2. Q3 assembly-only vs 12: assembly green alone banks 1/12, not the
   split; quoting "phi checked" needs all 12 at manifest shas.
3. Q4 verifier vs producer: producer shards 32/32 banked/spent — never
   re-dispatch producers; wrapper is a distinct target precisely so it
   does not serialise behind `bddf_t14_shards.py`; shards 1..31 wait
   for the branch letter.
4. Q2 vs step 4: same kind+target serialises; dispatching step-4 shape
   before the 8-field fold destroys per-step attribution (6+7 already
   combined). Gate first, or recorded waiver — never silent stacking.
5. Q5 interface vs fused: distinct targets, distinct EXITs; neither
   verdict substitutes for the other. No Coleman dispatch before the
   labels flip.
6. Generic: `gh run list` same kind+target check before every dispatch
   (dispatch state of all Q targets is UNKNOWN to this light lane);
   head sha in slot.log must equal the pushed head dispatched.

RESULT swarm116_dispatch_queue queue=Q1_t18_81_1800_60,Q2_assembly8_3600_180_oai,Q3_phi12_600_30_each,Q4_bddf_t14_verify_shard0_900_30,Q5_coleman_interface_HOLD_labels11,Q6_enlarged77_RETIRED canonical_enlarged=81file dedupe_warnings=6 jason_flags=cap_raises_only_plus_contested_promotion dispatched=0 lean_run=0 git_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: six swarm116 sheets each carry a dispatch-ready command, but
  two of them (enlarged-77, t18-81) target the same layer and one
  (phi assembly) reads as 1 dispatch where repo evidence says 12 — a
  main dispatching sheet-by-sheet would double-bank the enlarged layer
  and under-bank phi. Rule: one ranked queue note per swarm naming
  exactly one target per layer, retired targets listed as do-not-dispatch
  (not omitted), and dispatch-set size stated where a sheet's headline
  understates it. Measure: next dispatch batch = Q1–Q4 targets only,
  zero Q6 dispatches, phi banked count quoted as n/12.
- Trouble: caps for the same slot differ across sheets (enlarged
  600 vs 1800; Coleman unpinned vs 600/30 precedent). Rule: queue note
  states ONE cap per target and labels precedents as precedents.
  Measure: every dispatched command's inner/minutes matches this note
  or a recorded main/Jason deviation.
