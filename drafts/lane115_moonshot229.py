#!/usr/bin/env python3
"""Moonshot 229 exact test: big Witt vectors / ghost components for H2.

For a base z define ghost components w_n = R_n(z) = 1+z+...+z^(n-1).
Over Q the ghost map is an isomorphism, so Witt coordinates a_n are
determined by  w_n = sum_{d|n} d * a_d^(n/d),  a_1 = w_1 = 1.
For prime p: a_p = (R_p(z) - 1)/p.
Claim tested: a_p integral iff p does NOT divide z-1
(since R_p(1+d) = p + C(p,2)d + ... + d^(p-1) == d^(p-1) mod p).
Hence a^(y) integral at all prime indices iff y = 2 (for y > 2),
yet genuine t=1 solutions y = x^2+x (e.g. x=2, y=6) have
non-integral a_5 = 1554/5.  So H2 does not imply Witt integrality.
Stdlib only, exact Fractions.
"""
from fractions import Fraction


def R(n, z):
    return sum(z ** i for i in range(n))


def witt_coords(z, N):
    a = [None] * (N + 1)
    for n in range(1, N + 1):
        s = R(n, z) - sum(d * a[d] ** (n // d)
                          for d in range(1, n) if n % d == 0)
        a[n] = Fraction(s, n)
    return a


def primes_upto(N):
    sieve = [True] * (N + 1)
    sieve[0:2] = [False, False]
    for i in range(2, int(N ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = [False] * len(sieve[i * i::i])
    return [i for i, v in enumerate(sieve) if v]


def spf(n):
    for p in primes_upto(n):
        if n % p == 0:
            return p
    return n


def main():
    # 1. Ghost reconstruction sanity + prime-index formula, exact.
    for z in range(2, 31):
        a = witt_coords(z, 24)
        for n in range(1, 25):
            assert sum(d * a[d] ** (n // d)
                       for d in range(1, n + 1) if n % d == 0) == R(n, z)
        for p in primes_upto(23):
            assert a[p] == Fraction(R(p, z) - 1, p)
    print("ghost_reconstruction_and_prime_formula: OK (z=2..30, n<=24)")

    # 2. a_p integral iff p ∤ (z-1); R_p(z) mod p == (z-1)^(p-1) mod p.
    bad = 0
    for z in range(2, 201):
        for p in primes_upto(50):
            assert R(p, z) % p == pow(z - 1, p - 1, p)
            integral = (R(p, z) - 1) % p == 0
            if integral != ((z - 1) % p != 0):
                bad += 1
    print(f"prime_screen_equivalence: violations={bad} (z=2..200, p<=50)")

    # 3. Known screens repackaged: a_2 integral iff y even;
    #    a_3 integral iff y != 1 mod 3.
    for y in range(2, 501):
        assert ((R(2, y) - 1) % 2 == 0) == (y % 2 == 0)
        assert ((R(3, y) - 1) % 3 == 0) == (y % 3 != 1)
    print("a2_a3_screens: OK (y=2..500)")

    # 4. y=2 is integral (all coords n<=60); every y>2 fails at spf(y-1).
    a2 = witt_coords(2, 60)
    assert all(v.denominator == 1 for v in a2[1:])
    print(f"y=2 integral n<=60: OK a1..a8={[str(v) for v in a2[1:9]]}")
    for y in range(3, 101):
        p = spf(y - 1)
        assert Fraction(R(p, y) - 1, p).denominator == p
    print("every y=3..100 non-integral at p=spf(y-1): OK")

    # 5. Genuine t=1 solutions violate integrality: y=x^2+x, R_2(y)=R_3(x).
    rows = []
    for x in range(2, 21):
        y = x * x + x
        assert R(2, y) == R(3, x) == x * x + x + 1
        p = spf(y - 1)
        ap = Fraction(R(p, y) - 1, p)
        assert ap.denominator == p > 1
        rows.append((x, y, p, ap))
    for x, y, p, ap in rows[:6]:
        print(f"t1_solution x={x} y={y} spf(y-1)={p} a_p={ap} nonintegral")
    print(f"t1_solutions_x2..20_all_nonintegral: {len(rows)}/{len(rows)}")

    # 6. Headline counterexample.
    a6 = witt_coords(6, 10)
    print(f"headline: R_2(6)={R(2,6)}=R_3(2)={R(3,2)} "
          f"a^(6)_1..6={[str(v) for v in a6[1:7]]}")
    assert a6[5] == Fraction(1554, 5)
    print("RESULT moonshot229 verdict=KILLED delta_paid=0 closes=0 EXIT:0")


if __name__ == "__main__":
    main()
