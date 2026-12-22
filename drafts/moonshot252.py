#!/usr/bin/env python3
"""Moonshot252: extra automorphisms / quotient-curve (bielliptic, Prym,
split-Jacobian-via-automorphism) route for C_t: X^2 = f_t(y),
f_t = 1 + 4y + ... + 4y^(2t-1), genus g = t-1, branch set B in P^1
of size N = 2t (roots of f_t plus infinity).

Pre-registered criterion: LIVE iff some slice t in 3..19 admits a
nontrivial reduced automorphism (Möbius map != id preserving B), which
would give a quotient curve of lower genus / Prym factor to run
Chabauty on. KILLED iff every t in 3..19 has Aut(C_t) = {1, hyperelliptic
involution}, certified exactly as follows.

Certificate. Let F(X,Y) = Y^N f_t(X/Y) (binary form, degree N, roots B).
Covariants (transvectants, exact integer arithmetic):
  H = (F,F)_2   order 2N-4, degree 2 in coeff(F), weight 2
  C = (F,F)_4   order 2N-8, degree 2, weight 4
  D = (H,H)_4   order 4N-16, degree 4, weight 8
Hence u(p) := C(p)^2 / D(p) at a branch point p is independent of the
representative of p (orders match: 2(2N-8) = 4N-16), independent of the
scaling of F (degrees match: 2*2 = 4), and Möbius-invariant (weights
match: 2*4 = 8; transformation law verified exactly in-run on a generic
integer form, control 1). So any Möbius map preserving B permutes the
values {u(p) : p in B}; if all N values are pairwise distinct it fixes
every branch point, hence is the identity.

Distinctness is certified mod a prime p0 = 1000003 (> 37, odd):
  * gcd(f,f') = 1 mod p0            (f separable, p0 not | disc)
  * gcd(d,f) = 1 mod p0, d(y)=D(y,1) (denominator u(r_i) != 0, and
                                      resultant(d,f) not divisible by p0)
  * D(1,0) != 0 mod p0               (u(infinity) defined, in Z_(p0))
  * P(z) = prod_{affine roots r_i} (z - u(r_i)) computed mod p0 via
    traces in F_{p0}[y]/(f) + Newton identities is separable mod p0.
    P has coefficients in Z_(p0) (u = c^2/d with c,d in Z[y],
    1/d = A/Res(d,f) in Q[y]/(f), p0 not | Res; root power sums in
    Z_(p0) since leading coeff 4 is a unit mod p0; Newton divisions
    by k <= 37 prime to p0), so disc(P) in Z_(p0) nonzero mod p0
    implies P separable over Q: affine u-values pairwise distinct.
  * P(u(infinity)) != 0 mod p0, u(infinity) in Z_(p0), so
    u(infinity) differs from every affine u-value over Q.

Controls (asserted in-run):
  1. Covariant weight law: for a generic integer binary form G (deg 8)
     and integer matrix M, C_{G o M} = (det M)^4 (C_G o M) and
     D_{G o M} = (det M)^8 (D_G o M) as exact polynomial identities.
  2. Positive control: branch set {0, +-1, +-2, +-3, infinity}
     (automorphism y -> -y) run through the same pipeline gives
     P NOT separable (u-values repeat), so the test can detect
     automorphisms when present.
  3. Second prime p1 = 999983 reproduces separability + u(inf)
     distinctness at the main slices t in {12,13,15,17,18,19}.
"""
from math import comb

# ---------- binary forms: coeff list F[k] = coeff of X^k Y^(N-k) ----------
def trans(F, G, k):
    def deriv(P, a, b):
        N = len(P) - 1
        out = [0] * (N - a - b + 1)
        for i, coef in enumerate(P):
            if i >= a and N - i >= b:
                fa = fb = 1
                for s in range(a):
                    fa *= i - s
                for s in range(b):
                    fb *= (N - i) - s
                out[i - a] += coef * fa * fb
        return out

    def mul(P, Q):
        out = [0] * (len(P) + len(Q) - 1)
        for i, a in enumerate(P):
            if a:
                for j, b in enumerate(Q):
                    out[i + j] += a * b
        return out

    out = None
    for i in range(k + 1):
        term = [(-1) ** i * comb(k, i) * c
                for c in mul(deriv(F, k - i, i), deriv(G, i, k - i))]
        out = term if out is None else [x + y for x, y in zip(out, term)]
    return out


