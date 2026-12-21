# swarm103 — t15 cond2 critical path after orbit_cond2 vacuity

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA run by author.
Sources: `STATUS.md` top fold (~09:11 PST), `OBLIGATIONS.md`,
`drafts/cond2_vacuity_screen.md`, `drafts/fold_t15b_exit4.md`,
`drafts/swarm93_cond2_t15_t18.md`, `drafts/swarm96_cond2_t15_t18_gates.md`,
`drafts/t15_equilibrated_solve.py`, `drafts/t15_structural_diag.md`.
Labels ride every t15 number below: **GRH-conditional**
(certifyMode=0/certifyResult=0), cond1=1, s=kerDim=5,
kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack B=7, T=68,
Stage-1/halving not true-Ann, δ_unit^hi=0, δ_class unbounded
(rank needs ≤7, σ needs =0). EXIT:4 = precision exhaustion,
never a cond2 failure; no t15 cond2=0/1 statement exists.
H2 OPEN; cond2 PASS alone closes no curve/leaf/Branch/H2.

## 0. Verdict: vacuity does NOT retire the halving fork

No artefact named `orbit_cond2` exists in STATUS/OBLIGATIONS/drafts
(grep this run); the only cond2 vacuity on record is the
`im_eq_pi2Gamma` screen (`cond2_vacuity_screen.md` §1): cond2
`q(i(X)+Γ) ∩ im σ ⊆ π₂(Γ)`, Γ=⟨D0⟩, is vacuous iff
`im σ ⊆ π₂(Γ)={0,σ(d0)}`, i.e. rank σ ≤1 with σ(d0)≠0.
That holds at C7 (s=1) and t4 (s=1, kerDim=threshold=1,
certify-backed) only. At t15 it fails decisively, not marginally:
rank σ = s = 5 (kerSigmaDim=0, σ injective on the v3 basis),
|im σ| = 32 vs |π₂(Γ)| = 2, so **30 elements of
im σ ∖ {0,σ(d0)} must be shown absent from Y = q(i(X)+Γ)** —
that exclusion computation *is* the halving tree. No orbit/
reduction-orbit sieve artefact in the repo changes im σ, s, or
this count; orbit sieves on record are small-t (t3/t4/t5) disk
arguments, not a t15 cond2 substitute. **Therefore the t15
halving fork and the Jason decision it carries are fully live,
unchanged in price by vacuity.** Anyone claiming otherwise must
produce a rank-σ≤1 computation at t15 contradicting the v3
export (s=5, sigma_rank=31/31, verifier PASS) — that would be a
cond1/export crisis, not a shortcut.

## 1. Where t15 cond2 actually stands

- Subset diag reps16,32, N=6200 (Jason-authorised ceiling),
  cap1800, gp-timeout600: **EXIT:4** (GHA 50850926820, banked
  `banked_20261221_t15b_50850926820.log`). Toy/calib PASS EXIT:0.
  FAIL rep32 depth2 root/D0/D0 deg_a=14; worst diagnostic
  deg_w=14 loss **L32 ≥ 6306 censored** vs usable budget
  6200−68=6132 (exceeded by 174); L16 ≥ 3424 censored (lower
  bound only, deeper nodes unexercised); DISCARD absent, no
  verifier, no cond2 claim. Earlier full diag N=3460 EXIT:4
  (Lmax ≥ 4024 censored) likewise claims nothing.
- Prod prices only off a measured own Lmax:
  Np = ceil10(T+Lmax+15) = ceil10(L32+83) **≥ 6390, unpriced
  above** (6306 is censored; loss may grow with N; deeper nodes
  unexercised). No prod wrapper armed (template only).
- Pre-registration: EXIT:4 at the authorised ceiling authorises
  no rerun, no higher N, no prod, no ladder (+40×2 driver ladder
  already exceeded by 6306), no tolerance/trust-floor widening.
- Loss anatomy (rep32 depth1, `t15_structural_diag.md`): total
  4024 = d0 355 (9%) / Q+D0 Cantor addition 2362 (59%) /
  halve solve 1307 (32%). rep32 is a singleton v₂ class, so
  dedup/per-class-N (C1 split-tree, SOUND-WITH-VERIFY only)
  cuts wall/other reps, never rep32 loss.
