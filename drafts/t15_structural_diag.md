# t15 structural diagnosis — v2-class slopes vs t11, rescaling / precision-allocation options (swarm46 2/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; generator/bridge Lean untouched (main L1); nothing
committed/pushed/submitted. **No run is authorised by this sheet.**
Every test below is a pre-registered prediction for a future
main/Jason-priced slot, or desk arithmetic on logged integers.

Sources: `drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`
(EXIT:4, N=3460, budget 3392, T=68), `drafts/t15_exit4_fork.md`,
`drafts/halving_t11_diag_v7_n4200_20261220.log` (EXIT:0,
Lmax=3958), `drafts/t11_conditioning_diagnosis.md` (v6 mechanism),
`drafts/halving_conditioning_survey.md`, driver header of
`drafts/stoll_halving_v7.py` (read-only).

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, Branch A
reps 4,8,12,16,20,24,28,32. EXIT:4 is precision exhaustion,
**never a cond2 failure**; no t15 cond2 claim exists. t11 labels:
GRH-conditional, cond1=true s=kerDim=4, e=21, g=10, T=52.

**Verdict. (1) t15 is the same mechanism as t11-v7, amplified
~1.9x at depth 1 — not a new failure mode, and not the t11-v6
Cantor-double amplifier (v7's Stoll-5.1 certificate already
removed that; t15's verify residuals are nowhere near binding).
(2) The loss is generated in two places in fixed proportions:
the Q+D0 Cantor addition (~59% of the rep32 d1 loss) and the
halve solve itself (~32%); depth-0 is only ~9%. Any structural
fix must attack the addition first. (3) The logged coefficient
valuations are exactly weighted-homogeneous with weight 2
(a_i val ~ 2(g-i), b_i val ~ -2i), so a Y=4X rescaling makes
every logged coefficient a unit — but relabelling alone buys
<=28 bits; rescaling only pays if the scaled-coordinate
arithmetic avoids the divisions that charge the loss, which is
testable on synthetic data before any t15 slot. (4) The cheapest
certain win is precision allocation across v2 classes (per-class
N), which cuts wall, not rep32 loss. (5) The fork sheet's
Lmax ~5040-5829 (absolute-increment transfer) and a slope-scaled
transfer (~7000-7500) disagree by >1500 bits; rep16's d2/d3
increments discriminate between them at roughly half the rep32
price, and that measurement should precede any rep32 N commitment.**

## 1. Slope decomposition: t15 vs t11 (v7 both, stage-aligned)

Loss = NODE `loss_from_N`; t15 rep32 d1 half 4024 is the embedded
deg_w=14=g candidate loss (min_abs_prec=-564), per fork sheet §0
extraction — NODE max 2717 alone understates. Note 4024 is a
*tracked* loss (Padic abs_prec goes negative through divisions),
not a censoring point like t11-v6's >=4194: prediction P0 below.

| stage (by v2 class 2/3/4/5) | t15 | t11 | slope/step t15 | t11 | ratio |
|---|---|---|---|---|---|
| d0 half | 24/133/244/355 | 24/101/180/259 | +110 | +79 | 1.39 |
| d1 input (Q+D0) | 79/957/1837/2717 | 63/529/997/1465 | +879 | +467 | 1.88 |
| addition increment (input - d0 half) | 55/824/1593/2362 | 39/428/817/1206 | +769 | +389 | 1.98 |
| d1 half | terminal/1031/2524/4024 | terminal/623/1374/2153 | +1497 (v2 3->5) | +765 | 1.96 |
| halve increment (half - input) | -/74/687/1307 | -/94/377/688 | accel. +613/+620 | +283/+311 | ~2.0 |

Reading:

- **d0 slope ratio 1.39 = degree ratio 29/21 = 1.38.** Depth 0 is
  ordinary degree scaling; nothing anomalous.
- **Depth-1 slopes ratio ~1.9-2.0, well above degree scaling.**
  The anomaly is entirely in the two depth-1 operations, and it
  hits both (addition 1.98x, halve 2.0x) by the same factor.
  A single shared cause feeding both is more plausible than two
  independent 2x degradations: both operate on the same
  ill-conditioned Mumford coordinates of Q+D0 / its half.
- **Proportions are invariant**: rep32 d1 loss splits
  d0/addition/halve = 355/2362/1307 (9%/59%/32%) at t15 vs
  259/1206/688 (12%/56%/32%) at t11. Same machine, bigger toll.
- **Within-class identity is exact at t15** (4=12=20=28, 8=24, to
  the bit, pairing vectors included), unlike t11-v6 where reps
  8/24 diverged at d1 (623/627). v2 class is the whole story at
  t15 so far; rep-specific digits are not yet being amplified.
- **Verify is not binding**: t15 verify residual_min_abs_prec
  3406/2863/2318/1773 (d0) and 2399/472 (d1 reps 8/16) vs
  candidate min_abs_prec 3436/3327/3216/3105 and 2429/936.
  The deg_w=14 candidate dies in the solve (min_abs_prec=-564)
  before verification. Do not re-litigate 4.1-style verify
  replacement for t15; v7 already did it.
- **Halve increment accelerates in v2** (74 -> 687 -> 1307;
  second difference ~+617) while addition increment is affine
  (+769/step). Extrapolating d2/d3 halve increments affinely is
  therefore unsound in the optimistic direction; t11's d2/d3
  halve increments (rep32: +407, +114) decelerated by depth even
  though its d1 increment accelerated by v2. Depth-deceleration
  vs v2-acceleration are different axes; only rep16 measures the
  t15 depth axis cheaply (§4, test T1).

## 2. Coefficient structure: exact weight-2 homogeneity

The deg_w=13 near-miss candidate at rep32 (excluded from pricing;
remainder vals 44-65 at abs_prec 639-665 prove it is not the
half) logs full coefficient data. Desk arithmetic:

- a_vals = [27,24,28,23,20,17,18,15,11,8,9,6,3,0];
  a_i - 2(13-i) = [1,0,6,3,2,1,4,3,1,0,3,2,1,0] — all in [0,6].
- b_vals = [0,0,-4,5,-7,-6,-10,-10,-16,-16,-20,-19,-24];
  b_i + 2i = [0,2,0,11,1,4,2,4,0,2,0,3,0] — all in [0,4]
  except b_3 (scaled val 11 = accidentally near-zero, harmless).
- Relative precision (abs_prec - val) is near-uniform:
  a: 710-717 (leading coeff exact), b: 653-664. The candidate
  is known to ~660 relative bits; min_abs_prec=639 is just
  b_12's val=-24 offset. **Absolute-precision bookkeeping is
  not hiding a well-conditioned candidate here, and a
  relative-precision trust criterion would buy at most
  max|val| ~ 24-28 bits** — hygiene, not a fix (option O4).
- Interpretation: roots of a sit at v2(Y) ~ 2 (cluster near
  Y=0), b_i Y^i = O(1) termwise. The rescaling Y = 4X,
  a~(X) = 4^-g a(4X), b~(X) = b(4X) makes every coefficient a
  unit or near-zero. Same weight at t11 (deg_w=9 candidate:
  a_vals up to 19 ~ 2*9+1, b_vals down to -16 = -2*8), so
  weight 2 is a Branch-A/disk property, not t15-specific;
  t15's extra loss is the longer coefficient chain (g=14 vs
  10) compounding the same per-step toll, consistent with the
  ~1.9x depth-1 slope ratio exceeding the 1.4x genus ratio
  (toll compounds superlinearly in chain length — hypothesis,
  test T3).

