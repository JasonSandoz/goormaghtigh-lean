#!/usr/bin/env python3
"""Test theories2/t15.md: base change to Q(zeta_{2t}), norm equations.

Claim under test (t15.md section 1): from alpha*alpha' = R_{2t}(y)
= prod_k (y - zeta_{2t}^k) in L = Q(zeta_{lcm(2t,6)}), with alpha in the
Eisenstein integers, each factor y - zeta^k is, up to a unit, a controlled
factor at primes above 2t, and a class-group representative from a finite
list, a SQUARE.  Descending gives norm equations in Q(zeta_d), d | 2t,
with tabulated class groups (claimed phi <= 12), bypassing delta_class.

Tests (exact, light; PARI only for small cyclotomic class groups):
1. Degree audit: phi(lcm(2t,6)) and unit rank of L for open t.
   t15.md claims phi(2t) <= 12; check.
2. Square-forcing counterexample search.  The derivation in t15.md uses
   only alpha*alpha' = R (alpha Eisenstein), NOT the special form
   alpha = (X+sqrt(-3))/2, i.e. alpha - alpha' = sqrt(-3).  So the
   mechanism must already work under the weaker hypothesis
   "R_{2t}(y) is an Eisenstein norm" (every p = 2 mod 3 has even
   exponent in R; class number 1).  Search even y, open t, for such R
   with a prime p not dividing 6t, v_p(R) = 1, p | Phi_d(y) for some
   d | 2t with phi(d) >= 4, p dividing no other Phi_e(y).
   Then v_p(Phi_d(y)) = 1, so exactly one prime of Q(zeta_d) above p
   divides (y - zeta_d), with residue degree 1 and valuation 1;
   p not | lcm(2t,6) makes L/Q(zeta_d) unramified at p, hence
   v_P(y - zeta_d) = 1 (odd) for P above it in L.  A square times a
   unit times a bad factor (primes above 2t only) times one of finitely
   many fixed class representatives has even valuation at all but
   finitely many such P; distinct such p across examples therefore
   kill square-forcing as derived.  (Rescue would have to use
   alpha - alpha' = sqrt(-3), which the mechanism never invokes.)
   Sanity: alpha, alpha' coprime outside 3 and v_P(alpha alpha')
   = v_p(R) for every P | p, p not | 6t, is consistent with v_P = 1:
   parity is NOT forced by the factorisation.  This is the crux
   bookkeeping of t15.md section 2(b), settled negatively.
3. Coprimality ingredient (a): gcd(Phi_m(y), Phi_n(y)) prime factors.
4. Primitive-divisor forcing (c): for d | 2t, 3 not | d, a primitive
   prime divisor p = 1 mod d need not be 2 mod 3; CRT gives a coprime
   residue class 1 mod d, 1 mod 3 (and also 2 mod 3), so no divisor
   forces p into 2 mod 3.  The mod-3 restriction p = 1 mod 3 for
   p | R, p != 3, is the already-known Eisenstein lock (B18), not new.
5. Class groups Cl(Q(zeta_m)), m = lcm(2t,6), phi(m) <= 12 only,
   via PARI bnfinit/bnfcertify (function-wrapped, stdin closed,
   RESULT asserted; GP exit code never trusted).  Larger phi: not
   attempted -- that itself is the finding (delta reappears).

Ceiling: delta_paid=0 closes=0.  Weak form that survives: Phi_d(y) is
an Eisenstein norm up to bad factors -- already counted (B18 lock).

Friction footer: t15.md understated phi(lcm(2t,6)) (<=12 claimed;
36 at C19) and derived square-forcing from alpha*alpha'=R alone.
Rule: cyclotomic-descent claims state phi(lcm(2t,6)) and unit rank
per t, name which property of alpha is used (norm only vs
alpha-alpha'=sqrt(-3)), and test parity under the norm-only
hypothesis before pricing class groups.
"""
import math
import os
import random
import subprocess
import sys
from math import gcd

OPEN_T = [6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19]


def phi(n):
    r, m, p = n, n, 2
    while p * p <= m:
        if m % p == 0:
            while m % p == 0:
                m //= p
            r -= r // p
        p += 1
    if m > 1:
        r -= r // m
    return r


