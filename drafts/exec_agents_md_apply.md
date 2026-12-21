# Exec: apply Heavy-slot rule to agents.md (swarm5 3/10)

Scope: ONLY this file. No Lean/git/heavy CAS; `agents.md` not edited here.
Main executes the scripted edit below in one commit; this sheet then expires.

## Pre-state (re-verified at writing, 2026-12-21)

- `agents.md` 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`.
- `heavy-slot` / `Heavy-slot` grep hits: **0** (rule unapplied).
- Contradicting bullet, exact string, count 1 (`agents.md:535`):
  `- Lean checks are serialized: only one Lean check at a time, ever.`
  followed by `No parallel lean/lake checks, including by swarm agents.`
  This now contradicts authorised parallel-per-target GHA practice
  (832c958, cabb6b7) and must be amended in the same edit.
- Insertion anchor, exact string, count 1 (`agents.md:567`):
  `## Documentation rule` — new section goes immediately before it.
- Rule text source: `drafts/impl_agents_md_gha_rule.md` (paste-ready
  blockquote); apply/gate sheets: `drafts/apply_agents_md_rule.md`,
  `drafts/gate_agents_md_exec.md`. Fourth sheet = this one; a fifth is
  unstaffed — next artefact must be the applied diff.

STOP-on-drift: if sha, either anchor count, or grep=0 differs at exec
minute, do not apply; hand-merge same turn or record dated refusal.

## Edit A — scope the serialization bullet locally

Replace exact string:
`- Lean checks are serialized: only one Lean check at a time, ever.`
with:
`- Lean checks are serialized locally: only one Lean check at a time
  on this VM, ever. Parallel checks run only on GitHub Actions
  heavy slots, per target (see Heavy-slot rule below).`
Keep the following bullets (swarm agents never run Lean; main records
command/exit/log) unchanged — they govern the local lane.

## Edit B — insert Heavy-slot rule before Documentation rule

Insert before `## Documentation rule`, verbatim from
`impl_agents_md_gha_rule.md` blockquote, as a headed section:

`## Heavy-slot rule (GitHub Actions)` + bullets: venue
`.github/workflows/heavy-slot.yml` manual dispatch, kinds
`lean|gp|python` (add `sage`/`oai` only when those patches land —
do not pre-claim), pins Lean v4.34.1 / Mathlib d13f23b7; workflow on
BOTH working + default branch, default copy workflow-only;
per-target concurrency, same target serializes, local serialization
unchanged; inner timeout enforces cap, job timeout = headroom only,
env via `env` input, caps/gates never extended/lowered in-slot;
acceptance = artefact bundle (`slot.log` EXIT/elapsed/peak RSS/head
sha + RESULT; GP green without RESULT = failure; per-row GP +
definitions-load toy RESULT pre-dispatch); provenance (apt GP ≠
Sage-env 2.17.4, labels whole); venue-portable scripts (no hardcoded
`~/miniforge3/...`, `GP_BIN`/`shutil.which` fallback, outputs into
`slot-out/`); dispatch target committed/pushed, push needs Jason
approval for that action; one-reduction-at-a-time queue priority
(R1.H2.R1.H1 Branch A first), parallel dispatch does not reorder
acceptance/fold; same-turn md fold; killed run (exit 143) =
inconclusive, requeue only with differing discipline stated.

No other changes ride along. Scripted edit with count asserts
(anchor counts 1/1, post-edit `Heavy-slot` hits ≥2,
`at a time, ever` hits =0); partial write = rollback, never hand-fix
in a second commit.

## Acceptance (conjunctive)

1. `grep -c "Heavy-slot" agents.md` ≥2; `grep -c "at a time, ever"` =0.
2. Section order: Lean check rule → Heavy-slot rule → Documentation rule.
3. Diff touches `agents.md` only (plus supersede banners on
   impl/apply/gate/this sheet in the same commit).
4. Briefs thereafter cite "Heavy-slot rule" by name, not restated.
5. Commit/push only within Jason approval scope; record head sha in
   STATUS fold same turn.

Ceiling: closes a rulebook contradiction only. H2 OPEN, ~81%/55%
judgement unchanged, nothing solved, nothing uploadable to LTS.

## Friction footer

- Trouble: three prep sheets (impl/apply/gate) for one rule edit while
  practice already ran parallel — prep:gate failure. Rule: verified
  rule text ships as scripted edit in the same swarm; sheets only for
  unverified anchors, with one-swarm expiry.
- Trouble: line numbers drifted between sheets (:533 vs :535).
  Rule: exact-string anchors with count asserts; line numbers are
  dated evidence only.
- Measure: next swarm, count briefs citing Heavy-slot rule vs
  restating it; keep/revise/prune by that count.
