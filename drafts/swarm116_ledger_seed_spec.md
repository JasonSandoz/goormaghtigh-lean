# swarm116 — dispatch ledger seed spec (Q2/Q3/Q1/Q4)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Sources: `drafts/swarm116_final_dispatch_checklist.md` (216 lines),
`drafts/swarm116_dispatch_checklist_review.md` (PASS),
`drafts/swarm116_oai_truncation_rule.md` (132 lines = amendments
NOT yet applied), `drafts/swarm116_oai_rule_amendments.md` (P1–P7,
P8 optional), `drafts/swarm116_main_apply_final_card.md`.
This spec seeds the main-held ledger; it dispatches nothing and
authorises no cap raise / same-shape retry.

## 1. Seed format (one row per dispatch, never per Q)

Q3 is 12 rows, so the batch seeds **15 rows**: Q2×1, Q3×12,
Q1×1, Q4×1, in dispatch order Q2, Q3, Q1, Q4 (head cohorts:
Q2/Q3 at `850d7101c2459149b9d47b394e498366632b617b`, Q1/Q4 at
pushed H1 after commits B/C). Markdown table is forbidden for
the seed: Q2's verbatim rule (§4) and empty-vs-absent inputs do
not survive table cells. Use one fenced `key=value` block per
row under a `## <Q> <target>` heading, fields in this fixed
order, no field omitted (write `ABSENT`/`EMPTY`/`<placeholder>`,
never blank — blank is indistinguishable from unrecorded):

```text
q=Q2|Q3|Q1|Q4
status=specced|preregistered|dispatched|run-unbanked|banked|void|negative
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<full 40-hex pushed head; 850d7101… cohort or H1>
kind=lean|python
target=<exact repo-relative path>
target_sha256=<full sha256 at dispatched head>
args=EMPTY|<exact string>
env=EMPTY|<exact string>
oai=true|false
repo_deps=ABSENT|<exact string; ABSENT is a value, not a blank>
inner_timeout_seconds=<int>
timeout_minutes=<int>
run_id=<filled at dispatch; ABSENT before>
attempt=<filled after run; ABSENT before>
run_conclusion=<ABSENT before completion>
step_conclusions=<ABSENT before completion>
slot_log=<exact banked path; ABSENT before banking>
oai_log=<exact banked path|ABSENT when oai=false>
acceptance=<one-line conjunctive gate for this row>
shape=<Q2 only: 0..6 after run; ABSENT otherwise>
dedupe_checked_at=<ISO time + gh limit used, per cohort>
```

Seed header (once, above Q2): ledger created-at, seeding
command verbatim (`gh run list --workflow heavy-slot.yml
--limit 50` + per-run inspection note), residual warning
"older queued run beyond limit 50 can be missed", and the
exclusion rows (§3). Re-seed/re-check is a new header line
with timestamp, never an overwrite of the first dedupe record;
the post-H1 re-run gets its own header before Q1/Q4 rows flip
to `preregistered`.

## 2. Seed rows (pre-filled; `<…>` = main fills, STOP on mismatch)

### Q2 — 1 row, dispatch-ready modulo §0 + amendments/prereg

```text
q=Q2 status=specced ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b if ls-remote agrees, else STOP/re-pin>
kind=lean target=h2_spectral_bridge_full.lean
target_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a
args=EMPTY env=EMPTY oai=true repo_deps=ABSENT
inner_timeout_seconds=3600 timeout_minutes=180
run_id=ABSENT attempt=ABSENT run_conclusion=ABSENT step_conclusions=ABSENT
slot_log=ABSENT oai_log=ABSENT shape=ABSENT
acceptance=target EXIT:0 + 7x OAI EXIT:0 + 7 sha OK + oai_rev pin + RSS + head in slot.log; bank BOTH logs; fields=8
```
Plus the §4 verbatim slot directly under this row, filled
BEFORE `run_id` exists. Quote Q2 only as "ready modulo §0 +
amendments/prereg" until that slot is filled.

### Q3 — 12 rows, dispatch-ready modulo §0

