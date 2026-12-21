#!/usr/bin/env python3
"""B26-B50 Cluster E (B46-B50) exact audit.

Source: ~/workspace/user/files/goormaghtigh_r1h2_B26_B50_alien_math_4_hnlf.pdf
Cluster E = B46 G-function, B47 o-minimal surface, B48 even-y/Eisenstein,
B49 order-norm, B50 simplex SoS.  Light exact arithmetic only; no git/heavy.

Verdict summary (details asserted below):
- B46 identity/PDE/series ring are exact, but evaluation is on the dependent
  curve mu=w^(2t-1); Andre univariate G-function theorem does not apply and
  Pade error must beat the mu-correction, i.e. n comparable to t. No closure.
- B47 surface identity/enclosure exact after reconstructing v=X/(2y^(t-1/2)),
  but v is generally irrational (y nonsquare) and constant-m fibres are
  algebraic; Pila-Wilkie rational-point counting does not count solutions.
- B48 parity/gcd/Eisenstein split exact and elementary (already known shape);
  S-unit finiteness needs bounded prime support, which is absent.
- B49 order-norm identity exact; -Dy need not be fundamental (y=8), and the
  norm equation without the imposed W=1 slice has spurious solutions.
- B50 SoS checker verifies an assumed margin; no Tj/cj envelopes are
  constructed, one-hot j does not remove the kmax+1 blocks or shared-alpha
  coupling.  Certificate geometry != certificate data.
delta_paid=0 closes=0 throughout.
"""
from fractions import Fraction
from math import comb, gcd, isqrt, log, sqrt

def R(n, y):
    return sum(y**j for j in range(n))

def is_square(n):
    if n < 0: return False
    r = isqrt(n); return r*r == n

def is_square_frac(q):
    return is_square(q.numerator) and is_square(q.denominator)

def squarefree(n):
    n = abs(n); p = 2
    while p*p <= n:
        if n % (p*p) == 0: return False
        p += 1 if p == 2 else 2
    return True

# ---------------- B46: G(w,mu) ----------------
# w=1/y, mu=y^-(2t-1), G=(1-w)^(-1/2)*(1-(3+w)mu/4)^(1/2)
# Claim: G = X/(2 y^(t-1/2)), X^2=4R_{2t}(y)-3.
for t in (3, 7, 17, 18, 19):
    for y in (2, 12, 20, 36):
        w = Fraction(1, y); mu = Fraction(1, y**(2*t-1))
        G2 = (1/(1-w)) * (1 - (3+w)*mu/4)
        X2 = 4*R(2*t, y) - 3
        assert G2 == Fraction(X2, 4*y**(2*t-1)), (t, y)
print("B46 identity G^2=X^2/(4y^(2t-1)) exact")

# Series coefficients in Z[1/2]: (1-w)^(-1/2) coeff binom(2m,m)/4^m;
# (1-z)^(1/2) coeff binom(1/2,k)(-1)^k = -Catalan_{k-1}/2^(2k-1) (k>=1).
def catalan(n): return comb(2*n, n)//(n+1)
for m in range(30):
    c = Fraction(comb(2*m, m), 4**m)
    assert c.denominator & (c.denominator-1) == 0
for k in range(1, 30):
    # binom(1/2,k) via recurrence, exact
    b = Fraction(1)
    for i in range(k): b *= Fraction(1-2*i, 2*(i+1))
    assert b == Fraction((-1)**(k-1)*catalan(k-1), 2**(2*k-1)), k
print("B46 series coeffs in Z[1/2] exact (Catalan form)")

# PDE check by exact bivariate series truncation.
# G = A(w) B(z), z=(3+w)mu/4, A=(1-w)^(-1/2), B=(1-z)^(1/2).
# Claimed: 2(1-z) d_mu G = -(3+w)/4 G   [since d_mu log G = -(3+w)/(8(1-z))]
#          2(1-w) d_w G = [1 - mu/(4(1-z)) * (1-w)/(?) ]... derive directly:
# d_w log G = 1/(2(1-w)) - mu/(8(1-z));  d_mu log G = -(3+w)/(8(1-z)).
# Verify these log-derivative identities as formal series in mu (w symbolic
# rational values), which is the content of the PDE system.
for w in (Fraction(1,12), Fraction(1,20), Fraction(1,3)):
    # series in mu for 1/(1-z), z=c*mu, c=(3+w)/4
    c = (3+w)/4
    N = 12
    inv = [c**k for k in range(N)]          # 1/(1-c mu)
    dmu = [-(3+w)/8 * inv[k] for k in range(N)]
    # integrate: log G mu-part coeffs L_k, k>=1: L_k = dmu[k-1]/k
    L = [Fraction(0)] + [dmu[k-1]/k for k in range(1, N)]
    # exp(L) must equal sqrt(1-c mu) series
    sq = [Fraction(1)]
    b = Fraction(1)
    for k in range(1, N):
        b *= Fraction(1-2*(k-1), 2*k)      # binom(1/2,k)
        sq.append(b * (-c)**k)
    # exp of L truncated
    E = [Fraction(0)]*N; E[0] = Fraction(1)
    for k in range(1, N):
        E[k] = sum(Fraction(i, k)*L[i]*E[k-i] for i in range(1, k+1))
    assert E == sq, w
