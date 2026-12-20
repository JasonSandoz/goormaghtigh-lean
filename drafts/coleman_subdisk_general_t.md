# Coleman p=3 subdisk valuation tables — general t, esp. t=13,19

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this
file only. No Lean, no git, no heavy CAS. Light Python modular
enumeration this session (seconds). Uncommitted until both
walls finished (Jason).

## 0. Headline

The endgame subdisk structure at p=3 is **identical in shape
for t=7,13,19** and is completely governed by one simple
Hensel root `r_t` of `g_t = 4f_t+1`,
`f_t(y) = y+...+y^(2t-1)`, desk curve `x^2+x = f_t(y)`,
`X = 2x+1`, `X^2 = g_t(y)`:

- `v3(g_t(y)) = v3(y - r_t)` for all `y ≡ 2 mod 3`.
- A rational point needs `v3(g_t(y)) = 2·v3(X)` even.
  Writing `m = v3(X) ≥ 1` on the endgame disk
  (`x ≡ 1 mod 3`, `y ≡ 20 mod 36`, so `y ≡ 2 mod 9`):
  - `m = 1` (`x ≡ 1,7 mod 9`): `v3(g_t(y)) = 2`, i.e.
    `y ≡ r_t mod 9`, `y ≠ r_t mod 27`.
  - `m ≥ 2` (`x ≡ 4 mod 9`): `v3(g_t(y)) ≥ 4`, i.e.
    `y ≡ r_t mod 81`.
  - `m ≥ 3` (`x ≡ 13 mod 27`): `y ≡ r_t mod 729`.
- The root residues differ per t (§2), so the surviving
  `y`-classes differ — in particular the t=7 statement
  "only `y ≡ 2 mod 81` survives `x ≡ 4 mod 9`" becomes
  `y ≡ 38 mod 81` at t=13 and `y ≡ 47 mod 81` at t=19.
  **Do not copy t=7 residue classes to t=13/19.**

Notation warning (cost a check cycle): the user-supplied
quick-win note calls `g_7` "`f_7`" and states `81 ∣ f_7(y)`.
In repo notation `81 ∣ g_7(y) = 4f_7(y)+1`, equivalently
`f_7(y) ≡ 20 mod 81` (since `x ≡ 4 mod 9` gives
`f_7(y) = x^2+x ≡ 20 mod 81` at centre). Its valuation
numbers are `v3(g_7)`, verified below. Also its
`y ≡ 5,8,14,17,23,26 mod 27` classes have `y ≡ 2 mod 3` but
`y ≠ 2 mod 9`; the endgame congruence `y ≡ 20 mod 36`
already forces `y ≡ 2 mod 9`, so only
`y mod 27 ∈ {2,11,20}` can occur. Those extra classes are
correct `v3(g_7)=1` classes but are pre-excluded here.

## 1. Why one root governs everything

- `g_t(2)`: `v3 = 4,2,2` for `t = 7,13,19`
  (equivalently `v3(f_t(2)-2) = 2,2,3` up to the factor 4:
  `g_t(2) = 4(f_t(2)-2)+9`; at t=7 the two terms cancel to
  `v3=4`, at t=13/19 `v3(g_t(2))=2`).
- `g_t'(y) = 4f_t'(y)`, `f_t'(2) ≡ 1 mod 3` for all three t
  (`f_t'(2) mod 9 = 7,4,1`), so `g_t'(2)` is a 3-adic unit.
- Hensel: unique root `r_t ∈ Z_3`, `r_t ≡ 2 mod 9`,
  `g_t'(r_t)` a unit (simple root).
- Taylor at `r_t`: for `y ≡ 2 mod 3`,
  `g_t(y) = g_t'(r_t)(y-r_t) + O((y-r_t)^2)` with
  `Z_3`-coefficients; the quadratic tail has valuation
  `≥ 2·v3(y-r_t) ≥ v3(y-r_t)+1`, hence
  **`v3(g_t(y)) = v3(y-r_t)` exactly.** No per-class
  computation is needed beyond the root lifts; the tables
  below were nevertheless verified by direct enumeration
  mod `27/81/243/729` this session.

