# lane130e — novel ideas 287–291: 287 partial (92/96), 288/290/291 LIVE-negative, 289 KILLED in box

**Verdict first: closes=0, delta_paid=t9 only, Coleman
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
No slice closed, no generator found. Three territory
eliminations (288, 290, 291) and one partial coset exclusion
at t12 (287: 92/96 missing classes killed, one of three
missing e-types fully excluded). Exact test
`drafts/lane130e_moonshots287_291.py 2000` EXIT:0, 63s,
log banked. No commit/Lean/heavy CAS. Head 58a1236 at brief.
Avoided known-dead Route A / immunity R3 / kappa-Louboutin /
trace producers (290 kills them at more slices) / 265-at-C19
(287 is the t12 gap-2 analogue, not a rerun).

Equation: x²+x+1=R_{2t}(y), y even; slice curve
X²=f_t(y)=1+4(y+…+y^{2t−1}), X=2x+1, genus g=t−1.

## 287 — fake-Selmer local-image sieve at t12: PARTIAL, KILLED_AT_BUDGET as full eliminator

Mechanism: 265 excluded C19's missing coset (32/32 at p=7);
t12 has span 5/7, gap 2, screen e(c)=(c[4],c[3]^c[5])
(crack104h), 96 missing classes in F2^7 (kerDim=7, GRH=1,
isoUsed=0, export `t12_selmer_fast_v3.json`, asserted
basisLeftInv·KB=I, KB·d0Coords=d0, e(d0)=0). Same
Bruin–Stoll local-image machinery as 265 (Lambda_p from
resultant norms of beta_c representatives, mu_p from local
points incl. Weierstrass/infinity disks), D0 calibration
asserted at every used prime, resultant recomputation
independent at p≤7, bit-flip mutation breaks calibration.

Result: p≤200 kills 86/96; extended p≤2000 (299 used,
4 skipped, calib 299/299) kills **92/96**:
e=(1,0) **32/32 fully excluded**, e=(0,1) 30/32,
e=(1,1) 30/32. Extension p≤6000 (779 used, calib 779/779, EXIT:0) kills no more: still 92/96, same survivors. Survivors:
[1,1,0,0,0,1,0], [0,0,1,0,0,1,0], [1,0,0,1,1,0,1],
[1,0,0,0,1,1,1]. So (mod GRH kernel identification) a
rational point on C12 has coords in known span ∪ {these 4
classes} — unlike C19, auxiliary primes alone do not finish
t12 (4 classes survive every aux prime ≤6000, suggesting
they may be genuinely locally-everywhere fake-Selmer classes); remaining routes: bad-prime (p∈S) local
images, prime-power disks, or much larger p. Span stays
5/7; this buys coset restriction, not a generator, not
saturation/Coleman/delta. Labelled partial, not LIVE.

## 288 — Weil-complete local obstruction: LIVE (negative)

267 scanned prime powers p≤43. Completion: for odd
p>4g², Weil gives #C_t(F_p)≥p+1−2g√p>1; infinity is one
F_p-point, so an affine F_p-point exists (even y covers all
residues mod odd p). Scan odd p≤4g², t=3..22: **2252
(t,p) pairs, empty=[]**. p=2: y even, f(0)=1. Hence **no
local obstruction at any prime, any slice t=3..22** — do
not re-run local-obstruction scans. Mutation f+1: 18 empty
pairs at p≤200 (discriminates); independent Horner check
at (19,1297),(12,461),(22,1741) PASS. Ceiling: eliminates
a proof strategy only.

## 289 — rational-point height census (producer): KILLED in box

New rational points would give orbit-divisor producers.
Exact census y=a/b, |a|≤80, 1≤b≤80, gcd=1, t=3..19,
f_t(a/b) a rational square (isqrt on N·b^{2t−1}):
**only y=0** (all t), nontrivial=[]. Mutation f+3:
36 hits (discriminates; first mutation f+1 had 0 hits and
was replaced — see friction). No small-height point
producer; larger height not addressed.

## 290 — Gal(f_t)=S_{2t−1} at t=12,15,17,18: LIVE (negative)

269 proved Gal(f₁₉)=S₃₇. Same Dedekind/Jordan argument at
the other hard slices (prime degree 2t−1; [2,odd,…] type
powers to a transposition; irreducible mod p gives a
(2t−1)-cycle, transitive+prime degree ⇒ primitive;
primitive+transposition ⇒ S). Witnesses, each rechecked by
independent own-code distinct-degree factorisation:
- t=12: p=41 [1,2,7,13], p=17 [23]
- t=15: p=7 [2,3,11,13], p=5 [29]
- t=17: p=7 [1,2,15,15], p=71 [33]
- t=18: p=31 [2,3,3,7,9,11], p=71 [35]

Mutation coeff 4→5 at t=12 also yields witnesses
(p=59 [1,1,1,2,9,9], p=3 [23]), code not tuned.
**All intermediate-field/subfield trace producers are dead
at t=12,15,17,18 as well as C19** — stem fields have no
nontrivial intermediate field. Produces no divisor; span,
saturation, Coleman, delta untouched.

## 291 — quaternion Brauer–Manin generators: LIVE (negative)

For hyperelliptic X²=f(y), standard Br(C)/Br(Q) quaternion
generators are (f_i(y),c) over Q-irreducible factors f_i
of f. Exact factorisation over Q: **f_t irreducible for
all t=3..22**, so the only such generator is
(f,c)=(X²,c)=0. Mutation: reducible degree-23 poly factors
into 2 (discriminates). No Stoll-type quaternion
Brauer–Manin obstruction exists on any slice; do not
staff a Br-Manin arm of that form. (Non-quaternion /
Picard-of-Jacobian Brauer classes not addressed.)

```
287 t12 fake-Selmer pmax=2000 used=299 skipped=4 calib=299/299 missing=96 killed=92 by_e={'(0,1)':[32,30],'(1,0)':[32,32],'(1,1)':[32,30]} verdict=KILLED_AT_BUDGET(partial)
288 tested=2252 empty=[] mutation_f+1_empty=18 horner_check=PASS verdict=LIVE_NEGATIVE_NO_LOCAL_OBSTRUCTION
289 hits=only y=0 (t=3..19) nontrivial=[] mutation_f+3_hits=36 verdict=KILLED_IN_BOX
290 t12/15/17/18 transp+cycle witnesses above ddf_recheck=MATCH mutation_coeff5=PASS verdict=LIVE_NEGATIVE_S
291 irreducible t=3..22 reducible=[] mutation_factors=2 verdict=LIVE_NEGATIVE_NO_QUAT_GENERATOR
RESULT lane130e 287=KILLED_AT_BUDGET 288=LIVE_NEGATIVE_NO_LOCAL_OBSTRUCTION 289=KILLED_IN_BOX 290=LIVE_NEGATIVE_S 291=LIVE_NEGATIVE_NO_QUAT_GENERATOR closes=0 delta_paid=t9_only promotions=0 EXIT:0
```

## Friction

- 289 first mutation f+1 had 0 hits in box (non-discriminating);
  replaced with f+3 (y=1,t=8 gives 64). Rule: pick mutations
  with a planted hit by construction, verify before the full run.
- 290 own-code DDF polygcd crashed on trailing-zero remainder
  (pow(0,-1,p)); strip zeros on entry. Rule: every mod-p poly
  helper normalises (strip + reduce) at entry.
- 287 budget: pre-registered p≤200 killed only 86/96; extension
  to 2000 (92/96) reported as extension, verdict label kept
  KILLED_AT_BUDGET rather than relabelled LIVE-partial in RESULT.
