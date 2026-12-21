# swarm83 2/10 — t15B EXIT:4 meaning

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy/dispatch
run by author (read-only `git show/grep` at the named head only).
Reference head: `81bb8c3` "Fold sheets t15B exit4 assembly fail"
(13 files, drafts only). Current HEAD has since advanced
(`4c906cc` at writing); this sheet adjudicates the 81bb8c3 fold
state and does not fold later landings.

Labels whole — ride every number below, no exceptions:
**GRH-conditional** (certifyMode=0/certifyResult=0, certify
unattempted), cond1=1, s=kerDim=5, kerSigmaDim=0, isoUsed=0,
kerDimUpper=5, slack=7, Stage-1/halving subset-diag reps16,32,
not true-Ann, export DISCARD, no verifier on DISCARD, no cond2
claim, no constancy claim. H2 OPEN; nothing here solves a leaf.

## 1. What EXIT:4 means per the wrapper spec

Wrapper: `drafts/t15_b_gha_wrapper.py` (docstring = spec).
Exit contract, verbatim in substance:

- Tree rc returned **verbatim** (0/4/124/… never masked);
  preflight/gate failures return 2; toy/calib rc propagates
  as-is; toy/calib **shape mismatches return 4**.
- `EXIT:4 = precision exhaustion, EXIT:124 = inner-timeout
  wall; neither is a cond2 failure.`
- Caps frozen: toy 600 → calib (y0=16) 600 → tree N=6200
  cap1800, gp-timeout 600; `timeout_minutes=60` is job
  headroom only, never an inner-cap extension. No arguments
  accepted — dispatch cannot override N/caps/reps/output.
- `B EXIT:0 does not authorise leg-H/prod Np>6200 or any leg
  launch` (a fortiori EXIT:4 authorises nothing downstream).

Ambiguity check: bare "EXIT:4" from this wrapper is ambiguous
in principle (tree precision exhaustion vs toy/calib shape
mismatch). **This instance is unambiguous**: fold sheet records
toy PASS EXIT:0 and calib PASS EXIT:0 (`y0=16 calib=1`), then
`CHAIN DONE 2026-12-21T16:57:24Z treeEXIT:4`. So the 4 is the
tree driver's own rc, propagated verbatim: precision
exhaustion inside the halving tree at N=6200. It is not a
preflight/pin failure (that is 2), not a wall timeout (124),
not a shape mismatch, and — per spec and pre-registration —
**never a cond2 failure**: cond2 was never reached, so no
cond2=0/1 statement of any sign exists for t15 from this slot.

## 2. Evidence as folded at 81bb8c3

Authority: `drafts/fold_t15b_exit4.md` (in 81bb8c3), consistent
with `drafts/fold_status_exec.md` §t15B and
`drafts/fold_delta_exec.md:28-29` (same head). Run: GHA
heavy-slot **50850926820**, chain toy cap600 → calib cap600 →
tree reps16,32 N=6200 cap1800, export DISCARD.

- Toy PASS: `RESULT stoll_q_toy t=15 s=5 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=29 newton_f=1 nprimes=1
  pass=1 runtime_seconds=23.527`, EXIT:0.
- Calib PASS: `RESULT stoll_q_calibration t=15 s=5 y0=16
  calib=1 N=190 newton_e=29 newton_f=1 nprimes=1
  runtime_seconds=23.479`, EXIT:0.
- Tree EXIT:4: `FAIL stage=halve rep=32 depth=2
  path=root/D0/D0 deg_a=14 min_abs_prec=580 loss_from_N=5620`;
  worst diagnostic deg_w=14 trust floor `min_abs_prec=-106 <
  T=68`, `loss_from_N=6306`; deg_w=13 Mumford invariant
  unverifiable, `loss_from_N=5686`.
- Budget arithmetic: N=6200, T=68 ⇒ usable budget 6132.
  Worst recorded loss 6306 > 6132 by 174; even the FAIL node
  itself (5620) is not the binding number — the embedded
  deg_w=14 diagnostic (6306) is, exactly the trap the fold
  card pre-registered ("Lmax candidate = max(NODE max,
  embedded deg_w=14 loss, 6200 − abs_prec) — never NODE max
  alone on EXIT:4", `apply_t15b_fold_card.md` §2).
