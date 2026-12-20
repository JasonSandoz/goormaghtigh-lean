# Wall 1 — C19 field data for g38

Swarm draft, 2026-12-19, head `1c3418e` plus uncommitted work.
No Lean run, no push. Computations below: Python 3 + SymPy 1.12
on this machine, exact integer arithmetic unless labelled numeric.
PARI/gp is not installed here, so no PARI timing is claimed.
Nothing here closes C19 or Wall 1.

Context (STATUS.md): C19 is Branch B `t = 19`, `y % 36 = 20`,
checked height bound `log y < 36` in the spectral slice.
Exact-3 needs `dim Sel^(2) <= g - 2 = 16` (genus `g = 18`).
Brief fake Selmer dim 6 would make `dim ker psi <= 10` sufficient
**if** the fake/true normalisation imports as stated; that data
is not in the repo, so the slack statement stays conditional.

## The polynomial and field

`g38(z) = z^37 + 4 (z^36 + ... + z + 1)`, degree 37.
`K = Q[z] / (g38)` is the descent field, in the `g2t` family
(`ct_uniform_unit_selmer.lean`).

Exact identity, verified by expansion:

    (z - 1) g38(z) = z^38 + 3 z^37 - 4

SymPy `Poly.is_irreducible` over Q: **True** (exact factorisation
algorithm, not a numeric claim). Corroborating mod-p factor
degree patterns (exact, SymPy `factor_list` with modulus):

| p | factor degrees mod p |
|---|----------------------|
| 2 | 37 (in fact g38 = z^37 mod 2) |
| 3 | 1, 18, 18 |
| 5 | 4, 12, 21 |
| 7 | 1, 2, 16, 18 |
| 11 | 1, 3, 16, 17 |
| 31 | 6, 11, 20 |

## Discriminant: exact, fully factored

SymPy `discriminant(g38, z)` (exact resultant), 0.01 s:

    disc(g38) =
    3032903699220026880460758983510685113107850638732313036123499522397932086190855868417608515584

94 digits, positive, `log10 disc = 93.4818586208081`.
Full factorisation (`factorint`, 1.6 s; product re-multiplied and
checked equal; each factor `isprime`-checked):

    disc(g38) = 2^72 * 433 * 467 * 22259 * 393611657377
                * 362510470041896853815854444840444253302767198698173

The last factor is a 51-digit prime. This is the **polynomial**
discriminant. Field discriminant divides it:
`disc(g38) = disc(K) * [O_K : Z[z]]^2`.

Consequences that are exact deductions, not computation:

- Every odd prime exponent is 1, so the odd part of the index
  `[O_K : Z[z]]` is 1, `disc(K)` has odd part exactly
  `433 * 467 * 22259 * 393611657377 * P51`, and each of those
  five primes ramifies in K with discriminant exponent 1.
- The index is a power of 2, at most `2^36`. So maximal-order
  computation is a purely 2-adic problem: `O_K` differs from
  `Z[z]` only at 2. Whether 2 ramifies in K, and the exact
  2-part of `disc(K)`, are **not** determined by the above.
- Dedekind criterion at 2 fails (index divisible by 2):
  `g38 = z^37 mod 2` and `(g38 - z^37)/2 = 2(z^36+...+1)`
  is 0 mod 2, so the criterion gcd is nontrivial. Hence
  `2 | [O_K : Z[z]]`; `Z[z]` is not maximal at 2. This is the
  same 2-adic trap as the smaller curves, now with `2^72`
  in the polynomial discriminant to distribute between
  `disc(K)` and `index^2`.
- Mod-p factorisation at the odd ramified primes shows the
  expected single squared linear factor, e.g. mod 433 factor
  degrees/exponents include `(z - 168)^2` plus distinct factors
  of degrees 1,2,2,3,8,19; mod 467 includes `(z - 206)^2`;
  mod 22259 factor degrees 1,1,(1)^2,2,3,28. Since the index
  is prime to these primes, these are the prime-ideal
  factorisation types: exactly one ramified prime above each,
  ramification index 2, residue degree 1, rest unramified.
  Factorisation types above `393611657377` and `P51` were not
  computed (modulus too large for the time box; not needed for
  the ramification conclusion).

Ramified primes in K, summary: **433, 467, 22259,
393611657377, P51 certainly; 2 unknown** (needs the 2-maximal
order). No other prime ramifies. Only six candidate primes is
the single most useful structural fact here: any genus-theory /
ambiguous-class style bound on `Cl_K[2]` has very few ramified
inputs, even though K/Q is not Galois and the classical formula
does not apply directly.

## Signature and unit rank

Exact real-root isolation (SymPy `Poly.intervals`, Sturm-based):
exactly **one** real root, isolating interval `(-4, -3)`.
Numeric refinement puts it at `-3 - 8.9e-19` approximately;
this is consistent with `g38(-3) = 1` (exact, below) and
`g38'(-3) = 112570976472749341` (exact), so the root sits about
`1/g38'(-3) ~ 8.9e-19` left of -3. Do not use `-3` as the root.

Signature: `(r1, r2) = (1, 18)`. Check: `1 + 2*18 = 37`, and
discriminant sign `(-1)^r2 = +1` matches the positive disc.
Unit rank: `r1 + r2 - 1 = 18`. Roots of unity in K: only `+-1`
(only one real embedding, and any root of unity would give a
cyclotomic subfield with `r1 = 0` unless `+-1`; stated as the
standard deduction, not a computed certificate).

An 18-dimensional unit lattice is the core difficulty for any
bnf-style computation: fundamental units, regulator, and
2-saturation all live in rank 18, before class-group relations.

