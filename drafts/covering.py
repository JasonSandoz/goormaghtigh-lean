#!/usr/bin/env python3
"""Covering-kill audit (R2C claims): QR covers on thin y-families, t=17,18,19.

Curve pinned: X^2 = f_t(y) = 4*R_{2t}(y)-3, R_m(y)=sum_{i<m} y^i,
so f_t(y)=1+4(y+...+y^{2t-1}), f_t(0)=1, f_t(-1)=-3, f_t(1)=8t-3.
A prime p kills a y-class if Legendre(f_t(y) mod p / p) = -1; modulus 9
kills if f_t(y) mod 9 not in squares {0,1,4,7}.  All checks exact.

Claims tested (parent paste, R2C):
  C1  y=2^a 3^b (a,b>=0) killed at t17/18/19.  Paste: 23/48/27 primes,
      periods (51840,6480)/(1296000,2592000)/(129600,103680).
      The paste gives no prime lists, so its exact sets are not checkable;
      instead this file verifies explicit certificates found by greedy
      search (smaller): t17 17 primes period (5040,5040), t19 24 primes
      period (5040,5040), t18 29 primes period (277200,277200)
      (24 primes at period 5040 leave 18 classes; 5 extra primes kill
      their lifts, checked by exact point expansion).
  C2  y=6^k killed: t17 {5}; t18 {43,101,181,241,1171,1201} period 60;
      t19 {13,43,97,1297} period 24.  Verified exactly as stated.
  C3  y=2^a*m, a>=1, odd m<=51: 78/78 (t,m) pairs killed.
      Verified by greedy cover search (primes with ord_p(2)<=120, p<=20000,
      plus modulus 9); covering all a-residues mod L covers a>=1.
      Standouts verified exactly: t19 m=1 by {9,241}; m=11,13,21 by {31}.
  C4  No solutions 2<=y<=20,000,000 at t17/18/19.  Verified by QR sieve
      (odd y: f_t(y)=5 mod 8, nonsquare; even y: primes p<=131 suffice).
  C5  Universal y=1 mod p rule: f_t(y)=8t-3 mod p.  y=6^k (p=5) killed
      iff t=0,2 mod 5; y=4^k (p=3) killed if t=1 mod 3; y=1 mod 9 killed
      iff t=0,1,3,4,7 mod 9 (8t-3 mod 9 nonsquare), covering 10^k (k>=1)
      and 3^b+1 ONLY for b>=2.  Caveat: b=0,1 (y=2,4) are not covered by
      the mod-9 argument; y=4 is killed mod 5 (y=-1, f=-3=2 mod 5) for
      all t, y=2,t=1 is an actual square (outside H2 range), y=2 for
      larger t in those classes needs a separate prime.  k=0 (y=1):
      f=8t-3=5 mod 8, nonsquare for all t.

Ceiling whole: thin families + finite sieve only.  y>2e7 is negligible
against C19 log y<=35.45 and t17/t18 have no height bound; no slice
closes, delta_paid=0 closes=0, GRH labels unchanged.  No git/heavy.

Friction footer: covering claims must ship the prime list, the exponent
periods (ord_p(2), ord_p(3)) whose lcm is quoted, and the exponent
range actually covered (a,b>=0 vs a>=1 vs b>=2): the paste's C1 sets
were uncheckable as stated, and C5's 3^b+1 silently needs b>=2 for the
mod-9 step.  Rule: a cover is a certificate (primes + periods + range),
never a prime count alone.
"""
import math
import time

import numpy as np

TARGETS = (17, 18, 19)


def primes_upto(n):
    s = np.ones(n + 1, bool)
    s[:2] = False
    for i in range(2, int(n ** 0.5) + 1):
        if s[i]:
            s[i * i::i] = False
    return np.flatnonzero(s).tolist()


def is_prime(n):
    if n < 2:
        return False
    if n % 2 == 0:
        return n == 2
    d = 3
    while d * d <= n:
        if n % d == 0:
            return False
        d += 2
    return True


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


def f_mod(t, y, p):
    """f_t(y) mod prime p, exact."""
    y %= p
    if y == 1:
        return (8 * t - 3) % p
    return (4 * (pow(y, 2 * t, p) - 1) * pow(y - 1, -1, p) - 3) % p


def f_mod_general(t, y, mod):
    """f_t(y) mod arbitrary modulus via the defining sum."""
    return (1 + 4 * sum(pow(y, i, mod) for i in range(1, 2 * t))) % mod


