#!/usr/bin/env python3
"""Moonshot crack11: cubic-reciprocity symbol (y/alpha)_3 in Z[omega].

H2 desk equation: x^2+x+1 = R_{2t}(y), alpha = x-omega in Z[omega],
N(alpha) = R_{2t}(y).  Hard slices t=17,18 (Branch A y=0 mod 12) and
t=19/C19 (Branch B y=20 mod 36).  Walls: delta_class/Poitou/Coleman.

NEW CLAIM TESTED (distinct from M16.1 primary-associate mod-lambda^4
product class, already dead, and from crack2/crack3 primitive-divisor
mod-3 forcing): cubic reciprocity applied to the *numerator y itself*.

On a solution, remove the possible single lambda=(1-omega) factor
(v_3(R_{2t}(y)) = v_3(x^2+x+1) <= 1, so v_lambda(alpha) <= 1) to get
alpha0 coprime to 3.  Every prime pi | alpha0 in Z[omega] satisfies
N(pi) | R_{2t}(y) | y^{2t}-1 and pi not | y (else pi | 1), hence
y^{2t} = 1 mod pi.  The cubic Jacobi symbol (y/alpha0)_3 is a cube
root of unity and, factor by factor,
    (y/pi)_3^{2t} = (y^{2t})^{(N(pi)-1)/3} = 1 mod pi.
For t=17,19, gcd(3,2t)=1, so (y/alpha0)_3 = 1 is FORCED.  Same for
each factor alpha_d with N(alpha_d)=Phi_d(y), 3 not | d (ord | d).
Moonshot hope: cubic reciprocity rewrites (y/alpha0)_3 in terms of
alpha0 mod y and supplementary data mod 9; alpha mod y is a unit
(x = 0 or -1 mod each prime power dividing y, since R_{2t}(y)=1 mod y
gives x(x+1)=0 mod y), so perhaps the forced value 1 is incompatible
with some branch class, killing t=17 or t=19 elementarily.

PRE-REGISTERED KILL CRITERION: kill as a closure route if
  (K1) in the exact local model (split prime p=1 mod 3, pi above p,
       branch y with ord_p(y)=2t exactly, i.e. pi could divide
       alpha_{2t}), the symbol is 1 in every case -- forced by
       ord | 2t alone, with no input from alpha0 mod y; AND
  (K2) such primitive local examples exist for every branch residue
       class mod 36 (t17: 0,12,24; t19: 20), so no branch class is
       excluded; AND
  (K3) controls behave: non-primitive branch y attain all three
       symbol values (symbol is not vacuous), and at t=18
       (3 | 2t) primitive ord-36 examples attain symbol != 1
       (the gcd(3,2t)=1 hypothesis is essential, not decorative).
If K1-K3 all hold, (y/alpha0)_3=1 is a repackaging of the primitive
divisor / Phi-factor condition already counted in the Phi sieve:
reciprocity can only rewrite it using alpha0 mod y, whose unit choices
per prime power of y are exactly the unknown CRT data, so it supplies
no new congruence and pays no delta.  Revive only with an independent
determination of alpha_d mod y (not via the equation mod y alone).

Method: stdlib only, exact.  Split primes p<=3000, p=1 mod 3.
Symbol (y/pi)_3 computed as y^{(p-1)/3} mod p (pi split, residue
field F_p), identified against the cube roots of unity mod p.
Branch y constructed by CRT from a primitive residue r mod p and the
branch class mod 12/36 (coprime to p since p != 2,3), then verified:
branch congruence, ord_p(y)=2t by powmod, symbol value.
delta_paid=0 closes=0 unless a branch class is actually excluded.
"""

from math import gcd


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


