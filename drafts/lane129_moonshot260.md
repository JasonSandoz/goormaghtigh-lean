# Moonshot260 — cyclotomic-field point trace over Q(ζ₁₉) at C19: KILLED

Verdict: **KILLED** for the searched space (exact test
`drafts/lane129_moonshot260.py`, EXIT:0, 128.1s under shared load,
checks 11/11). Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap
`c5+c6=1` still missing, `isoUsed=0, kerDimUpper=6, delta_paid=0`
(t9 only overall), `closes=0, GRH=1`. Head `8d69180` at brief;
shared tree advanced to `f497984` during the run (no
reset/checkout, our files disjoint). No commit/push/dispatch, no
local Lean, no Magma; only `drafts/lane129_moonshot260.{py,md}`
written. (The `isoUsed=1 kerDimUpper=7` banner in the log is
crack33's stale import label, superseded by the discharged
isoUsed=0/kerDimUpper=6; RESULT line uses the discharged values.)

## Mechanism (genuinely new) and distinctness (grepped first)

Points on `C19: X²=f(y)`, `f=1+4y+…+4y³⁷`, over the cyclotomic
field `K=Q(ζ₁₉)` (`[K:Q]=18=genus`), with `y=a+bζ₁₉`,
`|a|,|b|≤2500`, `b≠0`. If `f(y)` is a square in `K`, the Galois
trace divisor is rational of degree 18 with Mumford
`u=minpoly(a+bζ₁₉)=Σᵢ b^{18−i}(Y−a)ⁱ` (coefficients up to
~2500¹⁸≈10⁶¹, far outside every u-box/v-box in the territory
ledger) and `v` of degree ≤17 interpolating `X` at the conjugates;
`φ=c5+c6=1` would be the missing generator.

Distinct from: 256 quadratic-field points (deg-2 trace), 258 pure
cubic-field points (deg-3), 264 biquadratic V4 points (deg-4,
parallel lane129 RUNNING at brief — found by grep before choosing
this angle, which is why this is not quartic trace); 239/241/245/
251/252-mod4 rational v-first; orbit divisors (`y=ζ_d` itself,
`u=Φ_d`, a single point, not a 2-parameter family inside
`Q(ζ₁₉)`); 240 quadratic-v norm/trace. Grep
`cyclotomic.*point|point.*cyclotomic|zeta19|Q(zeta` over
`drafts/*.md` hits only field-design asides, no cyclotomic
point-trace search. `b=0` is calibration only (trace `18P` or
`9·div(y−a)`, φ forced 0) and was excluded from the genuine grid.

Structural note: `f(ζ₁₉)=−3` exactly (`R₃₈(ζ₁₉)=0` since
`ζ₁₉¹⁹=1`), and `−3` is not a square in `K` (unique quadratic
subfield `Q(√19)`), so `(a,b)=(0,±1)` are norm-square non-hits —
norm alone does not decide squareness, hence the exact stage.

## Exact test (pre-registered gate in script docstring)

LIVE iff a genuine hit has a verified sqrt in `K` with `φ=1` and
span recompute 5/6→6/6; KILLED iff no φ=1 hit and zero unresolved
norm-square survivors; INCONCLUSIVE iff unresolved >0.

