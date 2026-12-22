# swarm119 moonshot163 (swarm117 series) — Galton–Watson branching process / Kesten–Stigum extinction fixed point of the prime-screen survivor tree for the missing generator

Status: **KILLED** (cheap exact test, ~4 s compute + degeneracy proof).
No Lean/GHA/git. delta_paid=0, closes=0. Nothing here touches
saturation, cond2, Coleman fusion, or delta_class.

## Distinctness

Checked titles of swarm117 moonshots 1–161 (162 absent / in flight at
read time) and grep for `galton|branching process|kesten|extinction`
over moonshots and theories/theories2 (B1–B50): no hit outside this
file. Nearest neighbours are different mechanisms: 11 site percolation
(cluster exploration on a lattice), 31 Lovász Local Lemma / entropy
compression, 89 hypergraph containers, 119 hard-core model / cluster
expansion, 156 dependent random choice. This lane is specifically:
model the survivor tree over successive prime screens as a
Galton–Watson (varying-environment) branching process, read the
extinction probability off the offspring generating-function fixed
point `q = G(q)`, and use Kesten–Stigum / Seneta–Heyde norming
`Z_n / prod m_i -> W` as a survival certificate.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. Build a tree whose nodes at depth `k`
are Mumford residue classes `(a,b) mod M_k = prod_{i<=k} p_i` passing
all screens up to `p_k`; children are lifts to `mod M_{k+1}` passing
`p_{k+1}`. Hope: this is a branching process in varying environment
with offspring mean `m_{k+1}`; if it is supercritical with survival
probability bounded below, an infinite survivor path exists beyond
the known orbit divisors (a missing generator, by König/compactness);
if subcritical, extinction certifies saturation. Kesten–Stigum would
then say the rescaled population `W` is non-degenerate exactly under
the `X log X` condition, supposedly separating "real" survivors from
screen noise.

## Cheap exact test (degree-2 local screens, p <= 61)

Exact enumeration reusing `drafts/crack4.py:remainder_mod_quad`
(`f_t mod (y^2+ay+b) = Ay+B`); `(a,b) mod p` locally good iff some
`(c,d) mod p` has `A = 2cd - a c^2`, `B = d^2 - b c^2 (mod p)`.
`N_p` = good count, `rho_p = N_p/p^2`, for t = 12, 17, 18, 19
(C19 as t=19). t17 `rho_p` reproduces moonshot158's table exactly
(1, .667, .320, .510, .339, .438, .419, .424, .546, .361, .436,
.347, .371, .457, .381, .391, .363, .380 for p = 2..61), validating
the enumerator. Headline numbers:

| slice | N_7 | N_61 | prod_{p<=61} rho_p | prod_{p<=61} N_p |
|---|---|---|---|---|
| t12 | 43 | 1559 | 3.04e-6 | 4.19e40 |
| t17 | 25 | 1414 | 2.99e-7 | 4.11e39 |
| t18 | 38 | 1713 | 5.44e-6 | 7.48e40 |
| t19 | 24 | 1455 | 3.01e-7 | 4.14e39 |

Two natural offspring laws, opposite verdicts at every prime:

1. **Residue-lift law** `m_p = N_p` (mean good lifts per parent):
   `m_p` ranges 3–1713 and grows like `~0.4 p^2`. Poisson-GW
   extinction `q = exp(m(q-1))` is already `<= 6e-2` at p=3,
   `<= 4e-11` at p=7, and underflows to 0 in double precision by
   p=43 on every slice. Verdict: violently supercritical, survival
   certain — for every slice alike, known span or not.
2. **Box-thinning law** `m_p = rho_p` (a fixed box candidate survives
   screen p with probability `rho_p`): `rho_p <= 1` always, `< 1`
   for all p >= 5 on all slices, so Poisson/Bernoulli GW is
   critical-or-subcritical and extinction `q = 1` at every step.
   Verdict: certain extinction — yet known orbit-divisor survivors
   pass every screen deterministically, so the "extinction" is an
   artefact of the normalization, not of the arithmetic.

A model whose live/killed verdict flips with an arbitrary choice of
what counts as one individual (residue class vs box point) certifies
nothing. There is no canonical offspring mean: the two choices differ
by the factor `p^2`, i.e. by exactly the CRT volume the sieve already
accounts for.

## Why it is dead in principle, not just numerically

1. **Exact offspring count is degenerate — there is no branching
   randomness.** A parent `(a,b) mod M_k` lifts to `mod M_k p` in
   `p^2` ways whose reductions mod p run over *all* of `(Z/p)^2`
   exactly once (M_k invertible mod p). Hence every parent has
   exactly `N_p` good children, identically. Verified exactly at
   M=30 -> p=7: parent counts 396/192/320/144 (t12/17/18/19),
   offspring min = max = N_7 = 43/25/38/24, variance exactly 0.
   The offspring generating function is `G(s) = s^{N_p}`, extinction
   fixed point `q = 0` whenever `N_p >= 1`, population
   `Z_k = prod N_{p_i}` deterministically, Kesten–Stigum limit
   `W = Z_k / prod m_i = 1` trivially. Every GW theorem (extinction
   dichotomy, X log X, Seneta–Heyde) collapses to the CRT product
   formula the ordinary sieve already uses. Substituting a Poisson
   or Bernoulli offspring law to get a nontrivial `q` is inventing
   variance the system does not have.
2. **Infinite tree vs finite box.** GW survival is a statement about
   an infinite path in the residue tree = a profinite survivor
   `(a,b) in Zhat^2`. Such paths exist in profusion
   (`prod N_p ~ 1e40` classes mod primorial(61) alone) and say
   nothing about a bounded integer representative: once
   `M_k > 2B+1` (already `M = 210` at p=7 for a `|a|,|b| <= 50` box)
   each residue class contains at most one box point, the tree has
   left the box, and "survival" no longer tracks candidates. The
   real question — a class in `F_2^{kerDim}` outside the known span,
   at Mumford degree up to `g = t-1`, not degree 2 — is invisible to
   a degree-2 residue-population count at any normalization.
3. **Wrong observable, again.** Even a non-degenerate `W` would be a
   population size, not a span statement: it cannot name a `u`,
   cannot distinguish known-orbit survivors from a missing one, and
   cannot feed saturation/Coleman. The degree-2 survivors are
   already known exactly (cyclotomic families, cf. crack4 header).

Residual value: none beyond re-confirming `rho_p` (cross-check of
158) and the exact offspring-degeneracy fact, which is a one-line CRT
observation. Do not dispatch follow-ups; do not re-skin as
"branching random walk / BPVE / multitype GW" — multitype by residue
type still has deterministic transition counts by the same lift
argument.

## Friction footer

- Friction: moonshot162 absent at read time (in flight); distinctness
  rests on titles 1–161 + keyword grep, as usual. Title-first rule
  worked: this file was created title-only before any compute.
- Friction: first script run failed on a relative `sys.path` insert
  (`drafts` from home cwd); rerun from repo root, ~4 s. Smallest fix:
  in moonshot briefs/scripts, always `cd` to repo root first — noted
  here rather than re-deriving per lane.
- Friction: none in the math; the degeneracy check (min=max=N_7,
  var=0) is the kind of exact invariant that kills a whole model
  class in one line — worth trying first in future stochastic-model
  moonshots before fitting any distribution.
