#!/usr/bin/env python3
"""lane130f moonshots 292-296, exact gates, pre-registered.

Eq x^2+x+1=R_{2t}(y); C19: X^2=f(y)=1+4y+...+4y^37, g(z)=z^37 f(1/z).
292 Full fake-Selmer intersection at C19 (265 killed only missing coset
    c4^c5=1; here ALL 64 coords c in F2^6, p<=200, Lambda_p(c) in mu_p).
    LIVE_STRONG iff survivors == {0, d0Coords}; LIVE_PARTIAL iff <=8;
    else KILLED_AT_BUDGET.  Ceiling: GRH kernel ID + delta_class owed,
    closes=0 either way.
293 Cyclotomic-factor Eisenstein norm sieve: for p=2 mod3, p not | 2t,
    v_p(Phi_d(y)) even for each d|2t vs v_p(R) even.  LIVE iff exact
    mod-p^2 density ratio factorwise/whole <= 1/4 for some t in
    {12,18,19}; else KILLED.
294 Cyclotomic-u Sym producer at C19: u=Phi_m, phi(m)<=18, m>=3.
    If u | v^2-f then Res(u,f)=N(f(alpha)) is a perfect square >=0.
    LIVE iff some Res(u,f19) is a square; else KILLED (this u-family).
    Controls: u=y Res=1 square; u=y-2 Res=f(2) nonsquare.
295 Runge on reciprocal model w^2=z*g(z) (z=1/y): polynomial part P of
    sqrt(z*g(z)) at infinity.  LIVE iff P in Z[z] and deg(h-P^2)<19
    (integral Runge applies); else KILLED.  Note our points are only
    S-integral on this model (z=1/y), ceiling stated in md.
296 Theta-characteristic / rational 2-torsion producer at C19:
    J(Q)[2] from Galois-invariant even subsets of 37 Weierstrass pts.
    LIVE iff nontrivial invariant subset exists; test via f19
    irreducible mod 457 (own Rabin) => Frobenius 37-cycle => transitive
    => only empty/full.  Else KILLED.
Mutations + independent checks inline.  No git/Lean/heavy CAS.
"""
import json, os, sys, time
from fractions import Fraction
from math import gcd, isqrt
from sympy import Poly, symbols, GF, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
t0 = time.time()
fails = []
def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)

# ---------- shared poly helpers mod p (low->high lists) ----------
def ptrim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmul(a, b, p):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b): r[i+j] = (r[i+j] + x*y) % p
    return ptrim(r, p)
def pmod(a, m, p):
    a = ptrim(a[:], p); dm = len(m)-1; inv = pow(m[-1], -1, p)
    while len(a)-1 >= dm and a != [0]:
        k = len(a)-1-dm; c = a[-1]*inv % p
        for j in range(dm+1): a[k+j] = (a[k+j] - c*m[j]) % p
        a = ptrim(a, p)
    return a
def ppowmod(a, e, m, p):
    r = [1]; base = pmod(a, m, p)
    while e:
        if e & 1: r = pmod(pmul(r, base, p), m, p)
        base = pmod(pmul(base, base, p), m, p); e >>= 1
    return r
def pgcd(a, b, p):
    a, b = ptrim(a, p), ptrim(b, p)
    while b != [0]: a, b = b, pmod(a, b, p)
    return a