## Norms and explicit units / S-units

For monic g38, `Norm(a - z) = g38(a)` exactly. Computed:

| element | norm | remark |
|---------|------|--------|
| `-3 - z` | 1 | **unit**; `-(z+3)` also norm 1 (odd degree) |
| `-1 - z` | 3 | `Norm(1 + z) = -3` |
| `-z` | 4 | `Norm(z) = -4` |
| `1 - z` | 149 | 149 prime |
| `-2 - z` | 45812984492 | `= 4 * 11453246123` (not factored further) |
| `2 - z` | 687194767356 | `= 4 * 171798691839` (not factored further) |

So the universal unit `-(z+3)` (norm 1) and S-units `z`
(norm -4, support above 2) and `1+z` (norm -3, support above 3)
are explicit, matching the uniform family. These are 3 elements
in a rank-18 unit group plus S-parts: nowhere near a generating
set, and their independence/saturation mod squares is uncomputed.
Note `g38(-3) = 1` exactly, as for g14; the near-root at -3 is
why this element is a unit of presumably large regulator
contribution (one embedding sends it to about `8.9e-19`, so
other embeddings must be correspondingly large; regulator size
not computed, do not quote a value).

## PARI feasibility at degree 37, honestly

Not tested here (no gp installed); assessment from the data above
and standard algorithm behaviour, labelled as estimate:

- `nfinit` (maximal order): plausibly feasible. Degree 37 is
  large but the order problem is purely 2-adic (index a power
  of 2, odd part already maximal), and PARI round-4 style
  p-maximal orders only need work at p = 2. The 51-digit
  ramified prime does not block nfinit; it appears in disc(K)
  but needs no factorisation search since disc(g38) is already
  fully factored above. First concrete step if PARI is obtained:
  `nfinit` with the factored discriminant supplied, record
  `nf.disc`, index, and 2-factorisation type; that settles
  whether 2 ramifies and gives the integral basis Wall 2 needs.
- `bnfinit` (class group + fundamental units): **not feasible
  unconditionally, and GRH-conditional success is doubtful.**
  Reasons, all from computed data: degree 37, unit rank 18,
  `|disc(K)|` at most `10^93.5` and at least the odd part
  `~10^71.8` (disc(g38)/2^72), Minkowski bound using disc(g38)
  already `~10^33.7` (computed: `(4/pi)^18 * 37!/37^37 *
  sqrt(disc) ~ 10^33.74`; disc(K) smaller only helps by the
  2-index factor). Relation search over prime ideals up to any
  Bach-type bound at this discriminant, in rank 18, is far
  beyond the C13 case the brief already records at ~3000 yr
  for full bnfcertify. Do not plan on `bnfinit`/`bnfcertify`
  output for C19; that is a recorded dead end, not a queue item.
- What might be feasible instead, in order:
  1. `nfinit` + integral basis + prime factorisations at
     S = {2, 3} and the ramified primes (data import for
     Wall 2 certificates; no class group needed).
  2. S-unit computation for small S via `bnfsunit` still needs
     bnf data in PARI, so it inherits the infeasibility;
     explicit units above plus square-closure identities are
     the current substitute.
  3. A 2-rank bound `dim Cl_K[2] <= 10` (the actual Wall 1
     need under the conditional slack) via ramification-only
     inputs: five odd ramified primes, possibly 2, unit norm
     indices. No such bound is proved here; K/Q non-Galois
     means genus theory must be re-derived or replaced
     (e.g. via the Galois closure, degree up to 37!, or via
     fake-Selmer local conditions directly). Kill criterion:
     if the bound needs the full class group, it is dead.
- Height bound interaction: `log y < 36` caps `y < 4.3e15`,
  still about `1.2e14` Branch-B bases. It does not make a
  finite search or a Coleman computation feasible by itself;
  it only bounds the finite-curve side. C19 remains a
  Selmer/Coleman curve, not a search problem.

## What is missing (obligations this creates/feeds)

- 2-maximal order, exact `disc(K)`, integral basis, index:
  needs PARI nfinit or equivalent; not computed here.
- Fundamental units (rank 18), regulator, 2-saturation:
  not computed; bnf route assessed infeasible above.
- `Cl_K[2]` / ker psi bound: open; ramified-prime list above
  is the input any new-idea bound must use.
- Fake Selmer dim 6 and normalisation: brief claim, not in
  repo; slack `ker psi <= 10` conditional on importing it.
- Coleman annihilator data at p = 2: Wall 2, untouched here.

## Reproduction

```python
import sympy as sp
z = sp.symbols('z')
g = z**37 + 4*sum(z**i for i in range(37))
sp.expand((z-1)*g)                 # z**38 + 3*z**37 - 4
d = sp.discriminant(g, z)          # exact, 94 digits
sp.factorint(d)                    # 2^72 * 433 * 467 * 22259 * ...
sp.Poly(g, z).is_irreducible       # True
sp.Poly(g, z).intervals()          # one interval (-4, -3)
[(a, int(g.subs(z, a))) for a in [-3, -1, 0, 1]]  # norms 1, 3, 4, 149
sp.factor_list(g, modulus=433)     # squared linear factor (z-168)^2
```

Friction footer: no gp/PARI on this machine, so PARI feasibility
is assessment, not measurement; brief did not say whether
installing PARI was in scope, so I did not. Rule that would
help: swarm briefs state which external tools may be installed
vs assessment-only. Guessed: nothing numeric; Minkowski figure
uses disc(g38) as an upper bound for disc(K) and is labelled so.
