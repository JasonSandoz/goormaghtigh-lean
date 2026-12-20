# Wall 1 C7 Selmer pipeline — exact computation design

Date: 2026-12-19. Swarm agent, disjoint scope (this file only).
No Lean run, no heavy CAS run (main agent running bnfcertify C13;
only `gp` help lookups, <1s, to verify function names). Design only:
nothing below is computed yet except the dimension arithmetic,
which is shown. Uncommitted until walls done (STATUS.md).

Inputs, with provenance:

- `h_K = 1` CERTIFIED: `bnfcertify = 1` (STATUS.md:169-171,
  `drafts/pari_20261219_c7_bnfcertify.log`). This certifies the
  bnf data (class group trivial, fundamental units generate),
  removing GRH for those data. It does not by itself compute any
  Selmer group.
- Field: `K = Q[z]/(g14)`, `g14 = z^13 + 4(z^12+...+1)`, degree 13,
  disc(g14) `2^24*17*P`, `P = 30337082355658157`, index 64,
  integral basis `1..z^6, z^7/2..z^12/2`,
  `d_K = 2^12*17*P`, signature `(1,6)`, unit rank 6, ramified
  `{2,17,P}`, 2 totally ramified (`drafts/wall1_c7_field_data.md`
  sections 2-5; nfinit-confirmed, STATUS.md:165-167).
- Decomposition types (e,f): 2: `[(13,1)]`; 3: `[(1,1),(1,6),(1,6)]`;
  17: `[(1,1),(2,1),(1,10)]`; P: `[(2,1),(1,2),(1,4),(1,5)]`
  (wall1_c7_field_data.md section 5).
- Norms: `N(z) = -4`, `N(-1-z) = 3`, `N(-3-z) = 1`
  (wall1_c7_field_data.md section 6).
- Normalisation: S-unit ambient, D0 counted, torsion not
  subtracted (`drafts/wall1_fake_selmer_reconstruction.md`
  sections 4, 7: N0-N6). Expected: `dim Sel_fake = dim Sel = 1`,
  spanned by `-z`, `ker psi = 0`, rank 1, `Sha[2] = 0`,
  `J(Q)[2] = 0` (irreducible f, reconstruction section 2).

Curve/model pin (N0): `X^2 = f(y)`, `f = 1 + 4y + ... + 4y^13`,
genus 6, `theta = 1/z` a root of f, descent map on a point
`(X, y0)` (class `[P - inf]`) is `delta = y0 - theta in K*/K*2`,
`N(y0 - theta) = f(y0)/4 = (X/2)^2`. D0 is `y0 = 0`:
`delta(D0) = -theta = -1/z = -z mod squares` (reconstruction
section 1). Note `disc(f) = disc(g14)/4^12 = 17*P` (reciprocal
polynomial, `prod z_i = -4`): odd bad primes are exactly 17, P.
Prime 3 is NOT bad; it is included in S below only as a safety /
anchor prime (`N(-1-z) = 3`, model discriminant -3), which is
legitimate: enlarging S enlarges the ambient and adds the local
condition at 3, leaving Sel unchanged if the local condition is
exact. A minimal-S run without 3 is specified as a cross-check.

## 1. The S set

Primary (pinned for export):

    S_fin = {2, 3, 17, P},  S = S_fin + {inf}
    S_K   = all prime ideals above S_fin:
            above 2: 1 prime  (e,f) = (13,1)        [P2]
            above 3: 3 primes (1,1),(1,6),(1,6)
            above 17: 3 primes (1,1),(2,1),(1,10)
            above P: 4 primes (2,1),(1,2),(1,4),(1,5)
    |S_K| = 11

Cross-check (minimal): `S_fin = {2,17,P}`, `|S_K| = 8`.

Dimensions (reconstruction eqs. 3.2-3.4, signature (1,6)):

    dim U        = 7
    dim U_S      = 7 + 11 = 18        (primary)
                 = 7 + 8  = 15        (minimal)
    dim K(S,2)   = dim U_S + dim Cl_S(K)[2] = dim U_S

since `Cl_K = 1` certified, hence `Cl_S(K)[2] = 0`, hence
`K(S,2) = U_S`, `psi` has zero domain, `ker psi = 0`, and
fake = true in this normalisation. This is the whole point of
the C7 calibration: the only remaining computation is the
stacked F2 matrix; there is no class-group unknown left.