Consequence for refinement design: subdisk depth in `x`
and proximity of `y` to `r_t` are the same parameter.
`m = v3(X)`, `v3(y-r_t) = 2m`. Coleman centres at depth
`m` sit at distance `3^(2m)` from the Weierstrass point
`W_t = (r_t, 0)` in `y` — this is why `c0` acquires
3-divisibility at depth (t=7: `v3(c0) ≥ 1` at `m=1` centre
`x=1`, `≥ 2` at `m≥2` centre `x=4`; see
`drafts/coleman_ramified_disk_route.md` §2/§4). Expect the
same qualitative behaviour at t=13/19; the quantitative
row valuations are **not** computed here (rank > 1,
annihilator input owed — see §4).

## 2. Root lifts r_t

Unique class mod `3^k` with `g_t(y) ≡ 0 mod 3^k`
(enumerated; uniqueness is Hensel):

| k | mod | t=7 | t=13 | t=19 |
|---|-----|-----|------|------|
| 2 | 9 | 2 | 2 | 2 |
| 3 | 27 | 2 | 11 | 20 |
| 4 | 81 | 2 | 38 | 47 |
| 5 | 243 | 83 | 119 | 47 |
| 6 | 729 | 83 | 362 | 47 |
| 7 | 2187 | 812 | 362 | 1505 |
| 8 | 6561 | 2999 | 2549 | 1505 |

Note t=19: `r_19 ≡ 47 mod 729` already (root is
unusually close to 47); t=7: `r_7 ≡ 2 mod 81` but
`83 mod 243`, so `v3(g_7(2)) = 4` exactly, not more.

## 3. Valuation tables (endgame classes only, y ≡ 2 mod 9)

`v = v3(g_t(y))`; a point needs `v` even, `v = 2m`.
Classes listed mod 81; `v` exact where `< 4`, and
"`≥4`" is the single root class, resolved mod 243 below.

### t=13

| y mod 81 | v | verdict |
|----------|---|---------|
| 2, 20, 29, 47, 56, 74 | 2 | m=1 only: `x ≡ 1,7 mod 9` |
| 11, 65 | 3 | **impossible** (odd) |
| 38 | ≥4 | m≥2 possible: `x ≡ 4 mod 9` |

Mod 27 summary: `v=2` at `y ≡ 2,20`; `v=3` (dead) at
`y ≡ 11`. So at t=13 the dead mod-27 class is 11, and
`x ≡ 4 mod 9` forces `y ≡ 11 mod 27`, refined to
`y ≡ 38 mod 81` (the other lifts 11, 65 mod 81 die at
`v=3`). Joint with `y ≡ 20 mod 36`: `y ≡ 200 mod 324`.

Mod 243, root class lifts: `y ≡ 38, 200` give `v=4`
(m=2 exactly, `x ≡ 4,22 mod 27`); `y ≡ 119` gives
`v ≥ 5`, and `v=5` exactly there is impossible, so
m≥3 needs `y ≡ 362 mod 729` (then `x ≡ 13 mod 27`).

### t=19

| y mod 81 | v | verdict |
|----------|---|---------|
| 2, 11, 29, 38, 56, 65 | 2 | m=1 only: `x ≡ 1,7 mod 9` |
| 20, 74 | 3 | **impossible** (odd) |
| 47 | ≥4 | m≥2 possible: `x ≡ 4 mod 9` |

Mod 27 summary: `v=2` at `y ≡ 2,11`; `v=3` (dead) at
`y ≡ 20`. **Warning:** at t=19 the class `y ≡ 20 mod 27`
is dead outright — do not confuse it with the endgame
congruence `y ≡ 20 mod 36`, which is compatible with all
of `y mod 27 ∈ {2,11,20}` a priori; the equation kills
the 20 class. `x ≡ 4 mod 9` forces `y ≡ 20 mod 27`
refined to `y ≡ 47 mod 81`. Joint with `y ≡ 20 mod 36`:
`y ≡ 128 mod 324`.

Mod 243, root class lifts: `y ≡ 128, 209` give `v=4`
(m=2 exactly); `y ≡ 47 mod 243` gives `v ≥ 5`, in fact
`v ≥ 6` since `r_19 ≡ 47 mod 729`, so m=3 is possible
already at `y ≡ 47 mod 729` with no further restriction
until mod 2187 (`r_19 ≡ 1505`).

### t=7 (for comparison; user quick-win, repo notation)

