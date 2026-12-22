# swarm116 — ledger transcription fixes (exact FIND-REPLACE)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Source: `drafts/swarm116_ledger_seed_review.md` §1–§3 fixes,
applied as exact FIND-REPLACE against
`drafts/swarm116_ledger_seed_spec.md` (HEAD 850d7101… cohort).
Main applies F1–F8 in order; each FIND must occur exactly once
(verified in-lane at writing) else STOP. This note seeds no
ledger and authorises no dispatch/cap raise/same-shape retry.

Field order (22, §1): q, status, ref, head, kind, target,
target_sha256, args, env, oai, repo_deps,
inner_timeout_seconds, timeout_minutes, run_id, attempt,
run_conclusion, step_conclusions, slot_log, oai_log,
acceptance, shape, dedupe_checked_at. Every REPLACE row below
is fully expanded in that order, one field per line, no blanks
(ABSENT/EMPTY/<placeholder> spelled out). Acceptance values keep
their original spaces, so parse rows line-wise, not by spaces.

## F1 — total: 15 dispatch + 4 exclusion = 19 rows

FIND (exactly once in seed spec):

````text
Q3 is 12 rows, so the batch seeds **15 rows**: Q2×1, Q3×12,
Q1×1, Q4×1, in dispatch order Q2, Q3, Q1, Q4 (head cohorts:
Q2/Q3 at `850d7101c2459149b9d47b394e498366632b617b`, Q1/Q4 at
pushed H1 after commits B/C).
````

REPLACE:

````text
Q3 is 12 rows, so the batch seeds **15 dispatch rows + 4
exclusion rows = 19 rows**: Q2×1, Q3×12, Q1×1, Q4×1 dispatch
rows, in dispatch order Q2, Q3, Q1, Q4 (head cohorts:
Q2/Q3 at `850d7101c2459149b9d47b394e498366632b617b`, Q1/Q4 at
pushed H1 after commits B/C), plus the 4 exclusion rows of §3
(Q6 retired, Q5 hold, assembly step 4 gated, Q4 producers
spent). Exclusion rows are never counted in dispatch totals
and never given a run_id.
````

## F2 — status enum: add retired|hold

FIND (exactly once in seed spec):

````text
status=specced|preregistered|dispatched|run-unbanked|banked|void|negative
````

REPLACE:

````text
status=specced|preregistered|dispatched|run-unbanked|banked|void|negative|retired|hold
````

## F3 — Q2 row expanded to 22 fields (adds dedupe_checked_at; acceptance/shape in §1 order)

FIND (exactly once in seed spec):

````text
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
````

REPLACE:

````text
```text
q=Q2
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=h2_spectral_bridge_full.lean
target_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a
args=EMPTY
env=EMPTY
oai=true
repo_deps=ABSENT
inner_timeout_seconds=3600
timeout_minutes=180
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=target EXIT:0 + 7x OAI EXIT:0 + 7 sha OK + oai_rev pin + RSS + head in slot.log; bank BOTH logs; fields=8
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```
````

## F4 — Q3: 12 rows fully expanded (adds run_conclusion/step_conclusions/dedupe_checked_at; per-row target+sha from MANIFEST, cheap-first)

FIND (exactly once in seed spec):

````text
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
````

REPLACE:

````text
One row each, cheap-first order: `common, row2, row3, row6,
row9, row0, row1, row7, row8, row5, row4, assembly`. Every row
below is fully expanded to all 22 fields; `target_sha256` is
copied from `drafts/phi_t10_split/MANIFEST.sha256` (verify from
repo root: `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256`,
12/12; assembly
`ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`).
Shorthand shared-field blocks must not be seeded literally.

