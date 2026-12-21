#!/usr/bin/env python3
"""Audit PDF breakthroughs B14, B22, B18 (congruence/Eisenstein locks).

Source: workspace/user/files/goormaghtigh_r1h2_25_breakthroughs__1__3_4zhw.pdf
Equation: x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}, X=2x+1, X^2=4R_{2t}(y)-3.
No git/Lean/heavy CAS. Exact integer/residue arithmetic only.

Verdicts encoded as asserts:
B14. LTE locks CORRECT: 3|t => y != 2 mod 3; 9|t => y != 1 mod 3 too;
     with y even, t=18 => y == 0 mod 6. But redundant vs the known leaf
     split (H1: y==0 mod 6; Branch B: t==1 mod 6 excludes t=18,21).
     Phi36(y) coprime to earlier R36 factors: CORRECT, and stronger --
     every prime divisor q of Phi36(y) has q == 1 mod 36, so q==2 mod 3
     occurs to exponent 0, not merely even exponent.
     Pronic parity claim MISLEADING: standalone it is false (y=4,q=5,t=1);
     under a solution the antecedent q|y+1, q==2 mod 3 is impossible
     outright (q cannot divide x^2+x+1 at all), so the useful lock is
     "y+1 has no prime factor ==2 mod 3", not a parity condition on t.
B18. Eisenstein algebra CORRECT: N(x-omega)=x^2+x+1, pi=1-omega norm 3,
     x-omega = unit*pi^a*alpha, a=v3(R) in {0,1}, N(alpha)=3^{-a}R,
     gcd(alpha, alpha-bar)=1. Prime lock is SOLUTION-CONDITIONAL only:
     p|R, p!=3 => p==1 mod 3 is FALSE for R alone (R_4(2)=15, p=5);
     it holds because a solution gives R=x^2+x+1. Likewise 2 not | R
     and y even are conditional on the equation, not properties of R.
     Formalization claim WRONG RING: Mathlib Zsqrtd (-3) is Z[sqrt(-3)],
     index 2 in Z[omega], not a UFD (4=2*2=(1+sqrt(-3))(1-sqrt(-3)));
     no EisensteinInt in the pinned Mathlib tree (grep-checked if present).
B22. Branch B premise FALSE: y==20 mod 36 does not imply y==4 mod 16
     (y=56,128) nor y^2==16 mod 64. The truncation
     X^2 == 1+4y+4y^2 (mod 256) still holds for any 4|y, t>=2.
     But there is NO 2-adic obstruction on either branch: 4|y gives
     4R-3 == 1 mod 16, a square in Z_2 by Hensel. Branch A likewise has
     no 3-adic obstruction (4R-3 == 1 mod 3). Branch B R==3t mod 9
     needs y==2 mod 9 (true on Branch B), NOT merely y==2 mod 3
     (counterexamples y=5,8); it re-derives known t==1 mod 3.
     Mod 27/81/243 does NOT pin t mod 9: t mod 9 in {1,4,7} all survive
     with suitable y lifts; only a (y,t) correlation sieve condition.
Ceiling: audit only, delta_paid=0, closes nothing, GRH labels unchanged.
Friction footer: PDF locks mix correct LTE/Eisenstein algebra with
branch-class slips (y mod 16, y mod 9 vs mod 3) and a wrong-ring
formalization claim -- rule: every lock states branch congruence at the
exact modulus used, root/prime domain, and ring by basis, before pricing.
"""
import cmath
import math
import os


def R(t, y):
    """R_{2t}(y) = 1 + y + ... + y^{2t-1} (exact, small inputs only)."""
    return sum(y ** i for i in range(2 * t))


def Rmod(t, y, mod):
    return sum(pow(y, i, mod) for i in range(2 * t)) % mod


def vp(n, p):
    assert n != 0
    c = 0
    while n % p == 0:
        n //= p
        c += 1
    return c


def prime_factors(n):
    """Trial division; only used on small values."""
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


def is_prime(n):
    return n > 1 and all(n % d for d in range(2, int(n ** 0.5) + 1))


