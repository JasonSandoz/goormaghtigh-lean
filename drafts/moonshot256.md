# Moonshot256 — quadratic-field point trace at C19: KILLED

Verdict: **KILLED** for the searched space (exact test
`drafts/moonshot256.py`, log `drafts/moonshot256.log`, EXIT:0,
18.9s). Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap
`c5+c6=1` still missing, `isoUsed=0, kerDimUpper=6, delta_paid=0,
closes=0, GRH=1` (STATUS lane124+125+126 fold; the
`isoUsed=1/kerDimUpper=7` banner in the log is crack33's stale
import label, superseded). No commit/push, no local Lean, no
Magma; only `drafts/moonshot256.{py,md,log}` written.

## Mechanism (genuinely new)

Search for **quadratic points** on `C19: X² = f(y)`,
`f = 1+4y+…+4y³⁷`: `y = a+b√d` (resp. `a+bω`, Eisenstein
integers — natural here since `x²+x+1` is the Eisenstein norm
form), `|a|,|b| ≤ 1500`, over
`d ∈ {-3,-1,2,3,5,6,7,10,13,17,19,37,149}` plus `Q(ω)`
(14 fields; `d=-3` in both bases, `d=149` because `f(1)=149`).
If `f(y)` is a square in the quadratic field, `(y,X)` is a
quadratic point and its Galois trace divisor
`(y,X)+(y',X')-2∞` is a rational divisor class with Mumford
`u=(Y-y)(Y-y')` monic quadratic, coefficients up to ~10⁶ —
outside every u-box (deg≤17, coeff≤3 territory) and v-box —
and `v` linear rational interpolating `X,X'`
(slope `q/b`, intercept `p-qa/b` for `X=p+q√d` resp. `p+qω`).
`φ=c5+c6=1` on such a trace would be the missing generator.
`b=0` hits are calibration only (trace principal or `2P`,
`φ` forced 0); genuine hits require `b≠0`.

Distinctness (grepped first): moonshot240 = v-first over
`Q(√d)` (polynomial `v` over the quadratic field, norm factors
degree ~72, structural single-orbit kill); 239/241/245 =
rational v-first; 243 = continued fractions; orbit divisors =
cyclotomic `u=Φ_d`; CRT forced-factorisation
(`drafts/lane_next_moonshot.md`) = CRT-constructed rational `v`.
Grep `quadratic point|symmetric square|trace divisor` over
`drafts/*.md` + `drafts/theories{,2}/*.md` hits only 240's title
and an unrelated theories2/t01 aside. No prior lane searches
quadratic points and traces them.

## Exact test

Square test in `Q(√d)`: `α=A+B√d` is a square iff
`N(α)=A²-dB²` is a rational square `n²` and `Tr(α)±2n` is a
rational square `s²` (`s=2p`, `q=B/s`; `s=0` case `α=dq²`
handled); Eisenstein analogue `N=A²-AB+B²`, `Tr=2A-B`,
`s=2p-q`, `q=B/s` (`s=0` case `α=-3p²`). Constructed roots are
verified by exact squaring; positive/negative/mutation
self-tests asserted in-run. Sieve is an exact filter (no false
negatives): `N(f(y))` a square in `Z` ⇒ `N(f(y)) mod p` QR-or-0
for all `p`; residue-class masks for `p ∈ {5,…,43}` (12 primes)
computed exactly in the ring mod `p`, broadcast over the
3001×3001 grid; survivors get the exact test. Base recomputed
in-run: rank 5/6, annihilator exactly `[[0,0,0,0,1,1]]`,
`φ(D0)=0`. Any genuine hit would get exact `u | v²-f` rational
division + full Slice kernel coords + span recompute (code path
present, unexercised — no genuine hit occurred).

## Result

126,084,014 `(field,a,b)` tested, 167,549 sieve survivors
exact-tested, **genuine hits 0** (not even `φ=0`), calibration
`b=0` hits exactly the 17 forced ones: `a=0` in all 14 fields
(`f(0)=1`), `a=-1` in `Q(√-3)` and `Q(ω)` (`f(-1)=-3`),
`a=1` in `Q(√149)`. So there is no quadratic point with
`y=a+b√d`, `|a|,|b|≤1500`, `b≠0`, in these 14 fields, and no
other rational-`y` calibration hit at height ≤1500 either.
Kill scope: exactly this height/field/integer-basis space.
Revival would need half-integer `y` (ring of integers for
`d≡1 mod 4`, resp. denominators), other `d`, or height ≫1500 —
priced poor: 126M cases produced zero genuine points, and
Faltings finiteness over each quadratic field gives no reason to
expect one just past the bound. Buys nothing toward
`delta_class`, saturation, or Coleman.

```
RESULT moonshot256 fields=14 grid=3001 tested=126084014 sieve_survivors=167549 calib_b0_hits=17 genuine_hits=0 genuine_phi1=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0
```

## Friction footer

- Slowed by: duplicate-checking is the real cost at moonshot
  256 — CRT forced-factorisation, quadratic-v trace (240), and
  End/split-Jacobian (theories t09/t15, moonshot65/231/252
  neighbours) all looked new until grepped; each would have been
  a re-run. Rule: grep mechanism keywords across
  `drafts/lane_next*.md` and `drafts/theories{,2}/` as well as
  `drafts/moonshot*.md` before proposing; lane_next/theories
  titles are not in the moonshot numbering.
- Sieve survivor rate was ~1/750, not the naive 2⁻¹²
  (`N(f(y)) mod p` is biased toward residues); exact-test cost
  still trivial (167k survivors, 19s total). Rule: price
  norm-QR sieves at observed ~1/750 for this `f`, not 2^-#primes.
- Guessed: nothing load-bearing; square criteria, sieve
  no-false-negative (asserted on `a=b=0` all fields/primes),
  calibration completeness (17 forced hits asserted present),
  base rank/annihilator all asserted exact in-run.
