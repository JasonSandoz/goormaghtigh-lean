# swarm117 lane147 moonshot84 — Katz–Sarnak symmetry type / low-lying zeros of the family {J_t}

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
below). **A killed moonshot is not progress:** H2 OPEN, span gap 1
at t17 (4/5), t18 (10/11), C19 (5/6, missing functional
`c5+c6=1`), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grep for `katz.sarnak|symmetry type|low-lying|1-level density|
sato.tate|equidistrib` over `theories-h2.md`, `drafts/theories/`,
`drafts/theories2/` and `drafts/swarm117_moonshot*.md` present:
**0 hits** for the Katz–Sarnak mechanism (only unrelated hits:
Luo–Sarnak zero-free region in theories2/t07, Katz–Rabinoff–
Zureick-Brown in master-theory.md). Not B1–B50, not
theories/theories2, not swarm117 moonshots present (nearest
neighbours are distinct mechanisms: moonshot34 free probability of
Frobenius operators, 50 ℓ²-decoupling for repunit exponential
sums, 6 affine-sieve orbit sieve — none is the symmetry type /
low-lying-zero statistics of the L-function family).

## Idea

`C_t : X^2 = 4R_{2t}(y)-3` (genus `g = t-1`), `J_t = Jac(C_t)`.
Katz–Sarnak: as a family of abelian varieties varies, Frobenius
conjugacy classes equidistribute in a compact symmetry group
(USp(2g) generically), and low-lying zeros of `L(J_t, s)` follow
the corresponding random-matrix ensemble; the 1-level density
then bounds the average analytic rank over the family (Iwaniec–
Luo–Sarnak). Hope, in two strengths:

- **Rank strength:** run 1-level density over the family
  `{J_t : t ≤ 22}` with an explicit test function; if the average
  analytic-rank bound came out below the known span, BSD-flavoured
  bookkeeping would force the missing Selmer class to be
  Tate–Shafarevich / torsion rather than a point, changing what
  cond2/Coleman must kill.
- **Trace strength:** equidistribution of `a_p(C_t)/√p` in
  USp(2g), especially `a_p mod 2` statistics, as a cheap oracle
  for which F2 functional the missing generator satisfies
  (C19: predict `c5+c6` before searching).

## Cheap test (run, inline Python/sympy)

Point counts `#C_t(F_p)` for good primes `p < 200` (good =
`gcd(f, f') = 1 mod p`), `a_p = p+1-#C_t(F_p)`,
`τ_p = a_p/√p`. USp(2g) Haar prediction: `E[τ] = 0`,
`E[τ²] = 1`, regardless of g.

```
t=17 g=16 nprimes=45 bad=[]
 a_p: [(3,-2),(5,1),(7,-2),(11,1),(13,-1),(17,0),(19,-2),(23,-11),
       (29,2),(31,-6),(37,3),(41,3)]
 mean_tau=-0.175 mean_tau2=2.092 (USp pred 0, 1) max|tau|=4.14 bound2g=32
 a_p odd fraction=0.644
 log10|disc f|~82.0
t=18 g=17 nprimes=43 bad=[3,179]
 a_p: [(5,1),(7,-7),(11,-3),(13,-11),(17,-1),(19,-17),(23,-7),
       (29,-4),(31,-3),(37,-37),(41,-8),(43,-3)]
 mean_tau=-1.088 mean_tau2=4.101 (USp pred 0, 1) max|tau|=6.08 bound2g=34
 a_p odd fraction=0.674
 log10|disc f|~88.0
```

The accessible-prime moments are nowhere near the USp prediction
(`E[τ²]` off by 2–4×, mean shifted by a full standard deviation
at t18): at `p < 200` against conductor scale
`log10|disc f| ≈ 82–88`, we are deep in the pre-asymptotic regime
where the ensemble describes nothing about these two curves.

## Why killed (structural, three independent reasons)

1. **No family, no limit.** Katz–Sarnak / 1-level density is an
   asymptotic as family size and conductor → ∞, with error terms
   `O(1/log C)` at best and test-function support restrictions
   (`σ < 1/2`-type) even under GRH. H2 has finitely many curves
   (`t ≤ 22`, hard slices t17/t18/C19): a "family average" over
   ≤20 members with the test above showing 2–4× moment deviation
   at every computable prime cannot bound the analytic rank of
   any single `J_t`, let alone below the known span. The rank
   strength needs the one thing the problem forbids: more curves.
2. **Distribution, not element — and the wrong output type.**
   Even a perfect symmetry-type determination outputs statistics
   of Frobenius classes / zero spacings. H2 needs an explicit
   Mumford pair `(u,v)`, `u | f - v²`, with checkable coordinates
   for cond2/Coleman fusion. No equidistribution statement
   evaluates the missing functional `c5+c6` on a specific class;
   existence of that class is already known from kerDim > span.
   Same existence-vs-certificate wall as moonshots 31/34/36/77.
3. **The trace data is already in the matrices.** `a_p mod 2` is
   the trace of Frobenius on `J_t[2]`; the local conditions at
   good primes that this encodes are already row blocks in the
   computed Selmer matrices. Re-deriving them statistically
   (odd-fraction 0.64–0.67 above, itself not the USp value) adds
   zero independent rows, and says nothing about delta_class:
   class-group generation is not a low-lying-zero output, so GRH
   labels are untouched either way. It is also not formalisable
   in Lean / admissible under LTS constraints on any timescale
   relevant here.

## Verdict

**KILLED.** Do not dispatch. No salvageable fragment: the
point-count table above is a by-product any lane can recompute in
seconds, and neither strength survives contact with a finite,
explicit, certificate-demanding problem. Katz–Sarnak would only
become relevant if H2 were reformulated as a density statement
over `t → ∞`, which is a different theorem from closing R1.H2.

## Friction footer

- Friction: moonshot numbers 60, 63, 65, 73, 76, 78–83 were absent
  from `drafts/` at lane start (presumably in flight in sibling
  lanes), so distinctness could only be checked against files
  present; the 0-hit grep terms above make collision with an
  in-flight lane unlikely but not impossible. Smallest fix
  (repeat of moonshot70/77's): parent ledger lists claimed
  moonshot titles at dispatch time, not only landed files.
- Curve model `X^2 = 4R_{2t}(y)-3`, genus `t-1`, taken from
  `drafts/swarm117_moonshot20.md` and README factorisation; the
  kill does not depend on genus conventions (USp moments are
  g-independent), so no verification slot was spent.
- No other friction: single-file write, test inline (~2.4s), no
  Lean/GHA/git, caps untouched.
