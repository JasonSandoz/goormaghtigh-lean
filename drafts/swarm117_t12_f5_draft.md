# swarm117 lane52 — t12 F5 recording draft (soft-vs-hard 300s; verifier slot)

Date: 2026-12-21. Draft only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Input: `drafts/swarm117_t12_dispatch_review.md` F5a/F5b,
left for main by `drafts/swarm117_t12_ratify_fixed.md` (R1–R8)
and confirmed open by `drafts/swarm117_t12_ratify_review.md`
("ratify-ready modulo F5"). Audited text:
`drafts/swarm117_t12_dispatch_spec.md` §2 (verifier spawn), §4
(caps), §6 (verifier-before-quote, two-type stop).

## Recommendation (for main to record or override)

**F5a: soft — rename, don't re-engineer.** Record 300s as a
*start-deadline*: no new block (P1–P3) / v (P4) starts at or
after 300s; the unit in flight at 300s runs to completion and
counts; elapsed and overrun are recorded in RESULT. Add one
hard backstop purely as a runaway guard (below) that grants no
extra counted work. **F5b: extra slot, same 300s, preempts
nothing** (the review's suggestion), one verifier at a time,
with the RESULT field set in §3. Exact recording text as
R9/R10 in §4, so F5 joins R1–R8 in the per-header sign-off.

## 1. F5a — what the spec actually says today

§4: "**300s hard cap per slot** … Deadline checked between
blocks (P1–P3) / between v (P4, v atomic, flushed PROGRESS per
completed v)" plus `pari_sqrt` subprocess timeout 120s (P1–P3,
exact-norm passers only). As the review notes, that is a soft
cap wearing a hard cap's name: a block/v starting at 299s
finishes whenever it finishes. Overrun size, by lane class:

- **P1–P3, screen-only block:** 8,192 u (R8). At the P2P3
  screen-rate scale (~1,100 u/s, the deleted R7 trigger's
  figure) ≈ 7–8s. Small.
- **P1–P3, block containing exact-norm passer(s):** each
  passer can burn up to the 120s `pari_sqrt` timeout. The
  spec does not bound passers per block, so worst-case
  overrun is 120s × (passers in the final block) — in
  principle unbounded, in practice passers are rare and a
  PARI timeout aborts the segment incomplete anyway (§4), so
  the realistic worst case is one 120s timeout ending the
  segment, i.e. elapsed ≲ 420s + screen time.
- **P4, single v:** v is atomic; the 200,000 subset cap is
  DP-counted *before* generation, so generation work per v is
  bounded by the cap, but no per-v wall bound is pinned
  anywhere. A v starting at 299s is the least-bounded overrun
  in the dispatch. (v=0 census is the known heavy case and it
  sits at ordinal 0, i.e. at segment start, not at the
  deadline — the deadline-adjacent v are ordinary.)

Prefix safety is not at stake either way: counted work is
defined by completed blocks/v and PROGRESS (R2/R6), a
mid-block interruption contributes 0 and re-runs on resume
(R8). F5a is purely: what wall-clock may a slot occupy, and
what does a timeout-killed slot's record look like.

## 2. F5a options

- **A. Soft start-deadline (recommended).** No new block/v
  starts ≥300s; in-flight unit completes and counts; RESULT
  gains `elapsed_s` and `overrun_s = max(0, elapsed_s−300)`.
  Pros: this is the semantics every lane spec already
  implements (deadline-between-blocks is inherited wording,
  not a new ask), so recording it changes no code path, no
  denominator, no counted prefix; the in-flight block's work
  is banked instead of discarded and re-run; RESULT is
  always emitted by the slot itself (`stop=deadline` or
  similar), so merge never has to reconstruct a
  timeout-killed slot from PROGRESS alone. Cons: wall-clock
  per slot is 300s + one unit (realistically ≲420s P1–P3,
  unbounded-in-principle P4); "300s cap" in status reports
  must be quoted as start-deadline, not wall bound. Cap-freeze
  note: A does not raise any cap — it records the cap as
  already spec'd; the counted-work allowance (blocks/v
  started before 300s) is unchanged.
