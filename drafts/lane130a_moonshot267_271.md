# Lane130a moonshots 267–271 — fake-Selmer265 extensions / local-image variants

**Verdict first: 267 LIVE, 268 census LIVE, 269 KILLED, 270 LIVE
(independent certificate), 271 LIVE-negative. H2 OPEN, closes=0,
delta_paid=t9 only, Coleman promotions=0, C19 span 5/6→5/6,
judgement ~86%/~60% unchanged.** Exact test
`drafts/lane130a_moonshot267_271.py`, EXIT:0, 34.3s. No
commit/push, no local Lean/GHA/Magma; only
`drafts/lane130a_moonshot267_271.{py,md}` written.
Numbering collision flagged: `lane130_10_moonshots.md` already
used 267–269 for unrelated ideas; these are lane130a 267–271
per brief — integrator should renumber on fold.

Common setup/ceiling: slice `X²=f(y)=1+4(y+…+yⁿ)`, `n=2t−1`,
`g(z)=zⁿ+4Σ_{i<n}zⁱ`, kernel coords `c∈F2^s`, explicit
`beta_c=∏ beta_j^{c_j}` from export (exact over Q here).
Aux-prime local image `Lambda_p(c)∈mu_p` as in moonshot265
(mu a superset of the true point image, kills sound);
calibration `Lambda_p(d0)=mu_p(0)` asserted at every used
prime/slice. Coords presuppose the GRH-conditional kernel
identification / delta_class (paid at t9 only) — every
conclusion below is modulo that debt. Point coords in
`{0,d0}` gives 2-divisibility (`[P−∞]∈2J(Q)` or
`[P−(0,1)]∈2J(Q)`), **not** `P∈{∞,(0,±1)}` alone; halving/
Coleman/Stoll cond2 consumption is still owed wherever it
was owed. Nothing here gives a sixth C19 generator,
saturation, or a true annihilator.

## 267 — full fake-Selmer point set at C19: LIVE

265 killed only the missing coset `c5+c6=1`. Here all 64
kernel classes, p≤200 (44 used primes, calib 44/44 in the
p≤500 cache): survivors exactly **`{0, d0=[1,0,1,0,0,0]}`**,
already by p=109. Drops: 64→48 (p5) →24 (7) →18 (11) →15
(13) →6 (17) →5 (19) →4 (37) →3 (41) →2 (109). So the
Bruin–Stoll fake-Selmer point set at C19 (aux-prime part)
equals the known points' classes; no known-span class other
than 0,d0 is a point class either. Mutation: flipping the
first mu component at p=7 breaks d0 calibration. Independent
resultant recompute of Lambda at p=5,7 PASS (beta reduced
mod factor first — degree-drop trap). Buys: point-class
restriction without the missing generator and without span;
does not buy closure (see ceiling; cond1 σ already gives
the slice version of this restriction).

## 268 — all-slice fake-Selmer census p≤200: LIVE (route map)

Exports with kernelCert+d0Coords (C7 schema excluded),
calibration asserted per prime:

- Exact `{0,d0}`: **t=3,4,6,9,10,11,13,15,16,17,19**
  (t16/t17 rows use exports with isoUsed=2 — kernel as
  exported; t17 iso discharged elsewhere, KB identity not
  checked here).
- Phantom survivors at p≤200: **t5:3, t8:3, t12:14, t14:7,
  t18:4** (t5 extra `(1,0)`; t8 extra `(0,1,1)`; t18 extras
  `(0,1,0,1,1,0,0,1,1,0,0)` and d0+that).

Meaning: at exact slices, delta_class payment alone would
restrict point coords to `{0,d0}` (then 2-divisibility
consumption remains); at phantom slices fake-Selmer alone
cannot, even with delta paid — MW/Coleman/Stoll machinery
is genuinely needed there. t9 is exact and is the one
slice with delta paid, so its point coords are `{0,d0}`
modulo the remaining halving consumption.

## 269 — bad-prime norm projection (p∈S, p=3, dyadic norm): KILLED

Exact `Norm_{K/Q}(beta_j)=1` for all j=0..5 (resultant), so
global/dyadic norm projection is identically trivial.
At p=3: `g mod3` factor degrees `[1,18,18]`, separable;
valuation-aware norm components
`(v3 Norm_i(beta_j) mod2, Legendre unit) = (0,0)` with
`v3=0` for every i,j (resultant with the mod-3 factor lift;
congruence mod 3 determines v3=0 and the unit). Hence each
beta_j is a unit with trivial residue square class in every
unramified component above 3, i.e. a local square in
`K_3^*/squares`; `Lambda_3≡0`, and mu_3 finite-disk norm
vectors `{((0,0),(0,0),(0,0)), ((1,0),(0,0),(0,0))}`
(mod 3⁵ brute) contain 0. No separation at bad primes via
norm projection — the Selmer local rows already killed it.
Do not re-run norm-projection variants at p∈S.

