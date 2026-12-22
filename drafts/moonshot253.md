# Moonshot253 — root-number / parity bypass of the C19 gap: KILLED (W(J₁₉)=+1)

Verdict: **KILLED**, exactly (`drafts/moonshot253.py`, EXIT:0, 4.3s).
`W(J_19) = +1`, so parity predicts rank **even**; with the repo bounds
`5 ≤ rank ≤ 6` (known span 5, computed GRH-conditional kernel
kerDim=6) that is rank 6, not 5. The bypass — known span already
full-rank, missing class in Sha/delta, no sixth generator needed —
is dead even conditionally. Not progress: H2 OPEN, C19 span
**5/6 → 5/6**, gap `c5+c6=1` still missing, `delta_paid=0, closes=0,
GRH=1`. No commit/push, no local Lean; only `drafts/moonshot253.{py,md}`
written.

## Gate and mechanism

Gate: C19 gap-1 / delta gate. Mechanism: global root number
`W(J_19) = ∏_v W_v` from local factors, against the parity prediction
`(-1)^rank = W`. Pre-registered: LIVE iff `W=-1` (rank odd ⇒ rank=5
under the bounds ⇒ conditional bypass of the gap); KILLED iff `W=+1`.

Distinctness: proposed but never executed — `theories2/t01.md` N14
("compute root numbers W(J_t)… Kill if parity already consistent")
and `theories2/t14.md` (twist parity) are design only;
`grep -i 'root number' drafts/moonshot*.md drafts/lane12*.md` is
empty, so moonshots 230–252 never ran it. This lane executes N14's
first test at C19 (plus calibration slices), nothing else.

## Exact computation

`C19: X² = f(y) = 1+4y+…+4y³⁷`, genus 18.

- `W_∞ = (-1)^18 = +1`.
- `p=2`: **good reduction**, `W_2=+1`. `X=2u+1` gives
  `u²+u = y+…+y³⁷` over `Z`; affine part smooth mod 2
  (`∂/∂u = 1` in char 2), RHS degree 37 odd, leading coefficient 1,
  so the Artin–Schreier model is smooth at infinity by the standard
  odd-degree criterion. `X²=f(y)` is merely a bad model at 2.
- Odd bad primes: `disc(f) = 2⁷² · 433 · 467 · 22259 ·
  393611657377 · 362510470041896853815854444840444253302767198698173`
  (asserted in-run by exact product against `discriminant(f)`;
  primality deterministic Miller–Rabin below `2⁶⁴`, sympy BPSW for
  the 51-digit factor — the one non-formal certificate in the lane).
  Every odd bad prime has disc valuation 1, so
  `f ≡ (y-r)²h(y) (mod p)`, `h` separable, `h(r)≠0` (all asserted):
  one ordinary node, stable reduction, toric rank 1.
  Brumer–Kramer–Sabitova Prop. 5.4 / Lemma 6.7 gives
  `W_p = -(h(r)/p)`, `h(r)=f''(r)/2 mod p`, `r` the unique root of
  `gcd(f,f') mod p`. All other odd `p`: good reduction, `W_p=+1`.

```text
C19 p=433 eps=+1 W_p=-1
C19 p=467 eps=+1 W_p=-1
C19 p=22259 eps=+1 W_p=-1
C19 p=393611657377 eps=+1 W_p=-1
C19 p=362510470041896853815854444840444253302767198698173 eps=-1 W_p=+1
W_global = W_inf * W_2 * prod W_p = (+1)(+1)(+1) = +1
```

Calibration, same pipeline at slices whose disc has the same shape
(no 3-power, all odd valuations 1), kerDim as repo inputs
(`STATUS.md:2770-2771`, not recomputed): `W = (-1)^kerDim` at all
four — t7: `W=-1`, kerDim 1; t8: `W=-1`, kerDim 3; t10: `W=+1`,
kerDim 2; t11: `W=+1`, kerDim 4. Sign conventions are therefore
checked against four independent slices before the C19 sign is read.

## Ceilings, honestly

- Parity at genus 18 is **not a theorem**: it is proved for elliptic
  curves over Q (Dokchitser–Dokchitser), for large classes of
  abelian surfaces assuming Sha finite (Dokchitser–Maistret), and
  for hyperelliptic Jacobians over quadratic extensions under mild
  reduction hypotheses (Morgan) — none of which is `J_19/Q` as
  stated. So even `W=-1` would only have been a conditional bypass.
  With `W=+1` the conditional statement itself points the other
  way: *if* parity + Sha-finiteness + the computed kernel are all
  granted, a sixth generator exists. That is evidence about where
  to dig, not a proof and not progress; do not quote it as either.
- Delta: `W=+1` is consistent with kerDim=6 even, so parity forces
  no `delta_class ≥ 1` and shaves nothing off `B=9`. N14's kill
  criterion ("parity already consistent ⇒ no information") is met
  at C19.
- Salvage: exact `W` at t7/t8/t10/t11/C19 and the good-reduction-at-2
  model `u²+u=y+…+y³⁷` are reusable certificates; they pay nothing
  toward span, delta, saturation, or Coleman. Do not re-propose
  parity/root-number at C19 under twist names without a mechanism
  that beats the `W=+1` sign (a twist changes the Jacobian, not
  this conclusion).

```text
RESULT moonshot253 verdict=KILLED W_J19=+1 parity_predicts_rank=even calib=t7,t8,t10,t11_all_match span=5/6->5/6 delta_paid=0 closes=0 grh=1 EXIT:0
```

## Friction footer

- Slowed: first disc-factorisation scout used `sympy.factorint`
  without a limit on t17/t18 calibration slices and hung in Pollard
  rho on a large cofactor (killed); calibration restricted to
  slices with the same disc shape as C19 and factorisations are
  hard-coded as claims, verified by exact product. Rule: for
  disc/root-number lanes, never call unbounded `factorint` on
  `disc(f_t)` for `t≥17` — claim-and-verify the factorisation.
- `sympy.factorint(p-1)` on the 51-digit prime also hung (>60s,
  killed), so no Pocklington certificate; primality there is BPSW,
  labelled as such in script and above. Everything else is exact
  integer/mod-`p` arithmetic.
- Guessed: nothing in the sign; kerDim calibration inputs are
  labelled repo inputs, and the parity-theorem status is stated as
  a ceiling, not used as an input.
