#!/usr/bin/env python3
"""DELTA ONLY audit: Jacobi t18 sign, Phi exclusion, p=5 disk (external Thm A/B/C).

No git/Lean/heavy CAS. Light exact residue arithmetic + counterexamples.

Findings encoded as asserts:
A. Jacobi identities correct incl. t18 sign flip; C19 is Branch B
   y==20 mod 36 (not Branch A), identity still holds (149==1 mod 4).
   gcd subcase claim q^2 | 4R-3 is FALSE in general (counterexample).
B. Phi exclusion correct and stronger: p==2 mod 3 => p does NOT divide
   x^2+x+1 at all (-3 nonsquare), so every root of every Phi_d mod p
   is forbidden. Root counts 37/33/3 verified at smallest primes.
C. p=5 disk: f18(1)=141, points (1,+-1) smooth, y==0,1 mod 5 only.
   Strassmann single-zero claim as stated is UNSOUND: normalisation
   min v5(a_k)=0 does not force v5(c_m)>0 for m>=2 (F=1+z counterexample);
   actual a_k valuations of the annihilating differential are owed.
   No known rational point has y==1, so c0=0 case does not apply either.
Ceiling: audit only, delta_paid=0, closes nothing.
"""
import math
from fractions import Fraction

def jacobi(a, n):
    assert n > 0 and n % 2 == 1
    a %= n; r = 1
    while a:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5): r = -r
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3: r = -r
        a %= n
    return r if n == 1 else 0

def legendre(a, p):
    v = pow(a % p, (p - 1) // 2, p)
    return -1 if v == p - 1 else v

def repunit(y, m): return sum(y**i for i in range(m))

# ---- A. Jacobi ----
# t17: 133==1 mod4 => (133/n)=(n/133) for odd n coprime
for n in range(3, 2000, 2):
    if math.gcd(n, 133) == 1:
        assert jacobi(133, n) == jacobi(n, 133)
# C19 Branch B y==20 mod36, n=y-1==19 mod36; 149==1 mod4
for y in range(20, 20000, 36):
    n = y - 1
    if math.gcd(n, 149) == 1:
        assert jacobi(149, n) == legendre(n, 149)
# t18 Branch A y==0 mod12, n==11 mod12: (3/n)=+1, (47/n)=-(n/47)
cnt = 0
for y in range(12, 50000, 12):
    n = y - 1
    assert n % 12 == 11
    if math.gcd(n, 141) == 1:
        assert jacobi(3, n) == 1
        assert jacobi(47, n) == -legendre(n, 47)
        assert jacobi(141, n) == jacobi(47, n) == -legendre(n, 47)
        cnt += 1
print(f"A jacobi t17_id=1 C19_branchB_id=1 t18_sign_flip=1 checked_t18={cnt}")
# gcd subcase q^2 claim FALSE: t=18,q=47,y=1+47: v47(4R36(y)-3)=?
y = 48
val = 4 * repunit(y, 36) - 3
v = 0
while val % 47 == 0:
    val //= 47; v += 1
print(f"A gcd_subcase t18 q=47 y=48 v47(4R-3)={v} q2_claim={int(v>=2)}")
assert v == 1  # only q^1 forced; q^2 claim false

# ---- B. Phi exclusion ----
def phi_roots(d, p):
    # roots of Phi_d mod p = elements of exact order d in F_p^*
    return [y for y in range(p) if pow(y, d, p) == 1 and
            all(pow(y, d // q, p) != 1 for q in range(2, d + 1)
                if d % q == 0 and all(q % i for i in range(2, q)))]
# p==2 mod3 never divides x^2+x+1
for p in [5, 11, 17, 23, 29, 137, 191]:
    assert p % 3 == 2
    assert all((x * x + x + 1) % p for x in range(p))
# root counts
r19 = set()
for d in (2, 19, 38): r19 |= set(phi_roots(d, 191))
r17 = set()
for d in (2, 17, 34): r17 |= set(phi_roots(d, 137))
r18 = set()
for d in (2, 4): r18 |= set(phi_roots(d, 5))
print(f"B roots C19_p191={len(r19)} t17_p137={len(r17)} t18_p5={sorted(r18)}")
assert len(r19) == 37 and len(r17) == 33 and r18 == {2, 3, 4}
# t18 all Phi_d roots mod5: only y=2,3,4 forbidden, y=0,1 survive
for yy in range(5):
    print(f"B t18 R36({yy})mod5={repunit(yy,36)%5}")
assert [repunit(yy, 36) % 5 == 0 for yy in range(5)] == [0,0,1,1,1]

# ---- C. p=5 disk ----
f1 = 4 * 36 - 3
assert f1 == 141 and f1 % 5 == 1
# smoothness at (1,+-1): d/dX=2X=+-2 !=0 mod5
assert all((2 * X) % 5 for X in (1, -1))
# Strassmann claim unsound: F(z)=1+z, a0=1 (v=0), c0=1,c1=1 v=0, zero z=-1 in Z5
# normalised min v(a_k)=0 holds, v(c_m)>0 fails. Actual a_k owed.
print("C f18(1)=141 smooth=1 known_point_y1=0 strassmann_as_stated=UNSOUND "
      "counterexample=F=1+z ak_valuations_owed=1")
print("RESULT theorem_audit_t17_19 jacobi_t18_sign=correct C19_branch=B "
      "gcd_q2_claim=false phi_exclusion=correct_stronger roots=37,33,3 "
      "p5_disk_points=correct strassmann=unsound_as_stated "
      "closes=0 delta_paid=0 grh=1")
