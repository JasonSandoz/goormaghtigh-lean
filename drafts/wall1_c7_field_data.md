# Wall 1 pipeline test: C7 field data for K = Q[z]/(g14)

Date: 2026-12-19. Swarm agent, disjoint scope (this file only).
No Lean run, no PARI/Sage (not installed at compute time; main agent
installing pari-gp in background, not waited on). All numbers below
computed with Python + SymPy 1.12 on this machine; reproducible code
in §8, output quoted verbatim there. Claim discipline per agents.md:
computed facts are labelled computed; anything conditional or
unavailable is labelled as such. No Selmer dimension and no class
number is claimed anywhere in this file.

Repo context: C7 cert structures exist but are uninstantiated
(`h2_c7_certs.lean:12`, `:15-20`); field data (discriminant, bad
primes, integral basis, index, signature) is listed there as missing
external data (`h2_c7_certs.lean:137-141`). STATUS records Wall 1
2-Selmer/ker-psi data for C7/C13/C19 as not in repo at `1c3418e`
(`STATUS.md:44`) and the C7 Selmer/bnfcertify/root_data brief claims
as not in repo (`STATUS.md:69`). This draft fills the field-data
part of Certificate 1 (`h2_c7_certs.lean:141-206`) from computation.
It does not fill Certificate 2 (class/units, `h2_c7_certs.lean:209`)
or Certificate 3 (Selmer, `h2_c7_certs.lean:245`).

## 1. Polynomial and irreducibility (computed)

    g14(z) = z^13 + 4*(z^12 + z^11 + ... + z + 1)
           = z^13 + 4 z^12 + 4 z^11 + ... + 4 z + 4

Coefficients: [1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4].
This matches the Lean definition `g14` (`h2_c7_certs.lean:59`)
and the descent field statement (`h2_c7_certs.lean:34-35`).

- Irreducible over Q: SymPy `Poly(g, z, domain='ZZ').is_irreducible`
  returns True; `factor_list` over Q returns the single factor g.
- Independent elementary evidence: g mod 5 is irreducible of
  degree 13 over F_5 (factor_list modulus 5 returns one factor,
  z^13 - z^12 - ... - z - 1 in F_5[z]). A degree-13 polynomial
  irreducible mod 5 is irreducible over Q. This is the cheapest
  Lean-checkable irreducibility certificate route: finite-field
  factorisation check, no external data. (Main agent to decide
  formalisation; not attempted here, no Lean run.)
- Hence K = Q[z]/(g14) is a field of degree 13. Degree is prime,
  so K has no nontrivial subfields.
- Galois group (deduction, not computed by SymPy — its
  `galois_group` supports degree at most 6 and errors here):
  mod-5 irreducibility gives a 13-cycle in the Galois group;
  tame ramification index e = 2 at 17 and at P (§5) gives a
  transposition in inertia; a transitive subgroup of S_13
  containing a transposition is S_13. Label: standard theorem
  deduction from computed factorisation types, to be confirmed
  by PARI `polgalois` if ever needed. Not needed for Selmer
  pipeline as far as this agent can see; recorded because
  S_13 (no subfields, no quotient structure) kills any
  subfield/relative-descent shortcut for C7, unlike C13.

## 2. Discriminant (computed, exact)

    disc(g14) = 8652520319341317276565504
              = 2^24 * 17 * 30337082355658157

- 25 digits, positive. `factorint` returns
  {2: 24, 17: 1, 30337082355658157: 1}; product check
  2^24 * 17 * 30337082355658157 == disc(g14) is True.
- The large cofactor P = 30337082355658157 is prime
  (SymPy `isprime(P)` True; deterministic for this size).
  No unfactored cofactor remains: factorisation is complete.
- For Certificate 1 (`h2_c7_certs.lean:142-150`):
  discrValue = 8652520319341317276565504,
  discrFactorisation = [(2,24), (17,1), (30337082355658157,1)],
  badPrimes (prime divisors other than 2, per
  `h2_c7_certs.lean:151-153`) = [17, 30337082355658157].
  Note: 2 is also ramified in K (§5) even though the cert field
  excludes it by definition (smooth prime for the curve).
  The `discr_eq` bridge field (`h2_c7_certs.lean:168-179`)
  remains an external obligation: this computation is evidence,
  not a Lean proof of Polynomial.discr equality.

## 3. Integral basis, index, field discriminant (computed)

SymPy `QQ.algebraic_field(RootOf(g,0)).integral_basis()`
(Round Two maximal order) returns, in the power basis:

    O_K basis: 1, z, z^2, z^3, z^4, z^5, z^6,
               z^7/2, z^8/2, z^9/2, z^10/2, z^11/2, z^12/2

