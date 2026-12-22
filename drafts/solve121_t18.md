# solve121 Lane5 t18 bridge — codes_eq truncation was the chunk killer

Verdict: H2 OPEN, closes=0, delta_paid=0. Pilot+chunks FIXED+PASS 9/9 slots. t18 span 11/11, cond2 vacuous pending
bridge integration; nodup_pi row = these 8 chunks.

## Failure history (three distinct bugs, conflated in briefs)
1. SIGTERM 143: lane116 256-row List-Bool Pairwise decide (9/9).
   Fixed by lane118 resplit: Nat codes, 8x32 segments, max decide
   128 elems, 23 decide+kernel/file, maxRecDepth 10000.
2. Core-name errors + unknown-x: lane118 pilot EXIT:1
   (mem_cons_self implicit, mem_append rw); lane120 fix, then
   lane120 pilot 51161778531 EXIT:1 unknown x93/94 (subst hax
   eliminates x; ha x/h2 x -> ha a/h2 a, lane122). Pilot
   51166157456 EXIT:0, axioms propext/Quot.sound only.
3. NEW (this lane): lane122 chunks c0-c7 dispatched
   51166919168/26523/34218/41217/48067/56225/65758/75237, ALL
   EXIT:1 in ~5s, 3 errors each: application mismatch on
   bound_chunk{k}_quad0_l/pair0_r/quad1_l (implicit l2:=[]),
   unsolved goal, sorryAx in nodup_pi_chunk{k}.

## Root cause + fix (solve121_t18_gen.py / _verify.py, EXIT:0)
`codes_eq_chunk{k}` RHS was truncated to ((s0++s1)++(s2++s3))
=128 codes, but pi18_{k} has 256 rows; Python recompute:
code18(pi rows) == s0++..++s7 exactly, nodup 256, bit24/25/26
bounds all true, every k. After rw[codes_eq] the goal was the
left half only, so full-tree assembly elaboration mis-assigned
implicit l1/l2. Fix: codes_eq RHS = full tree
(((s0++s1)++(s2++s3))++((s4++s5)++(s6++s7))) + typed
`have h : (FULL).Nodup := ...; exact h`. Diff vs lane122 =
header + codes_eq line + assembly open/tail only (verifier
byte-undo assert). Pilot gained 4-segment nested toy
(bit25 quad/bit26 pair, same typed-have shape) — old pilot
tested only 1-level assembly, which is how this slipped past
two pilot passes. Committed+pushed a0f6af1 (12 files).

## Slots (heavy-slot, --ref R1.H2, inner 720s)
- Pilot drafts/solve121_t18_pilot.lean run 51168065097:
  EXIT:0, elapsed 1s, axioms nodup_append_of_pred/pilot_assembly/
  pilot_nested_assembly=[propext], lane118_pilot_example=
  [propext, Quot.sound]. Log: solve121_t18_pilot_51168065097.log.
- Chunks c0-c7 runs 51168542452, 51168565263, 51168582099,
  51168604065, 51168624649, 51168642294, 51168663781, 51168683341:
  ALL 8 EXIT:0 (head b6a4b7d, chunk bytes from a0f6af1),
  elapsed 3-5s each, 'nodup_pi_chunk{k}' axioms
  [propext, Quot.sound] every k, no sorryAx
  (solve121_t18_chunks.log). nodup_pi row DISCHARGED 8/8;
  bridge integration/assembly still owed, closes=0. Do NOT redispatch lane116/118/120/122
  t18 files (all known-bad shapes).

## Friction footer
- Slowed by: brief named stale failures (SIGTERM/maxRecDepth/
  unknown-x all already fixed); real failure was chunk slots
  dispatched minutes earlier by another lane, found only via
  gh run list + --log-failed (artifact download died: /tmp
  tmpfs 512M 99% full, artifact bundles all drafts/*.log).
- Guessed: typed-have inference guidance (pilot nested toy
  confirmed before chunk dispatch); codes_eq decide+kernel
  never errored on the false 128-RHS in chunk logs — errors
  surfaced only at assembly, masking the truncation.
- Rule that would help: pilot must mirror the full assembly
  tree shape (depth+ascription), and generator verifier must
  recompute codes_eq length/RHS from data (256=8x32), not just
  diff-vs-source — diff-only verifiers preserve generator bugs.

RESULT solve121_t18 pilot=51168065097_EXIT:0 chunks=8/8_EXIT:0 axioms=propext+Quot.sound nodup_pi=discharged closes=0 delta_paid=0 EXIT:0
