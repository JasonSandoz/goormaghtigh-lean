# Audit: user Theorem 1 — P0 Coleman zero-theorem, Branch A, p = 3 and p = 5

Date: 2026-12-19. Disjoint scope: this file only. No Lean, no git,
no heavy CAS. Light exact Python (fractions) this session, §5.
Uncommitted until both walls finished (Jason).

Claim under audit (Jason, 2026-12-19 18:43 PST): every `C_t` has
`P0 = (0, ±1)`, `1/X(y) = sum (-1)^k C(2k,k) w^k in Z[[y]]`, and
with `j0 = min{j : alpha_j not 0 mod p}` on any primitive
annihilating row `alpha`, Newton dominance closes the whole
`v_p(y) >= 1` disk with unique zero `y = 0` for

- `p = 3` (`3 ∤ t`: 8, 10, 11, 14, 16, 17, 19): `j0 in {0,2,3}`
  (min gap 1 at `m = 1`; `j0 = 1` ties at `m = 1`, clears `m >= 2`);
- `p = 5` (`5 ∤ t`: 6, 9, 12, 18): `j0 in {0,1,2}`, i.e.
  `(alpha_0, alpha_1, alpha_2) != (0,0,0) mod 5`;
- `t = 12` corollary: `y = 0 mod 5` is the only `Q_5` residue disk
  pair, so one such row closes 100% of Branch A `t = 12` at `p = 5`;
  `t = 18` kills `y = 0 mod 5`, leaving only `y = 1 mod 5`.

## 0. Verdict

**Series, disks, and `j0 = 0` are correct. The stated `j0` sets are
not sufficient as stated.** Newton dominance at `P0` is governed by
the valuations of the *integral's* coefficients `c_e`, not by `j0`
alone: lower coefficients `alpha_j`, `j < j0`, contribute to `c_e`
for `e <= j0` with valuation exactly `1` in the worst case, and
those terms tie or beat the `j0` leading term at `m = v_p(y) = 1`
(and dominate it for `m >= 2`). Explicit integral rows with
`j0 = 2, 3` at `p = 3` and `j0 = 1, 2` at `p = 5` have
`F_alpha` vanishing at a second point with `v_p(y) = 1` (§3,
Hensel-verified). These rows are not exhibited as annihilators of
any specific `t`, so the audit conclusion is precise:

- the *dominance argument from `j0` alone* is invalid outside
  `j0 = 0`;
- if annihilator rows in practice never realise the bad patterns,
  that is an extra fact about `Ann` mod `p` which must be stated
  and exported, not a consequence of primitivity + `j0`;
- the correct finite gate is on the actual coefficients `c_e`
  (Newton polygon), with `alpha_0` a `p`-adic unit as the clean
  sufficient special case (§4). Under that gate the `t = 12`
  corollary and `t = 18` slice statement are correct.

Do not staff the `t = 12` `p = 5` run on the
`(alpha_0,alpha_1,alpha_2) != 0 mod 5` gate; staff it on
`alpha_0 not 0 mod 5` (or the full polygon gate).

## 1. Notation pins

- Desk model `x^2 + x = f_t(y)`, `f_t = y + ... + y^{2t-1}`;
  `W = 2x + 1`, `W^2 = g_t(y) := 4 f_t(y) + 1
  = 1 + 4(y + ... + y^{2t-1})`, genus `g = t - 1`.
- Claim's `P0 = (0, ±1)` is in `(y, W)` coordinates; desk points
  `(0,0)`, `(0,-1)`. Non-Weierstrass (`W != 0`), `y` is a local
  parameter at both, `D0 = [P0+ - P0-]` up to sign.
- Claim's `X`, `w` must be pinned: the series is
  `1/W = sum_k (-1)^k C(2k,k) s^k` with
  `s = y + ... + y^{2t-1}` (so `W^2 = 1 + 4s` and
  `(1+4s)^{-1/2} = sum (-1)^k C(2k,k) s^k`). With `w = y` the
  coefficients are *not* the binomials. Since `s = y(1 + y + ...)`
  and `C(2k,k) in Z`, `1/W in Z[[y]]`: exact integers, zero
  denominators at any prime — confirmed (§5: coefficients
  `1, -2, 4, -10, 26, -70, 192, -534, ...`, independent of `t`
  to this order).
- Basis `omega_j = y^j dy / W`, `j = 0..g-1` (repo convention,
  `coleman_gate_general_t.md` §1; no `1/2`). Row
  `alpha = sum alpha_j omega_j`, `alpha_j in Z_p`, primitive
  `min_j v_p(alpha_j) = 0`, `A(y) = sum alpha_j y^j`.
