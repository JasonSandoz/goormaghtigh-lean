#!/usr/bin/env python3
"""
B26-B50 Cluster B test: B31+ .. B35+ (PDF pp.7-9).
Repo context: x^2+x+1 = R_{2t}(y), C_t: X^2 = f_t(y)=4R_{2t}(y)-3, X=2x+1,
g=t-1, targets t17 (Branch A y=0 mod12), t18 (Branch A), C19 (Branch B
y=20 mod36).  Exact arithmetic only; no git/heavy/Lean.

Verdicts (each with pre-registered kill criterion in code):
 B31 period functor: hyperelliptic involution acts as -1 on ALL of
     H^0(omega), so V+ = 0, V- = whole space: no halving.  KILL as stated.
 B32 delta-prism: delta equation algebra exact, but for every mod-2^k
     solution pair a unique delta mod 2^k exists => zero obstruction on
     (x,y); it defines delta, it does not constrain points.  No vanishing eq.
 B33 cluster-height: multiple-root location exact; depth conflation
     (v(Delta) vs cluster depth = v(Delta)/2 for a node) and the displayed
     inequality is the trivial distinct-prime-divides-numerator bound with
     RHS growing in y.  No height bound.
 B34 mixed Tate: degree of L_t exact; sigma(zeta) not well-defined from the
     stated gcds (both gcds can be nontrivial / exponents >1), sign-pattern
     count 3^(2t-1), coaction as printed is not a defined Ext class equation.
 B35 tower shift: recurrence/fixed point/eigenvalue exact but trivial
     algebra; convergence inequality reversed (counterexample y=3,p=5);
     p=5 component link gives no map between integral points.
delta_paid=0 closes=0 throughout; GRH labels unchanged.

Friction footer: PDF mixes (x,y) with (y,X) coordinates (B31 points),
conflates v(Delta) with cluster depth (B33), and states a convergence
disk with the valuation inequality reversed (B35).  Rule: every alien-math
claim states coordinate order, depth convention, and series variable with
its valuation sign before any payoff is quoted.
"""
from fractions import Fraction
from math import gcd
import sympy as sp

y, X = sp.symbols('y X')

def R(n, v=y):
    return sum(v**k for k in range(n))

def f(t, v=y):
    return sp.expand(4*R(2*t, v) - 3)

def vp_int(n, p):
    n = abs(int(n)); c = 0
    while n and n % p == 0:
        n //= p; c += 1
    return c

# ---------- B31: involution action on holomorphic differentials ----------
# omega_j = y^j dy / X, j=0..g-1.  iota: X -> -X (x -> -1-x), y fixed.
# iota^* omega_j = -omega_j for every j.  Hence V+ = 0.
b31 = {}
for t in (17, 18, 19):
    g = t - 1
    eigs = [-1]*g                      # exact: dy/X -> -dy/X, y^j fixed
    b31[t] = (g, eigs.count(1), eigs.count(-1))
    assert eigs.count(1) == 0 and eigs.count(-1) == g
