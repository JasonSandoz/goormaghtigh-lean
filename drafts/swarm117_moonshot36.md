# swarm117 lane99 moonshot36 — Topological data analysis / persistent homology of the orbit-divisor cloud

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m36_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0, closes=0,
all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25`, and `drafts/swarm117_moonshot*.md` present
on disk for `persistent homology|topological data|Vietoris|mapper`:
**zero hits** (one unrelated `Betti` hit). Distinct from moonshot18
(ML ranking of candidates — supervised scoring of individual points),
moonshot24 (belief propagation on a factor graph), moonshot28
(Boolean Fourier/Walsh), and moonshot17 (tensor-network contraction):
TDA is unsupervised shape analysis of a point cloud via filtrations,
none of the above, and not in theories/B1–B50 as a route.

## The moonshot (steelmanned)

Treat every exactly-valid orbit divisor found so far (Mumford `(u,v)`
records, embedded by coefficient vector, or by Selmer coordinates in
`F2^r`, `r=6` at C19) as a point cloud. The known cloud spans only the
hyperplane `c5+c6=0`; the missing generator lies in the complementary
coset. Steelman: the full set of valid divisors might have detectable
*shape* — a separated component, a persistent 1-cycle, a bottleneck in
the Vietoris–Rips filtration — whose "hole" localises where in
coefficient space the missing coset's representatives must sit, guiding
search into the right region far more cheaply than blind box
enumeration. Persistence stability (barcode perturbation ≤ Hausdorff
distance) would make the signal robust to box truncation, and a
mapper graph could summarise the cloud's connectivity at a glance.
Same shape at t17/t18/t12 gap-1 slices.

## Cheap test (run, `/tmp/m36_test.py`)

The distinction the moonshot must detect is *algebraic* (which side of
the linear functional `c5+c6` a point lies on); persistent homology
sees only the *metric* (pairwise distances). These come apart exactly
at the target:

1. **Label-blindness by isometry (fatal).** Let `A ⊂ F2^6` be the full
   hyperplane `{c : c5+c6=0}` (32 points, rank 5 — the C19 known-span
   situation, idealised) and `A+v` its translate by `v=(0,0,0,0,1,0)`,
   i.e. the missing coset `{c5+c6=1}` (32 points, rank 6 as vectors).
   Translation is an isometry for Hamming distance, so the two clouds
   have identical distance multisets and therefore identical
   Vietoris–Rips filtrations, barcodes, persistence diagrams, and
   mapper graphs. Verified computationally:
   `distance_multisets_equal=True`, VR profile
   `(radius, components, cycle rank)` =
   `(0,32,0) (1,2,34) (2,1,145) (3,1,273) (4,1,385) (5,1,449) (6,1,465)`
   for both, `VR coset identical=True`. No TDA invariant can tell
   "cloud inside the known hyperplane" from "cloud in the missing
   coset" — which is the entire question. Any embedding that breaks
   the isometry (e.g. weighting coordinates by the functional) smuggles
   the answer in by hand and reduces to reading off `c5+c6` directly.
2. **No signal from points not in the cloud.** The actual known cloud
   lies inside the hyperplane by construction (span 5/6). Persistence
   of a sample certifies features of the *sample*; inferring a missing
   component outside it needs a density/manifold sampling assumption
   (points sampled from an underlying space with bounded reach, etc.).
   Valid Mumford divisors are a sparse, arithmetically-defined subset
   of a discrete box — there is no underlying manifold, no sampling
   measure, and no reach bound, so a "hole" in the barcode has no
   theorem connecting it to existence of a divisor in the coset, let
   alone to a coefficient region to search. Stability cuts the wrong
   way: it guarantees the barcode *doesn't* change much when points
   are added/removed, i.e. it is designed to ignore exactly the
   one-generator difference we need to detect.
3. **Upstream bottleneck untouched.** Even a perfect shape summary
   produces no `(u,v)` record; a candidate still must pass the exact
   Mumford/norm conditions, which is where all prior boxes died
   (hits=0 across the exhausted C19 territory in
   `drafts/swarm116_moonshot_ledger.md`). TDA neither generates
   candidates nor certifies one.

`RESULT m36 label_blind=1 barcode_distinguishes_missing_coset=0`

## Verdict

**KILLED.** Persistent homology is provably blind to the
hyperplane-vs-coset distinction (isometric clouds, identical
barcodes), has no sampling theorem applicable to sparse exact
divisors, and produces no candidate. Do not re-staff TDA/mapper/
barcode variants for the missing generator or for delta_class; the
gap is algebraic (one `F2` functional), not topological. No change to
H2 state: OPEN, C19 span 5/6, delta_paid=0, closes=0, GRH labels whole.

## Friction footer

- Friction: novelty grep across theories/theories2/swarm117 moonshots
  was the slow step; a single maintained moonshot index with keywords
  would cut it to one lookup. Smallest fix: parent appends each
  moonshot's title+keywords to one ledger line on integration.
- Friction: none else; test was a 40-line stdlib script, no CAS needed.
