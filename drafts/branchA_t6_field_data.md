# Branch A t=6 field data: K = Q[z]/(g12)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean run, no git status, no heavy CAS; light Python +
SymPy only, reproducible script in §8. Uncommitted (Jason:
leave uncommitted until the two walls finish; never-stop rule).
Claim discipline per agents.md: computed facts labelled computed;
no class number, Selmer dimension, or rank is claimed anywhere
in this file. Repo prose claims about t=6 are labelled unverified.

## 0. Which curve, which polynomial (verified from repo)

Branch A is the post-tail slice `y % 12 = 0`, `y > 2000`,
`6 <= t <= 21` (t=22 eliminated); t=6 is its smallest curve,
n = 2t = 12, genus g = t-1 = 5 (`drafts/branchA_landscape.md:9`,
`:20`, `:202`; R3 leaf H2 in
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:43`).

Descent polynomial from repo convention `g2t`
(`ct_uniform_unit_selmer.lean:23-25`):

    g2t t z = z^(2t-1) + 4 * sum_{i=0}^{2t-2} z^i

At t=6 (call it g12, matching the g14 naming at t=7):

    g12(z) = z^11 + 4*(z^10 + z^9 + ... + z + 1)
           = z^11 + 4 z^10 + ... + 4 z + 4

Coefficients [1,4,4,4,4,4,4,4,4,4,4,4]. Curve model
X = 2x+1, X^2 = f_6(y) = 4*R_12(y) - 3, and computed
`y^11 * g12(1/y) = 4y^11 + 4y^10 + ... + 4y + 1 = f_6(y)`,
so K = Q[z]/(g12) is the descent (root) field, z = 1/(y-root),
same shape as Branch B. disc(f_6) = disc(g12) exactly (computed,
§2), no 2-power discrepancy at t=6.

## 1. Irreducibility (computed)

- SymPy `Poly(g12, z, domain='ZZ').is_irreducible` = True;
  `factor_list` over Q returns the single factor g12.
- Elementary certificates: g12 mod 7 is irreducible of degree
  11 over F_7, and likewise mod 13 (computed factor types
  [(11,1)] at both). Either alone proves irreducibility over Q
  and is the cheapest Lean-checkable certificate route.
- Independent: 2-adic Newton polygon is the single segment
  (0,2)-(11,0), slope -2/11, gcd(2,11)=1, so g12 is irreducible
  over Q_2 as well, and 2 is totally ramified in K (e=11, f=1).
  Coefficient 2-adic valuations computed: v2 = 2 for degrees
  0..10, v2 = 0 at degree 11.
- Hence K is a field of degree 11 (prime, so no nontrivial
  subfields). Galois group deduction (standard theorem, not
  computed): 11-cycle from mod-7 irreducibility + transposition
  from tame e=2 ramification at 47 (§5) gives S_11. Confirm by
  PARI `polgalois` only if ever needed; S_11 kills subfield /
  quotient shortcuts at t=6 despite t composite (consistent with
  dead end: composite-t pullback is divisibility only,
  `drafts/branchA_landscape.md:242-243`).

## 2. Discriminant (computed, exact, fully factored)

    disc(g12) = -78532897024685113344
              = -2^20 * 3^11 * 47 * 8995391

20 digits, negative (signature (1,5), §4: sign = (-1)^5).
Factorisation complete, no unfactored cofactor; 8995391 prime.
Only four distinct rational primes divide disc(g12) — fewer
than C13/C19 (six each) and the disc is ~10^20 vs C7's ~10^25.

New vs Branch B: **3 divides the discriminant to a high power.**
At t=7,13,19 the odd disc primes are all exponent 1 and 3 is
unramified; at t=6, v3(disc g12) = 11. This is the arithmetic
shadow of Branch A `3 | y` vs Branch B `y % 36 = 20`, `3 ∤ y`:
the S set and local conditions at 3 will differ materially
(§7). Do not import Branch B local data at 3.

## 3. Integral basis, index, field discriminant (computed, SymPy)

SymPy Round-Two maximal order (`integral_basis()`) returns,
in power-basis coordinates:

    1, z, z^2, z^3, z^4, z^5,
    z^6/2, z^7/2, z^8/2, z^9/2,
    (z^10)/6 + (z^9)/3 + (z^7)/6 + (z^6)/3
      + 2(z^4)/3 + (z^3)/3 + 2z/3 + 1/3

Basis determinant in power coordinates = 1/96 (computed exact),
so index [O_K : Z[z]] = 96 = 2^5 * 3, and

    d_K = disc(g12) / 96^2 = -8521364694518784
        = -2^10 * 3^9 * 47 * 8995391

|d_K| ≈ 8.52e15, log10|d_K| ≈ 15.93, root discriminant ≈ 28.07.
Minkowski bound ≈ 43,216; Bach bound 12 (ln|d_K|)^2 ≈ 16,146
(both float estimates from exact d_K, labelled estimate).
These are small: class-group computation at t=6 should be
routine for PARI, far easier than C7 (disc ~2.1e21, certified
in 3.8s per STATUS) — but that is a feasibility assessment,
not a result. No class number is claimed here; repo prose
`h_K = 1` at t=6 (`plan.md:95`, via
`drafts/branchA_landscape.md:213-215`) remains UNVERIFIED
until a PARI log lands in repo.

Caveat: integral basis/index/d_K rest on SymPy maximal order;
PARI `nfinit` confirmation is step 1 in §7 (as was done for
C7/C13, where SymPy and PARI agreed).

## 4. Signature, units rank (computed)

- Exactly 1 real root (SymPy `count_roots(-oo,oo)` = 1),
  real root ≈ -3.0000225782, isolating interval (-4,-3);
  g12(-3) = 1 exactly, g12'(-3) = 44287 (computed), so the
  near-root at -3 pattern of Branch B persists.
- Signature (r1, r2) = (1, 5); unit rank r1+r2-1 = 5.
  Note unit rank 5 = genus, unlike Branch B where unit rank
  t-1 = genus too (C7: 6). Ambient unit space mod squares
  dim = r1+r2 = 6 before local cuts (reconstruction formula,
  `drafts/wall1_fake_selmer_reconstruction.md` ambient section;
  normalisation still to pin, §7).
- Torsion units: ±1 expected (one real embedding; any root of
  unity maps to ±1 there and degree 11 odd forces order | 2).
  Label: deduction, PARI `bnf.tu` to confirm.

## 5. Ramification and decomposition (computed + deduction)

Ramified rational primes are exactly the prime divisors of
d_K (given §3 basis): **{2, 3, 47, 8995391}**.

- 2: totally ramified, (e,f) = (11,1), from Newton polygon
  (§1). Same as Branch B.
- 47: v47(d_K) = 1, so 47 ∤ index and Dedekind applies.
  g12 mod 47 factor degrees [1,2,8] with the linear factor
  squared: decomposition (e,f) = (2,1), (1,1), (1,8).
- 8995391: v = 1, Dedekind applies. Mod-p factor degrees
  [2,2,7] with one linear factor squared:
  (e,f) = (2,1), (1,2), (1,7).
- 3: v3(d_K) = 9 and 3 | index, so Dedekind does NOT apply.
  g12 mod 3 = (z-1)^2 (z+1)^3 (z^2+1)^3 (computed) is only the
  power-basis shadow. True decomposition of 3 (e, f, number
  of primes) is NOT computed here; PARI `idealprimedec(nf,3)`
  required. v3(d_K)=9 with degree 11 suggests substantial
  (possibly wild, e divisible by 3) ramification — labelled
  suggestion, not deduction. This is the single biggest
  structural difference from the Branch B pipeline.
- Unramified factor types computed (for Frobenius/Galois and
  local-condition sanity): mod 5 [1,4,6]; mod 7 [11];
  mod 11 [1,10]; mod 13 [11]; mod 17 [1,3,7]; mod 19 [1,10];
  mod 23 [3,3,5]; mod 29 [1,2,2,6]; mod 31 [1,2,8].

## 6. Norms and anchor elements (computed)

N(c - z) = g12(c) for integer c (monic, degree 11 odd), and
resultants computed directly:

- N(z) = -4, N(-z) = 4. D0 anchor delta(D0) = -z as in
  Branch B reconstruction; -z is not a unit, (z) supported
  above 2 only (N(z) = -4, 2 totally ramified).
- N(-1-z) = 3, N(1+z) = -3. NEW vs Branch B: norm 3 element
  exists but 3 is ramified here, so -1-z is supported above 3
  with nontrivial valuation — S-unit bookkeeping at 3 must
  include it; in Branch B norm-3 element is an S-unit for
  S containing primes above 3 by choice, here by ramification.
- N(-3-z) = 1: explicit norm-1 unit, same as all Branch B t.
- N(1-z) = 45 = 3^2 * 5; g12(1) = 45, g12(0) = 4,
  g12(-1) = 3, g12(-3) = 1 (computed evaluations).
- Universal half-integer unit v_t from
  `ct_uniform_unit_selmer.lean:14-19` applies at t=6 as at
  every t>=2 (repo-proved identity); unit Selmer bound
  dim <= t-2 = 4 from that file's header claim — note this
  does NOT meet the Exact-3 threshold below.

## 7. Exact-3 threshold and Branch B pipeline applicability

Genus g = 5. Exact-3 needs dim Sel^(2) <= t-3 = **3**
(= g-2), given #C(F_2) = 3. Point count computed here:
affine X^2 = f_6(y) mod 2 has 2 points, + infinity = 3,
matching the uniform mod-2 lemma. Other counts computed
(affine + infinity): p=3: 5, p=5: 4, p=7: 13, p=11: 12,
p=13: 25, p=17: 10. Compare repo prose N = [3,9,3,9,13]
(`drafts/branchA_landscape.md:204-205`): UNVERIFIED and does
not match these counts under the X^2=f model at p=3,5,11 —
prose model/prime list unknown; do not use prose counts.

Threshold tension (the t=6 problem in one line): repo prose
claims dim(unit Selmer) = 3 = g-2 already
(`drafts/branchA_landscape.md:204-208`, UNVERIFIED), i.e. the
unit part alone saturates Exact-3, leaving zero slack for
Cl_{K,S}[2] / Sha[2] contributions — hence the prose
Sha[2]/4-descent detour. Branch B had slack (ker <= 7/10);
t=6 has none if prose is right. First job is recomputing the
unit/fake dimension from matrices, not assuming 3.

Pipeline applicability, item by item vs Branch B C7/C13/C19:

- Field data: EASIER. Degree 11 < 13, |d_K| ~ 8.5e15,
  disc fully factored, 4 ramified primes. nfinit/bnfinit/
  bnfcertify all plausibly seconds (assessment; C7 precedent).
- Class group: if h_K = 1 certifies (prose claim, unverified),
  Cl[2] = 0 and Wall-1-style ker obstruction vanishes; the
  difficulty moves entirely to S-unit/local matrices and the
  zero-slack threshold.
- Local conditions: HARDER at 3. Branch B: 3 unramified,
  3 ∤ y. Branch A t=6: 3 ramified (v3(d_K)=9), 3 | y, norm-3
  anchor -1-z. S must contain primes above 2 and 3 (and bad
  primes 47, 8995391 per normalisation); local matrix at 3
  has no Branch B template.
- Coleman/Exact-3 bridge: SAME shape (genus 5, #C(F2)=3,
  threshold 3); Wall 2 certificate design is t-generic and
  applies unchanged once rank <= 3 is supplied.
- Composite t: no pullback, no subfield (S_11), quotient
  unexplored (`drafts/branchA_landscape.md:190-198`); descent
  pipeline is the route, as for prime t.

PARI steps for main agent (serialized, one heavy CAS at a
time; every script ends `quit;`, timeout + tee log per
agents.md trouble log):

1. `nfinit(g12)`: confirm disc -8521364694518784, index 96,
   sign [1,5], integral basis vs §3. Log to
   drafts/pari_20261219_t6_nfinit.log.
2. `idealprimedec` at 2, 3, 47, 8995391: settle 3-decomposition
   (the open item in §5) and confirm (11,1)/(2,1)+... types.
3. `bnfinit(g12)`: clgp, fu (expect 5), tu, reg — label
   GRH/heuristic-conditional in log header.
4. `bnfcertify(bnf)`: if =1, h_K certified unconditional and
   prose claim becomes evidenced; record elapsed.
5. Only then: S-unit group for S = primes above {2,3,47,
   8995391} (bnfsunit), norm matrix, D0=-z coordinates, local
   matrices incl. v=3 — with normalisation declaration
   (model, ambient, D0 counting, S, local conditions) per
   agents.md, since bare dims are not importable.
6. Recompute fake/unit Selmer dim from stacked matrix; check
   against threshold 3 before any Sha[2]/4-descent decision.

## 8. Reproducible script (SymPy, light, ~5s)

```python
import sympy as sp
z, y = sp.symbols('z y')
g = z**11 + 4*sum(z**i for i in range(11))   # g2t at t=6
print(sp.Poly(g, z).all_coeffs())
print(sp.Poly(g, z, domain='ZZ').is_irreducible)
for p in [2,3,5,7,11,13,17,19,23,29,31,47,8995391]:
    fl = sp.factor_list(g, modulus=p)
    print(p, [(sp.degree(f), e) for f, e in fl[1]])
d = sp.discriminant(g, z); print(d, sp.factorint(int(d)))
print(sp.Poly(g, z).count_roots(-sp.oo, sp.oo))
K = sp.QQ.algebraic_field(sp.RootOf(g, 0))
basis = K.integral_basis()
rows = []
for b in basis:
    c = [sp.Rational(str(v)) for v in b.to_list()][::-1]
    rows.append(c + [0]*(11-len(c)))
M = sp.Matrix(rows); idx = abs(1/M.det())
print('index', idx, 'field disc', d/idx**2,
      sp.factorint(int(d/idx**2)))
for c in [0, 1, -1, -3]:
    print(c, g.subs(z, c))
f = sp.expand(4*sum(y**i for i in range(12)) - 3)
print(sp.expand(y**11*g.subs(z, 1/y)) == f)
print(sp.factorint(int(sp.discriminant(f, y))))
for p in [2,3,5,7,11,13,17]:
    cnt = sum(1 for yy in range(p) for X in range(p)
              if (X*X-(4*sum(yy**i for i in range(12))-3)) % p == 0)
    print(p, cnt+1)
```

Key outputs: disc -78532897024685113344 =
-2^20*3^11*47*8995391; index 96; d_K -8521364694518784;
1 real root; mod 7 and mod 13 irreducible; affine+inf counts
3,5,4,13,12,25,10 at p=2,3,5,7,11,13,17.

## Friction footer

- Slowed by: integral-basis output format (ANP coefficient
  lists, highest-degree first) needed manual determinant
  reconstruction to get index 96; a first script crashed
  factoring disc primes including -1. Minutes, not structural.
- Guessed: nothing numeric. S_11, torsion ±1, wild
  ramification at 3, and PARI feasibility are labelled
  deduction/suggestion/assessment in place. Prose t=6 data
  (unit Selmer 3, point counts, h_K=1) treated as unverified
  throughout, and prose point counts do not match computed
  counts under X^2=f_6 — flagged in §7.
- Rule that would help: field-data briefs should state the
  exact output fields wanted (disc/index/basis/signature/
  ramified/norms/threshold) as a checklist — this brief did,
  and it worked; keep that. Add: state which sibling draft is
  the format template (wall1_c7_field_data.md here, found by
  grep) to save the search.
