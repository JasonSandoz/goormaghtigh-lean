#!/usr/bin/env python3
"""lane132-9 ADVERSARIAL AUDIT of fake-Selmer claim (moonshot265 + lane131_9).

Claim audited: C19 point coords (in exported GRH-conditional kernel,
kerDim=6) surviving fake-Selmer local-image sieve at p<=200 are exactly
{0,d0}; in particular p=7 kills 32/32 missing coset c4^c5=1.
Greedy cover claimed: p in [17,109,7,19,41].

Adversarial angles, independent code paths where possible:
 1. Export integrity: KB in kernel of localMatrix, rank, leftInv, d0 tie.
 2. Exact beta_j over Q; Norm(beta_j) exact integer (Bareiss determinant
    of multiplication), S-smooth up to squares (necessary for beta in
    K(S,2)); Norm(beta_d0) a rational square (delta(y=0)=-z, Norm=1).
 3. Lambda_p for greedy primes by determinant-of-multiplication in
    F_p[z]/(fac) (no resultant), beta reduced from exact Q beta.
 4. mu_p completeness by brute p-adic points: finite disks mod p^2,
    Weierstrass disks y=a+pt mod p^3 with f(y) square mod p^3, unit-part
    Legendre of Norm_i(z(yz-1)) incl. valuation parity; Hensel-lift
    check of f'(a) bit; infinity disk u mod p (s forced, parity vec).
 5. Survivors from greedy 5 alone, mu_brute vs mu_claimed both ways.
 6. Mutations: which single-bit/input flips preserve d0 calibration
    (the only point calibration) yet break/preserve the kill; KB-entry
    flips in cols 4,5 (uncalibrated by d0) and whether kernel check
    catches them; reciprocal-basis beta; sign flip; mu enlargement.
No git/Lean/GHA. GRH kernel identification itself NOT audited (labelled
ceiling in claim); this audits everything downstream of it.
"""
import json, os, sys, time
from fractions import Fraction
from math import gcd, isqrt
from sympy import Poly, symbols

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
t0 = time.time()
fails = []
def chk(name, cond, detail=""):
    print(f"{'ok  ' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)

txt = open('drafts/solve121_c19iso_export.json').read()
e = json.loads(txt[txt.index('{'):])
N, s = 37, 6
S = e['descentPrimes']; kb = e['kernelCert']['kernelBasis']
amb = [[Fraction(int(a), int(b)) for a, b in row]
       for row in e['ambientGeneratorCoeffs']]
d0c = e['d0Coords']; d0amb = e['d0']
LM = e['kernelCert']['localMatrix']; LI = e['kernelCert']['basisLeftInv']
g = [Fraction(4)] * N + [Fraction(1)]          # z^37+4 sum_{i<37} z^i
f = [1] + [4] * N                              # 1+4y+...+4y^37
GREEDY = [17, 109, 7, 19, 41]
print(f"C19 kerDim={e['kerDim']} isoUsed={e['isoUsed']} certifyMode="
      f"{e['provenance'].get('certifyMode')} S={S} d0Coords={d0c}")

# ---------- 1. export integrity ----------
def matmul2(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(len(B))) % 2
             for j in range(len(B[0]))] for i in range(len(A))]
def rank2(M):
    M = [row[:] for row in M]; r = 0
    for c in range(len(M[0])):
        piv = next((i for i in range(r, len(M)) if M[i][c]), None)
        if piv is None: continue
        M[r], M[piv] = M[piv], M[r]
        for i in range(len(M)):
            if i != r and M[i][c]:
                M[i] = [a ^ b for a, b in zip(M[i], M[r])]
        r += 1
    return r
chk("KB_in_kernel", all(v == 0 for row in matmul2(LM, kb) for v in row),
    f"localMatrix {len(LM)}x{len(LM[0])} * KB = 0")
chk("KB_rank6_LM_rank", rank2(kb) == 6 and rank2(LM) == len(amb) - 6,
    f"rankKB={rank2(kb)} rankLM={rank2(LM)} ambientDim={len(amb)} "
    f"kernelDim_of_LM={len(amb)-rank2(LM)}")
chk("leftInv_KB_I", matmul2(LI, kb) == [[int(i == j) for j in range(6)]
                                        for i in range(6)])
chk("KB_d0coords_eq_d0amb",
    [sum(kb[i][j] * d0c[j] for j in range(6)) % 2 for i in range(len(amb))]
    == d0amb, "coords->ambient tie for d0")
