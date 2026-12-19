#!/usr/bin/env python3
"""C13 V1/V2 analogue: suitable multiplier via D0/D5 relations mod 2.

Provenance/computation (NOT a Lean proof by itself):
  * #J(F2) for C13: x^2+x=S(y), S=y+...+y^25, genus 12, from point
    counts over F_{2^k}, k=1..12.  Result 3661 = 7*523, and D0=[(0,0)-inf]
    has full order 3661 in J(F2) (7*D0, 523*D0 != 0 by char-2 Cantor;
    3661*D0=0 by Lagrange).  So a pure multiple of D0 killing mod 2 is
    3661*D0, whose Mumford coefficients have height ~3661^2 -- no finite
    Lean certificate of C7 type (63*D0, 195-digit coefficients) is
    feasible there.
  * Suitable replacement: known divisor D5 = [sum_{zeta^5=1,zeta!=1}
    (zeta,-1) - 4inf] (Mumford a=1+y+...+y^4, b=-1 in (y,X), X=2x+1).
    Char-2 Cantor + BSGS: D5 = 3165*D0 in J(F2).  Hence
    alpha*D0+beta*D5 = 0 in J(F2) iff alpha+3165*beta = 0 (mod 3661).
  * Two short relations whose reduced Mumford divisors over Q have NO
    unit-valuation roots (so support lies in the rational affine/inf
    residue disks and Coleman log is a tiny-integral sum with centre
    cancellation):
        Ea = -71*D0 + 22*D5,   Eb = 165*D0 + 52*D5.
    (Exploratory exact Cantor, same code, not rerun here: the shorter
    relations (118,15), (47,37), (-189,7) all have 6-12 unit roots and
    do NOT admit this decomposition; see the .md.)
    Cantor over Q via PARI polynomial arithmetic, double-and-add with
    shared binary powers; every step d=gcd(a1,a2,b1+b2)=1 asserted.
  * Tiny integrals Ta, Tb (affine Phi_j(alpha)=sum_n h_n alpha^{n+j+1}/
    (n+j+1), h=1/sqrt(1+4S); infinity trace sum_m e_{j,m} tau_{2m+1}/
    (2m+1), e_{j,m} by Lagrange inversion, tau_e=Tr(t^e),
    t=b(beta)/(2 beta^13), trace computed in the gamma=1/beta algebra
    which is integral -- PARI Mod trace loses ~all precision here).
    Equations: -71 L + 22 L5 = Ta, 165 L + 52 L5 = Tb, where
    L=log D0, L5=log D5.  Hence L=(11 Tb-26 Ta)/3661 (3661 odd),
    L5=(165 Ta+71 Tb)/7322.  Validated against the independent
    level-4 logs L, L5 mod 32 (h2_c13_level4.md) and v2(L) pattern.
Run:  ~/workspace/tools/pari-venv/bin/python h2_wave12_c13_v1v2.py
Runtime ~5-8 min (exact Cantor with 1000-5000-digit coefficients).
"""
import sys, time, pickle
sys.set_int_max_str_digits(100000)
from fractions import Fraction
from math import lcm, comb
from cypari2 import Pari
pari = Pari(); pari.allocatemem(1 << 30)

