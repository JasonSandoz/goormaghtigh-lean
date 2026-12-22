# swarm117 lane26 — apply-ready index (snapshot, HEAD acb792a)

Snapshot 2026-12-21 ~16:47 PST: 21 `drafts/swarm117_*.md` sheets
landed (lanes still landing — re-`ls drafts/swarm117_*.md` before
acting; anything newer is not indexed here). This index only;
no other edits/Lean/GHA/git. Ceilings whole: H2 OPEN,
`delta_paid=0`, `closes=0`, GRH=1 except where a sheet says
otherwise; nothing below closes a leaf by being applied.
**Governing sheet** = the one main executes from; other sheets
on the item are evidence/state and must not be executed from
where they conflict with it.

## A. Apply-ready now (main executes; no Jason decision, caps frozen)

| # | Item | Governing sheet | Exact main act | Evidence sheets |
|---|------|-----------------|----------------|-----------------|
| A1 | Q3 phi t10 12-split dispatch (banked 0/12, manifest 12/12 OK `eae67f51…`) | `swarm117_q3_repin.md` | Dispatch 12, cheap-first common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,assembly; kind=lean inner600/timeout30/oai=false, ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`; fresh dedupe in dispatch turn | `swarm117_phi_post12.md` governs only *after* 12/12 green (see C1) |
| A2 | Q1 t18 enlarged 81-file scratch + slot | `swarm117_q1_t18_repin.md` (dispatch/commit), `swarm117_q1_scratch_check.md` (build recipe) | Build scratch by cp+sed lines 93–173 (predicted 1,161,963 B / 6,049 lines, sha `badac5ae…`), commit **scratch only** (~1.16 MB; source+harness already committed in acb792a), dispatch lean 1800/60 oai=false | — |
| A3 | Q2 assembly 8-field bridge slot | `swarm117_q2_repin.md` (dispatch), `swarm117_q2_truncation_amended.md` (rule text) | Paste amended truncation rule P1–P7 (head filled acb792a, run_id placeholder only), fresh head/dedupe/sha re-check, dispatch lean 3600/180 oai=true args/env empty; no commit owed | — |
| A4 | t14 shard0 verifier slot | `swarm117_t14_main_sequence.md` (sequence), `swarm117_t14_wrapper_check.md` (extract) | Extract wrapper verbatim from swarm116 spec fence (16 lines/544 B, sha `a1c6ecf8…`), commit wrapper + `banked_t14_shard0/slot.log`, push, verify remote, dedupe, exactly 1 dispatch kind=python cap900/min30/oai=false; bank per branch A–D | `swarm117_delta_next.md` (why: expected 32/32, verifier 0) |
| A5 | C19 pilot, 7 lanes (span 5/6, missing c5+c6=1) | `swarm117_c19_pilot_spec.md` | Launch deg17 w7\|3\| pilot 4 + (16,8)\|2\| c0>0 2 + crack73 rerun 1, cap 300 s/lane frozen, §0 re-grep + script-number claim at launch, pilot-parallel then R1/C1/C2 sequential-exclusive | `swarm117_c19_gap.md` (verdict: no closing generator in artefacts; dead list) |
| A6 | Delta next bounded slots t15/t16/t17 | `swarm117_delta_next.md` | In its order/priority: t15 1 envelope cap900 checkpoint-first; t16 1 envelope cap900 low-priority; t17 at most 1 slope cap900. t18/C19 deferred behind t17/last — **not** apply-ready | A4 is t14's item, extracted from this sheet |

## B. Blocked on main (decision/adoption owed; text ready)

| # | Item | Governing sheet | Decision owed | Then |
|---|------|-----------------|---------------|------|
| B1 | Poitou P1–P6 ratification | `swarm117_poitou_ratify_draft.md` (paste-ready recommended line + per-token overrides) | Main pastes ONE line verbatim into STATUS + lane-2 brief, or overrides tokens; journal A visual read pp.1188–1197 vs B waiver (main's, **not Jason's**); Prop-vs-data shape | Lane 2 `PoitouLinkage.lean` statement-only unblocks; journal fetch A parallel. `swarm117_poitou_lemma.md` governs lemma identity (M1 `P ≤ A`, WEAK only); `swarm117_poitou_fetch_list.md` governs fetch list (Miller/Hughes already CLOSED — do not re-fetch) |
| B2 | Coleman t8 labels (11) | `swarm117_coleman_labels.md` | Per-label adopt/edit decisions (§2 table; edit-both-or-neither partner pairs), adopt into `gen_t8_promotion.py:150-164`, record adoption. Until then `labels_missing=11`, quoting texts without "proposal" is a misquote | `swarm117_coleman_obligations.md` governs the OBLIGATIONS rows (§12/87–97 proposed) pasted in the same adoption edit |
| B3 | t12 P1–P4 two-hit dispatch (span 5/7, gap 2) | `swarm117_t12_dispatch_spec.md` (queue/caps/acceptance), `swarm117_t12_pins_gap.md` (pins (a)–(c), span verdict) | Main ratifies segment-only items R1–R6 and folds C0–C8/M1–M5/pins (a)–(c) pre-dispatch | Dispatch queue P1,P2,P3a,P3bneg,P3bpos,P4a–d at cap 300 s/slot; P5 not dispatched |

## C. Blocked on event / Jason

| # | Item | Governing sheet | Blocker |
|---|------|-----------------|---------|
| C1 | Phi t10 banking/axioms/M1–M6 | `swarm117_phi_post12.md` | Event: A1's 12/12 EXIT:0 banked. Stale `phi_axioms_scratch.lean` must not be dispatched; M3/M5 pin recheck owed at that time |
| C2 | t17 Route B iso discharge (span 5/5 computed kernel, isoUsed=2, quote kerDimUpper=7) | `swarm117_t17_routeb_spec.md` (dispatch), `swarm117_t17_gap.md` (state) | **Jason/main: exact-test cap 120 → 400 for this one slot** (defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` do not name it). Spec authorises nothing until approved |
| C3 | Cap/B0 raises, retries | per-item sheet above | Jason: any B0 raise / re-shard / cap>900 (delta), Q1/Q2/Q3 cap raise or same-shape retry on OOM/timeout/truncation, C19 mass-queue after A5 pilot timing, t12 P5 |
| C4 | Downstream, not in any sheet's gift | — | Jason: Tier-1 named-theory fields as LTS basis, Poitou step 10i vs 10ii, R3 (held) |

