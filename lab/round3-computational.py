#!/usr/bin/env python3
"""
Round 3 computational verification: Jay's uniform odd-m Runge theorem and
pure-N abc Cases 1/2. Exact arithmetic (Fraction / int) throughout, except
explicitly-labelled float diagnostics (required-K lower bounds) and timing.

Reconstructed notation (see report):
  m = 2k+1, S(x) = 4*R_m(x) - 3 = 4*sum_{i=0}^{2k} x^i - 3 = (2y+1)^2
  c_j = 2*C(2j,j)/4^j   (coeffs of 2*(1-t)^(-1/2))
  d(j) = 2j-1-s_2(j)    (signed 2-adic denominator exponent of c_j)
  M_k = 2^{d(k-1)},  A_k(x) = M_k * sum_{j=0}^{k} c_j x^{k-j}  [= file's Q_k]
  P_k(x) = A_k(x) - theta_k,  theta_k = {M_k c_k}  (P_k has integer coeffs)
"""
import math
import random
import time
from fractions import Fraction
from math import comb, gcd, isqrt

random.seed(20261215)


def s2(j):
    return bin(j).count("1")


def v2(n):
    assert n != 0
    n = abs(n)
    e = 0
    while n % 2 == 0:
        n //= 2
        e += 1
    return e


def c(j):
    return Fraction(2 * comb(2 * j, j), 4 ** j)


def d(j):
    return 2 * j - 1 - s2(j)


def M(k):
    return 2 ** d(k - 1)


def theta(k):
    v = M(k) * c(k)
    return v - math.floor(v)


def A_coeffs(k):
    """A_k(x) = sum_{j=0}^k M_k c_j x^{k-j}; return dict exponent -> Fraction."""
    return {k - j: M(k) * c(j) for j in range(k + 1)}


def S_coeffs(k):
    """S(x) = 4*sum_{i=0}^{2k} x^i - 3."""
    out = {i: Fraction(4) for i in range(2 * k + 1)}
    out[0] = Fraction(1)
    return out


def poly_mul(p, q):
    out = {}
    for i, a in p.items():
        for j, b in q.items():
            out[i + j] = out.get(i + j, Fraction(0)) + a * b
    return out


def poly_eval(p, x):
    return sum(a * x ** i for i, a in p.items())


def S_val(k, x):
    # Horner on 4*(1+x+...+x^{2k})-3
    acc = 0
    for _ in range(2 * k + 1):
        acc = acc * x + 1
    return 4 * acc - 3


def rad(n):
    n = abs(n)
    assert n >= 1
    r, p = 1, 2
    while p * p <= n:
        if n % p == 0:
            r *= p
            while n % p == 0:
                n //= p
        p += 1 if p == 2 else 2
    if n > 1:
        r *= n
    return r


def prime_divisors(n):
    """Distinct prime divisors of a (small) n by trial division."""
    n = abs(n)
    out, p = set(), 2
    while p * p <= n:
        if n % p == 0:
            out.add(p)
            while n % p == 0:
                n //= p
        p += 1 if p == 2 else 2
    if n > 1:
        out.add(n)
    return out


def rad_from_candidates(values, candidate_primes):
    """rad(prod(values)) given every prime divisor is in candidate_primes.
    Exact: p | prod iff p divides some value (p prime)."""
    r = 1
    for p in candidate_primes:
        if any(v % p == 0 for v in values):
            r *= p
    return r


print("=" * 78)
print("1. RUNGE: c_j, d(j), identity, M_k, theta_k, ceilings (k=2..10)")
print("=" * 78)
print(f"{'j':>3} {'c_j':>14} {'v2(C(2j,j))':>11} {'s2(j)':>5} {'d(j)':>5} "
      f"{'v2(c_j)':>8} {'d(j)-d(j-1)':>11} {'1+v2(j)':>8}")
for j in range(0, 13):
    cj = c(j)
    v2c = v2(cj.numerator) - v2(cj.denominator)
    assert v2(comb(2 * j, j)) == s2(j), j
    assert v2c == -d(j), (j, v2c, d(j))
    if j >= 1:
        assert d(j) - d(j - 1) == 1 + v2(j), j
    print(f"{j:>3} {str(cj):>14} {v2(comb(2*j, j)):>11} {s2(j):>5} {d(j):>5} "
          f"{v2c:>8} {(d(j)-d(j-1)) if j>=1 else '-':>11} "
          f"{(1+v2(j)) if j>=1 else '-':>8}")
