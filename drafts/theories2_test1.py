#!/usr/bin/env python3
"""Theories2 test1: N01 abc height killer, N04 aurifeuilian factorisation.

Source claims: drafts/theories2/t01.md N01, N04.  Scope: exact light
arithmetic only.  No git, no heavy run, no Lean.  delta_paid=0 closes=0.

N01 claim: abc on 1+(R_{2t}(y)-1)=R_{2t}(y) (R_{2t}=1+y+...+y^{2t-1},
degree 2t-1, not 2t) or 3+(2x+1)^2=4R_{2t}(y), with
rad(R_{2t}(y)) <= ~y^{t+1}-shape saving from Phi_d prime divisors
being 1 mod d, kills large t.

N04 claim: for odd t, Phi_{4t}-type factors inside R_{2t}(y) admit
Aurifeuilian splitting A(y)B(y)=Phi, A,B ~ sqrt(Phi), A-B small,
each separately a norm from Z[omega] up to small gcd.  Targets
t=17,19.

Friction footer: both claims fail at the premise-audit stage, before
any deep input.  N01's rad saving is not a consequence of Phi_d
prime congruence (rad(Phi_d(y)) can equal Phi_d(y); the value can
be a product of distinct primes 1 mod d, or prime itself).  N04's
Phi_{4t} is not a factor of R_{2t} at all (divisors of 2t only).
Rule: moonshot premises get a divisor/radical audit with exact
counterexamples before exponent or LOC pricing.
"""
import math
from itertools import combinations

from sympy import cyclotomic_poly, factor_list, factorint, isprime, symbols

y = symbols("y")


def R(t, yy):
    return sum(yy**i for i in range(2 * t))


def rad_from_factors(fac):
    r = 1
    for p in fac:
        r *= p
    return r


def checked_factorint(n):
    fac = factorint(n)
    prod = 1
    for p, e in fac.items():
        assert isprime(p), (n, p)
        prod *= p**e
    assert prod == n
    return fac


def test_n01():
    print("== N01 abc ==")
    # Exponent accounting with only provable rad bounds.
    # Triple 1: a=1, b=R-1, c=R.  rad(c)<=c, rad(b)<=b: product <= c^2,
    # log rad / log c <= 2, abc needs < 1/(1+eps) ~ 0.909 at eps=0.1.
    # Even discarding b entirely, rad(c)<=c gives ratio 1 > 0.909:
    # no exponent gap.  The equation R=x^2+x+1 gives rad(R)=rad(x^2+x+1)
    # <= R with equality possible a priori (squarefree values exist,
    # e.g. x=2: 7; prime divisors 3 or 1 mod 3 does not force a
    # powerful part).
    assert 2**2 + 2 + 1 == 7 and isprime(7)
    # Triple 2: 1+(y^{2t}-1)=y^{2t}: rad(c)=rad(y)<=y but
    # rad(b)=rad((y-1)R)<=(y-1)R ~ y^{2t}; product ~ y^{2t+1},
    # ratio (2t+1)/(2t) > 1.  Triple 3: 3+(2x+1)^2=4R is worse:
    # rad((2x+1)^2)=rad(2x+1)~y^{t-1/2}, rad(4R)<=2R~y^{2t-1}.
    for t in (17, 18, 19):
        assert (2 * t + 1) / (2 * t) > 1
        print(f"t={t} deg R={2*t-1} triple2 ratio={(2*t+1)/(2*t):.4f} "
              f"need<0.9091 gap<=0")
    # The claimed rad saving rad(R) <= ~y^{t+1} is FALSE in general:
    # exact factorisations, R squarefree (rad=R) at branch-shaped y,
    # log rad / log y ~ 2t-1 >> t+1.  These y are not solutions; the
    # point is the saving does not follow from Phi_d prime congruence,
    # so an abc proof would need a new powerful-part theorem for
    # values x^2+x+1=R_{2t}(y) -- which is the original problem shape.
    samples = [(7, 56), (9, 12), (17, 12), (19, 20)]
    for t, yy in samples:
        r = R(t, yy)
        fac = checked_factorint(r)
        rad = rad_from_factors(fac)
        assert rad == r, (t, yy, fac)  # squarefree: rad = R exactly
        exp_rad = math.log(rad) / math.log(yy)
        assert exp_rad > t + 1 + 3, (t, yy, exp_rad)
        print(f"rad counterexample t={t} y={yy} squarefree=1 "
              f"lograd/logy={exp_rad:.3f} claimed<={t+1}")
    # Mutation: the t01 shape y^{t+1} at t=19,y=20 undercounts rad by
    # ~20^{17}; assert the counterexample really separates.
    assert R(19, 20) > 20**20 * 20**10
    print("RESULT n01 abc_exponent_gap_le_0=1 rad_saving_claim_false=1 "
          "powerful_part_theorem_owed=1 c_eps_effectivity_also_owed=1 "
          "kill_as_stated=1 delta_paid=0 closes=0")
    return 0


