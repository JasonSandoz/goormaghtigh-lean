# Branch A t=16,17 field data: K = Q[z]/(g32), Q[z]/(g34)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS; light Python+SymPy only,
script in §8. Uncommitted (Jason: leave uncommitted until the
two walls finish; never-stop). Template: branchA_t6_field_data.md,
same checklist. No class number/Selmer/rank claimed.

## 0. Curves/polynomials

Branch A: y%12=0, y>2000, 6<=t<=21
(`drafts/branchA_landscape.md:1`, `:9`, `:20`). g2t t z =
z^(2t-1)+4*sum_{i=0}^{2t-2} z^i (`ct_uniform_unit_selmer.lean:23-25`).
t=16: g32 deg31, genus15, n=32. t=17: g34 deg33, genus16, n=34.
y^(2t-1) g(1/y)=4*sum_{i<2t} y^i-3=f_t(y) (algebra, as t6 §0),
so K descent field, X=2x+1, X^2=f_t(y).

## 1. Irreducibility (computed + Newton)

2-adic Newton polygon single segment (0,2)-(31,0) slope -2/31
(t16), (0,2)-(33,0) slope -2/33 (t17); gcd(2,deg)=1 both:
irreducible over Q2 hence Q, 2 totally ramified e=deg, f=1.
No SymPy is_irreducible needed (it stalls at deg31, §8 friction).
Degrees: 31 prime, no subfields (t16); 33 composite (t17).
Galois deduction (standard theorem, not computed): tame e=2
ramification gives a transposition (§5); t16 mod19 type [2,29],
its 29th power is a transposition, transitive prime-degree
group with transposition is S31. t17 mod23 type [5,28], 28th
power is a 5-cycle, Jordan + transposition gives S33. Label:
deduction; no subfield/quotient shortcut expected either t.
Factor types computed: t16 mod3 [1,2,2,2,4,4,8,8],5[1,2,4,5,19],
7[1^2,3,3,4,4,5,10],11[1,10,20],13[1,3,4,4,4,15],17[4,4,23],
19[2,29],23[7,24],29[1,2,5,23],31[1,10,10,10],37[2,8,21],
41[1,2,4,24],43[3,11,17],47[1,12,18].
t17 mod3 [1,16,16],5[3,10,20],7[1,2,15,15],11[9,9,15],
13[12,21],17[1,2,5,8,17],19[1,1,1,2,28],23[5,28],
29[1,6,8,19],31[1,9,11,12],37[3,6,24],41[5,11,17],
43[1,1,2,3,6,9,11],47[2,2,3,10,16].

## 2. Discriminants (computed exact, fully factored)

Closed form (derived here, verified against t6/t7/t10 known
discs): with n=2t-1, (z-1)g=z^(n+1)+3z^n-4, resultant via
h'=z^(n-1)((n+1)z+3n) gives
disc(g)=(-1)^(n(n+1)/2) (-4)^(n-1)
  (3(-3n)^n-4(n+1)^(n+1))/(4n+1)^2.
Avoids SymPy discriminant(), which stalls >2min at deg31.

t16 disc(g32) =
 -2333846957620735152815089975492636400421853971555885221939245152114137104384
 = -2^60 * 7 * 101 * 107 * 8651143
   * 3093114177462977494686107993820441047204845537
76 digits, negative (r2=15 odd), 6 distinct primes, all odd
exponents 1, factorint 0.1s, product rechecked, factors prime.
t17 disc(g34) =
 2245427912611439983247114446761825729724470566572532554982990363232937259516821504
 = 2^64 * 3405562174779838581949267
   * 35742965420537345919218091786679028107
82 digits, positive (r2=16), only 3 distinct primes, odd
exponents 1. Trial division to 1e6 found no odd factor; ECM
(use_ecm=True, ~125s) split the 63-digit odd part into the
25- and 38-digit primes above; product/primality rechecked.
KEY: **3 divides neither discriminant** (t6: 3^11). 3 is
unramified at t16,17 like Branch B, despite Branch A 3|y;
ramified-3 difficulty remains t=6-specific so far.

## 3. Integral basis/index/field disc (deduction, no Round-Two)