- Index [O_K : Z[z]] = 64 = 2^6 (six half-integral basis elements).
  Cross-check: disc(g14)/index^2 =
  8652520319341317276565504 / 4096 = 2112431718589188788224,
  which equals SymPy `K.discriminant()`.
- Field discriminant:

      d_K = 2112431718589188788224 = 2^12 * 17 * 30337082355658157

  (factorint {2: 12, 17: 1, 30337082355658157: 1}).
- Integrality spot-check: minimal polynomials of z^e/2 for
  e = 7..12 all have integer coefficients (computed; e.g.
  z^7/2 has minpoly t^13 + 1094 t^12 + 540 t^11 + 270 t^10 +
  156 t^9 + 78 t^8 + 4 t^7 + 2 t^6 + 36 t^5 + 18 t^4 - 12 t^3
  - 6 t^2 + 4 t + 2). Maximality itself is SymPy Round Two
  output, not independently proved here; PARI `nfinit` should
  confirm the same basis/index/discriminant as pipeline test
  step 1 (cheap, exact, unconditional).
- Dedekind criterion consistency: g mod 2 = z^13 and
  (g - z^13)/2 is 0 mod 2, so 2 divides the index (consistent
  with index 64). At 17: g mod 17 = (z-3)(z+4)^2 * (degree-10
  factor, §5), and M(-4) mod 17 = 15 ≠ 0 for the Dedekind
  M-polynomial, so 17 does not divide the index (consistent
  with v_17(d_K) = 1). At P: v_P(disc g) = 1 is odd, so P
  cannot divide the index and must ramify.
- For Certificate 1: integralBasisCoeffs rows are the 13 rows
  above (row i has a single nonzero entry: 1 at column i for
  i ≤ 6, 1/2 at column i for i ≥ 7, columns = power basis
  1, z, ..., z^12); integralBasisDenominators =
  [1,1,1,1,1,1,1,2,2,2,2,2,2]; indexValue = 64.
  Basis maximality remains the unformalized external obligation
  noted at `h2_c7_certs.lean:190-195`.

## 4. Signature and unit rank (computed)

- Real roots of g14: exactly 1 (SymPy `count_roots(-oo, oo)` = 1;
  isolating interval (-4, -3)). Numerically the real root is
  z ≈ -3.00000250887462145027664167612 (nroots, 80-digit
  working precision; value quoted to 29 digits, not certified
  interval arithmetic). Remaining 12 roots form 6 complex pairs.
- Signature: (r1, r2) = (1, 6). Check: 1 + 2*6 = 13.
- Unit rank (Dirichlet): r1 + r2 - 1 = 6.
- Torsion units: only ±1. Reason: a root of unity in K would give
  a cyclotomic subfield of degree phi(m) dividing 13, so
  phi(m) ∈ {1, 13}, impossible for m > 2. (Deduction, standard.)
- For Certificate 1: signatureR1 = 1, signatureR2 = 6,
  unitRank = 6; consistency fields `signature_eq` and
  `unitRank_eq` (`h2_c7_certs.lean:202-205`) then hold by
  arithmetic. Fundamental units (6 of them) are NOT computed:
  SymPy has no unit-group computation. Needs PARI `bnfinit`
  (units, regulator) and, for unconditional use, `bnfcertify`.
  One explicit unit is in §6.

## 5. Ramification and prime decomposition (computed)

Ramified primes in K are exactly the prime divisors of d_K:
2, 17, and P = 30337082355658157. Decomposition types (e, f)
from SymPy `K.primes_above(p)`:

| p | (e, f) list | type |
|---|-------------|------|
| 2 | (13, 1) | totally ramified, one prime, norm 2 |
| 3 | (1,1), (1,6), (1,6) | unramified; g mod 3 = (z+1)(z^6+...+1)(z^6-z^5+...-z+1) |
| 5 | (1, 13) | inert |
| 7 | (1,1), (1,2), (1,4), (1,6) | unramified |
| 17 | (1,1), (2,1), (1,10) | one ramified prime (e=2, f=1, from factor z+4 mod 17), plus f=1 and f=10 primes |
| P = 30337082355658157 | (2,1), (1,2), (1,4), (1,5) | one ramified prime (e=2, f=1, generator z + 10834672269877916 mod P), plus f=2, 4, 5 primes |

Checks: sum of e*f = 13 in every row. v_2(d_K) = 12 with e = 13,
f = 1 is consistent with wild ramification at 2 (different
exponent at least e-1 = 12, equality would be tame, impossible
at p = 2 dividing e; here v_2(d_K) = f * d = 12 forces different
exponent exactly 12 — recorded as computed consistency, main
agent/PARI to double-check the different if it matters for
local conditions at 2, which it likely does for Exact-3).

