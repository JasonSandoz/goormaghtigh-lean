# C7 beta span at v=2 — more families after point grid saturates at 3/6

Date: 2026-12-19. No Lean/git/heavy CAS run for this sheet;
light exact Python enumeration only. Main agent applies + runs
serialized. Companion evidence:
`drafts/pari_20261219_c7_selmer_fast3.log` and `..._fast4.log`
(span 1/6 at y0=0, 2/6 at y0=2, 3/6 at y0=5/4, then FAIL
beta span short), `drafts/c7_beta_span_diagnosis.md`,
`drafts/c7_export_v2_patch.md` §2 (Patch A) and §3 (Patch B).

## 0. Where we are: point families are exhausted, not undersearched

Current `candidates(2)` in `drafts/c7_selmer_export.gp` is no
longer the thin Patch A list. It contains the even disk, unit
twists `2/(2k+1)`, `2(2k+1)`, infinity families `(8k+5)/4`,
`(8k+1)/16` with odd-denominator twists, **and** a rational
grid `±a/b, ±a/(4b)`, `0≤a≤60`, `1≤b≤60`. Exact Python
recomputation (f(y)=1+4Σ₁¹³yⁱ, Q₂-square = even valuation +
unit ≡1 mod 8):

- grid distinct candidates: 6963; f(y0) a Q₂-square: **1962**;
- passing by v₂(y0): v=1: 732, v=2: 382, v=−2: 366, v=3: 200,
  v=4: 100, v=−4: 96, v=5: 60, v=−6: 25, y0=0: 1;
- disk classification (unit u mod 8, all u∈{1,3,5,7} tested):
  v₂(y0)=0 odd: f unit ≡5 mod 8, never square;
  v₂(y0)≥1: f(y0) always Q₂-square (v₂(f)=0, unit 1);
  v₂(y0)=−2: square iff u≡5 mod 8 (v₂(f)=−24);
  v₂(y0)=−2k, k≥2: square iff u≡1 mod 8 (v₂(f)=2−26k:
  −50, −76, −102, −128, −154 for k=2..6).

So every Q₂-disk that can contain a point is already sampled
hundreds of times, including deeper infinity disks k=2,3 via
the grid, and the pairing-row span is still **3/6**. Widening
any point range (a,b ≤ 60 → larger, more twists, deeper k) is
predicted useless and should not be staffed: the three rows
found (y0=0, 2, 5/4) already exhaust what single Q₂-points
see. Reason, in one line per disk: on the even disk
beta=−(1/z)(1−y0·z) with v_P(y0·z)≥15, and on the infinity
disk beta=y0(1−1/(y0·z)) with v_P(1/(y0·z))=26k−2≥24 and the
Q₂-square-class of y0 forced by the disk (u mod 8 fixed
above) — in both cases beta varies only by a deep unit
1+𝔓¹⁵ resp. 1+𝔓²⁴ factor over a fixed base class, and the
observed variation spans exactly the 3 rows found. The
remaining 3 directions of Im δ₂ (dim 6, maximal isotropic in
ker N₂, dim 12, K_P2^*/squares dim 15) are **not** represented
by single rational points; they come from divisor classes
whose support is not Q₂-rational. This is the pipeline §5.2
conjugate-pair fallback, now promoted from contingency to the
main route, with Patch B (§3 of the v2 patch sheet) as the
guaranteed algebraic completion behind it.

## 1. Family Q: conjugate pairs over quadratic extensions of Q₂

