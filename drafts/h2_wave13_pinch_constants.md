# Wave-13 audit: pinch constants C19 q=1.737 / C13 q=1.754

Claim audited: C19 `q=1.737`, `(c,d)=(19,18)`, slope surplus
`+0.06935·log y`, `Cnet=2.735`, kills `log y ≥ 39.44`; C13 `q=1.754`
slope `-0.391`; pinch variants `LB=1/2 ⇒ log y ≥ 10.8`,
`LB=1/3 ⇒ y ≥ 353`.

**Verdict.** (i) Their slope `0.06935` is **correct and sharper than
ours**: it is the exact per-prime loss bound, not the adapter's
`rad/(2t-1)` bound. `(19,18)` is the minimal per-prime pair
(`v_p=1`), not an aggregated single prime — the coefficient formula
coincides with the aggregated-looking `score(19,18)-2·19/3-7/6` for a
reason proved below. (ii) Their `Cnet=2.735` is **inflated by
`0.4136`** over the assembled constant `C(1.737)=2.3214`; no standard
variant reproduces it (§3). It is conservative, so `39.44` is a true
but very weak kill threshold: sharp exact bound is
`log y ≤ 33.474` (`y ≤ 3.45e14`), adapter-style `≤ 34.669`,
optional `v₂`-sharpened `≤ 32.089`. (iii) C13 slope `-0.391` is
correct (exact `-0.391196`, adapter `-0.396216`); negative either
way, no finite `y` bound. (iv) The pinch thresholds are **not
reproducible**: no `LB` formula appears in the named files, and under
every natural reading the arithmetic gives neither `10.8` nor `353`
with their constants or ours (§4). Do not cite them without the
missing formula.

Recomputation: `drafts/h2_wave13_pinch_constants.py` (mpmath 50 dps),
output `.out`. Sources: `drafts/h2_wave12_audit_q174.md` §1–4,
`h2_spectral_tail_audit.md` §2–3, `h2_spectral_adapter.lean` §3
(`mActive`, `gain`, `overhead`, `slopeLB/radLossUB/constUB`), §12
(score lower bound), §14 (`primeSum_lower`). No Lean run, no commit.

## 1. Per-prime vs aggregated: exact loss beats `rad/(2t-1)`

Notation as in q174 audit: `K=α√q`, `α=(4/3)^(-1/8)`,
`S=2(K-1)/(q-1)`, `rad=2K/(q-1)`, `L=log y`. For `p∣y`, `p≠3`
(branch `y%36=20`: `4∣y`, `3∤y`, `v₂≥2`), adapter gain is
`score(q,m_p,m_p-1)`, `m_p=t·v_p(y)` (`+2` at `p=2`), and

```
score(q,c,c-1) = S·c - loss(c),   loss(c) = rad/(c+√(c²-1)),
```

with `loss` strictly decreasing in `c`. Adapter §12 bounds
`loss(c) ≤ rad/(2c-1)` and then crudely `≤ rad/(2t-1)` per unit `L`,
giving `denom_ad(t) = (S-2/3)t - 7/6 - rad/(2t-1)`. But per prime
`m_p ≥ t`, so `loss(m_p) ≤ loss(t)`, and

```
Σ_{p∣y} loss(m_p)·log p ≤ loss(t)·Σ_{p∣y} log p ≤ loss(t)·L
```

(distinct-prime sum `≤ Σ v_p log p = L`). Hence the valid exact
coefficient is

```
denom_ex(t,q) = (S-2/3)t - 7/6 - loss(t) = score(t,t-1) - 2t/3 - 7/6,
```

which *looks* aggregated but is the worst case `v_p=1` for every
prime, summed. It is not the illegal move of replacing the prime sum
by one prime with `c=t` in the `Local` hypothesis; `(c,d)=(19,18)`
only enters as the minimal per-prime pair. (The genuinely illegal
variants remain `c=d`, dropping the radical loss, and dropping the
`p=2` `+2`, cf. q174 audit §4.)

Numbers: `loss(19)=0.090858 < rad/37=0.093249` at `q=1.737`, so
`denom_ex - denom_ad = 0.002391` exactly. That is the whole slope
discrepancy: `0.069350` (theirs, exact) vs `0.066959` (ours, adapter
at same `q`; `0.066882` at `q=1.74`, `0.066286` at `7/4`).

Optional further sharpening (not in either claim): `v₂≥2` gives
odd distinct sum `≤ L-2log2` and `m₂≥2t+2`, so the loss sum is
`≤ loss(t)L - (2·loss(t)-loss(2t+2))log2`, i.e. effective constant
`C_sharp = C - 0.0961 = 2.2254` at `t=19,q=1.737`, `Lmax=32.089`.
Formalizing either sharpening needs a new `primeSum_lower`; the
checked adapter only has the `rad/(2t-1)` version at `q=7/4`.

## 2. Recomputed constants

| quantity | C19 q=1.737 | C13 q=1.754 |
|---|---:|---:|
| K | 1.2714010541 | 1.2776074995 |
| S | 0.7365021820 | 0.7363594152 |
| rad | 3.4502063882 | 3.3888793091 |
| score(t,t-1) | 13.9026835880 | 9.4421375004 |
| loss(t) | 0.0908578695 | 0.1305348973 |
| budget / overhead | -0.5126297543 / 1.1352886787 | -0.5272306077 / 1.1206878253 |
| C(q) ours | **2.3214126566** | 2.3070097200 |
| denom adapter | 0.0669593029 | -0.3962161080 |
| denom exact | **0.0693502547** | **-0.3911958330** |
| Lmax adapter / exact | 34.669 / **33.474** | none / none |