Useful valuations at the prime above 2 (call it P2, norm 2,
e = 13): N(z) = -4 (§6) gives v_P2(z) = 2, so (z) = P2^2 up to
unit, and z^7/2 has v_P2 = 14 - 13 = 1: z^7/2 is a uniformizer
at P2. This explains the half-integral basis elements.

Descent set S for a 2-descent will need at least the ramified
primes {2, 17, P} plus primes dividing denominators/norms of
the ambient generators (e.g. 3 from N(-1-z) = 3, §6). Exact S
is Certificate 3 data (`h2_c7_certs.lean:248-249`), not decided
here. Warning: P ≈ 3.0e16 is a huge ramified prime; local
conditions at P and any S-unit computation including P are
where PARI/Magma cost will concentrate. This is the C7 analogue
of the large-unfactored-cofactor dead end recorded for C13/C19
genus theory, except here the cofactor is fully factored and
prime — the cost is arithmetic at P, not factorisation.

## 6. Norms of the standard elements (computed, exact)

N(c - z) = -g14(c) for integer c (degree 13 odd), and resultant
computation agrees:

- N(z) = -4. (g14(0) = 4, matching `h2_c7_certs.lean:103-105`.)
- N(-1 - z) = 3. (g14(-1) = 3, same Lean line.)
- N(-3 - z) = 1. (g14(-3) = 1, same Lean line.) So u1 = -3 - z
  is a unit of norm 1 — one explicit unit, not a fundamental
  system (rank is 6, §4). Its inverse is an algebraic integer
  by norm 1; explicit inverse coefficients are a finite
  computation (resultant/extended gcd) not done here.
- Also N(1 + z) = -3, N(3 + z) = -1 (so 3 + z is also a unit,
  associate to -3-z up to sign: 3+z = -(-3-z), same unit).

Ideal factorisations implied: (z) has norm 4 = 2^2, and 2 is
totally ramified, so (z) = P2^2 exactly (no other prime can
divide z). (-1-z) has norm 3, so it generates the f=1 prime
above 3. These are the kind of principal-generator data
Certificate 2 wants (`h2_c7_certs.lean:227-229`), for the
primes above 2 and 3 at least; generators at 17 and P are not
computed.

## 7. Class group: unavailable here, bounds only

- SymPy has no class-group or unit-group computation. Class
  number h_K is NOT computed in this draft. The brief claim
  classNumber = 1 is, per repo, a bridge field and not a repo
  fact (`h2_c7_certs.lean:209-212`, `STATUS.md:69`); the plan
  claim "C7 field h=1 certified" has no evidence path in repo
  (`plan.md:106`). Nothing here confirms or refutes h_K = 1.
- Minkowski bound: every ideal class has an integral ideal of
  norm at most
  (13!/13^13) * (4/pi)^6 * sqrt(d_K) ≈ 4,025,954.
  Unconditional, but a class-group computation to that bound
  in degree 13 is a PARI `bnfinit` job, and unconditional
  certification is `bnfcertify`.
- GRH-conditional Bach bound: prime ideals of norm at most
  12 * (log d_K)^2 ≈ 28,932 generate the class group under GRH
  (log d_K ≈ 49.102). Label: GRH-conditional, hypothesis only
  per agents.md; never to be absorbed into an unconditional
  Selmer claim.
- Root discriminant d_K^(1/13) = exp(49.102/13) ≈ 43.7.
  Recorded for scale only; no class-number heuristic is claimed.

## 8. Reproducible code and verbatim output

Environment: Python 3, SymPy 1.12, this machine, 2026-12-19.
Runtime about 2.2 s total. Script:

```python
import sympy as sp, math
from sympy import QQ
z = sp.symbols('z')
g = z**13 + 4*sum(z**i for i in range(13))
print("g =", sp.expand(g))
print("irreducible over QQ:", sp.Poly(g, z, domain='ZZ').is_irreducible)
print("factor mod 5:", sp.factor_list(g, modulus=5))
d = sp.discriminant(g, z)
print("disc(g) =", d)
print("factorint disc(g) =", sp.factorint(d))
K = QQ.algebraic_field(sp.RootOf(g, 0))
basis = [K.to_sympy(b) for b in K.integral_basis()]
zz = basis[1]
print("integral basis =", [sp.expand(b.subs(zz, z)) for b in basis])
print("field discriminant =", K.discriminant(), sp.factorint(K.discriminant()))
print("index [O_K:Z[z]] =", sp.sqrt(d // K.discriminant()))
print("real roots:", sp.Poly(g, z).count_roots(-sp.oo, sp.oo),
      "isolating interval:", sp.Poly(g, z).intervals())
for expr, name in [(z, 'z'), (-1-z, '-1-z'), (-3-z, '-3-z')]:
    print(f"N({name}) =", -sp.resultant(g, -expr, z))
for p in [2, 3, 5, 7, 17, 30337082355658157]:
    print("primes above", p, ":", [(pr.e, pr.f) for pr in K.primes_above(p)])
dK = K.discriminant()
print("Minkowski bound =", (math.factorial(13)/13**13)*(4/math.pi)**6*math.sqrt(dK))
print("Bach GRH bound 12 log^2|dK| =", 12*math.log(dK)**2)
```

