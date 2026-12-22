# swarm126 moonshot207 (swarm117 series) — Frobenius coin problem / numerical semigroups (Apéry set, Frobenius number, genus) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤206 on disk at allocation, plus 208
Burnside/Pólya landed in parallel — different mechanism) and
`drafts/theories{,2}/` (B1–B50 territory) for
`frobenius coin|numerical semigroup|ap.ry set|frobenius number|chicken mcnugget|semigroup genus`
= 0 hits outside this file. Closest neighbours, different mechanisms:
moonshot103 (Chevalley–Warning/EGZ zero-sum forcing mod p — congruence
forcing, no additive semigroup/gaps), moonshot166 (Hindman finite-sums
ultrafilter — existence of finite-sum sets, no Apéry/Frobenius bound),
moonshot205 (Dilworth/Mirsky poset decomposition). This lane is the
classical coin problem: for `S=⟨a1,…,ak⟩⊆ℕ`, `gcd=1`, the Apéry set
`Ap(S,m)={least s∈S : s≡r mod m}` gives canonical residue
representatives, Frobenius number `F=max Ap−m` (largest gap), genus =
#gaps.

## The idea

Encode known orbit divisors by a nonnegative integer invariant
(norm, degree, log-height rounded, exponent of a prime) generating a
numerical semigroup `S`. Hope: (i) Apéry representatives mod `m`
(especially `m=2`, the `φ` coset) canonically produce an element in
the missing residue class, with size bounded by `max Ap`; (ii) the
Frobenius number bounds where the missing generator must appear, so
search above `F` is unnecessary / a gap count (genus) certifies the
missing coset is nonempty; (iii) coin representations of the Apéry
element translate back to a product/combination of known divisors
equal to a new generator.

## Cheap test (run, exact integers, `/tmp/m207.py`, EXIT:0)

```
S=<6,10,15> apery6 {0:0, 1:25, 2:20, 3:15, 4:10, 5:35}  F=29  genus=15
  gaps [1,2,3,4,5,7,8,9,11,13,14,17,19,23,29]
S=<6,10,14> apery6 {0:0, 1:None, 2:14, 3:None, 4:10, 5:None}  gcd=2
S=<4,6>     apery4 {0:0, 1:None, 2:6, 3:None}                  gcd=2
S=<4,6,9>   apery4 {0:0, 1:9, 2:6, 3:15}   # 9 = odd input already
C19-shaped: known phi=[0,0,0,0,0], combos coeff[-3,3]^5 = 16807 distinct
  tuples, phi=1 combos = 0
norm2 a=(1,0,0,0,0,0) = norm2 b=(0,0,0,0,1,0) = 1, but phi(a)=0, phi(b)=1
```

## Why it dies (structural, both horns exact)

1. **The missing coset is exactly the hypothesis the coin problem
   needs as input.** Numerical-semigroup theory requires `gcd=1`;
   the known span at a gap-1 slice lies in `ker φ`, so every
   nonnegative (indeed every signed, 16807/16807 in the model)
   combination stays at `φ=0`. In semigroup language the generators
   are all even, `gcd=2`, the odd Apéry classes are *empty*
   (`<6,10,14>`: residues 1,3,5 = None), `F=∞`, genus infinite.
   Adding a generator that fills them (`<4,6,9>`, Apéry odd class
   `=9`) means already possessing an odd/`φ=1` element — that *is*
   the missing generator. Apéry theory describes the semigroup you
   feed it; it never manufactures an element of a residue class
   disjoint from `⟨known⟩`. This is the same coset obstruction as
   every recombination lane, now with `gcd` as its exact witness.
2. **Even with `gcd=1`, a coin representation is not a divisor.**
   The invariant map is many-to-one and `φ`-blind: model tuples
   `a≠b` share norm² `=1` with `φ(a)=0≠1=φ(b)`, so an Apéry element
   (a bare integer, e.g. 25 or 35 above) does not determine a
   Mumford tuple, its residues mod the screen primes, or its `φ`.
   Nonnegative coin combinations also mismatch the group law:
   divisor addition is not coefficientwise addition of Mumford
   tuples (reduction mod `u` intervenes), coefficients are signed,
   and norms multiply rather than add — so `25=10+15` has no
   divisor-theoretic reading. The Frobenius bound bounds *gaps of
   `S`*, not the height of an element outside `⟨known⟩`; quoting it
   as a search bound for the missing generator is a category error.
   Pays 0 toward span, saturation, cond2, Coleman, or δ_class.

Do not retry with Sylvester `<a,b>` closed forms (`F=ab−a−b` — same
`gcd=1` input), with Apéry sets w.r.t. other moduli (residue classes
of `⟨known⟩` are still confined to the known cosets), with
multi-dimensional / affine semigroups (the `φ` hyperplane obstruction
is dimension-independent), or with genus as a δ_class/counting
certificate (genus counts gaps of a chosen invariant semigroup, not
class-group elements; cf. counting lanes already killed).

Salvage: none for H2.

`RESULT swarm126_moonshot207 theory=frobenius_coin_apery_semigroup novel=1 apery_odd_classes_empty=1 gcd_known=2 phi1_combos=0/16807 norm_phi_blind=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; grep needed `ap.ry` (accented `Apéry` evades an
  ASCII `apery` pattern — same en-dash/accent trap as moonshot206).
- 208 (Burnside/Pólya) landed on disk in parallel mid-lane; checked
  its title before writing the body — distinct, no collision.
- First model draft used `<6,10,15>` alone, which *looks* like Apéry
  producing odd classes; the kill only appears once generators are
  constrained to the known `φ=0` span (all even, `gcd=2`). Always
  impose the coset constraint on toy generators before quoting a
  semigroup/coin example.
