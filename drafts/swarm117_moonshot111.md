# swarm119 moonshot111 (swarm117 series) — Prony / ESPRIT / Hankel moment reconstruction of the missing Mumford u

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean / GHA / git in this lane. Stub was written first per brief, then filled.
**A killed moonshot is not progress:** H2 remains OPEN, closes=0,
delta_paid unchanged; span gaps stand (t12 6/7, t17 4/5, t18 10/11,
C19 5/6 per STATUS/ledger — orbit-only spans from `drafts/orbit_coords.py`
are lower, e.g. t18 9/11, C19 3/6, and are not quoted as the known span).

## Distinctness

Grepped `drafts/theories/`, `drafts/theories2/` (B1–B50 surface),
`theories-h2.md`, and `drafts/swarm117_moonshot*.md` (1–110, several
still stubs at scan time) for
`prony|esprit|hankel|moment sequence|moment problem|spectral estimation|matrix pencil|singular spectrum`:
**0 hits**. Nearest neighbours, and why this is not them:

- moonshot62 (Christol automatic sequences / Mahler equations for C_t
  coefficients) mentions Berlekamp–Massey extrapolation of a coefficient
  sequence in passing. This lane is not coefficient extrapolation: it is
  super-resolution moment reconstruction — recover the roots of the
  missing Mumford polynomial u from power-sum moments via Hankel rank /
  Prony annihilator / ESPRIT shift-invariance. BM appears below only as
  the F2 shadow of Prony, used to test the only landed scalar sequences.
- moonshot28 (Boolean Fourier/Walsh heavy characters), 29 (compressed
  sensing / l1 recovery), 102 (phase retrieval from magnitudes),
  92 (wavelet multiresolution), 99 (symbolic regression): all recover a
  vector/function from transformed measurements of that same object.
  None posits a moment oracle p_k = sum_i y_i^k for the missing divisor
  or a Hankel-rank certificate. The kill below is precisely that no
  such oracle exists in the landed data.

## The idea (steelmanned)

On a hard slice, the missing generator is (if it comes from a rational
divisor at all) a Mumford pair (u, v), u monic of degree m <= g = t-1,
u | v^2 - f_t, f_t = 4*R_{2t}(y) - 3 of degree 2t-1. Write the roots of
u (in an algebraic closure) as y_1..y_m. The power sums

  p_k = y_1^k + ... + y_m^k,   k = 0, 1, 2, ...

satisfy a linear recurrence of order m whose characteristic polynomial
is u itself; the Hankel matrix H_ij = p_{i+j} has rank exactly m.
Prony's method / ESPRIT / matrix-pencil methods recover u (the
annihilator) from just p_0..p_{2m-1}, with no box search over Mumford
coefficients and no root-finding until the final factorisation.
Steelmanned oracle: some landed observable — Selmer pairing against
test elements, Coleman integrals of y^k dx/(2X), local square-class
coordinates — secretly computes (a linear image of) the moments p_k of
the missing divisor, the way orbit divisors D_d give delta(D_d) =
Phi_d(theta) in K^*/squares. Feed 2m moments to Prony, read off u,
verify u | v^2 - f_t exactly, done: span gap closed.

## Cheap test (run, inline python3; real data from drafts/orbit_coords.py)

`python3 drafts/orbit_coords.py` EXIT:0 (13s) regenerated orbit-divisor
Selmer coordinates for t=3..19. Three prongs:

### 1. Positive control — Prony works when moments exist

Synthetic u = (y-2)(y+3)(y-5)(y-7) = y^4 - 11y^3 + 17y^2 + 107y - 210,
m=4. Moments p_0..p_7 = [4, 11, 87, 449, 3123, 19721, 134067, 899609];
Hankel rank = 4 = m; solving the Prony annihilator system
sum_{i<m} a_i p_{k+i} = -p_{k+m} recovers a = [-210, 107, 17, -11]
exactly (low-to-high, monic term implicit). So the mechanism is sound
*conditional on a moment oracle*. The question is only whether H2 data
supplies one. It does not:

### 2. No moment oracle in landed data (type + counting kill)

