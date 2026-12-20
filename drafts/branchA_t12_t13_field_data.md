# Branch A t=12,13 field data: K = Q[z]/(g24), Q[z]/(g26)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS (bnfcertify C13 running on
main agent); light Python+SymPy only, script §8. Uncommitted
(Jason: leave uncommitted until the two walls finish; never-stop).
Template: branchA_t6_field_data.md checklist, as t10/t11.
No class number/Selmer/rank claimed for t=12; t=13 class group
is the C13 one (see §0/§3, conditional until certify log lands).

## 0. Curves/polynomials

Branch A: y%12=0, y>2000, 6<=t<=21. g2t t z =
z^(2t-1)+4*sum_{i=0}^{2t-2} z^i (ct_uniform_unit_selmer.lean:23-25).
t=12: g24 deg23, genus11, n=24. t=13: g26 deg25, genus12, n=26.
Computed y^(2t-1) g(1/y)=4*sum_{i<2t} y^i-3=f_t(y) both t,
K descent field, X=2x+1, X^2=f_t(y).
KEY: t=13 Branch A curve/field is identical to Branch B C13
(same t, same g26); only the y-slice differs (y%12=0 vs
y%36=20). All C13 field data imports verbatim; local/S-unit
data does NOT (3|y here, 3∤y there — but 3 is unramified
at t=13, §2, so the difference is slice/local-condition
normalisation, not ramification).

## 1. Irreducibility (computed)

Both SymPy is_irreducible True.
t=12 certificate: g24 mod17 irreducible deg23 [(23,1)] alone
proves irreducibility over Q. Degree 23 prime: no subfields.
t=13: mod7 [(1,1),(24,1)] + mod11 [(2,1),(23,1)]: common
sub-sum of factor degrees only 25 (24+1, 23+2; no proper
common sub-sum), proves irreducible. Matches C13 Newton
argument (drafts/wall1_c13_field_data.md).
Newton polygon at 2 both: single segment (0,2)-(23,0) slope
-2/23 gcd1 (t12), (0,2)-(25,0) slope -2/25 gcd1 (t13):
irreducible over Q2, 2 totally ramified e=deg, f=1 both.
Factor types: t12 mod3 [(1,2),(1,3),(2,3)x3], 5[3,9,11],
7[6,17], 11[3,3,17], 13[4,19], 17[23], 19[3,4,16],
23[1,22], 29[1,10,12], 31[1,1,2,5,14], 37[2,2,5,5,9],
41[1,2,7,13], 43[1,1,21], 47[1,6,16].
t13 mod3 [1,3x8], 5[5,10,10], 7[1,24], 11[2,23],
13[1,2,4,8,10], 17[1,24], 19[1,3,7,14], 23[1,1,1,3,19],
29[2,6,17], 31[1,3,5,16], 37[1,3,8,13], 41[1,24],
43[1,2,22], 47[1,2,7,15]. (degrees, exponent 1 unless shown)

## 2. Discriminants (computed exact, fully factored)

t12 disc(g24) = -11995110530269789033149575562191414556416571189755904
  = -2^44 * 3^23 * 131 * 1093 * 1677323 * 30156950740058633
53 digits, negative (r2=11 odd). 6 distinct primes.
t13 disc(g26) = 6229452574762883488076393685119661218338902381861403623424
  = 2^48 * 269^2 * 538073 * 1167482317 * 3456875449
    * 140841385373621
58 digits, positive (r2=12); identical to C13 disc in
drafts/wall1_c13_field_data.md (cross-check passed).
KEY pattern: 3 divides disc iff 3|t in data so far:
t6 3^11, t12 3^23 (exponent = deg), t10/t11/t13 no factor 3.
Label: observed pattern t=6,10,11,12,13 + Branch B 7,19;
mechanism not derived here. Ramified-3 difficulty recurs
at t=12 (like t6), absent at t=13.

## 3. Integral basis/index/field disc

