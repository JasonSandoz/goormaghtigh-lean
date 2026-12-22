# swarm117 lane85 moonshot24 — Belief / survey propagation (LDPC-style message passing) on the Mumford factor graph

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script `/tmp/m24_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `drafts/*.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25` for `belief propagation`,
`message passing`, `LDPC`, `factor graph`,
`survey propagation`: **zero hits**. Distinct from
theories/B1–B50 and swarm117 moonshots 1–19 on disk (square
sieve, GA/hill-climbing, determinant method, Vieta jumping,
Wagner assembly, affine sieve, CDCL/SMT bit-blasting,
Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL,
quantum ×2, homotopy continuation, ultraproducts, SOS/Lasserre):
those are exact solvers, algebraic certificates, or
population/stochastic search. This is the statistical-physics
route — approximate marginal inference (BP) / clustering-aware
inference (survey propagation) on a constraint factor graph,
the machinery that cracks random k-SAT / LDPC decoding near
threshold — applied to *find* (not certify) the missing
generator. No solver, no characters, no dual certificate.

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3`, deg 37, genus 18, span
5/6. A closing generator is monic Mumford `u` (deg `m`,
coeffs `c_i ∈ [−3,3] ∩ Z`) with `v ∈ Z[y]`, `deg v < m`,
`u | v² − f`. Write `v² − f = u·q` (`q` deg `37−m`, leading
coeff 4) as 38 coefficient equations in `(c, v, q)`. Hope:
build the factor graph (variable nodes `c_i, v_i, q_j`; one
factor per coefficient equation, factor = indicator equation
holds), run BP with decimation — fix the most biased `c_i`,
re-run — and let message passing concentrate on the rare
satisfying assignment with `c5+c6=1` in kernel coords, the
way BP decodes LDPC codes / solves random CSPs far beyond
enumeration. Survey propagation if BP fails to converge
(replica-symmetry breaking).

## Cheap test (run, `/tmp/m24_test.py`, EXIT:0)

BP is only cheap when factors are low-degree (LDPC: check
degree ~6; k-SAT: k=3). The Mumford equations are
*convolutions*: coefficient `k` of `v² − uq` sums over all
`i+j=k`, so each factor touches O(m) variables. Exact count:

```
m=12 nvars=49 factors=38 factor_degree min=0 max=36 mean=19.9
  one BP message >= 7^35 = 3.788e+29 terms; u-box 7^12 = 1.384e+10
m=14 nvars=51 factors=38 factor_degree min=0 max=42 mean=22.5
  one BP message >= 7^41 = 4.457e+34 terms; u-box 7^14 = 6.782e+11
m=16 nvars=53 factors=38 factor_degree min=0 max=48 mean=24.8
  one BP message >= 7^47 = 5.243e+39 terms; u-box 7^16 = 3.323e+13
m=17 nvars=54 factors=38 factor_degree min=0 max=51 mean=25.9
  one BP message >= 7^50 = 1.798e+42 terms; u-box 7^17 = 2.326e+14
factor pairs sharing >=2 vars (4-cycles): 491-551 of 703
```

(min degree 0 is the top coefficient, an identity since
`q`'s leading coeff is fixed at 4.) The `7^(deg−1)` figure
is *optimistic*: it truncates every variable's domain to 7
values, but only the `c_i` live in `[−3,3]` — observed hit
`v` coefficients reach `|v_i| = 16`, and `q` is wider still.
Even so, **a single factor-to-variable BP message costs
10¹⁹–10²⁷× more than enumerating the entire `u`-box** —
and enumeration of far smaller boxes is exactly the crack
lanes' already-exhausted territory. There is no regime
where BP starts: message computation *is* the exponential
blow-up BP exists to avoid. Structurally: convolution
equations are dense, the graph has girth 4 almost
everywhere (most factor pairs share ≥2 variables), so even
the tree-exactness heuristic underlying BP has no purchase;
this is the opposite of the sparse random graphs where
BP/SP work.

**Sparsification loophole, priced and closed.** Introduce
auxiliary product variables `p_ij = c_i·q_j`, `r_ij = v_i·v_j`
so every factor is ternary (two product factors + linear
sum factors):

```
SPARSE m=14: aux product vars~518, deg(c_i)~24, deg(v_i)~14, total vars~569, factors~556
SPARSE m=17: aux product vars~629, deg(c_i)~21, deg(v_i)~17, total vars~683, factors~667
```

Now messages are computable but the graph is a dense
loopy web: each `c_i` sits in ~21–24 factors, aux domains
run to hundreds (`|v_i·v_j| ≤ 256+` at observed ranges,
`|c_i·q_j|` wider), and the linear sum factors still couple
~m aux variables each unless further chained — at which
point the construction is a hand-rolled arithmetic circuit
whose BP marginals have no known concentration guarantee,
i.e. it degenerates into a worse-instrumented local search
(moonshot2's territory, already killed) with ~600 extra
variables. Worse, the actual target condition `c5+c6=1` is
F₂-linear in *Selmer kernel coords*, obtained from `u` by
factorisation/discrete-log — it is not a local factor in
`(c, v, q)` at all, so BP could at best sample *some*
generator, with no bias toward the missing coset; the
known span already supplies those. Survey propagation
inherits both defects (it is BP on clusters of the same
graph).

## Verdict

**KILLED, structurally, at zero setup cost.** The Mumford
system's convolution form makes its natural factor graph
dense (mean factor degree 20–26, max 36–51), so one exact
BP message exceeds whole-box enumeration by ≥19 orders of
magnitude under optimistic domain truncation; the
auxiliary-variable sparsification destroys the sparsity
that makes BP/SP work and still cannot express the missing
functional `c5+c6=1` as a local factor. No BP/SP variant
should be staffed for the missing generator at any slice
(t12/t17/C19 share the same convolution shape; only `m`
changes). This buys nothing: H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, GRH labels whole. Live routes
unchanged (deg17/18 w7|3| producer boxes per
`swarm116_moonshot_ledger.md`, saturation/Coleman fusion,
delta formalisation).

## Friction footer

- Friction: novelty grep initially used a broad alternation
  (`tensor|neural|…`) that matched ~100 unrelated files
  (substring noise); re-grepped with the precise BP terms
  for the zero-hit claim. Rule: novelty greps should use
  the technique's canonical phrases, not single generic
  words, or the hit list is unauditable.
- Friction: none else; factor-degree count is pure
  combinatorics on the equation shape, no repo data needed
  beyond `f` deg 37 / observed `|v_i| ≤ 16` from the ledger.