- Landed observables per slice are F2-linear: sigma pairing matrix /
  Hilbert pairing at P2 / local square-class coordinates. Their total
  independent content is kerDim **bits** (rank of sigmaMatrix), not
  2m complex/rational moments. Prony needs p_0..p_{2m-1} with m up to
  g: t12 needs up to 22 moments vs kerDim=7 bits; t17 up to 32 vs 5;
  t18 up to 34 vs 11; C19 up to 36 vs 6. Even lifting bits to signs
  gives at most 2^kerDim patterns (128 / 32 / 2048 / 64), while the
  moments are unbounded rationals determined by u's coefficients
  (Newton identities: p_1..p_m <-> coefficients of u bijectively).
  Computing p_k for the missing divisor is therefore *equivalent to
  already knowing u* — circular, not an oracle. Coleman integrals do
  not rescue this: they are computed at known points/disks, and the
  missing generator is exactly the class with no known representative
  to integrate over (that is the span gap).
- The index also mismatches: Prony needs consecutive powers k=0,1,2,...
  The landed per-slice sequences are indexed by orbit d in a sparse
  divisor set (t18: d = 3,5,6,7,9,11,12,18,33,35,36), and cross-slice
  sequences change kernel basis and dimension at every t, so there is
  no intrinsic scalar sequence to extrapolate.

### 3. F2 shadow test — landed sequences have no recurrence compression

Prony over F2 is Berlekamp–Massey. Applied to each Selmer-coordinate
sequence over d (orbit_coords output, d ascending), linear complexity L:

  t12: n=7,  kerDim=7,  L=[4,4,3,3,0,3,3],       maxL=4 > n/2=3.5
  t17: n=4,  kerDim=5,  L=[1,2,3,0,0],           maxL=3 > n/2=2
  t18: n=11, kerDim=11, L=[6,4,6,6,6,7,8,6,5,0,0], maxL=8 > n/2=5.5
  C19: n=4,  kerDim=6,  L=[3,2,3,0,2,2],         maxL=3 > n/2=2
  (full-span controls: t15 maxL=5 > 3.5; C13 maxL=2 > 1.5 — same behaviour)

L >= n/2 everywhere means the sequences are incompressible by linear
recurrence: a Prony/BM fit on the known terms has no predictive content
for the next term, let alone for a missing generator that is not a term
of the sequence at all. Worse, L is a basis artifact: three random
invertible F2 changes of the t18 kernel basis give L-profiles
[6,6,6,6,6,6,5,6,6,5,4], [6,5,6,6,6,5,6,6,4,4,6],
[6,5,7,5,6,4,5,5,6,6,6] vs the exported [6,4,6,6,6,7,8,6,5,0,0]
(the two zeros are just the orbit-span deficit in that basis). Any
"recovered annihilator" would change with an arbitrary basis choice,
so it cannot be u.

## Verdict: KILLED

Prony/ESPRIT/Hankel reconstruction is exact and cheap *given* 2m
power-sum moments of the missing divisor, but (i) moments are
Newton-equivalent to u itself, so no landed F2 pairing/coordinate data
(kerDim bits, sparse d-index, basis-dependent) supplies them, and
(ii) the F2 shadow of the method on real orbit coordinates shows
linear complexity >= n/2 on every hard slice — no compression, no
prediction, basis-dependent output. Revival condition (not expected):
an independent construction computing sum_i y_i^k for the missing class
without a representative divisor — that would already be a stronger
result than the span gap it would close. Do not re-run variants
(MUSIC, root-MUSIC, Cadzow denoising, AAK/Nehari Hankel approximation):
same missing oracle.

## Friction footer

- Friction: several moonshot files in 100–110 were still stubs at scan
  time, so distinctness vs their final text rests on mechanism-term
  grep over all of drafts/ (0 hits), not on their titles. Rule: quote
  the grep terms, not just "distinct from 1–110", when neighbours are
  in flight.
- Friction: orbit-only span (orbit_coords.py, e.g. t18 9/11, C19 3/6)
  differs from STATUS known span (t18 10/11, C19 5/6) because enlarged
  Gamma / other generators are not in that script. Rule: name which
  span a number is, in the same sentence, every time.
- No Lean / GHA / git run; only write is this file. Test scripts were
  inline (/tmp), not banked — numbers above are reproducible from
  drafts/orbit_coords.py plus ~40 lines of BM/Hankel code described
  in-line.
