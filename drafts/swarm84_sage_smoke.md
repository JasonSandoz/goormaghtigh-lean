# swarm84 8/10 — Sage-on-GHA smoke state + Coleman venue gate

Date: 2026-12-21 ~09:04–09:07 PST. Scope ONLY this file.
NO Lean/git-mutation/heavy/dispatch by this agent; `gh run list/view`
+ jobs API read-only only. Head moved during writing:
`625ad80` (sage workflow landed) → `e2516a1` (runs in flight) →
`b7c0f00` (local HEAD at last check, workflow clean). Quote head per
run, never "current head".

## Verdict

**Smoke dispatched once, FAILED toolchain (not Coleman), fix landed,
re-smoke NOT yet dispatched at last check. Coleman venue gate still
CLOSED: no production Coleman dispatch until conjunctive smoke PASS.**

This breaks the ≥13-sheet prep-only streak (`final_sage.md` at
`c35d450`: `grep -ci sage` workflow = 0) — patch applied AND gate log
exists — but venue is unproven: zero sage-kind runs have reached
`Run slot`.

## 1. Workflow at head

`.github/workflows/heavy-slot.yml`, `grep -ci sage` = **13** (was 0).
`kind=sage` lane: `mamba-org/setup-micromamba@v2`,
`environment-name: sage-env`, `create-args: sage=10.10`,
`cache-environment: true`, key `sage-10.10-${{ runner.os }}`;
concurrency per kind+target; inner timeout = cap, job timeout =
headroom only. Slot runs `sage -python <target> <args>`, logs
kind/target/args/head/free, `EXIT:<ec>`, uploads `slot-out/`
(slot.log + `drafts/*.log|*.json` copies).

Fix already in tree at `b7c0f00` (clean vs HEAD): version report and
slot now call `micromamba run -n sage-env sage …` (lines 70–72,
109–110) instead of bare `sage`.

## 2. Run evidence (gh-verified)

Smoke: **run 50853164265**, completed/failure, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head `625ad80`,
2026-12-21T17:03:10Z→17:04:44Z.
https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50853164265

Steps: checkout ✓, Machine report ✓, Lean skipped, PARI skipped,
**Install Sage (micromamba, pinned) ✓** (env solved/installed,
~90 s), **Sage version report ✗**, Run slot **skipped**, Upload log ✓
but "No files were found with the provided path: slot-out/" (no
artefact, no slot.log).

Failure verbatim (gh log): `sage: command not found`, exit 127.
Root cause: setup-micromamba creates `sage-env` but does not put it
on PATH for subsequent plain-bash steps; bare `sage`/`gp`/`python3`
in version report (and bare `sage` in Run slot) never resolve. Same
class as local PATH-pin rule (agents.md: sage-env bin must be pinned,
bare children die) — now bitten on GHA. Install itself succeeded, so
sage=10.10 conda-forge solve is NOT the blocker; activation is.
The landed `micromamba run -n sage-env` fix addresses exactly this;
it is the **one fix** allowed per smoke (`final_sage.md` §6).
Rollback trigger = second toolchain failure — not yet reached (1).

Not sage runs (do not quote as smoke evidence): five R1.H1 runs at
`9ac88bc` 17:02:49–17:03:05Z (50853097135/50853104014/50853111127
failure/50853120304/50853150356) are gp-kind (Install PARI ✓, no
Sage steps); three R1.H2 runs at `e2516a1` from 17:05:46Z
(50853698146/50853704748/50853710976) were in_progress with Install
PARI/GP in progress at check — gp/python kind, Sage steps pending→
skipped. No second sage-kind run exists in latest 20 at check time.

## 3. Coleman venue gate

Gate stays **closed** until re-smoke at fixed head passes
conjunctively, parsed from artefact `slot.log`, never run conclusion
(`final_sage.md` §4 / `final_coleman.md` step 0):

- t8 re-export, `kind=sage`, inner cap900 frozen,
  `timeout_minutes=60` install headroom only;
- EXIT:0 + RESULT line (missing RESULT = failure, green ≠ pass) +
  export JSON in artefact + `kernel_dim=13` +
  `alpha0_hol_pass_rows=1` + Sage 10.10 version line + head sha.
- Labels whole: t8 Stage-1, `gate=alpha0-unit`, not true-Ann;
  Stage-1 exports=4 (C7/C13/C19/t8), promotions/true-Ann/
  Coleman-closed=0 unchanged; smoke PASS proves venue only, closes
  no curve/leaf, pays nothing toward δ_class.

Only on PASS: parallel Stage-1 exports t10 p3 (`drafts/
coleman_t10_export.py` present, untracked at check — must be in the
dispatched head or slot cannot see it), then t5/t6 p5, t12 p5,
t14/t11 p3, per-target concurrency, acceptance per slot as above.
Mismatch vs kernel_dim=13 = stop-and-re-derive, never widen
tolerance/cap/prec in-slot. Second toolchain failure = rollback
sage kind + dated STOP in STATUS. t8 promotion chain (Gate1 etc.,
`swarm83_coleman_state.md`) is a separate main-held lane; venue PASS
does not substitute for it, and vice versa.

Next action (main only): dispatch the one re-smoke at `b7c0f00`+
head containing the micromamba-run fix; fold its slot.log same turn.
Do not staff another sage prep sheet before that gate log or a dated
STOP.

FOLD: Sage-on-GHA patch LANDED (workflow grep sage=13 at 625ad80, sage=10.10 micromamba+cache) and smoke DISPATCHED once — run 50853164265 @625ad80 FAILED toolchain: Install Sage ✓, version report ✗ `sage: command not found` exit127 (env not on PATH for plain-bash steps), Run slot skipped, no slot-out artefact; fix `micromamba run -n sage-env sage` already committed in tree by b7c0f00 (the one allowed fix; rollback after 2nd toolchain failure); NO re-smoke dispatched yet at last check (R1.H1 9ac88bc ×5 and R1.H2 e2516a1 ×3 in-flight runs are gp/python-kind, not sage); Coleman venue gate CLOSED until t8 re-export re-smoke cap900 passes conjunctively from artefact slot.log (EXIT:0+RESULT+JSON+kernel_dim=13+alpha0_hol_pass_rows=1+Sage 10.10+head sha, Stage-1/gate=alpha0-unit labels whole, promotions stay 0); only then t10 p3 → t5/t6 p5 → t12/t14/t11 Stage-1 parallel (coleman_t10_export.py must be in dispatched head).
Friction: (1) head moved twice (625ad80→e2516a1→b7c0f00) and fix landed mid-write — state sheets must timestamp + quote head per run or they stale in minutes. (2) Local PATH-pin lesson (agents.md, sage-env bin) did not transfer to workflow authoring: setup-micromamba ≠ activated env. Rule (smallest fix): any new workflow kind's version-report step must invoke the tool exactly as Run slot will (same prefix/path) so activation bugs fail in the cheap step — which accidentally happened here and saved a cap900 slot; keep that shape deliberately, and grep workflow diffs for bare tool names not installed by apt/elan. Measure: re-smoke reaches Run slot; 0 new sage prep sheets before its slot.log.
