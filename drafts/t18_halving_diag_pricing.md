# t18 halving diagonal pricing — conditional veto, s=11 beyond precedent

Date: 2026-12-20 (swarm31 8/10). Scope: pricing only. No Lean, no git,
no heavy CAS, nothing committed. Source restriction honoured: inputs
located by grep `t18` only (`drafts/t18_export_queue.md`,
`drafts/rollout_t9_t18.md`, `drafts/cond2_rollout_remaining.md`,
`drafts/branchA_cond2_rollout.md`, `drafts/estimate_rejudge8_20261220.md`
t18 lines and their immediate pricing context). Caps below are
ceilings, not predictions; every extrapolated number is labelled.

## 1. Question

What does a t18 cond2 halving **diag** (diagnostic) slot cost, and
when should main **veto** staffing it? Answer up front: **veto is
currently in force and should stay in force** until the §5 checklist
is met. The diag itself is cheap to justify *after* its gates; run
before them it risks the whole serial slot on an unmeasured cond1 at
s=11, which is beyond every measured precedent in the family.

## 2. Grounded t18 inputs (grep t18 only)

- s = kerDim = 11, threshold 15, slack 4, isoUsed=0,
  kerDimUpper = 11, clgp trivial — all **GRH-conditional**
  (certifyMode=0, certify unattempted, log10|d_K| ≈ 77.2, largest
  disc in the t14–t18/C19 set; t18_export_queue §5).
- Exclusions 2^11 − 2 = **2046**; e = 2t−1 = 35, trust floor
  T = 4t+8 = 80, amb = 48, sigma target rank 37
  (cond2_rollout_remaining §2; branchA_cond2_rollout table).
- **cond1 at full s=11 is unmeasured.** The landed v1
  `cond1=1` paired sigma against `<d0>` only; the other 10 kernel
  directions have never been paired. It is void and must not be
  quoted (t18_export_queue §0). No `t18_selmer_fast_v3.{gp,json}`,
  no `pari_20261220_t18*` log, no t18 halving log exists at writing.
- Queue position: last (order 8/9 depending on sheet generation:
  …t14 → t15* → t16* → t17* → t18), but on the H2 critical path —
  no spectral height bound, F(18) < 0 (rollout_t9_t18 t18 entry).
  "Last in slot order" must not become "starved".
- Norm-test defect in as-executed v1 set is audited and harmless
  (iso never ran, isoUsed=0) but the corrected set must be pinned
  at v3 generation; any v3 iso place needs its constraint-rank
  assert (3/3 at v=2, 2/2 odd) before ker is quoted
  (t18_export_queue §0/§4 gate 5).

## 3. What s=11 means / precedent comparison

| axis | t18 | largest measured precedent | ratio / gap |
|---|---|---|---|
| s (full-basis cond1 pass) | 11, unmeasured | t12 s=7 cond1=1 (v3) | +4 dims, no precedent |
| exclusions 2^s−2 | 2046 | t12: 126; t14: 62 | 16.2× / 33× |
| localDim/s | 37/11 = 3.4 (lowest) | — | thinnest margin |
| e = 2t−1 (GP batch degree) | 35 | t17: 33; C19 deg-37 depth-1 prod 700.3s @ N=200 | near C19 degree, but Branch A depth |
| depth | unmeasured; Branch A prod rows all depth 4 (t5/t6/t8/t10) | depth 1 is Branch B only, not transferable | budget depth 4, verify by diag |
| loss Lmax / prod N | unmeasured | t5 N=900/Lmax 854; t6 610/567; t8 1280/1225; t10 1340/1350; t11 diag N=2100 EXIT:4, N=4200 rung | non-monotone in t; no interpolation |

Three pricing consequences:

1. **Exclusion count is not the cost.** 2046 vs 126 looks alarming
   and is trivial F₂ bookkeeping once Y and sigmaMatrix share
   coordinates (cond2_rollout_remaining §2.1). Do not price the
   diag off 2^s.
