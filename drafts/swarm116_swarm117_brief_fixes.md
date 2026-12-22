# swarm116 — swarm117 brief governing-order fixes (verbatim FIND-REPLACE)

2026-12-21 ~15:47 PST. Light read-only audit; this note is the
only write. The brief itself is NOT edited in this lane — main
applies F1–F8 below to `drafts/swarm116_swarm117_brief.md`.
No other edits, no git, no Lean, no GHA/dispatch.
Source: `drafts/swarm116_amended_order_review.md` B2/B3 +
minimal corrections 1–3, 5 (the parts that touch the brief).
H2 OPEN, closes=0, delta_paid=0. Nothing here applies,
dispatches, or banks.

## Verdict: brief as written would execute both refuted claims

The brief names the amendments as governing (sources header,
Lane M intro) and repeats both miscounts as instructions:
step 1 acceptance "6× OAI EXIT:0 … (7× OAI is
unsatisfiable)" and step 7 paste `:42–214` "(not :41, the
fence)". Fixing only those two lines is not enough: the
governing clauses would still send the executor to the
amendments verbatim, re-importing 6× / :42–214 (and the
step-6 6×1800 arithmetic and step-9 dispatch-queue
superseding). F1–F8 fix the two instructions plus every
governing/knock-on statement in the brief, and nothing else.

Re-measured in-lane (not copied from the review):