Odd disc part squarefree both t, so no odd prime divides the
index (p|index => p^2|disc g). At 2: e=deg odd, residue char
2, tame, different exponent e-1, f=1, so v2(dK)=deg-1.
v2(disc g)=60/64 (§2) then forces index 2^15/2^16 exactly.
Basis: 1,z,...,z^15, z^16/2,...,z^30/2 (t16, index 32768);
1,...,z^16, z^17/2,...,z^32/2 (t17, index 65536). Halves are
integral: vK(z)=2 (N(z)=-4, total ramification), vK(2)=deg,
vK(z^m/2)=2m-deg>=1 for m>deg/2, and 2 is a unit at odd
primes; sublattice index matches, so it is the full O_K.
Label: deduction from §1/§2, PARI nfinit confirmation §7.
t16 dK = -2173564357329844639464365295593288168704001206491035615968746274816
 = -2^30*7*101*107*8651143*P46, log10|dK|=66.34, root disc
 138.0, Minkowski ~2.7e22, Bach 12(ln|dK|)^2 ~279,980 (estimates).
t17 dK = 522804426171686496410312700728379592700970956723329740339655048035303424
 = 2^32*P25*P38, log10|dK|=71.72, root disc 149.0,
 Minkowski ~2.3e24, Bach ~327,245 (estimates).
bnfinit feasibility: Bach factor base ~3e5 routine size, but
unit rank 15/16 (§4) and regulator unknown, discs far larger
than C7/C13; assessment only, no hK claim. bnfcertify
unconditional is not assumed feasible at these discs.

## 4. Signature/units (deduction)

Exactly 1 real root both: h=z^(n+1)+3z^n-4 has
h'=z^(n-1)((n+1)z+3n), n-1 even, so h decreases then
increases, real roots exactly z=1 and one root < -3n/(n+1);
that root is g's unique real root, in (-4,-3) since g(-3)=1,
g(-4)=-922337203685477580 (t16) / -14757395258967641292 (t17),
computed. g'(-3)=154418349070987 / 1389765141638881.
t16 signature (1,15), unit rank 15 = genus, ambient unit
mod-squares dim r1+r2=16. t17 signature (1,16), unit rank
16 = genus, ambient dim 17. Torsion ±1 deduction (one real
embedding, odd degree), PARI bnf.tu to confirm.

## 5. Ramification/decomposition

Ramified exactly prime divisors of dK (given §3):
t16 {2,7,101,107,8651143,P46}; t17 {2,P25,P38} — only three
ramified primes at t17, fewest so far in Branch A.
2 totally ramified both (Newton, §1). Odd p: v_p(dK)=1,
p∤index, Dedekind applies, one (e,f)=(2,1) prime each;
remaining types from computed mod-p factor degrees:
t16: 7 (2,1)+(1,3)x2+(1,4)x2+(1,5)+(1,10);
101 (2,1)+(1,1)+(1,3)+(1,7)+(1,8)+(1,10);
107 (2,1)+(1,12)+(1,17);
8651143 (2,1)+(1,3)+(1,4)+(1,7)+(1,15);
P46 (2,1)+6x(1,1)+(1,3)+(1,6)+(1,14).
t17: P25 (2,1)+2x(1,1)+2x(1,9)+(1,11);
P38 (2,1)+(1,6)+(1,8)+(1,17).
3 unramified both; mod3 types §1 give decomposition.

## 6. Norms/anchors (computed)

N(z)=-4, N(-z)=4 both (deg odd, g(0)=4). D0 anchor -z,
supported above 2 only. N(-1-z)=3, N(1+z)=-3 both (g(-1)=3);
3 unramified here, so -1-z is S-unit only if primes above 3
put in S by choice (Branch-B-like, unlike t6). N(-3-z)=1
explicit norm-1 unit both (g(-3)=1). g(1)=125=5^3 (t16),
133=7*19 (t17): N(1-z)=-125/-133. Note t16: 7 ramified and
g(1)=125, no norm-7 anchor from 1-z; t17 g(1)=7*19 with
7,19 unramified.

## 7. Exact-3 threshold / pipeline

