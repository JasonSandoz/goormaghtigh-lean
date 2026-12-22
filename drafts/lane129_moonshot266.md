# Moonshot266 (lane129) — cross-slice correspondence pullback C19→C_s: KILLED

Verdict: **KILLED for the searched φ space**, exactly (test
`drafts/lane129_moonshot266.py`, log `drafts/lane129_moonshot266.log`,
EXIT:0, 37.1s). Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap
`c5+c6=1` still missing, `isoUsed=0, kerDimUpper=6, delta_paid=0,
closes=0, GRH=1`. Head `8d69180` at brief, `f497984` at end (shared
tree moved; no reset/checkout). No commit/push/dispatch, no local
Lean, no Magma; only `drafts/lane129_moonshot266.{py,md,log}` written.

## Mechanism (new) and distinctness

A nonconstant morphism `C19 → C_s` (`s<19`, `C_t: X²=f_t(y)`,
`f_t=1+4y+…+4y^{2t−1}`) of the form `(y,X) ↦ (φ(y), X·h(y))`,
`φ=A/B ∈ Q(y)`, exists iff `f_s(φ(y))/f_19(y)` is a square in `Q(y)`.
Pullback along such a map sends known divisor classes of `J_s`
(full-span at several `s`) to `J_19`; a pullback class with
`φ=c5+c6=1` would be the missing C19 generator. Distinct from:
239's pullback arm (`v=1+2w(φ(y))` inside C19 — no map between
curves), 252 automorphisms of `C_t` itself (`s=19`, Möbius φ),
247 Richelot isogeny of `J_t`, orbit divisors, 256/258 field-point
traces. Grep `correspondence|cross-slice|map C19` over
`drafts/moonshot*.md` + `drafts/theories{,2}`: only theories/t15 and
theories2/t20 asides (correspondence as research project /
differential check), no executed cross-slice map search. Moonshots
through 256 killed; 257/258 in flight at lane start, not duplicated.

## Exact necessary conditions (no false negatives)

1. **Degree/parity:** `deg φ` odd; Möbius φ impossible for `s<19`
   by degree alone (`2s−1 ≤ 35 < 37`, asserted); `deg φ=3` needs
   `s≥7`, `deg φ=5` needs `s≥5`.
2. **Root divisibility:** with `F_s(A,B)=B^{2s−1}f_s(A/B) ∈ Z[y]`,
   a square ratio forces every root of separable `f_19` to be a root
   of `F_s(A,B)` of odd multiplicity, so `f_19 | F_s(A,B)` in `Q[y]`,
   and `f_19` monic ⇒ quotient in `Z[y]`. Hence for any prime `p`
   and `θ ∈ F_p` with `f_19(θ)=0 mod p`:
   `F_s(A(θ),B(θ))=0 mod p`. Failure at one such root kills `(φ,s)`
   over `Q` exactly — this is the filter, not a heuristic sieve.
3. Survivors would get exact `gcd(f_19,F_s(A,B))` over `Z` plus the
   square-ratio factorisation check (pre-registered LIVE = exact
   lift `s<19`; pullback `c5+c6` scoring then owed, lift alone
   closes nothing). **No survivor reached stage 3.**

## Search space and result

`φ=A/B` primitive-normalised: deg3 `A∈[−2,2]⁴`, `B=(b0,b1,b2,b3)`,
`b0..b2∈[−2,2]`, `b3∈[0,2]`, `s=7..18` (184,361 φ); deg5 ternary
`A∈[−1,1]⁶`, `B∈[−1,1]⁵×[0,1]`, `s=5..18` (235,953 φ); plus
Chebyshev `T3,T5`. Total 420,316 φ, **5,515,700 `(φ,s)` pairs**
allowed by degree/parity. Exact `F_p` roots of `f_19` (asserted
in-script): `(1009,328), (1013,488), (1019,706), (1021,349),
(1039,79), (1049,563), (1063,486), (1087,424)`.

```
after root 0 (p=1009): alive pairs=6361
after root 1 (p=1013): alive pairs=5
after root 2 (p=1019): alive pairs=0
RESULT lane129_moonshot266 phi_deg3=184361 phi_deg5=235953 phi_total=420316 pairs=5515700 roots=8 survivors=0 lifts=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=37.1s
```

Controls asserted in-run: `φ=y,s=19` passes all 8 roots, exact gcd
deg 37, square ratio = 1 (the identity lift); `φ=y,s=18` fails root
0; `φ=y+1,s=19` fails the root filter and exact gcd `<37`
(mutation). Independent post-run check: 200 random in-space φ ×
`s=5..19` × 3 roots = 9,000 comparisons of the vectorised filter
against direct `F_s(A(θ),B(θ)) mod p` evaluation, 0 mismatches.

## Ceiling / what it does not buy

Kills only cross-slice maps `C19→C_s` with `φ` in the box above
(deg3 coeffs ≤2, deg5 ternary, `T3/T5`). It does not kill: larger
`φ` coefficients/degree, maps to curves other than `C_s` (e.g.
elliptic quotients — theories/t09 territory), or correspondences
not of graph-of-`φ` form. Span, delta, Coleman, saturation all
unchanged; `delta_paid=0, closes=0`.

## Friction footer

- Slowed by: first run EXIT:1 — cumulative `f_s(r)` loop stopped at
  `i=35`, so the `s=19` identity control (needs `i=37`) failed.
  Control caught it before any search output was banked; one-line
  fix, rerun EXIT:0. φ-space enumeration (16s of 37s) is pure-Python
  `itertools` + normalise; vectorised root filter itself is ~2s/root
  over 5.5M pairs.
- Guessed: nothing load-bearing; root list, degree/parity bounds,
  controls, and filter-vs-direct evaluation all asserted/checked
  exactly. Head moved under the lane (`8d69180→f497984`); files are
  disjoint/untracked, no shared edits.
- Rule that would help: cross-curve/map moonshots should state the
  degree-parity bound first (it kills Möbius `s<19` for free) and
  use the monic-divisibility `F_p`-root filter — exact, ~2s per root
  over millions of pairs — before any gcd/factorisation stage;
  always include the identity-map control at `s=19`, it catches
  cumulative-sum truncation instantly.
