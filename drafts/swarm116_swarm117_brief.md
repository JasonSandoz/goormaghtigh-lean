# swarm117 brief — from swarm116 survivors only

2026-12-21 ~15:44 PST. Audit/brief only by author: no execution,
git, Lean, or GHA in this lane; this note is the only write.
Scope is exactly the four surviving items named below — deg17
pilot, C19 (16,8) c0>0, t12 P1, main apply steps. Nothing else
is queued here; no other producer territory, rank, or deferred
remainder from earlier queues carries over into swarm117.
H2 OPEN, closes=0, delta_paid=0, GRH labels whole throughout.
Caps frozen everywhere below; any cap raise, same-shape retry
after a job-kill truncation, contested t18 promotion, or
prec/guard raise is a Jason decision, not a lane decision.

Sources (survivors only): `drafts/swarm116_c19_queue_recheck.md`
(reranked survivors), `drafts/swarm116_deg17_pilot_plan.md` +
`drafts/swarm116_c19_deg17_split_spec.md`,
`drafts/swarm116_t12_P1_script_spec.md`,
`drafts/swarm116_main_apply_order.md` **as amended by**
`drafts/swarm116_apply_order_amendments.md` (amendments govern
where they differ; the unamended step text is superseded and
must not be executed), `drafts/swarm116_territory_grep_rule.md`.

## Territory-grep stamps (mandatory, per territory rule)

```text
checked_against=drafts/** (*.py docstrings/headers + *.md + *.log + *.txt + *.json + *.gp)
as_of=2026-12-21T15:44-08:00
dispatcher_must_regrep_at_launch=1  stamp_expires=launch|next_swarm|newer_drafts_hit
```

A stamp is a dated claim, not a permanent fact. The dispatcher
re-runs the grep for an item's key at launch (all surfaces,
`.py` docstrings included, spelling variants + exact counts);
if a banked RESULT for the exact piece appears, the lane does
not launch and the slot goes to the next stamped-live item.
`deferred_*` wording in a sibling script is never evidence of
liveness. When a lane lands, RESULT+EXIT go into the script
header/docstring or a named note before the swarm closes.

```text
rank=1 key="C19 monic deg17 w7 |3|-present pilot cells15,23 both halves counts=27035008,31135104 box=2110524416"
  verdict=live grep_hits=none_for_abs3_counts;adjacent_distinct=drafts/swarm112_crack43_cell1.md:13-14(deg17_w7_abs2),drafts/crack52.py:72(deg17_w5_6_abs3)
  banked=none checked_as_of=2026-12-21T15:44-08:00 regrep_at_launch=1
rank=2 key="C19 monic deg16 w8 |2|-present c0_pos pieces c0_eq_pos1 count=104607360 + c0_eq_pos2 count=105431040 half=210038400"
  verdict=live grep_hits=drafts/crack60.py:64-71(complement c0_eq_neg2 banked,deferred lists pos pieces),drafts/crack73.py:15-16(c0>0 deferred,not killed)
  banked=none checked_as_of=2026-12-21T15:44-08:00 regrep_at_launch=1
rank=2a key="C19 monic deg16 w8 |2|-present c0_eq_neg1 count=104607360"
  verdict=unquotable grep_hits=drafts/crack73.py:2,15-16(header:timeout124_serial,Pool4_rerun,no_RESULT/EXIT_on_disk)
  banked=none checked_as_of=2026-12-21T15:44-08:00 regrep_at_launch=1
rank=3 key="t12 monic ternary deg6..11 c0_nonzero count=176904"
  verdict=live grep_hits=planning_only=drafts/swarm116_t12_P1_script_spec.md:1,48,71(script_absent_on_disk),drafts/swarm116_t12_Planes_spec.md:77
  banked=none checked_as_of=2026-12-21T15:44-08:00 regrep_at_launch=1
```

Counts reconcile: deg17 box 36 cells / 72 half-lanes,
20 endpoint cells × 62,270,208 + 16 interior × 54,070,016 =
2,110,524,416; pilot per-half 27,035,008 (interior) /
31,135,104 (endpoint). (16,8) pieces 105,431,040 +
104,607,360 + 104,607,360 + 105,431,040 = 420,076,800,
sign halves 210,038,400 each. t12 P1 486+1,458+4,374+
13,122+39,366+118,098 = 176,904.

## Lane plan (disjoint scopes; dependencies explicit)

