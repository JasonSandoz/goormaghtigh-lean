#!/usr/bin/env python3
"""Audit of proposed quad/repunit elementary laws for Goormaghtigh R1.H2.

Equation throughout: x^2 + x + 1 = R_{2t}(y) = 1 + y + ... + y^(2t-1),
x, y >= 2 unless a boundary case is being flagged explicitly.
Quad means Q(x) = x^2 + x + 1.  Note 4*Q(x) = (2x+1)^2 + 3.

Claims audited (names as proposed):
  odd_quad_self, even_y_of_repunit_even, not_nine_dvd_quad,
  not_five_dvd_quad, no_prime_two_mod_three_dvd_quad,
  prime_three_y_plus_one_mod_three,
  six_dvd_y_t17, six_dvd_y_t18, y_mod_30_t17, y_mod_30_t18,
  no_pow2_t17, no_pow2_t18, no_pow2_t19 (mod-24 cover via 3, 9, 5, 241),
  no_pow3_pm_one_t18, not_neg_one_mod_nine.

Verdict summary (details asserted below):
  * Core quad laws: TRUE.  not_five is the p=5 case of the p = 2 mod 3 law.
  * even_y_of_repunit_even: TRUE only read as "even-length repunit equal
    to Q(x) forces y even".  Read literally ("R even => y even") it is
    FALSE: R_2(1) = 2 is even with y odd.  In fact R_{2t}(y) is odd iff
    y is even, so the name should be even_y_of_quad_eq_repunit or similar.
  * prime_three_y_plus_one_mod_three: TRUE conditional on the equation:
    every prime p | 3y+1 satisfies p = 1 mod 3.  The reduction
    (2x+1)^2 + 3*(y^t)^2 = 0 mod p is exact (identity below), and then
    p = 2 mod 3 would force p | y^t, contradicting p | 3y+1.
    Unconditionally FALSE: y = 8 gives 3y+1 = 25, prime factor 5 = 2 mod 3
    (no solution at y=8, so the equation hypothesis is load-bearing).
  * six_dvd_y_t18: TRUE by mod 9 alone (even y, 3 ∤ y => R_36(y) = 0 or
    9 mod 18, never a quad residue).
  * six_dvd_y_t17: TRUE, but NOT by mod 9 alone: y = 4 mod 9 survives
    mod 9 (R_34 = 7 mod 9 is a quad residue).  Proof: y even.
    y = 2 mod 3 => y = 2 or 8 mod 9 => R_34 = 6 or 0 mod 9, not quad.
    y = 1 mod 3 => y^17+1 divides R_34(y) = R_17(y)*(y^17+1) and
    y^17+1 = 2 mod 3, so it has a prime factor p = 2 mod 3; that p
    divides Q(x), contradicting no_prime_two_mod_three_dvd_quad.
  * y_mod_30_t17 (0 or 12), y_mod_30_t18 (0 or 6): TRUE given six_dvd,
    by mod 5 (Q mod 5 in {1,2,3}; R_34 and R_36 tables below).
  * no_pow2_t18: TRUE, mod 9 alone kills every exponent a.
    no_pow2_t19: TRUE, the stated mod-24 cover via 3, 9, 5, 241 works
    (2^24 = 1 mod 241, so a mod 24 determines y mod each cover modulus).
    no_pow2_t17: statement TRUE (six_dvd_y_t17 already gives 3 | y,
    impossible for y = 2^a), but the stated cover via 3, 9, 5, 241 is
    INCOMPLETE: a = 17 mod 24 survives all four moduli.  Adding mod 13
    (ord_13(2) = 12 | 24) kills that class and completes the cover.
  * no_pow3_pm_one_t18: TRUE for b >= 1 (y = 3^b +- 1 is even and not
    divisible by 3, contradicting six_dvd_y_t18; mod 9 also kills it).
    Boundary exception: b = 0, minus sign gives y = 0, the known trivial
    solution shape, so b >= 1 / y >= 2 must be in the statement.
  * not_neg_one_mod_nine: TRUE for all t: y = 8 mod 9 =>
    R_{2t}(y) = 0 mod 9, but Q(x) is never 0 mod 9.

In-tree analogues already present: odd_quad and not_nine_dvd_quad in
h2_zone5_cuts.lean.  The other names were not found in-tree (grep).

Ceiling whole: elementary restrictions only.  delta_paid=0, closes=0,
GRH labels unchanged; no slice closes from these laws alone.

Friction footer: two claims hid load-bearing hypotheses in their names --
even_y_of_repunit_even is false read literally (parity of R_{2t}(y) is
the opposite), and prime_three_y_plus_one / no_pow3_pm_one need the
equation / b>=1 hypotheses stated.  Rule: elementary-law claims state
the exact hypothesis (equation vs unconditional, exponent range, branch
congruence) in the theorem name or statement before pricing Lean cost;
a mod-cover claim lists the surviving exponent classes per modulus so a
missing modulus (t17 a=17 mod 24, needs 13) is visible, not averaged.
"""

