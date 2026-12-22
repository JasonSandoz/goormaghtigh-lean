# swarm119 moonshot157 (swarm117 series) — Schramm–Loewner evolution SLE_κ / Cardy crossing + Gaussian-free-field coupling for the missing generator

Status: **KILLED (cheap, exact permutation-averaging + Cardy numerics).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress on H2.

## Distinctness

Grepped `schramm|loewner|cardy|gaussian free|conformal invariance` over
`drafts/swarm117_moonshot*.md`: no hits outside this file (moonshot155's
"Slepian" is Gaussian *comparison* inequalities, a different mechanism;
moonshot11 percolation is site-cluster exploration of the Mumford box, not
the SLE scaling limit / Cardy formula; moonshot36 TDA, 92 wavelets, 109
Rauzy, 140 tropical/Berkovich are unrelated). No B1–B50 / theories /
theories2 entry uses SLE. New mechanism, tested below.

## Target

Gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6): produce one explicit
Mumford representative `u` whose class lies outside the known orbit span,
with an exact F2-linear-independence certificate. Any producer must output
discrete arithmetic data (coefficients of `u`, then exact verification),
not a continuum object or a probability.

## The moonshot

SLE_κ is the conformally invariant random curve driven by `sqrt(κ)·B_t`
in the Loewner equation; κ=6 is the percolation scaling limit (Cardy
crossing formula), κ=4 is the Gaussian-free-field level line, κ=8/3 the
self-avoiding walk. Hope: encode the Mumford box / prime screens as a
planar domain with marked boundary points, let an SLE curve (or GFF level
line) "choose" a route through candidate cosets, and decode the curve's
winding/crossing pattern into the missing representative — conformal
invariance supposedly supplying a canonical, choice-free selection that
pure F2 linear algebra lacks.

## Cheap test (run, <1s, Python)

1. **Permutation averaging (exact).** The SLE law `P_κ` is determined by
   (domain, κ, endpoints) only. It has no input slot for `t`, `f_t`, the
   Selmer matrix, or the known span. So for any decoder
   `g(curve) → candidate u` among `N` candidates, the output distribution
   `p` is unchanged under relabelling which candidate is the true missing
   one; average success over relabellings is exactly `1/N` for *every*
   `p`, including the optimal deterministic guess (which hits exactly 1
   of `N` relabelled worlds — i.e. it is a guess, not a computation).
   Verified numerically for random `p`: N=2 → 0.500000, N=4 → 0.250000,
   N=8 → 0.125000, N=64 → 0.015625, N=1024 → 0.000977, each `= 1/N`.
2. **Cardy crossing depends only on cross-ratio.** P_cross(η) for κ=6:
   η=0.10 → 0.267337, 0.25 → 0.373549, 0.50 → 0.500000, 0.75 → 0.626451,
   0.90 → 0.732663. One real parameter in, one real number out; no
   dependence on any arithmetic datum, and no F2 output type.
3. **Regimes give no certificate.** dim = min(2, 1+κ/8): κ=2 → 1.250
   (simple), 4 → 1.500 (simple, GFF level line), 6 → 1.750
   (self-touching), ≥8 → 2.000 (space-filling). In every regime the
   output is a random fractal curve; extracting exact integer Mumford
   coefficients from it requires a decoder that already knows the answer
   (see 1), and no regime yields a linear-independence certificate.

## Escape hatch, closed

"Encode the arithmetic into the domain `D`" (e.g. slits at roots of
`f_t`, boundary marks at prime screens): then the curve is sampled from a
law depending only on `D`, so by data-processing
`I(curve ; missing u | D) = 0` — the curve adds zero information beyond
`D`, and extracting `u` from `D` *is* the original problem. Either `D`
already encodes `u` (circular) or SLE is an expensive random number
generator bolted onto the existing search, strictly dominated by direct
enumeration of the same candidate set (which at least checks exact
bad-root conditions per candidate). GFF coupling changes nothing: the
level line is a function of the field, whose law is likewise fixed by
(domain, boundary data) alone.

## Verdict

**KILLED.** Wrong input type (no arithmetic slot), wrong output type
(continuum curve / crossing probability, not an explicit `u` + F2
certificate), and the domain-encoding repair is circular by
data-processing. Do not revisit SLE/Cardy/GFF-level-line selection for
the missing generator. closes=0, delta_paid=0.

## Friction footer

- Friction: moonshot155 landed mid-lane and its "Slepian" title substring
  false-matched an `SLE` grep; had to open it to confirm distinctness.
  Smallest fix: grep moonshot distinctness with word-boundary / full-name
  patterns (`schramm|loewner|cardy`), never bare acronyms.
- Friction: none else; title-first file creation worked as intended.
