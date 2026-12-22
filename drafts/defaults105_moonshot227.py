#!/usr/bin/env python3
"""Moonshot227: sextic (order-6) Eisenstein lock (-y/alpha1)_6 = 1, Branch B.

Hypothetical solution x^2+x+1 = R_{2t}(y), Branch B: y = 20 (mod 36),
t = 1 (mod 6) (so t odd, 3 not | t).  alpha = x - omega in Z[omega],
N(alpha) = R_{2t}(y); alpha = lambda * alpha1' with alpha1 = u*alpha1'
primary, u determined by x mod 9 in {1,4,7} (as in moonshot226).

Claim tested: (-y/alpha1)_6 = 1 prime-by-prime, and sextic reciprocity
for (alpha1/y_odd)_6 might eliminate some Branch-B y beyond the cubic
lock of moonshot226.

Kill structure verified here:
 (a) local sextic symbol is 1 on the A=y^t+1 part and (-1)^((p-1)/6)
     on the B=R_t(y) part; B = 1 (mod 12) makes the total symbol 1.
 (b) (alpha1/y_odd)_6 over all bit patterns (x = 0/-1 mod q^e, q|y_odd)
     and x mod 9: its parity (cube = quadratic part) is INVARIANT and
     equals Jacobi(3/y_odd) -- an identity, since sign = Jacobi(M/y_odd),
     M = R_{2t}(y)/3 = 3^{-1} mod y_odd.  Varying x mod 9 steps the
     symbol by even amounts only (the cubic part, moonshot226).
 Hence sextic = cubic (226, vacuous by u-freedom) x quadratic (identity)
 via mu6 ~= mu3 x mu2; at q=2 the sextic symbol does not even exist
 (residue field F4, multiplicative order 3).  No y eliminated.

Stdlib only.  Exact integer arithmetic throughout.
"""
from collections import Counter

def factor(n):
    d = {}
    for p in (2, 3):
        while n % p == 0:
            d[p] = d.get(p, 0) + 1
            n //= p
    p, step = 5, 2
    while p * p <= n:
        while n % p == 0:
            d[p] = d.get(p, 0) + 1
            n //= p
        p, step = p + step, 6 - step
    if n > 1:
        d[n] = d.get(n, 0) + 1
    return d

def jacobi(a, n):
    if n == 1:
        return 1
    a %= n
    r = 1
    while a:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5):
                r = -r
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3:
            r = -r
        a %= n
    return r if n == 1 else 0