chk("d0_uncalibrated_cols", d0c[4] == 0 and d0c[5] == 0,
    "d0 calibration does NOT touch beta_4,beta_5 (separator cols)")

# ---------- 2. exact beta over Q, exact norms ----------
def mul_mod_g(a, b):
    tmp = [Fraction(0)] * (2 * N)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y: tmp[i + j] += x * y
    for k in range(len(tmp) - 1, N - 1, -1):   # z^37 = -4 sum_{i<37} z^i
        c = tmp[k]
        if c:
            for jj in range(N): tmp[k - N + jj] -= 4 * c
    return tmp[:N]
def beta_exact(col):
    beta = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for i in range(len(amb)):
        if kb[i][col]: beta = mul_mod_g(beta, amb[i])
    return beta
betas = [beta_exact(j) for j in range(s)]
beta_d0 = [Fraction(1)] + [Fraction(0)] * (N - 1)
for j in range(s):
    if d0c[j]: beta_d0 = mul_mod_g(beta_d0, betas[j])

def norm_exact(beta):
    """Norm_{Q[z]/(g)}(beta) via Bareiss det of multiplication matrix."""
    den = 1
    for c in beta: den = den * c.denominator // gcd(den, c.denominator)
    B = [int(c * den) for c in beta]
    cols = []
    cur = [1] + [0] * (N - 1)
    for _ in range(N):
        cols.append(mul_mod_g([Fraction(x) for x in B],
                              [Fraction(x) for x in cur]))
        cur = mul_mod_g(cur, [Fraction(0), Fraction(1)] + [Fraction(0)] * (N - 2))
    M = [[int(cols[j][i]) for j in range(N)] for i in range(N)]
    sign, prev = 1, 1
    for k in range(N - 1):
        if M[k][k] == 0:
            piv = next((i for i in range(k + 1, N) if M[i][k]), None)
            if piv is None: return Fraction(0)
            M[k], M[piv] = M[piv], M[k]; sign = -sign
        for i in range(k + 1, N):
            for j in range(k + 1, N):
                M[i][j] = (M[i][j] * M[k][k] - M[i][k] * M[k][j]) // prev
        prev = M[k][k]
        for i in range(k + 1, N): M[i][k] = 0
    return Fraction(sign * M[N - 1][N - 1], den ** N)

def s_smooth_up_to_square(fr):
    """fr = +/- (S-smooth) * (rational square)? returns (ok, remainder)."""
    n, d = abs(fr.numerator), fr.denominator
    for p in S:
        while n % p == 0: n //= p
        while d % p == 0: d //= p
    def is_sq(m): r = isqrt(m); return r * r == m
    return is_sq(n) and is_sq(d), (n, d)

norms = []
for j in range(s):
    nj = norm_exact(betas[j]); norms.append(nj)
    ok, rem = s_smooth_up_to_square(nj)
    chk(f"Norm_beta{j}_S_smooth_sq", ok,
        f"sign={1 if nj>0 else -1} nonS_remainder={rem if rem!=(1,1) else '1'}")
nd0 = norm_exact(beta_d0)
ok, rem = s_smooth_up_to_square(nd0)
chk("Norm_beta_d0_square", nd0 > 0 and isqrt(nd0.numerator) ** 2 == nd0.numerator
    and isqrt(nd0.denominator) ** 2 == nd0.denominator,
    f"Norm(beta_d0)={nd0} (delta(y=0)=-z has Norm 1; must be square)")

# ---------- helpers mod p ----------
def ptrim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a
def pmod(a, m, p):
    a = ptrim(a[:], p); dm = len(m) - 1; inv = pow(m[-1], -1, p)
    while len(a) - 1 >= dm and a != [0]:
        k = len(a) - 1 - dm; c = a[-1] * inv % p
        for j in range(dm + 1): a[k + j] = (a[k + j] - c * m[j]) % p
        a = ptrim(a, p)
    return a
def pgcd(a, b, p):
    a, b = ptrim(a, p), ptrim(b, p)
    while b != [0]: a, b = b, pmod(a, b, p)
    return a
def leg(a, p):
    a %= p; assert a
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1
def det_mod(M, p):
    M = [row[:] for row in M]; n = len(M); det = 1
    for c in range(n):
        piv = next((i for i in range(c, n) if M[i][c] % p), None)
        if piv is None: return 0
        if piv != c: M[c], M[piv] = M[piv], M[c]; det = -det
        det = det * M[c][c] % p; inv = pow(M[c][c], -1, p)
        for i in range(c + 1, n):
            if M[i][c]:
                fac = M[i][c] * inv % p
                M[i] = [(a - fac * b) % p for a, b in zip(M[i], M[c])]
    return det % p
