# Moonshot247 — Richelot/Göpel pair-partition (2^g)-isogeny descent: KILLED

Verdict: **KILLED** at every slice, witness ℓ=5 in all cases (exact
test `drafts/lane121_moonshot247.py`, log
`drafts/lane121_moonshot247.log`, EXIT:0, 6.0s). Not progress: H2
OPEN 86/60, `delta_paid=0, closes=0, GRH=1`, spans unchanged.
No commit, no local Lean, no Magma; only `drafts/moonshot247.md`
and `drafts/lane121_moonshot247.{py,log}` written.

## Distinctness (grepped first)

245 = rational-function v=a/b divisor hunt at C19 (KILLED);
246 = q-saturation/index bound via reduction mod q (KILLED).
`grep -ri "richelot|göpel|gopel"` over `drafts/moonshot*.md`,
`drafts/theories/*.md`, `drafts/theories2/*.md`: only hit outside
this file is theories2/t13 candidate (i) ("Richelot-type 2-isogeny
from a rational factorisation of 4R_{2t}−3 into quadratics / a
rational subgroup of J[2] from a root partition"), which t13
dismissed after checking f irreducible over Q for t=3..9. That
check does **not** kill the Galois-permuted form: a transitive
Galois group can preserve a pair partition of the roots while f
stays irreducible. No moonshot ≤246 tested it. Not 234 (mod-2
Galois image), 231 (2-adic commutant — endomorphisms, not block
systems on Weierstrass points), 232 (Brauer–Manin), Bilu–Tichy
(244), SoS/Cartier–Manin (killed earlier).

## Mechanism and screen

`C_t: X²=f_t(y)=1+4y+…+4y^{2t−1}`, genus `g=t−1`, Weierstrass
points `W` = roots of `f_t` plus ∞, `|W|=2t`, ∞ rational.
`J[2]` = even subsets of `W` mod complement, Weil pairing
`⟨S,T⟩=|S∩T| mod 2`. A partition of `W` into `t` pairs spans a
maximal isotropic subgroup (dim `t−1=g`, disjoint pairs pair to 0,
only relation Σ pairs = W = 0); same for `(t−1)` pairs + 2
singletons. If Galois permutes the blocks the subgroup is
Q-rational, giving a `(2^g)`-isogeny descent of Richelot type —
t13's isogeny-Selmer-ratio route bypassing `δ_class`.

Screen (necessary, exact): τ = pairing involution (fixed-point-free
or 2 fixed points). Frobenius σ at a good prime ℓ preserves the
partition iff στ=τσ. τ permutes σ-cycles of equal length; a
self-mapped cycle of odd length L forces τ=id on it (rotation by k,
2k≡0 mod L ⇒ k=0), impossible for fixed-point-free τ, and for
2-fixed τ impossible at L≥3, while the τ-fixed set being σ-stable
forces count₁ even. Hence **both types require count_L(σ on W)
even for every odd L**, where σ's cycle type = factor degrees of
`f_t mod ℓ` plus one 1-cycle (∞). Good ℓ = `f_t` separable mod ℓ.

Pre-registered: LIVE iff some main slice `t∈{12,13,15,17,18,19}`
passes at every good ℓ≤500; KILLED iff every main slice has a
violating witness. Kill scope: pair-partition Göpel type only —
arbitrary maximal isotropic subgroups / other isogenies not excluded.

Controls: brute force over all σ fixing ∞ in S₆ (120) and S₈
(5040) × all τ of both types: (∃ commuting τ) ⟺ odd-cycle
condition, asserted every σ. Synthetic centraliser σ passes,
single-cycle mutation fails, all 6 main slices. PARI factor degrees
cross-checked vs sympy at t=17,19, ℓ=7,11,13. Witness ℓ=5
re-verified independently with sympy for all main slices.

## Result

```
t=12 genus=11 Q_factors=1 witness=(5, [11, 9, 3, 1])
t=13 genus=12 Q_factors=1 witness=(5, [10, 10, 5, 1])
t=15 genus=14 Q_factors=1 witness=(5, [29, 1])
t=17 genus=16 Q_factors=1 witness=(5, [20, 10, 3, 1])
t=18 genus=17 Q_factors=1 witness=(5, [15, 14, 6, 1])
t=19 genus=18 Q_factors=1 witness=(5, [21, 12, 4, 1])
extra t=10,11,14,16: also killed at ell=5
RESULT moonshot247 verdict=KILLED main_killed=6/6
witness_ell={12:5,13:5,15:5,17:5,18:5,19:5} extra_killed=4/4
bound=500 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=6.0s
```

Cycle types shown include ∞. E.g. C19 at ℓ=5: odd lengths 21 and 1
each occur once — no commuting τ of either type, so no rational
pair partition. The screen is not vacuous: at ℓ=3 (where good:
t=13,17,19) it passes, since `f_t ≡ R_{2t} mod 3` has reciprocal
symmetry giving paired factor degrees (t19: 18,18,1). ℓ=5 kills
every slice t=10..19 tested. Secondary: `f_t` irreducible over Q
at all main slices (PARI), killing rational 2-torsion / rational
theta characteristic, as t13 had at small t.

## What it does not buy / salvage

No `(2^g)`-isogeny of Richelot/Göpel pair-partition type exists at
any remaining slice, so t13 candidate (i) is now dead in its
permuted form too, not just the naive rational-factorisation form;
t13 candidate (ii) (quadratic factorisation over Q(√d),
Weil restriction) is untouched by this test. General maximal
isotropic subgroups not of partition type, and isogenies of other
degrees, remain formally open but have no construction. Salvage:
the odd-cycle screen is a 6-second exact filter for any future
block-system/isogeny proposal on `C_t` (any rational block system
with block size 2 must pass it at every good ℓ; ℓ=5 alone suffices
here).

## Friction footer

- Slowed by: ℓ=2 collapses `f_t ≡ 1 mod 2` (degree drop), first
  run EXIT:1 on the degree-sum assert; excluded ℓ=2 as bad and
  added (t,ℓ,degs,exps) context to the assert. Nothing banked from
  the failed run.
- Guessed: nothing load-bearing; slice set copied from 246,
  `f_t` coefficients from `lane120_moonshot246.py:f_coeffs`.
- Rule that would help: factor-mod-ℓ screens on `f_t` must exclude
  ℓ=2 up front (leading coefficient 4) and state the ∞ 1-cycle
  explicitly — dropping it flips count₁ parity and would fake a
  pass at t=15 (`[29]` alone has count₂₉=1, still fails, but at
  slices where the only odd cycle is ∞ it would invert verdicts).
