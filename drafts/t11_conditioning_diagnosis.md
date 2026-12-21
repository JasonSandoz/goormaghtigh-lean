# t11 conditioning diagnosis — why loss saturates at rep32 (swarm26 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Sources:
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4),
`drafts/halving_t11_diag_v6_n4200_20261220.log` (EXIT:4),
`drafts/t11_diag_reprice.md`, driver `drafts/stoll_halving.py`
(sha256 `82e9b5ec…e7bd` in both log headers), anchors
`drafts/halving_t10_diag_v6_n2000_20261220.log` (Lmax=1271),
`drafts/halving_t8_diag_v6_n1400_20261220.log` (Lmax=1225).

**Verdict: the saturation at rep32 is a censored lower bound, not
a measured loss, and the binding mechanism is the Cantor
double-back verification inside `halve()`, not the halving linear
system. At N=4200 the rep32 depth-1 halve fails at deg_w=10=g
with the Cantor-reduction leading coefficient known only to
abs_prec=6 < T=52, i.e. hidden loss ≥ 4200−6 = 4194, saturated
against budget N−T=4148 (exceeds it by T−6=46). The true loss is
unknown above 4194. The reprice forecast (Lmax ≳3430, 718 bits
headroom) is falsified already at rep16, whose depth-1 double
loss is 3570. Per the one-escalation rule in
`t11_diag_reprice.md` §4: stop. No N ladder, no second escalation,
no +60-style bump is proposed or authorised by this sheet; any
further N, any driver change, and any algorithm switch below is a
Jason/main decision. This is a precision-exhaustion diagnosis,
never a cond2 failure: the rep32 pairing vector is 0 (divisible
class), and no RESULT/export/cond2 claim exists for t11.**

Labels travelling with every number below, same sentence:
**GRH-conditional** (t11 certify EXIT:124 @900s on record),
cond1=true at s=kerDim=4, kerSigmaDim=0, rankSigma=4, sigmaD0≠0,
isoUsed=0, depUsed=0 (preflight, both logs); Stage-1/halving diag,
not true-Ann; T=52, e=21, g=10, Branch A disk y≡0 mod 4,
reps 4,8,12,16,20,24,28,32.

## 1. What the two rungs measured

Loss = NODE `loss_from_N`. N=2100 and N=4200 agree to ±1 bit at
every common node (loss is N-independent, as designed); table is
N=4200.

| v₂ | reps | d0 half | d0 double | d1 input (Q+D0) | d1 half | d1 double | status |
|---|---|---|---|---|---|---|---|
| 2 | 4,12,20,28 | 24 | 57 | 63 | — | — | terminal d1 (both vecs ≠ 0) |
| 3 | 8 / 24 | 101 | 478 | 529 | 623 / 627 | 897 / 917 | continues |
| 4 | 16 | 180 | 899 | 997 | 1374 | **3570** | continues, barely (min_abs_prec=630) |
| 5 | 32 | 259 | 1320 | 1465 | **hidden ≥4194** | — | **FAIL d1 halve, deg_w=10** |

Exact arithmetic progressions in v₂ through the input column
(d0 double steps +421; d1 input steps +466/+468/+468; Q→Q+D0
increment 39/428/817/1206, steps +389) show the conditioning is
systematic, driven by v₂(rep), not noise. Two departures from
linearity are the diagnosis:

1. **The d1 half increment accelerates**: half − input =
   +94/+98 (v₂=3) → +377 (v₂=4) → unknown (v₂=5, censored).
   The halve solve itself is degrading superlinearly, but at
   rep16 it still completes at loss 1374.
2. **The d1 double amplification explodes**: double − half =
   +274/+290 (v₂=3) → **+2196** (v₂=4) → censored (v₂=5).
   This single step is where the budget dies. At rep16 the
   double already exceeds the whole-tree forecast Lmax≳3430;
   at rep32 the same step, inside the mandatory verification
   `mumford_double(Q)` in `_halve_squarefree`, hits a Cantor
   reduction `a' = (g_t − b²)/a` (deg_nominal=16) whose leading
   coefficient is zero at abs_prec=6, below the trust floor, so
   the degree decision correctly refuses.