## 270 — dyadic slice digit certificate: LIVE (independent)

`π=2/z¹⁸` is a uniformiser of K₂: minpoly (resultant,
degree 37) is Eisenstein at 2 (constant v2=1, other
non-leading coeffs v2≥1), so `Z2[π]=O_{K2}`, e=37, residue
F2. beta_j converted z-basis→π-basis by Bareiss solve
(reconstruction asserted), square test in `O/m⁷⁵` by π-adic
digit algorithm (odd-digit constraints; digit 74 is a
constraint, not a choice — x₃₇ cancels between square and
2a terms; `1+m⁷⁵`⊂squares by Hensel). Sanity: 1,9,17 and
5 random unit squares pass; −1,5,1+π fail; beta_c² passes
∀c. Result: **`beta_{c+d0}` square in K₂ iff c=d0; beta_c
square in K₂ iff c=0`** (64/64 tested; first-failing-digit
histogram 39×32, 41×16, 43×8, 45×4, 47×2, 59×1). Slice
points (v2(y)≥2, incl. Branch B y≡20 mod 36) force
`beta_{c+d0}=(1−yz)·square`, hence c=d0 — from p=2 alone.
Honest novelty ceiling: export `stollSigma.kerSigmaDim=0`
(cond1) already implies this; the value is a Hilbert-symbol/
PARI-free finite certificate (digits mod m⁷⁵, explicit
failing digit per class) that Lean could in principle
consume without nfhilbert theory.

## 271 — separator census C19 p≤500: LIVE-negative

91 used primes. Full-kill primes for the missing coset:
**[7] only**. Single-component separators: **[(7, deg18,
idx3)] only** — no component of degree ≤17 at any p≤500
separates, so no cheaper small-degree Lean separator exists
in budget; the deg-18 factor at p=7 is forced. Kill-count
histogram over 91 primes: 0×70, 2×3, 4×4, 6×2, 8×7, 12×1,
18×1, 20×2, 32×1 — p=7 is a genuine outlier, most aux
primes kill nothing of the missing coset.

```
C19 primes<=500 used=91 calib=91/91
267 survivors_p200=[(0,0,0,0,0,0),(1,0,1,0,0,0)] drops=[(5,64,48),(7,48,24),(11,24,18),(13,18,15),(17,15,6),(19,6,5),(37,5,4),(41,4,3),(109,3,2)] verdict=LIVE
268 exact_slices=[3,4,6,9,10,11,13,15,16,17,19] phantom_counts={5:3,8:3,12:14,14:7,18:4}
269 norms_beta=[1,1,1,1,1,1] g_mod3_degs=[1,18,18] lam3=all(0,0,0) verdict=KILLED
270 pass_slice=[(1,0,1,0,0,0)] beta_c_square=[(0,0,0,0,0,0)] verdict=LIVE
271 full_kill_primes=[7] component_separators=[(7,18,3)] kill_hist={0:70,2:3,4:4,6:2,8:7,12:1,18:1,20:2,32:1} verdict=LIVE_NEGATIVE
RESULT lane130a_moonshot267_271 m267=LIVE survivors267=2 m268_exact=[3,4,6,9,10,11,13,15,16,17,19] m268_phantom={5:3,8:3,12:14,14:7,18:4} m269=KILLED m270=LIVE m271=LIVE_NEGATIVE span=5/6->5/6 delta_paid=t9_only promotions=0 closes=0 grh=1 elapsed=34.3s
EXIT:0
```

## Friction

- Numbering collision: 267–269 already used by lane130_10;
  brief assigned 267–271 to this lane. Renumber on fold.
- Skip criterion matters: 265-style ambient-denominator
  skipping discards p=23 at t9, but beta_j exact denominators
  are prime to 23 and calibration passes — p=23 kills the
  t9 phantom `(1,1,1,1)`. Rule: skip on beta denominators +
  norm≠0, not ambient denominators. (Also beta exact once
  per slice, reduce mod p: 34s for census+500 vs ~62s for
  the p≤500 C19 scan alone in scratch.)
- Dyadic traps, all caught by sanity checks: Z2[z] is a
  suborder (monomial valuations miss odd <37 — need π-basis);
  negative-coefficient unit sign double-negation made −1
  pass until fixed; digit 74 is a constraint (x₃₇ cancels).
  Rule: any local square test must assert −1,5 nonsquare /
  9,17 square in odd-degree dyadic fields (norm argument).
- sympy `Matrix.inv()` on the 37×37 π-basis transition ran
  >390s (killed); Bareiss fraction-free solve <1s, but
  skipping zero rows breaks Bareiss exact division.
