# next_agents — agents.md Heavy-slot rule: execute, don't re-sheet

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS run by
author; `agents.md` not edited by this agent (main-held edit).

## State, quotable whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
Leaf in progress: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last/held.
Nothing solved, nothing uploadable to Left to Solve. δ_class unbounded
(tightest slack B=2 at t9/t12), Coleman promotions/true-Ann = 0,
caps frozen, no cap/N extension without Jason.

Measured pre-state at head `4c906cc` (this agent, grep):
- `grep -c "heavy-slot" agents.md` = **0** — rule still unapplied.
- Contradicting bullet live at `agents.md:535`:
  "- Lean checks are serialized: only one Lean check at a time, ever."
  This now contradicts authorised practice: serialized *locally*
  (VM balloon ~6.15 GiB, effective ~1.8 GiB), parallel per-target on
  GitHub Actions heavy-slot (separate runners, ~15 GiB each).
- Insertion anchor `## Documentation rule` at `agents.md:567`, unique.
- Prior lane sheets (all expired unexecuted): impl_agents_md_gha_rule,
  apply_agents_md_rule, gate_agents_md_exec, exec_agents_md_apply,
  run_agents_md, do_agents, fold_agents_exec, go_agents, now_agents.
  This is the next sheet in that lane; it adds no new design.

## Next step (main, same turn — the only step)

Execute `drafts/exec_agents_md_apply.md` verbatim:

1. Preflight asserts, STOP on drift: sha256 of `agents.md` matches the
   exec sheet pin; counts: `heavy-slot` = 0, "at a time, ever" bullet
   = 1, `## Documentation rule` = 1. Any mismatch = STOP, re-derive
   anchors by exact string, never by line number alone.
2. Edit A: scope the :535 bullet locally — serialized on this VM,
   parallel per-target on GHA heavy-slot; same target still serializes.
3. Edit B: insert the Heavy-slot rule section verbatim from
   `drafts/impl_agents_md_gha_rule.md` immediately before
   `## Documentation rule`. Content must keep: workflow on working +
   default branch (dispatch requirement), per-target concurrency,
   inner-timeout caps (job timeout = headroom only, caps frozen),
   artefact-bundle acceptance with RESULT required (GP EXIT:0 alone
   ≠ pass; missing RESULT = failure), provenance (apt GP version ≠
   Sage-env 2.17.4, head sha, labels whole), venue-portable scripts
   (no hardcoded `~/miniforge3/...` paths; outputs into `slot-out/`
   or artefact-globbed paths), push-approval gate, one-reduction-at-
   a-time queue priority, same-turn doc fold, killed run =
   inconclusive.
4. Scripted, count-asserted, atomic: no partial write; rollback on
   any assert failure. No other changes ride along in this edit.
5. Supersede banners on the nine prior lane sheets; same-turn fold
   into STATUS.md / drafts/status_2217.md (supersede in place);
   commit/push only within Jason's approval scope.

Or: record a dated refusal in STATUS.md naming why. There is no
third option and no further prep sheet.

## Acceptance (conjunctive)

- `grep -c "heavy-slot" agents.md` ≥ 2.
- "at a time, ever" count = 0.
- Heavy-slot section sits immediately before Documentation rule.
- Diff touches `agents.md` (+ supersede banners / status fold) only.
- Subsequent swarm briefs cite the rule by name ("Heavy-slot rule")
  instead of restating venue discipline ad hoc.

Ceiling: this closes a rulebook contradiction only. It pays zero math
debt — δ_class, Coleman true-Ann, cond2 t15–t18/t9, assembly/pronic/
small-t wiring and LTS packaging are all untouched. H2 stays open;
no leaf/reduction is solved by this edit; nothing becomes uploadable.

## Friction footer

- Trouble: ≥9 sheets for one verified rule edit, zero applied edits;
  expiry clauses were written into every sheet and enforced by none,
  including this staffing. Practice (parallel GHA slots) outran the
  rulebook, so briefs restate venue discipline from memory and drift.
- Rule (smallest fix): a main-held-edit lane gets ONE execute-trigger
  sheet, then is returned unstaffed until the applied diff lands or a
  dated refusal is recorded. Verified rule text ships as a scripted,
  count-asserted edit in the same swarm it is verified; sheets are
  only for unverified anchors, with a one-swarm expiry.
- Apply: this sheet is that trigger for the agents.md lane. Next
  swarm briefs must not staff another agents.md prep sheet; staff the
  edit itself (main) or a gate artefact in another lane.
- Measure: next swarm, count lanes staffed past expiry (target 0) and
  prep:gate ratio (target ≤2:1). Keep/revise/prune this rule by that
  count. Exact-string anchors; line numbers are dated evidence only.
