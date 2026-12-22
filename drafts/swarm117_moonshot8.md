# swarm117 lane46 moonshot8 — Coppersmith / lattice small-root attack on the missing generator

One new moonshot, cheap test run, verdict below. No Lean/GHA/git
run; this note is the only repo write (test inline, python3).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
t01's N01–N25), `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1..7,9}.md` for: `coppersmith`,
`small root`, `howgrave`, `boneh-durfee`, `lattice attack`.
**Zero hits.** Adjacent but distinct, already listed: LLL/BKZ
class-group certificates (theories t11, theories2 t17 — lattice
reduction on unit/relation lattices, not small-root finding),
exhaustive Mumford-u boxes and GA search (moonshot2), Wagner
assembly (moonshot5), CDCL/SMT bit-blasting of the existential
system (moonshot7). This is none of those: it is the
Howgrave-Graham/Coppersmith method — build a lattice from shifts
of a polynomial that vanishes modulo a known integer M, LLL-reduce,
and read off a small root — applied to the coefficient vector of
the missing C19 generator.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18, span 5/6. A closing
generator is a monic Mumford `u` of degree `m ≤ 18` with
`u | v²−f` and kernel coords hitting the missing functional.
Necessary condition: `Res_y(u,f) = Norm(f mod u)` is a rational
square, say `s²`. The unsearched dense territory is small
coefficients: `u = y^m + c_{m−1}y^{m−1} + … + c₀`, `c_i ∈ [−3,3]`
(deg14 box `7¹⁴ ≈ 6.8×10¹¹`, unexhaustable lane-wise).

Moonshot: the `c_i` are *small roots* — exactly Coppersmith's
setting. `R(c) := Res_y(u_c, f)` is a polynomial in `c` (product
over the 37 roots `β_j` of `f` of the linear forms `u_c(β_j)`, so
degree ≤ 37), and a hit satisfies `R(c) = s²`. If one could exhibit
a known modulus `M` with `R(c) ≡ 0 (mod M)` (or `R(c) − s² ≡ 0`
with `s` eliminated), multivariate Coppersmith/Howgrave-Graham
would recover `c` from a lattice instead of enumerating the box —
the same trick that breaks RSA with known high bits. The hope:
screen primes, or a prime power dividing `s`, supply `M`.

## Cheap test (run here, python3, seconds, EXIT:0)

Exact `Norm(f mod u)` via Bareiss determinant of the
multiplication-by-`f` matrix mod `u`; seed 20261221.

1. **Calibration.** Known hits are exact squares:
   `u=Φ₇`: Norm `= 1849 = 43²`; `u=Φ₁₄`: `841 = 29²`;
   `u=y⁷−y⁶−1`: `463842369 = 21537²`. The square condition and
   the norm code are right.

2. **No usable modulus exists — structural kill.** Coppersmith
   needs a *known* `M` with `R(c) ≡ 0 (mod M)` at the unknown
   root. Here the only congruence information is that `R(c)` is
   a quadratic residue mod every prime `p` — not `0`. Empirically
   (200 random `u`, coeffs in `[−3,3]`, per degree):

   | m | Norm digits (min/med/max) | `R≡0 mod p` counts, p=101…113 | `R` QR mod p |
   |---|---|---|---|
   | 7  | 15 / 27 / 34 | 0,0,0,9,2 of 200 | 86–111 of 200 |
   | 14 | 27 / 35 / 41 | 0,3,0,6,3 of 200 | 95–108 of 200 |
   | 18 | 32 / 40 / 45 | 0,1,0,5,4 of 200 | 83–109 of 200 |

   `R(c) ≡ 0 (mod p)` holds iff `p | s`, and `s` is part of the
   unknown: the known hits have `s = 43, 29, 21537`, sharing no
   predetermined prime. There is no `M` to feed the lattice;
   taking `M = s²` is circular (that *is* the answer, and at
   deg14 `s` has ~17–18 digits — not a small root), and adjoining
   `s` as an unknown turns `R(c) − s² = 0` into an exact
   Diophantine equation with one large unknown, outside
   Coppersmith's hypotheses entirely.

3. **Even granting a modulus, dimension kills it.** A
   Howgrave-Graham shift lattice for a degree-37 polynomial in
   `m` variables is built from monomials of degree ≤ 37:
   dimension up to `C(m+37, 37)`.

   | m | monomials `C(m+37,37)` | box `7^m` |
   |---|---|---|
   | 7  | 3.8×10⁷  | 8.2×10⁵ |
   | 14 | 1.3×10¹² | 6.8×10¹¹ |
   | 18 | 1.4×10¹⁴ | 1.6×10¹⁵ |

   At deg7/14 the lattice dimension exceeds the entire search
   box it was meant to shortcut; at deg18 it is ~10¹⁴, against
   LLL feasibility at dimension ~10³. (A symbolic-resultant
   support count to check whether `R(c)` is secretly sparse was
   started and killed after ~3 min without output — sympy
   resultant in ≥3 symbolic coefficients is itself infeasible at
   these degrees, which is the same wall in miniature. The kill
   does not depend on it: point 2 is unconditional.)

4. **The `u | v²−f` reformulation does not rescue it.** Writing
   `v²−f = u·h` gives 38 coefficient equations, but the unknowns
   are `c` (small) plus `v` (`m` coeffs) plus `h` (`38−m`
   coeffs), the latter two large and bilinearly coupled — no
   small-root polynomial in `c` alone with a known modulus
   emerges; that system is moonshot7's SMT territory, not
   Coppersmith's.

## Verdict: KILLED

Coppersmith needs (known modulus, vanishing polynomial, small
root); the missing-generator problem supplies only the small root.
The square condition `R(c)=s²` gives QR information mod `p`, never
`0 mod M` for any `M` known in advance, and the degree-37 shift
lattice would be larger than the box at the degrees that matter.
No variant (prime-power modulus, adjoining `s`, `v²−f=uh`
coefficients) restores the hypotheses. Do not staff; the dense-box
problem remains with enumeration/Wagner/SMT lanes.
delta_paid=0, closes=0, H2 OPEN.

## Friction footer

- Friction: the first instinct ("small coefficients ⇒ Coppersmith")
  conflates *small root* with *small root modulo a known M*; the
  QR-vs-0 distinction in point 2 is the whole kill and should be
  checked before any lattice-size arithmetic. Rule: a lattice
  moonshot brief must name its modulus `M` and why the target
  polynomial vanishes mod `M` at the unknown point, before quoting
  bounds — same shape as the B41/B42 "mod (u+3) is vacuous" lesson.
- Friction: symbolic resultant support-counting in sympy hung
  (>3 min, killed) even at toy degrees; exact-norm evaluation via
  Bareiss determinant was milliseconds. Rule: for `Res(u,f)`
  questions, evaluate norms at points; never expand `R(c)`
  symbolically in the coefficients.
