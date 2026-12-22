# swarm125 crack102 queue — next 8 lanes after P1–P4 kills

Audit/queue only: nothing run here, no Lean/GHA/git.
Ceiling unchanged: C19 span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1.
H2 open. Cap `timeout 300`/lane frozen, no raise.

## Audited state (swarm119/121 queue + swarm124 P1–P4)

Box: C19 deg17 w7 |3|-present, 72 half-lanes,
2,110,524,416 (`swarm121_c19_gap1_next.md`,
`swarm119_c19_crack102_construction.md` B3 canonical queue;
script `drafts/crack102.py`, review PASS swarm123).
Banked kills, piece-only (logs + `swarm124_crack102_p{1..4}.md`):

| lane | cell (c0,c_top) | half | tested | hits/raising | EXIT/elapsed |
|---|---|---|---|---|---|
| P1 | 15 (-1,+1) int | half0 | 27,035,008 | 0/0 | 0 / 95.3s |
| P2 | 15 (-1,+1) int | half1 | 27,035,008 | 0/0 | 0 / 84.8s |
| P3 | 23 (+1,+3) end | half0 | 31,135,104 | 0/0 | 0 / 89.1s |
| P4 | 23 (+1,+3) end | half1 | 31,135,104 | 0/0 | 0 / 94.4s |

Pilot tested 116,340,224; remaining 68 half-lanes /
1,994,184,192, deferred ≠ killed. Cells 15 and 23 are
dead whole (both halves); deg17/w7|3| are not.

**Timing licence NOT established.** Walls are green-shaped
(interior max 95.3s, skew 1.124; endpoint max 94.4s, skew
1.059; both ≤200s, skew ≤1.5), and log mtimes minus elapsed
imply starts within ~11s — but no launcher log is on disk
and no P1–P4 note records exactly-4-concurrent / 15s window
/ no-other-heavy (P3 explicitly claims no licence). Per
swarm119 A2+B4 missing log = inconclusive, never assumed
valid; per swarm117/121 green alone does not license the
mass queue anyway (explicit mass-queue decision owed).
Also `drafts/crack102.py` header still reads
`RESULT/EXIT: PENDING` — header banking of P1–P4 is owed
before next launch (B2 same-turn rule, already breached;
md+log banking is what makes the kills quotable here).

## Next 8 lanes, exact, in queue order

B3 canonical order applied per class (ascending cell,
half0 before half1, skip banked 15/23, corners
{0,5,30,35} held out), batched 2 interior + 2 endpoint —
the only composition piloted. This recorded selection is
the pre-launch canonical record; substitution voids any
timing verdict (B3/C1).

Batch Q1–Q4 (one monitored batch, exactly 4 concurrent):

| # | cell (c0,c_top) | half | tested exact | command |
|---|---|---|---|---|
| Q1 | 7 (-2,-2) int | half0 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 7 0` |
| Q2 | 7 (-2,-2) int | half1 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 7 1` |
| Q3 | 1 (-3,-2) end | half0 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 1 0` |
| Q4 | 1 (-3,-2) end | half1 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 1 1` |

Batch Q5–Q8 (next monitored batch, exactly 4 concurrent;
only after Q1–Q4 bank + verdict below):

| # | cell (c0,c_top) | half | tested exact | command |
|---|---|---|---|---|
| Q5 | 8 (-2,-1) int | half0 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 8 0` |
| Q6 | 8 (-2,-1) int | half1 | 27,035,008 | `timeout 300 python3 -u drafts/crack102.py 8 1` |
| Q7 | 2 (-3,-1) end | half0 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 2 0` |
| Q8 | 2 (-3,-1) end | half1 | 31,135,104 | `timeout 300 python3 -u drafts/crack102.py 2 1` |

