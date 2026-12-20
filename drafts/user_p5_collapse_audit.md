# Audit: user p=5 disk-collapse table for t = 6, 9, 12, 15, 18

Date: 2026-12-19. Scope: this file only. No Lean, git, or heavy CAS.
Light Python verification only.

## Verdict

The residue table and affine integral-disk counts are **correct**.
Two labels need correction before the table is used in a brief or
certificate:

1. At `t=12`, the two surviving integral disks are **not**
   `∞^±`. They are the known-point disks
   `(y,X)=(0,1),(0,-1)`, i.e. desk-coordinate disks
   `(y,x)=(0,0),(0,-1)`. The odd-degree model has one further
   point at infinity, giving `#C_12(F_5)=3`; infinity is not an
   integral-`y` disk.
2. “`z ≡ 0 (mod 5)` corresponds to `v_5(y)<0`” is not correct
   under repo notation, where `z` is the descent-field generator
   and `y` is the curve coordinate. The correct statement is
   simply that integral `y` has `v_5(y) ≥ 0`, so an integral
   point cannot lie in the infinity residue disk. Do not use a
   congruence on descent `z` as a substitute for that valuation
   statement.

Subject to those corrections, the claimed collapse is real:
`t=12` has two affine disks and `t=18` has four affine disks.

## Coordinate and equation pin

Use desk coordinates

```text
x^2 + x + 1 = R_{2t}(y),        X = 2x + 1.
```

Then

```text
X^2 = 4 R_{2t}(y) - 3
    = 1 + 4 Σ_{k=1}^{2t-1} y^k
    = g_t(y).
```

Modulo 5,

```text
X^2 ≡ 1 - Σ_{k=1}^{2t-1} y^k (mod 5).
```

The squares in `F_5` are `0,1,4`; hence a residue class
`y mod 5` can contain an integral point only when the displayed
right-hand side is one of those values.

## Python recomputation

The following exact finite-field enumeration was run:

```python
for t in [6, 9, 12, 15, 18]:
    rows = []
    for y in range(5):
        rhs = (1 + 4 * sum(pow(y, k, 5)
                           for k in range(1, 2*t))) % 5
        roots = [X for X in range(5) if X*X % 5 == rhs]
        rows.append((y, rhs, roots))
    print(t, rows)
```

Output, rewritten as `y : g_t(y) mod 5 : X mod 5 roots`:

| t | y=0 | y=1 | y=2 | y=3 | y=4 | surviving y | affine disks |
|---:|---|---|---|---|---|---|---:|
| 6  | `1 : ±1` | `0 : 0`  | `2 : —` | `2 : —` | `2 : —` | `{0,1}`   | 3 |
| 9  | `1 : ±1` | `4 : ±2` | `4 : ±2` | `3 : —` | `2 : —` | `{0,1,2}` | 6 |
| 12 | `1 : ±1` | `3 : —`  | `2 : —` | `2 : —` | `2 : —` | `{0}`     | 2 |
| 15 | `1 : ±1` | `2 : —`  | `4 : ±2` | `3 : —` | `2 : —` | `{0,2}`   | 4 |
| 18 | `1 : ±1` | `1 : ±1` | `2 : —` | `2 : —` | `2 : —` | `{0,1}`   | 4 |

This agrees with the user's surviving-residue and disk-count
columns in every row.

In desk coordinates `x=(X-1)/2`, the affine residue disks are:

| t | disks `(y,x) mod 5` |
|---:|---|
| 6  | `(0,0), (0,4), (1,2)` |
| 9  | `(0,0), (0,4), (1,3), (1,1), (2,3), (2,1)` |
| 12 | `(0,0), (0,4)` |
| 15 | `(0,0), (0,4), (2,3), (2,1)` |
| 18 | `(0,0), (0,4), (1,0), (1,4)` |

These match the existing p=5 bridge/pipeline disk tables where
those tables exist.

## Even-t shortcut