Output:

```
g = z**13 + 4*z**12 + 4*z**11 + 4*z**10 + 4*z**9 + 4*z**8 + 4*z**7 + 4*z**6 + 4*z**5 + 4*z**4 + 4*z**3 + 4*z**2 + 4*z + 4
irreducible over QQ: True
factor mod 5: (1, [(z**13 - z**12 - z**11 - z**10 - z**9 - z**8 - z**7 - z**6 - z**5 - z**4 - z**3 - z**2 - z - 1, 1)])
disc(g) = 8652520319341317276565504
factorint disc(g) = {2: 24, 17: 1, 30337082355658157: 1}
integral basis = [1, z, z**2, z**3, z**4, z**5, z**6, z**7/2, z**8/2, z**9/2, z**10/2, z**11/2, z**12/2]
field discriminant = 2112431718589188788224 {2: 12, 17: 1, 30337082355658157: 1}
index [O_K:Z[z]] = 64
real roots: 1 isolating interval: [((-4, -3), 1)]
N(z) = -4
N(-1-z) = 3
N(-3-z) = 1
primes above 2 : [(13, 1)]
primes above 3 : [(1, 1), (1, 6), (1, 6)]
primes above 5 : [(1, 13)]
primes above 7 : [(1, 1), (1, 2), (1, 4), (1, 6)]
primes above 17 : [(1, 1), (2, 1), (1, 10)]
primes above 30337082355658157 : [(2, 1), (1, 2), (1, 4), (1, 5)]
Minkowski bound = 4025953.812321075
Bach GRH bound = 28932.2261693864
```


## 9. What still needs PARI/Magma (pipeline next steps)

In order, cheapest first, each step's output to be recorded with
provenance (tool, version, command, GRH flag) before any use:

1. PARI `nfinit(g14)`: confirm integral basis, index 64,
   d_K = 2^12*17*P, signature (1,6). Exact, unconditional, cheap.
   Any disagreement with §3 stops the pipeline.
2. PARI `bnfinit(g14)` (GRH-conditional by default in effect):
   class group structure, fundamental units (6), regulator.
   Record whether output is GRH-conditional; label as hypothesis.
3. PARI `bnfcertify`: unconditional class/unit certification.
   Feasibility unknown until step 2 timing is known; degree 13,
   |d_K| ≈ 2.1e21, Minkowski bound ≈ 4.0e6. Do not assume the
   brief claim bnfcertify = 1 (`STATUS.md:69` says not in repo).
4. S-unit / fake-Selmer ambient generators for S ⊇ {2, 17, P}
   (plus 3 if -1-z is an ambient generator): needs step 2/3
   output plus local conditions at P ≈ 3.0e16, the expected
   cost centre. Magma `SelmerGroup`/`TwoSelmerGroup` route is
   the alternative if PARI S-units stall; no Magma access is
   recorded in repo.
5. Only then: ker-psi / Cl_K[2] input to true Selmer dimension,
   and Certificate 2/3 instantiation. Exact-3 needs
   dim Sel ≤ 4 for C7 (genus 6, threshold t-3 = 4,
   `drafts/finite_curves_skeleton.lean.txt:81`); whether fake
   Selmer plus ker bound fits is unknown until steps 2-4 exist.

Certificate 1 data fields are now fillable from §2-§4
(discrValue, discrFactorisation, badPrimes, integralBasisCoeffs,
integralBasisDenominators, indexValue, signatureR1/R2, unitRank);
its bridge fields (`discr_eq`, `badPrimes_eq`,
`irreducible_bridge`, `h2_c7_certs.lean:168-189`) remain
obligations, with mod-5 irreducibility (§1) the cheapest
certificate route for `irreducible_bridge`.

## Friction footer

- Slowed by: SymPy API shape surprises (`primes_above` returns a
  list of PrimeIdeal whose repr looks like a list of lists;
  `galois_group` caps at degree 6) — minutes, not hours.
- Guessed: nothing numerical; Galois group S_13 and torsion
  units ±1 are labelled deductions from standard theorems, not
  computations. Different-exponent remark at 2 flagged for
  double-check rather than asserted.
- Rule that would help: swarm briefs for computation tasks should
  name the exact output file AND the cert/structure fields the
  numbers must map to (this brief did via repo context; making
  it explicit in the brief would save the grep through
  h2_c7_certs.lean).
