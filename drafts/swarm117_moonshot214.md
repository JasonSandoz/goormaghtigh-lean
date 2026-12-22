# swarm129 moonshot214 (swarm117 series) — Hidden Markov model / Viterbi–Baum–Welch decoding of prime screens for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–213 on disk; 213 = Sard/Thom
transversality) for `hidden markov|viterbi|baum.welch|forward.backward`
= 0 hits; same grep over `drafts/theories/`, `drafts/theories2/`
(B1–B50 territory) = 0 hits. Nearest neighbours, different
mechanisms: moonshot66 (score-based diffusion sampling), 70
(no-regret/Nash), 114 (e-values/test martingales), 131 (Gittins
optimal stopping), 164 (conformal prediction), 167 (GP Bayesian
optimisation) — none is a latent-state sequence model with
forward–backward/Viterbi decoding or EM (Baum–Welch) parameter
estimation. This lane: HMM decoding.

## The idea

Treat the auxiliary-prime screens as an observation sequence and
the coset `φ(x)∈{0,1}` of an unknown candidate as a hidden state.
Train emission probabilities `P(screen outcome | φ)` on the known
orbit divisors, run Viterbi/forward–backward to decode the most
likely hidden state behind a passing screen sequence, and read off
"a screen-good `φ=1` generator exists" (C19; same shape t12).
Baum–Welch (EM) variant: learn the emissions unsupervised from
screen-outcome sequences over the Mumford box.

## Cheap test (run, exact, `/tmp/m214.py`, EXIT:0)

C19-shaped model `X=F2^6`, `φ=c5+c6`, known span `S=ker φ`,
`|S|=32`, `φ=1` coset 32 points. Two worlds: A, screen-good set
`G=S∪{x*}`, `φ(x*)=1` (`|G|=33`); B, `G=S` (`|G|=32`, worst case
consistent with current data). Training data in both worlds is
identical — that is the gap: labelled examples only from the
`φ=0` side (32 pass / 0 fail), `φ=1` class 0 pass / 0 fail.
Exact rational arithmetic (`Fraction`), Laplace smoothing:

```
|X|=64 |ker phi|=32 |phi=1 coset|=32
A_good_missing_exists |G|=33 P(pass|phi0)=33/34 P(pass|phi1)=1/2 posterior_phi1_given_pass=17/50 MAP=phi0
B_no_good_missing     |G|=32 P(pass|phi0)=33/34 P(pass|phi1)=1/2 posterior_phi1_given_pass=17/50 MAP=phi0
balanced pi=1/4 posterior=1/4 equals_prior=True
balanced pi=1/2 posterior=1/2 equals_prior=True
balanced pi=3/4 posterior=3/4 equals_prior=True
MAP flip threshold pi* = 33/50  (pure prior choice, no data)
Beta(a,a) MAP P(pass|phi1) = 1/2  for a=1/10, 1, 10
phi1 candidates to screen for training labels = 32 = full coset sieve
```

## Why it dies (empty-class / circularity, exact in the model)

1. **The class to be decoded has zero training examples, by
   definition of the gap.** `P(pass|φ=1)` MLE is `0/0` — undefined;
   every symmetric prior/smoothing returns exactly `1/2`
   (Beta(α,α) MAP `=1/2` for all α, checked α=1/10,1,10). The
   posterior is then prior-driven: with balanced `φ=0` training it
   equals the prior π *exactly* for every π; with good-only
   training it is `17/50<1/2` at π=1/2, so MAP/Viterbi decodes
   `φ=0` — "no missing generator" — in world A where one exists.
   The verdict flips only at prior π*=33/50, a number containing
   no screen arithmetic. Identical output in worlds A and B: the
   decoder cannot distinguish existence from non-existence.
2. **Labelling the `φ=1` class is the original problem.** Getting
   even one labelled good `φ=1` example *is* finding the missing
   generator; getting the full emission row means screen-evaluating
   all 32 coset candidates in the model (the whole coset sieve in
   reality), after which Viterbi's `O(k·2²)` is pure overhead on
   an answer already known. Baum–Welch does not escape this: EM
   on unlabelled sequences can only fit a two-component mixture to
   outcomes we computed by screening, and component identity
   (`φ=1` vs `φ=0`) is unidentifiable up to label-switching without
   the missing labelled example — plus `φ(x)` for any *named* `x`
   is already known exactly, so there is no latent variable left
   to decode; the unknown is existence over the box, which is not
   a state in any sequence.
3. **Wrong output type regardless.** A posterior/MAP label is not
   a divisor, not a span certificate, and pays 0 toward span,
   saturation, cond2, Coleman, or δ_class; no Lean-checkable
   artefact.

Do not retry with more hidden states (subdividing `φ=1` keeps
every subclass at 0 labelled good examples), semi-supervised /
self-training variants (pseudo-labels are the prior restated),
CRF/neural sequence decoders (same empty class, more parameters
fit to it), or as a search prior (a prior identical in worlds A
and B carries zero information about which world we are in).

Salvage: none for H2.

`RESULT swarm129_moonshot214 theory=hmm_viterbi_baum_welch_decoding novel=1 phi1_training_examples=0 posterior_A=17/50 posterior_B=17/50 MAP_flip_pi=33/50 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness was clean (0 hits incl. 213,
  which landed in parallel as Sard/transversality — checked its
  title before running the test, no collision).
- The kill is structural (empty class), so no parameter tuning
  was wasted: exact fractions show posterior = prior / 17/50
  identically in both worlds, and the flip threshold 33/50 is
  visibly data-free.
- Recurring shape worth naming in future briefs: any method whose
  input is only known-side data is world-A/B invariant; check
  that first before formalising the method.