def compose(F, M):
    """F(M v), M = [[a,b],[c,d]] acting on (X,Y). Exact integers."""
    (a, b), (c, d) = M
    N = len(F) - 1

    def linpow(u, v, e):  # (uX+vY)^e, coeff of X^k at index k
        return [comb(e, k) * u ** k * v ** (e - k) for k in range(e + 1)]

    out = [0] * (N + 1)
    for i, coef in enumerate(F):
        if not coef:
            continue
        p1, p2 = linpow(a, b, i), linpow(c, d, N - i)
        for j, x in enumerate(p1):
            for k2, y in enumerate(p2):
                out[j + k2] += coef * x * y
    return out


def covariants(F):
    H = trans(F, F, 2)
    C = trans(F, F, 4)
    D = trans(H, H, 4)
    return C, D


# ---------- polynomials mod p, coeff ascending ----------
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def pmod(a, p):
    return trim([c % p for c in a])


def divmodp(A, B, p):
    r = pmod(A, p)
    q = [0] * max(1, len(A) - len(B) + 1)
    inv = pow(B[-1], -1, p)
    while len(r) >= len(B) and not (len(r) == 1 and r[0] == 0):
        coef = r[-1] * inv % p
        shift = len(r) - len(B)
        q[shift] = coef
        for i in range(len(B)):
            r[shift + i] = (r[shift + i] - coef * B[i]) % p
        r = trim(r)
    return trim(q), r


def pgcd_deg(a, b, p):
    a, b = pmod(a, p), pmod(b, p)
    while not (len(b) == 1 and b[0] == 0):
        a, b = b, divmodp(a, b, p)[1]
    return len(a) - 1


def polymod(a, f, p):
    return divmodp(a, f, p)[1]


def mulmod(a, b, f, p):
    a, b = polymod(a, f, p), polymod(b, f, p)
    tmp = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                tmp[i + j] = (tmp[i + j] + x * y) % p
    return polymod(tmp, f, p)


def invmod(a, f, p):
    r0, r1 = pmod(f, p), pmod(a, p)
    s0, s1 = [0], [1]
    while not (len(r1) == 1 and r1[0] == 0):
        q, r = divmodp(r0, r1, p)
        r0, r1 = r1, r
        prod = [0] * (len(q) + len(s1) - 1)
        for i, x in enumerate(q):
            for j, y in enumerate(s1):
                prod[i + j] = (prod[i + j] + x * y) % p
        s_new = s0 + [0] * max(0, len(prod) - len(s0))
        for i in range(len(prod)):
            s_new[i] = (s_new[i] - prod[i]) % p
        s0, s1 = s1, trim(s_new)
    assert len(r0) == 1 and r0[0] != 0, "not coprime"
    return pmod([c * pow(r0[0], -1, p) for c in s0], p)


def is_prime(n):
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1 if i == 2 else 2
    return True


