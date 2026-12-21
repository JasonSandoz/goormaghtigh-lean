#!/usr/bin/env python3
"""crack7: cyclotomic base change Q(zeta_{2t}) / Q(zeta_{lcm(2t,6)})
exponent-parity and Galois-orbit bookkeeping for H2 at t = 17, 18, 19.

Equation: x^2 + x + 1 = R_{2t}(y) = prod_{d | 2t, d > 1} Phi_d(y),
N_{Q(omega)/Q}(theta) = R_{2t}(y), theta = x - omega, omega = e^{2pi i/3}.
Branch A (t=17,18): y = 0 mod 12.  Branch B (t=19): y = 20 mod 36.

PRE-REGISTERED KILL CRITERION (written before running):
Kill crack7 as a source of NEW constraint / delta_class payment if ALL of
  (K1) Orbit bookkeeping gives no square-forcing: the lift c of
       sqrt(-3) -> -sqrt(-3) fixing zeta_{2t} (exists iff 3 not | 2t)
       fixes every factor (y - zeta_{2t}^k) individually, so for a prime
       P of L = Q(zeta_{lcm(2t,6)}) outside the bad primes, the equation
       (theta)(theta') = prod_k (y - zeta^k) yields only
           e_P = v_P(theta) + v_{cP}(theta),  e_{cP} = e_P,
       i.e. pairing of P with cP inside the SAME factor -- automatic,
       since the factor lies in the c-fixed field Q(zeta_{2t}) -- and
       e_P even only in the special case cP = P.  For 3 | 2t (t=18) no
       such c exists (sqrt(-3) already in Q(zeta_{2t})); the conjugation
       lift k -> -k pairs conjugate factors, also automatic.
       No orbit with phi(d) >= 4 gets e_P forced even for split primes.
  (K2) Inert-prime parity per factor is EXACTLY the known Phi-sieve /
       Eisenstein-norm condition, nothing beyond: for p | Phi_d(y),
       p not | d, one has ord_p(y) = d, hence p = 1 mod d (residue
       degree f_d = 1 at level Q(zeta_d)); the prime above p in
       Q(zeta_d) is inert in Q(zeta_d, sqrt(-3)) iff p = 2 mod 3
       (equivalently c_d in <p mod lcm(d,6)> iff p = 2 mod 3 and
       ord_d(p) odd, and ord_d(p) = 1 here), and then v_p(Phi_d(y))
       even is precisely "p = 2 mod 3 occurs to even exponent in the
       norm R_{2t}(y)", using gcd-uniqueness of the factor containing p.
  (K3) No forced contradiction from congruence classes: if 3 | d then
       p = 1 mod d already forces p = 1 mod 3 (inert condition vacuous,
       in particular for the large-phi factors at t=18); if 3 not | d
       then primes p = 1 mod d occur in BOTH classes mod 3 (explicit
       examples below), so primitive divisors are not forced inert.
  (K4) Class groups cannot rescue it: phi(d) for the top factors is
       16, 12, 18 and phi(lcm(2t,6)) is 32, 12, 36 at t=17,18,19, so
       the "phi <= 12" premise fails at t=17,19 at top level; and even
       where Cl(Q(zeta_d)) = 1 (tabulated input, not computed here),
       it is irrelevant because (K1) shows the factor ideal is not
       forced to be a square up to class representative.  There is
       also no map from Cl of cyclotomic fields to Cl(K_t), so
       delta_class (BDDF deficits / GRH margins at t17/t18/C19) is
       not bounded by this bookkeeping.
Survival would require: an orbit where e_P is forced even also for
p = 1 mod 3, or a divisor d whose primitive primes are forced
p = 2 mod 3, or a proved transfer Cl(cyclotomic) -> delta_class.
None is asserted; the script tests K1-K4 mechanically where possible.

Mutation control: the inert-equivalence predicate is re-run with the
mod-3 condition flipped (p = 1 mod 3); it must FAIL, showing the test
can detect a wrong conjugation/inertness sign.

RESULT line at the end: delta_paid=0 closes=0 unless a proof is
produced here (it is not; this is bookkeeping + finite checks).
"""

from math import gcd

# ---------- elementary helpers (stdlib only) ----------

def divisors(n):
    return [d for d in range(1, n + 1) if n % d == 0]

