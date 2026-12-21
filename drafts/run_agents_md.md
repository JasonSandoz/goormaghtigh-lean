# Run: agents.md Heavy-slot rule — execute now (swarm6 3/10)

Scope: ONLY this file. No Lean/git/heavy CAS; `agents.md` not edited
by this agent. Main executes in the same turn this lands; no further
sheet in this lane is staffed.

## Measured pre-state (2026-12-21, this agent)

- `agents.md`: 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`
  — identical to exec sheet pin, no drift.
- `grep -c heavy-slot agents.md` = **0** (rule still unapplied).
- Contradicting bullet at :535, exact, count 1:
  `- Lean checks are serialized: only one Lean check at a time, ever.`
- Insertion anchor at :567, exact, count 1: `## Documentation rule`.
- Prior sheets: `impl_agents_md_gha_rule.md`,
  `apply_agents_md_rule.md`, `gate_agents_md_exec.md`,
  `exec_agents_md_apply.md` — four sheets, zero applied diffs.
  This is the fifth; per their own expiry rule it should not exist.
  It exists only as the run order below. A sixth is refused.

## Run order (main, one scripted edit, one commit)

1. Re-assert pins above; any drift = STOP, hand-merge same turn or
   dated refusal — never apply against moved anchors.
2. Edit A: replace the :535 bullet with the locally-scoped version
   in `exec_agents_md_apply.md` §Edit A (serialized on this VM;
   parallel only on GHA heavy slots per target). Following bullets
   unchanged.
3. Edit B: insert `## Heavy-slot rule (GitHub Actions)` immediately
   before `## Documentation rule`, verbatim bullets per
   `exec_agents_md_apply.md` §Edit B / `impl_agents_md_gha_rule.md`
   blockquote. Kinds `lean|gp|python` only — `sage`/`oai` added
   when those patches actually land, not pre-claimed.
4. Count asserts in-script: anchors 1/1 pre-edit; post-edit
   `Heavy-slot` hits ≥2, `at a time, ever` hits =0, section order
   Lean-check → Heavy-slot → Documentation. Partial write = rollback.
5. Same commit: supersede banners on impl/apply/gate/exec/this sheet.
   Diff = `agents.md` + banners only, nothing rides along.
6. Commit/push within Jason's approval scope (continuing authorised
   H2 queue work); record head sha in STATUS fold same turn.
7. All subsequent briefs cite "Heavy-slot rule" by name.

## Acceptance

Conjunctive: grep counts above + section order + agents.md-only diff
+ head sha recorded. Anything less = not landed, say so plainly.

Ceiling: rulebook contradiction closed only. H2 OPEN, ~81%
unconditional / ~55% LTS judgement unchanged, R1.H2.R1.H1 Branch A
first, nothing solved, nothing uploadable to Left to Solve.

## Friction footer

- Trouble: five sheets for one two-edit rule change while parallel
  GHA practice already ran — prep:gate ratio failure, self-inflicted
  by swarm briefs restaffing an expired lane.
- Rule (smallest fix): a lane whose sheet declares one-swarm expiry
  gets exactly one next brief — "execute it" to main — never another
  sheet brief. Swarm briefs must grep for expiry declarations in the
  lane's latest sheet before staffing.
- Measure: next swarm, count lanes staffed past expiry (target 0)
  and briefs citing Heavy-slot rule vs restating it; keep/revise/
  prune by those counts.
