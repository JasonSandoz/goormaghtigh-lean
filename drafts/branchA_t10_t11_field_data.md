# Branch A t=10,11 field data: K = Q[z]/(g20), Q[z]/(g22)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS; light Python+SymPy only,
script in §8. Uncommitted (Jason: leave uncommitted until the
two walls finish; never-stop). Template: branchA_t6_field_data.md,
same checklist. No class number/Selmer/rank claimed.

## 0. Curves/polynomials

Branch A: y%12=0, y>2000, 6<=t<=21. g2t t z =
z^(2t-1)+4*sum_{i=0}^{2t-2} z^i (ct_uniform_unit_selmer.lean:23-25).
t=10: g20 deg19, genus9, n=20. t=11: g22 deg21, genus10, n=22.
Computed y^(2t-1) g(1/y)=4*sum_{i<2t} y^i -3 = f_t(y) both t,
so K descent field, X=2x+1, X^2=f_t(y).

## 1. Irreducibility (computed)

Both SymPy is_irreducible True. Certificates: t=10 g20 mod31
irreducible deg19 [(19,1)]; t=11 mod13 type [(10,1),(11,1)] +
mod23 [(2,1),(19,1)] common sub-sum only 21 (also mod29
[1,5,15]/mod31 [1,5,7,8] etc). Newton polygon at 2 single
segment (0,2)-(19,0) slope -2/19 gcd1 (t10), (0,2)-(21,0)
slope -2/21 gcd1 (t11): irreducible over Q2, 2 totally
ramified e=deg, f=1 both. Degrees 19 prime (no subfields t10);
21 composite but factor types suggest S21 (deduction, not
computed; transposition from e=2 tame ramification + 19/20-cycle
types) — no subfield shortcut expected either.

Factor types: t10 mod3 [1,2,4,4,4,4],5[2,2,15],7[1,1,17],
11[1,3,15],13[1,2,16],17[2,2,5,10],19[1,18],23[2,3,7,7],
29[1,2,5,11],31[19]. t11 mod3[1,5,5,5,5],5[1,2,3,4,11],
7[4,6,11],11[1,4,5,11],13[10,11],17[1,1,1,18],19[1,1,3,16],
23[2,19],29[1,5,15],31[1,5,7,8].

## 2. Discriminants (computed exact, fully factored)

t10 disc(g20) = -79954319713598646483684285833360321806336
  = -2^36 * 3253 * 346501 * 17594986063 * 58665747109
41 digits, negative (r2=9 odd). 5 distinct primes.
t11 disc(g22) = 27901963844006384737851344799823979800466292736
  = 2^40 * 1933 * 13128136722805800971319222468217
47 digits, positive (r2=10). Only 3 distinct primes; 29-digit
cofactor prime per factorint.
KEY vs t6: **3 does NOT divide either discriminant** (t6:
3^11). So 3 unramified at t10,11 like Branch B, despite
Branch A 3|y. Ramified-3 difficulty is t-specific (t=6),
not Branch-A-generic. All odd disc exponents 1 both t.

## 3. Integral basis/index/field disc (SymPy Round-Two)

t10: basis 1,z,...,z^9, z^10/2,...,z^18/2. Index 512=2^9.
 dK = -305001524786371789870011466344300544
    = -2^18*3253*346501*17594986063*58665747109
 log10|dK|=35.48, root disc 73.7, Minkowski ~3.0e11 (estimate),
 Bach 12(ln|dK|)^2 ~80,110 (estimate).
t11: basis 1,...,z^10, z^11/2,...,z^20/2. Index 1024=2^10.
 dK = 26609386295324692476130814361404399681536
    = 2^20*1933*13128136722805800971319222468217
 log10|dK|=40.43, root disc 84.1, Minkowski ~1.6e13,
 Bach ~103,971 (estimates).
Index pure 2-power both (odd part 1, as C19). PARI nfinit
confirmation step 1 §7. bnfinit feasibility: Bach factor base
~1e5 routine size, but unit rank 9/10 (below) + regulator
unknown; assessment only, no hK claim. Harder than C7/C13
(disc 1e21/1e48? C13 dK ~5e45 yet bnfinit 1.1s per STATUS —
so plausibly still fast; labelled assessment).

## 4. Signature/units (computed)

Exactly 1 real root both, in (-4,-3); g(-3)=1, g20'(-3)=
290565367, g22'(-3)=2615088301.
t10 signature (1,9), unit rank 9 = genus. Ambient unit mod
squares dim r1+r2=10.
t11 signature (1,10), unit rank 10 = genus, ambient dim 11.
Torsion ±1 deduction (one real embedding, odd degree).

## 5. Ramification/decomposition

