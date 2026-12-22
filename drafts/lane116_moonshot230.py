#!/usr/bin/env python3
"""Moonshot 230 (lane116-9): Aurifeuillean split of Phi_{2t}(y), t = 2 mod 4.

Exact stdlib test. Primality: Miller-Rabin with the first 12 prime bases,
deterministic for n < 318665857834031151167461 (Sorenson-Webster); every
value tested for primality below is asserted under that bound.
"""
import math

MR_BOUND = 318665857834031151167461
BASES = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]


def is_prime(n):
    assert n < MR_BOUND, n
    if n < 2:
        return False
    for p in BASES:
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in BASES:
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def mobius(n):
    p, d, nn = 0, 2, n
    while d * d <= nn:
        if nn % d == 0:
            c = 0
            while nn % d == 0:
                nn //= d
                c += 1
            if c > 1:
                return 0
            p += 1
        d += 1 if d == 2 else 2
    if nn > 1:
        p += 1
    return -1 if p % 2 else 1


def phi_val(n, x):
    num = den = 1
    for d in range(1, n + 1):
        if n % d == 0:
            mu = mobius(n // d)
            if mu == 1:
                num *= x ** d - 1
            elif mu == -1:
                den *= x ** d - 1
    assert num % den == 0
    return num // den


def repunit(n, y):
    return (y ** n - 1) // (y - 1)


def is_square(n):
    r = math.isqrt(n)
    return r * r == n


def is_pronic_plus1(a):
    # a = z^2+z+1  <=>  4a-3 is an odd square
    return is_square(4 * a - 3)


# 1. The genuine Aurifeuillean identity, Phi_12(2u^2): conditional on y=2u^2.
#    Phi_12(y) = y^4-y^2+1; with y=2u^2: 16u^8-4u^4+1 = F^2-G^2.
pronic_hits = []
for u in range(1, 51):
    F = 4 * u ** 4 + 2 * u ** 2 + 1
    G = 4 * u ** 3 + 2 * u
    A, B = F + G, F - G
    assert A * B == phi_val(12, 2 * u * u), u
    assert A % 3 == 1 and B % 3 == 1, (u, A, B)  # no mod-3 obstruction
    if u >= 2:
        assert B > 1, u
    if is_pronic_plus1(A) or is_pronic_plus1(B):
        pronic_hits.append(u)
print("phi12_aurifeuillean_identity: OK u=1..50 factors_both_1_mod_3=50/50 "
      f"pronic_plus1_factor_u={pronic_hits}")
print("phi12_u3_y18: factors=457*229 both_1_mod_12="
      f"{457 % 12},{229 % 12} gcd={math.gcd(457, 229)}")
print("phi12_u6_y72: factors=6133*4381 both_1_mod_3="
      f"{6133 % 3},{4381 % 3} gcd={math.gcd(6133, 4381)}")

# 2. Split exists in some twice-square cases at hard t, still residue-clean.
for (n, y, A, B) in [(20, 18, 75505, 145501), (36, 8, 246241, 279073)]:
    assert A * B == phi_val(n, y), (n, y)
    assert A % 3 == 1 and B % 3 == 1
    print(f"split_example Phi_{n}({y})={A}*{B} both_1_mod_3=1 "
          f"ratio={B / A:.3f} y_over_2_square={int(is_square(y // 2))}")

# 3. Kill: no split is forced under Branch-A screens. Phi_{2t}(y) prime,
#    y = 0 mod 6, y/2 non-square, Phi = 1 mod lcm(2t,3) (survives the
#    prime-factor mod-3 screen), and Phi | R_{2t}(y).
for (t, y) in [(6, 30), (10, 54), (18, 30)]:
    v = phi_val(2 * t, y)
    assert y % 6 == 0 and not is_square(y // 2)
    assert repunit(2 * t, y) % v == 0
    assert is_prime(v), (t, y, v)
    assert v % math.lcm(2 * t, 3) == 1, (t, y, v)
    print(f"prime_counterexample t={t} y={y} Phi_{2*t}({y})={v} prime=1 "
          f"mod_lcm={v % math.lcm(2 * t, 3)} y_over_2={y // 2} nonsquare=1")

# 4. y/2 square is not implied by the equation (t=1 genuine solutions)
#    nor by the Branch-A screen (thin subcase only).
sq = [x for x in range(2, 21) if is_square((x * x + x) // 2)]
print(f"t1_solutions x=2..20 y=x^2+x y_over_2_square_x={sq} "
      f"nonsquare={19 - len(sq)}/19")
branch_a = [y for y in range(6, 121, 6) if is_square(y // 2)]
print(f"branchA_y_6..120_step6 y_over_2_square={branch_a} "
      f"count={len(branch_a)}/20")

print("RESULT moonshot230 mechanism=aurifeuillean_phi_split novel=1 "
      "split_requires=y_eq_2u2 prime_counterexamples=t6_y30,t10_y54,t18_y30 "
      "factors_mod3_obstruction=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0")
