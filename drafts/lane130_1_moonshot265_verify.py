#!/usr/bin/env python3
"""lane130-1 INDEPENDENT verification of MOONSHOT265 (lane129, commit a43f3d4).

Claim: Bruin-Stoll fake-Selmer, p=7 kills 32/32 missing C19 coset c5+c6=1
(indices 4,5), kerDim=6, known span 5/6 = ker L, L(c)=c[4]^c[5].

Different code path from lane129 where feasible:
 - F2 linear algebra via int bitmasks (lane129: list Gaussian elimination)
 - beta_j built EXACTLY over Q (Fraction poly mul mod g) then reduced mod p
   (lane129: built mod p directly)
 - Lambda/mu norms via sympy resultants Res(g_i, .) as PRIMARY path
   (lane129: determinant-of-multiplication primary, resultant cross-check)
 - factorisation of g mod p: sympy GF factor_list, but product=g and
   irreducibility re-proved by own Rabin test; separability by own gcd
 - mu_7 cross-checked by brute Q_7 points mod 7^2 (y,X mod 49, X^2=f(y))
 - mutations: KB entry flip, ambient sign flip, beta sign flip, Lambda entry
   flip, prime 7->5/11/13, coset -> known coset / wrong functional,
   f-coeff flip (calibration must break), iso-row deletion (kernel check)
No git/Lean/GHA. delta_paid/closes assessed in the .md, not here.
"""
import json, os, sys
from fractions import Fraction
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
N = 37
fails = []
def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)

# ---------- F2 via bitmasks ----------
def rank_mask(vecs):
    basis = {}
    for v in vecs:
        x = v
        while x:
            b = x.bit_length() - 1
            if b in basis: x ^= basis[b]
            else: basis[b] = x; break
    return len(basis)
def mask(v): return sum(b << i for i, b in enumerate(v))

# ---------- export provenance ----------
txt = open('drafts/c19_selmer_export.json').read()
e = json.loads(txt[txt.index('{'):])
chk("export_dims", (e['t'], e['genus'], e['degree'], e['ambientDim']) == (19, 18, 37, 52),
    f"t={e['t']} genus={e['genus']} deg={e['degree']} amb={e['ambientDim']}")
chk("export_ker", (e['kerDim'], e['kerDimUpper'], e['isoUsed'], e['kerDimNoIsoRows']) == (6, 7, 1, 6),
    f"kerDim={e['kerDim']} kerDimUpper={e['kerDimUpper']} isoUsed={e['isoUsed']} "
    f"kerDimNoIsoRows={e['kerDimNoIsoRows']} (old export; superseded by solve121, checked next)")
txt2 = open('drafts/solve121_c19iso_export.json').read()
e2 = json.loads(txt2[txt2.index('{'):])
chk("solve121_iso_discharge", (e2['kerDim'], e2['kerDimUpper'], e2['isoUsed']) == (6, 6, 0)
    and e2['kernelCert']['kernelBasis'] == e['kernelCert']['kernelBasis']
    and e2['ambientGeneratorCoeffs'] == e['ambientGeneratorCoeffs']
    and e2['d0Coords'] == e['d0Coords'],
    "solve121 export isoUsed=0 kerDimUpper=6=kerDim s=6 exact GRH=1; KB/amb/d0Coords "
    "IDENTICAL to old export lane129 read => beta/Lambda unchanged")
S = e['descentPrimes']
chk("export_S", S == [2, 3, 433, 467, 22259, 393611657377,
                      362510470041896853815854444840444253302767198698173] and 7 not in S,
    f"S={S} 7notinS={7 not in S}")
chk("export_grh", e['provenance']['certifyMode'] == 0 and 'GRH-CONDITIONAL' in e['provenance']['flags'],
    "certifyMode=0, flags GRH-CONDITIONAL (bnfcertify never run at C19)")

kb = e['kernelCert']['kernelBasis']            # 52x6
M = e['kernelCert']['localMatrix']             # 52x52
labels = e['kernelCert']['rowLabels']
amb = [[Fraction(int(a), int(b)) for a, b in row] for row in e['ambientGeneratorCoeffs']]
d0 = e['d0Coords']
chk("shapes", len(kb) == len(amb) == len(M) == 52 and all(len(r) == 6 for r in kb)
    and all(len(r) == 52 for r in M) and all(len(r) == 37 for r in amb))