- Pre-registered reading (`apply_t15b_fold_card.md` §3,
  applied unchanged in the fold): hidden loss > 6132;
  slope-scaled transfer (~7000–7500) corroborated,
  absolute-increment analogue (5040–5829) falsified; ceiling
  reached, **no rerun at higher N under defaults** (Jason
  2026-12-21 "Defaults go" `3:B+C`, N=6200 main-set under
  Jason "Your choice", cap1800 frozen). True Lmax is censored
  below: **Lmax ≥ 6306**, not measured. The diag bought a
  hard lower bound on loss, not a prod price. C1 split-tree
  dedup moot until structural loss work or a cap/N decision
  (audit stands: UNSOUND standalone, SOUND-WITH-VERIFY only
  in split-tree/per-class-N form).

## 3. L16/L32 evidence: NOT recorded — fold gap

Per-rep L16/L32 were the slot's priced deliverable
(`swarm82_queue_v3.md` slot 4 acceptance: "tree RESULT/EXIT
verbatim + per-rep L16/L32 + DISCARD sha, labels whole";
`swarm77_t15_splittree_impl.md`: L32 = rep32's own max, **not**
pooled 16/32 max, pooled conflates L16 into Np and the ceiling
question). The wrapper was built to supply them: `extraction()`
prints NODE max `loss_from_N` by (rep,stage) top-10, deepest
depth per rep, top3 losses, RESULT/FAIL/EXIT tail, DISCARD
sha-or-absent, on every tree rc including 4.

**At 81bb8c3 no L16 or L32 value is recorded in any fold
sheet.** `git grep L16|L32|6306 81bb8c3 -- drafts/*.md` returns
only pre-run definitions/pricing formulas and the pooled worst
loss 6306. Specifically missing from the fold:

- L16 (rep16 max loss): no number at all. Whether rep16's
  subtree completed, and to what depth, is unrecorded — so
  the fold card's check "rep32 must reach ≥ rep16 terminal
  depth, else binding path unexercised" cannot be verified
  from the fold (rep32 FAIL is at depth2; rep16 depth absent).
- L32 as a labelled per-rep quantity: not stated. The FAIL
  node is rep32 (`loss_from_N=5620`, depth2), but the binding
  6306 (deg_w=14) and 5686 (deg_w=13) diagnostics are quoted
  **without rep attribution** in the fold sheet. Reading
  L32 ≥ 6306 is plausible (rep32 is the binding path by
  design, v2=5 worst class) but is an inference, not a
  recorded extraction; the sheet as folded only licenses
  pooled Lmax ≥ 6306.
- DISCARD sha/size-or-absent, wall seconds, peak RSS, NODE
  count: also absent from the fold sheet (card §2/§4 asked
  for all). `CHAIN DONE` line quotes the DISCARD path only.

This is recoverable without any rerun: the numbers are in run
50850926820's artefact (`slot.log` extraction block +
`t15b_tree.log`). Main should transcribe per-rep L16/L32,
depths, DISCARD sha/absent, wall/RSS into the fold before any
ceiling decision is priced on "L32" — until then every
"L32 ≥ 6306" quote must carry "pooled Lmax, rep attribution
unrecorded at 81bb8c3".

## 4. Prod ceiling implications

Prod pricing formula (pre-registered, `swarm77`/`swarm82`
decisions §1): **Np = ceil10(L32 + 83)** (68 trust + 15
guard); Np > 6200 iff L32 ≥ 6118. Note the pre-run edge case
(B EXIT:0 needs only L32 ≤ 6132, so B could succeed yet still
price prod above ceiling) is now moot — B did not succeed.

With censored Lmax ≥ 6306 (labels whole, §3 attribution
caveat): even taking 6306 at face value as the loss,
Np ≥ ceil10(6306+83) = **6390**, and true Np is strictly
unknown above that because 6306 is a censored lower bound
from a node whose trust floor already went negative
(`min_abs_prec=-106`): loss may grow with N, and deeper nodes
past rep32 depth2 were never exercised. Consequences:

