# swarm117 lane122 moonshot59 — Kasteleyn dimer / Arf-invariant sign of theta characteristics as missing-generator producer

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m59_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing functional
c5+c6=1, isoUsed=1, kerDimUpper=7), delta_paid=0, closes=0,
all GRH/Stage-1 labels whole.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/`, and `drafts/swarm117_moonshot*.md`
(moonshots 1–51 on disk) for
`Kasteleyn|dimer|perfect matching|theta characteristic|Arf
invariant|spin structure`: **0 hits**. The sole "Pfaffian"
hit is moonshot26's Khovanskii Pfaffian *chain* (fewnomial
bound in t) — unrelated to Kasteleyn Pfaffian *orientation*
of a planar graph. Not in theories/B1–B50 as far as the
on-disk corpus shows; not a descent, Coleman, BDDF/delta,
sieve, lattice, ML, or search-box variant.

## The moonshot

For a hyperelliptic curve C of genus g, theta characteristics
(spin structures) are even-cardinality subsets of the 2g+2
Weierstrass points modulo complementation; the Arf invariant
q: J[2] → F2 is the quadratic refinement of the Weil pairing
with q(S) = |S|/2 mod 2 (even/odd theta). Kasteleyn's theorem
says a Pfaffian orientation makes Pf(A) count perfect
matchings of a planar graph with all signs coherent — the
dimer-model incarnation of exactly this sign coherence.
Moonshot hope: build a planar graph from the branch/Weierstrass
configuration of C_t (or from a Mumford u's root graph), read
the Kasteleyn/Arf sign as a *new* F2-linear condition, and use
it either (a) to certify that the missing Selmer coordinate
functional (C19: c5+c6) is forced, or (b) to select/produce
the missing span generator as the unique sign-coherent
matching class. If the Arf sign carried information beyond the
pairing matrices already computed, it would be a free extra
row/column in every gap-1 slice (t12/t17/t18/C19 pattern).

## Cheap test (run, EXIT:0)

Exact F2 model, g=2..9: q(a,b)=Σ a_i b_i on F2^{2g} (Arf 0),
B its polarization; exhaustive for g≤5, closed formulas
beyond; hyperelliptic theta count Σ_{k even} C(2g+2,k)/2;
gradient functionals D_i q(x)=q(x+e_i)+q(x)+q(e_i) and their
rank over F2.

```text
g=2 dimJ2=4  theta=16     even=10     odd=6      polar_ok=True grad_rank=4
g=3 dimJ2=6  theta=64     even=36     odd=28     polar_ok=True grad_rank=6
g=4 dimJ2=8  theta=256    even=136    odd=120    polar_ok=True grad_rank=8
g=5 dimJ2=10 theta=1024   even=528    odd=496    polar_ok=True grad_rank=10
g=6 dimJ2=12 theta=4096   even=2080   odd=2016   grad_rank=12
g=7 dimJ2=14 theta=16384  even=8256   odd=8128   grad_rank=14
g=8 dimJ2=16 theta=65536  even=32896  odd=32640  grad_rank=16
g=9 dimJ2=18 theta=262144 even=131328 odd=130816 grad_rank=18
RESULT moonshot59 kasteleyn_arf_new_linear_functionals=0 grad_rank=2g theta_count=2^(2g) verdict=KILLED EXIT:0
```

## Why killed (structural, not just numeric)

1. **No new linear functional exists to harvest.** q is a
   quadratic refinement: q(x+y)+q(x)+q(y)=B(x,y), the Weil
   pairing — already the input to every Selmer/pairing matrix
   in the repo. Every linear functional extractable from q is
   a gradient D_v q = B(v,·) for some v (test: gradient rank
   exactly 2g, i.e. precisely the pairing row space, nothing
   outside it). Changing Kasteleyn orientation / spin structure
   replaces q by q+B(v,·): same row space. So (a) cannot force
   c5+c6 or any coordinate functional not already forced.
2. **It produces functionals, not vectors.** The gap-1 problem
   needs a *generator* (a Mumford (u,v) whose coordinate vector
   pairs nontrivially with the missing functional). Arf/Kasteleyn
   data is a sign on J[2] (dim 2g; theta count 2^{2g}, test
   above), with no map supplied — or known — into the computed
   Selmer coordinate space (C19: dim 6) that would manufacture
   a divisor class. Sign coherence of matchings counts
   configurations; it does not exhibit one in a prescribed
   Selmer coset.
3. **Planarity is the wrong category.** Kasteleyn coherence
   needs a planar graph; the branch configuration of C_t for
   the hard slices (g≥6) has no canonical planar embedding
   whose matchings are Mumford divisors, and any ad-hoc graph
   choice is exactly the spin-structure choice in (1), already
   quotiented out. The even/odd theta split
   2^{g-1}(2^g±1) is a genus-only invariant: identical for
   every curve of genus g, hence cannot distinguish the
   missing generator from its absence.

Resurrection condition (none met): a theorem giving a
*canonical* map from Arf/Kasteleyn sign data on C_t to the
fake-Selmer coordinate space whose image is not contained in
the Weil-pairing row space. That would contradict (1) as
stated, so it would have to use genuinely extra structure
(e.g. a level structure / theta group action — that is
moonshot38's Kummer/Heisenberg lane, already killed as a
search route), not the sign alone.

## Friction footer

- Friction: first test version exhausted g=6 polarisation
  (4096² pairs) and backgrounded past 10s; killed it and
  capped exhaustive checks at g≤5 with formulas beyond —
  moonshot cheap tests should pre-price the exhaustive box
  (pairs, not points) before launching.
- Distinctness greps must include `drafts/theories/` and the
  swarm117 moonshot files, not just `theories-h2.md`; the
  "Pfaffian" near-miss (moonshot26) would have been a false
  duplicate claim without reading the hit.
- No Lean/GHA/git/CAS-heavy run; caps frozen; ceilings whole:
  H2 OPEN, span 5/6 at C19, delta_paid=0, closes=0, GRH=1.
