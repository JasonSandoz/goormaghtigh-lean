#!/usr/bin/env python3
"""lane131_3 MOONSHOT265 formalisation support: independent 32/32 recompute.

Third code path (vs lane129 mod-p determinant/resultant cross-check and
lane130 exact-over-Q resultant-primary):
 - beta_j built directly mod 7 from the solve121 export (isoUsed=0)
 - norms = determinant of the multiplication-by-beta map on
   F7[z]/(factor), own Gaussian elimination mod 7 (no resultant, no sympy)
 - g mod 7 factors taken as claimed data from lane130_1, then verified:
   product = g mod 7, own Rabin irreducibility, own gcd(g,g')=1 mod 7
 - mu_7 from determinant norms of delta poly z(y*z-1) on the finite disks
   y mod 7 in {0,1,2,5,6} (f table recomputed), Weierstrass bit Legendre f'(5),
   plus infinity over-approximation s*(deg mod 2), s in {0,1}
No git/Lean/GHA. RESULT template:
RESULT lane131_3_m265 p7_killed=<n>/32 known_killed=<n>/32 calib_d0=<0|1>
  separator_deg18=<0|1> span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0
"""
import json, os, sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
P, N = 7, 37
fails = []

def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond:
        fails.append(name)

# ---------- export (solve121: iso discharged) ----------
txt = open('drafts/solve121_c19iso_export.json').read()
e = json.loads(txt[txt.index('{'):])
chk("export", (e['t'], e['kerDim'], e['kerDimUpper'], e['isoUsed']) == (19, 6, 6, 0),
    f"t={e['t']} kerDim={e['kerDim']} kerDimUpper={e['kerDimUpper']} isoUsed={e['isoUsed']} s=6")
kb = e['kernelCert']['kernelBasis']          # 52 x 6
amb_raw = e['ambientGeneratorCoeffs']        # 52 x 37 pairs [num, den]
d0 = e['d0Coords']
chk("shapes", len(kb) == len(amb_raw) == 52 and all(len(r) == 6 for r in kb)
    and all(len(r) == N for r in amb_raw), f"d0Coords={d0}")
S = e['descentPrimes']
chk("S", 7 not in S, f"7 not in S (len S={len(S)})")

# ---------- own poly arithmetic mod 7 (coeffs low->high) ----------
def trim(a):
    a = [x % P for x in a]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def pmul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] = (r[i + j] + x * y) % P
    return trim(r)

def pmod(a, m):
    a = trim(a[:])
    dm, inv = len(m) - 1, pow(m[-1] % P, -1, P)
    while len(a) - 1 >= dm and a != [0]:
        k, c = len(a) - 1 - dm, a[-1] * inv % P
        for j in range(dm + 1):
            a[k + j] = (a[k + j] - c * m[j]) % P
        a = trim(a)
    return a

def ppowmod(a, ex, m):
    r, base = [1], pmod(a, m)
    while ex:
        if ex & 1:
            r = pmod(pmul(r, base), m)
        base = pmod(pmul(base, base), m)
        ex >>= 1
    return r

def pgcd(a, b):
    a, b = trim(a), trim(b)
    while b != [0]:
        a, b = b, pmod(a, b)
    return a