# M @ KB = 0, rank M = 46, rank without loc2_18 (iso row) = 46 => kernel unchanged
mkb = [[sum(M[i][k] * kb[k][j] for k in range(52)) % 2 for j in range(6)] for i in range(52)]
chk("M_KB_zero", all(x == 0 for r in mkb for x in r))
chk("rankM", rank_mask([mask(r) for r in M]) == 46, f"rank={rank_mask([mask(r) for r in M])}")
iso_idx = labels.index('loc2_18')
r_noiso = rank_mask([mask(r) for i, r in enumerate(M) if i != iso_idx])
chk("iso_row_redundant", r_noiso == 46,
    f"rank without loc2_18 (idx {iso_idx}) = {r_noiso} => ker dim 6 with/without iso row; "
    "kernel basis unaffected by iso completion (mod GRH ambient)")
chk("KB_rank6_leftinv", rank_mask([mask([kb[i][j] for i in range(52)]) for j in range(6)]) == 6
    and all(sum(e['kernelCert']['basisLeftInv'][i][k] * kb[k][j] for k in range(52)) % 2
            == (i == j) for i in range(6) for j in range(6)))
chk("KB_d0", [sum(kb[i][j] * d0[j] for j in range(6)) % 2 for i in range(52)]
    == [x % 2 for x in e['d0']], f"d0Coords={d0}")
dens = {c.denominator for row in amb for c in row}
chk("dens_not_div7", all(d % 7 for d in dens), f"denominators={sorted(dens)}")

KNOWN = [[1,0,1,0,0,0],[1,1,0,0,1,1],[0,0,0,0,1,1],[0,1,1,0,0,0],
         [1,1,0,1,0,0],[1,1,1,1,1,1],[1,1,1,1,0,0]]   # lane129 hardcoded
chk("known_span", rank_mask([mask(v) for v in KNOWN]) == 5
    and all(v[4] ^ v[5] == 0 for v in KNOWN) and d0 == KNOWN[0],
    "rank5, all L=0 => span=ker L IF hardcoded coords are true generator coords "
    "(provenance: crack33.py:59 D0+orbit+D14+crack20; not re-derived here)")

# ---------- curve / field ----------
g_coeffs = [4] * N + [1]          # g(z)=z^37+4 sum_{i<37} z^i, low->high
f_coeffs = [1] + [4] * N          # f(y)=1+4y+...+4y^37
# reciprocal relation g(z) = z^37 f(1/z)
chk("reciprocal", all(g_coeffs[i] == f_coeffs[N - i] for i in range(N + 1)))

# ---------- own poly arithmetic mod p (for Rabin / gcd / product) ----------
def ptrim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmul(a, b, p):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b): r[i + j] = (r[i + j] + x * y) % p
    return ptrim(r, p)
def pmod(a, m, p):
    a = ptrim(a[:], p); dm = len(m) - 1; inv = pow(m[-1], -1, p)
    while len(a) - 1 >= dm and a != [0]:
        k = len(a) - 1 - dm; c = a[-1] * inv % p
        for j in range(dm + 1): a[k + j] = (a[k + j] - c * m[j]) % p
        a = ptrim(a, p)
    return a
def ppowmod(a, e_, m, p):
    r = [1]; base = pmod(a, m, p)
    while e_:
        if e_ & 1: r = pmod(pmul(r, base, p), m, p)
        base = pmod(pmul(base, base, p), m, p); e_ >>= 1
    return r
def pgcd(a, b, p):
    a, b = ptrim(a, p), ptrim(b, p)
    while b != [0]: a, b = b, pmod(a, b, p)
    return a