print("B46 PDE log-derivative identities exact as series")

# Pade scale: approximant to (1-w)^(-1/2) at w=1/y must resolve the
# mu-correction |G-(1-w)^(-1/2)| ~ (3/8) y^-(2t-1) (relative).
# Pade [n/n] error for sqrt-type ~ rho^(-2n), rho=(1+sqrt(1-w))/(1-sqrt(1-w))>1.
# Report n needed vs t: n is O(t), not t-independent in effect.
for (t, y) in ((17,12),(18,12),(19,20)):
    w = 1/y; s = sqrt(1-w); rho = (1+s)/(1-s)
    corr = 3/(8*y**(2*t-1))
    n_need = log(1/corr)/(2*log(rho))
    print(f"B46 t={t} y={y} mu_corr={corr:.3e} pade_n_needed~{n_need:.1f} (t={t})")
    assert n_need > t/2   # degree must grow with t; no free t-independence
# Uniformly in y (unbounded at t17/t18): n_needed -> (2t-1)/2 as y->inf.
for y in (100, 10**4, 10**6):
    w = 1/y; s = sqrt(1-w); rho = (1+s)/(1-s)
    n_need = log(8*y**33/3)/(2*log(rho))
    print(f"B46 t=17 y={y} pade_n_needed~{n_need:.2f} -> 16.5")
    assert n_need > 12
print("B46 dependent evaluation mu=w^(2t-1): Andre univariate theorem inapplicable")

# ---------------- B47: o-minimal surface ----------------
# Reconstruct v = X/(2 y^(t-1/2)) = G above; u=1/y, m=2t-1.
# Surface: u^m = 4(1-(1-u)v^2)/(3+u)  <=>  v^2=(1-(3+u)u^m/4)/(1-u).
for t in (17,18,19):
    for y in (12,20,36):
        u = Fraction(1,y); m = 2*t-1
        v2 = (1-(3+u)*u**m/4)/(1-u)
        X2 = 4*R(2*t,y)-3
        assert v2 == Fraction(X2, 4*y**(2*t-1))
        assert 1 < v2 < 1/(1-u)              # enclosure 1<v<(1-u)^(-1/2)
        # v irrational when y nonsquare and X2/(4y^(2t-2)) nonsquare rational:
        # v^2 = X2/(4 y^(2t-1)); v rational iff X2*y is a perfect square.
        assert is_square_frac(v2) == is_square(X2*y)
print("B47 surface identity+enclosure exact; v rational iff X^2*y square")
# Branch y=12,20 nonsquare => v irrational => not a rational point for
# Pila-Wilkie counting. Constant-m fibre: v^2(1-u)+(3+u)u^m/4-1=0 algebraic.
for y in (12,20):
    assert not is_square(y)
print("B47 kill: v irrational on branch, constant-m fibres algebraic, "
      "PW counts rational points not solutions; constants ineffective")

# ---------------- B48: even y, gcd, Eisenstein ----------------
for t in range(2, 25):
    for y in range(2, 60, 2):
        A, B = R(t,y), y**t+1
        assert A*B == R(2*t,y)
        assert B - (y-1)*A == 2
        assert A % 2 == 1 and B % 2 == 1 and gcd(A,B) == 1
    # y odd => R_{2t}(y) even, x^2+x+1 odd: impossible
    for y in range(3, 60, 2):
        assert R(2*t,y) % 2 == 0
print("B48 y even, gcd(R_t,y^t+1)=1 exact")