For a monic quadratic P∈Q[y], P=(y−a)²−b²d, with roots
y0, y0' conjugate over L=Q₂(√d), the pair beta is

  beta_P = (y0−θ)(y0'−θ) = P(θ)   (θ=1/z, sign absorbed),

an element of K_P2 with rational coefficients in θ. If
f(y0) is a square in L, the pair is an effective degree-2
divisor over Q₂ and beta_P ∈ Im δ₂ by construction (witness
EXACT, same status as point rows). Search space, in order:

- d ∈ {5, −1, −5, 2, 10, −2, −10} — all 7 quadratic
  extensions of Q₂, unramified (5) first, then ramified;
- a, b ∈ {p/q : |p|≤20, q∈{1,2,4}} — ≈ 7 × 160²/2 ≈ 90k
  pairs before filtering; cheap filters first (below), pairing
  row (fast coords, dot product) only for survivors;
- filters, cheapest first: (i) N_{K/Q₂}(beta_P) a Q₂-square
  (necessary; N beta_P = Res(f,P) up to sign, computable
  without leaving Q); (ii) isotropy vs the 3 existing point
  betas and self-isotropy, via fast Gram coords; (iii) row
  independence vs current span. Only then certify
  f(y0) square in L for the ≤3 accepted rows (square test in
  L: write f(a+b√d)=U+V√d; it is a square in L iff
  U²−dV² is a Q₂-square and U+√(U²−dV²) is a Q₂-square up to
  the usual factor 2 — implement once, toy-test on d=5 with a
  known square/non-square pair before the production run).
  Rows passing (i)–(iii) but failing the L-square test are
  **not** discarded silently: they are re-labelled
  `family:"quadpair-algebraic"` (flag ALGEBRAIC-B2a, same
  downgrade as Patch B iso rows), because norm+isotropy is
  exactly the maximal-isotropic membership condition, not a
  point witness.

Expected yield: the missing 3 directions should appear here;
degree-2 divisors are the first place non-rational support
can contribute. Pre-register: log span after each d, in the
order above; stop as soon as span=6.

## 2. Family C: cubic and higher divisor polynomials P(θ)

If Family Q stalls below 6 (possible if the missing classes
need odd-degree support — note a degree-3 divisor plus a
rational point is degree 4, and J(Q₂) classes can require
this), generalise verbatim: monic P∈Z[y] of degree m=3,4,5,6
with small coefficients, beta_P=P(θ) up to sign, same filter
chain (norm square via resultant, isotropy, independence).
Search shape: coefficients in {−2..2} for m=3 (5³=125 polys,
trivial), {−1,0,1} for m=4,5,6 (81/243/729), then scaled
variants P(2y)/2^m, P(y/2)·2^m, P(y+2), P(y−2) to reach the
even/infinity disks. Witness status: EXACT only if the
support points are certified over the splitting field
(f(y_i) square in Q₂(y_i) for each root — expensive, do only
for accepted rows, and only if EXACT provenance is wanted);
otherwise ALGEBRAIC-B2a as in Family Q. Do not let witness
certification block the span search: filters (i)–(iii) are
the search, certification is bookkeeping on ≤3 rows.

## 3. What not to add

- More point families: deeper infinity k≥4, finer subdisk
  scans y0=2u with u mod 2^m, more odd-denominator twists.
  §0 shows the disks are saturated; each such family varies
  beta only inside 1+𝔓¹⁵ or 1+𝔓²⁴ over a fixed class.
- Products of point betas: rows add, span unchanged by
  construction.
- y0 with v₂(y0) odd negative or y0 odd: f(y0) is never a
  Q₂-square (§0 classification), filter rejects all; do not
  add "for completeness".

## 4. Stop rule and Patch B trigger

Run Family Q, then Family C m=3..6, logging span per
sub-family (per d, per m) before any assertion. If span<6
after both, **stop searching families** and switch in the
same run to Patch B maximal-isotropic completion
(`drafts/c7_export_v2_patch.md` §3, pool rank 15 gate,
≤64-col F₂ nullspace, guaranteed to complete to 6 if the
pool spans). Families Q/C are worth trying first only
because their witnesses are nicer (divisor-shaped, possibly
EXACT); they are not more correct than Patch B, and a second
failed family search must not burn another CAS slot. Whichever
route completes the span, acceptance is unchanged: spans
6/2/2/3, M rank 17, kerDim 1, sigma 15/15, cond1=1, g0ok=1,
RESULT/EXIT recorded, verifier updated for the new family
tags (`quadpair`, `quadpair-algebraic`, `divpoly`, `iso`)
**before** the run, not after.

## Friction footer

- Trouble: three successive candidate widenings (even disk →
  Patch A families → 6963-point rational grid, 1962 passing)
  all returned span 3/6, because each widening resampled the
  same two Q₂-disks whose beta variation is confined to a
  deep unit filtration slice; the FAIL message ("extend
  candidate search") kept pointing at range size when the
  missing directions are not point-shaped at all.
- Rule: before widening a candidate family, state the
  square-class region it can reach (disk, valuation, unit
  class, filtration depth of the varying factor) and the
  span increment it could plausibly add; a family whose
  varying factor lies in 1+𝔓^N over an already-sampled base
  class is presumed span-neutral until a dimension count says
  otherwise. Span-short FAILs log span per family/disk, not
  just total.
- Expected effect: search effort moves to divisor-shaped
  families (conjugate pairs, P(θ)) and the guaranteed
  isotropic completion after one saturated point search,
  instead of three.
