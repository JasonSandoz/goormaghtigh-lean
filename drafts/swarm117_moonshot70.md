# swarm117 lane133 moonshot70 — Game theory: no-regret learning / Nash equilibrium for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m70_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0, closes=0,
all GRH labels whole.

## Distinctness

Grep for `nash|no-regret|multiplicative weights|fictitious play|
game.theor|equilibrium|regret minimization|hedge algorithm` over
`theories-h2.md`, `drafts/theories/`, `drafts/theories2/` and
`drafts/swarm117_moonshot*.md` (1–62, 67 present): **0 hits**.
Not B1–B50, not theories/theories2, not swarm117 moonshots 1–69
(nearest neighbours are distinct mechanisms: moonshot2 GA/hill-climbing,
24 belief propagation, 35 MCTS, 45 simulated annealing, 51/53 graph
cuts — none is a two-player equilibrium / regret-minimisation method).

## Idea

Cast the missing-generator search (e.g. C19: find a Mumford divisor
class outside the known 5-dim span in the 6-dim Selmer kernel, i.e.
with `c5+c6=1`) as a zero-sum game:

- Row player ("proposer") picks a candidate divisor / Mumford pair
  `(u,v)` from the search box, or a distribution over candidates.
- Column player ("auditor") picks a test: a local condition, a
  pairing functional, or a constraint of the quadratic Mumford system.
- Payoff = 1 if the candidate passes that test (and lies outside the
  known span), else 0.

Run Hedge / multiplicative weights (MW), fictitious play, or EXP3
(bandit version). No-regret dynamics converge to a Nash equilibrium
at rate `O(sqrt(log N / T))` in average regret, where `N` is the
number of candidates. Hope: the equilibrium distribution concentrates
on the missing generator, or its support / a rounding of it yields
one, without enumerating the box — and the auditor's equilibrium
mixture would certify that no test can rule the candidate out.

## Cheap test (run, `/tmp/m70_test.py`)

Toy model with the same oracle structure: `N` candidates, exactly one
good; full-information Hedge with loss 0 for the good candidate, 1
for all others, learning rate `eta <= 1` (required for the standard
regret bound with losses in `[0,1]`). Closed form:
`p_good(T) = 1 / (1 + (N-1) e^{-eta T})`, so majority mass needs
`T >= log(N-1)/eta` rounds — but **each round evaluates the loss of
every candidate**, i.e. a full box scan:

```
N=2^12 eta=1.0 T_to_majority=9  oracle_evals=36864    vs_exhaustive=4096    ratio=9
N=2^20 eta=1.0 T_to_majority=14 oracle_evals=14680064 vs_exhaustive=1048576 ratio=14
N=2^30 eta=1.0 T_to_majority=21 oracle_evals=22548578304 vs_exhaustive=1073741824 ratio=21
EXP3 scale N*logN = 3.41e+04 rounds (each 1 eval) vs exhaustive 4096      (N=2^12)
EXP3 scale N*logN = 1.45e+07 rounds (each 1 eval) vs exhaustive 1048576   (N=2^20)
pure maximin 0, mixed value (uniform/uniform) 1/2   [rounding obstruction, below]
```

## Why killed (structural, three independent reasons)

1. **Oracle cost dominates enumeration.** Full-information MW needs
   the whole loss vector each round: `T` full scans of the box to
   identify what **one** scan (exhaustive search) already finds.
   Raising `eta` above the regret-valid range just turns MW into
   softmax-argmax, i.e. exhaustive search in disguise. The bandit
   version (EXP3) avoids full scans but its regret scale is
   `O(sqrt(N T log N))`: exact identification (regret < 1, needed
   since the payoff gap is a single candidate) needs `T >> N log N`
   single evaluations — again worse than the `N` evaluations of
   enumeration. There is no regime beating the box scan, because
   the payoff oracle *is* the box-membership test.
2. **Equilibrium is fractional; a generator is not.** Nash value can
   be attained only by a genuine mixture (test: payoff matrix
   `[[1,0],[0,1]]`, pure maximin 0, mixed value 1/2). A distribution
   over divisor classes satisfying pairings *on average* is not a
   divisor class: the span condition `c5+c6=1` is over `F2`, and
   convex combinations do not round to an `F2` point with any
   guarantee. Regret bounds are approximate and asymptotic; H2 needs
   an exact, checkable generator (or an exact non-existence
   certificate), and `epsilon`-equilibrium supplies neither.
3. **Coefficient-action variant loses convexity.** Shrinking the
   action set to Mumford coefficients (so `N` is small) makes the
   payoff a discontinuous, nonconvex function of the actions
   (quadratic constraints mod `p`, exact divisibility `u | f - v^2`).
   No-regret guarantees then say nothing about reaching a feasible
   point; fictitious play can cycle among infeasible coefficient
   vectors exactly as in matching-pennies-type games. This collapses
   to the local-search family already killed (moonshots 2/35/45).

No variant pays delta_class either: equilibrium of a finite game
over candidates contains no class-group / `Sha` information, so GRH
labels are untouched.

## Verdict

**KILLED.** Do not dispatch. The only salvageable fragment —
auditor mixtures as a heuristic for *ordering* tests (which prime /
functional to check first) — is a scheduling heuristic, not a
producer or certificate, and would need its own evidence before
use; it buys no span, no delta, no close.

## Friction footer

- Friction: moonshot numbers 60, 63–66, 68, 69 were absent from
  `drafts/` at lane start (presumably in flight in sibling lanes),
  so distinctness could only be checked against files present;
  the 0-hit grep terms above make collision with an in-flight lane
  unlikely but not impossible. Smallest fix: parent ledger lists
  claimed moonshot titles at dispatch time, not only landed files.
- No other friction: single-file write, test in `/tmp`, no
  Lean/GHA/git, caps untouched.
