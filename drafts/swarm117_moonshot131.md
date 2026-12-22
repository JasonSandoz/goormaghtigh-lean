# swarm119 moonshot131 (swarm117 series) — Gittins index / discounted optimal stopping for allocating prime screens to find the missing generator

Status: **KILLED as a missing-generator producer / proof route** (cheap symmetry
+ objective-mismatch test below). At most a scheduling heuristic if a calibrated
non-uniform prior already exists — and then the gain is the prior's, not the
index's. No Lean/GHA/git used.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–130 (titles grepped 2026-12-21).
Nearest neighbours, all different mechanisms: moonshot35 MCTS/UCT (tree search
over coefficients; "bandit" only as UCT ancestry), moonshot70 no-regret/Nash
(game dynamics), moonshot73 Kalman/D-optimal prime placement (sensor design),
moonshot60 Shapley allocation of kills (fair division, ex post), moonshot114
e-values (anytime-valid inference), moonshot18 ML surrogate ranking (learns the
prior), moonshot33 A*/branch-and-bound (admissible pruning). None is Gittins'
theorem: for independent arms, frozen when unplayed, known priors, geometric
discounting, the optimal policy is an index policy, each arm's index being the
fair retirement charge λ*(state) = sup_τ E[Σ_{s<τ} β^s r_s] / E[Σ_{s<τ} β^s].

## The moonshot as posed

Arms = the span-gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6) or, finer,
prime screens / candidate batches within a slice. A pull = run one screen/batch;
reward = candidates killed or span progress; retirement = abandon slice. Hope:
Gittins-optimal allocation finds the missing generator (or exhausts the box)
materially sooner than round-robin/greedy, cracking the last gap by search
economics rather than new mathematics.

## Cheap test (run, ~seconds, pure Python, seed 131)

1. **Symmetry / no-free-lunch.** Finite deterministic box, N cells, one survivor,
   uniform prior, kills reveal only elimination. Any adaptive ordering —
   Gittins included, since symmetric arms give tied indices and any tie-break is
   a permutation — has survivor position uniform in the order, E[pulls]=(N+1)/2.
   Simulation (20k trials): N=100 mean 50.8 (theory 50.5); N=1000 mean 500.9
   (theory 500.5). Index theory buys exactly nothing without prior asymmetry.
2. **Where gain could come from.** With a skewed calibrated prior p_i ∝ 1/(i+1)
   on N=1000 cells, prior-sorted ordering gives E=133.6 vs 500.5. But that gain
   is wholly the prior information; plain sorting by prior captures it, no
   Gittins computation (itself a hard DP per arm) needed. And a calibrated prior
   over the missing generator's location is precisely what we do not have —
   producing one is moonshot18 (ML surrogate) / moonshot54 (MDL prior), already
   staffed; Gittins adds no prior.
3. **Objective mismatch.** Gittins optimises discounted reward; H2 needs a
   certificate: generator found *and* span/saturation discharged, or box
   exhausted. Reward is ~0 until the final step, so discounted value of
   certifying at pull 500 is β^500: 1.3e-23 (β=0.9), 6.6e-3 (β=0.99),
   0.61 (β=0.999). The "optimal" policy is an artefact of arbitrary β, and for
   β<1 it rationally prefers early partial kills / retirement over the
   exhaustive tail that constitutes the proof. β→1 recovers undiscounted
   exhaustion, where Gittins' theorem (β<1, infinite horizon) no longer applies.
4. **Assumption violations (structural, not fixable by tuning).** Arms are not
   independent: screens on one slice share the same Mumford u / Selmer kernel,
   so a kill informs all arms (correlated bandit, no index theorem); arms are
   not frozen (candidate pool shrinks globally); horizon is finite and known
   (box size), not infinite; priors unknown; reward is deterministic given the
   candidate, not a stochastic arm distribution. Each violation alone voids
   optimality; together they leave "some heuristic ordering", already covered
   by greedy/entropy/A* lanes.

## Verdict

KILLED. Gittins cannot create a generator, a span vector, or a δ_class payment;
under the actual (symmetric-prior, deterministic, finite, correlated) structure
it provably does not even speed the search, and under a hypothetical calibrated
prior it is dominated by sorting on that prior. Do not staff. The only salvage —
order batches by an existing surrogate score — is moonshot18's output used
greedily, not a new lane. closes=0, no change to % unconditional / % LTS.

## Friction footer

- Friction: moonshot129 file was a title-only stub when checked, so format was
  taken from titles/greps rather than a filled sibling; novelty grep over
  1–130 titles plus keyword grep (bandit/gittins/optimal stopping) was needed
  to confirm distinctness from 35/70.
- Rule (smallest fix): title-first stub is good for claiming a number, but
  novelty check should grep keywords across full texts, not titles only —
  "bandit" hid inside 35/70. Applied here; keep for future moonshots.
- No Lean/GHA/git touched, per brief. Test was local Python, seconds.
