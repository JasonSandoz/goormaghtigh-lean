# Branch A t=8,9 field data: K = Q[z]/(g16), Q[z]/(g18)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean run, no git status, no heavy CAS; light Python +
SymPy only, reproducible script in §8. Uncommitted (Jason:
leave uncommitted until the two walls finish; never-stop rule).
Format template: `drafts/branchA_t6_field_data.md`.
Claim discipline per agents.md: computed facts labelled computed;
no class number, Selmer dimension, or rank is claimed anywhere
in this file. Feasibility and slack statements are labelled
assessment/prior, not results.

## 0. Which curves, which polynomials (verified from repo)

Branch A is the post-tail slice `y % 12 = 0`, `y > 2000`,
`6 <= t <= 21` (t=22 eliminated); t=8 (n=16, genus 7) and
t=9 (n=18, genus 8) are its next composite curves after t=6,
both with no rank/Selmer/class data in repo
(`drafts/branchA_landscape.md:173-174`; R3 leaf H2 in
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:43`).

Descent polynomial from repo convention `g2t`
(`ct_uniform_unit_selmer.lean:23-25`):

    g2t t z = z^(2t-1) + 4 * sum_{i=0}^{2t-2} z^i

    t=8: g16(z) = z^15 + 4*(z^14 + ... + z + 1), degree 15
    t=9: g18(z) = z^17 + 4*(z^16 + ... + z + 1), degree 17

Coefficients [1,4,...,4] (16 resp. 18 entries). Curve model
X = 2x+1, X^2 = f_t(y) = 4*R_{2t}(y) - 3, and computed
`y^(2t-1) * g_{2t}(1/y) = f_t(y)` at both t, so
K = Q[z]/(g_{2t}) is the descent (root) field, same shape as
Branch B. disc(f_t) = disc(g_{2t}) exactly at both t
(computed, §2), no 2-power discrepancy.

Headline contrast, stated up front: **t=8 looks like a Branch B
field** (3 unramified, index a power of 2, odd disc primes all
exponent 1) despite `3 | y` on Branch A; **t=9 looks like t=6**
(3 heavily ramified, v3(d_K)=16) but with index a power of 2,
so Dedekind still applies at 3 (§5). The local-condition
difficulty therefore differs sharply between the two curves.

## 1. Irreducibility (computed)

Both: SymPy `Poly(g, z, domain='ZZ').is_irreducible` = True;
`factor_list` over Q returns the single factor g.

- t=8: g16 mod 5, mod 7, and mod 23 are each irreducible of
  degree 15 over F_p (computed factor types [(15,1)]). Any one
  proves irreducibility over Q; cheapest Lean-checkable
  certificate route. Newton polygon at 2 is the single segment
  (0,2)-(15,0), slope -2/15, gcd(2,15)=1: irreducible over Q_2,
  2 totally ramified in K (e=15, f=1). Galois deduction
  (standard theorem, not computed): 15-cycle (mod 5) +
  transposition (tame e=2 at 107, §5) gives S_15, so no
  nontrivial subfields despite degree 15 composite and t=2^3.
  Confirm by PARI `polgalois` only if needed; S_15 would kill
  subfield/quotient-field shortcuts (curve quotient checks per
  `drafts/branchA_landscape.md:173` are a separate question).
- t=9: g18 mod 5 is irreducible of degree 17 (computed).
  Newton polygon (0,2)-(17,0), slope -2/17, gcd=1: irreducible
  over Q_2, 2 totally ramified (e=17, f=1). Degree 17 prime,
  so no nontrivial subfields regardless; 17-cycle +
  transposition (tame e=2 at 71 etc., §5) gives S_17 by the
  same standard deduction, not computed.

Coefficient 2-adic valuations both: v2 = 2 for degrees
0..2t-2, v2 = 0 at top degree (computed).

## 2. Discriminants (computed, exact, fully factored)

    t=8: disc(g16) = -1359849575221371241624401608704
                   = -2^28 * 107 * 6357811 * 7446626992967
    t=9: disc(g18) = 289118672692515123555858537265496064
                   = 2^32 * 3^16 * 71 * 131 * 9311 * 32939
                     * 548201

t=8: 31 digits, negative (signature (1,7), §4: sign = (-1)^7).
Only four distinct rational primes; odd exponents all 1, and
**3 does not divide disc(g16)** — 3 is unramified at t=8,
unlike t=6 (v3=11) and t=9. Factorisation complete, no
unfactored cofactor; 7446626992967 prime (SymPy factorint).

t=9: 36 digits, positive (signature (1,8): sign = (-1)^8).
Seven distinct rational primes; odd primes other than 3 all
exponent 1, but v3(disc g18) = 16. Factorisation complete.
Pattern (observation, not theorem): 3 | disc(g_{2t}) exactly
when 3 | t in the computed set t=6,7,8,9,13,19 — consistent
with g_{2t} mod 3 having repeated factors iff 3 | t; do not
cite as proved.

## 3. Integral bases, indices, field discriminants (computed, SymPy)

SymPy Round-Two maximal order (`integral_basis()`) returns the
clean half-power pattern at both t (power-basis coordinates):

    t=8: 1, z, ..., z^7, z^8/2, z^9/2, ..., z^14/2
         index [O_K : Z[z]] = 128 = 2^7
         d_K = disc(g16) / 128^2
             = -82998631300132522071801856
             = -2^14 * 107 * 6357811 * 7446626992967
    t=9: 1, z, ..., z^8, z^9/2, z^10/2, ..., z^16/2
         index [O_K : Z[z]] = 256 = 2^8
         d_K = disc(g18) / 256^2
             = 4411600840645067192929970356224
             = 2^16 * 3^16 * 71 * 131 * 9311 * 32939 * 548201

Basis determinants 1/128 resp. 1/256 (computed exact). Index
is a power of 2 at both t — cleaner than t=6 (index 96, the
factor 3 there came from the maximal order at 3). In
particular 3 ∤ index at t=9, so Dedekind applies at 3 despite
v3(d_K)=16 (§5), and every odd ramified prime at both t has
v_p(d_K)=1 except 3 at t=9.

Sizes (float estimates from exact d_K, labelled estimate):
t=8: |d_K| ≈ 8.30e25, log10 ≈ 25.92, root disc ≈ 53.4,
Minkowski bound ≈ 1.5e8, Bach 12(ln|d_K|)^2 ≈ 4.3e4.
t=9: |d_K| ≈ 4.41e30, log10 ≈ 30.65, root disc ≈ 63.5,
Minkowski ≈ 6.2e9, Bach ≈ 6.0e4.
For scale: C7 |d_K| ≈ 2.1e21 certified in 3.8s, C13
|d_K| ≈ 5.1e45 bnfinit trivial in 1.1s (STATUS). Assessment:
bnfinit at t=8/9 should be routine; bnfcertify is the open
cost (Minkowski bounds 1e8/1e9 are not the route; quotient
certify variant per wall assembly plan). No class number is
claimed here for either field.

Caveat: bases/indices/d_K rest on SymPy maximal order; PARI
`nfinit` confirmation is step 1 in §7 (SymPy/PARI agreed at
C7/C13).

## 4. Signatures, unit ranks (computed)

- Both: exactly 1 real root (`count_roots(-oo,oo)` = 1),
  isolating interval (-4,-3): g16(-4) = -214748364,
  g18(-4) = -3435973836, g(-3) = 1 at both t (computed).
  g16'(-3) = 3587227, g18'(-3) = 32285041, so real roots
  ≈ -3 - 2.8e-7 resp. -3 - 3.1e-8 (one Newton step from -3,
  labelled approximation); near-root at -3 pattern persists.
- t=8: signature (1,7), unit rank 7. t=9: signature (1,8),
  unit rank 8. Unit rank = genus at both, as at t=6 and
  Branch B. Ambient unit space mod squares dim = r1+r2 = 8
  resp. 9 before local cuts (reconstruction formula,
  `drafts/wall1_fake_selmer_reconstruction.md`; normalisation
  still to pin, §7).
- Torsion units ±1 expected at both (one real embedding, odd
  degree). Label: deduction, PARI `bnf.tu` to confirm.

## 5. Ramification and decomposition (computed + deduction)

Ramified primes are exactly the prime divisors of d_K
(given §3 bases):

    t=8: {2, 107, 6357811, 7446626992967}
    t=9: {2, 3, 71, 131, 9311, 32939, 548201}

Both: 2 totally ramified (e,f) = (15,1) resp. (17,1), Newton
polygon §1. Note 2 | index at both, Dedekind does not apply
at 2; total ramification is the Newton deduction, not mod-2
factorisation (g mod 2 = z^(2t-1), power-basis shadow only).

Odd primes with v_p(d_K)=1: p ∤ index, Dedekind applies,
exactly one prime above p has (e,f)=(2,1), rest unramified.
Computed mod-p factor degrees (squared factor = the e=2 one):

    t=8: 107:      (2,1),(1,1),(1,1),(1,11)
         6357811:  (2,1),(1,1),(1,4),(1,8)
         7446626992967: v=1, so (2,1) + unramified rest;
           mod-p degrees not computed (p > 1e7 script cutoff)
    t=9: 71:     (2,1),(1,2),(1,6),(1,7)
         131:    (2,1),(1,1),(1,2),(1,3),(1,4),(1,5)
         9311:   (2,1),(1,1),(1,4),(1,10)
         32939:  (2,1),(1,15)
         548201: (2,1),(1,1),(1,3),(1,11)

- t=8 at 3: unramified, g16 mod 3 factor degrees
  [1,2,2,2,4,4] (computed, all multiplicity 1). Local
  conditions at 3 have the Branch B shape (3 unramified)
  even though Branch A solutions have 3 | y; the norm-3
  anchor -1-z (§6) is supported above 3 with e=1 primes.
  This is materially easier than t=6/t=9 at 3.
- t=9 at 3: g18 mod 3 = (z-1)^8 (z+1)^9 (computed) and
  3 ∤ index (§3), so Dedekind applies directly: decomposition
  is (e,f) = (8,1), (9,1), two primes above 3, both residue
  degree 1. Check: v3(d_K)=16 = (8-1)+(9-1) + wild correction
  0 — tame formula already accounts for it since 3 ∤ 8 and
  the e=9 prime contributes different exponent 8 = e-1 only
  if tame, which e divisible by 3 is not; the equality
  7+8=15 ≠ 16 means different exponent at the e=9 prime is
  9, i.e. wild correction +1. Labelled deduction from
  computed v3 and Dedekind types; PARI `idealprimedec(nf,3)`
  to confirm. Either way the decomposition type is settled
  by Dedekind, unlike t=6 where 3 | index blocked it.
- Unramified factor types computed (Frobenius/local sanity):
  t=8: mod 5 [15], 7 [15], 11 [7,8], 13 [2,6,7], 17 [3,12],
  19 [1,1,2,3,8], 23 [15], 29 [1,5,9], 31 [1,14].
  t=9: mod 5 [17], 7 [4,4,9], 11 [1,2,3,11], 13 [1,16],
  17 [1,4,4,4,4], 19 [2,15], 23 [1,1,1,2,12],
  29 [1,4,6,6], 31 [5,6,6].

## 6. Norms and anchor elements (computed)

N(c - z) = g_{2t}(c) for integer c (monic, odd degree),
evaluations computed:

    both t: N(z) = -4, N(-z) = 4 (D0 anchor delta(D0) = -z;
            -z not a unit, (z) supported above 2 only),
            N(-1-z) = 3, N(1+z) = -3, N(-3-z) = 1
            (explicit norm-1 unit, all t)
    t=8: N(1-z) = 61; g16(1)=61, g16(0)=4, g16(-1)=3,
         g16(-3)=1, g16(-2)=10924, g16(2)=163836
    t=9: N(1-z) = 69 = 3*23; g18(1)=69, g18(0)=4,
         g18(-1)=3, g18(-3)=1, g18(-2)=43692,
         g18(2)=655356

- Norm-3 anchor: at t=8, -1-z is supported above unramified
  3 (e=1 primes, §5); at t=9 above ramified 3 with primes of
  e=8,9, so its valuations there are part of the S-unit
  bookkeeping with no Branch B template, as at t=6.
- Universal half-integer unit v_t from
  `ct_uniform_unit_selmer.lean:14-19` applies at t=8,9 as at
  every t>=2 (repo-proved identity); unit Selmer bound
  dim <= t-2 = 6 resp. 7 from that file's header claim — in
  both cases exactly 1 above the Exact-3 threshold (§7).

## 7. Exact-3 thresholds, slack prior, pipeline applicability

Genus/threshold: t=8 genus 7, Exact-3 needs dim Sel^(2) <=
t-3 = **5**; t=9 genus 8, needs <= **6** (given #C(F_2)=3).
Point counts computed (affine X^2=f_t(y) + infinity):
t=8: p=2:3, 3:6, 5:5, 7:9, 11:13, 13:19, 17:3.
t=9: p=2:3, 3:5, 5:7, 7:13, 11:16, 13:18, 17:20.
Mod-2 count 3 at both matches the uniform lemma.

Slack prior (assessment, no Selmer data exists for either):
ambient unit dim 8 resp. 9 (§4) must be cut by local
conditions to <=5 resp. <=6 even before Cl_{K,S}[2]/Sha[2]
contributions — i.e. at least 3 independent local cuts at
both t, and the repo unit bound t-2 (6 resp. 7) sits exactly
1 above threshold at both. Compare: t=6 prose unit dim 3 =
threshold exactly (zero slack, unverified); Branch B slack
ker<=7/10 was against fake dims 3/6 far below threshold.
Prior for t=8/9 is therefore intermediate: Exact-3 is
plausible iff fake/unit dim lands at threshold-1 or below,
leaving >=1 slack for ker psi; if fake dim = t-2 bound is
sharp, zero slack and Sha[2]/4-descent territory as feared
at t=6. First job is recomputing fake dim from matrices;
nothing here estimates it. Cohen-Lenstra-style prior on
Cl[2] is not invoked (heuristic, agents.md claim discipline).

Pipeline applicability vs Branch B C7/C13/C19 and t=6:

- Field data: t=8 EASIER than C7 in shape (4 ramified primes,
  3 unramified, index 2^7, clean basis) though |d_K| larger
  (8.3e25 vs 2.1e21); t=9 harder at 3 but Dedekind settles
  the decomposition, 7 ramified primes, |d_K| 4.4e30.
- Class group: unknown at both; if h_K=1 or Cl[2]=0 certifies,
  ker obstruction vanishes and difficulty is purely
  S-unit/local matrices + threshold slack. bnfinit routine
  (assessment); bnfcertify cost is the gate, quotient variant
  first per wall assembly plan.
- Local conditions: t=8 Branch-B-shaped everywhere (S =
  primes above {2,107,6357811,7446626992967} plus 3 by
  normalisation choice); t=9 needs v=3 local matrix above
  e=8,9 primes, no template, as at t=6.
- Coleman/Exact-3 bridge: same shape, thresholds 5/6; Wall 2
  certificate design is t-generic.
- Composite t: t=8 quotient/automorphism + cyclotomic-cut
  scoping recommended before Selmer
  (`drafts/branchA_landscape.md:173,190-198`), but descent
  field S_15 deduction (§1) means no subfield shortcut;
  t=9 norm-only Thue is a recorded dead end
  (`dead_end.md:7`, landscape:174) — mixed-beta coupling or
  descent, not norm-only retry. Composite pullback remains
  divisibility only (`dead_end.md:5`).

PARI steps for main agent (serialized, one heavy CAS at a
time; every script ends `quit;`, timeout + tee log per
agents.md trouble log), t=8 first (easier shape):

1. `nfinit(g16)`, `nfinit(g18)`: confirm d_K, index 128/256,
   sign [1,7]/[1,8], bases vs §3.
2. `idealprimedec` at ramified primes; at t=9 p=3 confirm
   (8,1),(9,1) and different exponents.
3. `bnfinit`: clgp, fu (expect 7 resp. 8), tu, reg — label
   GRH/heuristic-conditional in log header.
4. `bnfcertify(bnf)` / quotient variant: record elapsed;
   if Cl[2]=0 certified, ker obstruction gone at that t.
5. Only then S-units (bnfsunit) for S above ramified primes
   (+3 at t=8 by normalisation), norm matrix, D0=-z
   coordinates, local matrices (incl. v=3 at t=9), with
   normalisation declaration (model, ambient, D0 counting,
   S, local conditions) per agents.md.
6. Recompute fake/unit Selmer dim from stacked matrix; check
   against thresholds 5/6 before any Sha[2] decision.

## 8. Reproducible script (SymPy, light, ~17s both t)

```python
import sympy as sp, math
z, y = sp.symbols('z y')
for t in [8, 9]:
    n = 2*t - 1
    g = z**n + 4*sum(z**i for i in range(n))   # g2t
    print(t, sp.Poly(g, z).all_coeffs())
    print(sp.Poly(g, z, domain='ZZ').is_irreducible)
    for p in [2,3,5,7,11,13,17,19,23,29,31]:
        fl = sp.factor_list(g, modulus=p)
        print(p, [(sp.degree(f), e) for f, e in fl[1]])
    d = sp.discriminant(g, z); print(d, sp.factorint(int(d)))
    for p in sorted(sp.factorint(int(d))):
        if 0 < p < 10**7:   # skip factorint sign entry -1
            fl = sp.factor_list(g, modulus=int(p))
            print('ram', p, [(sp.degree(f), e) for f, e in fl[1]])
    print(sp.Poly(g, z).count_roots(-sp.oo, sp.oo))
    K = sp.QQ.algebraic_field(sp.RootOf(g, 0))
    rows = []
    for b in K.integral_basis():
        c = [sp.Rational(str(v)) for v in b.to_list()][::-1]
        rows.append(c + [0]*(n-len(c)))
    idx = abs(1/sp.Matrix(rows).det())
    print('index', idx, 'dK', d/idx**2,
          sp.factorint(int(d/idx**2)))
    for c in [0, 1, -1, -3, -2, 2]:
        print(c, g.subs(z, c))
    f = sp.expand(4*sum(y**i for i in range(2*t)) - 3)
    print(sp.expand(y**n*g.subs(z, 1/y)) == f,
          sp.factorint(int(sp.discriminant(f, y))))
    for p in [2,3,5,7,11,13,17]:
        cnt = sum(1 for yy in range(p) for X in range(p)
                  if (X*X-(4*sum(yy**i for i in range(2*t))-3))
                  % p == 0)
        print(p, cnt+1)
```

Key outputs: t=8 disc -2^28*107*6357811*7446626992967,
index 128, d_K -2^14*107*6357811*7446626992967, 1 real root,
mod 5/7/23 irreducible, counts 3,6,5,9,13,19,3.
t=9 disc 2^32*3^16*71*131*9311*32939*548201, index 256,
d_K 2^16*3^16*71*131*9311*32939*548201, 1 real root,
mod 5 irreducible, mod 3 = (z-1)^8(z+1)^9,
counts 3,5,7,13,16,18,20.

## Friction footer

- Slowed by: first script crashed in factor_list at modulus
  -1 (factorint sign entry) after t=8 basis computation;
  one fix + rerun, ~17s total. Same trap as t=6 draft.
- Guessed: nothing numeric. S_15/S_17, torsion ±1, wild
  correction at t=9 e=9 prime, PARI feasibility, and slack
  prior are labelled deduction/assessment in place. The
  3|disc iff 3|t pattern is labelled observation.
- Rule that would help: computation scripts in drafts should
  filter factorint output to p>0 before mod-p factorisation
  (sign entry -1) — second occurrence (t=6, here); add to
  the field-data script template so the next agent copies
  the fixed version.
