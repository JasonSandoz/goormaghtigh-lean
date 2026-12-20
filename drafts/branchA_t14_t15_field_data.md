# Branch A t=14,15 field data: K = Q[z]/(g28), Q[z]/(g30)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean run, no git status, no heavy CAS; Python + SymPy
1.12 only, reproducible script in §8. Uncommitted (Jason: leave
uncommitted until the two walls finish; never-stop rule).
Template: `drafts/branchA_t6_field_data.md`. Claim discipline
per agents.md: computed facts labelled computed; no class
number, Selmer dimension, or rank is claimed anywhere here.

Traps inline (agents.md trouble log, applied): SymPy 1.12
`factorint` has no timeout kwarg — run under shell `timeout`;
`factorint(n, limit=...)` returns a possibly **composite**
cofactor as a "factor" (hit here at t=14, §2: the 30-digit
cofactor was composite; primality of every factor checked
separately with `isprime`); avoid `Integer.bit_length` (cast to
Python int first); integral-basis ANP coefficient lists are
highest-degree first (reversed before determinant); Dedekind
decomposition only at primes not dividing the index; polynomial
discriminant is not the field discriminant (index squared
separates them); Branch A `3 | y` does **not** imply 3 ramifies
in K (t=14: it does not; t=15: it does, §5).

## 0. Which curves, which polynomials (verified from repo)

Branch A is the post-tail slice `y % 12 = 0`, `y > 2000`,
`6 <= t <= 21` (`drafts/branchA_landscape.md:9-14`). Landscape
rows: t=14 genus 13, degree 27, Exact-3 threshold 11, "quotient
check before any deg-27 Selmer attempt"; t=15 genus 14, degree
29, threshold 12, `3 | t` (`drafts/branchA_landscape.md:178-179`).
Neither curve is closed; no per-t Lean file exists (landscape §0).

Descent polynomial from repo convention `g2t`
(`ct_uniform_unit_selmer.lean:23-25`):

    g2t t z = z^(2t-1) + 4 * sum_{i=0}^{2t-2} z^i

    t=14: g28(z) = z^27 + 4*(z^26 + ... + z + 1),  n=28, genus 13
    t=15: g30(z) = z^29 + 4*(z^28 + ... + z + 1),  n=30, genus 14

Curve model X = 2x+1, X^2 = f_t(y) = 4*R_{2t}(y) - 3; computed
`y^(2t-1) * g(1/y) = f_t(y)` and `disc(f_t) = disc(g)` exactly
at both t, so K = Q[z]/(g) is the descent (root) field, same
shape as t=6 and Branch B.

## 1. Irreducibility (computed + human-checkable proof)

Both t: 2-adic Newton polygon is the single segment
(0,2)-(2t-1,0), slope -2/(2t-1), since coefficients are 4
(v2=2) in degrees 0..2t-2 and 1 in degree 2t-1.
gcd(2,27) = gcd(2,29) = 1, so g28 and g30 are irreducible over
Q_2, hence over Q, and **2 is totally ramified** in both fields
(e = 27 resp. 29, f = 1). Corroborated: SymPy
`Poly(g, z, domain='ZZ').is_irreducible` = True at both t.

Mod-p factor types computed (unramified p, separable degrees):
- t=14: mod 3 [1,2,6,6,6,6]; mod 5 [3,24]; mod 7 [3,6,18];
  mod 11 [1,2,5,19]; mod 13 [9,18]; mod 17 [1,4,22];
  mod 19 [1,26]; mod 23 [1,6,20]; mod 29 [2,25];
  mod 31 [5,5,8,9]. No irreducible mod p found in this range;
  Newton polygon is the certificate. Degree 27 composite:
  subfields of degree 3 or 9 are **not** ruled out here
  (Galois group not computed; PARI `polgalois`/`nfsubfields`
  step in §7). Landscape quotient-check advice stands.
- t=15: mod 5 irreducible [(29,1)] — cheapest certificate,
  also a 29-cycle. With a transposition from tame e=2
  ramification (§5), S_29 follows (standard theorem, labelled
  deduction, not computed). Degree 29 prime: no subfields.
  Other types: mod 7 [2,3,11,13]; mod 11 [6,11,12];
  mod 13 [1,1,9,18]; mod 17 [1,1,8,19]; mod 19 [1,5,23];
  mod 23 [1,1,2,3,7,15]; mod 29 [1,7,7,7,7]; mod 31 [3,8,18].

## 2. Discriminants (computed, exact, fully factored)

