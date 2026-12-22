# swarm117 lane138 moonshot75 — Streaming sketches / random projections (AMS, CountSketch, Johnson–Lindenstrauss) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m75_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0, closes=0,
all GRH labels whole.

## Distinctness

Grep for `streaming|countsketch|count-min|johnson.lindenstrauss|
random projection|ams sketch` over `drafts/swarm117_moonshot*.md`
(69 files present), `drafts/theories/`, `drafts/theories2/`:
**0 hits** (grep exit 1). Not B1–B50 / theories / theories2.
Nearest neighbours are distinct mechanisms: moonshot29 compressed
sensing (ℓ₁ recovery of an assumed-sparse signal from designed
measurements — this is one-pass sublinear-*memory* summarisation
with no sparsity/recovery claim), 28 Boolean Fourier, 58 batch-gcd
screening (exact screening of every candidate, the opposite of a
lossy summary), 54 Kolmogorov/MDL.

## Idea

Hard slices need one more independent orbit/Selmer generator
(t12 6/7, t17 4/5, t18 10/11, C19 5/6; for C19 the missing
functional `c5+c6=1` on the pairing vector `c ∈ F2^6` is already
known — what is missing is a divisor realising it). Streaming
algorithms summarise a huge stream in sublinear memory: AMS /
CountSketch estimate frequency moments and heavy hitters,
Johnson–Lindenstrauss (JL) random projections preserve Euclidean
geometry in dimension `O(eps^-2 log N)`, and linear sketches over
`F2` compress candidate/pairing vectors. Hope: one streaming pass
over the Mumford box, maintaining only a small sketch, either
(a) identifies/heavy-hits the missing generator, (b) certifies its
existence/non-existence in the box without storing or re-scanning
candidates, or (c) compresses the pairing data enough to change
the search economics.

## Cheap test (run, `/tmp/m75_test.py`, exact counts)

```
d=20 k=10 rank=10 kernel_dim=10 preimage_size=2^10=1024 candidates=1048576
d=20 k=16 rank=16 kernel_dim=4  preimage_size=2^4=16    candidates=1048576
d=30 k=20 rank=20 kernel_dim=10 preimage_size=2^10=1024 candidates=1073741824
pairing vector bits=6; any k<6 linear sketch has kernel_dim>=1
  (invisible nonzero delta); k>=6 saves 0 bits
N=2^20 k=16 direct_evals=1048576 sketch_updates=16777216 overhead_ratio=16x
N=2^20 k=64 direct_evals=1048576 sketch_updates=67108864 overhead_ratio=64x
N=2^12 AMS k needed for std<0.5 vs diff=1: k>8N^2=2^27 (vs storing N bits=2^12)
N=2^20 AMS k needed for std<0.5 vs diff=1: k>8N^2=2^43 (vs storing N bits=2^20)
```

## Why killed (structural, three independent reasons)

1. **Sketches save memory; memory is not the bottleneck, and time
   gets worse.** A one-pass streaming algorithm still *sees* every
   candidate: identifying the unique good candidate among `N` by
   any per-candidate oracle is `Omega(N)` inspections (adversary:
   an uninspected candidate can be the good one), exactly the cost
   of exhaustive scan. The sketch then adds `O(k)` update work per
   candidate on top of generating the candidate and computing its
   pairing vector — test: 16–64× overhead at realistic `k`, in
   exchange for not storing a stream nobody needed to store (the
   scan already runs in `O(1)` candidate memory: keep the best /
   first hit). Sublinear memory buys nothing when the baseline is
   already streaming.
2. **Lossy summary cannot be inverted to a generator, and the
   exact target is already tiny.** The object to realise is a
   6-bit pairing vector with a *known* missing functional
   (`c5+c6=1` at C19). Sketching `c ∈ F2^6` to `k<6` bits has a
   nontrivial kernel (some nonzero delta is invisible, so the
   sketch cannot even certify which coset a candidate lies in);
   `k>=6` saves zero bits. Sketching the candidate itself
   (`d=20–30` bits to `k` bits) leaves `2^(d-k)` preimages per
   sketch value (test: 1024 at `d=20,k=10`) — recovering the actual
   divisor requires a second enumeration to disambiguate, i.e. the
   original search. JL's approximate Euclidean preservation is
   likewise the wrong guarantee: H2 needs exact `F2` parity
   (`c5+c6=1`, `u | f-v^2`), and an `eps`-approximation certifies
   neither, at any `eps` the sketch dimension affords.
3. **Heavy-hitter/moment signal is either swamped or circular.**
   AMS estimates `||f||^2` with std `~ sqrt(2)||f||^2/sqrt(k)`.
   Sketching raw candidates, one good candidate changes the moment
   by `O(1)` against `||f||^2 ~ N`, so distinguishing existence
   needs `k > 8N^2` (test: `2^43` at `N=2^20`, vs `N` bits to store
   everything). Sketching instead the *goodness indicator* makes
   the signal clean — but computing that indicator per candidate
   is precisely the exhaustive search, after which the first hit
   is already in hand and the sketch is decoration. There is no
   intermediate regime: the sketch input either contains the
   answer (circular) or drowns it (variance).

No variant pays delta_class either: a sketch of box candidates
contains no class-group/`Sha` information, so GRH labels are
untouched; and an approximate summary is not a Lean-checkable
certificate of existence or non-existence.

## Verdict

**KILLED.** Do not dispatch. The only salvageable fragment —
sketching as a memory bound for *logging* huge scans — is
bookkeeping, not a producer or certificate, and the existing
scans are already `O(1)`-memory in candidates. Buys no span, no
delta, no close.

## Friction footer

- Friction: moonshot numbers 60, 63, 65, 71–74 were absent from
  `drafts/` at lane start (69 moonshot files present, presumably
  siblings in flight), so distinctness is checked against files
  present plus the 0-hit grep terms above; collision with an
  in-flight lane is unlikely but not impossible. Smallest fix
  (repeat of earlier lanes): parent ledger lists claimed moonshot
  titles at dispatch time, not only landed files.
- No other friction: single-file write, test in `/tmp`, no
  Lean/GHA/git, caps untouched.