print("checks: v2(C(2j,j))=s2(j); v2(c_j)=-d(j); d(j)-d(j-1)=1+v2(j)  [j=0..12 OK]")
print("note d(0)=-1 (c_0=2); d(j)>=0 for j>=1; d strictly increasing.")

# convolution identity
for r in range(0, 25):
    assert sum(c(j) * c(r - j) for j in range(r + 1)) == 4, r
    assert sum(comb(2 * j, j) * comb(2 * (r - j), r - j)
               for j in range(r + 1)) == 4 ** r, r
print("identity sum_{j=0}^r c_j c_{r-j}=4 and sum C(2j,j)C(2r-2j,r-j)=4^r  [r=0..24 OK]")
assert all(c(j + 1) < c(j) for j in range(0, 30))
print("c_j strictly decreasing (ratio (2j+1)/(2j+2)); c_k<=3/4 for k>=2  [OK]")

print()
print(f"{'k':>3} {'m':>3} {'d(k-1)':>6} {'M_k':>8} {'M_k*c_k':>10} {'theta':>7} "
      f"{'1-theta':>8} {'T=M/(1-th)':>11} {'x_max':>6} {'generic xmax':>12}")
table = {}
for k in range(2, 11):
    mk, th = M(k), theta(k)
    T = Fraction(mk, 1) / (1 - th)
    xmax = math.ceil(1 + T) - 1          # max integer x with x < 1+T
    generic = 2 ** (2 * k - 1 - s2(k))   # x < 1+2^{2k-1-s2(k)}
    # theta has denominator exactly 2^{1+v2(k)} in lowest terms
    assert th.denominator == 2 ** (1 + v2(k)), (k, th)
    assert 1 - th >= Fraction(1, 2 ** (1 + v2(k)))
    assert mk / (1 - th) <= 2 ** (2 * k - 1 - s2(k))
    # P_k integer coeffs: M_k c_j integer for j<k
    for j in range(k):
        assert (mk * c(j)).denominator == 1, (k, j)
    table[k] = (mk, th, T, xmax)
    print(f"{k:>3} {2*k+1:>3} {d(k-1):>6} {mk:>8} {str(mk*c(k)):>10} {str(th):>7} "
          f"{str(1-th):>8} {str(T):>11} {xmax:>6} {generic:>12}")

expected = {2: (1, Fraction(3, 4), 4), 3: (4, Fraction(1, 2), 8),
            4: (8, Fraction(3, 8), 13), 5: (64, Fraction(1, 2), 128),
            6: (128, Fraction(3, 4), 512)}
for k, (mk, th, xmax) in expected.items():
    assert table[k][0] == mk and table[k][1] == th and table[k][3] == xmax, k
print("Jay's table k=2..6 (M, theta, x_max) reproduced exactly  [OK]")
print("generic ceiling 2^{2k-1-s2(k)} is much weaker than actual-theta ceiling")
print("for k=4 (64 vs 13); table uses actual theta.")

print()
print("=" * 78)
print("2. RUNGE: coefficients of M_k^2 S(x) - A_k(x)^2, k=2..12 (exact Fractions)")
print("=" * 78)
for k in range(2, 13):
    mk = M(k)
    A = A_coeffs(k)
    A2 = poly_mul(A, A)
    D = {i: mk * mk * S_coeffs(k).get(i, Fraction(0)) - A2.get(i, Fraction(0))
         for i in range(2 * k + 1)}
    # claims
    for i in range(k, 2 * k + 1):
        assert D[i] == 0, (k, i, D[i])
    for i in range(1, k):
        assert 0 < D[i] < 4 * mk * mk, (k, i, D[i])
        # formula D_i = M^2 * 2 * sum_{j=0}^{2k-i-k-1} c_j c_{2k-i-j}  (missing pairs)
        r = 2 * k - i
        assert D[i] == mk * mk * 2 * sum(c(j) * c(r - j)
                                          for j in range(0, r - k)), (k, i)
    assert D[0] == mk * mk * (1 - c(k) ** 2) > 0, k
    ratios = [D[i] / (mk * mk) for i in range(k)]
    line = (f"k={k:>2} M={mk:>7} D/M^2 coeffs x^0..x^{k-1}: "
            + ", ".join(str(r) for r in ratios))
    if k <= 8:
        print(line)
    else:
        print(f"k={k:>2} M={mk:>7} min D_i/M^2={min(ratios)} "
              f"max D_i/M^2={max(ratios)} (all in (0,4), top k+1 coeffs 0)")
