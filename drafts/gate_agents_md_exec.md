# Gate — execute agents.md Heavy-slot rule (swarm4 3/10)

Scope: this file only. No Lean/git/heavy CAS; `agents.md` not edited
here. This is the execution gate for main: one scripted edit, exact
anchors, conjunctive verify, no third sheet.

Sources: `drafts/impl_agents_md_gha_rule.md` (rule text),
`drafts/apply_agents_md_rule.md` (two edits + checklist). State
re-verified at writing: `agents.md` 4422 lines, sha256 prefix
`f56440fefd80`, `grep -c heavy-slot agents.md` = 0 (rule absent),
contradicting bullet at `agents.md:535` ("only one Lean check at a
time, ever"), `## Documentation rule` at :567 (unique). Anchor
dry-run on in-memory copy: old bullet count = 1, Documentation
heading count = 1 — both edits apply cleanly as written below.
Line numbers are evidence, not anchors; the script anchors on exact
strings and refuses on drift.

## Why this is a gate, not prep

Parallel GHA slots are already landing (per-target concurrency,
Jason-authorised 2026-12-21) while `agents.md:535` still forbids
parallel Lean checks "ever". Every swarm brief citing agents.md
currently inherits a self-contradiction. Landing this edit closes
that; nothing mathematical is claimed or changed by it. H2 open,
~81%/~55% judgement unchanged, nothing solved/uploadable.

## Execution (main, one commit, agents.md only)

Preconditions — all must hold, else STOP and record, do not improvise:

1. `grep -c "heavy-slot" agents.md` = 0. If >0, rule already landed
   or partially landed: merge by hand, never duplicate the section.
2. Exact old bullet (4 lines, `agents.md:535-538`) present once.
3. `## Documentation rule` heading present exactly once.

Edit A — replace the bullet with the locally-scoped version
(verbatim from apply sheet Edit 1):

> - Lean checks are serialized **locally**: only one Lean check at a
>   time on this VM, ever; no parallel local `lean`/`lake` checks,
>   including by swarm agents (swarm agents do not run Lean at
>   all). The main agent runs local checks one at a time and
>   records command, exit code, and log path. On GitHub Actions,
>   independent targets may check in parallel on separate runners
>   (Heavy-slot rule below); same target still serializes, and
>   acceptance/fold-in order is unchanged.

Edit B — insert the `## Heavy-slot rule — GitHub Actions venue
(Jason, 2026-12-21)` section (verbatim blockquote in apply sheet
Edit 2: balloon measurement, venue/pins, both-branches workflow,
per-target parallelism, caps via `inner_timeout_seconds`, artefact
acceptance with RESULT required, apt-GP provenance, venue-portable
scripts, push-approval + one-reduction-at-a-time queue priority,
same-turn fold, killed run = inconclusive) immediately before
`## Documentation rule`, i.e. after the Lean check rule section.
No other agents.md changes ride along; rule diff stays reviewable.

Scripted form (preferred over hand edit — asserts are the gate):

```python
import pathlib
p = pathlib.Path("agents.md"); s = p.read_text()
assert "heavy-slot" not in s, "rule present: merge, do not duplicate"
old = ("- Lean checks are serialized: only one Lean check at a time, ever.\n"
       "  No parallel `lean`/`lake` checks, including by swarm agents.\n"
       "  Swarm agents do not run Lean at all; the main agent runs checks\n"
       "  one at a time and records command, exit code, and log path.")
assert s.count(old) == 1
assert s.count("## Documentation rule\n") == 1
s = s.replace(old, NEW_BULLET)          # Edit A text above, unquoted
s = s.replace("## Documentation rule\n",
              HEAVY_SLOT_SECTION + "\n## Documentation rule\n", 1)
p.write_text(s)
```

`NEW_BULLET` / `HEAVY_SLOT_SECTION` are copied byte-for-byte from
the apply sheet blockquotes (strip leading `> `), not retyped from
memory — retyping is how rule text drifts from its audit trail.

## Acceptance (conjunctive, same turn)

- `grep -n "Heavy-slot rule" agents.md` = exactly the section
  heading plus the Edit A cross-reference (2 hits, no more).
- Section order: Lean check rule → Heavy-slot rule → Documentation
  rule (grep line numbers strictly increasing).
- "ever" now scopes local VM only; no remaining line forbids GHA
  parallelism. `grep -n "at a time, ever" agents.md` = 0 hits.
- Diff touches `agents.md` only; commit within Jason's approval
  scope, hash recorded.
- Supersede in place: banner on `impl_agents_md_gha_rule.md`,
  `apply_agents_md_rule.md`, and this file pointing at the commit
  (one-live-sheet rule). Next swarm briefs cite "Heavy-slot rule"
  by name instead of restating venue discipline.

Failure routing: any assert fires → no partial write, record the
drift verbatim, main merges by hand in the same turn. A second
failed attempt is a dated refusal with reason, not a new sheet.

## Expiry

This gate expires after one swarm unexecuted (apply sheet already
set that clock). If it lapses, main either lands both edits or
records a dated refusal in STATUS; a fourth sheet on this rule is
returned unstaffed.

## Friction footer

- Friction: three sheets (impl → apply → gate) to land one rule
  edit while practice already runs ahead of the rulebook — prep:
  gate ratio failure in miniature. Rule: a rule change whose text
  and anchors are verified ships as a scripted edit in the same
  swarm it is drafted; sheets exist only when anchors are
  unverified, and they carry an expiry.
- Friction: apply sheet cited the contradicting bullet at :533,
  actual :535 — line numbers drift between swarms. Rule: anchors
  are exact strings with count asserts; line numbers are dated
  evidence only (already the house rule for Lean, now explicit
  for rule edits).
- Measure: after landing, count briefs citing Heavy-slot rule vs
  restating venue text, and GHA gate artefacts per swarm; keep/
  revise if runner drift or artifact loss becomes the bottleneck.
