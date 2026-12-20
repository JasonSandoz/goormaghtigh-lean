# Coleman probe reconciliation — Newton dominance vs subdisk survivor (C7, p=3)

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS, no new Sage run needed
(analytic identification below uses only numbers already in the
two drafts). Uncommitted until both walls finished (Jason).

Question (Jason, 2026-12-19 11:37 PST): an S-centred series with
unit `b0` forcing `v3(F_alpha(P)) = m` on the whole endgame disk
cannot coexist with a genuine surviving zero-signature class at
`x = 364 mod 729`. Compare local parameter at `S` (exact
uniformizer `w = W` vs `x - x(S)`) and primitive row
normalization across `drafts/newton_dominance_audit.md` and
`drafts/coleman_subdisk_c7.md` before dropping into the subdisk.

## 0. Verdict

**No conflict. Both probes are correct as computations; the
subdisk draft's interpretation ("genuine Coleman zero in the
subdisk / refinement isolates it, never excludes it") is wrong.
The nested survivor classes converge 3-adically to `S` itself,
the one zero the Newton audit already accounts for. The Newton
interpretation is the correct one: for a unit-`b0` annihilator
row, `F_alpha(P) != 0` for every endgame point `P != S`, with
`v3(F_alpha(P)) = v3(W(P))` exactly. Subdisk refinement is
unnecessary for C7 rank-1; do not staff MW sieve / second prime
against the `x = 364 mod 729` class on the basis of the subdisk
draft §0.3/§4.**

The apparent conflict came from comparing a *sufficient*
exclusion test (subdisk dominance `v3(c0) < k`) with an *exact*
valuation (`v3(F) = m`). Failure of the sufficient test at the
surviving class is exactly what the exact valuation predicts:
there `v3(c0) = k = m`, finite, so `F != 0` — excluded as a
rational point (which needs `F = 0`), just not by that test.

## 1. Same local parameter (up to a 3-adic unit)

Desk model `x^2+x = f_7(y)`, `W = 2x+1`, `W^2 = g_7(y) = 4f_7+1`,
`S = (r, -1/2)`, `g_7(r) = 0`, `r = 2 mod 81`.

- Newton audit: uniformizer `w = W` at `S`.
- Subdisk draft: recentred parameter `v = x - x0` at integer
  centres `x0`, with `c1 = A(y_c)/f_7'(y_c)`.
- `x - x(S) = x + 1/2 = W/2 = w/2`: the two parameters differ by
  the 3-adic unit `1/2`. There is no parameter mismatch.
  Consistently, `alpha = A(y) dy/W = (A(y)/f_7'(y)) dx`
  (since `dy/dx = W/f_7'(y)`), so subdisk `c1 = A(y_c)/f_7'(y_c)`
  and Newton `b0 = 2A(r)/g_7'(r) = A(r)/(2 f_7'(r))`
  (using `g_7' = 4 f_7'`) satisfy `c1 -> 2 b0` as centre -> S,
  the factor 2 being `dw/dx`. In particular
  **`v3(c1) = 0` at centres near S iff `v3(b0) = 0` iff
  `v3(A(r)) = 0`** — the two drafts' gate conditions are the
  same condition.

## 2. Same primitive rows

Both drafts: annihilator = kernel of `logD` (rank-1, D0 only),
dim 5, primitive integral rows (`min v3(a_i) = 0`), bridge basis
`omega_i = y^i dy/W`. Row correspondence is index-shifted only:

| Newton row (0-idx) | v3(b0) | subdisk row (1-idx) | v3(c1) | v3(c0) at x0=4 |
|---|---|---|---|---|
| 0 | 2 | 1 | >=5 (ramified §2) | 4 |
| 1 | 0 | 2 | 0 | 2 |
| 2 | 0 | 3 | 0 | 2 |
| 3 | 0 | 4 | 0 | 2 |
| 4 | 4 | 5 | 2 | 5 |

Gate rows 1–3 (Newton) = rows 2–4 (subdisk): unit `b0`, unit
`c1`, identical `v3(c0)` patterns. No normalization discrepancy;
basis-conversion factors `2^{2i-11}` are 3-adic units and affect
neither. (Export must still pin one named row — both drafts
agree on this.)

## 3. Survivor classes are the approach to S, with v3(F) = m

Subdisk surviving centres and their `W = 2x0+1`:

| centre x0 | W = 2x0+1 | m = v3(W) | min v3(c0) (gate rows) |
|---|---|---|---|
| 4 | 9 | 2 | 2 |
| 13 | 27 | 3 | 3 |
| 40 | 81 | 4 | 4 |
| 121 | 243 | 5 | 5 |
| 364 | 729 | 6 | 6 |

