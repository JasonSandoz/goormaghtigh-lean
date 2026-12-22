# swarm122 C19 crack102 — construction only (deg17 w7|3| cell15 half0)

Construction, not coverage: nothing killed, span unchanged.
Ceilings whole: (span 5/6, c5+c6=1 missing, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1). No full box
run, no Lean/GHA/git. Cap `timeout 300` frozen, no raise.

## What was built

`drafts/crack102.py` (414 lines,
sha256 2d66b801cb0bf6a990782726c3a7f26ce7dbb754328ba6718374b7a6313f5b7a),
copied/adapted from `drafts/crack97.py` per
`drafts/swarm121_c19_gap1_next.md` (next box) and
`drafts/swarm119_c19_crack102_construction.md` checklist
(A1–A5+B1–B5+C1/C2; script-embedded items in code/header,
dispatch/banking gates in header run-conditions block).
crack33/75 machinery imported unedited; screens/scoring
unchanged (root primes 5..101 support-only, norm-QR
101..149, exact Norm+square, separability,
`crack19.reconstruct_v_exact`, own exact division
u|v²−f₁₉ per hit, scoring vs base D0+orbit+D14+crack20,
base rank 5, raising iff c5+c6=1 indices 4,5). Light only;
PARI only inside `reconstruct_v_exact`. No Magma.

Pre-construction checks: `crack102.py` absent (number
claimed, no substitution); re-grep for
(deg17,w7,|3|,cell15,half0,27,035,008) found only spec/audit
notes (swarm116/117/119/121), no banked RESULT+EXIT for the
exact piece — lane not cancelled.

## Exact box

- Territory: monic u deg17, w7, coeffs −3..3, c0≠0, |3|
  present. Whole box 8,008 supports × 263,552 =
  2,110,524,416; 36 (c0,c_top) cells,
  20×62,270,208 + 16×54,070,016 (asserted + empirical
  assignment-matrix counts all 36 cells).
- Target lane P1: cell15 (c0,c_top)=(−1,+1) interior,
  half0 = SUPPORTS[:4004] (lex supports, 4,004),
  per-support 6,752, **tested exactly 27,035,008**.
  Command once header-reviewed (second agent, swarm119 §5):
  `timeout 300 python3 -u drafts/crack102.py 15 0`
- Argv B1: exactly `<cell 0..35> <0|1|q0|q1|q2|q3>`, no
  default, reject else before enumeration. Halves 4,004 /
  quarters 2,002, disjointness/union/containment/boundary
  asserts in `check_partition()`; lane counts asserted for
  all four class×granularity combos (27,035,008 /
  31,135,104 / 13,517,504 / 15,567,552); filtered rows
  derived from executed cell (6,752 interior / 7,776
  endpoint), not crack97-hardcoded. Quarter lanes gated
  (G3-red + monitored first batch), not dispatchable by
  code existing.
- Pilot P1–P4 + deferred 68 half-lanes / 1,994,184,192
  named in header; deferred ≠ killed. Header carries
  `RESULT/EXIT: PENDING — lane not quotable until banked`,
  ceiling verbatim, RESULT template with piece echo +
  isoUsed=1/kerDimUpper=7.

## Kill criterion (pre-registered, in header)

Bankable iff EXIT:0 + tested=27,035,008 exact + RESULT+EXIT
banked into header same turn + `timeout 300` wrapper (G0).
raising_hits=0 kills exactly cell15 half0 as c5+c6=1
producer (span stays 5/6), nothing else. raising_hits≥1:
stop queue, candidate only, independent re-verification
before any span claim (6/6 computed kernel only; iso/
saturation/Coleman/delta still owed). timeout 124 banks
nothing, cap frozen, half→q0+q1 only under B1/B2/G3.
Wrong tested/assert fail = machinery bug, stop class,
never a kill, no quarter-split to mask it.

## Self-test (tiny sub-box only, full box NOT run)

- `py_compile` OK.
- Import test EXIT:0 (~1.1s): `check_partition()` pass
  (box 2,110,524,416, 8,008 supports); 10 argv rejection
  cases pass (missing/extra, cell 36/−1/015, piece
  2/Q0/q4/--quarter); target parse cell15=(−1,+1) half0
  4,004 supports, lane_count=27,035,008; tiny sub-box
  first 3 supports of half0: tested=20,256 (=3×6,752),
  root_survivors=3, row invariants (c0=−1, |3| present,
  weight 7) asserted; endpoint quarter count 15,567,552.
- Base/calibration EXIT:0 (~4.7s): `build_base(19)`
  kerDim=6 base_span=5/6 isoUsed=1 kerDimUpper=7; calib
  hits verify + survive root/norm screens.
- In-script main() self-tests (partition, known hits,
  sparse-vs-brute 20 in-piece) run before enumeration on
  the real lane; not exercised here beyond equivalents
  above, since main() would run the full 27M box.

## Next

Second-agent header review (swarm119 §5 itemised sign-off)
before any run; then P1–P4 pilot as one monitored batch
(exactly 4 concurrent, 15s window, launcher log) — or P1
alone only if dispatch explicitly re-scopes, since pilot
timing verdicts assume representative contention. This lane
launches nothing.

RESULT swarm122_c19_crack102 constructed=drafts/crack102.py lines=414 sha256=2d66b801cb0bf6a990782726c3a7f26ce7dbb754328ba6718374b7a6313f5b7a from=crack97_M17W7 supports=8008 box=2110524416 target=cell15_c0neg1_ctop1_half0 tested_exact=27035008 argv_B1=cell_piece_half_or_q0to3_no_default header=PENDING_ceiling_verbatim_kill_piece_only_RESULT_template_isoUsed1_kerDimUpper7 gates_in_header=A_B_C selftest_tiny=partition_ok_argv_rejects10_subbox3supports_tested20256_root_surv3_base_calib_ok full_box_run=0 kill=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 cap=timeout300_frozen_no_raise EXIT:0

## Friction footer

- Slowed by: swarm119 checklist splits amendments across
  script/launcher/banking/spec; had to place A/B/C gate
  text into header run-conditions without bloating code,
  and verify cfg keys (`span/ker/iso`) in crack33 before
  asserting them.
- Guessed: `deferred=` in RESULT = whole box − tested
  (checklist template doesn't define it); ramified fields
  added beyond template (extra, not missing). Tiny
  self-test via import rather than a `--selftest` flag, to
  keep B1 argv rejection absolute.
- Rule that would help: RESULT templates should define
  every field's denominator (deferred vs pilot-deferred
  1,994,184,192 are both plausible readings).