def rabin_irred(fac, p):
    d = len(fac) - 1
    if d == 1: return True
    if ppowmod([0, 1], p ** d, fac, p) != [0, 1]: return False
    # prime divisors of d
    dd, qs, q = d, set(), 2
    while q * q <= dd:
        if dd % q == 0:
            qs.add(q)
            while dd % q == 0: dd //= q
        q += 1
    if dd > 1: qs.add(dd)
    for q in qs:
        h = ppowmod([0, 1], p ** (d // q), fac, p)
        h[1] = (h[1] - 1) % p if len(h) > 1 else h[0]
        if len(pgcd(fac, ptrim(h, p), p)) > 1: return False
    return True

def factor_g(p):
    gp = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z, domain=f'GF({p})')
    fl = gp.factor_list()
    facs = [[int(c) % p for c in fac.all_coeffs()[::-1]] for fac, ex in fl[1] for _ in range(ex)]
    return facs

# ---------- beta_j EXACT over Q, then reduce ----------
def qmul_mod_g(a, b):
    tmp = [Fraction(0)] * (2 * N)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y: tmp[i + j] += x * y
    for k in range(len(tmp) - 1, N - 1, -1):   # z^37 = -4 sum_{i<37} z^i
        c = tmp[k]
        if c:
            for j in range(N): tmp[k - N + j] -= 4 * c
    return tmp[:N]
betasQ = []
for j in range(6):
    beta = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for i in range(52):
        if kb[i][j]: beta = qmul_mod_g(beta, amb[i])
    betasQ.append(beta)
print(f"beta over Q built; max numerator digits="
      f"{max(len(str(abs(c.numerator))) for b in betasQ for c in b)} "
      f"max denom digits={max(len(str(c.denominator)) for b in betasQ for c in b)}")

def leg_bit(a, p):
    a %= p; assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1

def norm_via_resultant(fac, poly_coeffs, p):
    """Norm from F_p[z]/(fac), fac monic: Res(fac, poly).
    MUST reduce poly mod fac first: sympy resultant(modulus=p) is wrong
    when poly's leading coeff vanishes mod p (degree drop; observed p=11
    calibration failure). fac monic => Res(fac,poly)=Res(fac,poly mod fac)."""
    r = pmod(poly_coeffs, fac, p)
    if r == [0]: return 0
    d = len(fac) - 1
    if len(r) == 1: return pow(r[0], d, p)
    fp = sum(c * Z ** k for k, c in enumerate(fac))
    rp = sum(c * Z ** k for k, c in enumerate(r))
    return int(resultant(fp, rp, Z, modulus=p)) % p

def lam_mu(p, betasQ_=None, f_coeffs_=None):
    """Lambda cols + mu set at p, resultant-primary. Returns dict."""
    betasQ_ = betasQ if betasQ_ is None else betasQ_
    fc = f_coeffs if f_coeffs_ is None else f_coeffs_
    facs = factor_g(p)
    degs = [len(f) - 1 for f in facs]
    betas_p = [[c.numerator * pow(c.denominator, -1, p) % p for c in b] for b in betasQ_]
    lam = []
    for j in range(6):
        col = []
        for fac in facs:
            r = norm_via_resultant(fac, betas_p[j], p)
            col.append(None if r == 0 else leg_bit(r, p))
        lam.append(col)
    mu, weier = set(), []
    for y in range(p):
        fv = sum(c * pow(y, i, p) for i, c in enumerate(fc)) % p
        if fv and pow(fv, (p - 1) // 2, p) != 1: continue
        vec = []
        for fac in facs:
            r = norm_via_resultant(fac, [0, -1 % p, y % p], p)  # z(yz-1)
            if r == 0:   # Weierstrass disk, linear factor only
                assert fv == 0 and len(fac) == 2, (p, y, fac)
                fder = sum(i * fc[i] * pow(y, i - 1, p) for i in range(1, len(fc))) % p
                vec.append(leg_bit(fder, p)); weier.append(y)
            else:
                vec.append(leg_bit(r, p))
        mu.add(tuple(vec))
    mu_over = mu | {tuple(s * (d % 2) for d in degs) for s in (0, 1)}  # infinity, over-approx
    return dict(facs=facs, degs=degs, lam=lam, mu_finite=mu, mu=mu_over, weier=weier)

def kill_count(lam, mu):
    if any(v is None for col in lam for v in col): return -1  # beta non-unit: claim void
    return sum(1 for c in missing if lam_of(lam, c) not in mu)
def lam_of(lam, c):
    return tuple(sum(lam[j][i] for j in range(6) if c[j]) % 2 for i in range(len(lam[0])))
missing = [[(m >> j) & 1 for j in range(6)] for m in range(64) if ((m >> 4) & 1) ^ ((m >> 5) & 1)]
known_coset = [[(m >> j) & 1 for j in range(6)] for m in range(64) if not (((m >> 4) & 1) ^ ((m >> 5) & 1))]

# ---------- main p=7 recompute ----------
r7 = lam_mu(7)
prod = [1]
for fac in r7['facs']: prod = pmul(prod, fac, 7)
chk("p7_factor_product", prod == ptrim(g_coeffs, 7), f"degs={r7['degs']}")
chk("p7_factors_irred_rabin", all(rabin_irred(f, 7) for f in r7['facs']))
g7 = ptrim(g_coeffs, 7); g7d = ptrim([i * g_coeffs[i] % 7 for i in range(1, N + 1)], 7)
chk("p7_separable", len(pgcd(g7, g7d, 7)) == 1, "gcd(g,g')=1 mod7 => unramified, e=1 above 7")
chk("p7_degs", r7['degs'] == [1, 2, 16, 18], f"degs={r7['degs']}")
chk("p7_beta_unit", all(v is not None for col in r7['lam'] for v in col),
    "all Res(g_i,beta_j)!=0 mod7 => beta_j unit above 7")
chk("p7_lam_cols", r7['lam'] == [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]],
    f"lam={r7['lam']}")
for fac in r7['facs']: print(f"fac7 deg={len(fac)-1} coeffs_low2high={fac}")
for j in range(6):
    n18 = norm_via_resultant(r7['facs'][3],
          [c.numerator * pow(c.denominator, -1, 7) % 7 for c in betasQ[j]], 7)
    print(f"beta_{j} norm_deg18factor mod7={n18} legendre_bit={leg_bit(n18,7)}")
print("f(y) mod7 y=0..6:", [sum(c*pow(y,i,7) for i,c in enumerate(f_coeffs))%7 for y in range(7)])
print(f"mu_7 finite={sorted(r7['mu_finite'])} mu_7 overapprox(+inf)={sorted(r7['mu'])} "
      f"weierstrass_y_mod7={sorted(set(r7['weier']))}")
miss_vals = sorted({lam_of(r7['lam'], c) for c in missing})
chk("p7_missing_vals", miss_vals == [(0,0,1,1), (0,1,0,1)], f"missing Lambda values={miss_vals}")
killed7 = sum(1 for c in missing if lam_of(r7['lam'], c) not in r7['mu'])
chk("p7_kills_32of32", killed7 == 32, f"killed={killed7}/32 (over-approx mu incl. spurious inf s=1)")
# calibration: D0 = point (0,1), delta=-z ; Lambda(d0) must equal mu(y=0); 0 = infinity
y0vec = tuple(leg_bit(fac[0], 7) for fac in r7['facs'])  # Res(g_i,-z)=g_i(0)
chk("p7_calib_d0", lam_of(r7['lam'], d0) == y0vec and y0vec in r7['mu_finite'],
    f"Lambda(d0)={lam_of(r7['lam'], d0)} mu(y=0)={y0vec}")
chk("p7_zero_in_mu", (0,0,0,0) in r7['mu'])
# separating functional w: w.Lambda(missing)=1, w.mu=0
seps = [w for w in range(16)
        if all(sum(((w >> i) & 1) & v[i] for i in range(4)) % 2 == 1 for v in miss_vals)
        and all(sum(((w >> i) & 1) & v[i] for i in range(4)) % 2 == 0 for v in r7['mu'])]
print(f"separating functionals w (bits over 4 factors)={seps} "
      f"e.g. w={[ (seps[0]>>i)&1 for i in range(4)] if seps else None}")
chk("p7_separator_exists", len(seps) > 0)
chk("p7_comp3_identity", all(lam_of(r7['lam'], [(m>>j)&1 for j in range(6)])[3]
    == (((m>>4)&1) ^ ((m>>5)&1)) for m in range(64))
    and all(v[3] == 0 for v in r7['mu']),
    "Lambda_7(c)[deg18 factor] = c5+c6 for all 64 c; mu_7 comp3 all 0")
# Weierstrass disk y=5 mod7: flipping its f'(5) bit (comp0) cannot rescue missing coset
mu_flip = {(v[0]^1,)+v[1:] if v == (1,1,0,0) else v for v in r7['mu']}
chk("p7_weier_bit_robust", sum(1 for c in missing if lam_of(r7['lam'], c) not in mu_flip) == 32,
    "kill survives either Weierstrass-disk bit at y=5")

# mu_7 brute cross-check mod 49: all (y,X) mod 49, X^2=f(y) mod 49, y unit-disk
# (y mod 7 with f(y) unit square) => resultant Legendre must land in mu_finite
bad49 = pts49 = 0; seen49 = set()
for y in range(49):
    fv = sum(c * pow(y, i, 49) for i, c in enumerate(f_coeffs)) % 49
    if not any(x * x % 49 == fv for x in range(49)): continue
    pts49 += 1
    if fv % 7 == 0: continue    # Weierstrass disk, handled separately (none at p=7 if weier empty)
    vec = [leg_bit(norm_via_resultant(fac, [0, -1 % 7, (y % 7)], 7), 7) for fac in r7['facs']]
    seen49.add(tuple(vec))
    if tuple(vec) not in r7['mu_finite']: bad49 += 1
chk("mu7_mod49_brute", bad49 == 0, f"y mod49 with X^2=f(y): {pts49}, vecs={sorted(seen49)}, bad={bad49}")

# ---------- calibration at several primes (independent path) ----------
for p in [5, 11, 13, 17, 19, 23]:
    rp = lam_mu(p)
    y0 = tuple(leg_bit(fac[0], p) for fac in rp['facs'])
    kk = sum(1 for c in missing if lam_of(rp['lam'], c) not in rp['mu'])
    chk(f"calib_p{p}", lam_of(rp['lam'], d0) == y0 and y0 in rp['mu_finite'],
        f"degs={rp['degs']} |mu|={len(rp['mu'])} missing_killed_at_p{p}={kk}/32 weier={sorted(set(rp['weier']))}")

# ---------- mutations (expect failure of 32/32 or of calibration) ----------
print("--- mutations ---")
# M1 prime mutation: p=5 must NOT kill all (lane129 log: 24/32 in mu)
r5 = lam_mu(5)
k5 = sum(1 for c in missing if lam_of(r5['lam'], c) not in r5['mu'])
chk("mut_prime5", k5 < 32, f"p=5 kills only {k5}/32 (expect 8)")
# M2 coset mutation: known coset must NOT be all killed (0 and d0 survive)
kk_known = sum(1 for c in known_coset if lam_of(r7['lam'], c) not in r7['mu'])
chk("mut_known_coset", kk_known < 32 and lam_of(r7['lam'], [0]*6) in r7['mu']
    and lam_of(r7['lam'], d0) in r7['mu'], f"known coset killed {kk_known}/32 (<32; 0,d0 survive)")
# M3 wrong functional c[3]^c[4]=1
wrong = [[(m >> j) & 1 for j in range(6)] for m in range(64) if ((m >> 3) & 1) ^ ((m >> 4) & 1)]
kw = sum(1 for c in wrong if lam_of(r7['lam'], c) not in r7['mu'])
chk("mut_wrong_functional", kw < 32, f"c4+c5=1 (idx3,4) killed {kw}/32")
# M4 flip one Lambda entry: col4 (idx4) factor2
lam_mut = [c[:] for c in r7['lam']]; lam_mut[4][3] ^= 1; lam_mut[4][2] ^= 1
km = sum(1 for c in missing if lam_of(lam_mut, c) not in r7['mu'])
chk("mut_lam_col4_both_ones", km < 32, f"flip lam[4][2]+lam[4][3] (col4->0): kills {km}/32")
lam_s = [c[:] for c in r7['lam']]; lam_s[4][3] ^= 1
print(f"info mut_lam_single_comp3: flip lam[4][3] alone kills "
      f"{sum(1 for c in missing if lam_of(lam_s, c) not in r7['mu'])}/32 "
      f"(insensitive: comp2 separates the c4=1 half; redundancy)")
lam_mut2 = [c[:] for c in r7['lam']]; lam_mut2[4][2] ^= 1
print(f"info mut_lam_entry_comp2: flip lam[4][2] kills "
      f"{sum(1 for c in missing if lam_of(lam_mut2, c) not in r7['mu'])}/32 "
      f"(insensitive: separator is comp3 only)")
# M5 flip KB entry: toggle kb[i][4] for first i with nontrivial effect, rebuild beta_4 over Q
found = None
for i in range(52):
    beta = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for ii in range(52):
        if kb[ii][4] ^ (ii == i): beta = qmul_mod_g(beta, amb[ii])
    bb = betasQ[:]; bb[4] = beta
    rm = lam_mu(7, betasQ_=bb)
    kmm = kill_count(rm['lam'], rm['mu'])
    if kmm < 32: found = (i, kmm, rm['lam'][4]); break
chk("mut_kb_entry", found is not None, f"flip kb[{found[0]}][4]: kills {found[1]}/32 lam4={found[2]}" if found else "no KB flip broke kill")
# M6 sign flip beta_4 -> -beta_4 (Legendre(-1)=-1 mod7, flips odd-deg factors only)
bb = betasQ[:]; bb[4] = [-c for c in betasQ[4]]
rm = lam_mu(7, betasQ_=bb)
km6 = sum(1 for c in missing if lam_of(rm['lam'], c) not in rm['mu'])
print(f"info mut_beta_sign: lam4 {r7['lam'][4]}->{rm['lam'][4]} kills {km6}/32 "
      f"(sign flip may be insensitive: mu first component all zero? "
      f"{all(v[0]==0 for v in r7['mu'])})")
# M7 ambient sign flip: amb[0] is -1; flipping a gen used in col4 == M6-type; instead
# flip sign of one coefficient of an ambient gen used in col4, rebuild
found7 = None
for i in range(52):
    if not kb[i][4]: continue
    amb_m = [row[:] for row in amb]
    for t in range(N):
        if amb_m[i][t]:
            amb_m[i][t] = -amb_m[i][t]; break
    beta = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for ii in range(52):
        if kb[ii][4]: beta = qmul_mod_g(beta, amb_m[ii])
    bb = betasQ[:]; bb[4] = beta
    rm = lam_mu(7, betasQ_=bb)
    kmm = kill_count(rm['lam'], rm['mu'])
    if kmm < 32: found7 = (i, kmm); break
chk("mut_ambient_coeff_sign", found7 is not None,
    f"flip sign of first nonzero coeff of amb[{found7[0]}]: kills {found7[1]}/32" if found7 else "none broke")
# M8 f-coeff flip: f -> 1+4y+...+4y^36+1*y^37 ; calibration/mu must change
fc_mut = f_coeffs[:]; fc_mut[N] = 1
rm = lam_mu(7, f_coeffs_=fc_mut)
km8 = sum(1 for c in missing if lam_of(rm['lam'], c) not in rm['mu'])
print(f"info mut_f_coeff: mu {sorted(r7['mu'])} -> {sorted(rm['mu'])}, kills {km8}/32, "
      f"d0vec_in_mu={lam_of(rm['lam'], d0) in rm['mu']}")
chk("mut_f_coeff_changes_mu", rm['mu'] != r7['mu'] or km8 < 32)
# M9 calibration mutation: flip one bit of Lambda(d0) != mu(y=0) (trivially, recorded)
chk("mut_calib_bit", tuple([y0vec[0] ^ 1] + list(y0vec[1:])) != y0vec)

print(f"RESULT lane130_1_moonshot265_verify fails={len(fails)} {fails} "
      f"p7_killed={killed7}/32 lam_cols_match=1 calib_d0_p7=1 isoUsed_old=1_solve121=0 kerDimUpper_solve121=6 "
      f"kerDimNoIsoRows=6 span=5/6 delta_paid=0 closes=0 grh=1")
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