print("claims verified k=2..12: coeffs x^k..x^{2k} are 0; x^1..x^{k-1} in")
print("(0,4M_k^2) with missing-pairs formula; x^0 coeff = M_k^2(1-c_k^2)>0.")
print("hence D(x)>0 for x>=1, so P_k(x)^2 < A_k(x)^2 < M_k^2 S(x) for x>=1")
print("(P_k=A_k-theta_k, A_k>0). Lower squeeze needs no threshold.")

print()
print("squeeze upper side: (P+1)^2-M^2 S = 2A(1-theta)+(1-theta)^2-D(x);")
print("A>=2M x^k and D<4M^2 (x^k-1)/(x-1) give sufficiency of x>=1+M/(1-theta).")
def P_val(k, x):
    """P_k(x) as exact int via Horner on integer coefficients."""
    mk = M(k)
    coeffs = [int(mk * c(j)) for j in range(k)] + [math.floor(mk * c(k))]
    acc = 0
    for a in coeffs:
        acc = acc * x + a
    return acc


for k in range(2, 11):
    mk, th, T, xmax = table[k]
    # P_val agrees with A_k - theta_k
    for x in (2, 3, 10):
        assert P_val(k, x) == poly_eval(A_coeffs(k), x) - th
    # verify strict squeeze at/above threshold: x = xmax+1 .. xmax+25 and large x
    for x in list(range(xmax + 1, xmax + 26)) + [xmax + 10 ** 4, xmax + 10 ** 6]:
        Pv = P_val(k, x)
        assert Pv * Pv < mk * mk * S_val(k, x) < (Pv + 1) ** 2, (k, x)
    # actual crossover: largest x>=2 where upper squeeze fails (scan to xmax)
    fails = []
    for x in range(2, xmax + 1):
        Pv = P_val(k, x)
        if not (mk * mk * S_val(k, x) < (Pv + 1) ** 2):
            fails.append(x)
    assert fails == list(range(2, fails[-1] + 1)) if fails else True
    print(f"k={k:>2} m={2*k+1:>2} threshold x>={xmax+1}: squeeze strict there "
          f"[25 values + xmax+10^4,xmax+10^6 OK]; upper-squeeze failures in "
          f"2..{xmax}: contiguous 2..{fails[-1] if fails else '-'} "
          f"(actual crossover x>={fails[-1]+1 if fails else 2}, "
          f"vs proved ceiling {xmax})")

print()
print("=" * 78)
print("3. RUNGE: exhaustive solution search up to ceilings, m=5,7,9,11,13")
print("=" * 78)
total = 0
for k in range(2, 7):
    mk, th, T, xmax = table[k]
    sols = []
    for x in range(2, xmax + 1):
        s = S_val(k, x)
        t = isqrt(s)
        if t * t == s:
            assert t % 2 == 1
            y = (t - 1) // 2
            N = sum(x ** i for i in range(2 * k + 1))
            assert N == y * y + y + 1
            sols.append((x, y, N))
    total += xmax - 1
    print(f"m={2*k+1:>2} k={k} x=2..{xmax} ({xmax-1} values): solutions "
          f"(x,y,N) = {sols}")
print(f"total x-values across m=5,7,9,11,13: {total}")
print("(x=1 excluded: bases>=2; S(1)=4m-3 would give repunit m, not a solution")
print(" of the original problem since base 1 is disallowed.)")

