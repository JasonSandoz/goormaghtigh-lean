# swarm116 — OAI 7×1800 worst case vs Q2 180-min job cap: truncation pricing

2026-12-21. Light read-only audit; this note is the only write.
No edits/git/Lean/GHA/dispatch in this lane. H2 OPEN, closes=0.
Artefacts read: `.github/workflows/heavy-slot.yml`,
`drafts/swarm116_dispatch_queue.md` (Q2),
`drafts/swarm116_count_claims_audit.md`,
`drafts/swarm116_order_corrections_draft.md` (correction 2),
`drafts/swarm116_apply_order_risks.md` (step 6 / Jason flags),
`drafts/swarm116_assembly_venue_prep.md` (risk 1).

## Verdict

Q2 as sheeted (lean → `h2_spectral_bridge_full.lean`, inner 3600 s,
`timeout_minutes=180`, `oai=true`) is **expected-cheap but
worst-case-unbounded-by-design**: the authorised worst case exceeds
the job cap by ≥90 min before installs, so a sufficiently slow OAI
build is job-killed with no target verdict at all. This is not a
reason to raise caps by default — the 7 modules total 25,676 B of
source — but the truncation outcome and the no-auto-retry rule must
be pre-registered before dispatch, because after a job-kill the
artefacts cannot distinguish "slow" from "hung" or "would have
passed". Any fix that raises `timeout_minutes` or the inner cap, and
any same-shape retry after truncation, is Jason's (queue universal
rule). A fix that *lowers* the per-module timeout is main's workflow
call and can make the guarantee arithmetic instead of probabilistic.

## The arithmetic (all from the workflow as committed)

- Job cap: `timeout-minutes: ${{ inputs.timeout_minutes }}`
  (yml:42), Q2 sets 180 min = 10,800 s. It covers **everything**:
  checkout, machine report, elan install, Mathlib clone +
  `lake exe cache get` (yml:65–72), OAI sparse clone + sha check +
  7 module builds (yml:73–107), target run (yml:131–181), upload.
  Call the install/checkout/upload overhead `I` (unmeasured in any
  banked log this lane could find; no banked `oai.log` exists yet —
  Q2 would be the first oai=true evidence).
- OAI builds: loop of 7 modules (yml:100), each
  `timeout 1800 lean -j1 …` (yml:103), serial, `set -e` (yml:75).
  Worst case 7×1800 = 12,600 s = **210 min — alone 30 min over the
  whole job cap**, before the target starts.
- Target: inner `timeout 3600` (queue Q2; yml:144,156). Worst case
  OAI + inner = 16,200 s = **270 min, i.e. 90 min over cap, plus
  `I`**. The inner cap is therefore not a guarantee the target gets
  3600 s; it only binds if OAI + `I` finishes with >3600 s to spare.
- Breakpoints (job 10,800 s):
  - Target guaranteed its full 3600 s iff OAI + `I` ≤ 7,200 s
    (120 min), i.e. mean OAI module ≤ (7,200 − `I`)/7 — at an
    illustrative `I`=600 s, ≤ ~943 s/module.
  - Target merely *starts* iff OAI + `I` < 10,800 s, mean module
    < (10,800 − `I`)/7 — at `I`=600 s, < ~1,457 s/module.
  - Between those, the target starts but is job-killed before its
    inner 3600 expires: the worst evidence shape (below).
- Expected case is nowhere near this: 7 sources total 25,676 B
  (largest `Jets/Algebra.lean` 9,605 B, `Jets/Valuation.lean`
  7,517 B; counted in-lane from `~/workspace/oai-lean`), and the
  local oleans were all built 2026-12-19 18:33–18:34 (mtimes —
  weak evidence, bounds the local build at ~1–2 min total, not a
  GHA measurement). No measured GHA OAI module time exists in-repo,
  so "comfortably fits" (venue-prep risk 1, written for one repo
  dep) is an expectation, not a bound. The 1800/module cap is
  ~60–180× the expected module time; it functions as a hang
  detector, not a budget.
- Pathological tail beyond 7×1800: plain `timeout 1800` sends TERM
  only (no `-k`), same for the inner timeout (yml:144). A Lean
  process ignoring TERM overruns its sub-cap until the job kill —
  so 210/270 min are the *authorised* worst cases, not hard
  ceilings on a single module's wall time. (Workflow-amendments
  draft already proposes `timeout -k 30s 1800` for repo deps; OAI
  loop has the same shape.)

