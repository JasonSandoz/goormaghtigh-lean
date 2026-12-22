# swarm117 lane98 moonshot35 — Monte Carlo tree search (UCT/AlphaZero-style) over Mumford coefficients

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test scripts `/tmp/m35_test.py`, `/tmp/m35_head.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`master-theory.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25` (word-boundary) for `MCTS`, `UCT`,
`bandit`, `AlphaZero`, `reinforcement`, `monte carlo tree`:
**zero hits** except moonshot2's own novelty grep listing
`reinforcement` as absent. Distinct from theories/B1–B50 and
swarm117 moonshots on disk (square sieve, GA/hill-climbing,
determinant method, Vieta jumping, Wagner, affine sieve,
CDCL/SMT, Coppersmith, NFS, Mason–Stothers, Gröbner/XL,
quantum ×2, homotopy, ultraproducts, tensor networks, ML
surrogate, SOS, Belyi, digit DP, dynamics, belief propagation,
TMF, ISD, Walsh, compressed sensing, LLL/Moser–Tardos, CAD,
A*/branch-and-bound, TDA, theta/Kummer, RS list decoding, …).
Closest neighbours and the distinction: moonshot2 mutates whole
coefficient vectors (population/local search, no sequential
decision structure); moonshot33 is *deterministic admissible
pruning* of the coefficient tree (needs a bound that never
prunes a hit); moonshot18 learns a surrogate offline. MCTS is
none of these: it is *stochastic bandit allocation* over
prefixes — UCB1 selection down a coefficient-by-coefficient
tree, random rollouts to complete `u`, backpropagated mean
reward — the AlphaZero mechanism minus the neural net. It
needs no admissible bound and no training set; it needs only
**prefix signal**: `E[reward | first k coefficients]` must vary
with the prefix by more than sampling noise. That is exactly
what the cheap test measures, directly.

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3`, genus 18, span 5/6. A
closing generator is monic Mumford `u` (deg `m`, coeffs in
`[−3,3]^m`, `c₀≠0`) with `u | v² − f` and Selmer coords
`c5+c6=1`. Necessary condition: `Norm(f mod u)` is a rational
square, hence QR-or-0 mod p for every p. Reward
`S(u) = #{p in P : symbol ∈ {0,+1}}`, `P` = 20 primes
101…197 (moonshot2's fitness). MCTS hope: some coefficient
prefixes are systematically luckier (e.g. `c₀` or low coeffs
bias the norm symbols), so UCT concentrates rollouts in lucky
subtrees and reaches the `S=20` corner — where exact
norm-square + `v`-reconstruction + coords take over — far
cheaper than flat enumeration of `7¹⁴ ≈ 6.8×10¹¹` (m=14) or
random sampling. AlphaZero's success on Go/chess is precisely
prefix-value structure; if the Mumford landscape has any, UCT
finds it adaptively with zero setup.

## Cheap test (run, EXIT:0, seed 20261221)

Banked screen `crack19.batch_norm_mod_p`, m=14, coeffs
`[−3,3]`, `c₀≠0`. Calibration: `Φ₁₄`, `Φ₇` score 20/20.
Random baseline (n=61,440): mean 10.09, sd 2.25, max 19,
`P(S≥18)=2.28×10⁻⁴` — fair-coin symbols, as in moonshot2.

**Test 1 — prefix signal (ANOVA η², the quantity UCT eats):**

```text
prefix k=1 groups=6    eta2=0.00004 null_eta2~0.00008 ratio=0.45
prefix k=2 groups=42   eta2=0.00075 null_eta2~0.00067 ratio=1.13
prefix k=3 groups=294  eta2=0.00478 null_eta2~0.00477 ratio=1.00
```

η² sits **exactly at the null** (what pure noise grouping
produces) at every depth: knowing the first 1–3 coefficients
explains 0.00% of reward variance beyond chance. There is no
prefix value function for UCB to learn; node means are noise
averages, and UCT selection over noise is random search with
bookkeeping overhead.

**Test 2 — equal-budget UCT vs random (20,480 screen evals
each; batched rounds of 256 with virtual loss, reward
normalised `S/20`):**

```text
random20480        max=18 top100mean=16.35
UCT c=0.2          max=19 top100mean=16.45
UCT c=0.7          max=18 top100mean=16.47
UCT c=1.4          max=18 top100mean=16.26
(unnormalised-reward run, c=0.7: max=18 top100mean=16.31)
```

Top-100 mean — the tail statistic that matters — is flat
across exploration constants and indistinguishable from
random (16.26–16.47 vs 16.35); the lone max=19 is inside the
random max distribution (`P(S≥18)` above ⇒ ~4.7 expected
≥18 per 20,480 draws; 61,440 random draws already hit 19).
No `S=20` screen-passer from any arm.

**Positive control (implementation is not the problem):**
same UCT code, synthetic prefix-structured reward
`S'(u) = #{i : c_i = target_i}` for a hidden target vector:
random max 8/14, top100mean 6.44; **UCT max 13/14,
top100mean 13.00** at the same 20,480 budget. When prefix
signal exists, this UCT exploits it decisively. On the real
landscape it gains nothing, because (Test 1) there is nothing
to exploit.

**Why variants don't rescue it.** (i) PUCT with a learned
policy/value net is moonshot18's surrogate wearing a tree;
its kill (no learnable structure, zero positives for
`c5+c6=1`) applies unchanged, and Test 1 shows the value
function it would need to learn is constant. (ii) Reward
shaping with exact-norm squarefree-kernel size or more primes
changes the leaf reward, not the prefix structure: symbols at
distinct primes are independent fair coins given any prefix
(η²=null is the empirical face of that), so shaped rewards
inherit null prefix signal at ~40× the per-eval cost.
(iii) Deeper prefixes (k≥4) only shrink group counts toward
the leaf; η²→null ratio stays 1 by the same independence,
and UCT there degenerates to enumerating leaves — the crack
lanes' flat boxes, already staffed. (iv) Ordering
coefficients high-to-low instead of low-to-high is a relabeling
of the same independence; no ordering manufactures correlation
between a partial assignment and norm symbols of the completed
`u`, which depend on all coefficients through the determinant.

## Verdict

**KILLED, with a positive control.** MCTS/UCT needs prefix
signal; measured η² is exactly null at k=1,2,3 (ratios
0.45/1.13/1.00), equal-budget UCT matches random sampling's
tail at every exploration constant, and the same code crushes
a synthetic landscape that does have prefix structure
(13/14 vs 8/14) — so the kill is in the landscape, not the
implementation. This closes the sequential-decision /
bandit-allocation family (UCT, PUCT-without-net, ε-greedy
prefix bandits, Thompson sampling on prefixes) for the
missing generator at every slice sharing the norm-symbol
screen (t12/t17/C19): all of them allocate by prefix means,
and prefix means are noise. Do not staff. H2 remains OPEN;
nothing here moves span, delta_class, or any GRH label.

`RESULT swarm117_moonshot35 theory=mcts_uct_prefix_bandit novel=1 calib=20/20x2 eta2_ratio_k123=0.45/1.13/1.00 random_top100=16.35 uct_top100_c02/07/14=16.45/16.47/16.26 synth_control_uct_max=13/14_vs_random_8/14 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Friction: first UCT run used unnormalised reward (0–20)
  with `c=0.7`, so the exploration term was ~20× too small
  relative to reward scale — a critic could have voided the
  kill on tuning. Reran normalised (`S/20`) at
  c ∈ {0.2, 0.7, 1.4}; verdict unchanged. Smallest fix:
  stochastic-search lanes state reward scale and exploration
  constant together, and sweep c before claiming a kill.
- Friction: substring grep for `UCT` matched ~every draft
  ("product"); novelty check needed word-boundary grep.
  Rule: novelty greps use `-w` for short acronyms.
- No Lean/GHA/git run, per brief; only write is this file.