- `F_alpha(P) = int_{P0+}^P alpha` on the `P0+` disk (and
  analogously `P0-`), so `F_alpha(P0) = 0` by construction.
  Consumed vanishing at a solution point is the labelled theory
  field: `alpha` annihilates the relevant MW logs / solution
  class, plus `[P0 - inf]`-type relations identifying the
  Coleman function based at `P0` with the annihilator function
  based at `inf` (involution: `F(P0+) = -F(P0-)` from `inf`,
  `D0 = P0+ - P0-` annihilated gives `F(P0+) = 0`). Provenance
  of `alpha` (full MW annihilator vs `log D0` / Stoll sigma-span)
  must be stated at export, exactly as for the Branch B gate.
- Good reduction: `disc(g_t) not 0 mod 3` iff `3 ∤ t`, and
  `not 0 mod 5` for `t in {6,9,12,18}` (Python, §5, via the
  closed-form discriminant of user Theorem 3; values mod 5 are
  `4,4,4,4`). The `p = 5` list in the claim is the `3 | t`
  subset where `p = 3` is bad, not the full `5 ∤ t` list
  (8, 11, 14, 16, 17, 19 also have `5 ∤ t`).

## 2. The expansion and where `j0` stops controlling it

On either `P0` disk, with `1/W = sum_{i>=0} a_i y^i`, `a_i in Z`,
`a_0 = 1`, `a_1 = -2`, `a_2 = 4`, `a_3 = -10`:

```
F_alpha(y) = int_0^y A(u)/W(u) du = sum_{e>=1} c_e y^e,
c_e = (1/e) sum_{j<e} alpha_j a_{e-1-j}.
```

Hence, writing `m = v_p(y) >= 1`:

- `c_{j0+1}` has valuation exactly `-v_p(j0+1)`: numerator
  `alpha_{j0} + sum_{j<j0} alpha_j a_{...}` is a unit mod `p`
  (lower `alpha_j` are `0 mod p`, `a_i in Z`). This part of the
  claim's mechanism is correct.