`min v3(c0) = m` at every centre is precisely the Newton exact
valuation `v3(F_alpha(Q0)) = m` evaluated at the centre point
`Q0`. The nested classes `x = 4 mod 9`, `13 mod 27`, `40 mod 81`,
`121 mod 243`, `364 mod 729`, ... have `W = 3^k mod 3^{k+1}`,
i.e. `x -> -1/2`, `y -> r` 3-adically: **they converge to `S`**,
where `F_alpha(S) = 0` exactly (Newton §2: `[S-P0]` is
torsion-minus-D0). The "simple Coleman zero signature"
`min v3(c0) = k` is the signature of that known zero at `S`,
seen from integer centres at distance `3^{-k}`. It is not a
second zero in the endgame congruence: no integer `x` equals
`-1/2`, and every actual endgame point has finite
`m = v3(2x+1) >= 1`, hence `v3(F_alpha(P)) = m < infinity`,
hence `F_alpha(P) != 0`.

Sibling classes check the same way: e.g. `x = 22 mod 27` centre
`W = 45`, `m = 2`, `min v3(c0) = 2 = m` (subdisk table), and
every point of the class has `W = 9(5+6k)`, `m = 2` exactly, so
`v3(F) = 2 != infinity`: dead by exact valuation, as the
subdisk dominance test also found (`2 < 3`). The dominance test
`v3(c0) < k` kills exactly those classes whose points all have
`m < k`; it is silent precisely on the class with `m >= k`
(the S-approaching class), where exact valuation still kills
every individual point. Sufficient vs exact — no contradiction.

Corrections to record in the subdisk draft's claims (do not edit
it from this scope; flag for main agent): §0.3 "genuine 3-adic
Coleman zero; refinement isolates, never excludes" and §4
closers (MW sieve / second prime / height against
`(364,812) mod 729`) are superseded — the zero is `S`, already
excluded from the endgame by `x` integral. Congruence results
§1–2 (`y = 164 mod 324`, mod-243/729 tables) stand and are
consistent: they describe the S-approaching classes.

## 4. Exact gate to export (C7 rank-1, p=3)

Per Newton audit §6, now cross-validated against the subdisk
centres:

1. One named primitive annihilator row `alpha = sum a_i omega_i`
   (bridge basis, conversion `2^{2i-11}` stated), `A(y) = sum
   a_i y^i`, with **finite gate `A(2) mod 3 != 0`** (implies
   `v3(A(r)) = 0` since `r = 2 mod 3`; equivalently unit `b0`,
   equivalently unit `c1` at any centre `y_c = 2 mod 3`).
2. Series shape at `S`: `F_alpha = b0 w + sum_{k>=1} b_{2k}
   w^{2k+1}/(2k+1)`, `w = W = 2x+1`, `b_{2k} in Z_3`, `b0` unit,
   constant term `F_alpha(S) = 0` — labelled theory fields
   (IFT integrality; torsion/D0 vanishing), not probe claims.
3. Consumed inequality: endgame `x = 1 mod 3` gives `m =
   v3(w) >= 1`; tail term `k>=1` has valuation
   `>= (2k+1)m - v3(2k+1) > m` (worst `k=1,m=1`: `2 > 1`), so
   `v3(F_alpha(P)) = m`, `F_alpha(P) != 0`. No subdisk, no
   mod-243/729 step, no `c0` lead (the `P*`-centred `v3(c0)=0`
   lead remains failed/uninstantiable — different centre).
4. Rank-1 input only: this closes the C7 endgame disk given
   annihilator of `log D0` + finite-index/rank input from
   Wall 1; it is not by itself a rank proof. t=13,19: per-t
   root `r_t = 2 mod 3` (residues 38/47 mod 81 per subdisk
   general-t draft — do not template C7 classes), `g_t'(r_t)`
   unit, and a unit-`A(r_t)` row under the actual annihilator;
   dominance arithmetic is t-independent given those.

## Friction footer

- Slowed by: the two drafts never state their centre/parameter/
  row in a common frame — `c0` is a constant term at integer
  centres in one, absent at `S` in the other; row indexing
  0- vs 1-based; "survives" (dominance test silent) read as
  "zero exists" in subdisk §0.3. Reconciliation required
  recomputing `W` at each centre, which neither draft tabulates.
- Guessed: nothing load-bearing; identification is arithmetic
  on the drafts' own numbers (`W = 9,27,81,243,729` vs
  `min v3(c0) = 2,3,4,5,6`). No new Sage run: a prec-15 rerun
  would only reproduce both tables.
- Rule that would help: Coleman centre tables always include
  `v3(W(centre))` (distance to the Weierstrass point) alongside
  `v3(c0)`; and "surviving class" claims must state whether
  survival means test-silent or zero-proved, and name the limit
  point of nested classes before proposing sieve/second-prime
  closers. Dominance briefs state centre, parameter, both
  coefficient valuations, all-k tail bound (Newton footer rule,
  endorsed).