print()
print("=" * 78)
print("4. PURE-N abc: bridge and exponent arithmetic")
print("=" * 78)
print("bridge: eps=1/q in c<=K_eps rad^{1+eps} gives c^q<=K_eps^q rad^{q+1};")
print("take natural K>=max(1,K_eps):  c^q <= K^q rad^{q+1}. (Variant c^q<=K rad^{q+1}")
print("only renames K^q->K; constants below follow Jay's K^q form.)")
print()
print("Case 1 (n>=4): premises c*x>rad*y^{n-3}, rad<x^2 y^3, x^n<2y^{n-1}.")
print(" (rad y^{n-3})^q<(cx)^q<=K^q rad^{q+1} x^q => y^{q(n-3)}<K^q rad x^q")
print("   <K^q x^{q+2} y^3; raise to n, x^{(q+2)n}<2^{q+2} y^{(q+2)(n-1)}:")
print(" y^{E} < 2^{q+2} K^{qn},  E(q,n)=qn(n-3)-3n-(q+2)(n-1).")
print(f"{'q':>4} " + " ".join(f"n={n:<5}" for n in range(4, 9)) + "   E(q,4)=q-18")
for q in (18, 19, 20, 21):
    Es = [q * n * (n - 3) - 3 * n - (q + 2) * (n - 1) for n in range(4, 9)]
    print(f"{q:>4} " + " ".join(f"{E:<7}" for E in Es))
for n in range(4, 50):
    assert 20 * n * (n - 3) - 3 * n - 22 * (n - 1) == 20 * n * n - 85 * n + 22
print("q=20: E=20n^2-85n+22; n=4: E=2 => y^2<2^{22}K^{80}  [matches Jay]")
print("n>=5: y^{20n^2-85n}<y^{E}<2^{22}K^{20n}<=(2^{22}K^{20})^n")
print(" => y^{20n-85}<2^{22}K^{20} (contrapositive of pow monotonicity in N);")
print(" 20n-85>=15, y>=3 bounds n; y^{15}<=y^{20n-85} bounds y.")
print("q=19 also gives E(19,4)=1>0 (y<2^{21}K^{76}) but E/n not integral-clean;")
print("q=18 gives E=0 at n=4: no bound. So q>=19 necessary for this route,")
print("q=20 is the clean choice, not the minimum.")
print()
print("Case 2 (n=3,m>=6): premises 4x^2 c>rad*u, rad<3x^3 u, u^2>3x^{m-1}.")
print(" (rad u)^q<(4x^2c)^q<=4^q x^{2q}K^q rad^{q+1} => u^q<(4K)^q x^{2q} rad")
print("   <3(4K)^q x^{2q+3} u => u^{q-1}<3(4K)^q x^{2q+3}; square:")
print(" u^{2q-2}<9(4K)^{2q} x^{4q+6}, and u^{2q-2}>3^{q-1} x^{(m-1)(q-1)}:")
print(" 3^{q-1} x^{E} < 9(4K)^{2q},  E(q,m)=(m-1)(q-1)-(4q+6).")
print(f"{'q':>4} " + " ".join(f"m={m:<5}" for m in range(6, 11)) + "   E(q,6)=q-11")
for q in (11, 12, 13):
    Es = [(m - 1) * (q - 1) - (4 * q + 6) for m in range(6, 11)]
    print(f"{q:>4} " + " ".join(f"{E:<7}" for E in Es))
for m in range(6, 50):
    assert (m - 1) * 11 - 54 == 11 * m - 65
print("q=12: 3^{11}x^{11m-11}<9(4K)^{24}x^{54} => 3^9 x^{11m-65}<(4K)^{24}")
print(" [matches Jay]; 11m-65>=1 (m>=6), x>=2 bounds m and x.")
print("q=12 is minimal integer for this route (q=11 gives E=0 at m=6).")

print()
print("=" * 78)
print("5. PURE-N abc: g|4, g by x mod 4, radical bound")
print("=" * 78)
print("A=(x-1)u^2, B=3x+1, C=4x^m, A+B=C, g=gcd(A,B,C)=gcd(B,C).")
print("gcd(3x+1,x)=1 => gcd(B,C)=gcd(3x+1,4).")
for x in range(2, 2000):
    for m in (5, 6, 13):
        assert gcd(3 * x + 1, 4 * x ** m) == gcd(3 * x + 1, 4)
    g = gcd(3 * x + 1, 4)
    expect = 1 if x % 2 == 0 else (4 if x % 4 == 1 else 2)
    assert g == expect, x
