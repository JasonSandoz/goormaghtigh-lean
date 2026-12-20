# agents.md — working rules for this repo

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
Target: step H2 of reduction R1 of the Goormaghtigh conjecture,
`x^2 + x + 1 = R_{2t}(y)` in desk letters (y small base, x large base).
Exact statement: see `README.md`. Current state: see `STATUS.md`
(single source of truth; README/plan.md link there and never contradict it).

## Focus rule (Jason, 2026-12-19)

- Focus all efforts on closing H2. Critical path only: Branch B
  Selmer computation, bnfcertify, Coleman data (p=3/Sage),
  Branch A curve pipeline, Zone 3/small-t, assembly wiring.
  Peripheral work (LTS packaging polish, D12/Pham, references)
  only when it unblocks a critical-path step.

## Never stop rule (Jason, 2026-12-19)

- Never stop: always have a subagent doing something. When a swarm
  finishes, integrate, run serialized checks, and immediately launch
  the next swarm on the next useful work. Idle time waiting on a
  check/CAS job is filled with swarm work that does not compete for
  the same resource (no Lean by agents, one heavy CAS job at a time).
- Only Jason instruction, a genuine blocker needing his decision,
  or finished walls stop the loop. Report progress as it lands;
  do not wait for a final state that is not coming this session.

## Swarm rule (Jason, 2026-12-19)

- Swarm coding, research, and basically everything besides Lean checks
  with 10 agents each: run non-check work as a swarm of 10 parallel
  agents wherever the work decomposes, instead of doing it serially
  in one agent.
- Each swarm agent gets a disjoint scope: read-only analysis, or edits
  to its own named file(s) only. No two agents edit the same file.
  The main agent integrates, resolves conflicts, and owns the final
  state of shared files (STATUS.md, plan.md, README.md, OBLIGATIONS.md).
- Swarm agents report evidence with file:line references and exact
  proposed patches/statements, not summaries alone. Every report
  ends with a friction footer (self-improving loop below).

## Lean check rule (strict)

- Lean checks are serialized: only one Lean check at a time, ever.
  No parallel `lean`/`lake` checks, including by swarm agents.
  Swarm agents do not run Lean at all; the main agent runs checks
  one at a time and records command, exit code, and log path.
- Pins: Lean v4.34.1, Mathlib `d13f23b7`, OpenAI modules
  openai/math `d8a83e95f278` where imported. Minimal imports only
  (see Minimal imports rule below).
- Claim discipline: never write proved/closed/green without a check
  log from this branch. Labelled hypotheses stay labelled in README,
  plan.md, STATUS.md, OBLIGATIONS.md, and Lean structures.
  Conditional results are never absorbed into unconditional claims.
  GRH-conditional or otherwise conditional computations are
  hypotheses, never silently discharged.

## Documentation rule

- Update all relevant .md files with plans, status, and obligations
  on every material change: `STATUS.md` (state, last verified check,
  open obligations, next action), `plan.md` (done/open landscape,
  order of attack), `README.md` (exact statement, what is closed
  vs open, layout, conventions), `OBLIGATIONS.md` (one row per
  labelled hypothesis; closing a row requires an evidence link:
  check log, computation output, or proof file), and this file
  when working rules change.
- Stale claims are corrected in place, with the superseding evidence
  named. Do not leave a brief, README, or plan claim standing when
  the repo at the current head does not support it.

## Left-to-Solve (LTS) constraints for submission files

- Single self-contained file per PR; external repos cannot be imported.
- Forbidden in submission files: `sorry`, `admit`, `axiom`,
  `native_decide`, `macro`, `syntax`, `elab`, `attribute`,
  #-commands, and any double-quote character.
- CI budget: 30 min wall time, about 7 GB RAM.
  Max 3 reductions per problem.
- No `sorry`/`axiom`/`native_decide` anywhere in repo proof files;
  conditionality is expressed as labelled hypothesis structures.
- Standard axioms only: propext, Classical.choice, Quot.sound.
  Verify with a separate scratch check; do not add #-commands
  to submission-bound files.

## Self-improving loop (Jason, 2026-12-19)

This file is a self-improving loop, not a static rulebook. Every
swarm, every Lean check, and every session runs the loop:

1. **Observe.** Note friction as it happens: wrong or unverifiable
   output, wasted work, duplicated effort, slow checks, memory
   pressure, stale docs, a brief that made an agent guess.
2. **Log.** Record the trouble in the trouble log below in the same
   turn, with date and concrete evidence (file, command, exit code,
   elapsed time). No silent workarounds.
3. **Rule.** Write the smallest rule that fixes the issue or makes
   the work faster. A rule names its trigger, the required action,
   and the expected effect. No rule without observed evidence;
   no vague rule ("be careful") that cannot be followed or checked.
