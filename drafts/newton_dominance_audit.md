# Newton-dominance audit — user claim vs ramified-disk series (C7, p=3)

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light Sage 10.10 probe
(prec 15, ~20s) + elementary Python checks this session; numbers
HEURISTIC until exported with provenance/guard precision.
Uncommitted until both walls finished (Jason).

Claim under audit (Jason, 2026-12-19 11:30 PST): with local
uniformizer `w = W` at `S`, the `k=1` term `a2 w^3/3` shifts up
by `2m-1` on `v3(w) >= m`; at `m=2` (`9 | W`) shift `+3`, so the
`v3(c0)=2` row dominates `k=1` if `v3(a2) >= 0`; stepping to
`y = y_S mod 243` (`m=3`) bumps shift to `+5`. Plus prime-switch
remarks audited in §5.

## 0. Verdict

**Substance correct, and stronger than stated — but the
comparison as phrased mixes two centres, and the mod-243 step
is unnecessary and mis-scaled.**

1. The dominance that matters is **linear term vs cubic term in
   the series centred at the Weierstrass point `S`**, not
   `c0` (constant term at the `x=4` centre in
   `drafts/coleman_ramified_disk_route.md` §4) vs cubic term.
   Numerically they coincide (`v3(c0)=2` at `x=4` *because*
   the linear term dominates there), but `c0` is not a term of
   the `S`-centred series: that series has **no constant term**
   (§2). Exporting "c0 dominates k=1" would misstate the
   consumed inequality.
2. With that correction, dominance holds already at `m=1`,
   i.e. on the **whole endgame disk** `x = 1 mod 3`, not just
   the `x = 4 mod 9` subdisk: for rows with unit linear
   coefficient, `v3(F_alpha(P)) = m` exactly for every
   `P != S` in the disk, so `F_alpha(P) != 0`. The subdisk
   refinement in ramified-disk §4 (mod 9 table, mod 27 joint
   table) is **not needed for C7 rank-1** if an annihilator row
   with `v3(b0)=0` is exported. Probe: 3 of 5 primitive rows
   qualify (§3).
3. `y = y_S mod 243` is not `m=3`: `v3(y-r) = 2m` (§1), so
   `m=3` is `y = r mod 729`. A point with `y = r mod 243`
   automatically has `v3(y-r) >= 6` (valuation of `g(y)=w^2`
   is even), so the mod-243 condition, restricted to curve
   points, already forces the mod-729 one. Either way the
   step is moot given (2): `x = 4 mod 9` forces `m=2`
   *exactly* (`W = 2x+1 = 9 mod 18`), and dominance at `m=2`
   is strict with margin 3.

## 1. Series at S (the series the claim is about)

Desk model `x^2+x = f_7(y)`, `f_7 = y+...+y^13`,
`W = 2x+1`, `W^2 = g_7(y) := 4f_7(y)+1 = 4R_14(y)-3`.
`S = (r, -1/2)` desk, `g_7(r)=0`, `r = 2+3^4+3^6+...` in
`Q_3`, `g_7'(r)` a unit (ramified-disk §0; re-verified prec
15: `v3(g_7'(r))=0`). Local uniformizer at `S`: `w = W`
(user's `w`; note ramified-disk doc uses `W` for the point —
rename on export to avoid collision).

- `y - r = w^2/g_7'(r) + O(w^4)`, coefficients in `Z_3`
  (implicit function theorem, `g_7'(r)` unit, `r` integral,
  `g_7` integral coefficients). Hence `v3(y-r) = 2 v3(w)`.
- Bridge differential `omega_i = y^i dy/W`, annihilator row
  `alpha = sum a_i omega_i`, `A(y) = sum a_i y^i`, primitive
  integral row (`min v3(a_i)=0`):
  `alpha = (b0 + b2 w^2 + b4 w^4 + ...) dw` with
  `b_{2k} in Z_3` for all `k` (same IFT integrality;
  `dy/W = 2 y'(w^2) dw`). Explicitly
  `b0 = 2A(r)/g_7'(r)`,
  `b2 = 2a A'(r) a + 4b A(r)` where `a = 1/g_7'(r)`,
  `b = -g_7''(r) a^2/(2 g_7'(r))`
  (probe: `v3(a)=0`, `v3(b)=1`, `v3(g_7''(r))=1`).
- `F_alpha(P) = int_{P0}^P alpha` (ramified-disk §2) expands
  at `S` as
  `F_alpha = F_alpha(S) + b0 w + (b2/3) w^3 + (b4/5) w^5 + ...`
  The user's `a2` is this `b2`; user's `k=1` term is
  `(b2/3) w^3`. Denominator `3` is exactly the integration
  denominator `2k+1` at `k=1`; in general term `k` carries
  denominator `2k+1`.

