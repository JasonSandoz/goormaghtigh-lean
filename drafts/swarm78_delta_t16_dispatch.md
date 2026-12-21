# swarm78 5/10 — δ R2 t16 Slot V: exact GHA dispatch card

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS/
dispatch run by this agent. Sources: `drafts/delta_r2_t16_wrapper.py`
(sha256 `dc03a03a…e6dcfbb` at writing), `drafts/swarm77_delta_t16_audit.md`,
`.github/workflows/heavy-slot.yml`, `drafts/r1h1_gha_queue.md` (slot 6).
Main agent dispatches; nothing committed/pushed/submitted without
Jason approval for that push.

## 0. Verdict: NOT dispatchable as-is — three GHA blockers, all pre-log/lossy

The wrapper was written for the local VM. On a GitHub runner it
fails or loses evidence in three places. Fix all three in the same
approved push as the dispatch, or do not dispatch:

1. **gp path.** Wrapper hardcodes
   `GP = ~/miniforge3/envs/sage/bin/gp`, absent on the runner
   (workflow apt-installs `pari-gp` for `kind != lean`).
   Unpatched ⇒ `REFUSE gp-not-executable`, rc 99, slot burned for
   nothing. Minimal patch, local behaviour unchanged:
   `GP = Path(os.environ.get("GP_BIN", Path.home()/"miniforge3/envs/sage/bin/gp"))`
   — but workflow `args` cannot set env, so either default-fall-back
   to `shutil.which("gp")` when the Sage path is absent, or patch
   the workflow python step to export `GP_BIN=$(command -v gp)`.
   Either way START must log the resolved `gp_path=` (it does) and
   main quotes the apt gp version from the install step (≠ local
   Sage-env 2.17.4; provenance rides the log, per queue discipline).
2. **Swap floor may refuse on the runner.** Both wrapper gates
   require SwapFree ≥ 512 MiB (variant B: avail ≥ 1024 + swap ≥ 512;
   default stricter: avail ≥ 2560 + swap ≥ 512). Runner avail
   (~15 GiB) passes trivially; runner SwapFree is **unverified** —
   no prior slot log in drafts records it. The swap floor is
   local-balloon protection; on GHA it protects nothing, but
   waiving it is a gate change: explicit main/Jason decision,
   logged, never edited silently in-slot. Resolution path is the
   `--check-only` probe in §2 step A — it answers this for one
   cheap slot before the real one is spent.
3. **Artifact does not contain the evidence log.** Workflow uploads
   only `slot-out/`; the wrapper writes the frozen log
   `drafts/pari_20261220_t16_sgen_valuations.log` in the workspace,
   which dies with the runner. `slot.log` would carry only wrapper
   stdout (START/RESULT/EXIT/DONE/heartbeats) — insufficient for
   §3 acceptance (stage order, 40 SK dec types, Vrow length 56).
   Minimal patch, pick one: (a) wrapper prints the full log to
   stdout after DONE, delimited `BEGIN-FROZEN-LOG`/`END-FROZEN-LOG`;
   or (b) workflow `upload-artifact` path adds
   `drafts/pari_20261220_t16_sgen_valuations.log`. (a) preferred:
   no workflow change, `slot.log` stays the single artefact.

## 1. Pins (unchanged from run card; re-verified at writing)

- Script `drafts/t16_sgen_valuations.gp`, sha256
  `ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30` ✓
- Export `drafts/t16_selmer_fast_v3.json`, sha256
  `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a` ✓
- Frozen log `drafts/pari_20261220_t16_sgen_valuations.log`:
  absent locally ✓, and must be **absent from the pushed tree**
  (fresh checkout + committed log ⇒ `REFUSE log-exists`).
- Cap 300 s frozen (+10 s TERM→KILL grace in wrapper; EXIT:124
  still means cap300 ate the slot). parisize 2000000000 pinned,
  never shrunk. No bnfinit/bnfcertify (nf-only slot).
- Pre-registered RESULT (s = 0 is landed identification, not
  failure; honest slack B = 8, never nominal 10; kerDimUpper 5):
  `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`

## 2. Exact dispatch (main only, serial lane)

Preconditions: queue slots ahead of #6 resolved or explicitly
reordered by main; **one dispatch at a time** (concurrency group
`heavy-slot` cancels a pending run when a newer one lands —
measured, run 50846493139); wrapper+script+export+§0 patches at
pushed head on branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
(push only with Jason approval); frozen log not in pushed tree.

Step A — gate probe (creates no log, runs no CAS; answers blocker 2):

```sh
gh workflow run heavy-slot.yml --repo JasonSandoz/goormaghtigh-lean \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/delta_r2_t16_wrapper.py \
  -f args="--check-only --variant-b-jason-approved-20261221" \
  -f timeout_minutes=30
gh run watch <run-id> --repo JasonSandoz/goormaghtigh-lean --exit-status
gh run download <run-id> --repo JasonSandoz/goormaghtigh-lean -n heavy-slot-log
```

