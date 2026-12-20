# Wall 1 C13 Selmer pipeline — exact computation design

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file only).
No Lean, no git, no heavy CAS (main agent running bnfcertify C13
serially). Light sympy 1.12 only, for the splitting types in §1
(script in §9; total <3 s). Design only: no Selmer group is computed
here. Uncommitted until both walls finished (STATUS.md).
Adapted from `drafts/wall1_c7_selmer_pipeline.md`; differences from
C7 are flagged **[C13]**.

Inputs, with provenance:

- Field `K = Q[z]/(g26)`, `g26 = z^25 + 4(z^24+...+1)`, degree 25,
  genus 12, signature `(1,12)`, unit rank 12, 2 totally ramified
  (Newton polygon), `N(z)=-4`, `N(-1-z)=3`, `N(-3-z)=1`
  (`drafts/wall1_c13_field_data.md` §§0-5).
- nfinit (PARI/gp 2.15.4, 69 ms): field disc
  `5131276625031220962583755683685140497929601024`
  `= 2^24 * 538073 * 1167482317 * 3456875449 * 140841385373621`,
  index `1101824 = 2^12 * 269`, sign `(1,12)`
  (`drafts/pari_20261219_c13_bnfinit.log`). So 269 is an index
  prime, unramified; ramified primes are exactly
  `{2, 538073, 1167482317, 3456875449, 140841385373621}`.
- bnfinit (1.1 s, same log): `clgp = [1,[],[]]` trivial, 12
  fundamental units, regulator `1.9837...e13`, torsion `+-1`.
  **[C13] This is GRH-conditional** (bnfinit default) until
  `bnfcertify` returns 1; that run is in progress on the main
  agent (`drafts/pari_20261219_c13_bnfcertify.log`, so far only
  `clgp=[1, [], []]`). Unlike C7, `h_K = 1` is **not yet
  certified**. Every use of h_K=1 below is labelled
  GRH-CONDITIONAL and becomes CERTIFIED only on bnfcertify=1.
- Normalisation (pinned, per agents.md): odd-degree model below,
  S-unit ambient, D0 counted, torsion not subtracted
  (`drafts/wall1_fake_selmer_reconstruction.md` §§4,7, N0-N6).
  Expected targets (brief, unverified, no provenance in repo):
  `dim Sel_fake = 3`; Exact-3 threshold `dim Sel <= t-3 = 10`;
  hence ker-psi budget `<= 7` if fake imports as stated. If
  h_K=1 certifies, `Cl_S(K)[2]=0`, ker psi = 0, fake = true, and
  the expected outcome is `dim Sel = 3 <= 10` with slack 7.
  Success criterion is ker dim `<= 10`, not exactly 3 (§6).

Curve/model pin (N0): `X^2 = f(y)`, `f = 1 + 4y + ... + 4y^25`,
genus 12, `theta = 1/z` a root of f, descent map on `(X,y0)`
(class `[P-inf]`) is `delta = y0 - theta in K*/K*2`,
`N(y0-theta) = f(y0)/4 = (X/2)^2`. D0 is `y0=0`:
`delta(D0) = -theta = -z mod squares` (reconstruction §1).
`disc(f) = 2^48 * 269^2 * 538073 * 1167482317 * 3456875449 *
140841385373621` (sympy exact, §9) — same factorisation as
disc(g26). **[C13] 269 warning:** 269 divides disc(f) (model
singular mod 269: `f mod 269` has a double linear factor, §1)
but is unramified in K and is **not** in the tasked S set.
Standard 2-descent takes S = primes dividing `2*disc(f)`; the
tasked S omits 269. This must be resolved before export, either
(a) proof that the local condition at 269 is redundant for this
ambient (e.g. good reduction after model change, or Im delta_269
contains the ambient image), or (b) enlarged-S run (§1.1).
Do not silently export with 269 unexamined. Prime 3 is not bad
(`3 ∤ disc(f)`); it is in S as safety/anchor prime
(`N(-1-z)=3`), as in C7: enlarging S enlarges ambient and adds
the exact local condition at 3, leaving Sel unchanged. Minimal-S
cross-check without 3 in §6.

## 1. The S set and splitting types

Primary (tasked, pinned for export pending the 269 audit):

    S_fin = {2, 3, 538073, 1167482317, 3456875449, 140841385373621}
    S = S_fin + {inf}