## Truncation shapes and what each banks

Acceptance for Q2 is conjunctive: `slot.log` + `oai.log`, 7×
`OAI … EXIT:0`, 7 sha OK, target `EXIT:0`, RSS, head (queue Q2).
kind=lean emits no RESULT line, so EXIT/head/RSS in `slot.log` are
the whole verdict. Shapes, in job order:

1. **Job-kill during installs** (before yml:73): no `oai.log`, no
   `slot.log` (Run-slot step never starts; `slot-out/` may not even
   exist for the `if: always()` upload, yml:182–186). Banks
   nothing; indistinguishable from infra failure. Void.
2. **Job-kill during OAI builds**: `oai.log` partial — k<7
   `OAI … EXIT:0` lines, last line `building OAI <m>` names the
   module in flight; no `slot.log`, so no target head/RSS/EXIT.
   Two caveats: the log is written via process-substitution `tee`
   (yml:78), whose tail can be lost on kill (venue-prep risk 4,
   same pattern), so k is a floor, not exact; and whether the
   `always()` upload step runs after a job-timeout cancellation is
   platform behaviour not evidenced in-repo — main should not
   assume the partial log is retrievable. Banks: at most "modules
   before <m> built at this pin". Never quotable as bridge
   evidence. Void for Q2.
3. **Single module hits its own 1800** (not job-kill): `timeout`
   returns 124, `set -e` aborts the OAI step before the hardcoded
   `EXIT:0` echo (yml:104), target never runs, job fails cleanly
   with `oai.log` showing exactly which module timed out. This is
   the *good* failure: bounded, attributed, no truncation
   ambiguity — but note it can only happen if the first six modules
   + `I` left ≥1800 s of job budget; a slow-but-under-1800-each
   sequence degrades into shape 2/4 instead.
4. **Job-kill during target** (OAI green, remaining < needed):
   `oai.log` complete (7× EXIT:0 + 7 sha OK — bankable as OAI-pin
   evidence), `slot.log` truncated mid-run: header (kind/target/
   head) present, but `elapsed_seconds`/`EXIT:` lines are appended
   only after the run returns (yml:176–177), so no EXIT, no RSS
   verdict. Cannot distinguish "would pass in 3700 s" from "hung"
   from "OOM imminent". Void for the bridge; the 8-field gate
   stays unbanked and step 4 stays gated.
5. **Inner 3600 fires first** (OAI + `I` ≤ 120 min): clean
   `EXIT:124` in `slot.log` with elapsed + RSS. Priced negative,
   fully attributable. This is the only timeout shape that banks a
   verdict.

Retry economics: fresh runner per dispatch, no `actions/cache` for
OAI oleans or Mathlib (cache is re-fetched, yml:72), so a retry
re-pays `I` + full OAI build; a deterministically slow module
repeats shape 2/4 exactly. Same-shape retry after truncation is
therefore both uninformative and, per queue rules, Jason's call —
it must not be the default response to a truncated log.

## Options, priced

| Option | Worst case vs 180 | Cost / risk | Whose call |
|---|---|---|---|
| A. Dispatch as sheeted (3600/180), truncation rule pre-registered | 270 + `I` authorised; truncation = void, no quote, no auto-retry | Expected cost tiny (25.7 KB sources); tail risk is one void dispatch + diagnosis cycle, not a wrong claim — acceptance already requires EXIT lines truncation cannot fake | Main (caps unchanged); Jason only if truncation then prompts retry/raise |
| B. Raise `timeout_minutes` to cover worst case (≥270 + `I`; 300 gives 30 min install slack; workflow text says max 350, yml:29, unenforced) | Fits by construction | Authorises a 5-hour job to protect against a hang the per-module cap already detects in 30 min; pays full price exactly when something is wrong | **Jason** (cap raise) |
| C. Lower per-module OAI timeout, e.g. 1800→600 (worst OAI 70 min; 70+60+`I` ≤ 180 iff `I` ≤ 50 min) or →900 (105+60, needs `I` ≤ 15 min — too tight unmeasured) | 600: fits with wide slack; add `-k 30s` to close the TERM tail | Workflow edit (commit alone, YAML-check; first exercise is a dispatch); false-kill risk if a module legitimately needs >600 s on GHA — no measured module time exists, but 600 s is still ~30–60× expected; a false kill lands in shape 3 (clean, attributed), not truncation | Main (cap *lowering* + workflow commit); Jason flag only if main wants the sub-cap treated as frozen |
| D. Aggregate OAI deadline / remaining-budget guard in workflow | Fits by construction at any per-module cap | Most workflow complexity, untested until dispatched; over-engineering for 25.7 KB of sources | Main |
| E. Separate OAI smoke dispatch first to measure module times | Q2 worst case unchanged (rebuilds from scratch) | One extra dispatch buys the missing `I` + per-module measurements, converting option A/C pricing from expectation to evidence; smoke itself can truncate the same way (price it 3600-free: inner small, job sized to OAI alone) | Main |
| F. Reduce inner 3600 | Does not fix it: OAI alone (210) > job (180) | Weakens the target guarantee for no worst-case gain | — (reject) |

