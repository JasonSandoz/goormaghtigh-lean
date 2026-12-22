# swarm116 — review of amended apply order

2026-12-21 ~15:44 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git, no Lean, no GHA/dispatch.
Sources: `drafts/swarm116_apply_order_amendments.md` vs
`drafts/swarm116_apply_order_risks.md` (B1–B4, 7 amendments) vs
`drafts/swarm116_main_apply_order.md`, re-measured against the live
files cited below. H2 OPEN, closes=0, delta_paid=0. Nothing here
applies/dispatches/banks.

## Verdict: DO NOT EXECUTE AMENDED ORDER AS WRITTEN — 2 of 4 "blockers" were false, and the amendments invert two correct steps

B1 and B4 are genuinely fixed. B2 and B3 were miscounts in the risks
sheet, propagated verbatim into the amendments: the original order
was right on both, and the amended text is now wrong on both. Both
errors are one-line restorations; everything else in the amendments
(ledger, oai.log banking, C1 envelope, py_compile, step 7.5,
enumerated F) should be kept.

## Blocker-by-blocker

**B1 (step 5 Coleman) — FIXED, verified.** Live
`drafts/ColemanTrueAnnihilator.lean:313–315` is still the
`rcases Nat.le_or_lt …` block, 428 lines, 18273 B,
sha256 `bea56a38…`. In-memory simulation of the amended replacement
(`cases Nat.lt_or_ge (tailHorizon p V) m`, inl→`tail_beats`,
inr→`checked`, 2-space indent) gives exactly 428 lines / 18282 B,
matching `swarm116_rcases_fix_spec.md` (`prep_fix_a_invalid=1`).
Option (b) correctly deleted. Residual: the amended blockquote
indentation is ambiguous on copy (relative indent reads as 2 or 3
spaces); the 18282 B pin is the guard — main must check byte count,
not eyeball. Compilation still unverified (dispatch held to step 8,
correctly).