One row each, cheap-first order: `common, row2, row3, row6,
row9, row0, row1, row7, row8, row5, row4, assembly`, targets
`drafts/phi_t10_split/<name>.lean`. Shared fields per row:
`q=Q3 status=specced ref=<as Q2> head=<850d7101… cohort>
kind=lean args=EMPTY env=EMPTY oai=false repo_deps=ABSENT
inner_timeout_seconds=600 timeout_minutes=30 run_id=ABSENT
attempt=ABSENT slot_log=ABSENT oai_log=ABSENT shape=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only`.
Per-row `target_sha256` copied from
`drafts/phi_t10_split/MANIFEST.sha256` (verify from repo root:
`sha256sum -c drafts/phi_t10_split/MANIFEST.sha256`, 12/12;
assembly `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`).
Bind run_id→target in the row BEFORE downloading artefacts
(13 same-named: 12 phi + Q2). Never the un-split shape;
assembly-only only with folded external greens for the other
11 (run id, EXIT, RSS, head, sha=manifest sha per row).

### Q1 — 1 row, NOT ready (build + commit B, dispatch at H1)

```text
q=Q1 status=specced ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<H1 after commits B+C pushed; ls-remote=H1>
kind=lean target=drafts/cond2_enlarged_t18_axioms_scratch.lean
target_sha256=<of built scratch; source afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e, STOP on source mismatch>
args=EMPTY env=EMPTY oai=false repo_deps=ABSENT
inner_timeout_seconds=1800 timeout_minutes=60
run_id=ABSENT attempt=ABSENT slot_log=ABSENT oai_log=ABSENT shape=ABSENT
acceptance=EXIT:0 + exactly 81 axiom reports, name-set equal, axioms subset of {propext,Classical.choice,Quot.sound}; sorryAx/Lean.ofReduceBool=hard FAIL; predicted 63 none/18 propext; 10 mutations REJECTED before quoting
```
Echo the exact scratch name (retired Q6 name differs by one
infix). Ceiling recorded in row notes: `im_eq_pi2Gamma_enlarged`,
GRH=1, Stage-1, q_computed=0 — never bare "t18 cond2=1".

### Q4 — 1 row, NOT ready (create + commit C, exactly one dispatch at H1)

```text
q=Q4 status=specced ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<H1; dispatch at 850d7101… would run unpatched shards.py>
kind=python target=drafts/bddf_t14_verify_shard0.py
target_sha256=<wrapper a1c6ecf8…962e full sha at build, 16 lines/544 B, hash-check pre-commit>
args=EMPTY env=EMPTY oai=false repo_deps=ABSENT
inner_timeout_seconds=900 timeout_minutes=30
run_id=ABSENT attempt=ABSENT slot_log=drafts/banked_t14_verify_shard0/slot.log (ABSENT until banked) oai_log=ABSENT shape=ABSENT
acceptance=branch precedence D-common,C,A,B; A=EXIT:0 pass=1 verified=14165 rejected=0
```
Row notes pin inputs at H1: patched `drafts/bddf_t14_shards.py`
sha256 `9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`,
`drafts/t14_selmer_fast_v3.json`, `drafts/banked_t14_shard0/slot.log`
(paired=14165, EXIT:0). Exactly one dispatch; shards 1..31
only after branch A, as new rows, never edits to this row.

## 3. Dedupe fields and rules

- **Concurrency key** (wait rule): `kind + target` only —
  workflow group `heavy-slot-${kind}-${target}` excludes
  args/env/repo_deps, so a running/queued same kind+target
  run blocks re-dispatch even if inputs differ. Wait, never
  stack; record the blocking run_id in the row.
- **Identity tuple** (same-dispatch test): `ref, head, kind,
  target, target_sha256, args, env, oai, repo_deps,
  inner_timeout_seconds, timeout_minutes`. All 11 must match
  to call two dispatches the same shape; any difference is a
  different dispatch needing its own row (and, for Q2
  repo_deps/caps/ref/args/env changes, its own pre-registered
  rule — §4 scope). `repo_deps=ABSENT` vs a value is a
  difference, hence ABSENT is written, never left blank.