t=14 (64 digits, negative, sign = (-1)^13):

    disc(g28) = -3845240811867752970244575274287169173443981010109059341674872832
              = -2^52 * 487 * 48779677 * 172948729
                * 125247914016097 * 1659235422904441

Trap hit and caught: `factorint(limit=10^6)` returned the
30-digit cofactor 207815775580397769188566786777 as one factor;
`isprime` = False. Full `factorint` splits it as
125247914016097 * 1659235422904441 (Pollard rho 103s; full
factorint 4s once restarted — timings as measured, §8).
Product re-multiplied equal; every factor prime by `isprime`,
all < 2^64 so deterministic Miller-Rabin bases make primality
a proof. Six distinct prime divisors; **3 does not divide
disc(g28)** — 3 is unramified at t=14 despite Branch A `3 | y`.

t=15 (70 digits, positive, sign = (-1)^14):

    disc(g30) = 2782836008990197222310349347915764235346995003174688077934645680799744
              = 2^56 * 3^30 * 3559559 * 338336653
                * 43188611737 * 3606249139079

Factorisation complete, product re-checked, all factors prime
(`isprime`, all < 2^64). Six distinct prime divisors, but now
**3 divides to the 30th power** (t divisible by 3, as at t=6
where v3 = 11; contrast t=14 and Branch B t=7,13,19 where 3
is unramified). The S set and local conditions at 3 differ
materially between t=14 and t=15 — do not share local data.

## 3. Integral bases, indices, field discriminants (computed, SymPy)

SymPy Round-Two maximal order (`integral_basis()`; 112s at
t=14, 135s at t=15 as measured — the slow step, budget for it):

t=14: basis `1, z, ..., z^13, z^14/2, ..., z^26/2`
(14 integral powers + 13 half powers). Determinant 1/8192,
index [O_K : Z[z]] = 8192 = 2^13, and

    d_K = disc(g28) / 8192^2
        = -57298553166803016815253723774659174284994319231943180288
        = -2^26 * 487 * 48779677 * 172948729
          * 125247914016097 * 1659235422904441

|d_K| ≈ 5.73e55, log10 ≈ 55.76, root discriminant ≈ 116.2.
v2(d_K) = 26 = e-1 (tame total ramification, consistent).
Minkowski bound ≈ 4.3e18; Bach bound 12 (ln|d_K|)^2 ≈ 197,801
(float estimates from exact d_K, labelled estimate). Minkowski
enumeration is not the route; GRH Bach factor base ~2e5 is
routine in size — bnfinit output would be GRH-conditional and
must stay labelled (feasibility assessment, not a result).

t=15: basis `1, z, ..., z^14, z^15/2, ..., z^27/2` plus one
mixed element replacing z^28/2:

    coeffs: 1/3 at degrees 0 mod 3 (0..27); 2/3 at degrees
    1 mod 3 up to 13, then 1/6 at degrees 16,19,22,25,28;
    0 at degrees 2 mod 3. (Determinant of the claimed basis
    re-checked = 1/49152; halves z^k/2 integral iff k >= 15
    by v_K(z)=2, v_K(2)=29, forcing the 13 half rows.)

Determinant 1/49152, index = 49152 = 2^14 * 3, and

    d_K = disc(g30) / 49152^2
        = 1151874665166850397284804676934979125587060634946942361665536
        = 2^28 * 3^28 * 3559559 * 338336653
          * 43188611737 * 3606249139079

|d_K| ≈ 1.15e60, log10 ≈ 60.06, root discriminant ≈ 117.8.
v2(d_K) = 28 = e-1 (tame); v3(d_K) = 28 with 3 | index.
Minkowski ≈ 1.1e20; Bach ≈ 229,511 (labelled estimates).

Caveat both t: bases/indices/d_K rest on SymPy maximal order;
PARI `nfinit` confirmation is step 1 in §7 (SymPy and PARI
agreed at C7/C13 per STATUS). Root discriminants ~116-118 are
far above C7's ~46 and t=6's ~28: class-group certification
here is a different league from t=6, closer to C13 (rd ≤ 205
bound, actual disc 2^24·odd, bnfinit trivial GRH-conditional,
bnfcertify running per STATUS). No class number claimed.

## 4. Signatures, unit ranks (computed)

- Exactly 1 real root at both t (SymPy `count_roots(-oo,oo)`
  = 1), isolating interval (-4,-3); g(-3) = 1 exactly,
  g28'(-3) = 1906399371247, g30'(-3) = 17157594341221
  (computed), so real root ≈ -3 - 5.2e-13 (t=14),
  ≈ -3 - 5.8e-14 (t=15) by linearisation (labelled estimate).
