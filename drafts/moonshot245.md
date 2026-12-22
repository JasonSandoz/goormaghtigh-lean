# Moonshot245 — rational-function v = a/b (nonconstant denominator) divisor hunt at C19: KILLED

Verdict: **KILLED** for the searched space, with a structural reason
(exact test `drafts/lane120_moonshot245.py`, log
`drafts/lane120_moonshot245.log`, EXIT:0, 171.7s). Not progress: H2
OPEN, C19 span 5/6 → 5/6, gap `c5+c6=1` still missing, `isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1`. No commit/push, no
local Lean; only `drafts/lane120_moonshot245.{py,log}` and this file
written.

## Distinctness (grepped first)

Titles of `drafts/moonshot23*.md`/`moonshot24*.md` (230 p-adic L,
231 Weil/Tate, 232 Brauer–Manin, 233 height/regulator, 234 mod-2
Galois, 235 S-unit, 236 quadratic Chabauty, 237 BDDF test functions,
238 Hasse–Weil/Stepanov, 239 polynomial v-first, 240 quadratic-field
v, 241 parity/ternary/half-integer v, 242 Eisenstein sieve, 243
continued fractions, 244 ℓ-saturation, 246 q-saturation) and headings
of `drafts/theories/*.md` + `drafts/theories2/*.md`: no
rational-function / denominator-polynomial v lane
(`grep -ri "rational.function v|denominator polynomial|v = a/b"` over
all three sets: empty). 239 is `b=1`, 241 is `b=2` constant, 240 is
`v` over a quadratic field. 243 kills Padé/continued-fraction
*approximants* at a place (principal cycle); this lane imposes no
vanishing-order/approximant condition — `(a,b)` ranges over a box.

## Angle and search space (whole, pre-registered in script)

`C19: X²=f(y)=1+4y+…+4y³⁷`, genus 18, known span 5/6 in the computed
GRH-conditional kernel, missing `φ=c5+c6=1`. For coprime `a,b ∈ Z[y]`,
`b` monic nonconstant, `P=a²−f·b²`. Every irreducible factor `U` of
`P` (primitive, lead `2^k` since `lead(P)=−4`) satisfies `U∤b` (else
`U|a`), so `v_U=a·b⁻¹ mod u` (`u=U/lead` monic over Q) has
`v_U²=f mod u`: a rational divisor class `D_U`, scored by `φ` via the
239 local-log functional with the 240 lead correction
`φ(u)=φ(β(U))+k·φ(2)`, `φ(2)=1` measured. Relation: `div(X−a/b)`
principal with pole-divisor class `=div(b)` principal gives
`Σ e_i φ(U_i)=0` over nonconstant factors — so a sole non-`y` factor
with odd exponent has `φ=0` forced; hits need genuine splitting.

```
A: a=1+2w, w ternary deg≤6 (2187); b monic deg 1–2, lower coeffs
   ternary (12); pairs 26244, deg P ∈ {39,41}
B: a=3+2w, w ternary deg≤5 (729); b monic deg 3, lower coeffs
   ternary (27); pairs 19683, deg P = 43
total 45927 pairs, gcd(a,b)=1 filtered exactly (0 skipped)
```

Controls: engineered `a=v14·b` forces `u14|P` (exact division over Q),
mutation `a₀+2` kills it; fast `φ` validated against full
`Slice.coords_of_beta` kernel coords on a 30-factor sample including
the largest-degree factors; base span/annihilator asserted
(`φ=[[0,0,0,0,1,1]]`, span 5/6) before searching.

## Result

```
RESULT moonshot245 pairs=45927 raw=45927 gcd_skipped=0 distinct_U=45928
small_pairs=0 sole_big=45927 multi=0 rel_bad=0 phi1_hits=0
span=5/6->5/6 verdict=KILLED isoUsed=1 kerDimUpper19=7
delta_paid=0 closes=0 grh=1
EXIT:0
```

Factor-degree histogram (distinct `U`): `[(1,1),(38,4374),(39,3645),
(40,11664),(41,6561),(43,19683)]`. I.e. **every** pair gave
`P = y^e · (one irreducible factor)`, `e∈{0,1,2}` — no factor of
degree 2..37 in 45,927 tries, `multi_pairs=0`, so `φ=0` is forced by
the relation in every case, not merely unobserved.

## Structural kill / what it does not buy

Polynomial v-first (239) split because `v²−f` keeps the small-height
plateau shape of `f` itself (76% nontrivial at C19, and it found the
t12 generators). Multiplying by a nonconstant denominator destroys
exactly that: `a²−f·b²` has degree 39–43 and plateau coefficients
convolved with `b²`, and behaves like a generic polynomial —
irreducible up to the forced `y^e` (`a₀²=b₀²` cases). A hit would need
`a/b` engineered so `P` splits, i.e. `a≡±v₀b (mod u₀)` for a known
divisor `[u₀,v₀]` — but then the cofactor's `φ` is forced by the
relation from known `φ` values, so no new generator can appear that
way either. Salvage: none for C19 span; the `div(X−a/b)` relation +
lead correction are reusable bookkeeping. Absence proves nothing
about `deg b>3`, larger coefficient boxes, or `a` of degree
comparable to `f` (where `a/b` could approximate `√f` at infinity —
that is the 243 approximant cycle, already killed). Consistent with
239/240/241/243 all finding `φ=0` on every rational divisor produced:
further divisor hunts at C19 face the possibility that rank is
exactly 5 and the sixth kernel class is Sha, in which case no
rational `φ=1` divisor exists at all.

## Friction footer

Three pilot bugs, each caught by assertions before the full run:
(1) PARI `Vecrev` already returns low→high (239 convention) — my
extra reversal produced lead-0 "factors", caught by the `lead=2^k`
assert; (2) `FastLocal.pi_pow` range ±79 (sized for deg≤37 factors in
239) overflowed on deg-43 factor β valuations — extended to ±220 in
this script, not by editing 239; (3) scoring every distinct big factor
cost ~22ms each (huge coefficients in the local log), projecting
~17min for 46k factors — fixed by scoring only small/multi-factor
pairs and deriving sole-factor `φ=0` from the relation (with the
even-exponent case explicitly excluded from the shortcut), plus
direct-score sample validation. Rule: v-first variants must price
factor *scoring* at the new degree/coefficient height, not reuse the
previous lane's per-factor cost, and state the relation-forced-`φ`
exclusion (including exponent parity) before skipping groups.
