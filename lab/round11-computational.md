# Round 11 — Computational Mathematician: H2 Pell-orbit lifting

Hypothesis generation only, never proof. Nothing submitted.
Script: `round11-orbit.py` (563 lines), log: `round11-orbit.log` (135 lines),
runtime 32.6s, exit 0, no warnings/mismatches in log (grep-verified).

## 0. Orbit definition (exact; notation warning)

H2: `b^2+b+1 = R_{2k}(a)`, `k>=2`. The brief's `X=2b+1` is **not** the orbit
coordinate in the `X20` / `a^2|X` claims. I use:

- `Y = 2b+1`, so `Y^2 = 4*R_{2k}(a) - 3`;
- `X = 2*a^k`, `D = a-1`, so `X^2 - D*Y^2 = 3a+1 =: Nnorm`
  (check: `4a^{2k} - (a-1)(4R_{2k}(a)-3) = 4a^{2k}-(4a^{2k}-4)+3(a-1) = 3a+1`);
- `alpha = X + Y*sqrt(D)`, `Norm(alpha) = Nnorm`;
- `eps = u+v*sqrt(D)` = norm-1 fundamental unit of the order `Z[sqrt(D)]`
  (minimal `>1` with `u^2-D*v^2=1`, via continued fractions);
- seed orbits: `alpha_0 = x_0+y_0*sqrt(D)`, `x_0^2-D*y_0^2 = Nnorm`,
  `alpha_0 in [sqrt(Nnorm), eps*sqrt(Nnorm))`
  (equivalently `y_0>=0` and y-coordinate of `alpha_0/eps` is `<0`);
- orbit `alpha_n = alpha_0 * eps^n`, `X_n` its x-coordinate,
  recurrence `(X,Y) -> (uX+DvY, vX+uY)`.

A solution forces `X = 2a^k`, `k>=2`, hence `a^2 | X_n` for some seed orbit
and some `n>=0`. **Lifting** := some orbit hits `X_n = 0 mod a^2` within one
period `ord` = multiplicative order of `eps mod a^2`.
**Obstructed** := no seed orbit, or no orbit hits. Lifting is only the
`mod a^2` necessary condition passing; it does not give a solution
(`X/a^2 = 2a^{k-2}` is far stronger).

Method: seeds from sympy `diop_DN(D, 3a+1)`, normalized/deduped as above;
`ord` by verified candidate multiple `a^2*lcm_{p|a}(p-(D/p))` (factor 2 for
`p=2`; `eps^C=1 mod a^2` asserted for every a) + prime-factor reduction;
hit test by BSGS discrete log on `eps^{2n} = -alpha_0'/alpha_0 (mod a^2)`
with direct verification of candidates (handles `X_n=a^2/2` ambiguity).
Cross-checks: direct period iteration (order + hits, all orbits) for
`a<=200` OK; brute-force seed completeness for 179 a-values
(`a<=250`, `eps_u<=50000`, 845,096 Y-values scanned) OK. Seed completeness
for large-`eps` a rests on `diop_DN`'s algorithm, not independently proved
here — obstructed verdicts are computational certificates modulo that.

## 1. a=12 witness: CONFIRMED, seed-orbit-specific

`D=11`, `Nnorm=37`, `eps=10+3*sqrt(11)`, period `ord mod 144 = 24`.
Two seed orbits: `(9,2)` and `(24,7)`.

- Seed `(24,7)`: hits `0 mod 144` exactly at `n=20 mod 24`.
  `X_20 = 2354322406147142599801993824`, `X_20 mod 288 = 0`,
  `v2(X_20)=5`, `v3(X_20)=3` — divisible by `288=2*12^2`, in fact by
  `864=32*27`. Claim **true as stated for this orbit** (index from seed
  `(24,7)` at `n=0`).
- Seed `(9,2)`: hits `0 mod 144` at `n=3 mod 24` (`X_3=62064=144*431`);
  `X_20 mod 288 = 249`, **not** divisible; its `288`-hit is `n=27`.
  So "X20" is meaningless without naming the seed orbit — with `(24,7)`
  it is exact.
- `a=6` obstructed example verified: `D=5`, `eps=9+4*sqrt(5)`, seeds
  `(8,3),(12,5)`, period 4, `X_n mod 36` in `{8,24,28,12}` / `{12,28,24,8}`,
  never 0.

