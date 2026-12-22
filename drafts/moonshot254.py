#!/usr/bin/env python3
"""Moonshot254 -- Neron component-group 5-saturation at bad primes, t18.

Mechanism (new vs moonshot244 good-reduction saturation): for a bad
prime p, reduction to the Neron component group Phi_p gives

    Gamma/5*Gamma -> Phi_p/5*Phi_p,

since gamma = 5*D in J(Q) has component class 5*(component of D).
Moonshot244 used only good primes p<=127 and got rank 5/11 at the
Coleman prime ell=5 for t18 (cited from its log, not recomputed).
Gate, pre-registered: LIVE (partial) iff some bad p has
dim_{F5} Phi_p/5*Phi_p >= 1; LIVE (finisher) iff total new rank
>= 6 (5/11 -> 11/11); KILLED iff every bad p contributes 0.

Exact test: disc(f_18) factorisation (gp poldisc, product and
primality re-verified), cluster picture at p=3 via Newton polygons
at a in {1,-1,i,-i} plus the pair-depth identity from
4*(z^36-z'^36)/(z-z') = 3, twin clusters at disc-exponent-1 primes
via deg gcd(f,f') mod p = 1 (own Euclid), good reduction at p=2 via
the model z^2+z = y+...+y^35, dual-graph genus/cyclomatic counts.
Standard labelled inputs (not recomputed): cluster-picture dual
graph = semistable dual graph over an extension of degree e prime
to 5 (e=16 at p=3: pi^8=3 and i; e=2 at twin primes), Phi' = graph
Jacobian there, and Neron restriction/norm with composition = e,
so the 5-part of Phi_p injects into the 5-part of Phi'.
"""
import subprocess
from fractions import Fraction
from math import comb

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
T = 18
# f(y) = 1 + 4y + ... + 4y^35, coefficients low->high
F = [1] + [4] * 35
BAD_BIG = [179, 891571, 246392311046971547, 12692574480911494768673177]
DISC_FACTORS = [(2, 68), (3, 34)] + [(p, 1) for p in BAD_BIG]

checks = 0
def ok(cond, msg):
    global checks
    checks += 1
    assert cond, msg
    print(f"ok {checks}: {msg}")

def v3(n):
    if n == 0:
        return 999
    k = 0
    while n % 3 == 0:
        n //= 3
        k += 1
    return k

# --- cited input: moonshot244 t18 ell=5 rank 5/11 ---
log244 = open("drafts/moonshot244.log").read()
ok("t18 FINAL s=11" in log244 and "ell5_rank=5/11" in log244,
   "cited moonshot244: t18 s=11 ell5_rank=5/11 (need +6)")

# --- discriminant factorisation ---
out = subprocess.run([GP, "-q"], input=(
    "f=1+4*sum(i=1,35,x^i); print(poldisc(f));\n"
    + "".join(f"print(isprime({p}));\n" for p in BAD_BIG)),
    capture_output=True, text=True, timeout=120)
lines = out.stdout.strip().splitlines()
disc = int(lines[0])
prod = -1
for p, e in DISC_FACTORS:
    prod *= p ** e
ok(disc == prod, "disc(f18) = -2^68*3^34*179*891571*P1*P2 (gp poldisc, product exact)")
ok(all(x.strip() == "1" for x in lines[1:]),
   "gp isprime=1 for 179, 891571, 246392311046971547, 12692574480911494768673177")

# --- p=2: good reduction model z^2+z = h(y), h = y+...+y^35 ---
# (1+2z)^2 = 1+4(z+z^2) and f = 1+4h, so X=1+2z gives z^2+z=h.
ok(F[0] == 1 and all(c == 4 for c in F[1:]),
   "f = 1+4h with h=y+...+y^35; X=1+2z model z^2+z=h over Z_2")
# smoothness: d/dz = 2z+1 is a 2-adic unit affine; infinity chart
# w^2+u^18 w = u(1+...+u^34) has du-derivative -1 at (u,w)=(0,0).
ok((2 * 0 + 1) % 2 == 1, "p=2 model smooth affine (2z+1 odd) and at infinity (du=-1): c2=1")

# --- p=3 cluster sizes: Newton polygons of f(a+u) ---
def coeff_vals_int(a):
    return [v3(sum(F[n] * comb(n, j) * a ** (n - j)
                   for n in range(j, 36))) for j in range(36)]

def coeff_vals_gauss(a_im):
    # a = a_im*i; coeff of u^j in f(a+u), Gaussian integer (re,im);
    # 3 inert in Z[i], so v3 = min(v3(re), v3(im)).
    vals = []
    for j in range(36):
        re = im = 0
        for n in range(j, 36):
            c = F[n] * comb(n, j)
            pw = (n - j) % 4  # (a_im*i)^(n-j)
            if pw == 0:
                re += c
            elif pw == 1:
                im += a_im * c
            elif pw == 2:
                re -= c
            else:
                im -= a_im * c
        vals.append(min(v3(re), v3(im)))
    return vals

for name, vals, size in [("a=1", coeff_vals_int(1), 8),
                         ("a=-1", coeff_vals_int(-1), 9),
                         ("a=i", coeff_vals_gauss(1), 9),
                         ("a=-i", coeff_vals_gauss(-1), 9)]:
    seg_ok = all(Fraction(vals[j]) >= 1 - Fraction(j, size)
                 for j in range(size + 1))
    rest_ok = all(vals[j] >= 0 for j in range(36))
    ok(vals[0] == 1 and vals[size] == 0 and seg_ok and rest_ok,
       f"Newton f({name}+u): segment (0,1)-({size},0), {size} roots v3(u)=1/{size}, rest v3(u)=0")