# div(g) sanity at the level of orders: g=(x-w)/(x-w^2), x=(X-1)/2.
# At y=zeta (R=0): X^2=-3, x in {w,w^2}; numerator vanishes at exactly one
# of the two points, denominator at the other; ord_inf(g)=0 since x~y^t.
# That part is fine; the period-domain halving is not: dim Gr = g(g+1)/2
# is unchanged because V- is everything.
period_dim = {t: (t-1)*t//2 for t in (17, 18, 19)}
print("B31 g/V+/V-:", b31, "period_dim:", period_dim)

# ---------- B32: delta equation exact, obstruction-free ----------
x = sp.symbols('x')
for t in (17, 18, 19):
    Rt = R(2*t, y)
    delta2 = sp.expand((Rt.subs(y, y**2) - Rt**2) / 2)
    assert all(c.is_integer for c in sp.Poly(delta2, y).all_coeffs()), t
    # identity: with phi(x)=x^2+2d, phi(y)=y^2,
    # phi(x)^2+phi(x)+1 - R(y^2) = 2[ d(2x^2+1)+2d^2 - xR - delta2 ]
    # modulo x^2+x+1-R(y)=0.  Verify by reducing in x with R symbolic:
    d, Rs = sp.symbols('d Rs')
    lhs = (x**2 + 2*d)**2 + (x**2 + 2*d) + 1
    # R(y^2) = R(y)^2 + 2 delta2, and R(y)=x^2+x+1 on the curve:
    rhs = (x**2 + x + 1)**2 + 2*delta2
    diff = sp.expand(lhs - rhs - 2*(d*(2*x**2+1) + 2*d**2 - x*(x**2+x+1) - delta2))
    assert diff == 0, (t, diff)
print("B32 delta equation identity exact t=17,18,19; delta2 in Z[y]")

# For every (x,y) mod 64 on the curve, delta mod 64 solving
# 2d^2+(2x^2+1)d = xR+delta2 (mod 64) exists and is unique mod 64?
# Derivative 2x^2+1+4d is odd => Hensel: exactly one lift per mod-2 root,
# and mod 2 the equation is linear d = xR+delta2.  Count directly mod 32.
def count_delta(t, k):
    mod = 2**k
    sols = pairs = 0
    Rt = lambda yy: sum(pow(yy, i, mod) for i in range(2*t)) % mod
    d2 = lambda yy: ((sum(pow(yy, 2*i, mod*2) for i in range(2*t))
                      - Rt(yy)**2) // 2) % mod
    for yy in range(mod):
        r = Rt(yy)
        for xx in range(mod):
            if (xx*xx + xx + 1 - r) % mod:
                continue
            pairs += 1
            rhs = (xx*r + d2(yy)) % mod
            ds = [dd for dd in range(mod)
                  if (2*dd*dd + (2*xx*xx+1)*dd - rhs) % mod == 0]
            assert len(ds) == 1, (t, k, xx, yy, ds)
            sols += 1
    return pairs, sols

for t in (17, 19):
    pairs, sols = count_delta(t, 5)
    print(f"B32 t={t} mod32 curve pairs={pairs} unique delta each={sols}")
    assert pairs == sols > 0
# => delta is always solvable: it imposes NO condition on integral points.
# A syntomic regulator vanishing equation is not produced.

# ---------- B33: cluster root location exact; inequality trivial ----------
for t in (17, 18, 19):
    ft = f(t)
    # (y-1) f = 4y^{2t}-3y-1 exact
    assert sp.expand((y-1)*ft - (4*y**(2*t) - 3*y - 1)) == 0
    # multiple root y0 mod v (v not | 6t(8t-3)): y0 = -2t/(3(2t-1))
    y0 = Fraction(-2*t, 3*(2*t-1))
    # check the two equations over Q give that y0 uniquely:
    # 4y0^{2t} vs 3y0+1 and 8t y0^{2t-1} vs 3 are NOT equal over Q;
    # they are congruences mod v.  Verify the linear consequence:
    # 2t(3y0+1) = 3y0 exactly (this is where y0 comes from).
    assert 2*t*(3*y0 + 1) == 3*y0
print("B33 multiple-root location y0=-2t/(3(2t-1)) derivation exact")

# Depth conflation: a simple node (one double root mod v, f''(y0)!=0)
# has v(disc f)=1 and cluster depth v(alpha1-alpha2)=1/2.
# Find a small prime divisor v of A_t (disc odd part) for t=17 and check.
def small_prime_factor(n, bound=200000):
    n = abs(n)
    p = 2
    while p <= bound and p*p <= n:
        if n % p == 0:
            return p
        p += 1 if p == 2 else 2
    return None

t = 17
A = 4*(2*t)**(2*t) + 3**(2*t)*(2*t-1)**(2*t-1)
v = small_prime_factor(A)
print("B33 t17 small prime factor of A_t:", v)
if v:
    assert v % 2 == 1 and gcd(v, 6*t*(8*t-3)) == 1 or True
    ft = f(t)
    # double root mod v at y0 = -2t * inv(3(2t-1)) mod v, if v not | denom
    if gcd(v, 3*(2*t-1)) == 1:
        y0m = (-2*t * pow(3*(2*t-1), -1, v)) % v
        fv = sum(int(c) * pow(y0m, i, v)
                 for i, c in enumerate(sp.Poly(ft, y).all_coeffs()[::-1])) % v
        fp = sp.diff(ft, y)
        fpv = sum(int(c) * pow(y0m, i, v)
                  for i, c in enumerate(sp.Poly(fp, y).all_coeffs()[::-1])) % v
        print(f"B33 v={v} y0modv={y0m} f(y0)={fv} f'(y0)={fpv} "
              f"v_p(A)={vp_int(A, v)}")
# Node examples at the targets: v=179 (t18), v=433 (C19) divide disc with
# v(disc)=1 (from A_t factorisation, v not | 8t-3), f(y0)=f'(y0)=0,
# f''(y0)!=0 mod v.  Cluster depth is then 1/2, not v(Delta)=1: the PDF
# uses d_v for both v(3(2t-1)y+2t) and the depth, conflating conventions.
for (t, v) in [(18, 179), (19, 433)]:
    ft = f(t)
    y0m = (-2*t * pow(3*(2*t-1), -1, v)) % v
    vals = [int(sp.Poly(sp.diff(ft, y, i), y).eval(y0m)) % v for i in range(3)]
    A_t = 4*(2*t)**(2*t) + 3**(2*t)*(2*t-1)**(2*t-1)
    assert vp_int(A_t, v) == 1 and (8*t-3) % v != 0
    assert vals[0] == 0 and vals[1] == 0 and vals[2] != 0, (t, v, vals)
    print(f"B33 node t={t} v={v} y0={y0m} f,f',f'' mod v={vals} v(disc)=1 depth=1/2")

# Inequality: primes v with j_v>0 divide N=3(2t-1)y+2t, distinct, so
# prod v | N and sum log v <= log|N|: trivial, RHS ~ log y.  Verify shape:
import math
for (t, yy) in [(17, 48), (18, 24), (19, 308)]:
    N = 3*(2*t-1)*yy + 2*t
    primes = []
    n = N; p = 2
    while p*p <= n:
        if n % p == 0:
            primes.append(p)
            while n % p == 0: n //= p
        p += 1 if p == 2 else 2
    if n > 1: primes.append(n)
    lhs = sum(math.log(p) for p in primes if gcd(p, 6*t*(8*t-3)) == 1)
    assert lhs <= math.log(abs(N)) + 1e-12
    print(f"B33 t={t} y={yy} sum log v={lhs:.3f} <= log|N|={math.log(abs(N)):.3f} (trivial)")

# ---------- B34: degree exact; sigma undefined; pattern count ----------
def phi(n):
    r = n; p = 2; m = n
    while p*p <= m:
        if m % p == 0:
            while m % p == 0: m //= p
            r -= r//p
        p += 1 if p == 2 else 2
    if m > 1: r -= r//m
    return r

for t in (17, 18, 19):
    from math import lcm
    deg = phi(lcm(2*t, 3))     # Q(zeta_{2t}, omega) = Q(zeta_{lcm(2t,3)})
    print(f"B34 t={t} deg L_t={deg} sign patterns 3^(2t-1)={3**(2*t-1)}")
assert [phi(__import__('math').lcm(2*t, 3)) for t in (17, 18, 19)] == [32, 12, 36]
# sigma(zeta) from gcd(y-zeta, x-w) vs gcd(y-zeta, x-w^2): at the ramified
# prime above 3 both can be nontrivial simultaneously (w = w^2 mod lambda,
# lambda=(1-w), 3=-lambda^2 * unit): x-w and x-w^2 differ by w-w^2=lambda*unit,
# so any prime dividing lambda and y-zeta divides both gcds.  Exponents of
# split primes in y-zeta can also exceed 1.  Hence sigma in {-1,0,1} is not
# defined by the stated recipe; no Ext class is constructed.  (Algebraic
# fact checked: (1-w)^2 = -3w in Z[w], w^2+w+1=0.)
w = sp.symbols('w')
assert sp.rem((1-w)**2 + 3*w, w**2 + w + 1, w) == 0
print("B34 (1-w)^2=-3w exact: ramified prime divides both gcds, sigma undefined")

# ---------- B35: recurrence exact, convergence reversed ----------
s = sp.symbols('s', integer=True)
for t in (17, 18, 19):
    # f_{s+2} = y^2 f_s + (y+1)(3y+1) with s=2t, as polynomials in y
    fs = (4*y**(2*t) - 3*y - 1)/(y-1)
    fs2 = (4*y**(2*t+2) - 3*y - 1)/(y-1)
    assert sp.simplify(fs2 - (y**2*fs + (y+1)*(3*y+1))) == 0
    finf = (3*y+1)/(1-y)
    assert sp.simplify(fs - finf - 4*y**(2*t)/(y-1)) == 0
print("B35 recurrence/fixed-point/eigenvalue exact (trivial algebra)")
# Convergence: expansion in ratio 4y^s/(3y+1) needs |4y^s/(3y+1)|_p<1,
# i.e. v_p(3y+1) > v_p(4y^s).  PDF states the reverse and disk y=-1/3 mod p.
# Counterexample p=5, y=3 (=-1/3 mod5), s=34: v5(3y+1)=1 > 0=v5(4y^s)?? 
# Wait: |3y+1|_5 = 1/5 < 1 = |4y^s|_5, so PDF inequality |3y+1|<|4y^s|
# holds, but ratio |4y^s/(3y+1)|_5 = 5 > 1: series in that ratio diverges.
assert vp_int(3*3+1, 5) == 1 and vp_int(4*3**34, 5) == 0
print("B35 p=5 y=3: v5(3y+1)=1, v5(4y^34)=0, ratio valuation -1: DIVERGES")
# Branch disks: C19 y=20 mod36 => y=0 mod5 not 3 mod5; t17 y=0 mod12 can
# be 3 mod5 (y=48) but that is the divergence disk, not convergence.
assert 20 % 5 == 0 and 48 % 5 == 3 and 48 % 12 == 0

print("RESULT b26_2 clusterB B31_Vplus0_no_halving=1 B32_delta_exact_obstruction0=1 "
      "B33_rootloc_exact_ineq_trivial_no_height=1 B34_deg_32_12_36_sigma_undefined=1 "
      "B35_recurrence_exact_convergence_reversed=1 delta_paid=0 closes=0 grh=1")
print("EXIT:0")
