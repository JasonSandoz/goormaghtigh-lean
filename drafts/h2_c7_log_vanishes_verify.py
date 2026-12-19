#!/usr/bin/env python3
"""Finite mod-16 (and mod-256) data for C7 log shrink + tsum certificate.

Provenance only (NOT a Lean proof): recomputes, via PARI factorpadic
exactly as drafts/h2_c7_saturation.py section D (sign=+1, N=60),
the three components Taff/TinfLin/TinfCub of 63*L_j for j=0,4,5,
their residues mod 16 and mod 256, at truncations 80/120/160
(stability = tail valuation >> 8 at these truncations).
a63/b63 parsed from h2_c7_coleman_cert.lean.txt (copied there from
saturation.out section D).  Run:
  ~/workspace/tools/pari-venv/bin/python h2_c7_log_vanishes_verify.py
"""
import re
from fractions import Fraction
from math import lcm
from cypari2 import Pari
pari = Pari()
pari("allocatemem(536870912)")

src = open("h2_c7_coleman_cert.lean.txt").read()
def coeffs(name, n):
    blk = src.split(f"def {name}")[1].split("\n\n")[0]
    fr = re.findall(r"\((-?\d+) / (\d+) : ℚ\)", blk)
    assert len(fr) >= n, (name, len(fr))
    return [Fraction(int(a), int(b)) for a, b in fr[:n]]
a63, b63 = coeffs("a63", 7), coeffs("b63", 6)
assert a63[6] == 1

N, prec = 60, 300
Dden = 1
for c in a63: Dden = lcm(Dden, c.denominator)
aint = [c * Dden for c in a63]
pol = "+".join(f"({x})*x^{i}" for i, x in enumerate(aint))
pari(f"Ffac=factorpadic({pol},2,{N})")
def root(i): return pari(f"-polcoeff(Ffac[{i},1],0)/polcoeff(Ffac[{i},1],1)")
beta, aff = root(1), [root(2), root(3)]
cub = [pari(f"polcoeff(Ffac[4,1],{i})") for i in range(4)]
O = pari(f"O(2^{prec})")
def pad(x): return pari(f"({x.numerator}/{x.denominator})") + O
bpad = [pad(x) for x in b63]
M = 200
def sqrtser(A):
    r = [pari(0)] * (M + 1); r[0] = pari(1) + O
    for n in range(1, M + 1):
        r[n] = (A[n] - sum(r[k] * r[n - k] for k in range(1, n))) / 2
    return r
def invser(A):
    r = [pari(0)] * (M + 1); r[0] = 1 / A[0]
    for n in range(1, M + 1):
        r[n] = -sum(A[k] * r[n - k] for k in range(1, n + 1)) / A[0]
    return r
Aaff = [pad(1)] + [pad(4) if i <= 13 else pad(0) for i in range(1, M + 1)]
H = sqrtser(Aaff); Hinv = invser(H)
signs = []
for al in aff:
    bv = sum(bpad[k] * al ** k for k in range(6))
    hv = sum(H[k] * al ** k for k in range(161))
    signs.append(1 if int(pari.valuation(bv / hv - 1, 2)) > 2 else -1)
pari("default(seriesprecision,260)")
pari("Qs(s)=1+s^2+s^4+s^6+s^8+s^10+s^12+s^14+s^16+s^18+s^20+s^22+s^24+s^26/4")
pari("ts=s*sqrt(Qs(s)+O(s^260))"); pari("st=serreverse(ts); uu=st^2")
pari("dQ=1+2*uu+3*uu^2+4*uu^3+5*uu^4+6*uu^5+7*uu^6+8*uu^7+9*uu^8+10*uu^9+11*uu^10+12*uu^11+13*uu^12+7*uu^13/2")
intcoeff = {}
for j in (0, 4, 5):
    pari(f"W{j}=-uu^{5-j}/dQ")
    intcoeff[j] = [pari(f"polcoeff(W{j},{n})") + pari("O(2^200)") for n in range(201)]
# exact rational W coefficients (low terms) via PARI over Q
def val0(x): return int(pari.valuation(x, 2))
def modk0(x, k): return int(pari.lift(x + pari(f"O(2^{k})")))
print("W coeffs mod256 (n=0..14, odd=0):")
for j in (0, 4, 5):
    print(f"  j={j}:", [modk0(intcoeff[j][n],8) if val0(intcoeff[j][n])<8 else 0 for n in range(15)])