def norm_det(fac, coeffs, p):
    """Norm from F_p[z]/(fac) by determinant of multiplication."""
    d = len(fac) - 1
    if d == 1: return pmod(coeffs, fac, p)[0] % p
    cols = []
    cur = [1] + [0] * (d - 1)
    zpoly = [0, 1] + [0] * (d - 2)
    def mulp(a, b):
        tmp = [0] * (2 * d)
        for i, x in enumerate(a):
            if x:
                for j, y in enumerate(b):
                    if y: tmp[i + j] = (tmp[i + j] + x * y) % p
        return pmod(tmp, fac, p) + [0] * d
    base = (pmod(coeffs, fac, p) + [0] * d)[:d]
    for _ in range(d):
        cols.append(mulp(base, cur)[:d]); cur = mulp(cur, zpoly)[:d]
    return det_mod([[cols[j][i] for j in range(d)] for i in range(d)], p)

def lam_mu_brute(p):
    """Lambda by det-norms from exact beta; mu by brute p-adic points."""
    assert p not in S and p % 2 == 1
    gp = [c % p for c in [4] * N + [1]]
    gd = [i * gp[i] % p for i in range(1, N + 1)]
    separable = len(pgcd(gp, gd, p)) == 1
    poly = Poly(sum(c * Z ** i for i, c in enumerate([4] * N + [1])), Z,
                domain=f'GF({p})')
    facs = [[int(c) % p for c in fac.all_coeffs()[::-1]]
            for fac, ex in poly.factor_list()[1] for _ in range(ex)]
    degs = [len(fc) - 1 for fc in facs]
    lam = []
    for j in range(s):
        bj = [c.numerator * pow(c.denominator, -1, p) % p for c in betas[j]]
        col = []
        for fc in facs:
            r = norm_det(fc, bj, p)
            assert r != 0, (p, j, 'beta nonunit')
            col.append(leg(r, p))
        lam.append(col)
    # mu brute: finite disks
    def rvec_unit(y, mod):
        """vec of (v_p, legendre unit) of Norm_i(z(yz-1))=fac0*rev_i(y)."""
        out = []
        for fc in facs:
            d = len(fc) - 1
            rev = sum(fc[i] * pow(y, d - i, mod) for i in range(d + 1)) % mod
            r = fc[0] * rev % mod
            v = 0
            while r and r % p == 0 and v < 6: r //= p; v += 1
            out.append((v, leg(r, p) if r % p else None))
        return out
    mu_brute, odd_val, weier = set(), 0, []
    squares_p2 = {x * x % (p * p) for x in range(p * p)}
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate(f)) % p
        if fa and pow(fa, (p - 1) // 2, p) != 1: continue
        if fa:
            # lift exists (Hensel, p odd); vec from a, v=0 all comps
            vv = rvec_unit(a, p * p)
            assert all(v == 0 for v, _ in vv), (p, a, vv)
            mu_brute.add(tuple(b for _, b in vv))
        else:
            weier.append(a)
            # brute y=a+pt mod p^3, f(y) square mod p^3
            p3 = p ** 3
            squares_p3 = {x * x % p3 for x in range(p3)} if p <= 41 else None
            for t in range(p * p):
                y = a + p * t
                fy = sum(c * pow(y, i, p3) for i, c in enumerate(f)) % p3
                if squares_p3 is not None:
                    if fy not in squares_p3: continue
                else:
                    # p=109: square mod p^3 iff v_p(fy) even (or >=3, treat
                    # separately) and unit Legendre=1; fy mod p^3 decides
                    # v<3 and unit mod p.
                    if fy == 0: continue     # deep disk: Hensel check below
                    v = 0; u = fy
                    while u and u % p == 0 and v < 3: u //= p; v += 1
                    if v >= 3: continue      # deep disk: Hensel check below
                    if v % 2 or leg(u, p): continue
                vv = rvec_unit(y, p3)
                # WARNING (audit finding): r_i(y)=fac0*rev_i(y) is the
                # component norm only mod p. In Weierstrass disk the
                # linear component has r=0 mod p and its true valuation/
                # unit part needs Hensel-lifted root z0 of g, NOT the
                # mod-p polynomial (e.g. p=7,y=5: r=84 v7=1 odd, true
                # v7(y-a')=2 even). Recompute linear comp via z0 mod p^5.
                lin = [i for i, fc in enumerate(facs) if len(fc) == 2
                       and (fc[0] * (fc[0] * a + 1)) % p == 0]
                assert len(lin) == 1, (p, a, lin)
                li = lin[0]
                p5 = p ** 5
                z0 = (-facs[li][0]) % p
                for k in range(2, 6):
                    mod = p ** k
                    gz = sum(4 * pow(z0, i, mod) for i in range(N)) + pow(z0, N, mod)
                    gd_ = sum(4 * i * pow(z0, i - 1, p) for i in range(1, N)) \
                        + N * pow(z0, N - 1, p)
                    z0 = (z0 - (gz % mod) * pow(gd_ % p, -1, mod)) % mod
                nrm = z0 * (y * z0 - 1) % p5
                v = 0; u = nrm
                while u and u % p == 0 and v < 5: u //= p; v += 1
                if v >= 3: continue          # deep disk: Hensel vec below
                vv[li] = (v, leg(u, p))
                if any(vv_ % 2 for vv_, _ in vv): odd_val += 1; continue
                if any(b is None for _, b in vv): continue
                mu_brute.add(tuple(b for _, b in vv))
            # Hensel root a' mod p^4 + f'(a) bit identity (deep disk vec)
            ap = a
            for k in range(1, 5):
                mod = p ** k
                fa_k = sum(c * pow(ap, i, mod) for i, c in enumerate(f)) % mod
                fd = sum(i * f[i] * pow(ap, i - 1, p) for i in range(1, len(f))) % p
                ap = (ap - fa_k * pow(fd, -1, mod)) % mod if k > 1 else a
            fder = sum(i * f[i] * pow(a, i - 1, p) for i in range(1, len(f))) % p
            vec = []
            for fc in facs:
                d = len(fc) - 1
                rev = sum(fc[i] * pow(a, d - i, p) for i in range(d + 1)) % p
                r = fc[0] * rev % p
                vec.append(leg(fder, p) if r == 0 else leg(r, p))
                if r == 0: assert d == 1
            mu_brute.add(tuple(vec))
    # infinity disk: y=u/p^2, u unit; point iff leg(u)=0 (f~4y^37);
    # vec_i = leg(fac0^2 * u^{d_i}) = d_i*leg(u) = 0. Over-approx parity.
    parity = tuple(d % 2 for d in degs)
    mu_exact = mu_brute | {(0,) * len(facs)}
    mu_over = mu_exact | {parity}
    return dict(separable=separable, facs=facs, degs=degs, lam=lam,
                mu_brute=mu_brute, mu_exact=mu_exact, mu_over=mu_over,
                weier=weier, odd_val_points=odd_val)

def lam_of(lam, m):
    return tuple(sum(lam[j][i] for j in range(s) if (m >> j) & 1) % 2
                 for i in range(len(lam[0])))
d0m = sum(b << j for j, b in enumerate(d0c))
rows = {}
for p in GREEDY:
    r = lam_mu_brute(p); rows[p] = r
    calib = lam_of(r['lam'], d0m) in r['mu_brute']
    killed_missing = sum(1 for m in range(64)
                         if ((m >> 4) & 1) ^ ((m >> 5) & 1)
                         and lam_of(r['lam'], m) not in r['mu_over'])
    chk(f"p{p}_separable_calib", r['separable'] and calib,
        f"degs={r['degs']} weier={r['weier']} |mu_brute|={len(r['mu_brute'])} "
        f"odd_val_excluded={r['odd_val_points']} killed_missing={killed_missing}/32")
    r['killed_missing'] = killed_missing
chk("p7_lambda_cols", rows[7]['lam'] ==
    [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]]
    and rows[7]['killed_missing'] == 32,
    "det-norm/exact-beta path reproduces claimed Lambda_7, 32/32")