Ramified exactly prime divisors dK (given §3):
t10 {2,3253,346501,17594986063,58665747109}; t11
{2,1933,13128136722805800971319222468217}.
2 totally ramified both (Newton). Odd p: v_p(dK)=1, p∤index,
Dedekind applies, one e=2,f=1 prime each:
t10: 3253 (2,1)+(1,1)+(1,1)+(1,15); 346501 (2,1)+5x(1,1)+
(1,2)+(1,3)+(1,7); 17594986063 (2,1)+(1,1)+(1,5)+(1,11);
58665747109 (2,1)+(1,1)+(1,1)+(1,2)+(1,13).
t11: 1933 (2,1)+(1,1)+(1,2)+(1,4)+(1,12);
P29 (2,1)+(1,1)+(1,5)+(1,13).
3 unramified both; mod3 types in §1 give decomposition.

## 6. Norms/anchors (computed)

N(z)=-4? Sign: deg odd, N(z)=-g(0)=-4, N(-z)=4 both.
N(-1-z)=3, N(1+z)=-3 both (g(-1)=3); 3 unramified here so
-1-z is S-unit only if primes above 3 put in S by choice
(Branch-B-like, unlike t6). N(-3-z)=1 explicit unit both.
g(1)=77=7*11 (t10), 85=5*17 (t11): N(1-z)=-77/-85.
D0 anchor -z, supported above 2 only.

## 7. Exact-3 threshold / pipeline

Threshold dim Sel <= t-3: t10 **7** (genus9), t11 **8**
(genus10). Ambient unit dims 10/11, so local cuts must remove
>=3 from unit part alone before Cl_S[2] slack — tighter than
Branch B C13/C19 slack, looser than t6 zero-slack. Unit
Selmer bound repo header dim<=t-2=8/9 still 1 above threshold.
Point counts affine+inf computed: t10 p2..17: 3,4,3,9,4,18,21;
t11: 3,6,6,11,10,13,18. #C(F2)=3 both, Exact-3 shape applies.
Pipeline: field data easier than C13/C19 disc-wise t10,
comparable t11; local at 3 Branch-B-like (unramified);
Coleman bridge t-generic. Main unknowns: hK/Cl[2], fake dim
normalisation, local matrices.
PARI steps main agent serialized, quit;, timeout+tee:
1 nfinit g20/g22 confirm disc/index/sign/basis §3.
2 idealprimedec ramified primes confirm §5.
3 bnfinit label GRH/heuristic; clgp/fu(9/10)/tu/reg.
4 bnfcertify; if 1, hK certified.
5 bnfsunit S above {2}+ramified (+3? normalisation decision),
 norm/D0/local matrices with normalisation declaration.
6 Recompute fake dim from matrix vs threshold 7/8.

## 8. Script (SymPy light; integral_basis ~15s each)

```python
import sympy as sp, math
z,y=sp.symbols('z y')
for t in [10,11]:
 n=2*t-1; g=z**n+4*sum(z**i for i in range(n))
 print(t, sp.Poly(g,z,domain='ZZ').is_irreducible)
 for p in [3,5,7,11,13,17,19,23,29,31]:
  fl=sp.factor_list(g,modulus=p)
  print(p,sorted((sp.degree(f),e) for f,e in fl[1]))
 d=int(sp.discriminant(g,z)); print(d,sp.factorint(d))
 print(sp.Poly(g,z).count_roots(-sp.oo,sp.oo),
       [g.subs(z,c) for c in [0,1,-1,-3]])
 K=sp.QQ.algebraic_field(sp.RootOf(g,0)); rows=[]
 for b in K.integral_basis():
  c=[sp.Rational(str(v)) for v in b.to_list()][::-1]
  rows.append(c+[0]*(n-len(c)))
 idx=abs(1/sp.Matrix(rows).det()); print('index',idx,'dK',d/idx**2)
 for p in [2,3,5,7,11,13,17]:
  cnt=sum(1 for yy in range(p) for X in range(p)
    if (X*X-(4*sum(yy**i for i in range(2*t))-3))%p==0)
  print(p,cnt+1)
```
Note factorint has no timeout kwarg in sympy1.12 (friction
already logged agents.md); plain factorint factored both
discs in <3s. Ramified mod-p types: factor_list at those p.

## Friction footer
- Slowed: factorint timeout kwarg error once (known rule,
  should have applied it); integral_basis 15s each.
- Guessed: nothing numeric; S21, torsion, PARI feasibility
  labelled deduction/assessment.
- Rule: computation briefs list known tool API traps inline
  (factorint timeout, ANP row order) so agents apply logged
  rules without rediscovering; template naming worked.
