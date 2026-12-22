# Moonshot252 — extra automorphisms / quotient curve / Prym route: KILLED (all t=3..19)

Verdict: **KILLED**, exactly, at every slice `t=3..19` (test
`drafts/moonshot252.py`, EXIT:0, 1.6s). `Aut(C_t) = {1, hyperelliptic
involution}` for `C_t: X² = f_t(y) = 1+4y+…+4y^{2t-1}`. No extra
involution, no bielliptic/quotient curve of lower genus, no Prym factor
or split Jacobian from an automorphism. Not progress: H2 OPEN,
`delta_paid=0, closes=0`, spans/gaps unchanged. No commit/push, no
local Lean; only `drafts/moonshot252.{py,md}` written.

## Distinctness

Moonshots 230–250 are p-adic L, Weil/Tate, Brauer–Manin, height,
mod-2 Galois, S-unit, quadratic Chabauty, BDDF test functions,
Hasse–Weil/Stepanov, v-first 239–241/245, Eisenstein sieve, continued
fractions, ℓ/q-saturation 244/246/250, Richelot 247, audit 248,
ℓ-isogeny character 249 (251 not in tree at lane start; this lane was
assigned 252). Grep for `bielliptic|quotient curve|extra involution|
reduced automorphism|Prym` over `drafts/moonshot*.md`,
`drafts/theories{,2}/*.md`, `drafts/lane12*.md`: moonshot236 merely
*assumed* "no extra involution/endomorphism structure known on C_t";
theories t15/t23 discuss quotient/Prym curves of *other* covers
(`y→y^d`, `u³=Φ_d(y)`), never automorphisms of `C_t` itself. This lane
settles the assumed point. It does not touch endomorphisms of `J_t`
not coming from `C_t` (231/247/249 territory), nor isogenies.

## Why it could have worked

An extra involution (or any nontrivial reduced automorphism) would
give a quotient curve of genus < t−1 and a Prym factor of `J_t`;
Chabauty on the quotient plus Prym–Chabauty is a standard escape when
rank ≈ genus blocks plain Chabauty at the hard slices. For genus ≥ 2
hyperelliptic `C_t`, `Aut(C_t)/⟨ι⟩ ↪ PGL₂` preserving the branch set
`B ⊂ P¹`, `|B| = 2t` (roots of `f_t` plus ∞). So it suffices to kill
nontrivial Möbius maps preserving `B`.

## Exact certificate

Binary form `F(X,Y) = Y^{2t} f_t(X/Y)`, roots exactly `B`. Covariants
(transvectants, exact integer arithmetic):
`H=(F,F)₂` (order 2N−4, weight 2), `C=(F,F)₄` (order 2N−8, weight 4),
`D=(H,H)₄` (order 4N−16, weight 8), `N=2t`. Then

  `u(p) = C(p)² / D(p)`,  p ∈ B,

is representative-independent (orders `2(2N−8)=4N−16`), scale-of-`F`
independent (degrees `2·2=4`), and Möbius-invariant (weights `2·4=8`).
Any Möbius map preserving `B` permutes `{u(p)}`; if all `2t` values
are pairwise distinct it fixes every branch point, hence is identity.

Distinctness certified mod `p₀=1000003` (main slices also `999983`),
all asserted in-run for every `t=3..19`:
- `gcd(f,f′)=1`, `gcd(d,f)=1` mod p₀ where `d(y)=D(y,1)` — so `u(r_i)`
  is defined over Q and `Res(d,f)` is prime to p₀;
- `D(1,0)≠0` mod p₀ — `u(∞) ∈ Z_(p₀)`;
- `P(z)=∏_{affine r_i}(z−u(r_i))`, computed mod p₀ by traces in
  `F_{p₀}[y]/(f)` + Newton identities, is **separable** mod p₀
  (`gcd(P,P′)` degree 0). `P` has coefficients in `Z_(p₀)`
  (`1/d = A/Res(d,f)` in `Q[y]/(f)`; root power sums in `Z_(p₀)` as
  leading coefficient 4 is a unit mod p₀; Newton divisions by `k≤37`
  prime to p₀), so `disc P ≠ 0` over Q: affine `u`-values distinct;
- `P(u(∞))≠0` mod p₀, so `u(∞)` differs from all affine values over Q.

Controls asserted in-run: (1) covariant weight law
`C_{G∘M}=(det M)⁴(C_G∘M)`, `D_{G∘M}=(det M)⁸(D_G∘M)` as exact
polynomial identities for a generic integer octic `G` and integer `M`;
(2) positive control — symmetric branch set `{0,±1,±2,±3,∞}`
(automorphism `y→−y`) through the same pipeline gives `P` **not**
separable (`gcd(P,P′)` degree 3), so the test detects automorphisms
when present; (3) second prime reproduces the verdict at
`t∈{12,13,15,17,18,19}`.

```
RESULT moonshot252 verdict=KILLED slices=t3..19 reduced_automorphisms=0 quotient_route=dead delta_paid=0 closes=0 EXIT:0
```

Salvage: moonshot236's assumption is now a theorem for all slices;
any future quotient/Prym proposal must come from a cover, not from
`Aut(C_t)`. Buys nothing toward `delta_class`, C19 gap, saturation,
or Coleman.

## Friction footer

- Slowed: first invariant attempt `Q_i^N f′(r_i)⁴` (Schwarzian-type)
  is only affine-chart equivariant — common-factor law breaks when a
  Möbius map moves ∞ into the branch set (caught by numeric swap
  test). Fix: matched order/degree/weight covariant ratio
  `C²/D`, no chart choice. Rule: for branch-point invariants, match
  all three of order, degree, weight before trusting invariance.
- `gp`/Sage not on PATH in this VM; stdlib-only exact arithmetic
  sufficed (1.6s). No Lean run (serialized rule), no commit.
