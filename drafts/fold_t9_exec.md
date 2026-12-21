# fold_t9_exec — t9 enlarged-Γ execution fold (swarm8 8/10)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by author.

## State, quotable whole

Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN,
~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
t9: GRH-conditional, kerDim=4, threshold 6, slack B=2 (tightest,
with t12), s=4, cond1=0, kerSigmaDim=1, isoUsed=0, δ_unit=0,
δ_class≤2 open and unbounded above. Paircheck PASS landed
(GHA 50848701579, `v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0),
so cond1=0 is genuine, not a sign artefact; enlarged-Γ is live
and repairs nothing alone. Targets T1=(1,0,1,1), T2=(0,0,1,0);
existence not guaranteed, r∈{2,4}; off-target hit = finite-index
exit, never cond1. R4b t9 certify diag (cap600) in flight in
parallel; it is a δ slot, not a gate for this lane. Nothing
solved, nothing uploadable to Left to Solve.

## Fold: what is landed vs owed

Landed artefacts (fold these, do not re-derive):

- Paircheck PASS log above — cond1 defect confirmed genuine.
- Driver skeleton `drafts/impl_t9_gen_search.py`, calibration
  `RESULT t9_gen_search CALIBRATE_OK aux=64
  cond_hash=ed62d28dd5f85de4 d0Coords=1001 planted_u0=pass`, EXIT:0.
  Pins asserted in-driver (export sha, kerDim/threshold/slack,
  kernel supports, T1/T2 ambient supports); drift refuses.
- Exec sequence cards: `build_t9_gen_search.md`,
  `apply_t9_search_boxes.md`, `gate_t9_verifier_exec.md`,
  `exec_t9_driver_apply.md`, `run_t9_driver.md`, `do_t9.md`.
  These are inputs, superseded as instructions by this fold;
  do not staff a seventh prep sheet in this lane.

Owed, in exec order (main-held; caps frozen):

1. Install driver byte-identical + recalibrate; calibration
   RESULT must reproduce exactly, drift = STOP.
2. Exact-stage verifier before any search box: Mumford identity
   + δ-coords from pinned export, GP per-row assignments,
   `quit;`, definitions-load toy RESULT (missing RESULT =
   failure, GP EXIT:0 alone proves nothing). Toy gate:
   u=y ⇒ (1,0,0,1) as α-sign anchor, u=y² ⇒ 0, planted-u0,
   mutation + refusal controls. Sign convention re-verified
   against u=y through the verifier in the same slot — the
   planted test checks plumbing, not convention vs a known D1
   (none exists).
3. Boxes A-int → B1/B2 → benchmark gate → B3 → E1, first slot
   8,175,095 tests, cap3600 frozen, GHA kind=python, parallel
   per-target. A-rat undesigned; do not improvise it in-slot.
4. Conjunctive acceptance parsed from artefact `slot.log`:
   EXIT + RESULT + survivor JSON + same-slot verifier.
   Pre-registered routing: T1/T2 hit → driver/verifier
   generalisation to 4 cosets, cond2 RHS unchanged, Coleman
   p=5 annihilating log D0+log D1, Lean field naming D1;
   off-target → finite-index exit labelled as such;
   exhaustion ≠ NONE-EXIST (r∈{2,4} ceiling); expiry 124 =
   censored, no cap raise, no rerun without Jason decision.
5. Same-turn docs fold on any landing: STATUS / plan /
   OBLIGATIONS / README / status sheet supersede-in-place,
   labels whole (GRH-conditional, cond1=0 until a verified
   D1 lands, δ_class still unbounded, B=2), commit/push only
   within Jason's approval scope, replacement work launched
   before reporting.

## Ceiling

A verified D1 alone closes nothing: t9 still needs cond2,
Coleman p=5 true-annihilator, δ_class≤2, Lean row, and LTS
packaging. No leaf/reduction is solved by this lane's next
artefact; no Left-to-Solve upload until a leaf is proved
(EXIT:0, standard axioms only, LTS lint clean).

## Friction footer

Trouble: t9 lane accumulated ≥6 prep/exec sheets after the
paircheck gate landed, with the filled driver + toy-verifier
RESULT still owed — prep:gate ratio regressed while a gate
artefact was already in hand. Rule (smallest fix): once a gate
artefact lands, the lane's next artefact must be the executable
it unblocks (here: filled driver sha + toy-verifier RESULT log)
or a dated STOP; further prep sheets in the lane are returned
unstaffed. Trigger: gate log landed + one swarm elapsed.
Expected effect: prep:gate ≤1:1 per lane. Measure next swarm
by artefact kind; keep/revise/prune by that count.
