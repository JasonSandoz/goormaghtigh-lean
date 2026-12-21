# Fold: t15 B subset diag EXIT:4 at N=6200 ceiling

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by author.

## Artefact (gate log, not prep)

GHA heavy-slot run **50850926820**, wrapper `drafts/t15_b_gha_wrapper.py`,
chain toy cap600 → calib cap600 → tree reps 16,32 N=6200 cap1800,
export DISCARD, labels whole: **GRH-conditional** (certifyMode=0/
certifyResult=0, certify unattempted), cond1=1, s=kerDim=5,
kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7, Stage-1/halving
subset-diag, not true-Ann, no cond2 claim, no verifier on DISCARD.

- Toy PASS: `RESULT stoll_q_toy t=15 s=5 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=29 newton_f=1 nprimes=1 pass=1
  runtime_seconds=23.527`, EXIT:0.
- Calib PASS: `RESULT stoll_q_calibration t=15 s=5 y0=16 calib=1
  N=190 newton_e=29 newton_f=1 nprimes=1 runtime_seconds=23.479`,
  EXIT:0.
- Tree **EXIT:4** (precision exhaustion, never a cond2 failure):
  `FAIL stage=halve rep=32 depth=2 path=root/D0/D0 deg_a=14
  min_abs_prec=580 loss_from_N=5620`; worst diagnostic deg_w=14
  trust floor `min_abs_prec=-106 < T=68`, `loss_from_N=6306`;
  deg_w=13 Mumford invariant unverifiable, `loss_from_N=5686`.
- `CHAIN DONE 2026-12-21T16:57:24Z treeEXIT:4
  export_DISCARD=slot-out/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json
  subset-diag reps16,32 export-discarded GRH-conditional s=kerDim=5
  isoUsed=0 no-cond2-claim`.

## Reading (pre-registered, per apply_t15b_fold_card.md)

EXIT:4 at the authorised ceiling N=6200 (Jason "Your choice"
2026-12-21, main set 6200, cap1800 frozen) authorises **no rerun and
no higher N**. True Lmax is censored below by 6306 > 6200−68 budget;
the diag bought a hard lower bound on loss, not a prod price. No
cond2 row, no constancy claim, subset labels quarantined, DISCARD
export never verified. C1 split-tree dedup is moot until structural
loss work or a cap/N decision (its audit already: UNSOUND standalone,
SOUND-WITH-VERIFY only in split-tree/per-class-N form).

## Decision owed (Jason, priced, not taken)

1. **Structural loss reduction** (no N raise): attack the rep32
   depth-2 deg_a=14 node — worst-reps/representative change,
   Mumford-coordinate conditioning, per-class N via C1 split-tree
   form. Cost: design+toy+diag slots; payoff uncertain.
2. **Raise N ceiling** above 6306+68 (e.g. N≈6500–7000 prices the
   censored node only if loss does not grow with N; driver ladder
   suggests N+=40×2 max, which 6306 already exceeds). Cost: one
   diag slot cap1800; risk: loss is structural, ceiling chases it.
3. **Defer t15**, leapfrog t18 ungated cond2 (s=11, isoUsed=0)
   then t16/t17 iso, return to t15 with t18's measured loss curve.
   Cost: t15 stays open longest; no ceiling precedent set.

Default recommendation: 3 then 1; 2 only with explicit Jason N.

## Fold checklist (same turn as landing)

- STATUS.md / drafts/status_2217.md supersede-in-place: t15 B
  EXIT:4, Lmax≥6306 censored, ceiling reached, decision owed.
- plan.md / OBLIGATIONS.md / README.md on material change.
- Stale-phrase grep: "t15 B pending/running/N=6200 prices prod".
- Replacement work launched before reporting (t18 diag prep).

## Friction footer

Trouble: t15 lane accumulated prep sheets while the gate artefact
sat behind the local balloon; GHA parallel venue landed it in one
slot. Rule (already in agents.md loop, re-measured here): every
dispatch ships its fold card, acceptance parses slot.log RESULT+EXIT
never run conclusion, EXIT:4 at a Jason-set ceiling stops the lane
for a priced decision — no in-slot raise, no silent rerun. Measure:
next t15 artefact must be the decision record or a structural-loss
toy RESULT, not another prep sheet.
