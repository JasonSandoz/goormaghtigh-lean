# swarm83 7/10 — phi t10 state after VOID 50847253259

Date: 2026-12-21 (~17:00Z disk check). Scope ONLY this file.
NO Lean/git/heavy/dispatch by author. Nothing committed/pushed.

FOLD: phi t10 is Lean-UNCHECKED, full stop — VOID run 50847253259
pays nothing and no newer phi run/sheet supersedes it; the
swarm79/80 re-shape (generator --shape/diag + staged row_ok_4 +
tee streaming) is specified apply-ready but NOT applied on disk
(generator sha unchanged, no --shape, no diag/cheap/row4 files,
workflow lean line still buffered >>"$LOG"), so phi is NOT
re-dispatch-ready and an identical re-dispatch of
drafts/h2_phi_t10_bridge.lean is forbidden; %/labels unchanged.

## Run ledger (all inconclusive, none quotable as a check)

- Local monolith (superseded sha): OOM EXIT:-9, 73s, peak RSS
  6,014,260 kB (drafts/check_20261220_phi_t10_bridge.log).
  Never retry that shape locally.
- Local per-row split: START-only log, no EXIT
  (drafts/check_20261220_phi_t10_split.log, 2026-12-20T17:30Z,
  MemAvailable 2087820 kB, below the 2 GiB gate). Interrupted,
  not passed/failed.
- GHA 50845845193: external SIGTERM exit 143, ~228s lean,
  no artifact/log tail (drafts/swarm78_phi_t10_fail.md).
  Not syntax, not proven OOM; timeout-vs-cancel undecidable.
  Prime suspect row_ok_4 (deg-17, p=7, last, decide +kernel)
  is a construction guess, unproven — cheap rows may or may
  not have passed inside those 228s.
- GHA 50847253259: VOID (drafts/swarm81_void_lean_slot.md,
  re-verified 16:52Z): kind=lean, head 68807b0…, Run slot
  failed ~277s, Upload log skipped despite if: always()
  (already present — swarm80's missing-condition inference
  was wrong; skip+stuck Complete job ⇒ runner/teardown
  failure), 0 artifacts, still in_progress/stuck at last
  checks (swarm82_new_runs ~16:55Z). Zero diagnostic bytes:
  not evidence target is false/slow/OOM.
  Identity conflict to fold, not paper over: swarm81 says
  target NOT recoverable from gh, dispatcher one-liner owed;
  drafts/next_gha_queue2.md + swarm82_new_runs +
  apply_phi_axioms_card claim it IS phi t10
  drafts/h2_phi_t10_bridge.lean timeout 120m. Either way the
  phi consequence is identical: no EXIT, no slot.log, check
  still owed whole. If it was phi at 120m un-reshaped, that
  was NOT the carded re-shape slot (swarm82_queue_v3 slot 2)
  and must be recorded as such, not as slot 2 spent.
- No newer phi run found on disk: 50851678582 is assembly
  kill EXIT:1, not phi; swarm83 sibling sheets name no phi
  run; newest phi sheet is drafts/apply_phi_axioms_card.md
  (16:56Z) but it still says "check in flight, apply when
  50847253259 lands" — stale against the VOID fold, its
  Gate 0 can never fire as written. Its axioms inventory/
  acceptance bundle remain usable ONLY after a real EXIT:0.
  drafts/now_status.md / go_status.md likewise still carry
  "50847253259 in progress" — propagation debt, main folds.

## Artefact state (disk-verified this sheet)

- drafts/h2_phi_t10_bridge.lean: sha256 e98d6cac…da053,
  22781 B / 644 lines, generator --check byte-identical PASS
  (drafts/gen_phi_t10_split_20261220.log). Emitted ≠ checked.
  Ten row_ok_i cheap-first 2,3,6,9,0,1,7,8,5,4; rows_ok by
  simp assembly; no decide on certRows.all; import-free.
- drafts/gen_phi_bridge.py: sha256 5d2bbc60…dbdf7, exactly
  the pre-patch sha recorded in swarm80_phi_gen_patch.md.
  Grep: no --shape / diag- / row4staged. Patch NOT applied.
- .github/workflows/heavy-slot.yml: lean still
  `/usr/bin/time -v $TO lean -j1 -s65536 target >>"$LOG" 2>&1`
  (buffered, no tee/PIPESTATUS streaming); Upload log
  if: always() present. Tee hunk NOT applied.
- No drafts/*phi*diag*, *cheap*, *row4* emitted files exist.

## Re-shape readiness: specified, not ready

Ready as spec: swarm79_phi_t10_fix.md (diag variants with
byte-equivalence to canonical — markers must NOT relax
check_emitted_text quote/hash bans; staged argmax row:
irreducible/modPoly/ten symbolBit decides; eprintln markers)
+ swarm80_phi_gen_patch.md (apply-ready hunks H1…, anchors
verified at current generator sha, --shape full must stay
byte-identical e98d6cac…). Queue slot carded:
swarm82_queue_v3 slot 2 (GHA lean ×2, timeout_minutes≥60
never ~5, cheap-rows EXIT:0 then row_ok_4 alone EXIT:0, then
axioms + M1–M6 as separate serial slots).

Blocking, in order, before any phi dispatch:
1. Main folds VOID + identity (dispatcher one-liner or
   explicit unknown), records slot state; stuck job terminal
   state or recorded cancel/abandon decision (main/Jason).
   One-heavy-slot discipline per queue_v3 (per-target GHA
   concurrency ≠ authorisation to parallelise).
2. One implementer applies swarm80 hunks (generator +
   workflow tee), --shape full byte-identity gate first,
   static audit + mutation flips of checker; canonical file
   never hand-edited.
3. Prep landed at a Jason-approved pushed head; dispatch
   record same minute (run/kind/target/args/head/cap/
   timeout_minutes).
4. Dispatch diag-cheap / cheap first, then row4staged —
   never the un-reshaped full file again, never ~5m cap.
   Acceptance = banked slot.log EXIT:0 + elapsed + peak RSS
   + head sha, never run conclusion alone.
Only after both EXIT:0: axioms scratch (apply_phi_axioms_card
bundle, re-grep inventory) + M1–M6 mutations, serial slots.

Ceiling unchanged by any phi outcome: t10 finite layer only;
delta_unit^hi=0 conditional on labelled inputs absent from
file; delta_class open (slack 5); sigma/cond2 not
de-conditioned; GRH label unmoved; zero submittable bytes
until check+axioms+mutations+docs fold pass whole.

## Friction footer

- Friction: three phi venues burned (local OOM, GHA SIGTERM,
  GHA VOID/teardown) with zero diagnostic bytes each time,
  while sheets stacked claiming "in flight" after the run
  was already void; the fix spec has sat unapplied across
  swarm79→80→81→82→83 because each swarm re-states state
  instead of one implementer applying the hunks.
- Smallest fixing rule: a run id may be written "in flight"
  in a status sheet only with a same-hour gh timestamp;
  VOID/terminal folds must grep-and-strike every sheet naming
  that id in the same turn. And: apply-ready patch plans get
  an owner+slot in the next queue, or are explicitly parked —
  no third re-statement swarm.
- Measure: next phi artefact is either the applied generator
  patch (new sha + --check log) or a banked slot.log; zero
  further phi state sheets until one exists.