## 2. Ambient basis (18 generators, pinned order)

Do not use `bnfsunit` output as the exported basis (black-box
generators, harder to certify entry-by-entry). Use principal
generators of the S-primes, which exist because h_K = 1 and
give a triangular valuation matrix:

    a0        = -1                          (torsion)
    a1..a6    = fundamental units u1..u6    (bnf.fu, certified)
    a7        = pi_{P2} := z^7/2           (pinned explicit;
                                             v_{P2} = 14-13 = 1,
                                             (a7) = P2 exactly)
    a8        = pi_{3,1} := -1-z            (pinned explicit;
                                             N = 3, generates the
                                             f=1 prime above 3)
    a9, a10   = generators of the two f=6 primes above 3
    a11..a13  = generators of primes above 17, in idealprimedec order
    a14..a17  = generators of primes above P, in idealprimedec order

Generators a9..a17 from `bnfisprincipal(bnf, pr)` (returns
`[e, t]`, e = class exponents, t = generator; e must be the zero
vector, a checkable assertion). Each `pi_P` satisfies
`(pi_P) = P`, so its valuation vector on S_K is the unit vector
e_P: the 11 S-generators are independent mod units and mod
squares by valuations alone, no regulator argument needed.
Together with -1 and u1..u6 (independent mod squares by
Dirichlet + torsion, certified unit data) this is a basis of
`U_S / U_S^2`, dim 18. Cross-check with `bnfsunit(bnf, S_K)`
(res[1] S-units mod units, res[5] S-class group, which must be
trivial) and `bnfunits(bnf, S_K)` + `bnfisunit` decompositions;
disagreement = stop, do not export.

Export each ai as coefficient row in the power basis
`1, z, ..., z^12` over Q (13 rationals). PARI elements are
polmods in x; convert with `nfbasistoalg`/`nfalgtobasis`
(integral-basis coordinates) or `lift` of the polmod
(power-basis coordinates) — pin power basis in the export and
state it; the Lean design expects power-basis rows
(wall2_selmer_bridge_design.md section 4).

## 3. D0 coordinates (expected kernel vector)

`-z` has valuation 2 at P2 and 0 at every other finite prime
(`(z) = P2^2` exactly, wall1_c7_field_data.md section 6), so
its S-generator exponents are even and it reduces to a unit:

    -z / a7^2 = -z / (z^7/2)^2 = -4/z^13 = 1/(1+z+...+z^12) =: u_D0

using `z^13 = -4(1+...+z^12)`. `N(u_D0) = 4/N(a7)^2 = 1`
(`N(a7) = +-2`). Decompose `u_D0` on fundamental units:
`bnfisunit(bnf, u_D0)` gives exponents on u1..u6 and torsion;
reduce mod 2. D0 coordinate vector in the pinned basis:

    d0 = (torsion bit, u-exponents mod 2, 0,0,...,0)  in F2^18

Assertions: d0 != 0 (D0 non-torsion anchor; if d0 = 0 the
normalisation or unit decomposition is wrong, stop), and d0
must lie in the kernel of the stacked matrix (section 6) —
it is a global rational point, so every local condition and
the norm condition hold for it mathematically; failure is a
pipeline bug (pairing sign, basis order, generator mismatch),
never a mathematical outcome.

## 4. Norm matrix (5 x 18)

Rows = coordinates of `N(alpha)` in
`Q(S,2) = <-1, 2, 3, 17, P>`: sign bit, then v2, v3, v17, vP
mod 2. Column j from exact `norm(aj)` (rational; factor it).
Expected: `N(-1) = -1`; `N(pi_P) = +-p^f`, so a7 gives v2 = 1,
a8 gives v3 = 1, the f=1 generator above 17 gives v17 = 1,
the f=1 generator above P gives vP = 1: norm matrix has rank 5,
norm kernel in ambient has dim 13. The sign row is also the
local condition at inf: `sign(N(alpha)) = sign(alpha at the
real embedding)` (complex pairs contribute positively), and
ker N_inf = 0 (reconstruction section 5), so inf contributes
no further row. Do not double-count it.

## 5. Local conditions at v = 2, 3, 17, P

