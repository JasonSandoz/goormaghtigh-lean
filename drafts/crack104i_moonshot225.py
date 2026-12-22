#!/usr/bin/env python3
"""Moonshot 225 exact test: Mazur formal immersion / Eisenstein quotient.

Operating point: t=12, Branch A (y = 0 mod 6),
  C12: X^2 = f12(y) = 1 + 4y + ... + 4y^23   (X = 2x+1)
Prime p=5. All arithmetic exact (integers / F5 polynomial gcd).
"""
from fractions import Fraction

t, p = 12, 5
# f_t coefficients, low to high: 1, then 4 repeated 2t-1 times
coeff = [1] + [4] * (2 * t - 1)
assert len(coeff) == 24 and coeff[-1] == 4  # degree 23 = 2t-1

def feval(y):
    return sum(c * y**i for i, c in enumerate(coeff))

# 1. Rational points and smoothness at P0=(0,1)
assert feval(0) == 1 and feval(-1) == -3
fprime0 = coeff[1]
assert fprime0 == 4
print(f"f12(0)={feval(0)} f12'(0)={fprime0} genus={(23-1)//2}")

# 2. Separability mod 5 via exact polynomial gcd over F5
def trim(a):
    a = [c % p for c in a]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def pmod(a, b):
    a = trim(a[:]); b = trim(b)
    inv_lead = pow(b[-1], -1, p)
    while len(a) >= len(b) and a != [0]:
        k = len(a) - len(b)
        factor = a[-1] * inv_lead % p
        for i in range(len(b)):
            a[k + i] = (a[k + i] - factor * b[i]) % p
        a = trim(a)
    return a

def pgcd(a, b):
    while trim(b) != [0]:
        a, b = b, pmod(a, b)
    return trim(a)

f_mod = [c % p for c in coeff]
df_mod = [(i * coeff[i]) % p for i in range(1, len(coeff))]
g = pgcd(f_mod, df_mod)
print(f"gcd(f12,f12') mod5 = {g}  (separable, good reduction at 5)")
assert g == [1]

# 3. C12(F5) points: finite y in F5 plus one point at infinity (odd degree)
pts = []
for y in range(p):
    v = feval(y) % p
    for X in range(p):
        if X * X % p == v:
            pts.append((y, X))
print(f"C12(F5) finite points={pts} plus infinity, total={len(pts)+1}")
assert pts == [(0, 1), (0, 4)]

# Branch A y=0 mod6 + finite F5 point forces y=0 mod5, i.e. y=0 mod30,
# and X = +/-1 mod5: exactly two residue disks (P0, P0') to kill.
classes = [y for y in range(30) if y % 6 == 0 and y % 5 == 0]
print(f"y mod30 classes surviving branch+F5 screen: {classes}")
assert classes == [0]

# 4. Abel-Jacobi differential at P0: omega_i = y^i dy/(2X), i=0..10
#    evaluation at (0,1): omega_0 = 1/2, omega_i>0 = 0  -> rank 1, injective.
evals = [Fraction(0**i, 2) if i > 0 else Fraction(1, 2) for i in range(11)]
print(f"differential evals at P0: {[str(e) for e in evals]} rank=1")
assert evals[0] == Fraction(1, 2) and all(e == 0 for e in evals[1:])

# 5. Counterexample to "formal immersion alone => uniqueness in disk":
#    E: Y^2 = x^3 - 2, identity map E->E is a formal immersion at (3,5)
#    mod5 (differential is the identity; point (3,0) mod5 is smooth since
#    d/dx (x^3-2) = 3x^2 = 27 = 2 mod5 != 0), yet (3,5) and (3,-5) are
#    two distinct rational points in the SAME residue disk mod5.
assert 3**3 - 2 == 25 == 5**2 == (-5)**2
assert (3 % 5, 5 % 5) == (3 % 5, -5 % 5) == (3, 0)
assert (3 * 3**2) % 5 == 2
print("E: Y^2=x^3-2 points (3,5),(3,-5) same F5 disk (3,0), "
      "identity formal immersion, rank(E)>0 (point of infinite order: "
      "Nagell-Lutz: 25 does not divide disc)")

# Nagell-Lutz check: if (3,5) torsion then 5=0 or 25 | disc(E), disc=-16*27*(-2)^2
disc = -16 * 27 * (-2) ** 2
assert disc == -1728 and disc % 25 != 0
print(f"disc(E)={disc}, 25 does not divide disc -> (3,5) infinite order")

print("RESULT moonshot225 formal_immersion_eisenstein novel=1 "
      "C12_F5_pts=3 disks_to_kill=2 FI_identity=1 rank0_quotient_supplied=0 "
      "counterexample_E_same_disk_pts=2 verdict=KILLED closes=0 EXIT:0")
