# t9 box stage A-int artefact 50854709033 — extraction

Date extracted: 2026-12-21. Scope: artefact inspection only; no git/Lean/heavy CAS.

## Run identity

- GitHub Actions run: `50854709033`
- Workflow: `heavy-slot`, conclusion `success`, status `completed`
- Head: `1e3aa30e100a49f049173d011447b3ff87ef48b6`
- Created: `2026-12-21T17:10:43Z`; updated: `2026-12-21T17:11:20Z`
- Artefact: `heavy-slot-log`, 376 files (mostly stale sibling
  `drafts/*.log`/`drafts/*.json` copies; authoritative file is `slot.log`)
- `slot.log`: 33 lines, sha256
  `226b49cef08f58c887fd8abec973e0e801fbe303d8314f0c246db5e0731f387b`

## Verbatim slot header and RESULT lines

```text
kind: python
target: drafts/t9_box_search.py
args: --stage A-int
head: 1e3aa30e100a49f049173d011447b3ff87ef48b6
RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all
RESULT t9_d1 stage=A-int scanned=2000001 survivors=1 target_hits=0 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED cond_hash=2e91be995e2beee6 elapsed=0.6s rate=3153150/s exact=1
elapsed_seconds: 1
EXIT:0
```

Timed command from `slot.log`:

```text
timeout 3600 python3 -u drafts/t9_box_search.py --stage A-int
```

Peak RSS 23,700 kB; wall clock 0.92s; exit status 0.

## Acceptance check

PASS for stage A-int, conjunctively:

- `EXIT:0` present in artefact `slot.log`.
- Production `RESULT t9_d1` present (not self-test, not workflow
  conclusion alone).
- `status=EXHAUSTED`.
- `scanned=2000001`, equal to the A-int box count
  (y in [-10^6, 10^6]).
- `survivors=1`, `target_hits=0`, `offtarget_hits=0`, `exact=1`.
- `cond_hash=2e91be995e2beee6` matches the calibration line in the
  same slot.

## Survivor

The single survivor is not directly readable from the artefact:
neither `t9_box_A-int_survivors.jsonl` nor a checkpoint file is in
the artefact bundle (see friction). Its identity is nevertheless
forced by the counts plus the script at this head: y=0 is a known
point giving a survivor labelled `KNOWN_D0` (counted in neither
target nor off-target), and the total survivor count is 1. So the
sole survivor is the known D0 point at y=0; there is no other
integer y in [-10^6, 10^6] with 4*f9(y)+1 a square, and in
particular no target (T1/T2) or off-target enlarged-Gamma D1
candidate from stage A-int. This identity is a deduction from
counts + script, not an artefact-verbatim record — quote it as such.

## Ceiling

Labels whole: t9 remains GRH-conditional (`GRH=1` in RESULT),
`s=4`, `cond1=0` genuine, `delta_class <= 2` open. Stage A-int
exhaustion is not `NONE-EXIST` for D1: stage B (u-polynomial box)
is a separate run, and D1 outside both boxes is untouched. This
closes no curve and no leaf; nothing uploadable.

## Friction footer

- Trouble: survivor JSONL and checkpoint did not reach the
  artefact. The workflow copies `drafts/*.log` + `drafts/*.json`,
  which misses `.jsonl`; and the A-int checkpoint write sits inside
  the survivor branch gated on `scanned % 200000 == 0`, so no
  checkpoint was written either. Survivor identity had to be
  deduced instead of read.
- Rule: dispatch acceptance bundles must include survivor records
  in an uploaded file — either extend the workflow copy glob to
  `drafts/*.jsonl` or print survivor records into `slot.log`; and
  checkpoint writes belong in the scan loop / at stage end, not
  inside the survivor branch.
- Measure: next t9 box artefact (stage B) contains the survivor
  JSONL or survivor lines in `slot.log` verbatim, so identity is
  read, not deduced.
