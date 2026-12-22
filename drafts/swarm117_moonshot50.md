# swarm117 lane113 moonshot50 — ℓ²-decoupling / Vinogradov mean value for repunit exponential sums

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..44}.md` (present subset),
`theories-h2.md`, `drafts/theories/`, `drafts/theories2/` (B1–B50 range as
represented there). Nearest neighbours: moonshot1 (square sieve / delta
method, mentions large sieve/Kloosterman), moonshot3 (Bombieri–Pila /
Heath–Brown determinant), moonshot6 (affine sieve / expander). None is
decoupling / Vinogradov mean value theorem (VMVT); grep for
`decoupling|Vinogradov mean|Weyl sum` over those files: no hits.
This lane is the Bourgain–Demeter–Guth ℓ²-decoupling route specifically.

## The moonshot

H2 state aimed at: orbit-divisor span gap 1 on t17 (4/5), t18 (10/11),
C19 (5/6), t12 (6/7); missing-generator search over the Mumford box is
the computational bottleneck, and the spectral tail is banked only to
t≤22/t≤21.

Claim: evaluate the box character sum detecting a missing generator /
repunit equality
  (x^n−1)/(x−1) = (y^m−1)/(y−1)
by embedding the summands in a moment-curve exponential sum
  S(α) = Σ_{k≤N} e(α₁k + α₂k² + … + α_d k^d)
and applying ℓ²-decoupling (critical exponent p = d(d+1), VMVT
J_{s,d}(N) ≪ N^ε(N^s + N^{2s−d(d+1)/2})) to get a power saving over
the trivial / large-sieve bound, either (a) accelerating the box sieve
below exhaustive search, or (b) sharpening the spectral tail past t=22.

## Cheap test (run, python3/numpy, seconds)

Two necessary conditions, both fail.

1. **Variable count.** Decoupling saving only appears near the critical
   number of variables s = d(d+1)/2 (2s variables in J_{s,d}):
   d=5 → s=15, 2s=30; d=9 → s=45, 2s=90; d=17 → s=153, 2s=306.
   H2 is a *single* equation in 2 variables (x,y) per slice; the
   Mumford box predicate is one quadratic condition, not a system of
   d power-sum equations in ~d²/2 variables. Far below critical s,
   VMVT is the trivial bound J ≪ N^s — no saving to import. Padding
   with dummy variables reintroduces exactly the exhaustive factor
   decoupling was meant to remove.

2. **Geometric ≠ polynomial frequencies.** Repunit summands are
   geometric (r^k), not polynomial (k, k², …, k^d). Decoupling rests on
   transversality / Vandermonde non-degeneracy of moment-curve caps;
   geometric nodes 2^k/2^{d−1} ∈ [0,1] cluster exponentially at 0.
   Condition numbers of the node Vandermonde (polynomial nodes k/d vs
   geometric nodes), computed:

   | d | cond poly | cond geom | min-sep poly | min-sep geom |
   |---|---|---|---|---|
   | 4 | 1.6e2 | 2.7e2 | 0.250 | 1.25e-1 |
   | 8 | 4.5e5 | 1.6e8 | 0.125 | 7.8e-3 |
   | 12 | 1.5e9 | 7.7e16 | 0.083 | 4.9e-4 |
   | 16 | 5.3e12 | 1.2e18 | 0.062 | 3.1e-5 |

   Geometric conditioning is ~10⁶× worse by d=16 and worsening
   exponentially; any decoupling constant transported through this
   embedding swamps the N^ε-scale saving. There is no known
   decoupling theorem for geometric-progression frequency sets, and
   proving one is a research programme, not a lane.

## Verdict

**KILLED.** Both obstructions are structural, not parametric: (i) H2
has 2 variables where VMVT needs ~d²; (ii) repunit frequencies are
geometric where decoupling needs polynomial transversality, with
exponentially degenerating Vandermonde conditioning (table above).
No revival condition short of a new geometric-decoupling theorem.
Pays 0 toward span gap / delta_class / spectral tail. Do not re-dispatch
as "decoupling-flavoured large sieve" — that is moonshot1/6 territory
already tested.

## Friction footer

- Friction: distinctness check required scanning 40+ moonshot titles
  plus theories/theories2; a maintained one-line-per-moonshot ledger
  title index would make this O(1). (swarm116_moonshot_ledger.md exists
  but predates swarm117 lanes.)
- Rule that would help: append each new moonshot title+verdict to a
  single ledger file at dispatch time; briefs then cite the ledger
  instead of requiring a directory scan.
- No Lean/GHA/git used; only this file written.
