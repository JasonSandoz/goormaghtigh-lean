# Moonshot251 — reciprocal-model (infinity) v-first at C19: KILLED

Verdict: **KILLED** for the searched space (exact test
`drafts/lane124_10_moonshot251.py`, log
`drafts/lane124_10_moonshot251.log`, EXIT:0, 77.4s). Not progress:
H2 OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1`.
Head verified `03f0dea` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` (fetch clean; `git pull`
ref quirk noted in friction footer).

## Distinctness (checked first)

`drafts/lane123_summary.md`: moonshots thru 250 killed/live
(250 extension-field saturation structural, delete arm). Titles
230–250: p-adic L, Weil/Tate, Brauer–Manin, height/regulator,
Galois image, S-unit, quadratic Chabauty, BDDF test functions,
Stepanov, v-first (239, LIVE t12 / killed C19), quadratic-v (240),
parity/ternary/half-integer v (241), Eisenstein sieve (242),
continued fractions (243), ℓ-saturation (244 LIVE), rational
v=a/b (245), q-saturation (246), Richelot (247), audit (248),
ℓ-isogeny character (249), extension saturation (250).
Grep for reciprocal/high-support v-first: no prior lane. 239/241
searched `v=1+2w` with `deg w≤8/9` (support at 0); this lane
searches support at infinity, disjoint except `w=0` (asserted:
coeffs in degrees 1..9 all zero).

## Idea

`C19: X²=f(y)=1+4y+…+4y³⁷`, genus 18. Reciprocal model
`z=1/y, W=X·z¹⁹`: `W²=z·f*(z)`, `f*(z)=4+4z+…+4z³⁶+z³⁷`
(identity asserted exactly in-script). Orbit divisors have
`v=1`, i.e. `v*=z¹⁹` at infinity, so the natural small
perturbation there is `v*=z¹⁹+2z·w*(z)`, `deg w*≤8`, pulling back
to `v=1+2w(y)` with `w` dense ternary supported in degrees
10..18 — invisible to low-support v-first boxes.

Pre-registered space (whole):
- A: `v=1+2w`, `w` ternary, support 10..18 — 19,683
- B: `v=3+2w`, `w` ternary, support 11..18 — 6,561
- union 26,244. LIVE iff ≥1 factor with `φ=c5+c6=1`.

Scoring identical in kind to 239 (imported machinery): GP batch
factorisation of `v²−f` (chunked 2,000, `parisize 200M`, RESULT
asserted, GP exit never trusted), every distinct monic factor
exact-verified `u | v²−f` by own integer division, `φ` via the
exact annihilator functional of the known span + fast local log,
validated against full `Slice.coords_of_beta` on a random sample
and a distinct-factor sample; big factor (deg>18) `φ` from the
`div(X−v)=0` relation, cross-checked when the same big `u`
recurs. Controls: `Φ₃₇ | 1−f`, `φ(Φ₃₇)=φ(D14)=0`, D14 mutation
killed, base span 5/6 and `φ=[[0,0,0,0,1,1]]` asserted pre-run.

## Result

```
RESULT moonshot251 armA=19683 armB=6561 union=26244 tested=26244 nontrivial=19727 distinct_u=19732 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=77.4s
```

Factor degree histogram over distinct `u`: deg 1:1, 4:1, 6:2,
7:1 (the known small factors only), then deg 29–36 big factors
(19,468 of deg 36). So high-support `v` splits off `y` (forced,
`v(0)=±1,±3` shape) but essentially never splits further into a
new small factor — the same collapse 241 saw for parity-flipped
shapes, now at infinity: dense ternary support 10..18 does not
reproduce 239's rich low-support factorisation (20,484 distinct
`u` with many small factors at C19). Reciprocal-model smallness
is not a producer; do not extend this arm (larger `w*` box at
infinity) without a splitting mechanism. Remaining C19 routes
unchanged: producer cells, iso discharge, saturation, Coleman
fusion, delta_class formalisation.

## Friction footer

- Slowed: `git pull` fails with "no such ref was fetched" for the
  dotted branch name although `git fetch origin` is clean and
  HEAD=`03f0dea` matches the brief; verified by fetch+rev-parse
  instead. Rule: verify head by fetch + `rev-parse`, do not treat
  pull-ref failure as divergence.
- Guessed: nothing in the verdict; the hope that reciprocal
  smallness mirrors low-support splitting was the pre-registered
  hypothesis and it failed structurally (deg-36 collapse).
- Rule: v-first producer lanes must state support location, not
  just degree/coefficient box — support 10..18 dense ternary is
  a different (and now killed) space from support 0..8, and
  splitting richness does not transfer across the reciprocal map.
