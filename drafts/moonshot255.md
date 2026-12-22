# Moonshot255 — stem-field fake 3-descent bypass of the C19 gap: KILLED

Verdict: **KILLED**, exactly (`drafts/moonshot255.py`, log
`drafts/moonshot255.log`, EXIT:0, 13 checks). The x-coordinate map
that powers the stem-field 2-descent has **no ℓ=3 analogue**: its
values on principal divisors already exhaust `K^*/K^*3`, so every
quotient of `K^*/K^*3` on which it is well-defined is trivial.
H2 OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`delta_paid=0, closes=0`. No commit/push/dispatch, no local Lean;
only `drafts/moonshot255.{py,md,log}` written.

## Gate and mechanism

Gate: C19 gap-1 (kerDim=6 GRH-conditional, known span 5).
Mechanism: ℓ=3 descent via the stem field, the direct analogue of
the fake 2-descent that produced kerDim. For
`C19: X²=f(y)=1+4y+…+4y³⁷`, `K=Q(θ)`, `f(θ)=0`, define on degree-0
divisors `D=Σ n_P P` (∞ omitted)
`φ(D)=∏_P (y_P−θ)^{n_P} ∈ K^*`. Mod squares this is (up to the usual
normalisation) the 2-descent map. If `φ` descended to a homomorphism
`J₁₉(Q)/3J₁₉(Q) → K^*/K^*3`, or to any nontrivial quotient thereof,
a fake 3-Selmer group would be computable from `Cl(K)[3]` plus units
mod cubes — the same GRH-conditional class-group input already in
tree — and `dim ≤ 5` would bound `rank ≤ 5` (payoff shape real:
`J₁₉(Q)[3]=0`, checked below), bypassing the missing generator.
Pre-registered: LIVE iff `φ` descends nontrivially; KILLED iff
`φ(principal)` exhausts `K^*/K^*3`.

Distinctness: moonshot253 = root-number parity at C19 (`W=+1`),
254 = Néron component-group 5-saturation at t18 — neither touched.
Grep over `drafts/moonshot2*.md`, `drafts/theories{,2}`: 3-descent
appears only as Coleman-saturation pricing (233) and elliptic-twist
descent (theories2/t01); no stem-field fake-3-Selmer test on record.

## Exact computation

For any `v ∈ Q[y]`, `div(X−v)` is principal. Its finite zeros are
`(α, v(α))` for `α` ranging over roots of `A=f−v²`, with
multiplicity `ord_P(X−v)` equal to the `A`-multiplicity of `α`:
if `v(α)≠0`, `y−α` is a uniformiser at `P`; if `v(α)=0` then
`f(α)=0`, `X` is a uniformiser, `ord_P(X−v)=1`, and `A` has a
simple zero at `α` since `f` is separable and `v²` vanishes to
order ≥2 there. Pole only at ∞, of order `37=deg A` if
`deg v ≤ 18`, else `2 deg v = deg A`. Hence, exactly,

```text
φ(div(X−v)) = ∏_α (α−θ) = Res_y(A, y−θ)/lc(A)
            = (−1)^{deg A} A(θ)/lc(A),   A(θ) = −v(θ)²
            = v(θ)²/4    (deg v ≤ 18: deg A=37, lc A=4)
            = v(θ)²/c²   (deg v ≥ 19: deg A=2 deg v, lc A=−c²)
```

a square in `K^*` times a rational square. Verified in-script by
exact resultant + reduction mod `f(θ)` for 8 sample `v` on both
sides of the degree threshold (incl. `1, y, y¹⁸, y¹⁹, y³⁶`,
rational-leading-coefficient case). Two consequences:

- Already `v=1`: `φ(div(X−1))=1/4 ∉ K^*3`, since
  `N_{K/Q}(1/4)=(1/4)³⁷` has 2-adic exponent `−74 ≢ 0 mod 3`,
  while a cube has cube norm. So `φ` does not descend to
  `K^*/K^*3` at all.
- As `v` ranges over `Q[y]`, `v(θ)` ranges over all of `K^*`, and
  squaring is an automorphism of `K^*/K^*3` (`gcd(2,3)=1`,
  `u=(u²)²/u³`). So `φ(principal) = K^*/K^*3` outright: **every**
  quotient of `K^*/K^*3` killing the principal image is trivial.
  Quotienting by `Q^*`, by norms, or by any subgroup cannot rescue
  a stem-field fake 3-Selmer target.

Payoff-shape check (labelled standard input: reduction mod `p≠3`
at good `p` is injective on 3-torsion): `p=7` is good for C19
(`gcd(f,f')≡1 mod 7`, in-script) and PARI `hyperellcharpoly` gives
`#J₁₉(F₇)=2271652832058032 ≡ 2 mod 3`, so `J₁₉(Q)[3]=0`. A
3-Selmer bound `dim Sel₃ ≤ 5` really would have paid rank ≤ 5;
the obstruction is purely that the stem field cannot see it.

## Ceilings, honestly

- This kills the **stem-field** ℓ=3 mechanism, not 3-descent in
  principle: a true `Sel₃` needs the `J[3]` splitting field
  (`dim_{F3} J[3]=36`, Galois image inside `GSp₃₆(F₃)`), whose
  class-group computation is infeasible at genus 18 — consistent
  with the swarm110 ℓ-descent pricing. Do not re-propose
  `K^*/K^*ℓ` fake Selmer for any odd `ℓ` under quotient/norm
  names: the same proof works verbatim for every odd `ℓ`
  (`φ(principal)` = squares × `Q^*2`, squaring an automorphism of
  `K^*/K^*ℓ`). The x-coordinate descent is intrinsically 2-primary,
  because `div(y−θ)=2W−2∞` is a doubled divisor.
- Salvage: exact `J₁₉(Q)[3]=0` certificate (`#J₁₉(F₇) mod 3 = 2`)
  and the principal-image formula `φ(div(X−v))=v(θ)²/d`, reusable
  if a mod-4 (2-primary) refinement of the fake Selmer map is ever
  priced. Pays nothing toward span, delta, saturation, or Coleman.

```text
RESULT moonshot255 verdict=KILLED mechanism=stem_field_fake_3descent_C19 phi_principal=v(theta)^2_over_rational_square principal_image=all_Kstar_over_Kstar3 phi_div_Xminus1=1/4_not_cube JQ3torsion=0 span=5/6->5/6 delta_paid=0 closes=0 checks=13
EXIT:0
```

## Friction footer

- Slowed: first resultant scout had the sign of
  `Res_y(A,y−θ)=(−1)^{deg A}A(θ)` wrong for odd `deg A` (caught by
  the `v=1` sample, where `φ=1/4` is independently forced by
  `∏(y_i−θ)=1/4` from `f(θ)−1=−1`); also two dead-end mechanisms
  priced and discarded before this one — Frobenius-charpoly
  Jacobian splitting (already measured irreducible t17–19,
  theories/t15 + pdf_breakthroughs) and MW sieve (dead list,
  theories2/t25). Rule: before staffing a moonshot, grep
  `theories{,2}` dead lists, not only `moonshot2*.md` titles —
  t15's test was proposed there and executed elsewhere.
- Guessed: nothing numeric; the only labelled inputs are
  3-torsion reduction injectivity at `p=7` and the
  `rank ≤ dim Sel₃ − dim J(Q)[3]` payoff shape, neither used in
  the kill itself.