print("h coeffs mod256:", [modk0(Hinv[n],8) for n in range(10)])
c0, c1, c2, c3 = cub
def cmul(X, Y):
    r = [pari(0)] * 5
    for i in range(3):
        for k in range(3): r[i + k] = r[i + k] + X[i] * Y[k]
    for k in (4, 3):
        coef = r[k]
        r[k - 3] -= coef * c0 / c3; r[k - 2] -= coef * c1 / c3; r[k - 1] -= coef * c2 / c3
    return r[:3]
def cadd(X, Y): return [X[i] + Y[i] for i in range(3)]
def cinv(X):
    cols = [cmul(X, [pari(1) + O if k == i else pari(0) for k in range(3)]) for i in range(3)]
    A = [[cols[j][i] for j in range(3)] for i in range(3)]
    det = (A[0][0]*(A[1][1]*A[2][2]-A[1][2]*A[2][1])
           - A[0][1]*(A[1][0]*A[2][2]-A[1][2]*A[2][0])
           + A[0][2]*(A[1][0]*A[2][1]-A[1][1]*A[2][0]))
    cof = [A[1][1]*A[2][2]-A[1][2]*A[2][1],
           -(A[1][0]*A[2][2]-A[1][2]*A[2][0]),
           A[1][0]*A[2][1]-A[1][1]*A[2][0]]
    return [c / det for c in cof]
def ctrace(X): return 3*X[0] + (-c2/c3)*X[1] + ((c2/c3)**2 - 2*c1/c3)*X[2]
beta_el = [pari(0), pari(1) + O, pari(0)]
b_el, bp = [pari(0)]*3, [pari(1)+O, pari(0), pari(0)]
for k in range(6):
    b_el = cadd(b_el, [bpad[k]*bp[i] for i in range(3)]); bp = cmul(bp, beta_el)
beta7 = [pari(1)+O, pari(0), pari(0)]
for _ in range(7): beta7 = cmul(beta7, beta_el)
t_cub = cmul(b_el, cinv([2*x for x in beta7]))
t_lin = sum(bpad[k]*beta**k for k in range(6)) / (2*beta**7)
def val(x): return int(pari.valuation(x, 2))
def modk(x, k): return int(pari.lift(x + pari(f"O(2^{k})")))
print(f"roots: aff vals={[val(a) for a in aff]} signs={signs} beta val={val(beta)}")
print(f"aff mod4096={[modk(a,12) for a in aff]} 4*beta mod4096={modk(4*beta,12)} "
      f"gamma=1/beta mod4096={modk(1/beta,12)}")
print(f"t_lin val={val(t_lin)} t_lin/2 mod256={modk(t_lin/2,8)}")
print(f"cub coeff vals={[val(c) for c in cub]}")
print(f"Tr(1)={ctrace([pari(1)+O,pari(0),pari(0)])} "
      f"Tr(beta) val={val(ctrace(beta_el))} Tr(beta^2) val={val(ctrace(cmul(beta_el,beta_el)))}")
tp = [pari(1)+O, pari(0), pari(0)]
for e in range(1, 7):
    tp = cmul(tp, t_cub)
    print(f"t_cub^{e} coord vals={[val(x) for x in tp]} Tr val={val(ctrace(tp))} Tr mod16={modk(ctrace(tp),4)}")
for trunc in (80, 120, 160):
    print(f"-- trunc={trunc}")
    for j in (0, 4, 5):
        Taff = sum(signs[i]*sum(Hinv[n]*aff[i]**(n+j+1)/(n+j+1)
                                for n in range(trunc+1)) for i in range(2))
        Tlin = sum(intcoeff[j][n]*t_lin**(n+1)/(n+1) for n in range(trunc+1))
        acc, tp = [pari(0)]*3, t_cub
        for n in range(trunc+1):
            if intcoeff[j][n] != 0:
                coef = intcoeff[j][n]/(n+1)
                acc = cadd(acc, [coef*tp[i] for i in range(3)])
            tp = cmul(tp, t_cub)
        Tcub = ctrace(acc); T = Taff + Tlin + Tcub; L = T/63
        print(f"j={j}: vals aff/lin/cub/T/L = {val(Taff)}/{val(Tlin)}/{val(Tcub)}/{val(T)}/{val(L)}")
        print(f"     mod16  aff/lin/cub/T/L = {modk(Taff,4)}/{modk(Tlin,4)}/{modk(Tcub,4)}/{modk(T,4)}/{modk(L,4)}")
        print(f"     mod256 aff/lin/cub/T   = {modk(Taff,8)}/{modk(Tlin,8)}/{modk(Tcub,8)}/{modk(T,8)}"
              f"  L/2 mod256={modk(L/2,8)}")
    # shrunk-field residues
    Ls = {}
    for j in (0, 4, 5):
        pass
print("DONE")