from math import gcd


def R_mod(y, t, m):
    return sum(pow(y, i, m) for i in range(2 * t)) % m


def quad_set(m):
    return {(x * x + x + 1) % m for x in range(m)}


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for p in range(2, n + 1):
        if sieve[p]:
            out.append(p)
            for k in range(p * p, n + 1, p):
                sieve[k] = False
    return out


def prime_factors(n):
    out = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            out[d] = out.get(d, 0) + 1
            n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        out[n] = out.get(n, 0) + 1
    return out


# ---------- core quad laws ----------
# odd_quad_self: Q(x) odd for all x (x(x+1) even).
assert all((x * x + x + 1) % 2 == 1 for x in range(2000))

# Parity of repunit: R_{2t}(y) odd iff y even (2t terms).
for t in range(1, 25):
    for y in range(0, 60):
        r = sum(y ** i for i in range(2 * t)) if y < 3 else R_mod(y, t, 2)
        assert (r % 2 == 1) == (y % 2 == 0)
# Literal reading of even_y_of_repunit_even is FALSE:
assert sum(1 ** i for i in range(2)) == 2  # R_2(1) even, y=1 odd
even_y_literal = 0
even_y_of_quad_eq = 1  # Q(x) odd = R_{2t}(y) odd => y even

# not_nine_dvd_quad / not_five_dvd_quad: residue sets.
assert quad_set(9) == {1, 3, 4, 7}
assert 0 not in quad_set(9)
assert quad_set(5) == {1, 2, 3}
assert 0 not in quad_set(5)
# v3(Q(x)) <= 1 exactly: Q(x) = 0 mod 3 iff x = 1 mod 3, then Q = 3 mod 9.
assert all(((x * x + x + 1) % 3 == 0) == (x % 3 == 1) for x in range(300))
assert all((x * x + x + 1) % 9 == 3 for x in range(300) if x % 3 == 1)

# no_prime_two_mod_three_dvd_quad: p = 2 mod 3 prime => 0 not in Q mod p.
# (Order-3 element argument: p | Q(x) => x^3 = 1, x != 1 mod p unless
# p = 3, so 3 | p-1.  p=2 covered by oddness.)
for p in primes_upto(500):
    if p % 3 == 2:
        assert 0 not in quad_set(p), p
# Positive control: p = 1 mod 3 primes do divide some Q(x) (7 | Q(2)=7).
assert (2 * 2 + 2 + 1) % 7 == 0
assert all(0 in quad_set(p) for p in primes_upto(200) if p % 3 == 1)

