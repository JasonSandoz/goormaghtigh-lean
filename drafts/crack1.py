#!/usr/bin/env python3
"""Moonshot crack1: dyadic (p=2) annihilator from a near-gD0 multiple.

Curve/model (pinned): X^2 = f_t(y) = 1 + 4(y+...+y^(2t-1)), genus
g=t-1, P0=(y,X)=(0,1), D0=[P0-infinity], differentials
omega_j = y^j dy/X (j=0..g-1), L_j = log_J(D0)_j = int_infinity^P0 omega_j
in Q_2 (formal-group/Coleman log at the bad prime 2; existence is a
theory field, NOT proved here).

Idea.  Exact Cantor arithmetic on n*D0.  If the reduced Mumford
divisor (a,b) of n*D0 has deg a = g, all roots y_i of a 2-adically
small (Newton delta>0), b integral at 2 with b0 a 2-adic unit, and
b(y_i)-b0 of valuation >1, then every point Q_i=(y_i,b(y_i)) lies in
the branch disk at P0 or its conjugate (sign epsilon=b0 mod 4), and

    (n-eps*g) * L_j = sum_i int_{P0^eps}^{Q_i} omega_j
                = eps * sum_m c_m p_{j+m+1}/(j+m+1),

where 1/sqrt(f(y)) = sum c_m y^m (c_m in Z_(2), checked), p_k =
sum_i y_i^k (exact Newton identities from a), and the series
converges 2-adically because v2(p_k) >= k*delta, delta>0.  This
computes v2(L_j) exactly (truncation tail bound printed) without
Frobenius, rigid geometry, or a p=2 annihilator export.

Payoff criterion (theories2/t12 parity gate): an integral annihilator
a with a0 odd, a1 even, a.L=0 exists iff
    min( min_{i>=2} v2(L_i), v2(L_1)+1 ) <= v2(L_0)
(necessity: valuation of a.L; sufficiency: one pivot coordinate).
Such an a, IF it annihilates all of J(Q) (rank-1 saturation input,
certified only on some slices; GRH/Stage-1 labels retained elsewhere),
forces every integral point y=0 by the unit-series argument
G(z)=F(2z)/(2z) = a0+a1 z mod 2 = 1.  This file computes only the
D0-log valuations and the parity criterion; it does NOT prove rank,
saturation, log existence/compatibility, or any Lean statement.
delta_paid=0 closes=0 unless the parent integrates the theory fields.

Friction rule recorded: s_i=y_i^g/X_i small does NOT put Q_i in the
formal disk at infinity (s also vanishes at y=0); the correct
statement is Q_i near P0^eps, giving (n-eps*g)L, not nL.  Every dyadic
log claim must name which disk (infinity vs P0 branch) the Mumford
points reduce to.
"""
from fractions import Fraction
import math
import sys

INF = 10 ** 9


# ---------- exact rational polynomials, coeffs low->high ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def deg(p):
    p = trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1


def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else Fraction(0)) +
                 (b[i] if i < len(b) else Fraction(0)) for i in range(n)])


def psub(a, b):
    return padd(a, [-c for c in b])


def pmul(a, b):
    if trim(a) == [Fraction(0)] or trim(b) == [Fraction(0)]:
        return [Fraction(0)]
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return trim(out)


def pdivmod(a, b):
    a, b = trim(a), trim(b)
    assert b != [Fraction(0)]
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = list(a)
    while r != [Fraction(0)] and len(r) >= len(b):
        k = len(r) - len(b)
        c = r[-1] / b[-1]
        q[k] = c
        for j in range(len(b)):
            r[k + j] -= c * b[j]
        r = trim(r)
    return trim(q), r


def pmod(a, b):
    return pdivmod(a, b)[1]


def xgcd(a, b):
    old_r, r = trim(a), trim(b)
    old_s, s = [Fraction(1)], [Fraction(0)]
    old_t, t = [Fraction(0)], [Fraction(1)]
    while r != [Fraction(0)]:
        q, rem = pdivmod(old_r, r)
        old_r, r = r, rem
        old_s, s = s, psub(old_s, pmul(q, s))
        old_t, t = t, psub(old_t, pmul(q, t))
    lc = old_r[-1]
    return ([c / lc for c in old_r], [c / lc for c in old_s],
            [c / lc for c in old_t])


