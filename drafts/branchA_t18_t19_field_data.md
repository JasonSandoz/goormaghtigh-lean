# Branch A t=18,19 field data: K = Q[z]/(g36), Q[z]/(g38)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS; light Python+SymPy only,
script §8. Uncommitted (Jason: leave uncommitted until the two
walls finish; never-stop). Template: branchA_t6_field_data.md.
Claim discipline: computed labelled computed; no new class
number/Selmer/rank claimed (t=19 PARI results cited from repo
log, GRH label preserved).

## 0. Curves/polynomials

Branch A: y%12=0, y>2000, 6<=t<=21 (t=22 eliminated).
g2t t z = z^(2t-1)+4*sum_{i=0}^{2t-2} z^i
(ct_uniform_unit_selmer.lean:23-25).
t=18: g36 deg35, genus17, n=36, t=2*3^2.
t=19: g38 deg37, genus18, n=38, prime, also Branch B curve.
Computed both: y^(2t-1) g(1/y)=4*sum_{i<2t} y^i-3=f_t(y),
X=2x+1, X^2=f_t(y), K descent field. Landscape rows:
drafts/branchA_landscape.md:182-183 (t18 Sel<=15, deg35
Selmer unlikely certifiable; t19 Sel<=16, height side first).

**t=19 identity warning:** polynomial, field, Jacobian, 2-Selmer
group, Coleman-at-2 data are IDENTICAL for Branch A and B —
same curve C19. Only the sought points differ (§7). Do not
duplicate C19 field/Selmer work for Branch A; cite
drafts/wall1_c19_field_data.md + drafts/pari_20261219_c19_bnfinit.log.

## 1. Irreducibility (computed)

Both SymPy is_irreducible True.
Newton polygon at 2 single segment (0,2)-(35,0) slope -2/35
gcd1 (t18), (0,2)-(37,0) slope -2/37 gcd1 (t19): irreducible
over Q2, 2 totally ramified e=deg, f=1 both.
Factor types: t18 mod5[6,14,15],7[2,3,10,20],11[3,4,13,15],
13[13,22],17[4,8,23],19[4,9,22],23[2,4,6,23],
29[1,2,4,4,9,15],31[2,3,3,7,9,11]. Common sub-sum of
mod13 [13,22] and mod5 [6,14,15] is only 35: elementary
irreducibility certificate pair.
t19 mod5[4,12,21],7[1,2,16,18],11[1,3,16,17],
13[1,4,10,11,11],17[1,1,2,6,11,16],19[1,2,10,24],
23[3,10,24],29[1,1,5,9,21],31[6,11,20]
(matches wall1_c19_field_data.md where overlapping).
Degrees 35=5*7 composite (t18: subfields not excluded by
degree; factor types suggest S35, deduction not computed —
transposition from e=2 tame ramification §5 + large cycles;
confirm polgalois only if quotient/subfield route pursued,
landscape:182 quotient check first) and 37 prime (t19: no
subfields).

## 2. Discriminants (computed exact, fully factored)

t18 disc(g36) =
-2456677803956502257341255384512529380479488769540602749327918758517005496015837613522944
= -2^68 * 3^34 * 179 * 891571 * 246392311046971547
  * 12692574480911494768673177
88 digits, negative (r2=17 odd), 6 distinct primes, factorint
27s, complete. **3^34: 3 ramifies heavily at t18**, like t6
(3^11, 3|t) and unlike t10/11,19 (3 unramified). Pattern so
far: 3|disc iff 3|t (t6,18 yes; t10,11,19 no) — labelled
pattern from 5 data points, not proved here. All other odd
exponents 1.
t19 disc(g38) = 2^72*433*467*22259*393611657377*P51,
P51=362510470041896853815854444840444253302767198698173,
94 digits positive — recomputed here, identical to
wall1_c19_field_data.md. 3 does not divide it.

## 3. Integral basis/index/field disc

