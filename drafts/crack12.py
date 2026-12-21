#!/usr/bin/env python3
"""
crack12 moonshot: cyclotomic-fibre divisor classes over Q(sqrt(-3)).

Curve C_t: X^2 = f_t(y), f_t = 4*R_{2t}(y)-3, R_m(y)=sum_{i<m} y^i,
genus g=t-1.  For d | 2t, d>1, every root y0 of Phi_d satisfies
R_{2t}(y0)=0, hence f_t(y0)=-3.  So the Mumford pair
    D_d = (u=Phi_d(y), v=sqrt(-3))
is a divisor class in J_t(Q(sqrt(-3))) (deg u = phi(d); reduced iff
phi(d) <= g, true for the top factors at prime t: phi(t)=phi(2t)=t-1=g).
Its Galois conjugate is the hyperelliptic involution (v -> -v), so
D_d + conj(D_d) = 0 in J; the class is anti-invariant, i.e. it lives
in the quadratic twist by -3.  Also div(X-sqrt(-3)) gives
sum_{d|2t,d>1} [D_d - phi(d)*inf] = 0 exactly (validated below).

Moonshot hope: if some D_d is torsion of small order, or a small
multiple of the known class D0=[(0,1)-inf], that is new exact
structure (torsion / MW-sieve input over Q(omega), twist descent).
If instead D_d has growing height and no small relation to D0, it is
an independent twist class: rank J(Q(omega)) >= 2, which by itself
pays nothing toward delta_class / Coleman / H2 closure (annihilator
over Q(omega) is smaller, not larger) -- kill as a closure route,
keep only as a recorded twist-rank fact.

Exact Cantor arithmetic over Q(s), s^2=-3, coefficients pairs of
Fractions.  No CAS, no heavy slot.  Ceiling stated up front:
delta_paid=0 closes=0 unless a torsion/relation surprise appears,
and even then consumption (sieve/descent wiring) would be owed.
"""
from fractions import Fraction as Fr
import sys, time

# ---------- field Q(s), s^2=-3 ; element = (a,b) meaning a+b*s ----------
Z = (Fr(0), Fr(0)); ONE = (Fr(1), Fr(0)); S = (Fr(0), Fr(1))
def fadd(x, y): return (x[0]+y[0], x[1]+y[1])
def fsub(x, y): return (x[0]-y[0], x[1]-y[1])
def fneg(x): return (-x[0], -x[1])
def fmul(x, y): return (x[0]*y[0]-3*x[1]*y[1], x[0]*y[1]+x[1]*y[0])
def finv(x):
    d = x[0]*x[0]+3*x[1]*x[1]
    return (x[0]/d, -x[1]/d)
def fdiv(x, y): return fmul(x, finv(y))
def fint(n): return (Fr(n), Fr(0))

# ---------- polynomials over Q(s), coeff list low->high, trimmed ----------
def trim(p):
    p = list(p)
    while p and p[-1] == Z: p.pop()
    return p
def deg(p): return len(p)-1
def padd(p, q):
    n = max(len(p), len(q)); r = [Z]*n
    for i in range(n):
        r[i] = fadd(p[i] if i < len(p) else Z, q[i] if i < len(q) else Z)
    return trim(r)
def pneg(p): return [fneg(c) for c in p]
def psub(p, q): return padd(p, pneg(q))
def pmul(p, q):
    if not p or not q: return []
    r = [Z]*(len(p)+len(q)-1)
    for i, a in enumerate(p):
        if a == Z: continue
        for j, b in enumerate(q):
            if b == Z: continue
            r[i+j] = fadd(r[i+j], fmul(a, b))
    return trim(r)
def pscale(p, c): return trim([fmul(c, a) for a in p])
def pdivmod(p, q):
    assert q, "div by zero poly"
    r = list(p); dq = deg(q); inv_lc = finv(q[-1])
    quo = [Z]*max(0, deg(p)-dq+1)
    while r and deg(r) >= dq:
        k = deg(r)-dq; c = fmul(r[-1], inv_lc)
        quo[k] = c
        sub = [Z]*k + [fmul(c, a) for a in q]
        r = psub(r, sub)
    return trim(quo), trim(r)
