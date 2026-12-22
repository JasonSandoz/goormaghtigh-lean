#!/usr/bin/env python3
"""swarm112 C19 R1 T0: B<=100 controls + timing calibration ONLY.

Per drafts/swarm112_c19_R1_ideal.md T0 (B_max=100, H=8, controls+timing).
No sweep verdict, no T1 dispatch claim. Ceilings: GRH=1, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0.

Environment fact: no gp/PARI and no Sage on this host, so the ideal
sheet's bnfisprincipal timing gate CANNOT be measured here; this script
measures everything exact-Python-measurable at B<=100 and labels the
bnf gate undischarged. Controls executed:
 (ii) D0/D14/crack20 B-values from exact resultants (B=|Res| m even,
      B=2|Res| m odd);
 (i)  planted recovery: r = D14 shape element, beta = a19 (B=2) and
      beta = a19*a1 (unit twist), alpha_plant = r/beta^2 exact in K,
      pipeline shape test + u recovery + v^2=f (mod u) must pass;
 (iii) B=1 alpha exclusion is NOT re-run (K1a landed plateau>=17 bits);
      no sieve code exists yet, so (iii) is by-reference only.
Plus: prime-ideal norms <=100 by factoring gpoly mod p (odd p exact by
Dedekind, index=2^18; p=2 flagged separately), composite-ideal count
N(a)<=100 by DFS over exponent vectors, ambient-generator norms,
and timing of exact mul / norm-resultant / mod-p factorisation.
"""
import json, math, os, time
from fractions import Fraction
import sympy as sp

HERE = os.path.dirname(os.path.abspath(__file__))
N = 37
y, z = sp.symbols("y z")
f = 1 + 4 * sum(y**i for i in range(1, 38))
gpoly = z**37 + 4 * sum(z**i for i in range(37))

def res_int(a, b, var):
    return int(sp.resultant(sp.Poly(a, var), sp.Poly(b, var), var))

