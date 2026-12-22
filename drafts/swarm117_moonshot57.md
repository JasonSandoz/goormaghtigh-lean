# swarm117 lane120 moonshot57 — Additive combinatorics: Freiman–Ruzsa / polynomial Freiman–Ruzsa (PFR) structure for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..50}.md` (present subset),
`theories-h2.md`, `drafts/theories/`, `drafts/theories2/` (B1–B50 range as
represented there), `master-theory.md`. Grep for
`freiman|plunnecke|sumset|doubling constant|additive energy` over those
files: no hits. Nearest neighbours are analytic/combinatorial-search
lanes (moonshot1 square sieve, moonshot6 affine sieve, moonshot28 Boolean
Fourier, moonshot44 slice rank/CLP) — none is Freiman-type structure
theory (small-doubling ⇒ generalised-arithmetic-progression / subspace
coset covering), and none tests doubling of the repunit value set.

## The moonshot

H2 state aimed at: orbit-divisor span gap 1 on t17 (4/5), t18 (10/11),
C19 (5/6), t12 (6/7); the missing generator must be found inside a large
Mumford box, and exhaustive box search is the bottleneck.

Claim: if the candidate set A (repunit values
R_n(x) = (x^n−1)/(x−1), or its image in the F₂ Selmer/orbit space) had
bounded doubling constant K = |A+A|/|A| = O(1), then Freiman–Ruzsa over ℤ
(resp. the polynomial Freiman–Ruzsa theorem over F₂ⁿ, Gowers–Green–Manners–Tao)
would cover A by O_K(1) cosets of a subspace / a low-dimensional GAP.
The missing-generator search would collapse from box volume to
coset representatives, and the span-gap vector would be found by
structure, not enumeration. Necessary condition, testable in seconds:
K must stay bounded (in practice small, ≲ 4) as the set grows, and
additive energy E(A) = #{a+b=c+d} must be a positive fraction of |A|³.

## Cheap test (run, python3, seconds)

Exact doubling and energy for repunit value sets, with controls:

| set A | \|A\| | \|A+A\| | K=\|A+A\|/\|A\| | max K=( \|A\|+1)/2 | E/\|A\|³ |
|---|---|---|---|---|---|
| R_n(2), n≤8 | 8 | 36 | 4.50 | 4.5 | 0.234 |
| R_n(2), n≤12 | 12 | 78 | 6.50 | 6.5 | 0.160 |
| R_n(2), n≤16 | 16 | 136 | 8.50 | 8.5 | 0.121 |
| R_n(2), n≤20 | 20 | 210 | 10.50 | 10.5 | 0.098 |
| R_n(2), n≤24 | 24 | 300 | 12.50 | 12.5 | 0.082 |
| grid x≤10, n=3..8 | 53 | 1377 | 25.98 | 27.0 | 0.041 |
| grid x≤20, n=3..10 | 151 | 11221 | 74.31 | 76.0 | 0.014 |
| grid x≤50, n=3..12 | 489 | 118428 | 242.18 | 245.0 | 0.004 |
| interval [0,24) (control) | 24 | 47 | 1.96 | 12.5 | 0.667 |
| squares <24² (control) | 24 | 252 | 10.50 | 12.5 | 0.109 |

F₂ⁿ proxy (unit exponent vectors, the PFR setting): N=10 → K=4.60,
N=14 → K=6.57, again growing linearly, not bounded.

Reading: repunit sets are essentially **Sidon / maximal-doubling**.
For base 2 this is exact, not numerical: R_a(2)+R_b(2) = 2^a+2^b−2 has
unique binary expansion, so |A+A| = |A|(|A|+1)/2 and K = (|A|+1)/2 → ∞;
energy sits at the Sidon floor E = 2|A|²−|A|. The mixed-base grid is
within ~1% of maximal doubling (242.2 vs 245.0). The interval control
shows what Freiman needs (K≈2, E/|A|³≈0.67); repunits are at the
opposite extreme, worse even than squares. Any covering of A by GAPs /
subspace cosets therefore needs ≳ K^{O(1)} pieces with K growing like
|A|/2 — i.e. no compression at all; the "structure theorem" output is
larger than the box it was meant to replace. Reduction mod 2 / into the
Selmer space cannot rescue this: collisions there are exactly the
relations already exploited by the orbit-span computation, and PFR
applied after that quotient is circular (it would re-derive the span
we already have, not the missing vector outside it).

## Verdict

**KILLED.** Structural, not parametric: repunit values are
superincreasing/Sidon, so doubling is maximal and Freiman–Ruzsa/PFR
hypotheses fail in the strongest possible way (K ~ |A|/2, energy at the
Sidon floor). No revival condition short of a structure theorem for
maximal-doubling sets, which is a contradiction in terms. Pays 0 toward
span gap / delta_class / spectral tail. Do not re-dispatch as
"additive-combinatorics-flavoured Fourier" — that is moonshot28/44
territory already tested.

## Friction footer

- Friction: distinctness check again required scanning 40+ moonshot
  titles plus theories/theories2 by grep; moonshots 47/48/51–56 were
  absent from the directory at check time, so "distinct from swarm117
  moonshots" is only verifiable against files already landed — a
  dispatch-time title ledger would close that race.
- Rule that would help: parent appends each dispatched moonshot's
  one-line title+verdict to a single ledger before launching the lane;
  briefs cite the ledger instead of requiring a directory scan.
- No Lean/GHA/git used; only this file written.