Threshold dim Sel <= t-3: t16 **13** (genus15), t17 **14**
(genus16). Ambient unit dims 16/17, so local cuts must remove
>=3 from unit part alone before any Cl_{K,S}[2] slack —
same tension as t10/t11, looser than t6 zero-slack. Repo unit
Selmer header bound dim<=t-2=14/15 still 1 above threshold.
Point counts affine+inf computed: t16 p=2,3,5,7,11,13,17:
3,4,4,8,12,16,3; t17: 3,6,5,10,11,15,18. #C(F2)=3 both,
Exact-3 shape applies. Pipeline: local at 3 Branch-B-like
(unramified); Coleman bridge t-generic; main unknowns
hK/Cl[2] at discs 1e66/1e72 (hardest Branch A field data so
far by disc, though t17 has only 3 ramified primes), fake
dim normalisation, local matrices.
PARI steps main agent serialized, quit;, timeout+tee:
1 nfinit g32/g34 confirm disc/index/sign/basis §3.
2 idealprimedec ramified primes confirm §5.
3 bnfinit label GRH/heuristic; clgp/fu(15/16)/tu/reg;
   expect long/uncertain at these discs — budget + kill
   criterion before starting, checkpoint bnf to file.
4 bnfcertify only if bnfinit returns and budget allows;
   quotient variant direction verify-first (assembly plan).
5 bnfsunit S above {2}+ramified (+3? normalisation decision),
   norm/D0/local matrices with normalisation declaration.
6 Recompute fake dim from matrix vs threshold 13/14.

## 8. Script (SymPy light except t17 ECM ~125s)

```python
import sympy as sp, math, time
from fractions import Fraction
z=sp.symbols('z')
for t in [16,17]:
 n=2*t-1; g=z**n+4*sum(z**i for i in range(n))
 for p in [3,5,7,11,13,17,19,23,29,31,37,41,43,47]:
  fl=sp.factor_list(g,modulus=p)
  print(t,p,sorted((sp.degree(f),e) for f,e in fl[1]))
 print([g.subs(z,c) for c in [0,1,-1,-3,-4]],
       sp.diff(g,z).subs(z,-3))
 d=int(Fraction((-1)**(n*(n+1)//2)*(-4)**(n-1)
   *(3*(-3*n)**n-4*(n+1)**(n+1)),(4*n+1)**2))
 print(t,d)
 # t16: sp.factorint(d) instant. t17: trial to 1e6 empty,
 # then sp.factorint(odd,use_ecm=True,use_trial=False)
 idx=2**((n-1)//2); dk=d//idx**2
 print('index',idx,'dK',dk,math.log10(abs(dk)))
 for p in [2,3,5,7,11,13,17]:
  cnt=sum(1 for yy in range(p) for X in range(p)
    if (X*X-(4*sum(yy**i for i in range(2*t))-3))%p==0)
  print(t,p,cnt+1)
# ramified mod-p types: factor_list at 7,101,107,8651143,P46
# (t16) and P25,P38 (t17); each <1s despite huge p.
```
Do NOT use sp.discriminant/count_roots/is_irreducible/
integral_basis at deg>=31: first script stalled >2min with
buffered output, killed; closed-form disc + Newton +
signature argument replaced all four. factorint plain on
t17 disc also stalled >2min (63-digit odd part, no factor
<1e6); ECM split it in ~125s.

## Friction footer
- Slowed: SymPy discriminant/count_roots/is_irreducible stall
  at deg31 (buffered, no output, killed after >2min) and
  plain factorint stall on t17 63-digit odd part; closed-form
  discriminant derivation + ECM fixed both. Mod-p factor_list
  for 14 primes x2 was the other slow part (~2min total).
- Guessed: nothing numeric; S31/S33, torsion, basis (deduced
  §3), PARI feasibility labelled deduction/assessment.
- Rule: field-data briefs for deg>=31 should prescribe
  closed-form disc (formula in §2, t-generic), Newton
  irreducibility, h-derivative signature, tame-2 index
  deduction, and ECM for disc odd part — i.e. forbid
  discriminant/count_roots/integral_basis/plain factorint
  above deg25, and require python -u so stalls are visible.
  Template naming (t6) worked again.