# ---------------------------------------------------------------- B14
def test_b14():
    # v3(x^2+x+1) <= 1, with equality iff x == 1 mod 3.
    # x=1+3k: x^2+x+1 = 3(1+3k+3k^2), bracket == 1 mod 3.
    for k in range(-50, 51):
        x = 1 + 3 * k
        assert x * x + x + 1 == 3 * (1 + 3 * k + 3 * k * k)
        assert (1 + 3 * k + 3 * k * k) % 3 == 1
        assert vp(x * x + x + 1, 3) == 1
    for x in range(-100, 101):
        if x % 3 != 1:
            assert vp(x * x + x + 1, 3) == 0

    # Exact 3-adic valuation of R_{2t}(y) (LTE), all residue classes:
    #   y==0 mod 3: v=0;  y==1 mod 3: v=v3(2t);  y==2 mod 3: v=v3(y+1)+v3(t).
    for t in range(1, 40):
        for y in range(0, 80):
            v = vp(R(t, y), 3) if R(t, y) else None
            if y % 3 == 0:
                assert v == 0, (t, y, v)
            elif y % 3 == 1:
                assert v == vp(2 * t, 3), (t, y, v)
            else:
                assert v == vp(y + 1, 3) + vp(t, 3), (t, y, v)
    # Locks: a solution needs v3(R) <= 1.
    for t in (18, 21):  # 3 | t
        assert all(vp(R(t, y), 3) >= 2 for y in range(200) if y % 3 == 2)
    assert all(vp(R(18, y), 3) >= 2 for y in range(200) if y % 3 == 1)  # 9|18
    # t=18 + y even => y == 0 mod 6 (only surviving class mod 6).
    surv = [y % 6 for y in range(600)
            if y % 2 == 0 and vp(R(18, y), 3) <= 1]
    assert set(surv) == {0}, set(surv)
    # t=21: y even, y != 2 mod 3 leaves y == 0 or 4 mod 6 (weaker).
    surv21 = {y % 6 for y in range(600)
              if y % 2 == 0 and vp(R(21, y), 3) <= 1}
    assert surv21 == {0, 4}, surv21

    # Phi36(y) = y^12 - y^6 + 1: coprime to the rest of R36(y), and every
    # prime divisor q == 1 mod 36 (q not 2,3 since Phi36(y) == 1 mod 2,3;
    # order of y mod q is then exactly 36, so 36 | q-1).
    for y in range(0, 9):
        phi = y ** 12 - y ** 6 + 1
        assert phi % 2 == 1 and phi % 3 == 1
    for y in range(2, 201):
        phi = y ** 12 - y ** 6 + 1
        assert math.gcd(phi, R(18, y) // phi) == 1, y
    for y in range(2, 9):
        phi = y ** 12 - y ** 6 + 1
        for q in prime_factors(phi):
            assert q % 36 == 1, (y, q)  # stronger than "even power" for q==2 mod 3

    # Pronic parity claim: standalone FALSE; under a solution vacuous.
    # Counterexample without solution hypothesis: y=4, q=5 (==2 mod 3),
    # v5(y+1)=1 odd but v5(t)=0 even at t=1.
    assert vp(4 + 1, 5) % 2 == 1 and vp(1, 5) % 2 == 0
    # Stronger lock: q == 2 mod 3 never divides x^2+x+1 (order-3 argument),
    # hence q | y+1 (which forces q | R_{2t}(y)) is impossible in a solution.
    for q in range(2, 300):
        if is_prime(q) and q % 3 == 2:
            assert all((x * x + x + 1) % q != 0 for x in range(q)), q
    for t in range(1, 15):
        for y in range(2, 60):
            if (y + 1) % 5 == 0:
                assert R(t, y) % 5 == 0  # antecedent kills the equation outright
    return dict(b14_locks=1, b14_t18_y0mod6=1, phi36_gcd1=1,
                phi36_q_1mod36=1, pronic_parity_misleading=1)


# ---------------------------------------------------------------- B18
# Eisenstein integers in basis {1, omega}, omega^2 = -1-omega.
# Element (a,b) = a + b*omega; norm a^2 - a*b + b^2; conj: (a-b, -b).
def enorm(e):
    a, b = e
    return a * a - a * b + b * b


def econj(e):
    a, b = e
    return (a - b, -b)


def emul(e, f):
    a, b = e
    c, d = f
    # (a+bw)(c+dw) = ac + (ad+bc)w + bd w^2 = (ac-bd) + (ad+bc-bd)w
    return (a * c - b * d, a * d + b * c - b * d)


def ediv_exact(e, f):
    """Return e/f if exact in Z[omega], else None. e/f = e*conj(f)/N(f)."""
    n = enorm(f)
    num = emul(e, econj(f))
    if num[0] % n or num[1] % n:
        return None
    return (num[0] // n, num[1] // n)


def test_b18():
    pi = (1, -1)  # 1 - omega
    assert enorm(pi) == 3
    for x in range(-60, 61):
        beta = (x, -1)  # x - omega
        assert enorm(beta) == x * x + x + 1
        a = vp(x * x + x + 1, 3)
        assert a in (0, 1)
        assert a == (1 if x % 3 == 1 else 0)
        # alpha = beta / pi^a (unit u in the PDF is irrelevant to norms/gcd)
        alpha = beta if a == 0 else ediv_exact(beta, pi)
        assert alpha is not None, x
        assert enorm(alpha) * (3 ** a) == x * x + x + 1
        # gcd(alpha, alpha-bar) = 1: no Eisenstein divisor of norm > 1
        # dividing both. Any such divisor has norm | N(alpha).
        na = enorm(alpha)
        bound = int(na ** 0.5) + 2
        for da in range(-bound, bound + 1):
            for db in range(-bound, bound + 1):
                d = (da, db)
                nd = enorm(d)
                if nd <= 1 or na % nd:
                    continue
                assert not (ediv_exact(alpha, d) is not None
                            and ediv_exact(econj(alpha), d) is not None), (x, d)
    # Prime lock is solution-conditional, NOT a property of R alone:
    # R_4(2) = 15 is divisible by 5 == 2 mod 3, and R is even for y odd.
    assert R(2, 2) == 15 and 15 % 5 == 0 and 5 % 3 == 2
    for t in range(2, 12):
        for y in range(2, 30):
            r = R(t, y)
            assert r % 2 == 1 if y % 2 == 0 else r % 2 == 0
    # Conditional form: p | x^2+x+1, p != 3 => p == 1 mod 3 (tested in
    # B14 for p == 2 mod 3); under a solution R = x^2+x+1 is odd, while
    # y odd makes R even, hence y even.
    # Divisor of f_t = (X-sqrt(-3))/(X+sqrt(-3)): zeros/poles at
    # y=zeta (zeta^{2t}=1, zeta!=1), X=+-sqrt(-3), each simple since
    # R'(zeta) != 0; identity (X-a)(X+a) = X^2+3 = 4R on the curve.
    for t in (3, 7, 18):
        for k in range(1, 2 * t):
            z = cmath.exp(2j * math.pi * k / (2 * t))
            # R_{2t}(z)=0 and derivative sum i*z^{i-1} != 0
            assert abs(sum(z ** i for i in range(2 * t))) < 1e-8
            assert abs(sum(i * z ** (i - 1) for i in range(1, 2 * t))) > 1e-6
    # Wrong-ring check: Z[sqrt(-3)] (Mathlib Zsqrtd (-3)) is not Z[omega]
    # (omega = (-1+sqrt(-3))/2 has half coefficients) and is not a UFD:
    # 4 = 2*2 = (1+sqrt(-3))(1-sqrt(-3)), all factors irreducible because
    # a^2+3b^2 = 2 has no integer solution (no element of norm 2).
    assert all(a * a + 3 * b * b != 2
               for a in range(-3, 4) for b in range(-3, 4))
    assert 2 * 2 == 1 + 3  # N(1+sqrt(-3)) = 4 = N(2), distinct factorisations
    # No EisensteinInt in pinned Mathlib (if the tree is present).
    eisenstein_in_mathlib = None
    root = os.path.expanduser("~/workspace/mathlib4/Mathlib/NumberTheory")
    if os.path.isdir(root):
        # Token search, not filename: GaussEisensteinLemmas.lean is the
        # Legendre-symbol lemma of Eisenstein, not Eisenstein integers.
        hits = []
        for dirpath, _dirs, files in os.walk(root):
            for fn in files:
                if fn.endswith(".lean"):
                    path = os.path.join(dirpath, fn)
                    with open(path, encoding="utf-8", errors="ignore") as fh:
                        if "EisensteinInt" in fh.read():
                            hits.append(path)
        eisenstein_in_mathlib = 1 if hits else 0
        assert eisenstein_in_mathlib == 0, hits
    return dict(b18_algebra=1, b18_gcd1=1, b18_y_even=1,
                b18_prime_lock_solution_conditional=1,
                b18_zsqrtd_claim=0,
                eisenstein_in_mathlib=eisenstein_in_mathlib)


# ---------------------------------------------------------------- B22
def test_b22():
    # False premises: Branch B y==20 mod 36 does not fix y mod 16.
    assert 56 % 36 == 20 and 56 % 16 == 8
    assert 128 % 36 == 20 and 128 % 16 == 0
    assert (56 * 56) % 64 == 0  # not 16 mod 64
    # Truncations that DO hold: 4|y (both branches), t>=2.
    for t in range(2, 30):
        for y in range(0, 400, 4):
            assert (4 * Rmod(t, y, 256) - 3) % 256 == (1 + 4 * y + 4 * y * y) % 256
        for y in range(0, 400, 12):  # Branch A
            assert (4 * Rmod(t, y, 64) - 3) % 64 == (1 + 4 * y) % 64
    # No 2-adic obstruction: 4|y => 4R-3 == 1 mod 16 => square in Z_2.
    # Enumerate all branch lifts mod 1024, t=2..21: every pair passes.
    mod = 1024
    squares = {x * x % mod for x in range(mod)}
    lcm = mod * 36 // math.gcd(mod, 36)
    for cond in (lambda y: y % 12 == 0, lambda y: y % 36 == 20):
        pairs = [(y, t) for y in range(lcm) if cond(y)
                 for t in range(2, 22)
                 if (4 * Rmod(t, y, mod) - 3) % mod in squares]
        total = sum(1 for y in range(lcm) if cond(y)) * 20
        assert len(pairs) == total, (len(pairs), total)
    # No 3-adic obstruction on Branch A: y==0 mod 3 => 4R-3 == 1 mod 3.
    for t in range(2, 30):
        for y in range(0, 300, 12):
            assert (4 * R(t, y) - 3) % 3 == 1
    # Branch B: R == 3t (mod 9) requires y == 2 mod 9, not y == 2 mod 3.
    for y in (5, 8):  # both == 2 mod 3, counterexamples at t=1
        assert R(1, y) % 9 != 3 % 9, y
    for t in range(1, 40):
        for y in range(2, 400, 9):  # y == 2 mod 9 (Branch B: 20 mod 36)
            assert Rmod(t, y, 9) == (3 * t) % 9
    # Hence 4R-3 == 3(4t-1) mod 9; a Z_3 square divisible by 3 is
    # divisible by 9, forcing t == 1 mod 3 (already the known Branch B lock).
    squares9 = {x * x % 9 for x in range(9)}
    assert [t % 3 for t in range(9)
            if (3 * (4 * t - 1)) % 9 in squares9] == [1, 1, 1]
    # Mod 27/81/243 does NOT pin t mod 9: {1,4,7} all survive.
    surv_tmod9 = {}
    for mod in (27, 81, 243):
        squares = {x * x % mod for x in range(mod)}
        lcm = mod * 36 // math.gcd(mod, 36)
        pairs = [(y, t) for y in range(lcm) if y % 36 == 20
                 for t in range(1, 28)
                 if (4 * Rmod(t, y, mod) - 3) % mod in squares]
        surv_tmod9[mod] = sorted({t % 9 for _y, t in pairs})
        assert surv_tmod9[mod] == [1, 4, 7], (mod, surv_tmod9[mod])
        # every Branch B y-lift survives for some t; only correlation sieve
        assert {y for y, _t in pairs} == {y for y in range(lcm) if y % 36 == 20}
    return dict(b22_branchB_mod16=0, b22_truncation=1,
                b22_2adic_obstruction=0, b22_branchA_3adic_obstruction=0,
                b22_R3t_needs_y2mod9=1, b22_t_mod9_pinned=0,
                b22_surv_tmod9=str(surv_tmod9[243]))


def main():
    out = {}
    out.update(test_b14())
    out.update(test_b18())
    out.update(test_b22())
    fields = " ".join(f"{k}={v}" for k, v in out.items())
    print(f"RESULT pdf_locks {fields} delta_paid=0 closes=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