- **Seed source**: per-run inspection of
  `gh run list --workflow heavy-slot.yml --limit 50`, ALL
  inputs recorded per existing run (incl. oai/args/env), not
  just kind/target. Residual: older queued run beyond 50 can
  be missed — header states the limit; raising it is main's
  call, silently assuming completeness is not.
- **Re-check points**: before Q2/Q3 dispatch, and again after
  push to H1 before Q1/Q4. Each re-check appends
  `dedupe_checked_at` + result; a row dispatches only if its
  latest check is after its cohort head was confirmed by
  `ls-remote`.
- **Exclusion rows** (seeded as `status=retired|hold`, no
  run_id ever): Q6 enlarged-77 RETIRED (Q1 81-file sole
  canonical enlarged slot; never dispatch
  `cond2_enlarged_axioms_scratch.lean` or plain 81-file);
  Q5 Coleman interface HOLD (labels 11×`None`, no Coleman
  dispatch this batch); assembly step 4 gated (same
  kind+target as Q2; only after Q2 green fold + kill-olean
  venue); Q4 producer shards spent (32/32 banked, never
  re-dispatch). Exclusions live in the ledger so a later
  seeder dedupes against them, not against memory.

## 4. OAI amended rule — verbatim slot (Q2 row only)

State today: amendments NOT applied (rule file 132 lines;
P1–P7 → 164, +55/−23; with P8 → 170, +61/−23; review PASS).
Main applies P1–P7 in order (each FIND exactly once, else
STOP; P8 whole or not at all), then copies the amended
canonical block into the slot below **verbatim, filling only
head/run-id**, before dispatch. The text below is that block
assembled from P1 REPLACE + unchanged middle + P2 REPLACE +
unchanged tail of `swarm116_oai_truncation_rule.md`; if it
differs word-for-word from the applied file's canonical
block, STOP — the applied file wins and this spec is stale.
Measure: ledger Q2 slot = applied canonical block outside
head/run-id; status flips `specced→preregistered` only then.

<!-- BEGIN Q2 VERBATIM SLOT: copy from here -->
> **Q2 truncation rule (pre-registered, option A).** Dispatch:
> ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, kind=lean,
> target `h2_spectral_bridge_full.lean`, inner 3600 s,
> `timeout_minutes=180`, `oai=true`, args and env empty,
> `repo_deps` absent — no piggyback (the committed workflow has
> no such input; adding `-f repo_deps=h2_y_mod4_eq2_kill.lean`
> is a different dispatch, outside this rule, and needs a
> pre-dispatch amendment pricing its +1800 s worst case and
> naming its acceptance artefact, or its own rule), head =
> `<pushed head, filled in at dispatch>`, run id =
> `<filled in at dispatch>`. Record run id, attempt, and run
> and step conclusions in the ledger for every shape.
> Authorised worst case (installs + 7×1800 s OAI + 3600 s inner
> = 270 min + installs) exceeds the 180-min job cap; truncation
> is a priced, accepted outcome of this dispatch, not a
> surprise and not a defect to be repaired by re-dispatch.
> Acceptance is conjunctive and unchanged by truncation:
> `slot.log` + `oai.log`, 7× `OAI … EXIT:0`, 7 sha OK, target
> `EXIT:0`, RSS, head = dispatched head. Anything short of
> that banks no bridge verdict, the 8 fields stay unbanked, and
> step 4 stays gated. A job-kill during installs, during the
> OAI builds, or during the target run is **void**: bank
> whatever logs upload, quote nothing from them as bridge
> evidence, and do not re-dispatch the same shape and do not
> raise any cap (`timeout_minutes`, inner 3600, per-module
> 1800) without Jason. A partial `oai.log` (k<7 modules green)
> and a truncated `slot.log` (no `EXIT:` line) are never
> partial bridge progress and are never folded as such. Clean
> timeouts, *if* they occur — one OAI module hitting its own
> 1800 s (target never runs; the 124 is not written to
> `oai.log`, which echoes `EXIT:0` only on success, and exists
> only in the step log/conclusion recorded above), or the
> inner 3600 s firing with `EXIT:124` + elapsed + RSS in
> `slot.log` — are priced negatives, fully attributable; the
> next move after either is a changed shape (e.g. lowered
> per-module timeout, split) or a Jason-priced cap raise, never
> a silent re-dispatch. Both caps are plain `timeout` (no
> `-k`): a TERM-ignoring Lean overruns its sub-cap until the
> job kill, converting shape 3→2 or 5→4; that outcome is void
> under 2/4, with no reclassification. Clean non-timeout
> failures attributable from complete logs and conclusions are
> shape 6, not void: target `EXIT:1`, OAI module compile error
> (`set -e` abort, no `EXIT:0` for that module), sha mismatch,
> install/guard failure, or OOM (e.g. `EXIT:137`/killed, in log
> or step conclusion). Shape 6 banks the negative verdict only
> (fields stay 8-unbanked, step 4 stays gated), quoted as a
> negative only; next move is fix/split by main and, for a
> plain error, re-dispatch at a changed head is main's, not a
> same-shape retry — but same-shape retry after OOM is Jason's.
> An ambiguous kill without complete logs stays void under
> 1/2/4; OOM is never inferred from truncation alone. This
> rule is fixed at dispatch: no outcome may be reclassified
> after the run by amending it; any amendment applies only to
> a future dispatch and is recorded as such.
<!-- END Q2 VERBATIM SLOT -->