Sieve (no false negatives: `f(y)` square in `K` ⇒ `N_{K/Q}(f(y))`
a square in `Z` ⇒ QR-or-0 mod every prime): `N(a,b) mod p =
Res_y(Φ₁₉(y), f(a+by)) mod p` by exact resultant over `F_p`,
`p∈{5,7,11,13,17,23,29,31,37,41,43}` (p=19 vacuous:
`Φ₁₉=(y−1)¹⁸ mod 19`). Second exact filter at 14 primes
`ℓ≡1 mod 19` (191…1901; norm = product over the 18 conjugates in
`F_ℓ`, vectorised). Final survivors: exact integer norm (Bareiss
determinant of multiplication-by-α, `α=f(a+bζ₁₉)` in exact ring
arithmetic) + isqrt — norm nonsquare is an exact proof of
non-squareness in `K`. Norm-square survivors went to a Sage/PARI
sqrt finder (subprocess with sage `bin` on PATH for `gap`); a
returned sqrt would have been verified by exact squaring in our
own ring arithmetic, then `u|v²−f` exact division, full Slice
kernel coords, φ, span recompute. Controls asserted: resultant =
exact norm at (2,3) for all sieve primes; `α(0,1)=α(−1,0)=−3`,
`α(0,0)=1` exactly; `N(−3)=3¹⁸`; planted `(1+ζ₁₉)²` exact and
mutation rejected; masks contain (0,0),(0,1); extra filter passes
(0,0),(0,1); base span 5/6, annihilator exactly `[[0,0,0,0,1,1]]`.

## Result

```
tested_b_nonzero=25005000 (=5001*5000)  sieve_survivors=34732
  (39733 incl. b=0 column, minus 5001 calibration column)
extra_survivors=4  norm_square=2  nonsquare_resolved=2  unresolved=0
genuine_hits=0  genuine_phi1=0  span=5/6->5/6
RESULT moonshot260 field=Q(zeta19) grid=5001 tested_b_nonzero=25005000 sieve_survivors=34732 extra_survivors=4 norm_square=2 nonsquare_resolved=2 unresolved=0 genuine_hits=0 genuine_phi1=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=128.1s checks=11/11
```

The only norm-square survivors in the whole 25M grid are the two
predicted controls `(a,b)=(0,±1)` with `f(y)=−3`, resolved
nonsquare in `K` by the Sage/PARI finder; the other two
extra-filter survivors have exact norm nonsquare. So no
`Q(ζ₁₉)`-point with `y=a+bζ₁₉`, `|a|,|b|≤2500`, `b≠0` exists at
all — a fortiori no φ=1 trace divisor from this space. Kill
applies to exactly this height/field/parametrisation; it says
nothing about `y` with more ζ-basis terms, larger height, or other
cyclotomic fields (e.g. `Q(ζ₃₇)`, deg-36 trace needing reduction).
Next priced variant if staffed: 3-term `y=a+bζ₁₉+cζ₁₉²` at small
height (mask cost `p³` resultant pairs is the wall; needs the
vectorised `ℓ≡1 mod 19` filter as stage 1 instead).

## Friction footer

- Slowed by: parallel-lane collision risk — biquadratic quartic
  trace was already moonshot264 RUNNING in lane129; found only by
  grepping `biquadratic|quartic point` before committing to the
  angle. Rule: grep the *mechanism synonyms*, not just the
  moonshot number, and re-grep `drafts/lane129_moonshot*.md`
  titles immediately before writing (numbering is being consumed
  concurrently: 257 Teichmüller, 258 cubic, 259 reciprocal
  renumber, 264 biquadratic).
- Sage finder cost 31.5s + 27.4s for two survivors (fresh
  subprocess/import each). Rule: batch all norm-square survivors
  into one Sage subprocess; also sage import needs its `bin` on
  PATH or it dies on missing `gap` (38s to failure) — set PATH in
  the subprocess env, as the script now does.
- Pure-Python resultant masks for p≤43 took ~24s under shared
  load (p=61/67/71 masks were 17–20s each in prototyping and were
  dropped; the vectorised ℓ≡1 mod 19 filter is ~0.3–1.2s per
  prime and strictly better). Rule: for norm sieves over a field
  with roots of unity, lead with split-prime conjugate-product
  filters, not generic resultants.
- Guessed: nothing in the verdict path; every survivor was
  resolved exactly (exact norm or CAS nonsquare + exact-verification
  path armed). The two exact-norm-nonsquare survivors are counted
  but not named in the log — script prints only norm-square
  survivors; naming all final survivors would make the kill
  auditable without a rerun.