print("x=2..1999, m in {5,6,13}: gcd(3x+1,4x^m)=gcd(3x+1,4);")
print("g=1 (x even), g=4 (x=1 mod4), g=2 (x=3 mod4)  [OK]")
for x in range(2, 10):
    print(f"  x={x} x mod4={x%4} 3x+1={3*x+1} g={gcd(3*x+1,4)}")

# radical bound standalone: a=(x-1)u^2/g, b=(3x+1)/g, c=4x^m/g, u odd
trials = 0
worst = Fraction(0)
for _ in range(30000):
    x = random.randint(2, 500)
    m = random.randint(5, 15)
    u = 2 * random.randint(1, 10 ** 6) + 1
    g = gcd(3 * x + 1, 4)
    a, b, cc = (x - 1) * u * u // g if ((x - 1) * u * u) % g == 0 else None, \
        (3 * x + 1) // g, 4 * x ** m // g
    if a is None:
        continue  # in real triple g|A because A=C-B; standalone needs g|(x-1)u^2
    cand = (prime_divisors(x - 1) | prime_divisors(u)
            | prime_divisors(3 * x + 1) | prime_divisors(2 * x))
    lhs = rad_from_candidates([a, b, cc], cand)
    rhs = Fraction(x * (x - 1) * (3 * x + 1) * u, g)
    assert lhs <= rhs, (x, m, u, lhs, rhs)
    assert lhs < 3 * x ** 3 * u
    worst = max(worst, Fraction(lhs, 1) / rhs)
    trials += 1
print(f"rad(abc)<=x(x-1)(3x+1)u/g<3x^3 u: {trials} random standalone trials")
print(f"(x<=500,m<=15,u odd<=2e6, g|(x-1)u^2) all OK; worst lhs/rhs={float(worst):.4f}")
print("proof allocation: rad(b)<=(3x+1)/g; rad(a)rad(c)<=x(x-1)u by cases:")
print(" g=1,x even: rad(c)=rad(x)<=x, rad(a)<=(x-1)u.")
print(" g=2,x=3(4): rad(c)=2rad(x)<=2x, rad(a)<=((x-1)/2)u (x-1 even, u odd).")
print(" g=4,x=1(4): rad(c)=rad(x)<=x, rad(a)<=(x-1)u.")
print(" (rad(a)<=rad((x-1)u)<= (x-1)u etc.; rad(abc)<=rad(a)rad(b)rad(c) always.)")
# verify allocation claims directly
for _ in range(20000):
    x = random.randint(2, 10 ** 5)
    m = random.randint(5, 15)
    u = 2 * random.randint(1, 10 ** 5) + 1
    g = gcd(3 * x + 1, 4)
    if ((x - 1) * u * u) % g:
        continue
    a = (x - 1) * u * u // g
    cc = 4 * x ** m // g
    ra = rad_from_candidates([a], prime_divisors(x - 1) | prime_divisors(u) | {2})
    rc = rad_from_candidates([cc], prime_divisors(2 * x))
    assert ra * rc <= x * (x - 1) * u, (x, m, u)
print("allocation rad(a)rad(c)<=x(x-1)u verified on 20000 random trials  [OK]")

print()
print("actual solutions as Case-2 triples (x=2):")
for (x, m, y) in [(2, 5, 5), (2, 13, 90)]:
    u = 2 * y + 1
    g = gcd(3 * x + 1, 4)
    A, B, C = (x - 1) * u * u, 3 * x + 1, 4 * x ** m
    assert A + B == C
    a, b, cc = A // g, B // g, C // g
    r = rad(a * b * cc)
    print(f" m={m} y={y} u={u} g={g} (a,b,c)=({a},{b},{cc}) rad={r} "
          f"bound x(x-1)(3x+1)u/g={x*(x-1)*(3*x+1)*u//g}")
    print(f"   4x^2 c={4*x*x*cc} > rad*u={r*u}: {4*x*x*cc > r*u}; "
          f"u^2={u*u} > 3x^(m-1)={3*x**(m-1)}: {u*u > 3*x**(m-1)}")
    # required K for q=12 on this triple (float diagnostic only)
    Kreq = cc / r ** (13 / 12)
    print(f"   q=12 abc on this triple needs K>={Kreq:.4f} (float diagnostic)")
    assert 4 * x * x * cc > r * u and u * u > 3 * x ** (m - 1)

