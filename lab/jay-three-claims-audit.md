# Jay three-claims audit — BGK a≤40, q-adic prime powers, class-group composites

Zero Lean checks. Python/paper only. H1: R_M(a)=b^2+b+1, M odd ≥15
(Runge discharged M≤13), a≥3. Equation (a-1)u^2+(3a+1)=4a^M, u=2b+1.
BGK parameters m2=m0+m1, M=2m0+1, C(k)=2^(k+v2(k!))≤½·4^k (k≥1),
|Q1|≥½a^(2m0) conditional on |δ|≤1/6 (bgk1 skeleton).

## 1. Module E: a≤40 CONFIRMED (with reconstructed all-positive identity)

Jay's unrendered all-positive formula as transcribed (binom(m2+1/2,k),
binom(m1+m2-k,m1)) does not literally verify — binom(m2+1/2,k) is the
P-polynomial coefficient. Correct identity (Pfaff transformation of
Q(-1/a)/binom(m1+m2,m1)=2F1(-m1+1/2,-m2;-(m1+m2);1/a)):

  Q(-1/a) = ((a-1)/a)^(m1-1/2) · Σ_{k=0}^{m1} binom(m1+m2-k, m2)
            · binom(m1+k-3/2, k) · (a-1)^(-k),   all terms positive.