#### Q3 drafts/phi_t10_split/common.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/common.lean
target_sha256=cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row2.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row2.lean
target_sha256=30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row3.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row3.lean
target_sha256=d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row6.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row6.lean
target_sha256=403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row9.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row9.lean
target_sha256=79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row0.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row0.lean
target_sha256=3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row1.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row1.lean
target_sha256=a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row7.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row7.lean
target_sha256=846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row8.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row8.lean
target_sha256=a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row5.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row5.lean
target_sha256=3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/row4.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/row4.lean
target_sha256=6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```

#### Q3 drafts/phi_t10_split/assembly.lean

```text
q=Q3
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<850d7101c2459149b9d47b394e498366632b617b_if_ls-remote_agrees_else_STOP/re-pin>
kind=lean
target=drafts/phi_t10_split/assembly.lean
target_sha256=ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=600
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + RSS + head=pushed head; quote n/12 only
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```
````

## F5 — Q1 row expanded to 22 fields (adds run_conclusion/step_conclusions/dedupe_checked_at)

FIND (exactly once in seed spec):

````text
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
````

REPLACE:

````text
```text
q=Q1
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<H1_after_commits_B+C_pushed;ls-remote=H1>
kind=lean
target=drafts/cond2_enlarged_t18_axioms_scratch.lean
target_sha256=<of_built_scratch;source_afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e_STOP_on_source_mismatch>
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=1800
timeout_minutes=60
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=EXIT:0 + exactly 81 axiom reports, name-set equal, axioms subset of {propext,Classical.choice,Quot.sound}; sorryAx/Lean.ofReduceBool=hard FAIL; predicted 63 none/18 propext; 10 mutations REJECTED before quoting
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```
````

## F6 — Q4 row expanded; slot_log=ABSENT; wrapper full sha pinned in-row

FIND (exactly once in seed spec):

````text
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
````

REPLACE:

````text
```text
q=Q4
status=specced
ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2
head=<H1_after_commits_B+C_pushed;ls-remote=H1;dispatch_at_850d7101_would_run_unpatched_shards.py>
kind=python
target=drafts/bddf_t14_verify_shard0.py
target_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e
args=EMPTY
env=EMPTY
oai=false
repo_deps=ABSENT
inner_timeout_seconds=900
timeout_minutes=30
run_id=ABSENT
attempt=ABSENT
run_conclusion=ABSENT
step_conclusions=ABSENT
slot_log=ABSENT
oai_log=ABSENT
acceptance=branch precedence D-common,C,A,B; A=EXIT:0 pass=1 verified=14165 rejected=0
shape=ABSENT
dedupe_checked_at=<ISO_time+gh_limit=50;latest_check_after_ls-remote>
```
````

## F7 — Q4 notes: intended banked slot_log path lives in notes, not the field

FIND (exactly once in seed spec):

````text
Row notes pin inputs at H1: patched `drafts/bddf_t14_shards.py`
sha256 `9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`,
`drafts/t14_selmer_fast_v3.json`, `drafts/banked_t14_shard0/slot.log`
(paired=14165, EXIT:0). Exactly one dispatch; shards 1..31
only after branch A, as new rows, never edits to this row.
````

REPLACE:

````text
Row notes pin inputs at H1: patched `drafts/bddf_t14_shards.py`
sha256 `9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`,
`drafts/t14_selmer_fast_v3.json`, `drafts/banked_t14_shard0/slot.log`
(paired=14165, EXIT:0). Intended banked slot_log path (field
stays `slot_log=ABSENT` until banking):
`drafts/banked_t14_verify_shard0/slot.log`. Wrapper
`target_sha256` above is the full pinned sha (16 lines/544 B,
per `swarm116_bddf_t14_verifier_wrapper_spec.md`); hash-check
the built wrapper against it pre-commit, STOP on mismatch.
Exactly one dispatch; shards 1..31 only after branch A, as new
rows, never edits to this row.
````

## F8 — dedupe gap: historical target_sha256 derive-or-UNKNOWN; attempt/conclusions from inspection

FIND (exactly once in seed spec):

````text
- **Seed source**: per-run inspection of
  `gh run list --workflow heavy-slot.yml --limit 50`, ALL
  inputs recorded per existing run (incl. oai/args/env), not
  just kind/target. Residual: older queued run beyond 50 can
  be missed — header states the limit; raising it is main's
  call, silently assuming completeness is not.
````

REPLACE:

````text
- **Seed source**: per-run inspection of
  `gh run list --workflow heavy-slot.yml --limit 50`, ALL
  inputs recorded per existing run (incl. oai/args/env), not
  just kind/target. Residual: older queued run beyond 50 can
  be missed — header states the limit; raising it is main's
  call, silently assuming completeness is not.
  Historical runs do not carry `target_sha256` (or repo_deps)
  as inputs: derive `target_sha256` at each existing run's
  head, or record `UNKNOWN` and treat identity as unproven
  (wait/ask — never assume different). Same for
  `attempt`/run/step conclusions on historical rows: record
  from run inspection, `ABSENT` only if truly unavailable.
````

## F9 — exclusions first-class: 4 rows, enum-covered, step-4 kind+target named

FIND (exactly once in seed spec):

````text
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
````

REPLACE:

````text
- **Exclusion rows** (4 of the 19 rows; seeded as
  `status=retired|hold`, no run_id ever, never counted in
  dispatch totals): (1) Q6 enlarged-77 RETIRED (Q1 81-file
  sole canonical enlarged slot; never dispatch
  `cond2_enlarged_axioms_scratch.lean` or plain 81-file);
  (2) Q5 Coleman interface HOLD (labels 11×`None`, no Coleman
  dispatch this batch); (3) assembly step 4 gated —
  kind=lean, target=`h2_spectral_bridge_full.lean` (same
  kind+target as Q2, so it dedupes against Q2; only after Q2
  green fold + kill-olean venue); (4) Q4 producer shards spent
  (32/32 banked, never re-dispatch). Exclusions live in the
  ledger so a later seeder dedupes against them, not against
  memory.
````

## Apply checklist (main)

1. Apply F1–F9 in order to the seed spec (or transcribe the
   REPLACE rows directly into the ledger); FIND≠1 occurrence
   at any step = STOP, spec has moved.
2. Seeded ledger: 19 rows total (15 dispatch + 4 exclusion);
   every dispatch row has exactly the 22 fields in §1 order,
   zero blanks; Q4 `slot_log=ABSENT` and wrapper sha is the
   full `a1c6ecf8…962e`; no exclusion row has a run_id.
3. Still main's §0, unchanged by these fixes: ls-remote head
   check, `gh run list --limit 50` dedupe (with F8 historical
   sha rule), OAI amendments P1–P7 applied and Q2 slot copied
   from the applied file (498-word seam-check), Q2 flip
   specced→preregistered only once the slot is filled.

## What this buys / does not buy

Buys: review §2's three transcription defects (22-field
expansion, Q4 slot_log, enum/total) plus the §1 full-sha pin
and §3 dedupe gap as mechanical FIND-REPLACE, with all 15
dispatch rows pre-expanded so no shorthand block can be copied
literally. Does not buy: the ledger itself, remote/GHA dedupe
state, applied amendments, any dispatch, or % movement —
closes=0, delta_paid=0, caps frozen.

RESULT swarm116_ledger_transcription_fixes fixes=F1_total19_15dispatch_plus_4exclusion,F2_enum_retired_hold,F3_Q2_22fields,F4_Q3x12_22fields_manifest_sha_cheap_first,F5_Q1_22fields,F6_Q4_22fields_slot_log_ABSENT_wrapper_sha_a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e,F7_Q4_intended_banked_path_in_notes,F8_historical_target_sha256_derive_or_UNKNOWN,F9_exclusions_first_class_step4_kind_lean_target_h2_spectral_bridge_full finds_verified_exactly_once=9 rows_expanded=15x22fields_no_blanks edits=0 git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: seed spec §1 bans omitted fields while §2 shorthand
  omits them, so literal transcription was the likeliest
  failure. Fix here: REPLACE rows are pre-expanded (15×22),
  removing the expansion step from main entirely. Measure:
  seeded rows field-count=22 each, zero blanks, before dispatch.
- Trouble: Q3 expansion is 12 near-identical blocks — exactly
  where a hand-copied sha/target pairing silently swaps.
  Rule: generate such expansions from MANIFEST programmatically
  and verify sha↔target pairs against it, never retype.
  Measure: every Q3 sha in the seeded ledger matches MANIFEST.
- Guessed: placeholder spellings (underscores, no spaces) and
  F9 numbering are this note's design; values/shas/order trace
  to review+spec+MANIFEST+wrapper spec. Not verified: remote
  head, GHA dedupe state, applied amendments (main's §0).
