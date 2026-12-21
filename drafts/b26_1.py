#!/usr/bin/env python3
"""
b26_1.py -- extract + test PDF Cluster A (B26-B30) + Foundation Lemma.
Source: ~/workspace/user/files/goormaghtigh_r1h2_B26_B50_alien_math_4_hnlf.pdf
        (22pp, B26-B50; this agent = Cluster A pp.3-6 + Foundation p.2)
Repo:   ~/workspace/goormaghtigh-lean  (NO git / heavy / Lean run)

EXTRACTION (claims as stated)
  Found. u=z^-1, g_t(u)=u^(2t-1)+4u^(2t-2)+...+4, u^(2t-1)(u+3)=4,
         unique p2|(u), f=1, e>=t, v_p2(u)=1 "generic", N(1-uy)=f_t(y).
  B26    2-Selmer orthogonality projector Pi_perp in Hecke algebra of
         GL_{2t-1}, H_B ~ (Z/2)^(B+1), |H_B|=d=2^(B+1), RSSC conjecture
         |Cl(K_t)[2]| << d * D_t^(1/2-delta_t).
  B27    Semidirect Cayley expander over Cl_S(Ktilde) x| S_{2t-1},
         generators {(12),(1..2t-1)} + small primes, Eisenstein-twisted
         Ihara zeta, relation length <= 2 log|Cl_S(Ktilde)|/log(q/(q-eps)).
  B28    (beta,gamma) Eisenstein-repunit C* system, Phi-defect
         D_t(a)=min_y |log N(a)-log R_{2t}(y)|, zero-temp freezing lemma,
         abscissa drops 1 -> 1/(2t-1).
  B29    Cyclotomic-shift pencil h_{t,lam}=4R_{2t}-(3+4lam), amplifier over
         p=1 mod lcm(3,2t), cubic moment => Weyl |L(1/2,chi0)|<<D^(1/6+eps).
  B30    Cyclotomic-defect density: delta_t(p)=#{4R_{2t}=3}-#{R_{2t}=0} in F_p,
         B_t(phi) explicit-formula difference vs L_rep, conjecture average
         delta_t(p)>0, B_t<0 sharpening Odlyzko residue bound.

Repo state used (banked, not re-derived): slack B=(t-3)-kerDimUpper
  t17 B=7 kerDim=5 span(orbit+D0)=3 ; t18 B=4 kerDim=11 span=9 ;
  C19 B=9 kerDim=6 span=4 (D14 incl.).  rd: 149.05/160.17/171.25.
  NOTE B is the BDDF slack bound delta_class<=B, d=2^(B+1)=[L:K_t];
  it is NOT a known-span dimension.  This misidentification recurs below.

Kill criteria (pre-registered): a route is live only if (i) its stated
normalisation matches repo quantities, (ii) its conclusion, if granted,
bounds delta_class<=B / closes a slice at feasible scale, (iii) no step
needs an unproven functor (automorphic induction S_n, Artin holomorphy)
as if known.  delta_paid=0 closes=0 unless a check says otherwise.
"""
import itertools, math
from fractions import Fraction

def Rval(n, y):                      # R_n(y)=1+y+...+y^(n-1), exact int
    return sum(y**k for k in range(n))

def primes_upto(N):
    sieve = bytearray(b"\x01")*(N+1); sieve[0:2] = b"\x00\x00"
    for i in range(2, int(N**0.5)+1):
        if sieve[i]: sieve[i*i::i] = b"\x00"*len(sieve[i*i::i])
    return [i for i in range(N+1) if sieve[i]]

print("== Foundation Lemma ==")
# g_t(u) coeffs low->high: [4,4,...,4,1] (deg 2t-1); (u-1)g = u^2t+3u^(2t-1)-4
for t in (3, 7, 17, 18, 19):
    g = [4]*(2*t-1) + [1]
    prod = [0]*(2*t+1)
    for i, c in enumerate(g):
        prod[i] -= c; prod[i+1] += c
    assert prod == [-4] + [0]*(2*t-2) + [3, 1], (t, prod)
    # N(u) = (-1)^n * g(0), n=2t-1 odd  =>  -4 ;  N(u+3) = -g(-3)
    g_at = lambda x: sum(c*x**i for i, c in enumerate(g))
    Nu, Nu3 = -g_at(0), -g_at(-3)
    assert Nu == -4
    print(f" t={t} (u-1)g_t=u^{2*t}+3u^{2*t-1}-4 OK  N(u)={Nu}  N(u+3)={Nu3}")
# Repo ring anatomy: (2) totally ramified e=2t-1, f=1, v_p2(u)=2 (N(u)=-4,
# v_p(N)=f*v_p(u)=2), v_p2(u+3)=0.  PDF's "v_p2(u)=1 generic" is FALSE here;
# identity itself is exactly repo g (drafts/ring_anatomy_audit.py), not new.
print(" v_p2(u)=2 (not 1), e=2t-1 total ramification: already in tree")

