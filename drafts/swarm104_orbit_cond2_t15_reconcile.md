# swarm104 — orbit_cond2 vs swarm103 t15: reconciliation (VERIFY, light)

Date: 2026-12-21. Light only: read the three named files, re-ran
`drafts/orbit_cond2.py` under `timeout 120` (wall ~2.5s, EXIT:0).
No git/Lean/heavy/GHA.

Existence check first: `drafts/orbit_cond2.py` EXISTS (11713 bytes,
259 lines, mtime Dec 21 19:50 UTC), alongside
`drafts/swarm103_t15_cond2_next.md` (9949 bytes, 19:54 UTC) and
`drafts/swarm103_crack13_16_fold.md` (6010 bytes, 19:54 UTC).
So the artefact predates the swarm103 files' own mtimes by ~4 min;
swarm103_t15's "no such artefact" was already false at write time
(stale/concurrent grep, or grep scoped to STATUS/OBLIGATIONS before
the drafts/ landing was visible to it).

## 1. Exact definitions: the two Gammas are different objects

Both sides use the same cond2 shape (repo pairing coordinates,
`cond2_vacuity_screen.md` §1 as generalised in orbit_cond2.py):

    cond2:  q(i(X) + Gamma) ∩ im(sigma) ⊆ pi2(Gamma),
    pi2(Gamma) := sigma(span of Gamma generator coordinates in F2^kerDim).

- **Original screen (swarm103_t15, tag `im_eq_pi2Gamma`):**
  Gamma = <D0> only (rational-point generator). Then
  pi2(Gamma) = {0, sigma(d0)}, |pi2| = 2, and vacuity needs
  im(sigma) ⊆ {0, sigma(d0)}, i.e. rank(sigma) ≤ 1. At t15
  rank(sigma) = s = kerDim = 5, |im(sigma)| = 32, so 30 elements
  of im(sigma) ∖ {0, sigma(d0)} would have to be excluded from
  Y = q(i(X)+Gamma) by computing q — that exclusion computation
  is the halving tree. This arithmetic is CORRECT, given
  Gamma = <D0>.
- **Enlarged Gamma (orbit_cond2.py, tag `im_eq_pi2Gamma_enlarged`):**
  Gamma_enlarged = <D0, D_d> where D_d are the cyclotomic orbit
  divisors (u = Phi_d; families A: d | 2t−1, v = 1; B: d | 2t−3,
  v = 2y+1; C: d | 2t, 3 | d, v = 2y^(d/3)+1) on
  C_t: X^2 = f_t(y) = 4·R_{2t}(y) − 3, with exact identity
  Phi_d | v^2 − f_t over Z re-verified per family, delta(D_d)
  coordinates via orbit_coords' dyadic local square-class log +
  exported pairing matrix (no CAS/nfhilbert), D0 calibration
  delta(D0) = −z reproducing d0Coords/sigmaD0, relation checks
  sum_A coords = sum_B coords = d0Coords, sigmaMatrix =
  P·kernelBasis, ker(Aamb) ⊆ ker(P), coordinate ambiguity dim 0.
  If the generator coordinates span all of F2^kerDim then
  pi2(Gamma_enlarged) = im(sigma) AS SETS, so the cond2 inclusion
  holds for every q-set Y, computed or not. Nothing about
  im(sigma), s, or rank(sigma) changes; pi2(Gamma) grows from
  2 to 32 elements. swarm103's demand that vacuity requires a
  rank-σ≤1 computation contradicting the v3 export is therefore
  a false dichotomy: it fixed Gamma = <D0> as immutable.

## 2. Numbers from the code (re-run this session, EXIT:0)

