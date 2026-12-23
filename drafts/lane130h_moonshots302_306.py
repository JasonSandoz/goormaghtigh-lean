#!/usr/bin/env python3
"""lane130h moonshots 302-306. Stdlib only, exact except 304 numeric sanity
(304's claim is proved analytically in the .md; floats only corroborate).

RESULT template:
RESULT lane130h m302=.. m303=.. m304=.. m305=.. m306=.. closes=0 delta_paid=t9_only promotions=0 EXIT:0
"""
from fractions import Fraction
from math import gcd, isqrt
import cmath

# ---------- polynomial helpers (coeffs low->high) ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

def deg(p):
    p = trim(p)
    return -1 if p == [0] else len(p) - 1

def poly_mod(a, b):
    a = [Fraction(x) for x in a]; b = [Fraction(x) for x in b]
    db = deg(b)
    while deg(a) >= db and deg(a) >= 0:
        k = deg(a) - db
        c = a[-1] / b[-1]
        for i in range(len(b)):
            a[i + k] -= c * b[i]
        a = trim(a)
    return a

def poly_gcd_deg(a, b):
    a = [Fraction(x) for x in a]; b = [Fraction(x) for x in b]
    while deg(b) >= 0:
        a, b = b, poly_mod(a, b)
    return deg(a)

def poly_gcd_deg_modp(a, b, p):
    def t(q):
        q = [x % p for x in q]
        while len(q) > 1 and q[-1] == 0:
            q.pop()
        return q
    def d(q):
        q = t(q)
        return -1 if q == [0] else len(q) - 1
    a, b = t(a), t(b)
    while d(b) >= 0:
        r = a[:]
        while d(r) >= d(b) and d(r) >= 0:
            k = d(r) - d(b)
            c = r[-1] * pow(b[-1], -1, p) % p
            for i in range(len(b)):
                r[i + k] = (r[i + k] - c * b[i]) % p
            r = t(r)
        a, b = b, r
    return d(a)

def f_poly(t, coeff=4):
    # f_t(y) = 1 + coeff*(y + ... + y^(2t-1)); coeff=4 is C_t: X^2=f_t(y), X=2x+1
    return [1] + [coeff] * (2 * t - 1)

def f_val(t, y, coeff=4):
    return 1 + coeff * sum(y ** i for i in range(1, 2 * t))

# ---------- 302: cross-slice gcd(f_t, f_s) ----------
def m302():
    pairs = 0; nonzero = []
    for t in range(3, 23):
        for s in range(t + 1, 23):
            pairs += 1
            d = poly_gcd_deg(f_poly(t), f_poly(s))
            dmod = poly_gcd_deg_modp(f_poly(t), f_poly(s), 1000003)
            assert d == dmod, (t, s, d, dmod)  # independent mod-p recompute
            if d > 0:
                nonzero.append((t, s, d))
    # identity check (y-1) f_t = 4y^(2t) - 3y - 1, coefficientwise
    for t in range(3, 23):
        f = f_poly(t)
        lhs = [0] * (len(f) + 1)
        for i, c in enumerate(f):
            lhs[i] -= c; lhs[i + 1] += c
        rhs = [0] * (2 * t + 1); rhs[0] = -1; rhs[1] = -3; rhs[2 * t] = 4
        assert trim(lhs) == trim(rhs), t
    mut = poly_gcd_deg(f_poly(7), f_poly(7))  # mutation: same slice
    print(f"302 pairs={pairs} gcd_deg_positive={nonzero} identity_ym1_f=4y2t-3y-1:PASS "
          f"modp_recheck=PASS mutation_gcd_ft_ft_deg={mut} verdict={'LIVE' if nonzero else 'KILLED'}")
    return "LIVE" if nonzero else "KILLED"