Caveat: deg_w=13 is a rejected candidate, not the half. Its
valuation pattern is evidence about the coordinate chart near
the true half, not about the half itself; the deg_w=14
candidate's coefficients are not logged (only min_abs_prec).
Logging them is part of test T2.

## 3. Options to reduce loss or wall (none authorised)

Ordered by expected gain per unit of new proof obligation.
Any driver change changes the sha, forces toy/calib reruns and
repricing of curves priced against it, and needs its own priced
sheet + Jason/main decision. No option below licenses an N
ladder, a widened trust floor, or an in-slot cap change.

### O1. Per-v2-class precision allocation (wall win, certain, no loss change)

Reps are independent trees; only rep32 needs the full N.
Allocate N by class from measured d1 losses + t11 depth-axis
increments, e.g. (judgement, to be priced properly):
v2=2: N~160 (terminal, Lmax=79 measured); v2=3: N~1200
(d1 half 1031 + ~80 d2 tail by t11 rep8 analogy +T+guard);
v2=4: N~3700-4200 (d1 half 2524 + d2/d3 tail, §4 T1 range);
v2=5: N per T1 outcome. Four of eight reps then run at ~5% of
rep32's N, two at ~20%. Pairing vectors need only T=68
trustworthy bits per rep, and stability is per-rep (N, N+10).
Blockers are bookkeeping, not mathematics: driver takes one
global --N, constancy/export schema records one N, calibration
runs on reps[0]. Falsifiable desk test T4: audit every consumer
of ctx.N for cross-rep coupling; prediction is none in the
tree math, several in export/constancy labelling — each must be
shown to record per-rep N or the export wears a false label
(same trap as fork sheet Option B subset constancy).

