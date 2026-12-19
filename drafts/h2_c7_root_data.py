#!/usr/bin/env python3
"""Exact 2-adic root/trace data for C7 root-data chunk (wave4 4/8).

Provenance only (NOT a Lean proof).  Parses a63/b63 from
h2_c7_coleman_cert.lean.txt, forms Aint (denominator-cleared a63),
and verifies in exact rational / integer-mod-2^k arithmetic:
  * Hensel data v2(F(2380))=15, v2(F'(2380))=1;
    v2(F(1474))=13, v2(F'(1474))=1;  v2(Grec(3476))=14,
    v2(Grec'(3476))=2  (Grec = reciprocal polynomial);
  * Hensel lifts alpha1, alpha2, gamma mod 2^40 (Newton);
  * t_lin = (1/2) sum_i b_{5-i} gamma^{2+i}  ( = b(beta)/(2 beta^7),
    beta = 1/gamma): v2 = 1, t_lin mod 512 = 202;
  * cubic factor in gamma variable: monic z^3+u2 z^2+u1 z+u0 with
    u2 = g5+s1, u1 = g4+s1*u2-s2, u0 = g3+s1*u1-s2*u2+s3
    (g_i = c_{6-i}/c0, s_i elementary symmetric of
    1/alpha1, 1/alpha2, gamma), valuations (u0,u1,u2) = (2,2,5),
    residues mod 4096, and the alternative formulas
    u0 = -g0/s3, u1 = (s2*u0-g1)/s3 (residual coefficients);
  * coordinate algebra (1,gamma,gamma^2), t_cub coords,
    tau_e = Tr(t_cub^e) for e <= 21: residues/valuations and
    decay ErrGe(floor(e/3)-1) for odd e;
  * small approximations used in the Lean chunk:
    b'_k (ErrGe 10), g'_0 (ErrGe 12), g'_1, g'_5 (ErrGe 10),
    u_big = (3228,1668,672), u' = (28,4,32) (ErrGe 7),
    A = (-14,-48,13/2) (CoordGe 6 approx to t_cub),
    B2 = (4,1,1), B3 = (2,2,2) (approx to t_cub^2, t_cub^3 in
    u'-algebra), and the finite tau'_e residues mod 16.
Cross-check with PARI factorpadic (cubic factor) if cypari2 present.
Run: ~/workspace/tools/pari-venv/bin/python h2_c7_root_data.py
"""
import re
from fractions import Fraction
from math import lcm

src = open("h2_c7_coleman_cert.lean.txt").read()

def coeffs(name, n):
    blk = src.split(f"def {name}")[1].split("\n\n")[0]
    fr = re.findall(r"\((-?\d+) / (\d+) : ℚ\)", blk)
    assert len(fr) >= n
    return [Fraction(int(a), int(b)) for a, b in fr[:n]]

a63, b63 = coeffs("a63", 7), coeffs("b63", 6)
Dden = 1
for c in a63:
    Dden = lcm(Dden, c.denominator)
C = [int(c * Dden) for c in a63]          # Aint coefficients c0..c6
G = list(reversed(C))                     # Grec coefficients

def v2(x):
    x = Fraction(x)
    if x == 0:
        return 999
    n, d, v = abs(x.numerator), x.denominator, 0
    while n % 2 == 0:
        n //= 2; v += 1
    while d % 2 == 0:
        d //= 2; v -= 1
    return v

def ev(cs, x):
    return sum(c * x**i for i, c in enumerate(cs))

def dev(cs, x):
    return sum(i * c * x**(i - 1) for i, c in enumerate(cs) if i)

def modk(x, k):
    """x mod 2^k for v2(x) >= 0, as integer in [0, 2^k)."""
    x = Fraction(x); v = v2(x)
    assert v >= 0
    if v >= k:
        return 0
    y = x / Fraction(2)**v
    return (y.numerator * pow(y.denominator, -1, 1 << (k - v)) % (1 << (k - v))) * (1 << v) % (1 << k)

