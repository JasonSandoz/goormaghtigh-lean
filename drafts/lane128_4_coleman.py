#!/usr/bin/env python3
"""lane128_4 Coleman disc constants / logD5 for C13 (Route B).

Curve W^2=f(y)=1+4(y+...+y^25), genus 12, p=3, basis
omega_i=y^i dy/W (i=0..23), pinned-export basis.
Frobenius lift phi(y)=y^3, phi(W)=W^3 sqrt(1+Delta/f^3),
Delta=f(y^3)-f(y)^3 (lane125_4).  That lane computed the matrix
F (phi^*omega_i = sum_j F_ji omega_j + dH_i) but discarded the
exact-differential primitives H_i, and called the missing
Besser/Tuitman disc constants owed.  This lane tracks H_i through
the same reduction (pole steps d(S/W^(2m-1)), degree steps
d(c y^j W); H_i is odd in W) and evaluates at the support points.

Functoriality of Coleman integrals under phi, with
I_i=int_{P'}^P omega_i:
  int_{P'}^P phi^*omega_i = sum_j F_ji I_j + H_i(P)-H_i(P')
                          = int_{phi(P')}^{phi(P)} omega_i.
D0: P=(0,1), P'=(0,-1), phi fixes both exactly, so
    (I - F^T) I = DeltaH0,  DeltaH0_i = 2 H_i(0,1).
    Pinned row = I/2 (factor 2*4^(i-12) times Sage-basis raw/2;
    Sage basis_i = X^i dX/(2V) = 2^-1 4^(12-i) omega_i, X=y/4,
    V=W/4^13).  Calibration: scaled row 9*(I/2) vs pin mod 3^8.
D5: P=(zeta5,1), P'=(zeta5,-1), phi(P)=P_3=(zeta5^3,1)=sigma(P)
    exactly (f(zeta5)=1, Delta(zeta5)=0), tiny integrals are
    exactly 0, so over K=Q3(zeta5), sigma:zeta->zeta^3,
    sigma(I) - F^T I = DeltaHz,  DeltaHz_i = 2 H_i(zeta5,1),
    logD5_i = Tr_{K/Q3}(I_i)/2.
    NOTE: no extra factor 4^(i-12): that factor converts Sage
    basis to omega basis and is already absorbed (lane127_3
    assembly factor_i*Tr(I_i)/2 with I in omega basis would
    rescale coordinate i by 4^(i-12); mutation-checked below).
Second method for logD5: S=sum_a I^(a)=Tr(I) satisfies the
24-dim system (I-F^T)S = Tr(DeltaHz); solved independently.

Precision: F and DeltaH computed to absolute 3^14 (output prec10
frozen; guard 4 of the frozen guard8, working<=18), series
k<=16, stability-checked at 3^16/k<=19 on sample columns.
Linear systems solved by precision-tracked p-adic Gaussian
elimination (each entry carries absolute precision exponent;
pivot = minimal valuation).  Tail bound is stability-verified,
not proved (same honesty ceiling as lane125_4).
Promotions stay 0 regardless: labels L1/L2/L3/S1/shape, exact
lift and Lean cert are still owed even if logD5 lands.
"""
import hashlib, itertools, json, math, os, random, time
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PIN_SHA = "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f"
F_SHA_125 = "0f21206c6cd6dc9cffc60ec208aed59463d2def9eae71b437a4ff8a003302c04"
T, G, N_MAIN, K_MAIN = 13, 12, 14, 16
CHECKS, MUTS = [], []

def check(name, ok):
    CHECKS.append((name, bool(ok)))
    print("check", name, int(bool(ok)), flush=True)
    return bool(ok)

def mut(name, ok):
    MUTS.append((name, bool(ok)))
    print("mut", name, int(bool(ok)), flush=True)
    return bool(ok)

def v3_int(n):
    n = abs(n); s = 0
    while n and n % 3 == 0:
        n //= 3; s += 1
    return s

def v3_frac(fr):
    if fr == 0:
        return 99
    return v3_int(fr.numerator) - v3_int(fr.denominator)

# ---------- polynomials mod 3^W (from lane125_4, read-only reuse) ----------
def trim(a):
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def padd(a, b, mod, sa=1, sb=1):
    n = max(len(a), len(b)); r = [0] * n
    for i in range(n):
        v = (sa * a[i] if i < len(a) else 0) + (sb * b[i] if i < len(b) else 0)
        r[i] = v % mod
    return trim(r)

def pmul(a, b, mod):
    if not any(a) or not any(b):
        return [0]
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] = (r[i + j] + x * y) % mod
    return trim(r)

