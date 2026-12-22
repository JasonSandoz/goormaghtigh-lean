# swarm117 lane43 moonshot7 — CDCL/SMT bit-blasting of the existential quadratic system for the C19 missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp`). **A killed moonshot is not progress:** H2 OPEN, C19 span
5/6, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1,2,3,4,6}.md` (5 did not exist at
writing) for: `SAT solver`, `SMT`, `bit-blast`, `CDCL`,
`constraint programming`, `backtracking`, `existential theory`,
`integer programming`. **Zero hits** for the mechanism below
(`ILP` hits are theories t04, a different lane). Distinct from
moonshot1 (square sieve), moonshot2 (GA/hill-climbing on the
norm-screen fitness — stochastic local search, no exact solver,
no clause learning), moonshot3 (determinant method), moonshot4
(Vieta jumping), moonshot6 (affine sieve). Adjacent but distinct,
already-listed: exhaustive Mumford-u boxes with norm screen
(crack19–101 — enumeration, no inference), LLL/BKZ certificates
(theories t11).

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18, span 5/6, missing
functional `c5+c6=1`. A closing generator is a monic Mumford `u`
(deg `m`, coeffs in a box, say `m=14`, `c_i ∈ [−3,3]`, box
`7¹⁴ ≈ 6.8×10¹¹`) with `u | v²−f` for some `v`, `deg v < m`.

Moonshot: don't enumerate and don't hill-climb — **hand the whole
existence question to a CDCL SAT / bit-vector SMT solver** via the
existential encoding

  `v² − f = u·q`,  `deg q = 37−m`,

38 coefficient equations (deg 0…37), unknowns `c` (m), `v` (m),
`q` (37−m+1), bit-blasted with Tseitin multipliers/adders.
CDCL clause learning is spectacularly good at some needle-in-box
combinatorial searches (Schur numbers, Ramsey, Pythagorean
triples — all solved by SAT where enumeration was hopeless), and
the encoding looks small: at `m=14` only 52 integer variables,
465 multipliers. If learned clauses capture the norm-screen
structure implicitly, the solver could find the missing generator
(or prove the box empty) in hours where enumeration needs
`~10¹¹` screened candidates. Same encoding would apply to the
t17/t18/C19 gap-1 slices generally.

## Cheap test (run here, python3, seconds, EXIT:0)

No SAT/SMT solver is installed on this box (checked: no
minisat/cadical/kissat/z3/cvc5 binaries, no `z3`/`pysat`/`ortools`
python modules), so the cheap test attacks the two things that
decide whether installing one is even worth a dispatch:
encoding size at honest bit widths, and propagation structure.

1. **Honest bit widths blow up the "small" encoding.** `c_i` are
   3-bit, but `q` and the remainder `r = f mod u` are not small:
   worst-case long-division bounds at `m=14`, `|c_i|≤3` give
   `max|q| ≤ 2.8×10¹⁴` (48 bits), `max|r| ≤ 1.1×10¹⁵` (50 bits),
   hence `|v_i|` up to `~2²⁵`. So the 465 multipliers are
   ~25–50-bit multipliers: order `10⁶` AND gates before adders,
   several million Tseitin clauses. Encodable, but this is
   arithmetic-circuit territory, where CDCL is notoriously weak
   (bit-blasted factoring stalls around ~100-bit semiprimes; here
   the free unknowns are 14 coefficients ≈ 39 bits, but every
   constraint routes through 50-bit multiplier chains).
   Truncating widths to make it tractable (e.g. assuming
   `|v_i| ≤ 15`) makes the encoding **incomplete**: nothing
   bounds the missing generator's `v` coefficients that tightly,
   so an UNSAT answer would prove nothing about the box.

2. **Propagation structure is maximally hostile (exact test).**
   CDCL wins when partial assignments force many variables.
   Randomized finite-difference dependency analysis over
   `F_p` (`p=1000003`, 30 trials): at both `m=7` and `m=14`,
   **every** remainder coefficient `r_i` depends on **all**
   `c_j` (7/7 and 14/14). Consequently, for every proper subset
   `S` of assigned coefficients — even `|S|=13` of 14 — the
   number of remainder equations fully determined is **0**;
   all 14 equations become checkable only at `|S|=14`. There is
   no partial-assignment gradient for unit propagation or clause
   learning to exploit at the coefficient level, mirroring
   moonshot2's pseudorandom fitness landscape (42% symbol flips
   per mutation) at the exact-solver level. The solver would
   effectively enumerate the `7¹⁴` box through its branching
   heuristic, paying circuit overhead per node instead of the
   banked batch norm screen's vectorised cost.

## Verdict: KILLED (as a dispatch-worthy route)

The encoding is compact in variables but not in honest bit
width, incomplete if truncated, and — decisively — has zero
partial-propagation structure: no equation constrains anything
until every coefficient is assigned, which is exactly the regime
where CDCL degenerates to expensive enumeration. Do not staff:
no solver install, no encoding build. Revival condition (only
one): a reformulation with genuine intermediate constraints —
e.g. incremental norm-mod-p screens as auxiliary clauses with
proven propagation — which would be a different moonshot and
would need its own cheap test showing nonzero forced-variable
fraction under partial assignment on the `m=7` calibration box
(where hits `u=y⁷−y⁶−1` etc. are known) before any `m=14` run.
Nothing here moves span, delta, or closes: H2 OPEN, C19 5/6,
delta_paid=0, closes=0.

## Friction footer

- Friction: moonshot5 did not exist at writing, so distinctness
  vs 5 is by construction-timing, not inspection; parent should
  eyeball 5 vs this lane (SAT/SMT) when both land.
- Friction: no SAT/SMT solver on the box meant the cheap test
  had to be structural (dependency + bit-width census) rather
  than an actual solver run; the structural kill is strong
  (0/14 equations determined at |S|=13) but is a proxy.
- Rule candidate: moonshot briefs should name which sibling
  moonshot files existed at dispatch, so lanes don't re-grep
  for distinctness against files still being written.