For scale: t10/t8 rep32 d1 double losses are 746/627 with
double−half amplification +179/+165, and their whole-tree Lmax
(1271/1225, depth 4) is below t11's rep32 d0 double alone
(1320). t11 is not a degree/genus extrapolation of its anchors;
it is a per-curve conditioning outlier, worst at the deepest
2-adic rep. Loss is per-curve conditioning, not a function of
e (t5 §2.1, re-confirmed).

## 2. Why rep32 saturates — mechanism

"Saturates" has a precise meaning here: hidden loss ≥ N−T means
the failing coefficient's abs_prec fell below T, so the extracted
number (N − abs_prec = 4194) is the censoring point, not the
loss. Any formula pricing 4194+T+guard prices the censor, and is
void (agents.md saturated-loss rule). The chain that produces it:

- **Deepest rep = closest to the bad locus.** rep32 has v₂=5,
  the maximum in the disk. Every measured loss grows with v₂ in
  exact steps, so rep32 is where any threshold is crossed first.
  The crossing that matters (double amplification jumping from
  ~+280 to +2196) happens between v₂=3 and v₂=4 at depth 1;
  rep32 is one full step past it.
- **The model is bad at 2 and the coordinates show it.**
  g_t has leading coefficient 4 (not monic); reduced Mumford
  data on this model need not be integral at 2. The deg_w=9
  near-miss candidate at rep32 (excluded from pricing, see §3)
  has a_vals up to 19 and b_vals down to −16: a is 2-adically
  tiny in its low coefficients, b has poles. The divisor sits
  near a degree-drop/cluster locus in these coordinates, where
  Cantor reduction divides by near-zero leading coefficients.
- **Verification, not solving, is the amplifier.** The (5.1)
  linear system at rep32 is comparatively tame: input loss
  1465, deg_w=9 candidate loss 1530. The failure is in
  `mumford_double(Q)` for the deg_w=10 candidate: generic Cantor
  composition of a full-genus (deg_a=10) divisor with itself
  forms a deg-20 composite, then reduction steps
  a'=(g_t−b²)/a with monic normalisation (divide by lc(a')).
  Each normalisation by a tiny lc subtracts its valuation from
  every coefficient's abs_prec, and the generic composition
  first runs Euclid gcds (gcd(a,a), gcd(a,2b)) on near-common
  factors. At rep16 this costs +2196 bits; at rep32 it costs
  ≥2729 bits beyond the input (1465 → ≥4194) and the degree of
  an intermediate a' can no longer be certified at T=52.
- **Bookkeeping may overstate, but cannot explain it away.**
  The Padic layer tracks abs_prec per coefficient with no
  correlation: division by lc charges full v₂(lc) even where
  numerator errors are correlated and would cancel. Some of the
  +2196 could be pessimism. But the exact +421/+468 progressions
  and the rep16 min_abs_prec=630 (a completed, verified node)
  show a real, large, v₂-driven valuation growth underneath.
  Distinguishing intrinsic loss from bookkeeping pessimism is
  itself one of the alternatives below (§4.3); it cannot be
  settled from these logs.
- **Within-class spread appears once conditioning is high.**
  Reps 8 and 24 (same v₂=3) are identical through d1 input, then
  diverge: half 623 vs 627, double 897 vs 917. At N=2100 the
  class looked exactly identical; that was because the tree
  died at rep16 before rep24's d1 halve. Rep-specific digits are
  being amplified — further evidence the double step is a
  genuine amplifier, not a fixed toll.

No code defect is indicated: toy/calib EXIT:0 at these shas,
preflight as gated, pairing vectors and progressions exact, and
the driver refuses rather than returning an unverified half or
dropping an uncertified degree. Do not patch the driver on the
basis of this sheet (changed sha reprices everything, forces
toy/calib reruns); §4 is a decision menu, not an implementation
order.

## 3. Extraction hygiene (what not to price)

- NODE max at N=4200 is 3570 (rep16 d1 double) — a completed
  node, **not** Lmax. The binding number is the censored
  rep32 hidden loss ≥4194. Quoting 3570 as the tree loss
  repeats the t5 §2.2 trap.
- deg_w=0..8 at rep32: inconsistent, residual rhs val=22–45 at
  abs_prec≈2759 (≫T): genuine inconsistency, correctly rejected,
  not precision, not priced.