Phase 0 runs in parallel (main-held steps are main's alone;
producer script-writers do not execute searches). Phase 1
producer runs launch only after their script is reviewed,
the launch-time re-grep is recorded, and — for the pilot —
representative contention is in place. One note per lane,
RESULT+EXIT quoted verbatim, friction footer in every report.

### Lane M — main apply steps 0–6 (main only, serial)

Execute `swarm116_apply_order_amendments.md` steps 0–6
verbatim (it pastes over original steps 0–9); do not execute
any superseded original text. In particular:

- Step 0: fetch, confirm remote head (expect `850d7101…`;
  STOP/re-pin every quoted sha if moved), seed the dispatch
  ledger (run id, kind, target, head, caps, all inputs incl.
  oai) from per-run inspection — `gh run list` alone does not
  dedupe. Running/queued same kind+target = wait, never
  re-dispatch. Always `--ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2`; bank slot.log
  (+ oai.log when oai=true) verbatim same turn, failures too,
  with dispatch inputs recorded beside each log.
- Step 1 (∥, at `850d7101…`, no commit): Q2 lean
  `h2_spectral_bridge_full.lean` 3600/180 oai=true — accept
  target EXIT:0 in slot.log + **6× OAI EXIT:0 + 7 sha256 OK +
  oai_rev pin in oai.log** (7× OAI is unsatisfiable), bank
  both logs, check slot.log head explicitly. Q3/U4 phi split
  12 targets 600/30 oai=false, cheap-first (common, row2,
  row3, row6, row9, row0, row1, row7, row8, row5, row4,
  assembly last), dispatched in waves or recorded as
  dispatch-order only; bind run id → target in the ledger
  before downloading same-named artifacts; assembly-only only
  if external common+row0–row9 green artefacts are folded
  first; never the un-split shape. Ceiling: t10 φ finite
  layer; 12/12 then owes axioms scratch + M1–M6.
- Steps 2–4 (commits A–C, path-scoped, never `git add -A`,
  never `__pycache__`): A = `import Mathlib.Tactic.Ring` as
  new line 36 of `drafts/theory_c1_coleman.lean` only.
  B = t18 axioms scratch (copy `afa12638…` source, append
  81-print block, count=81 + name-set equality gate; ledger
  echoes exact target name — the retired 77-layer scratch
  differs by one infix and must not be dispatched).
  C = BDDF t14 verifier wrapper verbatim (sha256
  `a1c6ecf8…962e`) + patched `bddf_t14_shards.py` +
  `banked_t14_shard0/slot.log` exactly; no other shard dirs.
- Step 5 (commit D, dispatch HELD): Coleman rcases fix is
  the amended `Nat.lt_or_ge` block replacing
  `drafts/ColemanTrueAnnihilator.lean:313–315` only (swapped
  argument and branch order, boundary m=H routes to
  `checked`, 18273 → 18282 B, zero imports). The original
  option (a) is invalid and option (b) is deleted/unverified
  — neither may be used. Forward dispatch-facing sha quotes
  only, files named exactly in commit D.
- Step 6: push A–D once, record head H1, confirm `ls-remote`
  shows H1, re-run ledger dedupe, then dispatch ∥: U1 C1
  inner900/timeout_minutes=60 (reject fast EXIT:0 at
  ~0.24 s / ~492 MB; expect wall ~1 s, RSS ~1.7 GB;
  statement-only ceiling); Q1 t18 scratch 1800/60 oai=false
  (EXIT:0 + exactly 81 axiom reports, name-set equal,
  axioms ⊆ {propext, Classical.choice, Quot.sound},
  sorryAx/Lean.ofReduceBool = hard FAIL, 10 parser mutations
  REJECTED before quoting; ceiling `im_eq_pi2Gamma_enlarged`,
  GRH=1, Stage-1, q_computed=0 — never bare "t18 cond2=1");
  Q4 BDDF wrapper python 900/30 oai=false exactly once
  (branch precedence D-common/C/A/B; only A prices shards
  1..31; bank to `drafts/banked_t14_verify_shard0/slot.log`).
  Record the job-kill truncation rule before dispatch:
  truncated slot.log banked, ledger row marked job-killed,
  same-shape retry = Jason, never silent re-dispatch.
  Non-fast-forward push = STOP, rebase, re-owe dedupe.

### Lane M2 — main apply steps 7–9 (gated, after M)