print("== B26 projector / RSSC ==")
# Toy character projector identity: exact, but tautological.
dim = 3
for a in itertools.product([0,1], repeat=dim):
    lam = 1
    for j in range(dim):
        lam *= (1 + (-1)**a[j]) / 2
    assert lam == (1 if a == (0,0,0) else 0)
print(" toy projector eigenvalue identity OK (character orthogonality)")
rows = {17:(7,5,3,149.05), 18:(4,11,9,160.17), 19:(9,6,4,171.25)}  # B,ker,span,rd
for t,(B,ker,span,rd) in rows.items():
    n = 2*t-1; log10D = n*math.log10(rd)
    print(f" t={t} B(slack)={B} kerDim={ker} span={span} gap={ker-span} "
          f"PDF dim H_B=B+1={B+1} |H_B|=2^{B+1}={2**(B+1)} "
          f"log10|D_K|~{log10D:.1f} D^(1/2)~10^{log10D/2:.1f}")
    # dim H_B = B+1 exceeds kerDim at t17 (8>5) and C19 (10>6): H_B cannot be
    # the known divisor span; d=2^(B+1) is [L:K] in BDDF, not |H_B|.
assert rows[17][0]+1 > rows[17][1] and rows[19][0]+1 > rows[19][1]
# Even granting RSSC, RHS ~ d*D^(1/2-delta) is astronomically above the
# needed |Cl[2]| <= 2^(kerDim+B) scale (delta_class<=B).  Plus AI_{K/Q}
# unproven for S_{2t-1} (PDF admits), eigenvalue = trace over conjugates.
print(" RSSC bound useless at D scale; AI unproven; B/d misidentified -> KILL")

print("== B27 semidirect expander ==")
import numpy as np
for n in (4,5,6):
    perms = list(itertools.permutations(range(n)))
    idx = {p:i for i,p in enumerate(perms)}
    def compose(p,q): return tuple(p[q[i]] for i in range(n))
    tau = tuple([1,0]+list(range(2,n)))
    sig = tuple(list(range(1,n))+[0])
    gens = [tau, sig, tuple(np.argsort(sig))]
    A = np.zeros((len(perms),)*2)
    for p in perms:
        for s in gens: A[idx[p], idx[compose(s,p)]] += 1
    ev = np.linalg.eigvalsh(A)
    print(f" S_{n} Cayley{{(12),cycle,cycle^-1}} deg=3 top={ev[-1]:.3f} "
          f"2nd={ev[-2]:.3f} gap={ev[-1]-ev[-2]:.3f} (Theta(n^-2), no uniform gap)")
for t in (17,18,19):
    print(f" t={t} closure degree (2t-1)! = {math.factorial(2*t-1):.3e}; "
          f"relation bound numerator 2log|Cl_S(Ktilde)| unknown/circular")
print(" named generators not expanders (PDF admits Kassabov != these);")
print(" group inflation factorial; bound depends on unknown closure class")
print(" group it is meant to compute -> KILL")

print("== B28 C* Phi-defect ==")
# r_E(N) = #{ideals in Z[omega] of norm N} = sum_{d|N} chi_3(d)
def rE(N):
    s = 0
    for d in range(1, N+1):
        if N % d == 0: s += {0:0, 1:1, 2:-1}[d % 3]
    return s
hits = []
for y in range(2, 30):
    N = Rval(6, y)                      # t=3
    # solution? x^2+x+1=N integer x
    disc = 4*N-3; x = int(math.isqrt(disc))
    sol = (x*x == disc and (x-1) % 2 == 0)
    if rE(N) > 0 and not sol: hits.append((y, N, rE(N)))
print(f" t=3 non-solution y with r_E(R_6(y))>0 (freezing counts them): {hits[:5]}")
assert hits and hits[0][0] == 2 and hits[0][1] == 63 and hits[0][2] == 2
# Freezing lemma itself: DCT, true.  But limit counts ALL ideals of repunit
# norm, not solutions; D_t(a)=0 iff N(a) in {R_2t(y)}, no x-omega form.
# Abscissa: r_E(R)<<R^eps gives convergence beta>1/(2t-1) (upper bound on
# abscissa only); r_E(R)=0 for most y is possible a priori, no lower bound,
# and PDF admits series converges even with infinitely many solutions.
print(" freezing lemma true but counts repunit-norm ideals, not solutions;")
print(" abscissa claim one-sided; finiteness undetectable (PDF admits) -> KILL")

print("== B29 cyclotomic-shift cubic moment ==")
for t in (17,18,19):
    # fibers: lam=-3/4 -> 4R ; lam=-1/4 -> 4R-2 ; f_t(-1)=-3
    assert Rval(2*t,-1) == 0
