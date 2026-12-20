# Branch A t=20,21 field data: K = Q[z]/(g40), Q[z]/(g42)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS; light Python+SymPy only,
script in §8. Uncommitted (Jason: leave uncommitted until the
two walls finish; never-stop). Template: branchA_t6_field_data.md.
No class number/Selmer/rank claimed. Two items are explicitly
NOT computed: t=20 discriminant cofactor factorisation and
integral bases/indices at both t (SymPy timeout, §3).

## 0. Curves/polynomials

Branch A: y%12=0, y>2000, 6<=t<=21 (t=22 eliminated).
g2t t z = z^(2t-1)+4*sum_{i=0}^{2t-2} z^i
(ct_uniform_unit_selmer.lean:23-25; landscape table
drafts/branchA_landscape.md t=20,21 rows: genus 19/20,
thresholds 17/18, composite t, quotient/cyclotomic scoping
recommended before Selmer).
t=20: g40 deg39, genus19, n=40. t=21: g42 deg41, genus20, n=42.
Computed y^(2t-1) g(1/y)=4*sum_{i<2t} y^i -3 = f_t(y) both t,
so K descent field, X=2x+1, X^2=f_t(y).

## 1. Irreducibility (computed)

Both SymPy is_irreducible True.
t=20: g40 mod5 irreducible deg39 [(39,1)] — single-prime
certificate. Newton polygon at 2 single segment (0,2)-(39,0),
slope -2/39, gcd1: irreducible over Q2, 2 totally ramified
e=39,f=1.
t=21: mod29 type [(1,1),(40,1)] + mod13 [(1,1),(19,1),(21,1)]
common sub-sum only 41. Newton (0,2)-(41,0) gcd1: irreducible
over Q2, 2 totally ramified e=41. Degree 41 prime (no
subfields t21); 39 composite but 39-cycle + tame transposition
(§5) suggests S39 (deduction, not computed).
Factor types: t20 mod3 [1,2,2,2,4x8],5[39],7[4,5,30],
11[5,5,29],13[4,12,23],17[4,5,5,25],19[1,1,4,5,6,7,15],
23[1,1,7,14,16],29[1,2,2,34],31[4,16,19].
t21 mod3 [(1,2),(1,3),(6,3),(6,3)],5[1,4,9,9,18],7[4,7,14,16],
11[1,1,15,24],13[1,19,21],17[1,6,34],19[7,13,21],
23[2,3,5,15,16],29[1,40],31[1,2,2,6,12,18].

## 2. Discriminants (computed exact; t21 fully factored, t20 partial)

t20 disc(g40) =
-4196142501496989922959149633123773209321871759924968178141331771774898257381074117531426148136779776
  = -2^76 * 11135027 * C70,
C70 = 4987458368620855930264968946860906647446105228817981743262763923459333
70 digits, composite (isprime False), no prime factor <1e6
(trial division), not split by Pollard rho in 90s. Product
re-multiplied exact. 100 digits, negative (r2=19 odd).
**3 does not divide disc(g40)** (mod3 type squarefree §1):
3 unramified at t20, Branch-B-like local at 3.
t21 disc(g42) =
6466400337024872076380423095753281743025390178394156072228229921640141309952752799261905421303814392119296
  = 2^80 * 3^41 * 167 * 197 * 31195559
    * 142894667505048616705541866041522669838804523099527
106 digits, positive (r2=20). Fully factored, product
re-multiplied; 51-digit cofactor prime (SymPy isprime).
**3 heavily ramified at t21** (v3=41), like t6/t9 (3|t
pattern); all other odd exponents 1. Only 6 distinct primes.

## 3. Integral basis/index/field disc (NOT computed)

SymPy integral_basis() at t21 timed out at 280s (degree 41);
not attempted at t20 to avoid a second heavy run. Index and
dK are therefore unknown here — do not cite the half-power
pattern from t8-t11 (index 2^(t-1)) as data at t20/21, it is
a prior only.
Constraints from disc(g)=index^2 * dK (index^2 | disc(g)):
t20 index = 2^a * m, a<=38, m^2 | 11135027*C70, 11135027
exponent1 so 11135027 ∤ index.
t21 index = 2^a * 3^b, a<=40, b<=20 (odd exponent-1 primes
excluded); whether 3|index is open, so Dedekind at 3 is
not available yet (contrast t9).
Sizes (float, from disc(g), labelled upper bound for |dK|):
log10|disc| 99.62 (t20), 105.81 (t21); root disc <=358/381.
These are the largest Branch A fields; bnfinit feasibility
is an assessment question for PARI, no hK claim. Landscape
route (quotient/cyclotomic first, deg-39/41 Selmer last)
stands.

## 4. Signature/units (computed)

Exactly 1 real root both, g(-3)=1, g40'(-3)=1013138788254744067,
g42'(-3)=9118249094292696601.
t20 signature (1,19), unit rank 19 = genus, ambient unit
mod squares dim 20. t21 signature (1,20), unit rank 20,
ambient dim 21. Torsion ±1 deduction (one real embedding,
odd degree).

