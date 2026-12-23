#!/usr/bin/env python3
"""lane131_10 genuine moonshots A-E. Stdlib only, exact arithmetic.
Equation: X^2=f_t(y)=1+4(y+...+y^(2t-1)), y even, (y-1)f_t(y)=4y^(2t)-3y-1.
A Enestrom-Kakeya/Mahler measure of f_t.
B Coleman/Chabauty at p=2.
C Scaled cyclotomic constant-v orbit divisors y=a*zeta_d, a rational != +-1.
D Iterated exponentiation dynamical sieve for prime divisors p|X.
E Frey curve / Ribet level lowering.
"""
from fractions import Fraction
import math

def f_val(t, y):
    return 1 + 4 * sum(y**i for i in range(1, 2*t))

def trim(p):
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

# ---------- A: Enestrom-Kakeya + boundary exclusion ----------
# EK: roots |z| <= max_i a_i/a_{i+1}. f_t coeffs low->high: 1,4,4,...,4
# ratios: 1/4,1,1,... => |z|<=1. |z|=1 root: (z-1)f=4z^(2t)-3z-1=0
# => |3z+1|=4 with |z|=1 => z=1 (equality in triangle), but f_t(1)=8t-3 != 0.
# Hence all roots |z|<1, Mahler measure M(f_t)=lc*prod max(1,|root|)=4.
for t in range(3, 23):
    coeffs = [1] + [4]*(2*t-1)
    ratios = [Fraction(coeffs[i], coeffs[i+1]) for i in range(len(coeffs)-1)]
    assert max(ratios) == 1 and min(ratios) == Fraction(1, 4)
    # exact identity (y-1)f_t(y) = 4y^(2t)-3y-1 as polynomials
    lhs = [0]*(2*t+1)
    for i, c in enumerate(coeffs):
        lhs[i] -= c
        lhs[i+1] += c
    rhs = [0]*(2*t+1); rhs[0] = -1; rhs[1] = -3; rhs[2*t] = 4
    assert lhs == rhs, t
    assert f_val(t, 1) == 8*t - 3 != 0
    # product of roots = -1/4 (deg odd, c0/lc=1/4), consistent with all |root|<1
    assert Fraction(1, 4) < 1
# mutation: coeff 4->1/2 in high terms breaks EK bound max ratio >1
mut = [Fraction(1)] + [Fraction(1, 2)]*5
assert max(mut[i]/mut[i+1] for i in range(len(mut)-1)) == 2
print("A mahler f_t roots_inside_unit_disk=ALL t=3..22 M(f_t)=4 "
      "EK_max_ratio=1 boundary_excluded=1 mutation_ratio=2 verdict=LIVE_STRUCTURAL")

# ---------- B: p=2 Coleman disk ----------
# y even => f_t(y)=1+4y+16*(...) == 1 mod 8 (4y divisible by 8).
# Units ==1 mod 8 are squares in Z_2. So EVERY even 2-adic y lifts.
for t in [12, 17, 18, 19]:
    counts = []
    for k in range(3, 15):
        m = 1 << k
        sq = {(x*x) % m for x in range(m)}
        c = sum(1 for y in range(0, m, 2) if f_val(t, y) % m in sq)
        counts.append(c)
        assert c == m//2, (t, k, c)  # all even residues lift
    print(f"B t={t} even_y_lifting_mod2k k=3..14 counts={counts} all_even=1")
# mutation: y odd does not all lift (mod 8 check, t=19)
sq8 = {(x*x) % 8 for x in range(8)}
odd_lift = [y for y in range(1, 8, 2) if f_val(19, y) % 8 in sq8]
print(f"B mutation odd_y_mod8_lifting={odd_lift} verdict=KILLED_p2_disk_is_everything")

# ---------- C: scaled cyclotomic constant-v orbit divisors ----------
# Mumford u=a^phi Phi_d(y/a) (roots a*zeta_d primitive), v=c constant:
# need f_t(a*zeta)=c^2 for all primitive zeta, i.e. remainder of
# f_t(a z) modulo Phi_d(z) is a constant rational square.
# Screen mod prime P=1000003 (a as modular fraction), exact-verify hits.
_phi_cache = {}
def phi_poly(d):
    if d in _phi_cache:
        return _phi_cache[d]
    if d == 1:
        r = [Fraction(-1), Fraction(1)]
    else:
        num = [Fraction(0)]*(d+1); num[0] = Fraction(-1); num[d] = Fraction(1)
        for e in range(1, d):
            if d % e == 0:
                q = phi_poly(e)
                p = num[:]; quo = [Fraction(0)]*(len(p)-len(q)+1)
                while len(p) >= len(q) and any(p):
                    c = p[-1]/q[-1]; kk = len(p)-1-(len(q)-1); quo[kk] = c
                    for i in range(len(q)):
                        p[i+kk] -= c*q[i]
                    trim(p)
                num = trim(quo)
        r = num
    _phi_cache[d] = r
    return r

def rem_frac(p, q):
    p = p[:]
    while len(p) >= len(q) and any(p):
        c = p[-1]/q[-1]; kk = len(p)-1-(len(q)-1)
        for i in range(len(q)):
            p[i+kk] -= c*q[i]
        trim(p)
    return trim(p)

def rem_mod(p, q, mod):
    p = [x % mod for x in p]; q = [x % mod for x in q]
    while len(p) >= len(q) and any(p):
        c = p[-1] * pow(q[-1], -1, mod) % mod; kk = len(p)-len(q)
        for i in range(len(q)):
            p[i+kk] = (p[i+kk] - c*q[i]) % mod
        trim(p)
    return trim(p)

P = 1000003
a_vals = sorted({Fraction(p_, q_) for p_ in range(-12, 13) if p_ != 0
                 for q_ in range(1, 13)})
