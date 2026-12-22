#!/usr/bin/env python3
"""Moonshot238: Hasse-Weil / Stepanov-Bombieri aux-polynomial vs C19.

C19: X^2 = f(y) = 4*R_38(y)-3 = 1 + 4y + ... + 4y^37, deg 37.
Spectral height M19 = 35.45 (log y), QR sieve bench Lean failed.
Question: can finite-field point counting (Hasse-Weil, whose classical
proof is Stepanov's auxiliary polynomial) or a Bombieri-Pila/Stepanov
auxiliary polynomial over Q cut M19 or the sweep cost?

Exact counts only. No Lean, no git.
"""
import math
from fractions import Fraction

# ---------- f, separability, genus ----------
# coeffs low->high
F = [1] + [4] * 37
assert len(F) == 38 and F[-1] == 4

def polymod(a, p):
    a = [c % p for c in a]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def poly_gcd_deg(a, b, p):
    a, b = polymod(a, p), polymod(b, p)
    while not (len(b) == 1 and b[0] == 0):
        # a mod b
        r = a[:]
        inv_lead = pow(b[-1], -1, p)
        while len(r) >= len(b) and not (len(r) == 1 and r[0] == 0):
            k = len(r) - len(b)
            c = r[-1] * inv_lead % p
            for i in range(len(b)):
                r[k + i] = (r[k + i] - c * b[i]) % p
            r = polymod(r, p)
            if len(r) < len(b):
                break
        a, b = b, r
    return len(a) - 1

Fp = [i * F[i] for i in range(1, len(F))]  # f'
for p in (101, 1009):
    d = poly_gcd_deg(F, Fp, p)
    print(f"gcd(f,f') deg mod {p} = {d}")
    assert d == 0, "f not separable"
# separable deg-37 hyperelliptic => genus g = (37-1)/2 = 18, one pt at inf
g = 18
print(f"deg f = 37, separable, genus g = {g}, 2g = {2*g}")
print(f"known point: y=0, f(0)={F[0]}, X=+-1 ; f(1)={sum(F)}")

# ---------- exact surv(p), #C(F_p), Hasse-Weil bound ----------
def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if sieve[i]:
            sieve[i*i::i] = b"\x00" * len(sieve[i*i::i])
    return [i for i in range(n + 1) if sieve[i]]

def f_mod(y, p):
    if y == 1:
        return 149 % p
    return (4 * (pow(y, 38, p) - 1) * pow(y - 1, -1, p) - 3) % p

rows = []
for p in primes_upto(5000):
    if p == 2:
        continue
    squares = {(x * x) % p for x in range(p)}
    surv = z = S = 0
    for y in range(p):
        v = f_mod(y, p)
        if v == 0:
            surv += 1; z += 1
        elif v in squares:
            surv += 1; S += 1
        else:
            S -= 1
    # identities: surv=(p+z+S)/2, #C(F_p)=p+1+S (incl. point at infinity)
    assert 2 * surv == p + z + S
    npts = p + 1 + S
    # Hasse-Weil: |S| <= 2g sqrt(p) (good reduction; check anyway)
    hw_ok = abs(S) <= 2 * g * math.sqrt(p) + 1e-9
    # generous HW surv bound using EXACT z; honest bound using z<=37
    hw_surv_exactz = (p + z + 2 * g * math.sqrt(p)) / 2
    hw_surv_z37 = (p + 37 + 2 * g * math.sqrt(p)) / 2
    rows.append(dict(p=p, surv=surv, z=z, S=S, npts=npts, hw_ok=hw_ok,
                     hw=hw_surv_exactz, hw37=hw_surv_z37))

bad = [r for r in rows if not r["hw_ok"]]
print(f"\nodd primes p<=5000: {len(rows)}; HW |S|<=36sqrt(p) violations: "
      f"{len(bad)} (bad-reduction primes, if any: {[r['p'] for r in bad]})")
print(f"min #C(F_p) = {min(r['npts'] for r in rows)} "
      f"(p={min(rows, key=lambda r: r['npts'])['p']}); "
      f"max z = {max(r['z'] for r in rows)}")

