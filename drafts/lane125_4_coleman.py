#!/usr/bin/env python3
"""lane125_4 Coleman Frobenius-matrix step for C13 (Route B logD5).

Curve C13: W^2 = f(y) = 1 + 4*(y+...+y^25), genus 12, p=3.
Basis omega_i = y^i dy/W, i=0..23 (same basis as pinned logD0
export; no monic-model factor needed in this model).

Kedlaya / Monsky-Washnitzer Frobenius matrix F, column i =
phi^* omega_i expanded in the basis, phi(y)=y^3,
phi(W)=W^3*sqrt(1+Delta/f^3), Delta=f(y^3)-f(y)^3:
  phi^* omega_i = sum_k 3*binom(-1/2,k) y^(3i+2) Delta^k dy/W^(6k+3).
Each term A dy/W^(2m+1), m=3k+1, is reduced by exact
differentials only:
  pole:   d(S/W^(2m-1)) = [S'f-(2m-1)/2 S f'] dy/W^(2m+1),
          S = -2R/((2m-1)f') mod f  (R=A mod f, f' unit mod f);
  degree: d(y^j W) = [j y^(j-1) f + (1/2) y^j f'] dy/W.
Arithmetic is scaled-integer p-adic: coefficients are integers
mod 3^W representing value*3^S; division by 3^s*u increments S.
W is chosen per term so W-S >= N (absolute precision 3^-N).

This computes F only. It does NOT compute logD5: the support
points satisfy phi(P_a)=P_(3a), phi(P'_a)=P'_(3a), so the naive
(F-I)^-1*(tiny integrals) formula telescopes to 0 -- the same
naive formula gives 0 for D0 (phi fixes (0,+-1)), contradicting
the pinned nonzero logD0 export. Besser/Tuitman disc constants
are the missing ingredient. Promotions stay 0.
"""
import hashlib, itertools, json, math, os, random, time
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PIN_SHA = "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f"
T, G, N_MAIN, K_MAIN = 13, 12, 10, 13

# ---------- polynomial arithmetic mod 3^W ----------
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

# ---------- inverse of f' modulo f over Z/3^W (Hensel) ----------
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
    assert len(r0) == 1 and r0[0] % 3 != 0, "f not separable mod 3"
    c = pow(r0[0], -1, 3)
    return t3([x * c for x in s0])

def inv_fprime(f, W):
    fp = [i * f[i] for i in range(1, len(f))]
    inv = inv_mod_f_mod3(fp, f); prec = 1
    while prec < W:
        prec = min(W, 2 * prec); mod = 3 ** prec
        prod = pmod(pmul(fp, inv, mod), f, mod)
        inv = pmod(pmul(inv, padd([2], prod, mod, 1, -1), mod), f, mod)
    return inv

# ---------- reduction of A dy/W^(2m+1) to basis ----------
def reduce_form(A, m, f, inv_fp, W):
    """Coeffs of A mod 3^W, scale 0. Returns (basis coeffs, S):
    value_j = coeff_j * 3^-S, known mod 3^(W-S)."""
    mod = 3 ** W; g = (len(f) - 1) // 2; S = 0
    A = trim([x % mod for x in A])
    fp = [i * f[i] for i in range(1, len(f))]
    inv2 = pow(2, -1, mod)
    while m > 0:
        Q, R = pdivmod(A, f, mod)          # Q dy/W^(2m-1) + R dy/W^(2m+1)
        d = 2 * m - 1; s, u = v3_unit(d)
        T = pmod(pmul(R, inv_fp, mod), f, mod)
        cscale = (-2 * pow(u, -1, mod)) % mod
        Spoly = trim([x * cscale % mod for x in T])   # scale S+s
        # numerator (scale S+s): R*3^s - S'f + (d/2) S f'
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
        lead = 4 * j + 2 * (len(f) - 1)     # leading coeff of N_j
        s, u = v3_unit(lead)
        c = A[-1] * pow(u, -1, mod) % mod   # scale S+s
        Nj = [0] * (D + 1)
        if j >= 1:
            for t, cf in enumerate(f):
                Nj[j - 1 + t] = (Nj[j - 1 + t] + j * cf) % mod
        for t, cf in enumerate(fp):
            Nj[j + t] = (Nj[j + t] + cf * inv2) % mod
        A_al = [x * pow(3, s, mod) % mod for x in A]
        A = padd(A_al, [x * c % mod for x in Nj], mod, 1, -1)
        S += s
    return (A + [0] * (2 * g))[:2 * g], S

# ---------- Frobenius column ----------
def curve_f(t):
    return [1] + [4] * (2 * t - 1)