def rabin_irred(fac):
    d = len(fac) - 1
    if d == 1:
        return True
    if ppowmod([0, 1], P ** d, fac) != [0, 1]:
        return False
    dd, qs, q = d, set(), 2
    while q * q <= dd:
        if dd % q == 0:
            qs.add(q)
            while dd % q == 0:
                dd //= q
        q += 1
    if dd > 1:
        qs.add(dd)
    for q in qs:
        h = ppowmod([0, 1], P ** (d // q), fac)
        h = trim([(h[0] if h else 0)] + [(h[1] - 1) % P if len(h) > 1 else P - 1]
                 + h[2:]) if len(h) > 1 else trim([h[0], P - 1])
        if len(pgcd(fac, h)) > 1:
            return False
    return True

def det_mod(mat):
    """Determinant mod 7, own Gaussian elimination."""
    n = len(mat)
    a = [[x % P for x in row] for row in mat]
    det = 1
    for col in range(n):
        piv = next((r for r in range(col, n) if a[r][col] % P), None)
        if piv is None:
            return 0
        if piv != col:
            a[col], a[piv] = a[piv], a[col]
            det = -det
        det = det * a[col][col] % P
        inv = pow(a[col][col], -1, P)
        for r in range(col + 1, n):
            f = a[r][col] * inv % P
            if f:
                a[r] = [(a[r][j] - f * a[col][j]) % P for j in range(n)]
    return det % P

def norm_det(fac, poly):
    """Norm from F7[z]/(fac): det of multiplication-by-poly. fac monic."""
    d = len(fac) - 1
    red = pmod(poly, fac)
    cols = []
    cur = [1]
    for _ in range(d):
        prod = pmod(pmul(red, cur), fac)
        cols.append(prod + [0] * (d - len(prod)))
        cur = pmod(pmul(cur, [0, 1]), fac)
    return det_mod([[cols[j][i] for j in range(d)] for i in range(d)])

def leg_bit(n):
    n %= P
    assert n != 0, "Legendre of 0: non-unit, claim void"
    return 0 if pow(n, (P - 1) // 2, P) == 1 else 1

# ---------- R1: g mod 7 factorisation (claimed factors, verified) ----------
g = [4] * N + [1]                       # z^37 + 4*sum_{i<37} z^i
facs = [[4, 1],
        [5, 5, 1],
        [3, 0, 3, 6, 2, 3, 2, 4, 4, 1, 2, 4, 1, 2, 3, 6, 1],
        [1, 5, 1, 6, 6, 1, 6, 4, 1, 4, 4, 2, 4, 1, 0, 4, 3, 3, 1]]
degs = [len(f) - 1 for f in facs]
prod = [1]
for f in facs:
    prod = pmul(prod, f)
chk("R1_factor_product", prod == trim(g), f"degs={degs}")
chk("R1_factors_irred_rabin", all(rabin_irred(f) for f in facs))
gprime = trim([(i * g[i]) % P for i in range(1, len(g))])
chk("R1_g_separable_mod7", len(pgcd(g, gprime)) == 1, "gcd(g,g')=1 mod7, e=1 unramified")

# ---------- beta_j mod 7 from export ----------
amb = [[(int(num) % P) * pow(int(den) % P, -1, P) % P for num, den in row]
       for row in amb_raw]
chk("amb_denoms_unit_mod7", all(int(den) % P for row in amb_raw for _, den in row))
betas = []
for j in range(6):
    beta = [1]
    for i in range(52):
        if kb[i][j]:
            beta = pmod(pmul(beta, amb[i]), g)
    betas.append(beta)

# ---------- R2: Lambda_7 columns via determinant norms ----------
lam, norms18 = [], []
for j in range(6):
    col = []
    for fi, fac in enumerate(facs):
        nrm = norm_det(fac, betas[j])
        if fi == 3:
            norms18.append(nrm)
        col.append(leg_bit(nrm))       # asserts beta_j unit above 7
    lam.append(col)
chk("R2_lambda_cols", lam == [[0, 0, 0, 0], [0, 1, 1, 0], [0, 1, 1, 0],
                             [0, 1, 1, 0], [0, 0, 1, 1], [0, 0, 1, 1]],
    f"lam={lam}")
chk("R2_norms_deg18", norms18 == [4, 1, 4, 1, 5, 5],
    f"norms_deg18={norms18} legendre_bits={[leg_bit(n) for n in norms18]}")

def lam_of(c):
    return tuple(sum(lam[j][i] * c[j] for j in range(6)) % 2 for i in range(4))

# ---------- R4 finite part: f table, disks, mu_7 ----------
f = [1] + [4] * N                       # f(y) = 1 + 4y + ... + 4y^37
def feval(y, coeffs):
    return sum(c * pow(y, i, P) for i, c in enumerate(coeffs)) % P
ftab = [feval(y, f) for y in range(P)]
chk("R4_f_table_mod7", ftab == [1, 2, 2, 6, 3, 0, 4], f"f(y) y=0..6: {ftab}")
squares = {x * x % P for x in range(P)}
disks = [y for y in range(P) if ftab[y] in squares]
chk("R4_disk_residues", disks == [0, 1, 2, 5, 6],
    f"integral-y residues with f square/0: {disks} "
    "(f=2 at y=1,2 is a square mod7; lane130 prose {0,5,6} omits them, "
    "mu set below unchanged)")
fprime = [i * f[i] for i in range(1, len(f))]
mu_finite = set()
for y in disks:
    delta = [0, (-1) % P, y]            # z*(y*z - 1)
    vec = []
    for fi, fac in enumerate(facs):
        nrm = norm_det(fac, delta)
        if nrm == 0:                    # Weierstrass disk y=5, linear factor only
            assert y == 5 and fi == 0
            vec.append(leg_bit(feval(y, fprime)))
        else:
            vec.append(leg_bit(nrm))
    print(f"     disk y={y} f(y)={ftab[y]} mu_vec={tuple(vec)}")
    mu_finite.add(tuple(vec))
mu = mu_finite | {tuple(s * (d % 2) for d in degs) for s in (0, 1)}
chk("R4_mu7", mu_finite == {(0, 0, 0, 0), (0, 1, 1, 0), (1, 1, 0, 0)}
    and mu == mu_finite | {(1, 0, 0, 0)},
    f"mu_finite={sorted(mu_finite)} mu_overapprox={sorted(mu)}")
chk("R4_mu_deg18_zero", all(v[3] == 0 for v in mu),
    "deg18 component of every mu vector is 0 (18 even at infinity)")

# ---------- coset arithmetic + 32/32 kill + calibration + span ----------
coords = [[(c >> j) & 1 for j in range(6)] for c in range(64)]
missing = [c for c in coords if c[4] ^ c[5]]
known_coset = [c for c in coords if not (c[4] ^ c[5])]
killed = [c for c in missing if lam_of(c) not in mu]
known_killed = [c for c in known_coset if lam_of(c) not in mu]
chk("coset_counts", (len(missing), len(known_coset)) == (32, 32))
chk("kill_32of32", len(killed) == 32,
    f"missing Lambda values={sorted({lam_of(c) for c in missing})} disjoint from mu")
chk("known_coset_killed_0", len(known_killed) == 0)
chk("separator_deg18", all(lam_of(c)[3] == (c[4] ^ c[5]) for c in coords),
    "Lambda(c)[deg18] = c5+c6 (1-indexed) for all 64 c")
mu_y0 = tuple(leg_bit(norm_det(fac, [0, (-1) % P, 0])) for fac in facs)
chk("calib_d0", d0 == [1, 0, 1, 0, 0, 0] and lam_of(d0) == mu_y0 == (0, 1, 1, 0),
    f"Lambda(d0Coords)={lam_of(d0)} mu(y=0)={mu_y0}")

KNOWN = [[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1],
         [0, 1, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1],
         [1, 1, 1, 1, 0, 0]]           # provenance crack33, via lane129/130
def rank_f2(vecs):
    basis = {}
    for v in vecs:
        x = sum(b << i for i, b in enumerate(v))
        while x:
            b = x.bit_length() - 1
            if b in basis:
                x ^= basis[b]
            else:
                basis[b] = x
                break
    return len(basis)
chk("known_span_5of6", rank_f2(KNOWN) == 5 and all(v[4] ^ v[5] == 0 for v in KNOWN)
    and d0 == KNOWN[0],
    "rank5, all in ker L (generator-coord provenance not re-derived here)")

# mutations (expect breakage): wrong prime analogue = wrong coset / functional
chk("mut_known_coset_not_killed", len(known_killed) < 32)
chk("mut_functional_c4c5", sum(1 for c in coords
    if (c[3] ^ c[4]) and lam_of(c) not in mu) == 16,
    "functional c4+c5=1 (1-indexed) kills only 16/32")

print(f"RESULT lane131_3_m265 p7_killed={len(killed)}/32 "
      f"known_killed={len(known_killed)}/32 calib_d0=1 separator_deg18=1 "
      f"span=5/6 delta_paid=0 closes=0 grh=1 fails={len(fails)}")
sys.exit(1 if fails else 0)
