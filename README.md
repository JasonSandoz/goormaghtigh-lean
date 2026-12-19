# Goormaghtigh conjecture — R1.H2.R2.H2

**Status:** open (11 points on Left to Solve). This branch contains only
material relevant to this reduction step; `main` keeps everything.
Reduction R1.H2.R2 is by @danwahl; its sibling H1 (the `n = 4` case,
`x²+x = y³+y²+y`) is already proved. This step is the remaining
even-length, even-small-base case with `n ≥ 6`.

## The problem

A Goormaghtigh number is an integer with two repunit representations in
distinct bases, both of length at least 3:
`(a^m − 1)/(a − 1) = (b^n − 1)/(b − 1)`. The only known examples are
31 and 8191; the conjecture is there are no others. Reduction R1 splits
the length-3-vs-`n` case by parity of `n`; H2 is even `n`. Within H2,
R2 splits off `n = 4` (proved) from `n ≥ 6` with even small base `y`
(this step). Here `x` is the large base (length-3 repunit
`x²+x+1`) and `y` the small base.

## Exact statement to prove (or disprove)

```lean
theorem Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.H2 :
    ∀ x y n : ℕ, 4 ≤ y → Even y → y < x → 6 ≤ n → Even n →
      y ∣ x * (x + 1) →
      x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191
```

where `Goormaghtigh.repunit y n = ∑ i ∈ Finset.range n, y ^ i
= (y ^ n − 1) / (y − 1)`. A disproof proves the negation: some even
`y ≥ 4`, `x > y`, even `n ≥ 6` with `y ∣ x(x+1)` and
`x²+x+1 = repunit y n ∉ {31, 8191}`. No `sorry`, no extra axioms
(only `propext`, `Classical.choice`, `Quot.sound`), no `native_decide`.
Lean files import only the libraries they need — never `import Mathlib`
wholesale.

Note both known examples have `y = 2` and odd `n`
(31 = repunit 5 3 = repunit 2 5; 8191 = repunit 90 3 = repunit 2 13),
so they do not occur inside this step's hypotheses; the conclusion is
inherited from the parent reduction.

## Theory and formulas

Write `n = 2t`, `t ≥ 3`. The equation is

```
x² + x + 1 = R_{2t}(y) := (y^{2t} − 1)/(y − 1),   y even, y ≥ 4, x > y.
```

Immediate consequences:

- `x² + x = y + y² + ⋯ + y^{2t−1}`, so `y ∣ x(x+1)` is automatic from
  the equation; it is kept as a preloaded hypothesis for the
  reduction's convenience.
- `(y − 1)(x² + x + 1) = y^{2t} − 1`.
- With `D = y − 1`, `N = 3y + 1`, `X = 2x + 1`:
  `(2y^t)² − D·X² = N`. In `K = ℚ(√D)`, setting
  `a₁ = X√D + 2y^t`, `b₁ = X√D − 2y^t` gives `a₁b₁ = −N`,
  `a₁ − b₁ = 4y^t`, `a₁ + b₁ = 2X√D`, and `z₁ = a₁/b₁` is the local
  quantity fed into the cyclic spectral inequality (see plan.md).
- Mod 3: `y ≡ 1 (mod 3)` is impossible for `t ≥ 2` (then
  `R_{2t}(y) ≡ 2t (mod 3)` while `x²+x+1 ≢ 0` forces constraints);
  with `4 ∣ y` this leaves `y ≡ 0, 8 (mod 12)`.

What is already known from the parent H2 work (see plan.md for status
and conditionality; dead_end.md for routes shown not to work):
`y ≡ 2 (mod 4)` is closed for all `t`. `y ≤ 2000` is piecewise
assembled, not a single theorem: 52 bases lacked per-base theorems
(2026-12-18 audit) — 33 killed by QR covering certificates in draft,
19 pronic bases reduced to `t ≥ 2521` (BHV/Eisenstein conditionality
lives there; the BHV hypothesis as formalized was false without
`Q ≠ 0`, repair drafted). The live remainder is `4 ∣ y`, `y > 2000`.
The q = 7/4 spectral-tail adapter bounds that remainder to `t ≤ 22`
(conditional only on the upstream global cyclic inequality `hg`;
closure build in progress), `t ≤ 21` for `log y ≥ 8.2`; `t = 22` is
sieve-killed in draft over the full formalized range `y ≤ 3640`.
This leaf has no `t ≡ 1 (mod 6)` preload (unlike R1.H2.R1), but
the equation derives it on branch `y ≡ 8 (mod 12)`: divisors of
`x²+x+1` are `0,1 mod 3`, `9 ∤ x²+x+1`, and `R_{2t}(y)=(y+1)S_t`
forces `t ≡ 1 (mod 6)`, every divisor of `t` likewise, and
`y ≡ 20 (mod 36)` (2026-12-18 leaf map, Python-verified,
Lean formalization owed). So branch B is `t ∈ {7,13,19}` after
the tail; branch A (`y ≡ 0 mod 12`) keeps `t ∈ {6,…,21}` plus
zone-3 `t ∈ {3,4,5}`. Remaining: finitely many fixed-`t` curves
`C_t : x²+x+1 = R_{2t}(y)` of genus `t − 1`, plus the small-`t`
(`t = 3, 4, 5`) zone. PARI (cypari2) certified class number 1
unconditionally for the C₆ (deg 11), C₇ (deg 13) and zone-3
(t = 3, 4, 5) fields. Composite `t` does not pull back to a divisor
curve: `d ∣ t` gives only `R_{2d}(y) ∣ x²+x+1`.

## Branch contents

Only files relevant to even-`y`, even-`n ≥ 6` H2 work are kept here:
the `h2_*.lean` development (zone carve, frontier to 2000, Eisenstein
locks, Nagell/descent, Track B, pronic/BHV, Chabauty cores), its
supporting helpers, and `lab/tree/` reduction statements. H1
(odd-`n`), H3, unrelated experiments, and check logs live on `main`.