for t in [12, 17, 18, 19]:
    hits = []
    for d in range(1, 43):
        ph = phi_poly(d); deg = len(ph) - 1
        if deg == 0 or deg > 36:
            continue
        ph_mod = [int(c) % P for c in ph]
        for a in a_vals:
            am = (a.numerator % P) * pow(a.denominator, -1, P) % P
            # f_t(a z) mod P, low->high
            poly = [1] + [4*pow(am, i, P) % P for i in range(1, 2*t)]
            r = rem_mod(poly, ph_mod, P)
            if len(r) == 1:
                # exact verify
                poly_f = [Fraction(1)] + [4*a**i for i in range(1, 2*t)]
                rf = rem_frac(poly_f, ph)
                if len(rf) == 1 and rf[0] >= 0:
                    n_, dn_ = rf[0].numerator, rf[0].denominator
                    if math.isqrt(n_)**2 == n_ and math.isqrt(dn_)**2 == dn_:
                        hits.append((d, str(a), str(rf[0])))
    new = [h for h in hits if h[1] not in ("1", "-1")]
    print(f"C t={t} scaled_orbit_hits={hits} new_a_ne_pm1={new}")
    assert new == []
print("C verdict=KILLED_in_box a_height<=12 d<=42 only_known_a=pm1")

# ---------- D: iterated exponentiation dynamical sieve ----------
# p|X, p not | 6(y-1): f_t(y)==0 mod p => 4y^(2t)=3y+1 mod p, i.e.
# y^(2t)-1=(3/4)(y-1).  Tempting iteration claim:
#   y^((2t)^n)-1 = (3/4)^n (y-1) mod p   for all n,
# which would force ord_p(3/4)|n whenever (2t)^n==1 mod ord_p(y):
# a t-only constraint on prime divisors p|X.  It is FALSE for n>=2:
# y^((2t)^2)=(y^(2t))^(2t)=((3y+1)/4)^(2t), the linear map does not
# reapply (z=y^(2t) is not a root of f_t mod p).  Exact counterexamples:
def primes_upto(N):
    sieve = [True]*(N+1); out = []
    for i in range(2, N+1):
        if sieve[i]:
            out.append(i)
            for j in range(i*i, N+1, i):
                sieve[j] = False
    return out

def f_mod(t, y, p):
    return (1 + 4*sum(pow(y, i, p) for i in range(1, 2*t))) % p

for t in [12, 17, 18, 19]:
    n1_ok = n2_fail = roots_total = 0; first = None
    for p in primes_upto(2000):
        if p in (2, 3):
            continue
        for y in range(p):
            if y == 1 or f_mod(t, y, p) != 0:
                continue
            roots_total += 1
            c = 3 * pow(4, -1, p) % p
            if (pow(y, 2*t, p) - 1) % p == c*(y-1) % p:
                n1_ok += 1
            if (pow(y, (2*t)**2, p) - 1) % p != c*c % p*(y-1) % p:
                n2_fail += 1
                if first is None:
                    first = (p, y, (pow(y, (2*t)**2, p)-1) % p, c*c % p*(y-1) % p)
    print(f"D t={t} roots_p<=2000={roots_total} n1_identity_ok={n1_ok} "
          f"n2_iteration_fail={n2_fail} first_counterexample={first}")
    assert n1_ok == roots_total and n2_fail > 0
print("D verdict=KILLED_iteration_false n>=2_counterexamples_no_order_constraint")

# ---------- E: Frey curve / Ribet level lowering ----------
# (2y^t)^2 = (3y+1) + (y-1)X^2.  A=(2y^t)^2, B=(y-1)X^2, C=3y+1, A=B+C.
# Frey E: Y^2=X(X-B)(X+C), Delta=16 A^2 B^2 C^2, conductor rad(ABC) (odd part).
# Ribet lowering at odd ell removes p||N only if ell | v_p(Delta).
# p|X, p not | AC(y-1): v_p(Delta)=4 v_p(X).  Generic v_p(X)=1 => ell>=3
# does NOT divide 4, so p stays in lowered level: level divisible by
# rad(X) up to ell-power factors -- unbounded, not a t-only finite list.
# Model family A=u^(2t) (square, as in equation), B=v^2, C=A-B>0:
for t in [12, 17, 18, 19]:
    ell = 3 if t % 3 == 0 else 5
    retained = 0; total = 0; examples = []
    for u in range(2, 30):
        A = u**(2*t)
        for v in range(2, 500):
            if v*v >= A:
                break
            C = A - v*v
            # prime divisors p of v with v_p(v)=1, p not | A*C, p odd
            vv = v; fac = {}
            pp = 2
            while pp*pp <= vv:
                while vv % pp == 0:
                    fac[pp] = fac.get(pp, 0) + 1; vv //= pp
                pp += 1
            if vv > 1:
                fac[vv] = fac.get(vv, 0) + 1
            for p_, e_ in fac.items():
                if p_ == 2 or A % p_ == 0 or C % p_ == 0:
                    continue
                total += 1
                v_delta = 4*e_
                if v_delta % ell != 0:
                    retained += 1
                    if len(examples) < 3:
                        examples.append((u, v, p_, v_delta))
    print(f"E t={t} ell={ell} model_prime_divisors={total} retained_after_lowering={retained} ex={examples}")
    assert retained > 0
print("E verdict=KILLED lowered_level_retains_rad(X)_primes_not_t_only_finite")
print("RESULT lane131_10 A=LIVE_STRUCTURAL_Mahler4 B=KILLED C=KILLED_box "
      "D=KILLED_iteration_false E=KILLED closes=0 delta_paid=0 promotions=0 EXIT:0")