t15 (branch A, genus 14): kerDim = 5, span_enlarged = 5,
basis = D0, D3, D6, D9, D15. Orbit coords printed:
D3 (BC, phi=2) [0,1,1,1,0]; D6 (C, phi=2) [1,0,0,0,0];
D9 (B, phi=6) [0,0,0,1,1]; D15 (C, phi=8) [0,0,1,0,0];
D27 (B, phi=18) [0,0,0,1,0]; D29 (A, phi=28) [0,1,1,1,1];
D30 (C, phi=8) [1,1,0,0,0]. rank_sigma = 5, kerSigmaDim = 0
(cond1 automatic even before enlargement; cond1_enlarged = 1),
|pi2_enlarged| = 32 = |im_sigma|, pi2_eq_im_sigma = 1,
cond2_vacuous = 1, q_computed = 0, extra_old_Gamma_D0 = 30,
mutations_rejected = 10 at t15 (dropping or zeroing any basis
generator breaks span-fullness and pi2 = im(sigma)).
Labels: isoUsed = 0, certifyResult = 0, GRH = 1,
omittedModelBadPrimes = [], export_sha256 = ab73496125d1…

C13 (branch B, genus 12): kerDim = 2, span_enlarged = 2,
basis = D0, D5 (D5 [1,0], D23 [1,1], D25 [0,1]),
|pi2_enlarged| = 4 = |im_sigma|, extra_old = 2,
mutations_rejected = 4, isoUsed = 0, certifyResult = 0, GRH = 1,
omittedModelBadPrimes = [269] (completeness debt stands),
export_sha256 = b7140d9146ae… C13 cond2 had already landed via
q_computed halving; this is an independent vacuity route.

Quoted RESULT line from the re-run (verbatim):

    RESULT orbit_cond2 C13_ker=2 C13_span=2 C13_basis=D0,D5 t15_ker=5 t15_span=5 t15_basis=D0,D3,D6,D9,D15 cond1_enlarged=1,1 cond2_vacuous_enlarged=1,1 tag=im_eq_pi2Gamma_enlarged q_computed=0 halving_needed=0 extra_old=2,30 mutations_rejected=14 isoUsed=0,0 certifyResult=0,0 GRH=1,1 c13_omitted269_debt=1 t15_omitted_none=1 stage1_not_true_ann=1 delta_paid=0 closes=0

swarm103_crack13_16_fold.md already states this correctly:
"if Gamma coords span all of F2^kerDim then pi2(Gamma)=im(sigma)
and cond2 is vacuous, q not computed. That already pays at
full-span slices (C13 2/2, t15 5/5; t15 halving fork moot for
cond2 if labels accepted; delta_paid still 0, GRH/iso/completeness
labels stand, no Lean row emitted there)." Its RESULT line:

    RESULT swarm103_crack13_16_fold baseline_span=t17:3/5,t18:9/11,C19:3/6 enlarged_span=t17:3/5,t18:9/11,C19:4/6 new_generator=D14@C19(t=5mod7) cyclotomic_search_dead_t17_t18=1 saturated_targets=none delta_paid=0 closes=0 grh=1 EXIT:0

swarm103_t15_cond2_next.md has no RESULT line; its FOLD claims
"orbit_cond2 vacuity does not retire the t15 halving fork — no
such artefact in repo; … |im σ|=32, 30 exclusions owed, Y must
be computed by halving" and prices options A/B/C (structural
loss reduction at N=6200 / explicit-N raise 6500–7000 / defer)
off the subset-diag EXIT:4 at N=6200 (L32 ≥ 6306 censored vs
budget 6132). Those diag numbers are not in dispute; their
relevance to cond2 is what collapses.

## 3. Does vacuity hold, under what labels?

YES, as a finite F2 statement relative to the exported sigma /
computed (fake) Selmer kernel, at both C13 and t15, tag
`im_eq_pi2Gamma_enlarged`, q not computed. Labels that ride it
(from the script header, all pinned/asserted in code):
GRH-conditional ambient at both slices (certifyResult = 0;
delta_class owed — if the true Selmer group exceeds the computed
kernel, span-fullness in the computed kernel does not by itself
give rank equality); isoUsed = 0 both; C13 omitted model-bad
prime [269] completeness debt stands; t15 omittedModelBadPrimes
= []; Stage-1 / not true-annihilator; Coleman true-Ann assembly
still owed (logs of the enlarged generators; Mumford reduction
owed where phi(d) > g — note the t15 BASIS D0/D3/D6/D9/D15 has
phi = −/2/2/6/8 ≤ g = 14, so the basis itself avoids that step;
only the non-basis D27/D29 exceed g); no Lean bridge row emitted
by orbit_cond2.py; delta_paid = 0, closes = 0, H2 open.