- But for `e <= j0`, `v_p(c_e) >= 1 - v_p(e)` is the only bound
  from `j0`, and it is attained (e.g. `v_p(alpha_0) = 1` gives
  `v_p(c_1) = 1`). Term valuations at `m = 1`:
  `e = 1` gives `2`, while the `j0` term gives
  `(j0+1) - v_p(j0+1)`, which is `2` for `(p,j0) = (3,2)`,
  `4` for `(3,3)`, `2` for `(5,1)`, `3` for `(5,2)`. So the
  lower terms tie (`(3,2)`, `(5,1)`) or strictly dominate
  (`(3,3)`, and `(5,2)` when `v_5(c_1) = 1`). For `m >= 2` a
  `v_p(c_1) = 1` linear term dominates everything, which is
  harmless *if* it is the unique minimum — but that depends on
  `v_p(alpha_0)`, `v_p(alpha_1)`, ..., i.e. on data `j0`
  discards. The claim's "min gap 1 at `m = 1`" for `j0 in
  {0,2,3}` at `p = 3` is false for `j0 = 2` (gap 0, tie
  `e = 1` vs `e = 3`) and the dominance direction is reversed
  for `j0 = 3`.
- `j0 = 1` at `p = 3`: claim says ties at `m = 1`, clears
  `m >= 2`. The `m >= 2` half is correct (case split:
  `v_3(alpha_0) = 1` gives unique linear minimum `1 + m`;
  `alpha_0 = 0` or `v_3(alpha_0) >= 2` gives unique `e = 2`
  minimum `2m`, since `e >= 3` terms are `>= 3m - v_3(e) > 2m`).
  But `m = 1` is exactly the Branch A case `v_3(y) = 1`
  (`y = 0 mod 12` gives only `m >= 1`), so `j0 = 1` does not
  close Branch A. Same at `p = 5`, `j0 = 1`: tie at `m = 1`.

In short: `j0` determines the first unit coefficient of `A`, but
Newton dominance at `P0` is determined by the first coefficients
of `F_alpha`, and integration mixes lower `alpha_j` into them
with only one power of `p` of suppression.

## 3. Counterexample rows (integral, primitive, second zero at `m = 1`)

Each row below is integral and primitive with the stated `j0`;
`F_alpha` is computed from the exact series (§5). In each case
`F_alpha(pz)/p^r mod p` is the displayed polynomial with a simple
root `z = z0 in F_p^*`, and every tail term `e` beyond those
displayed has valuation `>= r + 1` at `v_p(y) = 1` (bound
`v_p(c_e) >= -v_p(e)`, so term valuation `>= e - v_p(e)`, checked
in §5), so Hensel lifts `z0` to a genuine second zero
`y = pz`, `v_p(y) = 1`, `y != 0`, on the `P0` disk. Any `t` with
`g > j0` works; coefficients to the needed order are
`t`-independent.

| p | alpha (rest 0) | j0 | scaled reduction | root |
|---|---|---|---|---|
| 3 | `[0, 1]` | 1 | `F(3z)/9 = z^2(2+z)` | `z=1` |
| 3 | `[-3, 0, 1]` | 2 | `F(3z)/9 = z^3 - z` | `z=1` |
| 3 | `[0, 3, 0, 1]` | 3 | `F(3z)/27 = z^2(2+z)` | `z=1` |
| 5 | `[-15, 1]` | 1 | `F(5z)/25 = z(2+3z)` | `z=1` |
| 5 | `[25, 5, 1]` | 2 | `F(5z)/125 = z + 3z^2 + 2z^3` | `z=4` |

Exact coefficients (§5): e.g. `alpha = [-3,0,1]` gives
`c_1..c_6 = -3, 3, -11/3, 7, -74/5, 100/3`, term valuations at
`m = 1` are `2,3,2,4,5,5,...` — tie `e = 1,3`, not gap 1.
`alpha = [25,5,1]` at `p = 5` has
`(alpha_0,alpha_1,alpha_2) = (0,0,1) mod 5 != 0`, directly
refuting the `t = 12` gate as stated for arbitrary rows:
`c_1..c_6 = 25, -45/2, 91/3, -58, 604/5, -815/3`, term
valuations at `m = 1` are `3,3,3,4,4,7,...`.

Caveat, stated once and load-bearing: these are rows, not
exhibited annihilators. The theorem could still hold for the
actual annihilator lattice if `Ann mod p` avoids these patterns
(e.g. if every primitive annihilator row has `alpha_0` a unit,
or `v_p(alpha_0) = 1` with controlled `alpha_1`). That is a
per-`t` empirical/structural fact to export from the
log/annihilator computation — dimension of `Ann` alone does not
give it, same gap as `A(2) != 0 mod 3` on Branch B
(`coleman_gate_general_t.md` §3).

## 4. Corrected gate and what survives

**Sufficient gate (clean): `alpha_0` a `p`-adic unit (`j0 = 0`).**
Then `c_1 = alpha_0` is a unit, term valuation `m`, and every
`e >= 2` term has valuation `>= em - v_p(e) > m` for `p >= 3`,
`m >= 1` (since `(e-1)m >= e - 1 > v_p(e)` for `e >= 2`:
`p^{v_p(e)} <= e` forces `v_p(e) < e - 1`). Unique zero `y = 0`
on the whole `v_p(y) >= 1` disk, both signs `P0±`. This part of
the claim is correct with gap `>= 1` at `m = 1`.

**General finite gate (use this at export):** export the integral
row `alpha`, compute `c_e` exactly for `e = 1..E` (`E` large
enough that `e - v_p(e)` exceeds the observed minimum term
valuation at `m = 1`; tail bound `v_p(c_e) >= -v_p(e)` covers
`e > E`), and assert the Newton polygon condition: for every
`m >= 1`, `min_e (v_p(c_e) + em)` is attained at exactly one
`e`. Since large `m` is governed by the first nonzero `c_e`,
this is a finite check on `m = 1..M` for an explicit `M` from
the polygon slopes. Equivalent: no polygon segment of slope
`<= -1` after the first point. This gate subsumes `j0 = 0` and
also certifies rows like `v_p(alpha_0) = 1`, `alpha_1 = 0` at
`p = 5` where the linear term dominates — patterns `j0` cannot
see.

**Disks (Python §5, `g_t(y) mod p` square classes):**

- `p = 3`, `3 ∤ t` (`t = 8,10,11,14,16,17,19`): Branch A
  `y = 0 mod 12` lands in the `P0` disks `y = 0 mod 3`,
  `W = ±1`. Other residue disks (`y = 2 mod 3` ramified,
  `y = 1 mod 3` when square) are irrelevant to Branch A.
  A gate-passing row closes Branch A for that `t` outright
  (given Selmer/annihilator provenance + assembly wiring).
  Note `t = 8` already has Selmer `kerDim 3`, `sigma` cond1;
  `P0` at `p = 3` with `alpha_0` unit is the Coleman input to
  check first there, before `t = 17, 19` (only 3 primes above 3,
  per user Theorem 3 — annihilator existence is the scarce
  resource, prioritise `t = 10, 14, 16` as the user suggests).
- `p = 5`, `t = 12`: `g_12(y) mod 5` is a nonzero square only at
  `y = 0` (`y=1:3, y=2,3,4:2`, nonsquares). Only disk pair is
  `P0±`. Corollary correct **under the corrected gate**
  (`alpha_0 not 0 mod 5` or polygon gate), not under
  `(alpha_0,alpha_1,alpha_2) != 0 mod 5` (§3 last row).
- `p = 5`, `t = 18`: squares at `y = 0` (`W=±1`) and `y = 1`
  (`W=±1`); `y = 2,3,4` nonsquare. Gate-passing row kills
  `y = 0 mod 5`, leaving `y = 1 mod 5` — correct as claimed,
  under corrected gate. (Branch A `y = 0 mod 12` does not force
  `y = 0 mod 5`; this is a slice kill, not a closure.)
- `p = 5`, `t = 6`: squares at `y = 0`, ramified `y = 1`
  (`g=0`); `t = 9`: squares at `y = 0, 1, 2`. Slice kills only.

**Run order (endorsed with gate corrected):** `t = 12` at `p = 5`
first (single disk pair, cheapest closure if `alpha_0` unit row
exists), `3 ∤ t` curves to `P0` at `p = 3`, `t = 10, 14, 16`
before `17, 19` in the bnfinit/annihilator queue. At each curve
the exported datum is the row `alpha` + `c_e` polygon check,
not `j0`.

## 5. Python verification (exact, this session)

Fractions arithmetic; series from
`1/W = sum_k (-1)^k C(2k,k) s^k`, `s = y+...+y^{2t-1}`,
truncated order 12; `c_e` from §2 formula; term valuations
`v_p(c_e) + e` at `m = 1`; `g_t(y) mod p` for all `y in F_p`;
discriminant mod 3/5 from closed form.

- `1/W` coefficients `1,-2,4,-10,26,-70,192,-534`, all integers,
  identical for `t = 6,8,12,18` to order 7.
- Counterexample rows: exact `c_1..c_6` and term valuations as
  in §3 (full lists: `p=3, alpha=[0,1]`: vals `-,2,2,4,5,5`;
  `[-3,0,1]`: `2,3,2,4,5,5`; `[0,3,0,1]`: `-,3,3,4,5,5`;
  `p=5, [-15,1]`: `2,2,3,4,6,6`; `[25,5,1]`: `3,3,3,4,4,7`).
  Scaled reductions and simple roots as tabulated; tail bound
  `e - v_p(e)` exceeds the scale exponent for all larger `e`
  (checked to `e = 10`, analytic thereafter since
  `e - v_p(e)` is increasing for `e >= 4`, `p = 3, 5`).
- Disks: `t=12,p=5`: `g = [1,3,2,2,2]` for `y=0..4`;
  `t=18,p=5`: `g = [1,1,2,2,2]`; `t=6,p=5`: `g=[1,0,2,2,2]`;
  `t=9,p=5`: `g=[1,4,4,3,2]`; `p=3`, `3∤t`: `g(0)=1`,
  `g(2)=0`, `g(1) in {1,2}`.
- `disc(g_t) mod 3 = 0` iff `3 | t` on
  `t in {6,8,9,10,11,12,14,15,16,17,18,19}`;
  `disc mod 5 != 0` for `t in {6,9,12,18}`.

## Friction footer

- Trouble: a gate stated on the differential coefficients
  `alpha_j` (`j0`, `(alpha_0,alpha_1,alpha_2) != 0`) was
  asserted to control Newton dominance of the integral, whose
  coefficients `c_e` mix lower `alpha_j` in with only one power
  of `p` suppression; tie/dominance at `m = 1` — exactly the
  Branch A valuation — was missed, and the `t = 12` corollary
  inherited the bad gate.
- Rule: Coleman disk gates are stated and exported on the
  integral's coefficients `c_e` (Newton polygon / unique-minimum
  check with tail bound), never on `alpha_j` patterns alone;
  `alpha_0` unit is the only `j0`-only sufficient condition.
  Every claimed dominance gap is checked at `m = 1` against
  worst-case lower-coefficient valuations (`v_p(alpha_j) = 1`
  for `j < j0`, and `alpha_j = 0`), with one explicit
  counterexample row attempted per gate shape before it is
  staffed.