- `.github/workflows/heavy-slot.yml:33` "Build OAI 7-module
  closure"; loop `:100` has 7 tokens — `Cyclic/Cover
  Cyclic/Global Jets Cyclic/Local Jets/Valuation
  Jets/Algebra Jets/Cast` — so `Cyclic/Local` IS built
  standalone and emits `OAI Cyclic/Local EXIT:0` (`:104`);
  sha256 lines `:89–95` = 7, same 7 files. Green Q2 =
  **7× OAI EXIT:0 + 7 sha OK**. Original order and
  dispatch_queue Q2 were right; do not supersede them.
- `drafts/swarm110_coleman_labels_draft.md`: fence `:40`,
  `MAIN_LABELS = {` `:41`, `}` `:214`, fence `:215`.
  In-memory compile: `:41–214` OK; `:42–214`
  IndentationError (first line `"L1": (`), and pasted over
  `gen_t8_promotion.py:150–164` it leaves the dict headless.
- Brief contains no `6×1800` text (only Q1 `1800/60`), so
  correction 2 enters as an insert at the step-6 truncation
  rule (F4), not a replacement of existing arithmetic:
  7×1800 s = 210 min > Q2's 180-min job cap, truncation rule
  load-bearing, any job-minute fix is Jason's.

Application: F1–F8 are disjoint; apply in any order, each
FIND must match exactly once (verified by in-memory
simulation: 8/8 find_count=1; after applying, no
`6× OAI EXIT:0`, no `7× OAI is unsatisfiable`, no
`labels_draft.md:42–214` remains — bare `6×` / `:42–214`
mentions survive only as explicitly refuted claims in
F1/F5/F6/F8, so post-apply greps must be scoped to the
acceptance/paste instructions, not blanket-zero).

## F1 — sources header: amendments govern only as corrected

FIND:
```text
`drafts/swarm116_main_apply_order.md` **as amended by**
`drafts/swarm116_apply_order_amendments.md` (amendments govern
where they differ; the unamended step text is superseded and
must not be executed), `drafts/swarm116_territory_grep_rule.md`.
```
REPLACE:
```text
`drafts/swarm116_main_apply_order.md` **as amended by**
`drafts/swarm116_apply_order_amendments.md`, **as corrected by**
`drafts/swarm116_amended_order_review.md` (amendments govern
where they differ EXCEPT the review's B2/B3 restorations: Q2
acceptance is 7× OAI EXIT:0, and the t8 label paste is
:41–214; the amendments'/risks sheet's 6× and :42–214 claims
are refuted and must not be executed; otherwise the
unamended step text is superseded),
`drafts/swarm116_territory_grep_rule.md`.
```

## F2 — Lane M intro: verbatim except B2/B3 restorations

FIND:
```text
Execute `swarm116_apply_order_amendments.md` steps 0–6
verbatim (it pastes over original steps 0–9); do not execute
any superseded original text. In particular:
```
REPLACE:
```text
Execute `swarm116_apply_order_amendments.md` steps 0–6
verbatim EXCEPT the B2/B3 restorations in
`swarm116_amended_order_review.md` (7× OAI at step 1,
7×1800 job-cap arithmetic at step 6, paste :41–214 at
step 7), which govern over both the amendments and the
risks sheet; do not execute any other superseded original
text. In particular:
```

## F3 — step 1 Q2 acceptance: 7× OAI, dispatch_queue Q2 stands

FIND:
```text
  target EXIT:0 in slot.log + **6× OAI EXIT:0 + 7 sha256 OK +
  oai_rev pin in oai.log** (7× OAI is unsatisfiable), bank
```
REPLACE:
```text
  target EXIT:0 in slot.log + **7× OAI EXIT:0 + 7 sha256 OK +
  oai_rev pin in oai.log** (workflow builds 7 modules incl.
  `Cyclic/Local` standalone; do not mark dispatch_queue Q2's
  7× line superseded), bank
```

## F4 — step 6: 7×1800 arithmetic at the truncation rule

FIND:
```text
  Record the job-kill truncation rule before dispatch:
  truncated slot.log banked, ledger row marked job-killed,
  same-shape retry = Jason, never silent re-dispatch.
```
REPLACE:
```text
  Record the job-kill truncation rule before dispatch:
  truncated slot.log banked, ledger row marked job-killed,
  same-shape retry = Jason, never silent re-dispatch.
  Job-cap arithmetic is 7×1800 s = 210 min worst-case OAI,
  exceeding Q2's 180-min job cap before the 3600 s inner
  target starts, so the truncation rule is load-bearing;
  any job-minute fix is Jason's, caps frozen meanwhile.
```

## F5 — step 7 paste :41–214 + cache-free preflight

FIND:
```text
- Step 7 (commit E): t8 labels — paste
  `swarm110_coleman_labels_draft.md:42–214` (not :41, the
  fence) over `gen_t8_promotion.py:150–164` with the L1
  pre-edit checked against every label referencing D0's
  centre; main math review of the 11 texts is the gate
  (`labels_missing=0` is presence-only); `py_compile`
  preflight + light re-check; paths named exactly.
```
REPLACE:
```text
- Step 7 (commit E): t8 labels — paste
  `swarm110_coleman_labels_draft.md:41–214` (fence is
  :40/:215; :41 is `MAIN_LABELS = {` and must be included —
  :42–214 is an IndentationError and leaves the dict
  headless) over `gen_t8_promotion.py:150–164` with the L1
  pre-edit checked against every label referencing D0's
  centre; main math review of the 11 texts is the gate
  (`labels_missing=0` is presence-only); in-memory
  `compile()`/`ast.parse` preflight (or `py_compile` with
  `__pycache__` deleted before staging, never committed)
  + light re-check; paths named exactly.
```

## F6 — step 9 superseded set: B2/B3 claims in, dispatch_queue Q2 out

FIND:
```text
  swarm116/117 notes by exact path with superseded sheets
  marked superseded; state counts from the ledger, not
```
REPLACE:
```text
  swarm116/117 notes by exact path with superseded sheets
  marked superseded — superseded includes original step 5
  and the risks/amendments B2/B3 claims (6× OAI, paste
  :42–214), and does NOT include dispatch_queue Q2's 7×
  line; state counts from the ledger, not
```

## F7 — RESULT token: stop quoting the uncorrected governing claim

FIND:
```text
main_apply_steps0_9_amended
```
REPLACE:
```text
main_apply_steps0_9_amended_B2B3_restored_7xOAI_paste41_214
```

## F8 — friction footer: governing sentence corrected

FIND:
```text
- Slowed by: the main apply order exists in two versions
  (original + amendments) whose step text conflicts in
  load-bearing places (rcases lemma, Q2 OAI count, C1 cap,
  label paste range, missing push step); the brief had to
  cite the amended text as governing and name the original
  as superseded rather than merging prose. Producer
```
REPLACE:
```text
- Slowed by: the main apply order exists in two versions
  (original + amendments) whose step text conflicts in
  load-bearing places (rcases lemma, Q2 OAI count, C1 cap,
  label paste range, missing push step), and the amendments
  themselves miscounted Q2 OAI (6× for 7×) and the label
  fence (:42–214 for :41–214), refuted in
  `swarm116_amended_order_review.md`; the brief cites the
  amended text as governing only as corrected by that
  review's B2/B3 restorations. Producer
```

## Post-apply checks for main (before any dispatch)

1. Each FIND matched exactly once; brief diff touches only
   F1–F8 regions (sources header, Lane M intro, step 1,
   step 6 truncation, step 7, step 9, RESULT, friction).
2. Scoped greps: `6× OAI EXIT:0` = 0, `unsatisfiable` = 0,
   `labels_draft.md:42` = 0; `7× OAI EXIT:0` ≥ 1 in step 1
   acceptance, `:41–214` in step 7 paste instruction.
3. No other brief text changed: stamps, lane plan, caps,
   ceilings, sequencing untouched by this fix set.

## NOT covered here (still owed from the review, other lanes/main)

- Correction 4 / B4 residuals: step 7.5 commit G must name
  `drafts/gen_t8_promotion.py` itself + fused file +
  interface paths, state G stacks on E, verify E's labels
  present at H2 (brief step 7.5 still says only "commit
  exact paths"). Not fixed by F1–F8.
- Amendment 6 residual: ledger seeding `--limit 50` window
  risk, per-run inspection fields unspecified.
- Amendment 7 residual: forward-quote file set for commit D
  still unnamed in the brief (step 5: "files named exactly
  in commit D" — deferred, not enumerated).
- B1 residual: amended Coleman blockquote indent ambiguity;
  brief already carries the 18273 → 18282 B pin — main
  checks byte count, not eyeball. Compilation unverified.
- Keep unchanged per review correction 6: B1 replacement,
  ledger, oai.log banking, C1 900/60 envelope, head-confirms,
  enumerated F, Jason flags.

RESULT swarm116_swarm117_brief_fixes verdict=brief_executes_both_refuted_claims_until_F1_F8_applied fixes=8_verbatim_find_replace_each_find_count1_simulated F3_step1_7xOAI_plus_7sha_dispatch_queue_Q2_stands F5_step7_paste41_214_fence40_215_inmemory_compile F1_F2_governing_clauses_corrected F4_7x1800_eq210min_gt_Q2_job180_insert F6_step9_superseded_B2B3_in_dispatchQ2_out not_covered=step7.5_G_paths,ledger_limit50,forward_quote_set,B1_indent_pin brief_edited=0 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the brief's two wrong lines were downstream of
  its governing clauses ("amendments govern", "execute
  verbatim"), so a two-line patch would have left the
  executor's instructions self-contradictory and the
  amendments' 6×1800 / step-9 superseding still reachable.
  Rule: when a governing document is corrected, grep the
  citing brief for every governing verb (govern/verbatim/
  superseded) and every repeated count/range, not just the
  two flagged lines. Measure: zero unqualified
  "amendments govern/verbatim" clauses surviving a
  correction to the amendments.
- Trouble: post-fix greps cannot be blanket-zero for `6×` /
  `:42–214`, because correct text must name the refuted
  claims to forbid them. Rule: acceptance greps scope to
  the instruction (`6× OAI EXIT:0`, `labels_draft.md:42`),
  never the bare token. Measure: fix notes state scoped
  grep patterns explicitly.
- Guessed: nothing load-bearing. Measured in-lane: workflow
  loop tokens=7 + sha lines=7 + description line, label
  fence :40/:215 + in-memory compile of both paste ranges,
  brief grep for all governing/count/paste mentions,
  F1–F8 simulation find_count=1 each + residual greps.
  Not verified: remote head/run state, HEAD value (no git
  in-lane per brief), compilation of anything.