## 5. Ramification/decomposition

t20: ramified includes 2 (total, e=39) and 11135027
(v=1 in disc => ∤index, Dedekind: (2,1),(1,2),(1,10),(1,25)
from mod-p type [(1,2),(2,1),(10,1),(25,1)]). Prime divisors
of C70: ramification unknown until C70 factors (exponent-1
divisors would ramify; squared divisors could be index
primes). 3 unramified, decomposition from mod3:
(1,1), 3x(1,2), 8x(1,4).
t21: ramified exactly {2,3,167,197,31195559,P51}: exponent-1
odd primes ramify and ∤index; 3 ramifies since v3(disc)=41
odd cannot be absorbed by index^2 alone. 2 total e=41.
Dedekind at exponent-1 primes:
167: (2,1),(1,1),(1,3),(1,35); 197: (2,1),(1,17),(1,22);
31195559: (2,1),(1,6),(1,14),(1,19); P51 decomposition not
computed (mod-P51 factorisation skipped, light-CAS scope).
3 decomposition unknown (index at 3 open, §3); mod3 shadow
[(1,2),(1,3),(6,3),(6,3)] only.

## 6. Norms/anchors (computed)

N(z)=-4, N(-z)=4 both (odd degree); D0 anchor -z supported
above 2 only. N(-1-z)=3, N(1+z)=-3 both: at t20 3 unramified
(S-unit only if primes above 3 in S by choice); at t21 3
ramified, -1-z supported above 3 by ramification (t6-like).
N(-3-z)=1 explicit unit both. g(1)=157 (t20), 165=3*5*11
(t21): N(1-z)=-157/-165.

## 7. Exact-3 threshold / pipeline

Threshold dim Sel <= t-3: t20 **17** (genus19), t21 **18**
(genus20). Ambient unit dims 20/21: local cuts must remove
>=3 from unit part before any Cl_S[2] slack. Point counts
affine+inf computed: t20 p2..17: 3,6,3,9,5,19,13;
t21: 3,5,6,15,11,18,14. #C(F2)=3 both, Exact-3 shape applies.
Pipeline: hardest Branch A degrees; per landscape, quotient/
cyclotomic scoping before Selmer at both composite t.
t20 local at 3 Branch-B-like; t21 local at 3 t6-like and
index-at-3 must settle first. Coleman bridge t-generic.
PARI steps main agent serialized, quit;, timeout+tee:
1 nfinit g40/g42: disc/index/sign/basis (settles §3, and
  C70 prime divisors via factor(disc) if PARI ECM splits it).
2 idealprimedec ramified primes; at 3 for t21.
3 bnfinit label GRH/heuristic; clgp/fu(19/20)/tu/reg.
4 bnfcertify only if bnfinit returns and budget allows.
5 bnfsunit + norm/D0/local matrices with normalisation
  declaration; fake dim vs threshold 17/18.

## 8. Script (SymPy light; disc factorisation Pollard, time-boxed)

```python
import sympy as sp, math, random, time
z,y=sp.symbols('z y'); random.seed(1)
for t in [20,21]:
 n=2*t-1; g=z**n+4*sum(z**i for i in range(n))
 print(t, sp.Poly(g,z,domain='ZZ').is_irreducible)
 for p in [3,5,7,11,13,17,19,23,29,31]:
  fl=sp.factor_list(g,modulus=p)
  print(p,sorted((sp.degree(f),e) for f,e in fl[1]))
 d=int(sp.discriminant(g,z)); print('disc',d)
 print(sp.Poly(g,z).count_roots(-sp.oo,sp.oo),
       [g.subs(z,c) for c in [0,1,-1,-3]])
 for p in [2,3,5,7,11,13,17]:
  cnt=sum(1 for yy in range(p) for X in range(p)
    if (X*X-(4*sum(yy**i for i in range(2*t))-3))%p==0)
  print(p,cnt+1)
# disc factorisation: trial division to 1e5 + Pollard rho,
# 90s deadline per t (t21 complete, t20 leaves C70);
# plain sympy factorint hung >120s on t20 disc — do not use.
# integral_basis() t21 timed out 280s — do not rerun in swarm.
```

## Friction footer
- Slowed: sympy factorint hung >120s on 100-digit t20 disc
  (killed; Pollard rho split 2^76*11135027, C70 unsplit in
  90s); integral_basis deg41 timed out 280s. Both are the
  known heavy-CAS traps at large degree.
- Guessed: nothing numeric; S39, torsion, half-power index
  prior labelled deduction/assessment. C70 factorisation and
  indices/dK explicitly open, not papered over.
- Rule: field-data briefs for deg>=35 should pre-authorise
  partial discriminant factorisation + index-unknown as
  acceptable deliverable, with Pollard/ECM time-box stated,
  so agents do not burn slots on factorint/integral_basis.
