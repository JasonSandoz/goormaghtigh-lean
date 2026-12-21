# then_agents — agents.md Heavy-slot rule: execute-or-refuse trigger

Scope: ONLY this file. No Lean/git/heavy CAS run by this agent;
`agents.md` not edited.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first,
then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last
(held). Nothing solved, nothing uploadable to Left to Solve.
δ_class unbounded, tightest slack B=2 (t9/t12); Coleman
promotions/true-Ann = 0; caps frozen; R3 spend/submit, cap raises,
and any push beyond Jason's stated scope need Jason approval.

## Measured pre-state at writing

- Head `a29a759` ("Next sheets").
- `agents.md`: 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`
  — unchanged across every sheet in this lane.
- `grep -c "heavy-slot" agents.md` = **0**: the Heavy-slot rule is
  still not in the rulebook, while parallel per-target GHA heavy
  slots are authorised practice (Jason 2026-12-21).
- Contradicting bullet live at `agents.md:535`:
  "- Lean checks are serialized: only one Lean check at a time, ever."
  — false as written since GHA parallel dispatch; local
  serialization (memory balloon) is the true scope.
- Insert anchor `## Documentation rule` at `agents.md:567`, unique.
- Lane artefacts: impl → apply → gate → exec → run → do → fold →
  go → now → next → this sheet. ≥10 prep sheets, zero applied
  edits, zero gate logs. Every expiry clause written so far has
  been breached by staffing the next sheet, including this one;
  that breach is logged here, not hidden.

## Then: the only two exits for main, same turn

1. **Execute** `drafts/exec_agents_md_apply.md` verbatim:
   - Preflight: sha256 + count asserts above; any drift = STOP,
     re-measure, do not hand-merge silently.
   - Edit A: scope the :535 bullet locally ("serialized locally;
     parallel per-target on GitHub Actions heavy-slot, see
     Heavy-slot rule").
   - Edit B: insert the Heavy-slot rule section verbatim from
     `drafts/impl_agents_md_gha_rule.md` immediately before
     `## Documentation rule` (venue/pins, workflow on working +
     default branch, per-target concurrency, inner-timeout caps
     with job timeout as headroom only, artefact-bundle acceptance
     with RESULT required — GP green ≠ pass, provenance incl.
     apt-GP version + head sha + labels whole, venue-portable
     scripts, push-approval gate, one-reduction queue priority,
     same-turn doc fold, killed run = inconclusive).
   - Scripted, count-asserted, atomic edit; rollback on any failed
     assert; no other changes ride along.
   - Supersede banners on the prior lane sheets; same-turn STATUS
     fold; commit only within Jason's approval scope.
2. **Or record a dated refusal** in STATUS.md naming why the rule
   stays out, and amend the :535 bullet anyway or explicitly
   accept the contradiction in writing.

No third option. Another prep sheet is the logged violation.

## Acceptance (conjunctive)

- `grep -c "heavy-slot" agents.md` ≥ 2.
- `grep -c "at a time, ever" agents.md` = 0.
- Section order: Heavy-slot rule before Documentation rule.
- Diff is agents.md-only (plus supersede banners / STATUS fold).
- Subsequent swarm briefs cite the rule by name ("Heavy-slot rule")
  instead of restating venue discipline per brief.

## Ceiling

This closes a rulebook contradiction only. It pays zero math debt:
H2 stays open, δ_class unbounded (B=2), Coleman promotions 0,
t15 B EXIT:4 decision still Jason's, nothing solved or uploadable.

## Friction footer

- Trouble: ≥10 sheets for one verified text edit; expiry clauses
  written into each sheet were unenforced, so the lane kept
  restaffing itself while practice (parallel GHA) outran the
  rulebook and the contradicting "ever" bullet stayed live.
- Rule: a main-held-edit lane gets ONE execute-or-refuse trigger
  sheet, then is returned unstaffed until the applied diff or a
  dated refusal lands; verified rule text ships as a scripted,
  count-asserted edit in the same swarm it is verified, never as
  a sheet; anchors are exact strings, line numbers are dated
  evidence only.
- Apply: this sheet is that trigger. Next swarm briefs must not
  staff agents.md prep; measure lanes staffed past expiry
  (target 0) and prep:gate ratio (target ≤2:1) in the swarm
  report; if the edit still has not landed, the friction is
  main's queue, not a missing sheet.