def order_mod(a, p):
    """Multiplicative order of a mod prime p (a not 0 mod p)."""
    assert a % p != 0
    ord_ = p - 1
    # factor p-1 by trial division (p <= 3000 here)
    n = p - 1
    facs = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            facs.append(d)
            while n % d == 0:
                n //= d
        d += 1
    if n > 1:
        facs.append(n)
    for q in facs:
        while ord_ % q == 0 and pow(a, ord_ // q, p) == 1:
            ord_ //= q
    return ord_


def cubic_symbol_exp(y, p):
    """Exponent e in {0,1,2} with (y/pi)_3 = zeta_p^e, zeta_p a fixed
    primitive cube root of unity mod p (p = 1 mod 3 prime)."""
    assert p % 3 == 1 and is_prime(p) and y % p != 0
    # primitive root search (small p)
    g = 2
    while order_mod(g, p) != p - 1:
        g += 1
    zeta = pow(g, (p - 1) // 3, p)
    assert zeta != 1 and pow(zeta, 3, p) == 1
    val = pow(y, (p - 1) // 3, p)
    for e in range(3):
        if val == pow(zeta, e, p):
            return e
    raise AssertionError("symbol value not a cube root of unity")


def crt(r, p, b, m):
    """y = r mod p, y = b mod m, gcd(p,m)=1.  Returns y in [0, p*m)."""
    assert gcd(p, m) == 1
    inv = pow(p, -1, m)
    k = ((b - r) * inv) % m
    y = r + p * k
    assert y % p == r % p and y % m == b % m
    return y


def primitive_examples(t, branch_classes, mod_branch, pmax=3000):
    """For each branch class, find (p, y) branch y, ord_p(y)=2t."""
    found = {}
    total_prim = 0
    prim_symbol_nontrivial = 0
    for p in range(7, pmax + 1):
        if not is_prime(p) or p % 3 != 1 or (p - 1) % (2 * t) != 0:
            continue
        for r in range(2, p):
            if order_mod(r, p) != 2 * t:
                continue
            total_prim += 1
            if cubic_symbol_exp(r, p) != 0:
                prim_symbol_nontrivial += 1
            for b in branch_classes:
                if b not in found:
                    y = crt(r, p, b, mod_branch)
                    if y == 0:
                        y += p * mod_branch
                    assert y % mod_branch == b % mod_branch
                    assert order_mod(y, p) == 2 * t
                    assert cubic_symbol_exp(y, p) == cubic_symbol_exp(r, p)
                    found[b] = (p, y)
        if len(found) == len(branch_classes) and p > 500:
            break
    return found, total_prim, prim_symbol_nontrivial


def main():
    # v_3(x^2+x+1) <= 1 check (lambda-removal licence), x mod 9.
    v3max = 0
    for x in range(9):
        v = x * x + x + 1
        e = 0
        while v % 3 == 0:
            v //= 3
            e += 1
        v3max = max(v3max, e)
    assert v3max == 1, v3max
    print(f"lambda licence: max v3(x^2+x+1) over x mod 9 = {v3max} (<=1)")

    results = {}
    for t, classes, modb in [(17, [0, 12, 24], 36), (19, [20], 36)]:
        found, total_prim, nontrivial = primitive_examples(t, classes, modb)
        print(f"t={t}: primitive residues checked={total_prim} "
              f"symbol!=1 among them={nontrivial}")
        for b in classes:
            assert b in found, (t, b)
            p, y = found[b]
            print(f"  branch y={b} mod {modb}: example p={p} y={y} "
                  f"ord_p(y)={order_mod(y, p)} symbol_exp="
                  f"{cubic_symbol_exp(y, p)}")
        results[t] = (len(found), len(classes), total_prim, nontrivial)
        assert nontrivial == 0  # K1: forced by ord alone

    # K3a control: non-primitive branch y attain all symbol values.
    control_vals = set()
    for p in range(7, 500):
        if not is_prime(p) or p % 3 != 1:
            continue
        for r in range(2, p):
            if 34 % order_mod(r, p) == 0:
                continue  # primitive-type for t=17; want control
            y = crt(r, p, 0, 12)
            if y == 0:
                y += 12 * p
            control_vals.add(cubic_symbol_exp(y, p))
        if len(control_vals) == 3:
            break
    print(f"control non-primitive t17 symbol exps attained: "
          f"{sorted(control_vals)}")
    assert control_vals == {0, 1, 2}

    # K3b mutation: t=18, ord=36, symbol can be nontrivial.
    mut = None
    for p in range(7, 3000):
        if not is_prime(p) or p % 3 != 1 or (p - 1) % 36 != 0:
            continue
        for r in range(2, p):
            if order_mod(r, p) == 36 and cubic_symbol_exp(r, p) != 0:
                y = crt(r, p, 0, 12)
                if y == 0:
                    y += 12 * p
                mut = (p, y, cubic_symbol_exp(y, p))
                break
        if mut:
            break
    print(f"mutation t18 primitive ord36 symbol!=1 example: {mut}")
    assert mut is not None

    # Density sanity at p=103 (1 mod 102): symbol=1 is 1/3 of residues,
    # but 100% of ord-34 residues -- no cut beyond primitivity.
    p = 103
    assert is_prime(p) and (p - 1) % 34 == 0
    all_res = list(range(1, p))
    sym1 = [r for r in all_res if cubic_symbol_exp(r, p) == 0]
    prim = [r for r in all_res if order_mod(r, p) == 34]
    prim_sym1 = [r for r in prim if cubic_symbol_exp(r, p) == 0]
    print(f"p=103: residues={len(all_res)} symbol1={len(sym1)} "
          f"ord34={len(prim)} ord34&symbol1={len(prim_sym1)}")
    assert len(sym1) == (p - 1) // 3
    assert len(prim) == len(prim_sym1) > 0

    print("""
VERDICT: K1-K3 all hold.  (y/alpha0)_3=1 at t=17,19 is forced by
ord_pi(y) | 2t with gcd(3,2t)=1 alone -- i.e. by the primitive-divisor
/ Phi-factor condition already in the Phi sieve -- and primitive local
examples exist in every branch class mod 36, so no class is excluded.
Cubic reciprocity only rewrites the condition through alpha0 mod y,
whose per-prime-power unit choices (x=0 or -1) are unknown CRT data;
without an independent determination of alpha_d mod y there is no new
congruence, no delta payment, no closure.  Kill crack11 as a closure
route; keep as a labelled identity (symbol forced, t=18 mutation
shows the gcd hypothesis is essential).""")
    print("RESULT crack11 cubic_symbol_forced_t17_t19=1 "
          "branch_classes_excluded=0 control_all_values=1 "
          "t18_mutation_nontrivial=1 new_congruence=0 "
          "delta_paid=0 closes=0 grh=1")
    print("Friction footer: first draft stated (y/alpha)_3 without "
          "removing the lambda factor (symbol undefined if lambda|alpha, "
          "v3(R)<=1 allows exactly one); rule recorded in-file: every "
          "Eisenstein reciprocity claim states lambda-valuation of the "
          "denominator and coprimality of numerator before the symbol "
          "is quoted.  Second friction: branch congruence cannot be "
          "imposed on a residue mod p directly; CRT construction with "
          "gcd(p,36)=1 stated and asserted.")


if __name__ == "__main__":
    main()