- Step 7 (commit E): t8 labels — paste
  `swarm110_coleman_labels_draft.md:42–214` (not :41, the
  fence) over `gen_t8_promotion.py:150–164` with the L1
  pre-edit checked against every label referencing D0's
  centre; main math review of the 11 texts is the gate
  (`labels_missing=0` is presence-only); `py_compile`
  preflight + light re-check; paths named exactly.
  Ceiling: true_ann=0, promotions=0, t8 not closed.
- Step 7.5 (commit G, NEW): replace the `emit_fused()` stub
  at `gen_t8_promotion.py:543`, FORBIDDEN-scan scope pinned,
  commit exact paths, push, record H2, confirm `ls-remote`
  = H2, re-run ledger dedupe, pin Coleman Lean caps here.
  No step-8 dispatch before this completes.
- Step 8 (only after 7 + 7.5): fused Lean slot + separate
  interface slot at H2, own EXIT:0 each, verdicts never
  folded, interface sha = post-step-5 sha; prec=10/guard=15
  frozen; then axioms scratch + 10 mutations; docs/ceiling
  same turn. No CAS re-export authorised.
- Step 9 (commit F): enumerated paths only — banked logs
  (+ oai.log), STATUS/plan/README/OBLIGATIONS/agents.md,
  swarm116/117 notes by exact path with superseded sheets
  marked superseded; state counts from the ledger, not
  memory. Gated next steps only (assembly step 4 after Q2
  green + venue; BDDF shards 1..31 after Q4 branch A; phi
  axioms/M1–M6 after 12/12) — none of those is a swarm117
  lane until its gate banks.

### Lane D0 — deg17 pilot script (write + review, no run)

Create the crack script per `swarm116_c19_deg17_split_spec.md`
(copied from crack97.py; M,W = 17,7; argv `<cell 0..35>
<half 0|1>`, no default cell; boundary/partition asserts,
partition sum 2,110,524,416; RESULT carries cell, half,
(c0,c_top), tested, hits/raising, kill-lane flag). A second
agent reviews header constants/asserts against the spec
before any pilot lane launches. Script creation is not
coverage; nothing is killed by this lane.

### Lanes D1–D4 — deg17 pilot, 4 lanes (Phase 1)

Cells 15 (−1,+1) interior and 23 (+1,+3) endpoint, both
halves each: lanes 30, 31 (27,035,008 each) and 46, 47
(31,135,104 each). Invocation `timeout 300 python3 -u
drafts/crack<NN>.py <cell> <half>`, one lane per invocation,
cap 300s frozen. Run under representative swarm contention
(the concurrency pattern intended for the mass queue), and
record per lane: RESULT verbatim, EXIT, wall seconds,
tested, concurrent heavy-lane count, load if available.
Pilot lanes are bankable coverage (4 of the 72), never
re-run. Gates pre-registered in the pilot plan, per class
on the slower half (max, not mean): G0 validity (EXIT 0,
tested = exact lane count, asserts passed; timeout = G0
failure + automatic red); G1 green max ≤ 200s licenses
mass-queue of that class as half-lanes; G2 amber
200s < max ≤ 260s = extended pilot at reduced concurrency,
not mass-queue; G3 red max > 260s or any timeout =
quarter-split that class only (quarters of 2,002 supports;
endpoint 15,567,552, interior 13,517,504 per lane; banked
halves never re-laned); half-skew > 1.5× recorded even if
green; G4 first both-|3| corner lane (cell 0/5/30/35) after
a green endpoint pilot runs monitored, amber/red pauses
the corner sub-class only. Green timing alone does not
license mass-queue without the gate read; any raising hit
pauses that class's queue pending exact verification
(u | v²−f₁₉, coords, ramified class). Ceiling: C19 span
5/6, missing c5+c6=1, isoUsed=1, delta_paid=0, closes=0,
GRH whole; a hit still owes iso + saturation + Coleman +
delta_class; hits=0 kills that (cell, half) lane only.
Mass-queue of the remaining 68 is a post-pilot decision,
not a swarm117 lane.

### Lane C0 — crack73 bookkeeping recovery (zero search)

Recover or re-bank the (16,8) c0=−1 outcome (104,607,360):
find the Pool(4) rerun RESULT/EXIT or state plainly that no
banked RESULT exists, in which case the piece stays
unquotable and any re-run is labelled as covering unquotable
territory, not new territory. Until this lands, (16,8)
c0<0 and the whole w8 |2| family kill are unquotable even
after Lane C1/C2 land. No search execution in this lane
unless main explicitly converts it to a re-run lane with a
fresh stamp.