- deg_w=9: candidate deg_a=9, Mumford remainder vals
  [47,46,42,45,39,41,38,41,31] at abs_precs≈2669–2687, embedded
  loss 1530. **Excluded**: deg_w=9<g=10 is a rejected near-miss
  (true halves here are deg_a=10); remainder vals ~40 at
  abs_prec ~2680 prove it is not the half. Its only use is
  diagnostic (§2, coordinate valuations). Feeding 1530 to any
  formula is the t5 deg_w<g trap.
- deg_w=10=g: the binding failure, hidden ≥4194, saturated.
  Because it is saturated, **no** remaining-tree forecast
  (d2/d3 at rep32, depth, |Y|) can be priced from it: the
  censored excess above 4194 is unknown, and rep16 shows the
  per-depth increment itself is not stable (+2196 in one double
  step vs the +468/depth the reprice assumed). Depth-4 shape by
  t6/t8/t10 analogy is now an unpriced guess for t11, since the
  tree has never passed depth 1 at rep32.

## 4. Algorithm alternatives (decision menu, none authorised)

Ordered by expected conditioning gain per unit of new proof
obligation. Every option that touches the driver changes its sha
and forces toy/calib reruns plus repricing of every curve priced
against it; every option needs its own priced sheet and a
Jason/main decision before any run. **None of these is an N
ladder, and none licenses one**: if Jason/main instead decide to
spend machine time on a larger N, that is a separate explicit
decision, priced from §3's warning that the true rep32 loss and
the remaining tree are both unmeasured — this sheet deliberately
names no next N.

### 4.1 Verify the half without Cantor doubling (highest leverage)

The half candidate Q=[w,r] is already constrained by the (5.3)
identity u²g_t = v² − (−4)^da·a·w², the CRT congruences defining
r, and w | g_t − r². If those identities plus the K₂ square-root
relation provably imply 2Q=P (audit against Stoll Prop. 5.1),
acceptance can check the identities at trust-floor precision
instead of running generic Cantor doubling — deleting the
+2196-bit amplifier entirely. Cost: a proof audit that the
checked identities are sufficient (the current doubling check is
the safety net; replacing it must not weaken acceptance), and
care that identity residuals are checked at ≥T with the same
refusal discipline. This attacks the measured bottleneck
directly and changes nothing about the tree, pairing, or export
format.

### 4.2 Non-monic / scaled intermediate representation

Keep Cantor intermediates un-normalised: carry (a,b) with
a | g_t−b², deg b < deg a, a not necessarily monic, deferring
division by lc(a') and tracking content 2-power factors
symbolically; normalise once at the end, or compare
cross-multiplied. Equivalently, rescale the variable
(Y = 2^k·Z, weighted Mumford coordinates) so the divisor's
coordinates are integral with unit leading coefficients — an
integral-model/cluster change of chart at 2. Cost: substantial
driver surgery in `_cantor_reduce`/`mumford_add` and the degree
decisions that currently key on monic a; every acceptance gate
re-audited. Gain: removes the repeated tiny-lc divisions that
manufacture most of the loss, if the loss is normalisation
artefact rather than intrinsic.

### 4.3 Correlated precision tracking (diagnose bookkeeping first)

Replace per-coefficient abs_prec with affine/Taylor-model error
tracking through the double step, or instrument one rep16 double
to log lc valuations per reduction step. Cheapest option and
purely diagnostic: it splits the +2196 into intrinsic valuation
growth vs uncorrelated-bookkeeping pessimism, which decides
whether 4.1/4.2 can work or the conditioning is intrinsic to the
divisor. Cost: instrumentation run is still a CAS slot needing
main scheduling (one heavy CAS at a time); affine arithmetic in
the Padic layer is real work if pursued beyond diagnosis.

### 4.4 Specialised doubling instead of generic composition

`mumford_double(P)` currently calls generic `mumford_add(P,P)`,
running Euclid gcd(a,a) and gcd(a,2b) on near-common factors.
A dedicated doubling formula (derivative/resultant based, as in
Cantor doubling for h=0) avoids the ill-conditioned gcds.
Cost: new formula + proof/test burden (toy/calib, planted
tests); gain unknown until measured — the failure is in
reduction, not composition, so this may only shave the front of
the amplifier. Natural to combine with 4.2, not standalone.

### 4.5 Newton/Hensel lift of the half in a good chart

Solve 2Q=P directly as equations in Mumford coordinates by
Newton iteration from the deg_w=10 candidate: the differential
of doubling is multiplication by 2 on the tangent space, so
each step should gain precision at a predictable rate with no
deg-20 composite and no reduction chain. Cost: needs a chart
where Q is a smooth point of the coordinate system and the
Jacobian's 2-adic valuation is bounded and known; convergence
certificate replaces the doubling check. Gain: precision cost
becomes ~linear in target bits instead of amplifier-driven.
Risk: if Q sits near the chart's bad locus (the same cluster
that breaks Cantor), Newton inherits the conditioning.

