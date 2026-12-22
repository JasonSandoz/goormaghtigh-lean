# swarm119 moonshot149 (swarm117 series) — Gale–Shapley deferred acceptance / stable matching of primes to candidate cosets for the missing generator

Status: **KILLED (cheap, structural + exact toy).** No Lean/GHA/git.

## Target recap (self-contained)

Hard slices (t17, t18, C19) have orbit-divisor span gap 1: known
divisors span a codimension-1 subspace of the relevant
$\mathbf{F}_2$-Selmer/kernel space (dims 5, 11, 6 resp.; spans
4/5, 10/11, 5/6), and one further generator — a discrete
$\mathbf{F}_2$ vector, equivalently a Mumford pair $(u,v)$,
$u \mid v^2 - f_t$, surviving all finite prime screens — is missing.
A moonshot must *produce* that vector (or prove it need not exist),
not re-encode known local data or re-run the box search in costume.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–148 (titles in
`drafts/swarm117_moonshot*.md` grepped at check time; 145–148 were
title-only/DRAFT, so distinctness vs those is by title). Nearest
neighbours, different mechanisms: 60 cooperative game theory
(Shapley *value*/Banzhaf allocation of screen kills — despite the
shared surname, not Gale–Shapley deferred acceptance), 70 no-regret
learning / Nash equilibrium, 86 social choice (Arrow/Condorcet/Borda
aggregation of prime votes), 131 Gittins optimal stopping for screen
allocation, 74 matroid intersection / transversal matroids (a
matching *existence* theory, but no two-sided preferences, blocking
pairs, or deferred-acceptance dynamics). None uses two-sided
matching markets, stability/blocking pairs, or the
proposer-optimal stable matching. This lane does, and kills it.

## The moonshot (steelman)

Treat the finite prime screens as one side of a matching market and
candidate coset representatives (Mumford pairs modulo the known
span) as the other. Each prime $p$ ranks candidates by local
compatibility (e.g. Hilbert-symbol defect at $p$, bad-root count,
distance to the local Selmer condition); each candidate ranks
primes by how nearly it passes there. Run Gale–Shapley deferred
acceptance: primes propose down their lists, candidates hold the
best offer so far and reject the rest. The output is the
proposer-optimal *stable* matching — no prime–candidate pair both
prefer each other to their assigned partners (no blocking pair).
Steelman claim: an unblocked candidate is one no prime can
"object" to, i.e. a survivor of all screens; stability is a global
certificate obtained in $O(n^2)$ proposals instead of exhaustive
box enumeration, and the distinguished prime's partner (or the
candidate matched last / never rejected) is the missing generator.

## Cheap test (run, python3, seconds, EXIT:0)

1. **Stability is a property of invented preferences, not of the
   arithmetic (invariance kill).** Deferred acceptance is a
   function of the two preference profiles alone. The Selmer data
   supply no canonical total orders: local compatibility at $p$ is
   pass/fail (a Hilbert symbol is $\pm1$), so every ranking of the
   passing candidates, and every candidate-side ranking of primes,
   is an arbitrary tie-break we invent. Toy (exact, 3 primes × 3
   candidates, candidates 0,1 in the known span, 2 the missing
   complement, candidate preferences fixed): profile A gives
   prime→candidate matching $[2,0,1]$, profile B — same candidate
   set, same span, same screen pass/fail data, only tie-breaks
   permuted — gives $[0,1,2]$. Both have **zero blocking pairs**
   (verified by brute force). The natural readout "distinguished
   prime $P_0$'s partner" flips from the missing candidate 2 to
   the in-span candidate 0. A readout that changes under
   relabelling of data the arithmetic does not contain cannot
   certify the span complement.
2. **Existence is unconditional, so stability certifies nothing.**
   Gale–Shapley *always* returns a stable matching, including on a
   full-span slice where no missing generator exists (toy: same
   run, all candidates declared in-span, still returns $[2,0,1]$
   with no blocking pairs) and including when every candidate
   fails some screen. "No blocking pair" therefore cannot be
   equivalent to "passes all screens": the theorem guarantees the
   former in cases where the latter is false for every candidate.
   Conversely, if preferences are engineered so that blocking
   *does* encode screen failure exactly, then building the
   preference lists requires evaluating every screen on every
   candidate — the exhaustive Mumford-box search itself, with
   deferred acceptance as $O(n^2)$ decoration on top. Either the
   preferences encode the answer (circular) or they don't
   (stability is meaningless). No middle setting exists, because
   pass/fail is one bit per (prime, candidate) and a total order
   needs $\log_2(n!)$ bits of which arithmetic supplies none.
3. **Cardinality/type mismatch.** A matching is a bijection
   primes ↔ candidates; the missing object is a single
   $\mathbf{F}_2$ vector in a 1-dimensional quotient. The market
   must be padded with dummy primes/candidates to square sizes,
   every candidate gets matched to *something* (in-span ones
   included), and extracting "the" generator needs an extra
   readout rule (whose partner? last matched? never rejected?)
   that the theory does not supply and point 1 shows is
   tie-break-sensitive. Many-to-one variants (hospitals/residents,
   quotas, couples, matching with contracts) inherit all three
   defects: preferences remain invented, stability remains
   unconditional, readout remains arbitrary. Strategy-proofness /
   truthfulness results are about incentives of agents; primes
   have none, and no theorem links incentive properties to Selmer
   membership.

## Verdict

**KILLED.** Deferred acceptance computes a stable matching for
*any* preference profile, so stability cannot certify screen
survival or span-complement membership; the preferences themselves
are either arbitrary tie-breaks (output flips, toy above) or an
encoding of the full screen evaluation (circular — that evaluation
is the search). No producer, no new constraint, nothing to
formalise. Salvage: none. Do not revisit via stable roommates,
top-trading cycles, kidney-exchange chains, or school-choice
mechanisms — same invented-preferences / unconditional-existence
obstruction.

## Friction footer

- Friction: moonshots 145–148 were title-only/DRAFT when checked,
  so distinctness vs the newest lanes is title-level only; a
  one-line title registry would make this O(1). Rule applied:
  grep all `swarm117_moonshot*.md` titles before choosing, write
  this file's title first, then fill. Extra trap dodged: moonshot
  60's "Shapley" is the Shapley value, not Gale–Shapley — surname
  collision makes title-grep distinctness checks false-positive;
  read the neighbour's title in full, not just the keyword.
- No Lean/GHA/git run, per brief; cheap test is pure python3,
  seconds, EXIT:0.
