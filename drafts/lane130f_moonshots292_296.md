# lane130f — novel ideas 292–296: 292 LIVE_STRONG, 293/294/296 KILLED, 295 LIVE_BLOCKED

**Verdict first: H2 OPEN, closes=0, delta_paid=t9 only,
promotions=0, judgement ~86%/~60% unchanged. C19 span
still 5/6, gap c5+c6=1, no sixth generator.** One real
result: **292 full fake-Selmer intersection at C19 =
{0, d0Coords} exactly** (all 64 coords, primes ≤109
suffice), i.e. modulo GRH kernel identification +
delta_class, every rational point class lies in
{0,D0}+2J(Q) — MW-sieve cosets 64→2. That is not point
determination (2J(Q) ambiguity remains), not rank ≤1
(point classes need not generate J(Q)), and closes
nothing until a consumption sieve on the 2 cosets is
proved/formalised. Exact test
`drafts/lane130f_moonshots292_296.py` EXIT:0, 33s,
log `drafts/lane130f_moonshots292_296.log`. No
commit/Lean/heavy CAS; owned `drafts/lane130f*` only.
Equation x²+x+1=R_{2t}(y); C19 X²=f(y)=1+4y+…+4y³⁷.

## 292 — full fake-Selmer intersection at C19: LIVE_STRONG

New vs 265 (missing coset c4^c5=1 only, killed at p=7):
intersect local-image conditions over **all** 64 kernel
coords c∈F2⁶ (kerDim=kerDimUpper=6, isoUsed=0, GRH=1,
solve121 export). β_j built exactly over Q from
ambientGeneratorCoeffs+kernelBasis (denominators {1,2},
max numerator 16 digits); Λ_p(c)_i = Legendre bit of
Norm_i(β_c) over factors g_i of g=z³⁷f(1/z) mod p
(determinant-of-multiplication norms); μ_p = local point
vectors (finite disks, Weierstrass disk via f′(y0),
infinity s·(deg g_i mod 2)). Pre-registered:
LIVE_STRONG iff survivors={0,d0}, LIVE_PARTIAL iff ≤8.

Survivor count by prime: 64 →48 (p5) →24 (7) →18 (11)
→15 (13) →6 (17) →5 (19) →4 (37) →3 (41) →**2 (109)**,
unchanged through p=199. 44 primes used, 0 skipped
(all separable, β_j units). Survivors exactly
`[0,0,0,0,0,0]` (∞) and `[1,0,1,0,0,0]`=d0Coords
((0,±1), same class mod 2). Drop primes
{5,7,11,13,17,19,37,41,109} suffice — 9 primes to
formalise, not 44.

Verification: Λ₇ columns and μ₇ match 265/lane130_1
exactly; calibration Λ_p(d0)∈μ_p, 0∈μ_p asserted at
every prime; norms recomputed by sympy resultants
(sign-corrected) for all β_j×factors at
p∈{5,7,17,41,109}, exact match; μ disks brute-checked
against points mod p² at p=7,11 (disk sets equal);
mutation flipping one Λ₇ bit breaks d0 calibration.

Ceiling, precisely: c(P) presupposes δ(P)=y−θ lies in
the exported ambient S-unit span with coords c — GRH
ambient completeness (certifyMode=0) + delta_class,
both owed at C19 (delta_paid=0 there). A point whose
true Selmer class lies outside the exported kernel is
not addressed. Buys, if consumption is proved: Stoll/
Coleman MW sieve needs only cosets {0,D0}+2J instead
of 32 known-span cosets, with no sixth generator and
no saturation of Γ needed for the coset restriction.
Next decisive step: sieve those 2 cosets (cond2-style
at auxiliary ℓ, or Coleman disks) + formalise
Λ/μ necessity at the 9 drop primes.

## 293 — cyclotomic-factor Eisenstein norm sieve: KILLED

Idea: R_{2t}(y)=∏_{d|2t,d>1}Φ_d(y), each factor an
Eisenstein norm, so v_p(Φ_d(y)) even for p≡2 mod 3 —
finer than whole-R condition (242 tested only A·B
split). Pre-registered LIVE iff exact mod-p² density
ratio factorwise/whole ≤1/4 for t∈{12,18,19},
p∈{5,11,17,23,29,41}, p∤2t. Result: ratio **exactly
1.0** at t=5,12,18,19 (densities 0.180/0.218/0.331/
0.664 both ways; bad-counts asserted equal per prime).
Structural reason: p∤2t ⇒ ord_p(y) is a single d, so at
most one Φ_d(y) is divisible by p; factorwise v_p=1
⟺ whole v_p(R)=1. No extra sieve bits, ever, from
cyclotomic refinement at p∤2t. KILLED.

