# swarm119 lane4 moonshot97 (retry) — Causal inference: invariant causal prediction / do-interventions across prime environments for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m97_test.py`). A killed moonshot is not progress: H2 OPEN,
span gap 1 on t17 4/5, t18 10/11, C19 5/6, t12 6/7, closes=0,
delta_paid=0.

## Distinctness

Grep `causal|invariant causal|do-calculus|invariant risk|pc algorithm`
over `drafts/swarm117_moonshot*.md` (1–96, 98 present at check time;
98 = Morse/Witten, 99 still a stub), `drafts/theories/`,
`drafts/theories2/` (t01–t25 ×2, the B1–B50 era), `drafts/b26_*.py`
(B26–B50 headers), `drafts/batchP*.md`: **0 hits**. Nearest neighbours,
different mechanisms: moonshot18 discriminative ML ranking, moonshot45
annealing on the bad-root energy, moonshot60/70/86 game/social-choice
aggregation, moonshot2 GA. None is causal discovery / ICP / IRM /
do-calculus, and none frames screen primes as environments.

## Idea

Missing generator on a gap slice: monic Mumford `u`, deg `m`, small
coeffs `c`, `u | v² − f_t`, `f_t = 1 + 4(y + … + y^{2t−1})`, with the
missing Selmer functional (e.g. C19 `c5+c6=1`). Necessary screen:
bad-root energy (crack30 count, as in moonshot45)

  E(u) = #{(p,r): p ∈ primes 5..101, r ∈ F_p, u(r)=0, u′(r)≠0,
           f_t(r) a nonzero non-residue mod p},

exact hits have E=0. Moonshot claim, in causal language: treat the
coefficients `c_i` as variables, E (or low-E) as outcome, and subsets
of screen primes (or slices t) as *environments*. Run causal
discovery (PC / conditional-independence), invariant causal prediction
(ICP: find S with P(outcome | c_S) invariant across environments), or
IRM to identify the small set of coefficients that *causally* determine
low E; then intervene `do(c_S = a)` on the identified parents and
search only that slice, at a density of hits far above the full box —
bypassing enumeration of e.g. the C19 deg17 box (~2.1×10⁹).

## Cheap test (run this lane, `/tmp/m97_test.py`, EXIT:0)

t17, deg8, `c_0..c_7 ∈ −2..2`, `c_0≠0`, N=15996 uniform samples,
exact E over primes 5..101, split into environments
E1 (p≤47) / E2 (p>47):

```
E mean=12.07 sd=6.55 E<=2 frac=0.0021  corr(E1,E2)=0.631
c0: corr(c,E)=-0.036 best slice enrich=1.57x   c4: -0.026  1.36x
c1: corr(c,E)=+0.000 best slice enrich=1.07x   c5: -0.003  1.35x
c2: corr(c,E)=-0.027 best slice enrich=1.35x   c6: -0.011  1.37x
c3: corr(c,E)=-0.020 best slice enrich=1.39x   c7: +0.002  2.02x (c7=0)
best pair slice (searched all 280): c0=1,c7=0 rate=0.0108 enrich=5.23x (9 events, n=834)
invariance: P(E1<=1|c_i=a)=0.026..0.035 vs P(E2<=1|c_i=a)=0.036..0.047 (all i,a tested)
RESULT moonshot97 causal_enrich_max_pair=5.23 closes=0 delta_paid=0
EXIT:0
```

## Why killed

1. **The SCM is already known exactly, and it is trivial (fatal).**
   In the only sampling distribution available — uniform `c` in the
   box, which *we* choose — the `c_i` are independent exogenous
   variables and E is a known deterministic function of all of them.
   The causal graph is complete bipartite `c_i → E`; there is no
   confounding, no latent variable, and nothing for PC/ICP/IRM to
   identify that the formula for E does not already state. In the
   actual problem `c` is not random at all: the missing generator is
   a fixed unknown (and may not exist in the box — the gap may be
   Sha), so causal estimands about it are undefined until a sampling
   distribution is invented, at which point they describe the
   invented distribution, not the generator.
2. **`do(c_S=a)` is conditioning is slice enumeration.** With
   independent exogenous `c_i`, `P(E=0 | do(c_S=a)) =
   P(E=0 | c_S=a)` = density of hits in a coefficient slice.
   Computing it exactly means enumerating the slice; estimating it
   from samples means evaluating E pointwise at a per-candidate cost
   above the boolean screen (moonshot45). Fixing coefficients to
   favourable values is exactly the existing crack-lane sparse/`w`-box
   search, already run/priced. Causal language adds no oracle.
3. **Invariance — ICP/IRM's whole premise — fails across the proposed
   environments.** `P(E1≤1 | c_i=a)` vs `P(E2≤1 | c_i=a)` differ
   systematically (0.026–0.035 vs 0.036–0.047) because the two prime
   sets impose different local conditions; across t it is worse,
   since `f_t` itself changes. There is no invariant conditional to
   find: each environment is a different deterministic function.
4. **Measured enrichment is far too small anyway.** Best single
   intervention enriches E≤2 by ≤2.02×; the best pair (5.23×) is the
   max over 280 slices on 9 events — multiple-testing noise until
   replicated out-of-sample — and E≤2 (rate 0.0021) is itself ~5
   orders of magnitude above the exact-hit density (~3×10⁻⁸ at t17,
   moonshot45), with no reason for low-E enrichment to transfer to
   E=0-plus-raising (low-E points are isolated spikes, moonshot45).

## Verdict

**KILLED.** Causal discovery / ICP / IRM / do-interventions cannot
produce or locate the missing generator: the structural equations are
known and deterministic, interventions collapse to slice conditioning
(= existing box search), invariance across prime/t environments is
false, and measured slice enrichment (≤2× single-coefficient) is
negligible against the hit density. Closes=0, delta_paid=0, no change
to any span. Do not re-propose causal variants without first naming a
genuinely unknown structural equation or a real intervention channel
— neither exists here.

## Friction footer

- Friction: distinctness still requires grepping ~150 files because
  there is no one-line-per-theory ledger covering B1–B50 + moonshots
  1–99, and concurrent lanes (98/99) were stubs/titles changing during
  the check, so the check is against titles present at check time.
  Smallest fix (repeat of moonshot38/45): one ledger file updated per
  swarm; until then every lane pays the grep. Applied here.
- Friction: the pair-slice enrichment (5.23×) is exactly the kind of
  number that looks live out of context; it is a max over 280 slices
  on 9 events. Rule: quote event count and search multiplicity with
  every enrichment statistic. Applied above.
- No Lean/GHA/git touched; only this file written in-repo.
