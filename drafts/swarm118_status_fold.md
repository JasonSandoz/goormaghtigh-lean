# swarm118 lane10 — status fold (from swarm117 index + dispatch §H fold)

Sources only: `drafts/swarm117_apply_ready_index.md` (snapshot
2026-12-21 ~16:47 PST, HEAD `acb792a`, 21 sheets) and
`drafts/swarm117_dispatch_h_fold.md` (lane88, later; census 79).
This sheet only; no Lean/GHA/git, STATUS.md untouched.
Ceilings whole: H2 OPEN, `delta_paid=0`, `closes=0`; nothing
below closes a leaf by being applied. **No % change**: neither
source evidences a close or delta payment, so the headline
% unconditional / % LTS judgement carries unchanged.

## Apply-ready (main executes; caps frozen, no Jason decision)

- A1 Q3 phi t10 12-split dispatch (banked 0/12, manifest 12/12
  OK) — cheap-first order, kind=lean, ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, fresh dedupe.
  Governing: `swarm117_q3_repin.md`.
- A2 Q1 t18 enlarged scratch + slot — build by cp+sed, commit
  **scratch only** (~1.16 MB), dispatch lean 1800/60.
  Governing: `swarm117_q1_t18_repin.md` + `swarm117_q1_scratch_check.md`.
- A3 Q2 assembly 8-field bridge slot — paste amended truncation
  rule P1–P7, re-check head/dedupe/sha, dispatch lean 3600/180.
  Governing: `swarm117_q2_repin.md` + `swarm117_q2_truncation_amended.md`.
  (Per lane88: A3/A1/A4/A2 execute from lane54 + lane75 §A;
  §7 quotable once lane75 §C pasted.)
- A4 t14 shard0 verifier slot — extract wrapper verbatim, commit
  wrapper + banked slot.log, push/verify/dedupe, exactly 1
  dispatch kind=python cap900. Governing:
  `swarm117_t14_main_sequence.md` + `swarm117_t14_wrapper_check.md`.
- A5 C19 pilot, 7 lanes (span 5/6) — launchable **once** lane75
  §A+§B plus the fixes3 fold (lane88) are pasted; governing set
  = pilot_spec + pilot_fixes A1–A5 + fixes2 B1–B5 + fixes3
  C1/C2 (C1: invalid G4/first-quarter monitored batch issues no
  licence/no red, re-select next canonical lanes monitored;
  C2: two invalid-batch verdict rows). Cap 300 s/lane frozen;
  Action 1 cite-or-exclude re-run at launch (all ages).
- A6 delta bounded slots t15/t16/t17 (cap900 each, in index
  order) — **except** slot (i) still waits on the §7 hardening
  commit (lane88). t18/C19 delta deferred, not apply-ready.

## Blocked on main (text ready, adoption owed)

- B1 Poitou P1–P6 ratification: paste one recommended line
  verbatim or override tokens; journal A-vs-B read is main's,
  not Jason's. Miller/Hughes already closed — do not re-fetch.
- B2 Coleman t8 labels: 11 per-label adopt/edit decisions
  (partner pairs edit-both-or-neither); until adopted,
  `labels_missing=11` and texts are proposals only.
- B3 t12 P1–P4 two-hit dispatch (span 5/7, gap 2): ratify
  R1–R6, fold C0–C8/M1–M5/pins (a)–(c); P5 not dispatched.

## Blocked on event / Jason

- C1 phi t10 banking/axioms/M1–M6: waits on A1 reaching
  12/12 EXIT:0 banked; stale `phi_axioms_scratch.lean` must
  not be dispatched.
- C2 t17 Route B iso discharge (span 5/5 computed kernel):
  Jason/main decision owed — exact-test cap 120 → 400 for
  that one slot; spec authorises nothing until approved.
- C3 Jason: any cap/B0 raise, same-shape retry, C19
  mass-queue after A5 pilot timing, t12 P5.
- C4 Jason: Tier-1 named-theory fields as LTS basis, Poitou
  step 10i vs 10ii, R3 (held).

## Dead / stale — do not re-queue or quote

- Moonshot1 square sieve/delta-method: KILLED.
- Superseded premises: t17 span 4/5 (now 5/5, iso-gated);
  t12 span 6/7 (rejected, 5/7); Q1 "commit source+harness+
  scratch" (scratch only); C19 crack30 raising hits (hits=0).

## Cited results

- Index: `RESULT swarm117_apply_ready_index sheets=21
  head=acb792a apply_ready=A1..A6 blocked_main=B1..B3
  blocked_event=C1_phi_post12 blocked_jason=C2_t17_cap120to400
  dead=moonshot1 delta_paid=0 closes=0 dispatched=0
  lean_run=0 gha_run=0 git_write=0 EXIT:0`
- §H fold: `RESULT swarm117_dispatch_h_fold … governing_set=
  spec_A1A5_B1B5_C1C2 … D_A5=launchable_once_A_B_plus_fixes3_fold
  census_now=79 delta_paid=0 closes=0 dispatched=0 lean_run=0
  gha_run=0 git_write=0 EXIT:0`

RESULT swarm118_status_fold sources=swarm117_apply_ready_index,swarm117_dispatch_h_fold apply_ready=A1_q3_phi12,A2_q1_t18_scratch,A3_q2_bridge,A4_t14_shard0,A5_c19_pilot7_after_fixes3_fold,A6_delta_t15t16t17_except_slot_i_awaiting_s7_hardening blocked_main=B1_poitou_ratify,B2_coleman_labels11,B3_t12_R1R6 blocked_event=C1_phi_post12 blocked_jason=C2_t17_cap120to400,cap_B0_retry_massqueue_P5_R3 dead=moonshot1 pct_change=none_evidenced delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: the two sources are snapshots at different censuses
  (21 vs 79 sheets); lane88 conditions A5/A6/A3 execution in
  ways the earlier index does not, so a fold quoting only the
  index would overstate readiness. Rule: fold sheets name each
  source's census/snapshot and let the later sheet's gates
  qualify the earlier sheet's apply-ready list. Measure: zero
  folds dispatching from a superseded gate.
- Guessed: nothing load-bearing; items transcribed and
  cross-qualified only. Not verified: sheet-internal claims
  (shas, counts, caps), current head/runs, sheets landed after
  lane88.
