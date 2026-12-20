# Audit: user theorem 4 (cyclotomic pairwise coprimality, Branch A)

Date: 2026-12-19. Scope: this file only. No Lean, no git, no heavy CAS.
Light Python (SymPy) verification only, reproduced in §5.

Claim under audit, for t ∈ {6, 8, 9, 12, 16, 18} (i.e. 2t = 2^α·3^β)
and Branch A y ≡ 0 (mod 12):

> Every Φ_d(y) ≡ 1 (mod 6) and all pairwise resultants divide powers
> of 2 and 3, so {Φ_d(y)} are strictly pairwise coprime and every
> prime p | Φ_d(y) satisfies p ≡ 1 (mod lcm(3, d)). At t = 18, primes
> dividing Φ₃₆, Φ₁₈, Φ₁₂ are forced to be ≡ 1 (mod 36, 18, 12)
> respectively (with Φ_d ≡ 1 mod 16 and mod 27 for the higher d).

## 0. Verdict

| Sub-claim | Verdict |
|---|---|
| Φ_d(y) ≡ 1 (mod 6) | **True, and stronger**: ≡ 1 (mod 12), for every d > 1. False for d = 1 (Φ₁(y) = y−1), which must be excluded — it is excluded from R₂ₜ(y) = ∏_{d∣2t, d>1} Φ_d(y), so this is a statement-precision point, not a mathematical problem. |
| Pairwise resultants are ± a power of 2 or ± a power of 3 (or ±1) | **True** for d, d′ ∣ 2t, 2t = 2^α3^β. |
| {Φ_d(y) : d ∣ 2t, d > 1} strictly pairwise coprime | **True** for y ≡ 0 (mod 6) (a fortiori Branch A). |
| Every prime p ∣ Φ_d(y) satisfies p ≡ 1 (mod lcm(3, d)) | **False as stated** for arbitrary Branch A y when 3 ∤ d (counterexample §3). **True** in either of two corrected forms: (a) p ≡ 1 (mod d) unconditionally; (b) p ≡ 1 (mod lcm(3, d)) if y is an actual solution of x²+x+1 = R₂ₜ(y), the extra factor 3 coming from the RHS, not from cyclotomic theory. |
| t = 18: p ∣ Φ₃₆/Φ₁₈/Φ₁₂ ⇒ p ≡ 1 (mod 36/18/12) | **True unconditionally** (here 3 ∣ d already, so lcm(3, d) = d and form (a) suffices). |
| Φ_d ≡ 1 (mod 16) and (mod 27) "for the higher d" at t = 18 | **True for d = 18, 36** (both moduli); Φ₁₂ ≡ 1 (mod 16) but **not** (mod 27) in general (y = 12: Φ₁₂(12) = 20593 ≡ 19 mod 27). The phrase "higher d" must be pinned to d ∈ {18, 36}. |

Net: the coprimality core is correct and clean; the prime-congruence
conclusion needs the solution hypothesis (or restriction to 3 ∣ d)
before it is quotable. With that repair the theorem is sound, but note
§4: for 3 ∣ d the congruence p ≡ 1 (mod d) is the standard order
argument and is not by itself a new restriction on solutions.

## 1. Φ_d(y) ≡ 1 (mod 12) for d > 1

Φ_d ∈ Z[X] and Φ_d(0) = 1 for every d > 1. For y ≡ 0 (mod 12),
Φ_d(y) ≡ Φ_d(0) = 1 (mod 12). This is stronger than the claimed
mod 6 and needs no case analysis on d. In particular no prime divisor
of Φ_d(y) is 2 or 3. (d = 1 is the unique exception: Φ₁(0) = −1.)

## 2. Resultants and pairwise coprimality

Standard fact: for m ≠ n, Res(Φ_m, Φ_n) = ±1 unless m/n or n/m is a
prime power q^k, in which case |Res(Φ_m, Φ_n)| = q^{φ(min(m,n))}.
(Checked against all divisor pairs at t = 18 in §5: the nontrivial
resultants are 2, 3, 4, 9, 64, 81 — each a pure 2-power or 3-power.)

For m, n ∣ 2t with 2t = 2^α3^β, a prime-power ratio m/n can only be a
power of 2 or of 3, so every pairwise resultant is ±2^a or ±3^b
(a, b ≥ 0). Any common divisor of Φ_m(y) and Φ_n(y) divides
Res(Φ_m, Φ_n) (Bezout identity for the resultant in Z[X]), hence is
of the form 2^a or 3^b. But by §1 both values are ≡ 1 (mod 12), so
the common divisor is coprime to 6. Therefore

  gcd(Φ_m(y), Φ_n(y)) = 1 for all distinct m, n ∣ 2t, m, n > 1.