# ---------- 1. #J(F2) from point counts ----------
def find_irred(k):
    for m in range(1 << k, 1 << (k + 1)):
        if not (m & 1): continue
        ok = True
        for d in range(2, 1 << (k // 2 + 1)):
            a, db = m, d.bit_length() - 1
            while a and a.bit_length() - 1 >= db:
                a ^= d << (a.bit_length() - 1 - db)
            if a == 0: ok = False; break
        if ok: return m

def point_counts(kmax=12):
    out = []
    for k in range(1, kmax + 1):
        mod = find_irred(k); q = 1 << k
        def mul0(a, b):
            r = 0
            while b:
                if b & 1: r ^= a
                b >>= 1; a <<= 1
                if a & q: a ^= mod
            return r
        gen = None
        for cand in range(2, q):
            seen = set(); v = 1
            for _ in range(q - 1):
                seen.add(v); v = mul0(v, cand)
            if len(seen) == q - 1: gen = cand; break
        exp = [0] * (2 * (q - 1)); log = [0] * q; v = 1
        for i in range(q - 1):
            exp[i] = v; log[v] = i; v = mul0(v, gen)
        for i in range(q - 1, 2 * (q - 1)): exp[i] = exp[i - (q - 1)]
        def mul(a, b):
            return 0 if a == 0 or b == 0 else exp[log[a] + log[b]]
        def trace(a):
            t = 0; x = a
            for _ in range(k):
                t ^= x; x = mul(x, x)
            return t
        cnt = 1  # infinity
        for y in range(q):
            s = 0; yp = 1
            for _ in range(25):
                yp = mul(yp, y); s ^= yp
            if trace(s) == 0: cnt += 2
        out.append(cnt)
    return out

cnt = point_counts()
print("#C(F_{2^k}) k=1..12:", cnt, flush=True)
g = 12
s = [Fraction(2**k + 1 - cnt[k - 1]) for k in range(1, g + 1)]
e = [Fraction(1)]
for k in range(1, g + 1):
    e.append(sum(((-1)**(i - 1)) * e[k - i] * s[i - 1] for i in range(1, k + 1)) / k)
coef = [((-1)**i) * e[i] for i in range(g + 1)]
full = coef[:]
for j in range(g + 1, 2 * g + 1):
    full.append(Fraction(2)**(j - g) * coef[2 * g - j])
assert all(c.denominator == 1 for c in full)
print("L(T) coeffs:", [int(c) for c in full])
NJ = int(sum(full)); print("#J(F2) = L(1) =", NJ, "= 7*523:", NJ == 7 * 523)
assert NJ == 3661

# ---------- 2. Char-2 Cantor: order of D0, D5 = 3165 D0 ----------
def fdeg(a): return a.bit_length() - 1
def fmul(a, b):
    r = 0
    while b:
        if b & 1: r ^= a
        b >>= 1; a <<= 1
    return r
def fdivmod(a, b):
    q = 0; db = fdeg(b)
    while a and fdeg(a) >= db:
        k = fdeg(a) - db; q ^= 1 << k; a ^= b << k
    return q, a
def fmod(a, b): return fdivmod(a, b)[1]
def fdiv(a, b):
    q, r = fdivmod(a, b); assert r == 0; return q
def fxgcd(a, b):
    if b == 0: return a, 1, 0
    q, r = fdivmod(a, b); d, s_, t_ = fxgcd(b, r)
    return d, t_, s_ ^ fmul(q, t_)
SF2 = sum(1 << i for i in range(1, 26))
def fvalid(D):
    a, b = D
    return fdeg(b) < fdeg(a) <= 12 and fmod(fmul(b, b) ^ b ^ SF2, a) == 0
def fadd(D1, D2):
    a1, b1 = D1; a2, b2 = D2
    d1, s1, s2 = fxgcd(a1, a2)
    d, c1, c2 = fxgcd(d1, b1 ^ b2 ^ 1)
    A = fdiv(fmul(a1, a2), fmul(d, d))
    num = fmul(fmul(c1, s1), fmul(a1, b2)) ^ fmul(fmul(c1, s2), fmul(a2, b1)) \
        ^ fmul(c2, fmul(b1, b2) ^ SF2)
    B = fmod(fdiv(num, d), A) if A != 1 else 0
    a, b = A, B
    while fdeg(a) > 12:
        ap = fdiv(fmul(b, b) ^ b ^ SF2, a)
        bp = fmod(b ^ 1, ap) if ap != 1 else 0
        a, b = ap, bp
    return (a, 0 if a == 1 else fmod(b, a))
def fneg(D):
    a, b = D; return (a, fmod(b ^ 1, a) if a != 1 else 0)
def fsmul(n, D):
    R = (1, 0); base = D
    if n < 0: n = -n; base = fneg(base)
    while n:
        if n & 1: R = fadd(R, base)
        base = fadd(base, base); n >>= 1
    return R
D0f2 = (0b10, 0); D5f2 = (0b11111, 1)
assert fvalid(D0f2) and fvalid(D5f2)
print("7*D0 in J(F2): a =", bin(fsmul(7, D0f2)[0]), "(!= identity)")
print("523*D0 deg a =", fdeg(fsmul(523, D0f2)[0]), "(!= identity)")
print("3661*D0 =", fsmul(3661, D0f2), "=> ord(D0) = 3661")
assert fsmul(7, D0f2) != (1, 0) and fsmul(523, D0f2) != (1, 0)
assert fsmul(3661, D0f2) == (1, 0)
step = 61; baby = {}; cur = (1, 0)
for j in range(step):
    baby.setdefault(cur, j); cur = fadd(cur, D0f2)
factor = fneg(fsmul(step, D0f2)); cur = D5f2; logD5 = None
for k in range(step + 2):
    if cur in baby:
        logD5 = k * step + baby[cur]; break
    cur = fadd(cur, factor)
print("BSGS log_{D0}(D5) in J(F2) =", logD5)
assert logD5 == 3165 and fsmul(3165, D0f2) == D5f2
print("relations alpha*D0+beta*D5=0 in J(F2) iff alpha+3165*beta=0 mod 3661")
for alpha, beta in [(-71, 22), (165, 52)]:
    print(f"  ({alpha},{beta}): alpha+3165*beta = {alpha + 3165*beta}"
          f" = {((alpha + 3165*beta)//3661)}*3661")
    assert fsmul(alpha, D0f2) == fneg(fsmul(beta, D5f2)) or \
        fadd(fsmul(alpha, D0f2), fsmul(beta, D5f2)) == (1, 0)

# ---------- 3. Cantor over Q (PARI), Ea and Eb ----------
F = pari("1+4*sum(i=1,25,x^i)"); G = 12
def deg(p): return int(pari.poldegree(p))
def coeffs(p): return [Fraction(str(p[i])) for i in range(deg(p) + 1)]
def v2(fr):
    if fr == 0: return 999
    n, d, v = abs(fr.numerator), fr.denominator, 0
    while n % 2 == 0: n //= 2; v += 1
    while d % 2 == 0: d //= 2; v -= 1
    return v
def newton(a):
    pts = [(i, v2(c)) for i, c in enumerate(coeffs(a)) if c != 0]; hull = []
    for p in pts:
        while len(hull) >= 2:
            (x1, y1), (x2, y2) = hull[-2], hull[-1]
            if (y2 - y1) * (p[0] - x2) >= (p[1] - y2) * (x2 - x1): hull.pop()
            else: break
        hull.append(p)
    return [(x2 - x1, Fraction(y1 - y2, x2 - x1))
            for (x1, y1), (x2, y2) in zip(hull, hull[1:])]
def cantor(D1, D2, label=""):
    t = time.time(); a1, b1 = D1; a2, b2 = D2
    if a1 == a2 and b1 == b2:
        s1, s2, d1 = pari(1), pari(0), a1
    else:
        gg = pari.gcdext(a1, a2); s1, s2, d1 = gg[0], gg[1], gg[2]
        lc = d1[deg(d1)]; d1 = d1 / lc; s1 = s1 / lc; s2 = s2 / lc
    gg = pari.gcdext(d1, b1 + b2); c1, c2, d = gg[0], gg[1], gg[2]
    lc = d[deg(d)]; d = d / lc; c1 = c1 / lc; c2 = c2 / lc
    assert deg(d) == 0, (label, "d != 1")
    A = a1 * a2
    num = c1 * s1 * a1 * b2 + c1 * s2 * a2 * b1 + c2 * (b1 * b2 + F)
    B = num % A
    reds = []; a, b = A, B
    while deg(a) > G:
        Qr = pari.divrem(F - b * b, a); Q = Qr[0]; assert Qr[1] == 0
        ap = Q / Q[deg(Q)]; bp = (-b) % ap
        reds.append((deg(a), deg(ap))); a, b = ap, bp
    ca, cb = coeffs(a), coeffs(b)
    print(f" {label}: {time.time()-t:.1f}s deg{deg(a)}/{deg(b)} reds{reds} "
          f"digits a{max(len(str(abs(c.numerator))) for c in ca)}"
          f"/{max(len(str(c.denominator)) for c in ca)} "
          f"b{max(len(str(abs(c.numerator))) for c in cb)}"
          f"/{max(len(str(c.denominator)) for c in cb)}", flush=True)
    return (a, b)
def valid(D):
    a, b = D
    return deg(b) < deg(a) and (b * b - F) % a == 0 and a[deg(a)] == 1
# shared binary powers
D0 = (pari("x"), pari("1")); D5 = (pari("1+x+x^2+x^3+x^4"), pari("-1"))
assert valid(D0) and valid(D5)
powers = {}
for name, D, maxk in [("a", D0, 128), ("b", D5, 32)]:
    cache = {1: D}; k = 1
    while k * 2 <= maxk:
        cache[k * 2] = cantor(cache[k], cache[k], f"{name}{k}+{name}{k}"); k *= 2
    powers[name] = cache
def smul(n, name):
    cache = powers[name]; cur = None; cn = 0
    for bit in sorted(cache, reverse=True):
        if abs(n) & bit:
            if cur is None: cur, cn = cache[bit], bit
            else: cur = cantor(cur, cache[bit], f"{name}{cn}+{name}{bit}"); cn += bit
    if n < 0: cur = (cur[0], -cur[1])
    return cur
Es = {}
for label, alpha, beta in [("Ea", -71, 22), ("Eb", 165, 52)]:
    E = cantor(smul(alpha, "a"), smul(beta, "b"), f"{label} sum")
    a, b = E; ca, cb = coeffs(a), coeffs(b); Es[label] = (ca, cb)
    print(f"{label}=({alpha},{beta}) valid={valid(E)} deg{deg(a)}/{deg(b)} "
          f"digits a{max(len(str(abs(c.numerator))) for c in ca)} "
          f"b{max(len(str(abs(c.numerator))) for c in cb)}")
    print(f" {label} v2(a)={[v2(c) for c in ca]}")
    print(f" {label} v2(b)={[v2(c) for c in cb]}")
    nw = newton(a)
    print(f" {label} newton (mult,root v2)={[(m, str(v)) for m, v in nw]}")
    assert all(v != 0 for _, v in nw), "unit root: tiny decomposition fails"

# ---------- 4. Tiny integrals ----------
PREC = 220; O = pari(f"O(2^{PREC})")
def pad(fr): return pari(f"({fr.numerator}/{fr.denominator})") + O
def val(x): return int(pari.valuation(x, 2))
def modk(x, k): return int(pari.lift(x + pari(f"O(2^{k})")))
M = 180
h = [Fraction(0)] * (M + 1); h[0] = Fraction(1)
cc = [Fraction(0)] * (M + 1); cc[0] = Fraction(1)
for nn in range(1, M + 1):
    rest = sum(h[i] * h[nn - i] for i in range(1, nn))
    target = -4 * sum(cc[nn - s] for s in range(1, 26) if nn - s >= 0)
    h[nn] = (target - rest) / 2; cc[nn] = target
assert all(x.denominator == 1 for x in h)
print("h_n (1/H coeffs)[:8] =", [int(x) for x in h[:8]])
hpad = [pad(x) for x in h]
def ecoeff(j, m):
    N = m + j - 11
    if N < 0: return Fraction(0)
    tot = Fraction(0)
    for k in range(N // 25 + 1):
        inner = sum(comb(k, s) * 3**(k - s) * (-1)**(N - 25 * k - s)
                    * comb(m + 1, N - 25 * k - s)
                    for s in range(k + 1) if 0 <= N - 25 * k - s <= m + 1)
        tot += Fraction(comb(m + k, k), 4**k) * inner
    return -tot
EMAX = 620
epad = [[pad(ecoeff(j, m)) for m in range(EMAX + 1)] for j in range(12)]
print("ecoeff e_{11,m} m=0..5:", [str(ecoeff(11, m)) for m in range(6)],
      " e_{0,11} =", ecoeff(0, 11))
def tiny_for_E(ca, cb, label):
    Dd = 1
    for c_ in ca: Dd = lcm(Dd, c_.denominator)
    aint = [int(c_ * Dd) for c_ in ca]
    pol = "+".join(f"({v})*x^{i}" for i, v in enumerate(aint))
    pari(f"Ffac=factorpadic({pol},2,{PREC})")
    n = int(pari.matsize(pari("Ffac"))[0]); facs = []
    for i in range(1, n + 1):
        f = pari(f"Ffac[{i},1]"); facs.append((int(pari.poldegree(f)), f))
    print(label, "factorpadic degrees", [d for d, _ in facs], flush=True)
    bpad = [pad(c_) for c_ in cb]
    roots = []; signs = []
    for d, f in facs:
        if d == 1:
            root = -f[0] / f[1]; roots.append(root)
            bv = sum(bpad[k] * root**k for k in range(12))
            signs.append(1 if val(bv - 1) > 1 else -1)
            print(label, f"affine root val={val(root)} mod4096={modk(root,12)} "
                         f"sign={signs[-1]}")
    print(label, "affine sign sum (centre coeff) =", sum(signs))
    assert sum(signs) == 0
    taus = []
    for d, f in facs:
        if d > 1:
            rv = Fraction(val(f[0]) - val(f[d]), d)
            print(label, f"inf factor deg{d} root val={rv} "
                         f"coeff vals={[val(f[i]) for i in range(d+1)]}")
            assert rv < 0
            gg = [f[d - i] / f[0] for i in range(d + 1)]  # gamma=1/beta, monic
            p = [pari(0) + O] * d; p[0] = pari(d) + O
            for k in range(1, d):
                p[k] = -(sum(gg[d - i] * p[k - i] for i in range(1, k)) + k * gg[d - k])
            def reduce_el(el):
                el = list(el) + [pari(0) + O] * max(0, d - len(el))
                for k in range(len(el) - 1, d - 1, -1):
                    coef = el[k]
                    if coef != 0:
                        for i in range(d): el[k - d + i] -= coef * gg[i]
                return el[:d]
            def mul_el(A, B):
                r = [pari(0) + O] * (2 * d - 1)
                for i, x in enumerate(A):
                    for j, y in enumerate(B): r[i + j] += x * y
                return reduce_el(r)
            Bstar = [bpad[11 - i] if 0 <= 11 - i < 12 else pari(0) + O
                     for i in range(12)]
            t_el = reduce_el([pari(0) + O, pari(0) + O] + [x / 2 for x in Bstar])
            print(label, "t coeff vals (gamma basis)", [val(x) for x in t_el])
            t2 = mul_el(t_el, t_el); tau = {}; tp = t_el
            for e_ in range(1, 2 * EMAX + 2, 2):
                tau[e_] = sum(tp[i] * p[i] for i in range(d))
                tp = mul_el(tp, t2)
            taus.append(tau)
            print(label, "tau vals odd e<=15", [val(tau[e_]) for e_ in range(1, 16, 2)])
    def compute(ta, ti):
        out = []
        for j in range(12):
            Taff = sum(signs[i] * sum(hpad[nn] * roots[i]**(nn + j + 1) / (nn + j + 1)
                                      for nn in range(ta + 1))
                       for i in range(len(roots)))
            Tinf = sum(epad[j][m] * sum(tau[2 * m + 1] for tau in taus) / (2 * m + 1)
                       for m in range(ti + 1)) if taus else pari(0) + O
            out.append((Taff, Tinf, Taff + Tinf))
        return out
    R1 = compute(120, 550); R = compute(140, 620)
    for j in range(12):
        print(f"{label} j={j} vals aff/inf/T={val(R[j][0])}/{val(R[j][1])}/"
              f"{val(R[j][2])} Tmod2^64={modk(R[j][2],64)} "
              f"aff32={modk(R[j][0],32)} inf32={modk(R[j][1],32)}")
    print(label, "trunc agree T mod64",
          all(modk(R1[j][2], 64) == modk(R[j][2], 64) for j in range(12)),
          "components mod32",
          all(modk(R1[j][c_], 32) == modk(R[j][c_], 32)
              for j in range(12) for c_ in range(2)))
    assert all(modk(R1[j][2], 64) == modk(R[j][2], 64) for j in range(12))
    return R
Ta = tiny_for_E(*Es["Ea"], "Ta")
Tb = tiny_for_E(*Es["Eb"], "Tb")

# ---------- 5. Solve for L, L5; validate ----------
Lknown = [14, 6, 28, 28, 8, 28, 4, 4, 28, 24, 26, 4]
L5known = [14, 10, 2, 0, 4, 16, 8, 22, 30, 6, 18, 12]
print("check Ta=-71L+22L5 mod32:",
      all(modk(Ta[j][2], 5) == (-71 * Lknown[j] + 22 * L5known[j]) % 32
          for j in range(12)))
print("check Tb=165L+52L5 mod32:",
      all(modk(Tb[j][2], 5) == (165 * Lknown[j] + 52 * L5known[j]) % 32
          for j in range(12)))
inv3661 = pow(3661, -1, 1 << 64)
L64 = [((11 * modk(Tb[j][2], 64) - 26 * modk(Ta[j][2], 64)) * inv3661) % (1 << 64)
       for j in range(12)]
# L5 = (165 Ta + 71 Tb)/7322: numerator even, use T mod 2^65
L5_64 = []
for j in range(12):
    num = (165 * modk(Ta[j][2], 65) + 71 * modk(Tb[j][2], 65)) % (1 << 65)
    assert num % 2 == 0
    L5_64.append(((num // 2) * inv3661) % (1 << 64))
print("L mod2^64 =", L64)
print("L5 mod2^64 =", L5_64)
print("L mod32 =", [x % 32 for x in L64], "matches level4:", [x % 32 for x in L64] == Lknown)
print("L5 mod32 =", [x % 32 for x in L5_64], "matches level4:", [x % 32 for x in L5_64] == L5known)
def v2int(x):
    v = 0
    while x % 2 == 0 and v < 64: x //= 2; v += 1
    return v
print("v2(L) =", [v2int(x) for x in L64], "(expected [1,1,2,2,3,2,2,2,2,3,1,2])")
print("v2(L5) =", [v2int(x) for x in L5_64])
assert [x % 32 for x in L64] == Lknown and [x % 32 for x in L5_64] == L5known
assert [v2int(x) for x in L64] == [1, 1, 2, 2, 3, 2, 2, 2, 2, 3, 1, 2]
print("DONE")
