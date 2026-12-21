# go — agents.md Heavy-slot rule: execute now or dated STOP

Scope: ONLY this file. No Lean/git/heavy CAS run by this agent;
`agents.md` not edited here (main-held edit). This is the 8th sheet
in this lane (impl → apply → gate → exec → run → do → fold → go);
every prior card expired unexecuted. It is not new design: it is the
one execute-trigger the expired-lane rule allows, after which this
lane is returned unstaffed until the edit lands or a dated refusal
is recorded in STATUS.

## Measured pre-state (2026-12-21, head `81bb8c3`)

- `agents.md`: 4422 lines, sha256
  `f56440fefd8015720a2bf56babec8430fa80fc680782359fbdaca97178fa096f`
  (unchanged across all eight sheets — nothing has landed).
- `grep -c "heavy-slot" agents.md` = **0**. The Heavy-slot rule
  does not exist in the rulebook while parallel GHA practice is
  already authorised and running (per-target concurrency, env +
  inner-timeout inputs, artefact acceptance).
- Contradicting bullet live at `agents.md:535`, count 1:
  `- Lean checks are serialized: only one Lean check at a time, ever.`
  This now contradicts authorised practice: serialized **locally**
  (balloon, ~1.8 GiB effective), parallel per-target on GitHub
  Actions (separate 15 GiB runners). Practice outran the rulebook;
  a brief citing `agents.md:535` verbatim would forbid the venue
  Jason approved 2026-12-21.
- Insertion anchor `## Documentation rule` at `agents.md:567`,
  unique as a heading (later mentions at :924/:1105 are references,
  not headings — anchor on the exact heading string, count-assert
  heading occurrences = 1, never on line numbers).
- Rule text source, verified paste-ready:
  `drafts/impl_agents_md_gha_rule.md` §Rule (venue/pins, workflow
  on working + default branch, per-target concurrency, caps via
  inner timeout with job timeout = headroom only, artefact-bundle
  acceptance with RESULT required, GP provenance, venue-portable
  scripts, push-approval gate, one-reduction-at-a-time queue,
  same-turn fold, killed run = inconclusive).

## Execute order (main, same turn as reading this)

1. **Preflight, STOP-on-drift.** Assert: sha256 of `agents.md`
   equals the pin above; `heavy-slot` count = 0; exact string
   `only one Lean check at a time, ever` count = 1;
   `## Documentation rule` heading count = 1. Any mismatch = STOP,
   re-derive anchors from current bytes, do not hand-merge blind.
2. **Edit A — scope serialization locally.** Replace the :535
   bullet's first sentence so serialization binds the local VM
   only, with a pointer to the new Heavy-slot section for GHA
   parallel-per-target. Keep the rest of the bullet (no parallel
   local `lean`/`lake`, swarm agents run no Lean, main records
   command/exit/log) verbatim — it is still true locally.
3. **Edit B — insert Heavy-slot section.** Insert the impl sheet's
   rule text as a `## Heavy-slot rule (GitHub Actions)` section
   immediately before `## Documentation rule`, verbatim except
   heading level. No other changes ride along in this edit.
4. **Scripted, count-asserted, atomic.** Apply via one scripted
   edit with the preflight asserts; on any assert failure write
   nothing (no partial `agents.md`). Rollback = restore pin bytes.
5. **Supersede banners.** Add a one-line superseded-by pointer at
   the top of the seven prior lane sheets (impl/apply/gate/exec/
   run/do/fold) naming the landed `agents.md` section + commit.
6. **Same-turn fold + commit.** STATUS fold names the rule landing
   (head sha, grep counts); commit within Jason's approval scope
   (continuing authorised H2 queue work; this edit changes no
   caps, gates, or submission state).

## Conjunctive acceptance

All must hold, quoted from the landed bytes, not from this sheet:

- `grep -c "heavy-slot" agents.md` ≥ 2 (section + Edit A pointer).
- `grep -c "at a time, ever" agents.md` = 0.
- Section order: Lean check rule → Heavy-slot rule →
  Documentation rule.
- Diff is `agents.md`-only (plus supersede banners + STATUS fold);
  pins, caps, and every other rule byte-identical.
- Future swarm briefs cite the Heavy-slot rule by name instead of
  restating venue discipline per sheet.

Failure routing: preflight drift → re-pin and re-issue anchors in
the same turn (not a ninth design sheet); partial write → restore
pin bytes and record dated STOP; Jason declines the edit → record
dated refusal in STATUS and keep citing the impl sheet by path.

## Ceiling

This closes a rulebook contradiction only. H2 remains **OPEN**
(~81% unconditional / ~55% LTS-submittable, judgement estimates);
R1.H2.R1.H1 (Branch A) is the current leaf, nothing is solved,
nothing is uploadable to Left to Solve, δ_class remains unbounded
(tightest slack B=2, t9/t12), caps frozen, R3 held. Landing this
rule pays no math debt and moves no estimate.

## Friction footer

- Friction: eight sheets, zero applied edits. Every card carried a
  one-swarm expiry and every expiry was breached by staffing the
  next sheet — expiry clauses that nobody enforces are decoration,
  and the lane's prep:gate ratio is 8:0 while the contradicting
  bullet at :535 stays live for any brief that quotes it.
- Rule (smallest fix): a main-held-edit lane gets exactly one
  execute-trigger sheet; after it, the lane is returned unstaffed
  until the edit lands (grep counts quoted) or a dated refusal is
  recorded. Verified rule text ships as a scripted, count-asserted
  edit in the same swarm that verifies it — sheets are only for
  unverified anchors. Exact-string anchors with count asserts;
  line numbers are dated evidence, never anchors (this lane already
  saw :533 vs :535 drift between sheets).
- Measure: next swarm, count lanes staffed past expiry (target 0)
  and gate artefacts vs prep sheets per lane; if this lane is
  staffed a ninth time without the edit or a refusal on record,
  that staffing itself is the logged violation.
