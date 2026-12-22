# Moonshot 244 (lane119-9) — Bilu–Tichy standard pairs for `R_{2t}(y) = x²+x+1`

Verdict: **KILLED** as a closure route (exact test
`drafts/lane119_moonshot.py`, log `drafts/lane119_moonshot.log`,
EXIT:0). `(R_{2t}, x²+x+1)` is provably **not** a Bilu–Tichy
standard pair at t=17,18,19, so Bilu–Tichy returns only
"finitely many solutions" — already known from genus
16/17/18, ineffective, no height bound, nothing toward the
C19 missing generator, saturation, Coleman, or δ_class.
**Not progress:** H2 OPEN, `closes=0`, `delta_paid=0`,
C19 span 5/6 gap `c5+c6=1` unchanged. No local Lean, caps
frozen, no R3/Magma.

Numbering: highest existing at spawn was `drafts/moonshot243.md`
(untracked); this is 244, kept in the `lane119_moonshot*`
namespace per brief (no `drafts/moonshot244*` created).

## Duplicate check

- `grep -rliE 'bilu.?tichy' drafts/*.md`: **zero hits**.
  `standard pair`: only `drafts/swarm117_moonshot185.md`
  (Alon Nullstellenssatz; substring-level, different mechanism).
- Nearest neighbours are distinct: batchP P12 is
  Bilu–Hanrot/Tzanakis (Baker-type, different theorem);
  moonshot238 Hasse–Weil/Stepanov, moonshot232 Brauer–Manin,
  moonshot236 quadratic Chabauty — none is the polynomial-equation
  `f(y)=g(x)` standard-pair classification. Not in B1–B50 /
  moonshots ≤243 by the grep + title scan of
  `drafts/moonshot23*.md`, `drafts/moonshot24*.md`,
  `drafts/swarm117_moonshot*.md`, `drafts/swarm119_moonshot*.md`
  titles and `drafts/lane118_coordinator.md`.

## The idea

H2 at fixed t is a polynomial equation `f(y) = g(x)` with
`f = R_{2t}(y) = 1+y+…+y^{2t−1}` (deg `d = 2t−1`) and
`g = x²+x+1`. Bilu–Tichy (2000): `f(y)=g(x)` has infinitely
many rational solutions with bounded denominator iff `(f,g)`
is a standard pair (5 kinds, up to a common outer polynomial
and affine changes of variable). Hope: either some slice is
secretly a standard pair (giving a parametrisation to attack),
or the classification machinery (Ritt decomposition / ramification
of `f`) yields a new constraint. Test both by computing the
critical-value structure of `f` exactly and checking every
standard-pair form compatible with degrees `(d,2)`.

## Computation (exact, sympy over ℚ)

For t=17,18,19 (`d=33,35,37`): `f`, `f′`, and `4f−3` are all
separable (`gcd` degree 0; so `X²=4f−3` has genus `(d−1)/2 =
16,17,18`), and the critical-value resultant
`Res_y(f′, z−f)` is **irreducible over ℚ of degree d−1** —
hence all `d−1` critical values are distinct, each of
multiplicity 1:

```
t=17 deg=33 genus=16 distinct_critical_values=32 max_crit_mult=1
t=18 deg=35 genus=17 distinct_critical_values=34 max_crit_mult=1
t=19 deg=37 genus=18 distinct_critical_values=36 max_crit_mult=1
```

Enumerating all 5 kinds × both orientations × all parameter
tuples with degree pair `(d,2)` — even allowing the outer
polynomial `φ` arbitrary degree, whereas Bilu–Tichy has `φ`
linear, so this is strictly stronger — exactly 6 forms survive
the degree equations at each t, and each imposes a critical-value
condition that the computation refutes:

| form | parameters | necessary condition | observed |
|---|---|---|---|
| kind 1, `f = φ∘x^m∘λ` | `deg φ=1, m=d, r=2` | ≤1 distinct critical value | 32/34/36 |
| kind 1, `f = φ∘(a z^r p^m)∘λ` | `deg φ=1, m=2, r=1, deg p=(d−1)/2` | some critical value of resultant multiplicity ≥ `deg p` = 16/17/18 | max mult 1 |
| kind 3/4, `f = ±Dickson_d` affine | `deg φ=1` (since `deg φ ∣ gcd(d,2)=1`) | ≤2 distinct critical values | 32/34/36 |

Kind 2 needs `d` even in both orientations (`d=2·deg φ` or
`d=2+2·deg p`); kind 5 has degrees `(6,4)·deg φ`; the
`deg φ=2` kind-1 subcase needs `d` even. All impossible for
`d=2t−1` odd. The kind-1 multiplicity bound: `f−B = a z p(z)²`
after affine changes, so at each root of `p` of multiplicity
`e_i`, `f′` vanishes to order `≥2e_i−1`; summing gives
resultant multiplicity at `B` at least
`2·deg p − #{distinct roots} ≥ deg p`. Dickson polynomials
have ≤2 finite critical values (`±2a^{d/2}`, one if `a=0`);
affine changes preserve the count. Script asserts every
exclusion; full per-form table in the log.

## Kill: qualitative finiteness, already owned, no number

Not being a standard pair is the *generic* outcome and buys
exactly one statement: finitely many integer solutions at each
fixed t. That is already implied by genus ≥16 (Faltings) and
is weaker than everything banked: it gives no bound on `y`
(compare the recorded `log y < 36` at C19 from the existing
route), no divisor class (C19 `c5+c6=1` untouched), no
saturation/Coleman/δ input, and its proof (Siegel + Bilu's
work on Thue equations) is ineffective in this form, so there
is no constant to extract even in principle without redoing
the effective machinery the project already has. The one
genuinely new datum — critical values form a single Galois
orbit (resultant irreducible) — constrains the monodromy of
`R_{2t}` but has no identified consumer: it does not touch
the Selmer kernel, the Mumford box, or the BDDF sums.
Do not re-staff Bilu–Tichy / standard-pair / Ritt-decomposition
variants for H2; the critical-value table above is the refutation.

## Friction footer

- Head moved `e40beb8 → 44b1c1f` between spawn and work
  (separate coordinator sharing the tree, as briefed);
  `drafts/lane119_*` siblings already present, but no
  `lane119_moonshot*` collision. Exact-path commit only.
- First instinct was to quote the standard-pair list with
  `φ` linear from memory; instead the script enumerates with
  `φ` of arbitrary degree, so the kill does not depend on
  remembering that detail correctly — only on the 5 inner
  forms and their degree equations. Rule: when a classification
  is quoted from memory, test a strictly stronger variant so a
  misremembered hypothesis cannot resurrect the route.
- sympy resultant at degree 37 was instant (<4s total);
  no PARI/GP needed (not on PATH here).