Local data per place (dimension arithmetic; `K_v = K (x) Q_v`):

    v     #components  dim K_v*/sq  dim ker N_v  dim Im delta_v  rows
    2          1            15           12             6          6
    3          3             6            4              2          2
    17         3             6            4              2          2
    P          4             8            6              3          3
    inf        1             1            0              0          0 (in norm)

Odd v: each component `K_P*/squares` has dim 2 (valuation +
residue Legendre), norm to `Q_v*/squares` (dim 2) is surjective
(a degree-1 component at 3 and 17; odd-degree component f=5 at
P), so dim ker = 2*#components - 2. v=2: one component, degree
13 totally ramified, residue field F2, `dim K_2*/squares =
13 + 2 = 15` (unit rank part + torsion +-1), norm to
`Q_2*/squares` (dim 3) surjective (odd degree; uniformizer norm
has odd valuation since f=1), dim ker = 12. `Im delta_v` is
maximal isotropic in `ker N_v` under the local Tate/Cassels
pairing, so dim Im = (dim ker)/2 and the number of independent
condition functionals (rows) is dim ker - dim Im = dim Im.
These dimension claims are theory (bridge B2a), not computation;
the computation must reproduce the ranks.

### 5.1 Pairing functionals instead of residue coordinates

For beta in Im delta_v, the condition on alpha is
`<alpha, beta>_v = 1`, where

    <alpha, beta>_v = prod_{P|v} nfhilbert(nf, alpha, beta, P)
                       in {+1, -1},  row entry = (1 - symbol)/2.

`nfhilbert(nf,a,b,pr)` verified to exist in PARI 2.15.4 (help
lookup this session); its sign convention and the product
formula for the Cassels pairing are bridge-B2a items to verify
on known cases before trusting rows: (i) `<d0, d0>_v = 1` at
every v (isotropy + D0 in Im); (ii) pairing of D0 against every
generator beta below = 1; (iii) global reciprocity: product
over all v in S of `<alpha,beta>_v = 1` for alpha, beta in the
ambient norm kernel (outside S symbols are 1 for S-units with
even valuations — verify, do not assume, at one outside prime).

If the span of the beta generators (5.2) has dim = dim Im
(targets 6/2/2/3) and is isotropic, maximal isotropy gives
span = Im delta_v, and orthogonality to the betas is exactly
the local condition. Span dim is verified computationally:
rank of the pairing matrix of betas against the 18 ambient
generators plus, if that rank is ambiguous, explicit local
square-class coordinates (odd v: valuation parity +
`nfmodpr` residue Legendre per component; v=2: pairing against
a fixed test set spanning `K_2*/squares`, rank 15 to verify).
`nfmodpr` return shape is unverified — test on a toy field
before the real run.

### 5.2 Generating Im delta_v from local points

Beta candidates: `beta_{y0} = y0 - theta` for rational y0 such
that `f(y0)` is a square in Q_v and the point is smooth mod v
(then `(sqrt(f(y0)), y0)` is a Q_v-point, class `[P-inf]`,
delta = beta). y0 = 0 gives D0 at every v. Search:

- v=2: integer y0 even gives `f(y0) = 1 mod 8`, a Q_2-square
  (y0 odd gives 5 mod 8, not a square). Candidates y0 = 0,2,4,...
  plus rational y0 = a/2^k (infinity disk; test f(y0) Q_2-square
  by valuation parity + unit part mod 8) if even integers span
  < 6. Target span dim 6. Fallback if short: divisor classes
  from conjugate point pairs over quadratic extensions of Q_2
  (Weierstrass-orbit divisors); flag as extra theory if used.
- v=3,17,P: integer y0 with `legendre(f(y0), v) = 1`,
  `v` not dividing f(y0), and y0 not congruent to the double
  root mod v at bad v (17: double root of g at z=-4, i.e.
  y = -1/4 mod 17; P: z = -10834672269877916 mod P,
  y = inverse mod P; wall1_c7_field_data.md section 5).
  Targets: span dim 2 (3), 2 (17), 3 (P). Search y0 in a
  bounded range, record every y0 used as a witness; if span
  falls short, extend range / allow rational y0 = a/v^k before
  concluding anything.
- Isotropy check: pairing matrix among chosen betas at v must
  be identically 1. A -1 entry means a beta is not in Im
  (search bug: f(y0) not actually a local square, or singular
  point) or the pairing formula is wrong. Stop and diagnose;
  do not drop the offending row silently.

