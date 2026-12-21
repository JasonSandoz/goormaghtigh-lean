# t9 box artefact 50854096868 — extraction

Date extracted: 2026-12-21. Scope: artefact inspection only; no git/Lean/heavy CAS.

## Run identity

- GitHub Actions run: `50854096868`
- Workflow conclusion: `success`
- Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- Head: `f77d38d916c11ab7d21f0e34cb62b1b02bac4e27`
- Created: `2026-12-21T17:07:43Z`; updated: `2026-12-21T17:08:29Z`
- Artefact: `heavy-slot-log`, 367 files (mostly stale sibling `drafts/*.log`/`drafts/*.json` copies; authoritative file is `slot.log`)
- `slot.log`: 33 lines, sha256 `f199cf9f3e85c8ea3d2f193774b0a63cc5ca13008c15273d25b848c336770646`

## Verbatim slot header and RESULT lines

```text
kind: python
target: drafts/t9_box_search.py
args:
head: f77d38d916c11ab7d21f0e34cb62b1b02bac4e27
RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all
RESULT t9_box_search SELFTEST_OK cond_hash=2e91be995e2beee6 B1_scanned=6558 B1_sieve_survivors=0 D0_target_mask=0 elapsed=0.01s counts=A-int:2000001,B:6161972
elapsed_seconds: 0
EXIT:0
```

Timed command from `slot.log`:

```text
timeout 3600 python3 -u drafts/t9_box_search.py
```

Peak RSS 23,564 kB; wall clock 0.26s; exit status 0.

## Survivors

**No production survivors were produced or extracted, because no production box ran.**

- No `RESULT t9_d1 ... status=EXHAUSTED` line exists.
- No survivor JSONL or checkpoint file exists in the artefact.
- The only survivor count present is the self-test's `B1_sieve_survivors=0` over `B1_scanned=6558`; that is a calibration/self-test count, not a B1 production result and not evidence about D1 existence.
- `target_hits` and `offtarget_hits` were not reported.

## Diagnosis

The dispatch passed empty `args`. In `drafts/t9_box_search.py`, `main()` routes `args.self_test or not args.stage` to `self_test(d, conds)`. Therefore this run exercised calibration/self-test only. Workflow `success` + `EXIT:0` must not be scored as box exhaustion.

Correct production dispatches must pass an explicit stage, for example:

```text
args=--stage A-int
args=--stage B
```

with the existing frozen cap discipline. Acceptance for a production run remains conjunctive: correct R1.H2 head, `RESULT t9_d1` with `status=EXHAUSTED`, scanned count equal to the stage box count (A-int 2,000,001; B 6,161,972), survivor/checkpoint artefacts present, exact-verified target/off-target labels, and missing RESULT scored as failure regardless of workflow conclusion.

## Ceiling

Labels whole: t9 remains GRH-conditional, `s=4`, `cond1=0` genuine, `delta_class <= 2` open. This artefact pays nothing toward enlarged-Gamma D1, cond2, delta_class, or any leaf closure. Exhaustion of a future box, if obtained, still would not be `NONE-EXIST`.

## Friction footer

- Trouble: a no-args production dispatch silently became a self-test and returned workflow success/EXIT:0, inviting a false “box search success” reading.
- Rule: dispatch cards for stage-gated scripts must state exact `args`, and acceptance must require the production RESULT token (`RESULT t9_d1 ... status=EXHAUSTED`), never workflow conclusion or EXIT alone. Prefer making no-stage invocation fail closed outside an explicit `--self-test`.
- Measure: next t9 artefact must contain production RESULT + survivor/checkpoint files, or a dated failure; 0 new t9 prep sheets.
