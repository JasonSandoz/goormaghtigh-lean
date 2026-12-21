#!/usr/bin/env python3
"""Curve bypass sieve audit t17/t18/C19: Jacobi + Phi / p==2 mod 3.

DELTA ONLY. No git/Lean/heavy CAS. Light exact residue counting.

Desk: x^2+x+1 = R_{2t}(y), R_m(y)=(y^m-1)/(y-1)=prod_{d|m,d>1} Phi_d(y).
X=2x+1 => X^2 = 4R_{2t}(y)-3, X^2 == 8t-3 (mod y-1).
=> Jacobi(8t-3, y-1)=+1 or gcd(y-1,8t-3)>1   (audited, user_thm2)
   t17: Jacobi(133,y-1), t18: reduces to (47/(y-1)) on Branch A,
   C19: Jacobi(149,y-1).  Exactly half of coprime classes cut.

Phi sieve: p == 2 (mod 3), p != 3 => -3 nonsquare mod p =>
v_p(x^2+x+1) is EVEN.  Hence v_p(R_{2t}(y)) even.
Residue class a mod p^2 with v_p(R_{2t}(a)) == 1 exactly is impossible.
Classes with v_p=0 or v_p>=2 survive (higher lift undetermined: skip-safe).
This is applied per Phi factor implicitly via R = prod Phi_d; no claim
that an individual Phi_d has even valuation (gcd between factors can
share p), only the total R valuation -- the sound form.

Branch classes: t17,t18 Branch A y==0 mod 12; C19 Branch B y==20 mod 36.
Densities: Jacobi period and branch modulus are coprime to p^2 for the
primes used (p not dividing 12/36 or 4(8t-3) -- asserted), so CRT makes
the product of densities EXACT, not an independence heuristic.

Ceiling whole: positive-density sieve. It thins residue classes; it does
NOT close t17/t18/C19, pays no delta_class, GRH labels unchanged.
Closure would still need a height bound + sweep at survivor scale, or
Coleman/Selmer. Survivor counts below price that gap.
"""
import math
from fractions import Fraction

# ---------- Jacobi symbol ----------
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

# ---------- cyclotomic polynomials (exact integer coeffs, low->high) ----------
def poly_mul(a, b):
    c = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[i + j] += x * y
    return c

def poly_div_exact(a, b):
    a = a[:]
    q = [0] * (len(a) - len(b) + 1)
    for k in range(len(a) - len(b), -1, -1):
        coeff = a[k + len(b) - 1] // b[-1]
        assert a[k + len(b) - 1] == coeff * b[-1]
        q[k] = coeff
        for j in range(len(b)):
            a[k + j] -= coeff * b[j]
    assert all(v == 0 for v in a)
    return q

def cyclotomic(n):
    # x^n-1 = prod_{d|n} Phi_d
    num = [-1] + [0] * (n - 1) + [1]
    den = [1]
    for d in range(1, n):
        if n % d == 0:
            den = poly_mul(den, cyclotomic(d))
    return poly_div_exact(num, den)

def divisors(m):
    return [d for d in range(1, m + 1) if m % d == 0]

def repunit_mod(y, m, mod):
    return sum(pow(y, i, mod) for i in range(m)) % mod

def is_prime(p):
    if p < 2:
        return False
    i = 2
    while i * i <= p:
        if p % i == 0:
            return False
        i += 1 if i == 2 else 2
    return True

BRANCH = {17: (0, 12), 18: (0, 12), 19: (20, 36)}
# audited Jacobi table (user_thm2_jacobi_audit.md): coprime, cut
AUDIT = {17: (108, 54), 18: (46, 23), 19: (148, 74)}

def jacobi_survival(t):
    """Exact over one period lcm(branch_mod, 4(8t-3)); returns
    (classes, coprime, cut, survival_fraction_of_branch)."""
    r, mod = BRANCH[t]
    a = 8 * t - 3
    period = math.lcm(mod, 4 * a)
    classes = coprime = cut = 0
    for y in range(r, period + r, mod):
        if y == 0:
            y = period  # representative of class 0; y-1 odd positive
        classes += 1
        if math.gcd(y - 1, a) == 1:
            coprime += 1
            if jacobi(a, y - 1) == -1:
                cut += 1
    return classes, coprime, cut, Fraction(classes - cut, classes)

def phi_sieve_survival(t, p):
    """Fraction of classes mod p^2 NOT eliminated by v_p(R)==1.
    Returns (survival Fraction, eliminated count, phi_root_primes info)."""
    assert is_prime(p) and p % 3 == 2
    mod = p * p
    elim = 0
    for y in range(mod):
        v = repunit_mod(y, 2 * t, mod)
        if v % p == 0 and v != 0:
            elim += 1
    return Fraction(mod - elim, mod), elim

def main():
    # self-tests
    for t in (17, 18, 19):
        # prod_{d|2t,d>1} Phi_d == R_{2t} as polynomials
        prod = [1]
        for d in divisors(2 * t):
            if d > 1:
                prod = poly_mul(prod, cyclotomic(d))
        assert prod == [1] * (2 * t), (t, prod)
        classes, coprime, cut, _ = jacobi_survival(t)
        # audit table is per 4(8t-3)-period branch classes; scale check:
        # coprime fraction and cut=coprime/2 are the invariant content
        assert cut * 2 == coprime, (t, coprime, cut)
        ac, acut = AUDIT[t]
        assert (coprime, cut) == (ac, acut), (t, coprime, cut, ac, acut)
        print(f"t={t} phi_factors={[d for d in divisors(2*t) if d>1]} "
              f"jacobi_classes={classes} coprime={coprime} cut={cut} "
              f"audit_coprime={ac} audit_cut={acut}")
    # mutation: p==1 mod 3 must NOT be used (v_p can be odd: x=2,x^2+x+1=7)
    assert (2 * 2 + 2 + 1) % 7 == 0 and 7 % 3 == 1
    print("RESULT curve_bypass self_test=1 phi_product=1 jacobi_half_coprime=1 "
          "p1mod3_excluded=1 delta_paid=0")

    primes = [p for p in range(5, 200) if is_prime(p) and p % 3 == 2]
    for t in (17, 18, 19):
        r, mod = BRANCH[t]
        _, _, _, jac_surv = jacobi_survival(t)
        density = Fraction(1, mod) * jac_surv
        used = []
        for p in primes:
            if (4 * (8 * t - 3)) % p == 0 or mod % p == 0:
                continue  # keep CRT coprimality exact
            surv, elim = phi_sieve_survival(t, p)
            if elim:
                used.append((p, elim, surv))
                density *= surv
        print(f"t={t} branch=y=={r}mod{mod} jacobi_surv={float(jac_surv):.4f} "
              f"phi_primes_used={[(p,e) for p,e,_ in used]}")
        print(f"t={t} combined_density={float(density):.3e} "
              f"one_in={float(1/density):.3e}")
        for ymax in (10**6, 10**9, 10**12, 10**15):
            print(f"t={t} Ymax=1e{int(math.log10(ymax))} "
                  f"expected_survivors={float(density)*ymax:.3e}")
        print(f"RESULT curve_bypass t={t} density={float(density):.6e} "
              f"phi_primes={len(used)} closes=0 delta_paid=0 grh=1")
    print("RESULT curve_bypass_summary rows=3 sieve_positive_density=1 "
          "closes=0 delta_paid=0 grh=1 height_bound_still_owed=1")

if __name__ == "__main__":
    main()