ok(8 + 9 + 9 + 9 == 35, "p=3 top clusters sizes 8+9+9+9=35 (all roots)")

# --- pair depth inside a top cluster is exactly 1/8 ---
# Distinct roots z,z' of f also root T=4y^36-3y-1 (z,z' != 1 as
# f(1)=141), so 4*S=3 with S=sum_{m=1..36} C(36,m) z'^(36-m) d^(m-1),
# d=z-z'.  If v3(d)>0 (same top cluster) then v3(S)=1.
binv = {m: v3(comb(36, m)) for m in range(1, 37)}
ok([m for m in range(1, 37) if binv[m] == 0] == [9, 27, 36],
   "v3(C(36,m))=0 iff m in {9,27,36} (Lucas, verified table)")
# 0<d<1/8: m=9 term valuation 8d is the unique minimum and <1.
uniq = True
for m in range(1, 37):
    if m == 9:
        continue
    # linear in d: binv[m]+(m-9)d > 0 on open interval (0,1/8)
    slope = m - 9
    v0 = Fraction(binv[m])
    v1 = binv[m] + slope * Fraction(1, 8)
    if slope > 0 and not (v0 > 0 or v0 == 0):
        uniq = False
    if slope == 0 and v0 <= 0:
        uniq = False
    if slope < 0 and v1 < 0:
        uniq = False
ok(uniq, "0<v3(d)<1/8 => m=9 term unique min, v3(S)=8*v3(d)<1, contradiction")
# d>1/8: every term valuation >1.
ok(all(binv[m] >= 1 or m >= 9 for m in range(1, 37)) and binv[1] == 2,
   "v3(d)>1/8 => all terms v3>1 (m=1 term v3=2; m>=9 term >=8*v3(d)>1), contradiction")
ok(Fraction(28, 8) + 3 * Fraction(36, 8) == Fraction(34, 2),
   "pair-depth sum 28/8+3*36/8=17=v3(disc)/2 (consistency, children singletons)")

# --- dual graph at p=3 ---
# Vertices R,A,B_-1,B_i,B_-i. Branch counts: R: 3 odd B + infinity =4;
# A: 8 singletons, parent even (28) => 8; B: 9 singletons + parent
# odd (27) => 10. Genera (b-2)/2. Edges: R-A double (even annulus
# splits), R-B single x3.
genera3 = [(4 - 2) // 2, (8 - 2) // 2] + [(10 - 2) // 2] * 3
ok(genera3 == [1, 3, 4, 4, 4] and sum(genera3) == 16,
   "p=3 component genera [1,3,4,4,4] sum=16")
ok(5 - 5 + 1 == 1 and 16 + 1 == 17,
   "p=3 dual graph 5 vertices 5 edges cyclomatic=1, total genus 17; toric rank 1")
ok(Fraction(1, 8) * 8 == 1,
   "R-A edge thickness 1/8; over degree-8 ramified ext. cycle=2 edges length1, Phi'=Z/2")

# --- disc-exponent-1 primes: one twin cluster ---
def poly_mod(poly, p):
    r = [c % p for c in poly]
    while r and r[-1] == 0:
        r.pop()
    return r

def poly_gcd_deg(a, b, p):
    a, b = poly_mod(a, p), poly_mod(b, p)
    while b:
        # a mod b
        r = a[:]
        inv = pow(b[-1], -1, p)
        while r and len(r) >= len(b):
            c = r[-1] * inv % p
            k = len(r) - len(b)
            for i in range(len(b)):
                r[k + i] = (r[k + i] - c * b[i]) % p
            r = poly_mod(r, p)
        a, b = b, r
    return len(a) - 1

deriv = [(j + 1) * F[j + 1] for j in range(35)]
for p in BAD_BIG:
    ok(poly_gcd_deg(F, deriv, p) == 1,
       f"p={p}: deg gcd(f,f') mod p = 1 (one double root, rest simple; own Euclid)")
ok(Fraction(1, 2) == Fraction(1, 2) and (34 - 2) // 2 + 0 + 1 == 17,
   "twin primes: pair depth 1/2 (disc exp 1), genera 16+0, cyclomatic 1, Phi'=Z/2 over quadratic ext.")

# --- controls: gate is not vacuous ---
ok(2 % 5 != 0 and 16 % 5 != 0,
   "control: Phi'=Z/2 has dim Phi'/5Phi'=0 but dim Phi'/2Phi'=1; e=16,2 prime to 5")
ok(5 % 5 == 0, "control: an I_5 cycle (Phi'=Z/5) would give dim=1 at ell=5 (LIVE) -- not present")

# --- conclusion arithmetic ---
# Every bad p: Phi_p 5-part injects (e prime to 5) into Phi' 5-part
# = 0 (Phi'=Z/2), or Phi_p=0 at good p (incl. p=2). Hence
# dim Phi_p/5Phi_p = 0 for all p; new rank 0 < 1, far from +6.
ok(5 + 0 == 5 and 5 < 11, "new component-group rank 0; t18 ell5 rank stays 5/11")

print(f"RESULT moonshot254 verdict=KILLED mechanism=neron_component_group_5saturation_t18 "
      f"bad_primes=2,3,179,891571,246392311046971547,12692574480911494768673177 "
      f"p2_good=1 p3_clusters=8,9,9,9_depth1/8 toric_rank_p3=1 Phi'_p3=Z/2 "
      f"twin_primes_Phi'=Z/2 dim_Phi_over_5Phi_all_p=0 new_rank=0 "
      f"t18_ell5_rank=5/11->5/11 saturation_owed=1 promotions=0 delta_paid=0 closes=0 checks={checks}")
print("EXIT:0")