## 2. Constant term vanishes — c0 is not in this series

`F_alpha(S) = 0` exactly: `[S - P0] = [S-inf] - [P0-inf]`,
`[S-inf]` is 2-torsion (Weierstrass point), `[P0-inf] = D0`,
and `alpha` annihilates `log D0` by construction; Coleman log
kills torsion in the `Q_3`-vector space. Probe confirms:
row values of `F_alpha(S)` have `v3 >= 11` at prec 15
(precision floor, consistent with exact 0), vs `v3(c0) =
[4,2,2,2,5]` at the `x=4` centre (ramified-disk §4,
reproduced exactly this session, as were centres `x=1,7`:
`[2,1,1,1,2]`).

So the user's sentence "your `v3(c0)=2` row already dominates
`k=1`" compares a constant term from the `x=4`-centred series
with a cubic term from the `S`-centred series. The correct
consumed statement: **linear term `b0 w` (valuation
`v3(b0)+m = 2` at `m=2` for unit-`b0` rows) dominates cubic
term `(b2/3) w^3` (valuation `>= 3m-1 = 5`) and all higher
terms.** The `x=4` centre value `v3(c0)=2` is then a
*consequence* (evaluate at `w=9`), not an input.

## 3. Dominance arithmetic, all k, and probe values

Term `k>=1` valuation: `>= (2k+1)m - v3(2k+1)` (using
`v3(b_{2k}) >= 0`). Linear term: `v3(b0)+m`. Strict dominance
of linear term iff for all `k>=1`:
`2km - v3(2k+1) > v3(b0) - v3(b_{2k})`.
User's shift `2m-1` is the `k=1` case of the left side
*relative to the linear term*, under `v3(b2)=v3(b0)`; in
general shift `= 2m-1 + v3(b2) - v3(b0)`. The user's
hypothesis `v3(a2) >= 0` is the right integrality input but
must be paired with `v3(b0)=0`, which the claim omits.

For unit-`b0` rows: `2km - v3(2k+1) >= 1` for all `k>=1`,
`m>=1` (worst case `k=1,m=1`: `2-1=1`; `v3(2k+1) <=
log_3(2k+1) < 2k`). Hence **`v3(F_alpha(P)) = m` exactly**
for every `P != S` with `v3(w)=m>=1`, i.e. every endgame
point (`x=1 mod 3` iff `3|W` iff `m>=1`). No subdisk
refinement, no mod-243 step. The only Coleman zero of such
`alpha` in the ramified disk is `S` itself (`x=-1/2`, not a
rational endgame point) — this also corrects ramified-disk
§4's "genuine Coleman zero in that subdisk" phrasing: the
zero is `S`, in the residue disk but in no integer subdisk
`x = 4 mod 9` (`w=9 mod 18` there, `m=2` exactly).

Probe (prec 15, primitive rows as in ramified-disk §2;
`logD` valuations `[2,2,1,1,2,2]` reproduced):

| row | v3(b0) | v3(b2) | lin m=2 | cubic m=2 | lin m=3 | cubic m=3 |
|-----|--------|--------|---------|-----------|---------|-----------|
| 0 | 2 | 0 | 4 | 5 | 5 | 8 |
| 1 | 0 | 1 | 2 | 6 | 3 | 9 |
| 2 | 0 | 0 | 2 | 5 | 3 | 8 |
| 3 | 0 | 0 | 2 | 5 | 3 | 8 |
| 4 | 4 | 0 | 6 | 5 | 7 | 8 |

Rows 1–3 are the dominance rows (`b0` unit). Row 4 shows why
`v3(b0)=0` cannot be dropped: cubic beats linear there.
`b0 = 2A(r)/g_7'(r)`, `g_7'(r)` unit, so gate is exactly
**`v3(A(r)) = 0`** for some primitive annihilator row —
export that, not a `c0` valuation. (Equivalently `A(r)` unit;
`r = 2 mod 81`, so `A(2) mod 3 != 0` suffices and is a
finite check once row coefficients are exported mod 3.)

Caveats before this closes anything: rank-1 annihilator
input only (`D0`; full rank/Selmer input still Wall 1);
row primitivity/integrality convention must match Lean cert
shape; `F_alpha(S)=0` and series integrality are labelled
theory fields in the bridge, not proved by the probe;
t=13,19 need per-t `g_t` root `r=2 mod 3`, `g_t'(r)` unit,
and a unit-`A(r)` row (ramified-disk §4 step 3) — dominance
arithmetic itself is t-independent given those.

