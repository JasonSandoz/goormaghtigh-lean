# swarm117 lane104 moonshot41 — Reed–Solomon list decoding (Sudan / Guruswami–Sudan) for the missing Mumford generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script `/tmp/m41_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` on disk for
`list.?decod|guruswami|sudan|reed.?solomon|johnson bound`:
**0 hits** (grep EXIT:1). Nearest neighbours, distinct
mechanisms: information-set decoding (moonshots 27/30 —
Prange/Stern/BJMM over the F2 Selmer system; no evaluation
code, no interpolation polynomial), compressed sensing
(moonshot29 — l1 recovery, no finite-field code), belief
propagation (moonshot24 — factor-graph message passing),
Bombieri–Pila (moonshot3 — determinant/auxiliary polynomial
bounding integral points, not decoding a message polynomial
from noisy evaluations). None is Sudan interpolation +
factorisation of a Reed–Solomon codeword.

## The moonshot

C19 is `t=19`: `X^2 = f(y) = 1+4y+...+4y^37` (deg `2t-1=37`,
genus `g=t-1=18`). A missing generator has a Mumford pair
`(u,v)`, `u` monic of deg `<=18`, `deg v <= 17`,
`u | v^2 - f`. Producer hunts enumerate `u` in sparse boxes
(next live C19 box deg17 w7 |3| present, 2,110,524,416
candidates per `swarm116_moonshot_ledger.md`).

Hope: treat the unknown `v` as the message polynomial of a
Reed–Solomon code of dimension `k=18` (deg `<=17`). Manufacture
`n` noisy evaluations `(alpha_i, beta_i)` — e.g. `alpha_i`
from orbit-divisor supports / roots of unity / small integers,
`beta_i = +/-sqrt(f(alpha_i))` a curve point above `alpha_i`,
sign chosen by some heuristic — and run Sudan /
Guruswami–Sudan list decoding: interpolate a nonzero
`Q(y,V)` vanishing with multiplicity at the `(alpha_i,beta_i)`,
factor `Q`, and read off candidate `v`'s agreeing with the
received word beyond the unique-decoding radius. Then
`u | v^2 - f` by factorisation, coords checked for
`c5+c6=1`. List decoding's selling point is exactly recovering
a polynomial when a large fraction of evaluations are wrong,
so wrong signs / non-support `alpha_i` looked tolerable.

## Cheap test (exact arithmetic, `/tmp/m41_test.py`, EXIT:0)

The test is a parameter count, using the *most generous*
decoding guarantee (Guruswami–Sudan / Johnson radius:
agreement `A > sqrt((k-1)n)` suffices; Sudan's original
`A > sqrt(2(k-1)n)` is strictly worse, so killing the GS
version kills both).

1. **Agreements are roots of `v^2 - f`, hence `A <= 37`
   always.** An agreement at `alpha` means
   `v(alpha) = beta` with `beta^2 = f(alpha)`, i.e.
   `(v^2-f)(alpha) = 0`. But `deg v^2 <= 34 < 37 = deg f`,
   so `v^2 - f` is a *nonzero* polynomial of degree exactly
   37: at most 37 agreements exist in the whole algebraic
   closure, no matter how the `(alpha_i,beta_i)` are chosen.
   (Synthetic check: 3 random deg-17 `v` with coeffs in
   `-3..3` had 0 agreements on the 200 integer points
   `-100..99`; the known orbit `v=1` had exactly 1, at
   `alpha=0`.) The "noise" is not a fraction of errors on a
   codeword — essentially every manufactured evaluation is
   wrong, because `v(alpha) = +/-sqrt(f(alpha))` holds only
   on the finite support of `div(X-v)`, which is the unknown
   itself.
2. **In every feasible regime, list decoding never beats
   plain Lagrange interpolation.** Required agreement
   `A_req = floor(sqrt(17n))+1` vs cap `A_max = min(n,37)`:

   | n | A_req | A_max |
   |---|---|---|
   | 18 | 18 | 18 |
   | 19 | 18 | 19 |
   | 20 | 19 | 20 |
   | 37 | 26 | 37 |
   | 50 | 30 | 37 |
   | 80 | 37 | 37 |
   | 81 | 38 | 37 (infeasible) |
   | 200 | 59 | 37 (infeasible) |

   `A_req >= k = 18` for every `n` (since `A_req >= 18`
   already at `n=18` and grows), so anyone holding `A_req`
   genuine agreements already holds `>= k` points on the
   graph of `v` and recovers `v` by ordinary interpolation —
   the list-decoding machinery (multiplicity interpolation,
   factorisation, list pruning) buys literally nothing.
   Worse, feasibility forces `n <= 80`, and at the extreme
   `n=80` one needs `A=37`: *every* root of `v^2-f`, i.e.
   complete knowledge of the factorisation `v^2-f = u*u'`
   that the producer hunt is trying to find. The required
   input is the answer, at every parameter choice.
3. **No other encoding rescues it.** Encoding `u` instead of
   `v` needs evaluations `u(alpha_i)`, for which there is no
   oracle at all: the known span supplies exactly one bit of
   target information (`c5+c6=1`) against ~31 bits of entropy
   in just the next sparse box (`log2(2,110,524,416) = 30.97`),
   and unboundedly more over all deg-<=18 `u`. List decoding
   recovers a message from ~`k` noisy symbols; here the
   symbol count available is 0 (for `u`) or `<=37` *unknown*
   support points (for `v`). The bottleneck was never the
   decoding radius; it is the absence of a received word.
   Soft-decision / Koetter–Vardy variants inherit (1):
   reliability weights on points that are agreements with
   probability ~0 still interpolate through noise, and the
   `A <= 37` cap is a polynomial identity, not a channel
   assumption.

## Verdict

**KILLED.** Agreements of any manufactured received word
with the unknown `v` are roots of the degree-37 polynomial
`v^2-f`, capping `A <= 37`; Guruswami–Sudan then requires
`A >= 18 = k` in every feasible regime (`n <= 80`), so plain
Lagrange interpolation on the same agreements is at least as
strong, and at `n=80` the requirement `A=37` is full knowledge
of `v^2-f`'s roots. There is no received word to decode.
No staffing: do not re-propose Sudan/GS/Koetter–Vardy or
other RS-list-decoding variants for the missing generator
(the same count applies at t17/t18 with `deg f = 33/35`,
`k = 16/17`: `A_req >= k` identically). This buys nothing:
H2 OPEN, C19 span 5/6, delta_paid=0, closes=0, GRH labels
whole. Live routes unchanged (last orbit gap +
saturation/Coleman fusion, delta_class formalisation,
Coleman true-annihilator).

```
RESULT listdecoding k=18 degf=37 A_req_ge_k_always=1 n_max=80 A_at_nmax=37 agreements_are_roots_of_v2_minus_f=1 verdict=KILLED
EXIT:0
```

## Friction footer

- Friction: the first framing ("wrong signs are tolerable
  errors") nearly hid the real defect — non-support points
  are not noisy evaluations of `v` at all. Rule: before
  importing any recovery algorithm (decoding, sensing,
  learning), write down what one unit of its input data is
  in repo terms and count how many such units actually
  exist; here that count (`A <= deg(v^2-f) = 37`, all
  unknown) killed it in one line.
- Friction: none else; novelty grep was clean (0 hits,
  EXIT:1), test is pure integer arithmetic in `/tmp`, no
  repo data beyond the ledger's box size, write confined
  to this file.
