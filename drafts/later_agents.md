# later — agents.md Heavy-slot rule: execute-or-refuse trigger

Scope: ONLY this file. No Lean/git/heavy CAS run by this agent;
`agents.md` not edited.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement
estimates, unchanged). Current leaf R1.H2.R1.H1 (Branch A,
y≡0 mod 6) first, then R1.H2.R1.H2 (Branch B), then R1.H2.R2,
then R1.H2.R3 last (held). Nothing solved, nothing uploadable
to Left to Solve. δ_class still unbounded (tightest slack
B=2 at t9/t12), Coleman promotions/true-Ann = 0, caps frozen,
R3 spend/submit and any cap raise are Jason decisions. This
lane pays zero math debt: it closes a rulebook contradiction
only.

## Measured pre-state (2026-12-21, head `5d136d3`)

- `agents.md`: 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`
  — byte-identical across every sheet in this lane.
- `grep -c 'heavy-slot' agents.md` = 0: the Heavy-slot rule is
  still not in the rulebook.
- Contradicting bullet live at :535, verbatim:
  `- Lean checks are serialized: only one Lean check at a time, ever.`
  This contradicts authorised practice since 2026-12-21:
  Lean serialized locally (memory balloon ~6.15 GiB, effective
  ~1.8 GiB), parallel per-target on GitHub Actions heavy-slot
  runners (15 GiB each, concurrency group per kind+target).
- Insertion anchor `## Documentation rule` at :567, unique.
- Lane count: 17 `drafts/*agents*.md` sheets before this one,
  zero applied edits. Every expiry clause written so far has
  been breached by staffing the next sheet, this one included;
  logged, not excused. Inputs present:
  `drafts/impl_agents_md_gha_rule.md` (verbatim rule text),
  `drafts/exec_agents_md_apply.md` (scripted apply order).

## Later order — two exits only, main-held, same turn

No third option, no further prep sheet.

1. **Execute** `drafts/exec_agents_md_apply.md` verbatim:
   - Preflight: sha256 + anchor counts above re-asserted;
     any drift = STOP, re-derive, never force the edit.
   - Edit A: amend :535 bullet to scope serialization locally
     and point at GHA parallel per-target practice.
   - Edit B: insert the Heavy-slot rule section verbatim from
     `impl_agents_md_gha_rule.md` immediately before
     `## Documentation rule` (:567): venue/pins, workflow on
     working + default branch, per-target concurrency, caps
     via inner timeout (job timeout = headroom only),
     artefact-bundle acceptance with RESULT required (GP
     EXIT:0 ≠ pass), provenance (apt GP version, head sha,
     labels whole), venue-portable scripts, push-approval
     gate, one-reduction-at-a-time queue, same-turn doc fold,
     killed run = inconclusive.
   - Scripted, count-asserted, atomic edit; rollback on any
     assert failure, no partial write, no other change rides
     along in the same diff.
   - Supersede banners on the prior lane sheets; same-turn
     fold into STATUS.md / `drafts/status_2217.md` (supersede
     in place) with head sha; commit/push only within Jason's
     approval scope.
2. **Or record a dated refusal** in STATUS.md naming why the
   rule stays out, so briefs stop citing a rule that is not
   in the book.

## Acceptance (conjunctive, parsed from the diff, not prose)

- `grep -c 'heavy-slot' agents.md` ≥ 2.
- `grep -c 'at a time, ever' agents.md` = 0.
- Heavy-slot section sits immediately before
  `## Documentation rule`; section order verified by grep -n.
- Diff touches `agents.md` only (plus supersede banners /
  status fold); no Lean/CAS artefact claimed from this lane.
- Subsequent swarm briefs cite the rule by name
  ("Heavy-slot rule") instead of restating venue discipline.

Failure routing: assert failure → rollback, hand-merge same
turn or dated refusal; anchor drift → STOP and re-measure,
never edit by line number alone (exact-string anchors; line
numbers are dated evidence).

## Ceiling

Rulebook contradiction closed only. H2 remains open, no leaf
or reduction closed, δ_class unbounded, promotions = 0,
nothing uploadable. Do not quote this lane as math progress.

## Friction footer

Trouble: ≥17 sheets for one verified, verbatim, scripted edit;
expiry clauses written in every sheet and enforced in none —
the swarm keeps staffing the lane because the brief exists,
not because the artefact kind advances. Rule (smallest fix):
a main-held-edit lane gets exactly one execute-or-refuse
trigger sheet; after that it is returned unstaffed until the
applied diff or a dated refusal lands, and freed slots move
to lanes whose next artefact is a gate log. Verified rule
text ships as a scripted count-asserted edit in the same
swarm it is verified. Measure next swarm: lanes staffed past
expiry (target 0), prep:gate ratio by artefact kind
(target ≤2:1), and whether `grep -c 'heavy-slot' agents.md`
is still 0 — if so, this lane stays unstaffed and the refusal
branch is owed.