**B2 (step 1 Q2 OAI count) — NOT A BLOCKER; amendment introduces the
error.** `.github/workflows/heavy-slot.yml:31` describes the input
as "Build OAI 7-module closure", and `:100` loops over **7** modules:
`Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation
Jets/Algebra Jets/Cast` (counted programmatically). `Cyclic/Local`
IS built standalone (4th in loop); the 7 sha256 lines (`:89–95`)
cover exactly the same 7 files. A green Q2 therefore emits
**7× `OAI … EXIT:0` + 7 sha OK** in `oai.log` — the original order
and `swarm116_dispatch_queue.md:66` were correct. The risks sheet
listed all 7 module names while calling them 6, and the amendments
copied the miscount into step 1 acceptance, the amendment map, the
RESULT line, and step 9 ("mark dispatch queue Q2 7× line
superseded" — do NOT; that would canonise the error). Amended
acceptance "6×" either rejects a green run (if exact) or is a
meaningless floor (if ≥). Fix: restore 7×, keep the genuinely new
parts (bank `oai.log`, `oai_rev` pin, explicit `slot.log` head
check, head=H1-still-valid rule). Knock-on: step 6 job arithmetic
"6×1800 OAI" is also wrong — worst case is 7×1800 s = 210 min,
which alone exceeds Q2's 180-min job cap before the 3600 s inner
target even starts; the truncation rule in step 6 is therefore
load-bearing, and any job-minute fix is Jason's (already flagged).

**B3 (step 7 paste range) — NOT A BLOCKER; amendment introduces the
error.** Live `drafts/swarm110_coleman_labels_draft.md`: fence is
`:40`, `MAIN_LABELS = {` is `:41`, closing `}` `:214`, closing fence
`:215`. Original `:41–214` is exactly the paste block (its own §1
header says so). Risks/amendments claim fence at `:41` — off by one.
Amended `:42–214` drops the `MAIN_LABELS = {` line: in-memory
compile of `:41–214` succeeds; `:42–214` fails
(`IndentationError: unexpected indent`, first line `"L1": (`).
Pasted over `gen_t8_promotion.py:150–164` it would also leave the
dict headless. The added py_compile preflight would catch this
before commit E — mitigation, not correctness; main would burn a
cycle diagnosing a self-inflicted syntax error. Fix: restore
`:41–214`, keep py_compile. Residual: `python3 -m py_compile`
writes `__pycache__` into the dirty tree (original order: never
commit it) — use an in-memory `compile()`/`ast.parse` check or
delete the cache before staging commit E.

**B4 (steps 7–8 push/head) — FIXED structurally.** Step 7.5 (commit
G + push + H2 + `ls-remote` + ledger dedupe, no step-8 dispatch
before) plus the same head-confirm after step-6 push closes the
gap; `emit_fused()` refusal stub confirmed live at
`gen_t8_promotion.py:543`. Residuals: (i) commit G's "exact paths
(fused emission + any interface byte change)" never names
`drafts/gen_t8_promotion.py` itself — the file containing the
replace-stub implementation; omitting it pushes a fused artefact
whose generator on-ref is still the stub (dispatch may pass,
provenance/reproducibility broken). Name it. (ii) Commit E is only
pushed implicitly as G's ancestor — verify labels present at H2
(not just `ls-remote` = H2), and state G stacks on E. (iii) Fused
file name and interface byte-change paths are deferred, not
enumerated — same open-ended pattern amendment 7 claims to kill.

## Amendments 3/6/7 (non-blocker)

- **3 (C1 900/60 + reject envelope) — FIXED, verified** against
  `swarm116_c1_import_fix_spec.md:74,83–84` (inner900/job60, wall
  ~1 s / RSS ~1.7 GB accept, 0.24 s / 492 MB reject). Note step 2
  unchanged: insert import as new line 36 of
  `theory_c1_coleman.lean` (currently blank, namespace at :37).
- **6 (dispatch ledger) — mostly fixed.** Ledger + inputs-next-to-log
  + truncation rule are right. Residual: seeding from
  `gh run list --limit 50` with no status filter can miss a queued
  same-target run older than the 50-run window; per-run inspection
  command/fields unspecified. Main-held at step 0 either way.
- **7 (enumerated D/F, forward-quotes only) — partially deferred.**
  Principle right, but the forward-quote file set is still not named
  in the amendment (deferred to commit D's message). Live
  `bea56a38…` quote files include `swarm116_coleman_fix_decision.md`,
  `swarm116_coleman_fused_prep.md`,
  `swarm116_coleman_interface_check_prep.md`,
  `swarm116_dispatch_queue.md`, `swarm116_nat_le_or_lt_adjudicate.md`,
  `swarm116_unapplied_fixes.md` — main must classify forward vs
  historical explicitly, or a dispatch-facing stale sha survives.
  Step 9's superseded list must drop the dispatch-queue Q2 item
  (see B2) and add the risks/amendments B2/B3 claims themselves.

## Minimal correction set before main executes

1. Step 1: 6× → **7× OAI EXIT:0** + 7 sha OK; delete "Cyclic/Local
   never built / 7× unsatisfiable"; do not touch dispatch_queue Q2.
2. Step 6: 6×1800 → **7×1800** in job-cap arithmetic.
3. Step 7: paste **:41–214** (fence :40/:215); py_compile via
   in-memory compile or cache cleanup.
4. Step 7.5: name `gen_t8_promotion.py` + fused file + interface
   paths in commit G; verify E's labels present at H2.
5. Step 9: superseded = original step 5 + risks/amendments B2/B3
   claims; NOT dispatch-queue Q2.
6. Keep everything else: B1 replacement + 18282 B pin, ledger,
   oai.log banking, C1 envelope, head-confirms, enumerated F,
   Jason flags (cap raises, truncation retry, repo_deps).

RESULT swarm116_amended_order_review verdict=do_not_execute_as_written B1_fixed_verified_18282B_sim B2_false_blocker_workflow_7_modules_line31_100_restore_7xOAI B3_false_blocker_fence40_paste41_214_compiles_42_214_IndentationError B4_fixed_step7.5_residual_G_paths_omit_gen_file C1_900_60_envelope_verified ledger_ok_limit50_window_risk forward_quote_set_unnamed knockon_7x1800_eq_210min_gt_Q2_job180 corrections=6_one_line_restorations edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: risks sheet listed 7 module names and called them 6, and
  placed a fence one line late; amendments copied both without
  recounting, and their friction footer claims "re-measured:
  workflow 6-module loop, label fence :41/:215" — the re-measurement
  repeated the prose instead of counting. Rule: any count/range
  claim in an order cites a counted artefact (loop token count,
  fence line numbers from `grep -n`), and a reviewer recounts from
  the file, never from the sheet. Measure: acceptance counts in
  dispatch orders matching emitting code = 100%.
- Trouble: "blockers_fixed=4" in a RESULT line was quotable before
  anyone checked whether the blockers existed. Rule: RESULT lines
  distinguish blocker-fixed from blocker-refuted; a refuted blocker
  restores the original text, it does not amend it. Measure: zero
  amendments whose only source is an unverified risk claim.
- Guessed: nothing load-bearing. Measured in-lane: workflow loop
  token count=7 + sha lines=7 + input description, label fence
  :40/:215 + compile both paste ranges in memory, Coleman
  replacement byte simulation 18273→18282, C1 spec caps/envelope,
  `emit_fused` stub :543, `bea56a38…` quote-file set. Not verified:
  compilation of B1 replacement, remote head/run state (main-held
  step 0), HEAD value (no git in-lane per brief).