## D. Closed / dead — no action, do not re-queue

- `swarm117_moonshot1.md` — square sieve/delta-method: **KILLED**
  (exponent gap 2.0 at t=3, grows with t). Zero progress; do not staff.
- Stale premises corrected by swarm117, never quote the old form:
  t17 span 4/5 (now 5/5 computed kernel, iso-gated — C2);
  t12 span 6/7 (rejected, 5/7 — B3); Poitou Miller/Hughes owed
  (closed swarm109/110 — B1); Q1 "commit source+harness+scratch"
  (scratch only — A2); C19 crack30 raising hits (t17 only, C19
  hits=0 — A5).

## Sheet census (21 landed at snapshot)

Apply-ready governing: q3_repin, q1_t18_repin, q1_scratch_check,
q2_repin, q2_truncation_amended, t14_main_sequence,
t14_wrapper_check, c19_pilot_spec, delta_next.
Blocked-main governing: poitou_ratify_draft, poitou_lemma,
poitou_fetch_list, coleman_labels, coleman_obligations,
t12_dispatch_spec, t12_pins_gap.
Blocked-event/Jason: phi_post12, t17_routeb_spec.
State/evidence only: c19_gap, t17_gap. Dead: moonshot1.

RESULT swarm117_apply_ready_index sheets=21 head=acb792a apply_ready=A1_q3_phi12,A2_q1_t18_scratch,A3_q2_bridge,A4_t14_shard0,A5_c19_pilot7,A6_delta_t15t16t17 blocked_main=B1_poitou_ratify,B2_coleman_labels11,B3_t12_R1R6 blocked_event=C1_phi_post12 blocked_jason=C2_t17_cap120to400,cap_B0_retry_massqueue_P5_R3 dead=moonshot1 delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: 21 sheets landed inside ~5 minutes and one
  (poitou_ratify_draft) arrived mid-index, so any index is stale
  on arrival; also several items have two governing sheets split
  by phase (build vs dispatch, queue vs pins, rule vs slot),
  which a one-sheet-per-item table would misstate. Rule: index
  sheets carry a snapshot timestamp + sheet count and name
  governing sheet per phase; main re-lists before acting.
  Measure: zero dispatches executed from a superseded sheet.
- Guessed: A3 classed apply-ready (paste exact draft text =
  routine) vs B3 blocked-main (R1–R6 = judgement ratification);
  if main treats truncation-rule adoption as a decision, A3
  moves to B. Measured: every sheet's title/RESULT/decision
  sections read this lane. Not verified: sheet-internal claims
  (shas, counts, caps) — transcribed, not re-derived.
