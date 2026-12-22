# swarm127 moonshot210 (swarm117 series) — Kahn–Kalai / Park–Pham expectation-threshold + spread lemma for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤209 on disk; 209 = Szemerédi–Trotter /
Guth polynomial partitioning) plus `drafts/theories{,2}` (B1–B50
territory) for `kahn.kalai|park.pham|spread lemma|expectation threshold`
= 0 hits outside this file. Closest neighbours, different mechanisms:
moonshot194 (Harris–FKG + Russo–Margulis sharp threshold — threshold
*location/sharpness* for monotone properties, no spread measure, no
expectation-threshold comparison), moonshot31 (Lovász Local Lemma /
Moser–Tardos — resampling to avoid bad events), moonshot163
(Galton–Watson extinction fixed point). This lane is the Kahn–Kalai
conjecture as proved by Park–Pham (spread lemma): if a family `F` of
subsets of an `n`-set carries a `q`-spread measure
(`μ[S⊆A] ≤ q^|S|` for all `S`), then the threshold `p_c(F)` for a
random `p`-subset to contain a member of `F` is `O(q log n)`, i.e.
within a log factor of the expectation threshold.

## The idea

Let `F` be the family of subsets of the Mumford box / prime-screen
ground set that "certify" a missing-coset (`φ=1`) generator — e.g.
singletons `{x}` with `x` screen-good and `φ(x)=1`, or small
certificate sets. Hope: exhibit a spread measure on `F` (uniform
over the missing coset looks `q`-spread with small `q`), conclude
`p_c(F)=O(q log n)` is small, so a random sparse subset of
candidates/screens already contains a certificate w.h.p. — turning
the missing-generator search into a cheap random sample with a
theorem behind it, and existence into a threshold statement.

## Cheap test (run, exact, `/tmp/m210.py`, EXIT:0)

C19-shaped model `X=F2^6`, `φ=c5+c6`, known hyperplane `φ=0`,
missing coset `φ=1`, screen-good set taken as `G=known` (the worst
case consistent with current data: no `φ=1` good point in hand).

```
|X|=64 |known phi0|=32 |missing phi1|=32 |G|=32 G_phi1=0
F_amb singletons: mu(singleton)=1/32 mu(pair)=0 q_spread=1/32 1/q=32
p=1/2 P(hit F_amb member)=1-2^-32=0.999999999767
p=1/2 P(hit screen-good phi1)=0  (G cap missing = 0)
p=1   P(hit screen-good phi1)=0  (even taking all of X)
F_good = empty: spread measure undefined, expectation threshold = inf
hypothetical |F_good|=1: q_spread=1, bound K*q*log(...)>1 vacuous
  k=1 good missing: q=1.0000   k=2: q=0.5000   k=4: q=0.2500
  k=8: q=0.1250               k=32: q=0.0312
E[F_amb hits]=32p (=1 at p=1/32); E[good phi1 hits]=0 for all p
```

## Why it dies (family-substitution dichotomy, exact in the model)

1. **`F` = ambient missing coset: spread is real, conclusion is
   about the wrong family.** Uniform `μ` on the 32 missing
   singletons is exactly `q`-spread with `q=1/32`
   (`μ[{x}]=1/32`, `μ[pair]=0`), expectation threshold `p=1/32`,
   and Park–Pham correctly predicts a random `p`-subset hits a
   missing-coset point w.h.p. (`1−2^-32` at `p=1/2`). But a
   missing-coset point is not a generator: screen-goodness
   (mod-`p` screens, `u∣f−v²`, saturation, cond2) is an arithmetic
   predicate the spread measure never sees. In the model the hit
   probability for an actual screen-good `φ=1` point is `0` at
   every `p`, including `p=1`. The theorem was applied to a family
   defined without the one property that matters.
2. **`F` = genuinely screen-good `φ=1` certificates: the spread
   hypothesis is exactly what we don't have.** If no such point
   exists in the box, `F=∅`: there is no probability measure on
   `F`, spread is undefined, expectation threshold is `∞`, and
   Park–Pham is vacuous — it is a comparison of two thresholds of
   a *given nonempty* family, never an existence theorem for
   members. If exactly one exists (the actual C19 hope: one missing
   generator), `μ` is a point mass, `q=1`, and the bound
   `p_c=O(log n)` exceeds 1: vacuous. The bound only bites when
   `k` good missing points are numerous (`q=1/k` small), i.e. it
   assumes an abundance of missing generators far beyond the single
   one needed — and exhibiting the spread measure requires already
   knowing where they are. Same for certificate sets of size `>1`:
   spread must be verified on the true certificate family, which
   is the search output, not an input. Pays 0 toward span,
   saturation, cond2, Coleman, or δ_class; no named divisor, no
   Lean-checkable certificate.

Do not retry with spread measures on prime sets / screen subsets
(same dichotomy: ambient family ⇒ hits are not good; good family
⇒ spread unverifiable without the answer), with fractional /
expectation-threshold variants (Frankston–Kahn–Narayanan–Park is
the same comparison, still conditional on `F`), or as a heuristic
sampling-density justification (random sampling of the box is
already available without the theorem and has hit rate governed
by the unknown good density, which may be 0).

Salvage: none for H2.

`RESULT swarm127_moonshot210 theory=kahn_kalai_park_pham_spread novel=1 q_ambient=1/32 hit_ambient_p_half=1-2^-32 hit_good=0 F_good_empty_spread=undefined k1_q=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; 209 landed on disk mid-check (Szemerédi–Trotter),
  so distinctness vs ≤209 could be verified against content, not
  just allocation — worth re-checking for 209's file before writing,
  since parallel lanes land during the test.
- The seductive step is the uniform measure on the missing coset
  being genuinely `1/32`-spread; the kill only appears when the
  family in the conclusion is matched against screen-goodness.
  Model choice `G=known` (worst case) is what makes that exact.
- Neighbour check needed care: 194 is also a "threshold" moonshot;
  distinguishing Russo–Margulis sharpness from expectation-threshold
  comparison had to be stated explicitly to keep novelty honest.