print(" pencil fibers + point (-1,+-sqrt(-3)) algebra OK")
# Amplifier at chi0: A = sum_{p<=P, p=1 mod 102} #{roots of f_17 mod p}
# (deg-1 prime ideals).  PDF claims |A(chi0)| ~ P (used to divide moment).
# Impossible: A <= 33*pi(P) ~ 33P/logP in general, and restricting to
# p=1 mod 102 (density 1/phi(102)=1/32 of primes) makes it far smaller.
def roots_f(t,p):
    c=0
    for z in range(p):
        Rz = (2*t) % p if z==1 else (pow(z,2*t,p)-1)*pow(z-1,-1,p) % p
        if (4*Rz-3) % p == 0: c+=1
    return c
P=5000; ps=[p for p in primes_upto(P) if p%102==1]
A=sum(roots_f(17,p) for p in ps)
print(f" t17 P={P} primes=1mod102: {len(ps)} A(chi0)={A} A/P={A/P:.4f} "
      f"A/(P/logP)={A/(P/math.log(P)):.3f} avg roots={A/len(ps):.3f}")
# Structural kill regardless: chi = unramified quadratic char of K_t =>
# L(s,chi) degree n=33, conductor |D_K|; Petrow-Young is GL2/Q Dirichlet.
# Weyl D^(1/6) for zeta_K (deg 33) vs convexity D^(1/4): no such theorem;
# and no stated implication from L(1/2,chi0) bound to |Cl[2]|/delta_class.
print(" degree-33 L-function, not GL2; Weyl exponent transplant invalid;")
print(" no L(1/2)->delta_class implication stated -> KILL")

print("== B30 cyclotomic-defect density ==")
for t in (17,18,19):
    divs=[m for m in range(1,2*t+1) if 2*t % m==0]
    deg=sum(len([k for k in range(1,m+1) if math.gcd(k,m)==1]) for m in divs if m>1)-1
    print(f" t={t} deg L_rep={deg} (=2t-2 OK) tau(2t)={len(divs)}")
# Exact coefficient comparison, p not | 2t:
#  rho_std coeff  = #{roots f_t mod p} - 1
#  L_rep coeff    = sum_{m|2t,m>1} ([p=1 mod m]*phi(m) - 1) = gcd(2t,p-1)-tau(2t)
#  delta_t(p)     = roots_f - (gcd(2t,p-1)-1)
#  => coeff diff  = delta_t(p) + tau(2t) - 2   (PDF drops tau-2; t17: +2)
# Average: E[roots_f]=1 (S_n fixed points), E[gcd(34,p-1)]=2*(15/16)+34/16=4
#  => E[delta_17] = 1-3 = -2 < 0.  Conjecture "average delta>0" FALSE sign.
for t in (17,19):
    ps=[p for p in primes_upto(5000) if (2*t)%p!=0 and p>2]
    ds=[]
    for p in ps:
        rf=roots_f(t,p); rr=math.gcd(2*t,p-1)-1
        ds.append(rf-rr)
        # verify coeff identity per prime
        tau=len([m for m in range(1,2*t+1) if 2*t%m==0])
        assert (rf-1)-(math.gcd(2*t,p-1)-tau) == (rf-rr)+tau-2
    print(f" t={t} primes<=5000 avg delta_t(p)={sum(ds)/len(ds):+.3f} "
          f"(predicted E=-(tau-2)={-(len([m for m in range(1,2*t+1) if 2*t%m==0])-2)})")
print(" coefficient identity off by tau(2t)-2; average defect NEGATIVE;")
print(" B_t sign conjecture reversed; GRH+Artin needed anyway -> KILL")

print()
print("RESULT b26_1 foundation_identity=1 foundation_new=0 vp2_u_eq_2_not_1=1 "
      "B26_kill=1 B_d_misidentified=1 rssc_bound_useless=1 "
      "B27_kill=1 named_gens_gap_theta_n-2=1 closure_factorial=1 "
      "B28_kill=1 freezing_counts_nonsolutions=1 "
      "B29_kill=1 deg33_not_GL2=1 "
      "B30_kill=1 coeff_off_tau_minus_2=1 avg_delta_negative=1 "
      "live=none delta_paid=0 closes=0 grh=1")
print("EXIT:0")

# Friction footer: PDF reuses repo letters with new meanings (B = slack, not
# span dim; d = [L:K], not |H_B|; u = repo z) and transplants GL2/Dirichlet
# exponents to degree-33 L-functions.  Rule: every imported breakthrough
# states (B, d, kerDim, span) against banked repo values and the degree /
# conductor of every L-function before any exponent or bound is quoted;
# average-of-defect conjectures get a Chebotarev mean check (B30 sign).
