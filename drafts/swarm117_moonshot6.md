# swarm117 lane39 moonshot6 — Affine sieve / expander (super-approximation) orbit sieve

HEAD `acb792a`. One new moonshot, cheap test, verdict below.
No Lean/GHA/git run. **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` for: `affine sieve`, `Bourgain`,
`Gamburd`, `thin group`, `expander`, `Zariski dense orbit`,
`almost prime`, `super-approximation`.
Hits: `affine sieve`/`expander` occur only as novelty-grep
terms in `drafts/swarm117_moonshot3.md` (not proposed there;
that lane is Bombieri–Pila determinant), and B27's expander is
a class-group Cayley graph for `delta_class`, not an orbit
sieve on `C_t` points. `drafts/swarm117_moonshot{2,4,5}.md`
do not exist at writing; moonshot1 = square sieve / DFI delta
symbol (character sums), moonshot3 = determinant method.
This is neither: no characters averaged, no auxiliary
polynomial — instead spectral gap in congruence quotients of
a group orbit (Bourgain–Gamburd–Sarnak / Salehi
Golsefidy–Varjú super-approximation) feeding a sieve.
Adjacent but distinct, already listed: Mordell–Weil / QR
sieves (theories t06 and passim — congruence conditions on
the abelian MW group, no expander input), B27 class-group
expander (different group, different target quantity).

## The moonshot

H2 slice `t≥3`: `1+x+x² = R_{2t}(y)`, i.e. with `X=2x+1`,

  `X² = f_t(y) := 4R_{2t}(y) − 3`,  `deg f_t = 2t−1 ≥ 5`.

Moonshot: realise the putative integral points of `C_t` inside
an infinite orbit `Γ·v₀ ⊂ Zⁿ` of a thin, Zariski-dense group
`Γ` with super-approximation (uniform spectral gap in
congruence quotients `Γ/Γ(q)`), then run the affine sieve on
a polynomial value along the orbit (e.g. the `y`-coordinate)
to force a divisor structure incompatible with the equation —
bypassing Selmer/Coleman/delta entirely. This is the
machinery that produces almost-prime values in Apollonian /
thin-group orbits; the hope would be that its sieve level
(`q` up to a power of the orbit height, thanks to the uniform
gap) is far beyond what the MW sieve reaches.

## Cheap test (run here, python3, seconds)

1. **There is no group to run it on — the two natural actions
   both fail the hypotheses structurally.**
   - *Automorphisms of `C_t`.* `f_t` is separable for every
     `t=3..19` (checked: `gcd(f_t, f_t')` has degree 0), so
     `C_t` has genus `t−1 ≥ 2`. Birational self-maps of a
     genus-≥2 curve are automorphisms, and `Aut(C_t)` is
     finite. Its orbits are finite: an orbit through a known
     point contains no putative extra point, so sieving it
     says nothing about the points H2 must exclude. Any
     ambient polynomial action preserving `C_t` setwise
     restricts to this finite group.
   - *Jacobian translation.* The only infinite natural group
     is the (abelian) Mordell–Weil group acting on `Jac(C_t)`.
     Abelian groups do not have super-approximation: for
     `(Z/q)^r` with generators `±e_i` the spectral gap is
     `1 − cos(2π/q) ~ 2π²/q² → 0`. Computed:

     | q | gap | gap·q² |
     |---|-----|--------|
     | 5 | 6.91e−01 | 17.28 |
     | 23 | 3.71e−02 | 19.62 |
     | 101 | 1.93e−03 | 19.73 |
     | 1009 | 1.94e−05 | 19.74 (=2π²) |

     No uniform gap, so no expander sieve level; what remains
     is exactly the existing MW/QR sieve, already staffed.
     Inventing an artificial thin `Γ` whose orbit contains
     all integral points of `C_t` would require knowing those
     points lie in one orbit — i.e. already solving the
     finiteness/structure problem the moonshot was to bypass.

2. **Wrong output direction anyway.** The affine sieve is an
   *existence* theorem: it lower-bounds the count of orbit
   points where a polynomial takes almost-prime values
   (`≫ N/(log N)^k` in an orbit of size `N`; e.g. `N=10¹²`,
   `k=2` gives shape `~1.3×10⁹`, growing). H2 needs an
   *upper* bound of 0 extra points. Even granting a suitable
   orbit, forcing `y` (or any coordinate) to be almost prime
   contradicts nothing in `X² = f_t(y)` — the equation imposes
   no many-prime-factors condition on `y` for the sieve to
   collide with. (The one value that is forced composite,
   `f_t(y) = X²`, is a perfect square, and square-detection
   is moonshot1's already-killed mechanism, not this one.)

## Verdict

**KILLED.** Mechanism is new to the theories/B1–B50 lists and
distinct from swarm117 moonshots 1 and 3, but it fails twice
independently: (i) `C_t` admits no infinite nonabelian group
action — `Aut(C_t)` is finite (genus `t−1≥2`, separability
checked `t=3..19`) and the Jacobian action is abelian with
spectral gap `~2π²/q²`, so super-approximation hypotheses are
unmeetable; (ii) the affine sieve proves existence of
almost-prime values, the opposite direction from the
emptiness H2 needs, with no forced-composite coordinate to
contradict. Do not staff. This counts as **zero progress**
toward H2: no slice moved, delta_paid=0, closes=0.

`RESULT swarm117_moonshot6 theory=affine_sieve_expander_orbit novel=1 genus=t-1>=2 aut_finite=1 abelian_gap~2pi2/q2 uniform_gap=0 output_direction=existence verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Novelty grep must include `drafts/b26_*.py` and
  `drafts/batchP*.md`, not just theories dirs (B27's expander
  is invisible to a `*.md`-only grep of theories; same
  friction as moonshots 1/3, rule confirmed again).
- Literature framing (Bourgain–Gamburd–Sarnak / Salehi
  Golsefidy–Varjú) is recalled, not audited against sources;
  the kill does not depend on the attribution, only on
  finite-`Aut` + abelian-gap + output direction, all checked
  or elementary. Do not quote the framing as audited.
- Guessed: nothing computational; separability and gap table
  are from the run quoted. `Aut(C_t)` finiteness is the
  standard genus-≥2 fact, used as such, not re-proved.
