# defaults105 — t18 pilot A1/B0/C0 dispatch sheet (NOT dispatched)

Scope: this file only. No GHA dispatch, no git, no Lean run by this
lane. Exact commands for main, to run only after the three pilot
files are committed/pushed on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` under Jason's approval
for that push (dispatch checks the pushed ref, not the working
tree; the workflow's guard step `test -f`s the target on that ref
and exits 2 if absent). Pushed state was NOT verified here (no-git
scope) — working-tree existence only.

## 1. Files verified on disk (ls/sha256sum/wc/grep only)

| id | file | lines / bytes | sha256 | contents |
|---|---|---|---|---|
| A1 | `drafts/swarm121_t18_core_span.lean` | 106 / 6,988 | `5ddb87a8d6efe14a404eac3053772cbfd6d88d73051a00286cf2074b4f88495b` | namespace `GoormaghtighH2StollCond2`; prelude `xorVec`/`combo`/`allCoeffs`/`zero*`; `sigmaCols18`, `sigmaD0_18`, `gammaCoords18Enlarged`; sole theorem `span_gamma_t18_enlarged_eq_univ` (line 101), 1× `decide +kernel` |
| B0 | `drafts/swarm122_t18_chunk0.lean` | 524 / 132,644 | `43a1af106237eb37aab1676cf0890ac680d5293fb12052a60f0f47203a149c0f` | no namespace; `pi18_0` (line 4), `im18_0` (line 264), 256×37 each; sole theorem `eq_chunk0 : im18_0 = pi18_0` (line 524), 1× `decide +kernel` |
| C0 | `drafts/swarm121_t18_shape_chunk0.lean` | 540 / 133,161 | `afced44ca38231597b711b050aa6851ee52589b30173ca0fdc2e06acb8ab2e91` | no namespace; same `pi18_0`/`im18_0` literals; 3 theorems `shape_chunk0_lengths` (529), `nodup_pi_chunk0` (536), `nodup_im_chunk0` (539), 3× `decide +kernel` |

All three: 0 imports, 0 `sorry`, 0 `native_decide`. Hashes match
the emitting sheets exactly (A1: swarm124_t18_a1; B0:
swarm123_t18_emit table; C0: swarm124_t18_c0) — no drift since
emission. Pilot prices the three suspect classes from
swarm121/crack104d: A1 = 2,048-combo span enumeration, B0 =
256-row literal equality, C0 = 256-row Nodup ×2.

## 2. Exact dispatch commands (main only, 3 parallel)

Workflow `.github/workflows/heavy-slot.yml`, `kind=lean`,
`timeout_minutes=15` (pilot cap), `inner_timeout_seconds=720`
(12 min inner kill, leaving headroom inside the 15-min job for
artefact upload). `args`/`env`/`oai` omitted = workflow defaults
(`""`/`""`/`"false"`). Concurrency group is per kind+target, so
the three run in parallel on separate runners. Ref is the full
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` on every command —
wrong-ref runs are vacuous.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm121_t18_core_span.lean drafts/swarm122_t18_chunk0.lean drafts/swarm121_t18_shape_chunk0.lean
# expect, in order: 5ddb87a8…88495b, 43a1af10…49c0f, afced44c…b2e91 — STOP on any mismatch

# A1
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_core_span.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15

# B0
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm122_t18_chunk0.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15

# C0
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm121_t18_shape_chunk0.lean \
  -f inner_timeout_seconds=720 -f timeout_minutes=15
```

## 3. Acceptance + gates

Per slot, from the downloaded `heavy-slot-log` artefact (upload is
`if: always()` in the workflow): quote `slot.log` head sha,
target, elapsed_seconds, peak RSS (`/usr/bin/time -v`), and
`EXIT:<code>`. PASS = `EXIT:0` with head = the pushed commit
containing the §1 hashes. No EXIT line = failed/vacuous regardless
of GHA colour (the 48-min no-artefact monolith failure,
run 50969258636, must not repeat; do not re-dispatch the monolith).

**RESULT-line discrepancy — resolve before judging the pilot:**
prior sheets (swarm121 §3, swarm123, swarm124, crack104d §5) and
agents.md heavy-slot rule require `RESULT` + `EXIT` in slot.log,
but as read this lane, `heavy-slot.yml` emits no `RESULT` line for
`kind=lean` (header kind/target/args/head, Lean version,
LEAN_PATH, lean output, elapsed, `EXIT:<code>`), and none of the
three pilot files contains a `RESULT` string or `#eval`. A green
pilot will therefore bank `EXIT:0` with no `RESULT` line by
construction. Main must either (a) pre-register `EXIT:0` +
target + head as the Lean-kind RESULT equivalent and write the
`RESULT <id> PASS …` line in the banked drafts log, or (b) patch
the workflow to emit `RESULT` — before dispatch, not after, or
the pilot gets judged vacuous under the standing rule despite
passing. This lane changed neither workflow nor pilot files
(hashes above are the emitted ones).

Gates (swarm121 §3 / crack104d §5, unchanged): B0 or C0 >~10 min
or OOM ⇒ re-chunk 16×128, do not fan out B1–B7/C1–C7. A1 alone
hangs ⇒ span/cond1 resplit (`allCoeffs 11` by first 3
coefficients, 8×256), separate spec. Fan-out (A2, A3, B1–B7,
C1–C7, D) and assembly AS only after pilot PASSes bank; t18
enlarged bridge is Lean-checked only when AS banks, until then
cond2 t18 unquoted, `delta_paid=0`, `closes=0`.

Timeout note: `timeout_minutes=15` covers checkout + Lean/Mathlib
cache install as well as the 720 s inner window, so a slow install
can eat the pilot's pricing window or job-timeout-kill the slot
before its `EXIT` line; if that happens it is an install-time
artefact, not a shard verdict — read elapsed/install timestamps
in slot.log before applying the >10-min gate.

RESULT defaults105_t18_dispatch SHEET_WRITTEN pilot_files=3/3_exist hashes_match_emitting_sheets commands=3 kind=lean ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 inner=720 timeout_minutes=15 dispatched=0 git=0 lean=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing mechanical; the three files, hashes, and
  per-file dispatch blocks already existed across
  swarm123/124/crack104d — this sheet is consolidation +
  re-verification, not new spec.
- Guessed / flagged: (1) `RESULT`+`EXIT` acceptance vs a workflow
  that emits no `RESULT` for Lean — prior sheets repeat the
  requirement without noting the workflow can't satisfy it;
  resolved here only as a pre-dispatch decision for main (§3),
  since fixing it means touching workflow or hashed pilot files.
  (2) `timeout_minutes=15` + `inner=720` copied from prior sheets
  per brief; install time inside the 15 is unpriced.
  (3) Pushed state unverified by design (no git) — commands are
  exact but will guard-exit 2 until the files are on the ref.
- Rule that would help: heavy-slot workflow should emit a
  `RESULT kind=… target=… EXIT:<code>` line itself for every kind
  (one line in the Run-slot step), so the agents.md RESULT+EXIT
  acceptance is satisfiable by construction instead of per-kind
  convention; and pilot sheets should state install-time budget
  inside `timeout_minutes` explicitly.