- **B. Hard external kill at 300s.** Wrapper/GHA kills the
  slot at 300s wall; counted prefix = last PROGRESS (R6
  hard-kill merge, already ratified for exactly this shape).
  Pros: true wall bound; slot scheduling arithmetic is exact.
  Cons: discards the in-flight block/v (up to ~8s screen,
  up to 120s PARI, or a nearly-complete P4 v) and pays it
  again on resume; no RESULT from the slot, so `stop` reason
  must be synthesised by the wrapper or merge cannot
  distinguish deadline-kill from crash (R6 says no RESULT
  field is invented — B therefore needs a wrapper-written
  kill record, a new artefact class); orphaned `pari_sqrt`
  subprocess risk on kill; and it *changes* the inherited
  semantics, so every lane header/script written to
  deadline-between-blocks needs re-checking against B.
  B buys scheduling tidiness at the price of work and a new
  record type. Not recommended.
- **C. Soft + hard backstop (recommended form of A).** A,
  plus an external kill at 300s + 150s = 450s whose only job
  is to bound a pathological in-flight unit (multi-passer
  block, stuck P4 v). Work counted is still only units
  started before 300s and completed; a backstop-killed slot
  merges from PROGRESS under R6 with wrapper kill record
  `stop=backstop_kill` (the one case B's machinery is needed,
  expected never). 150s = 120s PARI timeout + 30s grace for
  block flush/RESULT emission. If main reads any wall >300s
  as touching the frozen cap, drop the backstop and take
  pure A — the backstop grants zero additional counted work,
  it only caps occupancy, but that reading is main's to make,
  not this draft's. Either way the word "hard" must leave
  §4's 300s bullet or be attached to the backstop only.

## 3. F5b — verifier slot: options

Current text (§2): a HIT candidate in any lane "spawns an
independent verifier slot immediately (not importing the
producer coords path; t18 deg-15 precedent) without pausing
the queue", unless the §6 two-verified-types stop has fired.
§6: quote nothing until the verifier confirms; one rejected ⇒
resume queue with surviving type banked. Unpriced: cap,
priority under saturation, concurrency (several HITs),
RESULT fields, timeout semantics. Verifier work per candidate
is a single exact check (monic u, 1≤deg≤11, c0≠0, squarefree,
deg v<deg u, exact `u | v²−f12` over Q, coords in pinned
basis, `e(c)≠(0,0)`, rank cross-check) — seconds-to-minutes
scale, not a search; the cap is a guard, not a budget.

