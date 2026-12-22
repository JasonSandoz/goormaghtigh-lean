# swarm117 lane149 moonshot86 — Social choice: Arrow / Condorcet / Borda aggregation of prime "votes" for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m86_test.py`). **A killed moonshot is not progress:** H2 OPEN,
span gap 1 at t17 (4/5), t18 (10/11), C19 (5/6, missing functional
`c5+c6=1`), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grep for `condorcet|social.choice|borda|arrow.*impossib|prime.*vote|
voting` over `theories-h2.md`, `drafts/theories/`, `drafts/theories2/`
and `drafts/swarm117_moonshot*.md`: **0 genuine hits** (only `=>`
arrows in theories files). Not B1–B50, not theories/theories2, not
swarm117 moonshots present at lane start (1–75, 77, 80, 81, 83, 84;
76/78/79/82/85 absent, presumably in flight). Nearest neighbours are
distinct mechanisms: moonshot60 cooperative game theory
(Shapley/Banzhaf *allocation* of screen kills, not preference
aggregation), 70 no-regret/Nash learning, 28 Boolean Fourier, 18 ML
ranking of candidates (a learned scorer, no aggregation axioms).
None invokes Arrow/Condorcet/Borda/Kemeny.

## Idea

Each prime / local condition is a "voter"; each candidate (Mumford
pair `(u,v)` in a box, or abstract Selmer class) is an "alternative".
Voter `p` ranks candidates by a local score, e.g. how well `u | f-v²`
holds mod `p`, a local Selmer-row margin, or a Coleman-disk residual.
Aggregate the ballots by a social welfare function — pairwise
majority (Condorcet), Borda count, or Kemeny median ranking — and
read off the winner as the missing generator (C19: a class with
`c5+c6=1`), hoping aggregation extracts a global winner from cheap
local preferences without enumerating/testing the whole box, the way
an election extracts a winner without any voter knowing the outcome.

## Cheap test (run, `/tmp/m86_test.py`, seed 86)

(a) Condorcet cycle rate, uniform random rankings, 20,000 trials each;
(b) concrete Borda IIA violation; (c) Selmer tie accounting;
(d) ballot cost vs enumeration.

```
n=5 m=3 no_Condorcet_winner=0.071
n=9 m=3 no_Condorcet_winner=0.078
n=15 m=3 no_Condorcet_winner=0.080
n=9 m=5 no_Condorcet_winner=0.228
n=15 m=5 no_Condorcet_winner=0.235
n=25 m=7 no_Condorcet_winner=0.355
borda ABC {'A': 6, 'B': 7, 'C': 2} drop C {'A': 3, 'B': 2}
kerDim=5 classes=32 P(exact class by tie-break)=0.0312 P(missing coset)=0.5
kerDim=6 classes=64 P(exact class by tie-break)=0.0156 P(missing coset)=0.5
kerDim=11 classes=2048 P(exact class by tie-break)=0.0005 P(missing coset)=0.5
box=1000000 ballot_evals_at_15_primes=15000000 ratio_vs_enumeration=15
box=1619566080 ballot_evals_at_15_primes=24293491200 ratio_vs_enumeration=15
```

Cycles are not a corner case: already 23–36% at realistic
voter/candidate counts, and Borda's winner flips when a loser is
removed (IIA failure, test (b)) — so the "winner" depends on which
irrelevant box candidates were included in the ballot.

## Why killed (structural, three independent reasons)

1. **Arrow: the only well-behaved aggregation is a dictator prime.**
   Any social welfare function on ≥3 candidates satisfying unanimity
   (Pareto) and independence of irrelevant alternatives (IIA) is
   dictatorial (Arrow 1951). Transposed: if the aggregate ranking is
   to depend only on pairwise prime preferences (IIA — needed, since
   the box is an arbitrary truncation and test (b) shows non-IIA
   rules flip winners when box contents change) and respect unanimous
   local preference, then one prime's ballot *is* the outcome. That
   prime's local data is already a row of the Selmer matrix that
   produced kerDim 5/11/6; it contains no information about the
   missing coset beyond what is already imposed. Relaxing IIA
   (Borda/Kemeny) buys box-dependence — an artefact of truncation,
   not arithmetic — and Kemeny aggregation is NP-hard on top.
2. **The ballots cannot be cast without doing the search.**
   A ballot is a ranking of *all* candidates by a local score, so
   casting ballots at `n` primes over a box of size `B` costs `n·B`
   local evaluations (test (d): 15× the C19 deg12 w9 box of
   1,619,566,080 already exhausted with hits=0) — strictly more than
   the enumeration it was meant to replace, which moreover tests the
   exact condition `u | f-v²` rather than a proxy score. Restricting
   to a shortlist presupposes a shortlisting mechanism, which is the
   original problem. Speedup vs enumeration ≤ 1/n by construction.
3. **On abstract classes the election is a perfect tie.**
   The only candidate set that avoids enumeration is the Selmer
   kernel itself (32/64/2048 classes at t17/C19/t18). But every
   kernel class satisfies every local condition by definition — that
   is what the kernel *is* — so every prime voter is indifferent
   among all of them, all pairwise margins are 0, and any winner is
   pure tie-breaking: P(exact missing class) = 1/64 at C19 (test
   (c)), and even a lucky coset hit outputs a label, not the explicit
   Mumford pair `(u,v)` with exact divisibility that
   cond2/Coleman fusion consumes. Making voters non-indifferent
   requires a score that is not class-invariant, i.e. depends on the
   representative — then the election is over representatives, which
   is enumeration again (reason 2). Existence-vs-certificate wall,
   same as moonshots 31/34/36/83, in social-choice dress. It also
   says nothing about delta_class, so GRH labels are untouched.

## Verdict

**KILLED.** Do not dispatch. No salvageable fragment: "weight primes
by informativeness and sum local scores" is a heuristic scorer over
an enumerated box, already covered in spirit by moonshots 18/33/35,
and Arrow shows no aggregation axiom system turns local preferences
into new global information. The missing ingredient is a class-
invariant local score that separates the missing coset from the known
span; Selmer theory says local conditions provably do not.

## Friction footer

- Friction: first grep for `arrow` matched every `=>` in theories
  files; novelty greps need the mechanism phrase (`arrow.*impossib`,
  `condorcet`, `borda`), not the bare surname. Rule kept from
  moonshot25/54.
- Friction: cheap test first run backgrounded past 10s (120k trials ×
  pairwise permutations in pure Python, 29s); result recovered from
  the background completion, not re-run. Rule: cap simulation trials
  so the test finishes inside the foreground yield, or pass a larger
  `yield_ms` up front.
- Friction: moonshot numbers 76/78/79/82/85 were absent from
  `drafts/` at lane start (presumably in flight), so distinctness is
  against files present; the 0-hit mechanism grep makes collision
  unlikely but not impossible.
- No Lean/GHA/git touched, per brief; only this file written.
