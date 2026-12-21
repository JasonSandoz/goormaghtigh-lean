# after_agents — execute-or-refuse trigger (agents.md Heavy-slot rule)

Scope ONLY this file. NO Lean/git/heavy CAS run by this agent;
`agents.md` not edited here. Leaf: R1.H2.R1.H1 (Branch A) first;
H2 open, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged), nothing solved or uploadable, δ_class unbounded
(tightest B=2, t9/t12), promotions/true-Ann = 0, R3 held, caps frozen.

## Measured pre-state at writing

- `agents.md`: 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`
  (unchanged across every lane sheet).
- `grep -c heavy-slot agents.md` = **0** — Heavy-slot rule absent.
- Contradicting bullet live at :535:
  "- Lean checks are serialized: only one Lean check at a time, ever."
  — false under authorised parallel GHA practice (per-target
  concurrency since 832c958, env/inner-timeout since cabb6b7).
- `## Documentation rule` anchor at :567, unique as a heading.
- Lane sheets matching `*agents*.md`/`do_agents.md`/`then_agents.md`:
  18 files, zero applied edits. Every prior expiry clause
  (impl→apply→gate→exec→run→do→go→now→next→then) was breached by
  staffing the next sheet; this sheet is itself that breach, logged.

## After: the only two exits

Main, same turn, one of:

1. **Execute** `drafts/exec_agents_md_apply.md` verbatim:
   preflight sha/count asserts (STOP on drift) → Edit A: scope
   serialization locally ("serialized locally; parallel per-target
   on GitHub Actions, see Heavy-slot rule") → Edit B: insert the
   Heavy-slot rule section verbatim from
   `drafts/impl_agents_md_gha_rule.md` immediately before
   `## Documentation rule` → scripted count-asserted atomic edit,
   rollback on any failed assert, no partial write, no other
   change riding along → supersede banners on the lane sheets →
   same-turn STATUS/status_2217 fold → commit/push only within
   Jason's approval scope (he authorised committing everything
   2026-12-21 and continuing the queue; if in doubt bundle with
   the next authorised commit and report the hash).
2. **Record a dated refusal** in STATUS.md naming why the rulebook
   contradiction is being kept, so briefs stop citing a rule that
   does not exist.

No third option. A further prep sheet in this lane is the logged
violation, not work.

## Acceptance (conjunctive)

- `grep -c heavy-slot agents.md` ≥ 2; `grep -c "at a time, ever"` = 0.
- Heavy-slot section sits before Documentation rule; diff touches
  `agents.md` only (plus supersede banners / status fold).
- Future briefs cite "Heavy-slot rule (agents.md)" by name instead
  of restating venue discipline; acceptance for heavy slots =
  artefact bundle with RESULT required (GP EXIT:0 ≠ pass), caps via
  inner timeout, labels whole, killed run = inconclusive.

## Ceiling

Closes a rulebook contradiction only. Zero math debt paid: no curve,
leaf, or reduction closed; δ_class, Coleman true-Ann, cond2
t15–t18/t9, assembly/pronic/small-t, LTS packaging all still owed.
Nothing uploadable to Left to Solve from this edit.

## Friction footer

Trouble: ≥11 sheets for one verified, paste-ready rule edit;
expiry clauses written into every sheet and enforced by none —
staffing the next sheet was always easier than executing, and the
contradicting "ever" bullet stayed live while parallel GHA slots
ran, so briefs carried two incompatible disciplines.
Smallest fixing rule: a main-held-edit lane gets exactly one
execute-or-refuse trigger sheet; after it, the lane is returned
unstaffed until the applied diff or dated refusal lands, and
verified rule text ships as a scripted count-asserted edit in the
same swarm that verifies it. Anchors are exact strings; line
numbers are dated evidence only.
Expected effect / measure next swarm: lanes staffed past expiry = 0,
prep:gate ≤ 2:1 by artefact kind; this lane's next artefact is the
`agents.md` diff (heavy-slot grep ≥2) or the dated refusal — any
new `*agents*.md` sheet counts as a measured rule failure.
