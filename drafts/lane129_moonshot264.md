# Moonshot264 — biquadratic (V4) quartic point trace at C19: KILLED

Verdict: **KILLED** for the searched space (exact test
`drafts/lane129_moonshot264.py`, log
`drafts/lane129_moonshot264.log`, EXIT:0, 133.5s). Not progress:
H2 OPEN, closes=0, delta_paid=0 (t9 only), C19 span 5/6->5/6,
gap phi=c5+c6=1 unfilled, isoUsed=0, kerDimUpper=6, GRH=1.
Head `8d69180`. No commit/push, no local Lean, no Magma, no
shared-file edits; only `drafts/lane129_moonshot264.{py,md,log}`.
(Note: crack33 import banner prints stale isoUsed=1/kerDimUpper=7,
superseded per STATUS; RESULT carries isoUsed=0/kerDimUpper=6.)

## Mechanism

Points on C19: X^2=f(y), f=1+4(y+...+y^37), over biquadratic
fields K=Q(sqrt(d1),sqrt(d2)) for
(d1,d2) in (-3,-1),(-3,2),(-3,5),(-3,149),(-1,2),(2,3),(2,5),(3,5),
with y=a+b*sqrt(d1)+c*sqrt(d2)+e*sqrt(d1*d2), |a|,|b|,|c|,|e|<=32
(142,805,000 grid points). If f(y) is a square in K and y has
degree 4 (at least two of b,c,e nonzero), the Galois trace divisor
is rational with Mumford u=minpoly(y) (degree 4, coefficients up
to ~1e8, far outside deg-4 u-boxes) and v cubic interpolating the
conjugate X-values; phi=c5+c6=1 would be the missing generator.
y in a quadratic subfield is calibration only (trace = twice a
quadratic trace or principal pairs, phi forced 0).

Distinctness: moonshot256=quadratic-field points (deg-2 u),
258=cubic-field points (deg-3 u), 240=v-first over Q(sqrt(d)),
239/241/245=rational v-first, orbit divisors u=Phi_d, u-boxes
deg<=17 small coeffs. Grep 'biquadratic|quartic point|degree-4
point' over drafts/*.md+theories{,2} hit only an unrelated CM
biquadratic identity in repo_scan_B.md; no quartic-point lane.

## Exact test

Sieve (no false negatives): f(y) square in K => N_{K/Q}(f(y))
square in Z => QR-or-0 mod p; residue masks in the ring mod p
for p in {5,7,11,13,17,19,23,29,31,37}, vectorised geometric
series by binary block doubling, cached. 411,788 survivors got
exact integer f(y), exact tower norm, isqrt, and a complete
exact square test in K via the tower Q(sqrt(d1))<K (constructed
sqrts verified by exact squaring). Genuine hits would get
u|v^2-f exact, Slice kernel coords, phi, span recompute; none
occurred. Controls all PASS (assert): planted square recovery +
mutation rejection in (2,3) and (-3,5), tower norm = conjugate
product, synthetic minpoly/interpolation (u=[-8,16,-4,-4,1]),
sieve mask contains y=0 (and mask-vs-exact spot check PASS
before rerun), base span rank 5 annihilator exactly c5+c6,
calibration: a=0 hit in all 8 fields, a=-1 exactly in the four
sqrt(-3) fields, a=1 in (-3,149) — 13 subfield hits total, all
rational-y calibration, zero subfield-irrational, zero genuine.

Pre-registered gate: LIVE iff genuine phi=1 hit + span 6/6;
else KILLED for this height/field space. Outcome: KILLED.
Salvage: quartic biquadratic territory H<=32 over these 8 fields
is now excluded for the missing generator; a future quartic lane
must change field family (e.g. non-Galois quartic / cyclic
Q(zeta_5)), height, or denominator, not rerun this box.

```
RESULT moonshot264 fields=8 H=32 tested=142805000 sieve_survivors=411788 subfield_hits=13 genuine_hits=0 genuine_phi1=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
```

## Friction

- Trouble: first run EXIT:124 at the 590s cap (7/8 fields done,
  genuine=0): the y=0 sieve control recomputed all 80 residue
  masks (457.5s under swarm load) and the survivor sieve then
  recomputed them again; mask construction also used 37 naive
  vectorised ring multiplications.
- Fix applied same lane, same search space/gate/caps: mask cache
  shared by control+sieve, geometric series by binary block
  doubling (~6 ring mults), mask-vs-exact spot check PASS, rerun
  EXIT:0 in 133.5s with identical per-field survivor counts.
- Rule candidate: sieve-mask controls must reuse the production
  mask cache (never a separate recomputation), and residue-mask
  builders should use block doubling for geometric series;
  measure: next mask lane's control phase <10% of runtime.