print("v2(C) =", [v2(c) for c in C], " v2(b63) =", [v2(b) for b in b63])
for name, cs, a in [("F,2380", C, 2380), ("F,1474", C, 1474), ("Grec,3476", G, 3476)]:
    print(f"{name}: v2(F(a))={v2(ev(cs,a))} v2(F'(a))={v2(dev(cs,a))} "
          f"F(a) mod 2^16={ev(cs,a)%65536} F'(a) mod 16={dev(cs,a)%16}")

def hensel(cs, a, K=40):
    e = v2(dev(cs, a)); cur = a; k = v2(ev(cs, a)) - e
    while k < K:
        Fv, Dv = ev(cs, cur), dev(cs, cur)
        w = Dv // (1 << e) if Dv >= 0 else -((-Dv) >> e)
        delta = (Fv // (1 << e)) * pow(w, -1, 1 << (2 * k)) % (1 << (2 * k))
        cur = (cur - delta) % (1 << (2 * k)); k = 2 * k
    return cur % (1 << K)

al1, al2, gam = hensel(C, 2380), hensel(C, 1474), hensel(G, 3476)
print("alpha1 mod 4096 =", al1 % 4096, " alpha2 mod 4096 =", al2 % 4096,
      " gamma mod 4096 =", gam % 4096)
print("alpha1 mod 2^20 =", al1 % (1 << 20), " alpha2 mod 2^20 =", al2 % (1 << 20),
      " gamma mod 2^20 =", gam % (1 << 20))

Tlin = sum(b63[5 - i] * Fraction(gam)**(2 + i) for i in range(6)) / 2
print("t_lin v2 =", v2(Tlin), " t_lin mod 512 =", modk(Tlin, 9),
      " t_lin mod 4096 =", modk(Tlin, 12))

g = [Fraction(C[6 - i], C[0]) for i in range(6)]   # Grec monic coeffs g0..g5
r1, r2, r3 = Fraction(1, al1), Fraction(1, al2), Fraction(gam)
s1 = r1 + r2 + r3; s2 = r1*r2 + r1*r3 + r2*r3; s3 = r1*r2*r3
u2 = g[5] + s1; u1 = g[4] + s1*u2 - s2; u0 = g[3] + s1*u1 - s2*u2 + s3
print("g v2 =", [v2(x) for x in g], " s v2 =", [v2(x) for x in (s1, s2, s3)])
print("u0,u1,u2 v2 =", [v2(x) for x in (u0, u1, u2)],
      " mod 4096 =", [modk(x, 12) for x in (u0, u1, u2)])
print("alt formulas: v2(u0+g0/s3) =", v2(u0 + g[0]/s3),
      " v2(u1-(s2*u0-g1)/s3) =", v2(u1 - (s2*u0 - g[1])/s3),
      " (approx-root error only; exact for exact roots)")

def mul(x, y, U):
    u0, u1, u2 = U
    return (x[0]*y[0] - u0*(x[1]*y[2] + x[2]*y[1]) + u0*u2*x[2]*y[2],
            x[0]*y[1] + x[1]*y[0] - u1*(x[1]*y[2] + x[2]*y[1]) + (u1*u2 - u0)*x[2]*y[2],
            x[0]*y[2] + x[1]*y[1] + x[2]*y[0] - u2*(x[1]*y[2] + x[2]*y[1]) + (u2*u2 - u1)*x[2]*y[2])

def pw(x, e, U):
    r = (Fraction(1), Fraction(0), Fraction(0))
    for _ in range(e):
        r = mul(r, x, U)
    return r

def trace(x, U):
    return 3*x[0] - U[2]*x[1] + (U[2]**2 - 2*U[1])*x[2]

def tcub(U, bb):
    tc = [Fraction(0)]*3
    for i in range(6):
        p = pw((Fraction(0), Fraction(1), Fraction(0)), 2 + i, U)
        for j in range(3):
            tc[j] += bb[5 - i] * p[j] / 2
    return tuple(tc)

U = (u0, u1, u2); tc = tcub(U, b63)
print("t_cub coord v2 =", [v2(x) for x in tc])
for e in range(1, 22):
    p = pw(tc, e, U); tr = trace(p, U)
    print(f"e={e}: coord v2={[v2(x) for x in p]} tau v2={v2(tr)} "
          f"tau mod 16={modk(tr,4) if v2(tr)>=0 else '-'} decay_bound={e//3-1 if e%2 else '-'}")

def approx(x, K):
    s = max(0, -v2(x)); y = x * (2**s)
    return Fraction(modk(y, K + s), 2**s)

bp = [approx(b, 10) for b in b63]
gp0, gp1, gp5 = approx(g[0], 12), approx(g[1], 10), approx(g[5], 10)
print("b' =", [str(x) for x in bp], " err v2 =", [v2(b63[k]-bp[k]) for k in range(6)])
print("g0' =", gp0, "err", v2(g[0]-gp0), " g1' =", gp1, "err", v2(g[1]-gp1),
      " g5' =", gp5, "err", v2(g[5]-gp5))
ubig = (Fraction(3228), Fraction(1668), Fraction(672))
up = (Fraction(28), Fraction(4), Fraction(32))
print("u-ubig err v2 =", [v2(U[i]-ubig[i]) for i in range(3)],
      " u-u' err v2 =", [v2(U[i]-up[i]) for i in range(3)])
Abig = tcub(ubig, bp); A = (Fraction(-14), Fraction(-48), Fraction(13, 2))
print("A_big err vs t_cub v2 =", [v2(Abig[j]-tc[j]) for j in range(3)],
      " A_big-A v2 =", [v2(Abig[j]-A[j]) for j in range(3)],
      " t_cub-A v2 =", [v2(tc[j]-A[j]) for j in range(3)])
A2, A3 = pw(A, 2, up), pw(A, 3, up)
B2, B3 = (Fraction(4), Fraction(1), Fraction(1)), (Fraction(2),)*3
print("A2 (u'-alg) =", A2, " A3 =", A3)
print("t_cub^2-B2 coord err v2 =", [v2(pw(tc,2,U)[j]-B2[j]) for j in range(3)],
      " t_cub^3-B3 =", [v2(pw(tc,3,U)[j]-B3[j]) for j in range(3)])
for e in (1, 3, 5, 7, 9, 11, 13):
    a, r = divmod(e, 3)
    Z = mul(pw(B3, a, up), pw(A, r, up) if r == 1 else (B2 if r == 2 else (Fraction(1),)*1 + (Fraction(0),)*2), up)
    tr = trace(Z, up)
    print(f"finite tau' e={e} (a={a},r={r}): tau' mod 16 = {modk(tr,4)}")
Tlinp = sum(bp[5-i] * Fraction(3476)**(2+i) for i in range(6)) / 2
print("t_lin' (b',3476) mod 16 =", modk(Tlinp, 4), " v2(t_lin'-10) =", v2(Tlinp-10))

try:
    from cypari2 import Pari
    pari = Pari(); pari("allocatemem(536870912)")
    pol = "+".join(f"({x})*x^{i}" for i, x in enumerate(C))
    pari(f"Ffac=factorpadic({pol},2,60)")
    cub = [pari(f"polcoeff(Ffac[4,1],{i})") for i in range(4)]
    print("PARI cubic factor coeff valuations (low->high):",
          [int(pari.valuation(c, 2)) for c in cub])
    print("PARI roots mod 4096: beta^-1 gamma =",
          int(pari.lift(1/pari("-polcoeff(Ffac[1,1],0)/polcoeff(Ffac[1,1],1)") + pari("O(2^12)"))),
          " alpha1 =", int(pari.lift(pari("-polcoeff(Ffac[2,1],0)/polcoeff(Ffac[2,1],1)") + pari("O(2^12)"))),
          " alpha2 =", int(pari.lift(pari("-polcoeff(Ffac[3,1],0)/polcoeff(Ffac[3,1],1)") + pari("O(2^12)"))))
except Exception as ex:
    print("PARI cross-check skipped:", ex)
print("DONE")