- Signatures: t=14 (r1,r2) = (1,13); t=15 (1,14).
- Unit ranks: 13 resp. 14 (= genus in both cases).
  Ambient unit space mod squares dim = r1+r2 = 14 resp. 15
  before local cuts (reconstruction formula,
  `drafts/wall1_fake_selmer_reconstruction.md`;
  normalisation still to pin, §7).
- Torsion units ±1 expected (one real embedding, odd degree;
  labelled deduction, PARI `bnf.tu` to confirm).

## 5. Ramification and decomposition (computed + deduction)

Ramified primes are exactly the prime divisors of d_K
(given §3 bases):

t=14: **{2, 487, 48779677, 172948729, 125247914016097,
1659235422904441}**.
- 2: totally ramified (27,1), Newton polygon (§1).
- Each odd prime has v_p(d_K) = 1 and p ∤ index, so Dedekind
  applies and ramification is tame with one (e,f)=(2,1) prime.
  At 487 computed: g28 mod 487 factor degrees [1,1,2,22] with
  the linear factor squared, so decomposition
  (2,1), (1,1), (1,2), (1,22). Decomposition at the four
  larger primes not computed here (mod-p factorisation at
  p up to 1.7e15 is PARI work, §7); shape forced: one (2,1)
  plus unramified primes of total degree 25.
- 3 unramified; g28 mod 3 type [1,2,6,6,6,6] is the true
  decomposition type (3 ∤ index): (1,1),(1,2),(1,6)x4.

t=15: **{2, 3, 3559559, 338336653, 43188611737,
3606249139079}**.
- 2: totally ramified (29,1), Newton polygon.
- 3559559: v=1, ∤ index, Dedekind applies; g30 mod 3559559
  degrees [1,2,9,9,9] with linear factor squared:
  decomposition (2,1), (1,9), (1,9), (1,9). Other three large
  odd primes: v=1, tame, one (2,1) each, rest unramified
  degree total 27; exact types not computed (PARI, §7).
- 3: v3(d_K) = 28 and 3 | index, so Dedekind does NOT apply.
  g30 mod 3 = degrees [1,1,4,4] with multiplicities [2,3,3,3]
  is only the power-basis shadow. True decomposition of 3
  NOT computed; PARI `idealprimedec(nf,3)` required. As at
  t=6, this is the structural difference from Branch B and
  from t=14: local matrix at 3 has no template from either.

## 6. Norms and anchor elements (computed)

N(c - z) = g(c) for integer c (monic, odd degree); evaluations
computed at both t:

- N(z) = -4, N(-z) = 4. D0 anchor delta(D0) = -z as in
  Branch B reconstruction; -z not a unit, supported above 2.
- N(-1-z) = 3, N(1+z) = -3. At t=14, 3 unramified: -1-z is
  supported at the (1,1) prime above 3, S-unit by choice of S.
  At t=15, 3 ramified: -1-z has nontrivial 3-adic valuation,
  S-unit bookkeeping at 3 must include it (as at t=6).
- N(-3-z) = 1: explicit norm-1 unit, all t.
- N(1-z) = g(1) = 109 (t=14), 117 = 9*13 (t=15);
  g(0)=4, g(-1)=3, g(-3)=1 both t.
- Universal half-integer unit and square-closure from
  `ct_uniform_unit_selmer.lean` apply at both t (repo-proved
  identities); header unit-Selmer bound dim <= t-2 = 12 resp.
  13 does NOT meet Exact-3 thresholds below.

Point counts computed (affine X^2=f_t(y) + infinity):
t=14: p=2:3, 3:6, 5:5, 7:11, 11:14, 13:17.
t=15: p=2:3, 3:5, 5:5, 7:13, 11:3, 13:17.
#C(F_2) = 3 both, matching the uniform mod-2 lemma.

## 7. Exact-3 thresholds and pipeline applicability

Genus 13 resp. 14. Exact-3 needs dim Sel^(2) <= t-3 =
**11 (t=14), 12 (t=15)**. Ambient unit dim 14 resp. 15 before
local cuts, so local conditions must cut at least 3 dimensions
beyond the universal unit — same one-dimension tension as
every t, no slack data yet (fake dims for Branch A t do not
exist in repo; do not import Branch B fake 3/6 normalisation).

Pipeline vs Branch B / t=6:
- Field data: done here to nfinit-input standard; discs fully
  factored, 6 ramified primes each, indices pure 2-power
  (t=14) resp. 2^14*3 (t=15).