## 4. The mod-243 / m=3 step

As stated, mis-scaled and unnecessary:

- `m = v3(w)`, `v3(y-r) = 2m`. `m=3` iff `y = r mod 729`
  (for points; `y = r mod 243` plus curve equation forces
  `v3(g_7(y))` even, hence `>=6`, hence `y = r mod 729`
  anyway). User's "`y = y_S mod 243` (`m=3`)" conflates
  `v3(y-r)>=5` with `m=3`.
- Shift at `m=3` is indeed `2m-1 = 5` relative (cubic val
  `>=8` vs linear `3`, table above), but dominance margin at
  `m=2` is already 3, and at `m=1` already 1. Refinement
  buys margin that is not needed; the binding constraint is
  existence of a unit-`b0` row, not `m`.

## 5. Prime-switch remarks

- "`f_t(-1) = -3`": notation slip. Desk `f_t(y) =
  y+...+y^{2t-1}` gives `f_t(-1) = -1`; `g_t(-1) =
  4R_{2t}(-1)-3 = -3`. Legendre `(-3/7) = +1` correct
  (`-3 = 4 mod 7`), so above `y=-1` over `Q_7`, `W = +-2`,
  non-Weierstrass. **But this does not avoid the endgame
  ramified disk**: that disk is `y = 2 mod 3` (residue class
  `-1 mod 3`), not the fibre over the integer `y=-1`.
  Switching to `p=7` abandons the mod-36 endgame congruence
  entirely (`y=20 mod 36` restricts nothing mod 7) and
  replaces one ramified disk with all residue disks:
  `#C_t(F_7)` affine `= 9,7,9` for `t=7,13,19` (Python
  enumeration this session; plus infinity), each needing a
  lead gate, at genus 6/12/18. It is a different Chabauty
  setup (multi-disk, no congruence), not a drop-in avoidance
  of the `v3(1/3)` penalty — and §3 shows that penalty is
  already absorbed by dominance at `p=3`. Do not switch on
  this basis; `p=7` remains only a fallback if unit-`A(r)`
  rows fail at t=13/19.
- Branch A: "`f_t(0)=1`" is again `g_t(0)=1` (desk
  `f_t(0)=0`); substance correct: `y=0` gives `W=+-1`, unit
  at every odd prime, known points `(0,0),(0,-1)` never
  Weierstrass. `p=5` when `3|t` is already the design
  (`drafts/coleman_alt_prime_3divt.md`, checked p=5 bridge);
  no change.

## 6. Recommended export / next steps

1. Replace subdisk-refinement gate (ramified-disk §4 steps
   1–2) for C7 with: primitive annihilator row, `A(2) mod 3
   != 0` (finite), series shape `F = b0 w + sum_{k>=1}
   b_{2k} w^{2k+1}/(2k+1)`, `b_{2k} in Z_3`, `b0` unit,
   `3|w` on endgame. Lean bridge series shape must be
   re-pinned to `S`-centred `w` parameter (current p=3 bridge
   is `P*`-centred, `v=x-1`, `c0` lead — that lead fails;
   this is a different, working lead).
2. Per t=13,19: verify `g_t` root `r=2 mod 3` with unit
   derivative and unit-`A(r)` row existence under the actual
   annihilator (rank/Selmer-dependent; Stoll rows included).
3. Keep `p=7` documented as fallback only, with disk counts
   above; do not present `y=-1` fibre as endgame avoidance.

## Friction footer

- Slowed by: centre/notation collisions across three docs —
  `c0` means constant term at `P*`/`x=4` centre in
  ramified-disk doc but the claim uses it as the dominant
  coefficient at `S`; `W` is both point and coordinate;
  `f_t` vs `g_t` slips in the claim (`f_t(-1)`, `f_t(0)`).
  Each required re-derivation before the arithmetic could be
  checked.
- Guessed: nothing load-bearing; series integrality and
  `F_alpha(S)=0` argued in §1–2, probe-consistent at prec 15
  (row `F(S)` valuations `>=11` = precision floor, not a
  proof). Row basis is the probe's primitive kernel basis;
  unit-`b0` existence is basis-independent (some row in the
  annihilator lattice) but exported row must be pinned.
- Rule that would help: dominance claims state centre,
  parameter, and both coefficients' valuations
  (`v3(b0)`, `v3(b2)`) plus the all-`k` tail bound — a shift
  formula alone (`2m-1`) hides the unit-`b0` hypothesis and
  invites centre-mixing. External-claim audits should first
  pin which series each named coefficient belongs to.
