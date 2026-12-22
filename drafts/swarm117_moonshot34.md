# swarm117 lane97 moonshot34 — Free probability / asymptotic freeness of Frobenius operators across primes

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m34_test.py`). **A killed moonshot is not progress:**
H2 OPEN, C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0,
closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/`, `drafts/swarm117_moonshot*.md`,
`drafts/swarm116_moonshot_ledger.md` for `free probability`,
`semicircle`, `Wigner`, `Voiculescu`, `free cumulant`,
`asymptotic freeness`, `Katz–Sarnak`, `Sato–Tate`.
Zero hits for the free-probability mechanism. Nearest neighbours,
distinct: theories2 t21 uses Sato–Tate/Chebotarev heuristics for the
*single-prime* `USp(2g)` Frobenius distribution to select sieve
primes (no operator algebra, no joint distribution across primes);
moonshot1 is square-sieve character sums; B27 is a class-group
Cayley expander for `delta_class`. This lane is none of those: it is
the *joint* `*`-distribution of Frobenius operators at distinct
primes and free-probabilistic limit laws for their sums.

## The moonshot

`C_t : X^2 = f_t(y) = 4R_{2t}(y) - 3`, `deg f_t = 2t-1`, genus
`g = t-1` (so `g = 18` at the hard slice `t = 19`). Hope: view the
normalised Frobenius operators `U_p = Frob_p / sqrt(p)` on
`H^1(C_t)` (unitary after Weil, eigenvalues `u_i`, `|u_i| = 1`) as a
family of operators in a noncommutative probability space with trace
`tau = Tr / (2g)`. If the `U_p` for distinct `p` were asymptotically
free (Voiculescu) as `g -> infinity` — the operator-algebraic
analogue of independence — then free moment–cumulant calculus would
give the spectral distribution of sums
`S = sum_p w_p (U_p + U_p^{-1})` for free (free CLT: semicircular
limit after scaling), hence a spectral projector / explicit-formula
bound with no GRH input, in principle strong enough to force the
missing Selmer span bit (`c5+c6=1` at C19) or pay `delta_class`.

## Cheap test (run here, python3, <1s)

Exact point counts `#C_t(F_p)` and `#C_t(F_{p^2})` for `t = 3..19`,
`p = 5, 7, 11` (brute force; `GF(p^2)` by a nonsquare quadratic
extension; one point at infinity since `deg f_t` is odd). From
`s_k = sum_i alpha_i^k = p^k + 1 - #C_t(F_{p^k})`, normalised moments
`mu_k = s_k / (2g p^{k/2}) = (1/2g) sum_i u_i^k`. Self-adjoint part
`U_p + U_p^{-1}` has eigenvalues `2 cos(theta_i)` and second moment
`m_2 = 2 + 2 mu_2` exactly.

Results at the hard slice `t = 19, g = 18`:

| p | #C(F_p) | s_1 | mu_1 | #C(F_{p^2}) | s_2 | mu_2 | m_2 = 2+2mu_2 |
|---|---------|-----|------|-------------|-----|------|---------------|
| 5 | 7 | -1 | -0.0124 | 35 | -9 | -0.0500 | 1.900 |
| 7 | 10 | -2 | -0.0210 | 52 | -2 | -0.0079 | 1.984 |
| 11 | 14 | -2 | -0.0168 | 118 | 4 | 0.0101 | 2.020 |

Across all `t = 3..19`, `p = 5,7,11`: `mu_2` is systematically
negative at small `t` (down to `-0.286` at `t=3, p=7`) and only
approaches `0` as `t` grows; `m_2` approaches `2`, not `1`.

Toy mixed-moment check (exact, 2x2): `A = diag(e^{i*0.7}, e^{-i*0.7})`,
`B_1 = A`, `B_2 = U A U^T` for a rotation `U` through `0.9`. Then
`Tr A = Tr B_1 = Tr B_2 = 1.5297` (identical individual spectra) but
`Tr(A B_1) = 0.3399` while `Tr(A B_2) = 1.3586`.

## Why killed

1. **Wrong limit law unless it collapses to Sato–Tate.** The Weil
   pairing forces eigenvalues in pairs `u, u^{-1} = conj(u)`, so
   `U_p + U_p^{-1}` has `m_2 -> 2` (arcsine law of `2cos theta`,
   confirmed numerically above), not the semicircular `m_2 = 1` of a
   free self-adjoint variable. Repairing the model means replacing
   free Haar unitaries by `USp(2g)`-distributed Frobenius — exactly
   the Sato–Tate/Chebotarev input of theories2 t21. No new content.
2. **Freeness is the missing input, assumed.** Free probability needs
   the *joint* `*`-distribution: mixed moments `tau(U_p U_q)`,
   `tau(U_p U_q U_r)`, … The toy shows these are not determined by
   the individual Frobenius spectra / point counts (`0.3399` vs
   `1.3586` with identical spectra). Arithmetically, joint moments
   are joint Chebotarev data in the compositum of the relevant
   extensions — i.e. the ℓ-adic Galois image and effective
   Chebotarev, whose GRH-strength form is precisely what
   `delta_class` is waiting on. Assuming asymptotic freeness begs
   the question; proving it is at least as hard as the GRH input it
   was meant to replace.
3. **No asymptotic regime and no exact bit.** Freeness is a
   `g -> infinity` / many-primes limit theorem. Here `g <= 18` on
   the hard slices and the spectral tail already closes `t >= 23`
   unconditionally, so there is no large-`g` regime left to exploit;
   finite-`g` deviation is visible in the table (`mu_2 = -0.05` at
   `t=19, p=5`, i.e. ~5% off the limit). The target is an exact
   `F_2`-linear bit (`c5+c6=1`) in a Selmer span, and a real spectral
   measure approximated to `O(1/g)` cannot certify it. There is also
   no map from Frobenius spectral distribution to the Selmer span
   vector: the projector the moonshot needs does not exist in the
   free-probability formalism.

Verdict: **KILLED** — either the free model is wrong (pairing /
arcsine vs semicircle) or it is Sato–Tate restated, and in both cases
the joint-distribution input it needs is the GRH-strength arithmetic
already owed. Do not revisit without a finite-`g` theorem producing
an exact `F_2` Selmer bit from joint Frobenius moments — none is
known to this lane. Nothing here moves H2: span, saturation, Coleman
and `delta_class` are exactly as before.

## Friction footer

- Friction: first candidate (tropical/Berkovich) was already
  theories2 N07 and second (Ihara-zeta/Ramanujan class-group Cayley
  graph) collided with B27's class-group expander — both caught only
  by grepping beyond the moonshot files into `drafts/theories2/` and
  reading moonshot6's novelty section, which names B27. Rule that
  would speed this: keep a one-line-per-theory index of B1–B50 +
  theories/theories2 in the swarm brief itself, so novelty checks do
  not depend on rediscovering neighbours by grep.
- Friction: a Picard–Fuchs/differential-Galois variant was tested
  first and abandoned: series-coefficient guessing via SVD is
  ill-conditioned (no singular-value cliff at any order/degree), so
  it could not give a clean live/killed verdict cheaply. Exact
  point-count moments gave a decisive test in <1s instead.
- No Lean/GHA/git run; only this file written in the repo.