- Class group: degree 27/29, unit rank 13/14, root disc
  ~116/118. bnfinit plausibly feasible GRH-conditional
  (Bach ~2e5); bnfcertify unknown, likely hard — C13
  precedent pending. Assessment only.
- Local conditions: t=14 like Branch B at 3 (unramified,
  norm-3 anchor principal (1,1) prime); t=15 like t=6 at 3
  (ramified, decomposition unknown). S must contain primes
  above 2 and the odd ramified primes, plus 3 at t=15 by
  ramification, at t=14 by S-choice if -1-z is used —
  state S and justify omissions in the pipeline brief
  (agents.md: C13 269 lesson).
- Composite t: t=14 quotient/subfield check first per
  landscape (degree-27 subfields not ruled out, §1);
  t=15 S_29 (deduced) kills quotient shortcuts despite
  15 composite; descent is the route.
- Coleman/Exact-3 bridge: same t-generic shape once
  rank <= 11 resp. 12 is supplied.

PARI steps for main agent (serialized, one heavy CAS at a
time; every script ends `quit;`, timeout + tee log, log
header tool/version/flags, RESULT/EXIT line per agents.md):

1. `nfinit` both: confirm d_K, index, sign, basis vs §3.
2. `idealprimedec` at ramified primes; settle 3 at t=15,
   large-prime types both t; `polgalois`/`nfsubfields` t=14.
3. `bnfinit` both: clgp, fu (expect 13/14), tu, reg —
   GRH-conditional label in log header.
4. `bnfcertify` only if bnfinit clgp is small and C13
   certify precedent gives a time calibration.
5. Only then S-units, norm/D0 coordinates, local matrices
   (incl. v=3 at t=15) with normalisation declaration.

## 8. Reproducible script (SymPy; measured ~6 min total)

Integral bases dominate (112s + 135s); discriminant factoring
t=14 needs full factorint (limit= trap, §2). Run under
`timeout 900`.

```python
import sympy as sp
from sympy.ntheory import isprime, factorint
z, y = sp.symbols('z y')
for t in (14, 15):
    n = 2*t - 1
    g = z**n + 4*sum(z**i for i in range(n))
    d = int(sp.discriminant(g, z)); print(t, d)
    fac = factorint(abs(d))          # NO limit= (composite trap)
    print(fac, all(isprime(p) for p in fac))
    assert sp.Poly(g, z, domain='ZZ').is_irreducible
    print('real roots', sp.Poly(g, z).count_roots(-sp.oo, sp.oo))
    for p in [3,5,7,11,13,17,19,23,29,31]:
        fl = sp.factor_list(g, modulus=p)
        print(' mod', p, sorted((sp.degree(f), e) for f, e in fl[1]))
    for c in [0, 1, -1, -3]:
        print(' g(%d) =' % c, g.subs(z, c))
    f = sp.expand(4*sum(y**i for i in range(2*t)) - 3)
    assert sp.expand(y**n * g.subs(z, 1/y)) == f
    assert int(sp.discriminant(f, y)) == d
    K = sp.QQ.algebraic_field(sp.RootOf(g, 0))
    rows = []
    for b in K.integral_basis():     # ANP coeffs high-degree first
        c = [sp.Rational(str(v)) for v in b.to_list()][::-1]
        rows.append(c + [0]*(n - len(c)))
    idx = abs(1/sp.Matrix(rows).det())
    print('index', idx, 'd_K', d // int(idx)**2)
    for p in [2,3,5,7,11,13]:
        cnt = sum(1 for yy in range(p) for X in range(p)
                  if (X*X - (4*sum(yy**i for i in range(2*t)) - 3)) % p == 0)
        print(' count p', p, cnt + 1)
```

Key outputs: §2 discs/factorisations; indices 8192, 49152;
d_K as in §3; 1 real root both; counts §6.

## Friction footer

- Slowed by: `factorint(limit=10^6)` silently returning a
  composite 30-digit cofactor at t=14 (caught only by separate
  `isprime` check; Pollard rho restart cost ~100s) and SymPy
  integral bases at degree 27/29 (112s/135s). Both are now
  inline traps at the top of this file.
- Guessed: nothing numeric. S_29, torsion ±1, real-root
  linearisations, Minkowski/Bach figures, and PARI feasibility
  are labelled deduction/estimate/assessment in place.
  t=14 Galois group/subfields explicitly not determined.
- Rule that would help: field-data briefs state a time budget
  per computation step (discriminant factoring and integral
  basis scale very differently with degree) and whether
  `factorint` full runs are in scope, so agents do not discover
  the budget by exceeding it. Template citation in the brief
  (t6 file) worked — keep that.