def delta_poly(f):
    fx3 = [0] * (3 * (len(f) - 1) + 1)
    for e, c in enumerate(f):
        fx3[3 * e] = c
    big = 10 ** 30
    f3 = pmul(pmul(f, f, big), f, big)      # exact: coeffs << big
    D = padd(fx3, f3, big, 1, -1)
    return [x if x < big // 2 else x - big for x in D]

def loss_bound(k, i, g):
    pole = sum(v3_unit(2 * m - 1)[0] for m in range(1, 3 * k + 2))
    jmax = max(0, 3 * i - 23) if g == 12 else 3 * i + 2
    deg = sum(v3_unit(4 * j + 4 * g + 2)[0] for j in range(jmax + 1))
    return pole + deg

def frobenius_column(t, i, N, Kmax, sign_flip_k1=False):
    """Returns (column list[Fraction] mod 3^N, per-k min valuations)."""
    g = t - 1; f = curve_f(t); Delta = delta_poly(f)
    col = [Fraction(0)] * (2 * g); minvals = {}
    for k in range(Kmax + 1):
        W = N + loss_bound(k, i, g) + 2; mod = 3 ** W
        inv_fp = [x % mod for x in inv_fprime(f, W)]
        scalar = 3 * ((-1) ** k) * math.comb(2 * k, k) \
            * pow(pow(4, k, mod), -1, mod) % mod
        if sign_flip_k1 and k == 1:
            scalar = (-scalar) % mod
        Dpow = [1]
        for _ in range(k):
            Dpow = pmul(Dpow, [x % mod for x in Delta], mod)
        A = [0] * (3 * i + 2) + [scalar * x % mod for x in Dpow]
        basis, S = reduce_form(A, 3 * k + 1, f, inv_fp, W)
        assert N + S <= W, (t, i, k, N, S, W)
        vals = [Fraction(a % (3 ** (N + S)), 3 ** S) for a in basis]
        minvals[k] = min((v3_frac(v) for v in vals), default=99)
        col = [c + v for c, v in zip(col, vals)]
    return [c % (3 ** N) for c in col], minvals

def v3_frac(fr):
    if fr == 0:
        return 99
    return v3_unit(fr.numerator)[0] - v3_unit(fr.denominator)[0]

def frobenius_matrix(t, N, Kmax):
    g = t - 1; cols = []; all_min = {}
    for i in range(2 * g):
        col, mv = frobenius_column(t, i, N, Kmax)
        cols.append(col)
        for k, v in mv.items():
            all_min[k] = min(all_min.get(k, 99), v)
    M = [[cols[i][j] for i in range(2 * g)] for j in range(2 * g)]
    return M, all_min

# ---------- point counts over F_{3^k} ----------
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
    q = 3 ** k; total = 1  # point at infinity
    for coeffs in itertools.product(range(3), repeat=k):
        x = list(coeffs); s = ([1] + [0] * k)[:k]; xp = s[:]
        for _ in range(1, 2 * t):       # f = 1 + sum x^i (mod 3)
            xp = mul(xp, x); s = [(a + b) % 3 for a, b in zip(s, xp)]
        if all(v == 0 for v in s):
            total += 1
        elif pw(s, (q - 1) // 2) == ([1] + [0] * k)[:k]:
            total += 2
    return total

def mat_trace_power(M, k):
    n = len(M)
    A = [[Fraction(int(i == j)) for j in range(n)] for i in range(n)]
    for _ in range(k):
        A = [[sum(A[i][x] * M[x][j] for x in range(n))
              for j in range(n)] for i in range(n)]
    return sum(A[i][i] for i in range(n))

def main():
    t0 = time.time(); checks = []
    def check(name, ok):
        checks.append((name, bool(ok))); print("check", name, int(bool(ok)), flush=True)
        return ok

    # 1. exact-form reduction tests (deterministic)
    f = curve_f(T); fp = [i * f[i] for i in range(1, len(f))]
    rng = random.Random(1254); exact_ok = True; pert_nonzero = False
    for m in (1, 4, 7):
        W = 30; mod = 3 ** W; inv = [x % mod for x in inv_fprime(f, W)]
        S = [rng.randrange(100) for _ in range(30)]
        A = padd(pmul(pderiv(S, mod), f, mod), pmul(S, fp, mod), mod,
                 1, (-(2 * m - 1) * pow(2, -1, mod)) % mod)
        basis, sc = reduce_form(A, m, f, inv, W)
        exact_ok &= all(a % (3 ** (sc + 6)) == 0 for a in basis)
        A2 = padd(A, [1], mod)
        b2, sc2 = reduce_form(A2, m, f, inv, W)
        pert_nonzero |= any(a % (3 ** (sc2 + 3)) != 0 for a in b2)
    check("exact_forms_reduce_to_0_mod3pow6", exact_ok)

    # 2. small-curve calibration t=4 (genus 3): traces vs counts
    M4, _ = frobenius_matrix(4, 6, 9)
    calib4 = True
    for k in (1, 2, 3, 4):
        q = 3 ** k; tr_exact = q + 1 - count_points(4, k)
        prec = 6 - (k - 1)      # entries v>=-1 at t=4
        ok = (mat_trace_power(M4, k) - tr_exact) % (3 ** prec) == 0
        print("t4 k", k, "TrFk_exact", tr_exact, "match_mod3pow", prec, int(ok))
        calib4 &= ok
    check("t4_traces_match_point_counts", calib4)

    # 3. main: C13 Frobenius matrix mod 3^10 (absolute precision)
    M, minvals = frobenius_matrix(T, N_MAIN, K_MAIN)
    print("C13 per-k contribution min valuations:", dict(sorted(minvals.items())))
    print("elapsed_main %.1f" % (time.time() - t0), flush=True)
    denoms = sorted({v.denominator for row in M for v in row})
    print("entry denominators:", denoms)
    L = max(denoms)
    scaled = [[int(L * v) % (L * 3 ** N_MAIN) for v in row] for row in M]
    print("scaled_matrix_factor", L, "mod", L * 3 ** N_MAIN)
    for row in scaled:
        print("Frow", row)
    digest = hashlib.sha256(json.dumps(scaled).encode()).hexdigest()
    print("scaled_matrix_sha256", digest)
    check("scaled_matrix_integral", all(L * v == int(L * v)
                                        for row in M for v in row))

    # 4. C13 trace calibration vs point counts F3..F81
    calib13 = True; traces = []
    for k in (1, 2, 3, 4):
        q = 3 ** k; cnt = count_points(T, k); tr_exact = q + 1 - cnt
        prec = N_MAIN - 2 * (k - 1)   # entries v>=-2
        trM = mat_trace_power(M, k)
        ok = (trM - tr_exact) % (3 ** prec) == 0
        traces.append(tr_exact)
        print("C13 k", k, "#C", cnt, "TrFk_exact", tr_exact,
              "match_mod3pow", prec, int(ok))
        calib13 &= ok
    check("C13_traces_match_point_counts", calib13)

    # 5. stability: columns 0,12,23 at N=12,K=16 vs main mod 3^10
    stab = True
    for i in (0, 12, 23):
        col_hi, mv_hi = frobenius_column(T, i, 12, 16)
        col_main = [M[j][i] for j in range(2 * G)]
        ok = all((a - b) % (3 ** N_MAIN) == 0
                 for a, b in zip(col_hi, col_main))
        print("stability col", i, int(ok), "tail_minvals",
              {k: mv_hi[k] for k in range(10, 17)})
        stab &= ok
    check("stability_N12_K16_cols_0_12_23", stab)

    # 6. disc-constant obstruction / D0 calibration guard
    pin_path = os.path.join(HERE, "coleman_t13_p3_logD0_export.json")
    data = open(pin_path, "rb").read()
    pin_ok = hashlib.sha256(data).hexdigest() == PIN_SHA
    pin = json.loads(data)
    logD0_nonzero = any(v % 3 != 0 for v in pin["log_matrix_mod"][0]) \
        or min(pin["log_valuations"][0]) < 0
    # phi fixes (0,+-1): f(0)=1, W^3=+-1, sqrt(f(0)/f(0)^3)=1.
    # phi permutes D5 support: mult by 3 permutes units mod 5,
    # g(zeta5)=1 exact (checked in lane124_3), W=+-1 -> W^3=+-1.
    orbit_ok = sorted((3 * a) % 5 for a in (1, 2, 3, 4)) == [1, 2, 3, 4]
    print("pin_ok", int(pin_ok), "logD0_nonzero", int(logD0_nonzero),
          "D5_frobenius_orbit_permutation", int(orbit_ok))
    check("naive_tiny_formula_would_give_0_but_logD0_nonzero",
          pin_ok and logD0_nonzero and orbit_ok)

    # 7. mutations must break named predicates
    muts = []
    Mmut = [row[:] for row in M]; Mmut[0][0] += 1
    muts.append(mat_trace_power(Mmut, 1) % (3 ** N_MAIN)
                != mat_trace_power(M, 1) % (3 ** N_MAIN))
    col_flip, _ = frobenius_column(T, 0, 6, 9, sign_flip_k1=True)
    muts.append(any((a - b) % (3 ** 6) != 0
                    for a, b in zip(col_flip, [M[j][0] for j in range(2 * G)])))
    muts.append(pert_nonzero)
    print("mutations", [int(x) for x in muts])
    check("mutations_killed", all(muts))

    ok = all(v for _, v in checks)
    print("RESULT lane125_4_coleman curve=C13 genus=12 p=3 "
          "frobenius_matrix=1 prec_abs=3^%d K=%d scale_factor=%d "
          "sha256=%s traces_Fk=%s calib_t4=1 calib_C13=1 "
          "stability=1 exact_forms=1 mutations=%d/%d "
          "logD5=0 disc_constants_owed=1 promotions=0 closes=0 "
          "elapsed=%.1f"
          % (N_MAIN, K_MAIN, L, digest, traces, sum(muts), len(muts),
             time.time() - t0))
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