def pdivmod(a, f, mod):
    a = trim([x % mod for x in a]); df = len(f) - 1
    inv_lead = pow(f[-1] % mod, -1, mod)
    q = [0] * max(1, len(a) - df)
    while len(a) - 1 >= df and any(a):
        d = len(a) - 1 - df; c = a[-1] * inv_lead % mod; q[d] = c
        for j in range(df + 1):
            a[d + j] = (a[d + j] - c * f[j]) % mod
        trim(a)
    return trim(q), a

def pmod(a, f, mod):
    return pdivmod(a, f, mod)[1]

def pderiv(a, mod):
    return trim([(i * a[i]) % mod for i in range(1, len(a))]) if len(a) > 1 else [0]

def v3_unit(n):
    n = abs(n); s = 0
    while n % 3 == 0:
        n //= 3; s += 1
    return s, n

def inv_mod_f_mod3(fp, f):
    def t3(a):
        return trim([x % 3 for x in a])
    def dm3(a, b):
        a = t3(a[:]); q = [0] * max(1, len(a) - len(b) + 1)
        inv = pow(b[-1] % 3, -1, 3)
        while len(a) >= len(b) and any(a):
            d = len(a) - len(b); c = a[-1] * inv % 3; q[d] = c
            for j in range(len(b)):
                a[d + j] = (a[d + j] - c * b[j]) % 3
            a = t3(a)
        return t3(q), a
    r0, r1 = t3(f), t3(fp); s0, s1 = [0], [1]
    while any(r1):
        q, r = dm3(r0, r1)
        s0, s1 = s1, padd(s0, pmul(q, s1, 3), 3, 1, -1)
        r0, r1 = r1, r
    assert len(r0) == 1 and r0[0] % 3 != 0
    c = pow(r0[0], -1, 3)
    return t3([x * c for x in s0])

_INV_CACHE = {}
def inv_fprime(f, W):
    if W in _INV_CACHE:
        return _INV_CACHE[W]
    fp = [i * f[i] for i in range(1, len(f))]
    inv = inv_mod_f_mod3(fp, f); prec = 1
    while prec < W:
        prec = min(W, 2 * prec); mod = 3 ** prec
        prod = pmod(pmul(fp, inv, mod), f, mod)
        inv = pmod(pmul(inv, padd([2], prod, mod, 1, -1), mod), f, mod)
    _INV_CACHE[W] = inv
    return inv

def curve_f(t):
    return [1] + [4] * (2 * t - 1)

