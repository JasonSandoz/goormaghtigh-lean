# Moonshot262 — cyclotomic-field point trace at C19: KILLED

Verdict: **KILLED** for the searched box (exact test
`drafts/lane129_moonshot262.py`, log
`drafts/lane129_moonshot262.log`, EXIT:0, 88.1s). Not
progress: H2 OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1`
still missing, `isoUsed=0, kerDimUpper=6, delta_paid=0,
closes=0, GRH=1`. No commit/push, no local Lean; only
`drafts/lane129_moonshot262.{py,md,log}` written. (The
`isoUsed=1/kerDimUpper=7` banner in the log is crack33's
stale import label, superseded by STATUS lane123-1/lane127+128.)

## Mechanism (genuinely new search space)

Points on `C19: X²=f(y)`, `f=1+4y+…+4y³⁷`, over cyclotomic
fields `K=Q(ζ_d)`: `y=a+bζ_d`, `a,b∈Z`, `b≠0`,
`|a|,|b|≤60`, all 34 `d≥3` with `φ(d)≤18` (complete:
max such `d` is 60, asserted; `deg u=φ(d)≤18=g`).
Motivation: the known orbit divisors are exactly
`y=ζ_d`, `d|35`, with `f(ζ_d)=(1+2ζ_d)²`; this searches the
affine lattice around those identities in every cyclotomic
field of degree ≤18. A hit gives trace divisor with Mumford
`u=b^{φ(d)}Φ_d((Y-a)/b)` (coefficients up to ~120¹⁸, far
outside every u-box) and `v=B((Y-a)/b)`, `X=B(ζ_d)`.
`φ=c5+c6=1` would be the missing generator.

Distinctness: grep for cyclotomic-field point trace over
`drafts/moonshot*.md`, `drafts/theories{,2}/` empty.
Neighbours: 256 quadratic-field points, 258 pure cubic
points, 240 quadratic-v norm/trace, 239/241/245 v-first,
orbit divisors `u=Φ_d` only (`a=0,b=1`).

## Method and result

1. Prime-ideal QR sieve: for 10 pairs `(p,r)`, `p≡1 mod d`,
   `r∈F_p` of order `d`, `f(a+bζ_d)` a square in `K` forces
   `f(a+br)` a square mod `p`. Numpy grid, 493,680 tested
   (`34·121·120`), 1,102 survivors.
2. Exact `α=f(a+bζ_d)` in `Z[x]/Φ_d`; square test + sqrt
   via PARI `nfeltissquare` (sage-env gp), grouped by `d`;
   mutation `Mod(2,Φ₅)` nonsquare asserted.
3. Hits: exact `u | v²−f` over `Q` asserted, kernel coords
   + `φ` via `crack33.build_base(19)` /
   `moonshot239.beta_of_u_int` (base rank 5/6, annihilator
   `c5+c6` re-asserted).

Raw hits 6, genuine (dedup by `u`) 3, all known, all `φ=0`:
`(d,a,b)=(5,0,1)` `u=Φ₅`, coords `[1,1,0,0,1,1]`;
`(7,0,1)` `u=Φ₇`, coords `[0,0,0,0,1,1]`;
`(7,0,-1)` `u=Φ₁₄`, coords `[1,1,0,1,0,0]` (D14).
Calibration `(5,0,1),(7,0,1)` hit with `φ=0` as required;
sieve does not kill them (asserted). No `φ=1` hit:
pre-registered kill criterion met for
`y=a+bζ_d`, `|a|,|b|≤60`, `φ(d)≤18`. This says nothing
about half-integer `a,b`, `φ(d)>18` (e.g. `d=35,37` orbit
fields), or non-cyclotomic fields of degree ≥4.

## Friction

- First run EXIT:1 on the exact-division assert: PARI's
  `&r` in `nfeltissquare` retains the previous root when
  the test returns 0, so `if(r, print ROOT…)` emitted stale
  roots for nonsquares. Fixed by resetting `r=0` and gating
  on the returned `s`; rerun clean. Rule: never gate gp
  output on a by-reference variable — gate on the return
  value, and keep an exact downstream assert (it caught
  this before any false hit was quotable).
- Sieve survivors 1,102 ≫ 493,680/2¹⁰≈482: the 10 pairs
  share the first prime `p≡1 mod d` across embeddings
  `r^k`, so conditions are correlated. Harmless here
  (exact stage absorbed it in 88s) but price future
  cyclotomic sieves at ~2⁻⁹ effective, or spread pairs
  over distinct primes.
