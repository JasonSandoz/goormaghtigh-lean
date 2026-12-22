# swarm112 — independent audit of crack30 t17 hit

Scope: light audit only. No git/Lean/GHA/CAS-heavy. crack30.py was NOT
imported; divisibility/separability/rank recomputed with independent
Fraction polynomial arithmetic. Coords recomputed via the existing
`mumford_gap.Slice(17)` infrastructure (that is the definition of the
coords; the Selmer kernel itself was not rederived). The 99M-candidate
search was not re-run: exhaustiveness/screen-soundness rest on the
crack30 run; what is audited here is the hits, coords, span claim,
box membership, counts, and disjointness-by-construction.

## Claims audited (from crack30.py docstring RESULT, EXIT:0, 159.7s)

Box: monic u, deg m=5..12, weight w=5..8 (nonzero lower coeffs),
lower coeffs in {-2,-1,0,1,2}, c0 != 0, at least one |c_i|=2, at
t17 and C19. Hits at t17 (f_17 coeffs [1]+[4]*33, deg 33, genus 16):

1. raising deg8 w6: u=[1,-1,-2,1,2,0,-1,0,1],
   v=[5,-4,-10,10,16,0,-8,-6], coords [1,1,1,1,0], x4=1.
2. raising deg12 w8: u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1],
   v=[-9,-6,-8,6,4,10,4,8,-4,-6,-10,-2], coords [1,0,1,1,1], x4=1.
3. non-raising deg12 w8: u=[2,2,1,1,1,0,-1,-1,0,1,0,0,1],
   v=[1,-2,-4,0,4,4,4,4,4,0,-4,-4], coords [1,1,1,0,1], x4=0.

C19: no hit, span stays 5/6 (not re-run; nothing to recompute).

## Recomputation (all PASS)

Exact divisibility u | v^2 - f_17 over Q, independent remainder code:

- hit1: m=8, w_lower=6, monic, c0=1, max|c|=2, has |2|, deg v=7<8,
  rem=0, gcd(u,u') deg 0 (separable). Mutations v0+1 and u1+1 both
  break divisibility (rem != 0) — check is not vacuous.
- hit2: m=12, w_lower=8, monic, c0=1, max|c|=2, has |2|, deg v=11<12,
  rem=0, separable; both mutations break it.
- hit3: m=12, w_lower=8, monic, c0=2, max|c|=2, has |2|, deg v=11<12,
  rem=0, separable; both mutations break it.

All three are genuine Mumford pairs (deg u <= g=16, deg v < deg u,
u separable, u | v^2-f exactly), i.e. genuine rational divisor
classes, independent of any screen or GRH label.

Box membership / disjointness:

- Each hit is in-box as labelled (deg/weight/coeff bound/c0/|2| all
  verified above).
- Disjointness is by construction and sound: some |c_i|=2 excludes
  the ternary boxes (crack19/21/22); w>=5 excludes crack20 (w<=4);
  deg<=12 excludes crack23/25/27 (deg>=13). No overlap possible.
- Counts recomputed from closed form sum C(m-1,w-1)(4^w-2^w):
  per slice 49,699,584; both slices 99,399,168; C19 w8 cell
  32,313,600 — all match crack30's stated pricing/tested totals.

Coords and span raise (Slice(17): kerDim=5, isoUsed=2,
kerDimUpper=7 — labels confirmed from export):

- crack21 base extra re-verified exact (u | v^2-f_17, rem=0) and
  coords recomputed [1,1,0,0,1] as claimed.
- Base kernel coords (D0 + orbit + crack21):
  [[1,0,1,0,0],[1,0,0,0,0],[1,1,0,0,0],[1,0,1,0,0],[1,1,1,0,0],
  [1,1,0,0,1]] — note D0 duplicates an orbit row; rank still 4/5 in
  both kernel and local coords (independent F2 rank), all x4=0.
  So span={x4=0} claim holds.
- Hit coords recomputed via beta_of_u/coords_of_beta match claimed
  exactly for all three hits.
- Rank base+hit = 5/5 (kernel and local agree) for EACH raising hit
  alone; rank stays 4 for the non-raising hit. So span 4/5 -> 5/5
  is real within the computed kernel, with two independent raising
  generators (redundancy is a plus for later saturation/iso work).

## Caveats (unchanged from crack30, restated so the hit is not over-quoted)

- Span=5/5 is inside the computed GRH-conditional ambient kernel
  (kerDim=5) with isoUsed=2, kerDimUpper=7: iso discharge still owed
  before any cond2 row is quotable; sigma/pi2 recomputation with the
  new generator, saturation, Coleman true-annihilator, delta_class
  all still owed. delta_paid=0, closes=0.
- Coords depend on Slice/beta_of_u infrastructure; this audit
  verifies consistency (kernel vs local rank, gap functional) but
  does not rederive the Selmer kernel or beta map from scratch.
- Search completeness (no other hits; C19 kill) not re-run here.

## Verdict

crack30 t17 hit CONFIRMED as stated: two exact, separable,
in-box raising Mumford pairs with x4=1, each alone raising the
known span 4/5 -> 5/5 in the computed kernel; non-raising hit and
counts/disjointness also check out. No discrepancy found.

RESULT swarm112_crack30_audit hits_exact=3/3 separable=3/3 mutations_break=6/6 coords_match=3/3 base_rank=4/5 span_raise_each=5/5 nonraising_rank=4 counts_match=1 disjoint_by_construction=1 discrepancies=0 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: audit was cheap (~3s) because crack30 recorded full
u+v+coords for every hit including non-raising — keep that mandatory
in moonshot RESULTs; it made independent verification a single
script with no search re-run. One cosmetic find: base list contains
a duplicated row (D0 = an orbit coord row) — harmless for rank, but
base_coords printouts should dedupe or label rows to avoid readers
miscounting generators.