4. **Apply.** Follow the new rule immediately and put it in the
   briefs of the next swarm. Swarm briefs cite the rules that apply
   to their scope; agents do not need to rediscover them.
5. **Measure.** At the next swarm/check/session, compare against the
   expected effect: check elapsed time, errors on first check,
   rework rounds, duplicated findings, report length vs evidence.
   Record the outcome next to the rule.
6. **Keep, revise, or prune.** Rules that measurably help stay.
   Rules that do nothing, conflict, or slow work down are revised
   or deleted, with the reason logged. Stale rules are a bug.
7. **Review cadence.** Main agent reviews this file after every
   swarm and at the start of every session: merge duplicates,
   promote proven rules into the sections above the log, prune the
   rest. The log is history; the sections above are current law.

Every swarm agent report ends with a friction footer: what slowed
it down, what it had to guess, and one rule that would have helped.
Main agent reads every footer and runs steps 2-4 on anything real.
Speed is a metric, not a vibe: prefer rules that cut check time,
agent rounds, or integration rework, and say by how much when known.

## Minimal imports rule (Jason, 2026-12-19)

- When writing Lean, import only what is needed from Mathlib.
  Never wholesale `import Mathlib`, never `Mathlib.Tactic` as a
  bundle, when specific modules suffice. Same for OAI and local
  modules: import the exact modules used, nothing speculative.
- New file from scratch: start with the specific modules for the
  identifiers and tactics actually used. If an identifier is
  unknown at check time, add the one module that defines it
  (find it by grep in the Mathlib source), not a bundle.
- Adapted/copied file: copy the source import list verbatim in the
  first draft (trouble log, 2026-12-19), get a green serialized
  check, then minimize: remove imports one at a time or in small
  groups, re-checking serially after each removal batch. The
  minimized list is the one that lands; the verbatim list is only
  scaffolding to reach first green.
- Before a file is called done, its import list is audited:
  every import justified by an identifier/tactic in the file, no
  unused-import or unused-variable warnings in the check log.
  Smaller imports mean faster checks, less memory, and a file
  that can actually be embedded in a single-file submission.
- Submission-bound files additionally obey the LTS constraints
  below; minimal imports are necessary but not sufficient there.

## Subagent trouble rule (Jason, 2026-12-19)

- Whenever trouble with a subagent occurs (wrong output, wasted work,
  conflict, slowness, unverifiable draft), the main agent must, in the
  same turn: (1) write a rule into this file that fixes the issue or
  makes the work faster, (2) log the trouble and rule below, and
  (3) follow that rule from then on, including in the briefs of the
  next swarm. Do not just work around the trouble silently.

Trouble log:

- 2026-12-19: swarm agents repeatedly ran git status, re-verified the
  head commit, and reported sibling agents untracked drafts as noise.
  Rule: main agent states head and scope once in the brief; agents
  trust it, do not re-verify, do not run git status, and report only
  their own file. Sibling untracked drafts are expected, never news.
- 2026-12-19: a coding draft contained bridge fields that were
  probably false as quantified (missing integrality hypotheses,
  conclusion not tied to the data). Rule: every bridge/hypothesis
  field must be sanity-checked for false quantification before
  delivery: hypotheses must constrain every variable the conclusion
  mentions, and shape placeholders are labelled as such in the
  report headline, never presented as obligations ready to discharge.
- 2026-12-19: a coding draft trimmed imports relative to the source
  it adapted, creating avoidable check-failure risk. Rule: copy the
  import list of the adapted source verbatim in the first draft;
  import minimization happens only after a green serialized check.
- 2026-12-19: coding drafts are unverified by construction (swarm
  never runs Lean), so the serialized check is the bottleneck.
  Rule: coding agents keep drafts small and Mathlib-only where
  possible, state the exact check command and the most likely
  failure points in their report, and main agent checks smallest
  and cheapest files first.
- 2026-12-19: memory available was about 1.3 GiB while the swarm
  ran, too low for a safe Lean check. Rule: quiesce the swarm and
  pre-flight free memory before every Lean check; a check started
  under memory pressure proves nothing.
- 2026-12-19: a background Mathlib setup fetched a short SHA as a
  remote ref, failed, and would have run cache get at the wrong
  toolchain. Rule: resolve full SHAs and verify lean-toolchain
  matches the pin before any cache/build command; never background
  pin-sensitive setup without echoing rev and toolchain first.
- 2026-12-19: a check plan listed wrong expected byte counts for
  fetched upstream files. Rule: provenance is verified against the
  source API size/blob SHA at fetch time, never against
  agent-reported counts; agents state how each number was obtained.
- 2026-12-19: check script assumed /usr/bin/time exists; it does
  not here, wasting a check slot. Rule: verify every external
  binary a script calls exists on this machine before first use.