### Lanes C1–C2 — C19 (16,8) c0>0, 2 lanes (Phase 1)

c0=+1 piece 104,607,360 and c0=+2 piece 105,431,040
(half total 210,038,400), one piece per lane, split
preferred under contention, cap 300s each frozen. Adapt
the crack60/crack73 pattern (crack36 machinery verbatim,
only the c0-value assignment filter restated; partition
asserts against the full assignment array; RESULT+EXIT
banked in the script header). Launch only on a fresh
launch-time re-grep of the rank=2 stamp. Ceiling: family-
completion value only (completes w8 |2| deg13..16 subject
to Lane C0 quotability); hits=0 kills the executed piece
only; a raising hit owes iso + saturation + Coleman +
delta_class; span 5/6, delta_paid=0, closes=0, GRH whole
either way.

### Lane T0 — t12 P1 script (write + review, no run)

Create `drafts/swarm116_t12_P1.py` exactly per
`swarm116_t12_P1_script_spec.md`: crack19 base retargeted
(TARGETS=[12], degrees 6..11, span 5/7, kerDim 7, isoUsed 0,
GRH=1), export sha256 assert
`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`
before `Slice(12)`, lexicographic c0-first enumeration
(crack19 row order rejected), screen e(c)=(c[4], c[3]^c[5]),
10 screen primes unchanged, separate reject counters,
calibration gate (8 gens e=0; Φ₇ index 485, Φ₂₄ index
5,197, both e=0; t12 batch-determinant self-test; t17
mutation norm 683 dropped, not carried over), blocked
prefix reporting, RESULT fields as spec'd. Reviewer checks
header constants against the spec before Lane T1 launches.

### Lane T1 — t12 P1 run (Phase 1, after T0 review)

One lane, cap 300s frozen, 176,904 candidates, deadline
checked between blocks; `tested` counts completed blocks
only, prefix exact and resumable from last_index+1. Never
stop at the first hit: early stop only on two raising
candidates of distinct nonzero e types
((1,0),(0,1),(1,1)); one type only = span 6/7, gap 1, run
to completion/timeout. Span 7/7 is quoted only after an
independent verifier (not importing the producer coords
path) confirms both hits; if verification rejects one,
resume with the surviving type banked. A complete null
(calibration passed, raising all zero) kills exactly the
P1 cell — ternary deg 6–11 at t12 — nothing else. Ceiling:
enlarged-Γ cond2 vacuity / S1b retirement only; closes
neither t12 nor H2; delta_paid=0, GRH=1.

## Sequencing summary

Phase 0 ∥: Lane M (main), D0, C0, T0, plus M2 step-7 label
review prep (read-only until M banks). Phase 1 (each on
fresh launch stamp + script review): D1–D4 under
representative contention, C1–C2, T1 — schedule so pilot
contention is representative and recorded, not idle.
M2 steps 7–9 proceed on their own gates (7.5 push/H2
before any step-8 dispatch) independent of producer lanes.
No lane re-dispatches a running/queued same kind+target,
re-runs a banked piece, or raises a cap; blockers are
reported same turn with the replacement lane named.

RESULT swarm116_swarm117_brief audit_only=1 executed=0 survivors_only=deg17_pilot4of72,(16,8)c0pos_210038400_2lanes_plus_crack73_unquotable,t12_P1_176904,main_apply_steps0_9_amended stamps=4_regrep_at_launch caps_frozen=1 jason_flags=cap_raises,jobkill_retry,contested_t18_promotion,prec_guard_raise delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the main apply order exists in two versions
  (original + amendments) whose step text conflicts in
  load-bearing places (rcases lemma, Q2 OAI count, C1 cap,
  label paste range, missing push step); the brief had to
  cite the amended text as governing and name the original
  as superseded rather than merging prose. Producer
  survivors likewise only became visible after a queue
  recheck struck stale ranks — territory stamps above are
  the guard against re-importing that staleness.
- Guessed: lane labels/phase split and the D0/T0
  write-then-review separation are brief design, not source
  text; all counts, gates, caps, shas, and ceilings are
  taken from the cited survivor notes, and territory
  verdicts from this lane's read-only grep at the stamp
  time. No outcome of any lane is predicted.
- Rule that would help: every swarm brief carries the
  territory stamp header + per-item stamps verbatim (per
  `swarm116_territory_grep_rule.md` §4) and names which
  version of any amended order governs; measure = zero
  dead/unquotable pieces dispatched as live and zero
  superseded step text executed in swarm117.
