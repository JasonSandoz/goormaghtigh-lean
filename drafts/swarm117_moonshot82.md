# swarm117 lane145 moonshot82 — Turán–Kubilius / Erdős–Kac exponential tilting on ω(Norm)

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (tests in
`/tmp/m82_test.py`, `/tmp/m82b.py`). **A killed moonshot is not
progress:** H2 OPEN, span gap 1 at t17 (4/5), t18 (10/11), C19
(5/6, missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/` (the theories/B1–B50 corpus) and
`drafts/swarm117_moonshot*.md` present at writing (1–65, 66–75,
77, 80, 81, 83, 84; re-globbed immediately before writing) for
`kubilius|pretentious|halasz|halász|erdos-kac|erdős–kac|
turan-kubilius|exponential tilting|importance sampling`:
**0 hits**. Nearest neighbours are distinct mechanisms: moonshot2
(GA/hill-climbing on the norm-symbol fitness), moonshot18 (learned
surrogate ranking), moonshot28 (Walsh spectrum / Goldreich–Levin
on the Legendre screen), moonshot45 (annealing on bad-root
energy), moonshot66 (diffusion sampling). None models the
*distribution of the number of prime divisors* of the norm, and
none uses probabilistic-number-theory tilting; this lane does
only that.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`. A closing generator is
monic Mumford `u` (say deg `m=14`, coeffs in `[−3,3]`, box
`7¹⁴ ≈ 6.8×10¹¹`) with `u | v²−f`; necessary condition:
`N(u) := Norm(f mod u) = Res(u,f)` is a positive square.

Probabilistic number theory says a random integer `N` has
`ω(N)` (distinct prime factors) with Turán–Kubilius mean and
variance `~ log log N`, Erdős–Kac normal fluctuations, and
Liouville parity `λ(N) = (−1)^{Ω(N)}` unbiased. Moonshot hope,
in sampling form: a true hit is an extreme large-deviation
event for the squarefree kernel (`kernel = 1` against a typical
kernel with `~log log N` prime factors), so **exponentially tilt**
the candidate distribution by a cheap truncated Kubilius
statistic

  `ω_B(u) = #{p ≤ B : p | N(u)}`,   weight `w_r(u) = r^{ω_B(u)}, r<1`,

computable from the existing batch norm-mod-`p` screen (no
factoring), and importance-sample / rank the box by `w_r`. If
hits are enriched by a large factor at acceptable effective
sample size (ESS), the dense box becomes searchable in tilted
order. Pre-registered kill criterion: best enrichment `< 3×` at
ESS fraction `≥ 10%` on exact analogues (needed gain is orders
of magnitude against `7¹⁴`), or a structural reason enrichment
must tend to `1`.

## Cheap test (run, python3 + sympy, ~7 s, EXIT:0)

Exact enumeration of scaled analogues `f_t = 1+4y+…+4y^{2t−1}`,
monic `u` of degree `m`, `N = Res(u,f_t)` factored exactly;
"hit" = `N > 0` a square (the necessary condition above; exact
`v`-existence not checked, so hit rates are upper bounds and any
enrichment measured is generous to the moonshot).

```
t=4 m=3 box=[-3,3] n=343  hits=0   mean|N|=2.25e5 loglog=2.512
  mean_omega=2.143 var=0.571 mean_lambda=-0.055 frac_lambda+=0.472
t=5 m=4 box=[-2,2] n=625  hits=19  mean|N|=1.14e6 loglog=2.636
  mean_omega=1.979 var=0.603 mean_lambda=+0.014 frac_lambda+=0.507
  mean_omega_hit=1.053 mean_omega_nonhit=2.008 mean_kern=1.795
t=6 m=5 box=[-2,2] n=3125 hits=0   mean|N|=8.95e7 loglog=2.907
  mean_omega=2.564 var=0.854 mean_lambda=-0.012 frac_lambda+=0.494
```

Kubilius model itself fits well (mean `ω` tracks `log log|N|`,
variance same order, `λ` unbiased to `±0.055`) — the model is
right, which is exactly the problem. Tilting on the only
analogue with hits (t=5):

```
B=47  mean_omegaB=0.842 (Kubilius sum_{p<=47} 1/p = 1.662, deflated
      by the resultant's local densities, same for hits/non-hits)
  r=0.7 ESSfrac=0.935 enrichment=1.04x
  r=0.5 ESSfrac=0.820 enrichment=1.06x
  r=0.3 ESSfrac=0.659 enrichment=1.08x
  r=0.15 ESSfrac=0.522 enrichment=1.09x
B=199 mean_omegaB=1.066 (sum 1/p = 1.949)
  r=0.5 ESSfrac=0.781 enrichment=1.09x
  r=0.3 ESSfrac=0.590 enrichment=1.11x
  r=0.15 ESSfrac=0.434 enrichment=1.11x
oracle full-omega tilt (requires factoring every N: not cheap)
  r=0.5 ESSfrac=0.798 enrichment=1.77x
  r=0.3 ESSfrac=0.574 enrichment=2.52x
```

Scale check for C19: crude root bound `|root| ≤ 4` gives
`log|N| ≤ 741.5`, Kubilius mean `ω ~ log log|N| ≈ 6.61` — the
statistic only gets *more* Gaussian/concentrated at production
scale, not less.

## Why killed (structural, not just numerical)

1. **Divisibility cannot see squareness.** For a random integer,
   `P(p | N) = 1/p`. Conditioned on `N` being a square,
   `P(p | N) = P(p | √N) = 1/p` — identical. So `ω_B` has the
   same first-order distribution on hits as on non-hits for
   every `B`; tilting by `r^{ω_B}` enriches by `→ 1`, matching
   the measured `1.04–1.11×` ceiling. The information that
   distinguishes a square is exponent *parity* (`p|N ⇒ p²|N`),
   which `ω_B` discards by construction — and parity-sensitive
   screens already exist and are strictly stronger (Legendre
   norm-mod-`p`, moonshots 2/28). Adding `p²`-divisibility to
   the statistic just rebuilds that screen in Kubilius dress.
2. **Parity gives at most the factor 2 we already have.**
   `λ(N(u))` is unbiased (`frac λ=+1` in `0.472–0.507` across
   analogues), so even an oracle parity filter — which is
   implied by the existing QR screen — buys `~2×` against a
   `6.8×10¹¹` box. Erdős–Kac concentration is a statement that
   there is no exploitable bias, i.e. the theory predicts its
   own uselessness here.
3. **The oracle variant is neither cheap nor strong.** Tilting
   on full `ω(N)` reaches only `2.52×` at ESS `57%` on the
   analogue (hits have lower `ω` mostly because special/small
   `u` give small `|N|`, e.g. hits at `N=1, 9, 81, 289, 1369`),
   and computing `ω(N)` for every candidate means factoring
   every resultant — more expensive than the exact norm-square
   check it was meant to prioritise. No salvageable fragment:
   as a ranking statistic it is dominated by the banked
   norm-symbol screen at every `B` and `r` tested.

## Verdict

**KILLED.** Do not dispatch. Probabilistic number theory
correctly models `N(u)` as a random integer, and that is
precisely why it cannot find the missing generator: squareness
is invisible to `ω`, and parity is unbiased.

`RESULT swarm117_moonshot82 theory=turan_kubilius_erdos_kac_tilting novel=1 analogues=t4m3,t5m4,t6m5 hits=0,19,0 mean_lambda=-0.055,+0.014,-0.012 best_trunc_enrichment=1.11x oracle_enrichment=2.52x kill_threshold=3x verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Friction: sibling moonshots 60, 65, 81, 83, 84 landed on disk
  during this lane (81 Furstenberg–Sárközy, 84 Katz–Sarnak were
  both live candidates here at lane start); distinctness was
  re-globbed and re-grepped immediately before writing, per the
  standing moonshot rule — it caught the collision risk before
  it became a duplicate. Numbers 76, 78, 79, 82's neighbours
  still absent at writing, so distinctness vs in-flight lanes
  rests on the 0-hit keyword grep, stated above.
- Friction: two of three analogues (t=4, t=6) have zero
  norm-square hits, so enrichment is only measurable at t=5;
  the kill therefore rests on the structural argument (1)
  plus t=5 numbers, not on three independent enrichments.
  Rule candidate: analogue choice for hit-enrichment moonshots
  should pre-check hit count `> 0` before running the full
  statistic suite.