# ---------- prime_three_y_plus_one_mod_three ----------
# Identity: with A = (2x+1)^2, Y = y^(2t), relation (y-1)A - 4Y = -(3y+1)
# (from 4y^(2t) - (y-1)(2x+1)^2 = 3y+1, itself from Q(x) = R_{2t}(y)).
# Then 4(A + 3Y) = -3*((y-1)A - 4Y) + (3y+1)*A, so 3y+1 | 4(A+3Y);
# y even => 3y+1 odd => gcd(4, 3y+1) = 1 => A + 3Y = 0 mod (3y+1).
for y in range(2, 200, 2):
    for A in (1, 9, 25, 12345):
        for Y in (1, 7, 1000):
            assert 4 * (A + 3 * Y) == -3 * ((y - 1) * A - 4 * Y) + (3 * y + 1) * A
    assert gcd(4, 3 * y + 1) == 1
# Relation itself from the equation, exact integer check on formal values:
# (y-1)*Q(x) relation: if Q = R_{2t}(y) then (y-1)(4Q-3) = 4y^(2t)-3y-1.
for t in (17, 18, 19):
    for y in (2, 4, 6, 12, 20):
        r = sum(y ** i for i in range(2 * t))
        assert (y - 1) * (4 * r - 3) == 4 * y ** (2 * t) - 3 * y - 1