for label, sel in [("sieve range p<=293", [r for r in rows if r["p"] <= 293]),
                   ("1297<=p<=5000", [r for r in rows if r["p"] >= 1297])]:
    trivial = sum(1 for r in sel if r["hw"] >= r["p"])
    ratios = [r["surv"] / r["p"] for r in sel]
    hwratios = [r["hw"] / r["p"] for r in sel]
    print(f"{label}: n={len(sel)} HW-bound trivial (>=p) at {trivial}/{len(sel)}; "
          f"exact surv/p min={min(ratios):.4f} mean={sum(ratios)/len(ratios):.4f} "
          f"max={max(ratios):.4f}; HW bound/p min={min(hwratios):.4f} "
          f"mean={sum(hwratios)/len(hwratios):.4f}")
    # HW bound never beats exact count (it bounds the same quantity)
    assert all(r["hw"] >= r["surv"] - 1e-9 for r in sel if r["hw_ok"])

# threshold where HW bound first nontrivial: (p+37+36sqrt p)/2 < p
thr = min(p for p in range(3, 100000) if (p + 37 + 36 * math.sqrt(p)) / 2 < p)
print(f"HW surv bound (z<=37) first < p at p > {thr-1} (36^2={36**2}); "
      f"bound/p >= 1/2 always, -> 1/2 from above")
for target in (0.9, 0.75, 0.6, 0.55):
    t = min(p for p in range(3, 10**7)
            if (p + 37 + 36 * math.sqrt(p)) / (2 * p) < target)
    print(f"  HW bound/p < {target} requires p > {t-1}")

best = min(rows, key=lambda r: r["surv"] / r["p"])
print(f"best exact prime p<=5000: p={best['p']} surv={best['surv']} "
      f"ratio={best['surv']/best['p']:.4f} z={best['z']} S={best['S']}; "
      f"its HW bound ratio={best['hw']/best['p']:.4f}")
small = sorted([r for r in rows if r["p"] <= 293],
               key=lambda r: r["surv"] / r["p"])[:8]
print("best exact p<=293:", [(r["p"], r["surv"], round(r["surv"]/r["p"], 4))
                             for r in small])
prod = Fraction(1)
for r in rows:
    if r["p"] <= 293 and r["p"] != 149:
        prod *= Fraction(r["surv"], r["p"])
print(f"prod_{{p<=293,p!=149}} surv/p = {float(prod):.4e} (exact Fraction, "
      f"num/den digits {len(str(prod.numerator))}/{len(str(prod.denominator))})")

# ---------- Stepanov auxiliary polynomial over Q: parameter count ----------
# Aux function A(y)+X*B(y), deg A,B <= D: 2D+2 coefficients.
# Vanish to order m at N rational points: mN linear conditions.
# Existence needs 2D+2 > mN. Norm A^2 - f B^2: deg <= 2D+37, root of
# multiplicity >= m at each y_i (conjugate factor generically nonzero),
# contradiction needs mN > 2D+37. Incompatible for every D,m,N:
feasible = [(D, m, N) for D in range(0, 500) for m in range(1, 51)
            for N in range(1, 201) if 2 * D + 2 > m * N and m * N > 2 * D + 37]
print(f"\nStepanov/Q: (D,m,N) with 2D+2>mN and mN>2D+37 in "
      f"D<500,m<=50,N<=200: {len(feasible)} (algebra: mN<2D+2<2D+37<mN, impossible)")
assert not feasible
print("genus/degree term 37 is exactly the gap; multiplicity m scales both sides")

# ---------- Bombieri-Pila scaling at M19 ----------
M = 35.45
Y = math.exp(M)
print(f"\nM19={M}, Y=e^M={Y:.4e}, Xmax~Y^(37/2)=e^{M*37/2:.2f}")
print(f"BP square-box: Npts <= c(d,eps)*Nbox^(1/37+eps), "
      f"Nbox^(1/37)=e^{M/2:.3f}={math.exp(M/2):.4e} (before constant c)")
for name, expo in [("1/37", 1/37), ("1/19 (optimistic anisotropic)", 1/19),
                   ("2/38", 2/38)]:
    print(f"  even Npts<=Y^({name}) = e^{M*expo:.3f} = {math.exp(M*expo):.3f} "
          f"(constant=1, eps=0: still >1, excludes nothing; known pt exists)")
print(f"  excluding a 2nd point needs bound<2: exponent < ln2/M = "
      f"{math.log(2)/M:.5f} = 1/{M/math.log(2):.1f}, below 1/deg=1/37={1/37:.5f}")

# ---------- sweep-cost accounting ----------
print(f"\nsweep blocks ~ rho_W*e^M/2^20 fixed by (M, wheel); a mask prime "
      f"adds one land/block, removes 0 blocks. HW changes neither factor;")
print(f"exact surv(p) (already audited) is the optimal per-prime input and "
      f"HW bound/p>=1/2 > best exact ratios above.")
print("\nVERDICT: KILLED")
