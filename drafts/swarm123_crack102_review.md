# swarm123 crack102 — second-agent header review: PASS (run-ready)

Reviewer lane, 2026-12-22. Script `drafts/crack102.py`
414 lines, sha256
`2d66b801cb0bf6a990782726c3a7f26ce7dbb754328ba6718374b7a6313f5b7a`
(matches swarm122). Specs: `swarm121_c19_gap1_next.md`
(next box), `swarm122_c19_crack102.md` (construction),
checklist `swarm119_c19_crack102_construction.md` §1/§3/§5
(A1–A5+B1–B5+C1/C2). Full box NOT run here; no
Lean/GHA/git. Construction/review kill nothing: ceiling
(span 5/6, c5+c6=1 missing, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0, GRH=1), H2 open.

## Gates (swarm119 §5 itemised)

1. **Territory/partition — PASS.** M,W=17,7;
   SUPPORTS=combinations(range(1,17),6), 8,008;
   halves 4,004/quarters 2,002; disjointness, union,
   quarter⊂half q//2, boundary-vs-lex asserts all in
   `check_partition()`, run in main before RESULT.
   Box 2,110,524,416 = 20×62,270,208+16×54,070,016.
2. **Argv B1 — PASS.** Exactly `<cell 0..35>
   <0|1|q0|q1|q2|q3>`, no default (crack97 default
   cell0 gone), `parse_argv` first in main, before
   enumeration. Independently re-tested: 10 rejects
   (missing/extra, 36, −1, 015, piece 2/Q0/q4/
   --quarter) all SystemExit; 15 0 → cell15 (−1,+1)
   half0 4,004 supports, lane 27,035,008; 23 0 →
   31,135,104; 15 q0 → 13,517,504.
3. **Counts/asserts — PASS.** Empirical assignment-
   matrix counts all 36 cells; per-support derived
   from executed cell (6,752 interior / 7,776
   endpoint, not crack97-hardcoded); filtered rows
   assert (c0,c_top) match + |3| present; all four
   class×granularity lane counts asserted
   (27,035,008 / 31,135,104 / 13,517,504 /
   15,567,552); `seen==executed` asserted before
   RESULT; wrong tested = bug, never kill (header).
   Independently: `check_partition()` OK, tiny
   2-support sub-box tested=13,504 root_surv=3,
   py_compile OK.
4. **Screens/scoring diff vs crack97 — PASS.**
   Diff confined to header, M 16→17, halves/quarters,
   parse_argv, check_partition, supports parameter,
   in-piece sparse-vs-brute sampling, RESULT fields,
   cfg span/ker/iso asserts, rng seed. Downstream
   verbatim: root screen 5..101 support-only,
   norm-QR 101..149, exact Norm+square, separability,
   `crack19.reconstruct_v_exact`, `verify_hit` exact
   division per hit, base D0+orbit+D14+crack20,
   raising iff c5+c6=1 (indices 4,5), ramified
   classified. Imports unedited; no Magma; PARI only
   inside reconstruct_v_exact.
5. **Header/RESULT — PASS.** Ceiling verbatim incl.
   isoUsed=1/kerDimUpper=7; `RESULT/EXIT: PENDING —
   lane not quotable until banked`; pilot P1–P4 +
   deferred 68 half-lanes/1,994,184,192 exact,
   deferred≠killed; RESULT template A5.2+B1 piece
   echo complete, code emits every template field
   (+ extra ramified_square/other, harmless).
   Kill criterion pre-registered piece-only;
   raising≥1 = candidate + independent re-verify,
   ceiling unmoved in producing lane; timeout 124
   banks nothing, cap frozen.
6. **Run conditions A/B/C — PASS (abbreviated).**
   Header carries A1 timeout 300/quarter-terminal,
   A2+B4 pilot exactly 4 concurrent/15s window/
   launcher log/licences ≤4 (extended 2/≤2), A3+B2
   amber/extended-once/persistent-amber=red, A4+B5
   skew>1.5 downgrade/censored, B3 canonical queue +
   corners {0,5,30,35} held, B4 quarter/G4, C1
   invalid-batch re-select fail-closed, C2 invalid
   rows, deg18 gated. No stale A-only wording
   (no 60s, no `<quarter 0..3>`). Launcher must
   still follow swarm119 §3/§4 verbatim for validity
   criteria/heavy definition/G4 fillers — header is
   a summary, not a substitute.
7. **Pre-launch re-grep — PASS.** No banked
   RESULT+EXIT for (deg17,w7,|3|,cell15,half0,
   27,035,008) on disk; only spec/construction notes.
   Lane not cancelled. (Re-grep again at launch,
   swarm119 §4.)

Non-blocking notes: (a) boundary supports asserted
but not printed (swarm119 §1 said printed+asserted;
§5 gate requires asserted — satisfied); (b)
`deferred=` = whole box − tested (swarm122 guess,
recorded; not pilot-deferred); (c) quarter argv
exists but quarter lanes remain gated G3-red +
monitored first batch — not dispatchable now.

## Exact run command (PASS)

Pilot P1–P4 as ONE monitored batch (exactly 4
concurrent, 15s start window, launcher log, no other
heavy lane; swarm121/122 — P1 solo only if dispatch
explicitly re-scopes, timing verdict then void):

```
timeout 300 python3 -u drafts/crack102.py 15 0
timeout 300 python3 -u drafts/crack102.py 15 1
timeout 300 python3 -u drafts/crack102.py 23 0
timeout 300 python3 -u drafts/crack102.py 23 1
```

Expected tested: 27,035,008 / 27,035,008 /
31,135,104 / 31,135,104. Bankable iff EXIT:0 +
tested exact + RESULT+EXIT into header same turn.
raising_hits=0 kills exactly the executed half;
span stays 5/6. Cap `timeout 300` frozen, no raise.

RESULT swarm123_crack102_review verdict=PASS_run_ready script=drafts/crack102.py lines=414 sha256=2d66b801cb0bf6a990782726c3a7f26ce7dbb754328ba6718374b7a6313f5b7a gates=territory_partition_PASS,argv_B1_PASS,counts_asserts_PASS,screens_scoring_diff_crack97_PASS,header_RESULT_PASS,run_conditions_ABC_PASS_abbreviated,regrep_PASS independent=py_compile_ok,partition_ok,argv_rejects10,tiny2supports_tested13504_surv3 full_box_run=0 kill=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 next=pilot_P1P4_monitored_batch_timeout300_each EXIT:0

## Friction footer

- Slowed by: run-conditions header is a compressed
  summary of swarm119 §3; had to cross-check each
  A/B/C item against the full text to confirm no
  stale A-only wording survived compression.
- Guessed: boundary-printed and deferred-definition
  deviations are non-blocking (§5 gate wording +
  swarm122 disclosure); a stricter reviewer could
  demand the print before launch — one-line fix,
  would void this hash/sign-off.
- Rule that would help: construction notes should
  list known deviations from checklist wording
  explicitly (swarm122 buried deferred= in friction)
  so review is a checklist tick, not a hunt.
