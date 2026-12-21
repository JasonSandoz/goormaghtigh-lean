#!/usr/bin/env python3
"""QR wheel-sieve density audit, t18 and C19. DELTA ONLY.

No git/Lean/heavy CAS. Light exact residue counting.

Desk: X^2 = f_t(y) := 4*R_{2t}(y)-3, R_m(y)=sum_{j<m} y^j.
For every odd prime p, an integer solution forces
Legendre(f_t(y), p) in {0,+1}, never -1.  This is the Weil QR
obstruction.  Per prime we count EXACTLY
    surv(p) = #{y mod p : Legendre(f_t(y),p) != -1} / p.
Heuristic surv ~ 1/2 + O(t/sqrt(p)) (Weil); we measure, not assume.

Combined density: branch class (t18 y==0 mod 12 Branch A;
C19 y==20 mod 36 Branch B -- NOT Branch A) x Jacobi(8t-3,y-1)
survival (exact over its period, cf curve_bypass_t17_19.py)
x prod surv(p) over QR primes p not dividing the branch/Jacobi
period.  Those moduli are pairwise coprime, so CRT makes the
product an EXACT density, not an independence heuristic.

Overlap warning: the Phi/Z[omega] sieve at p==2 mod 3 lives
mod p^2 at the SAME prime as the QR condition mod p.  Multiplying
separate QR and Phi survival fractions double-counts.  We count
the joint condition mod p^2 exactly and report the correction.

Ceiling whole: expected-survivor counts are density x Y.  Expectation
< 1 is NOT a proof of zero survivors in [0,Y]; that needs an actual
sweep / covering certificate.  Sieve closes nothing by itself,
pays no delta_class, GRH labels unchanged.  Height bound owed.
"""
import math
from fractions import Fraction


def is_prime(p):
    if p < 2:
        return False
    i = 2
    while i * i <= p:
        if p % i == 0:
            return False
        i += 1 if i == 2 else 2
    return True


def jacobi(a, n):
    assert n > 0 and n % 2 == 1
    a %= n
    result = 1
    while a != 0:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5):
                result = -result
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3:
            result = -result
        a %= n
    return result if n == 1 else 0


def repunit_mod(y, m, mod):
    """R_m(y) mod mod by Horner."""
    acc = 0
    for _ in range(m):
        acc = (acc * y + 1) % mod
    return acc


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


BRANCH = {18: (0, 12), 19: (20, 36)}  # C19 is Branch B


def branch_jacobi_density(t):
    """Exact density of branch class + Jacobi != -1 (gcd>1 kept)."""
    r, mod = BRANCH[t]
    a = 8 * t - 3
    period = math.lcm(mod, 4 * a)
    classes = cut = 0
    for y in range(r, period + r, mod):
        yy = period if y == 0 else y
        classes += 1
        if math.gcd(yy - 1, a) == 1 and jacobi(a, yy - 1) == -1:
            cut += 1
    return Fraction(classes - cut, period), period


def qr_survival(t, p):
    """(surviving count, zero count) of y mod p, Legendre(f_t(y),p)!=-1."""
    surv = zeros = 0
    for y in range(p):
        leg = legendre(4 * repunit_mod(y, 2 * t, p) - 3, p)
        if leg != -1:
            surv += 1
        if leg == 0:
            zeros += 1
    return surv, zeros


def joint_qr_phi_survival(t, p):
    """Exact joint survival mod p^2 for p==2 mod 3:
    QR mod p AND v_p(R_{2t}(y)) != 1.  Returns Fraction."""
    assert p % 3 == 2
    mod = p * p
    surv = 0
    for y in range(mod):
        if legendre(4 * repunit_mod(y, 2 * t, p) - 3, p) == -1:
            continue
        r = repunit_mod(y, 2 * t, mod)
        if r % p == 0 and r != 0:
            continue  # v_p(R)=1 exactly: Phi-eliminated
        surv += 1
    return Fraction(surv, mod)


