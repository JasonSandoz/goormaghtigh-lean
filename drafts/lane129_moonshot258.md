# Moonshot258 (lane129) — Φ₁₉ factor-curve Chabauty bypass at C19: KILLED at gate (estimator), mechanism not killed

Verdict: **KILLED at the pre-registered gate** — the Nagao rank estimator
fails calibration at these conductors, so it cannot certify
rank Jac(D₁₉) < 8. The mechanism itself is **not** killed: every exact
check passes and both estimators put D₁₉ below genus. H2 OPEN,
`closes=0, delta_paid=0`, C19 span **5/6 → 5/6**, gap `c5+c6=1`
unchanged, GRH=1. Test `drafts/lane129_moonshot258.py`, EXIT:0 (~77s).
No Lean, no commit. Numbering collision flagged: parallel
`drafts/moonshot258.py` (cubic-field points, crashed) already exists;
this lane's assigned files/mechanism are different.

## Gate and mechanism

Gate: C19 gap-1 + delta/GRH + Coleman saturation, all bypassed at once
if a smaller-genus curve controls the y-coordinate.

`x²+x+1 = R₃₈(y) = Φ₂(y)·Φ₁₉(y)·Φ₃₈(y)`
`= (y+1)(1+y+…+y¹⁸)(1−y+y²−…+y¹⁸)`, and `x²+x+1 = N_{ℤ[ω]}(x−ω)`.
For inert `p≡2 (mod 3)`, `v_p(N(α))` is even. Pairwise gcds:
`gcd(y+1,Φ₁₉)=1` (Φ₁₉(−1)=1), `gcd(Φ₁₉,Φ₃₈)=1` (common root mod p
forces order of y both 19 and 38, or p=2 where Φ₁₉ never vanishes, or
p=19 where Φ₁₉≡(y−1)¹⁸, Φ₃₈≡(−y−1)¹⁸ cannot both vanish),
`gcd(y+1,Φ₃₈) | 19` and 19≡1 (mod 3) is split. Hence an inert p
divides at most one factor, so **each factor separately is an
Eisenstein norm** (y≥2; y≤−2 gives R₃₈(y)<0, y∈{−1,0,1} trivial).
Φ₂ gives pronic y (known route). New content: Φ₁₉(y) and Φ₃₈(y)
norms give rational points on genus-8 curves

  `D₁₉: X² = 4Φ₁₉(y)−3`,  `D₃₈: X² = 4Φ₃₈(y)−3`

(n=a²+a+1 ⟺ 4n−3=(2a+1)²). D₃₈ ≅ D₁₉ over ℚ via y→−y
(Φ₃₈(y)=Φ₁₉(−y)), so an H2 solution gives points at **both y and −y
on the same genus-8 curve D₁₉**, plus pronic y. If rank Jac(D₁₉) ≤ 7,
Chabauty–Coleman on D₁₉ determines all rational y, closing t=19
without the missing C19 generator, delta_class, or saturation.
Auxiliary (PARI `poldisc`, not in script): log₁₀|disc D₁₉| = 38.17
vs C19 93.48, C13 57.79, t12 52.08 — D₁₉'s stem field (degree 18)
is far smaller than C19's (degree 37), so a fake-2-descent Selmer
bound there is the decisive next test.

## Distinctness (grepped first)

Moonshots 226–257 + theories/t01–t25 + theories2: factorwise norm is
known (theories/t16 audited statement; 242 sieved A=R_t, B=y^t+1
densities only, κ≈1.5 killed as closure; 226–228 reciprocity/CF
locks; pronic = Φ₂ factor only). theories/t23 M4 *proposed* Φ_d
factor curves at t18 with a Selmer kill test — grep over
`drafts/moonshot*.md drafts/lane1*.md` shows it was never executed.
This executes the prime case t=19 with explicit norm map, genus,
rank gate, and point search. Not 256/258-parallel (quadratic/cubic
point traces on C19 itself), not 252 (automorphisms of C_t; D₁₉ is
not a quotient of C19).

## Cheap kill test (pre-registered in script) and numbers

Nagao estimate `r(N)=−(1/log N)Σ_{50<p≤N} a_p log p/p`, a_p exact
Legendre sums, N=20000. LIVE iff calibration max interval error
≤1.6 AND min(r_D19,r_D38)≤6.5 (margin ≥1.5 below genus 8).

```
E11a_r0    Nagao 20k -0.270  smooth20k -0.461   (true 0)
E37a_r1    Nagao 20k  0.144  smooth20k  0.382   (true 1)
E389a_r2   Nagao 20k  1.183  smooth20k  2.310   (true 2)
C13_r2     Nagao 20k  2.040  smooth20k  2.291   (true 2)
C19_r5-6   Nagao 20k  1.435  smooth20k  2.608   (true 5-6)
t12_r5-7   Nagao 20k  3.159  smooth20k  5.001   (true 5-7)
D19_g8     Nagao 20k  3.633  smooth20k  5.304   (genus 8)
D38_g8     Nagao 20k  3.633  smooth20k  5.304   (= D19, y->-y)
calibration max interval err @20k raw=3.565 smooth=2.392
D19 point search |y|<=1e6: sieve survivors=18 points=[(-1,1),(0,1)]
D38 point search |y|<=1e6: sieve survivors=18 points=[(0,1),(1,1)]
checks: factorisation+gcds y=2..2000 PASS; norm<->X^2=4n-3 PASS;
        D19/D38 separable mod101 PASS (deg18, genus8, 2 infinities)
RESULT moonshot258 factor_curve_chabauty_C19 nagao_D19=3.633
  nagao_D38=3.633 smooth_D19=5.304 cal_err=3.565 smooth_cal_err=2.392
  genus=8 verdict=KILLED_at_gate closes=0 delta_paid=0 span_C19=5/6
```

Kill reason: estimator bias at large conductor (C19 raw error 3.565,
smoothed 2.392; both underestimate, consistent with a
+(1/2)log-conductor explicit-formula term). D₁₉ raw 3.633 /
smoothed 5.304 are both < 8 and D₁₉'s discriminant is ~55 orders
below C19's, so bias there should be smaller — suggestive of
rank ≈5–6 <8, but that is exactly what the failed calibration
forbids claiming. Point search: only trivial points |y|≤10⁶.

## Salvage / next decisive test (not run here)

Fake 2-descent Selmer dimension for D₁₉ via its degree-18 stem
field (repo crack33/Selmer machinery shape; GRH-labelled class
group, disc 10^38.2). Kill mechanism iff Selmer dim ≥8 (rank bound
useless for Chabauty); LIVE iff ≤7, then MW generators + Coleman
on genus 8 (repo Coleman stack) + pronic/y↔−y coupling. Do not
re-run Nagao at larger N as a gate — calibration shows bias, not
variance, is the blocker.

## Friction footer

- Slowed: Nagao calibration failure only visible after full a_p run;
  D₃₈=D₁₉ isomorphism noticed from identical a_p tables, not upfront.
- Guessed: Nagao would calibrate across genera — wrong at C19
  conductor; smoothed variant added post-hoc as diagnostic only,
  verdict kept on pre-registered raw gate.
- Rule that would help: moonshot rank heuristics must include a
  same-conductor-scale calibrator in the pre-registered gate, or go
  straight to a Selmer-dimension test.