def analyse(F, f_asc, p):
    """F binary form (roots = branch set incl. infinity), f_asc = affine
    polynomial (ascending coeff) whose roots are the finite branch points.
    Returns dict of exact mod-p checks."""
    C, D = covariants(F)
    c, d = pmod(C, p), pmod(D, p)      # C(y,1), D(y,1): index k = y^k
    f = pmod(f_asc, p)
    m = len(f) - 1
    fp = pmod([i * f[i] for i in range(1, len(f))], p)
    out = {"m": m, "gcd_ff": pgcd_deg(f, fp, p),
           "gcd_df": pgcd_deg(d, f, p), "Dinf": D[-1] % p}
    if out["gcd_df"] != 0 or out["Dinf"] == 0:
        return out
    u = mulmod(mulmod(c, c, f, p), invmod(d, f, p), f, p)
    # root power sums rho_j = sum r_i^j, j < m, via Newton (f/lead monic)
    lead_inv = pow(f[m], -1, p)
    a = [f[m - i] * lead_inv % p for i in range(1, m + 1)]  # coeff y^(m-i)
    rho = [0] * m
    rho[0] = m % p
    for j in range(1, m):
        s = j * a[j - 1] + sum(a[i - 1] * rho[j - i] for i in range(1, j))
        rho[j] = (-s) % p
    # power sums s_k = Tr(u^k)
    s, cur = [], [1]
    for _ in range(m):
        cur = mulmod(cur, u, f, p)
        s.append(sum(cur[j] * rho[j] for j in range(len(cur))) % p)
    # Newton: P(z) = z^m + b_1 z^(m-1) + ... + b_m
    b = [0] * (m + 1)
    b[0] = 1
    for k in range(1, m + 1):
        val = s[k - 1] + sum(b[i] * s[k - 1 - i] for i in range(1, k))
        b[k] = (-val * pow(k, -1, p)) % p
    P = [b[m - i] for i in range(m + 1)]          # ascending in z
    Pp = pmod([i * P[i] for i in range(1, len(P))], p)
    out["P_sep_gcddeg"] = pgcd_deg(P, Pp, p)
    uinf = C[-1] * C[-1] % p * pow(D[-1] % p, -1, p) % p
    out["uinf"] = uinf
    out["P_uinf"] = sum(P[i] * pow(uinf, i, p) for i in range(len(P))) % p
    return out


def main():
    p0, p1 = 1000003, 999983
    assert is_prime(p0) and is_prime(p1)

    # Control 1: covariant weight law, exact polynomial identities.
    G = [3, -1, 2, 0, 5, -2, 1, 4, -3]        # generic binary octic
    M = [[2, 1], [-1, 3]]
    det = M[0][0] * M[1][1] - M[0][1] * M[1][0]
    C_G, D_G = covariants(G)
    C_GM, D_GM = covariants(compose(G, M))
    assert C_GM == [det ** 4 * x for x in compose(C_G, M)], "C weight law"
    assert D_GM == [det ** 8 * x for x in compose(D_G, M)], "D weight law"
    print("control1 covariant weight law C:det^4 D:det^8 exact OK")

    # Control 2: symmetric branch set {0,+-1,+-2,+-3,inf}, y -> -y.
    # f(y) = y(y^2-1)(y^2-4)(y^2-9) = y^7 -14y^5 +49y^3 -36y
    f_sym = [0, -36, 0, 49, 0, -14, 0, 1]
    F_sym = f_sym + [0]                        # X^k coeff, k=0..8
    r = analyse(F_sym, f_sym, p0)
    print("control2 symmetric branch set:", r)
    assert r["gcd_ff"] == 0 and r["gcd_df"] == 0 and r["Dinf"] != 0
    assert r["P_sep_gcddeg"] > 0, "positive control must detect repeats"

    # Main test: t = 3..19 at p0; main slices rechecked at p1.
    main_slices = [12, 13, 15, 17, 18, 19]
    for t in range(3, 20):
        N, m = 2 * t, 2 * t - 1
        F = [0] * (N + 1)
        F[0] = 1
        for k in range(1, m + 1):
            F[k] = 4
        f = [1] + [4] * m
        for p in ([p0, p1] if t in main_slices else [p0]):
            r = analyse(F, f, p)
            print(f"t={t} p={p} m={r['m']} gcd_ff={r['gcd_ff']} "
                  f"gcd_df={r['gcd_df']} Dinf={r['Dinf']} "
                  f"P_sep_gcddeg={r['P_sep_gcddeg']} P_uinf={r['P_uinf']}")
            assert r["gcd_ff"] == 0 and r["gcd_df"] == 0 and r["Dinf"] != 0
            assert r["P_sep_gcddeg"] == 0 and r["P_uinf"] != 0, \
                f"t={t} p={p}: u-values not certified distinct"
    print("RESULT moonshot252 verdict=KILLED slices=t3..19 "
          "reduced_automorphisms=0 quotient_route=dead "
          "delta_paid=0 closes=0 EXIT:0")


if __name__ == "__main__":
    main()