# --- exact cyclotomic polynomials via x^n-1 = prod_{d|n} Phi_d -----------
def poly_div_exact(a, b):
    """Integer polynomial long division, coeffs low->high, exact."""
    a = a[:]
    q = [0] * (len(a) - len(b) + 1)
    for i in range(len(a) - len(b), -1, -1):
        c = a[i + len(b) - 1] // b[-1]
        assert c * b[-1] == a[i + len(b) - 1]
        q[i] = c
        for j in range(len(b)):
            a[i + j] -= c * b[j]
    assert all(v == 0 for v in a)
    return q


_CYC = {1: [-1, 1]}


def cyclo(n):
    if n not in _CYC:
        num = [-1] + [0] * (n - 1) + [1]
        for d in range(1, n):
            if n % d == 0:
                num = poly_div_exact(num, cyclo(d))
        _CYC[n] = num
    return _CYC[n]


def poly_eval(c, y):
    r = 0
    for v in reversed(c):
        r = r * y + v
    return r


# --- deterministic Miller-Rabin + Pollard rho (fixed seed) ----------------
def is_prime(n):
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in (2, 325, 9375, 28178, 450775, 9780504, 1795265022):
        if a % n == 0:
            continue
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


_RNG = random.Random(20261221)


def _rho(n):
    if n % 2 == 0:
        return 2
    while True:
        x = _RNG.randrange(2, n)
        c = _RNG.randrange(1, n)
        y, d = x, 1
        while d == 1:
            x = (x * x + c) % n
            y = (y * y + c) % n
            y = (y * y + c) % n
            d = gcd(abs(x - y), n)
        if d != n:
            return d


