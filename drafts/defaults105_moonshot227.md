# Moonshot227 — Sextic (order-6) Eisenstein lock `(-y/α₁)₆ = 1`, Branch B

Verdict: **KILLED as an H2 crack** (proved equivalent to moonshot226's
cubic lock plus a quadratic Jacobi identity; no salvage beyond 226's
mod-27 filter). `delta_paid=0, closes=0`.

Script: `drafts/defaults105_moonshot227.py` (stdlib, ~0.9 s, EXIT:0).

## Novelty grep

`sextic|sixth.power|order-6 character|μ6|μ₆` over `theories-h2.md`,
`master-theory.md`, `dead_end.md`, `drafts/swarm117_moonshot*.md`,
`drafts/crack104*.md`: no hits. Moonshot226 is the cubic lock
`(y/α₁)₃=(α₁/y)₃`; no order-6 symbol, and no use of the square/cube
interaction on the `y^t+1` factor, appears anywhere. This is the
natural strengthening of 226 — and it collapses, for a clean reason.

## The moonshot

Hypothetical solution `x²+x+1 = R_{2t}(y)`, Branch B: `y≡20 (mod 36)`,
`t≡1 (mod 6)` (t odd, `3∤t`). As in 226, `α=x−ω∈Z[ω]`,
`N(α)=R_{2t}(y)`, `α=λ·α₁'`, `α₁=u·α₁'` primary, `u` set by
`x mod 9∈{1,4,7}`. Write `M=N(α₁)=R_{2t}(y)/3=(A/3)·B` with
`A=y^t+1` (`v₃(A)=1`), `B=R_t(y)` (`3∤B`).

Claim: `(-y/α₁)₆ = 1`. Every `π|α₁` lies over `p|M`, `p≡1 (mod 3)`,
`p≠3`, with exponent `e_p=v_p(M)` (the conjugate `π̄∤α₁` since
`gcd(α,ᾱ)|√-3`). In the cyclic group `F_p^×` (`6|p-1`), an element
that is both a square and a cube is a sixth power, i.e. has sextic
symbol `1`.

- `p|A/3`: `y^t≡-1 (mod p)`, so `-y≡y^{t+1}=(y^{(t+1)/2})²` is a
  square (t odd); `y` is a cube mod `π` by 226's argument
  (`ord_p(y)|2t`, coprime to 3) and `-1` is a cube. So `-y` is a
  sixth power mod `π`: symbol `1`.
- `p|B`: `ord_p(y)|t` (odd) or `y≡1`, so `y` is a square and a cube,
  hence a sixth power; symbol of `-y` is that of `-1`,
  `(-1)^{(p-1)/6}`, i.e. `1` if `p≡1 (mod 12)`, `-1` if `p≡7 (mod 12)`
  (the only options for odd `p≡1 (mod 3)`).
- Total: `(-y/α₁)₆ = (-1)^{Σ_{p|B,\,p≡7(12)} e_p}`. But
  `y≡8 (mod 12)` and t odd give `B=R_t(y)≡1 (mod 12)` (terms after
  the first pair up as `y^{2k-1}+y^{2k}≡8+4≡0`), and under the
  hypothesis every `p|B` is `≡1 (mod 3)`, so `B≡1 (mod 12)` forces
  the exponent sum even. Hence `(-y/α₁)₆=1`. ∎

Hope: sextic reciprocity turns this into a condition on
`(α₁/y)₆`, computable from finite data (bits `x≡0/-1 mod q^e` for
`q|y`, and `x mod 9`), possibly eliminating Branch-B `y` that the
cubic lock (226: exactly one `x mod 9` per bit pattern, always)
cannot.

## Kill: μ₆ ≅ μ₃ × μ₂, and both components are already spent

A sextic symbol is determined by its square (the cubic symbol) and
its cube (the quadratic sign). Both are already accounted for:

1. **Square = moonshot226.** `((α₁/y_odd)₆)²` is the cubic symbol of
   226 (odd part), vacuous by the `u`-freedom in `x mod 9`.
2. **Cube = a Jacobi identity.** The sign of `(α₁/y_odd)₆` is
   `Jacobi(M/y_odd)`: for split `q≡1 (mod 3)` the `π,π̄` factors
   multiply to `Legendre(N(α₁)/q)`, and for inert `q≡2 (mod 3)`,
   `α₁^{(q²-1)/2}=N(α₁)^{(q-1)/2}` in `F_{q²}`. Since
   `3M=R_{2t}(y)≡1 (mod y_odd)`, this equals `Jacobi(3/y_odd)` —
   identically, for every bit pattern and every `x mod 9`. It
   restricts no pattern and eliminates no `y`.
3. **At 2 there is no sextic symbol at all.** `2` is inert in
   `Z[ω]`, residue field `F₄`, `F₄^×` of order 3; `(N-1)/6` is not
   an integer. Since `y` is even, sextic reciprocity cannot even be
   stated for the full denominator `y` — only `y_odd` survives,
   discarding exactly the 2-part that 226's cubic lock uses.

So the sextic lock equation in `μ₆` is *equivalent* to 226's cubic
equation plus an identity. It eliminates no `y`, and because the
quadratic part is pattern-invariant it adds no pattern restriction
beyond 226's mod-27 salvage filter either. KILLED in full generality.

## Exact computation (corroboration)

`drafts/defaults105_moonshot227.py`, EXIT:0:

```
local: cases=8 p=1mod3 primes checked=23 A-part symbol=1,
  B-part symbol=(-1)^((p-1)/6), B mod12=1 in all
patterns: y_total=139 patterns=1209
  parity_invariant_and_=_jacobi(3/y_odd): 139/139
  full_parity_class_attained=125
```

Local check: `y∈{20,…,272}`, `t=7`, at the primes `p≡1 (mod 3)`
dividing `A/3` resp. `B` (only those can lie under `π|α₁`).
Pattern check: all Branch-B `y≤5000`, all bit patterns × `x mod 9`;
`(α₁/y_odd)₆` computed in `Z[ω]` residue fields (split/inert).
Parity is invariant over bits and `x mod 9` and equals
`Jacobi(3/y_odd)` for 139/139 `y`; varying `x mod 9` steps the
symbol by even amounts only (pure cubic motion, as 226 predicts).
For 125/139 `y` all three values of the parity class occur; the
remaining 14 have the odd-part cubic part fixed, but 226's full
cubic lock (including the 2-part) is still satisfiable there.

## RESULT

```
RESULT moonshot227 verdict=KILLED_as_crack salvage=none_beyond_226
  mechanism=sextic_eisenstein_lock_(-y/alpha1)_6=1_branchB
  proof=mu6=mu3_x_mu2; square=moonshot226_cubic, cube=Jacobi(3/y_odd)_identity,
        sextic_at_2_undefined_(F4)
  computed local_cases=8 primes=23 y_le_5000=139 patterns=1209 parity_ok=139/139
  delta_paid=0 closes=0
```

Friction: first local test wrongly asserted every prime dividing
`A/3` or `B` is `≡1 (mod 3)` for arbitrary `(y,t)` — true only under
the hypothesis (`p|x²+x+1`) — and `t=13` trial-division factoring
was far too big; fixed by restricting to `p≡1 (mod 3)` primes at
`t=7` and stating the total-symbol step as proof (via `B≡1 mod 12`),
not numeric identity. No git/Lean/heavy CAS; caps untouched.
