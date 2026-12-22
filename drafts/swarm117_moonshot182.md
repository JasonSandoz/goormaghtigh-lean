# swarm119 moonshot182 (swarm117 series) — Malliavin calculus / Girsanov / Clark–Ocone integration by parts on Wiener space for the missing generator

Status: **KILLED (cheap, exact; domain-of-derivative obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a
tested-and-killed moonshot. Verdict is slice-independent, so no
span figure is quoted or needed.

## Target / pitch

The missing generator is one explicit Mumford pair / divisor class
outside the known orbit-divisor span on a gap-1 slice, or a
certificate none exists in the box (saturation). Pitch: embed the
Mumford box / prime-screen survivor set in Wiener space, let
`F = 1{missing-generator survivor}`, and use Malliavin calculus:
(i) integration by parts `E[F δ(u)] = E[⟨DF, u⟩]` to convert the
counting question into a derivative computation; (ii) Hörmander
hypoellipticity / existence of a smooth density for `F` to force
`P(F=1) > 0`; (iii) Clark–Ocone
`F = E[F] + ∫ E[D_tF | ℱ_t] dW_t` to read the survivor off the
martingale integrand; (iv) Girsanov change of measure to tilt
toward survivors and amplify a rare coset into visibility.

Distinct from B1–B50 and swarm117 1–181: grep
`malliavin|girsanov|clark-ocone|hörmander|wiener space|skorokhod`
over `drafts/swarm117_moonshot*.md drafts/theories/*.md
drafts/theories2/*.md` hits only this file's title. Nearest
neighbours are different mechanisms: rough paths / Lyons
signature (107 — pathwise deterministic integration, no Wiener
measure or derivative), score-based diffusion sampling (66 —
generative SDE, no integration-by-parts certificate),
Bakry–Émery / log-Sobolev (137 — semigroup gradient bounds on
the box, not Malliavin `D` on Wiener space), Jarzynski/Crooks
(130 — fluctuation-theorem free-energy estimation; path-measure
reweighting, but no Malliavin derivative, Clark–Ocone integrand,
or density argument).

## Cheap test (exact, run this lane, <1s Python)

1D core of the obstruction. Approximate the survivor indicator
by a ramp `F_ε`: 0 for `x<0`, `x/ε` on `[0,ε]`, 1 after. Then
`DF_ε = 1/ε` on `[0,ε]`, so `‖DF_ε‖₂² = ε·(1/ε)² = 1/ε`
exactly:

```
eps=1e-0  ||DF_eps||_2^2=1       eps=1e-4  ||DF_eps||_2^2=10000
eps=1e-1  ||DF_eps||_2^2=10      eps=1e-5  ||DF_eps||_2^2=100000
eps=1e-2  ||DF_eps||_2^2=100     eps=1e-6  ||DF_eps||_2^2=1000000
eps=1e-3  ||DF_eps||_2^2=1000
N=2 Var=1/4, N=256 Var=255/65536, a.e. derivative=0 throughout
RESULT moonshot182 ramp_norm2=1/eps->inf var=O(1) ae_deriv=0 girsanov_null_preserving=1
```

## Why it dies

1. **`F` is not in the domain.** Any embedding of the finite box
   makes `F` piecewise constant on cells: a.e. derivative 0, yet
   `Var(F) = p(1-p) > 0` if a survivor exists (table above). The
   distributional derivative is a surface measure on cell walls,
   not an `L²` function, so `F ∉ 𝔻^{1,2}` and integration by
   parts / Clark–Ocone do not apply to `F` itself. Applying them
   naively to the a.e. derivative would "prove" `Var(F)=0` —
   i.e. it would falsely certify saturation. The formula's
   hypothesis is exactly what fails.
2. **Smoothing destroys the constants.** Resolving one cell from
   its neighbours forces ramp width `ε` below cell spacing, and
   `‖DF_ε‖₂² = 1/ε → ∞` while `Var` stays `O(1)`. Every
   Malliavin bound (density estimates, IBP error terms,
   Hörmander inverse-covariance moments) inherits this blow-up,
   so no `ε`-uniform certificate distinguishes "one survivor"
   from "none" — the two cases differ only inside the ramp,
   where the derivative is largest. In `d` box dimensions the
   same wall-area/volume scaling applies per coordinate.
3. **Density argument is backwards.** `F` is Bernoulli-valued;
   it has no density w.r.t. Lebesgue measure whether or not a
   survivor exists. Hörmander smoothness would apply to a
   genuinely diffusive observable, not to an indicator of a
   discrete coset — smoothing the observable changes the
   question to one about the smoothing kernel.
4. **Clark–Ocone is circular.** The integrand
   `E[D_tF_ε | ℱ_t]` is (in the limit) the conditional
   probability of a survivor given partial coordinates — i.e.
   survivor counts in sub-boxes. Computing it is the original
   enumeration, repackaged as a stochastic integral.
5. **Girsanov cannot create or certify mass.** `Q ≪ P` preserves
   null sets: tilting never makes a nonexistent survivor appear,
   and if `P(survivor)=1/N`, evaluating `E_Q[1_A]` through the
   likelihood ratio requires summing the ratio over `A` — again
   the counting problem, now with variance inflated by the tilt.
   A tilted sample that hits a survivor is just a found
   candidate (checkable directly, no Malliavin content); a
   tilted sample that misses certifies nothing.

No salvage as a filter: the only computable quantities
(smoothed derivative norms, tilted hit rates) are monotone
repackagings of sub-box survivor counts already available to
the existing screens, with worse constants. Do not re-staff
under Skorokhod-integral, anticipating-calculus, or
Malliavin–Stein relabellings — same domain obstruction.

## Friction footer

- Title-first write worked: file existed with its title before
  any test ran, so a timeout would still leave a labelled stub.
- Distinctness grep initially matched this file itself (title
  written first); rule: exclude the lane's own file, or grep
  before writing the title and record that order — here the
  only hit was moonshot182.md, which is the proof of novelty,
  but it reads as a false positive at a glance.
- Guessed: nothing about slice spans (deliberately unquoted;
  ledger/status figures for t17/t18 have moved recently and the
  kill does not depend on them). The `1/ε` blow-up and variance
  figures are exact rational arithmetic from the test above.