### O2. Specialised Q+D0 addition in scaled coordinates (loss win, highest leverage)

Addition is 59% of rep32 d1 loss and its slope is exactly
affine (+769/v2 step), i.e. a fixed toll per unit of cluster
tightness. D0 is a fixed degree-2 divisor; generic Cantor
composition+reduction (deg-16 composite, reduction
a'=(g_t-b^2)/a, monic normalisation) is overkill. Two coupled
changes: (a) compose with deg-2 D0 directly; (b) carry the
reduction in weight-2 scaled coordinates (Y=4X) with
non-monic a' and symbolic content 2-power, normalising once
at the end — in scaled coordinates the leading coefficients
that currently charge val ~2 per degree step are units.
Risk: scaled model g~(X)=g_t(4X) has coefficients
1 + sum 2^(2+2i) X^i, leading val 60; naive reduction in that
model trades one tiny/huge-lc division for another. The gain
exists only if the implementation keeps weighted degree and
defers normalisation; a literal variable substitution in the
existing code is predicted to gain ~0 (test T3 discriminates).
Proof burden: addition formula correctness + acceptance gates
re-audited; pairing/export unchanged if output Mumford data
is converted back and re-verified by the existing cert.

### O3. Instrument first: split the two increments (diagnosis, cheapest)

Current logs cannot say where inside addition (composition
gcd/CRT vs reduction vs normalisation) the 2362 goes, nor
inside halve (squarefree split vs K2 sqrt vs (5.1) linear
system vs CRT r) the 1307 goes. One instrumented diag (future
slot, priced separately) logging per-substep min_abs_prec,
lc valuations per reduction step, and (5.1) system determinant
valuation would split intrinsic vs bookkeeping loss.
Pre-registered predictions T2: if sum of reduction lc
valuations ~ addition increment, O2's normalisation theory is
right; if the (5.1) determinant val ~ halve increment and
grows ~+620/v2 step, the halve loss is intrinsic to the
linear system in these coordinates and only O2-style rescaling
of the system (row/column 2-power equilibration — mathematically
free, since it is exact diagonal scaling) or a Newton lift
(O5) can cut it. Equilibration note: diagonal rescaling of a
Padic linear system changes tracked abs_prec without changing
the solution; if the solver currently charges full determinant
val to every unknown while the true unknowns have the
weight-2 valuation pattern, equilibration recovers the
difference. This is the single most promising *halve-side*
idea and it is testable on synthetic systems (T3).

### O4. Relative-precision trust criterion (<=28 bits; do not sell as a fix)

Replace/augment min_abs_prec >= T with per-coefficient
abs_prec - val >= T' plus a pairing-specific bound. Gain
bounded by max negative val (~24 at deg 13, ~28 expected at
deg 14). Worth doing only bundled with O2/O3 driver work;
alone it does not move any N decision. Falsified as a main
fix already by §2 arithmetic.

### O5. Newton/Hensel lift of the half in scaled chart

Differential of doubling is x2 on the tangent space; in
weight-2 coordinates where Q's coefficients are units, Newton
should gain precision at a predictable rate with no deg-28
composite. Cost: chart smoothness + Jacobian valuation bound
+ convergence certificate replacing/augmenting the 5.1 cert.
Risk: if Q sits near the chart's bad locus (the same cluster),
Newton inherits the conditioning — §2 says the cluster is
exactly a weight-2 scaling artefact, which is the optimistic
reading; T3's synthetic test bears on this too.

### O6. Correlated (affine) precision tracking

Per-coefficient abs_prec charges full v2(lc) on every division
even where numerator errors are correlated and cancel. §2's
near-uniform relative precision (~660 across all coefficients)
is consistent with either genuine uniform loss or uniform
bookkeeping pessimism — logs cannot distinguish. Affine
tracking through one addition+halve would. Real Padic-layer
work; only if T2 shows lc-valuation sums exceeding the
increment they supposedly explain (pessimism signature).

### O7. Park t15 / Coleman backup (portfolio, unchanged from fork sheet)

Fork sheet Options B/C and decision points stand. This sheet
adds: B should be rep16-first (T1), not reps-16+32 together,
because rep16 discriminates the Lmax transfer rule that
prices rep32; running both in one slot spends the rep32 half
before knowing its N.

## 4. Falsifiable tests (pre-registered; none authorised here)

- **P0 (tracked vs censored).** At any future N' > 4024+68,
  rep32 d1 half candidate min_abs_prec = N' - 4024 exactly
  (loss N-invariant, as on completed curves). If instead it
  saturates near a fixed abs_prec, 4024 was censored and all
  slope arithmetic in §1 is a lower bound — reprice everything.
- **T1 (transfer-rule discriminator; rep16-only diag).**
  Measure rep16 d2 input/half and d3 input losses.
  Absolute-increment transfer (fork sheet) predicts
  rep16 tail (d1 half 2524 -> terminal) ~ +557 (t11 rep16
  tail), terminal ~3080. Slope-scaled transfer predicts
  tail ~ +1060 (1.9x), terminal ~3580. The two predictions
  differ by ~500 bits, far above log noise (exact integers).
  Outcome prices rep32: absolute -> Lmax ~5040-5830 (fork);
  scaled -> Lmax ~7000-7500, in which case no cap-1800 full
  tree exists at any N and O1/O2 become mandatory, not
  optional. Also records t15 depth/|Y| shape for v2=4.
  Diag-only, export discarded, no constancy claim (fork B
  caveats apply verbatim).
- **T2 (instrumentation).** Per-substep min_abs_prec + lc
  vals + determinant val + deg_w=g candidate coefficient
  vals/abs_precs, on reps 16 and 32 at d1. Predictions:
  (a) deg_w=14 candidate vals follow weight-2 pattern
  (a_i - 2(14-i) in [0,6], b_i + 2i in [0,4] up to near-zero
  outliers); if not, §2's chart diagnosis is wrong.
  (b) Addition increment 2362 is dominated by reduction
  normalisation steps, not composition gcds.
  (c) Halve increment 1307 is dominated by the (5.1) linear
  solve, with determinant val growing ~+620/v2 step.
  Any of (a)-(c) failing redirects O2/O3 as noted there.
- **T3 (synthetic, no curve slot).** Planted Mumford data with
  exact weight-2 valuation pattern at g=10 and g=14, known
  half/addition by construction; run generic vs scaled/
  equilibrated arithmetic offline (unit-test scale, main to
  schedule; not a heavy CAS slot). Predictions: generic loss
  slope in g is superlinear (toll compounds), scaled/
  equilibrated loss is O(g) with small constant. If scaled
  loss is still ~700+/step-equivalent, conditioning is
  intrinsic to the divisor, O2/O5 are dead, and the honest
  options are O1 + cap decision or O7.
- **T4 (desk audit for O1).** Enumerate ctx.N consumers;
  prediction: tree math is per-rep separable, export/
  constancy/calibration labelling is not. O1 is implementable
  iff every non-separable consumer can record per-rep N
  without weakening a gate.

## 5. Recommendation (for Jason/main to override)

Sequence: T4 desk audit + T3 synthetic (no slot) in parallel
with fork-sheet C; then T1 rep16-only diag to fix the transfer
rule; only then price rep32 (fork B remainder) or commit to
O2/O3 driver work. Do not price a full-tree or rep32 N from
the fork sheet's 5040-5829 range until T1 lands — §1 shows
the slope structure that produced t15's d1 numbers is the
scaled one at every measured stage, so the burden of proof is
on absolute transfer. Nothing committed/pushed/submitted
without Jason approval.

## Friction footer

- Slowed: stage-aligned t11-v7 numbers had to be re-extracted
  from the raw log (the conditioning diagnosis on file is v6,
  whose mechanism v7 removed — quoting it for t15 would
  misdiagnose); deg_w=g candidate coefficients are not logged,
  so §2 rests on the deg_w=13 near-miss pattern.
- Guessed: superlinear-in-g toll compounding (from two curves,
  g=10/14, one slope ratio); O1 per-class Ns and T1 tail
  predictions are labelled judgement/analogy, not measurements;
  depth/|Y| shape for t15 assumed t11-like, unmeasured past d1.
- Rule: every halving diag sheet quotes the stage decomposition
  (d0 / addition increment / halve increment) and v2 slopes
  alongside Lmax, and FAIL diagnostics log the deg_w=g
  candidate's coefficient vals/abs_precs (not only deg_w<g
  near-misses) — the binding candidate is currently the only
  one whose structure cannot be inspected from the log.