print()
print("premise-implication brute checks (abstract integers satisfying premises):")
cnt1 = 0
for _ in range(200000):
    n = random.randint(4, 9)
    x = random.randint(2, 60)
    y = random.randint(x + 1, 200)
    if not x ** n < 2 * y ** (n - 1):
        continue
    r_ = random.randint(2, x * x * y ** 3 - 1)
    K = random.randint(1, 50)
    # c must satisfy rad*y^{n-3}/x < c and c^20<=K^20 rad^21
    lo = r_ * y ** (n - 3) // x + 1
    hi = isqrt(isqrt(K ** 20 * r_ ** 21))  # not exact 20th root; use pow check below
    # find a c by scanning a few candidates near lo
    for cc in range(lo, lo + 3):
        if cc ** 20 <= K ** 20 * r_ ** 21:
            assert y ** (20 * (n - 3)) < K ** 20 * r_ * x ** 20
            assert y ** (20 * n * (n - 3)) < 2 ** 22 * K ** (20 * n) * y ** (25 * n - 22)
            assert y ** (20 * n * n - 85 * n + 22) < 2 ** 22 * K ** (20 * n)
            if n == 4:
                assert y * y < 2 ** 22 * K ** 80
            else:
                assert y ** (20 * n - 85) < 2 ** 22 * K ** 20
            cnt1 += 1
            break
print(f"Case 1 chain: {cnt1} premise-satisfying random instances, conclusions OK")
cnt2 = 0
for _ in range(200000):
    m = random.randint(6, 12)
    x = random.randint(2, 60)
    u = 2 * random.randint(1, 5000) + 1
    if not u * u > 3 * x ** (m - 1):
        continue
    r_ = random.randint(2, 3 * x ** 3 * u - 1)
    K = random.randint(1, 50)
    lo = r_ * u // (4 * x * x) + 1
    for cc in range(lo, lo + 3):
        if cc ** 12 <= K ** 12 * r_ ** 13:
            assert u ** 12 < (4 * K) ** 12 * x ** 24 * r_
            assert u ** 11 < 3 * (4 * K) ** 12 * x ** 27
            assert 3 ** 9 * x ** (11 * m - 65) < (4 * K) ** 24
            cnt2 += 1
            break
print(f"Case 2 chain: {cnt2} premise-satisfying random instances, conclusions OK")

