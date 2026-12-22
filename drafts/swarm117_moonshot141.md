# swarm119 moonshot141 (swarm117 series) — Creative telescoping / Wilf–Zeilberger holonomic guess-and-prove (Ore algebra) for the missing generator

Status: KILLED (cheap test, 2026-12-21). No Lean/GHA/git run. closes=0, delta_paid=0.

## 0. Distinctness

Grepped `drafts/swarm117_moonshot*.md` (1–140, incl. 140 = tropical/Berkovich,
142 = Frobenius-twisted orbit divisor) and `drafts/theories*`: no Zeilberger /
creative telescoping / holonomic / Ore-algebra / D-finite guess-and-prove entry
(only false-positive substring "ineffective" in theories2/t05). Nearest neighbours,
all different mechanisms:

- moonshot62 Christol/Mahler: automaticity of coefficients of C_t, not
  P-recursive guessing in the slice parameter t with a telescoping certificate.
- moonshot78 Picard–Fuchs / differential Galois: differential operator for
  periods — see §3, this is exactly where telescoping collapses to a duplicate.
- moonshot99 symbolic regression, moonshot111 Prony/ESPRIT: formula/exponential
  fitting, no Ore-algebra certificate, no hypergeometric summand requirement.
- B1–B50: no holonomic/telescoping route.

## 1. The pitch

Creative telescoping (Zeilberger; Chyzak's Ore-algebra generalisation) turns a
hypergeometric summand F(t,k) — rational term ratios F(t+1,k)/F(t,k),
F(t,k+1)/F(t,k) — into a P-recursive recurrence for S(t)=Σ_k F(t,k) plus a
rational certificate R(t,k) proving it. Guess-and-prove variant: guess a
recurrence Σ_j P_j(t) a_{t+j}=0 (P_j polynomial) from computed values, then
certify. H2 hope, two forms:

(a) **Across slices:** some scalar sequence a_t attached to the missing
    generator (kerDim, span dimension, a Mumford coordinate, a Coleman log
    entry) is P-recursive in t; extrapolate to the gap slices
    (t12 6/7, t17 4/5, t18 10/11, C19 5/6) and read off / constrain the
    missing vector.
(b) **Within a slice:** the repunit R_{2t}(y)=Σ_{i<2t} y^i and the Coleman
    period integrals are hypergeometric/D-finite objects; a telescoping
    certificate gives an operator whose kernel somehow contains the missing
    divisor class.

## 2. Cheap test (run, python3, exact rationals)

Branch-A kerDims from status (t6=3, t8=3, t9=4, t10=2, t11=4, t12=7, t14=6,
t15=5, t16=3, t17=5, t18=11). Fit Σ_{j=0..r} P_j(t)·a_{t+j}=0, deg P_j ≤ d,
over all t with t..t+r present; exact rank over ℚ:

| r | d | equations | params | rank | nullity |
|---|---|-----------|--------|------|---------|
| 1 | 0–3 | 8 | 2,4,6,8 | = params | 0 |
| 2 | 0 | 6 | 3 | 3 | 0 |
| 2 | 1 | 6 | 6 | 6 | 0 |
| 2 | 2–3 | 6 | 9,12 | 6 | >0, vacuous (params > equations) |
| 3 | 0 | 4 | 4 | 4 | 0 |
| 3 | 1–3 | 4 | 8,12,16 | 4 | >0, vacuous |

So: **no non-vacuous P-recurrence** for kerDim up to order 1 / degree 3,
order 2 / degree 1, or order 3 / degree 0; every larger fit is forced by
parameter count alone and predicts nothing (no holdout exists — the gap slices
are the holdout, and a vacuous fit interpolates them arbitrarily).
Toy check of form (b): S(t+1)−S(t)=y^{2t}+y^{2t+1} for S(t)=Σ_{i<2t}y^i
verified numerically — the telescoping certificate exists and is a tautology
with zero Diophantine content; it restates the definition of R_{2t}.

## 3. Why it cannot be repaired (structural kill)

1. **No summand.** Telescoping needs an explicit F(t,k) hypergeometric in both
   variables. The missing generator's Mumford coordinates u_i(t) are not a
   known function of t at all — they live in different Jacobians J_t with
   different genera/boxes per slice, and there is no transport map identifying
   coordinates across t. There is nothing to take term ratios of. Guessing
   needs values of the very object that is missing at exactly the gap slices.
2. **Scalar sequences don't carry the vector.** Even a true recurrence for
   kerDim (ruled out non-vacuously above at small order, and kerDim is
   visibly irregular: 3,3,4,2,4,7,6,5,3,5,11) would give a dimension, not a
   divisor. The gap is span gap 1 — one explicit vector — not a dimension count.
3. **Period form duplicates moonshot78 and still doesn't produce a divisor.**
   Creative telescoping for period integrals (Almkvist–Zeilberger) outputs a
   Picard–Fuchs operator annihilating periods of C_t. That is moonshot78's
   object by another algorithm, and an annihilator of periods contains no
   Mumford representative: kernel of a differential operator ≠ Selmer class.
4. **Certificate proves identities, not existence.** A Zeilberger certificate
   certifies Σ_k F(t,k) satisfies a recurrence. H2's obstruction is existence/
   saturation of a rational divisor class (and δ_class), not an unproved
   summation identity. Form (b)'s only available identity is the repunit
   tautology above.

## 4. Verdict

KILLED. Not live even as a heuristic ranker: the guess step has no non-vacuous
fit on the one scalar sequence we fully know, and no definable sequence for the
coordinates we actually need. Do not staff; do not re-propose as "holonomic
extrapolation across t" or "telescoping certificate for Coleman integrals"
(the latter is moonshot78). Reopen only if a genuine two-variable hypergeometric
summand for a Selmer/Coleman quantity is exhibited — none is known in-repo.

## Friction footer

- Friction: first candidate (tropical/Berkovich) was already taken by
  moonshot140 landing in parallel; title-first stub plus a title/grep sweep
  before filling avoided a duplicate write. Parallel lanes 140/142 appeared
  mid-task — re-checking the directory immediately before choosing the topic,
  not just at task start, is what saved this.
- Rule candidate: moonshot lanes should grep titles again right before writing
  the stub, since sibling lanes land within minutes.
