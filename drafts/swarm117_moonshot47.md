# swarm117 lane110 moonshot47 — Supersingular reduction + Brandt / isogeny graph for the missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test scripts `/tmp/m47_test.py`, `/tmp/m47c.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
and `drafts/swarm117_moonshot*.md` on disk for
`supersingular|brandt|isogeny graph|p-rank|hasse.?witt|cartier.?manin`:
exactly one hit, `drafts/theories/t04.md:35-37`
("Hasse-Witt nilpotency" as a p-adic-analysis ingredient for
Coleman-type disks — no supersingular locus, no Brandt
matrices, no isogeny graph, no p-rank computation). Nearest
neighbours, distinct mechanisms: Coleman/Chabauty lanes
(p-adic disks on `C_t` itself, characteristic 0), Mumford
sieve primes (reduction of divisor classes mod p, ordinary
primes, no endomorphism algebra), theta/Kummer embedding
(moonshot38 — level-2 Heisenberg representation of `J[2]`,
characteristic 0). None proposes hunting a prime where
`J_t mod p` is supersingular and walking its isogeny graph.

## The moonshot

Hard slices are span-gap-1: t12 6/7, t17 4/5, t18 10/11,
C19 (t=19) 5/6, where `C_t : X^2 = f_t(y) = 4R_{2t}(y) - 3
= 1 + 4y + ... + 4y^{2t-1}`, genus `g = t-1` (so g = 11, 16,
17, 18). Hope: find a prime `p` of good reduction where the
Jacobian `J_t mod p` is **supersingular** (p-rank 0, all
Newton slopes 1/2). Then `End^0(J_{Fpbar})` is a matrix
algebra over a quaternion algebra, `J_t mod p` is a vertex of
the finite supersingular isogeny graph of principally
polarized abelian g-folds, and Brandt matrices / graph walks
supply a large supply of extra endomorphisms and isogenous
abelian varieties. Use that extra symmetry — unavailable in
characteristic 0, where `End(J_t)` is expected to be just
`Z` plus the hyperelliptic involution — to manufacture one
more relation among the orbit divisors, i.e. a class hitting
the missing Selmer functional (`c5+c6=1` at C19), or an extra
functional cutting the Selmer kernel down to the known span.

First gate, and the cheap test: a supersingular prime must
have p-rank 0. p-rank is computable exactly from the
Cartier–Manin (Hasse–Witt) matrix
`A_ij = [y^{pi-j}] f_t^{(p-1)/2} mod p`, `1 <= i,j <= g`:
ordinary iff `det A != 0`, and p-rank = stable rank
`rank(A^g)` (entries lie in `Fp`, so the Frobenius twists in
the Cartier iteration are trivial). If no small prime is
anywhere near p-rank 0, and the expected density of such
primes is negligible, the moonshot dies at the gate.

## Cheap test (exact arithmetic, EXIT:0)

Sanity check of the implementation on `y^2 = x^3 + x` (g=1,
supersingular iff `p = 3 mod 4`): `A_11 = 2, 0, 0, 7` at
`p = 5, 7, 11, 13` — correct. Separability of `f_19 mod p`
(good reduction) verified by `gcd(f, f')` degree 0 at
`p = 3,5,7,11,13,17,19,23,29,31` (sympy `GF(p)`).

p-ranks of the four hard slices, all odd primes `p <= 300`
(61 primes each):

| t | g | ordinary | non-ordinary (p, p-rank) | min p-rank |
|---|---|---|---|---|
| 12 | 11 | 57/61 | (3,1) (5,7) (7,7) (13,9) | 1 |
| 17 | 16 | 53/61 | (3,2) (5,9) (7,10) (11,9) (13,11) (17,8) (19,10) (251,15) | 2 |
| 18 | 17 | 53/61 | (3,1) (5,9) (7,10) (11,12) (13,14) (19,13) (23,15) (47,16) | 1 |
| 19 | 18 | 52/61 | (3,3) (5,12) (7,11) (11,14) (13,15) (17,16) (19,9) (23,15) (29,17) | 3 |

Extended at t=19 to `p <= 1000` (167 odd primes): 158
ordinary, non-ordinary list **identical** to the `p <= 300`
list — no new non-ordinary prime in `(300, 1000]`, and no
p-rank-0 prime anywhere. The low p-ranks are confined to
tiny primes (special structure of `f_t` mod small p, e.g.
`4 = 1 mod 3`); even there p-rank only drops to 1–3, never 0,
and it climbs back to `g-1`/`g` immediately.

## Why this kills it (three independent reasons)

1. **No supersingular prime exists to find.** The p-rank-0
   locus in `A_g` has codimension `g(g+1)/2` (Ekedahl); at
   g=18 that is 171, against `dim M_g = 51`. For a fixed
   curve without CM-type special structure the expected
   density of p-rank-0 primes is of order
   `p^{-g(g+1)/2}`-negligible — the search is not "hard", it
   is empty in expectation, and the computation confirms the
   trend: beyond p=29, `C_19` is ordinary at every prime
   tested to 1000. (Contrast g=1, where codimension 1 and
   supersingular primes have density 1/2 — the classical
   Brandt setting. The mechanism is a low-genus phenomenon.)
2. **Even a supersingular prime would not lift.** Brandt
   walks and the extra endomorphisms live over `Fpbar`.
   The missing generator is a characteristic-0 Selmer class
   with prescribed F2 coordinates; an isogeny mod p has no
   characteristic-0 preimage to read coordinates from
   (Serre–Tate: lifts of supersingular abelian varieties are
   obstructed/non-canonical, and the lift would not be
   `J_t` with its orbit divisors anyway). Reduction mod p of
   divisor classes is already what the Mumford sieve uses;
   supersingularity adds endomorphisms of the *target*, not
   new elements of the *source*.
3. **Scale.** In dimension g=18 the supersingular locus has
   mass growing like `p^{g(g+1)/2}`-scale; the Brandt matrix
   (vertices = supersingular ppav classes) is astronomically
   larger than any box already ruled infeasible in this
   project. There is no small graph to walk.

```
RESULT supersingular_brandt t19_primes_le_1000=167 ordinary=158 nonordinary=9 min_prank=3 prank0=0 hard_slices_prank0_le_300=0 verdict=KILLED
EXIT:0
```

## Friction footer

- Friction: first test script used naive polynomial
  multiplication and backgrounded past the yield window; a
  sympy `discriminant` of the degree-37 `f_19` then timed
  out at 100s (EXIT:124). Fixes that worked: truncate
  convolutions to the `p*g` coefficients the Cartier–Manin
  matrix actually reads (numpy `convolve` mod p, whole sweep
  ~1s), and replace discriminant factorisation with
  `gcd(f,f') mod p` for the good-reduction gate. Rule: for
  Hasse–Witt-type tests, truncate to the read window before
  exponentiating; never ask sympy for a degree-37
  discriminant as a "cheap" check.
- Friction: `rank(A)` is not the p-rank (it is only an upper
  bound; p-rank is the stable rank `rank(A^g)`). First pass
  reported min rank 7 at t=19; corrected p-rank min is 3.
  Rule: state which rank a Hasse–Witt computation returns
  before quoting it — ordinary (`det A != 0`) is the only
  conclusion `rank(A)` alone licenses at the top end.
- Friction: none else; novelty grep near-clean (one
  unrelated Hasse-Witt mention in theories/t04), write
  confined to this file, no Lean/GHA/git.
