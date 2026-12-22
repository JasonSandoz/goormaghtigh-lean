# Moonshot241 — parity-flipped / ternary-coefficient / half-integer v-first at C19: KILLED

Verdict: **KILLED** (two exact tests, EXIT:0; scope this file
only, test scripts were `/tmp` scratch reusing
`drafts/moonshot239.py` machinery, not banked). H2 OPEN,
C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1`.
No commit, no local Lean. A killed moonshot is not progress.

## Angle

Moonshot239 (LIVE at t12, 0 raising at C19) searched only
`v ≡ 1 (mod 2)` with even higher coefficients
(A `v=1+2w`, B `v=3+2w`, pullback), motivated by known
orbit/D14/crack20 v shapes. 241 tests the complementary
parity shapes at C19 only, in two runs, both asserted
disjoint from the actual 239 union (24,594 + 23,778 v):

Run 1 (no forced `y` factor):
- E: `v=2w`, `w` ternary deg≤8, `w≠0`, `w∼−w` — 9,841
- H: `2v=s`, `s_i∈{−3,−1,1,3}` deg≤6 (all coeffs
  half-odd), `s∼−s` — 8,192
- C5: `v=5+2w`, `w` ternary deg≤7 — 6,561

Run 2 (forced `y | v²−f₁₉` via `v(0)=±1`, but higher
coefficients not even):
- T: `v₀=1`, `v_i∈{−1,0,1}` for `i=1..9`, `v≠1` — 19,682
- H2: `2v=(2,s₁..s₆)`, `s_i∈{−3,−1,1,3}` — 4,096

Scoring identical to 239: factor `V²−scale²·f₁₉` in GP
(chunked 2,000, `parisize 200M`, RESULT asserted, GP exit
never trusted), monic-normalise factors, `φ=c5+c6` via the
exact annihilator functional + fast local log, big factor
(deg>18) φ via `div(X−v)=0` relation, every distinct `u`
exact-verified `u | V²−scale²f₁₉` by own rational division,
relation `Σ exp·φ=0` asserted per full factorisation,
direct `Slice.coords_of_beta` validation on sample
(incl. big factors), D14 scaled positive control
(`u=Φ₁₄ | (2v₁₄)²−4f₁₉`) and mutation (`v₁₄` coeff
`4→6` fails division) asserted pre-run.

## Result

```
RESULT moonshot241 run1 arms=E9841_H8192_C5_6561 union=24594 tested=24594 nontrivial=9 distinct_u=12 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=153.1s
RESULT moonshot241 arms=T19682_H2_4096 union=23778 tested=23778 nontrivial=23778 distinct_u=23782 raising=0 raising_by_arm=T0_H2_0 span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=139.8s
```

Run 1: only **9/24,594** `v` split nontrivially at all
(distinct `u`: 12; deg hist 4,6,6,31×5,33×4) — without
`v(0)²=1` there is no forced `y` factor and `v²−f₁₉` is
generically irreducible. Run 2: all 23,778 split off `y`,
but almost never further — distinct `u` deg hist
`1:1, 4:1, 6:2, 30:19, 32:62, 36:23697`, i.e. typically
`v²−f₁₉ = y · (irreducible deg 36)`, so φ(big)=φ(y)=0 by
the relation. The only small factors seen are the known
deg-4/6 ones, all φ=0. Raising = 0 in both runs.

## Salvage / what it does not buy

Useful negative structure: 239's even-higher-coefficient
shape is load-bearing for splitting, not just `v(0)=±1`.
`v=1+2w` gives `v²−f = 4(w+w²−y−…−y³⁷)`, an integral
degree-37 quotient with rich factorisation (20,484
distinct `u` at C19 in 239); ternary/half-odd higher
coefficients collapse to `y·irreducible36`. Future C19
v-first lanes should stay inside `v≡1 mod 2` (extend deg
`w`, weight, or constant) rather than flipping parity.
Also noted: half-integer `v` can give monic rational `u`
with denominator 16 (leading coeff −4 of `v²−f`), so
integer-`u` asserts are wrong in that arm; scorer must
accept Fraction `u` (here: 0 non-integer small `u` in
either run; the denominator-16 example was a deg-31 big
factor, φ by relation).

Ceiling whole: C19 iso discharge, saturation, Coleman
fusion, delta_class all still owed; `delta_paid=0,
closes=0`. This kills only these parity-flipped v spaces
as C19 producer.

## Friction footer

- Slowed by: first run-1 attempt EXIT:1 on assert
  "monic factor has integer coeffs" — false for
  half-integer `v` (denominator-16 `u` above); fixed by
  Fraction-`u` scoring path, rerun EXIT:0. GP
  factorisation dominates (~140–150s/run, mostly
  irreducible degree-37 polys in run 1); scoring ~4–8s.
  Scope "md only" meant test scripts stayed in `/tmp`
  and are not banked — rerun requires rewriting from
  this spec + 239 machinery.
- Guessed: nothing load-bearing; disjointness from 239
  union, controls, mutation, relation, and sample
  direct-score all asserted in-run.
- Rule that would help: v-first briefs should state the
  splitting mechanism expected (`v≡1 mod 2` ⇒ factor 4
  quotient; `v(0)²=1` ⇒ forced `y`) and price GP
  factorisation of irreducible degree-37 polys, not just
  `|v space|`; allow banking the `.py` alongside the
  `.md` or accept non-reproducibility from spec alone.