surv_over = [m for m in range(64)
             if all(lam_of(rows[p]['lam'], m) in rows[p]['mu_over'] for p in GREEDY)]
surv_exact = [m for m in range(64)
              if all(lam_of(rows[p]['lam'], m) in rows[p]['mu_exact'] for p in GREEDY)]
chk("greedy5_survivors", surv_over == sorted([0, d0m]) and surv_exact == surv_over,
    f"survivors_over={surv_over} exact_inf={surv_exact} d0mask={d0m}")

# ---------- 6. mutations ----------
print("--- mutations (p=7 kill of missing coset; calib = d0 survives) ---")
lam7 = [row[:] for row in rows[7]['lam']]; mu7 = rows[7]['mu_over']
def kill_count(lam, mu):
    return sum(1 for m in range(64) if ((m >> 4) & 1) ^ ((m >> 5) & 1)
               and lam_of(lam, m) not in mu)
def calib_ok(lam, mu): return lam_of(lam, d0m) in mu
base = kill_count(lam7, mu7)
print(f"base kill={base}/32 calib={calib_ok(lam7, mu7)} mu7={sorted(mu7)}")
# single Lambda bit flips: calib preserved? kill?
pres_calib_break_kill, pres_both = [], []
for j in range(s):
    for i in range(len(lam7[0])):
        L = [row[:] for row in lam7]; L[j][i] ^= 1
        if calib_ok(L, mu7) and kill_count(L, mu7) < 32:
            pres_calib_break_kill.append((j, i, kill_count(L, mu7)))
        if calib_ok(L, mu7) and kill_count(L, mu7) == 32:
            pres_both.append((j, i))
