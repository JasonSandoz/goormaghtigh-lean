# lane130i — novel ideas 307–311: 308 LIVE (pinned), rest KILLED

**Verdict first: closes=0, delta_paid=0, span C19 5/6,
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
One LIVE strengthening of moonshot265: at C19 the fake-Selmer
survivors over all good p≤200 are exactly `{0, d0Coords}` —
rational-point kernel coords are pinned to the trivial points
(∞ and (0,±1)), modulo the same GRH kernel identification /
delta bridge as 265. No sixth generator, no cond1 discharge.
Scope only `drafts/lane130i*`; no commit/Lean/Magma.
Test `drafts/lane130i_moonshots307_311.py`, log EXIT:0
(201s under shared load). Novelty grep (`real-place fake|
cross-slice fake|known-coset survivor|bad-prime fake` over
`drafts/*.md`): 0 files. Distinct from 265 (missing coset,
C19, p=7 only), 249 (mod-ℓ root only), 261 (charpoly over ℤ).

Equation X²=f_t(y)=1+4(y+…+y^{2t−1}); g_t(z)=z^{2t−1}f_t(1/z);
Lambda_p/mu_p exactly as 265 (norm-Legendre vectors vs local
point vectors), d0 calibration asserted at every prime used.

## 307 — cross-slice fake-Selmer strength census: KILLED_NOT_GENERIC

Surviving coords {c : Lambda_p(c)∈mu_p}, best good p≤43,
slices with exports t=10,11,12,14,15,16,17,18,19.
Affine-dim drops from kerDim: t10:1, t11:2, t12:2, t14:1,
t15:2, t16:2, t17:1, **t18:0** (best p=5, surv 1536/2048,
dim 11=kerDim), t19:1. Pre-registered genericity (every
slice drops ≥1) fails at t18 at this budget; drops ≥2 at
t11/t12/t15/t16 are real but those slices already have full
span, so no gate moves. Mutation mu=all vectors ⇒ dim=ker.

## 308 — C19 known-coset survivor intersection: LIVE_PINNED

265 killed the missing coset at p=7 but never intersected
the known coset over primes. Over 44 good primes p≤200
(p∉S, g separable, beta unit, d0 calibration each time):
known-coset survivors 32→24 (p=5)→18 (11)→6 (17)→5 (19)
→4 (37)→3 (41)→**2 (109), stable to 200**:
survivors exactly `{(0,0,0,0,0,0), (1,0,1,0,0,0)=d0Coords}`.
Greedy 5-prime subset {17,109,7,19,41} already pins to the
same pair (greedy, minimality not proved; recomputed
in-lane, 15s). So the fake-Selmer set inside the exported
GRH-conditional kernel is exactly the two trivial point
coords. Ceiling identical to 265: presupposes delta(P)
coords in exported kernel (GRH/delta_class owed, delta_paid
=0); consumption theorem (cond2/sieve re-pointed at
Γ+2J(Q), now only cosets 0 and D0 mod 2J(Q)) still owed;
span 5/6, saturation UNKNOWN, Coleman promotions=0.
Mutation: missing coset at p=7 survives 0/32, d0 survives.

## 309 — bad-prime fake Selmer p=3 at C19: KILLED_AT_P3

p=3∈S was skipped by 265. Gate passes formally (g mod3
factor degrees [1,18,18], separable, beta unit, d0
calibration holds) but Lambda_3 is identically zero and
mu_3={(0,0,0),(1,0,0)}: missing killed 0/32. No separator
at p=3; p=7 remains cheapest known.

## 310 — mod-ℓ charpoly factor-degree screen J19: KILLED

Reducible J[ℓ] would force a common proper factor degree
of P_p mod ℓ at every good p. PARI hyperellcharpoly,
p≤29 good (Weil equation + brute #C(F_p) asserted):
ℓ=3 degrees e.g. p=7:[4,16,16], p=13:[2,4,15,15],
p=29:[1,1,8,8,18]; ℓ=5 e.g. p=23:[18,18], p=29:[3,3,14,16].
Common proper-degree set empty for both ℓ=3,5 ⇒ no
ℓ-isogeny-quotient bypass of that shape. Mutation synthetic
reducible poly detected [2,2] over GF(3).

## 311 — real-place fake Selmer at C19: KILLED_REAL

g has exactly one real root z0∈(−4,−3) (Sturm count=1,
g(−3)=1 exact), θ=1/z0 is the unique real root of f, so
delta=y−θ≥0 on C(R), mu_∞={0}. Exact Fraction interval
arithmetic (400-step bisection + interval Horner, widths
≤2.5e-89): **all six beta_j(z0)>0**, Lambda_∞=(0,…,0),
d0 calibration holds, missing killed 0/32. The real place
separates nothing (beta_j totally positive at the real
embedding). Mutation flip beta_0 sign ⇒ kills 16/32.

```
RESULT lane130i 307=KILLED_NOT_GENERIC drops={10:1,11:2,12:2,14:1,15:2,16:2,17:1,18:0,19:1} 308=LIVE_PINNED alive=2/32 used=44 309=KILLED_AT_P3 310=KILLED common={3:set(),5:set()} 311=KILLED_REAL lam_inf=[0,0,0,0,0,0] closes=0 delta_paid=0 span_C19=5/6 promotions=0 grh=1 EXIT:0
```

## Friction

- 310 first run crashed: p=ℓ=5 makes leading coeff p^g≡0
  mod ℓ, degree drop, factor degrees summed <36. Rule:
  mod-ℓ charpoly screens must skip p=ℓ (same family as
  lane130-10 leading-coeff rule).
- 310 mutation synthetic (z²+1)(z³+z+1) factored further
  over GF(3); replaced with two irreducible quadratics.
- 311 float evaluation at z≈−3 gives wrong beta signs
  (cancellation, terms ~1e33); exact interval arithmetic
  required — signs all + only visible exactly.
- 307 t18 (kerDim 11, 2048 coords × norm determinants)
  dominates runtime; census p≤43 took most of 201s under
  shared load. Rule: cap cross-slice censuses by kerDim or
  precompute Lambda columns once per (t,p).