Conclusion: `a^2|X` cannot close H2 in general (a=12 lifts, with room:
`2a^2|X_20`); per-base orbit certificates are the correct scope.

## 2. Classification a in [3,1000], a-1 nonsquare

968 a-values (998 minus 30 with `a-1` square; those are the `a=s^2+1`
family already killed elementarily).

| class | count |
|---|---|
| lifting | **139** (313 lifting orbits) |
| obstructed, no seed orbit (norm eq insoluble) | 573 |
| obstructed, seeds exist, no `0 mod a^2` hit | 256 |
| obstructed total | **829** |

Seed orbits total 1007 over 395 a-values; orbits per a (with seeds):
1:12, 2:274, 3:13, 4:85, 6:10, 8:1.

- Lifting `a<=200`: 4, 9, 12, 14, 16, 20, 25, 33, 34, 36, 41, 42, 44, 49,
  52, 54, 56, 57, 58, 64, 66, 72, 74, 76, 81, 86, 89, 92, 100, 108, 116,
  121, 129, 134, 144, 160, 161, 162, 169, 182, 185, 196 (41 values;
  29 lifting `a<=100`; 97 even / 42 odd among all 139).
- Obstructed `a<=100`: 3, 6, 7, 8, 11, 13, 15, 18, 19, 21, 22, 23, 24, 27,
  28, 29, 30, 31, 32, 35, 38, 39, 40, 43, 45, 46, 47, 48, 51, 53, 55, 59,
  60, 61, 62, 63, 67, 68, 69, 70, 71, 73, 75, 77, 78, 79, 80, 83, 84, 85,
  87, 88, 90, 91, 93, 94, 95, 96, 97, 98, 99.
- Seed-but-no-hit `a<=200`: 6, 8, 21, 22, 24, 30, 32, 40, 46, 60, 69, 70,
  85, 90, 94, 96, 97, 104, 105, 110, 112, 114, 120, 124, 126, 132, 133,
  136, 140, 149, 152, 154, 156, 158, 165, 166, 174, 176, 177, 180, 184,
  186, 192, 200.
- Full lifting (139) and seed-but-no-hit (256) lists are in the log.

Periods `ord(eps mod a^2)`: min 4 (a=6, 110, 720), median 6495,
mean 39665.9, max 936056 (a=967), sum 38,396,549.
Largest: (936056,967), (830832,911), (823556,907), (787656,887),
(684756,827), (678152,823), (658532,811), (564752,751), (529256,727),
(496506,997). Bit-length distribution in log. Periods are `O(a^2)`-scale,
so per-base certificates are cheap to state but the naive full-period
scan sums to 38M steps — BSGS/order-reduction is the right implementation.

### Rank-of-apparition scope (addendum claims tested)

Definitions tested: `r_d(seed)=min{n>0: d|X_n}`; hit spacing
`= ord/|hits|` (hits verified equally spaced); `m := ord` (period).

- `a|X_0` lifting orbits: 19. For **19/19**: `r_{2a} | ord`,
  `r_{2a} | spacing`, `r_{2a} | first positive hit`, and
  `r_{a^2} ∤ ord`. So the corrected scope statement is consistent
  **with m = period/order**.
- Alternative reading `m` = first hit index makes "`r_{a^2} ∤ m`" false
  trivially (`r_{a^2}` *is* the first positive hit; a=12 seed (24,7):
  `r_144=20=m`). That reading is falsified; do not use it.
- General "`r_a | hit spacing`": **false** for `r_a=min{n>0:a|X_n}`:
  holds only 107/313 lifting orbits. Counterexample: a=9, seed (6,1),
  `r_9=4`, spacing 54, `4∤54` (hit set is an offset coset; min positive
  index is not the spacing). Variants: `r_a(V=2X)|spacing` 110/313;
  Lucas-`U` rank `r_a(U)|spacing` 305/313; **a-hit spacing divides
  a^2-hit spacing 313/313**. Scope correction: state it with hit-spacing
  (or shifted-to-a-hit sequence), not min-positive rank.

## 3. Base12 Hensel audit — off-by-one FALSIFIED FIRST, then numbers

No Hensel script was in the record (digest parameters only:
a=12, p=3, D=11, |n|<7.5e6, 15 base-3 digits), so I reconstructed the
lifting tree from scratch. Two off-by-ones, both real:

