# swarm119 moonshot169 (swarm117 series) — Dempster–Shafer belief-function fusion (Dempster rule of combination, conflict K) of prime screens for the missing generator

Status: **KILLED (cheap, exact toy + support/equivalence obstruction).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: treat each prime screen / Coleman disk / parity check as an
independent "sensor" emitting a Dempster–Shafer mass function
m: 2^Θ → [0,1] over the frame Θ of candidate cosets in the Mumford box,
fuse screens by Dempster's rule

  (m₁ ⊕ m₂)(A) = (1−K)⁻¹ Σ_{B∩C=A} m₁(B)m₂(C),
  K = Σ_{B∩C=∅} m₁(B)m₂(C)   (conflict),

and read off Bel/Pl intervals for the missing coset. Hope: belief intervals
certify the missing generator (Bel→1) or its absence (Pl→0) without
enumerating/saturating, with conflict K as a δ_class-style defect meter.

Distinct from prior lanes: belief/survey propagation on the factor graph
(moonshot24 — message passing, not evidence theory), e-values/test
martingales (114), Shapley allocation (60), social-choice aggregation (86),
conformal sets (164), GP-Bayes-opt (167), and B1–B50 (none is evidence
theory). DS fusion itself is new here.

## Cheap test (exact, run this lane, <1s Python/Fraction)

Toy frame Θ={a,b,c} (a=known-span coset, b=missing generator, c=other).

1. **Singleton focals ⇒ exactly Bayes.** m₁=(1/2,1/3,1/6), m₂=(1/4,1/4,1/2):
   K=17/24, m₁⊕m₂=(3/7,2/7,2/7), identical to renormalised product
   m₁·m₂/Σm₁m₂. In general if all focal sets are singletons, Dempster =
   product-of-likelihoods Bayes — a reweighting of candidates already
   enumerated, i.e. the existing prime-screen sieve with weights attached.
   No new candidate, no certificate: Bel(b)=2/7<1 proves nothing, and
   Bel(b)=1 would require every screen already to exclude a,c — which is
   the sieve kill itself, done before fusion.
2. **Support obstruction (the real kill).** (m₁⊕m₂)(A)≠0 only for A in the
   intersection-closure of the focal sets. If the missing generator's
   Mumford pair is not in Θ / not a focal element of some screen — exactly
   our situation, it is *missing* — its mass is 0 before and after fusion.
   DS cannot create support. If instead Θ = whole Mumford box, building
   each mᵢ already requires evaluating the screen on every box element
   (the enumeration we wanted to avoid), and naive mass tables cost
   2^|Θ| (2^20≈1.05×10⁶, 2^30≈1.07×10⁹ subsets for toy frames; real box
   vastly larger). Fast zeta-transform variants still need the full
   per-candidate screen vector as input.
3. **Coarse focals lose the discrimination we need.** A screen that only
   separates {a,b} from {c}, m({a,b})=9/10, m(Θ)=1/10, gives
   Bel(b)=0, Pl(b)=1: interval width 1, a and b indistinguishable.
   Non-singleton focals are precisely "this screen cannot tell known-span
   from missing" — fusing such screens narrows intervals only where some
   screen already discriminates, i.e. where the ordinary sieve already
   worked. Data-processing: fused Bel/Pl is a function of screen outputs,
   so it contains no information beyond them.
4. **Conflict K is not a defect invariant (Zadeh paradox).** Screens
   m₁=(99/100,0,1/100), m₂=(0,99/100,1/100): K=9999/10000 and
   m₁⊕m₂=(0,0,1) — certainty in c, which both screens rated 1/100.
   Near-total conflict (the regime of contradictory screens on gap-1
   slices) makes 1/(1−K) blow up and the output an artefact of the
   normalisation, not a δ_class/saturation measure. Unnormalised
   (conjunctive/TBM) variants avoid the blow-up only by parking mass on ∅,
   which is again just "screens disagree", already known.

## Verdict

**KILLED.** DS fusion is either (singleton focals) Bayes reweighting of an
already-enumerated box — the existing sieve, no new generator, no proof —
or (coarse focals) information-losing interval arithmetic whose Bel/Pl
width is 1 exactly on the known-vs-missing distinction that matters.
Support cannot be created for a generator not already in the frame, and
conflict K is normalisation artefact (Zadeh), not δ_class. No live
sub-variant: Yager/Dubois–Prade/PCR rules only redistribute the same
conflict mass among the same focal sets, so obstructions 2–3 apply
verbatim. Do not re-run under "evidence theory / belief functions /
transferable belief model" names.

## Friction footer

- Friction: 163 moonshot files with gaps (76, 79, 85, 162, 168 absent/in
  flight) made distinctness checking a title-grep over 1–167; cheap
  (~1 min) but title-only — a DS-adjacent idea under a non-obvious title
  could be missed. Mitigation used: also grepped `dempster|shafer|
  choquet|sugeno|fuzzy` over moonshot files (no hits).
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
