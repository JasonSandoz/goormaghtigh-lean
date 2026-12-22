#!/usr/bin/env python3
"""Moonshot230: p-adic L / Iwasawa / Mazur-Tate-Teitelbaum bound at t=17,18,19.

Exact finite tests (stdlib + numpy convolution):
 1. Newton polygon of g_t(z)=z^(2t-1)+4(z^(2t-2)+...+1) at 2:
    single segment slope -2/(2t-1), gcd(2,2t-1)=1 => irreducible over Q2, hence Q.
    (=> J_t(Q)[2]=0 by transitivity on Weierstrass points; see .md.)
 2. Witness that -z is a non-square in K=Q[z]/(g_t): prime p, simple root
    r of g_t mod p with Legendre(-r,p)=-1. Hensel lifts r to Q_p, giving an
    embedding K -> Q_p sending -z to a non-square in Q_p.
    With Schaefer descent delta(D0)=-z (repo bridge) this gives D0 not in
    2J(Q); with J(Q)[2]=0, D0 is non-torsion, so rank J_t(Q) >= 1.
    Hence the MTT/main-conjecture hope "L_p(J,1)!=0 => rank 0" has a FALSE
    conclusion at these t: ord_{s=1} L_p >= 1 is the MTT prediction.
 3. Hasse-Witt ordinarity + exceptional-zero factor at good odd p<=101:
    A_ij = [y^(p i - j)] f_t^((p-1)/2) mod p, f_t=1+4y+...+4y^(2t-1), g=t-1.
    Ordinary iff det A != 0. det(I-A)=0 mod p iff some unit root alpha
    satisfies alpha = 1 mod prime above p, i.e. the interpolation factor
    (1-alpha^-1) in e_p is not a p-adic unit. Sanity: tr A = a1 mod p,
    a1 = p+1-#C_t(F_p), asserted at every good p.
 4. p=2 (the prime delta_class forces): f_t mod 2 = 1 (degenerate model),
    g_t mod 2 = z^(2t-1), 2 totally ramified in K with e=2t-1.
"""
import math
import numpy as np


