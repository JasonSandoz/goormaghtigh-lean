# swarm117 lane152 moonshot89 — Hypergraph containers (Balogh–Morris–Samotij / Saxton–Thomason) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
below). **A killed moonshot is not progress:** H2 OPEN, span gap 1
at t17 (4/5), t18 (10/11), C19 (5/6), delta_paid=0, closes=0,
all GRH labels whole.

## Distinctness

Grep for `container method|Balogh|Saxton.Thomason|hypergraph
container|fingerprint.*container` over `theories-h2.md`,
`drafts/theories/`, `drafts/theories2/` and
`drafts/swarm117_moonshot*.md`: **0 hits** (checked at lane end,
after moonshots 82/84/86/87/88 had landed; 85 still absent).
Not B1–B50, not theories/theories2, not a swarm117 moonshot.
Nearest neighbours are distinct mechanisms: moonshot31 Lovász
Local Lemma (existence under sparse dependency — the opposite
regime, see below), 44 slice rank / Croot–Lev–Pach, 57
Freiman–Ruzsa/PFR, 88 Gowers U³. None is the container lemma.

## Idea

The container method (Balogh–Morris–Samotij 2015,
Saxton–Thomason 2015) says the independent sets of a hypergraph
with small co-degrees can be covered by few "containers", each
containing few edges, each container determined by a small
fingerprint. It turned counting problems (sum-free sets,
H-free graphs, independent sets) from exponential to tractable.

Transpose to H2: vertices are slot–value pairs `(i,a)` for the
coefficients of a monic Mumford `u` of degree `g` in a box
`a ∈ [-H,H]`; a candidate is a transversal (one vertex per
slot); a hyperedge is a *minimal forbidden partial assignment* —
a set of slot–values no surviving candidate extends, where
survival is a real necessary screen, e.g. the bad-root screen:
if `u | f_t − v²` over `Z` then every root `α ∈ F_p` of `u mod p`
satisfies `f_t(α)` a quadratic residue mod `p`. Hope: containers
cover all survivors with few fingerprints, so searching the box
for the missing generator (t17/t18/C19, one independent class
short) reduces to searching few containers, each nearly
edge-free, instead of the whole box.

## Cheap test (run, inline Python)

Exact enumeration on a small real instance: `t=8`, `g=7`,
`f_8(y) = 4R_16(y) − 3`, monic `u` with coefficients in
`[-2,2]^7` (78,125 candidates), bad-root screen at various
prime sets. For each `k`, count partial assignments of `k` slots
that some survivor extends vs. forbidden ones.

```
primes=[5]                     survivors=40000/78125 (51.2%)
primes=[5,7]                   survivors=25190       (32.2%)
primes=[5,7,11,13]             survivors=13430       (17.2%)
primes=[5,7,11,13,17,19,23,29] survivors= 1597       ( 2.0%)
  in ALL four cases: forbidden partial assignments of size
  k=1: 0/35    k=2: 0/525    k=3: 0/4375
  conflict graph (k=2): |V|=35, edges=0, avg_deg=0.000

strongest screen (8 primes, kills 98.0% of the box), by k:
k=1 total=35     forbidden=0      (0.0%)
k=2 total=525    forbidden=0      (0.0%)
k=3 total=4375   forbidden=0      (0.0%)
k=4 total=21875  forbidden=1611   (7.4%)
k=5 total=65625  forbidden=38943  (59.3%)
k=6 total=109375 forbidden=98520  (90.1%)
k=7 total=78125  forbidden=76528  (98.0%)
```
(Second instance `t=6, g=5, H=3`, primes `[5,7,11,13]`:
survivors 4931/16807, again 0 forbidden at k=1,2,3, conflict
graph edgeless.)

## Why killed (structural, three independent reasons)

1. **The hypergraph has no small edges — the exact hypothesis
   containers need is false here.** The screen kills 98% of the
   box, yet *every* partial assignment of ≤3 of 7 slots extends
   to a survivor: minimal forbidden sets have size ≥4, and only
   become common at k=6,7 ≈ g. This is not a small-case
   accident: fixing `k` coefficients leaves `g−k` free slots,
   and `u(α)=0` at a bad root `α` is one linear condition over
   `F_p` on the free coefficients (Vandermonde/interpolation),
   so with several free slots and height `H` large against the
   screening primes one can steer `u(α) ≠ 0` at every bad root
   simultaneously. At real scale (`g=16,17` at t17/t18, `g=9` at
   C19, heights far larger than the toy `H=2`) minimal forbidden
   assignments pin almost all slots. The container lemma needs
   uniformity `ℓ` small/fixed and co-degrees
   `Δ_ℓ ≪ τ^{ℓ−1} d`; here `ℓ ~ g`, the conflict graph is
   literally edgeless (average degree 0), so the unique
   container is the whole vertex set and the "cover" prunes
   nothing. Containers exploit *local* obstructions; the
   Mumford condition `u | f − v²` is *global* — obstruction
   only appears once nearly the whole candidate is specified,
   which is enumeration again.
2. **Containers count and describe typical survivors; H2 needs
   one explicit exceptional certificate.** Even in its home
   territory the method bounds the *number* of independent sets
   / describes almost all of them. The missing generator is a
   single atypical object (one class outside the known span,
   e.g. C19 `c5+c6=1`), and what must be produced is an explicit
   `(u,v)` with exact divisibility for cond2/Coleman fusion.
   A container cover with a counting bound neither exhibits it
   nor certifies absence in a box — and absence-in-box is not
   even the goal, since gap 1 already proves the class exists
   abstractly. Same existence-vs-certificate wall as moonshots
   31/83, in extremal-combinatorics dress.
3. **No contact with the other blockers.** Containers say
   nothing about delta_class (GRH labels untouched), saturation,
   or the Coleman true annihilator. Best case it would only
   have accelerated a box search that reason 1 shows it cannot
   accelerate.

## Verdict

**KILLED.** Do not dispatch. No salvageable fragment: the
edgeless conflict graph is itself the cleanest statement of why
— pairwise/triple coefficient interactions carry zero
information about survival, so any method (containers included)
whose leverage is small forbidden configurations has nothing to
grip. Search leverage must come from global structure
(algebraic geometry / Selmer linear algebra), as the live
orbit-divisor route already does.

## Friction footer

- Friction: moonshot numbers 85 (and earlier 76/78/79) were
  absent from `drafts/` during this lane while 82/84/86/87/88
  landed mid-lane, so distinctness was re-grepped at lane end;
  collision with the still-absent 85 is unlikely (0-hit
  mechanism keywords) but not impossible. Rule (repeat of
  moonshot83's): briefs should name the mechanism keywords so
  distinctness greps are reproducible, and lanes should re-grep
  just before writing, since siblings land concurrently.
- Friction: none in the test itself — exact enumeration at
  `t=8, H=2` ran in seconds and the k-profile (0 forbidden
  until k=4 of 7) was decisive without needing a real-scale
  box. Small-instance-first was the right cheap-test shape here.