def compose(D1, D2, f, g):
    """Cantor composition+reduction, odd-degree model X^2=f(y)."""
    a1, b1 = D1
    a2, b2 = D2
    if a1 == [Fraction(1)]:
        return D2
    if a2 == [Fraction(1)]:
        return D1
    d, s1, s2 = xgcd(a1, a2)
    d2, u, v = xgcd(d, padd(b1, b2))
    s1, s2, s3 = pmul(u, s1), pmul(u, s2), v
    a = pdivmod(pmul(a1, a2), pmul(d2, d2))[0]
    num = padd(padd(pmul(pmul(s1, a1), b2), pmul(pmul(s2, a2), b1)),
               pmul(s3, padd(pmul(b1, b2), f)))
    b = pmod(pdivmod(num, d2)[0], a)
    while deg(a) > g:
        ap = pdivmod(psub(f, pmul(b, b)), a)[0]
        lc = ap[-1]
        a = trim([c / lc for c in ap])
        b = pmod([-c for c in b], a)
    return trim(a), trim(b)


def v2(fr):
    fr = Fraction(fr)
    if fr == 0:
        return INF
    v = 0
    n, d = abs(fr.numerator), fr.denominator
    while n % 2 == 0:
        n //= 2
        v += 1
    while d % 2 == 0:
        d //= 2
        v -= 1
    return v


def newton_delta(a, g):
    """Max delta with all roots v2(y_i) >= delta (a monic deg g)."""
    vals = [Fraction(v2(a[i]), g - i) for i in range(g) if a[i] != 0]
    return min(vals) if vals else Fraction(INF)


def power_sums(a, g, kmax):
    """p_k = sum y_i^k, k=0..kmax, exact Newton + recurrence."""
    e = [Fraction(1)] + [((-1) ** i) * a[g - i] for i in range(1, g + 1)]
    p = [Fraction(0)] * (kmax + 1)
    p[0] = Fraction(g)
    for k in range(1, kmax + 1):
        if k <= g:
            s = Fraction(0)
            for i in range(1, k):
                s += ((-1) ** (i - 1)) * e[i] * p[k - i]
            s += ((-1) ** (k - 1)) * k * e[k]
            p[k] = s
        else:
            p[k] = -sum(a[i] * p[k - g + i] for i in range(g))
    return p


def inv_sqrt_series(t, mmax):
    """c_m: (sum c_m y^m)^2 * f_t(y) = 1, f=1+4(y+...+y^(2t-1))."""
    c = [Fraction(0)] * (mmax + 1)
    c[0] = Fraction(1)
    conv = [Fraction(0)] * (mmax + 1)  # (c*c)_m for m<mmax, filled as we go
    conv[0] = Fraction(1)
    for m in range(1, mmax + 1):
        s = sum(c[i] * c[m - i] for i in range(1, m))
        s += 4 * sum(conv[m - k] for k in range(1, min(m, 2 * t - 1) + 1))
        c[m] = -s / 2
        conv[m] = 2 * c[m] + sum(c[i] * c[m - i] for i in range(1, m))
    return c


def eps_of_b0(b0):
    """b0 odd in Z_(2): +1 if b0=1 mod 4 else -1."""
    assert v2(b0) == 0
    q = b0.denominator % 4
    r = (b0.numerator * pow(q, -1, 4)) % 4
    assert r in (1, 3)
    return 1 if r == 1 else -1


def log_valuations(t, n, a, b, delta, target_tail=18):
    """Return (v2(L_j) list or lower bounds, tail_bound, eps, M)."""
    g = t - 1
    eps = eps_of_b0(b[0])
    # choose M so tail terms (index N=j+m+1 >= M+1) have
    # v >= N*delta - log2(N) > target_tail, monotone for N > 2/delta.
    M = 32
    while True:
        N0 = M + 1
        bound = float(N0 * delta) - math.log2(N0)
        if bound > target_tail and N0 * float(delta) > 2:
            break
        M *= 2
        assert M <= 8192, "series too slow"
    kmax = g + M + 1
    p = power_sums(a, g, kmax)
    # sanity: v2(p_k) >= k*delta for sampled k
    for k in range(1, min(kmax, 60) + 1):
        assert Fraction(v2(p[k])) >= k * delta or p[k] == 0
    c = inv_sqrt_series(t, M)
    assert all(v2(x) >= 0 for x in c), "c_m not 2-integral"
    vals, Ls = [], []
    for j in range(g):
        S = sum(c[m] * p[j + m + 1] / (j + m + 1) for m in range(M))
        S *= eps
        L = S / (n - eps * g)
        Ls.append(L)
        v = v2(L)
        tail = bound - abs(v2(Fraction(n - eps * g)))
        # v exact if strictly below tail bound; else lower bound only
        vals.append(v if v < tail else None)
    return vals, bound, eps, M, Ls


