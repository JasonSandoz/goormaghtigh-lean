#!/usr/bin/env python3
"""C7 V1 finite Cantor/Mumford certificate + tiny-integral computation.

Provenance/generator (NOT a Lean proof by itself): 
  * recomputes 63*D0 from scratch by Cantor arithmetic over Q on
    X^2 = f(y) = 1 + 4(y+...+y^13), D0 = [(0,1)-inf] (Mumford a=y, b=1),
    via the double-and-add chain 1,2,4,8,16,32,48,56,60,62,63;
    asserts equality with the a63/b63 copied in h2_c7_coleman_cert.lean.txt
    (itself from h2_c7_saturation.out section D) -- so that data is no
    longer trusted, it is reproduced;
  * extracts, for every Cantor step, finite witnesses (Bezout s1,s2,s3
    with s1*a1+s2*a2+s3*(b1+b2)=1, i.e. d=gcd(a1,a2,b1+b2)=1; composed
    B with B-b1=a1*u1, B-b2=a2*u2; reduction witnesses lc,v with
    f-B^2 = lc*A*A', B+B' = A'*v) and verifies every identity exactly
    over Q and in the integer-scaled form emitted to Lean;
  * counts #J(F2)=63 from point counts over F_{2^k}, k=1..6 (why 63);
  * recomputes the tiny integrals T_j = 63*L_j (affine + linear-inf +
    cubic-inf trace) 2-adically via PARI factorpadic, all j=0..5,
    truncations 240/320 agreeing mod 2^64 (components mod 2^32);
  * emits drafts/h2_c7_v1_cert.lean.txt (deterministic; no sorry).
Run:  ~/workspace/tools/pari-venv/bin/python h2_c7_v1_cert.py
"""
import re
from fractions import Fraction
from math import lcm

# ---------- exact rational polynomial arithmetic (low -> high) ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p or [Fraction(0)]
def deg(p):
    p = trim(p)
    return -1 if p == [0] else len(p) - 1
def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(n)])
def psub(a, b):
    return padd(a, [-x for x in b])
def pmul(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)
def pdivmod(a, b):
    a = trim(a)[:]; b = trim(b); db = deg(b)
    q = [Fraction(0)] * max(1, len(a) - db)
    while deg(a) >= db and a != [0]:
        k = deg(a) - db; c = a[-1] / b[-1]
        if len(q) <= k:
            q += [Fraction(0)] * (k - len(q) + 1)
        q[k] = c
        for i in range(len(b)):
            a[i + k] -= c * b[i]
        a = trim(a)
    return trim(q), trim(a)
def pmod(a, b):
    return pdivmod(a, b)[1]
def pxgcd(a, b):
    if trim(b) == [0]:
        return trim(a), [Fraction(1)], [Fraction(0)]
    q, r = pdivmod(a, b)
    g, s, t = pxgcd(b, r)
    return g, t, psub(s, pmul(q, t))
def monic(a):
    a = trim(a)
    return [x / a[-1] for x in a]

F = [Fraction(1)] + [Fraction(4)] * 13     # f(y) = 1+4y+...+4y^13
G = 6                                       # genus

def cantor_step(D1, D2):
    """One Cantor addition with witnesses. Returns dict."""
    a1, b1 = D1; a2, b2 = D2
    d1, s1, s2 = pxgcd(a1, a2); lc = d1[-1]
    d1 = [x / lc for x in d1]; s1 = [x / lc for x in s1]; s2 = [x / lc for x in s2]
    d, c1, c2 = pxgcd(d1, padd(b1, b2)); lc = d[-1]
    d = [x / lc for x in d]; c1 = [x / lc for x in c1]; c2 = [x / lc for x in c2]
    assert d == [1], ("d != 1", d)          # every step in the chain
    s1p, s2p, s3 = pmul(c1, s1), pmul(c1, s2), c2
    A = pmul(a1, a2)
    num = padd(padd(pmul(pmul(s1p, a1), b2), pmul(pmul(s2p, a2), b1)),
               pmul(s3, padd(pmul(b1, b2), F)))
    B = pmod(num, A)
    u1, r1 = pdivmod(psub(B, b1), a1); assert r1 == [0]
    u2, r2 = pdivmod(psub(B, b2), a2); assert r2 == [0]
    reds = []; a, b = A, B
    while deg(a) > G:
        Q, r = pdivmod(psub(F, pmul(b, b)), a); assert r == [0]
        lcq = Q[-1]; ap = monic(Q)
        bp = pmod([-x for x in b], ap)
        v, r = pdivmod(padd(b, bp), ap); assert r == [0]
        reds.append(dict(Acur=a, Bcur=b, lc=lcq, Anext=ap, Bnext=bp, v=v))
        a, b = ap, bp
    return dict(s1=s1p, s2=s2p, s3=s3, A=A, B=B, u1=u1, u2=u2,
                reds=reds, out=(a, b))

def valid(D):
    a, b = D
    return deg(b) < deg(a) and pmod(psub(pmul(b, b), F), a) == [0] and a[-1] == 1

