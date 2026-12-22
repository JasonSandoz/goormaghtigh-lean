# swarm118 lane3 — C19 gap: single next executable probe

Sources: `drafts/swarm117_c19_gap.md`,
`drafts/swarm117_c19_fixes3.md` +
`drafts/swarm117_c19_fixes3_review.md` (apply-ready
A1–A5+B1–B5+C1/C2), `drafts/swarm117_c19_pilot_spec.md`.
Ceilings whole: span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0. Cap frozen,
no raise. This note is the only write; nothing executed.

## Verdict: one executable probe — crack73 rerun (R1)

The higher-ranked deg17 pilot is **not yet executable**:
`drafts/crack102.py` (and crack103/104 for (16,8) c0>0) do
not exist on disk (checked this lane), and the pilot spec
requires script creation + second-agent header review +
applying A1–A5+B1–B5+C1/C2 before any run. That is a
construction lane, not a probe. The only C19 piece that can
run today unedited is the unquotable crack73 piece — also
the only executed-but-unbanked piece that could hide a
raising hit (gap note blocker 1).

## Exact probe (1 lane, exclusive low-contention slot only)

```bash
cd ~/workspace/goormaghtigh-lean
timeout 300 python3 -u drafts/crack73.py
```

- Territory: C19 (16,8) |2| c0=-1, tested exactly
  104,607,360; script unedited, no argv, Pool(4) in-script.
- Slot condition is part of the probe: exclusive /
  low-contention only, never beside pilot lanes or other
  Pool(4) pieces (contention is what timed the serial run
  out at 124). If no exclusive slot exists, **defer** —
  a contended start banks nothing. That deferral is the
  only blocked state; no Jason decision is owed.
- Pre-launch re-grep (mandatory): confirm no banked
  `RESULT crack73` + EXIT for tested=104607360 has landed
  since this note; if one has, do not launch.

## Acceptance / banking (same turn)

- Quotable iff EXIT:0, tested=104,607,360 exact, and full
  RESULT+EXIT banked into the crack73 header same turn
  (header currently says "see runtime output" — that is
  why it is unquotable).
- raising_hits>=1 (hit with c5+c6=1): span 6/6 in the
  computed kernel only; still owes iso discharge (s in
  {5,6}, kerDimUpper=7), saturation, Coleman fusion,
  delta_class. Does not close C19 or H2.
- raising_hits=0: kills the c0=-1 piece only; with crack60
  (c0=-2, hits=0, EXIT:0) the c0<0 half of (16,8)
  (210,038,400) becomes quotable-dead. Says nothing about
  c0>0 (210,038,400, crack103/104 uncreated), deg17/18,
  w>=9, |c|>=3.
- timeout 124: banks nothing, cap does **not** raise;
  split fallback (pos 0..3217 / 3218..6434, sequential)
  is a separate later lane per rerun card, not part of
  this probe.

## After this probe (not authorised here)

deg17 w7|3| pilot P1–P4 (cells 15/23 halves,
27,035,008x2 + 31,135,104x2, `timeout 300` each,
pilot-parallel under representative contention) once
crack102.py is created, header-reviewed, and
A1–A5+B1–B5+C1/C2 applied; then (16,8) c0>0. deg18
(3,261,719,552) stays gated behind pilot + explicit
mass-queue decision.

RESULT swarm118_c19_next probe=crack73_rerun_R1 cmd="timeout 300 python3 -u drafts/crack73.py" slot=exclusive_lowcontention_only_else_defer tested=104607360 cap300_frozen_no_raise pilot_blocked=crack102_103_104_not_on_disk_plus_header_review_plus_apply_A_B_C fixes3=apply_ready_not_applied quotable_iff=EXIT0+tested_exact+RESULT_banked_header_same_turn span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 executed=0 EXIT:0

## Friction footer

- Slowed by: "next step" lists rank territory, not
  executability — the top-ranked pilot's scripts don't
  exist, so the executable answer is rank 3. Had to check
  disk, not just the queue notes.
- Guessed: exclusive-slot availability unknown from here;
  deferral condition stated instead of assumed.
- Rule that would help: every queue note should mark each
  item script-on-disk vs script-owed; only the former is
  dispatchable as a probe.