t18: NOT computed. SymPy integral_basis() degree35 timed out
at 240s (no output) — do not retry SymPy; PARI nfinit is the
route (§7 step1, main-agent serialized CAS). What is known
exactly: index^2 | disc, odd part of index only 3-power
(other odd exponents 1 => those primes ramify, v_p(dK)=1,
p∤index). v3(dK)=34-2*v3(index), v2(dK)=68-2*v2(index),
both unknown. log10|disc|=87.39; root-disc scenarios
(labelled arithmetic, index=2^17*3^k): k=0 log10|dK|=77.16
root160.1; k=8: 69.52/96.9; k=16: 61.89/58.6. Even best case
disc huge vs t10/11; bnfinit at deg35/unit-rank17 (§4) is
C19-class difficulty, assessment only.
t19: DONE by PARI (repo log, not recomputed): nfinit 292ms,
index 262144=2^18, dK=2^36*433*467*22259*393611657377*P51
=44134557526850067085772155893365344863673826893970734616210386191930332078348959744,
log10|dK|=82.64, root disc 171.3 (computed from log value),
sign [1,18]. bnfinit 112.9s clgp trivial, 18 units,
reg 7.5296e26, **GRH-conditional until bnfcertify**
(STATUS.md:179-182). Applies verbatim to Branch A t19.

## 4. Signature/units (computed)

Exactly 1 real root both, in (-4,-3); g(-3)=1 both;
g36'(-3)=12507886274749927, g38'(-3)=112570976472749341.
t18 signature (1,17), unit rank 17=genus, ambient unit
mod squares dim 18. t19 signature (1,18), unit rank 18,
ambient dim 19. Torsion ±1 deduction both (one real
embedding, odd degree; t19 PARI tu=[2,-1] confirms).

## 5. Ramification/decomposition

t18 ramified subset of {2,3,179,891571,246392311046971547,
12692574480911494768673177}; 2 totally ramified (35,1);
179,891571 and the two large primes definitely ramify
(v=1, Dedekind applies): 179 type (2,1)+(1,1)x3+(1,10)+(1,20);
891571 (2,1)+(1,1)x4+(1,2)x2+(1,3)+(1,4)+(1,18) (computed
mod-p types). Large-prime types not computed (modulus size,
not needed for ramification). 3: g36 mod3=(z-1)^8(z+1)^9
(z^2+1)^9 computed — power-basis shadow only, 3|index
expected (cf t6), true decomposition NOT computed, PARI
idealprimedec(nf,3) required. v3(disc)=34 suggests wild
ramification (e divisible by 3 possible), labelled suggestion.
t19 ramified {2,433,467,22259,393611657377,P51}, 2-part
settled by PARI index/disc above (v2(dK)=36); odd types in
wall1_c19_field_data.md. 3 unramified, mod3 type [1,18,18].

## 6. Norms/anchors (computed)

N(z)=-4, N(-z)=4 (D0 anchor -z, support above 2), N(-1-z)=3,
N(-3-z)=1 explicit unit, both t.
g36(1)=141=3*47 => N(1-z)=-141 (t18; note factor 3 again).
g38(1)=149 prime => N(1-z)=-149 (t19, matches C19 draft).
t18 norm-3 element -1-z supported above ramified 3 (S-unit
by ramification, t6-like); t19 supported above unramified 3
(S-unit only if 3-primes put in S, Branch-B-like).

## 7. Thresholds, Branch A vs B at t19, pipeline

Exact-3 dim Sel<=t-3: t18 **15** (genus17), t19 **16**
(genus18). Ambient unit dims 18/19: local cuts must remove
>=3 from unit part alone before Cl_S[2] slack. Point counts
affine+inf computed: t18 p2..17: 3,5,5,15,15,25,19;
t19: 3,4,7,10,14,14,19. #C(F2)=3 both.

