# Moonshot259 — cyclotomic-field point trace at C19: KILLED (searched space)

Verdict: **KILLED** for the pre-registered space below (exact test
`drafts/lane129_moonshot259.py`, EXIT:0, 103s). Not progress: H2 OPEN,
C19 span **5/6 → 5/6**, gap `phi=c5+c6=1` still missing,
`isoUsed=0, kerDimUpper=6, delta_paid=0, closes=0, GRH=1` (STATUS
fold; the `isoUsed=1/kerDimUpper=7` banner printed by
`crack33.build_base` is its stale export label, superseded — only its
span 5/6 and annihilator `[[0,0,0,0,1,1]]`, re-asserted in-run, are
used). No commit/push/dispatch, no local Lean, no Magma; only
`drafts/lane129_moonshot259.{py,md}` written.

## Mechanism (new)

Points `(y,X)` on `C19: X²=f(y)`, `f=1+4y+…+4y³⁷`, with
`y ∈ K=Q(ζ_d)`, `Gal(K/Q)` cyclic of order `φ(d) ∈ {4,6,8,18}`.
The Galois trace divisor `Σ_σ (σy,σX) − φ(d)·∞` is Q-rational, with
Mumford `u` a power of `minpoly(y)`, degree `φ(d) ≤ 18`, coefficients
outside every u/v box; `φ(u)=1` would be the missing 6th generator.
Motivation: the known orbit divisors are exactly the degenerate case
`y=ζ_d` (`d=5,7,35`, `φ=0`, since `38≡3 mod d` gives
`f(ζ_d)=(1+2ζ_d)²`); this searches the neighbouring cyclotomic
points, not just the root of unity itself.

Distinctness (grepped first): 256 = quadratic-field point trace,
258 = pure cubic point trace, lane129_moonshot264 = biquadratic V4
quartic trace (running; `d=8,12,24` excluded here to stay disjoint),
240 = quadratic-v norm/trace, orbit divisors = `u=Φ_d` (`y=ζ_d`
exactly). Grep `cyclotomic point|point trace` over `drafts/*.md`
hits only the 256/258/264 titles; no cyclotomic (C4/C6/C8/C18
Galois) point-trace lane on record.

## Exact test

Space (pre-registered in script):
- A) `y=Σ_{i<φ(d)} c_i ζ_d^i`, `c_i∈[−2,2]` (d=5), `c_i∈{−1,0,1}`
  (d=7,9,15);
- B) `y=r+sζ_d`, `r,s∈[−40,40]`, `s≠0`, `d∈{5,7,9,15,19}`
  (shifted/scaled orbit point; `u=Φ_d((Y−r)/s)·s^φ(d)`).

Filter (exact, no false negatives): `f(y)` square in `K` ⇒
`N_{K/Q}(f(y))` a perfect square in `Z` ⇒ `N mod p` QR-or-0 for all
`p`. For `p≡1 mod d`, `ζ_d∈F_p` and
`N(f(y)) mod p = ∏_{k∈(Z/d)^×} f(σ_k y) mod p`; 10 such primes per
`d`, numpy int64. Survivors: exact integer norm (Bareiss determinant
of the multiplication matrix in `Z[ζ]/(Φ_d)`) + `isqrt`, then PARI
`nfeltissquare`, with the returned root converted from PARI's
`nf.zk` basis to the power basis and re-verified by exact squaring
in-ring. Hits: `u_full=∏_σ(Y−σy)` by resultant, `v` by exact linear
solve `v(y)=X` in `K`, `u|v²−f` checked exactly, `φ` scored by full
`Slice.coords_of_beta` kernel coords (crack33/moonshot239 machinery).

Controls asserted in-run: `y=ζ_5, ζ_7` give `f` square,
`u=Φ_5, Φ_7`, `φ=0`; `y=0` gives `φ(D0)=0`; mutation `y=2ζ_5` has
exact norm nonsquare; annihilator exactly `[[0,0,0,0,1,1]]`.

## Result

```
d=5  phi=4  candidates=7105  filter_survivors=42
d=7  phi=6  candidates=7209  filter_survivors=55
d=9  phi=6  candidates=7209  filter_survivors=43
d=15 phi=8  candidates=13041 filter_survivors=150
d=19 phi=18 candidates=6480  filter_survivors=12
total=41044 survivors=302 norm_square=223 square_hits=25 raising=0
```

All 25 square hits are degenerate, every one `φ=0` or forced even:

- `d=5`: `y=ζ_5^k` (4 hits, `u=Φ_5`, kernel coords
  `[1,1,0,0,1,1]`, `φ=0`) and `y=0` (`u=Y⁴`).
- `d=7`: `y=ζ_7^k` (6 hits, `u=Φ_7`, coords `[0,0,0,0,1,1]`,
  `φ=0`), `y=−ζ_7^k` (6 hits, `u=Φ_14` = known D14, coords
  `[1,1,0,1,0,0]`, `φ=0`), and `y=0` (`u=Y⁶`).
- `d=9`: `y=0` (`u=Y⁶`), `y=−1` (`u=(Y+1)⁶`; `f(−1)=−3` is a square
  in `Q(ζ_9)∋√−3`, trace class principal).
- `d=15`: 5 hits, all with `y` in the subfield `Q(ζ_5)`
  (`u_full=Φ_5²`, trace = 2× the `Q(ζ_5)` trace, `φ` even) or
  `y=0` (`u=Y⁸`).
- `d=19`: 0 square hits (12 filter survivors, none norm-square
  with square root in `K`).
- Family B proper (shifted/scaled `r+sζ_d`, not already in A):
  **0 square hits** at every `d`.

So the cyclotomic neighbourhood of the orbit points contains no new
divisor in this space: the only cyclotomic points found are the
roots of unity themselves (and `−ζ_7^k`, i.e. D14), rational `y`,
and subfield repetitions. Ceiling: kills only this box
(coeffs `≤2` in the power basis; `|r|,|s|≤40` shifted/scaled;
`d∈{5,7,9,15,19}`). Larger height, `d=35` (`φ=24>18`, trace degree
over genus, would need the `div(X−v)` relation to score), and
non-cyclotomic degree-4/6 fields are not touched. Span, saturation,
Coleman and delta_class debts unchanged.

```
RESULT lane129_moonshot259 mechanism=cyclotomic_point_trace fields=5,7,9,15,19 candidates=41044 filter_survivors=302 norm_square=223 square_hits=25 raising=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1 EXIT:0
EXIT:0
```

## Friction footer

- PARI `nfeltissquare` returns the root as coordinates in the
  `nf.zk` integral basis, not the power basis (for `Φ_5`,
  `zk=[1,x,x³+x²+x+1,x³]`), and as a bare scalar when the root is
  rational. Two crashes before conversion + exact in-ring
  re-verification were added. Rule: never trust a CAS basis —
  convert and re-verify by squaring.
- The norm-QR filter is weak here: 223/302 survivors already have
  exact square norm, yet only 25 are squares in `K` — norm-square
  is far from sufficient at these degrees, so the PARI stage, not
  the sieve, is decisive. Budget accordingly in any revival.
- `crack33.build_base` still prints the stale
  `isoUsed=1 kerDimUpper=7` banner (STATUS: C19 iso discharged,
  `isoUsed=0, kerDimUpper=6`); span/annihilator re-asserted in-run,
  nothing depended on the banner.