The user's even-`t` observation also verifies. For even `t`,
direct evaluation gives

```text
g_t(2) ≡ g_t(3) ≡ g_t(4) ≡ 2 (mod 5),
```

and `2` is a nonsquare modulo 5. Thus every even `t` kills
`y ≡ 2,3,4 (mod 5)` immediately. This applies to
`t=6,12,18` in the table. It does not apply to odd `t=9,15`,
whose surviving classes are as recomputed above.

## Good reduction check

For

```text
g_t(z) = z^{2t-1} + 4(z^{2t-2} + ... + 1),
```

exact Python/SymPy discriminant computation gives

```text
v_5(disc(g_t)) = 0    for t = 6, 9, 12, 15, 18,
```

and `gcd(g_t, g_t')` has degree `0` over `F_5` in all five
cases. So `W^2=g_t(y)` has good reduction at 5 for these five
curves. In particular, the apparent `t=6` issue from
`g_6(1)=45` is not bad reduction: `g_6'(1) ≡ 1 (mod 5)`, so
`y ≡ 1` is a simple residue root. The corresponding residue
point `(y,X)=(1,0)` is one ramified affine disk; its centre is
the Hensel root `r ≡ 1 (mod 5)` of `g_6`, with `X=0`, not the
literal rational point `y=1`.

## Row-by-row interpretation

- **t=6:** 3 affine disks. Two known-point disks over `y=0`
  and one ramified disk over `y=1`. Correct as stated.
- **t=9:** 6 affine disks, forming three hyperelliptic-involution
  pairs over `y=0,1,2`. Correct as stated. This is the largest
  disk count among the five.
- **t=12:** 2 affine disks, both known-point disks over `y=0`.
  The count is correct, but the parenthetical must read
  “known-point disks `(0,0),(0,-1)`”, not “`∞^±` only”.
  Including infinity, `#C_12(F_5)=3`, which is the
  Exact-3 shape already recorded in the repo.
- **t=15:** 4 affine disks over `y=0,2`; `y=1,3,4` are dead.
  Correct as stated.
- **t=18:** 4 affine disks over `y=0,1`; `y=2,3,4` are dead.
  Correct as stated. There is no rational point with literal
  `y=1`, since `g_18(1)=141` is not a rational square, but the
  two residue disks `(y,X)=(1,±1)` do contain `Q_5` points by
  Hensel (`X` is a unit there). They therefore still need
  Coleman gates; “no Q-point at `y=1`” must not be read as
  “the `y≡1` disks are empty over `Q_5`”.

Calling the four `t=18` disks “two conjugate pairs” is fine as
involution bookkeeping, but each of the four residue disks is
individually `F_5`-rational and needs its own gate/row check in
the existing bridge shape, even if rows can be chosen
symmetrically.

## What the collapse does and does not prove

The table proves only the residue-disk restriction. It does
not by itself close any `t`: each surviving disk still needs
the Coleman annihilator-row gate (known-point disks: centre
zero plus unit linear coefficient; other disks: unit constant
term, in the existing bridge normalisation), together with the
rank/Selmer input that produces a true annihilator row.

Branch A `y ≡ 0 (mod 12)` imposes no additional restriction
modulo 5, so no further residue class in the table is removed
by the Branch A congruence alone.

## Friction footer

- Trouble: the numerical table was correct, but two labels
  (`∞^±` at `t=12`; descent-`z` congruence for the infinity
  disk) would have propagated a wrong disk assignment into a
  certificate brief.
- Rule: p-adic disk tables must state coordinates explicitly
  (`(y,X)` vs desk `(y,x)`), list affine disks separately from
  infinity, and give the `#C(F_p)` total as a checksum:
  affine disks + 1 for this odd-degree model.
- Rule: “no rational point at the centre residue” and “empty
  residue disk over `Q_p`” are different claims; disk tables
  must say which one is meant, with the Hensel derivative/root
  check recorded.