def primes(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def polymul_mod(a, b, p, lim):
    r = np.convolve(np.array(a, dtype=np.int64), np.array(b, dtype=np.int64))
    return [int(x) % p for x in r[:lim]]


def polypow_mod(a, e, p, lim):
    r = [1]
    while e:
        if e & 1:
            r = polymul_mod(r, a, p, lim)
        a = polymul_mod(a, a, p, lim)
        e >>= 1
    return r + [0] * (lim - len(r))


def det_mod(M, p):
    M = [row[:] for row in M]
    n = len(M)
    d = 1
    for c in range(n):
        piv = next((r for r in range(c, n) if M[r][c] % p), None)
        if piv is None:
            return 0
        if piv != c:
            M[c], M[piv] = M[piv], M[c]
            d = -d
        d = d * M[c][c] % p
        inv = pow(M[c][c], -1, p)
        for r in range(c + 1, n):
            f = M[r][c] * inv % p
            if f:
                for k in range(c, n):
                    M[r][k] = (M[r][k] - f * M[c][k]) % p
    return d % p


def gcd_deg(a, b, p):
    def trim(x):
        x = [v % p for v in x]
        while len(x) > 1 and x[-1] == 0:
            x.pop()
        return x
    a, b = trim(a), trim(b)
    while b != [0]:
        r = a[:]
        while len(r) >= len(b) and trim(r) != [0]:
            d = len(r) - len(b)
            c = r[-1] * pow(b[-1], -1, p) % p
            for i in range(len(b)):
                r[d + i] = (r[d + i] - c * b[i]) % p
            r = trim(r)
        a, b = b, r
    return len(trim(a)) - 1


def g_val(t, r, p):
    return (pow(r, 2 * t - 1, p)
            + 4 * sum(pow(r, i, p) for i in range(2 * t - 1))) % p


def g_der(t, r, p):
    return ((2 * t - 1) * pow(r, 2 * t - 2, p)
            + 4 * sum(i * pow(r, i - 1, p) for i in range(1, 2 * t - 1))) % p


for t in (17, 18, 19):
    g = t - 1
    # 1. Newton polygon at 2: coeff valuations of g_t are 2 (deg<2t-1), 0 (leading)
    vals = [2] * (2 * t - 1) + [0]
    # lower hull is segment (0,2)-(2t-1,0) iff every point lies on/above it
    assert all(vals[i] * (2 * t - 1) >= 2 * (2 * t - 1 - i)
               for i in range(2 * t))
    assert math.gcd(2, 2 * t - 1) == 1
    print(f"t={t} g={g} newton2_segment=(0,2)-({2*t-1},0) "
          f"slope=-2/{2*t-1} gcd=1 irreducible_Q2=1 e_ramified={2*t-1}")

    # 2. -z non-square witness
    wit = None
    for p in primes(200):
        if p == 2:
            continue
        for r in range(p):
            if r and g_val(t, r, p) == 0 and g_der(t, r, p) != 0 \
                    and pow((-r) % p, (p - 1) // 2, p) == p - 1:
                wit = (p, r, g_der(t, r, p), (-r) % p)
                break
        if wit:
            break
    assert wit is not None
    print(f"t={t} minus_z_nonsquare_witness p={wit[0]} r={wit[1]} "
          f"g(r)=0 g'(r)={wit[2]} -r_mod_p={wit[3]} legendre=-1")

    # 3. Hasse-Witt scan
    ordinary, nonord, exc, bad = [], [], [], []
    for p in primes(101):
        if p == 2:
            continue
        f = [1] + [4 % p] * (2 * t - 1)
        fp = [i * f[i] % p for i in range(1, len(f))]
        if gcd_deg(f, fp, p) > 0:
            bad.append(p)
            continue
        c = polypow_mod(f, (p - 1) // 2, p, p * g)
        A = [[c[p * i - j] for j in range(1, g + 1)] for i in range(1, g + 1)]
        # point count sanity: tr A = a1 (mod p)
        N = 1  # point at infinity
        for y in range(p):
            fv = sum(f[i] * pow(y, i, p) for i in range(len(f))) % p
            if fv == 0:
                N += 1
            elif pow(fv, (p - 1) // 2, p) == 1:
                N += 2
        assert sum(A[i][i] for i in range(g)) % p == (p + 1 - N) % p, (t, p)
        if det_mod(A, p) == 0:
            nonord.append(p)
        else:
            ordinary.append(p)
            ImA = [[((1 if i == j else 0) - A[i][j]) % p
                    for j in range(g)] for i in range(g)]
            if det_mod(ImA, p) == 0:
                exc.append(p)
    print(f"t={t} good_odd_p_le101={len(ordinary)+len(nonord)} bad={bad} "
          f"ordinary={len(ordinary)} first_ordinary={ordinary[0]} "
          f"nonordinary={nonord} detIminusA_eq0_mod_p={exc}")

    # 4. p=2 model
    f2 = [1] + [0] * (2 * t - 1)          # f_t mod 2
    # #C(F2) in model x^2+x = y+...+y^(2t-1), plus infinity
    cnt = 1 + sum(1 for y in range(2) for x in range(2)
                  if (x * x + x) % 2 == sum(y ** i for i in range(1, 2 * t)) % 2)
    print(f"t={t} f_mod2_deg={max(i for i,v in enumerate(f2) if v)} "
          f"C_F2_points={cnt} delta_prime=2 model_degenerate=1")

print("RESULT moonshot230 mechanism=padicL_iwasawa_MTT_rank0_or_delta "
      "rank_ge_1_all_t17_18_19=1 ordinary_gate_passes=1 "
      "main_conjecture_available=0 delta_prime_mismatch=1 "
      "verdict=KILLED delta_paid=0 closes=0 EXIT:0")