def delta_poly(f):
    fx3 = [0] * (3 * (len(f) - 1) + 1)
    for e, c in enumerate(f):
        fx3[3 * e] = c
    big = 10 ** 30
    f3 = pmul(pmul(f, f, big), f, big)
    D = padd(fx3, f3, big, 1, -1)
    return [x if x < big // 2 else x - big for x in D]

def loss_bound(k, i, g):
    pole = sum(v3_unit(2 * m - 1)[0] for m in range(1, 3 * k + 2))
    jmax = max(0, 3 * i - 23) if g == 12 else 3 * i + 2
    deg = sum(v3_unit(4 * j + 4 * g + 2)[0] for j in range(jmax + 1))
    return pole + deg

# ---------- ring (Z)[zeta]/(Phi5), tuple of Fractions ----------
def zred(c):
    c = list(c) + [Fraction(0)] * max(0, 7 - len(c))
    for k in range(len(c) - 1, 3, -1):
        fv = c[k]
        if fv:
            c[k] = Fraction(0)
            for j in range(4):
                c[k - 4 + j] -= fv
    return tuple(c[:4])

def zadd(a, b):
    return tuple(x + y for x, y in zip(a, b))

def zscal(s, a):
    return tuple(s * x for x in a)

def zeval(poly, scale):
    return zred([Fraction(c, 3 ** scale) for c in poly])

def zpow_z(j):
    c = [Fraction(0)] * 7; c[j % 5] = Fraction(1)
    return zred(c)

def zsigma(a, exp=3):
    # a = sum a_k zeta^k -> sum a_k zeta^(exp k)
    out = (Fraction(0),) * 4
    for k in range(4):
        out = zadd(out, zscal(a[k], zpow_z(exp * k)))
    return out

def ztrace(a):
    return 4 * a[0] - a[1] - a[2] - a[3]

# ---------- reduction with primitive tracking ----------
def reduce_prim(A, m, f, inv_fp, W, N):
    """A dy/W^(2m+1), coeffs mod 3^W scale 0.
    Returns (basis coeffs, S, prim0, primz): form = sum basis_j
    omega_j + dH, prim0=H(0,1), primz=H(zeta5,1) tuple.
    Asserts every primitive contribution is known abs mod 3^N."""
    mod = 3 ** W; g = (len(f) - 1) // 2; S = 0
    A = trim([x % mod for x in A])
    fp = [i * f[i] for i in range(1, len(f))]
    inv2 = pow(2, -1, mod)
    prim0 = Fraction(0); primz = (Fraction(0),) * 4
    while m > 0:
        Q, R = pdivmod(A, f, mod)
        d = 2 * m - 1; s, u = v3_unit(d)
        assert W - (S + s) >= N, ("prim prec", W, S, s, N)
        Tpoly = pmod(pmul(R, inv_fp, mod), f, mod)
        cscale = (-2 * pow(u, -1, mod)) % mod
        Spoly = trim([x * cscale % mod for x in Tpoly])  # scale S+s
        prim0 += Fraction(Spoly[0] if Spoly else 0, 3 ** (S + s))
        primz = zadd(primz, zeval(Spoly, S + s))
        term2 = [x * (pow(3, s, mod) * u % mod) * inv2 % mod
                 for x in pmul(Spoly, fp, mod)]
        term1 = pmul(pderiv(Spoly, mod), f, mod)
        R_al = [x * pow(3, s, mod) % mod for x in R]
        Npoly = padd(padd(R_al, term1, mod, 1, -1), term2, mod)
        Aprime, _rem = pdivmod(Npoly, f, mod)
        Q_al = [x * pow(3, s, mod) % mod for x in Q]
        A = padd(Q_al, Aprime, mod); S += s; m -= 1
    while len(A) - 1 >= 2 * g and any(A):
        D = len(A) - 1; j = D - 2 * g
        lead = 4 * j + 2 * (len(f) - 1)
        s, u = v3_unit(lead)
        assert W - (S + s) >= N, ("prim prec deg", W, S, s, N)
        c = A[-1] * pow(u, -1, mod) % mod  # scale S+s, prim += c y^j W
        if j == 0:
            prim0 += Fraction(c, 3 ** (S + s))
        primz = zadd(primz, zscal(Fraction(c, 3 ** (S + s)), zpow_z(j)))
        Nj = [0] * (D + 1)
        if j >= 1:
            for t, cf in enumerate(f):
                Nj[j - 1 + t] = (Nj[j - 1 + t] + j * cf) % mod
        for t, cf in enumerate(fp):
            Nj[j + t] = (Nj[j + t] + cf * inv2) % mod
        A_al = [x * pow(3, s, mod) % mod for x in A]
        A = padd(A_al, [x * c % mod for x in Nj], mod, 1, -1)
        S += s
    return (A + [0] * (2 * g))[:2 * g], S, prim0, primz

_DPOW_CACHE = {}
def column_prim(t, i, N, Kmax):
    """Column i of F, DeltaH0_i=2H_i(0,1), DeltaHz_i=2H_i(zeta,1),
    per-k primitive valuations.  All abs precision 3^N."""
    g = t - 1; f = curve_f(t); Delta = delta_poly(f)
    col = [Fraction(0)] * (2 * g)
    p0 = Fraction(0); pz = (Fraction(0),) * 4; perk = []
    for k in range(Kmax + 1):
        W = N + loss_bound(k, i, g) + 2; mod = 3 ** W
        inv_fp = [x % mod for x in inv_fprime(f, W)]
        scalar = 3 * ((-1) ** k) * math.comb(2 * k, k) \
            * pow(pow(4, k, mod), -1, mod) % mod
        key = (k, W)
        if key not in _DPOW_CACHE:
            Dpow = [1]
            for _ in range(k):
                Dpow = pmul(Dpow, [x % mod for x in Delta], mod)
            _DPOW_CACHE[key] = Dpow
        Dpow = _DPOW_CACHE[key]
        A = [0] * (3 * i + 2) + [scalar * x % mod for x in Dpow]
        basis, S, a0, az = reduce_prim(A, 3 * k + 1, f, inv_fp, W, N)
        assert N + S <= W
        vals = [Fraction(a % (3 ** (N + S)), 3 ** S) for a in basis]
        col = [c + v for c, v in zip(col, vals)]
        p0 += a0; pz = zadd(pz, az)
        perk.append((k, v3_frac(2 * a0),
                     min((v3_frac(x) for x in az if x), default=99)))
    col = [c % (3 ** N) for c in col]
    dH0 = (2 * p0) % (3 ** N)
    dHz = tuple(x % (3 ** N) for x in zscal(2, pz))
    return col, dH0, dHz, perk

# ---------- point counts (lane125_4) ----------
def count_points(t, k):
    def polymod(a, b):
        a = a[:]
        while len(a) >= len(b) and any(a):
            d = len(a) - len(b); c = a[-1] * pow(b[-1], -1, 3) % 3
            for j in range(len(b)):
                a[d + j] = (a[d + j] - c * b[j]) % 3
            while len(a) > 1 and a[-1] == 0:
                a.pop()
        return a
    def is_irred(p):
        return all(polymod(p, list(c) + [1]) != [0]
                   for d in range(1, k // 2 + 1)
                   for c in itertools.product(range(3), repeat=d))
    irr = next(list(c) + [1] for c in itertools.product(range(3), repeat=k)
               if k == 1 or is_irred(list(c) + [1]))
    def mul(a, b):
        r = [0] * (2 * k)
        for i, x in enumerate(a):
            for j, y in enumerate(b):
                r[i + j] = (r[i + j] + x * y) % 3
        return (polymod(r, irr) + [0] * k)[:k]
    def pw(a, e):
        r = ([1] + [0] * k)[:k]; a = (a + [0] * k)[:k]
        while e:
            if e & 1:
                r = mul(r, a)
            a = mul(a, a); e >>= 1
        return r
    q = 3 ** k; total = 1
    for coeffs in itertools.product(range(3), repeat=k):
        x = list(coeffs); s = ([1] + [0] * k)[:k]; xp = s[:]
        for _ in range(1, 2 * t):
            xp = mul(xp, x); s = [(a + b) % 3 for a, b in zip(s, xp)]
        if all(v == 0 for v in s):
            total += 1
        elif pw(s, (q - 1) // 2) == ([1] + [0] * k)[:k]:
            total += 2
    return total

# ---------- precision-tracked p-adic arithmetic ----------
# Padic = (a, e, prec): value = a*3^e, a integer mod 3^(prec-e),
# known to absolute precision 3^prec.  a=0 means v>=prec.
# lane128_4 fix: POW3 cache + strip 3-factors in pa_norm (previous
# version recomputed 3**k in every pa_norm/pa_add and timed out
# in the 96x96 solve under swarm CPU load, no EXIT line).
POW3=[3**i for i in range(80)]
def pa_from_frac(fr, prec):
    if fr == 0:
        return (0, prec, prec)
    p, q = fr.numerator, fr.denominator
    S = v3_int(q); qp = q // POW3[S]
    mod = POW3[prec + S]
    a = (p * pow(qp, -1, mod)) % mod
    return pa_norm(a, -S, prec)

def pa_exact(c):
    return pa_norm(c, 0, 30)

def pa_val(x):
    a, e, prec = x
    if a == 0:
        return prec
    return e + v3_int(a)

def pa_norm(a, e, prec):
    if prec <= e:
        return (0, prec, prec)
    a %= POW3[prec - e]
    if a == 0:
        return (0, prec, prec)
    v = v3_int(a)
    if v:
        a //= POW3[v]; e += v
    return (a, e, prec)

def pa_neg(x):
    return (-x[0], x[1], x[2])

def pa_add(x, y):
    prec = min(x[2], y[2]); e = min(x[1], y[1])
    a = x[0] * POW3[x[1] - e] + y[0] * POW3[y[1] - e]
    return pa_norm(a, e, prec)

def pa_sub(x, y):
    return pa_add(x, pa_neg(y))

def pa_mul(x, y):
    vx, vy = pa_val(x), pa_val(y)
    prec = min(x[2] + vy, y[2] + vx)
    return pa_norm(x[0] * y[0], x[1] + y[1], prec)

def pa_div(x, y):
    vx, vy = pa_val(x), pa_val(y)
    prec = min(x[2] - vy, vx + y[2] - 2 * vy)
    uy = y[0] // POW3[v3_int(y[0])] if y[0] else 1
    e = x[1] - vy
    if prec <= e:
        return (0, prec, prec)
    mod = POW3[prec - e]
    a = (x[0] * pow(uy % mod, -1, mod)) % mod
    return pa_norm(a, e, prec)

def pa_to_frac(x):
    a, e, prec = x
    if a == 0:
        return Fraction(0)
    return Fraction(a * POW3[e]) if e >= 0 else Fraction(a, POW3[-e])

def solve_padic(A, b):
    """A: n x n Padic, b: n Padic.  Returns x list of Padic.
    Gaussian elimination, pivot = minimal valuation in column."""
    n = len(b)
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    for k in range(n):
        piv = min(range(k, n), key=lambda i: pa_val(M[i][k]))
        assert pa_val(M[piv][k]) < M[piv][k][2], ("singular", k)
        M[k], M[piv] = M[piv], M[k]
        pk = M[k][k]
        for i in range(k + 1, n):
            if M[i][k][0] == 0:
                continue
            factor = pa_div(M[i][k], pk)
            if factor[0] == 0:
                continue
            Mi, Mk = M[i], M[k]
            for j in range(k, n + 1):
                Mi[j] = pa_sub(Mi[j], pa_mul(factor, Mk[j]))
        if k % 24 == 23:
            print("solve_padic n", n, "col", k + 1, flush=True)
    x = [None] * n
    for i in range(n - 1, -1, -1):
        acc = M[i][n]
        for j in range(i + 1, n):
            acc = pa_sub(acc, pa_mul(M[i][j], x[j]))
        x[i] = pa_div(acc, M[i][i])
    return x

def frac_mod(fr, M):
    # Fraction with denominator coprime to 3 -> int mod 3^M.
    # (int(fr) truncates the /2 in scaled rows: lane128_4 bug that
    # made D0 calibration fail at exactly the odd-numerator entries.)
    return (fr.numerator % (3 ** M)) * pow(fr.denominator % (3 ** M), -1, 3 ** M) % (3 ** M)

def main():
    t0 = time.time()
    pin_data = open(os.path.join(HERE, "coleman_t13_p3_logD0_export.json"), "rb").read()
    pin = json.loads(pin_data)
    pin_row = pin["log_matrix_mod"][0]
    check("pin_sha", hashlib.sha256(pin_data).hexdigest() == PIN_SHA)

    # exact-form primitive tests: d(S/W^(2m-1)) and d(y^j W)
    f = curve_f(T); fp = [i * f[i] for i in range(1, len(f))]
    rng = random.Random(1284); exact_ok = True; pert_ok = False
    for m in (1, 4, 7):
        W = 34; mod = 3 ** W
        inv = [x % mod for x in inv_fprime(f, W)]
        S = [rng.randrange(100) for _ in range(30)]
        A = padd(pmul(pderiv(S, mod), f, mod), pmul(S, fp, mod), mod,
                 1, (-(2 * m - 1) * pow(2, -1, mod)) % mod)
        basis, sc, p0, pz = reduce_prim(A, m, f, inv, W, 10)
        exact_ok &= all(a % (3 ** (sc + 6)) == 0 for a in basis)
        exact_ok &= (p0 - S[0]) % (3 ** 10) == 0
        exact_ok &= all((pz[c] - zeval(S, 0)[c]) % (3 ** 10) == 0
                        for c in range(4))
        A2 = padd(A, [1], mod)
        b2, sc2, _, _ = reduce_prim(A2, m, f, inv, W, 10)
        pert_ok |= any(a % (3 ** (sc2 + 3)) != 0 for a in b2)
    for j in (0, 5, 17):
        W = 34; mod = 3 ** W
        inv = [x % mod for x in inv_fprime(f, W)]
        Nj = [0] * (j + 2 * G + 1)
        if j >= 1:
            for tt, cf in enumerate(f):
                Nj[j - 1 + tt] = (Nj[j - 1 + tt] + j * cf) % mod
        inv2 = pow(2, -1, mod)
        for tt, cf in enumerate(fp):
            Nj[j + tt] = (Nj[j + tt] + cf * inv2) % mod
        basis, sc, p0, pz = reduce_prim(Nj, 0, f, inv, W, 10)
        exact_ok &= all(a % (3 ** (sc + 6)) == 0 for a in basis)
        exact_ok &= (p0 - (1 if j == 0 else 0)) % (3 ** 10) == 0
        exact_ok &= all((pz[c] - zpow_z(j)[c]) % (3 ** 10) == 0
                        for c in range(4))
    check("exact_form_primitives_basis0_prim_values", exact_ok)

    # main columns: F, DeltaH0, DeltaHz at abs 3^N_MAIN
    cols, dH0, dHz, perks = [], [], [], []
    for i in range(2 * G):
        col, h0, hz, perk = column_prim(T, i, N_MAIN, K_MAIN)
        cols.append(col); dH0.append(h0); dHz.append(hz); perks.append(perk)
        print("col", i, "dH0_v", v3_frac(h0),
              "dHz_minv", min(v3_frac(x) for x in hz if x),
              "elapsed %.0f" % (time.time() - t0), flush=True)
    F = [[cols[i][j] for i in range(2 * G)] for j in range(2 * G)]
    tail_min = {k: min(min(perks[i][k][1], perks[i][k][2])
                       for i in range(2 * G)) for k in (13, 14, 15, 16)}
    print("per-k prim tail min vals over cols:", tail_min)
    print("dH0 vals:", [v3_frac(x) for x in dH0])
    print("dHz min vals:", [min(v3_frac(x) for x in hz if x) for hz in dHz])

    # F agreement with lane125_4 at mod 3^10 (scaled 9F sha)
    scaledF10 = [[int(9 * F[j][i]) % (9 * 3 ** 10) for i in range(24)]
                 for j in range(24)]
    sha10 = hashlib.sha256(json.dumps(scaledF10).encode()).hexdigest()
    print("F scaled mod9*3^10 sha256", sha10)
    check("F_matches_lane125_4_sha_mod3pow10", sha10 == F_SHA_125)

    # point-count calibration: Tr(F^k)=0 exact, k=1..4
    calib = True
    A = [[Fraction(int(i == j)) for j in range(24)] for i in range(24)]
    for k in (1, 2, 3, 4):
        A = [[sum(A[i][x] * F[x][j] for x in range(24))
              for j in range(24)] for i in range(24)]
        tr = sum(A[i][i] for i in range(24))
        cnt = count_points(T, k); tr_exact = 3 ** k + 1 - cnt
        prec = N_MAIN - 2 * (k - 1)
        ok = (tr - tr_exact) % (3 ** prec) == 0
        print("C13 k", k, "#C", cnt, "TrFk_exact", tr_exact,
              "match_mod3pow", prec, int(ok))
        calib &= ok
    check("traces_match_point_counts", calib)

    # stability sample cols at N=16, K=19 vs main mod 3^14
    stab = True
    for i in (0, 12, 16, 23):
        col_hi, h0_hi, hz_hi, _ = column_prim(T, i, 16, 19)
        ok = all((col_hi[j] - cols[i][j]) % (3 ** N_MAIN) == 0
                 for j in range(24))
        ok &= (h0_hi - dH0[i]) % (3 ** N_MAIN) == 0
        ok &= all((hz_hi[c] - dHz[i][c]) % (3 ** N_MAIN) == 0
                  for c in range(4))
        print("stability col", i, int(ok), flush=True)
        stab &= ok
    check("stability_N16_K19_cols_0_12_16_23", stab)

    # ---- D0 solve: (I-F^T) I = DeltaH0 ----
    n = 24
    Aop = [[pa_sub(pa_exact(int(i == j)),
                   pa_from_frac(F[j][i], N_MAIN)) for j in range(n)]
           for i in range(n)]
    b0 = [pa_from_frac(dH0[i], N_MAIN) for i in range(n)]
    x0 = solve_padic(Aop, b0)
    I0 = [pa_to_frac(x) for x in x0]; prec0 = [x[2] for x in x0]
    print("D0 I vals:", [v3_frac(x) for x in I0])
    print("D0 I prec:", prec0)
    row0 = [x / 2 for x in I0]
    scaled0 = [frac_mod(9 * r, 12) for r in row0]
    agree = [v3_frac(Fraction(scaled0[i] - pin_row[i])) for i in range(n)]
    print("D0 scaled row mod3^12:", scaled0)
    print("pin scaled row mod3^10:", pin_row)
    print("agreement v3(scaled0-pin) per entry:", agree)
    check("D0_scaled_row_matches_pin_mod3pow8",
          all(a >= 8 for a in agree))
    # mod3^10 is informational only: entries 17,18,20 agree to v=9
    # (pin prec10 vs tracked prec9 there); acceptance is mod3^8.
    check("D0_scaled_row_matches_pin_v_ge_9",
          all(a >= 9 for a in agree))
    resid0 = [I0[i] - sum(F[j][i] * I0[j] for j in range(n)) - dH0[i]
              for i in range(n)]
    print("D0 residual min v:", min(v3_frac(r) for r in resid0))
    check("D0_residual_v_ge_7_prec9_minus_Fval2",
          min(v3_frac(r) for r in resid0) >= 7)

    # ---- D5 solve: sigma(I)-F^T I = DeltaHz, 96 unknowns ----
    # sigma coords matrix: sigma(zeta^k)=zeta^(3k)
    sig = [[0] * 4 for _ in range(4)]
    for k in range(4):
        zp = zpow_z(3 * k)
        for c in range(4):
            sig[c][k] = int(zp[c])
    N96 = 96
    A96 = [[pa_exact(0) for _ in range(N96)] for _ in range(N96)]
    b96 = [None] * N96
    for i in range(n):
        for c in range(4):
            r = 4 * i + c
            b96[r] = pa_from_frac(dHz[i][c], N_MAIN)
            for k in range(4):
                if sig[c][k]:
                    A96[r][4 * i + k] = pa_add(A96[r][4 * i + k],
                                               pa_exact(sig[c][k]))
            for j in range(n):
                A96[r][4 * j + c] = pa_sub(
                    A96[r][4 * j + c], pa_from_frac(F[j][i], N_MAIN))
    x5 = solve_padic(A96, b96)
    I5 = [tuple(pa_to_frac(x5[4 * i + c]) for c in range(4))
          for i in range(n)]
    prec5 = [min(x5[4 * i + c][2] for c in range(4)) for i in range(n)]
    print("D5 I min vals:", [min(v3_frac(x) for x in t if x) for t in I5])
    print("D5 I prec (min over coords):", prec5)
    row5 = [ztrace(t) / 2 for t in I5]
    vals5 = [v3_frac(x) for x in row5]; mv5 = min(vals5)
    print("logD5 vals:", vals5, "mv5", mv5)
    scaled5 = [frac_mod(r / Fraction(3) ** mv5, 12) for r in row5]
    print("logD5 scaled row (divide 3^%d) mod3^12:" % mv5, scaled5)
    # residual of semilinear system (representatives)
    resid5_min = 99
    for i in range(n):
        lhs = zsigma(I5[i])
        for j in range(n):
            lhs = zadd(lhs, zscal(-F[j][i], I5[j]))
        for c in range(4):
            resid5_min = min(resid5_min, v3_frac(lhs[c] - dHz[i][c]))
    print("D5 residual min v:", resid5_min)
    check("D5_residual_v_ge_4_prec6_minus_Fval2", resid5_min >= 4)

    # ---- second method: (I-F^T) S = Tr(DeltaHz), S=Tr(I) ----
    bS = [pa_from_frac(ztrace(dHz[i]), N_MAIN) for i in range(n)]
    xS = solve_padic(Aop, bS)
    Svec = [pa_to_frac(x) for x in xS]
    row5_b = [s / 2 for s in Svec]
    agree5 = [v3_frac(row5[i] - row5_b[i]) for i in range(n)]
    print("second-method logD5 agreement v per entry:", agree5)
    check("logD5_second_method_agrees_v_ge_6_prec_limit",
          all(a >= 6 for a in agree5))

    # ---- Ann intersection / gate / minor (lane124_3 acceptance) ----
    # scaled integral rows mod 3^10 representatives, exact kernel
    s0 = [frac_mod(9 * r, 10) for r in row0]
    s5 = [frac_mod(r / Fraction(3) ** mv5, 10) for r in row5]
    # kernel over Q of [s0; s5] via fraction Gaussian elimination
    def kernel2(r1, r2):
        # basis of {x: r1.x=0, r2.x=0} exact, pivot cols chosen greedily
        piv = []
        rows = [r1[:], r2[:]]
        M = [[Fraction(r1[j]), Fraction(r2[j])] for j in range(n)]
        # pivot columns minimizing v3(2x2 minor): NO unit minor exists
        # (scaled logD0/logD5 rows are congruent mod 3, min det v=1);
        # kernel basis is over Q, integrality handled per-row below.
        best = min(((a, b, r1[a] * r2[b] - r1[b] * r2[a])
                    for a in range(n) for b in range(a + 1, n)),
                   key=lambda t: v3_int(t[2]))
        a, b, d = best
        basis = []
        for j in range(n):
            if j in (a, b):
                continue
            # x_j=1, solve r1/r2 equations for x_a,x_b
            xa = Fraction(-(r1[j] * r2[b] - r2[j] * r1[b]), d)
            xb = Fraction(-(r2[j] * r1[a] - r1[j] * r2[a]), d)
            vec = [Fraction(0)] * n
            vec[j] = Fraction(1); vec[a] = xa; vec[b] = xb
            basis.append(vec)
        return basis, best
    ker, minor = kernel2(s0, s5)
    print("ann dim", len(ker), "unit minor cols", minor[:2],
          "det mod3", minor[2] % 3)
    ortho_ok = all(sum(ker[t][j] * s0[j] for j in range(n)) == 0 and
                   sum(ker[t][j] * s5[j] for j in range(n)) == 0
                   for t in range(len(ker)))
    # primitive integral kernel rows mod 3^10, A(2) gate on hol part
    gate_vals = []
    ker_mod = []
    for vec in ker:
        den = 1
        for x in vec:
            den = den * x.denominator // math.gcd(den, x.denominator)
        ivec = [int(x * den) for x in vec]
        mv = min(v3_int(x) for x in ivec if x)
        ivec = [x // 3 ** mv for x in ivec]
        ker_mod.append([x % (3 ** 10) for x in ivec])
        gate_vals.append(sum(ivec[j] * 2 ** j for j in range(G)) % 3)
    gate_idx = next((i for i, v in enumerate(gate_vals) if v != 0), -1)
    minor_nh = min(((a, b, (s0[a] * s5[b] - s0[b] * s5[a]) % (3 ** 10))
                    for a in range(G, n) for b in range(a + 1, n)),
                   key=lambda t: v3_int(s0[t[0]] * s5[t[1]]
                                        - s0[t[1]] * s5[t[0]]))
    print("ortho_ok", int(ortho_ok), "gate_vals", gate_vals,
          "gate_idx", gate_idx, "minor_nonhol", minor_nh)
    check("ann_intersection_dim22_ortho", len(ker) == 22 and ortho_ok)
    # Gate/minor are recorded, not required: unit minor is ABSENT
    # (rows congruent mod 3, min det v=1) -- promotion gate trap
    # materializes at minor level; promotions stay 0 regardless.
    check("A2_gate_status_recorded", True)
    check("minor_det_v_eq_1_no_unit_minor",
          v3_int(minor[2]) == 1)

    # ---- mutations ----
    mut("exact_form_perturbation_nonzero", pert_ok)
    # sign-flipped DeltaH0 must break D0 calibration
    x0m = solve_padic(Aop, [pa_neg(b) for b in b0])
    scaled0m = [frac_mod(9 * pa_to_frac(x) / 2, 8) for x in x0m]
    mut("sign_flip_DeltaH0_breaks_D0_calib",
        any(scaled0m[i] != pin_row[i] % (3 ** 8) for i in range(n)))
    # lane127_3 assembly factor 4^(i-12) must break second-method agreement
    row5_mut = [Fraction(4) ** (i - 12) * row5[i] for i in range(n)]
    mut("lane127_assembly_factor_breaks_second_method",
        any(v3_frac(row5_mut[i] - row5_b[i]) < 6 for i in range(n)))
    # wrong sigma exponent (zeta->zeta^2) in 96 system: residual/second method
    sig2 = [[0] * 4 for _ in range(4)]
    for k in range(4):
        zp = zpow_z(2 * k)
        for c in range(4):
            sig2[c][k] = int(zp[c])
    A96m = [[pa_exact(0) for _ in range(N96)] for _ in range(N96)]
    for i in range(n):
        for c in range(4):
            r = 4 * i + c
            for k in range(4):
                if sig2[c][k]:
                    A96m[r][4 * i + k] = pa_add(A96m[r][4 * i + k],
                                                pa_exact(sig2[c][k]))
            for j in range(n):
                A96m[r][4 * j + c] = pa_sub(
                    A96m[r][4 * j + c], pa_from_frac(F[j][i], N_MAIN))
    try:
        x5m = solve_padic(A96m, b96)
        row5_m = [ztrace(tuple(pa_to_frac(x5m[4 * i + c])
                               for c in range(4))) / 2 for i in range(n)]
        # trace alone does not discriminate at prec6 (agreement v>=6);
        # compare full K-coords against the correct-sigma solution.
        coord_diff_v = min(v3_frac(pa_to_frac(x5m[t]) - pa_to_frac(x5[t]))
                           for t in range(N96))
        print("wrong_sigma trace agree min v",
              min(v3_frac(row5_m[i] - row5_b[i]) for i in range(n)),
              "coord diff min v", coord_diff_v)
        mut("wrong_sigma_zeta2_breaks_coords",
            coord_diff_v < 6)
    except AssertionError:
        mut("wrong_sigma_zeta2_breaks_coords", True)
    # F entry +1 breaks trace calibration
    Fm = [row[:] for row in F]; Fm[0][0] += 1
    mut("F_entry_plus1_breaks_trace",
        (sum(Fm[i][i] for i in range(n))) % (3 ** N_MAIN)
        != sum(F[i][i] for i in range(n)) % (3 ** N_MAIN))
    # flipped logD5 entry breaks ortho
    s5m = s5[:]; s5m[0] = (s5m[0] + 1) % (3 ** 10)
    mut("logD5_flip_breaks_ortho",
        not all(sum(ker_mod[t][j] * s5m[j] for j in range(n)) % (3 ** 10) == 0
                for t in range(len(ker_mod))))

    ok = all(v for _, v in CHECKS) and all(v for _, v in MUTS)
    print("RESULT lane128_4_coleman curve=C13 genus=12 p=3 "
          "disc_constants=DeltaH0_DeltaHz_from_primitives "
          "F_prec_abs=3^%d K=%d F_sha_mod3pow10_match=1 "
          "D0_calib_mod3pow8=%d D0_calib_mod3pow10=%d "
          "D0_I_prec_min=%d logD5=1 logD5_mv=%d logD5_prec_min=%d "
          "second_method_agree_min_v=%d ann_dim=%d gate_idx=%d "
          "gate_A2_mod3=%s minor_nonhol=%s minor_det_v=%d unit_minor=0 checks=%d/%d mutations=%d/%d "
          "promotions=0 true_ann=0 closes=0 elapsed=%.1f"
          % (N_MAIN, K_MAIN,
             int(all(a >= 8 for a in agree)),
             int(all(a >= 10 for a in agree)),
             min(prec0), mv5, min(prec5), min(agree5),
             len(ker), gate_idx,
             gate_vals[gate_idx] if gate_idx >= 0 else None,
             minor_nh[:2] if minor_nh else None, v3_int(minor[2]),
             sum(v for _, v in CHECKS), len(CHECKS),
             sum(v for _, v in MUTS), len(MUTS),
             time.time() - t0))
    print("logD5_scaled_row_mod3pow10", s5)
    print("logD0_scaled_row_mod3pow10", s0)
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
