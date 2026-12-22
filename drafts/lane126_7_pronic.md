# Lane126-7 pronic/BHV — repair verified on-ref, wiring checked, labels honest

2026-12-22, head `499dadd` (GHA headSha). No commit, no local Lean.
Owned: `drafts/lane126_7_pronic.{md,py,log}` only.
Verdict: H2 OPEN, closes=0, delta_paid=0 this lane, fields=6
unchanged, judgement ~86%/~60% unchanged. `pronic_large_t`
remains LABELLED/undischarged in bridge; supplier_wired=0.
What this lane buys: the previously broken BHV consumer chain
now checks end-to-end on-ref, and both labelled supplier routes
into the exact field shape are Lean-checked with standard axioms.
It discharges neither label.

## Repair state (already on ref, verified this lane)

- `h2_free_kills.lean:96` = `Nat.prime_three` (commit `41c8767`),
  not `(by norm_num : Nat.Prime 3)` — lane124 topo failure
  (51183150927 EXIT:1) is fixed. Gate: free_kills96=1.
- `BHVOddLehmerHyp` (`h2_pronic_complete_bhv.lean:208-215`)
  carries repaired `Q ≠ 0` (`:211`), call site `pow_ne_zero`
  (`:232-233`). Gate: bhv_Q_ne_zero=1. Still OPEN-PUBLISHED
  (BHV 2001 Thm 1.4, unformalized) — conditional, not a discharge.
- STALE bridge comment: `h2_spectral_bridge_full.lean` pronic
  field doc still says BHV "false as quantified (Q=0
  counterexample); never wire it unrepaired". Now repaired+checked;
  main should update wording (preferred route remains
  non-Wieferich, below). Out of this lane's scope to edit.

## GHA executed (on-ref only)

Run 51188284797, ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
head 499dadd, kind=lean target=`drafts/lane124_pronic.lean`
(committed; lane125_8 shard is NOT on ref, gate lane125_on_ref=0,
so it cannot be GHA-checked until main commits it),
repo_deps topo [quad_ideal_bridge, small_bases_3_4_7,
h2_free_kills, hensel_split, qadic_aligned_jay,
h2_trackB_engine, h2_trackB_ruleB, h2_pronic_universal,
h2_pronic_complete_bhv], inner 1800s.

RESULT: conclusion=success, every REPO_DEP EXIT:0 (incl.
h2_free_kills, h2_pronic_complete_bhv), slot EXIT:0, sorryAx=0.
Axioms standard-only:
- `h2_pronic_complete_all_k` [propext, Classical.choice, Quot.sound]
  — BHV consumer verified at current head (supersedes lane124
  51183150927/51183932807 EXIT:1 + sorryAx).
- `Lane124Pronic.pronic_large_t_of_matveev` [propext, Quot.sound]
- `Lane124Pronic.pronic_large_t_of_bhv`
  [propext, Classical.choice, Quot.sound]
Evidence in `drafts/lane126_7_pronic.log` (artifact download
failed: /tmp 98% full; extracted via `gh run view --log`).

## Conditional accounting (honest)

1. Matveev route: `MatveevPronicHyp.bound` (t≤11 all pronic19)
   is a LABELLED external hypothesis — Matveev 3-log + LLL,
   no Lean Matveev on pin v4.34.1/Mathlib d13f23b7. Wiring
   checked; hypothesis not discharged. Never quote as proof.
2. BHV route: `BHVOddLehmerHyp` (published, unformalized) +
   `PronicSeqBridgeHyp` (owed m=1 orientation bridge,
   survivors (380,5),(552,8),(600,8),(1892,11)). Both labels
   remain; composition checked only.
3. Preferred route (bridge doc): unconditional non-Wieferich
   kill + seq bridge only (lane125_8 shard, Lean-unchecked,
   uncommitted). That eliminates BHV+Matveev labels entirely;
   lane124 routes are verified fallback, not integration path.
4. Copies: lane124 RawSol/pronic19 are verbatim copies
   (gate pronic19 19 bases k=8..44, bridge field shape exact);
   integration must delete copies / use bridge names.

Gate `drafts/lane126_7_pronic.py` EXIT:0 (all checks=1).

## Next (main)

- Commit `drafts/lane125_8_pronic.lean` + dispatch its exact
  command (in its .md); acceptance EXIT:0 + axioms x5. Then
  staff seq bridge, not another pronic audit.
- Update stale bridge BHV comment + OBLIGATIONS row 24
  (repair checked 51188284797; still OPEN-PUBLISHED).
- Real discharge unchanged: m=1 orientation bridge.

RESULT lane126_7_pronic gha=51188284797_EXIT0 head=499dadd free_kills96_fixed=1 bhv_Q_ne_zero_checked=1 bhv_consumer_axioms=standard wiring_matveev_checked=1 wiring_bhv_checked=1 matveev=LABELLED_EXTERNAL bhv=OPEN_PUBLISHED seq_bridge=OWED pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 fields=6 delta_paid=0 closes=0
EXIT:0 gate+GHA

## Friction footer
- Trouble: brief said "BHV consumer broken free_kills:96" but
  fix+lane124 wiring were already on ref and lane125 preferred
  shard was not — lane would have re-audited / tried uncommitted
  target. Artifact download also failed (/tmp 98% full).
- Rule: pronic briefs pin (a) free_kills:96 state, (b) which
  shard is on-ref vs not, (c) preferred route; harvest GHA
  evidence via `gh run view --log` when artifact download fails,
  never quote success without EXIT+axioms lines.
- Measure: main commits lane125_8 + dispatches same cycle;
  bridge comment/row24 updated; else preferred route stays
  unchecked while fallback is the only checked wiring.