2. **The real cost axes are degree, depth, and precision loss** —
   and loss is per-curve conditioning (t5 falsified genus/t
   interpolation; t11 needed a diag rung past N=2100). The old
   L_pred = 102 / N_start = 220/230 row for t18
   (branchA_cond2_rollout) is **void**: it predates the measured
   ~1200-scale losses at t8/t10. No honest t18 diag/prod N exists
   before t18's own diag; rollout_t9_t18 already directs pricing
   the diag from t12/t14/t15 diag losses and treating the diag as
   a measurement, prod N from its Lmax only.
3. **s=11 is a cond1 exposure, not a halving-cost exposure.** The
   one observed full-basis failure is t9 at s=4 (s=1 cond1=1 →
   s=4 cond1=0, clgp order 2). t18's clgp is trivial only under
   GRH, so the t9 predictor is absent only conditionally. No
   failure is predicted; exposure is the point
   (t18_export_queue §0; estimate_rejudge8: "t18 s=11 still stands
   alone", cond1=true at t18 is the last big exposure).

Call-count sanity (labelled extrapolation, branchA_cond2_rollout
formula calls ≈ (2t+1)·(3 + 8·(depth+1)) per N run at 4 reps):
t18 at depth 4 ⇒ 37·43 ≈ 1591 calls at 4 reps, ≈3182 at the
8-rep Branch A set. This prices *shape*, not wall time — GP batch
cost at e=35 is unmeasured until toy/calibration.

## 4. Conditional veto pricing

Three options, priced in serial-lane ceiling seconds (one heavy
CAS at a time machine-wide, so every second here is a second no
other curve gets):

**A. Veto / defer (current state).** Cost: 0 CAS seconds.
Keeps the lane for t12/t14/t15 diag losses that price t18 anyway.
Risk: t18 is critical-path (no height fallback); indefinite veto
starves H2's hardest curve. Veto must be *conditional with named
lift gates* (§5), not open-ended.

**B. Blind diag now (veto lifted early).** At risk, in sequence:
export slot ≤1800s + toy/calibration ≤600s + diag ≤1800s
(pre-registered halving cap for t≥12) = **≤4200s of serial lane**,
with three independent ways to void the spend:
(i) cond1=0 at s=11 ⇒ halving not staffed on a failed cond1,
diag spend wasted and route becomes enlarged-Γ / Coleman p=5
reprice (t18_export_queue §4 gate 7);
(ii) diag N guessed without t12/t14/t15 loss data ⇒ EXIT:4
precision exhaustion (t11 precedent at N=2100) or cap expiry,
buying only a lower bound on loss;
(iii) unaccepted JSON / void v1 cond1 as input ⇒ result
unquotable regardless of outcome.
Expected value is negative while (i) is unmeasured: the export
alone resolves (i) and is required under every option.

**C. Conditional diag after gates (recommended).** Same ceilings,
but each slot is gated on the previous RESULT:
export ≤1800s → verifier (light, no slot) → toy/calib ≤600s →
diag ≤1800s → prod ≤1800s + N+10 stability rung ≤1800s.
Full chain ceiling ≈ **7800s serial**, of which the diag proper
is ≤1800s and buys exactly: measured depth, |Y|, per-depth δ,
Lmax, hence prod N by formula. It buys **no cond2 claim** —
diag rows are never quoted as prod, EXIT:4 is guard-success/
diagnosis not a cond2 failure, one escalation rung max then stop
and reprice (cond2_rollout_remaining §2.1).
Cap warning: 1800s is an inherited default; C19's deg-37 depth-1
prod needed 700s elapsed, and Branch A depth-4 at e≥27 "deserve
explicit main-agent pricing rather than inheriting 1200/1800s
defaults unexamined" (cond2_rollout_remaining §2.1). At e=35 the
diag cap should be explicitly re-priced by main before staffing;
anything beyond a pre-registered cap is a Jason
machine-commitment decision, never a silent extension.

What the veto is worth: it converts option B's ≤4200s at-risk
spend into option C's gated spend at the price of queue latency
only, and the latency is not idle — t12/t14/t15 diags run in the
same lane and directly set t18's diag N. The veto loses value
only if those predecessor diags stall; then lift gate 3 below
by explicit main decision with t11-class loss growth assumed
(rollout_t9_t18: "expect t11-class loss growth; budget the diag
as a measurement"), i.e. start diag N in the t11-rung regime
(N≈4200 scale, labelled guess) rather than re-deriving from
void N_start=220.

## 5. Decision rule / queue consequence

**VETO t18 halving diag staffing while any of these holds:**

1. No accepted schema-v2 JSON: v3 export RESULT absent, verifier
   not PASS, or sigmaCols ≠ 11.
2. cond1 ≠ 1 at full s=11 on the v3 RESULT (cond1=0 ⇒ t9 routing
   at s=11: adjudication first, enlarged-Γ/Coleman reprice;
   halving not staffed).
3. t12/t14/t15 diag losses not yet landed *and* main has not
   explicitly accepted t11-class-loss pricing for diag N.
4. Toy/calibration not EXIT:0 at t18 (calibration failure = stop,
   diagnose normalisation, no tree).
5. Diag cap not explicitly pre-registered by main for e=35/depth-4
   (not silently inherited 1800s), `--gp-timeout` 600s (t≥12),
   `--depth-cap 40` as FAIL cap.
6. Any v3 isoUsed>0 without corrected norm tests + constraint-rank
   asserts passing (kerDimUpper arithmetic rechecked, not formula).

**Lift the veto** (staff diag as measurement) when 1–6 all clear.
Prod is priced *only* from t18's own diag Lmax; no other curve's
N, depth, or runtime transfers as a measurement. Claim wording
stays GRH-conditional in the same sentence as any t18 number;
cond2 PASS, when it eventually lands, still closes nothing alone
(theory bridge, Coleman true-Ann, GRH removal δ≤slack=4 — worst
ratio in set, t18 last there too — and Lean instantiation remain).

Queue consequence: t18 stays last in slot order, zero-prep via
t18_export_queue; pulling the *export* forward for cond1
information is a legitimate main-agent call (it is the cheapest
retirement of the family's largest exposure), but pulling the
*diag* forward ahead of the export is vetoed under any ordering.

## 6. Risks and unknowns

- cond1 at s=11 genuinely unmeasured; failure reroutes the curve
  (enlarged-Γ generator search at s=11 unpriced; Coleman p=5
  four-disk gated on MW span/Stoll + gate-0 subfields, deg-35
  `nfsubfields` still owed as its own light job).
- Depth >4 or disk constancy splitting finer than mod 4 on
  Branch A would reprice the tree (stop/escalate per
  rollout_t9_t18 §2); |Y| unknown until run.
- Loss could exceed t11's regime; one escalation rung then
  reprice — do not widen tolerance, do not auto-ladder.
- All labels GRH-conditional; slack 4 absorbs δ only for the
  GRH-removal route and never closes σ/cond2 by itself.
- Wall-time per GP call at e=35 unmeasured; toy/calib slot is
  what prices it. Any second figure above is a cap, not a forecast.

## Friction footer

- Slowed by: t18 state is spread across at least four sheet
  generations (export queue, two rollout sheets, cond2 remaining)
  whose queue orders and N pricings disagree — the void
  N_start=220/230 row still sits in branchA_cond2_rollout next to
  measured N≈1300 prod rows elsewhere, and only the t18 grep
  trail shows which numbers are superseded; "diag" pricing had
  to be assembled from t11's EXIT:4 rung and C19's elapsed time
  because no sheet prices a diag slot as its own line item.
- Guessed: depth 4 / |Y|=4 shape for t18 (Branch A precedent,
  unmeasured at t18); call-count formula applied at 8 reps;
  t11-rung N≈4200 as fallback diag start if predecessor diags
  stall; 1800s diag cap retained as placeholder pending main's
  explicit e=35 repricing. Each guess is gated (diag measures
  depth/Lmax; cap pre-registration is a lift condition).
- Rule that would help: every halving queue sheet should carry a
  per-curve **veto checklist** (JSON+verifier, full-s cond1,
  predecessor diag losses, toy/calib, pre-registered cap) with
  each gate's status dated, so "last on every axis" curves have
  an explicit lift condition instead of relying on prose across
  sheets; and superseded N_start/L_pred rows should be struck
  in place when measured losses land, not left quotable.