Splitting types computed this session (sympy `factor_list` mod p,
§9). Validity: index `= 2^12*269`, so for odd p in S_fin,
`p ∤ index` and Dedekind applies: mod-p factor degrees/exponents
are the (f,e) of primes above p. For p=2, total ramification is
the Newton-polygon proof (field data §3), not mod-2 factoring.

    p              (e,f) list                              #comp
    2              (25,1)                                      1
    3              (1,1), (1,3) x8                             9
    538073         (2,1), (1,1) x3, (1,5), (1,15)              6
    1167482317     (2,1), (1,1) x2, (1,2), (1,3), (1,16)       6
    3456875449     (2,1), (1,2), (1,4), (1,17)                4
    140841385373621 (2,1), (1,1) x2, (1,3), (1,6), (1,12)      6
    |S_K| = 1+9+6+6+4+6 = 32

Each ramified odd p has exactly one e=2,f=1 prime, matching
disc exponent 1 (tame). Sum of e*f = 25 at every p (checked).
Double roots of g26 mod p (gcd(g26,g26') mod p, sympy §9),
needed to avoid singular beta candidates in §5.2 (bad y0 is the
inverse of z0 mod p): z0 = -20698 (mod 538073),
-134709501 (mod 1167482317), -398870247 (mod 3456875449),
5416976360521 (mod 140841385373621), -96 (mod 269).

Dimensions (reconstruction eqs. 3.2-3.4, signature (1,12)):

    dim U        = r1+r2 = 13
    dim U_S      = 13 + 32 = 45        (primary)
                 = 13 + 23 = 36        (minimal, no 3)
    dim K(S,2)   = dim U_S + dim Cl_S(K)[2]

If h_K=1 certifies: `Cl_S(K)[2]=0`, `K(S,2)=U_S`, ker psi=0,
fake=true, and the only remaining computation is the stacked
F2 matrix. Until then this paragraph is GRH-CONDITIONAL.

### 1.1 Enlarged-S variant (269 audit fallback)

Let `c = #`primes above 269 (unknown here: 269 | index, so
mod-269 factor degrees `[(1,2),(23,1)]` do **not** give the
splitting type; get it from `idealprimedec(nf,269)` in the PARI
run — nfinit is 69 ms, this is light). Then, 269 odd unramified:
dim U_S `= 45 + c`, norm rows 8, local rows at 269 `= c-1`
(§5 formula, norm surjective iff some component has odd degree;
verify from the splitting type, do not assume), stacked matrix
`(45+c) x (45+c)`, expected ker still 3, rank target `42 + c`.
Both S variants must agree on ker dim and on d0 (§3).

## 2. Ambient basis (45 generators, pinned order)

As C7: principal generators of S-primes (exist iff h_K=1,
GRH-CONDITIONAL until certify), giving triangular valuations;
not `bnfsunit` output as exported basis.

    a0        = -1                          (torsion)
    a1..a12   = fundamental units u1..u12   (bnf.fu)
    a13       = pi_{P2} := z^13/2           (pinned explicit;
                                             v_{P2}(z)=2, v_{P2}(2)=25,
                                             so v=26-25=1; N(a13) =
                                             (-4)^13/2^25 = -2, hence
                                             (a13) = P2 exactly)
    a14       = pi_{3,1} := -1-z            (pinned; N=3, the f=1
                                             prime above 3)
    a15..a22  = generators of the eight f=3 primes above 3
    a23..a28  = primes above 538073, idealprimedec order
    a29..a34  = primes above 1167482317
    a35..a38  = primes above 3456875449
    a39..a44  = primes above 140841385373621

Generators a15..a44 from `bnfisprincipal(bnf, pr)`; exponent
vector e must be zero — **[C13]** a nonzero e is now a real
possibility to diagnose (h_K != 1, or GRH-conditional bnf data
wrong), not only a matching bug as in certified C7. Each pi_P
has valuation vector e_P on S_K, so the 32 S-generators are
independent mod units/squares by valuations; with -1 and
u1..u12 (Dirichlet; generation certified only on bnfcertify=1)
this is a basis of `U_S/U_S^2`, dim 45. Cross-check
`bnfsunit(bnf,S_K)` (S-class group must be trivial) and
`bnfunits`/`bnfisunit` decompositions; disagreement = stop.

Export each ai as coefficient row in power basis
`1,z,...,z^24` over Q (25 rationals, [num,den] string pairs;
coefficients at the 1.4e14 prime will be large). Pin power basis
in the export (wall2_selmer_bridge_design.md §4).

## 3. D0 coordinates (one expected kernel vector)

`(z) = P2^2` exactly (N(z)=-4, total ramification), so -z
reduces to a unit against a13:

    -z / a13^2 = -z / (z^13/2)^2 = -4/z^25
               = 1/(1+z+...+z^24) =: u_D0     (z^25 = -4*sum)
    N(u_D0) = (-4)^25 / N(z)^25 = 1.

Decompose `bnfisunit(bnf, u_D0)` on u1..u12 + torsion, mod 2:

    d0 = (torsion bit, 12 unit bits, 0,...,0)  in F2^45

Assertions: d0 != 0; d0 in ker of stacked matrix (§6). Failure
is a pipeline bug (pairing sign, basis order, generator
mismatch), never a mathematical outcome. **[C13]** d0 is only
1 of an expected 3 kernel vectors; the other two come out of
the matrix computation and correspond (if Sha[2]=0, J(Q)[2]=0
by irreducibility) to rank-3 Mordell-Weil generators — they
have no a priori closed form and must not be invented.

## 4. Norm matrix (7 x 45)

Rows = coordinates of `N(alpha)` in
`Q(S,2) = <-1, 2, 3, 538073, 1167482317, 3456875449,
140841385373621>`: sign bit + v_p mod 2 for the six finite
primes. Column j from exact `norm(aj)`, factored.
Expected rank 7: N(-1)=-1 (sign row); N(a13)=-2 (v2=1);
N(a14)=3 (v3=1); at each ramified odd p the e=2,f=1 generator
has `N = +-p^1`, v_p=1 — note 3456875449 has no unramified
f=1 prime, the ramified generator is the one that works.
Norm kernel in ambient: dim 45-7 = 38. Sign row = local
condition at inf (sign of norm = sign at real embedding);
do not double-count inf as a local row.

## 5. Local conditions at v in S_fin

    v              #comp  dim K_v*/sq  dim ker N_v  dim Im  rows
    2                  1         27           24       12     12
    3                  9         18           16        8      8
    538073             6         12           10        5      5
    1167482317         6         12           10        5      5
    3456875449         4          8            6        3      3
    140841385373621    6         12           10        5      5
    inf                1          1            0        0      0 (in norm)
    total local rows = 38

Odd v: each component `K_P*/squares` dim 2, norm to
`Q_v*/squares` (dim 2) surjective — check per v: a component
of odd local degree e*f exists at every odd v above
(3: f=1,3; 538073: f=1,5,15; 1167482317: f=1,3;
3456875449: ef=17; 140841385373621: f=1,3), so
dim ker N_v = 2*#comp - 2. v=2: one component, degree 25
totally ramified, residue field F2, dim `K_2*/squares = 25+2
= 27`, norm to `Q_2*/squares` (dim 3) surjective (odd degree;
N(a13)=-2 odd valuation), dim ker = 24. Im delta_v maximal
isotropic in ker N_v (Cassels pairing), dim Im = (dim ker)/2
= rows. Dimension claims are theory (bridge B2a); computation
must reproduce the ranks. Sanity: 38 local rows = dim of norm
kernel (§4) — the stacked matrix is square with expected
3-dim kernel, i.e. 3 row dependencies (Poitou-Tate).

### 5.1 Pairing functionals

Identical to C7 §5.1: condition `<alpha,beta>_v = 1` for beta
in Im delta_v, `<alpha,beta>_v = prod_{P|v}
nfhilbert(nf,alpha,beta,P)`, row entry `(1-symbol)/2`.
Pre-registered verifications before trusting rows:
(i) `<d0,d0>_v=1` all v; (ii) D0 against every beta = 1;
(iii) global reciprocity over S for ambient norm-kernel pairs,
plus one outside prime spot-check — **[C13] use 269 as the
outside prime**: symbols at 269 for ambient pairs are exactly
the data that decides the §1 269 audit; record them either way.
Span dim of betas must equal dim Im targets (12/8/5/5/3/5) and
be isotropic; then span = Im by maximal isotropy (B2a theory).
Verify span via pairing rank against the 45 ambient generators;
if ambiguous, explicit local square-class coordinates (odd v:
valuation parity + residue Legendre per component; v=2: test
set spanning K_2*/squares, rank 27 to verify).

### 5.2 Generating Im delta_v from local points

Beta candidates `beta_{y0} = y0 - theta`, y0 rational,
f(y0) a square in Q_v, point smooth mod v. y0=0 gives D0.

- v=2: even integer y0 gives `f(y0) = 1 mod 8`, Q_2-square;
  odd y0 gives 5 mod 8, not square. Candidates y0=0,2,4,...
  plus rationals a/2^k if span < 12. **[C13] Target span 12**
  (vs 6 for C7) — expect to need many even y0 and possibly the
  infinity disk; budget the search accordingly. Fallback:
  Weierstrass-orbit divisor classes over quadratic extensions
  of Q_2, flagged as extra theory if used.
- Odd v: integer y0, `legendre(f(y0),v)=1`, `v ∤ f(y0)`, y0 not
  congruent to bad value `z0^{-1} mod v` (§1 double roots) at
  ramified v. Targets 8 (v=3), 5, 5, 3, 5. **[C13]** f(y0) for
  |y0|>=2 is astronomically large (degree 25); compute
  `f(y0) mod v` only, never the integer, for the Legendre test;
  export f(y0) as exact integer only for small y0, else export
  (y0, f(y0) mod v, Legendre value) as the square certificate.
  At v=140841385373621, y0 search range must be wide enough to
  find 5 independent betas; record every y0 witness.
- Isotropy: pairing matrix among betas at v identically 1,
  else beta not in Im or pairing formula wrong. Stop, diagnose,
  do not drop rows silently.

Witnesses per beta: (v, y0 num/den, square certificate as
above). Finite-checkable part of B2a; span=Im is labelled theory.

## 6. Stacked matrix and expected outcome

    M = [ norm matrix        7 x 45 ]
        [ local rows v=2    12 x 45 ]
        [ local rows v=3     8 x 45 ]
        [ local rows 538073  5 x 45 ]
        [ local rows 1167482317 5 x 45 ]
        [ local rows 3456875449 3 x 45 ]
        [ local rows 140841385373621 5 x 45 ]
    M : 45 x 45 over F2.
    Expected (brief fake=3 + h_K=1): rank 42, ker dim 3, d0 in ker.

Decision rules, pre-registered:
- ker dim = 3: brief fake dim confirmed in this normalisation;
  with bnfcertify=1, dim Sel = 3 <= 10, Exact-3 met, slack 7.
- ker dim in 4..10: brief fake=3 wrong (or Sha/rank larger),
  but Exact-3 threshold still met if h_K=1 certifies. Export
  as computed; do not force rank 42.
- ker dim > 10: pipeline incomplete (beta span short, 269
  condition missing, or h_K != 1 feeding Cl_S[2]) or C13 not
  closed by Exact-3. Diagnose per §8 before concluding.
- rank 45 / d0 not in ker: impossible mathematically; bug.
- Export left-kernel basis (expected dim 3) as sanity artefact.
- Minimal-S cross-check (drop 3): delete a14..a22 columns,
  norm_3 row, v=3 local rows: 36x36, expected rank 33,
  ker dim 3, d0 restricted. Enlarged-S (269) variant §1.1:
  (45+c)x(45+c), rank 42+c. All variants agree on ker dim, d0.

If bnfcertify does not return 1 (fails, times out, or h_K>1):
ambient computation still gives dim Sel_fake in this
normalisation, but dim Sel = fake + dim ker psi with
ker psi <= dim Cl_S(K)[2] unknown; Exact-3 then needs
fake + ker-psi bound <= 10 (budget 7 at fake=3) — back to
`drafts/wall1_ker_bound_routes.md`, GRH flag on everything.

## 7. PARI script skeleton (main agent runs, serialized)

Function names as verified in C7 pipeline §7 (gp 2.15.4):
nfinit, bnfinit, bnfcertify, idealprimedec, idealfactor,
idealval, bnfisprincipal, bnfsunit, bnfunits, bnfisunit,
nfhilbert, norm, nfmodpr, nfalgtobasis, nfbasistoalg.
Unverified shapes (toy-test first): nfmodpr return,
bnfisunit exponent order, bnfsunit counts, nfhilbert sign
convention, polmod coefficient extraction.

```gp
\\ c13_selmer.gp — timeout 1800 gp -q c13_selmer.gp > log 2>&1
default(parisize, 4000000000);
g = x^25 + 4*sum(i=0,24,x^i);
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
bnf = bnfinit(g);
print("clgp=", bnf.clgp, " fu=", #bnf.fu);
print("bnfcertify=", bnfcertify(bnf));  \\ record value; 1 = certified
Sfin = [2,3,538073,1167482317,3456875449,140841385373621];
SK = concat([idealprimedec(nf,p) | p <- Sfin]);
print("SK types=", [[pr.p,pr.e,pr.f] | pr <- SK]); \\ expect sec.1, |SK|=32
print("269 types=", [[pr.p,pr.e,pr.f] | pr <- idealprimedec(nf,269)]);
\\ ambient gens[1..45]: -1, bnf.fu[1..12], x^13/2, -1-x, then
\\ bnfisprincipal per SK prime in pinned order (print match);
\\ assert e=0 and idealfactor(gens) single S-prime each
\\ D0: uD0 = -4/x^25; print(bnfisunit(bnf,uD0));
\\ norm matrix 7x45 from norm(gens[j]); assert rank 7
\\ betas per v (sec.5.2), pairing rows via nfhilbert product;
\\ per-v span dims vs 12/8/5/5/3/5, isotropy, 269 symbols
\\ stack M 45x45, rank/kernel/left-kernel over F2
\\ minimal-S and (if needed) enlarged-S variants
\\ write export JSON (sec.8); print RESULT line with ker dim
quit;
```

Ends with `quit;`, timeout, log tee, RESULT/EXIT line
(agents.md). One heavy CAS job at a time: this waits for
bnfcertify C13 to finish. Expected light stages (nfinit 69 ms,
bnfinit 1.1 s previously) except possibly bnfisprincipal /
nfhilbert at 140841385373621 and the v=2 beta search; time each
stage with gettime().

## 8. Export format for Lean F2KernelCert

Interface `SelmerBridgeCert`/`F2KernelCert`
(wall2_selmer_bridge_design.md §§3-4) at t=13, fakeDim=ker dim
as computed (expected 3), kerPsiDim=0 **only if bnfcertify=1**
(else exported as unknown with GRH flag, not 0), selmerDim =
fakeDim+kerPsiDim, rank <= selmerDim (B3), ambientDim=45,
localRows=45. Threshold check exported: selmerDim <= 10.

One JSON `drafts/c13_selmer_export.json` + gp log; generator
script (not this agent) makes Lean literals. Fields:

- provenance: PARI/gp 2.15.4, script path + sha256, date,
  per-artefact flags: field EXACT (nfinit disc/index),
  class/units CERTIFIED if bnfcertify=1 else GRH-CONDITIONAL,
  ambient basis by-construction (valuation triangularity;
  principality inherits class flag), norm matrix EXACT,
  beta witnesses EXACT, pairing rows THEORY-BRIDGE-B2a,
  selmer_dim_eq THEORY-BRIDGE-B2b, rank_le_selmer B3,
  269-audit outcome (redundancy proof / enlarged S / open).
  Normalisation declaration verbatim: odd-degree model,
  S-unit ambient, S_fin as §1, D0 counted, torsion not
  subtracted. Bare dim 3 is not importable (agents.md).
- descentPrimes: [2,3,538073,1167482317,3456875449,140841385373621]
  (plus 269 iff enlarged-S variant is the exported one)
- ambientGeneratorCoeffs: 45 rows x 25 rationals, power basis,
  [num,den] decimal-string pairs.
- kernelCert.localMatrix: M, 45 rows 0/1, row labels
  [norm_sign, norm_2, norm_3, norm_538073, norm_1167482317,
  norm_3456875449, norm_140841385373621, loc2_1..12, loc3_1..8,
  loc538073_1..5, loc1167482317_1..5, loc3456875449_1..3,
  loc140841385373621_1..5].
- kernelCert.kernelBasis: 45 x k (k = ker dim, expected 3),
  one column = d0 (record which).
- kernelCert.basisLeftInv: k x 45; kernelCert.projComplement:
  45x45 solving projComplement*M = I + kernelBasis*basisLeftInv
  over F2. Verify in Python before Lean: M*kernelBasis=0,
  basisLeftInv*kernelBasis=I_k,
  kernelBasis*basisLeftInv + projComplement*M = I_45.
- localWitnesses: per local row (v, beta y0 num/den, square
  certificate); 38 entries. Same tuple-shape mismatch as C7
  §8: main agent amends structure or encodes (v,beta index,
  y0 num, y0 den), certificate in JSON only.
- d0, left-kernel basis, per-v beta span dims, isotropy
  results, 269 symbols, minimal-S / enlarged-S ranks. 0/1
  lists and integers, explicit.

Lean finite checks: lengths/primality, three matrix identities
decide+kernel (45x45 — check decide cost/memory at this size
before committing; C7 was 18x18), arithmetic selmerDim<=10.
Rest stays labelled B1/B2a/B2b/B3 with export+log as evidence.

## 9. Reproduction of §1 splitting types (light sympy)

```python
import sympy
z, y = sympy.symbols('z y')
g = z**25 + 4*sum(z**i for i in range(25))
f = 1 + 4*sum(y**i for i in range(1, 26))
for p in [3, 538073, 1167482317, 3456875449, 140841385373621, 269]:
    print(p, sorted((sympy.Poly(a, z).degree(), e)
                     for a, e in sympy.factor_list(g, modulus=p)[1]))
print(sympy.factorint(sympy.discriminant(f, y)))
for p in [538073, 1167482317, 3456875449, 140841385373621, 269]:
    h = sympy.gcd(sympy.Poly(g, z, modulus=p),
                  sympy.Poly(sympy.diff(g, z), z, modulus=p))
    print(p, h.all_coeffs())   # [1, c]: double root z0 = -c
```

Output (2026-12-19, sympy 1.12, <3 s): 3: nine factors
(1,1),(3,1)x8; 538073: (1,1)x3,(1,2),(5,1),(15,1);
1167482317: (1,1)x2,(1,2),(2,1),(3,1),(16,1);
3456875449: (1,2),(2,1),(4,1),(17,1);
140841385373621: (1,1)x2,(1,2),(3,1),(6,1),(12,1);
269: (1,2),(23,1) [not a splitting type, 269|index];
disc(f) factorisation as §0; gcd constants as §1.

## 10. Failure diagnosis (pre-registered)

- bnfcertify != 1 / timeout: h_K=1 stays GRH-CONDITIONAL;
  kerPsiDim not exportable as 0; see §6 fallback. Not a
  pipeline bug by itself.
- bnfisprincipal e != 0: h_K != 1 or wrong prime matching;
  print SK types vs §1 and rematch before concluding.
- bnfsunit S-class nontrivial: same fork as above.
- d0 = 0: unit decomposition / D0 anchor wrong (N1/N2).
- d0 not in ker M: pairing sign/formula, basis order, or
  generator mismatch. Bug, stop.
- ker dim 4..10: brief fake=3 wrong; threshold still met
  (if certified). Export as computed.
- ker dim > 10: beta span short (check 12/8/5/5/3/5), 269
  condition missing (run enlarged-S), or Cl_S[2] contribution.
  In that order.
- beta isotropy fails: beta not in Im or pairing wrong.
- 269 symbols nontrivial on ambient pairs: tasked S is wrong;
  enlarged-S variant becomes primary, tasked-S export void.
- Minimal-S / enlarged-S kernels disagree with primary on
  ker dim or d0: local rows at 3 / 269 or their generators wrong.
- decide+kernel on 45x45 identities too slow/memory: export
  projComplement in sparse/block form or split identities;
  do not shrink matrix by dropping rows (changes the claim).

## Friction footer

- Slowed down: 269. Tasked S omits it, disc(f) includes it,
  field disc excludes it; deciding whether that is a brief
  normalisation choice or an error took the disc(f) computation
  and §1.1 fallback design. Also C7 §0 disc(f) claim does not
  transfer by analogy (leading coefficient 4) — recomputed.
- Guessed: maximal-isotropy span targets (B2a, as C7); even-y0
  betas span 12 at v=2; nfhilbert pairing formula; that brief
  fake=3 uses this S/normalisation at all. Splitting types,
  dimensions, rank targets are computed/derived, not guessed.
- Rule that would help: pipeline briefs state S **and** the
  bad-prime set of the model, with any deliberate omission
  (here 269) named and justified in the brief, so the designer
  does not have to rediscover the discrepancy.