- **V1. Extra slot, immediate, preempts nothing (recommended;
  review's suggestion).** Verifier runs as a 10th slot
  alongside the 9 producer slots; if several HITs queue,
  verifiers run one at a time in HIT order (second-distinct-
  `e`-type candidate jumps the verifier queue, since it gates
  the §6 stop). Cap: same 300s start-deadline as producers
  (uniformity; expected use ≪ cap), no auto-retry — a
  verifier timeout/crash returns to main and the candidate
  stays *unverified*, never rejected-by-timeout. Pros: queue
  never pauses, no producer segment is sacrificed, quoting
  gate clears as fast as possible; consistent with approved
  parallel GHA heavy slots per kind+target (verifier is its
  own kind/target). Cons: peak concurrency 10 slots not 9 —
  if main's slot budget is a hard 9, V1 needs that exception
  recorded explicitly (this draft records it).
- **V2. Next-free-slot priority.** Verifier heads the queue
  but waits for a producer slot to finish. Pros: concurrency
  stays ≤9. Cons: "immediately / without pausing the queue"
  becomes false in the saturated case; worst case the quoting
  gate waits a full producer slot (~300s+) while producers
  keep searching cells the §6 stop may make moot — the delay
  costs more producer work than V1's extra slot. Only if 9 is
  a hard ceiling.
- **V3. Preempt lowest-priority producer.** Kill the
  last-started/lowest-priority producer (prefix preserved per
  R6, resume = fresh slot later), run verifier in its place.
  Pros: immediate, ≤9 concurrency. Cons: destroys in-flight
  block/v, costs an extra resume slot allocation, and adds
  preemption bookkeeping to every header — machinery out of
  proportion to a seconds-scale check. Not recommended.
- **V4. Inline in producer slot.** Producer verifies its own
  HIT before continuing. Rejected: violates the independence
  requirement (not importing producer coords path) that is
  the verifier's whole point (t18 deg-15 precedent).

**Verifier RESULT fields (proposed, exhaustive):** `lane=
verifier`, `candidate_ref` (producer lane + global enumeration
index, P4: global v index + shard), `u`, `v`, `coords`,
`e_type`, `deg_u`, `export_sha256`, `verdict ∈ {confirmed,
rejected, unverified_timeout, unverified_crash}`,
`reject_reason` (present iff rejected; which exact check
failed), `elapsed_s`, `GRH=1`, `delta_paid=0`, `closes=0`,
`log_asserts_ok=1`. A confirmed verdict is the only input that
lets §6 quote; rejected kills that candidate only, never the
cell; unverified is neither. Verifier emits no counters and
never merges into producer denominators.

## 4. Exact recording text (R9/R10, for main sign-off)

> - **R9 (300s is a start-deadline, F5a).** The 300s slot cap
>   is a deadline on starting work: no block (P1–P3) / v (P4)
>   starts at or after 300s elapsed; the unit in flight at
>   300s runs to completion and counts under R2/R6. RESULT
>   records `elapsed_s` and `overrun_s`. An external backstop
>   kill at 450s bounds slot occupancy only and grants no
>   additional counted work; a backstop-killed slot merges
>   from PROGRESS under R6 with wrapper record
>   `stop=backstop_kill`. `pari_sqrt` 120s and
>   `census_v0_cap=200000` unchanged.
> - **R10 (verifier slot, F5b).** Each HIT candidate spawns
>   an independent verifier as an extra slot (peak 10),
>   immediately, preempting nothing and pausing nothing;
>   verifiers run one at a time in HIT order, a
>   second-distinct-`e`-type candidate first. Cap 300s
>   start-deadline (R9), no auto-retry; timeout/crash ⇒
>   candidate unverified, returned to main, never rejected.
>   Verifier RESULT fields are exactly the §3 list of the F5
>   draft; only `verdict=confirmed` satisfies the §6
>   verifier-before-quote gate.

Consequential edits if R9/R10 recorded: §4 first bullet
"300s hard cap" → "300s start-deadline cap (R9; backstop
450s)"; §2 verifier bullet append "(R10: extra slot, peak 10,
300s, preempts nothing)"; §1 item 4 ratification range
R1–R8 → R1–R10; RESULT token append
`F5=R9_soft_start_deadline_300s_backstop450,R10_verifier_extra_slot_300s_preempts_nothing`.
With R1–R10 recorded, the ratify review's last gate closes:
dispatch-ready modulo fold/grep/C8-checklist gates only.
Nothing here moves a count, denominator, screen, subset cap,
or null wording; no cap raise is requested (R9 records the
inherited semantics, R10 prices a previously unpriced slot at
the standard cap).

RESULT swarm117_t12_f5_draft F5a_recommend=soft_start_deadline_300s_no_new_block_or_v_after_300_inflight_counts_elapsed_overrun_recorded backstop=450s_occupancy_only_120pari_plus30grace_droppable_if_main_reads_cap_strict hard_kill_300=rejected_discards_inflight_needs_wrapper_kill_record_orphan_pari_risk F5b_recommend=V1_extra_10th_slot_immediate_preempts_nothing_one_at_a_time_second_e_type_first cap=300s_same_no_autoretry timeout=unverified_never_rejected RESULT_fields=proposed_exhaustive_15 recording=R9_R10_text_supplied dispatch_ready_modulo=R1_R10_recording_plus_fold_grep_C8 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: F5's two halves live in three places (§2 spawn,
  §4 caps, §6 gate) and the overrun analysis needed the
  passer-per-block and per-v wall bounds, which no artefact
  pins — both had to be bounded from the cap structure
  (120s PARI, 200k DP-before-generation) rather than quoted.
- Guessed: judgement, flagged — backstop 450s (=120+30 grace)
  and verifier concurrency one-at-a-time with second-type
  priority are this draft's pricing, not in sources; the
  ~7–8s screen-block figure reuses the deleted R7 trigger's
  ~1,100 u/s as a scale, not a measurement. V1's peak-10
  exception is recorded explicitly because the review flagged
  saturation without stating whether 9 is a hard ceiling.
- Rule that would help: every spawned slot class in a
  dispatch spec gets cap/priority/concurrency/RESULT-fields
  at spec time, even if expected runtime is seconds — an
  unpriced slot (F5b) blocks ratification exactly as surely
  as an unpriced search lane.