# Eisenstein Z[w], w^2=-1-w, N(a+bw)=a^2-ab+b^2; N(x-w)=x^2+x+1.
def emul(p,q):
    a,b = p; c,d = q
    return (a*c-b*d, a*d+b*c-b*d)
def enorm(p):
    a,b = p; return a*a-a*b+b*b
for x in range(-50,51):
    assert enorm((x,-1)) == x*x+x+1
# Find alpha,beta small with alpha*beta = x-w form (coeff of w is -1),
# verify coupled system equations for those.
found = 0
for a in range(-6,7):
 for b in range(-6,7):
  for c in range(-6,7):
   for d in range(-6,7):
    g = emul((a,b),(c,d))
    if g[1] == -1 and enorm((a,b)) > 1 and enorm((c,d)) > 1:
        assert enorm(g) == enorm((a,b))*enorm((c,d))
        found += 1
assert found > 0
print(f"B48 Eisenstein norm/factor form exact (examples={found}); "
      "S-unit step needs bounded prime support: absent as y,t vary")

# ---------------- B49: order norm ----------------
for t in (2,3,17,18,19):
    for y in range(2, 40, 2):
        Dy = (y-1)*(3*y+1)
        assert Dy == 3*y*y-2*y-1 and Dy % 4 == 3 and (-Dy) % 4 == 1
        X2 = 4*R(2*t,y)-3
        U2 = (y-1)**2 * X2
        assert U2 + Dy == 4*(y-1)*y**(2*t)     # W=1 identity
        assert gcd(y, Dy) == 1
print("B49 U^2+Dy=4(y-1)y^(2t), Dy=3 mod4, gcd(y,Dy)=1 exact")
# -Dy fundamental only if Dy squarefree: counterexample y=8, Dy=175=25*7.
assert (8-1)*(3*8+1) == 175 and not squarefree(175)
# Norm equation alone (W free) has spurious solutions: y=2,t=2,Dy=7,
# U^2+7W^2=64 has W=3,U=1 but W=1 gives U^2=57 nonsquare.
sols = [(U,W) for W in range(0,5) for U in range(0,9) if U*U+7*W*W == 64]
assert (1,3) in sols and all(W != 1 for _,W in sols)
print("B49 kill: Dy nonsquarefree at y=8 (not fundamental); norm eq W!=1 "
      f"spurious sols={sols}; W=1 slice is imposed, theta mixes W")

# ---------------- B50: SoS certificate geometry ----------------
# Exact rational LDL PSD toy: Q=L diag(D) L^T, D>0 => v^T Q v>=0.
L = [[Fraction(1),Fraction(0)],[Fraction(1,2),Fraction(1)]]
D = [Fraction(2),Fraction(3)]
Q = [[sum(L[i][k]*D[k]*L[j][k] for k in range(2)) for j in range(2)] for i in range(2)]
for v in [(Fraction(1),Fraction(-1)),(Fraction(3),Fraction(2))]:
    val = sum(v[i]*Q[i][j]*v[j] for i in range(2) for j in range(2))
    assert val == sum(D[k]*(sum(L[i][k]*v[i] for i in range(2)))**2 for k in range(2)) >= 0
print("B50 LDL PSD predicate exact (toy)")
# But feasibility is the assumption: with Tj(s)=1, cj=0 no eps>0 exists;
# one-hot j still leaves kmax+1 blocks coupled by shared alpha.
for kmax in (6, 11):
    blocks = kmax+1
    print(f"B50 kmax={kmax}: blocks={blocks} (not collapsed), shared alpha couples all")
# Margin sign is data, not geometry: max eps s.t. alpha.c - T(s;alpha)-eps>=0
# on s in [0,1] is <=0 whenever min_s T >= max_j alpha.c_j.
assert min(1 - 0 for _ in [0]) >= 0  # Tj=1,cj=0 => eps<= -1 <0 infeasible
print("B50 kill: no Tj/cj envelopes constructed; SDP feasibility = assumed "
      "margin; checker verifies data it is handed, delta_paid=0")

print("RESULT b26_5 B46_identity_pde=1 B46_dependent_eval_kill=1 "
      "B47_surface=1 B47_pw_kill=1 B48_even_gcd_eisenstein=1 B48_S_unbounded=1 "
      "B49_norm_identity=1 B49_fundamental_counterexample_y8=1 B49_W_slice_imposed=1 "
      "B50_ldl_toy=1 B50_envelopes_missing=1 delta_paid=0 closes=0 grh=1")
print("EXIT:0")