This is exactly "strictly pairwise coprime", and it is the genuinely
useful part of the theorem: the cyclotomic factors of R₂ₜ(y) share
no prime at all on Branch A for these t, with no exceptional primes
left over. (Contrast t with a prime factor ≥ 5, e.g. t = 10: ratios
can be powers of 5, resultants can be 5-powers, and §1 does not
exclude a common factor 5. The restriction 2t = 2^α3^β is essential.)

## 3. Prime divisors: p ≡ 1 (mod d) yes; mod lcm(3, d) needs the equation

Let p ∣ Φ_d(y), d ∣ 2t, d > 1, y ≡ 0 (mod 12). By §1, p ∉ {2, 3},
and since d's only prime factors are 2 and 3, p ∤ d. The order of
y mod p divides d (as Φ_d(y) ∣ y^d − 1) and is not a proper divisor
e of d: if e > 1 then p ∣ Φ_e(y), contradicting §2; if e = 1 then
y ≡ 1 (mod p), so p ∣ Φ_d(1), but Φ_d(1) = 1 if d is not a prime
power and Φ_d(1) = q ∈ {2, 3} if d = q^k — both excluded. Hence
ord_p(y) = d and

  d ∣ p − 1, i.e. p ≡ 1 (mod d).   (unconditional)

The extra factor 3 in lcm(3, d) does **not** follow when 3 ∤ d.
Counterexample (t = 8, d = 4, y = 12, which is Branch A):

  Φ₄(12) = 12² + 1 = 145 = 5 · 29,   5 ≡ 29 ≡ 2 (mod 3),

and neither 5 nor 29 is ≡ 1 (mod lcm(3, 4) = 12), though both are
≡ 1 (mod 4) as they must be. Φ₄(12) ≡ 1 (mod 12) does not force its
prime factors to be ≡ 1 (mod 3): a product of two primes ≡ 2 (mod 3)
is ≡ 1 (mod 3). This is the gap in the claim as stated.

Repair via the desk equation: if additionally x² + x + 1 = R₂ₜ(y),
then p ∣ x² + x + 1 with p ≠ 3 (§1). Then x³ ≡ 1 (mod p) and
x ≢ 1 (mod p) (else p ∣ 3), so ord_p(x) = 3 and 3 ∣ p − 1.
Combined with d ∣ p − 1:

  p ≡ 1 (mod lcm(3, d))   for every p ∣ Φ_d(y), d ∣ 2t, d > 1,
  whenever (x, y) solves x² + x + 1 = R₂ₜ(y), y ≡ 0 (mod 12).

So the claimed conclusion is correct **on solutions**, which is the
intended use; the audit point is only that the factor 3 is contributed
by the Eisenstein-norm shape of the RHS, and the brief/Lean statement
must carry the equation as a hypothesis. Stated for bare Branch A y
it is false.

For the t = 18 headline cases d ∈ {12, 18, 36}, 3 ∣ d already, so
p ≡ 1 (mod d) from the unconditional form gives p ≡ 1 (mod 12/18/36)
with no equation needed. That part of the claim is exactly right.

## 4. The mod 16 / mod 27 parenthetical, and what this does/doesn't buy

y ≡ 0 (mod 12) gives v₂(y) ≥ 2 and v₃(y) ≥ 1. Hence:

- Φ₁₈(y) = y⁶ − y³ + 1: y³ has v₂ ≥ 6, v₃ ≥ 3, so
  Φ₁₈(y) ≡ 1 (mod 64) and (mod 27).
- Φ₃₆(y) = y¹² − y⁶ + 1: y⁶ has v₂ ≥ 12, v₃ ≥ 6, so
  Φ₃₆(y) ≡ 1 (mod 4096) and (mod 729).
- Φ₁₂(y) = y⁴ − y² + 1: y² has v₂ ≥ 4, so Φ₁₂(y) ≡ 1 (mod 16);
  mod 27 fails in general (y = 12 gives 19 mod 27, §5).

So "Φ_d ≡ 1 mod 16 and mod 27 for the higher d" is correct with
"higher d" = {18, 36}, and in fact with room to spare.

Usefulness assessment (so the result is not oversold in the queue):
p ≡ 1 (mod d) for p ∣ Φ_d(y), p ∤ d, is the classical order argument
and holds for any y; it is a sieve congruence, not a closure. The
new content for Branch A is the *strict* coprimality of §2 (no shared
2/3 exceptionals, because the values are 1 mod 12) combined with the
solution-side fact that every prime factor of every Φ_d(y) is
≡ 1 (mod 3). Together these say each Φ_d(y) individually is a product
of primes ≡ 1 (mod 3), hence (Eisenstein integers, class number 1)
each Φ_d(y) is itself a norm a² − ab + b², with the factors for
distinct d coprime. That factorwise-norm splitting is the potentially
load-bearing consequence (a descent/sieve input); the bare congruence
p ≡ 1 (mod lcm(3, d)) is not. Any Lean formalisation should target
the coprimality + factorwise-norm statement, with the equation as a
hypothesis, rather than the congruence alone. Note the norm
representation is not unique a priori, so a further argument
(coprimality in Z[ω] plus size/argument constraints) would still be
needed to extract a contradiction; this theorem does not close any
t ∈ {6, 8, 9, 12, 16, 18} by itself.