def main():
    nmax = int(sys.argv[1]) if len(sys.argv) > 1 else 80
    ts = [6, 7, 8, 9, 13, 17, 18, 19]
    # self-tests: identity/inverse, series, power sums on planted roots
    f3 = [Fraction(1)] + [Fraction(4)] * 5
    D = ([Fraction(0), Fraction(1)], [Fraction(1)])
    ident = ([Fraction(1)], [Fraction(0)])
    assert compose(ident, D, f3, 2) == D
    negD = (D[0], [Fraction(-1)])
    assert compose(D, negD, f3, 2)[0] == [Fraction(1)]
    c = inv_sqrt_series(7, 40)
    assert c[0] == 1 and c[1] == -2 and all(v2(x) >= 0 for x in c)
    # planted a=(y-2)(y-4)=y^2-6y+8: p1=6,p2=20
    pp = power_sums([Fraction(8), Fraction(-6), Fraction(1)], 2, 4)
    assert pp[1] == 6 and pp[2] == 20 and pp[3] == 72
    print("self_test=1 cantor_identity_inverse=1 series_integral=1 "
          "power_sums_planted=1")

    summary = []
    for t in ts:
        g = t - 1
        f = [Fraction(1)] + [Fraction(4)] * (2 * t - 1)
        cur = ident
        cands = []
        for n in range(1, nmax + 1):
            cur = compose(cur, D, f, g)
            a, b = cur
            assert pmod(psub(f, pmul(b, b)), a) == [Fraction(0)], (t, n)
            if deg(a) != g or n == g:
                continue
            delta = newton_delta(a, g)
            if delta <= 0:
                continue
            if len(b) < 1 or v2(b[0]) != 0:
                continue
            if any(v2(x) < 0 for x in b):
                continue
            # branch identification: v(b(y_i)-b0) > 1 for all i
            if any(Fraction(v2(b[j])) + j * delta <= 1
                   for j in range(1, len(b)) if b[j] != 0):
                continue
            cands.append((n, delta, a, b))
        print(f"t={t} g={g} candidates_n_le_{nmax}="
              f"{[(n, str(d)) for n, d, _, _ in cands]}")
        if not cands:
            summary.append((t, None, None, 0))
            continue
        # best candidate: largest delta, then smallest n
        n, delta, a, b = max(cands, key=lambda z: (z[1], -z[0]))
        vals, tail, eps, M, Ls = log_valuations(t, n, a, b, delta)
        # cross-check: smallest candidate must give same L mod 2^tail
        n2, delta2, a2, b2 = min(cands, key=lambda z: z[0])
        if n2 != n:
            vals2, tail2, eps2, M2, Ls2 = log_valuations(
                t, n2, a2, b2, delta2)
            agree = min(v2(Ls[j] - Ls2[j]) for j in range(g))
            print(f"t={t} crosscheck n={n}_vs_{n2} eps={eps},{eps2} "
                  f"v2_L_agree>={agree} vals2={vals2}")
            assert agree >= min(tail, tail2) - 2, (t, agree, tail, tail2)
            assert vals == vals2
        # parity criterion; None means v >= tail bound (large)
        big = 10 ** 6
        vv = [big if v is None else v for v in vals]
        lhs = min([vv[1] + 1] + vv[2:]) if g >= 2 else big
        parity = 1 if lhs <= vv[0] else 0
        # exactness: criterion decided only if relevant vals are exact
        # or lower bounds already exceed vv[0] (then lhs>vv0 is exact)
        # explicit pivot coordinate for a0=1,a1 even,a.L=0
        pivot = None
        for r in range(2, g):
            if vv[r] <= vv[0]:
                pivot = r
                break
        if pivot is None and vv[1] + 1 <= vv[0]:
            pivot = 1
        print(f"t={t} annihilator_pivot={pivot} "
              f"(a0=1, a1={'even_nonzero' if pivot == 1 else 0}, "
              f"a_pivot=-L0/L_pivot integral={pivot is not None})")
        print(f"t={t} best_n={n} delta={delta} eps={eps} M={M} "
              f"tail_bound={tail:.1f} v2_L={vals} parity_gate={parity} "
              f"lhs={lhs if lhs < big else 'big'} v0={vals[0]}")
        summary.append((t, n, vals, parity))
    print("RESULT crack1 " + " ".join(
        f"t{t}:n={n},parity={par}" for t, n, _, par in summary) +
        " delta_paid=0 closes=0 grh_labels_retained=1 "
        "rank_saturation_owed=1 log_theory_owed=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