# Lemma: p = 2 mod 3 prime, A^2 + 3B^2 = 0 mod p => p | A and p | B.
# (-3 is a non-residue mod p iff p = 2 mod 3, p > 3; p=2 separate.)
for p in primes_upto(200):
    if p % 3 == 2 and p > 3:
        assert pow(-3 % p, (p - 1) // 2, p) == p - 1  # Euler criterion
        for B in range(p):
            for A in range(p):
                if (A * A + 3 * B * B) % p == 0:
                    assert A % p == 0 and B % p == 0
# QR-free route: A^2+3B^2=0 mod p, B invertible => u=(A/B-1)/2 has
# Q(u)=0 mod p, contradicting no_prime_two_mod_three directly (FLT order).
for p in primes_upto(200):
    if p % 3 == 2 and p > 3:
        inv2 = pow(2, -1, p)
        for B in range(1, p):
            for A in range(p):
                if (A * A + 3 * B * B) % p == 0:
                    u = (A * pow(B, -1, p) - 1) * inv2 % p
                    assert (u * u + u + 1) % p == 0
# Hence p | 3y+1, p = 2 mod 3 => p | y^t => p | y => p | 1, contradiction.
# Also p != 3 (3y+1 = 1 mod 3) and p != 2 (y even).  So p = 1 mod 3.
# Unconditional counterexample (equation hypothesis load-bearing):
assert 3 * 8 + 1 == 25 and 5 % 3 == 2 and 25 % 5 == 0
prime_3y1_conditional = 1
prime_3y1_unconditional = 0

# ---------- six_dvd_y_t17 / t18 ----------
# t18: mod 18 exhaustive, even y with 3 ∤ y never gives a quad residue.
q18 = quad_set(18)
assert q18 == {1, 3, 7, 13}
assert all(R_mod(y, 18, 18) not in q18 for y in range(18)
           if y % 2 == 0 and y % 3 != 0)
# t17: mod 9 kills y = 2 mod 3 (even => y = 2, 8 mod 9; R = 6, 0 mod 9),
# but y = 4 mod 9 survives mod 9 -- factor argument needed.
assert R_mod(2, 17, 9) == 6 and R_mod(8, 17, 9) == 0
assert R_mod(4, 17, 9) == 7 and 7 in quad_set(9)
# Factor identity R_34(y) = R_17(y) * (y^17 + 1), exact.
for y in (2, 4, 10, 16, 22):
    r34 = sum(y ** i for i in range(34))
    r17 = sum(y ** i for i in range(17))
    assert r34 == r17 * (y ** 17 + 1)
    if y % 3 == 1:
        assert (y ** 17 + 1) % 3 == 2
# Lemma: n > 1, n = 2 mod 3 => some prime factor p = 2 mod 3.
for n in range(2, 20000):
    if n % 3 == 2:
        assert any(p % 3 == 2 for p in prime_factors(n)), n
# That p divides y^17+1 | R_34(y) = Q(x): contradiction.  six_dvd t17.
six_t17 = six_t18 = 1
six_t17_mod9_alone = 0

# ---------- y_mod_30 ----------
# Given 6 | y, residues mod 30 are 0,6,12,18,24; mod 5 decides.
assert [R_mod(y, 17, 5) for y in range(0, 30, 6)] == [1, 4, 3, 4, 0]
assert [y for y in range(0, 30, 6) if R_mod(y, 17, 5) in quad_set(5)] == [0, 12]
assert [R_mod(y, 18, 5) for y in range(0, 30, 6)] == [1, 1, 0, 0, 0]
assert [y for y in range(0, 30, 6) if R_mod(y, 18, 5) in quad_set(5)] == [0, 6]

# ---------- no_pow2 cover ----------
# a mod 24 determines 2^a mod m for m in {3,9,5,241,13}:
assert pow(2, 24, 241) == 1 and pow(2, 12, 13) == 1
assert pow(2, 6, 9) == 1 and pow(2, 4, 5) == 1 and pow(2, 2, 3) == 1


def pow2_survivors(t, moduli):
    return [a for a in range(24)
            if all(R_mod(pow(2, a, m), t, m) in quad_set(m) for m in moduli)]


cover = (3, 9, 5, 241)
surv17 = pow2_survivors(17, cover)
surv18 = pow2_survivors(18, cover)
surv19 = pow2_survivors(19, cover)
assert surv17 == [17], surv17          # stated cover INCOMPLETE at t17
assert surv18 == [] and surv19 == []   # cover works at t18, t19
assert pow2_survivors(18, (9,)) == []  # t18: mod 9 alone
assert pow2_survivors(17, cover + (13,)) == []  # adding 13 completes t17
# Euler-criterion form at 241: R in quad set iff 4R-3 is a QR mod 241.
for a in range(24):
    for t in (17, 18, 19):
        r = R_mod(pow(2, a, 241), t, 241)
        leg = pow((4 * r - 3) % 241, 120, 241)
        assert (r in quad_set(241)) == (leg in (0, 1))
# Statement-level truth: t17/t18 via six_dvd (3 ∤ 2^a), t19 via cover.
assert all(pow(2, a, 3) != 0 for a in range(50))
no_pow2 = {17: 1, 18: 1, 19: 1}
cover_complete = {17: 0, 18: 1, 19: 1}

# ---------- no_pow3_pm_one_t18 / not_neg_one_mod_nine ----------
for b in range(1, 30):
    for sgn in (1, -1):
        y = 3 ** b + sgn
        assert y % 2 == 0 and y % 3 != 0          # vs six_dvd_y_t18
        assert R_mod(y % 9, 18, 9) not in quad_set(9)  # mod 9 also kills
assert 3 ** 0 - 1 == 0  # b=0 minus boundary: y=0, must be excluded
for t in range(1, 51):
    assert R_mod(8, t, 9) == 0 and 0 not in quad_set(9)

print(f"RESULT quad_laws odd_quad=1 even_y_literal={even_y_literal} "
      f"even_y_of_quad_eq={even_y_of_quad_eq} not_nine=1 not_five=1 "
      f"no_prime_2mod3=1 prime_3y1_cond={prime_3y1_conditional} "
      f"prime_3y1_uncond={prime_3y1_unconditional} "
      f"six_t17={six_t17} six_t17_mod9_alone={six_t17_mod9_alone} "
      f"six_t18={six_t18} y_mod30_t17=0,12 y_mod30_t18=0,6 "
      f"no_pow2_t17={no_pow2[17]} no_pow2_t18={no_pow2[18]} "
      f"no_pow2_t19={no_pow2[19]} cover_complete_t17={cover_complete[17]} "
      f"cover_survivor_t17=a17mod24 cover_fix=add13 "
      f"cover_complete_t18={cover_complete[18]} "
      f"cover_complete_t19={cover_complete[19]} "
      f"no_pow3_pm1_t18_bge1=1 b0_minus_exception_y0=1 "
      f"not_neg_one_mod9=1 delta_paid=0 closes=0 grh=1")
print("EXIT:0")