def phi(n):
    return sum(1 for k in range(1, n + 1) if gcd(k, n) == 1)

def prime_factors(n):
    n = abs(n); out = {}; p = 2
    while p * p <= n:
        while n % p == 0:
            out[p] = out.get(p, 0) + 1; n //= p
        p += 1 if p == 2 else 2
    if n > 1:
        out[n] = out.get(n, 0) + 1
    return out

def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** 0.5) + 1):
        if sieve[i]:
            sieve[i*i::i] = b"\x00" * len(sieve[i*i::i])
    return [i for i in range(n + 1) if sieve[i]]

# cyclotomic polynomials by exact integer polynomial division:
# x^n - 1 = prod_{d|n} Phi_d, coefficients low-to-high.
def poly_div_exact(a, b):
    a = a[:]; q = [0] * (len(a) - len(b) + 1)
    for i in range(len(a) - len(b), -1, -1):
        c = a[i + len(b) - 1] // b[-1]
        assert a[i + len(b) - 1] == c * b[-1]
        q[i] = c
        for j in range(len(b)):
            a[i + j] -= c * b[j]
    assert all(v == 0 for v in a)
    return q

_PHI = {1: [-1, 1]}
def cyclo(n):
    if n not in _PHI:
        num = [-1] + [0] * (n - 1) + [1]
        for d in divisors(n):
            if d < n:
                num = poly_div_exact(num, cyclo(d))
        _PHI[n] = num
    return _PHI[n]

def phi_val(d, y):
    return sum(c * y ** i for i, c in enumerate(cyclo(d)))

def order_mod(a, m):
    """Multiplicative order of a mod m (gcd(a,m)=1), else None."""
    if gcd(a, m) != 1:
        return None
    e, v = 1, a % m
    while v != 1:
        v = v * a % m; e += 1
        assert e <= 10000
    return e

def lcm(a, b):
    return a * b // gcd(a, b)

# ---------- K1: Galois orbit bookkeeping ----------

def orbit_bookkeeping(t):
    n = 2 * t
    N = lcm(n, 6)
    print(f"\n== t={t}: 2t={n}, L=Q(zeta_{N}), phi(2t)={phi(n)}, phi(N)={phi(N)}")
    ds = [d for d in divisors(n) if d > 1]
    print("   d | 2t, d>1:", [(d, phi(d)) for d in ds],
          " sum phi =", sum(phi(d) for d in ds), "= 2t-1:", 2 * t - 1)
    assert sum(phi(d) for d in ds) == 2 * t - 1
    # full Gal(Q(zeta_{2t})/Q) orbits on factor indices k=1..2t-1
    units = [a for a in range(1, n) if gcd(a, n) == 1]
    seen, orbits = set(), []
    for k in range(1, n):
        if k in seen:
            continue
        orb = sorted({(a * k) % n for a in units})
        orbits.append(orb); seen.update(orb)
    print("   Gal-orbits on {y-zeta^k}: sizes", [len(o) for o in orbits],
          "(= phi(d) for d=2t/gcd(k,2t))")
    for o in orbits:
        d = n // gcd(o[0], n)
        assert len(o) == phi(d)
    # lift c of sqrt(-3)->-sqrt(-3) fixing zeta_{2t}: a=1 mod 2t, a=2 mod 3
    cands = [a for a in range(N) if a % n == 1 % n and a % 3 == 2 and gcd(a, N) == 1]
    if 3 % 1 == 0 and n % 3 != 0:
        assert len(cands) == 1, cands
        c = cands[0]
        # c fixes every factor index k, flips sqrt(-3), c^2 = 1
        assert all((c * k) % n == k for k in range(n))
        assert (c * c) % N == 1 and c % 3 == 2
        print(f"   c (fix zeta_{n}, flip sqrt(-3)): a={c} mod {N}; "
              f"c-orbits on factors all size 1 -> pairing P<->cP WITHIN "
              f"each factor, e_P=e_cP automatic; e_P even iff cP=P.")
    else:
        assert cands == [], cands
        print(f"   no c fixing zeta_{n} and flipping sqrt(-3) "
              f"(3 | 2t, sqrt(-3) in Q(zeta_{n})); conjugation lift "
              f"a=-1 mod {N} pairs k<->-k, i.e. conjugate factors: automatic.")
    # alternative lift a=-1 always flips sqrt(-3) and pairs k<->-k:
    # pairing is lift-dependent bookkeeping, invariant content is the norm.
    pairs = sorted({tuple(sorted((k, (-k) % n))) for k in range(1, n)})
    print(f"   lift a=-1 mod {N}: factor pairs k<->-k: {len(pairs)} pairs, "
          f"sizes {sorted({len(p) for p in pairs})}")
    return ds, N