## 4. Is the halving fork retired?

Retired as a computation, contingent as a definition:
- The 30 exclusions are owed ONLY under Gamma = <D0>. Under
  Gamma_enlarged there are 0 exclusions and q is never computed,
  so swarm103's fork (A structural-at-ceiling / B N-raise /
  C defer, plus the downstream prod-cap decision) should NOT be
  spent on t15 cond2. The N=6200 EXIT:4 diag is moot for cond2.
- What remains is not halving but acceptance + assembly: (i) main/
  Jason acceptance that Gamma_enlarged (orbit-divisor classes,
  not only rational points) is the Gamma in the Stoll cond2
  statement as formalised — if the bridge definition hard-codes
  Gamma = <D0>, the fix is a bridge redefinition / generator-
  emitted row with tag im_eq_pi2Gamma_enlarged, not a halving
  run; (ii) Lean bridge row emission + serialized check +
  mutations (none emitted yet); (iii) the standing labels above:
  delta_class (rank ≤ slack / σ needs = 0), Coleman true-Ann
  logs of enlarged generators, GRH label until delta is paid.
  Until (i)+(ii) land, quote it as "cond2 vacuous under enlarged
  Gamma, GRH-conditional, Stage-1, Lean row owed", never as
  "t15 cond2 landed/closed".

## 5. Who was wrong and why

- swarm103_t15_cond2_next.md: wrong on existence (artefact
  exists, mtime 4 min before its own file) and wrong on the
  inference (vacuity ⇒ rank σ ≤ 1). Root cause: it priced cond2
  under the standing Gamma = <D0> staffing assumption and treated
  the original im_eq_pi2Gamma screen as the only vacuity route;
  it also dismissed "orbit" artefacts as small-t disk sieves,
  missing that orbit DIVISORS enlarge Gamma itself. Its
  <D0>-arithmetic (s=5, |im σ|=32, |pi2|=2, 30 exclusions,
  EXIT:4 diag pricing) is correct and remains the correct
  fallback price if enlarged Gamma is rejected.
- orbit_cond2.py: claim verified by re-run, EXIT:0, mutations
  bind. Not wrong; only overclaim risk is quoting
  halving_needed=0 without its labels (GRH, Stage-1/not-true-Ann,
  delta_paid=0, closes=0, no Lean row).
- swarm103_crack13_16_fold.md: correct on mechanism, numbers,
  and labels; it and orbit_cond2 agree. The conflict was purely
  swarm103_t15 vs the other two.

RESULT swarm104_orbit_cond2_t15_reconcile artefact_exists=1 t15_ker=5 t15_span_enlarged=5 t15_basis=D0,D3,D6,D9,D15 pi2_enlarged=32 im_sigma=32 pi2_old_D0=2 exclusions_enlarged=0 exclusions_old=30 cond2_vacuous_enlarged=1 tag=im_eq_pi2Gamma_enlarged q_computed=0 halving_fork_retired_as_computation=1 contingent_on_enlarged_Gamma_acceptance_and_Lean_row=1 GRH=1 isoUsed=0 certifyResult=0 stage1_not_true_ann=1 delta_paid=0 closes=0 swarm103_t15_wrong=existence+rank_le_1_dichotomy EXIT:0
Friction footer: two swarm103 files written minutes apart contradicted each other on whether orbit_cond2 exists, because cond2 was still being priced under Gamma=<D0> while orbit divisors had already enlarged Gamma to full span. Rule: before pricing any cond2 halving slot, recompute known span including orbit divisors and run the enlarged-Gamma vacuity screen pi2(Gamma)=?im(sigma); halving is owed only where span is not full. And a brief/file claiming "no such artefact" must ls the exact path in the same run it writes that claim.