t12 (SymPy Round-Two, 62s): basis 1,z,...,z^11,
z^12/2,...,z^22/2. Index 2048=2^11 (pure 2-power; in
particular 3∤index despite 3^23|disc).
 dK = -2859857208793113001143831148670056952575819776
    = -2^22*3^23*131*1093*1677323*30156950740058633
 log10|dK|=45.46, root disc 94.7, Minkowski ~9.4e14,
 Bach 12(ln|dK|)^2 ~131,462 (estimates from exact dK).
t13: SymPy integral_basis() CRASHES (ClosureFailure, 1/269
coercion in round_two; §8/friction). Use PARI C13 values
instead, already in repo: index 1101824=2^12*269,
 dK = 5131276625031220962583755683685140497929601024
    = 2^24*538073*1167482317*3456875449*140841385373621
(drafts/pari_20261219_c13_bnfinit.log; 269 index prime,
unramified). bnfinit clgp trivial there, GRH/heuristic-
conditional; bnfcertify running on main agent at writing
time, log incomplete — do NOT claim hK=1 certified yet.
t12 bnfinit feasibility: Bach base ~1.3e5 routine size,
unit rank 11; assessment only (C13 dK~5e45 bnfinit 1.1s
precedent), no hK claim. PARI nfinit confirmation step 1 §7.

## 4. Signature/units (computed)

Exactly 1 real root both, in (-4,-3); g(-3)=1 both,
g24'(-3)=23535794707, g26'(-3)=211822152361.
t12 signature (1,11), unit rank 11=genus, ambient unit
mod squares dim r1+r2=12.
t13 signature (1,12), unit rank 12=genus, ambient dim 13
(matches C13). Torsion ±1 deduction (one real embedding,
odd degree; C13 bnf tu=[2,-1] confirms t13).

## 5. Ramification/decomposition

Ramified exactly prime divisors of dK (given §3):
t12 {2,3,131,1093,1677323,30156950740058633};
t13 {2,538073,1167482317,3456875449,140841385373621}.
2 totally ramified both (Newton §1).
t12 odd p, v_p(dK)=1 for p>=131, p∤index, Dedekind applies,
one e=2,f=1 prime each: 131: (2,1)+(1,1)+(1,2)+(1,4)+(1,14)
[mod131 types (1,1),(1,2),(2,1),(4,1),(14,1)];
1093: (2,1)+(1,1)+(1,2)+(1,3)+(1,7)+(1,8);
1677323: (2,1)+(1,5)+(1,16); P=30156950740058633: e=2,f=1
prime exists by v=1, rest of decomposition not computed
(mod-P factorisation skipped, large prime; PARI step §7).
t12 p=3: v3(dK)=23, 3∤index, Dedekind DOES apply (unlike
t6 where 3|index): mod3 [(1,2),(1,3),(2,3),(2,3),(2,3)]
gives (e,f)=(2,1),(3,1),(3,2),(3,2),(3,2); sum ef=23 ✓.
Wild ramification (e=3=p) at three primes — local matrix
at 3 is the hard part, as at t6, but decomposition is now
explicit without PARI.
t13 odd ramified: v=1, Dedekind, e=2,f=1 each; computed
538073: (2,1)+(1,1)+(1,1)+(1,5)+(1,15). 269 unramified,
mod269 [(1,2),(23,1)] is power-basis shadow only (269|index),
true decomposition (1,1)+(1,23) or (1,24)... not asserted;
PARI idealprimedec in C13 pipeline. 3 unramified,
decomposition from mod3 [1,3x8]: (1,1)+8x(1,3).

## 6. Norms/anchors (computed)

N(z)=-4, N(-z)=4 both (deg odd). N(-1-z)=3, N(1+z)=-3 both.
t12: 3 ramified, -1-z supported above 3 with valuations
from §5 decomposition — S-unit bookkeeping at 3 must
include it (t6-like). t13: 3 unramified, -1-z S-unit only
if primes above 3 in S by choice (Branch-B-like).
N(-3-z)=1 explicit unit both. g(1)=93=3*31 (t12),
101 prime (t13): N(1-z)=-93/-101. D0 anchor -z above 2 only.