Their `0.06935` and `-0.391` are exactly the exact denoms rounded.
`q=1.737` is near-optimal for exact `Lmax` at `t=19` (scan optimum
`q≈1.7381`, `Lmax≈33.472`); `q=1.754` exactly maximizes (least
negative) `denom_ex(13,q)` on a `0.001` grid. So their `q` choices
are the exact-loss optima, consistent with §1 being their method.
C13: denom negative under both bounds and every `q`; spectral gives
no finite upper bound on `y` there, and no constant adjustment can
change that sign.

Claim arithmetic given their inputs: `2.735/0.06935 = 39.4376`,
so "kills `log y ≥ 39.44`" is arithmetically correct *given*
`Cnet=2.735`. Mixed versions: their `C`/adapter denom `=40.846`;
our `C`/their denom `=33.474`. The bound is true but loses
`≈5.96` in `log y` (factor `≈390` in `y`) to the inflated constant,
partially offset by their sharper denom.

## 3. Where does Cnet=2.735 come from? Nowhere standard

`C(1.737) = overhead 1.135289 + (2/3)log4 0.924196 + (7/6)log3
1.281714 - 2S·log2 1.021009 + eps 0.001222 = 2.321413`.
Gap: `2.735 - 2.321413 = 0.413587`. Variants (script §hunt):

| variant | C | vs 2.735 |
|---|---:|---:|
| ours | 2.321413 | -0.413587 |
| adapter constUB (rounded, q=7/4) | 2.350000 | -0.385000 |
| both p=3 costs (wrong branch) | 2.436496 | -0.298504 |
| overhead with \|R\|=3 | 2.726878 | -0.008122 |
| arch `log4` not `(2/3)log4` | 2.783511 | +0.048511 |
| half p=2 credit (`-S log2`) | 2.831917 | +0.096917 |
| no p=2 credit | 3.342421 | +0.607421 |

Closest is the `|R|=3` overhead (`log(3|R|/2)=log(9/2)` instead of
`log3`), still off by `0.0081` and wrong: `R={z₁,z₁⁻¹}` has card 2
(adapter envelope, signatures §2). Implied single-parameter fixes:
overhead `1.548876`, budget `-0.099042` (budget constant `4.416`
instead of `4.83`), `|R|=3.024`, arch coefficient `0.965·log4`,
p=2 credit `0.607421 = 1.190·S·log2`. None is a recognizable
constant; `0.413587` is not `log3/2`, `S·log2`, `loss(19)`, or the
p=3 active loss `0.115083` in any combination tried. Conclusion:
`Cnet=2.735` is an unexplained conservative inflation (or an
arithmetic slip in assembling overhead/arch/p=2 credit), not a
different-but-valid assembly. Since it only weakens the bound, the
`39.44` kill stands; cite instead `log y ≤ 33.474` exact /
`34.669` adapter-style at `q=1.737`, neither Lean-checked at this
`q` (adapter hardcodes `7/4`; exact-loss `primeSum_lower` also
unformalized).

## 4. Pinch variants LB=1/2, 1/3: not reproducible

No definition of `LB` or pinch formula occurs in
`h2_wave12_audit_q174.md`, `h2_spectral_tail_audit.md`, or the
adapter (grep: no "pinch" in the worktree). As stated,
"`LB=1/2 ⇒ log y ≥ 10.8`, `LB=1/3 ⇒ y ≥ 353`"
(`log 353 = 5.866468`) cannot be verified. Natural readings, with
their constants and ours (script §pinch):

**A. Extra gain `LB` per unit `L` added to C13 denom.**
`LB=1/2`: denom `0.109` (theirs) / `0.108804` (ours exact),
`Lmax = 25.092 / 21.203` — an upper bound, not `log y ≥ 10.8`.
`LB=1/3`: denom `-0.0577 / -0.0579`, still negative, no bound at
all — not `y ≥ 353`. To get `Lmax=10.8` would need
`LB=0.644` (theirs) / `0.605` (ours); `Lmax=log353` needs
`LB=0.857 / 0.784`.

**B. Radical-share: `Σ_{p∣y} log p ≤ LB·L`** (loss coefficient
`LB·loss(19)`). `LB=1/2`: `Lmax=23.828` (theirs) / `20.225`
(ours); `LB=1/3`: `21.051 / 17.868`. Even `LB=0` gives
`Lmax=17.072 / 14.490`, already above both `10.8` and `log353`;
reaching those thresholds needs negative `LB` (`-1.024/-0.602`
for `10.8`), impossible. Direction also wrong: these are upper
bounds on `log y`, not lower bounds.

**C. Sign-flip reading** `L ≥ C/|denom13|`: theirs
`6.995` (`y≥1091`), ours exact `5.897` (`y≥364`, near 353 but not
equal), adapter `5.830` (`y≥340`). Direction is invalid:
`denom13·L ≤ C` with `denom13<0` gives `L ≥ C/denom13`, a negative
trivial bound, never `L ≥ C/|denom13|`. And it produces nothing
like `10.8` for `LB=1/2`.

No reading yields the pair `(10.8, 353)` under either constant set,
and readings A/B give upper bounds where the claim states lower
bounds. If `LB` is an external lower-bound input (e.g. a proportion
of `log y` in some prime class, or a Liouville/Roth exponent), its
formula must be supplied before these thresholds can be audited;
on the spectral constants alone they are unsupported.

**Bottom line:** accept their slopes (exact-loss, per-prime
`(t,t-1)` worst case) and `q` choices; reject `Cnet=2.735` as
unexplained inflation — sharp `C=2.3214`, `log y ≤ 33.474` at C19;
C13 denom `-0.391` confirmed, no bound; pinch `10.8 / 353`
unverified and inconsistent under all natural readings.