- `CHECK-ONLY pass … memGate=pass(>=1024Mi+swapFree>=512Mi)` in
  `slot.log` ⇒ proceed to step B in the same lane turn.
- `REFUSE memGate … swapFree=<512` ⇒ STOP. Do not lower the gate,
  do not retry flagless (stricter default has the same swap floor).
  Escalate the explicit GHA swap-waiver decision; slot stays queued.
- Any other REFUSE (sha drift, log-exists, gp-not-executable) ⇒
  §0 patch or pin is wrong at pushed head; fix + re-push under
  approval, never dispatch around it.

Step B — the slot (only after step A passes; gate flag spelled out
per swarm77 audit rule — variant B+D is in force under Jason's
2026-12-21 defaults approval; flagless = stricter-than-both):

```sh
gh workflow run heavy-slot.yml --repo JasonSandoz/goormaghtigh-lean \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/delta_r2_t16_wrapper.py \
  -f args="--main-agent-held --variant-b-jason-approved-20261221" \
  -f timeout_minutes=30
gh run watch <run-id> --repo JasonSandoz/goormaghtigh-lean --exit-status
gh run download <run-id> --repo JasonSandoz/goormaghtigh-lean -n heavy-slot-log
```

`timeout_minutes=30` is job wall (apt install + cap300 + grace),
not a cap change: cap300 inside the wrapper is the frozen cap.
Never batch-dispatch; watch + download before any next slot.

## 3. Acceptance (conjunctive, scored from the log — never wrapper rc)

PASS iff all of: `EXIT:0`; stages `V0_provenance`/`V1_dec`/
`V2_valuations` present in order, no `stage FAIL`, no GP `***`;
40 `SK[` lines with dec types 1 above 2 (e = 31, f = 1) + 39 odd;
40 `Vrow` bit-strings of length 56; final RESULT line exactly the
pre-registered line in §1. Missing RESULT = failure even on EXIT:0.
Wrapper rc is necessary, not sufficient: it does not check stage
presence/order, SK types, Vrow length, or RESULT-is-final
(swarm77 audit §4). If counts come back 39/40 with exact RESULT,
check for a heartbeat line spliced mid-line before declaring defect.

Classification by RESULT values, never by wrapper rc 3 / "DEFECT":

- Exact RESULT ⇒ s = 0 decided, identification landed. Quote whole:
  RESULT + EXIT verbatim, run id, head sha, script sha, gate label
  + avail/swapFree from START, gp version, wall, peak RSS; honest
  B = 8. No GS/certify/Route-A revival off this slot.
- `kerVdim > 16` (EXIT:0, rc 3) ⇒ the only paying surprise:
  decided off-shape, STOP, re-derive accounting before quoting.
  Not a defect-fix loop.
- `kerVdim < 16` / `permBlock=0` / `unitValsZero=0` ⇒ ambient-shape
  defect; reroutes to 56-column fallback δ_S-unit ≤ 56 − rank φ₅₆.
- EXIT:124 ⇒ cap300 expiry, record verbatim, no in-slot extension,
  no same-shape retry without a new card. No EXIT line ⇒
  silent-death class; report exactly that, do not relaunch off it.
- REFUSE rc 99 pre-log ⇒ log name unburned, slot stays queued;
  record the REFUSE line verbatim. Deferral is correct, not a stall.

Fold-in same turn: recovered frozen log placed at
`drafts/pari_20261220_t16_sgen_valuations.log` locally (never
overwrite an existing one), STATUS/plan/OBLIGATIONS updated with
run id + EXIT + classification, labels (GRH/Stage-1/iso) riding
every quoted number. GHA success closes only this slot's artefact,
not δ_class.

## Friction footer

- Trouble: a local-VM wrapper was queued for GHA (queue slot 6)
  without a runner-environment pass — hardcoded Sage gp path,
  swap floor of unverified satisfiability on the runner, and an
  artefact upload that excludes the very log acceptance is scored
  from. Each failure is safe-direction (REFUSE / lost evidence)
  but burns the serial lane and reads as a stall. Compounded by
  the swarm77 finding: three documents state the gate three ways,
  so the dispatch command must spell its gate flag.
- Rule: no local wrapper enters the GHA queue until its dispatch
  card checks, against the workflow file: binary paths resolve on
  the runner, every numeric gate term is satisfiable there (or
  probed by a `--check-only` dispatch first), and the uploaded
  artefact contains everything acceptance is scored from. Launch
  command always quoted with gate flag spelled out; classification
  always from RESULT values, never wrapper rc.
- Expected effect: t16 spends at most one cheap probe slot, then
  one real slot whose artefact fully determines PASS/off-shape/
  defect; no REFUSE-for-path, no evidence lost with the runner,
  no gate trimmed under lane pressure. Measure: step A outcome and
  step B artefact completeness quoted in the fold-in; any dispatch
  of an unpatched wrapper, or acceptance quoted from `slot.log`
  stdout alone, is a rule violation to log.