t19 Branch A local differences (the only differences):
- Points sought: y>2000, y%12=0 (A) vs y%36=20 (B). Hence
  y≡0 mod3 and y≡0 mod4 (A) vs y≡2 mod3, y≡0 mod4 (B).
  Mod-2 Coleman/Exact-3: same disks, same conclusion shape;
  if rank<=16 + Coleman bridge lands, both branches close
  together, no A-specific work.
- If p=2 route stalls: A-specific fallback is mod-3 disk
  y≡0 (Chabauty/sieve at 3, where 3 is unramified in K and
  model reduction is the [1,18,18] type) vs B disk y≡2.
  S-set/local matrices for Selmer: unchanged (global J).
- Height bound: spectral slice y%12∈{0,8}, 4|y, y>2000
  (h2_spectral_adapter.lean:32,83) includes Branch A t19,
  so checked log y<36 corollary applies to A points too,
  same as B. Still ~1e14 bases, not a search.
- Filters (landscape:183): mod17, t%3=1 mod7/13, J(241)
  apply to curve regardless of branch.
Conclusion: t19-A is not a separate field/Selmer problem;
it is C19 plus a mod-3 residue condition held in reserve.

t18 pipeline: hardest Branch A field so far after t19 —
deg35, unit rank17, 3-ramified (t6-like local-at-3 problem
at C19 scale), threshold 15 vs ambient 18. Landscape
advice stands: quotient check + mixed cuts before deg-35
Selmer (landscape:182,188-192); composite t no pullback,
only R_{2d}|x^2+x+1 divisibility. bnfcertify not a plan;
GRH bnfinit itself uncertain (assessment, cf C19 112.9s at
deg37 with trivial clgp — t18 disc smaller but 3-part wild).
PARI steps main agent serialized, quit;, timeout+tee:
1 nfinit(g36) confirm index/dK/sign/basis (settles §3,§5-3
  via idealprimedec 2,3,179,891571).
2 polgalois/subfields only if quotient route chosen.
3 bnfinit label GRH-conditional; clgp/fu(17)/tu/reg.
4 bnfsunit S above {2,3}+ramified, norm/D0/local matrices
  with normalisation declaration, fake dim vs threshold 15.
t19: no new PARI field steps; bnfcertify C19 (main CAS queue)
and Selmer pipeline dim52 ker6 target (STATUS.md:219) serve
both branches.

## 8. Script (SymPy light; disc factor t18 27s)

```python
import sympy as sp
z,y=sp.symbols('z y')
for t in [18,19]:
 n=2*t-1; g=z**n+4*sum(z**i for i in range(n))
 print(t,sp.Poly(g,z,domain='ZZ').is_irreducible)
 for p in [3,5,7,11,13,17,19,23,29,31]:
  fl=sp.factor_list(g,modulus=p)
  print(p,sorted((sp.degree(f),e) for f,e in fl[1]))
 d=int(sp.discriminant(g,z)); print(d,sp.factorint(d))
 print(sp.Poly(g,z).count_roots(-sp.oo,sp.oo),
       [g.subs(z,c) for c in [0,1,-1,-3]])
 for p in [2,3,5,7,11,13,17]:
  cnt=sum(1 for yy in range(p) for X in range(p)
    if (X*X-(4*sum(yy**i for i in range(2*t))-3))%p==0)
  print(p,cnt+1)
# t18 ramified types: factor_list(g36,modulus=179/891571)
# t18 integral_basis: TIMED OUT 240s, do not retry (see §3)
```

## Friction footer
- Slowed: SymPy integral_basis deg35 silent timeout 240s
  (t10/11 took ~15s, scaling cliff); factorint t18 disc 27s.
- Guessed: nothing numeric; S35, 3|t pattern, wild-at-3,
  PARI feasibility labelled deduction/pattern/suggestion/
  assessment. t19 PARI values cited from repo log, not rerun.
- Rule: field-data briefs state a degree cutoff for SymPy
  integral_basis (works <=21, dead at 35) and pre-authorize
  skipping to PARI-nfinit-owed instead of burning a timeout;
  also state sibling PARI logs to cite so t19-type duplicates
  are not recomputed.