def pmod(p, q): return pdivmod(p, q)[1]
def pmonic(p):
    return pscale(p, finv(p[-1])) if p else p
def pgcd_ext(p, q):
    """return (d, a, b) with d = a*p + b*q, d monic (or zero)."""
    old_r, r = p, q
    old_a, a = [ONE], []
    old_b, b = [], [ONE]
    while r:
        quo, rem = pdivmod(old_r, r)
        old_r, r = r, rem
        old_a, a = a, psub(old_a, pmul(quo, a))
        old_b, b = b, psub(old_b, pmul(quo, b))
    if not old_r: return [], [], []
    lc_inv = finv(old_r[-1])
    return pscale(old_r, lc_inv), pscale(old_a, lc_inv), pscale(old_b, lc_inv)

# ---------- Cantor arithmetic on X^2 = f(y), genus g ----------
class Jac:
    def __init__(self, f, g): self.f, self.g = f, g
    def ident(self): return ([ONE], [])
    def is_ident(self, D): return deg(D[0]) == 0
    def neg(self, D): return (D[0], pneg(D[1]))
    def reduce(self, u, v):
        u = pmonic(u); v = pmod(v, u) if deg(u) > 0 else []
        while deg(u) > self.g:
            # u' = (f - v^2)/u  (exact division), make monic
            num = psub(self.f, pmul(v, v))
            u2, rem = pdivmod(num, u)
            assert not rem, "reduction division not exact"
            u = pmonic(u2)
            v = pmod(pneg(v), u) if deg(u) > 0 else []
        if deg(u) == 0: return self.ident()
        return (u, v)
    def add(self, D1, D2):
        u1, v1 = D1; u2, v2 = D2
        if self.is_ident(D1): return D2
        if self.is_ident(D2): return D1
        d1, e1, e2 = pgcd_ext(u1, u2)
        d, c1, c2 = pgcd_ext(d1, padd(v1, v2))
        s1, s2, s3 = pmul(c1, e1), pmul(c1, e2), c2
        u = pdivmod(pmul(u1, u2), pmul(d, d))[0]
        num = padd(padd(pmul(pmul(s1, u1), v2), pmul(pmul(s2, u2), v1)),
                   pmul(s3, padd(pmul(v1, v2), self.f)))
        v = pdivmod(num, d)[0]
        return self.reduce(u, v)
    def mul(self, D, n):
        if n < 0: return self.mul(self.neg(D), -n)
        R = self.ident(); B = D
        while n:
            if n & 1: R = self.add(R, B)
            n >>= 1
            if n: B = self.add(B, B)
        return R
    def eq(self, D1, D2):
        return D1[0] == D2[0] and trim(D1[1]) == trim(D2[1])

def height_bits(D):
    m = 0
    for p in D:
        for a, b in p:
            for x in (a, b):
                m = max(m, x.numerator.bit_length(), x.denominator.bit_length())
    return m

# ---------- curve data ----------
def cyclotomic(d):
    # Phi_d via x^d-1 = prod_{e|d} Phi_e, integer coefficients
    if d == 1: return [fint(-1), ONE]
    num = [Z]*(d+1); num[0] = fint(-1); num[d] = ONE; num = trim(num)
    den = [ONE]
    for e in range(1, d):
        if d % e == 0: den = pmul(den, cyclotomic(e))
    q, r = pdivmod(num, den)
    assert not r
    return q

def curve(t):
    # f = 4*sum_{i<2t} y^i - 3
    f = [fint(4)]*(2*t)
    f[0] = fint(1)  # 4-3
    return Jac(trim(f), t-1)