## 7. Exact-3 threshold / pipeline

Threshold dim Sel <= t-3: t12 **9** (genus11), t13 **10**
(genus12, same as C13). Ambient unit dims 12/13: local cuts
must remove >=3 from unit part before Cl_S[2] slack.
Repo unit Selmer bound dim<=t-2=10/11 still 1 above threshold.
Point counts affine+inf: t12 p2..17: 3,5,3,15,11,25,13;
t13: 3,4,7,8,13,16,16. #C(F2)=3 both, Exact-3 shape applies.
Pipeline: t13 field/class data = C13 (import, conditional
flag until bnfcertify lands); Branch A t13 still needs its
own fake/local matrices for y%12=0 slice — do not reuse
Branch B local data blindly. t12: field data done here;
hard parts hK/Cl[2] (unknown), wild local conditions at 3,
fake normalisation. Coleman bridge t-generic both.
PARI steps main agent serialized, quit;, timeout+tee:
1 nfinit g24 confirm disc/index/sign/basis §3 (g26 done C13).
2 idealprimedec t12 at 3,131,1093,1677323,P confirm §5.
3 bnfinit g24 label GRH/heuristic; clgp/fu(11)/tu/reg.
4 bnfcertify g24; record elapsed; t13 certify already running.
5 bnfsunit S above {2,3}+ramified (t12) / normalisation
 decision (t13), norm/D0/local matrices incl. v=3 wild (t12),
 with normalisation declaration per agents.md.
6 Recompute fake dim from matrix vs threshold 9/10.

## 8. Script (SymPy light; t12 integral_basis 62s, t13 crashes)

```python
import sympy as sp, math
z,y=sp.symbols('z y')
for t in [12,13]:
 n=2*t-1; g=z**n+4*sum(z**i for i in range(n))
 print(t, sp.Poly(g,z,domain='ZZ').is_irreducible)
 for p in [3,5,7,11,13,17,19,23,29,31,37,41,43,47]:
  fl=sp.factor_list(g,modulus=p)
  print(p,sorted((sp.degree(f),e) for f,e in fl[1]))
 d=int(sp.discriminant(g,z))
 fac={p:e for p,e in sp.factorint(d).items() if p>0}
 print(d,fac)  # filter p>0 drops -1; factorint NO timeout kwarg
 print(sp.Poly(g,z).count_roots(-sp.oo,sp.oo),
       [g.subs(z,c) for c in [0,1,-1,-3]])
 K=sp.QQ.algebraic_field(sp.RootOf(g,0)); rows=[]
 for b in K.integral_basis():  # t13: ClosureFailure (269)
  c=[sp.Rational(str(v)) for v in b.to_list()][::-1]
  rows.append(c+[0]*(n-len(c)))
 idx=abs(1/sp.Matrix(rows).det()); print('index',idx,'dK',d/idx**2)
 for p in [2,3,5,7,11,13,17]:
  cnt=sum(1 for yy in range(p) for X in range(p)
    if (X*X-(4*sum(yy**i for i in range(2*t))-3))%p==0)
  print(p,cnt+1)
```
API traps applied per brief: factorint has no timeout kwarg
(sympy 1.12) — plain call, both discs factored <3s;
factorint(negative) includes -1 key — filtered p>0.

## Friction footer
- Slowed: SymPy integral_basis() crashes at t=13
  (ClosureFailure in round_two, 1/269 coercion) after t12
  took 62s; worked around via existing PARI C13 log, no
  recomputation. New trap for agents.md: SymPy maximal
  order unreliable when index has odd prime factor (269);
  check index primes from disc exponents first, prefer PARI
  nfinit values when in repo.
- Guessed: nothing numeric; 3|disc iff 3|t pattern, torsion,
  PARI feasibility labelled observation/deduction/assessment.
  t13 decomposition at 269 deliberately not asserted.
- Rule that would help: briefs pairing a t with an already-
  computed sibling (t13=C13) should say so, so agent imports
  instead of recomputing/crashing; template+checklist+API
  traps in brief worked, keep.
