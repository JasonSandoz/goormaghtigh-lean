# swarm119 moonshot173 (swarm117 series) — Shannon rate–distortion / information bottleneck (R(D), Blahut–Arimoto) compression of prime screens for the missing generator

Status: **KILLED (cheap, exact toy + distortion/support obstruction).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: view the Mumford box Θ with prime-screen outcomes as a source X,
choose a reproduction alphabet Ŷ of compressed screen summaries and a
distortion d(x,ŷ), and compute Shannon's rate–distortion function

  R(D) = min_{p(ŷ|x): E d(X,Ŷ) ≤ D} I(X;Ŷ)

by Blahut–Arimoto iteration; equivalently the information bottleneck
min I(X;T) − β I(T;Y) for a bottleneck variable T of screens Y.
Hope: an optimal low-rate codebook ŷ* either isolates the missing coset
(a codeword = the missing generator, found by compression rather than
enumeration) or R(D) at the distortion that forbids known/missing confusion
certifies saturation, with the R(D) slope −β as a δ_class-style defect meter.

Distinct from prior lanes: Fisher–Rao information geometry (147 — Riemannian
geometry of a parametric likelihood, no lossy coding), seeded extractors /
leftover hash (151 — randomness extraction, lossless-in-spirit), compressed
sensing ℓ₁ (29 — sparse linear recovery), streaming sketches (75 — linear
summaries), Dempster–Shafer fusion (169 — evidence theory), GP-Bayes-opt
(167), conformal sets (164), and B1–B50 / theories t01–t25 / theories2
(none is rate–distortion theory; grep `rate.distortion|information
bottleneck|blahut|wyner` over moonshot+theories files: no hits — the
"Slepian" in moonshot155 is Gaussian comparison, a different mechanism).

## Cheap test (exact/numeric, run this lane, <1s Python)

1. **Lossy ⇒ exactly the confusion we must not make.** Binary uniform
   source, Hamming distortion: R(D) = 1 − h₂(D), giving R(0)=1.000000,
   R(0.01)=0.919207, R(0.05)=0.713603, R(0.1)=0.531004, R(0.25)=0.188722,
   R(0.5)=0 bits/symbol. Every bit saved below the lossless rate is bought
   with D>0 probability of reproducing the wrong symbol. Ternary frame
   {a=known-span, b=missing, c=other} uniform: lossless rate log₂3=1.584963
   bits; merging b into a (the only compression that touches our question)
   costs H= h₂(1/3)=0.918296 bits, saving exactly 2/3 bit, at
   P(reproduce b as a)=1/3. I.e. the rate saving *is* the known-vs-missing
   confusion probability, by construction. A codebook that cannot tell b
   from a cannot output b, and cannot certify b absent: both readings are
   the same codeword.
2. **Lossless on the distinction ⇒ no saving, full enumeration.** Forbidding
   known/missing confusion is D=0 on that pair, so R = H(X) over the box:
   the "compression" must retain every candidate's identity, i.e. evaluate
   screens on the whole Mumford box — the enumeration/sieve we wanted to
   avoid, with weights attached. There is no intermediate D that helps:
   D>0 merges (kill 1), D=0 enumerates. R(D) is a tradeoff curve between
   two things we already have, not a third thing.
3. **Blahut–Arimoto needs the answer as input, at quadratic cost.** BA
   iterates a transition matrix p(ŷ|x) over |Θ|×|Ŷ| entries and needs the
   source distribution p(x) and distortion matrix d(x,ŷ) for every box
   element x. Toy box 2²⁰ with Ŷ=Θ: 2⁴⁰≈1.10×10¹² entries; 2³⁰: 2⁶⁰≈
   1.15×10¹⁸; real box vastly larger. Shrinking Ŷ reintroduces kill 1.
   And p(x) itself is unknown exactly where it matters: assigning the
   missing generator prior mass requires already knowing it exists in Θ
   with a Mumford pair — support cannot be created by coding (same
   obstruction as moonshot169, here via I(X;Ŷ) ≤ H(X): data processing,
   Ŷ is a stochastic function of screen data, so it contains no divisor
   the screens did not already determine).
4. **Output type mismatch / slope is not a defect invariant.** The optimiser
   is a stochastic encoder p(ŷ|x), not a divisor class, Mumford pair, or
   saturation certificate; rounding its argmax codeword to a candidate is
   just MAP reweighting of enumerated candidates (the sieve). The slope
   β=−R′(D) depends on the arbitrary choice of distortion d and prior p(x)
   (rescale d and β rescales; change p(b) and R moves), so it is not an
   intrinsic δ_class/saturation quantity — two analysts with different
   d get different "defects" for the same slice.

## Verdict

**KILLED.** Rate–distortion / information bottleneck is a principled way to
*throw away* exactly the known-vs-missing distinction the gap-1 problem
needs preserved: any rate saving is paid in confusion probability (exact
toy: 2/3 bit saved ⇔ P(confuse)=1/3), and refusing the confusion forces
lossless rate H(X), i.e. full box enumeration. Blahut–Arimoto additionally
needs p(x), d(x,ŷ) over the whole box (quadratic matrix, support for the
missing generator assumed, not produced), and its output/slope are
encoder/distortion artefacts, not a generator or δ_class. No live
sub-variant: Wyner–Ziv / distributed coding, IB variants (deterministic,
multivariate), and ε-entropy/metric-entropy versions all optimise the same
I(X;Ŷ) subject to the same distortion, so kills 1–3 apply verbatim.
Do not re-run under "lossy compression / bottleneck / R(D)" names.

## Friction footer

- Friction: distinctness required title-grep over moonshot1–172 plus
  keyword grep (`rate.distortion|information bottleneck|blahut|wyner`);
  the only near-hit was moonshot155's "Slepian" (Gaussian comparison),
  a false friend for Slepian–Wolf — noted in-file to prevent a future
  lane conflating them. Moonshots 170–171 absent/in flight at check time,
  so distinctness vs those two is title-unverifiable; mechanism here
  (lossy coding) is far from recent lanes' titles, risk accepted.
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