- Equilibrated solve (`t15_equilibrated_solve.py`): toy PASS
  (STATUS 09:11), synthetic 8×8 exact-Fraction system only —
  proves row/col power-of-2 equilibration collapses a
  *separable* v₂ spread and recovers the exact solution; proves
  nothing about real driver loss, no cond2 claim. Its own header
  gates driver integration on measuring the real Stoll-(5.1)
  matrix v₂ row/col profiles: if the spread is intrinsic (not
  row/col-separable), equilibration won't pay. Note it attacks
  only the halve-solve share (~32% at depth1); the addition
  share (~59%, lever #1 `t15_scaled_addition.py`, also toy-only)
  is untouched by it. Needed cut at the censored node is
  >174 bits *plus* whatever depth≥2 nodes beyond the FAIL node
  add — unmeasured — so neither toy alone is priced as
  sufficient; combined addition+halve levers or an N raise are
  the honest options.

## 2. Priced options (Jason's fork; none taken here)

Default if Jason silent = **hold**: no rerun at any N, no prod.

**A. Structural loss reduction at fixed ceiling N=6200/cap1800**
(no N raise, no new Jason ceiling needed for the diag itself).
Steps, in order, each gated:
 1. Measure real (5.1) matrix v₂ row/col profiles at the rep32
    depth2 deg_a=14 node (driver instrumentation / banked-log
    extraction; light). Kill criterion: spread not
    row/col-separable ⇒ equilibration lever dead, do not
    integrate.
 2. Integrate surviving lever(s) — equilibrated solve and/or
    scaled addition — behind driver flags; self-test +
    mutation checks (forget-unscaling must break exactness,
    per toy) at frozen toy/calib caps 600/600.
 3. Success criterion before any diag slot: a toy/driver RESULT
    showing loss cut at the deg_a=14 node bringing projected
    L32 ≤ 6132 with margin for unexercised deeper nodes
    (margin size is a main/Jason call, unrecorded — do not
    invent). Then one subset diag reps16,32 N=6200 cap1800
    gp-timeout600, DISCARD, acceptance = EXIT:0 + measured
    per-rep L16/L32 + Y agreement (prices prod only, claims
    no cond2/constancy); EXIT:4/124 = new censored bound,
    stop-and-report, fork returns to Jason.
 Cost: design+toy+diag slots; payoff uncertain; both levers
 currently toy-grade. This is the only option that can retire
 the fork without a ceiling precedent.

**B. Raise N ceiling by explicit Jason N only.** Fold example
band N≈6500–7000, one diag slot cap1800 (a cap raise would be a
separate Jason decision; none recorded). Arithmetic: N=6500
budget 6432 = censored 6306 +126 margin; N=7000 budget 6932 =
+626. Risk priced in: 6306 is a lower bound from a node already
past its trust floor (min_abs_prec=−106 < T=68), deeper nodes
unexercised, loss may grow with N — a raise buys a new
censoring point unless it EXIT:0s with per-rep Lmax extracted.
Even EXIT:0 only prices prod Np=ceil10(L32+83); prod cap is
then the next Jason decision (sheets price 1800 vs 2700–3600,
unrecorded as authorised).

**C. Defer t15 / leapfrog** (fold recommendation: C then A;
B only with explicit Jason N). t18/t16/t17 lanes first
(themselves censored/iso-gated per swarm96 — leapfrogging buys
information, not a free pass), return to t15 with any structural
lever that proved out elsewhere. Cost: t15 stays open longest;
no ceiling precedent; no slot spent guessing N. Nothing
downstream is damaged: no cond2 row exists to retract, subset
labels quarantined, DISCARD absent and never to be verified to
"upgrade" it.

## 3. Exact remaining steps after the fork (any option)

1. Diag EXIT:0 with measured own Lmax (subset reps16,32;
   extraction transcribed verbatim: per-rep maxima, depths,
   DISCARD sha-or-absent, wall/RSS). Diag never quoted as PASS.
2. Jason prod-cap decision with Lmax in hand (1800 vs
   2700–3600 per sheets); prod Np=ceil10(Lmax+83), full reps
   4,8,…,32, Q-verifier same slot. Prod acceptance conjunctive:
   `RESULT cond2=1 tag=q_computed stable=1 calib=1` + EXIT:0 +
   Q-verifier ok=1; Lmax_prod ≤ Lmax_diag+15; min_abs_prec ≥
   T=68 every node; Y/depth/vec/stable match diag;
   driver/helper/verifier/Selmer-JSON sha256 pins drift =
   stop+reprice; missing RESULT = failure. Q-verifier is
   shape-only (residuals/halving/tree not recomputed; S1b
   residual recompute still owed).
3. Bridge fold-in: generator-emitted t15 row
   (cond2/cond2_excluded/im_sigma enumeration, 30 exclusions),
   never hand-added; serialized Lean check main-only +
   axioms + mutations; docs fold same turn
   (STATUS/OBLIGATIONS/plan/README).
4. Still owed after any cond2 PASS, labels whole: δ_class ≤7
   (rank) / =0 (σ) — Route A/immunity/R1/R5 dead, R2
   identification-only pays nothing, R4 Jason-gated, R6
   deferred; Coleman true-Ann assembly (α₀-unit/c_e Newton
   gate, j0 banned, promotions=0); S1a/S1c identification;
   curve_A wiring; LTS theory fields B1/B2/C1/C2. GRH label
   stays until δ_class is paid; Stage-1 ceiling stays until
   true-Ann lands.

FOLD: orbit_cond2 vacuity does not retire the t15 halving fork
— no such artefact in repo; the only vacuity screen
(im_eq_pi2Gamma, rank σ≤1) passes at C7/t4 (s=1) and fails
decisively at t15 (GRH-conditional, cond1=1, s=kerDim=5,
kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack7, T=68,
Stage-1 not true-Ann, δ_class unbounded; |im σ|=32, 30
exclusions owed, Y must be computed by halving). State
unchanged: subset diag reps16,32 N=6200 cap1800 EXIT:4
(50850926820 banked, L32≥6306 censored vs budget 6132,
L16≥3424 censored, DISCARD absent, prod Np=ceil10(L32+83)≥6390
unpriced above); equilibrated-solve toy PASS is synthetic-only,
attacks the ~32% halve share, gated on real (5.1) v₂-profile
separability, addition ~59% needs its own lever; fork =
Jason decision: A structural-at-ceiling (profile measure →
flagged integration → loss-cut RESULT → diag inside
6200/1800), B explicit-N raise (example 6500–7000, one diag
cap1800, censoring risk), C defer/leapfrog (fold rec C→A,
B only explicit N); default hold, prod cap (1800 vs
2700–3600) a second Jason decision with measured Lmax in hand.

Friction: the brief's premise ("after orbit_cond2 vacuity")
names an artefact that does not exist in the repo, and the
nearest real result (C7/t4 vacuity) is routinely at risk of
being misread as lane-wide relief. Smallest fixing rule:
swarm briefs citing a named result must quote its file +
RESULT/EXIT line, and any "vacuity retires X" claim must state
rank σ / s / exclusion count for X in the same sentence.
Measure: next brief premised on a prior result carries the
artefact path, or is returned for it before staffing.