# --- exact K arithmetic (scaled-integer, R1 pattern) ---
def norm_el(a, k):
    while k > 0 and all(x % 2 == 0 for x in a):
        a = [x // 2 for x in a]; k -= 1
    return a, k

def to_scaled(fr):
    k = max(v.denominator.bit_length() - 1 for v in fr)
    assert all(v.denominator == (1 << (v.denominator.bit_length() - 1)) for v in fr)
    return norm_el([int(v * (1 << k)) for v in fr], k)

def mul(A, B):
    a, ka = A; b, kb = B
    p = [0] * (2 * N - 1)
    for i, x in enumerate(a):
        if x:
            for j, yy in enumerate(b):
                if yy: p[i + j] += x * yy
    for kk in range(2 * N - 2, N - 1, -1):
        c = p[kk]
        if c:
            for i in range(N): p[kk - N + i] -= 4 * c
    return norm_el(p[:N], ka + kb)

def _trim(a):
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a

def _divmod(a, b):
    a = a[:]; q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and any(a):
        c = a[-1] / b[-1]; kk = len(a) - len(b); q[kk] = c
        for j in range(len(b)): a[kk + j] -= c * b[j]
        _trim(a)
    return _trim(q), _trim(a)

def inverse(fr):
    g = [Fraction(4)] * N + [Fraction(1)]
    r0, r1 = g, _trim(fr[:]); s0, s1 = [Fraction(0)], [Fraction(1)]
    while any(r1) and len(r1) > 1:
        q, r = _divmod(r0, r1)
        qs = [Fraction(0)] * (len(q) + len(s1) - 1)
        for i, x in enumerate(q):
            for j, yy in enumerate(s1): qs[i + j] += x * yy
        s = [Fraction(0)] * max(len(s0), len(qs))
        for i, x in enumerate(s0): s[i] += x
        for i, x in enumerate(qs): s[i] -= x
        r0, r1 = r1, r; s0, s1 = s1, _trim(s)
    assert len(r1) == 1 and r1[0] != 0
    return [x / r1[0] for x in s1] + [Fraction(0)] * (N - len(s1))

def elem_norm(A):
    """N(A) exact: Res(gpoly, A_num)/2^(37k), gpoly monic."""
    a, k = A
    poly = sum(int(c) * z**i for i, c in enumerate(a))
    r = res_int(gpoly, poly, z)
    den = 1 << (37 * k)
    assert r % den == 0
    return r // den

def shape_test(coeffs):
    """coeffs z^0..z^36 of integral r. Returns (ok, m, u_coeffs)."""
    if any(coeffs[20:]): return False, None, None
    deg = max((i for i, c in enumerate(coeffs) if c), default=-1)
    if deg <= 18 and deg % 2 == 0 and coeffs[0] == 1 and coeffs[deg] == 1:
        m = deg; u = [coeffs[m - i] for i in range(m + 1)]  # rev
        return True, m, u
    if deg <= 19 and deg % 2 == 1 and coeffs[0] == 0 and coeffs[1] == -1 and coeffs[deg] == 1:
        m = deg - 1; u = [-coeffs[m + 1 - i] for i in range(m + 1)]
        return True, m, u
    return False, None, None

t0 = time.time()
# --- control (ii): norm calibration ---
controls = []
# D0: u=y, m=1, v=1
u, v, m = y, sp.Integer(1), 1
assert sp.rem(sp.Poly(v**2 - f, y), sp.Poly(u, y)).is_zero
R = res_int(u, v, y); B = 2 * abs(R)
controls.append(("D0", m, R, B)); assert B == 2
# D14: u=Phi14, v=1+2y^2+2y^4, m=6
u = y**6 - y**5 + y**4 - y**3 + y**2 - y + 1  # Phi14=Phi7(-y)
v = 1 + 2*y**2 + 2*y**4; m = 6
assert sp.rem(sp.Poly(v**2 - f, y), sp.Poly(u, y)).is_zero, "D14 v^2!=f mod u"
R = res_int(u, v, y); B = abs(R)
controls.append(("D14", m, R, B)); assert B == 29, B
# crack20: u=y^7-y^6-1, m=7, Res(f,u)=Res(u,v)^2
u = y**7 - y**6 - 1; m = 7
Rf = res_int(f, u, y); s = math.isqrt(abs(Rf))
assert s * s == abs(Rf)  # Res(f,u)=-21537^2 sign noted and s == 21537, (Rf, s)
B = 2 * s
controls.append(("crack20", m, s, B)); assert B == 43074
print("control(ii) norm calibration:", controls, "PASS")

# --- ambient generator norms (exact) ---
d = json.load(open(os.path.join(HERE, "c19_selmer_export.json")))
assert (d["kerDim"], d["kerDimUpper"], d["isoUsed"]) == (6, 7, 1)
amb = [[Fraction(int(n), int(q)) for n, q in gg] for gg in d["ambientGeneratorCoeffs"]]
t_amb = time.time(); amb_norms = []
for gg in amb:
    amb_norms.append(elem_norm(to_scaled(gg)))
t_amb = time.time() - t_amb
small = [(i, n) for i, n in enumerate(amb_norms) if abs(n) <= 100]
print(f"ambient norms: 52 gens in {t_amb:.2f}s; |N|<=100: {small}")
print("ambient |N| for a19..a51:", [abs(n) for n in amb_norms[19:]])
assert abs(amb_norms[19]) == 2  # a19 = z^19/2, B=2 prime

# --- control (i): planted recovery ---
r_coeffs = [0] * N
for i, c in enumerate([1, -1, 1, -1, 1, -1, 1]): r_coeffs[i] = c  # rev(Phi14)
ok, m, u_coeffs = shape_test(r_coeffs)
assert ok and m == 6 and u_coeffs == [1, -1, 1, -1, 1, -1, 1]
r_el = (r_coeffs[:], 0)
a19 = to_scaled(amb[19]); a1 = to_scaled(amb[1])
for name, beta in [("beta=a19", a19), ("beta=a19*a1", mul(a19, a1))]:
    Bn = abs(elem_norm(beta)); assert Bn == 2, Bn
    beta2 = mul(beta, beta)
    # alpha_plant = r / beta^2 exact
    inv_b2 = to_scaled(inverse([Fraction(c, 1 << beta2[1]) for c in beta2[0]]))
    alpha_p = mul(r_el, inv_b2)
    rec = mul(alpha_p, beta2)
    assert rec == norm_el(r_coeffs[:], 0), f"{name}: alpha*beta^2 != r"
    ok, m, uc = shape_test(rec[0]); assert ok and m == 6
    uu = sum(c * y**i for i, c in enumerate(uc))
    vv = 1 + 2*y**2 + 2*y**4
    assert sp.rem(sp.Poly(vv**2 - f, y), sp.Poly(uu, y)).is_zero
    print(f"control(i) planted {name}: B={Bn} alpha_plant denom_exp={alpha_p[1]} "
          f"height_bits={max(abs(c).bit_length()-alpha_p[1] for c in alpha_p[0])} "
          f"recovered m={m} u=Phi14 v^2=f mod u PASS")

# --- prime ideals NP<=100 via gpoly mod p (odd p exact; index 2^18) ---
primes = list(sp.primerange(2, 101))
t_fac = time.time(); prime_ideal_norms = []  # (p, f, NP)
for p in primes:
    if p == 2: continue
    fac = sp.factor_list(sp.Poly(gpoly, z, modulus=p))[1]
    for facpoly, e in fac:
        deg = facpoly.degree(); NP = p ** deg
        # e>1 would signal ramification at odd p; record if seen
        if e > 1: print(f"  NOTE p={p} factor deg={deg} multiplicity={e}")
        if NP <= 100: prime_ideal_norms.append((p, deg, NP))
t_fac = time.time() - t_fac
print(f"odd prime ideals NP<=100: count={len(prime_ideal_norms)} "
      f"(factorisation of {len(primes)-1} odd p<=100 in {t_fac:.2f}s)")
print("  norms sorted:", sorted(n for _, _, n in prime_ideal_norms))
print("  p=2: gpoly mod2 = z^37 (index 2^18, Dedekind inapplicable); "
      "a19 norm 2 certifies >=1 prime ideal NP=2; count above 2 flagged, not asserted")

# composite ideals N(a)<=100: DFS over exponent vectors (odd primes only,
# plus variant including one NP=2 prime ideal)
def count_ideals(norms, Bmax=100):
    norms = sorted(norms); cnt = 0
    def dfs(i, cur):
        nonlocal cnt
        if i == len(norms): cnt += 1; return
        v = cur
        while v <= Bmax:
            dfs(i + 1, v); v *= norms[i]
    dfs(0, 1); return cnt

t_dfs = time.time()
n_odd = count_ideals([n for _, _, n in prime_ideal_norms])
n_with2 = count_ideals([n for _, _, n in prime_ideal_norms] + [2])
t_dfs = time.time() - t_dfs
print(f"ideals N(a)<=100: odd-only={n_odd}, incl. one NP=2 prime={n_with2} "
      f"(DFS {t_dfs:.3f}s)")

# --- timing calibration: exact ops ---
def bench(name, fn, reps):
    t = time.time()
    for _ in range(reps): fn()
    dt = (time.time() - t) / reps
    print(f"timing {name}: {dt*1000:.3f} ms/op ({reps} reps)")
    return dt

bench("K mul (dense-ish a1*a2)", lambda: mul(to_scaled(amb[1]), to_scaled(amb[2])), 200)
bench("K norm resultant (a20)", lambda: elem_norm(to_scaled(amb[20])), 20)
bench("shape_test", lambda: shape_test(r_coeffs), 10000)
print(f"timing mod-p factorisation deg37: {t_fac/(len(primes)-1)*1000:.1f} ms/prime avg")
print("timing bnfisprincipal: NOT MEASURED (no gp/PARI/Sage on host) -- "
      "calibration gate UNDISCHARGED; bnfinit ~113s is recorded-elsewhere, not re-measured")
print(f"total wall: {time.time()-t0:.2f}s")
print("RESULT swarm112_c19_R1_T0 controls_ii=PASS_B2_29_43074 control_i=PASS_planted_B2 "
      f"control_iii=by_reference_K1a_not_rerun odd_prime_ideals_NPle100={len(prime_ideal_norms)} "
      f"ideals_Nle100_odd={n_odd}_incl2={n_with2} bnfisprincipal_timing=NOT_MEASURED_no_gp "
      "gate=UNDISCHARGED_T1_not_dispatchable_on_this grh=1 isoUsed=1 kerDimUpper=7 "
      "delta_paid=0 closes=0 EXIT:0")
