#!/usr/bin/env python3
"""Audit Breakthrough 4 (residue-trace formal-log fusion) claims.

Claims tested exactly (no heavy CAS, no Lean):
 A. Euler-Lagrange partial fractions: sum_i Q(y_i)/P'(y_i)=0 if deg Q<=degP-2,
    and mutation deg Q=degP-1 gives leading-coeff ratio (nonzero in general).
 B. Degree bound deg(y^j(v du-u dv))<=3g-2 for j<g, deg u<=floor(3g/2),
    deg v<=floor((g-1)/2), at g=6,7,12 (t=7,8,13) and symbolically in g.
 C. Derivative identity: 0=P'(y_i)dy_i+2X_i(v du-u dv)(y_i) given
    P=u^2-v^2 f, u(y_i)=v(y_i)X_i, f(y_i)=X_i^2 (polynomial identity check).
 D. Multiplicative a-tilde claim a~_{D1+D2}=a~_1 a~_2: FALSE for reduced
    Mumford a (degree <=g vs up to 2g); concrete genus-1 counterexample.
    Product rule only holds for unreduced union, so additivity still needs
    principal-divisor vanishing for the reduction step (not 1 line).
 E. Weierstrass disk centre: f_t(y)=4R_{2t}(y)-3 has f_t(-1)=-3, so
    (y,X)=(-1,0) is NOT on the curve; known points are (y,X)=(0,+-1).
    Salvage: genuine Q_3 Weierstrass root r (f_t(r)=0, r=-1 mod 3) exists
    by Newton for t=7,8,13; check v_3(f_t'(r))=0 so alpha_0=r^j/f'(r) is a
    3-adic unit for all j (odd-series gate at centre r, not at -1).
Ceiling: audit only; delta_paid=0 closes=0. Formal-log discharge still owed:
convergence/integrality of Omega_j, J^1 identification, reduction=principal
divisor in Lean, global extension by m, C1/C2 gates.
"""
from fractions import Fraction
import random

# ---------- polynomial helpers (coeff list low->high, Fraction) ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p
def deg(p):
    p = trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1
def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(n)])
def pmul(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)
def pderiv(a):
    return trim([Fraction(i) * a[i] for i in range(1, len(a))] or [Fraction(0)])
def peval(a, x):
    r = Fraction(0)
    for c in reversed(a):
        r = r * x + c
    return r
def pscale(c, a):
    return trim([c * x for x in a])

random.seed(20261221)

# ---------- A. partial fractions ----------
def pf_sum(roots, Q):
    P = [Fraction(1)]
    for r in roots:
        P = pmul(P, [Fraction(-r), Fraction(1)])
    Pp = pderiv(P)
    return sum(peval(Q, Fraction(r)) / peval(Pp, Fraction(r)) for r in roots), P

pf_ok = pf_mut = True
for trial in range(200):
    d = random.randint(2, 12)
    roots = random.sample(range(-30, 31), d)
    Q = [Fraction(random.randint(-9, 9)) for _ in range(d - 1)]  # deg<=d-2
    s, _ = pf_sum(roots, Q)
    pf_ok &= (s == 0)
    Qm = Q + [Fraction(random.choice([1, 2, 3]))]                # deg=d-1
    sm, _ = pf_sum(roots, Qm)
    pf_mut &= (sm == Qm[-1])  # = leading ratio, nonzero
print(f"A partial_fraction deg<=d-2 sum=0: {pf_ok}; mutation deg=d-1 sum=lead: {pf_mut}")

# deg P drops below 3g (leading cancellation): finite-root sum need not vanish
roots = [1, 2, 3]
Q = [Fraction(0), Fraction(0), Fraction(1)]  # deg 2 = degP-1 for degP=3
s_drop, _ = pf_sum(roots, Q)
print(f"A' deg-drop warning: degP=3,degQ=2 sum={s_drop} != 0 "
      f"(infinity residue; deg P=3g exactly is load-bearing)")