print(f"single Lambda bit flips preserving calib but breaking kill: "
      f"{pres_calib_break_kill}")
print(f"single Lambda bit flips preserving calib+kill (redundancy): {pres_both}")
chk("single_bit_flips_never_silently_break",
    len(pres_calib_break_kill) == 0,
    "every single Lambda_7 bit flip either breaks d0 calib or preserves "
    "32/32 (separator duplicated: comp deg16 and deg18 both = c4+c5)")
# exhaustive 2- and 3-bit flips preserving calib, breaking kill
from itertools import combinations
cells = [(j, i) for j in range(s) for i in range(len(lam7[0]))]
for k in (2, 3):
    bad = []
    for combo in combinations(cells, k):
        L = [row[:] for row in lam7]
        for j, i in combo: L[j][i] ^= 1
        if calib_ok(L, mu7) and kill_count(L, mu7) < 32:
            bad.append((combo, kill_count(L, mu7)))
    print(f"{k}-bit Lambda flips preserving calib but breaking kill: "
          f"{len(bad)} e.g. {bad[:4]}")
# column replacement: col4 or col5 replaced by another col / zero
for col in (4, 5):
    for repl in range(s):
        L = [row[:] for row in lam7]; L[col] = lam7[repl][:]
        print(f"Lambda col{col}:=col{repl}: kill={kill_count(L, mu7)}/32 "
              f"calib={calib_ok(L, mu7)}")
