# Module E sanity gate — (1+1/a)^m1 factor, G(101) margin

Paper/numeric only, zero Lean checks. Independent recomputation (exact
integer arithmetic, Python) from Round 12 definitions
(round12-pure.md §5, §7; round12-skeptic.md §1.3):

- m1 = ceil(2*m0/7), m2 = m0 + m1, C(k) = 2^(k+v2(k!))
- Q1 upper (repaired termwise): |Q1| <= C(m2) a^m2 binom(m1+m2,m1) S1,
  S1 = sum_k |binom(m1-1/2,k)| a^-k <= (1+1/a)^m1 + 1/64 <= 2(1+1/a)^m1
- KEY: a^(m0-m1) <= 4 binom(m1+m2,m1) C(m2) (1+1/a)^m1
- NUM at threshold A: A^m0 > 4 binom(m1+m2,m1) C(m2) (A+1)^m1

## Asymptotic margin

G(a) = (1-t) ln a - (3+4t) ln 2 - t ln(1+1/a), t = 2/7:

- a=101: G = +0.422090 (without factor +0.424905; factor costs 0.002815)
- a=65:  G = +0.105733 (cost 0.004362)
- a=57:  G = +0.011315; a=56: -0.001416; a=40: -0.243751

Matches Pure/Skeptic to all quoted digits. The (1+1/a)^m1 swap costs
~0.003 nats/m0 at a=101 — 0.7% of the margin. Not a gate risk.

## Transient point M=15, m0=7 (m1=2, m2=9), a=101

Exact NUM: LHS 101^7 = 107213535210701;
RHS 4*binom(11,2)*C(9)*102^2 = 4*55*65536*10404 = 150004039680.
Ratio = 714.74, log margin = 6.572 nats total, +0.9388 nats/m0 —
more than double the asymptotic G(101)=0.422. m0=7 is not a tight
point; the tight small points are m0=5 (ratio 3.43, +0.246/m0) and
m0=8 (ratio 13.37, +0.324/m0), both still positive.

S1 variants at (a,m0)=(101,7), ratio LHS/RHS in a^m0 form:
old unproved S1=1: 1457.9; S1=(1+1/a)^m1: 1429.5;
S1=(1+1/a)^m1+1/64: 1407.9; S1=2(1+1/a)^m1 (KEY as stated): 714.7.
Exact S1 sum = 1.01489 < (1+1/101)^2 = 1.01990. ✓

Even the crudest sufficient constants (binom <= 2^(m1+m2), C < 4^m2)
pass at m0=7, a=101: ratio 4.80, +0.2240 nats/m0.
Delta crude bound at m0=7: ((m2+1)/100)(3/4)^m1 = 0.05625 < 1/6. ✓

## Full failure sets (exact NUM, m0=2..5000)

- A=101: fails only m0 in {2,4} (M=5,9, Runge). ✓
- A=65: fails only m0 in {2,4,5} (M=5,9,11, Runge). ✓

## One discrepancy flagged (not silently fixed)

Pure §7 claims sufficient-bound (binom<=2^N, C<4^m2) failures at
A=101 are m0 in {2,4,5} with base window m0=12..18. Independent
recomputation: sufficient failures are m0 in
{2,3,4,5,6,8,9,11,12,15,18} (max 18; e.g. m0=12 ratio 0.578,
m0=18 ratio 0.879). So exact-C base cases are needed up to m0=18,
not m0=11 — seven extra small integer inequalities, largest
101^18 ~ 1.2e36, still decide/norm_num territory. Step-7 ratio
margin at A=101 is ~107x (101^7/(367*4^9*102^2)), so induction from
base window m0=19..25 is comfortable. Cost impact: negligible
(+~10-20 lines in Module G), no gate impact. At A=65 sufficient
failures run to m0=67, consistent with Skeptic's m0>=68 kick-in.

## Verdict

UNLOCK on Module E numerics: (1+1/a)^m1 swap keeps G(101)=+0.422
asymptotically and +0.939 nats/m0 at the M=15 transient point, with
exact exceptions only at Runge lengths M=5,9. BGK sprint remains
gated on File 2 verdict + bgk1 check 1 per Jay's sequence; Module E
is not a reason to hold.