def order_mod(a, p):
    o = p - 1
    n = p - 1
    fac = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            fac.append(d)
            while n % d == 0:
                n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        fac.append(n)
    for q in fac:
        while o % q == 0 and pow(a, o // q, p) == 1:
            o //= q
    return o


# ---------- self-tests / controls ----------
def self_tests():
    for t in TARGETS:
        assert f_mod(t, 0, 101) == 1          # known point (0,1) survives QR
        assert f_mod(t, -1, 101) == (-3) % 101
        assert f_mod(t, 1, 101) == (8 * t - 3) % 101
        for y in (1, 3, 5, 7):                # odd y: f = 5 mod 8
            assert f_mod_general(t, y, 8) == 5
    # mutation control: f+1 at y=0 is 2, a QNR mod 5 -- the kill test fires
    assert legendre(1 + 1, 5) == -1 and legendre(1, 5) == 1
    print("self_test f_values=1 odd_mod8=5 mutation=1")


# ---------- C2: y = 6^k, exact stated sets ----------
def test_six_pow():
    claims = {17: [5], 18: [43, 101, 181, 241, 1171, 1201],
              19: [13, 43, 97, 1297]}
    periods = {}
    for t, ps in claims.items():
        assert all(is_prime(p) for p in ps)
        L = 1
        for p in ps:
            L = math.lcm(L, order_mod(6, p))
        periods[t] = L
        for k in range(L):
            assert any(legendre(f_mod(t, pow(6, k, p), p), p) == -1
                       for p in ps), (t, k)
    assert periods == {17: 1, 18: 60, 19: 24}, periods
    # t17 mechanism: 6^k=1 mod 5, f=133=3 mod 5, QNR
    assert (8 * 17 - 3) % 5 == 3 and legendre(3, 5) == -1
    print(f"C2 six_pow periods={periods} exact_sets=1")


# ---------- C3: y = 2^a * m, odd m<=51, greedy covers ----------
def test_two_pow_m():
    cand = []
    for p in primes_upto(20000):
        if p <= 3:
            continue
        d = order_mod(2, p)
        if d <= 120:
            cand.append((p, d))
    sq9 = {x * x % 9 for x in range(9)}

    def patterns(t, m):
        out = []
        for p, d in cand:
            if m % p == 0:
                continue
            kill = {a for a in range(d)
                    if legendre(f_mod(t, m * pow(2, a, p), p), p) == -1}
            if kill:
                out.append((p, d, kill))
        kill9 = {a for a in range(6)
                 if f_mod_general(t, m * pow(2, a, 9), 9) not in sq9}
        if kill9:
            out.append((9, 6, kill9))
        return out

    def greedy(t, m):
        pats = patterns(t, m)
        uncovered, L, chosen = {0}, 1, []
        while uncovered:
            best = None
            for p, d, kill in pats:
                if p in chosen:
                    continue
                L2 = math.lcm(L, d)
                if L2 > 200000:
                    continue
                cnt = tot = 0
                for r in uncovered:
                    for x in range(r, L2, L):
                        tot += 1
                        if x % d in kill:
                            cnt += 1
                key = (cnt / tot, -L2, -p)
                if best is None or key > best[0]:
                    best = (key, p, d, kill, L2, cnt)
            assert best is not None and best[5] > 0, (t, m, chosen)
            _, p, d, kill, L2, _ = best
            uncovered = {x for r in uncovered for x in range(r, L2, L)
                         if x % d not in kill}
            L = L2
            chosen.append(p)
        return chosen, L

    total = 0
    max_primes = 0
    for t in TARGETS:
        for m in range(1, 52, 2):
            chosen, L = greedy(t, m)
            total += 1
            max_primes = max(max_primes, len(chosen))
    assert total == 78
    # standouts, exact
    for m in (11, 13, 21):  # t19, single prime 31, ord_31(2)=5
        assert all(legendre(f_mod(19, m * pow(2, a, 31), 31), 31) == -1
                   for a in range(5))
    # t19 m=1 by {9,241}: mod 9 kills a!=1 mod 6; 241 kills a=1 mod 6 lifts
    for a in range(24):
        kill9 = f_mod_general(19, pow(2, a, 9), 9) not in sq9
        kill241 = legendre(f_mod(19, pow(2, a, 241), 241), 241) == -1
        assert kill9 or kill241, a
    print(f"C3 two_pow_m covered=78/78 max_primes={max_primes} "
          f"standouts_exact=1")


# ---------- C1: y = 2^a 3^b, explicit certificates ----------
CERT_5040 = {
    17: [5, 11, 181, 41, 337, 17, 37, 71, 127, 211, 13, 2521, 61, 7,
         31, 241, 3361],
    18: [5, 113, 17, 281, 11, 673, 337, 421, 1009, 2017, 43, 3361, 41,
         2521, 181, 13441, 31, 241, 631, 127, 211, 71, 61, 577],
    19: [577, 97, 13, 2521, 19, 37, 241, 127, 13441, 281, 2017, 61, 73,
         113, 3361, 1009, 673, 43, 17, 5, 181, 7, 41, 11],
}
CERT_T18_EXTRA = [89, 661, 55201, 1201, 701]
T18_RESIDUAL_5040 = [[58, 222], [294, 3926], [434, 6], [434, 1686],
                     [434, 3366], [1194, 990], [1738, 222], [2114, 6],
                     [2114, 1686], [2114, 3366], [2954, 846], [2954, 2526],
                     [2954, 4206], [3418, 3582], [4354, 566], [4634, 846],
                     [4634, 2526], [4634, 4206]]


def torus_uncovered(t, primes, A=5040, B=5040):
    unc = np.ones((A, B), bool)
    for p in primes:
        assert is_prime(p), p
        d2, d3 = order_mod(2, p), order_mod(3, p)
        assert A % d2 == 0 and B % d3 == 0, (p, d2, d3)
        pat = np.zeros((d2, d3), bool)
        p2 = [pow(2, a, p) for a in range(d2)]
        p3 = [pow(3, b, p) for b in range(d3)]
        for a in range(d2):
            for b in range(d3):
                if legendre(f_mod(t, p2[a] * p3[b] % p, p), p) == -1:
                    pat[a, b] = True
        unc &= ~np.tile(pat, (A // d2, B // d3))
    return unc


def test_two_three_pow():
    unc17 = torus_uncovered(17, CERT_5040[17])
    assert int(unc17.sum()) == 0
    unc19 = torus_uncovered(19, CERT_5040[19])
    assert int(unc19.sum()) == 0
    unc18 = torus_uncovered(18, CERT_5040[18])
    rem = np.argwhere(unc18).tolist()
    assert rem == T18_RESIDUAL_5040, rem
    # extra primes: exact lift expansion of the 18 residual classes
    A = B = 5040
    pts = {tuple(r) for r in rem}
    for p in CERT_T18_EXTRA:
        assert is_prime(p), p
        A2 = math.lcm(A, order_mod(2, p))
        B2 = math.lcm(B, order_mod(3, p))
        cache = {}
        new = set()
        for a0, b0 in pts:
            for a in range(a0, A2, A):
                pa = pow(2, a, p)
                for b in range(b0, B2, B):
                    y = pa * pow(3, b, p) % p
                    if y not in cache:
                        cache[y] = legendre(f_mod(18, y, p), p)
                    if cache[y] != -1:
                        new.add((a, b))
        pts, A, B = new, A2, B2
    assert not pts and (A, B) == (277200, 277200), (len(pts), A, B)
    print("C1 two_three_pow t17 primes=17 period=(5040,5040) left=0 "
          "t18 primes=29 period=(277200,277200) left=0 "
          "t19 primes=24 period=(5040,5040) left=0 "
          "claimed_counts=23,48,27")


# ---------- C4: sieve y<=2e7 ----------
def test_sieve():
    Y = 20_000_000
    t0 = time.time()
    used = {}
    for t in TARGETS:
        alive = np.ones(Y + 1, bool)
        alive[:2] = False
        alive[1::2] = False  # odd y: f_t(y)=5 mod 8, nonsquare
        last = None
        for p in primes_upto(500):
            if p == 2:
                continue
            pat = np.array([legendre(f_mod(t, r, p), p) != -1
                            for r in range(p)], bool)
            alive &= np.tile(pat, (Y + 1 + p - 1) // p)[:Y + 1]
            last = p
            if not alive.any():
                break
        assert int(alive.sum()) == 0, t
        used[t] = last
    print(f"C4 sieve Y=20000000 survivors=0,0,0 last_prime={used} "
          f"elapsed={time.time() - t0:.2f}s")


# ---------- C5: universal y=1 rules ----------
def test_universal():
    assert [legendre(8 * t - 3, 5) for t in range(5)] == [-1, 0, -1, 1, 1]
    assert [legendre(8 * t - 3, 3) for t in range(3)] == [0, -1, 1]
    sq9 = {x * x % 9 for x in range(9)}
    assert sq9 == {0, 1, 4, 7}
    nonsq = [t for t in range(9) if (8 * t - 3) % 9 not in sq9]
    assert nonsq == [0, 1, 3, 4, 7]
    # y=4 (3^1+1): y=-1 mod 5, f=-3=2 mod 5 QNR, all t
    assert all(f_mod(t, 4, 5) == 2 for t in TARGETS)
    # y=1: f=8t-3=5 mod 8 nonsquare, all t
    assert all((8 * t - 3) % 8 == 5 for t in range(20))
    print("C5 universal six_pow_t_mod5=0,2 four_pow_t_mod3=1 "
          "mod9_t=0,1,3,4,7 three_pow_plus1_needs_b>=2=1")


def main():
    t0 = time.time()
    self_tests()
    test_six_pow()
    test_two_pow_m()
    test_two_three_pow()
    test_sieve()
    test_universal()
    print("RESULT covering C1_2a3b=1 primes=17,29,24 "
          "periods=(5040,5040),(277200,277200),(5040,5040) "
          "C2_6k_exact=1 C3_2am=78/78 C4_sieve2e7=0 "
          "C5_universal=1 caveat_3b_plus1_b>=2 delta_paid=0 closes=0 "
          f"grh=1 elapsed={time.time() - t0:.1f}s")
    print("EXIT:0")


if __name__ == "__main__":
    main()