Next-8 tested total 232,680,448; if all bank raising=0,
remaining is 60 half-lanes / 1,761,503,744, span still 5/6.
Q1/Q2 and Q3/Q4 are also exactly the swarm119 B3
interior/endpoint extended pairs — no lane is wasted
whichever verdict path is taken. Corners stay held:
first G4 corner cell0 half0 is NOT in the next 8; it
enters only via a G4 monitored batch (cell0 h0 + Lc−1
next unbanked endpoint non-corner fillers) once an
endpoint licence Lc exists, pre-empting/re-recording
Q5–Q8 if dispatched then. No quarter lanes, no deg18
(3,261,719,552, gated behind pilot + mass-queue decision).

## Gates (all must hold; queue ≠ dispatch licence)

1. **Decision gate:** explicit mass-queue / re-pilot
   decision by dispatcher before Q1 launches. Q1–Q4 double
   as the valid monitored re-pilot (banked P1–P4 never
   re-run) unless a P1–P4 launcher log surfaces and is
   audited valid, in which case Q1–Q8 are plain mass-queue
   batches at licence ≤4.
2. **Pre-launch:** bank P1–P4 RESULT+EXIT into crack102.py
   header; re-grep each Q-piece by (deg17,w7,|3|,cell,half,
   exact tested) — a banked RESULT+EXIT cancels that lane,
   slot passes to next canonical lane, re-record selection.
3. **Batch validity:** exactly 4 concurrent crack102
   half-lanes, starts within 15s, common overlap, no other
   heavy lane (any crack*.py/Pool/PARI/Sage/Lean/timeout-300
   job) overlapping [first start, last end], launcher log
   (identity/argv/start/end/exit) kept. Invalid batch = no
   licence/verdict; bankable lanes still count; re-select
   next canonical batch (C1).
4. **Bankable iff** EXIT:0 + RESULT present + tested exact
   per table + asserts pass + RESULT+EXIT banked same turn
   (header + lane note + log). raising_hits=0 kills exactly
   that (cell,half). raising_hits≥1: stop queue, candidate
   only, independent re-verify (coords, u|v²−f₁₉, rank 6)
   before any span claim; ceiling unmoved in producing lane.
5. **Timing verdict per class on slower half:** max ≤200s
   and skew ≤1.5 ⇒ green, licence ≤4 for that class;
   skew >1.5 with max ≤200 ⇒ downgrade to amber;
   200<max≤260 ⇒ amber, exactly one extended round (next 2
   unbanked lanes of class at exactly 2 concurrent, same
   boundaries; extended ≤200 green ≤2 only, extended
   (200,260] persistent amber = red); max >260 or timeout
   124 ⇒ red immediately, quarter-split that class
   (timed-out half h → q(2h)+q(2h+1), partial discarded,
   quarter >260/timeout terminal, no eighth-split/cap raise).
   Wrong tested/assert fail = machinery bug: stop class,
   diagnose, re-lane same piece; never a kill, no
   quarter-split to mask it.

RESULT swarm125_crack102_queue banked_kills=cell15_both_halves_27035008x2,cell23_both_halves_31135104x2_hits0_raising0_EXIT0 pilot_tested=116340224 remaining=68lanes_1994184192 timing_licence=inconclusive_no_launcher_log_header_PENDING_owed next8=Q1_7h0,Q2_7h1,Q3_1h0,Q4_1h1,Q5_8h0,Q6_8h1,Q7_2h0,Q8_2h1 tested_each=27035008_int_31135104_end next8_total=232680448 corners_held_G4_gated quarters=0 deg18_gated cap=timeout300_frozen_no_raise span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 executed=0 EXIT:0

## Friction footer
- Slowed by: P1–P4 notes bank kills but omit every
  batch-validity field (concurrency/window/launcher log),
  and crack102.py header is still PENDING — licence audit
  had to reconstruct starts from log mtimes, which the
  rules correctly refuse to count.
- Guessed: 2+2 interior/endpoint batching (B3 queues are
  per-class; no source interleaves them) — recorded above
  as the canonical selection so it is checkable, not silent.
- Rule that would help: run-lane notes must include
  launcher-log path + start/end + concurrent-heavy count,
  or state `licence_evidence=none` in the RESULT line.