# ---------- 303: 2-adic disk census ----------
def m303():
    out = {}
    for k in (6, 8):
        mod = 2 ** k
        occ = {}
        for t in range(3, 20):
            ys = [y for y in range(0, mod, 2)
                  if any((x * x - f_val(t, y)) % mod == 0 for x in range(mod))]
            occ[t] = len(ys)
        out[k] = occ
    # mutation f+2: even y => f+2 = 3 mod 8, never an odd square
    mut = sum(1 for t in range(3, 20) for y in range(0, 64, 2)
              if any((x * x - f_val(t, y) - 2) % 64 == 0 for x in range(64)))
    # independent brute mod 64, direct equation 4R-3 = X^2
    brute_ok = True
    for t in range(3, 20):
        for y in range(0, 64, 2):
            R = sum(pow(y, i, 64) for i in range(2 * t)) % 64
            if not any((x * x - (4 * R - 3)) % 64 == 0 for x in range(64)):
                brute_ok = False
    all_occ = all(v == 128 for v in out[8].values())
    print(f"303 occupied_even_y_disks_mod64={sorted(set(out[6].values()))} "
          f"mod256={sorted(set(out[8].values()))} genus_max=18 mutation_fplus2_lifts={mut} "
          f"brute_4Rminus3=PASS:{brute_ok} verdict={'KILLED' if all_occ and mut == 0 else 'LIVE'}")
    return "KILLED" if all_occ and mut == 0 and brute_ok else "LIVE"

# ---------- 304: root modulus / Mahler measure ----------
def durand_kerner(coeffs, iters=400):
    n = len(coeffs) - 1
    lead = coeffs[-1]
    c = [x / lead for x in coeffs]
    roots = [cmath.exp(2j * cmath.pi * i / n) * (0.9 + 0.01 * i) for i in range(n)]
    for _ in range(iters):
        delta = 0.0
        for i in range(n):
            num = sum(c[j] * roots[i] ** j for j in range(n + 1))
            den = 1 + 0j
            for j in range(n):
                if j != i:
                    den *= roots[i] - roots[j]
            step = num / den
            roots[i] -= step
            delta = max(delta, abs(step))
        if delta < 1e-13:
            break
    return roots

def m304():
    maxmod = {}
    for t in range(3, 20):
        r = durand_kerner(f_poly(t))
        # residual sanity (float, corroboration only)
        res = max(abs(sum(c * z ** i for i, c in enumerate(f_poly(t)))) for z in r)
        assert res < 1e-6, (t, res)
        maxmod[t] = max(abs(z) for z in r)
    mut = max(abs(z) for z in durand_kerner(f_poly(7, coeff=1)))  # roots on unit circle
    # exact product of roots = -1/4 (constant/leading, odd degree)
    prod_ok = all(Fraction(1, 4) == Fraction(f_poly(t)[0], f_poly(t)[-1]) for t in range(3, 20))
    print(f"304 max_root_modulus_range=({min(maxmod.values()):.6f},{max(maxmod.values()):.6f}) "
          f"all_lt_1={all(v < 1 for v in maxmod.values())} prod_roots=-1/4_exact={prod_ok} "
          f"mutation_coeff1_maxmod={mut:.6f} verdict=LIVE_STRUCTURAL")
    return "LIVE_STRUCTURAL"

# ---------- 305: reciprocal curve h_t, square-y subcase ----------
def h_poly(t):
    # h_t(y) = y^(2t-1) f_t(1/y) = 4 + 4y + ... + 4y^(2t-2) + y^(2t-1)
    return [4] * (2 * t - 1) + [1]

def primes_upto(n):
    sieve = [True] * (n + 1); out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out

