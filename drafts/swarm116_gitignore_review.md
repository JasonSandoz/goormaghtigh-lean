# swarm116 — adversarial review of swarm116_gitignore_spec.md (2026-12-21)

Read-only review; only this note written. No edits/git writes/Lean/GHA in
repo. Negation behaviour tested empirically in a throwaway repo under
/tmp (exact proposed patterns), not assumed. HEAD `850d710`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` at review. Spec claims
spot-verified: no `.gitignore`, 57 tracked `.pyc`, 70 tracked
`banked_20261221_*.log`, 521 tracked `*.log`, 32 shard dirs each
containing exactly one `slot.log` (shard0 8,147,629 B), summary
`swarm116_banked_t14_result_summary.md` still untracked, shard0 sha256
`f4c33b43…ede0` matches summary, one RESULT + `EXIT:0`, Q4 commit C in
`swarm116_main_apply_order.md` banks exactly
`drafts/banked_t14_shard0/slot.log`.

Verdict: spec is sound in direction (narrow patterns, no blanket
`*.log`, summary-first, path-scoped adds) but has one broken probe,
one under-priced evidence hazard, and a needlessly fragile negation.
Fix the three items below before main applies it; none blocks the
cleanup itself.

## 1. BROKEN PROBE (must fix): check-ignore -v exit code

Spec step 3 expects
`git check-ignore -v drafts/banked_t14_shard0/slot.log …` → not
ignored, exit 1. Empirically (sandbox, exact patterns): with `-v`,
shard0 prints the negation line
`.gitignore:7:!drafts/banked_t14_shard0/slot.log` and exits **0** —
`-v` reports the deciding pattern, negation included, and exit 0 does
not mean "ignored" in that mode. Without `-v` the same path exits 1
(correctly not ignored), and shard1 exits 0. As written, main would
see exit 0, conclude the negation failed, and either churn into the
fallback enumeration unnecessarily or, worse, learn to ignore the
probe. Fix probe to either (a) no `-v`, exit-code only, per path, or
(b) `-v` and assert the deciding line starts with `!`. Add a positive
visibility probe too: `git ls-files --others --exclude-standard
drafts/banked_t14_shard0/slot.log` must list it, and
`git status --porcelain --ignored=matching` must show `??` shard0 /
`!!` shard1. Also add boundary probes the spec omits: shard31 and
shard10 ignored, a hypothetical new `drafts/banked_20261222_x.log`
visible, `.lake/x` ignored.

## 2. Negation works, but enumeration is strictly safer (recommend swap)

Sandbox confirms the two-line negation does re-include shard0
(`drafts/` itself is not excluded, so parent-dir rule is satisfied).
But adversarially:

- `!drafts/banked_t14_shard0/` re-includes the **whole directory**,
  not just `slot.log`: in sandbox, `shard0/other.log` and
  `shard0/notes.md` also became visible. Today shard0 holds only
  `slot.log` (verified), and commit C path-scopes the exact file, so
  this is latent, not live — but any junk dropped in shard0 before
  commit C shows as untracked and a dir-level `git add` would sweep
  it. The second negation line (`!…/slot.log`) is redundant given the
  first; its only value is documentation. Conversely, if a future
  editor deletes the dir line thinking the file line suffices,
  re-inclusion silently breaks (parent excluded). Comment must say
  both lines are load-bearing as a pair.
- The wildcard `banked_t14_shard*/` fails **closed for bloat, open
  for evidence**: a future rerun campaign reusing the prefix
  (shard32+, `shard0_backup/`, `shard00/`) is silently hidden,
  including any future verifier-input log under that prefix — exactly
  the accident the shard0 carve-out exists to prevent, one campaign
  later. Order-dependence compounds it: any pattern appended below
  the negations later (e.g. someone adds `*.log`) re-hides shard0
  with no error.
- The spec's own fallback enumeration
  (`shard[1-9]/`, `shard1[0-9]/`, `shard2[0-9]/`, `shard3[01]/`)
  covers exactly 1–31 (verified by construction), needs **no
  negation at all**, leaves shard0 and every future shard dir visible
  (fail-safe direction: visible noise beats hidden evidence), and is
  immune to append-order accidents for shard0. Cost: 4 lines instead
  of 3, and a future campaign must add its own lines — which is the
  spec's stated per-campaign preference anyway. Recommend promoting
  the fallback to primary and deleting the negation pair.

## 3. Evidence hazard under-priced: ignored = deletable by git clean -X

The spec's retention rule ("do not delete raw slot.logs until summary
committed + fold run") is stated as a human rule, but ignoring
changes the machine-level exposure: untracked files survive
`git clean -fd`; ignored files are exactly what `git clean -fdX`
(and `-fdx`, `git stash -a`) deletes. Sandbox `git clean -ndX` with
the proposed patterns lists `drafts/banked_t14_shard1/` and
`…shard31/` for removal. In a 10-lane swarm where any lane might
"tidy the tree", converting 194 MB of sole-copy evidence (GHA
artefact retention unverified, per spec) from untracked to ignored
before the fold is the single largest risk in the proposal — larger
than the hiding risk the spec headlines, because hiding is
recoverable and clean is not. Mitigations, in order:

- **Reorder**: commit `swarm116_banked_t14_result_summary.md`
  (currently untracked) *before* the .gitignore commit, not merely
  before raw-log deletion. Spec sequence steps 1–4 never require the
  summary commit at all; as written, main could land .gitignore with
  the summary still untracked, leaving a window where raw logs are
  invisible+cleanable and their sha256 record is one stray
  `git clean -fd` from gone too.
- Put the hazard in the .gitignore comment itself ("raw evidence,
  sole copy on this disk until t14 fold; never git clean -X/-x") and
  in agents.md, since the person running clean will not re-read this
  spec.
- Note the false-clean effect: after this lands, `git status` no
  longer hints the shards exist; a fresh clone has summary+sha256
  proving logs existed but no way to re-derive the fold inputs.
  Acceptable only because fold is planned locally; say so explicitly
  in the commit message.

Related smaller evidence points: the shard pattern ignores *every*
file in shards 1–31, not just `slot.log` (sandbox: `shard1/summary.md`
hidden) — currently moot (only slot.log present, verified 32/32) but
a lane writing a per-shard note there would lose it silently; the
enumeration swap does not fix this, only a `slot.log`-scoped pattern
would, at the cost of dir visibility noise. Similarly `.h2build/`
and `.lake/` hide anything banked inside them (`.h2build/` empty
today); fine as build dirs, but they must never become evidence
locations. `*.py[cod]` also matches `*.pyd` (compiled extension
module — a plausible deliberate artefact; none tracked today,
verified) and any banked `.pyc`; narrowing to `*.pyc` loses nothing
here since `__pycache__/` already covers the churn.

## 4. Cleanup sequence nits

- `git rm -r --cached drafts/__pycache__` with the modified
  `mumford_gap.pyc` present: tested in sandbox, exits 0 and stages
  deletion, modified file stays on disk. Spec's cleaner path is
  valid; the `git add -u` alternative remains a trap (stages the
  modification as content, not deletion) and should be deleted from
  the spec rather than offered.
- Deleting the on-disk `__pycache__` after untracking is unnecessary
  once ignored and races live lanes' imports for no benefit; make it
  optional/skip. (Regenerated pycache is invisible either way.)
- Expected status drop "~55 + 31" is roughly right but porcelain
  collapses untracked dirs; recount with `-uall` as spec's own
  precondition says, and don't treat a mismatch as failure without
  checking collapse.
- Rollback claim ("revert restores tracked .pyc, no data loss") is
  mostly right, but if pycache regenerated on disk meanwhile, revert
  silently overwrites ignored files at those paths — harmless for
  bytecode, just not the pristine restore implied. Raw slot.logs are
  indeed untouched by revert.
- Spec correctly notes ignore ≠ untrack for the 70 banked logs /
  root oleans / t12 `.gz`; conversely after pyc untracking, nothing
  stops a lane `git add -f`-ing bytecode back — the commit message
  naming the policy is the only guard. Fine.

## Recommended amended pattern block (if main accepts §2/§3)

```gitignore
__pycache__/
*.pyc
.h2build/
.lake/
# Raw t14 slot.log evidence, shards 1-31: sole copy on this disk until
# fold; summary in drafts/swarm116_banked_t14_result_summary.md.
# NEVER git clean -X/-x. Shard0 deliberately visible: Q4 verifier input.
drafts/banked_t14_shard[1-9]/
drafts/banked_t14_shard1[0-9]/
drafts/banked_t14_shard2[0-9]/
drafts/banked_t14_shard3[01]/
.DS_Store
```

with probes: no-`-v` check-ignore exit 0 for shard1/shard31/
pycache/.h2build, exit 1 for shard0/slot.log and a banked_*.log;
`ls-files --others --exclude-standard` lists shard0/slot.log;
summary committed first.

RESULT swarm116_gitignore_review spec_direction=sound probe_check-ignore-v_exit=BROKEN_expect0_not1_for_negation negation=works_but_reincludes_whole_shard0_dir wildcard=fails_open_for_future_evidence enumeration_1-31=recommended_primary clean-X_hazard=main_risk_underpriced summary_commit_must_precede_gitignore pycod_matches_pyd rm_cached_modified=ok_tested shard0_sha_matches_summary edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: spec's probe was written from gitignore intuition, not
  run; `-v` exit semantics invert the expected signal precisely on
  the negation path the probe exists to guard. Smallest fix: any
  spec prescribing a probe command must paste its observed output
  from a sandbox run, not its expected output.
- Trouble: retention rule was framed as human discipline while the
  change itself alters machine-level deletability (`clean -X`).
  Rule: every ignore-pattern proposal for evidence-bearing paths
  states what `git clean -ndX` would remove after it lands.
- Trouble: fallback in spec was safer than primary; review had to
  invert them. Rule: when a spec contains a carve-out negation,
  check whether enumerating the complement removes the negation
  entirely before approving the wildcard.