## 294 — cyclotomic-u Sym producer at C19: KILLED for gap

Idea: u=Φ_m (φ(m)≤18, m≥3), divisor exists iff
f(ζ_m) is a square in Q(ζ_m); necessary norm gate
N(f(ζ_m))=(-1)^{φ(m)}Res(Φ_m,f19) perfect square.
34 values tested; hits m∈{5,7,14,19,38} (controls:
u=y norm 1 square, u=y−2 norm f(2) nonsquare).
Follow-up gate (added after hits, disclosed):
explicit v with Φ_m | v²−f19 exact-verified for
m=5,7 (v=2y+1; indeed f−v²=4y³(1+…+y³⁴), factors
Φ₅Φ₇Φ₃₅) and m=14 (v=1+2y²+2y⁴); m=19,38:
f mod Φ_m = −3 exactly, Legendre(−3/191)=−1 at split
prime 191 ⇒ no divisor. φ=c4^c5 of the three divisors
via Λ₇ δ-vector (calibrated δ(u=y)=[0,1,1,0]=Λ₇(d0)):
Φ₅ ↦ [0,1,1,0], Φ₇,Φ₁₄ ↦ [0,0,0,0], all φ=0 —
known coset (orbit divisors), no sixth generator.
KILLED as gap producer; family exhausted at φ(m)≤18.

## 295 — Runge on reciprocal model: LIVE_BLOCKED_SINTEGRAL

w²=z·g(z)=z³⁸+4z³⁷+…+4z (z=1/y, w=X/y¹⁹).
Polynomial part P of √(z g(z)) at ∞ computed exactly:
**P∈Z[z]** (all denominators 1, leading 1, constant
3461574), remainder h−P² degree **18<19**, series
squaring verified to s¹⁹. So integral Runge applies
to integral points on the reciprocal model — but our
points are only S-integral there (z=1/y, w=X/y¹⁹,
denominators unbounded with y), so it buys only
y=±1 territory. LIVE gate, blocked consumption;
do not quote as a bound on y. S-integral Runge would
need S controlled independently — none available.

## 296 — theta-characteristic / rational 2-torsion producer: KILLED

Rational theta characteristics / J(Q)[2] correspond to
Galois-invariant even subsets of the 37 Weierstrass
points mod complement. f19 irreducible mod 457
(own Rabin test, separable mod 457) ⇒ Frobenius is a
37-cycle ⇒ transitive ⇒ invariant subsets are only
∅/full ⇒ J(Q)[2]=0, no theta producer. Mutation:
product of 6 linears correctly non-irreducible.
Distinct producer family from 269 (intermediate-field
traces), same transitivity input recomputed in-lane.
KILLED.

```
292 used=44 skipped=[] survivors=[[0,0,0,0,0,0],[1,0,1,0,0,0]] verdict=LIVE_STRONG
293 ratio=1.0 t=5,12,18,19 verdict=KILLED
294 hits=[5,7,14,19,38] phi={5:0,7:0,14:0} verdict=KILLED_GAP
295 P_denoms=[1] rem_deg=18 verdict=LIVE_BLOCKED_SINTEGRAL
296 f19_irred_mod457=True verdict=KILLED
RESULT lane130f 292=LIVE_STRONG survivors=2 293=KILLED 294=KILLED_GAP 295=LIVE_BLOCKED_SINTEGRAL 296=KILLED closes=0 delta_paid=t9_only promotions=0 fails=0 EXIT:0
```

## Friction

- sympy `resultant` sign is (-1)^{deg u·deg f}× the
  norm convention: Res(y,f19)=-1 not f(0)=1; norm
  comparisons must sign-correct by factor/beta degrees
  (bit p=17 check first run). Rule: state norm =
  (-1)^{deg}Res explicitly wherever resultants are used.
- sympy `factor_list(x²-a, extension=RootOf(Φ14))`
  returned irreducible although v=1+2z²+2z⁴ squares to
  a mod Φ14 (exact division proves it). Rule: extension
  factorisation is a lead, never a kill; explicit v +
  exact remainder is the certificate.
- 294 follow-up gate was added after norm hits were
  seen; disclosed in script and above, not pre-registered.
