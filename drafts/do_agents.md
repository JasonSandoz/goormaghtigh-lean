# Do: agents.md Heavy-slot rule — dated STOP / main execute trigger (swarm7 3/10)

Scope: ONLY this file. No Lean/git/heavy CAS; `agents.md` not edited
by this agent. This is not new design: the lane already has impl
(`drafts/impl_agents_md_gha_rule.md`, swarm2), apply (swarm3), gate
(swarm4), exec (swarm5) and run (swarm6) sheets, each expiring after
one swarm, none executed. A seventh prep sheet is returned unstaffed;
this file exists only to record the STOP and the exact trigger.

## Measured pre-state (2026-12-21, head 30202b8)

- `agents.md`: 4422 lines, sha256 `f56440fefd801572…` — unchanged
  since the exec-sheet pin; no drift, no partial apply.
- `grep -c "heavy-slot" agents.md` = **0** (rule still unapplied).
- Contradicting bullet still live at `agents.md:535`:
  "Lean checks are serialized: only one Lean check at a time, ever."
  — false as written since parallel per-target GHA dispatch was
  authorised and used (832c958); practice outran the rulebook.
- Insert anchor `## Documentation rule` at `agents.md:567`, unique.

## Trigger (main, same turn this lands — or dated refusal)

Execute `drafts/exec_agents_md_apply.md` verbatim, nothing else:

1. Edit A: scope the :535 bullet locally (serialized on this VM,
   main-only; parallel per-target on GHA, pointer to new section).
2. Edit B: insert `## Heavy-slot rule (GitHub Actions)` (paste-ready
   text in `drafts/impl_agents_md_gha_rule.md`) immediately before
   `## Documentation rule` (:567), same edit, count-asserted
   anchors, no other change riding along, no partial write.
3. Supersede banners on impl/apply/gate/exec/run sheets; briefs
   thereafter cite "Heavy-slot rule" by name, never restate it.

Acceptance (conjunctive, from exec sheet): `grep -c "Heavy-slot"
agents.md` ≥2; `grep -c "at a time, ever"` =0; section order Lean
check rule → Heavy-slot rule → Documentation rule; agents.md-only
diff in one commit within Jason's approval scope. Any anchor count
≠1 = STOP, hand-merge same turn or record dated refusal — never a
new sheet.

## Ceiling

Closes a rulebook contradiction only. H2 open (~81% unconditional /
~55% LTS, judgement), R1.H2.R1.H1 Branch A first, nothing solved or
uploadable to Left to Solve. No cap, gate, label or queue changes.

## Friction footer

- Trouble: six sheets (impl→apply→gate→exec→run→this) for one
  two-edit rule change, zero applied edits; expiry clauses were
  written but not enforced — each swarm staffed the lane again
  instead of returning it unstaffed.
- Guess: briefs kept naming the lane because the contradiction is
  real and visible (:535 vs live parallel dispatch), so it reads as
  open work; but the open work is a main-held edit, not swarm prep.
- Rule: a lane whose next artefact is a main-held edit gets exactly
  one execute-trigger sheet; after that it is returned unstaffed
  until the edit lands or main records a dated refusal. Measure:
  lanes staffed past expiry next swarm, target 0; prep:gate ratio
  per lane reported in the swarm fold.