# ---------- K2: inert equivalence, per level d ----------

def inert_equivalence(d, primes, flip=False):
    """For p not | lcm(d,6): c_d in <p mod lcm(d,6)>  iff
    p = 2 mod 3 and ord_d(p) odd.  c_d: a=1 mod d, a=2 mod 3
    (exists iff 3 not | d).  flip=True is the mutation control."""
    if d % 3 == 0:
        return None  # sqrt(-3) in Q(zeta_d); no such c_d, see K3
    N = lcm(d, 6)
    c = [a for a in range(N) if a % d == 1 % d and a % 3 == 2 and gcd(a, N) == 1]
    assert len(c) == 1
    c = c[0]
    bad = 0
    for p in primes:
        if N % p == 0 or p == 3:
            continue
        # is c a power of Frobenius p mod N?
        in_decomp = any(pow(p, e, N) == c for e in range(1, 200))
        want_mod3 = 1 if flip else 2
        pred = (p % 3 == want_mod3) and (order_mod(p, d) % 2 == 1)
        if in_decomp != pred:
            bad += 1
    return bad

# ---------- K3: congruence classes of primitive primes ----------

def primitive_classes(d, primes):
    """Smallest primes p = 1 mod d in each class mod 3 (p not | d)."""
    out = {}
    for p in primes:
        if p > 3 and p % d == 1 % d and d % p != 0:
            out.setdefault(p % 3, p)
        if len(out) == 2:
            break
    return out

# ---------- gcd tables + synthetic prime divisors ----------

def gcd_and_factor_table(t, ds, ys):
    print(f"   gcd table / small prime divisors, t={t}:")
    inert_odd_examples = []
    split_odd_examples = []
    for y in ys:
        vals = {d: phi_val(d, y) for d in ds}
        # R_{2t}(y) factorisation sanity
        prod = 1
        for v in vals.values():
            prod *= v
        assert prod == (y ** (2 * t) - 1) // (y - 1)
        gcds = {}
        for i, m in enumerate(ds):
            for nn in ds[i + 1:]:
                g = gcd(vals[m], vals[nn])
                if g > 1:
                    gcds[(m, nn)] = g
        print(f"     y={y}: pairwise gcds>1: {gcds if gcds else 'none'}")
        # any prime dividing two distinct Phi factors must divide 2t
        # (checked on these rows; standard order argument in header K2)
        for g in gcds.values():
            for p in prime_factors(g):
                assert (2 * t) % p == 0, (t, y, g, p)
        # small prime divisors of each Phi_d(y): congruence + parity
        for d in ds:
            v = vals[d]
            for p in primes_upto(20000):
                if p * p > abs(v):
                    break
                if v % p == 0:
                    e, w = 0, v
                    while w % p == 0:
                        w //= p; e += 1
                    if d % p != 0:
                        # p | Phi_d(y), p not | d  =>  ord_p(y)=d, p=1 mod d
                        assert order_mod(y, p) == d, (t, y, d, p)
                        assert p % d == 1 % d, (t, y, d, p)
                        if p % 3 == 2 and e % 2 == 1:
                            inert_odd_examples.append((y, d, p, e))
                        if p % 3 == 1 and e % 2 == 1:
                            split_odd_examples.append((y, d, p, e))
    print(f"     synthetic inert p=2 mod3, odd exponent in some Phi_d(y) "
          f"(p not | d): {inert_odd_examples[:6]}")
    print(f"     synthetic split p=1 mod3, odd exponent in some Phi_d(y) "
          f"(p not | d): {split_odd_examples[:6]}")
    print("     (synthetic y are not solutions: odd inert exponent is "
          "exactly what the Phi-sieve/norm condition excludes; odd split "
          "exponent shows no square-forcing is available to exclude.)")
    return inert_odd_examples, split_odd_examples