Verified numerically at 40-digit precision. Bound Q/binom(m1+m2,m1) ≤ 1:
binom(m1+m2-k,m2)/binom(m1+m2,m1) = (m1)_fall/(m1+m2)_fall ≤ (m1/(m1+m2))^k,
and Σ_k binom(m1+k-3/2,k)x^k = (1-x)^(-(m1-1/2)) with
x=m1/((m1+m2)(a-1)); product ≤1 iff m0(a-1)≥m1, true. So the
(1+1/a)^m1 loss is indeed killed completely (S≤1, stronger than the
a/(a-1) factor in Jay's transient inequality).

Sharp binomial: binom(m1+m2,m1) ≤ exp(H(λ)m0),
H(λ)=(1+2λ)ln(1+2λ)-λlnλ-(1+λ)ln(1+λ), λ=m1/m0 (mode bound, no Stirling).
KEY: a^(m0-m1) ≤ 2·C(m2)·binom(m1+m2,m1) (uniform factor 2 only, no f).
E_Q(a,λ) = (1-λ)ln a - (1+λ)ln4 - H(λ).
At a=40, λ=0.295: E_Q = +0.0427 ✓ (Jay's number exact).

AM-GM remainder: |δ| ≤ C(m2)/(2a^(m1+1)) · exp(-H(λ)m0) · (a/(a-1))^(m2+1).
E_δ(a,λ) = λln a + H(λ) - (1+λ)ln4 - (1+λ)ln(a/(a-1)).
At a=40, λ=0.295: E_δ = +0.0229 ✓ (Jay's number exact).
Note λ=2/7 gives E_δ(40)=-0.0159 <0: the λ≈0.295 retuning is essential,
not cosmetic. Joint optimum λ≈0.2968 at a=40 gives both ≈+0.030;
asymptotic cutoff of this bound is a≥38 (E≈+0.006), a=37 fails (E≈-0.006).
Jay's a≤40 is conservative by 2.

Integer table rerun (exact C(m2), exact binom, m1∈{⌊0.295m0⌋,⌈0.295m0⌉},
choose per m0): a=40 clears BOTH bounds for every m0=7..4999 checked,
worst chosen margin log-ratio 1.629 at m0=13,m1=4 (Q-ratio 5.10,
δ=0.00120). Transient m0=7,m1=2: Q-ratio 14.20, δ≤0.00358.
M=17 (m0=8,m1=2): threshold exactly a≥19 — a=19: Q-ratio 1.360,
δ≤0.1554<1/6; a=18: Q-ratio 0.983, δ≤0.189. ✓ Jay's claim.
Transient m0=7 Q: a^5>7,208,960 threshold a≥24 ✓; δ via AM-GM with
exact C(9)=2^16: a≥14 (bound 0.136 at a=14, 0.180 at a=13) ✓.
Tail beyond m0=5000: asymptotic margins +0.030/m0 with polynomial
prefactors; a formal tail induction is still owed in Lean (step
m0→m0+20 say), numerics leave enormous room.

Residue: a≥40 excluded ⇒ a≤39. Composite non-prime-power bases in
[6,38]: 18 (6,10,12,14,15,18,20,21,22,24,26,28,30,33,34,35,36,38) ✓.
(39 also composite non-prime-power; excluded already at a≥39 by the
integer table/asymptotics, or carried into §3 where it dies anyway.)

## 2. Zero-axiom q-adic theorem: SOUND as mathematics, gaps are formalization cost

Definitions reconstructed: d=a-1, θ=√(-d(3a+1)), K=Q(θ),
γ_u=(du+θ)/2, γ_1=(d+θ)/2, ᾱ_a=(a+1-θ)/2.
N(γ_u)=da^M, N(γ_1)=da, N(ᾱ_a)=a^2, γ_1^2=-dᾱ_a,
γ_u·γ̄_1=dβ, β=(du+3a+1+(1-u)θ)/4, Tr β=(du+3a+1)/2∈Z, Nβ=a^(M+1),
β∈O_K (monic quadratic). All verified symbolically.

Ideal separation: (γ_1)=𝔤_1𝔞_1 split by rational primes dividing d vs a
(coprime norms); 𝔤_1^2=(d), (ᾱ_a)=𝔞_1^2 by coprime-norm separation from
γ_1^2=-dᾱ_a; 𝔤̄_1=𝔤_1. d-part of (γ_u) is 𝔤_1 via β (norm coprime to d).
Prime-power a=p^e≥3: p splits in K (disc≡1 mod p; p=2⇒4|a, disc≡1 mod8),
γ_u coprime to conjugate at p (p∤du), so a-part is one orientation;
conjugating (u→-u) makes it aligned with γ_1. Hence
(γ_u)=(γ_1ᾱ_a^k), M=2k+1, ratio a unit. Same argument kills the aligned
pattern for every composite a. ✓

Units: extra units only Q(i) (d(3a+1)=square: a=5,65,901,...) and
Q(√-3) (d(3a+1)=3·square: NO solutions — case analysis on gcd(d,3d+4)|4
gives (s-3r)(s+3r)=4 or s^2-9r^2=2 mod3 or =1; Jay's "d1|4" compression
is inaccurate as stated but the conclusion holds).
Q(i) rotation ruled out generally: θ=si, s^2=d(3a+1), rotation forces
Re(γ_1ᾱ_a^k)=±s/2, norm gives (3a+1)(1+c_k^2)=4a^M, but gcd(3a+1,a)=1
forces 3a+1|4, impossible. So a=5 included. ✓ (Jay's parenthetical was
insufficient; this argument closes it.)

c_k := 2·[θ](γ_1ᾱ_a^k) ∈ Z, c_0=c_1=1, c_k≡1 mod d (recurrence
c_{k+2}≡2c_{k+1}-c_k mod d), so c_k=-1 impossible for a≥4.
ε=(d-θ)/2, ε^2=dε-d(d+1), expansion gives
v_q(c_k-1)=v_q(d)+v_q(binom(k,2)) <∞ for k≥2 whenever q|d with
q≥5, or q=3∧9|d, or q=2∧4|d — verified numerically a<60,k<30
(mismatches occur exactly at excluded small q, e.g. a=7,q=2,3).
Such q exists iff d∉{1,2,3,6} iff a∉{2,3,4,7}. a=8 killed at q=7 ✓.

Verdict: prime-power a∉{3,4,7} dead unconditionally (standard axioms
only, as mathematics); BS/BHV leaf droppable except a∈{3,4,7}.
CAVEAT: "~60 lines Lean" is not credible — Mathlib Dedekind ideal
factorization, splitting, unit classification in quadratic fields is a
substantial formalization (hundreds of lines minimum). The mathematics
is elementary; the Lean plumbing is not.

## 3. Class-group composites [6,52]: ALL 28 DEAD (Rules A/B/C)

Script: binary quadratic forms / ideal HNF in O_K (disc from squarefree
kernel of (a-1)(3a+1) — note a=10: K=Q(√-31), disc=-31, not -279;
a=21: disc=-20; a=33: disc=-8). Prime ideal above p|a constructed as
(p,γ_1) (orientation of γ_1). All coprime splits a=AB, t_A=ord_Cl(𝔄^2).
Rule A: t_A even ⇒ t_A∤M odd, dead. Rule B: t_A odd, M=t_A·m,
J=𝔤_1(𝔄·B̄)^(t_A)=(ψ), γ_u=unit·ψ^m/d^((m-1)/2),
theta-coefficient equation (Y/s)·S_m=±d^((m-1)/2) (disc=-m case;
2Y/s if disc=-4m), ψ=X+Yω, S_m Lucas sequence.
NOTE Jay's Rule B as stated omits the d^((m-1)/2) scaling — divisibility
alone does not kill; valuation does (below).

Results (28 composite non-prime-power a∈[6,52]):
- Rule A dead (all splits): 6(t4),12(t4),14(t8),15(t4),20(t4),22(t6),
  30(t16,16,4),34(t10),35(t6),40(t2),42(t14,28,4),46(t12),51(t2),52(t8).
  Jay's a=6 (Cl=Z/8, ord P2=8, t=4) ✓; a=12 (ord P2=16, A=4 ord8, t=4) ✓.
- Rule B dead by prime ℓ|Y, ℓ∤sd: 18(t7,Y=4759),24(t13),26(t5,ℓ=113),
  28(t3,ℓ=5),36(t7),38(t9),39(t11),44(t7),45(t7,ℓ=47),48(t23),
  50(t7,ℓ=17,73).
- a=10 (t=3, ψ coords (-87,-9), Jay's (61-3√-31)/2 up to unit/conjugate
  and 𝔤_1 factor): ψ=3ψ', equation forces |S_m|=3^(m-2) but
  S_m=3^(m-1)S'_m, S'_m≠0 integer. Dead ✓ (valuation, not bare 3|Im).
- a=21 (t=1, ψ=(20,-2)): ψ=2ψ', S'_m odd, v2 mismatch. Dead.
- a=33 (t=1, ψ=(32,4)): equation S'_m=±5·2^((m-1)/2), S' recurrence
  T=16,N=66; mod 17 never satisfied for odd m (period check m mod 32).
  Dead (Rule C).

Survivors: NONE in [6,52]. Combined with §1 (a≥40 out) and §2
(prime powers + aligned pattern dead except {3,4,7}):
H1 residue is exactly a∈{3,4,7}, M odd ≥15.
Remaining work: fixed bases 3,4,7 (elliptic/Skolem/Baker per base),
BGK Lean formalization, q-adic ideal-theory Lean formalization,
class-group certificates in Lean (per-base form composition — finite
checks, but ideal-theory plumbing shared with §2).
