#!/usr/bin/env python3
"""Moonshot255 -- stem-field fake 3-descent bypass of the C19 gap: KILLED.

Gate: C19 span 5/6, gap c5+c6=1 (kerDim=6 GRH-conditional, known span 5).
Mechanism (new): an l=3 analogue of the stem-field (fake) 2-descent that
produced kerDim.  If a well-defined homomorphism
    J19(Q)/3J19(Q) -> K^*/K^*3   (or a nontrivial quotient thereof),
    K = Q(theta), f(theta)=0, f = 1+4y+...+4y^37,
existed via the x-coordinate map phi(D) = prod_P (y_P - theta)^{n_P}
(D = sum n_P P, sum n_P = 0, infinity omitted), then a fake 3-Selmer
group would be computable from Cl(K)[3] + units mod cubes -- the same
GRH-conditional class-group input already in tree -- and dim <= 5 would
bound rank <= 5 (J(Q)[3]=0, checked below), bypassing the missing
generator exactly as moonshot253's parity attempt tried to.
Pre-registered: LIVE iff phi descends to J(Q)/3 with nontrivial target;
KILLED iff phi(principal divisors) already exhausts K^*/K^*3.

Exact test: for every v in Q[y], div(X-v) is principal, its finite zeros
are (alpha, v(alpha)) for alpha ranging over roots of A = f - v^2, pole
only at infinity, so phi(div(X-v)) = prod_alpha (alpha - theta)
= Res_y(A, y-theta)/lc(A) = (-1)^{deg A} A(theta)/lc(A), and
A(theta) = -v(theta)^2 since f(theta)=0.  Hence
    phi(div(X-v)) = v(theta)^2/4   (deg v <= 18, deg A = 37, lc = 4)
                  = v(theta)^2/c^2 (deg v >= 19, deg A = 2 deg v, lc = -c^2)
i.e. a square in K^* times a rational square.  As v ranges over Q[y],
v(theta) ranges over all of K^*, and squaring is an automorphism of
K^*/K^*3 (gcd(2,3)=1: u = (u^2)^2/u^3).  So phi(principal) = K^*/K^*3:
every quotient of K^*/K^*3 on which phi is well-defined is trivial.
The x-coordinate descent is intrinsically 2-primary; a true 3-descent
needs the J[3] splitting field (dim_{F3} J[3] = 36), not the stem field.

Distinctness: moonshot253 = root-number parity at C19, 254 = Neron
component-group 5-saturation at t18.  Grep over drafts/moonshot2*.md,
theories{,2}: 3-descent appears only as Coleman-saturation pricing
(233) and elliptic-twist descent (theories2/t01); no stem-field
fake-3-Selmer test.  Labelled standard inputs: reduction mod 7 is
injective on 3-torsion (7 != 3, good reduction checked in-script);
rank <= dim Sel_3 - dim J(Q)[3] would have been the payoff shape.
"""
import subprocess
from fractions import Fraction

import sympy as sp

y, th = sp.symbols("y th")
f = 1 + 4 * sum(y**i for i in range(1, 38))
fth = f.subs(y, th)
checks = 0


def ok(cond, msg):
    global checks
    checks += 1
    assert cond, msg
    print(f"ok {checks}: {msg}")


# 1. Resultant identity phi(div(X-v)) = v(theta)^2 / d, exact, sample v
#    on both sides of the degree threshold, incl. monomials theta^k.
samples = [sp.Integer(1), y, y**18, y**19, y**36,
           2 * y**20 + 3 * y - 5, y**36 - 2 * y**7 + 1,
           sp.Rational(1, 2) * y**25 - y**3 + 4]
for v in samples:
    A = sp.expand(f - v**2)
    degA, lcA = sp.Poly(A, y).degree(), sp.Poly(A, y).LC()
    res = sp.resultant(A, y - th, y)
    # Res_y(A, y-th) = (-1)^{degA} A(th); phi = Res/lc(A)
    lhs = sp.expand(res / lcA)
    d = 4 if sp.Poly(v, y).degree() <= 18 else sp.Poly(v, y).LC() ** 2
    rhs = sp.expand(v.subs(y, th) ** 2 / d)
    # equality in K: lhs - rhs divisible by f(th) as polynomial in th
    diff = sp.Poly(sp.expand(lhs - rhs), th)
    rem = sp.rem(diff, sp.Poly(fth, th))
    ok(rem.is_zero, f"phi(div(X-({v}))) = v(theta)^2/{d} in K exact")

# 2. The obstruction is already nontrivial for v=1: phi = 1/4, not a cube.
#    N_{K/Q}(1/4) = (1/4)^37, 2-adic exponent -74, not divisible by 3,
#    while the norm of a cube is a cube in Q^*.
ok(-74 % 3 != 0, "phi(div(X-1))=1/4 not in K^*3 (norm exponent -74 mod 3 = 1)")

# 3. Squaring is an automorphism of K^*/K^*3: u = (u^2)^2 / u^3, and
#    u^2 in K^*3 => u = u^4/u^3 in K^*3.  Arithmetic core: 2*2 = 1 mod 3.
ok((2 * 2) % 3 == 1, "squaring automorphism of K^*/K^*3 (2 invertible mod 3)")

# 4. v(theta) exhausts K^*: representatives deg <= 36; monomials alone
#    give phi = theta^{2k}/4 (k<=18) resp. theta^{2k} (19<=k<=36),
#    and 2k mod 3 hits every residue, so even <theta> mod cubes is hit.
ok({(2 * k) % 3 for k in range(37)} == {0, 1, 2},
   "monomial principal divisors hit all of <theta> in K^*/K^*3")

# 5. Payoff shape was real: J19(Q)[3] = 0 via good prime 7.
#    gcd(f,f') mod 7 = 1 (good reduction); #J(F_7) = P_7(1) mod 3 = 2 != 0
#    (PARI hyperellcharpoly), so no rational 3-torsion to subtract.
gp = subprocess.run(
    ["/home/hatch/miniforge3/envs/sage/bin/gp", "-q"],
    input="f=1+4*sum(i=1,37,y^i);\n"
          "print(poldegree(gcd(Mod(f,7),Mod(deriv(f,y),7))));\n"
          "P=hyperellcharpoly(Mod(f,7));\n"
          "print(subst(P,x,1));\nprint(subst(P,x,1)%3);\n",
    capture_output=True, text=True, timeout=300)
lines = gp.stdout.strip().splitlines()
ok(gp.returncode == 0 and lines[0] == "0", "p=7 good reduction for C19")
ok(lines[2] == "2", f"#J19(F_7)={lines[1]} = 2 mod 3, so J19(Q)[3]=0")

print(f"RESULT moonshot255 verdict=KILLED mechanism=stem_field_fake_3descent_C19 "
      f"phi_principal=v(theta)^2_over_rational_square principal_image=all_Kstar_over_Kstar3 "
      f"phi_div_Xminus1=1/4_not_cube JQ3torsion=0 span=5/6->5/6 "
      f"delta_paid=0 closes=0 checks={checks}")
print("EXIT:0")