| y mod 81 | v | verdict |
|----------|---|---------|
| 11, 20, 38, 47, 65, 74 | 2 | m=1 only |
| 29, 56 | 3 | impossible |
| 2 | ≥4 | m≥2 possible |

Mod 27: `v=2` at 11, 20; root class 2 has `v ≥ 4`
already mod 81. Joint `x ≡ 4 mod 9` + `y ≡ 20 mod 36`:
`y ≡ 164 mod 324`. Mod 243: `y ≡ 2,164` give `v=4`;
`y ≡ 83` gives `v ≥ 5`, m≥3 needs `y ≡ 83 mod 729`.

### Cross-t pattern

Dead mod-27 class (`v=3`): t=7 none at mod 27 (root
class already `v≥4`; dead classes appear mod 81 as
29, 56), t=13 class 11, t=19 class 20. Root class
mod 27: 2, 11, 20 respectively — i.e. `r_t mod 27`
cycles through the three endgame classes. Any joint
`(y mod 27, x mod 27)` Coleman table must be built per t
from §2, not templated from t=7.

## 4. Coleman implications / next steps

1. **Prefilter before any integral:** at each t, first
   split endgame by `m=1` vs `m≥2` using §3. The `m=1`
   classes (`x ≡ 1,7 mod 9`) are where a lead/dominance
   gate has a chance (centre distance `3^2` from `W_t`);
   `m≥2` centres are `3^4`-close to `W_t` and `c0`
   3-divisibility is expected to worsen with depth
   (t=7 evidence). Refinement that only pushes into
   `m≥2` without a dominance argument is chasing the
   Coleman zero, not excluding it.
2. **W-split route transfers in principle:** `W_t =
   (r_t,0) ∈ C_t(Q_3)` for t=13,19 by the same Hensel
   check (`g_t(2) ≡ 0 mod 9`, `g_t'(2)` unit) — verified
   arithmetically here; Sage endpoint behaviour at
   genus 12/18 is **not** probed in this file.
3. **Annihilator input still owed:** t=13/19 expected
   Selmer dims 3/6, rank unknown in `[1,3]`/`[2,6]`
   (parity). Row valuations `v3(c0), v3(c1)` per subdisk
   cannot be stated until generator/Stoll input lands;
   §3 tables are the congruence skeleton those rows must
   be evaluated against. Do not export lead claims from
   valuation tables alone.
4. **Precision budgeting:** depth-`m` centre work needs
   `c` valuations resolved past `v3(c0)` which grows
   with `m`; pre-register max depth (suggested `m ≤ 3`,
   i.e. mod 729 root class) and a dominance gate per
   surviving class before escalating precision.
5. Lean bridge series shape must consume the joint
   congruence (`y ≡ 20 mod 36` + §3 class + `x` class),
   not `x` class alone; exact consumed form still to be
   pinned against `h2_coleman_p3_bridge.lean`.

## 5. Reproduction (light Python, seconds)

```python
for t in [7,13,19]:
    for k in range(2,9):
        mod = 3**k
        cls = [y for y in range(mod)
               if (4*sum(pow(y,i,mod) for i in range(1,2*t))+1) % mod == 0]
        print(t, k, cls)   # unique root class, §2
    # §3: v3(g_t(y)) for y mod 81, y%9==2, via g_t(y) mod 81
```

## Friction footer

- Slowed by: notation collision in the incoming quick-win
  note (`f_7` there = `g_7` here; `81 ∣ f_7` would be
  false in repo notation) and its non-endgame
  `y mod 27` classes, both of which had to be reconciled
  before the t=13/19 tables could be trusted as the same
  statement. The underlying numbers verified exactly.
- Guessed: nothing in §2/§3 (enumeration + Hensel/Taylor
  argument). §4.1's expectation that `c0` divisibility
  worsens with depth at t=13/19 is extrapolated from
  t=7 probe rows, not computed.
- Rule that would help: subdisk/Coleman briefs state the
  model polynomial by formula (`g_t = 4f_t+1`, not just a
  name) and the exact endgame congruence set
  (`y ≡ 20 mod 36` ⇒ `y mod 27 ∈ {2,11,20}`) up front;
  residue-class claims should name the modulus at which
  the valuation is exact vs a lower bound (`v ≥ k` on a
  root class mod `3^k`).