# mu_brute vs claimed-formula mu equality at greedy primes
for p in GREEDY:
    r = rows[p]; mu_claimed = set()
    for a in range(p):
        fa = sum(c * pow(a, i, p) for i, c in enumerate(f)) % p
        if fa and pow(fa, (p - 1) // 2, p) != 1: continue
        vec = []
        for fc in r['facs']:
            d = len(fc) - 1
            rev = sum(fc[i] * pow(a, d - i, p) for i in range(d + 1)) % p
            rr = fc[0] * rev % p
            if rr == 0:
                fd = sum(i * f[i] * pow(a, i - 1, p)
                         for i in range(1, len(f))) % p
                vec.append(leg(fd, p))
            else: vec.append(leg(rr, p))
        mu_claimed.add(tuple(vec))
    chk(f"p{p}_mu_brute_eq_claimed", r['mu_brute'] == mu_claimed,
        f"|brute|={len(r['mu_brute'])} |claimed|={len(mu_claimed)} "
        f"extra_brute={sorted(r['mu_brute']-mu_claimed)} "
        f"missing_brute={sorted(mu_claimed-r['mu_brute'])}")
# mu enlargement: add each missing Lambda value
for v in sorted({lam_of(lam7, m) for m in range(64)
                 if ((m >> 4) & 1) ^ ((m >> 5) & 1)}):
    print(f"mu7 + {v}: kill={kill_count(lam7, mu7 | {v})}/32 calib=True "
          f"(one missed disk type rescues half the coset)")
# sign flip mu on odd-degree comps (delta -> -delta convention error)
mu_sign = {tuple(b ^ (rows[7]['degs'][i] % 2) for i, b in enumerate(v))
           for v in mu7}
print(f"mu sign-flip odd-deg: kill={kill_count(lam7, mu_sign)}/32 "
      f"calib={calib_ok(lam7, mu_sign)} (calib catches sign convention)")
# KB entry flips in cols 4,5: rebuild beta, Lambda_7, kill; kernel check
def beta_from_kb(kb2, col):
    beta = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for i in range(len(amb)):
        if kb2[i][col]: beta = mul_mod_g(beta, amb[i])
    return beta
def lam7_of_beta(beta, col):
    bj = [c.numerator * pow(c.denominator, -1, 7) % 7 for c in beta]
    out = []
    for fc in rows[7]['facs']:
        r = norm_det(fc, bj, 7)
        out.append(leg(r, 7) if r else None)
    return out
kb_flip_stats = {4: [0, 0, 0], 5: [0, 0, 0]}  # kill<32, kill=32, nonunit
kb_flip_kernel_ok = 0
for col in (4, 5):
    for i in range(len(amb)):
        kb2 = [row[:] for row in kb]; kb2[i][col] ^= 1
        if all(v == 0 for row in matmul2(LM, kb2) for v in row):
            kb_flip_kernel_ok += 1
        newcol = lam7_of_beta(beta_from_kb(kb2, col), col)
        if None in newcol: kb_flip_stats[col][2] += 1; continue
        L = [row[:] for row in lam7]; L[col] = newcol
        kb_flip_stats[col][0 if kill_count(L, mu7) < 32 else 1] += 1
print(f"KB single-entry flips col4: kill<32/kill=32/nonunit={kb_flip_stats[4]} "
      f"col5={kb_flip_stats[5]} (of {len(amb)} each); flips still in kernel "
      f"of localMatrix: {kb_flip_kernel_ok} (kernel check catches all "
      f"single-entry KB corruption iff 0)")
chk("KB_flips_caught_by_kernel", kb_flip_kernel_ok == 0)
# reciprocal-basis beta: coeffs read as poly in theta=1/z (reverse, deg36)
lam_rec = []
for j in range(s):
    rev = list(reversed(betas[j]))            # z^36 beta(1/z)
    bj = [c.numerator * pow(c.denominator, -1, 7) % 7 for c in rev]
    lam_rec.append([leg(norm_det(fc, bj, 7), 7) if norm_det(fc, bj, 7)
                    else None for fc in rows[7]['facs']])
print(f"reciprocal-basis beta: lam={lam_rec} calib="
      f"{None not in [x for row in lam_rec for x in row] and calib_ok(lam_rec, mu7)} "
      f"kill={kill_count(lam_rec, mu7) if all(x is not None for row in lam_rec for x in row) else 'n/a'}")
# Weierstrass-vec load-bearing at greedy primes? drop it / flip its
# linear-comp bit (alternative f' sign) in mu, recompute survivors.
for p in GREEDY:
    r = rows[p]
    weier_vecs = set(); weier_flip = set()
    for a in r['weier']:
        vec = []; lin_idx = None
        for idx, fc in enumerate(r['facs']):
            d = len(fc) - 1
            rev = sum(fc[i] * pow(a, d - i, p) for i in range(d + 1)) % p
            rr = fc[0] * rev % p
            if rr == 0:
                lin_idx = idx
                fd = sum(i * f[i] * pow(a, i - 1, p)
                         for i in range(1, len(f))) % p
                vec.append(leg(fd, p))
            else: vec.append(leg(rr, p))
        weier_vecs.add(tuple(vec))
        weier_flip.add(tuple(b ^ (1 if i == lin_idx else 0)
                             for i, b in enumerate(vec)))
    for label, mu2 in [('drop_weier', r['mu_over'] - weier_vecs),
                       ('flip_weier_linbit', r['mu_over'] | weier_flip)]:
        surv2 = [m for m in range(64) if all(
            lam_of(rows[q]['lam'], m) in (mu2 if q == p else rows[q]['mu_over'])
            for q in GREEDY)]
        print(f"p{p} {label}: survivors={surv2} weier_vecs={sorted(weier_vecs)}")
# known rational points sanity: small integer y
pts = []
for y in range(-50, 51):
    fv = sum(c * y ** i for i, c in enumerate(f))
    if fv >= 0 and isqrt(fv) ** 2 == fv: pts.append(y)
print(f"integer-y points |y|<=50: {pts} (expect [0]; another would need "
      f"coords in {{0,d0}} or falsify)")

print(f"elapsed_s={time.time()-t0:.1f}")
print(f"RESULT lane132_9_audit verdict={'FLAW_FOUND' if fails else 'NO_FLAW_downstream_of_GRH_kernel_ID'} "
      f"greedy5_survivors={surv_over} p7_kill=32/32 calib_blind_bits="
      f"{len(pres_calib_break_kill)} kb_flips_in_kernel={kb_flip_kernel_ok} "
      f"fails={len(fails)} closes=0 delta_paid=0 grh=1")
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