def best_bipartition_ratio(fac):
    """Min over factor subsets of max(A,B)/min(A,B), A*B = prod p^e."""
    items = []
    for p, e in fac.items():
        items += [p] * e
    total = 1
    for p in items:
        total *= p
    best = None
    for k in range(len(items) + 1):
        for sub in combinations(items, k):
            a = 1
            for p in sub:
                a *= p
            b = total // a
            ratio = max(a, b) / min(a, b)
            if best is None or ratio < best:
                best = ratio
    return best


def test_n04():
    print("== N04 aurifeuilian ==")
    for t in (17, 19):
        # Divisor audit: R_{2t} = prod_{d|2t, d>1} Phi_d.  4t does not
        # divide 2t, so Phi_{4t} is NOT a factor.  Numeric witness:
        # Phi_{4t}(20) does not divide R_{2t}(20) (exact remainder).
        phi4 = int(cyclotomic_poly(4 * t, y).subs(y, 20))
        r = R(t, 20)
        assert r % phi4 != 0
        # The actual top factor Phi_{2t} is irreducible over Q
        # (cyclotomic; sympy factor_list confirms single factor), so
        # no polynomial identity A(y)B(y)=Phi_{2t}(y) in Z[y] exists.
        fl = factor_list(cyclotomic_poly(2 * t, y))
        assert len(fl[1]) == 1 and fl[1][0][1] == 1, fl
        # Numeric splitting at Branch B y=20: exact factorisation,
        # best bipartition ratio far from 1 (A,B not near-equal,
        # A-B not small), and every prime factor is 1 mod 2t yet
        # 2 mod 3 -- so no factor is separately a norm from Z[omega]
        # (prime 2 mod 3 to odd power); under the equation such a
        # prime cannot divide R at all, i.e. this is Phi-sieve
        # exclusion, not an aurifeuilian norm splitting.
        v = int(cyclotomic_poly(2 * t, y).subs(y, 20))
        fac = checked_factorint(v)
        ratio = best_bipartition_ratio(fac)
        assert ratio > 10, (t, ratio)
        assert all(p % (2 * t) == 1 for p in fac), fac
        assert all(p % 3 == 2 and e % 2 == 1 for p, e in fac.items()), fac
        print(f"t={t} Phi_{{4t}}_divides_R=0 Phi_{{2t}}_irreducible=1 "
              f"Phi_{{2t}}(20) factors={fac} best_ratio={ratio:.1f} "
              f"primes_1mod2t=1 primes_2mod3_odd_exp=1")
    # Square-y salvage check (y=36, Branch A shape; Phi_{2t}(z^2)=
    # Phi_{4t}(z) is where an aurifeuilian form could live): factors
    # still nowhere near equal.
    for t in (17, 19):
        v = int(cyclotomic_poly(2 * t, y).subs(y, 36))
        fac = checked_factorint(v)
        ratio = best_bipartition_ratio(fac)
        assert ratio > 5, (t, ratio)
        print(f"t={t} y=36 square salvage best_ratio={ratio:.1f} "
              f"factors={fac}")
    print("RESULT n04 phi4t_not_factor=1 phi2t_irreducible=1 "
          "near_equal_split=0 separate_norm_factors=0 "
          "kill_as_stated=1 delta_paid=0 closes=0")
    return 0


if __name__ == "__main__":
    test_n01()
    test_n04()
    print("RESULT theories2_test1 n01_kill=1 n04_kill=1 "
          "revival_n01=powerful_part_plus_effective_abc "
          "revival_n04=aurifeuilian_identity_for_Phi2p_under_branch_"
          "congruence delta_paid=0 closes=0 grh=1")
    print("EXIT:0")