def factor(n, out=None):
    out = {} if out is None else out
    if n == 1:
        return out
    if is_prime(n):
        out[n] = out.get(n, 0) + 1
        return out
    d = _rho(n)
    factor(d, out)
    factor(n // d, out)
    return out


def main():
    # self-tests
    assert cyclo(14) == [1, -1, 0, 1, 0, -1, 1] or poly_eval(cyclo(14), 2) == 43
    assert poly_eval(cyclo(14), 2) == 43
    assert factor(16383) == {3: 1, 43: 1, 127: 1}
    for t in OPEN_T:
        y = 2
        prod = 1
        for d in range(2, 2 * t + 1):
            if (2 * t) % d == 0:
                prod *= poly_eval(cyclo(d), y)
        assert prod == (y ** (2 * t) - 1) // (y - 1), t
    print("self_test=1")

    # 1. degree / unit-rank audit
    print("t  m=lcm(2t,6)  phi(m)  phi(2t)  unit_rank_L")
    deg_over = []
    for t in OPEN_T:
        m = math.lcm(2 * t, 6)
        print(f"{t:<3}{m:<13}{phi(m):<8}{phi(2*t):<9}{phi(m)//2 - 1}")
        if phi(m) > 12:
            deg_over.append(t)
    print(f"phi_L_over_12_t={deg_over}")

    # 2. square-forcing counterexample search (norm-only hypothesis)
    witnesses = []          # (t, y, d, p)
    norm_examples = 0
    gcd_bad = []            # coprimality exceptions (test 3)
    for t in OPEN_T:
        divisors = [d for d in range(2, 2 * t + 1) if (2 * t) % d == 0]
        for y in range(2, 42, 2):
            vals = {d: poly_eval(cyclo(d), y) for d in divisors}
            facs = {d: factor(abs(v)) for d, v in vals.items()}
            # test 3: gcd prime factors divide lcm of indices?
            ds = sorted(vals)
            for i, d1 in enumerate(ds):
                for d2 in ds[i + 1:]:
                    g = gcd(abs(vals[d1]), abs(vals[d2]))
                    for p in factor(g):
                        if math.lcm(d1, d2) % p != 0:
                            gcd_bad.append((t, y, d1, d2, p))
            # R Eisenstein norm? every p = 2 mod 3 even total exponent
            tot = {}
            for d in divisors:
                for p, e in facs[d].items():
                    tot[p] = tot.get(p, 0) + e
            if any(p % 3 == 2 and e % 2 == 1 for p, e in tot.items()):
                continue
            norm_examples += 1
            for d in divisors:
                if phi(d) < 4:
                    continue
                for p, e in facs[d].items():
                    if (6 * t) % p == 0 or tot[p] != 1:
                        continue
                    if any(p in facs[e2] for e2 in divisors if e2 != d):
                        continue
                    witnesses.append((t, y, d, p))
    distinct_p = sorted({p for _, _, _, p in witnesses})
    per_t = {}
    for t, _, _, p in witnesses:
        per_t.setdefault(t, set()).add(p)
    print(f"norm_examples={norm_examples} witnesses={len(witnesses)} "
          f"distinct_p={len(distinct_p)} "
          f"distinct_p_per_t={ {t: len(s) for t, s in sorted(per_t.items())} }")
    for w in witnesses[:12]:
        print(f"  witness t={w[0]} y={w[1]} d={w[2]} p={w[3]} "
              f"phi(d)={phi(w[2])} p_mod_3={w[3] % 3} v_p(R)=1")
    # named smallest witness, fully re-verified
    assert (7, 2, 14, 43) in witnesses
    assert poly_eval(cyclo(14), 2) == 43 and 43 % 3 == 1
    print("named_witness t=7 y=2 d=14 p=43 Phi_14(2)=43 R=16383=3*43*127")

    # 3. coprimality verdict
    print(f"gcd_exceptions_outside_lcm={len(gcd_bad)} {gcd_bad[:5]}")

    # 4. primitive-divisor forcing: CRT classes exist both ways
    forcing = []
    for t in OPEN_T:
        for d in range(2, 2 * t + 1):
            if (2 * t) % d or d % 3 == 0:
                continue
            # class a = 1 mod d, a = 2 mod 3 exists and is coprime to 3d
            a = next(a for a in range(3 * d) if a % d == 1 % d and a % 3 == 2)
            assert gcd(a, 3 * d) == 1
            # class 1 mod d, 1 mod 3 also exists: no forcing either way
            b = next(b for b in range(3 * d) if b % d == 1 % d and b % 3 == 1)
            assert gcd(b, 3 * d) == 1
    print(f"primitive_forcing_divisors={forcing} (CRT: both mod-3 classes "
          f"occur among p=1 mod d, 3 not | d; 3 | d gives p=1 mod 3)")

    # 5. class groups for phi(m) <= 12 via PARI; larger not attempted
    gp = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
    clgp = {}
    if os.path.exists(gp):
        for t in OPEN_T:
            m = math.lcm(2 * t, 6)
            if phi(m) > 12 or m in clgp:
                continue
            script = (
                "main()={my(b=bnfinit(polcyclo(%d)));"
                "print(\"RESULT m=%d clgp=\",b.clgp,\" cert=\","
                "bnfcertify(b));};\nmain();\nquit;\n" % (m, m))
            path = f"/tmp/theories2_cyc_{m}.gp"
            with open(path, "w") as fh:
                fh.write(script)
            try:
                r = subprocess.run([gp, "-q", path], text=True,
                                   stdin=subprocess.DEVNULL,
                                   capture_output=True, timeout=60)
                line = [ln for ln in r.stdout.splitlines()
                        if ln.startswith("RESULT")]
                assert line, (m, r.stdout[-200:], r.stderr[-200:])
                clgp[m] = line[0]
            except subprocess.TimeoutExpired:
                clgp[m] = f"RESULT m={m} TIMEOUT60"
            print(clgp[m])
    else:
        print("gp_not_found class_groups_skipped=1")
    big = [t for t in OPEN_T if phi(math.lcm(2 * t, 6)) > 12]
    print(f"class_group_not_attempted_phi_over_12_t={big}")

    square_forcing = 0 if len(distinct_p) >= 5 else 1
    print(
        "RESULT theories2_cyc "
        f"square_forcing_from_norm_only={square_forcing} "
        f"witnesses={len(witnesses)} distinct_p={len(distinct_p)} "
        f"norm_examples={norm_examples} "
        f"phi_L_over_12_t={','.join(map(str, deg_over))} "
        f"max_phi_L={max(phi(math.lcm(2*t,6)) for t in OPEN_T)} "
        f"max_unit_rank_L={max(phi(math.lcm(2*t,6))//2-1 for t in OPEN_T)} "
        f"gcd_exceptions={len(gcd_bad)} primitive_forcing=0 "
        "weak_norm_form_already_B18=1 delta_paid=0 closes=0 grh=1")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