## 5. Python verification (light, SymPy, EXIT:0)

```python
import sympy as sp
from sympy import cyclotomic_poly, divisors, gcd, factorint, resultant
x = sp.symbols('x')
for t in [6, 8, 9, 12, 16, 18]:
    ds = [d for d in divisors(2*t) if d > 1]
    vals = {d: int(cyclotomic_poly(d, x).subs(x, 12)) for d in ds}
    gcds = [gcd(vals[a], vals[b])
            for i, a in enumerate(ds) for b in ds[i+1:]]
    print(t, ds, 'mod12', {d: v % 12 for d, v in vals.items()},
          'maxgcd', max(gcds))
print('Phi4(12)=', 145, factorint(145))
for d in [12, 18, 36]:
    v = int(cyclotomic_poly(d, x).subs(x, 12))
    print(d, v, 'mod16', v % 16, 'mod27', v % 27)
ds = [d for d in divisors(36) if d > 1]
for i, a in enumerate(ds):
    for b in ds[i+1:]:
        r = resultant(cyclotomic_poly(a, x), cyclotomic_poly(b, x), x)
        if abs(r) != 1: print('Res', a, b, r)
```

Output:

```
6  [2, 3, 4, 6, 12]        mod12 all 1   maxgcd 1
8  [2, 4, 8, 16]           mod12 all 1   maxgcd 1
9  [2, 3, 6, 9, 18]        mod12 all 1   maxgcd 1
12 [2, 3, 4, 6, 8, 12, 24] mod12 all 1   maxgcd 1
16 [2, 4, 8, 16, 32]       mod12 all 1   maxgcd 1
18 [2, 3, 4, 6, 9, 12, 18, 36] mod12 all 1   maxgcd 1
Phi4(12)= 145 {5: 1, 29: 1}
12 20593 mod16 1 mod27 19
18 2984257 mod16 1 mod27 1
36 8916097462273 mod16 1 mod27 1
Res pairs (t=18, |Res| != 1): (2,4)=2 (2,6)=3 (2,18)=3 (3,6)=4
  (3,9)=9 (3,12)=4 (4,12)=9 (4,36)=9 (6,12)=4 (6,18)=9
  (9,18)=64 (9,36)=64 (12,36)=81 (18,36)=64
```

This verifies: values ≡ 1 (mod 12), pairwise gcd 1 at y = 12 for all
six t, the §3 counterexample, the §4 congruences including the
Φ₁₂ mod 27 failure, and that every nontrivial resultant at t = 18 is
a pure 2-power or 3-power.

## 6. Corrected statement (quotable form)

> Let t ∈ {6, 8, 9, 12, 16, 18}, y ≡ 0 (mod 12), y ≥ 12. For every
> d ∣ 2t with d > 1, Φ_d(y) ≡ 1 (mod 12), and the values
> {Φ_d(y) : d ∣ 2t, d > 1} are pairwise coprime. Every prime
> p ∣ Φ_d(y) satisfies p ≡ 1 (mod d); in particular at t = 18,
> p ∣ Φ₁₂(y), Φ₁₈(y), Φ₃₆(y) implies p ≡ 1 (mod 12), (mod 18),
> (mod 36) respectively, and Φ₁₈(y), Φ₃₆(y) ≡ 1 (mod 16) and
> (mod 27). If moreover x² + x + 1 = R₂ₜ(y) for some integer x, then
> every such prime satisfies p ≡ 1 (mod lcm(3, d)), and each Φ_d(y)
> is a norm from the Eisenstein integers.

## Friction footer

- Trouble: the prime-congruence conclusion was stated without the
  hypothesis that makes the factor 3 true. The cyclotomic half gives
  p ≡ 1 (mod d) only; p ≡ 1 (mod 3) for 3 ∤ d comes from the RHS
  x²+x+1, and Φ₄(12) = 5·29 is a one-line counterexample to the bare
  statement. A brief quoting the unrepaired form into a Lean lemma
  would encode a false statement (the false-quantification trap).
- Rule: when a claimed congruence has two sources (order argument +
  equation shape), the statement must name both hypotheses explicitly,
  and the audit must test the claim on a non-solution point of the
  slice (here y = 12) before accepting it — slice-membership alone
  must never be silently upgraded to solutionhood.
- Secondary: "higher d" and the d = 1 exclusion were left implicit;
  both are exactly the kind of unpinned quantifier that breaks a port.
  Pin index sets in the statement, not in the surrounding prose.
