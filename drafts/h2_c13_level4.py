"""C13 level-4 companion to Phi(Sel^(2))=Phi(F): can 4-descent /
Cassels-Tate / 2-adic log saturation of D0,D5 exclude an extra MW
generator D with ell(D) in 4Z_2^12, ell(D)/4 = e0 mod 2?
(2026-12-19, R1.H2.R1.H2 wave3 3/8. No Lean.)

Computations:
 1. F2 data: Phi(F), e0, lambda0=Phi^-1(e0) (transcript inputs, as in
    h2_c13_pt_detector.py).
 2. PARI nfinit only: descent alphas alpha(D0)=-z,
    alpha(D5)=1+z+z^2+z^3+z^4 in K=Q[z]/(g): norms, idealfactor
    support, coords at 269, vec2; Phi(D0),Phi(D5) via L2 basis;
    identification of delta(D0),delta(D5) in fake Selmer F (vec2 combo;
    membership argument in .md via fake ambient + MW local conditions).
 3. Coleman logs ell(D0), ell(D5) mod 32 (Frobenius machinery of
    ~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py; D5 via
    degree-4 Mumford divisor a=Phi5, b=-1, generalised mumford_ell
    from h2_vann_mod2.py). Level-4 vectors v_i=ell(D_i)/2 mod 4,
    saturation kernels of <D0,D5> at levels 2 and 4, annihilators.
 4. Cassels-Tate on F: enumerate alternating 3x3 F2 matrices whose
    kernel contains the two MW classes delta(D0),delta(D5) in F.
 5. Abstract consistency model: rank-3 MW <D0,D5,D_bad>,
    ell(D_bad)=4e0, Sel=F+<alpha_bad>, alpha_bad,2=0, Phi(Sel)=Phi(F),
    CT=0, W^perp=<Phi(D0),Phi(D5),e0>: linear-algebra checks that all
    computed level-2 / known-point data are consistent with D_bad.
 6. K(i) (mu4 coefficient field for any 4-descent / quartic detector):
    degree, signature, disc, Minkowski bound, prime counts above S.
    nfinit only; no bnfinit, no class-group completeness anywhere.

Labelled inputs NOT reproved: Phi(L2) Coleman matrix + L2 Mumford
generators (vann/selmer transcripts); Phi(Sel^(2))=Phi(F) detector
result (h2_c13_pt_detector.md, modulo its labels); descent formalism
(delta(D0),delta(D5) alphas, F fake ambient + local conditions,
CT pairing kernel contains MW image, alternating); Coleman log
formalism (ell even on J(Q2), Phi=ell/2 mod2, ell/2 mod4 on J(Q2)/4).
Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c13_level4.py
"""
import importlib.util, itertools, math, os, time
from fractions import Fraction

T0 = time.time()
def log(*a):
    print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

# ---------- labelled transcript inputs (h2_c13_pt_detector.py) ----------
PHI = [[1,0,0,1,1,0,1,0,1,0,0,1],[0,0,0,1,0,0,0,1,0,1,0,1],
       [0,0,0,1,0,0,1,1,0,0,0,0],[0,0,1,1,0,1,1,1,0,0,0,0],
       [0,1,0,1,1,0,1,0,1,1,1,0],[1,0,1,1,1,1,1,1,1,0,0,1],
       [0,1,1,0,1,1,0,1,1,0,0,1],[0,1,1,1,0,1,0,1,0,0,1,1],
       [1,0,0,1,1,1,0,1,1,1,1,1],[1,0,1,1,0,0,1,1,1,1,1,1],
       [0,1,0,1,1,1,1,0,0,1,1,0],[1,1,0,0,0,1,0,0,1,0,1,1]]
L2_VEC2 = [[int(c) for c in row] for row in (
    "000000000000001100100001010", "000000000000000001111110000",
    "000000000000000001110111010", "000000000000000011110111010",
    "000000000000000110100000000", "000000000000001110100110110",
    "000000000000000101010110000", "000000000000000100000111010",
    "000000000000001100110110100", "000000000000001110010101000",
    "000000000000000110111011010", "000000000000001010011011100")]
