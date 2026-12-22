# swarm119 moonshot114 (swarm117 series) — Anytime-valid e-values / test martingales (Ville's inequality) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped titles/bodies of `drafts/swarm117_moonshot{1..113}.md`,
`drafts/theories/` and `drafts/theories2/` (B1–B50 lineage) for
`martingale|optional stopping|Ville|e-value|anytime-valid`: no hits
(only false positives on "Liouville"). Nearest neighbours are
different machinery: moonshot55 (sumcheck/SNARK succinct certificate
— deterministic interactive proof, no probability), moonshot58
(Bernstein batch-gcd screening — deterministic), moonshot75
(streaming sketches — space-bounded estimation, no sequential
validity), moonshot82 (Erdős–Kac tilting — distributional heuristic).
Sequential hypothesis testing / e-processes as such are untouched.

## The idea

The live obstruction is the last orbit-span gap of 1 on hard slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7): one more independent
generator/divisor is owed, searched for in a Mumford-coefficient box,
with saturation/Coleman fusion still owed. Exhaustive box search is
the expensive step. Moonshot: replace exhaustion by an
**anytime-valid e-process**. Sample candidates (or prime screens)
sequentially; maintain a nonnegative test supermartingale `M_n`,
`M_0 = 1`, with `E[M_n | past] ≤ M_{n-1}` under the null
H₀ = "no missing generator exists in the box". By Ville's
inequality, `P(sup_n M_n ≥ 1/α) ≤ α` for *any* stopping rule, so one
may stop adaptively (no peeking penalty, unlike fixed-horizon
p-values) and declare H₀ rejected — i.e. generator found/absent —
at level α. Hope: a cleverly weighted e-process (betting-style,
Kelly-optimal growth against the arithmetic structure of the screens)
reaches `1/α` after sampling a vanishing fraction of the box,
giving a Lean-consumable certificate far cheaper than exhaustion.

## Cheap test (analytic + numeric, run this lane)

The hope dies on an exact likelihood-ratio computation; no clever
weighting can beat it, by Neyman–Pearson / optional stopping
optimality of the likelihood ratio among e-processes.

Model the most favourable case for the moonshot: box of `N`
candidates containing exactly `k ≥ 1` good ones (the missing
generator — gap is exactly 1, so `k = 1` is the realistic case),
sampled uniformly without replacement. After `m` misses, the
likelihood ratio for H₀ (k=0) against H₁ (k=1, uniform position) is
exactly `N/(N−m)`, and this is the maximal e-value any test
supermartingale can have attained on that path. Reaching `1/α`
therefore requires

    m ≥ N(1 − α),   i.e.   P(miss) = 1 − m/N ≤ α.

Numeric check (python3, this lane):

```
alpha=0.01:   need m/N >= 0.990000000000  (k=1)
alpha=1e-06:  need m/N >= 0.999999000000  (k=1)
alpha=1e-12:  need m/N >= 0.999999999999  (k=1)
k=  1: m/N >= 0.999999 for miss<=1e-6
k=  2: m/N >= 0.999000 for miss<=1e-6
k=  5: m/N >= 0.936904 for miss<=1e-6
k= 10: m/N >= 0.748811 for miss<=1e-6
k=100: m/N >= 0.129036 for miss<=1e-6
N=10000: m=10000 saved=0
N=1e+06: m=999999 saved=1
N=1e+08: m=99999900 saved=100
```

So at any α small enough to matter, e-process sampling saves a
fraction α of the box — at α=10⁻⁶ and N=10⁸, exactly 100 candidates
out of 10⁸. Only if the box were dense in good candidates
(k ≳ 100) would sequential sampling save real work, and gap-1 means
the opposite regime. Worse, the deliverable is a Lean proof, which
needs α = 0, i.e. m = N: full exhaustion. An e-value certificate is
a statement about the sampling scheme, not about the arithmetic
predicate; no finite e-process converts "probably absent" into the
exact span/saturation statement owed.

Second, independent kill for the prime-screen variant: the
supermartingale property `E[M_n|past] ≤ M_{n-1}` requires a genuine
null distribution for screen outcomes. Prime screens are
deterministic; their outcomes are governed by Frobenius/Chebotarev
bias in exactly the Selmer/class-group structure under investigation
(cf. theories2 t19), so conditional expectations are not ≤ 1 under
any justifiable null, and proving they are is at least as hard as
the δ_class/saturation problem itself. The e-process would be
valid only relative to a fictional probability model.

## Verdict: KILLED

Anytime-valid inference buys freedom of stopping rule, not
information: the likelihood-ratio bound shows sequential sampling
must still cover a `1−α` fraction of the box when the missing
generator is a single needle (gap = 1), and Lean needs α=0.
Nothing here produces the missing generator, pays δ_class, or
discharges saturation. Do not revisit unless a slice is shown to
have k ≫ 1 good candidates in-box — contradicted by the current
gap-1 state — and even then only as a search heuristic, never as a
certificate.

## Friction footer

- Friction: moonshots 109–113 are still placeholder/WIP files, so
  distinctness against them rests on titles only; grepped 1–108
  bodies + theories/theories2 to compensate.
- Smallest fixing rule: a moonshot lane that writes its placeholder
  should put its working title in the placeholder immediately, so
  parallel lanes can check distinctness without opening WIP files.
- No Lean/GHA/git run, per brief; test was pure python3 arithmetic.