1. **No prod dispatch is priced.** B was the pricing slot;
   it returned a lower bound, not L32. Any N in 6390–7000 is
   a guess against a censored, possibly N-growing loss
   (fold sheet option 2 says the same: N≈6500–7000 prices
   the censored node only if loss does not grow with N;
   driver ladder N+=40×2 max is already exceeded by 6306).
2. **Ceiling discipline binds.** EXIT:4 at the authorised
   N=6200 ceiling authorises no rerun and no higher N
   (fold card §0/§3; queue v3 slot 4: "no N=6400";
   decisions §1: default if Jason silent = hold, prod does
   not dispatch). Raising N, raising cap1800, or re-running
   B at any N is a fresh Jason decision, not a queue step.
3. **Options as priced in the fold** (not taken here):
   (1) structural loss reduction at fixed ceiling — attack
   rep32 depth-2 deg_a=14 node, representative change,
   Mumford conditioning, per-class N via C1 split-tree form;
   (2) raise N ceiling above 6306+68 with explicit Jason N;
   (3) defer t15, leapfrog t18 ungated cond2 (s=11,
   isoUsed=0) then t16/t17 iso, return with t18's measured
   loss curve. Fold recommendation: 3 then 1; 2 only with
   explicit Jason N. This sheet concurs; §3 gap (L16/L32
   transcription) should close first either way, since
   option 1's per-class-N form needs L16 separately.
4. **Nothing downstream is authorised or damaged.** No cond2
   row, no constancy claim, subset labels quarantined,
   DISCARD export never verified (and must not be verified
   to "upgrade" it — fold card §5). t15 cond2 status is
   exactly as before B: open, GRH-conditional inputs,
   Stage-1 only. Estimate denominators unchanged by this
   slot (~81%/~55% judgement, per fold_status_exec: priced
   in as open work).

## 5. What would change this reading

- Artefact transcription (§3) showing 6306 belongs to rep16
  (would invert the binding-rep assumption — major finding,
  stop-and-report) or L16 > 6132 (both reps censored;
  per-class-N option 1 loses its cheap leg).
- A structural-loss toy RESULT at the deg_a=14 node showing
  loss is conditioning, not intrinsic (reopens fixed-ceiling
  route).
- Explicit Jason N above 6200 (converts option 2 from
  guess to authorised diag; still buys only a new censoring
  point unless it EXIT:0s with per-rep L16/L32 extracted).

FOLD: t15B EXIT:4 at 81bb8c3 = tree-driver precision exhaustion verbatim through wrapper (toy/calib PASS EXIT:0, CHAIN DONE treeEXIT:4; not shape-mismatch 4, not gate 2, not wall 124, never cond2 failure), run 50850926820, labels whole GRH-conditional/cond1=1/s=kerDim=5/kerSigmaDim=0/isoUsed=0/kerDimUpper=5/slack=7/Stage-1 subset-diag reps16,32/not-true-Ann/DISCARD/no-cond2-claim; pooled Lmax ≥6306 censored > budget 6132 (FAIL rep32 depth2 loss 5620, deg_w=14 loss 6306, deg_w=13 loss 5686), slope-scaled transfer corroborated, absolute-increment falsified; per-rep L16/L32, depths, DISCARD sha, wall/RSS NOT recorded in fold sheets despite wrapper extraction printing them — transcribe from artefact before pricing any ceiling; prod Np=ceil10(L32+83) ≥6390 and unpriced above, no rerun/higher-N/prod authorised, decision owed Jason (fold rec: defer→t18 leapfrog, then structural; N-raise only explicit).

Friction: fold sheet landed the headline (EXIT:4, 6306) but dropped the slot's priced deliverable (per-rep L16/L32 + depths + DISCARD sha) that the wrapper extraction already printed into slot.log — headline-first folding silently converts a per-rep pricing slot into a pooled lower bound. Smallest fixing rule: fold acceptance for any diag slot = extraction block transcribed verbatim (per-rep maxima, depths, sha/absent, wall/RSS) in the fold sheet, checked against the queue acceptance line before commit; pooled-only fold = incomplete, flagged in-sheet. Measure: next diag fold (t18) carries per-rep numbers or an explicit "unrecorded, artefact owed" line.
