# swarm117 lane144 moonshot81 — Furstenberg–Sárközy / polynomial Szemerédi recurrence

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
below). **A killed moonshot is not progress:** H2 OPEN, span gap 1
at t17 (4/5), t18 (10/11), C19 (5/6), delta_paid=0, closes=0, all
GRH labels whole.

## Distinctness

Grep for `furstenberg|sarkozy|sárközy|szemeredi|szemerédi|
polynomial recurrence|multiple recurrence|bergelson` over
`theories-h2.md`, `drafts/theories/`, `drafts/theories2/` and
`drafts/swarm117_moonshot*.md`: the only hit is the repo name
`erdos-szemeredi-skolem-effective-mordell` in `drafts/theories2/t05.md`
(an effective-Mordell import lead, not ergodic Ramsey theory).
Not B1–B50, not theories/theories2, not swarm117 moonshots present.
Nearest neighbours are distinct mechanisms: moonshot1 square sieve
(character-sum square detection), moonshot57 Freiman–Ruzsa/PFR
(structure of small-doubling sets), moonshot68 Ratner/Margulis
homogeneous dynamics (unipotent-orbit equidistribution), moonshot23
arithmetic dynamics on the repunit orbit. None is density recurrence
in `Z^d`.

## Idea

Furstenberg–Sárközy: a subset of `Z` of positive upper density
contains two distinct elements differing by a perfect square.
Multidimensional polynomial Szemerédi (Furstenberg–Katznelson,
Bergelson–Leibman): a subset of `Z^d` of positive upper Banach
density contains configurations `x, x+P_1(d), ..., x+P_k(d)` for
integer polynomials `P_i` with `P_i(0)=0`, some `d != 0`. Two hoped-for
applications to H2, where `C_t: X^2 = 4 R_{2t}(y) - 3`,
`R_m(y) = 1 + y + ... + y^{m-1}`:

- **Value strength:** apply square-difference recurrence to a set
  built from repunit values `R_{2t}(y)`, hoping a forced square
  difference manufactures / constrains a solution of `C_t`.
- **Box strength:** apply polynomial recurrence in the Mumford
  coefficient lattice `Z^{2g}` to the set of exact survivors
  `(u,v)`, `u` monic of degree `g`, `u | v^2 - f_t`, hoping a forced
  polynomial pattern among survivors yields a new divisor class
  outside the known span (the gap-1 generator at t17/t18/C19).

Both need the same hypothesis: **positive upper (Banach) density**
of the relevant set. That is exactly what the cheap test measures.

## Cheap test (run, inline Python)

(1) Exact Mumford survivors in a coefficient box, small analogue
`t=4` (`f = 4R_8(y)-3`, degree 7, `g=3`; `u` monic cubic, `v` quadratic,
all free coefficients in `[-B,B]`, exact divisibility `u | v^2 - f`):

```
B=1 box=729     survivors=0 density=0.000000
B=2 box=15625   survivors=2 density=0.000128
B=3 box=117649  survivors=4 density=0.000034
B=4 box=531441  survivors=4 density=0.000008
B=5 box=1771561 survivors=4 density=0.000002
```

Survivor count is constant (=4) while the box grows 100-fold:
density decays like `B^{-6}`, i.e. the survivor set has density
zero, not positive. This is structural, not a small-`B` artefact:
exact divisibility imposes `g` independent polynomial equations on
`2g` coefficients, so survivors lie on a proper algebraic subset of
the coefficient lattice — Banach density zero in `Z^{2g}` for any `g`.

(2) Repunit-value density at the hard slices, `y <= 2000`:

```
t=17 square_hits=0 repunit_density~2.327e-106 log10=-105.6
t=18 square_hits=0 repunit_density~5.818e-113 log10=-112.2
t=19 square_hits=0 repunit_density~1.454e-119 log10=-118.8
```

(`square_hits` counts `y` with `4R_{2t}(y)-3` a perfect square — a
proxy only, not a proof of absence. The density figure is
`2000 / R_{2t}(2000)`.) The value set `{R_{2t}(y)}` has density
`~ N / N^{2t-1}` in its range: zero by over 100 orders of magnitude
already at `N=2000`, and worsening with `N`.

## Why killed (structural, three independent reasons)

1. **The density hypothesis fails by orders of magnitude, in both
   strengths.** Polynomial recurrence is vacuous for density-zero
   sets — and density zero is the generic situation here: survivors
   are cut out by `g` equations in `Z^{2g}` (test 1), repunit values
   grow like `y^{2t-1}` (test 2). There is no positive-density set
   anywhere in the H2 landscape to feed the theorem: the known span
   is `s-1` vectors in an `F2` kernel, the box survivors are finite
   in each degree, and solutions of `C_t` are finite (genus `>= 2`).
   Enlarging the box does not help; it makes the density smaller.
2. **Asymptotic + ineffective vs finite slices.** Even with positive
   density, Furstenberg–Sárközy / polynomial Szemerédi conclude
   existence of a pattern somewhere, with no bound usable at H2
   scale (quantitative versions give bounds astronomically beyond
   the frozen caps) and no explicit pattern. H2 is already reduced
   to finitely many slices (`t <= 22`, gap 1 at three of them); an
   asymptotic statement as `y, B -> infinity` cannot decide a finite
   slice, and existence-of-pattern is not a Mumford pair `(u,v)`
   with checkable coordinates for cond2/Coleman fusion — the same
   existence-vs-certificate wall as moonshots 31/34/36/77.
3. **The conclusion is the wrong shape even if it fired.** A square
   difference between repunit values, or a polynomial pattern
   `x, x+P(d)` among coefficient vectors, carries no information
   about the `F2` Selmer functional that defines the gap (e.g. C19
   `c5+c6=1`): recurrence patterns are translation-shaped, while the
   survivor predicate `u | v^2 - f_t` and the Selmer pairing are not
   translation-invariant. A pattern among survivors would not imply
   a class outside the known span, and says nothing about
   delta_class, so GRH labels are untouched either way.

## Verdict

**KILLED.** Do not dispatch, and do not re-dispatch as
"density Hales–Jewett", "polynomial van der Waerden", or
"multidimensional Szemerédi on the box" — same density-zero
obstruction (reason 1) and same certificate wall (reason 2).
Revival would require exhibiting a genuinely positive-Banach-density
subset of some `Z^d` whose recurrence patterns provably evaluate the
gap functional; nothing in the current landscape is such a set.

```
RESULT swarm117_moonshot81 theory=furstenberg_sarkozy_polynomial_szemeredi novel=1 survivor_density_B5=2e-6 survivor_count_const=4 repunit_log10_density_t19=-118.8 positive_density=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Friction: distinctness checked only against files present in
  `drafts/` at lane start; sibling moonshot lanes in flight
  (numbers absent from the 1–77 range) could not be checked.
  Smallest fix (repeat of moonshots 70/77): parent ledger lists
  claimed moonshot titles at dispatch time, not only landed files.
- Friction: first test script crashed on an index error
  (`sq[i]` past degree) and the fixed run backgrounded at ~10s;
  results above are from the completed rerun (EXIT:0). Smallest
  fix: moonshot briefs state the inline-test box budget
  (`B<=4` here would have sufficed — density already `8e-6`).
- No other friction: single-file write, test inline, no
  Lean/GHA/git, caps untouched.