print()
print("constituent inequalities on random data:")
# Case1 rad bound standalone: a=(x-1)y^n/g etc, g=gcd of the three
for _ in range(20000):
    x = random.randint(2, 50)
    y = random.randint(x + 1, 100)
    n = random.randint(4, 8)
    mm = random.randint(n + 1, n + 6)
    A1, B1, C1 = (x - 1) * y ** n, y - x, (y - 1) * x ** mm
    g = gcd(gcd(A1, B1), C1)
    cand = (prime_divisors(x - 1) | prime_divisors(y) | prime_divisors(y - x)
            | prime_divisors(y - 1) | prime_divisors(x))
    assert rad_from_candidates([A1 // g, B1 // g, C1 // g], cand) < x * x * y ** 3
print("Case1 rad(abc)<x^2y^3 standalone: 20000 random (x<y,n<m) trials OK")
# x^n<2y^{n-1} from x^{m-1}<R_n(y), m>n
cnt = 0
for _ in range(50000):
    x = random.randint(2, 30)
    y = random.randint(3, 60)
    n = random.randint(4, 8)
    mm = random.randint(n + 1, n + 5)
    if x ** (mm - 1) < sum(y ** i for i in range(n)):
        assert x ** n < 2 * y ** (n - 1)
        cnt += 1
print(f"x^n<2y^(n-1) given x^(m-1)<R_n(y): {cnt} premise instances OK")
# u^2>3x^{m-1} and 4x^2c>rad u given equation: only solutions; verify the
# algebraic step (x-1)u^2=4x^m-(3x+1) => u^2>3x^{m-1} as pure inequality:
for x in range(2, 200):
    for m in range(6, 20):
        # 4x^m-(3x+1) > 3(x-1)x^{m-1}  <=> x^m+3x^{m-1}>3x+1
        assert 4 * x ** m - (3 * x + 1) > 3 * (x - 1) * x ** (m - 1)
print("u^2>3x^(m-1) algebraic step: x=2..199,m=6..19 OK")
print("4x^2c>rad*u step: c/rad>=4x^{m-1}/((x-1)(3x+1)u) and")
print(" 16x^{m+1}>(3x+1)(x-1)u^2 since (x-1)u^2<4x^m and 4x>3x+1 (x>1):")
for x in range(2, 200):
    assert 4 * x > 3 * x + 1
print("  verified trivial factor; full step checked on solutions above.")

print()
print("=" * 78)
print("6. FINITE-CHECK FEASIBILITY (Python benchmark only; no Lean run)")
print("=" * 78)
cases = [(5, 4), (7, 8), (9, 13), (11, 128), (13, 512)]
for m, xmax in cases:
    k = (m - 1) // 2
    s = S_val(k, xmax)
    t = isqrt(s)
    print(f"m={m:>2} xmax={xmax:>3} count={xmax-1:>3} max S bits={s.bit_length()} "
          f"digits={len(str(s))} sqrt bits={t.bit_length()} digits={len(str(t))}")


def check_all():
    out = []
    for m, xmax in cases:
        k = (m - 1) // 2
        for x in range(2, xmax + 1):
            s = S_val(k, x)
            t = isqrt(s)
            if t * t == s:
                out.append((m, x))
    return out


assert check_all() == [(5, 2), (13, 2)]
reps = 200
t0 = time.perf_counter()
for _ in range(reps):
    check_all()
dt = time.perf_counter() - t0
print(f"Python: all {sum(x-1 for _, x in cases)} checks x{reps} reps: "
      f"{dt:.3f}s total, {dt/reps*1000:.3f} ms per full sweep, "
      f"{dt/reps/sum(x-1 for _, x in cases)*1e6:.2f} us per x")
# worst single case
reps2 = 20000
t0 = time.perf_counter()
for _ in range(reps2):
    s = S_val(6, 512)
    t = isqrt(s)
    _ = t * t == s
dt2 = time.perf_counter() - t0
print(f"Python worst case m=13,x=512 (Horner+isqrt+square): "
      f"{dt2/reps2*1e6:.2f} us per check")
# naive pow-sum variant
t0 = time.perf_counter()
for _ in range(reps2):
    s = 4 * sum(512 ** i for i in range(13)) - 3
    t = isqrt(s)
    _ = t * t == s
dt3 = time.perf_counter() - t0
print(f"Python worst case naive sum of powers: {dt3/reps2*1e6:.2f} us per check")

print()
print("modular prefilter survival (for scale only; decide-all is already tiny):")
for mod in (3, 5, 8, 11, 16, 64):
    sq = {pow(i, 2, mod) for i in range(mod)}
    surv = sum(1 for m, xmax in cases for x in range(2, xmax + 1)
               if S_val((m - 1) // 2, x) % mod in sq)
    print(f" mod {mod:>2}: {surv}/660 survive")
sq16 = {pow(i, 2, 16) for i in range(16)}
sq3 = {pow(i, 2, 3) for i in range(3)}
surv = sum(1 for m, xmax in cases for x in range(2, xmax + 1)
           if S_val((m - 1) // 2, x) % 16 in sq16
           and S_val((m - 1) // 2, x) % 3 in sq3)
print(f" mod 16 and mod 3 combined: {surv}/660 survive")
print()
print("Jay update: m=13 decide over x in [3,512] only (x=2 gives 8191),")
print("Nat.sqrt square test, optional mod 3/5/7/11/13 prefilter.")
xs13 = list(range(3, 513))
mods = (3, 5, 7, 11, 13)
sqmods = {p: {pow(i, 2, p) for i in range(p)} for p in mods}
for p in mods:
    surv_p = [x for x in xs13 if S_val(6, x) % p in sqmods[p]]
    print(f" mod {p:>2}: residues {sorted(sqmods[p])}; survivors "
          f"{len(surv_p)}/510 = {len(surv_p)/510*100:.2f}%, "
          f"eliminated {510-len(surv_p)} = {(510-len(surv_p))/510*100:.2f}%")
surv_all = [x for x in xs13
            if all(S_val(6, x) % p in sqmods[p] for p in mods)]
print(f" combined mod 3,5,7,11,13: survivors {len(surv_all)}/510 "
      f"= {len(surv_all)/510*100:.4f}%, eliminated {510-len(surv_all)} "
      f"= {(510-len(surv_all))/510*100:.4f}%")
print(" VERDICT: ~96% elimination claim is FALSE for this prime set: 0%.")
print(" mechanism: x=1 mod p gives S=4*13-3=49=7^2 (QR mod every p).")
print(" p in {3,5,7,13}: p-1 divides 12, so x!=1 mod p gives x^12=1 and")
print("   sum_{i=0}^{12}x^i = 1+sum_{i=0}^{11}x^i = 1, hence S=1 mod p.")
print(" p=11: x!=1 gives sum = 1+x+x^2 (x^10=1), S=4x^2+4x+1=(2x+1)^2 mod 11.")
for p in mods:
    for x in range(p):
        s_mod = (4 * sum(pow(x, i, p) for i in range(13)) - 3) % p
        if x == 1:
            assert s_mod == 49 % p
        elif p == 11:
            assert s_mod == (2 * x + 1) ** 2 % p
        else:
            assert s_mod == 1
print(" mechanism verified residue-by-residue for p=3,5,7,11,13  [OK]")
print(" working alternative primes (exact counts, x=3..512):")
for alt in [(17,), (17, 19), (17, 19, 23), (17, 19, 23, 29),
            (17, 19, 23, 29, 31)]:
    sq_alt = {p: {pow(i, 2, p) for i in range(p)} for p in alt}
    s_alt = [x for x in xs13
             if all(S_val(6, x) % p in sq_alt[p] for p in alt)]
    print(f"  mods {alt}: survivors {len(s_alt)}/510 "
          f"= {len(s_alt)/510*100:.2f}%, eliminated "
          f"{(510-len(s_alt))/510*100:.2f}%")
# no survivor is actually a square; x=2 is the excluded solution
assert all(isqrt(S_val(6, x)) ** 2 != S_val(6, x) for x in xs13)
assert isqrt(S_val(6, 2)) ** 2 == S_val(6, 2)
# theoretical survival density product over p of (#residues)/p
dens = Fraction(1)
for p in mods:
    dens *= Fraction(len(sqmods[p]), p)
print(f" theoretical density prod_p (#QR mod p)/p = {dens} = {float(dens)*100:.4f}%"
      f" survival, {100-float(dens)*100:.4f}% elimination")
print(" (S(x) mod p is not equidistributed in x a priori; exact count above")
print("  is the finite-range truth, density is only the heuristic.)")


def check13(prefilter):
    out = []
    for x in xs13:
        s = S_val(6, x)
        if prefilter and not all(s % p in sqmods[p] for p in mods):
            continue
        t = isqrt(s)
        if t * t == s:
            out.append(x)
    return out


assert check13(False) == check13(True) == []
for pf in (False, True):
    reps3 = 2000
    t0 = time.perf_counter()
    for _ in range(reps3):
        check13(pf)
    dtp = time.perf_counter() - t0
    print(f"Python m=13 x=3..512 prefilter={pf}: {dtp/reps3*1000:.3f} ms/sweep, "
          f"{dtp/reps3/510*1e6:.2f} us per x")
print("note: Python prefilter still computes S(x) (110-bit) before mod; in Lean")
print("kernel Nat.mod on 110-bit literals is GMP-cheap and && short-circuits")
print("Nat.sqrt, but the bridge lemma (square => QR mod p for 5 primes) is")
print("extra proof surface vs 510 direct Nat.sqrt tests. Python timing only.")
print()
print("ALL ASSERTIONS PASSED")