Note the middle paragraph above is re-wrapped vs the source
file (same words, line breaks differ at the P1 seam); verbatim
means word-for-word against the **applied** file, so main
copies from the applied file, not from this spec, and uses
this slot only to check no sentence was dropped at the seams
(P1 conclusions sentence, P2 shape-6/TERM sentences, tail).

RESULT swarm116_ledger_seed_spec rows=15:Q2x1_Q3x12_Q1x1_Q4x1_order_Q2_Q3_at_850d7101_Q1_Q4_at_H1 format=fenced_key_value_fixed_order_no_blank_fields_ABSENT_EMPTY_placeholders header=seed_cmd_limit50_residual_exclusions dedupe=concurrency_key_kind_target_identity_tuple_11_fields_recheck_per_cohort exclusions=Q6_retired_Q5_hold_step4_gated_producers_spent Q2=lean_bridge_3600_180_oai_true_repo_deps_ABSENT_sha_0b7fda05 Q3=phi12_600_30_oai_false_cheap_first_manifest_sha Q1=t18_81_1800_60_scratch_absent_source_afa12638 Q4=python_verify_shard0_900_30_exactly_one_shards_9aac97cb oai_slot=amended_P1_P2_assembled_amendments_unapplied_132lines_fill_head_runid_only_copy_from_applied_file edits=0 git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: "seed the ledger for Q1–Q4" reads as 4 rows, but Q3
  is 12 dispatches sharing 13 same-named artefacts with Q2, so
  a 4-row ledger cannot bind run_id→target and dedupe silently
  collapses 12 concurrency keys into one. Rule: ledger rows
  are per dispatch (15 this batch), Q is a field, never the
  row. Measure: row count = dispatch count; every artefact
  download preceded by a bound run_id in its row.
- Trouble: empty args/env and absent repo_deps are load-bearing
  identity fields (P1), but blank cells read as "not recorded"
  and a later seeder cannot dedupe against them. Rule: every
  field present in fixed order, `EMPTY`/`ABSENT`/placeholder
  spelled out. Measure: zero blank values in seeded rows;
  identity tuple comparable field-for-field.
- Trouble: the amended OAI rule exists only as P1/P2 patches
  against a 132-line unamended file, so "copy verbatim" has no
  single source to copy from until main applies them, and
  copying from this spec would re-wrap seams. Rule: slot is
  assembled here for seam-checking only; main copies from the
  applied file and STOPs on any word diff. Measure: ledger Q2
  slot matches applied canonical block outside head/run-id.
- Guessed: field set/order and header layout are this spec's
  design (sources pin contents, not layout); caps/shas/heads/
  exclusions traced to checklist+review. Not verified: remote
  head, GHA dedupe state, applied amendments (all main's §0).