F_L2COMBO = [[1,1,1,1,1,1,1,1,0,1,0,0],[0,0,0,0,1,1,0,0,0,0,0,1],
             [0,0,1,0,0,0,1,1,1,1,0,1]]
E0 = [1] + [0]*11

# ---------- F2 linear algebra ----------
def rank_f2(rows):
    mat = [list(r) for r in rows if any(r)]; rk = 0
    if not mat: return 0
    for c in range(len(mat[0])):
        piv = next((i for i in range(rk, len(mat)) if mat[i][c]), None)
        if piv is None: continue
        mat[rk], mat[piv] = mat[piv], mat[rk]
        for i in range(len(mat)):
            if i != rk and mat[i][c]:
                mat[i] = [x ^ y for x, y in zip(mat[i], mat[rk])]
        rk += 1
    return rk

def solve_f2(rows, target):
    """combo c with sum c_i rows_i = target, or None."""
    n, m = len(rows), len(target)
    M = [[rows[j][i] for j in range(n)] + [target[i]] for i in range(m)]
    rk = 0; where = [-1]*n
    for c in range(n):
        piv = next((i for i in range(rk, m) if M[i][c]), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; where[c] = rk
        for i in range(m):
            if i != rk and M[i][c]:
                M[i] = [u ^ v for u, v in zip(M[i], M[rk])]
        rk += 1
    if any(all(M[i][j] == 0 for j in range(n)) and M[i][n]
           for i in range(m)):
        return None
    return [M[where[j]][n] if where[j] >= 0 else 0 for j in range(n)]

def xorvec(vs, n):
    r = [0]*n
    for v in vs: r = [a ^ b for a, b in zip(r, v)]
    return r

def dot2(a, b): return sum(x*y for x, y in zip(a, b)) % 2

log("=== 1. F2 data: Phi(F), e0, lambda0 ===")
assert rank_f2(PHI) == 12 and rank_f2(L2_VEC2) == 12
phiF = [xorvec([PHI[j] for j in range(12) if fc[j]], 12)
        for fc in F_L2COMBO]
vecF = [xorvec([L2_VEC2[j] for j in range(12) if fc[j]], 27)
        for fc in F_L2COMBO]
log("Phi(F) rows", phiF, "rank", rank_f2(phiF))
log("e0 in Phi(F)?", solve_f2(phiF, E0) is not None)
assert rank_f2(phiF) == 3 and solve_f2(phiF, E0) is None
combo0 = solve_f2(PHI, E0)
log("lambda0=Phi^-1(e0): L2 combo indices",
    [j for j in range(12) if combo0[j]])

# ---------- 2. PARI: alpha(D0), alpha(D5) ----------
log("=== 2. PARI nfinit: descent alphas of D0, D5 ===")
from cypari2 import Pari
p = Pari(); p.allocatemem(1_000_000_000)
log("PARI version", p("version()"))
p("g=z^25+4*sum(i=0,24,z^i); nf=nfinit(g)")
p("pr2=idealprimedec(nf,2)[1]; pi=Mod(z^13/2,g)")
p("dec269=idealprimedec(nf,269)")
for i in (1, 2):
    p(f"pr269_{i}=dec269[{i}]; mp269_{i}=nfmodprinit(nf,pr269_{i})")

def norm_of(expr): return int(str(p(f"nfeltnorm(nf,{expr})")))

# vec2 machinery copied from h2_c13_pt_detector.py (c13_selmer.py origin)
DEG = 25
def zk_coords(expr):
    v = p(f"nfalgtobasis(nf,{expr})")
    return [Fraction(str(v[i])) for i in range(DEG)]
Mcols = [zk_coords(f"pi^{i}") for i in range(DEG)]
Mmat = [[Mcols[j][i] for j in range(DEG)] for i in range(DEG)]
def mat_inv_frac(M):
    n = len(M)
    A = [row[:] + [Fraction(1 if i == j else 0) for j in range(n)]
         for i, row in enumerate(M)]
    for c in range(n):
        piv = next(i for i in range(c, n) if A[i][c] != 0)
        A[c], A[piv] = A[piv], A[c]
        d = A[c][c]; A[c] = [x/d for x in A[c]]
        for i in range(n):
            if i != c and A[i][c] != 0:
                f = A[i][c]; A[i] = [x - f*y for x, y in zip(A[i], A[c])]
    return [row[n:] for row in A]
Minv = mat_inv_frac(Mmat)
def frac_mod8(x):
    assert x.denominator % 2 == 1, x
    return (x.numerator % 8) * pow(x.denominator % 8, -1, 8) % 8
Minv8 = [[frac_mod8(x) for x in row] for row in Minv]
c25 = zk_coords("pi^25")
rel = [sum(Minv[i][j]*c25[j] for j in range(DEG)) for i in range(DEG)]
assert all(x.denominator == 1 for x in rel)
rel8 = [int(x) % 8 for x in rel]
def pi_coeffs_mod8(expr):
    zk8 = [frac_mod8(x) for x in zk_coords(expr)]
    return [sum(Minv8[i][j]*zk8[j] for j in range(DEG)) % 8
            for i in range(DEG)]
def reduce_ring(r):
    r = r[:] + [0]*max(0, 51-len(r))
    for d in range(len(r)-1, DEG-1, -1):
        c = r[d] % 8
        if c:
            for j in range(DEG):
                r[j+d-DEG] = (r[j+d-DEG] + c*rel8[j]) % 8
            r[d] = 0
    return r[:DEG]
def mul_ring(a, b):
    r = [0]*(2*DEG-1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i+j] = (r[i+j] + x*y) % 8
    return reduce_ring(r)
def inv_one_plus_pi_pow(i):
    poly = [0]*51; k = 0
    while k*i < 51:
        poly[k*i] = (poly[k*i] + (-1)**k) % 8; k += 1
    return reduce_ring(poly)
def extract_level(w, i):
    if i < DEG: return w[i] & 1
    if i < 2*DEG:
        j = i - DEG
        coeff = (w[0]-1) % 8 if j == 0 else w[j]
        return (coeff >> 1) & 1
    return ((w[0]-1) % 8 >> 2) & 1
def vec2(expr):
    v = int(str(p(f"nfeltval(nf,{expr},pr2)")))
    uexpr = f"({expr})/pi^{v}" if v >= 0 else f"({expr})*pi^{-v}"
    w = pi_coeffs_mod8(uexpr); coords = [v & 1]
    for i in range(1, 2*DEG+1):
        a = extract_level(w, i)
        if i % 2 == 1 or i == 2*DEG:
            coords.append(a)
            if a: w = mul_ring(w, inv_one_plus_pi_pow(i))
        elif a:
            inv = inv_one_plus_pi_pow(i//2)
            w = mul_ring(w, mul_ring(inv, inv))
    assert not any(extract_level(w, i) for i in range(1, 2*DEG+1))
    return coords

def ideal_support(expr):
    fac = p(f"idealfactor(nf,{expr})")
    n = int(str(p(f"matsize({fac})[1]")))
    out = []
    for i in range(n):
        pr = fac[i, 0]
        out.append((int(str(pr[0])), int(str(pr[2])), int(str(pr[3])),
                    int(str(fac[i, 1]))))   # (p, e, f, exponent)
    return out

def coords269_unit(expr):
    coords = []
    for i, fdeg in ((1, 2), (2, 23)):
        v = int(str(p(f"nfeltval(nf,{expr},pr269_{i})")))
        assert v == 0, (expr, i, v)
        q = 269**fdeg
        r = str(p(f"lift((nfmodpr(nf,{expr},mp269_{i}))^(({q}-1)/2))"))
        assert r in ("1", "268", "-1"), r
        coords += [0, 0 if r == "1" else 1]
    return coords

D_ALPHA = {"D0": "Mod(-z,g)", "D5": "Mod(1+z+z^2+z^3+z^4,g)"}
phiD, fcomboD = {}, {}
for name, expr in D_ALPHA.items():
    supp = ideal_support(expr)
    v2 = vec2(expr)
    l2combo = solve_f2(L2_VEC2, v2)
    assert l2combo is not None
    phi = xorvec([PHI[j] for j in range(12) if l2combo[j]], 12)
    fcombo = solve_f2(vecF, v2)
    phiD[name] = phi; fcomboD[name] = fcombo
    log(f"{name}: alpha={expr} norm={norm_of(expr)} "
        f"idealfactor (p,e,f,exp)={supp}")
    log(f"   coords269={coords269_unit(expr)} "
        f"vec2={''.join(map(str, v2))} support idx "
        f"{[j for j in range(27) if v2[j]]}")
    log(f"   L2 combo {[j for j in range(12) if l2combo[j]]} "
        f"Phi({name})={phi}  F combo (vec2 identification)={fcombo}")
    assert fcombo is not None
    assert xorvec([phiF[j] for j in range(3) if fcombo[j]], 12) == phi
log("Phi(D0) known [1,1,0,0,0,0,0,0,0,0,1,0] match:",
    phiD["D0"] == [1,1,0,0,0,0,0,0,0,0,1,0])
log("rank Phi(D0,D5) =", rank_f2([phiD["D0"], phiD["D5"]]),
    " rank F-combos of D0,D5 =",
    rank_f2([fcomboD["D0"], fcomboD["D5"]]))
assert rank_f2([phiD["D0"], phiD["D5"]]) == 2
assert rank_f2([fcomboD["D0"], fcomboD["D5"]]) == 2

# ---------- 3. Coleman logs ell(D0), ell(D5) mod 32 ----------
log("=== 3. Coleman logs (Frobenius, h2_c13_coleman machinery) ===")
spec = importlib.util.spec_from_file_location(
    "col", os.path.expanduser(
        "~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py"))
col = importlib.util.module_from_spec(spec); spec.loader.exec_module(col)

K = 16; MOD = 1 << K
class Ring:
    """R=(Z/2^K)[y]/(a), a monic separable mod 2 (from h2_vann_mod2.py,
    generalised to deg a = d <= g)."""
    def __init__(self, a):
        self.a = a; self.g = len(a)-1
        assert a[-1] == 1
        g = self.g; pp = [0]*g; pp[0] = g
        for m in range(1, g):
            s = m*a[g-m]
            for i in range(1, m):
                s += a[g-i]*pp[m-i]
            pp[m] = (-s) % MOD
        self.p = pp
    def el(self, coeffs):
        r = [0]*self.g
        for i, c in enumerate(coeffs):
            if i < self.g: r[i] = c % MOD
            else: r = self.add(r, self.scale(self.pow_y(i), c))
        return r
    def pow_y(self, n):
        r = self.el([1]); y = self.el([0, 1])
        while n:
            if n & 1: r = self.mul(r, y)
            y = self.mul(y, y); n >>= 1
        return r
    def add(self, x, y): return [(u+v) % MOD for u, v in zip(x, y)]
    def sub(self, x, y): return [(u-v) % MOD for u, v in zip(x, y)]
    def scale(self, x, c): return [(u*c) % MOD for u in x]
    def mul(self, x, y):
        g = self.g; tmp = [0]*(2*g-1)
        for i, u in enumerate(x):
            if u:
                for j, v in enumerate(y):
                    tmp[i+j] = (tmp[i+j] + u*v) % MOD
        for d in range(2*g-2, g-1, -1):
            c = tmp[d]
            if c:
                for i in range(g):
                    tmp[d-g+i] = (tmp[d-g+i] - c*self.a[i]) % MOD
        return tmp[:g]
    def trace(self, x):
        return sum(c*self.p[i] for i, c in enumerate(x)) % MOD
    def eval_poly(self, coeffs, x):
        r = [0]*self.g
        for c in reversed(coeffs):
            r = self.mul(r, x); r[0] = (r[0] + c) % MOD
        return r
    def solve_lin(self, M, rhs):
        g = self.g
        A = [row[:] + [rhs[i]] for i, row in enumerate(M)]
        perm = list(range(g))
        for coln in range(g):
            piv = None
            for i in range(coln, g):
                for j in range(coln, g):
                    if A[i][j] & 1: piv = (i, j); break
                if piv: break
            assert piv, "singular mod 2"
            i, j = piv
            A[coln], A[i] = A[i], A[coln]
            if j != coln:
                for row in A: row[coln], row[j] = row[j], row[coln]
                perm[coln], perm[j] = perm[j], perm[coln]
            inv = pow(A[coln][coln], -1, MOD)
            A[coln] = [(v*inv) % MOD for v in A[coln]]
            for i in range(g):
                if i != coln and A[i][coln]:
                    f = A[i][coln]
                    A[i] = [(v - f*w) % MOD for v, w in zip(A[i], A[coln])]
        x = [0]*g
        for i in range(g): x[perm[i]] = A[i][g]
        return x
    def inv(self, x):
        cols = []; ypow = self.el([1])
        for _ in range(self.g):
            cols.append(self.mul(x, ypow)); ypow = self.mul(ypow, self.el([0, 1]))
        M = [[cols[j][i] for j in range(self.g)] for i in range(self.g)]
        return self.solve_lin(M, [1] + [0]*(self.g-1))
    def div(self, x, y): return self.mul(x, self.inv(y))

def ball_to_int(b):
    if b[0] is None or b[0] >= K: return 0
    return ((b[1] % (1 << (K-b[0]))) << b[0]) % MOD

def eval_series(R, series, x, trunc=None):
    coeffs = [ball_to_int(c) for c in series]
    if trunc: coeffs = coeffs[:trunc]
    return R.eval_poly(coeffs, x)

def _pow_el(R, x, n):
    r = R.el([1])
    while n:
        if n & 1: r = R.mul(r, x)
        x = R.mul(x, x); n >>= 1
    return r

def frobenius_data(t):
    C = col.Curve(t); delta = C.delta()
    den = (col.padd(col.padd([col.ONE], col.pscale(C.S, col.bint(2))),
                    col.pscale(delta[0], col.bint(2))),
           col.padd([col.bint(-2)], col.pscale(delta[1], col.bint(2))))
    deninv = C.alg_inv(den)
    rows = []; hs = []; bounds = []
    for i in range(2*C.g):
        N = [col.Z]*(2*i+2); N[2*i+1] = col.bint(2)
        F = C.alg_mul((col.trim(N), [col.Z]), deninv)
        A = col.padd(F[0], col.pscale(col.pmul(F[1], C.S), col.bint(2)))
        B = col.padd(col.pscale(F[0], col.bint(2)), F[1], -1)
        Ared, u, v = C.reduce_form(A, B)
        rows.append(Ared + [col.Z]*(2*C.g-len(Ared)))
        hs.append((u, v))
        bounds.append(col.bdiv(v[0] if v else col.Z, col.bint(2)))
    L = col.solve(rows, bounds)
    return C, delta, rows, hs, L

def mumford_ell_d(t, C, delta, rows, hs, L, a, b_init, trunc=None):
    """ell of [sum_k P_k - d*inf], d=deg a, P_k=(y_k,b(y_k)), a separable
    mod 2. Generalisation of h2_vann_mod2.mumford_ell (d=g there) to
    d<g: h(D') trace subtracts d*h(P), ell = c + d*L."""
    g = C.g; d = len(a)-1; R = Ring(a)
    y = R.el([0, 1])
    S = [0] + [1]*(2*t-1)
    Sy = R.eval_poly(S, y)
    b = R.el(b_init)
    for _ in range(K+2):
        f = R.sub(R.add(R.mul(b, b), b), Sy)
        if all(v == 0 for v in f): break
        der = R.add(R.scale(b, 2), R.el([1]))
        b = R.sub(b, R.div(f, der))
    assert all(v == 0 for v in R.sub(R.add(R.mul(b, b), b), Sy)), "b Newton"
    x = b
    Y0 = R.mul(y, y)
    for _ in range(K+2):
        fa = R.eval_poly(a, Y0)
        if all(v == 0 for v in fa): break
        dfa = R.eval_poly([i*a[i] for i in range(1, len(a))], Y0)
        Y0 = R.sub(Y0, R.div(fa, dfa))
    assert all(v == 0 for v in R.eval_poly(a, Y0)), "Sigma Newton"
    X0 = R.eval_poly(b, Y0)
    Y1 = R.mul(y, y)
    dval = R.add(eval_series(R, delta[0], y, trunc),
                 R.mul(eval_series(R, delta[1], y, trunc), x))
    X1 = R.add(R.mul(x, x), dval)
    for (Y, X) in ((Y0, X0), (Y1, X1)):
        chk = R.sub(R.add(R.mul(X, X), X), R.eval_poly(S, Y))
        assert all(v % 16 == 0 for v in chk), ("point check", chk)
    h = R.sub(Y1, Y0)
    assert all(v % 2 == 0 for v in h)
    hp = [v//2 for v in h]
    N = K+6
    dS = []
    for n in range(N+1):
        acc = [0]*d
        for i in range(max(1, n), 2*t):
            acc = R.add(acc, R.scale(R.pow_y(0) if i == n
                                     else _pow_el(R, Y0, i-n),
                                     math.comb(i, n)))
        dS.append(acc)
    dS[0] = [0]*d
    unit = R.add(R.scale(X0, 2), R.el([1]))
    unit_inv = R.inv(unit)
    xi = [[0]*d]*(N+1)
    for n in range(1, N+1):
        acc = dS[n][:]
        for aa in range(1, n):
            acc = R.sub(acc, R.mul(xi[aa], xi[n-aa]))
        xi[n] = R.mul(acc, unit_inv)
    den_series = [unit] + [R.scale(xi[n], 2) for n in range(1, N+1)]
    inv_series = [unit_inv]
    for n in range(1, N+1):
        acc = [0]*d
        for aa in range(1, n+1):
            acc = R.add(acc, R.mul(den_series[aa], inv_series[n-aa]))
        inv_series.append(R.scale(R.mul(acc, unit_inv), -1))
    tiny = []
    for i in range(2*g):
        num = []
        for n in range(N+1):
            if n <= i:
                num.append(R.scale(_pow_el(R, Y0, i-n), math.comb(i, n)))
            else:
                num.append([0]*d)
        coeff = []
        for n in range(N+1):
            acc = [0]*d
            for aa in range(n+1):
                acc = R.add(acc, R.mul(num[aa], inv_series[n-aa]))
            coeff.append(acc)
        total = [0]*d; hppow = R.el([1])
        for n in range(N+1):
            hppow = R.mul(hppow, hp)
            m = n+1
            e = m - (m & -m).bit_length() + 1
            odd = m >> ((m & -m).bit_length()-1)
            term = R.scale(R.mul(coeff[n], hppow),
                           (1 << e) * pow(odd, -1, MOD) % MOD)
            total = R.add(total, term)
        tiny.append(R.trace(total))
    rhs = []
    for i in range(2*g):
        u, v = hs[i]
        hv = R.add(eval_series(R, u, y, trunc),
                   R.mul(eval_series(R, v, y, trunc), x))
        tr = R.trace(hv)
        u0 = ball_to_int(u[0]) if u else 0
        rhs.append(((tr - d*u0) - tiny[i]) % MOD)
    rhs_ball = []
    for val in rhs:
        if val == 0:
            rhs_ball.append((None, 0, K))
        else:
            vv = (val & -val).bit_length()-1
            rhs_ball.append(col.norm(vv, val >> vv, K))
    c = col.solve(rows, rhs_ball)
    ell = [col.badd(c[j], col.bmul(col.bint(d), L[j])) for j in range(g)]
    return ell, b

t = 13; g = 12
C, delta, rows, hs, L = frobenius_data(t)
log("frobenius done; L vals", [col.val(x) for x in L[:g]],
    "L precision bits", [x[2] for x in L[:g]])
def ball_mod(b, m):
    # value mod m=2^k, requires absolute precision >= k
    k = m.bit_length()-1
    assert b[2] >= k, ("precision", b, m)
    if b[0] is None or b[0] >= k: return 0
    return ((b[1] % (1 << (k-b[0]))) << b[0]) % m

ellD = {"D0": L[:g]}                      # D0=[P-inf], ell=L
a5 = [1, 1, 1, 1, 1]                      # Phi5(y), points (zeta,-1)
ell5, b5 = mumford_ell_d(t, C, delta, rows, hs, L, a5, [-1])
log("D5 b coefficients mod 2^16:", b5, "(expect [-1,0,0,0] mod 2^16)")
assert b5 == [MOD-1, 0, 0, 0]
ell5b, _ = mumford_ell_d(t, C, delta, rows, hs, L, a5, [-1], trunc=220)
ellD["D5"] = ell5
for name in ("D0", "D5"):
    ell = ellD[name]
    mod32 = [ball_mod(x, 32) for x in ell]
    assert all(v % 2 == 0 for v in mod32), (name, mod32)
    v4 = [(v//2) % 4 for v in mod32]      # ell/2 mod 4: level-4 vector
    phi = [v % 2 for v in v4]
    log(f"ell({name}) mod 32 = {mod32}")
    log(f"   ell/2 mod 4 = {v4}   ell/2 mod 2 = {phi} "
        f"match Phi({name}) from descent: {phi == phiD[name]}")
    assert phi == phiD[name]
    ellD[name+"_mod32"] = mod32; ellD[name+"_v4"] = v4
log("ell(D5) precision bits", [x[2] for x in ell5],
    "ell(D5) vals", [col.val(x) for x in ell5])
log("ell(D5) trunc220 stability mod 8:",
    [ball_mod(x, 8) for x in ell5] == [ball_mod(x, 8) for x in ell5b])
assert [ball_mod(x, 8) for x in ell5] == [ball_mod(x, 8) for x in ell5b]

# saturation of <D0,D5> in J(Q2) at levels 2,4 (via ell, labelled iso
# ell/2: J(Q2)/2^s -> (Z/2^s)^12 mod odd torsion, s=1 Phi iso given)
v0, v5 = ellD["D0_v4"], ellD["D5_v4"]
ker2 = [(a, b) for a in range(2) for b in range(2)
        if all((a*v0[j] + b*v5[j]) % 2 == 0 for j in range(12))]
ker4 = [(a, b) for a in range(4) for b in range(4)
        if all((a*v0[j] + b*v5[j]) % 4 == 0 for j in range(12))]
log("combos aD0+bD5 with ell in 4Z2^12 (a,b mod 2):", ker2)
log("combos aD0+bD5 with ell in 8Z2^12 (a,b mod 4):", ker4)
assert ker2 == [(0, 0)] and ker4 == [(0, 0)]
# c mod 2 annihilating Phi(D0),Phi(D5): dim; c0=1 exists?
ann_known = [c for c in itertools.product(range(2), repeat=12)
             if dot2(c, phiD["D0"]) == 0 and dot2(c, phiD["D5"]) == 0]
log("dim {c mod2: c.Phi(D0)=c.Phi(D5)=0} =",
    12 - rank_f2([phiD["D0"], phiD["D5"]]),
    " count check", len(ann_known),
    " some with c0=1:", any(c[0] for c in ann_known))
good_c = [1,0,0,0,0,0,0,0,0,0,1,1]
log("good c =", good_c, "c.Phi(F) =", [dot2(good_c, r) for r in phiF],
    "c.Phi(D0),c.Phi(D5) =", dot2(good_c, phiD["D0"]),
    dot2(good_c, phiD["D5"]))
assert all(dot2(good_c, r) == 0 for r in phiF)

# ---------- 4. Cassels-Tate on F forced to zero ----------
log("=== 4. CT pairing on F (alternating, MW kernel) ===")
# F-coords of delta(D0),delta(D5); alternating 3x3 over F2:
# M=[[0,a,b],[a,0,c],[b,c,0]]; kernel contains both MW classes?
u, w = fcomboD["D0"], fcomboD["D5"]
sols = []
for a, b, c_ in itertools.product(range(2), repeat=3):
    M = [[0, a, b], [a, 0, c_], [b, c_, 0]]
    if all(sum(M[i][j]*u[j] for j in range(3)) % 2 == 0 for i in range(3)) \
       and all(sum(M[i][j]*w[j] for j in range(3)) % 2 == 0
               for i in range(3)):
        sols.append((a, b, c_))
log(f"F-coords delta(D0)={u} delta(D5)={w}; alternating CT matrices "
    f"on F with both in kernel: {sols}")
assert sols == [(0, 0, 0)]

# ---------- 5. abstract bad-generator consistency model ----------
log("=== 5. abstract consistency model with D_bad, ell=4e0 ===")
# MW image (level2) span Phi(D0),Phi(D5); W^perp_model span + e0
log("rank Phi(D0),Phi(D5) =", rank_f2([phiD["D0"], phiD["D5"]]),
    " rank +e0 =", rank_f2([phiD["D0"], phiD["D5"], E0]),
    " e0 in Phi(F)?", solve_f2(phiF, E0) is not None)
assert rank_f2([phiD["D0"], phiD["D5"], E0]) == 3
# W_model = {c: c.Phi(D0)=c.Phi(D5)=0, c0=0}; dim, and good_c not in it
Wmodel = [c for c in itertools.product(range(2), repeat=12)
          if dot2(c, phiD["D0"]) == 0 and dot2(c, phiD["D5"]) == 0
          and c[0] == 0]
log("dim W_model =", 12 - rank_f2([phiD["D0"], phiD["D5"], E0]),
    " count", len(Wmodel), " all c0=0:", all(c[0] == 0 for c in Wmodel),
    " good_c in W_model:", tuple(good_c) in Wmodel)
assert len(Wmodel) == 2**9 and tuple(good_c) not in Wmodel
# level-4 local class of D_bad: ell/2 mod4 = 2e0; not in span_Z/4 of
# v0,v5 plus doubled Phi(F) lifts 2*phiF (ambiguity of Sel2 lifts)
target4 = [2] + [0]*11
in_span = False
for a in range(4):
    for b in range(4):
        for mask in range(8):
            vec = [(a*v0[j] + b*v5[j]
                    + 2*sum(phiF[i][j] for i in range(3)
                            if mask >> i & 1)) % 4 for j in range(12)]
            if vec == target4: in_span = True
log("2e0 in span_{Z/4}{ell(D0)/2, ell(D5)/2, 2Phi(F)} mod 4?", in_span)
assert not in_span
# Sel_model = F + <alpha_bad> dim4, Phi image = Phi(F) dim3,
# MW_model image dim3 (D0,D5,alpha_bad), Sha[2] dim1, CT=0 alternating
log("model dims: dim Sel=4, dim Phi(Sel)=3, rank=3, "
    "dim MW image=3, dim Sha[2]=1, CT matrix 4x4 zero "
    "(kernel contains MW image, alternating)")

# ---------- 6. K(i): 4-descent coefficient field cost ----------
log("=== 6. K(i) cost (nfinit only) ===")
p("gx=x^25+4*sum(i=0,24,x^i); h=polcompositum(gx,x^2+1)[1]")
log("K(i) defining poly degree", p("poldegree(h)"))
tt = time.time(); p("nfi=nfinit(h)")
log("nfinit(K(i)) s", round(time.time()-tt, 2),
    "signature", p("nfi.sign"), "unit rank 0+25-1=24")
log10disc = float(str(p("log(abs(nfi.disc))/log(10)")))
n, r2 = 50, 25
log10M = (math.lgamma(n+1)/math.log(10) - n*math.log10(n)
          + r2*math.log10(4/math.pi) + 0.5*log10disc)
log(f"log10|disc K(i)| = {log10disc:.4f}  log|disc| = "
    f"{log10disc*math.log(10):.2f} (K: 105.25)")
log(f"Minkowski bound K(i) = 10^{log10M:.2f} = {10**log10M:.3e} "
    f"(K: 2.27e14)")
for prime in [2, 269, 538073, 1167482317, 3456875449, 140841385373621]:
    dec = p(f"idealprimedec(nfi,{prime})")
    nn = int(str(p(f"length({dec})")))
    ef = [(int(str(dec[i][2])), int(str(dec[i][3]))) for i in range(nn)]
    assert sum(e*f for e, f in ef) == 50
    log(f" primes of K(i) above {prime}: {nn}  (e,f)={ef}")
log("DONE. Verdict in .md: NO-GO for exclusion by known-point "
    "saturation / CT on F / level-2 data; level-4 detector = dual "
    "4-Selmer object, at least K(i)-scale class/unit problem.")