Witnesses exported per beta: (v, y0 as numerator/denominator,
f(y0) value, Legendre/valuation certificate that f(y0) is a
Q_v-square). These are the finite-checkable part of B2a; the
identification span = Im is the labelled theory part.

## 6. Stacked matrix and expected outcome

    M = [ norm matrix      5 x 18 ]
        [ local rows v=2   6 x 18 ]
        [ local rows v=3   2 x 18 ]
        [ local rows v=17  2 x 18 ]
        [ local rows v=P   3 x 18 ]
    M : 18 x 18 over F2.  Expected: rank 17, ker dim 1, ker = <d0>.

One row dependency is expected (global reciprocity /
Poitou-Tate): export the left kernel vector of M as a sanity
artefact and identify it; rank 18 is impossible mathematically
(d0 != 0 in ker), rank <= 16 means missing local conditions or
short beta span (diagnosis table, reconstruction section 7:
final dim > 1 with h_K = 1 => N6 incomplete local conditions or
brief dim wrong). Minimal-S cross-check: delete a8,a9,a10
columns and the v3 norm row and v=3 local rows: 15x15, expected
rank 14, ker = <d0 restricted>. Both runs must agree on d0.

Then: `dim Sel_fake = dim Sel = 1 <= 4 = t-3`, Exact-3
threshold met for C7 with slack 3, `kerPsiDim = 0` certified
via h_K = 1 (not via psi computation — psi domain is zero).

## 7. PARI script skeleton (main agent runs, serialized)

Verified function names (gp 2.15.4 help, this session):
`nfinit`, `bnfinit`, `bnfcertify`, `idealprimedec` (pr.p/pr.e/
pr.f/pr.gen, gen = [p, a], a valuation 1), `idealfactor`,
`idealval`, `nfeltval`, `bnfisprincipal`, `bnfsunit`,
`bnfunits`, `bnfisunit`, `nfhilbert`, `hilbert`, `norm`,
`nfmodpr`, `nfalgtobasis`, `nfbasistoalg`, `factorpadic`,
`polrootspadic`. Unverified / to test on toy first:
`nfmodpr` return shape; `bnfisunit` exponent order (units then
torsion?); `bnfsunit` res[1] generator count; `nfhilbert` sign
convention; polmod-to-power-basis coefficient extraction
(`lift` + `Vec` — unverified in this form).

```gp
\\ c7_selmer.gp — run: timeout 1800 gp -q c7_selmer.gp > log 2>&1
default(parisize, 4000000000);
g = x^13 + 4*sum(i=0,12,x^i);
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
bnf = bnfinit(g);
print("clgp=", bnf.clgp, " fu=", #bnf.fu);
print("bnfcertify=", bnfcertify(bnf));   \\ must be 1, else stop
P = 30337082355658157;
Sfin = [2,3,17,P];
SK = concat([idealprimedec(nf,p) | p <- Sfin]);
print("SK types=", [[pr.p,pr.e,pr.f] | pr <- SK]);  \\ expect sec.1
\\ ambient generators
gens = vector(18);
gens[1] = -1;
for(i=1,6, gens[1+i] = bnf.fu[i]);
\\ pi_{P2} = x^7/2, pi_{3,1} = -1-x pinned; rest bnfisprincipal
\\ (match SK order to pinned order explicitly, print the match)
\\ assertions: idealfactor of each gens[8..18] is a single S-prime
\\ D0: uD0 = -4/x^13; print(bnfisunit(bnf, uD0));
\\ norm matrix from norm(gens[j]) sign + valuations
\\ betas per v by y0 search; pairing rows via nfhilbert product
\\ stack M, rank/kernel over F2 (Mat mod 2, matker)
\\ write export file (sec. 8); print all ranks and d0
quit;
```

Every script ends with `quit;`, runs under `timeout`, log tee'd
(agents.md trouble log). One heavy CAS job at a time; this run
is expected light (bnfinit 66ms, bnfcertify 3.8s previously)
except possibly `bnfisprincipal` at P and nfhilbert calls at P
— time each stage with `gettime()` and print.

## 8. Export format for Lean F2KernelCert

Target interface: `SelmerBridgeCert` / `F2KernelCert`
(wall2_selmer_bridge_design.md sections 3-4) instantiated
t=7, fakeDim=1, kerPsiDim=0, selmerDim=1, rank=1,
ambientDim=18, localRows=18.