D0 = ([Fraction(0), Fraction(1)], [Fraction(1)])   # a=y, b=1
assert valid(D0)
chain = {1: D0}; steps = []
for k in (2, 4, 8, 16, 32):
    st = cantor_step(chain[k // 2], chain[k // 2])
    chain[k] = st["out"]; steps.append((k // 2, k // 2, k, st))
cur, n = chain[32], 32
for k in (16, 8, 4, 2, 1):
    st = cantor_step(cur, chain[k])
    cur = st["out"]; steps.append((n, k, n + k, st)); n += k
a63, b63 = cur
assert n == 63 and valid(cur) and deg(a63) == 6 and deg(b63) == 5
for k, D in sorted(chain.items()):
    assert valid(D), k
print("Cantor chain degrees:", {k: deg(v[0]) for k, v in sorted(chain.items())},
      "48/56/60/62/63:", [deg(s[3]["out"][0]) for s in steps[5:]])
print("all steps d=1; reductions per step:", [len(s[3]["reds"]) for s in steps])

# cross-check against stored a63/b63 (no longer trusted input)
src = open("h2_c7_coleman_cert.lean.txt").read()
def stored(name, m):
    blk = src.split(f"def {name}")[1].split("\n\n")[0]
    fr = re.findall(r"\((-?\d+) / (\d+) : ℚ\)", blk)
    return [Fraction(int(x), int(y)) for x, y in fr[:m]]
assert a63 == stored("a63", 7) and b63 == stored("b63", 6)
print("63*D0 Mumford == stored a63/b63: True")
def v2(x):
    x = Fraction(x)
    if x == 0:
        return 999
    nn, dd, v = abs(x.numerator), x.denominator, 0
    while nn % 2 == 0:
        nn //= 2; v += 1
    while dd % 2 == 0:
        dd //= 2; v -= 1
    return v
print("v2(a63) =", [v2(c) for c in a63], " v2(b63) =", [v2(c) for c in b63])
q63, r = pdivmod(psub(pmul(b63, b63), F), a63); assert r == [0]
print("Mumford validity: b63^2-f = a63*q63, deg q63 =", deg(q63))

# ---------- #J(F2) = 63 from point counts ----------
def gf_counts():
    # GF(2^k) via brute irreducible search; count x^2+x=S(y), S=y+..+y^13
    def find_irred(k):
        for m in range(1 << k, 1 << (k + 1)):
            if not (m & 1):
                continue
            ok = True
            for d in range(2, 1 << (k // 2 + 1)):
                # polynomial mod over F2
                a, db = m, d.bit_length() - 1
                while a.bit_length() - 1 >= db and a:
                    a ^= d << (a.bit_length() - 1 - db)
                if a == 0:
                    ok = False; break
            if ok:
                return m
    counts = []
    for k in range(1, 7):
        mod = find_irred(k); q = 1 << k
        def mul(a, b):
            r = 0
            while b:
                if b & 1:
                    r ^= a
                b >>= 1; a <<= 1
                if a & q:
                    a ^= mod
            return r
        def pw(a, e):
            r = 1
            while e:
                if e & 1:
                    r = mul(r, a)
                a = mul(a, a); e >>= 1
            return r
        def trace(a):
            t, x = 0, a
            for _ in range(k):
                t ^= x; x = mul(x, x)
            return t
        cnt = 1  # infinity
        for y in range(q):
            s, yp = 0, 1
            for _ in range(13):
                yp = mul(yp, y); s ^= yp
            if trace(s) == 0:
                cnt += 2
        counts.append(cnt)
    return counts
counts = gf_counts()
print("#C(F_{2^k}) k=1..6:", counts)
# Newton identities: L(T)=prod(1-alpha_i T), sum alpha_i^k = 2^k+1-#C(F_{2^k})
from fractions import Fraction as Fr
s = [Fr(2**k + 1 - counts[k - 1]) for k in range(1, 7)]
e = [Fr(1)]
for k in range(1, 7):
    ek = sum(((-1) ** (i - 1)) * e[k - i] * s[i - 1] for i in range(1, k + 1)) / k
    e.append(ek)
# L(T) = sum_{i=0}^6 (-1)^i e_i T^i + functional equation tail (q=2, g=6)
coef = [((-1) ** i) * e[i] for i in range(7)]
full = coef + [coef[12 - i] * 2 ** (6 - (12 - i)) if False else None for i in range(7, 13)]
# c_{12-i} = 2^{6-i} c_i  =>  c_j = 2^{j-6} c_{12-j} for j>6
full = coef[:]
for j in range(7, 13):
    full.append(Fr(2) ** (j - 6) * coef[12 - j])
assert all(c.denominator == 1 for c in full), full
print("L(T) coeffs:", [int(c) for c in full], " #J(F2)=L(1) =", int(sum(full)))
assert sum(full) == 63

# ---------- tiny integrals T_j = 63 L_j, 2-adic (PARI) ----------
from cypari2 import Pari
pari = Pari(); pari("allocatemem(536870912)")
Dden = 1
for c in a63:
    Dden = lcm(Dden, c.denominator)
aint = [int(c * Dden) for c in a63]
pol = "+".join(f"({x})*x^{i}" for i, x in enumerate(aint))
pari(f"Ffac=factorpadic({pol},2,90)")
assert [int(pari(f"poldegree(Ffac[{i},1])")) for i in range(1, 5)] == [1, 1, 1, 3]
def root(i):
    return pari(f"-polcoeff(Ffac[{i},1],0)/polcoeff(Ffac[{i},1],1)")
beta, aff = root(1), [root(2), root(3)]
cub = [pari(f"polcoeff(Ffac[4,1],{i})") for i in range(4)]
O = pari("O(2^400)")
def pad(x):
    return pari(f"({x.numerator}/{x.denominator})") + O
bpad = [pad(x) for x in b63]
M = 320
def sqrtser(A):
    r = [pari(0)] * (M + 1); r[0] = pari(1) + O
    for nn in range(1, M + 1):
        r[nn] = (A[nn] - sum(r[k] * r[nn - k] for k in range(1, nn))) / 2
    return r
def invser(A):
    r = [pari(0)] * (M + 1); r[0] = 1 / A[0]
    for nn in range(1, M + 1):
        r[nn] = -sum(A[k] * r[nn - k] for k in range(1, nn + 1)) / A[0]
    return r
H = sqrtser([pad(1)] + [pad(4) if i <= 13 else pad(0) for i in range(1, M + 1)])
Hinv = invser(H)
signs = []
for al in aff:
    bv = sum(bpad[k] * al ** k for k in range(6))
    hv = sum(H[k] * al ** k for k in range(200))
    signs.append(1 if int(pari.valuation(bv / hv - 1, 2)) > 2 else -1)
def val(x):
    return int(pari.valuation(x, 2))
def modk(x, k):
    return int(pari.lift(x + pari(f"O(2^{k})")))
print(f"roots: alpha vals={[val(a) for a in aff]} signs={signs} beta val={val(beta)}")
print(f"alpha mod4096={[modk(a,12) for a in aff]} 4beta mod4096={modk(4*beta,12)} "
      f"gamma=1/beta mod4096={modk(1/beta,12)}")
pari("default(seriesprecision,340)")
pari("Qs(s)=1+s^2+s^4+s^6+s^8+s^10+s^12+s^14+s^16+s^18+s^20+s^22+s^24+s^26/4")
pari("ts=s*sqrt(Qs(s)+O(s^340))"); pari("st=serreverse(ts); uu=st^2")
pari("dQ=1+2*uu+3*uu^2+4*uu^3+5*uu^4+6*uu^5+7*uu^6+8*uu^7+9*uu^8+10*uu^9"
     "+11*uu^10+12*uu^11+13*uu^12+7*uu^13/2")
intcoeff = {}
for j in range(6):
    pari(f"W{j}=-uu^{5-j}/dQ")
    intcoeff[j] = [pari(f"polcoeff(W{j},{nn})") + pari("O(2^300)")
                   for nn in range(321)]
c0, c1, c2, c3 = cub
def cmul(X, Y):
    r = [pari(0)] * 5
    for i in range(3):
        for k in range(3):
            r[i + k] += X[i] * Y[k]
    for k in (4, 3):
        coef = r[k]
        r[k - 3] -= coef * c0 / c3; r[k - 2] -= coef * c1 / c3
        r[k - 1] -= coef * c2 / c3
    return r[:3]
def cadd(X, Y):
    return [X[i] + Y[i] for i in range(3)]
def cinv(X):
    cols = [cmul(X, [pari(1) + O if k == i else pari(0) for k in range(3)])
            for i in range(3)]
    A = [[cols[j][i] for j in range(3)] for i in range(3)]
    det = (A[0][0] * (A[1][1] * A[2][2] - A[1][2] * A[2][1])
           - A[0][1] * (A[1][0] * A[2][2] - A[1][2] * A[2][0])
           + A[0][2] * (A[1][0] * A[2][1] - A[1][1] * A[2][0]))
    cof = [A[1][1] * A[2][2] - A[1][2] * A[2][1],
           -(A[1][0] * A[2][2] - A[1][2] * A[2][0]),
           A[1][0] * A[2][1] - A[1][1] * A[2][0]]
    return [c / det for c in cof]
def ctrace(X):
    return 3 * X[0] + (-c2 / c3) * X[1] + ((c2 / c3) ** 2 - 2 * c1 / c3) * X[2]
beta_el = [pari(0), pari(1) + O, pari(0)]
b_el, bp = [pari(0)] * 3, [pari(1) + O, pari(0), pari(0)]
for k in range(6):
    b_el = cadd(b_el, [bpad[k] * bp[i] for i in range(3)])
    bp = cmul(bp, beta_el)
beta7 = [pari(1) + O, pari(0), pari(0)]
for _ in range(7):
    beta7 = cmul(beta7, beta_el)
t_cub = cmul(b_el, cinv([2 * x for x in beta7]))
t_lin = sum(bpad[k] * beta ** k for k in range(6)) / (2 * beta ** 7)
print(f"t_lin val={val(t_lin)} t_lin mod512={modk(t_lin,9)}")
def tiny(trunc):
    out = {}
    for j in range(6):
        Taff = sum(signs[i] * sum(Hinv[nn] * aff[i] ** (nn + j + 1) / (nn + j + 1)
                                  for nn in range(trunc + 1)) for i in range(2))
        Tlin = sum(intcoeff[j][nn] * t_lin ** (nn + 1) / (nn + 1)
                   for nn in range(trunc + 1))
        acc, tp = [pari(0)] * 3, t_cub
        for nn in range(trunc + 1):
            if intcoeff[j][nn] != 0:
                coef = intcoeff[j][nn] / (nn + 1)
                acc = cadd(acc, [coef * tp[i] for i in range(3)])
            tp = cmul(tp, t_cub)
        Tcub = ctrace(acc); T = Taff + Tlin + Tcub
        out[j] = (Taff, Tlin, Tcub, T, T / 63)
    return out
res = {}
for trunc in (240, 320):
    res[trunc] = tiny(trunc)
    print(f"-- trunc {trunc}")
    for j in range(6):
        Ta, Tl, Tc, T, L = res[trunc][j]
        print(f"j={j} vals aff/lin/cub/T/L={val(Ta)}/{val(Tl)}/{val(Tc)}/{val(T)}/{val(L)}"
              f"  T mod2^64={modk(T,64)}  L mod2^64={modk(L,64)}"
              f"  L/2^v mod256={modk(L/2**val(L),8)}")
        print(f"    aff/lin/cub mod2^32={modk(Ta,32)}/{modk(Tl,32)}/{modk(Tc,32)}")
for j in range(6):
    assert modk(res[240][j][3], 64) == modk(res[320][j][3], 64)
    assert modk(res[240][j][4], 64) == modk(res[320][j][4], 64)
    for comp in range(3):
        assert modk(res[240][j][comp], 32) == modk(res[320][j][comp], 32)
print("trunc 240 vs 320: T,L agree mod 2^64; components agree mod 2^32")
R = res[320]
aff32 = [modk(R[j][0], 32) for j in range(6)]
lin32 = [modk(R[j][1], 32) for j in range(6)]
cub32 = [modk(R[j][2], 32) for j in range(6)]
T32 = [modk(R[j][3], 32) for j in range(6)]
L32 = [modk(R[j][4], 32) for j in range(6)]
T64 = [modk(R[j][3], 64) for j in range(6)]
L64 = [modk(R[j][4], 64) for j in range(6)]
assert [modk(R[j][4] / 2, 8) for j in (0, 4)] == [179, 241]
assert modk(R[5][4] / 2, 8) == 52
print("L/2 mod256 (j=0,4,5) = 179, 241, 52  (matches saturation/coleman-formal)")

# ---------- Lean emission: integer-scaled witness identities ----------
# Registry of rational polys -> (Z coeffs, den).  Poly value = Z/den.
registry = {}   # name -> (zlist, den)
order = []
def register(name, p):
    p = trim(p)
    den = 1
    for c in p:
        den = lcm(den, c.denominator)
    z = [int(c * den) for c in p]
    while len(z) > 1 and z[-1] == 0:
        z.pop()
    if z == [0]:
        z, den = [], 1
    registry[name] = (z, den)
    order.append(name)
    return name
register("f", F)
pair_names = {}
for k, D in sorted(chain.items()):
    pair_names[k] = (register(f"a{k}", D[0]), register(f"b{k}", D[1]))
step_data = []
for (n1, n2, n, st) in steps:
    a1n, b1n = pair_names[n1]; a2n, b2n = pair_names[n2]
    if n in pair_names:
        an, bn = pair_names[n]
    else:
        an, bn = register(f"a{n}", st["out"][0]), register(f"b{n}", st["out"][1])
        pair_names[n] = (an, bn)
    sd = dict(n1=n1, n2=n2, n=n, a1=a1n, b1=b1n, a2=a2n, b2=b2n, a=an, b=bn,
              s1=register(f"s1_{n1}_{n2}", st["s1"]),
              s2=register(f"s2_{n1}_{n2}", st["s2"]),
              s3=register(f"s3_{n1}_{n2}", st["s3"]),
              bigB=register(f"bigB_{n1}_{n2}", st["B"]),
              u1=register(f"u1_{n1}_{n2}", st["u1"]),
              u2=register(f"u2_{n1}_{n2}", st["u2"]),
              reds=[])
    for i, red in enumerate(st["reds"]):
        last = (i == len(st["reds"]) - 1)
        anext = an if last else register(f"m{n1}_{n2}_{i}a", red["Anext"])
        bnext = bn if last else register(f"m{n1}_{n2}_{i}b", red["Bnext"])
        lc = red["lc"]
        sd["reds"].append(dict(
            i=i, anext=anext, bnext=bnext,
            v=register(f"v{n1}_{n2}_{i}", red["v"]),
            lcnum=lc.numerator, lcden=lc.denominator,
            lcname=f"lc{n1}_{n2}_{i}"))
    step_data.append(sd)
register("q63", q63)
a63n, b63n = pair_names[63]

def zlist(name):
    return registry[name][0]
def den_of(name):
    return registry[name][1]
def den_expr(name):
    return None if den_of(name) == 1 else f"{name}Den"
def zmul(a, b):
    if not a or not b:
        return []
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    while len(r) > 1 and r[-1] == 0:
        r.pop()
    return r if r != [0] else []
def zadd(a, b):
    n = max(len(a), len(b))
    r = [(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
         for i in range(n)]
    while len(r) > 1 and r[-1] == 0:
        r.pop()
    return r if r != [0] else []

# A term: sign * (num_z / prod den_factors), with Lean expressions.
def term_poly(sign, name):
    return dict(sign=sign, num_expr=f"{name}Z", num_z=zlist(name),
                den=[(den_expr(name), den_of(name))] if den_of(name) != 1 else [],
                value=[Fraction(z, den_of(name)) for z in zlist(name)] or [Fraction(0)])
def term_prod(sign, names):
    expr = f"{names[0]}Z"; z = zlist(names[0])
    den = [(den_expr(names[0]), den_of(names[0]))] if den_of(names[0]) != 1 else []
    value = [Fraction(zz, den_of(names[0])) for zz in zlist(names[0])] or [Fraction(0)]
    for nm in names[1:]:
        expr = f"(pmulZ {expr} {nm}Z)"; z = zmul(z, zlist(nm))
        if den_of(nm) != 1:
            den.append((den_expr(nm), den_of(nm)))
        value = pmul(value, [Fraction(zz, den_of(nm)) for zz in zlist(nm)]
                     or [Fraction(0)])
    return dict(sign=sign, num_expr=expr, num_z=z, den=den, value=value)
def term_const(sign):
    return dict(sign=sign, num_expr="[1]", num_z=[1], den=[],
                value=[Fraction(1)])
def term_lc_prod(sign, lcname, lcnum, lcden, names):
    t = term_prod(sign, names)
    t["num_expr"] = f"(pscaleZ {lcname}Num {t['num_expr']})"
    t["num_z"] = [lcnum * z for z in t["num_z"]]
    if lcden != 1:
        t["den"] = [(f"{lcname}Den", lcden)] + t["den"]
    t["value"] = [Fraction(lcnum, lcden) * c for c in t["value"]]
    return t

identities = []   # (theorem name, [terms], comment)
for sd in step_data:
    n1, n2, n = sd["n1"], sd["n2"], sd["n"]
    identities.append((f"step_{n1}_{n2}_bezout",
        [term_prod(1, [sd["s1"], sd["a1"]]), term_prod(1, [sd["s2"], sd["a2"]]),
         term_prod(1, [sd["s3"], sd["b1"]]), term_prod(1, [sd["s3"], sd["b2"]]),
         term_const(-1)],
        f"s1*a{n1}+s2*a{n2}+s3*(b{n1}+b{n2}) = 1  (d=1)"))
    identities.append((f"step_{n1}_{n2}_cong1",
        [term_poly(1, sd["bigB"]), term_poly(-1, sd["b1"]),
         term_prod(-1, [sd["a1"], sd["u1"]])],
        f"B - b{n1} = a{n1}*u1"))
    identities.append((f"step_{n1}_{n2}_cong2",
        [term_poly(1, sd["bigB"]), term_poly(-1, sd["b2"]),
         term_prod(-1, [sd["a2"], sd["u2"]])],
        f"B - b{n2} = a{n2}*u2"))
    acur_names = [sd["a1"], sd["a2"]]     # A = a1*a2 for first reduction
    bcur = sd["bigB"]
    for red in sd["reds"]:
        i = red["i"]
        identities.append((f"step_{n1}_{n2}_red{i}_quot",
            [term_poly(1, "f"), term_prod(-1, [bcur, bcur]),
             term_lc_prod(-1, red["lcname"], red["lcnum"], red["lcden"],
                          acur_names + [red["anext"]])],
            "f - B^2 = lc*A*A'"))
        identities.append((f"step_{n1}_{n2}_red{i}_flip",
            [term_poly(1, bcur), term_poly(1, red["bnext"]),
             term_prod(-1, [red["anext"], red["v"]])],
            "B + B' = A'*v"))
        acur_names = [red["anext"]]; bcur = red["bnext"]
    if not sd["reds"]:
        assert sd["bigB"] and deg([Fraction(z, den_of(sd["bigB"]))
                                   for z in zlist(sd["bigB"])]) < G
identities.append(("mumford63_valid",
    [term_prod(1, [b63n, b63n]), term_poly(-1, "f"),
     term_prod(-1, [a63n, "q63"])],
    "b63^2 - f = a63*q63"))

def emit_identity(name, terms, comment):
    # verify rationally and in integer-scaled form
    tot = [Fraction(0)]
    for t in terms:
        tot = padd(tot, [t["sign"] * c for c in t["value"]])
    assert trim(tot) == [0], (name, "rational identity fails")
    dens = []
    for t in terms:
        d = 1
        for _, dv in t["den"]:
            d *= dv
        dens.append(d)
        # num_z / d == value
        assert [Fraction(z, d) for z in t["num_z"]] == \
               [c for c in trim(t["value"])] or \
               (not t["num_z"] and trim(t["value"]) == [0]), name
    ztot = []
    for i, t in enumerate(terms):
        mult = 1
        for j, d in enumerate(dens):
            if j != i:
                mult *= d
        ztot = zadd(ztot, [t["sign"] * mult * z for z in t["num_z"]])
    assert ztot == [], (name, "integer identity fails")
    exprs = []
    for i, t in enumerate(terms):
        factors = []
        for j, tj in enumerate(terms):
            if j != i:
                factors += [e for e, _ in tj["den"] if e]
        mult = " * ".join(factors) if factors else "1"
        if len(factors) > 1:
            mult = f"({mult})"
        if t["sign"] < 0:
            mult = f"(-{mult})"
        exprs.append(f"pscaleZ {mult} {t['num_expr']}")
    body = f"({exprs[-1]})"
    for e in reversed(exprs[:-1]):
        body = f"paddZ ({e}) ({body})"
    return (f"set_option maxHeartbeats 0 in\n"
            f"/-- {comment} (integer-scaled; see header). -/\n"
            f"theorem {name} : ptrimZ ({body}) = [] := by decide\n")

shape_chain, shape_steps = [], []
for k in sorted(pair_names):
    an, bn = pair_names[k]
    shape_chain.append(f"{an}Z.length = {len(zlist(an))}")
    shape_chain.append(f"{an}Z.reverse.head? = some {den_of(an) if den_of(an)==1 else an+'Den'}")
    shape_chain.append(f"{bn}Z.length = {len(zlist(bn))}")
for sd in step_data:
    shape_steps.append(f"{sd['bigB']}Z.length = {len(zlist(sd['bigB']))}")
    for red in sd["reds"]:
        shape_steps.append(f"{red['anext']}Z.length = {len(zlist(red['anext']))}")
        shape_steps.append(
            f"{red['anext']}Z.reverse.head? = "
            f"some {den_of(red['anext']) if den_of(red['anext'])==1 else red['anext']+'Den'}")
        shape_steps.append(f"{red['bnext']}Z.length = {len(zlist(red['bnext']))}")

def residue_def(name, vals):
    body = " else ".join(f"if j = {j} then {vals[j]}" for j in range(6))
    return f"def {name} (j : Fin 6) : ℕ :=\n  {body} else 0\n"

lean = []
lean.append(f"""-- DRAFT, R1.H2.R1.H2 swarm: C7 V1 (log_D0 components 0,4,5)
-- finite Cantor/Mumford certificate + tiny integrals = 63*L.
-- NO Lean run by author (task instruction; coordinator serializes
-- the check).  No `sorry`.  Generated deterministically by
-- `drafts/h2_c7_v1_cert.py` (computation transcript
-- `drafts/h2_c7_v1_cert.out`, design `drafts/h2_c7_v1_cert.md`);
-- regenerate rather than hand-editing the witness data below.
-- Minimal imports: the two checked siblings whose shapes are
-- consumed (`h2_c7_root_data`: alpha1/alpha2/tLin/tau + c0..c6,
-- b0..b5; `h2_c7_vanishes_cert`: C7VanishesCert/omegaEval, V1-V3)
-- plus the two tactic modules used directly.
import h2_c7_root_data
import h2_c7_vanishes_cert
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh H2, `t = 7`: V1 finite Cantor/Mumford certificate

Curve `C7 : X^2 = f(y)`, `f = 1 + 4(y + ... + y^13)` (`X = 2x+1`),
genus 6, `D0 = [(0,1) - infinity]` in `(y,X)` coordinates
(the `(0,0)` point in `(x,y)`), Mumford pair `a = y`, `b = 1`.
`63 = #J(F2)` (point counts `#C(F_{{2^k}})`, `k = 1..6`, in the
generator transcript), so `63*D0` reduces to the identity mod 2 and
its Coleman log is the sum of tiny integrals over the three
residue disks.  This file attacks V1 of `h2_c7_vanishes_cert`
(`logJ D0 j = L j`, `j = 0,4,5` only -- components 1,2,3 are
deliberately not asserted there, and are not asserted here either
as log identities; their tiny-integral residues are recorded
below as computed data only).

## What is proved here (finite, machine-checkable)

* The Mumford pair `(a63,b63)` used by root_data / the tsum
  certificate is *recomputed* from `(y,1)` by Cantor arithmetic
  over `Q` along the double-and-add chain
  `1,2,4,8,16,32,48,56,60,62,63`, and every step is certified by
  explicit polynomial identities, checked below by `decide` on
  integer coefficient lists (each rational poly `P` is stored as
  `PZ / PDen`; identities are emitted integer-scaled, i.e. cleared
  of denominators, so `decide` is pure `Int` arithmetic -- no
  `Rat` gcd normalisation, no `native_decide`):
  - Bezout `s1*a1 + s2*a2 + s3*(b1+b2) = 1`, i.e.
    `d = gcd(a1,a2,b1+b2) = 1` at every step (composition is the
    generic one, `A = a1*a2`);
  - composed `B` with `B - b1 = a1*u1`, `B - b2 = a2*u2`
    (`deg B < deg A` by the shape theorems);
  - each reduction `(A,B) -> (A',B')` with
    `f - B^2 = lc*A*A'` (`A'` monic, shape theorems) and
    `B + B' = A'*v` (`deg B' < deg A'`);
  - final validity `b63^2 - f = a63*q63`, `a63` monic of degree 6,
    `deg b63 = 5`.
  Hence `(a63,b63)` is no longer copied/trusted data: it is the
  output of a Cantor chain from `D0`'s pair, with every
  composition/reduction step witnessed.  `a63Q_eq_rootData` /
  `b63Q_eq_rootData` identify it with root_data's `c0..c6`/`b0..b5`
  (the data `alpha1/alpha2/gamma/tLin/tau` were built from), so
  the tiny-integral tsums below really are the ones attached to
  this divisor.
* `tinyT j := taffOf alpha1 alpha2 j + tinfLinOf j tLin +
  tinfCubOf j tau` (affine signs `-1,+1`; linear-infinity root
  `beta`, `gamma = 1/beta`, `tLin = b(beta)/(2 beta^7)`;
  cubic-infinity trace `tau`) satisfies `tinyT j = 63 * Lcert63 j`
  exactly, where `Lcert63` is root_data's explicit `lcertOf`
  vector (assembly v14 `c7L`, defeq projection form proved
  below).  This is an exact tsum identity, not a truncation:
  truncated `L` would make `vanishes` false (cert-design
  dead end, unchanged).
* Explicit 2-adic values (computed, transcript): valuations
  `v2(T) = v2(L) = (1,1,5,2,1,3)`, component valuations
  aff `(1,1,4,2,5,5)`, lin `(11,9,7,5,3,1)`, cub `(5,3,4,3,1,1)`;
  `T = 63L` and `L` mod `2^64`, components mod `2^32`, recorded
  as residue data below with `decide`-checked consistency
  (`aff+lin+cub = T`, `63*L = T` mod `2^32`/`2^64`;
  `L/2 mod 256 = (179,241,52)` at `j = 0,4,5`).  Truncations
  240/320 agree mod `2^64` in the transcript.  NOTE: agreement of
  the residues with `tinyT` to `ErrGe 32`/`ErrGe 64` is *not*
  proved in Lean here -- upstream proves the mod-16 obligations
  (`C7TsumCertObligations`, root_data), which is all the
  valuation fields consume; the higher residues are audit data
  for the labelled field below, and extending the Lean
  certificate to mod `2^32` is future finite work (more terms in
  the affine/inf finite parts), not needed downstream.

## What remains labelled (exactly one field)

`C7V1Cert.log_63D0_zero/four/five`:
`logJ ((63:Z) * D0) j = tinyT j` for `j = 0,4,5`, for abstract
`J`, `D0`, `logJ`.  This packages precisely the two standard
theorems Mathlib does not have: (i) Cantor/Mumford theory --
the certified chain above computes `63*D0` in `J(Q)`, so the
divisor whose roots/disks define `tinyT` is `63*D0`; and
(ii) Coleman integration -- `log` of that divisor is the sum of
tiny integrals over its three residue disks (affine roots
`alpha1 = 2380`, `alpha2 = 1474` mod 4096, signs `-1,+1`;
`beta` with `4*beta = 621`, `gamma = 3476` mod 4096; cubic
factor trace at infinity), in the basis `omega_j = y^j dy/X`.
No arithmetic is hidden in the field: the divisor, the roots,
the signs, the series and the residues are all explicit above /
in root_data.  From it, `log_D0_zero/four/five_of_v1` derive
V1 at `L := Lcert63` (divide by the 2-adic unit 63; `logJ` a
homomorphism), and `toVanishesCert` plugs V1 into
`C7VanishesCert` given V2 (identification) and V3 (rank-one
relation, `dim Sel^(2) = 1` unconditional, no GRH) -- so the
assembly `c7_vanishes_cert` field decomposes as
V1(this file, one labelled field) + V2 + V3, with saturation /
generator / torsion-triviality still not needed.
-/

namespace GoormaghtighH2C7V1Cert

open GoormaghtighH2C7ColemanFormal (S)
open GoormaghtighH2C7IntegralDef (c7Integral)
open GoormaghtighH2C7LogVanishes (lcertOf tsumT)
open GoormaghtighH2C7LogTsumCert (taffOf)
open GoormaghtighH2C7LogInfCert (tinfLinOf tinfCubOf)
open GoormaghtighH2C7RootData
  (alpha1 alpha2 tLin tau affineRootData infLinData infCubData
    c0 c1 c2 c3 c4 c5 c6 b0 b1 b2 b3 b4 b5)
open GoormaghtighH2C7VanishesCert (C7VanishesCert omegaEval)

/-! ## §1. Integer polynomial lists (low to high)

A rational polynomial `P` is stored as `PZ : List Int` and
`PDen : Int` with `P = PZ / PDen` coefficientwise (`PDen = 1`
omitted).  All certificate identities are emitted cleared of
denominators, as `ptrimZ (sum of scaled products) = []`, so
`decide` only does `Int` arithmetic on explicit lists. -/

def paddZ : List ℤ → List ℤ → List ℤ
  | [], q => q
  | p, [] => p
  | x :: p, y :: q => (x + y) :: paddZ p q

def pscaleZ (c : ℤ) (p : List ℤ) : List ℤ := p.map (c * ·)

def pmulZ : List ℤ → List ℤ → List ℤ
  | [], _ => []
  | x :: p, q => paddZ (pscaleZ x q) (0 :: pmulZ p q)

/-- Strip trailing zeros (the zero polynomial is `[]`). -/
def ptrimZ : List ℤ → List ℤ
  | [] => []
  | [x] => if x = 0 then [] else [x]
  | x :: y :: p =>
      match ptrimZ (y :: p) with
      | [] => if x = 0 then [] else [x]
      | z :: zs => x :: z :: zs

/-! ## §2. Witness data (generated; do not hand-edit)

Chain pairs `aN/bN` for `N*D0`, `N = 1,2,4,8,16,32,48,56,60,62,63`
(`a1 = y`, `b1 = 1`); per step Bezout `s1/s2/s3`, composed `bigB`,
CRT quotients `u1/u2`; per reduction intermediate pair `m..a/m..b`,
leading-coefficient scalar `lc..Num/lc..Den`, flip quotient `v..`;
final validity quotient `q63`.  Coefficient sizes: `a63` 195-196
digits, `b63` 292-294 digits (numerators, common denominator). -/
""")

for name in order:
    z, den = registry[name]
    lean.append(f"def {name}Z : List ℤ := [{', '.join(str(x) for x in z)}]\n")
    if den != 1:
        lean.append(f"def {name}Den : ℤ := {den}\n")
for sd in step_data:
    for red in sd["reds"]:
        lean.append(f"def {red['lcname']}Num : ℤ := {red['lcnum']}\n")
        if red["lcden"] != 1:
            lean.append(f"def {red['lcname']}Den : ℤ := {red['lcden']}\n")

# Componentwise proof for cantor_shape_steps: `by decide` on the
# whole conjunction fails Decidable synthesis (wave10 log).
_steps_decides = ["by decide"] * len(shape_steps)
shape_steps_proof = "  exact ⟨" + ",\n    ".join(
    ", ".join(_steps_decides[k:k + 6])
    for k in range(0, len(_steps_decides), 6)) + "⟩"

lean.append("""
-- Shape: chain `aN` monic of the stated degree (length = deg+1,
-- leading coefficient = denominator), `bN` of the stated length.
set_option maxHeartbeats 0 in
theorem cantor_shape_chain :
    """ + " ∧\n    ".join(shape_chain) + """ := by decide

-- Shape: composed `bigB` and reduction intermediates (degrees
-- strictly drop: 12 -> 10 -> 8 -> 6, 10 -> 8 -> 6, 8 -> 6, 7 -> 6;
-- `B'` shorter than `A'` at every reduction).  Proof is
-- componentwise (one `by decide` per conjunct): `by decide` on
-- the whole 61-fold conjunction fails `Decidable` synthesis
-- (wave10 check log), unlike the 33-fold `cantor_shape_chain`.
set_option maxHeartbeats 0 in
theorem cantor_shape_steps :
    """ + " ∧\n    ".join(shape_steps) + """ := by
""" + shape_steps_proof + """

/-! ## §3. Cantor step identities (all `decide`, integer-scaled) -/
""")
for name, terms, comment in identities:
    lean.append(emit_identity(name, terms, comment))

lean.append(f"""
/-! ## §4. Identification with root_data's coefficients

`a63 = [c0/c6, ..., c5/c6, 1]`, `b63 = [b0, ..., b5]`: the
divisor certified above is the one `alpha1/alpha2/gamma/tLin/tau`
were constructed from in `h2_c7_root_data`. -/

def a63Q : List ℚ := a63Z.map fun n => (n : ℚ) / (a63Den : ℚ)

def b63Q : List ℚ := b63Z.map fun n => (n : ℚ) / (b63Den : ℚ)

set_option maxHeartbeats 0 in
theorem a63Q_eq_rootData :
    a63Q = [(c0 : ℚ) / (c6 : ℚ), (c1 : ℚ) / (c6 : ℚ),
      (c2 : ℚ) / (c6 : ℚ), (c3 : ℚ) / (c6 : ℚ),
      (c4 : ℚ) / (c6 : ℚ), (c5 : ℚ) / (c6 : ℚ), 1] := by
  norm_num [a63Q, a63Z, a63Den, c0, c1, c2, c3, c4, c5, c6]

set_option maxHeartbeats 0 in
theorem b63Q_eq_rootData :
    b63Q = [b0, b1, b2, b3, b4, b5] := by
  norm_num [b63Q, b63Z, b63Den, b0, b1, b2, b3, b4, b5]

/-! ## §5. Tiny integrals: `tinyT = 63 * Lcert63`, explicit residues -/

/-- Affine tiny-integral component `-Phi_j(alpha1) + Phi_j(alpha2)`
(signs `-1, +1`), exact tsum from the tsum certificate. -/
noncomputable def tinyAff (j : Fin 6) : ℚ_[2] := taffOf alpha1 alpha2 j

/-- Linear-infinity tiny integral at `tLin = b(beta)/(2 beta^7)`. -/
noncomputable def tinyLin (j : Fin 6) : ℚ_[2] := tinfLinOf j.val tLin

/-- Cubic-infinity tiny integral via the trace sequence `tau`. -/
noncomputable def tinyCub (j : Fin 6) : ℚ_[2] := tinfCubOf j.val tau

/-- `T_j = 63 * L_j`: sum of tiny integrals over the three residue
disks of the certified `63*D0` divisor.  Exact tsums, not
truncations. -/
noncomputable def tinyT (j : Fin 6) : ℚ_[2] :=
  tinyAff j + tinyLin j + tinyCub j

/-- The explicit log vector: root_data's `lcertOf` at
`alpha1/alpha2/tLin/tau` (assembly v14 `c7L`).  Only components
`0, 4, 5` are consumed downstream / asserted in V1. -/
noncomputable def Lcert63 : Fin 6 → ℚ_[2] :=
  lcertOf (taffOf alpha1 alpha2)
    (fun j => tinfLinOf j.val tLin)
    (fun j => tinfCubOf j.val tau)

/-- `Lcert63` is the assembly projection form (defeq, as in
assembly v14 `c7L_eq_explicit`). -/
theorem Lcert63_eq_projection_form :
    Lcert63 = lcertOf
      (taffOf affineRootData.α₁ affineRootData.α₂)
      (fun j => tinfLinOf j.val infLinData.tLin)
      (fun j => tinfCubOf j.val infCubData.τ) :=
  rfl

/-- Exact identity `tinyT j = 63 * Lcert63 j` (63 a 2-adic unit;
this is the definition of `lcertOf`, recorded so the labelled
field below is stated against `tinyT`, not against a truncation). -/
theorem tinyT_eq_63_mul_Lcert63 (j : Fin 6) :
    tinyT j = 63 * Lcert63 j := by
  have h63 : (63 : ℚ_[2]) ≠ 0 := by norm_num
  show tinyT j = 63 * (tinyT j / 63)
  symm
  rw [div_eq_mul_inv, mul_comm (tinyT j) ((63 : ℚ_[2])⁻¹),
    ← mul_assoc, mul_inv_cancel₀ h63, one_mul]

/-- Computed affine component residues mod `2^32` (audit data;
see header note on what is/is not proved about them in Lean). -/
""" + residue_def("tinyAffResidue32", aff32) + """
/-- Computed linear-infinity component residues mod `2^32`. -/
""" + residue_def("tinyLinResidue32", lin32) + """
/-- Computed cubic-infinity component residues mod `2^32`. -/
""" + residue_def("tinyCubResidue32", cub32) + """
/-- Computed `T_j = 63 L_j` residues mod `2^32`. -/
""" + residue_def("tinyTResidue32", T32) + """
/-- Computed `L_j` residues mod `2^32`. -/
""" + residue_def("tinyLResidue32", L32) + """
/-- Computed `T_j = 63 L_j` residues mod `2^64`
(truncations 240/320 agree; transcript). -/
""" + residue_def("tinyTResidue64", T64) + """
/-- Computed `L_j` residues mod `2^64`. -/
""" + residue_def("tinyLResidue64", L64) + """
/-- Finite consistency of the recorded residues: components sum
to `T`, `63 * L = T` (mod `2^32` and `2^64`), `T` mod `2^32`
is the reduction of `T` mod `2^64`, and the valuation bits
`T0 = T4 = 2 (mod 4)`, `T5 = 8 (mod 16)`,
`L0/2 = 179`, `L4/2 = 241`, `L5/2 = 52 (mod 256)` in residue form.
Arithmetic only -- identification with `tinyT` at this precision
is transcript data, not a Lean theorem (header). -/
theorem tiny_residue_consistency :
    (∀ j : Fin 6,
      (tinyAffResidue32 j + tinyLinResidue32 j
        + tinyCubResidue32 j) % 2 ^ 32 = tinyTResidue32 j
      ∧ (63 * tinyLResidue32 j) % 2 ^ 32 = tinyTResidue32 j
      ∧ (63 * tinyLResidue64 j) % 2 ^ 64 = tinyTResidue64 j
      ∧ tinyTResidue64 j % 2 ^ 32 = tinyTResidue32 j)
    ∧ tinyTResidue32 0 % 4 = 2 ∧ tinyTResidue32 4 % 4 = 2
    ∧ tinyTResidue32 5 % 16 = 8
    ∧ (tinyLResidue32 0 / 2) % 256 = 179
    ∧ (tinyLResidue32 4 / 2) % 256 = 241
    ∧ (tinyLResidue32 5 / 2) % 256 = 52 := by
  decide

/-! ## §6. The V1 certificate: one labelled Coleman field -/

/-- V1 certificate.  `J` abstract (intended `J(Q)`), `D0`
intended `[(0,0) - infinity]`, `logJ` the Coleman log in the
basis `omega_j = y^j dy/X`.  The three fields are the *only*
labelled content: `log` of `63*D0` -- whose Mumford pair is
certified in §2-§4 to be the `(a63,b63)` defining `tinyT` --
equals the tiny-integral sum, in components `0, 4, 5` only.
Cantor/Mumford theory (chain computes `63*D0` in `J(Q)`) and
Coleman tiny-integral theory (log = disk sum, signs, cubic
trace) are packaged here; all arithmetic is explicit above. -/
structure C7V1Cert (J : Type) [AddCommGroup J] where
  D0 : J
  logJ : J →+ (Fin 6 → ℚ_[2])
  log_63D0_zero : logJ ((63 : ℤ) • D0) 0 = tinyT 0
  log_63D0_four : logJ ((63 : ℤ) • D0) 4 = tinyT 4
  log_63D0_five : logJ ((63 : ℤ) • D0) 5 = tinyT 5

/-- Divide by 63: V1 component from the labelled field.
`logJ` a homomorphism, `tinyT = 63 * Lcert63` exact. -/
theorem log_D0_component_of_v1 {J : Type} [AddCommGroup J]
    (H : C7V1Cert J) {j : Fin 6}
    (h : H.logJ ((63 : ℤ) • H.D0) j = tinyT j) :
    H.logJ H.D0 j = Lcert63 j := by
  have h63 : (63 : ℚ_[2]) ≠ 0 := by norm_num
  apply mul_left_cancel₀ h63
  calc (63 : ℚ_[2]) * H.logJ H.D0 j
      = H.logJ ((63 : ℤ) • H.D0) j := by
        rw [map_zsmul]
        simp only [zsmul_eq_mul, Pi.mul_apply, Pi.intCast_apply]
        push_cast
        ring
    _ = tinyT j := h
    _ = 63 * Lcert63 j := tinyT_eq_63_mul_Lcert63 j

theorem log_D0_zero_of_v1 {J : Type} [AddCommGroup J]
    (H : C7V1Cert J) : H.logJ H.D0 0 = Lcert63 0 :=
  log_D0_component_of_v1 H H.log_63D0_zero

theorem log_D0_four_of_v1 {J : Type} [AddCommGroup J]
    (H : C7V1Cert J) : H.logJ H.D0 4 = Lcert63 4 :=
  log_D0_component_of_v1 H H.log_63D0_four

theorem log_D0_five_of_v1 {J : Type} [AddCommGroup J]
    (H : C7V1Cert J) : H.logJ H.D0 5 = Lcert63 5 :=
  log_D0_component_of_v1 H H.log_63D0_five

/-- Plug V1 into the vanishes certificate: given V2
(identification) and V3 (rank-one relation) at the same
`D0`/`logJ`, get `C7VanishesCert J Lcert63`.  Assembly use:
`c7_vanishes_cert` at `c7L` (= `Lcert63`, projection form above)
decomposes as this file's one labelled field + V2 + V3. -/
def toVanishesCert {J : Type} [AddCommGroup J]
    (H : C7V1Cert J) (pt : ℤ → ℤ → J)
    (identification : ∀ x y : ℤ, x ^ 2 + x = S y →
      c7Integral Lcert63 x y
        = omegaEval Lcert63 (H.logJ (pt x y)))
    (rank_one_relation : ∀ x y : ℤ, x ^ 2 + x = S y →
      ∃ n m : ℤ, ∃ T : J, n ≠ 0 ∧
        n • pt x y = m • H.D0 + T ∧
        ∃ k : ℤ, k ≠ 0 ∧ k • T = 0) :
    C7VanishesCert J Lcert63 where
  D0 := H.D0
  pt := pt
  logJ := H.logJ
  log_D0_zero := log_D0_zero_of_v1 H
  log_D0_four := log_D0_four_of_v1 H
  log_D0_five := log_D0_five_of_v1 H
  identification := identification
  rank_one_relation := rank_one_relation

#print axioms cantor_shape_chain
#print axioms mumford63_valid
#print axioms a63Q_eq_rootData
#print axioms b63Q_eq_rootData
#print axioms tinyT_eq_63_mul_Lcert63
#print axioms tiny_residue_consistency
#print axioms log_D0_four_of_v1
#print axioms toVanishesCert

end GoormaghtighH2C7V1Cert

/-! ## Remaining obligations, precisely

1. `C7V1Cert.log_63D0_zero/four/five` -- the sole labelled field
   of this chunk.  Discharge needs Cantor/Mumford Jacobian
   theory (the §3 chain computes `63*D0` in `J(Q)`; the finite
   identities, `d=1` at every step, degrees and validity are
   proved here) plus Coleman integration (log of a divisor =
   tiny-integral sum over residue disks, with the signs, the
   `beta`/`gamma` linear-infinity disk and the cubic trace as
   in root_data).  No Mathlib path today; this is strictly
   sharper than bare V1 (`logJ D0 j = L j` for abstract `L`):
   `L` is now the explicit `Lcert63`, the divisor is certified,
   and the series/residues are explicit.  No GRH label.
2. V2/V3 unchanged (`h2_c7_vanishes_cert`): identification and
   rank-one relation (`dim Sel^(2) = 1` unconditional).
   `toVanishesCert` is the wiring; field count in assembly is
   unchanged if `c7_vanishes_cert` is supplied this way, but
   the labelled content is now V1(one field, this file)+V2+V3
   with all C7 arithmetic explicit.
3. Optional, not downstream-needed: Lean proof that
   `tinyT` agrees with the recorded residues to `ErrGe 32`
   (extend mod-16 obligations: more affine/inf finite terms;
   root_data approximations have the precision).  Do not
   state it as proved until then.

## Check command needed (coordinator, serialized, one Lean)

Stage after `h2_c7_root_data` and `h2_c7_vanishes_cert` (both
checked), then this file as `h2_c7_v1_cert.lean`; same
LEAN_PATH recipe as the log-vanishes footer.  Expected: exit 0,
`#print axioms` standard-3 (decide/norm_num only; no
`native_decide`), no `sorry`.  Author ran NO Lean (task
instruction).  Check risks, by site:
(i) `decide` on the 65 integer-scaled identities: wave10 check
log had exactly 66 errors -- 65 parse errors (docstring before
`set_option ... in`; recovery elaborated the theorems, no
`decide` errors, `mumford63_valid` axiom-free) and 1
`Decidable` synthesis failure on the 61-fold
`cantor_shape_steps` conjunction.  Both fixed edit-only
(`set_option` before docstring; componentwise proof there);
recheck owed.  Fallback if a `decide` is too slow on recheck:
split identities by step into separate files, or replace
`decide` by `norm_num [paddZ, pmulZ, pscaleZ, ptrimZ]`.
(ii) `ptrimZ` equation-compiler termination / pattern overlap
(`[x]` vs `x :: y :: p`); fallback: define via `List.reverse`
+ dropWhile, or fuel recursion.
(iii) `norm_num [a63Q, ...]` on list-of-`Rat` equality with
196-294-digit coefficients; fallback: `decide` after unfolding,
or componentwise `List.ext_getElem` + `norm_num` per coefficient.
(iv) `tinyT_eq_63_mul_Lcert63`: `show` defeq through
`lcertOf/tsumT/tinyAff/tinyLin/tinyCub` delta+beta;
`mul_inv_cancel₀` name/form.  Fallback:
`simp only [tinyT, tinyAff, tinyLin, tinyCub, Lcert63, lcertOf,
tsumT]` then `field_simp; ring`.
(v) `log_D0_component_of_v1`: `map_zsmul` form, `zsmul_eq_mul`
+ `Pi.mul_apply`/`Pi.intCast_apply` simp set (as in checked
vanishes cert), `push_cast` normalising `((63:Z) : Q_[2])`,
`mul_left_cancel₀` argument form.  Fallbacks as in vanishes
cert footer.
(vi) `Lcert63_eq_projection_form := rfl`: defeq of
`affineRootData.alpha_1` etc. (assembly v14 `c7L_eq_explicit`
is the same `rfl` in the other direction, checked).
(vii) `tiny_residue_consistency`: `decide` over `forall j : Fin 6`
(Fintype decidable-forall instance) with `2^64` Nat arithmetic;
fallback: six componentwise `decide` theorems.
(viii) `toVanishesCert` structure-instance field order/names
against `C7VanishesCert` (copied from checked vanishes cert);
`def` vs `noncomputable def` if the elaborator objects.
-/
""")

out = "".join(lean)
assert not re.search(r"\bby sorry\b|:= sorry", out)
open("h2_c7_v1_cert.lean.txt", "w").write(out)
print(f"emitted h2_c7_v1_cert.lean.txt: {len(out)} bytes, "
      f"{out.count(chr(10))} lines, {len(identities)} decide identities, "
      f"{len(order)} witness polys")
print("DONE")
