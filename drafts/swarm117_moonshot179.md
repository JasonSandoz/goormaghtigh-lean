# swarm119 moonshot179 (swarm117 series) — Differential privacy (Laplace/Gaussian mechanism, composition, randomized response) for the missing generator

Status: **KILLED (cheap, exact; definition-level obstruction).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: treat the Mumford box / prime-screen survivor set as a database,
the missing generator as a single sensitive record, and run a differentially
private mechanism (Laplace/Gaussian noise calibrated to sensitivity,
exponential mechanism over candidate cosets, randomized response on screens,
advanced composition / Rényi-DP accounting across primes). Hope: DP's
worst-case guarantees + composition might aggregate many weak prime screens
into a rigorous existence/nonexistence statement, or the exponential
mechanism's utility score might surface the missing coset with a
privacy-style error bound convertible to a saturation certificate.

Distinct from prior lanes: grep `differential privacy|laplace mechanism`
over swarm117_moonshot*.md = no hits. Nearest neighbours are different
mechanisms: rate–distortion (173 — lossy coding, distortion budget, no
neighbouring-dataset indistinguishability), e-values/test martingales
(114 — anytime-valid testing), seeded extractors (151 — randomness
extraction), conformal prediction (164 — exchangeable coverage),
Dempster–Shafer (169 — evidence fusion), GP-Bayes-opt (167). None is
ε-DP. B1–B50 / theories likewise contain no DP mechanism.

## Cheap test (exact, run this lane, <1s Python)

The obstruction is definitional, and the toy numbers make it quantitative.
Neighbouring datasets D (missing generator absent — saturation true) and
D′ (present) differ in exactly one record. ε-DP *is* the promise that no
output event distinguishes them by more than e^ε:

  Pr[M(D) ∈ S] ≤ e^ε · Pr[M(D′) ∈ S]   for all S.

1. **Small ε ⇒ provably cannot decide the only question.** Optimal ε-DP
   binary distinguisher (randomized response) has
   P(correct) = e^ε/(1+e^ε), advantage tanh(ε/2): ε=0.1 → 0.525,
   ε=0.5 → 0.622, ε=1 → 0.731, ε=2 → 0.881. Certainty 99% needs
   ε ≥ ln 99 = 4.595; 1−10⁻⁶ needs ε ≥ 13.816. But a proof needs
   certainty 1 (a certificate), i.e. ε = ∞ — at which point DP imposes
   nothing and the "mechanism" is just the underlying computation.
   DP is engineered to *prevent* learning whether one record is present;
   saturation-vs-missing-generator is exactly that bit.
2. **Large ε ⇒ no mechanism left, only noise added to enumeration.**
   Laplace release of the survivor count (sensitivity 1, scale 1/ε):
   P(rounds to true count) = 1 − e^(−ε/2): ε=1 → 0.393, ε=5 → 0.918,
   ε=10 → 0.993. To compute the count being noised one must already have
   enumerated the box / run the sieve — the expensive step DP was meant
   to avoid. Gaussian mechanism is worse: (ε=1, δ=10⁻⁶) needs
   σ ≥ √(2 ln(1.25/δ)) = 5.299 on a count that is 0 or 1. Noise can
   only degrade an answer we must already possess; it cannot create
   the missing Mumford pair (support: Laplace/Gaussian outputs are
   reals, rounded values are counts, never divisor classes).
3. **Composition runs the wrong way.** Aggregating k prime screens costs
   privacy budget: basic composition ε_total = k·ε₀ (k=100, ε₀=0.1 →
   ε=10, already vacuous by kill 1); advanced/Rényi accounting improves
   to ~√k scaling (k=100 → ≈5.26 at δ=10⁻⁶) but still grows without
   bound in k. More screens — the thing that actually helps the sieve —
   strictly *weakens* the DP guarantee, while the sieve itself needs no
   such budget. DP accounting is a tax on aggregation, not an amplifier.
4. **No adversary, no secret.** DP protects a record against an observer
   who must not learn it. Here there is no privacy constraint at all:
   we *want* maximal information about the one record, and publishing it
   is the goal. Every DP tool (noise calibration, sensitivity, privacy
   amplification by subsampling/shuffling) optimises a constraint we do
   not have, at the expense of the accuracy we need to be exact.

## Verdict

**KILLED.** Differential privacy is an indistinguishability guarantee
between "missing generator present" and "absent" — the precise negation
of a saturation certificate or a generator exhibit. ε small enough for
DP to mean anything caps P(correct) at e^ε/(1+e^ε) < 1 (exact toy
above); ε large enough to decide (≥13.8 for 1−10⁻⁶, ∞ for a proof)
voids the guarantee and leaves noise added to a count that already
requires full enumeration. Composition taxes the multi-prime aggregation
the sieve relies on. No live sub-variant: local DP, shuffle DP, Rényi/
zCDP accounting, exponential mechanism, and private selection (report-
noisy-max) all satisfy the same neighbouring-dataset inequality, so
kill 1 applies verbatim; δ>0 only adds an allowed failure probability,
further from a certificate. Do not re-run under "privacy / noisy release /
randomized response" names.

## Friction footer

- Friction: distinctness vs moonshots 174–177 unverifiable (absent/in
  flight at check time; 178 present, primitive-divisor, unrelated);
  keyword grep confirmed no prior DP lane among files on disk. The
  near-neighbour risk was 173 (rate–distortion) — both are
  information-theoretic, but distortion vs neighbouring-dataset
  indistinguishability are different constraints; noted in-file.
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
