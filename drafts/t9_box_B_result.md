# t9 box stage B artefact 50854715969 — extraction

Date extracted: 2026-12-21. Scope: artefact inspection only; no git/Lean/heavy CAS.

## Run identity

- GitHub Actions run: `50854715969`
- Workflow: `heavy-slot`, conclusion `success`, status `completed`
- Head: `1e3aa30e100a49f049173d011447b3ff87ef48b6`
- Created: `2026-12-21T17:10:44Z`; updated: `2026-12-21T17:12:11Z`
- Artefact: `heavy-slot-log` (id `17460912497`, 5,732,627 bytes),
  377 files (mostly stale sibling `drafts/*.log`/`drafts/*.json`
  copies; authoritative file is `slot.log`)
- `slot.log`: sha256
  `7da50a2d55abc81063d06833db755f49cc3a3bd6c8251b7f1f5ca2ec869c7a5b`

## Verbatim slot header and RESULT lines

```text
kind: python
target: drafts/t9_box_search.py
args: --stage B
head: 1e3aa30e100a49f049173d011447b3ff87ef48b6
RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all
RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED cond_hash=2e91be995e2beee6 elapsed=10.4s rate=593425/s exact=1
elapsed_seconds: 11
EXIT:0
```

Timed command from `slot.log`:

```text
timeout 3600 python3 -u drafts/t9_box_search.py --stage B
```

Peak RSS 23,576 kB; wall clock 10.61s; exit status 0.

## Acceptance check

PASS for the stage-B RESULT, conjunctively:

- `EXIT:0` present in artefact `slot.log`.
- Production `RESULT t9_d1` present (not self-test, not workflow
  conclusion alone), with explicit `args: --stage B`.
- `status=EXHAUSTED`.
- `scanned=6161972`, equal to the B box count
  (B1 6,558 + B2 390,620 + B3 5,764,794).
- `survivors=2`, `target_hits=2`, `offtarget_hits=0`, `exact=1`:
  both sieve survivors were exact-verified in-slot
  (`t9_exact_verifier`: Mumford identity + delta coords + exact
  square certificate) and labelled target, i.e. coords in
  {T1=(1,0,1,1), T2=(0,0,1,0)} per the script at this head.
  Which target each hit, and the survivor polynomials `u`, are
  NOT in the artefact (see below) — do not quote them.
- `cond_hash=2e91be995e2beee6` matches the calibration line in the
  same slot; calibration gate D0/y^2 passed before the box opened.

FAIL for bundle completeness: survivor records did not reach the
artefact (see friction). The RESULT counts are artefact-verbatim;
survivor identities are not recoverable from this bundle.

## Checkpoint

`t9_box_B_checkpoint.json` is present in the artefact
(sha256 `a0f0581e1b1f6b09513f5073c94e36f82c2e8ea7479c902fbc9f8e34a54bc792`):

```json
{"stage": "B3", "scanned": 5764794, "survivors": 1, "ts": 1797873127.4377742, "deg_done": 8}
```

The checkpoint is overwritten per substage with per-substage
counts, so this is the final B3 state only: B3 scanned its full
5,764,794 with 1 survivor. Combined with the total
`survivors=2`, B1+B2 together produced the other 1 survivor.
No per-substage target split is recorded.

## Survivors

- `t9_box_B_survivors.jsonl` is absent from the artefact: the
  workflow copies `drafts/*.log` + `drafts/*.json`, which misses
  `.jsonl` (same failure as stage A-int, run 50854709033).
- Therefore `u`, `v`, coords, label (T1 vs T2), ambient vector,
  and sieve mask for the 2 target hits cannot be read from this
  run. Recovery requires a rerun (10.4s slot) with survivor
  records printed into `slot.log` or the copy glob extended to
  `drafts/*.jsonl`, then exact re-verification of the recovered
  records before any enlarged-Gamma claim is quoted.
- Script records carry `saturation: UNKNOWN` by construction;
  even after recovery, a verified D1 alone closes nothing.

## Ceiling

Labels whole: t9 remains GRH-conditional (`GRH=1` in RESULT),
`s=4`, `cond1=0` genuine (unchanged by this run until survivor
records are recovered and the enlarged-Gamma post-hit coset /
cond2 work is done), `delta_class <= 2` open. Target hits in
the B box are not yet a cond1 repair, not a cond2 result, and
close no curve and no leaf; nothing uploadable. Box exhaustion
outside the hits is evidence only, never `NONE-EXIST`.

## Friction footer

- Trouble: second consecutive t9 box artefact missing the
  survivor JSONL (`.jsonl` not in workflow copy glob), and this
  time the missing records are the whole point of the run:
  2 exact target hits whose identities cannot be quoted.
  Checkpoint present but overwritten per substage, so it cannot
  substitute for survivor records or give a B1/B2/B3 target split.
- Rule: before any rerun, print survivor records into `slot.log`
  (authoritative, always uploaded) and/or extend the workflow
  copy glob to `drafts/*.jsonl`; acceptance for a hit-bearing
  box run must require survivor `u`/coords/label verbatim in the
  artefact, not counts alone. Checkpoint writes should append
  per-substage lines, not overwrite.
- Measure: next t9 artefact contains the 2 survivor records
  verbatim + exact re-verification RESULT, or a dated failure;
  0 new t9 prep sheets.