- 2026-12-19: coding agent had to guess Mathlib lemma names/forms
  (sum_range_succ', sum_eq_single) with no Lean allowed. Rule:
  swarm coding briefs name exact lemma signatures already green in
  this pin, or point to a checked repo file using each non-trivial
  lemma, so drafts do not guess lemma shapes.
- 2026-12-19: bridge design inventory was slowed by obligations
  recorded per-structure, not per-field. Rule: every new labelled
  structure gets per-field OBLIGATIONS.md rows at creation time,
  not in a later extraction pass.
- 2026-12-19: computation agents planned around absent CAS and
  did not know install scope. Rule: swarm briefs state installed
  tools (CAS, versions) and whether installing is in scope;
  main agent installs shared tooling before spawning, not during.
- 2026-12-19: full-tree Mathlib greps backgrounded (blob clone).
  Rule: briefs name candidate Mathlib directories; grep targeted
  paths only; maintain a standing Mathlib-API inventory note in
  drafts/ updated when a relevant module is found.
- 2026-12-19: brief fake-Selmer dims arrived without provenance,
  costing an audit cycle to quarantine. Rule: external computation
  claims ship with tool, version, parameters, GRH/heuristic flag,
  and artefact path, or they are labelled unverified on arrival.
- 2026-12-19: fake/psi undefined in repo; literature fake means
  something else. Rule: dimension claims arrive with normalisation
  declaration (model, ambient, D0/torsion counting, S set, local
  conditions); a bare integer dim is not importable data.
- 2026-12-19: computation agent grepped cert file to map numbers.
  Rule: computation briefs name exact cert/structure fields the
  numbers must map to, with file:line.
- 2026-12-19: external remark symbols undefined, primary text not
  in repo. Rule: briefs citing external remarks include primary
  locators for undefined symbols or assign extraction as step 1;
  constants labelled exact/float/inferred, primary/secondary.
- 2026-12-19: gp script printed all results then hung (no quit).
  Rule: every PARI script ends with quit; and runs under timeout
  with log tee; check log before assuming still computing.
- 2026-12-19: import minimization grep-inferred, transitive traps.
  Rule: check logs must surface unused-import linter warnings;
  minimization measured by serialized recheck, not grep alone.
- 2026-12-19: Mathlib API inventory now drafts/mathlib_api_inventory.md.
  Rule: briefs cite it; agents append finds in own drafts; main
  merges single-writer.
- 2026-12-19: STATUS lagged CAS logs. Rule: CAS logs self-describe
  tool/version/command/flags/times in header; STATUS cites log+flag;
  update STATUS same turn log lands.
- 2026-12-19: overlapping bridge shapes, incomplete CAS log.
  Rules: design superseding a cert shape includes field mapping
  table; computation logs end with explicit RESULT/EXIT line.
- 2026-12-19: Coleman draft found design congruence too weak.
  Rule: design docs state exact assembly-consumed form/strength
  of each finite certificate, not just its shape.
- 2026-12-19: missing local module would fail check late; K1
  error was normalization. Rules: check script import-closure
  lint before Lean; kill-criterion reruns state normalization of
  every constant before comparing.
- 2026-12-19: design/draft divergence no changelog; packaging
  estimates uncalibrated. Rules: coding drafts list header
  deviations from design; briefs name calibration baseline and
  measured-vs-estimated numbers, sibling drafts, final filenames.
- 2026-12-19: sympy factorint timeout trap hit twice. Rule:
  computation briefs list known API traps inline (factorint no
  timeout kwarg sympy1.12, Integer bit_length, gp quit;).
- 2026-12-19: C13 269 bad for model, unramified in K, omitted
  from S. Rule: pipeline briefs state S and model bad-prime set,
  justify deliberate omissions.
- 2026-12-19: Zone 3 name collision; check script untestable by
  swarm. Rules: one name per slice, briefs cite defining file:line;
  script changes ship lint-only/dry-run mode.
- 2026-12-19: overlapping audits duplicated findings across agents.
  Rule: swarm briefs name disjoint files and questions, and agents
  cite rather than redo a sibling draft when one exists.

## Credits and approvals

- Credit convention: theorem guidance by Gemini (Google) Neon High
  is credited in every submission derived from this work. The
  spectral-tail material additionally credits OpenAI (formalized
  cyclic spectral inequality, openai/math `d8a83e95f278`) and
  Tariolle (arXiv:2612.26449).
- Nothing pushed, submitted, or posted to Left-to-Solve without
  Jason approval. Fetch first before any push; no force-push,
  no clobbering another agent work.
- Dead ends recorded in STATUS.md, plan.md, `dead_end.md`, and the
  task brief are not retried without a new idea, stated explicitly.
