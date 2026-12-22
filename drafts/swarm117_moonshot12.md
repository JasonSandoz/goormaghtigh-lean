# swarm117 lane57 moonshot12 — Gröbner / XL linearization (F4/F5) on the Mumford MQ system

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp/m12_test2.py`). **A killed moonshot is not progress:**
H2 OPEN, C19 span 5/6 missing `c5+c6=1`, delta_paid=0, closes=0,
all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
theories2/t01's N01–N25), and `drafts/swarm117_moonshot{1..10,13}.md`
(square sieve, stochastic local search, determinant method, Vieta
jumping, closed-point/Wagner assembly, affine sieve, CDCL/SMT,
Coppersmith, NFS index calculus, Mason–Stothers, quantum
Grover/Hallgren; moonshot11 not on disk at writing) for:
`Gröbner`, `Groebner`, `XL linearization`, `Macaulay`,
`resultant elimination`, `F4/F5`. **Zero hits.** Adjacent but
distinct: moonshot7 hands the same existential system to a CDCL
solver (clause learning over bit-blasted circuits); this lane is
pure algebra — Macaulay-matrix linearization / F4/F5 over a finite
field, the standard MQ-cryptanalysis toolkit, no bits, no clauses.
LLL/BKZ (theories t11) and Coppersmith (moonshot8) are lattice
methods on different systems.

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3 = 1 + 4y + … + 4y³⁷`, genus 18.
A closing generator is monic Mumford `u` (deg `m`, coeffs in a box,
say `m=14`, `c_i ∈ [−3,3]`, box `7¹⁴ ≈ 6.8×10¹¹`) with
`u | v² − f`. Encode existentially as a multivariate quadratic (MQ)
system over `F_p` (large prime, or several and CRT):

  `v² − f = u·q`,  deg `q = 37 − m`,

38 quadratic coefficient equations in 52 unknowns
(`c`:14, `v`:14, `q`:24), plus 14 box equations
`∏_{a=−3}^{3}(c_i − a) = 0` of degree 7. Moonshot: solve by
Gröbner basis (F4/F5) or XL linearization instead of enumerating
the box — MQ systems with this few equations are routinely broken
in cryptanalysis when overdetermined, and F4 linear algebra over
`F_p` is exactly the kind of dense-but-structured computation that
parallelises. If the basis computation reaches the box equations'
consequences at feasible Macaulay degree, it either produces a
generator or proves the box empty, at cost unrelated to `7¹⁴`.

## Cheap test (run here, python3, EXIT:0 for parts 1–2)

1. **The system is underdetermined where it matters.** Without box
   equations: 38 quadrics in 52 unknowns — positive-dimensional,
   `F_p`-solutions abundant (Hilbert series
   `(1−z²)³⁸/(1−z)⁵²` has all-positive coefficients; heuristically
   ~half of all monic `u mod p` admit a `v`). All the selectivity
   lives in the 14 degree-7 box equations, i.e. in the highest-degree,
   sparsest part of the system — the opposite of the overdetermined
   MQ regime F4/XL exploits. Eliminating `q` first is worse:
   remainder equations `r_i(c,v)=0` have degree up to ~15 in `c`.

2. **Semi-regular solving degree is 123; Macaulay matrices explode
   long before.** For the full system (38 quadrics + 14 septics,
   52 vars), the semi-regular Hilbert series
   `(1−z²)³⁸(1−z⁷)¹⁴/(1−z)⁵²` first goes non-positive at degree
   **D=123** (exact integer series computation in-test;
   coefficients still `2.9×10¹⁰` at degree 10, `3.4×10¹⁵` at 20).
   Macaulay column counts `C(52+d, d)`: d=4: 367,290; d=6:
   40,475,358; d=8: 2,558,620,845; d=10: 107,518,933,731.
   Even degree-8 linear algebra is billions of columns over `F_p`
   for a system whose semi-regular model says nothing closes until
   degree ~123. Bézout bound `2³⁸·7¹⁴ ≈ 1.9×10²³`; the actual
   solution count over the algebraic closure is ~`7¹⁴` values of
   `c` each with finitely many `v` — the basis must in effect
   separate ~10¹² box points, which is enumeration wearing a
   Macaulay costume. (Semi-regularity is a heuristic, but the gap
   to feasibility is ~100 degrees, not a constant factor; the
   structure — selectivity only in degree-7 equations in 14 of 52
   variables — is precisely what makes the heuristic pessimistic
   here, not optimistic.)

3. **Small analogue confirms the scaling direction.** Exact
   grevlex Gröbner over `GF(101)` (sympy 1.12) for the scaled-down
   system `t=4, m=2, c_i ∈ [−2,2]` (10 vars, 8 quadrics + 2 quintic
   box equations): basis length 97, max degree 4, **77.2 s**. The
   `m=3` analogue had not finished when the test was stopped
   (killed by author after the `m=2` datum + parts 1–2 already
   decided the verdict; no `m=3` timing claimed). Sympy is a weak
   engine versus F4/F5 implementations (msolve/Magma-class), so
   this is a scaling witness, not the kill itself — the kill is
   parts 1–2, which are engine-independent.

## Verdict: KILLED

- F4/F5/XL wins on overdetermined MQ; this system is
  underdetermined in its quadrics and selective only through
  degree-7 box equations in a minority of variables. Semi-regular
  solving degree 123 and Macaulay columns past 10⁹ by degree 8 put
  it orders of magnitude beyond any feasible linear algebra, and
  the ~`7¹⁴`-point solution set means no basis can shortcut the
  box — it must separate essentially every box point.
- Same moral as moonshot7 (CDCL) from the algebra side: the
  existential encoding has no exploitable intermediate structure;
  generic solvers, Boolean or algebraic, degenerate to enumeration
  with overhead. The banked norm-screen enumeration remains the
  producer mechanism; do not staff Gröbner/XL, do not install
  msolve for this.
- Revival condition (only one): a reformulation that is genuinely
  overdetermined at low degree — e.g. fixing most of `c` by an
  independent argument so remaining unknowns ≪ equations — at
  which point it is a different (much smaller) system and should
  be re-priced then, not staffed now.

## Friction footer

- Friction: moonshots 8–10 and 13 landed while this lane ran
  (11 still absent); novelty had to be re-checked against them
  mid-lane. Rule for swarm briefs: name the sibling lanes'
  mechanisms in the brief, or accept a re-grep before writing.
- Friction: first Hilbert-series script crashed (`StopIteration`,
  D>30 assumed) — the "cheap test" needed a second run with
  N=200. Rule: size series bounds generously first; exact-integer
  HS to degree 200 is still milliseconds.
- Friction: sympy Gröbner at `m=2` took 77 s and `m=3` did not
  finish in the lane budget; killed the process rather than wait.
  Rule: cap analogue experiments with an explicit timeout in the
  script and report the cap, so a slow engine cannot eat the lane.
- No Lean/GHA/git touched; only this file written in-repo.