def D_cyc(J, d):
    u = cyclotomic(d); v = [S]
    # validate v^2 = f (mod u): -3 - f = -4*R, Phi_d | R for d|2t, d>1
    assert not pmod(psub(pmul(v, v), J.f), u), f"D_{d} not on curve"
    return J.reduce(u, v)

def D0(J):
    return J.reduce([Z, ONE], [ONE])  # point (y=0, X=1)

def main():
    t0 = time.time()
    results = {}
    # exact Cantor over Q(s) is coefficient-bound; caps shrink with genus.
    # D_{2t} at t=17,19 omitted from multiples (sum self-test still uses it):
    # D_t is the representative top cyclotomic class.
    for t, dlist, nmax, amax in [(7, [2, 7, 14], 16, 8),
                                 (13, [13, 26], 8, 6),
                                 (19, [19], 8, 6),
                                 (17, [17], 8, 6)]:
        J = curve(t); g = t-1
        d0 = D0(J)
        # self-test 1: D0 not torsion small, height grows
        h_d0 = [height_bits(J.mul(d0, n)) for n in (1, 2, 4, 8)]
        assert not J.is_ident(J.mul(d0, 8))
        # self-test 2: sum_{d|2t,d>1} D_d = 0  (divisor of X-s)
        tot = J.ident()
        for d in range(2, 2*t+1):
            if (2*t) % d == 0:
                tot = J.add(tot, D_cyc(J, d))
        assert J.is_ident(tot), f"t={t} cyclotomic sum != 0"
        print(f"t={t} g={g} selftest sum_Dd=0 ok  height_bits D0 n=1,2,4,8: {h_d0}")
        bD = {b: J.mul(d0, b) for b in range(-amax, amax+1)}
        for d in dlist:
            D = D_cyc(J, d)
            # self-test 3: D + conj(D) = D + (-D) = 0 by construction;
            # nontrivial check: conjugate pair (u,-s) is exactly neg
            assert J.is_ident(J.add(D, (D[0], [fneg(S)])))
            heights = []
            torsion = 0
            P = J.ident(); Ms = {}
            for n in range(1, max(nmax, amax)+1):
                P = J.add(P, D); Ms[n] = P
                if n <= nmax and J.is_ident(P):
                    torsion = n; break
                if n in (1, 2, 4, 8, nmax):
                    heights.append((n, height_bits(P)))
            # relation search a*D + b*D0 = 0, 1<=a<=amax, |b|<=amax
            rel = None
            aD = [Ms[a] for a in range(1, amax+1)] if not torsion else []
            for a in range(1, (amax if not torsion else 0)+1):
                for b in range(-amax, amax+1):
                    # aD + bD0 = 0  iff  aD = -bD0 as reduced Mumford pairs
                    if J.eq(aD[a-1], J.neg(bD[b])):
                        rel = (a, b); break
                if rel: break
            results[(t, d)] = (torsion, rel, heights)
            print(f"  D_{d}: deg_u={deg(D[0])} torsion_order<={nmax}: "
                  f"{torsion or 'none'}  relation aD+bD0 (a<={amax}): {rel}  "
                  f"height_bits(n): {heights}")
    any_torsion = any(v[0] for v in results.values())
    any_rel = any(v[1] for v in results.values())
    print(f"elapsed={time.time()-t0:.1f}s")
    print(f"RESULT crack12 cyclotomic_fibre_classes=1 sum_Dd_zero=1 "
          f"small_torsion={int(any_torsion)} small_relation_to_D0={int(any_rel)} "
          f"independent_twist_class_evidence={int(not any_torsion and not any_rel)} "
          f"delta_paid=0 closes=0 grh=1")
    print("Friction footer: anti-invariant class over Q(omega) is not a "
          "Q-rational MW point; quoting it as rank/sieve input for J(Q) "
          "without twist-descent wiring would be a category error. Rule: "
          "divisor-class moonshots state field of definition, Galois "
          "eigencharacter, and consumption path before pricing.")

if __name__ == "__main__":
    main()