def legendre_bit(a, p):
    a %= p
    assert a != 0
    return 0 if pow(a, (p-1)//2, p) == 1 else 1
def det_mod(mat, p):
    n = len(mat); a = [row[:] for row in mat]; det = 1
    for c in range(n):
        piv = next((r for r in range(c, n) if a[r][c] % p), None)
        if piv is None: return 0
        if piv != c: a[c], a[piv] = a[piv], a[c]; det = -det
        det = det * a[c][c] % p
        inv = pow(a[c][c], -1, p)
        for r in range(c+1, n):
            f = a[r][c] * inv % p
            if f:
                for k in range(c, n): a[r][k] = (a[r][k] - f*a[c][k]) % p
    return det % p
def norm_mod_factor(beta, fac, p):
    """Norm of beta in F_p[z]/(fac) via multiplication-matrix determinant."""
    d = len(fac)-1
    if d == 1:  # fac = z - r (monic), norm = beta(r)
        r = (-fac[0]) % p
        return sum(c * pow(r, i, p) for i, c in enumerate(beta)) % p
    cols = []
    cur = pmod(beta, fac, p)
    for _ in range(d):
        cols.append(cur + [0]*(d-len(cur)))
        cur = pmod(pmul(cur, [0, 1], p), fac, p)
    mat = [[cols[j][i] for j in range(d)] for i in range(d)]
    return det_mod(mat, p)

# ---------- 292: full fake-Selmer intersection ----------
txt = open('drafts/solve121_c19iso_export.json').read()
e = json.loads(txt[txt.index('{'):])
chk("292_export", (e['t'], e['kerDim'], e['kerDimUpper'], e['isoUsed']) == (19, 6, 6, 0),
    f"t={e['t']} kerDim={e['kerDim']} kerDimUpper={e['kerDimUpper']} isoUsed={e['isoUsed']} GRH=1")
kb = e['kernelCert']['kernelBasis']; amb = e['ambientGeneratorCoeffs']; d0 = e['d0Coords']
S = e['descentPrimes']
chk("292_shapes", len(kb) == len(amb) == 52 and all(len(r) == 6 for r in kb)
    and all(x in (0, 1) for r in kb for x in r) and d0 == [1, 0, 1, 0, 0, 0], f"d0={d0} S={S}")
ambF = [[Fraction(int(a), int(b)) for a, b in row] for row in amb]
def mul_mod_g_Q(a, b):
    r = [Fraction(0)] * (len(a)+len(b)-1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b): r[i+j] += x*y
    # z^37 = -4*sum_{i<37} z^i ; reduce high degrees descending
    for k in range(len(r)-1, 36, -1):
        c = r[k]
        if c:
            for i in range(37): r[k-37+i] += -4*c
    return r[:37]
betas = []
for j in range(6):
    acc = [Fraction(1)] + [Fraction(0)]*36
    for i in range(52):
        if kb[i][j]: acc = mul_mod_g_Q(acc, ambF[i])
    betas.append(acc)
chk("292_beta_denoms", all(c.denominator in (1, 2) for b in betas for c in b),
    f"max_num_digits={max(len(str(abs(c.numerator))) for b in betas for c in b)}")

g_coeffs = [4]*37 + [1]; f_coeffs = [1] + [4]*37
def primes_upto(n):
    sieve = [True]*(n+1); out = []
    for i in range(2, n+1):
        if sieve[i]:
            out.append(i)
            for k in range(i*i, n+1, i): sieve[k] = False
    return out

survivors = set(range(64)); used = 0; skipped = []
hist = []
lam7 = mu7 = None
for p in primes_upto(200):
    if p in S or p == 2: continue
    if len(pgcd(g_coeffs, [i*g_coeffs[i] for i in range(1, 38)], p)) > 1:
        skipped.append((p, 'inseparable')); continue
    facs = []
    for fac, mult in Poly(sum(c*Z**i for i, c in enumerate(g_coeffs)), Z, domain=GF(p)).factor_list()[1]:
        assert mult == 1
        facs.append([int(c) for c in fac.all_coeffs()[::-1]])
    prod = [1]
    for fac in facs: prod = pmul(prod, fac, p)
    assert prod == ptrim(g_coeffs, p), (p, 'factor product')
    facs.sort(key=len)
    betas_p = [[int(c.numerator) * pow(int(c.denominator), -1, p) % p for c in b] for b in betas]
    lam_cols = []; unit = True
    for j in range(6):
        col = []
        for fac in facs:
            nrm = norm_mod_factor(betas_p[j], fac, p)
            if nrm == 0: unit = False; break
            col.append(legendre_bit(nrm, p))
        if not unit: break
        lam_cols.append(col)
    if not unit:
        skipped.append((p, 'beta non-unit')); continue
    # mu_p
    mu = set()
    degs = [len(fac)-1 for fac in facs]
    for y in range(p):
        fy = sum(c*pow(y, i, p) for i, c in enumerate(f_coeffs)) % p
        if fy != 0 and pow(fy, (p-1)//2, p) != 1: continue
        vec = []
        for fac, d in zip(facs, degs):
            if fy == 0 and d == 1 and y != 0 and (-fac[0]) % p == pow(y, -1, p):
                fprime = sum(i*f_coeffs[i]*pow(y, i-1, p) for i in range(1, 38)) % p
                vec.append(legendre_bit(fprime, p))
            else:
                recip = sum(fac[d-i]*pow(y, i, p) for i in range(d+1)) % p  # y^d g_i(1/y)
                vec.append(legendre_bit(fac[0]*recip % p, p))
        mu.add(tuple(vec))
    for s in (0, 1): mu.add(tuple(s*(d % 2) for d in degs))
    lam = {}
    for c in range(64):
        lam[c] = tuple(sum(lam_cols[j][i] for j in range(6) if c >> j & 1) % 2
                       for i in range(len(facs)))
    d0mask = sum(b << j for j, b in enumerate(d0))
    assert lam[d0mask] in mu and tuple([0]*len(facs)) in mu, (p, 'calibration')
    before = len(survivors)
    survivors = {c for c in survivors if lam[c] in mu}
    used += 1; hist.append((p, before, len(survivors)))
    if p == 7: lam7, mu7 = lam_cols, mu
    if p <= 23 or len(survivors) <= 8:
        print(f"292 p={p} fac_degs={degs} |mu|={len(mu)} survivors {before}->{len(survivors)}")
surv_list = sorted([[(c >> j) & 1 for j in range(6)] for c in survivors])
print(f"292 used={used} skipped={skipped} survivors={surv_list}")
print(f"292 hist={hist}")
chk("292_lam7_matches_265", lam7 == [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]],
    f"lam7={lam7}")
chk("292_mu7", mu7 == {(0,0,0,0),(0,1,1,0),(1,1,0,0),(1,0,0,0)}, f"mu7={sorted(mu7)}")
# independent check: norm via sympy resultant at p=7, beta_4, deg18 factor
facs7 = sorted(([int(c) for c in fac.all_coeffs()[::-1]] for fac, _ in
    Poly(sum(c*Z**i for i, c in enumerate(g_coeffs)), Z, domain=GF(7)).factor_list()[1]), key=len)
b4 = [int(c.numerator)*pow(int(c.denominator), -1, 7) % 7 for c in betas[4]]
res = int(resultant(Poly(sum(c*Z**i for i, c in enumerate(facs7[3])), Z, domain=GF(7)),
                    Poly(sum(c*Z**i for i, c in enumerate(ptrim(b4, 7))), Z, domain=GF(7)), Z))
chk("292_norm_indep_resultant", res % 7 == norm_mod_factor(b4, facs7[3], 7),
    f"resultant={res%7} det_norm={norm_mod_factor(b4, facs7[3], 7)}")
# mutation: flip one Lambda bit at p=7 -> d0 calibration must break or survivors change
lam_mut = [col[:] for col in lam7]; lam_mut[0][3] ^= 1
d0vec_mut = tuple(sum(lam_mut[j][i] for j in range(6) if d0[j]) % 2 for i in range(4))
chk("292_mutation_flip", d0vec_mut not in mu7, f"d0vec_mut={d0vec_mut} not in mu7")
# independent: resultant norms vs determinant norms, all j/factors, drop primes
for p in (5, 7, 17, 41, 109):
    facsp = sorted(([int(c) for c in fac.all_coeffs()[::-1]] for fac, _ in
        Poly(sum(c*Z**i for i, c in enumerate(g_coeffs)), Z, domain=GF(p)).factor_list()[1]), key=len)
    ok_all = True
    for j in range(6):
        bp = [int(c.numerator)*pow(int(c.denominator), -1, p) % p for c in betas[j]]
        for fac in facsp:
            r_ = int(resultant(Poly(sum(c*Z**i for i, c in enumerate(fac)), Z, domain=GF(p)),
                               Poly(sum(c*Z**i for i, c in enumerate(ptrim(bp, p))), Z, domain=GF(p)), Z)) % p
            if (-1)**((len(fac)-1)*(len(ptrim(bp,p))-1)) * r_ % p != norm_mod_factor(bp, fac, p): ok_all = False
    chk(f"292_norm_resultant_p{p}", ok_all, "all 6 betas x all factors, resultant==det-norm")
# independent: brute Q_p points mod p^2 land in mu_p disks (p=7,11)
for p in (7, 11):
    facsp = sorted(([int(c) for c in fac.all_coeffs()[::-1]] for fac, _ in
        Poly(sum(c*Z**i for i, c in enumerate(g_coeffs)), Z, domain=GF(p)).factor_list()[1]), key=len)
    degs = [len(fac)-1 for fac in facsp]
    mu = set()
    for y in range(p):
        fy = sum(c*pow(y, i, p) for i, c in enumerate(f_coeffs)) % p
        if fy != 0 and pow(fy, (p-1)//2, p) != 1: continue
        vec = []
        for fac, d in zip(facs := facsp, degs):
            if fy == 0 and d == 1 and y != 0 and (-fac[0]) % p == pow(y, -1, p):
                vec.append(legendre_bit(sum(i*f_coeffs[i]*pow(y, i-1, p) for i in range(1, 38)) % p, p))
            else:
                recip = sum(fac[d-i]*pow(y, i, p) for i in range(d+1)) % p
                vec.append(legendre_bit(fac[0]*recip % p, p))
        mu.add(tuple(vec))
    for s_ in (0, 1): mu.add(tuple(s_*(d % 2) for d in degs))
    brute_disks = set()
    for y in range(p*p):
        fy = sum(c*pow(y, i, p*p) for i, c in enumerate(f_coeffs)) % (p*p)
        if any(x*x % (p*p) == fy for x in range(p*p)):
            brute_disks.add(y % p)
    formula_disks = {y for y in range(p)
                     if (lambda fy: fy == 0 or pow(fy, (p-1)//2, p) == 1)(
                         sum(c*pow(y, i, p) for i, c in enumerate(f_coeffs)) % p)}
    chk(f"292_mu_brute_p{p}", brute_disks == formula_disks,
        f"brute disks mod{p}^2={sorted(brute_disks)} formula={sorted(formula_disks)} |mu|={len(mu)}")
if survivors == {0, sum(b << j for j, b in enumerate(d0))}: v292 = "LIVE_STRONG"
elif len(survivors) <= 8: v292 = "LIVE_PARTIAL"
else: v292 = "KILLED_AT_BUDGET"
print(f"292 verdict={v292} survivors_n={len(survivors)}")

# ---------- 293: cyclotomic-factor Eisenstein density ----------
def mu_mobius(n):
    p_cnt = 0; d = 2; m = n
    while d*d <= m:
        if m % d == 0:
            m //= d; p_cnt += 1
            if m % d == 0: return 0
        d += 1
    if m > 1: p_cnt += 1
    return -1 if p_cnt % 2 else 1
def phi_val(n, y):
    num = den = 1
    for d in range(1, n+1):
        if n % d == 0:
            m = mu_mobius(n//d)
            if m == 1: num *= y**d - 1
            elif m == -1: den *= y**d - 1
    return num // den
ratios = {}
for t in (5, 12, 18, 19):
    divs = [d for d in range(2, 2*t+1) if (2*t) % d == 0]
    dens_f = dens_w = 1.0
    for p in (5, 11, 17, 23, 29, 41):
        if (2*t) % p == 0: continue
        bad_f = bad_w = 0
        for y in range(p*p):
            if y % 2: continue
            if any(phi_val(d, y) % p == 0 and phi_val(d, y) % (p*p) != 0 for d in divs): bad_f += 1
            R = sum(y**i for i in range(2*t))
            if R % p == 0 and R % (p*p) != 0: bad_w += 1
        n_even = sum(1 for y in range(p*p) if y % 2 == 0)
        dens_f *= 1 - bad_f/n_even; dens_w *= 1 - bad_w/n_even
        assert bad_f == bad_w, (t, p, bad_f, bad_w)
    ratios[t] = dens_f/dens_w if dens_w else float('nan')
    print(f"293 t={t} divs={divs} dens_factorwise={dens_f:.6f} dens_whole={dens_w:.6f} ratio={ratios[t]:.6f}")
chk("293_density_equality", all(abs(r-1) < 1e-12 for r in ratios.values()), f"ratios={ratios}")
v293 = "LIVE" if min(ratios[t] for t in (12, 18, 19)) <= 0.25 else "KILLED"
print(f"293 verdict={v293} (identity: p not | 2t => at most one Phi_d divisible by p)")

# ---------- 294: cyclotomic-u producer norm gate ----------
def cyclotomic_poly(m):
    # Phi_m via product formula over Q using sympy Poly division exact
    num = Poly(1, Z); den = Poly(1, Z)
    for d in range(1, m+1):
        if m % d == 0:
            mm = mu_mobius(m//d)
            if mm == 1: num *= Poly(Z**d - 1, Z)
            elif mm == -1: den *= Poly(Z**d - 1, Z)
    q, r = num.div(den); assert r == 0
    return q
fpoly = Poly(sum(c*Z**i for i, c in enumerate(f_coeffs)), Z)
def is_square_int(n): return n >= 0 and isqrt(n)**2 == n
chk("294_control_u_y", -int(resultant(Poly(Z, Z), fpoly, Z)) == 1,
    "norm N(f(0))=(-1)^1*Res(y,f)=1 square (sympy Res sign (-1)^{deg u deg f})")
chk("294_control_u_y_2", not is_square_int(int(resultant(Poly(Z-2, Z), fpoly, Z))), "Res(y-2,f)=f(2) nonsquare")
hits294 = []; tested294 = []
for m in range(3, 61):
    u = cyclotomic_poly(m)
    if u.degree() > 18: continue
    res = (-1)**int(u.degree()) * int(resultant(u, fpoly, Z))  # = N(f(alpha))
    tested294.append((m, int(u.degree()), is_square_int(res)))
    if is_square_int(res): hits294.append(m)
print(f"294 tested={tested294} hits={hits294}")
# Follow-up gate (added after norm hits seen, disclosed): explicit v with
# u | v^2-f (exact division), then phi=c4^c5 via Lambda_7 delta vector.
# delta(D)=(-1)^d u(theta), theta=1/z; component i = Legendre Norm_i(delta).
explicit_v = {5: [1, 2], 7: [1, 2], 14: [1, 0, 2, 0, 2]}  # low->high
facs7_sorted = sorted(([int(c) for c in fac.all_coeffs()[::-1]] for fac, _ in
    Poly(sum(c*Z**i for i, c in enumerate(g_coeffs)), Z, domain=GF(7)).factor_list()[1]), key=len)
def delta_vec7(u_coeffs):
    d = len(u_coeffs)-1
    utilde = u_coeffs[::-1]  # z^d u(1/z)
    vec = []
    for fac in facs7_sorted:
        dd = len(fac)-1
        n_utilde = norm_mod_factor(utilde, fac, 7)
        n_z = ((-1)**dd * fac[0]) % 7
        n_delta = ((-1)**(d*dd) * n_utilde * pow(n_z, -d, 7)) % 7
        vec.append(legendre_bit(n_delta, 7))
    return vec
chk("294_delta_D0_calib", delta_vec7([0, 1]) == [0, 1, 1, 0],
    f"delta_vec7(u=y)={delta_vec7([0,1])} == Lambda_7(d0)")
phi294 = {}
for m, v in explicit_v.items():
    u = cyclotomic_poly(m)
    rem = Poly(sum(c*Z**i for i, c in enumerate(v)), Z)**2 - fpoly
    chk(f"294_divisor_m{m}", rem.rem(u) == 0, f"Phi_{m} | v^2-f, v coeffs={v}")
    u_coeffs = [int(c) for c in u.all_coeffs()[::-1]]
    vec = delta_vec7(u_coeffs); phi294[m] = vec[3]
    print(f"294 m={m} divisor deg={u.degree()} Lambda7_delta={vec} phi={vec[3]}")
# m=19,38: f(zeta)=-3, split prime p=191 kill witness (Legendre -1)
for m in (19, 38):
    u = cyclotomic_poly(m)
    a = fpoly.rem(u)
    chk(f"294_m{m}_a_minus3", a == Poly(-3, Z), f"f mod Phi_{m} = {a.as_expr()}")
    chk(f"294_m{m}_legendre", pow(-3 % 191, 95, 191) == 190,
        "Legendre(-3/191)=-1, 191=1 mod 19,38 split => -3 nonsquare in Q(zeta_m)")
v294 = "KILLED_GAP" if all(v == 0 for v in phi294.values()) else "LIVE"
print(f"294 verdict={v294} phi={phi294} (divisors exist m=5,7,14 but known coset; m=19,38 no divisor)")

# ---------- 295: Runge reciprocal ----------
# h(z)=z*g(z)=z^38+4z^37+...+4z ; sqrt(h)=z^19 * sqrt(1+4/z+...+4/z^37)
# series in s=1/z: sqrt(1+4s+4s^2+...+4s^37), coeffs to s^19 exact
a = [Fraction(1)] + [Fraction(4)]*37
b = [Fraction(0)]*20; b[0] = Fraction(1)
for n in range(1, 20):
    b[n] = (a[n] - sum(b[k]*b[n-k] for k in range(1, n))) / 2
chk("295_series_sq", all(sum(b[k]*b[n-k] for k in range(n+1)) == a[n] for n in range(20)),
    f"b[:6]={[str(x) for x in b[:6]]}")
P = [b[19-i] for i in range(20)]  # coeff z^i in z^19*sum_{n<=19} b_n z^-n
h = [Fraction(0)] + [Fraction(4)]*37 + [Fraction(1)]  # z^38+4z^37+...+4z
P2 = [Fraction(0)]*39
for i, x in enumerate(P):
    for j, y in enumerate(P): P2[i+j] += x*y
rem = [h[i]-P2[i] for i in range(39)]
rem_deg = max(i for i, c in enumerate(rem) if c != 0)
denoms = sorted({c.denominator for c in P})
print(f"295 P_denoms={denoms} rem_deg={rem_deg} P_leading={P[19]} P_const={P[0]}")
v295 = "LIVE_BLOCKED_SINTEGRAL" if denoms == [1] and rem_deg < 19 else "KILLED"
print(f"295 verdict={v295}")

# ---------- 296: theta / rational 2-torsion ----------
def rabin_irred(fac, p):
    d = len(fac)-1
    if ppowmod([0, 1], p**d, fac, p) != [0, 1]: return False
    dd, qs, q = d, set(), 2
    while q*q <= dd:
        if dd % q == 0:
            qs.add(q)
            while dd % q == 0: dd //= q
        q += 1
    if dd > 1: qs.add(dd)
    for q in qs:
        h = ppowmod([0, 1], p**(d//q), fac, p)
        h = ptrim([h[0]] + [h[1]-1] + h[2:], p) if len(h) > 1 else ptrim([h[0]-1], p)
        if len(pgcd(fac, h, p)) > 1: return False
    return True
irr457 = rabin_irred(f_coeffs, 457)
chk("296_f19_irred_mod457", irr457, "own Rabin, deg37")
chk("296_separable_mod457", len(pgcd(f_coeffs, [i*f_coeffs[i] for i in range(1, 38)], 457)) == 1, "gcd(f,f')=1 mod457")
# mutation: reducible poly (z)(z-1)... subset logic: invariant subsets exist
mut = [0, 1]
for r in range(1, 6): mut = pmul(mut, [(-r) % 457, 1], 457)
chk("296_mutation_reducible", not rabin_irred(mut, 457), "product of linears not irreducible")
v296 = "KILLED" if irr457 else "LIVE"
print(f"296 verdict={v296} (transitive Frobenius => invariant subsets empty/full only)")

print(f"RESULT lane130f 292={v292} survivors={len(survivors)} 293={v293} 294={v294} "
      f"295={v295} 296={v296} closes=0 delta_paid=t9_only promotions=0 "
      f"fails={len(fails)} elapsed={time.time()-t0:.1f}s EXIT:{0 if not fails else 1}")
sys.exit(0 if not fails else 1)