Export one JSON file `drafts/c7_selmer_export.json` plus the gp
log; a separate generator script (not this agent) turns JSON
into Lean literals. Fields:

- provenance: tool `PARI/gp 2.15.4`, script path + sha256,
  date, flags per artefact: field/units/class CERTIFIED
  (bnfcertify=1), ambient basis CERTIFIED-by-construction
  (valuation triangularity + certified units), norm matrix
  EXACT, beta witnesses EXACT (y0, f(y0), square certificate),
  pairing rows THEORY-BRIDGE-B2a (Cassels pairing formula +
  maximal isotropy), selmer_dim_eq THEORY-BRIDGE-B2b with
  kerPsiDim=0 from Cl_S[2]=0, rank_le_selmer THEORY-BRIDGE-B3.
  Normalisation declaration verbatim: odd-degree model,
  S-unit ambient, S_fin=[2,3,17,P], D0 counted, torsion not
  subtracted (agents.md: bare dim is not importable).
- descentPrimes: [2,3,17,30337082355658157]
- ambientGeneratorCoeffs: 18 rows x 13 rationals (power basis),
  rationals as [num, den] pairs of decimal strings (P-sized
  coefficients overflow JSON numbers).
- kernelCert.localMatrix: M as 18 rows of 0/1, with row labels
  [norm_sign, norm_2, norm_3, norm_17, norm_P, loc2_1..6,
  loc3_1..2, loc17_1..2, locP_1..3].
- kernelCert.kernelBasis: 18x1, the d0 vector.
- kernelCert.basisLeftInv: 1x18, unit vector at a coordinate
  where d0 has entry 1 (record which).
- kernelCert.projComplement: 18x18 over F2 solving
  `projComplement * M = I + kernelBasis * basisLeftInv`
  (F2 Gaussian elimination in the export script; verify the
  three F2KernelCert identities in Python before Lean sees it:
  M*kernelBasis=0, basisLeftInv*kernelBasis=1,
  kernelBasis*basisLeftInv + projComplement*M = I).
- localWitnesses: one entry per local row: (v, beta y0 num/den,
  f(y0), square-certificate type). Note: design section 4
  witness tuple (prime, generator index, residue, outcome) does
  not fit row-wise pairing witnesses; main agent to amend the
  structure or encode (v, beta index, y0 num, y0 den) in the
  4-tuple and keep f(y0) in JSON only.
- d0 vector, left-kernel dependency vector of M, beta span
  dims per v, isotropy check results, minimal-S cross-check
  rank/kernel. All as explicit 0/1 lists / integers.

Lean-side finite checks then are exactly: primality/lengths,
three matrix identities by decide+kernel, selmer arithmetic
1+0 <= 4. Everything else stays labelled B1/B2a/B2b/B3
obligations with this export + log as evidence.

## 9. Failure diagnosis (pre-registered)

- d0 = 0: unit decomposition or D0 anchor wrong (N1/N2).
- d0 not in ker M: pairing sign/formula, basis order, or
  generator/principal mismatch. Pipeline bug, stop.
- rank M <= 16: beta span short at some v (check per-v span
  dims vs 6/2/2/3) or missing rows (N6).
- beta isotropy fails: beta not in Im or pairing formula wrong.
- bnfisprincipal e != 0: contradicts certified h_K=1; wrong
  prime ideal matching (SK order) — print types and rematch.
- bnfsunit S-class group nontrivial: contradicts h_K=1; S_K
  list wrong.
- Minimal-S and primary kernels disagree on d0: 3-adic rows or
  a8..a10 generators wrong.

## Friction footer

- Slowed down: local-condition construction is not in any repo
  file; had to reconstruct the pairing/maximal-isotropy route
  and dimension table from the fake-Selmer note plus standard
  theory, and dimension-check it against the expected rank 17.
- Guessed: Cassels pairing product formula over components via
  nfhilbert (flagged B2a, with pre-registered verification
  tests); beta span targets from maximal isotropy; that even
  integer y0 plus rationals span Im at v=2 (fallback specified);
  nfmodpr/bnfisunit/bnfsunit output shapes (flagged unverified,
  toy-test first). PARI names themselves verified via gp help.
- Rule that would help: computation-design briefs should state
  the expected dimension table / rank targets when known, so
  the designer checks the pipeline against them instead of
  deriving targets and pipeline simultaneously.