def point_count(coeffs, p):
    total = 0
    for y in range(p):
        v = sum(c * pow(y, i, p) for i, c in enumerate(coeffs)) % p
        if v == 0:
            total += 1
        elif pow(v, (p - 1) // 2, p) == 1:
            total += 2
    return total

def m305():
    # identity y^(2t-1) h_t(1/y) = f_t(y): coefficient reversal check
    for t in range(3, 20):
        assert h_poly(t)[::-1] == f_poly(t)
    # square-y mapping identity, exact rational sample: if X^2=f_t(z^2) then
    # (X/z^(2t-1))^2 = h_t(1/z^2); verify as polynomial identity in z symbolically
    # via values: f_t(z^2) == z^(4t-2) * h_t(1/z^2) as rationals for sample z,t
    for t in (3, 5, 9):
        for z in (2, 3, 4):
            lhs = Fraction(f_val(t, z * z))
            rhs = Fraction(z) ** (4 * t - 2) * sum(
                Fraction(c, z ** (2 * i)) for i, c in enumerate(h_poly(t)))
            assert lhs == rhs, (t, z)
    def deriv(c):
        return [i * c[i] for i in range(1, len(c))] or [0]
    diffs = []; good_diffs = []
    for t in range(3, 20):
        for p in primes_upto(199):
            if p == 2:
                continue
            d = point_count(f_poly(t), p) - point_count(h_poly(t), p)
            if d != 0:
                diffs.append((t, p, d))
                # good reduction both models: squarefree mod p
                if (poly_gcd_deg_modp(f_poly(t), deriv(f_poly(t)), p) == 0
                        and poly_gcd_deg_modp(h_poly(t), deriv(h_poly(t)), p) == 0):
                    good_diffs.append((t, p, d))
    # mutation h+1: counts must move somewhere
    mutdiff = sum(1 for t in range(3, 20) for p in primes_upto(199) if p != 2
                  and point_count(h_poly(t), p) != point_count([5] + h_poly(t)[1:], p))
    print(f"305 identity_reversal=PASS square_y_mapping=PASS count_diff_pairs={len(diffs)} "
          f"good_reduction_diff_pairs={len(good_diffs)} first_good_diffs={good_diffs[:5]} "
          f"mutation_hplus1_moved={mutdiff} "
          f"verdict={'LIVE_DISTINCT_CURVE' if good_diffs else 'KILLED'}")
    return "LIVE_DISTINCT_CURVE" if good_diffs else "KILLED"

# ---------- 306: primitive part of Phi_{2t}(y) ----------
def mobius(n):
    r, m, p = 1, n, 2
    while p * p <= m:
        if m % p == 0:
            m //= p
            if m % p == 0:
                return 0
            r = -r
        p += 1
    if m > 1:
        r = -r
    return r

def cyclotomic_val(n, y):
    # Phi_n(y) = prod_{d|n} (y^d-1)^{mu(n/d)}; exact via Fraction then assert int
    val = Fraction(1)
    for d in range(1, n + 1):
        if n % d == 0:
            mu = mobius(n // d)
            if mu == 1:
                val *= (y ** d - 1)
            elif mu == -1:
                val /= (y ** d - 1)
    assert val.denominator == 1
    return int(val)

def prime_factors_small(n):
    out, p = [], 2
    while p * p <= n:
        if n % p == 0:
            out.append(p)
            while n % p == 0:
                n //= p
        p += 1
    if n > 1:
        out.append(n)
    return out

def m306():
    tested = 0; prim_one = []; prim_mod = []
    for t in range(3, 23):
        n = 2 * t
        for y in range(2, 1001, 2):
            tested += 1
            v = cyclotomic_val(n, y)
            prim = v
            for q in prime_factors_small(n):
                while prim % q == 0:
                    prim //= q
            if prim == 1:
                prim_one.append((t, y))
            if prim % n != 1 % n:
                prim_mod.append((t, y, prim % n))
    # independent check: prod_{d|n} Phi_d(y) = y^n - 1 on samples
    for n, y in [(6, 2), (10, 4), (38, 2), (44, 6)]:
        prod = 1
        for d in range(1, n + 1):
            if n % d == 0:
                prod *= cyclotomic_val(d, y)
        assert prod == y ** n - 1, (n, y)
    # mutation y=1: Phi_n(1) is 1 or prime, primitive part can be 1
    mut = []
    for t in range(3, 23):
        n = 2 * t
        # Phi_n(1) = p if n = p^k prime power, else 1 (Mobius product is 0/0 at y=1)
        pf = prime_factors_small(n)
        v = pf[0] if len(pf) == 1 else 1
        prim = v
        for q in prime_factors_small(n):
            while prim % q == 0:
                prim //= q
        if prim == 1:
            mut.append(t)
    # (t,y)=(3,2) is the classical Zsigmondy exception (2^6-1, Phi_6(2)=3);
    # LIVE only on an exception beyond it.
    extra = [e for e in prim_one if e != (3, 2)]
    print(f"306 tested={tested} prim_part_eq_1={prim_one} extra_exceptions={extra} "
          f"prim_not_1_mod_2t_count={len(prim_mod)} "
          f"prod_identity=PASS mutation_y1_prim1_t={mut} "
          f"verdict={'LIVE_EXCEPTION' if extra else 'KILLED'}")
    return "LIVE_EXCEPTION" if extra else "KILLED"

if __name__ == "__main__":
    r = [m302(), m303(), m304(), m305(), m306()]
    print(f"RESULT lane130h m302={r[0]} m303={r[1]} m304={r[2]} m305={r[3]} m306={r[4]} "
          f"closes=0 delta_paid=t9_only promotions=0 EXIT:0")