def main():
    primes = primes_upto(100000)
    branch = {17: [12, 24, 36, 48], 18: [12, 24, 36, 48], 19: [20, 56, 92]}
    verdicts = {}
    for t in (17, 18, 19):
        ds, N = orbit_bookkeeping(t)
        # K2 equivalence at each level d with 3 not | d, + mutation
        for d in ds:
            bad = inert_equivalence(d, primes_upto(5000))
            if bad is None:
                print(f"   d={d}: 3|d, primitive p=1 mod {d} => p=1 mod 3, "
                      f"inert parity vacuous (phi(d)={phi(d)})")
            else:
                assert bad == 0, (t, d, bad)
                bad_mut = inert_equivalence(d, primes_upto(5000), flip=True)
                assert bad_mut > 0, (t, d, "mutation not detected")
                print(f"   d={d}: inert equiv. c_d in <Frob_p> iff "
                      f"p=2 mod3 & ord_d(p) odd: PASS on primes<5000; "
                      f"mutation (p=1 mod3) fails {bad_mut} times: detected")
        # K3 primitive congruence classes
        for d in ds:
            cls = primitive_classes(d, primes)
            if d % 3 == 0:
                assert set(cls) <= {1}, (d, cls)
                print(f"   d={d}: primes 1 mod d mod-3 classes {cls} "
                      f"(only 1: forced, vacuous)")
            else:
                assert set(cls) == {1, 2}, (d, cls)
                print(f"   d={d}: primes 1 mod d in both mod-3 classes, "
                      f"e.g. {cls} (not forced inert)")
        inert_odd, split_odd = gcd_and_factor_table(t, ds, branch[t])
        verdicts[t] = (inert_odd, split_odd)
        # K4 sizes
        print(f"   K4: top phi(d)={max(phi(d) for d in ds)}, phi(N)={phi(N)}"
              f" -- 'phi<=12' premise {'holds' if phi(N) <= 12 else 'FAILS'}"
              f" at top level; Cl(Q(zeta_d))=1 tabulated (not computed) "
              f"but no square-forcing for it to act on, no map to Cl(K_t).")

    print("""
VERDICT: K1-K4 all fire.  Orbit bookkeeping yields only (i) automatic
pairing e_P = e_{cP} within a factor (3 not | 2t) or between conjugate
factors (t=18), with e_P even exactly in the inert case cP = P; and
(ii) per-factor inert parity v_p(Phi_d(y)) even for p = 2 mod 3,
p not | 2t -- which is verbatim the Eisenstein-norm / Phi-sieve
condition already counted (t08/t09/t15 weak form), since for
p | Phi_d(y), p not | d, ord_p(y)=d forces f_d=1 and inertness at
level d is p = 2 mod 3.  At t=18 the large-phi factors have 3 | d, so
even that condition is vacuous there; at t=17,19 primitive primes
p = 1 mod d occur in both mod-3 classes, so no forced contradiction.
Known cyclotomic class groups therefore bound nothing here: the factor
ideal is not forced to be a square up to a class representative
(split primes p = 1 mod 3 carry arbitrary exponent, consistent with
v_P(theta)=e_P, v_{cP}(theta)=0 by coprimality of theta, theta'), and
there is no transfer from Cl(Q(zeta_d)) to delta_class of K_t.
Cyclotomic base change, at the level of exponent-parity/orbit
bookkeeping, is a repackaging of the norm condition, not a new lever
on t17/t18/C19.  (A genuine S-unit/unit-equation attack in L is t09's
leak-audited route, not this bookkeeping; nothing here pays delta.)""")
    delta_paid, closes = 0, 0
    assert delta_paid == 0 and closes == 0
    print(f"RESULT delta_paid={delta_paid} closes={closes}")
    print("Friction footer: friction -- the conjugation lift c is not "
          "canonical (a=1 mod 2t vs a=-1 give different pairings, and at "
          "t=18 the first does not exist); rule applied: name every "
          "conjugation by its residue a mod lcm(2t,6) and check existence "
          "before pairing primes.  Second friction: top-level residue "
          "degree ord_{2t}(p) can be even while per-factor f_d=1, so "
          "inertness must be checked at level d, not level 2t.")

if __name__ == "__main__":
    main()
