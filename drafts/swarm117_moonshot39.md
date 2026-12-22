# swarm117 lane102 moonshot39 — Reed–Solomon list decoding (Sudan / Guruswami–Sudan / folded RS) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m39_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing functional
`c5+c6=1`), delta_paid=0, closes=0, all GRH labels whole.

## Novelty check

Grepped `drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP_*.md`, and `drafts/swarm117_moonshot*.md`
(1–37 as present) for `list decoding`, `guruswami`, `sudan`,
`reed.solomon`, `parvaresh`: zero hits (`folded` hits are
unrelated uses in theories t06 / batchP rerank). Distinct
from moonshot27/30 (information-set decoding: Prange/Stern/
BJMM on a parity-check matrix — a different code, different
unknown, different agreement structure) and from moonshot12
(Gröbner/XL on the MQ system). Nobody has cast the unknown
Mumford `v` as a Reed–Solomon codeword to be list-decoded
from curve points.

## The moonshot

C19: `C: X² = f(y)`, `f = 4R₃₈(y) − 3`, deg `f` = 37, genus
`g = 18`. A missing generator is a Mumford pair `(u,v)`,
`d = deg u ≤ 18`, `deg v < d`, `u | f − v²`, with Selmer
coords satisfying `c5+c6=1`. Reduce mod a prime `p`. Then
`v mod p` is a polynomial of degree `≤17` that **agrees**
with the received word of curve points
`{(a,b) ∈ F_p² : b² = f(a)}` at every `F_p`-root `a` of `u`
(there `b = v(a)`). So: list-decode. Sudan / Guruswami–Sudan
recovers all degree-`≤k` polynomials agreeing with a received
word in `t > √(2kN)` positions (`N` = number of received
points), in polynomial time, with a short list — no
coefficient-box enumeration (the deg17 w7 |3| box alone is
2,110,524,416 candidates). Variants that might strengthen it:
multiplicity decoding using `2vv' ≡ f' (mod u)` (derivative
agreement at the same roots), folded RS / Parvaresh–Vardy
(correlated evaluations), and CRT over several primes to lift
a short mod-`p` list to the small-coefficient integral `v`.

## Cheap test (run here, python3, <1 s)

The agreement count is capped by the divisor itself, and that
cap is fatal at every prime. Agreement `t ≤ min(d, A)` where
`A = #{a ∈ F_p : f(a) is a square}` (only roots of `u` in
`F_p` count; `u` need not split at all, in which case `t` is
smaller still, and working in `F_{p^d}` only inflates `N`).
With `k = 17`, GS needs `t > √(2·17·N)`, `N ≈ p`, i.e.
`N < 18²/34 ≈ 9.53` — while `t ≤ A ≈ p/2`. Exact counts:

```
p=7    A=5   N=9    t<=5   GS_threshold=17.5   GS_ok=False
p=13   A=7   N=13   t<=7   GS_threshold=21.0   GS_ok=False
p=41   A=22  N=42   t<=18  GS_threshold=37.8   GS_ok=False
p=101  A=58  N=116  t<=18  GS_threshold=62.8   GS_ok=False  list_lb>=25461
p=1009 A=515 N=1028 t<=18  GS_threshold=187.0  GS_ok=False  list_lb>=4.2e22
```

Worse, the list is provably enormous exactly where `p` is
large enough to be useful, so no variant with a polynomial
list bound can apply: fix one sign `b_a` per `a` with `f(a)`
a square; any 18 distinct such `a` interpolate a `v` of
degree `<18` agreeing in ≥18 positions, and each `v` is
counted at most `C(37,18)` times (its agreement `a`'s are
roots of `f − v²`, degree 37). Hence list size
`≥ C(A,18)/C(37,18)`: ≥25,461 at `p=101`, ≥4.2×10²² at
`p=1009`. And every list element is automatically a genuine
Mumford pair mod `p` (`u_S = ∏(y−a_i)` divides `f − v²` by
construction) — mod-`p` producers are abundant and free; the
entire obstruction is lifting to `Q` with small coefficients
and the right coords, which list decoding never touches.
Multiplicity/derivative agreement only improves the threshold
constant (`√(kN·m/(m+1))` still `≫ 18` for `N ≥ 41`), and
folded RS / Parvaresh–Vardy need correlated evaluations
`v(a), v(γa), …` of the *unknown* `v`, which no relation in
the problem supplies. CRT over primes multiplies lists, it
does not shorten them.

## Verdict

**KILLED**, structurally, not just numerically: RS list
decoding wins when agreement is a large fraction of a long
received word; here agreement is at most `deg u ≤ g = 18`
while the received word grows with `p`, the exact opposite
regime, and the true list is exponential in `p`. Do not
re-staff in Sudan/GS/multiplicity/folded/PV form, for C19 or
the analogous gap-1 slices (same `t ≤ g`, `N ≈ p` scaling).
Nothing here touches saturation, Coleman, or delta_class.

## Friction footer

- Friction: moonshot numbering on disk is gappy (32, 36, 37
  present; 33–35, 38 absent at read time), so "distinct from
  swarm117 moonshots" was checked against files present, not
  the full intended range; a parallel lane could in principle
  land the same idea under a missing number.
- Friction: none in execution; the kill is a counting bound,
  no CAS/Lean/GHA needed. Smallest rule that would help:
  moonshot briefs should state the agreement/unknown-size
  scaling up front for any coding-theory producer, since
  `t ≤ deg u ≤ g` vs `N ≈ p` kills the whole family in one
  line.