### 4.6 Translate to a better-conditioned representative

Add a known rational divisor to move the class away from the
bad locus, halve/verify there, and correct the pairing vector
by bilinearity. Cost: proof that the translated tree measures
the same q (constancy/disk bookkeeping is the subtle part —
rep32's depth in the disk is exactly what q is measuring, so
the translation must be shown not to change the quantity).
Highest proof risk of the menu; listed for completeness, not
recommended without a theory note first.

### 4.7 Exact / extension-field arithmetic

Represent the half chain over an explicit number field (the
divisors are algebraic, defined by successive halving) and do
exact Jacobian arithmetic there, embedding 2-adically only for
the pairing. Cost: degree growth through the halving tower at
genus 10 is likely prohibitive and this is a heavy-CAS research
project, not a slot. Listed to record it was considered and
priced out of reach without a Jason decision to fund it.

### 4.8 Bypass cond2 halving for t11 via Coleman true-Ann

If the Coleman assembly proves the true annihilator for t11 by
another route, the Stoll q computation for this curve may become
unnecessary. Cost: depends entirely on Coleman progress on other
curves; cond2 alone was never sufficient for t11 anyway
(Coleman true-Ann, GRH removal via δ≤slack=4, theory
identification, Lean wiring all remain). This is a portfolio
decision for Jason/main, not a fix to this driver.

## 5. Decision requested

Jason/main to choose, before any further t11 halving slot:
(a) fund 4.3 diagnosis (one instrumented slot, repriced sheet)
to split intrinsic vs bookkeeping loss; (b) fund 4.1 proof audit
then driver change; (c) defer t11 cond2 behind Coleman (4.8) and
spend slots on curves whose conditioning is measured; or
(d) explicitly authorise a larger-N run as a machine-commitment
decision, accepting §3's unmeasured-loss warning. Until then:
t11 cond2 stays open, GRH-conditional, no export, and the
N=4200 EXIT:4 stands as the record. Nothing committed/pushed/
submitted without Jason approval.

## Friction footer

- Slowed: the binding loss is censored at both rungs (abs_prec
  27 at N=2100, 6 at N=4200, both < T=52), so no rung has ever
  measured the rep32 d1 half/double loss; the reprice forecast
  had to extrapolate a censored bound with stable-increment
  assumptions (+421/+468) that rep16's +2196 double amplification
  then falsified, and the deg_w=9 near-miss (loss 1530) sits in
  the FAIL line as a trap for any formula reading embedded
  losses indiscriminately.
- Guessed: that the deg_w=10 candidate Q itself is
  well-conditioned (its precision is never logged before the
  verification double fails — inferred from the deg_w=9
  candidate at 1530 and rep16's half at 1374); that the +2196
  rep16 amplification is mostly normalisation/gcd artefact
  rather than intrinsic divisor conditioning (4.3 exists to
  test exactly this); depth/|Y| for t11 remain unmeasured
  guesses by t6/t8/t10 analogy.
- Rule: when a double-back verification step's amplification
  (double − half) exceeds the per-v₂ input step by >4× at any
  completed node, treat the next rep's loss as unpriceable by
  linear extrapolation — the amplifier, not the input, is the
  conditioning — and route to algorithm diagnosis (verify
  without doubling, scaled coordinates, correlated tracking)
  instead of pricing another N from censored bounds.
