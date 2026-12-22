# swarm119 moonshot138 (swarm117 series) — Counterexample-guided inductive synthesis (CEGIS / SyGuS) of the missing Mumford generator

Status: **KILLED as a missing-generator producer / proof route** (cheap
spec-shape + counting + oracle test below). No Lean/GHA/git used.
Ceilings unchanged: H2 OPEN, delta_paid=0, closes=0.

## Distinctness

Grep 2026-12-21 over `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`drafts/theories/*.md`, `drafts/theories2/*.md` for
`CEGIS|SyGuS|program synthesis|inductive synthesis|counterexample-guided`:
only hit is this file's own title stub. So not B1–B50 and not swarm117
moonshots 1–137 as far as those greps show (135–137 not on disk when
checked; titles to 134 enumerated). Nearest neighbours, different
mechanisms: moonshot7 CDCL/SMT bit-blasting (direct existential solving —
see §2, CEGIS collapses to it), moonshot12 Gröbner/XL (algebraic solving),
moonshot37 e-graph equality saturation (rewriting a known expression),
moonshot54 Kolmogorov/MDL prior (compression as prior, no synthesis loop),
moonshot18 ML surrogate (learned ranking), moonshot99 symbolic regression
(fit a formula to cross-slice data — regression on examples, not
specification-driven synthesis with a verifier). None is CEGIS: a learner
proposes a program from a grammar, a verifier checks it against a formal
specification on all inputs, and each counterexample input is fed back to
constrain the next proposal (Solar-Lezama et al.; SyGuS-IF standardises
the spec format).

## The moonshot as posed

Grammar = small expressions/programs generating a Mumford coefficient
vector `c` (hence `u_c`, with `v^2 ≡ f_t (mod u_c)`) whose Selmer-kernel
coordinates satisfy the missing functional `w·coords = 1` on a gap-1
slice (C19 span 5/6 in current ledger terms). Learner proposes a short
program; verifier runs the exact screen (divisibility + coords); a
failing prime/coefficient counterexample refines the learner. Hope: the
missing generator has a short generating program (structure the raw box
search cannot see), and CEGIS finds it in far fewer iterations than the
box size — synthesis economics cracking the last gap.

## Cheap test (run, <1s, pure Python, seed 138)

1. **Spec-shape collapse (structural).** CEGIS needs a specification of
   the form `∀ inputs x, φ(x, P(x))` — a program that must behave
   correctly on *every* input, so a counterexample is an input. Here
   there is no input variable: the spec is a single existential
   `∃ c ∈ box, P(c)`. With no `x`, the "verifier" either accepts the
   proposed `c` (done — that is just a hit in the box) or rejects it,
   and the only counterexample available is "`c` itself fails", i.e.
   elimination of one candidate. Inventing inputs (prime screens `p`,
   program maps `p ↦ c_p`) does not help: correctness must hold for the
   *one* true generator simultaneously at all `p`, so a `p`-dependent
   output is either constant (back to existential search) or unsound.
   The synthesis problem is therefore exactly the existential problem
   already staffed as moonshot7 (SMT) / moonshot12 (Gröbner); CEGIS
   adds a loop around it, not a new constraint.
2. **Oracle lower bound (exact).** Treated black-box — which is what a
   counterexample-only learner sees — a predicate with one survivor in
   a box of size `N` forces any adaptive algorithm, CEGIS included, to
   `(N+1)/2` expected proposals under a uniform prior, `N` worst case.
   Toy check (survivor position in a random ordering is exactly
   Uniform{1..N}): N=1000 mean 502.8 (theory 500.5); N=100000 mean
   49947.3 (theory 50000.5), 20k trials each. The CEGIS promise —
   ~log₂N iterations (10 / 17 / 31 for the C19 deg17 w7 |3| box
   N=2,110,524,416 from `swarm116_moonshot_ledger.md`) — requires each
   counterexample to *generalise*, eliminating a constant fraction of
   the version space. That needs order/monotonicity structure (binary
   search) or input-output structure (real synthesis). Modular screen
   failures have neither: `u_c ∤ (v^2−f_t)` at one `c` implies nothing
   about neighbours, so sound generalisation is unavailable and
   unsound generalisation can prune the survivor — fatal for a proof.
3. **Counting / compression must be real.** All binary programs of
   length ≤L number ≤2^{L+1}−1, hence name at most that many distinct
   candidates. Against the ledger box N=2,110,524,416 (log₂N≈30.98):
   L=20 covers fraction 0.000994 of the box, L=24 → 0.0159,
   L=25 → 0.0318, L=28 → 0.254. So a "short program" hit requires the
   missing generator to lie in a ≤3% (L≤25) compressible subset — an
   extra structural hypothesis with no evidence, and searching for the
   shortest such program is precisely moonshot54's MDL/Kolmogorov
   problem (undecidable unbounded; bounded version is the same hard
   search). CEGIS does not manufacture the compression; at best it
   presupposes it.
4. **Verifier is not the bottleneck.** Checking `P(c)` is the existing
   cheap screen; the expensive half is proposing `c`. CEGIS splits
   learner/verifier but total work is lower-bounded by the proposal
   search in (2), so the split buys nothing here — unlike genuine
   synthesis, where the verifier's counterexamples carry input-space
   information that shrinks the program space superlinearly.

## Verdict

KILLED. Do not staff. CEGIS/SyGuS cannot create a generator, a span
vector, or a δ_class payment: with no input variable it collapses to
the already-staffed existential search (moonshots 7/12), its
counterexamples cannot soundly generalise over modular screens, and
its only possible edge — a short generating program — is an unevidenced
compression hypothesis already owned by moonshot54. Salvages are other
lanes under their own names: synthesising a faster *screen/checker*
program is compiler work (moonshot37/55 territory), synthesising a
candidate *ordering* is moonshot18. closes=0, no change to
% unconditional / % LTS.

## Friction footer

- Friction: first toy simulation shuffled a 100k list 2000 times and
  backgrounded past 10s; killed it and sampled the survivor position
  directly (exactly Uniform{1..N}), same statistic in <0.1s. Rule:
  simulate the sufficient statistic, not the mechanism, when they are
  provably equal — and state the equality in the note.
- Friction: moonshots 135–137 and 134 were title-only/absent on disk,
  so distinctness rests on title enumeration to 134 plus full-text
  keyword grep; a 135–137 lane could in principle claim CEGIS first.
  Rule (kept from moonshot131): grep keywords across full texts, and
  name the not-on-disk numbers explicitly rather than claiming 1–137
  were all read.
- No Lean/GHA/git touched, per brief. Test was local Python, <1s
  (after the killed first attempt above).