Recommendation: **A now, C at the next workflow commit** (fold the
600/`-k` change in with the already-drafted repo_deps amendments
rather than a standalone edit, if main is landing those anyway);
E only if main wants measured `I` before trusting A. B is the only
option that needs Jason, and it buys protection against the least
likely, most detectable failure — not recommended.

## Pre-registered truncation rule (for main to record at dispatch)

- Q2 dispatch records caps 3600/180 + `oai=true` + head in the
  ledger, with this note's shapes named: job-kill in installs/OAI/
  target = **void, bank whatever logs upload, quote nothing, no
  same-shape retry, no cap raise** without Jason.
- Partial `oai.log` (k<7) or truncated `slot.log` (no `EXIT:`) is
  never folded as partial bridge progress; fields stay 8-unbanked,
  step 4 stays gated.
- Shape 3 (module 1800, clean 124) and shape 5 (inner 124) are
  priced negatives: diagnose from the named module / RSS, next
  move is a changed shape (option C, split, or Jason-priced raise),
  never a silent re-dispatch.
- If Q2 greens, bank per-module wall evidence if present
  (`oai.log` has no per-module elapsed today — yml:101–105 echoes
  building/EXIT only; adding `date +%s` per module is a one-line
  workflow improvement for main to consider with option C, so the
  next OAI slot's pricing is measured, not expected).

## Jason flag

Exactly one: **only if main wants the worst case covered rather
than priced** — raise Q2 `timeout_minutes` 180 → ~300 (option B),
or equivalently authorise same-shape retry after a truncation.
Absent that, no Jason decision is owed to dispatch Q2 as sheeted
with the truncation rule above; per-module timeout lowering
(option C) and the smoke measurement (option E) are main's.

RESULT swarm116_oai_jobcap_pricing worst_oai_7x1800_eq_210min_gt_job180 worst_total_270min_plus_installs_excess90 target_full3600_iff_oai_plus_I_le_120min expected_tiny_25676B_sources_no_measured_gha_module_time truncation_shapes=5_void_void_clean124_void_clean124 retry_repays_installs_plus_oai_no_cache options=A_dispatch_priced_recommended,B_raise300_jason_only,C_lower600_main,D_aggregate_main,E_smoke_measures_I,F_reject jason_flag=raise_or_retry_only edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: Q2's caps were sheeted as "3600/180" in six-plus sheets
  with the OAI build treated as free overhead; the 7×1800 worst
  case (210 min > job cap alone) surfaced only via a count audit
  correcting 6×→7×, and venue-prep risk 1 priced the same shape for
  one repo dep ("comfortably true") without summing the OAI loop
  already in the workflow. Rule: every dispatch sheet with
  `oai=true` (or repo_deps) states the aggregate inequality
  `installs + Σ sub-caps + inner ≤ timeout_minutes×60` with numbers,
  or explicitly records "worst case exceeds job cap; truncation =
  void, no retry" as the priced acceptance. Measure: zero dispatch
  commands whose authorised sub-caps sum past the job cap without
  that sentence.
- Trouble: no banked `oai.log` and no per-module elapsed echo exist,
  so install overhead `I` and module times are unmeasured and every
  pricing above the expected case is arithmetic on caps, not data.
  Rule: workflow steps that build dependencies echo per-item elapsed
  seconds; first oai=true run banks `oai.log` verbatim same turn.
  Measure: next OAI pricing cites measured module seconds, not
  source bytes.
- Guessed: `I`=600 s used only illustratively in breakpoints;
  local olean mtimes as a ~1–2 min total-build bound (weak, named
  as such); `always()` upload behaviour after job-timeout
  cancellation flagged unverified rather than asserted. Measured
  in-lane: workflow lines/caps, 7-module loop, source byte counts.