def main():
    # ---- self-tests ----
    # Legendre vs explicit squares, small primes
    for p in (5, 7, 11, 13):
        squares = {(x * x) % p for x in range(p)}
        for a in range(p):
            leg = legendre(a, p)
            assert (leg != -1) == (a in squares), (p, a, leg)
    # known square values: f_t(0)=1; f_t(1)=8t-3
    for t in (18, 19):
        assert 4 * repunit_mod(0, 2 * t, 1000) - 3 == 1
        assert 4 * repunit_mod(1, 2 * t, 1000) - 3 == 8 * t - 3
    # mutation: a Legendre -1 residue must exist (sieve is nontrivial)
    for t in (18, 19):
        surv, _ = qr_survival(t, 5)
        assert surv < 5, (t, surv)
    print("RESULT qr_wheel_audit self_test=1 legendre_vs_squares=1 "
          "f0_f1=1 mutation_nontrivial=1 delta_paid=0")

    wheel_primes = [5, 7, 11, 13, 17, 19, 23]
    wheel_W = 12
    for p in wheel_primes:
        wheel_W *= p
    print(f"wheel_W={wheel_W}")

    for t in (18, 19):
        bj_density, period = branch_jacobi_density(t)
        print(f"t={t} branch={BRANCH[t]} jacobi_period={period} "
              f"branch_jacobi_density={float(bj_density):.6e}")

        # QR product to P=293, excluding p | period (CRT exactness)
        qr_density = Fraction(1)
        used, excluded = [], []
        max_dev = 0.0
        for p in range(3, 294):
            if not is_prime(p):
                continue
            if period % p == 0:
                excluded.append(p)
                continue
            surv, zeros = qr_survival(t, p)
            used.append(p)
            qr_density *= Fraction(surv, p)
            max_dev = max(max_dev, abs(surv / p - 0.5))
        combined = bj_density * qr_density
        print(f"t={t} qr_primes_used={len(used)} excluded_period={excluded} "
              f"max_abs_surv_minus_half={max_dev:.4f}")
        # small-prime anomalies: Weil half-kill fails when deg f >= p
        # or p-1 | 2t structure makes f a square for every residue
        anomalies = [(p, qr_survival(t, p)[0]) for p in used
                     if p < 60 and qr_survival(t, p)[0] / p > 0.75]
        print(f"t={t} small_prime_anomalies_surv_gt_3quarter={anomalies}")
        print(f"t={t} qr_density_P293={float(qr_density):.6e} "
              f"two_pow_minus_used={2.0 ** -len(used):.6e} "
              f"ratio_to_half_pow={float(qr_density) / 2.0 ** -len(used):.4f}")
        print(f"t={t} combined_density_P293={float(combined):.6e}")
        for label, Y in (("e36", math.exp(36)), ("e24.8", math.exp(24.8)),
                         ("1e12", 1e12), ("1e10", 1e10)):
            print(f"t={t} Y={label} expected_survivors="
                  f"{float(combined) * Y:.6e}")

        # wheel claim: branch+Jacobi+QR p<=23 density, expected per W block
        wheel_density = bj_density
        for p in wheel_primes:
            assert period % p != 0
            surv, _ = qr_survival(t, p)
            wheel_density *= Fraction(surv, p)
        print(f"t={t} wheel_density={float(wheel_density):.6e} "
              f"expected_per_W_block={float(wheel_density) * wheel_W:.4f} "
              f"claim_density=1.5e-3 claim_per_block=6.7e5")

        # joint QR+Phi overlap correction, p==2 mod 3, p<=101
        joint_ratio = Fraction(1)
        joint_primes = []
        for p in range(5, 102):
            if not is_prime(p) or p % 3 != 2 or period % p == 0:
                continue
            joint = joint_qr_phi_survival(t, p)
            surv, _ = qr_survival(t, p)
            # Phi-only survival mod p^2
            mod = p * p
            phi_surv = sum(
                1 for y in range(mod)
                if not (repunit_mod(y, 2 * t, mod) % p == 0
                        and repunit_mod(y, 2 * t, mod) != 0))
            separate = Fraction(surv, p) * Fraction(phi_surv, mod)
            joint_ratio *= joint / separate
            joint_primes.append(p)
        print(f"t={t} joint_qr_phi_primes={joint_primes} "
              f"joint_over_separate_product={float(joint_ratio):.6f} "
              f"(1.0 would mean no overlap correction)")

        print(f"RESULT qr_wheel_audit t={t} qr_primes={len(used)} "
              f"combined_density={float(combined):.6e} "
              f"expected_e36={float(combined) * math.exp(36):.6e} "
              f"expected_e24p8={float(combined) * math.exp(24.8):.6e} "
              f"wheel_density={float(wheel_density):.6e} "
              f"closes=0 delta_paid=0 grh=1 height_bound_owed=1")

    print("RESULT qr_wheel_audit_summary rows=2 expectation_not_proof=1 "
          "closes=0 delta_paid=0 grh=1")


if __name__ == "__main__":
    main()