# ---------- (a) local symbol on A'=(y^t+1)/3 and B=R_t(y) ----------
local_cases = local_primes = 0
for y in (20, 56, 92, 128, 164, 200, 236, 272):
    t = 7
    A = y**t + 1
    B = (y**t - 1) // (y - 1)              # R_t(y)
    assert A % 3 == 0 and (A // 3) % 3 != 0 and B % 3 == 1
    assert B % 12 == 1, (y, t, B % 12)      # y=8 mod12, t odd: pairs 8+4=0
    # Under the hypothesis every p | M=(A/3)*B divides x^2+x+1, so
    # p = 3 or p = 1 (mod 3); only those p can lie under pi | alpha1
    # and only for them is the sextic symbol defined.  Check the local
    # claims at exactly those primes (other p are excluded by the norm
    # condition, not by sextic reciprocity).  Total symbol = 1 then
    # follows in the proof from B = 1 (mod 12); it is not a numeric
    # identity over the p=1 mod 3 subset alone, so not asserted here.
    for part, is_A in ((A // 3, True), (B, False)):
        for p, e in factor(part).items():
            if p % 3 != 1:
                continue
            s = pow(-y, (p - 1) // 6, p)   # in mu6 subset F_p; here +-1
            assert s in (1, p - 1), (y, t, p, s)  # s^2=1: -y cube mod pi
            if is_A:
                assert s == 1, (y, t, p)    # -y square (y^t=-1) and cube
            else:
                assert s == (1 if p % 12 == 1 else p - 1), (y, t, p)
            local_primes += 1
    local_cases += 1
print(f"local: cases={local_cases} p=1mod3 primes checked={local_primes} "
      "A-part symbol=1, B-part symbol=(-1)^((p-1)/6), B mod12=1 in all")

# ---------- (b) pattern symbol (alpha1/y_odd)_6 ----------
U = {1: (-1, 0), 4: (1, 1), 7: (0, -1)}   # u for x mod 9: -1, -w^2=1+w, -w

def mul(a, b, q):                            # in (Z/q)[w], w^2 = -1-w
    return ((a[0]*b[0] - a[1]*b[1]) % q,
            (a[0]*b[1] + a[1]*b[0] - a[1]*b[1]) % q)

def pw(a, e, q):
    r = (1, 0)
    while e:
        if e & 1:
            r = mul(r, a, q)
        a = mul(a, a, q)
        e >>= 1
    return r

def sextic_prime(alpha, q):
    """Exponent k with (alpha/(q))_6 = zeta6^k, zeta6=-w, q odd, q!=3.
    Split q=1 mod3: product over pi,pi-bar.  Inert q=2 mod3: F_{q^2}."""
    if q % 3 == 2:
        v = pw(alpha, (q*q - 1) // 6, q)
        table = {(1, 0): 0, (0, q-1): 1, (q-1, q-1): 2,
                 (q-1, 0): 3, (0, 1): 4, (1, 1): 5}
        return table[v]
    tot = 0
    for r in range(q):
        if (r*r + r + 1) % q == 0:           # w -> r mod pi
            a = (alpha[0] + alpha[1]*r) % q
            v = pow(a, (q - 1) // 6, q)
            zeta = (-r) % q                  # zeta6 = -w -> -r
            tot = (tot + [pow(zeta, i, q) for i in range(6)].index(v)) % 6
    return tot

def symbol(y, bits, x9):
    tot = 0
    for q, e in factor(y).items():
        if q == 2:
            continue                         # sextic symbol undefined at 2
        x = 0 if bits[q] == 0 else q - 1     # x = 0 or -1 mod q^e
        inv3 = pow(3, -1, q)
        ap = ((2*x + 1) * inv3 % q, (x - 1) * inv3 % q)   # alpha1' mod q
        tot = (tot + e * sextic_prime(mul(U[x9], ap, q), q)) % 6
    return tot

ys = list(range(20, 5001, 36))               # Branch B y <= 5000
parity_ok = full_class = patterns = 0
for y in ys:
    qs = [q for q in factor(y) if q > 2]
    y_odd = y
    while y_odd % 2 == 0:
        y_odd //= 2
    dist = Counter()
    for mask in range(1 << len(qs)):
        bits = {q: (mask >> i) & 1 for i, q in enumerate(qs)}
        vals = [symbol(y, bits, x9) for x9 in (1, 4, 7)]
        # x mod 9 moves only the cubic part: all values same parity
        assert len({v % 2 for v in vals}) == 1, (y, bits, vals)
        dist.update(vals)
        patterns += 3
    parities = {v % 2 for v in dist}
    assert len(parities) == 1, (y, dist)     # parity invariant over bits too
    sign = 1 if parities.pop() == 0 else -1
    assert sign == jacobi(3, y_odd), (y, sign, jacobi(3, y_odd))
    parity_ok += 1
    if len(dist) == 3:
        full_class += 1                      # all 3 values of the parity class
print(f"patterns: y_total={len(ys)} patterns={patterns} "
      f"parity_invariant_and_=_jacobi(3/y_odd): {parity_ok}/{len(ys)} "
      f"full_parity_class_attained={full_class}")

print("RESULT moonshot227 verdict=KILLED_as_crack salvage=none_beyond_226 "
      "mechanism=sextic_eisenstein_lock_(-y/alpha1)_6=1_branchB "
      f"local_cases={local_cases} y_le_5000={len(ys)} patterns={patterns} "
      "parity=Jacobi(3/y_odd)_identity cubic_part=moonshot226 "
      "sextic_at_2=undefined_F4 delta_paid=0 closes=0")