**(i) Modulus shift.** Hensel tree (residues `n mod 3^j` with `3^j|X_n`),
both seeds, computed to `j=17`: exactly 3 residues mod `3^j`, forming
**one class mod `3^{j-1}`**. Hence
`v3(X_n) >= j  iff  n = n0 mod 3^{j-1}`, i.e. `v3(X_n) = 1 + v3(n-n0)`,
`n0 in Z_3` (verified for n<5000, both seeds).
Explicit counterexample to the unshifted claim: seed (24,7), `n=20`,
`v3(X_20)=3`, but `n mod 27 = 20 ≠ n0 mod 27 = 2`; correct modulus is
`3^{j-1}=9` (`20=2 mod 9`). Any script asserting
`v3>=j => n=n0 mod 3^j` is wrong by one level. Corollary: determining
`n0 mod 3^15` requires the `j=16` tree level (`v3>=16 <=> n=n0 mod 3^15`):
**16 Hensel levels for 15 digits**.

**(ii) Signed bound.** `3^14=4782969`, `3^15=14348907`, `3^16=43046721`.
Nonnegative `n<7.5e6<3^15`: 15 base-3 digits (positions 0..14) do
determine `n`; residue mod `3^15` is injective on `[0,7.5e6)`.
Signed `|n|<7.5e6`: **not** injective mod `3^15`, since
`3^15/2=7174453.5<7.5e6`; e.g. `n=6900000` and `n-3^15=-7448907` both
satisfy the bound with the same residue. Signed case needs 16 digits
(mod `3^16`) or bound `|n|<=7174453`. Orbit index for a normalized seed
is `n>=0`, so 15 digits suffice **only** under that convention — the
blueprint must state it, or budget 16 digits.

Only after those corrections, the Base12 numbers: `n0 mod 3^15 =
11593748` (seed (24,7)), `2755158` (seed (9,2)); tree residues at
j=15: [2027810, 6810779, 11593748] / [2755158, 7538127, 12321096]
mod 14348907. Note `11593748 > 7.5e6`: no `n in [0,7.5e6)` in the
(24,7) orbit has `v3(X_n)>=16`; `v3>=15` occurs at n=2027810, 6810779
in range. (Size relation `n≈0.83k` for a putative solution makes such
large-v3/small-k indices harmless, but that is the S-unit step, not
Hensel.) Do not trust any Base12 digit count that does not specify
(i) shift and (ii) sign convention.

## 4. a=t^2 and a=t^2-1 sanity

Direct search `b^2+b+1=R_{2k}(a)` via `4R_{2k}(a)-3` perfect-square test:
`a=t^2`, t=2..500, k=2..25 (11,976 pairs): **no solutions**.
`a=t^2-1`, t=3..500, k=2..25 (11,952 pairs): **no solutions**.
Consistent with the claimed SL2(Z) descents (not verified here).

Classification subset is striking and opposite for the two families:

- `a=t^2<=1000` (30 values): **all 30 lifting**. Orbit-mod-a^2 can never
  close `a=t^2`; the descent/LTE step is essential there.
- `a=t^2-1<=1000` (29 values): **all 29 obstructed** (24 no-seed,
  5 seed-but-no-hit: a=8, 24, 120, 624, 960). Hypothesis: `a=t^2-1`
  may be orbit-obstructed for all t — if a uniform reason exists
  (local obstruction for the norm equation in most cases), this family
  might close by certificate-style argument rather than descent.
  Flag for Pure/Skeptic; not proved here.

## 5. Hypotheses / flags for the lab

1. 829/968 bases `a<=1000` are orbit-obstructed; 139 lift. Obstructed =
   Lean-certificate-shaped (seed list + period + no-hit), but period
   median 6495 / max 936056 means certificates need the BSGS/order
   compression, not raw period enumeration, in Lean.
2. `a=t^2` always lifts (30/30), `a=t^2-1` always obstructed (29/29) in
   range — test the second for a uniform local obstruction before
   budgeting descent formalization for it.
3. Rank-of-apparition statements must use hit-spacing and `m=period`;
   min-positive-rank and `m=first-hit` readings are falsified above.
4. Base12: fix Hensel shift (16 levels / 15 digits) and sign convention
   (15 digits iff n>=0; else 16) before any sprint estimate is trusted.
