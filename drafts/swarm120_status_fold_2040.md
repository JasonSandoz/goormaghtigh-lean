# swarm120 status fold — 2026-12-21 ~20:40 PST (head f87c5e5)

Fold of landed since `drafts/swarm118_status_fold.md`. Draft only:
no Lean/GHA/git run in this lane, STATUS.md untouched.
Ceilings whole: H2 OPEN, `delta_paid=0`, `closes=0`.
**No % change**: nothing below closes a leaf or pays delta, so the
headline % unconditional / % LTS judgement carries unchanged from
the swarm118 fold. Real-math vs prep labelled per item.

## Landed since swarm118 fold

- **phi t10: 11/12 + row4split 20/20 banked at f5a2908**
  (parent-reported head; row4split independently in drafts).
  `drafts/banked_20261221_phi_t10_row4split_20of20.log`: 20 lines
  `RESULT phi_t10_row4split_* PASS … EXIT:0` (shape_div, irred1–8,
  symbol0–9, assembly4; runs 50973188382–50973329694, head
  6689244) plus `RESULT phi_t10_row4 PASS_via_resplit pieces=20/20
  head=6689244 delta_paid=0 closes=0 EXIT:0`.
  Generator: `drafts/swarm120_row4split_gen.md` (spec
  `drafts/swarm119_phi_row4_resplit.md`; one recorded deviation,
  local `SymbolBits` for absent `List.Forall₂`).
  Meaning: row4 now proved via re-split pieces; phi 12-split at
  11/12 with row4 the resplit-covered piece. Still owed before
  phi counts as banked whole: assembly/axioms chain citation
  (swarm118 C1: banking/axioms/M1–M6 waited on 12/12 EXIT:0;
  stale `phi_axioms_scratch.lean` still must not be dispatched).
  Prep/verification progress, not a close: delta_paid=0, closes=0.

- **t14 branch B at 2cf5258** (parent-reported; no matching draft
  sheet found in `drafts/` at fold time — quote the commit, not a
  sheet). No RESULT/EXIT line in drafts for this item yet.

- **t14 verifier optimise implemented at f87c5e5, dispatched run
  50974012034** (dispatch parent-reported; implementation in
  drafts). `drafts/swarm120_t14_verifier_impl.md` per
  `drafts/swarm120_t14_verifier_optimise.md` §4.1: trace-Newton
  integrality (`integral_via_traces`) replaces Faddeev–LeVerrier
  in `verify()` for den>1, only `drafts/bddf_prime_witness.py`
  touched (+88/−4). Local evidence: self_test EXIT:0, 10-case
  cross-check new-vs-old, shard0 prefix 200/200 agree +
  VERIFIED 200/200, integrality 8.200 vs 974.657 ms/rec local
  (118.9× stage ratio; do not transplant absolute ms), full
  verify 10.849 ms/rec projecting ~154 s/shard0 local-equivalent,
  5.8× under the 63.5 ms/rec cap900 threshold. Acceptance is the
  dispatched shard0 GHA rerun (EXIT:0, verified=14165, rejected=0,
  ms_per_rec≤63.5) — **not yet landed at fold time**; until its
  RESULT+EXIT is read, t14 shard0 verification is not banked.
  GRH label whole, delta_paid=0, closes=0.

## Running / owed

- **t18 bridge run 50969258636 still running** (parent-reported;
  no RESULT in drafts at fold time). Do not quote an outcome;
  next fold reads its slot.log RESULT+EXIT (wrong-ref = vacuous).
- t14 verifier shard0 rerun 50974012034: awaiting RESULT+EXIT as
  above.
- Carried from swarm118, unchanged by this fold: Poitou P1–P6
  ratification (main), Coleman t8 labels_missing=11 adoption
  (main), t12 P1–P4 ratification (main), t17 Route B iso cap
  120→400 decision (Jason/main), C19 pilot launch gating,
  delta bounded slots t15/t16/t17 (slot (i) waits on §7 hardening
  commit), R3 held, caps frozen, cap/B0 raises need Jason.

## Moonshots

- `drafts/swarm117_moonshot*.md`: 167 sheets on disk at fold time;
  157 carry an explicit KILLED verdict line
  (`verdict.*killed|status:.*killed`, case-insensitive); the
  remainder are not counted live here — no sheet in this fold
  evidences a live mechanism, and none pays delta or closes.
  Moonshot kills are dead-end bookkeeping, not H2 progress.

## RESULT

`RESULT swarm120_status_fold_2040 head=f87c5e5 phi=11of12 row4split=20of20_banked_f5a2908 t14_branchB=2cf5258 t14_verifier_impl=f87c5e5 dispatched=50974012034 t18_bridge=50969258636_running moonshot_sheets=167 killed_verdict=157 pct_change=0 delta_paid=0 closes=0 lean_run=0 gha_run=0 git_write=0 EXIT:0`

## Friction footer

- Friction: parent-reported items (f5a2908 banking head, 2cf5258,
  runs 50974012034/50969258636) have no matching draft sheet/log
  in `drafts/` yet, so this fold can only cite them as reported,
  not verify RESULT+EXIT. Smallest fix: dispatching lane drops a
  one-line `drafts/dispatch_<run>.log` (run, head, target, cap) at
  dispatch time; fold lanes then cite files, not briefs.
- Friction: moonshot killed count needed a grep convention
  (157/167 explicit verdict lines) because sheets use varied
  verdict phrasing. Fix: require a literal `VERDICT: KILLED|LIVE`
  line in every moonshot sheet.
