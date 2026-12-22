# lane125_4 — Coleman Frobenius matrix for C13 (Route B logD5)

Verdict: **H2 OPEN, closes=0, promotions=0, logD5 NOT obtained.**
Real step computed: the full 24×24 Kedlaya/Monsky–Washnitzer
Frobenius matrix F for C13 at p=3, absolute precision 3^10,
in the pinned-export basis ω_i=y^i dy/W (i=0..23), pure Python
(no Sage/Magma, no Lean, caps frozen: prec10, elapsed 202s of
600s). Calibration passes against exact point counts. This is
the prerequisite matrix for a Frobenius Coleman computation;
it does **not** by itself give logD5 (disc constants owed, §3),
so the promotion gate is untouched: **promotions=0**, no
Stage-1 evidence promoted, true-annihilator criteria not met
(labels L1/L2/L3/S1/shape, Ann∩ gate, Lean cert all still owed).

Repo verified: branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
head `d2e1946`. Wrote only `drafts/lane125_4_coleman.{py,log,md}`;
no commit.

## 1. What was computed (`lane125_4_coleman.py`, EXIT:0)

Curve W²=f(y)=1+4(y+…+y²⁵), genus 12. Frobenius lift
φ(y)=y³, φ(W)=W³√(1+Δ/f³), Δ=f(y³)−f(y)³, so
φ*ω_i = Σ_k 3·binom(−1/2,k) y^{3i+2}Δ^k dy/W^{6k+3}, k=0..13.
Each term A dy/W^{2m+1} (m=3k+1) reduced by exact differentials
only: pole step d(S/W^{2m−1}) with S=−2R/((2m−1)f′) mod f
(f′ a unit mod f, Hensel inverse over Z/3^W), degree step
d(y^jW). Scaled-integer p-adic arithmetic (coeffs mod 3^W
representing value·3^S; division by 3^s increments S; W chosen
per term with W−S≥10 asserted).

Output in `.log`: scaled matrix 9F (entries have denominators
1,3,9 — this basis is **not** integral; min entry valuation −2)
mod 9·3^10=531441, sha256
`0f21206c6cd6dc9cffc60ec208aed59463d2def9eae71b437a4ff8a003302c04`.
Column i is φ*ω_i in the basis (row j = ω_j coefficient).

Precision honesty: absolute 3^10 is stability-verified, not a
proved Kedlaya tail bound. Per-k contribution min valuations
(all columns): k0:−2, k1:−1, k2:1, k3:1, k4:2, k5:5, k6:5,
k7:6, k8:8, k9:7, k10:8, k11–13: 0 mod 3^10. Columns
0/12/23 recomputed at N=12,K=16 agree mod 3^10, with tail
k11:v10, k12:v10, k13:v11, k14–16: 0 mod 3^12.

## 2. Verification / calibration (all in-script, EXIT:0)

- Exact forms: d(S/W^{2m−1}), m=1,4,7, deterministic S,
  reduce to 0 mod 3^6; perturbed numerator reduces nonzero.
- Small-curve calibration t=4 (genus 3, same code): Tr(F^k)
  matches exact point counts for k=1..4 (Tr = 0,−2,0,−10)
  mod 3^{7−k} (entry valuations ≥−1 there).
- C13 calibration: #C(F_{3^k}) = 4,10,28,82 for k=1..4 by
  brute force over F_{3^k}, so Tr(F^k)=0 exactly; matrix
  traces match 0 mod 3^10, 3^8, 3^6, 3^4 respectively
  (precision loss 2(k−1) from entry valuation −2).
- Mutations 3/3 killed: F[0][0]+1 breaks trace; sign flip of
  k=1 series coefficient changes column 0 mod 3^6; exact-form
  perturbation nonzero.

## 3. Why F alone does not give logD5 (next step, named)

Naive formula log D ≟ (F−I)^{-1}·(tiny integrals ∫_P^{φ(P)})
is **false here and would give 0**: φ permutes the D5 support
(φ(P_a)=P_{3a}, φ(P′_a)=P′_{3a}, since g(ζ₅)=1, W=±1; mult
by 3 permutes units mod 5), so tiny integrals telescope to 0.
Same naive formula gives 0 for D0 (φ fixes (0,±1)), contradicting
the pinned nonzero logD0 export (sha256 8dd9c0dd… verified
in-script, min valuation −2). Missing ingredient is exactly
the Besser/Tuitman disc-constant vector c(disc) in
∫_P^{φ(P)} = (F^T−I)∫_∞^P + c(disc P), for the discs in the
D5 orbit (and D0 discs as calibration: c must reproduce pinned
logD0 mod 3^8 before any logD5 output is trusted). Next lane:
implement disc constants (MW cohomology with support / Tuitman
disc system), calibrate on D0 against the pin, then apply to
D5−D5′, then lane124_3's acceptance unchanged (Ann∩ of
[logD0;logD5], A(2) gate, 2×2 unit minor, mutations).
Gate trap (A(2)≡0 on Ann∩) remains possible; promotions stay
0 until that plus labels/Lean are discharged regardless.

```
RESULT lane125_4_coleman curve=C13 genus=12 p=3 frobenius_matrix=1 prec_abs=3^10 K=13 scale_factor=9 sha256=0f21206c6cd6dc9cffc60ec208aed59463d2def9eae71b437a4ff8a003302c04 traces_Fk=[0,0,0,0] calib_t4=1 calib_C13=1 stability=1 exact_forms=1 mutations=3/3 logD5=0 disc_constants_owed=1 promotions=0 closes=0 elapsed=202.4
EXIT:0
```

## Friction footer
- Trouble: first prototype used Δ^k coefficients truncated via
  a mod-10^30 representative with a magnitude threshold;
  coefficients exceeded it at k=4 and produced spurious
  non-integral terms. Rule: reduce Δ^k directly mod 3^W.
- Trouble: F entries have denominators up to 9 in the ω basis;
  Tr(F^k) from representatives is only determined mod
  3^{N−2(k−1)} (t=4: Tr(F²)=52 mod 81 vs exact −2, agreeing
  mod 27). Rule: state trace precision with entry-valuation
  loss; never quote charpoly/trace mod 3^N from a non-integral
  basis.
- Guessed: nothing load-bearing. Not verified: proved tail
  bound for series truncation (stability-verified only),
  disc-constant formula, logD5, gate row existence.