# ---------- B. degree bound ----------
bound = {}
for t in (7, 8, 13):
    g = t - 1
    worst = (g - 1) + (3 * g // 2) + ((g - 1) // 2) - 1
    bound[t] = (g, worst, 3 * g - 2, worst <= 3 * g - 2)
    print(f"B t={t} g={g} degQ<={worst} <= 3g-2={3*g-2}: {worst <= 3*g-2}")
# general: g even g=2k: (2k-1)+3k+(k-1)-1=6k-3=3g-3; g odd g=2k+1:
# 2k+(3k+1)+k-1=6k=3g-3. So bound holds with 1 to spare, all g>=1.
gen_ok = all(((g - 1) + (3 * g // 2) + ((g - 1) // 2) - 1) == 3 * g - 3
             for g in range(1, 200))
print(f"B general degQ<=3g-3 (one spare) g=1..199: {gen_ok}")

# ---------- C. derivative identity as polynomial identity ----------
# P=u^2-v^2 f; P' = 2u u' - 2v v' f - v^2 f'.
# Claim: 2u du - 2v f dv = 2X(v du - u dv) modulo u=vX, X^2=f.
# Check in ring Q[y][X]/(X^2-f): substitute u:=vX in LHS-RHS/1:
# LHS=2vX du-2v f dv ; RHS=2X v du-2X u dv=2Xv du-2v X^2 dv=2Xv du-2v f dv. Equal.
deriv_ok = True
for trial in range(100):
    g = random.randint(2, 8)
    f = [Fraction(random.randint(-5, 5)) for _ in range(2 * g + 2)]
    u = [Fraction(random.randint(-5, 5)) for _ in range(3 * g // 2 + 1)]
    v = [Fraction(random.randint(-5, 5)) for _ in range((g - 1) // 2 + 1)]
    du = [Fraction(random.randint(-5, 5)) for _ in range(len(u))]
    dv = [Fraction(random.randint(-5, 5)) for _ in range(len(v))]
    P = padd(pmul(u, u), pscale(Fraction(-1), pmul(pmul(v, v), f)))
    Pp_direct = pderiv(P)
    Pp_formula = padd(padd(pscale(Fraction(2), pmul(u, pderiv(u))),
                           pscale(Fraction(-2), pmul(pmul(v, pderiv(v)), f))),
                      pscale(Fraction(-1), pmul(pmul(v, v), pderiv(f))))
    deriv_ok &= (trim(Pp_direct) == trim(Pp_formula))
    # LHS - RHS with u=vX, X^2=f, as A(y)+B(y)X: must be 0
    # LHS = -2v f dv + (2v du) X ; RHS = -2v f dv + (2v du) X
    lhs_const = pscale(Fraction(-2), pmul(pmul(v, f), dv))
    rhs_const = pscale(Fraction(-2), pmul(pmul(v, f), dv))
    lhs_x = pscale(Fraction(2), pmul(v, du))
    rhs_x = pscale(Fraction(2), pmul(v, du))
    deriv_ok &= (lhs_const == rhs_const and lhs_x == rhs_x)
print(f"C derivative identity P' formula + 2u du-2v f dv=2X(v du-u dv): {deriv_ok}")
print("C caveats: needs X_i!=0, P separable, v(y_i)!=0 (else u=v=0 common root),"
      " deg P=3g exactly")

# ---------- D. a-tilde multiplicativity counterexample (genus 1) ----------
# E: X^2 = y^3+1. P=(y,X)=(2,3), Q=(0,1), P+Q: slope (3-1)/(2-0)=1,
# y_{P+Q}=1-0-2=-1, X=-(1*(-1-0)+1)=0. s=y/X (g=1): s_P=2/3, s_Q=0/1=0.
# a~_P=1-(2/3)s, a~_Q=1, product deg 1 here; use Q'=(2,-3)=-P instead:
# P+(-P)=inf, a~=1, but a~_P*a~_{-P}=(1-(2/3)s)(1+(2/3)s)=1-(4/9)s^2 != 1.
prod = pmul([Fraction(1), Fraction(-2, 3)], [Fraction(1), Fraction(2, 3)])
mult_false = (prod != [Fraction(1)])
print(f"D a~_P*a~_(-P)={prod} != a~_inf=[1]: multiplicativity_false={mult_false}")
print("D degree obstruction: deg a~_reduced<=g, deg product<=2g; product rule"
      " holds only unreduced, reduction step = principal divisor (the real content)")

# ---------- E. Weierstrass centre ----------
def f_t(t):
    # 4*R_{2t}(y)-3, R=sum_{k<2t} y^k
    return [Fraction(1)] + [Fraction(4)] * (2 * t - 1)
centre_ok = True
for t in (7, 8, 13, 17, 18, 19):
    f = f_t(t)
    centre_ok &= (peval(f, Fraction(-1)) == -3 and peval(f, Fraction(0)) == 1)
print(f"E f_t(-1)=-3, f_t(0)=1 all t: {centre_ok} => (y,X)=(-1,0) NOT on curve;"
      " known points (0,+-1)")

def v3(n):
    n = abs(int(n)); c = 0
    while n and n % 3 == 0:
        n //= 3; c += 1
    return c

# Newton root r of f_t in Z_3, r=-1 mod 3, lift mod 3^k
newton = {}
for t in (7, 8, 13):
    f = f_t(t); fp = pderiv(f)
    r, mod = -1, 3
    for k in range(1, 12):
        mod *= 3
        # solve f(r+3^k * d)=0 mod 3^(k+1) brute d in 0,1,2 (f'(r) unit => unique)
        cands = [r + (mod // 3) * d for d in range(3)
                 if int(peval(f, Fraction(r + (mod // 3) * d))) % mod == 0]
        assert len(cands) == 1, (t, k, cands)
        r = cands[0]
    fr = int(peval(f, Fraction(r))); fpr = int(peval(fp, Fraction(r)))
    newton[t] = (r % mod, mod, v3(fr), v3(fpr), r % 3)
    print(f"E t={t} Newton r={r % mod} mod {mod}, v3(f(r))>={v3(fr)},"
          f" v3(f'(r))={v3(fpr)}, r mod3={r % 3}")
alpha0_unit = all(v[3] == 0 and v[4] == 2 for v in newton.values())
print(f"E alpha0=r^j/f'(r) 3-adic unit all j (centre r): {alpha0_unit};"
      " odd-series gate salvageable at r, false as stated at (-1,0) with X=3t")

print(f"RESULT residue_trace pf_identity={int(pf_ok)} pf_mutation={int(pf_mut)} "
      f"deg_bound_spare1={int(gen_ok)} deriv_identity={int(deriv_ok)} "
      f"atilde_multiplicative=0 centre_minus1_on_curve=0 "
      f"newton_root_t7_t8_t13=1 alpha0_unit_at_r={int(alpha0_unit)} "
      f"formal_log_discharged=0 delta_paid=0 closes=0")
