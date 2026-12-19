#!/usr/bin/env python3
"""C19 level-4 / direct Phi(extra)/V_ann: can 2-adic log saturation of
known points D0,D5,D7, Cassels-Tate on fake Selmer F, or a level-4
detector analogue decide whether extra classes kill the good pattern?
(2026-12-19, R1.H2.R1.H2 wave3 4/8. No Lean.)

Inputs: drafts/h2_c19_pt_detector.md (psi=0, dim Sel=6+dim Cl_K[2],
pattern survives in Phi(Sel)^perp iff Phi(extra) avoids the 4 bad
cosets e0, e0+e1, e17, e1+e17 mod Phi(F)); Phi(F) rows from
~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out (.out
authoritative, cross-checked when present); known MW divisors
D0,D5,D7 (h2_branchB_rank.md); fu lifts from
~/workspace/tools/pari/c19_saturation_units.txt (proposals, verified
here by norm/square checks, nfinit only).

Computations:
 1. F2: Phi(F), bad cosets, U_F, good-pattern space.
 2. PARI nfinit only: alpha(D0)=-z, alpha(D5)=1+z+..+z^4,
    alpha(D7)=1+z+..+z^6: norms, ideal support, and alpha = u*square
    with explicit norm-+1 unit combos u (nfeltissquare + sqrt
    verified by squaring). Hence delta(Di) in F with explicit
    F-coordinates (Phi identification), p11/p43 principal.
 3. Coleman logs ell(D0)=L, ell(D5), ell(D7) mod 8 (ell/2 mod 4,
    level-4 vectors) via Frobenius machinery of
    ~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py and
    generalised mumford_ell (deg a = 4,6; b=-1-y exact).
    Stability: series cap 320 trunc 220 vs 320, and cap 480.
    ell mod 16 is NOT stable across caps (shifts by 8) and is not
    claimed; ell mod 8 is stable in all runs.
    Saturation kernels of <D0,D5,D7> at levels 2 and 4;
    c* lift mod 4 annihilating known points; 2e0 not in
    span_{Z/4}{ell(Di)/2, 2Phi(F)}.
 4. Cassels-Tate on F: enumerate alternating 6x6 F2 matrices with
    known MW span (dim 3) in kernel: ranks possible.
 5. Abstract consistency models with identical F, Phi(F), known
    logs, and identical CT|_F matrix (rank 2 pair and rank 0 pair),
    differing in extra class: survival vs bad level-2 extra
    (Phi=e0) vs bad saturation extra (Phi=0, ell/4=e0). Hence
    known-point saturation + CT on F + level-2 data cannot decide.
 6. K(i) cost for any 4-descent / level-4 detector (nfinit only):
    degree, signature, disc, Minkowski bound, primes above S.

Labelled inputs NOT reproved: Phi(L2)/Phi(F) Coleman matrix and
descent formalism (delta, alpha formulas, F = fake ambient cap
local conditions, units mod squares spanned by -1,fu1..fu18);
Coleman formalism (ell even, Phi=ell/2 mod 2, ell/2 mod 4 on
J(Q2)/4); CT formalism (alternating, MW image in kernel, kernel =
MW image modulo divisible Sha); psi=0 / dim Sel = 6+dim Cl_K[2]
(pt_detector). No bnfinit, no class-group completeness.
Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c19_level4.py
"""
import importlib.util, itertools, math, os, re, time
from fractions import Fraction

T0 = time.time()
def log(*a):
    print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

G = 18
PHI_F = [
    [0,1,1,0,1,0,0,0,1,0,0,0,1,1,0,0,0,1],
    [0,1,0,1,1,0,0,1,1,0,1,1,1,1,0,0,0,1],
    [1,0,1,0,1,0,0,0,1,0,0,0,1,0,1,0,0,0],
    [0,1,0,0,1,0,0,1,1,0,0,0,0,0,0,1,1,0],
    [0,1,0,1,0,1,1,1,0,0,1,1,0,0,0,0,1,0],
    [1,0,0,0,0,1,1,1,0,0,1,0,1,0,1,1,1,0],
]
C_STAR = [1,0,1,1,0,1,0,0,0,0,0,0,0,0,0,0,0,1]
BAD_REPS = {"e0":[0], "e0+e1":[0,1], "e17":[17], "e1+e17":[1,17]}

def ti(v): return sum(b << i for i, b in enumerate(v))
def dot2(a, b): return sum(x*y for x, y in zip(a, b)) % 2
def rank_f2(rows):
    basis = {}
    for r in rows:
        x = ti(r) if isinstance(r, (list, tuple)) else r
        while x:
            p = x.bit_length() - 1
            if p in basis: x ^= basis[p]
            else: basis[p] = x; break
    return len(basis)
def solve_f2(rows, target):
    basis = {}
    for i, r in enumerate(rows):
        x, y = ti(r), 1 << i
        while x:
            p = x.bit_length() - 1
            if p in basis: x ^= basis[p][0]; y ^= basis[p][1]
            else: basis[p] = (x, y); break
    x, y = ti(target), 0
    while x:
        p = x.bit_length() - 1
        if p not in basis: return None
        x ^= basis[p][0]; y ^= basis[p][1]
    return [(y >> i) & 1 for i in range(len(rows))]
def span_f2(rows):
    s = {0}
    for r in rows:
        x = ti(r); s |= {v ^ x for v in list(s)}
    return s
def nullspace_f2(rows, n):
    # basis of {c in F2^n : dot(r,c)=0 for all r}
    M = [list(r) for r in rows]; where = [-1]*n; rk = 0
    for c in range(n):
        piv = next((i for i in range(rk, len(M)) if M[i][c]), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; where[c] = rk
        for i in range(len(M)):
            if i != rk and M[i][c]:
                M[i] = [u ^ v for u, v in zip(M[i], M[rk])]
        rk += 1
    basis = []
    for f in range(n):
        if where[f] >= 0: continue
        v = [0]*n; v[f] = 1
        for j in range(n):
            if where[j] >= 0: v[j] = M[where[j]][f]
        basis.append(v)
    return basis

# ---------- 1. Phi(F), bad cosets ----------
log("=== 1. Phi(F), bad cosets (pt_detector inputs) ===")
src = os.path.expanduser(
    "~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out")
if os.path.exists(src):
    txt = open(src).read()
    sel = [list(map(int, m.split(","))) for m in re.findall(
        r"Selmer \[.*?\] L2combo=\[.*?\] Phi=\[([0-9, ]+)\]", txt)]
    assert sel == PHI_F, "Phi(F) transcription mismatch vs .out"
    log("Phi(F) cross-check vs h2_vann_mod2_c19.out: PASS")
log("rank Phi(F) =", rank_f2(PHI_F), " dim U_F =",
    len(nullspace_f2(PHI_F, G)))
assert rank_f2(PHI_F) == 6
assert all(dot2(C_STAR, r) == 0 for r in PHI_F)
spanF = span_f2(PHI_F)
for name, coords in BAD_REPS.items():
    v = [1 if i in coords else 0 for i in range(G)]
    assert ti(v) not in spanF
    log(f"bad rep {name} not in Phi(F): True")
U = nullspace_f2(PHI_F, G)
good = [c for c in span_f2(U)
        if (c & 1) and not ((c >> 1) & 1) and ((c >> 17) & 1)]
log("good-pattern affine space in U_F: |G| =", len(good))
assert len(good) == 512

# ---------- 2. PARI: alpha(Di) = u * square, Di in F ----------
log("=== 2. PARI nfinit: alpha(D0), alpha(D5), alpha(D7) in F ===")
from cypari2 import Pari
p = Pari(); p.allocatemem(2_000_000_000)
log("PARI version", p("version()"))
p("g=z^37+4*sum(i=0,36,z^i); nf=nfinit(g)")
units_txt = open(os.path.expanduser(
    "~/workspace/tools/pari/c19_saturation_units.txt")).read()
fu = {}
for m in re.finditer(r"^(fu\d+) norm=(-?\d+) lift=(.+)$", units_txt, re.M):
    fu[m.group(1)] = m.group(3).replace("x", "z")
assert len(fu) == 18
for name in sorted(fu, key=lambda s: int(s[2:])):
    p(f"{name}=Mod({fu[name]},g)")
    assert int(str(p(f"nfeltnorm(nf,{name})"))) in (1, -1)
# F-basis unit combos (selmer/saturation transcripts, .out order)
SEL_UNITS = [
    ["fu1","fu2","fu3","fu6","fu7","fu9","fu10","fu11"],
    ["-1","fu1","fu2","fu3","fu4","fu6","fu7","fu9","fu12"],
    ["fu1","fu2","fu3","fu7","fu9","fu10","fu14"],
    ["fu1","fu3","fu4","fu7","fu8","fu10","fu16"],
    ["fu1","fu2","fu3","fu6","fu7","fu9","fu10","fu13","fu15","fu17"],
    ["fu1","fu3","fu4","fu5","fu6","fu7","fu9","fu13","fu15","fu18"],
]
def unit_combo_expr(fcoords):
    from collections import Counter
    c = Counter()
    for i, bit in enumerate(fcoords):
        if bit: c.update(SEL_UNITS[i])
    red = sorted([k for k, v in c.items() if v % 2],
                 key=lambda k: (k == "-1", int(k[2:]) if k != "-1" else 0))
    expr = "*".join(k for k in red if k != "-1") or "1"
    if "-1" in red: expr = "-(" + expr + ")"
    return red, expr

KNOWN = {  # name: (alpha expr, F-coords from Phi identification, a(y), b(y))
    "D0": ("Mod(-z,g)", [1,0,1,0,0,0], [0,1], [0]),
    "D5": ("Mod(1+z+z^2+z^3+z^4,g)", [1,1,0,0,1,1],
           [1,1,1,1,1], [-1,-1]),
    "D7": ("Mod(1+z+z^2+z^3+z^4+z^5+z^6,g)", [0,0,0,0,1,1],
           [1,1,1,1,1,1,1], [-1,-1]),
}
def ideal_support(expr):
    fac = p(f"idealfactor(nf,{expr})")
    n = int(str(p(f"matsize({fac})[1]")))
    return [(int(str(fac[i,0][0])), int(str(fac[i,0][2])),
             int(str(fac[i,0][3])), int(str(fac[i,1])))
            for i in range(n)]  # (p,e,f,exp)

phi_known = {}
for name, (alpha, fcoords, a, b) in KNOWN.items():
    red, uexpr = unit_combo_expr(fcoords)
    phi = [sum(fcoords[i]*PHI_F[i][j] for i in range(6)) % 2
           for j in range(G)]
    phi_known[name] = phi
    log(f"{name}: alpha={alpha} norm={p(f'nfeltnorm(nf,{alpha})')} "
        f"ideal (p,e,f,exp)={ideal_support(alpha)}")
    log(f"   F-coords {fcoords}  u = {' '.join(red)}  "
        f"N(u)={p(f'nfeltnorm(nf,{uexpr})')}")
    log(f"   Phi({name}) = {phi}")
    issq = int(str(p(f"nfeltissquare(nf,({alpha})/({uexpr}))")))
    log(f"   alpha/u is square in K: {bool(issq)}")
    assert issq == 1, (name, "alpha/u not square: Di not in F?")
    # sqrt certificate: beta^2 = alpha/u, verified exactly
    p(f"my(y); nfeltissquare(nf,({alpha})/({uexpr}),&y); beta=nfbasistoalg(nf,y)")
    assert str(p(f"beta^2 == ({alpha})/({uexpr})")) == "1"
    beta_norm = p("nfeltnorm(nf,beta)")
    coeffs = [int(str(x)) for x in p("nfalgtobasis(nf,beta)")]
    log(f"   sqrt beta verified: beta^2=alpha/u, N(beta)={beta_norm}, "
        f"max |integral-basis coeff|={max(abs(c) for c in coeffs)}")
log("rank Phi(D0,D5,D7) =",
    rank_f2([phi_known[n] for n in ("D0","D5","D7")]),
    " F-coord rank =",
    rank_f2([KNOWN[n][1] for n in ("D0","D5","D7")]))
assert rank_f2([phi_known[n] for n in ("D0","D5","D7")]) == 3
for name, coords in BAD_REPS.items():
    v = [1 if i in coords else 0 for i in range(G)]
    log(f"rank Phi(known)+{name} =",
        rank_f2([phi_known[n] for n in ("D0","D5","D7")] + [v]))

# ---------- 3. Coleman logs mod 8, saturation ----------
log("=== 3. Coleman logs ell(Di) mod 8 / ell/2 mod 4 ===")
spec = importlib.util.spec_from_file_location(
    "col", os.path.expanduser(
        "~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py"))
col = importlib.util.module_from_spec(spec); spec.loader.exec_module(col)
K = 16; MOD = 1 << K

class Ring:
    """R=(Z/2^K)[y]/(a), a monic separable mod 2 (h2_vann_mod2.py,
    generalised to deg a = d)."""
    def __init__(self, a):
        self.a = a; self.g = len(a) - 1
        assert a[-1] == 1
        g = self.g; pp = [0]*g; pp[0] = g
        for m in range(1, g):
            s = m*a[g-m]
            for i in range(1, m): s += a[g-i]*pp[m-i]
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
            cols.append(self.mul(x, ypow))
            ypow = self.mul(ypow, self.el([0, 1]))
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
    """ell of [sum_k P_k - d*inf], d=deg a, P_k=(y_k,b(y_k))."""
    g = C.g; d = len(a)-1; R = Ring(a); y = R.el([0, 1])
    S = [0] + [1]*(2*t-1); Sy = R.eval_poly(S, y)
    b = R.el(b_init)
    assert all(v == 0 for v in R.sub(R.add(R.mul(b, b), b), Sy)), "b eq"
    x = b
    Y0 = R.mul(y, y)
    for _ in range(K+2):
        fa = R.eval_poly(a, Y0)
        if all(v == 0 for v in fa): break
        dfa = R.eval_poly([i*a[i] for i in range(1, len(a))], Y0)
        Y0 = R.sub(Y0, R.div(fa, dfa))
    assert all(v == 0 for v in R.eval_poly(a, Y0)), "Sigma Newton"
    X0 = R.eval_poly(b, Y0); Y1 = R.mul(y, y)
    dval = R.add(eval_series(R, delta[0], y, trunc),
                 R.mul(eval_series(R, delta[1], y, trunc), x))
    X1 = R.add(R.mul(x, x), dval)
    h = R.sub(Y1, Y0)
    assert all(v % 2 == 0 for v in h), "Y1-Y0 not even"
    hp = [v//2 for v in h]
    N = K+6; dS = []
    for n in range(N+1):
        acc = [0]*d
        for i in range(max(1, n), 2*t):
            acc = R.add(acc, R.scale(
                R.el([1]) if i == n else _pow_el(R, Y0, i-n),
                math.comb(i, n)))
        dS.append(acc)
    dS[0] = [0]*d
    unit = R.add(R.scale(X0, 2), R.el([1])); unit_inv = R.inv(unit)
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
        num = [R.scale(_pow_el(R, Y0, i-n), math.comb(i, n))
               if n <= i else [0]*d for n in range(N+1)]
        coeff = []
        for n in range(N+1):
            acc = [0]*d
            for aa in range(n+1):
                acc = R.add(acc, R.mul(num[aa], inv_series[n-aa]))
            coeff.append(acc)
        total = [0]*d; hppow = R.el([1])
        for n in range(N+1):
            hppow = R.mul(hppow, hp); m = n+1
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
        tr = R.trace(hv); u0 = ball_to_int(u[0]) if u else 0
        rhs.append(((tr - d*u0) - tiny[i]) % MOD)
    rhs_ball = []
    for val in rhs:
        if val == 0: rhs_ball.append((None, 0, K))
        else:
            vv = (val & -val).bit_length()-1
            rhs_ball.append(col.norm(vv, val >> vv, K))
    c = col.solve(rows, rhs_ball)
    return [col.badd(c[j], col.bmul(col.bint(d), L[j]))
            for j in range(g)]

def ball_mod(b, m):
    k = m.bit_length()-1
    assert b[2] >= k, ("precision", b, m)
    if b[0] is None or b[0] >= k: return 0
    return ((b[1] % (1 << (k-b[0]))) << b[0]) % m

t = 19
ell_mod8 = {}
for cap, truncs in [(320, [220, None]), (480, [320])]:
    col.DMAX = cap
    C, delta, rows, hs, L = frobenius_data(t)
    log(f"cap={cap} frobenius done; L vals",
        [col.val(x) for x in L[:G]])
    for trunc in truncs:
        ells = {"D0": L[:G]}
        for name in ("D5", "D7"):
            _, _, a, b = KNOWN[name]
            ells[name] = mumford_ell_d(t, C, delta, rows, hs, L,
                                       a, b, trunc=trunc)
        for name, ell in ells.items():
            m8 = [ball_mod(x, 8) for x in ell]
            m16 = [ball_mod(x, 16) for x in ell]
            log(f" cap={cap} trunc={trunc} ell({name}) mod 8 = {m8}")
            log(f"   ell({name}) mod 16 (NOT claimed stable) = {m16}")
            if name in ell_mod8:
                assert ell_mod8[name] == m8, (name, cap, trunc)
            else:
                ell_mod8[name] = m8
log("ell(Di) mod 8 stable across cap/trunc runs: PASS")
v4 = {}
for name in ("D0", "D5", "D7"):
    assert all(v % 2 == 0 for v in ell_mod8[name])
    v4[name] = [(v//2) % 4 for v in ell_mod8[name]]
    phi = [v % 2 for v in v4[name]]
    log(f"ell({name})/2 mod 4 = {v4[name]}")
    log(f"   ell/2 mod 2 = {phi} match Phi({name}): "
        f"{phi == phi_known[name]}")
    assert phi == phi_known[name]
# saturation kernels of known span at levels 2,4
ker2 = [n for n in itertools.product(range(2), repeat=3)
        if all(sum(n[i]*v4[nm][j] for i, nm in
                   enumerate(("D0","D5","D7"))) % 2 == 0
               for j in range(G))]
ker4 = [n for n in itertools.product(range(4), repeat=3)
        if all(sum(n[i]*v4[nm][j] for i, nm in
                   enumerate(("D0","D5","D7"))) % 4 == 0
               for j in range(G))]
log("combos n0D0+n5D5+n7D7 with ell in 4Z2^18 (n mod 2):", ker2)
log("combos with ell in 8Z2^18 (n mod 4):", ker4)
assert ker2 == [(0,0,0)] and ker4 == [(0,0,0)]
log("dim annihilator of Phi(known) mod 2 =",
    G - rank_f2([phi_known[n] for n in ("D0","D5","D7")]),
    " dim U_F =", len(U))
# c* lift mod 4 annihilating known points: c=c*+2d,
# c.ell(Di)/2 = 0 mod 4  <=>  d.Phi(Di) = -(c*.v4(Di))/2 mod 2
rhs = []
for nm in ("D0","D5","D7"):
    s = sum(C_STAR[j]*v4[nm][j] for j in range(G)) % 4
    assert s % 2 == 0
    rhs.append((-s//2) % 2)
log("c*.ell(Di)/2 mod 4 =", [sum(C_STAR[j]*v4[nm][j]
    for j in range(G)) % 4 for nm in ("D0","D5","D7")],
    " lift equations d.Phi(Di) =", rhs)
# solve d.Phi(Di)=rhs_i over F2 (rows Phi(Di), unknowns d_j)
rows_d = [phi_known[nm] + [rhs[i]]
          for i, nm in enumerate(("D0","D5","D7"))]
M = [r[:] for r in rows_d]; where = [-1]*G; rk = 0
for c in range(G):
    piv = next((i for i in range(rk, len(M)) if M[i][c]), None)
    if piv is None: continue
    M[rk], M[piv] = M[piv], M[rk]; where[c] = rk
    for i in range(len(M)):
        if i != rk and M[i][c]:
            M[i] = [u ^ v for u, v in zip(M[i], M[rk])]
    rk += 1
assert all(not (all(M[i][j] == 0 for j in range(G)) and M[i][G])
           for i in range(len(M)))
dvec = [M[where[j]][G] if where[j] >= 0 else 0 for j in range(G)]
c_mod4 = [(C_STAR[j] + 2*dvec[j]) % 4 for j in range(G)]
log("example lift c mod 4 =", c_mod4,
    " c.ell(Di)/2 mod 4 =",
    [sum(c_mod4[j]*v4[nm][j] for j in range(G)) % 4
     for nm in ("D0","D5","D7")])
assert all(sum(c_mod4[j]*v4[nm][j] for j in range(G)) % 4 == 0
           for nm in ("D0","D5","D7"))
# level-4 bad local class 2e0 not in span_{Z/4}{v4(Di), 2Phi(F)}
for bname, coords in BAD_REPS.items():
    target = [2 if j in coords else 0 for j in range(G)]
    found = False
    for n in itertools.product(range(4), repeat=3):
        base = [sum(n[i]*v4[nm][j] for i, nm in
                    enumerate(("D0","D5","D7"))) % 4
                for j in range(G)]
        for mask in range(64):
            vec = [(base[j] + 2*sum(PHI_F[i][j] for i in range(6)
                    if mask >> i & 1)) % 4 for j in range(G)]
            if vec == target: found = True
    log(f"2*({bname}) in span_Z/4{{ell(Di)/2, 2Phi(F)}}: {found}")
    assert not found

# ---------- 4. Cassels-Tate on F ----------
log("=== 4. CT on F: alternating, known MW span in kernel ===")
known_f = [KNOWN[n][1] for n in ("D0","D5","D7")]
pairs = [(i, j) for i in range(6) for j in range(i+1, 6)]
from collections import Counter
rank_count = Counter(); total = 0
for mask in range(1 << len(pairs)):
    M = [[0]*6 for _ in range(6)]
    for bit, (i, j) in enumerate(pairs):
        if mask >> bit & 1: M[i][j] = M[j][i] = 1
    if all(sum(M[i][j]*u[j] for j in range(6)) % 2 == 0
           for u in known_f for i in range(6)):
        total += 1; rank_count[rank_f2(M)] += 1
log(f"alternating 6x6 CT matrices on F with known span in kernel: "
    f"{total}, by rank {dict(sorted(rank_count.items()))}")
assert total == 8 and rank_count == Counter({0: 1, 2: 7})

# ---------- 5. consistency models ----------
log("=== 5. abstract consistency models (same CT|_F, diff. extra) ===")
# quotient reps in F outside known span
reps = []
for i in range(6):
    e = [1 if j == i else 0 for j in range(6)]
    if rank_f2(known_f + reps + [e]) > rank_f2(known_f + reps):
        reps.append(e)
    if len(reps) == 3: break
log("F quotient reps outside known span:", reps)
assert len(reps) == 3
def phi_of_f(fcoords):
    return [sum(fcoords[i]*PHI_F[i][j] for i in range(6)) % 2
            for j in range(G)]
def ct_matrix(phi_fun, psi_fun, n):
    # CT(x,y)=phi(x)psi(y)+phi(y)psi(x); functionals as coeff lists
    return [[(phi_fun[i]*psi_fun[j] + phi_fun[j]*psi_fun[i]) % 2
             for j in range(n)] for i in range(n)]
def functional_vanishing_on(vecs, n, avoid=None):
    # nonzero functional on F2^n vanishing on vecs, not in span(avoid)
    for mask in range(1, 1 << n):
        f = [(mask >> i) & 1 for i in range(n)]
        if all(dot2(f, v) == 0 for v in vecs):
            if avoid is None or rank_f2(avoid + [f]) > rank_f2(avoid):
                return f
    return None

def run_model(name, k, mw_f, extra_mw, phi_extra, sat_extra,
              phi_fun, psi_fun):
    """mw_f: MW basis vectors in F coords; extra_mw: indices of extra
    basis vectors in MW image; phi_extra/sat_extra: dict extra idx ->
    Phi vector / saturation Wperp vector. Sel coords = F(6)+extra(k)."""
    n = 6 + k
    mw = [list(v) + [0]*k for v in mw_f]
    for idx in extra_mw:
        e = [0]*n; e[6+idx] = 1; mw.append(e)
    ct = ct_matrix(phi_fun, psi_fun, n)
    assert all(sum(ct[i][j]*u[j] for j in range(n)) % 2 == 0
               for u in mw for i in range(n)), (name, "CT kernel")
    wperp = [phi_of_f(v) for v in mw_f]
    for idx in extra_mw:
        if idx in phi_extra: wperp.append(phi_extra[idx])
        if idx in sat_extra: wperp.append(sat_extra[idx])
    e0 = [1] + [0]*(G-1)
    e0_in = solve_f2(wperp, e0) is not None
    log(f"{name}: k={k} dimSel={n} rankMW={len(mw)} "
        f"dimSha2={n-len(mw)} CT rank={rank_f2(ct)} "
        f"CT|_F rank={rank_f2([row[:6] for row in ct[:6]])} "
        f"dimWperp={rank_f2(wperp)} e0 in Wperp: {e0_in} "
        f"c* in W: {all(dot2(C_STAR, v) == 0 for v in wperp)}")
    return [row[:6] for row in ct[:6]], e0_in

e0 = [1] + [0]*(G-1)
# rank-2 CT pair: MW_F = known + reps[0]
mw_f2 = known_f + [reps[0]]
f1 = functional_vanishing_on(mw_f2, 6)
f2 = functional_vanishing_on(mw_f2, 6, avoid=[f1])
assert f1 and f2
ct_surv, e0_surv = run_model(
    "survive CT-rank2 (k=0)", 0, mw_f2, [], {}, {}, f1, f2)
ct_bad_sat, e0_bad_sat = run_model(
    "bad saturation ell/4=e0 (k=1)", 1, mw_f2, [0],
    {0: [0]*G}, {0: e0}, f1 + [0], f2 + [0])
ct_bad_l2, e0_bad_l2 = run_model(
    "bad level2 Phi(extra)=e0 (k=1)", 1, mw_f2, [0],
    {0: e0}, {}, f1 + [0], f2 + [0])
assert ct_surv == ct_bad_sat == ct_bad_l2
assert not e0_surv and e0_bad_sat and e0_bad_l2
log("CT|_F matrices identical in rank-2 triple: PASS")
# rank-0 CT pair
ct_surv0, e0_surv0 = run_model(
    "survive CT0 (k=0, MW=F)", 0, known_f + reps, [], {}, {},
    [0]*6, [0]*6)
# bad: Sel=F+<alpha_bad,zeta>, MW=known+reps0+reps1+alpha_bad,
# CT functionals: phi = zeta-coord, psi = F-functional vanishing on
# known+reps0+reps1 (extended 0 on extras) => CT|_F = 0, CT rank 2
mw_f0 = known_f + reps[:2]
gpsi = functional_vanishing_on(mw_f0, 6)
assert gpsi
ct_bad0, e0_bad0 = run_model(
    "bad saturation CT0 (k=2)", 2, mw_f0, [0],
    {0: [0]*G}, {0: e0}, [0]*6 + [0, 1], gpsi + [0, 0])
assert ct_surv0 == ct_bad0 and not e0_surv0 and e0_bad0
log("CT|_F matrices identical (zero) in rank-0 pair: PASS")

# ---------- 6. K(i) cost ----------
log("=== 6. K(i) cost (nfinit only) ===")
p("gx=x^37+4*sum(i=0,36,x^i); h=polcompositum(gx,x^2+1)[1]")
log("K(i) defining poly degree", p("poldegree(h)"))
tt = time.time(); p("nfi=nfinit(h)")
log("nfinit(K(i)) s", round(time.time()-tt, 2),
    "signature", p("nfi.sign"), "unit rank 0+37-1=36")
log10disc = float(str(p("log(abs(nfi.disc))/log(10)")))
n, r2 = 74, 37
log10M = (math.lgamma(n+1)/math.log(10) - n*math.log10(n)
          + r2*math.log10(4/math.pi) + 0.5*log10disc)
log(f"log10|disc K(i)| = {log10disc:.4f}  log|disc| = "
    f"{log10disc*math.log(10):.2f} (K: 190.30)")
log(f"Minkowski bound K(i) = 10^{log10M:.2f} = {10**log10M:.3e} "
    f"(K: 2.12e28)")
total_primes = 0
for prime in [2, 433, 467, 22259, 393611657377,
              362510470041896853815854444840444253302767198698173]:
    dec = p(f"idealprimedec(nfi,{prime})")
    nn = int(str(p(f"length({dec})"))); total_primes += nn
    ef = [(int(str(dec[i][2])), int(str(dec[i][3]))) for i in range(nn)]
    assert sum(e*f for e, f in ef) == 74
    log(f" primes of K(i) above {prime}: {nn}  (e,f)={ef}")
log(f"total primes above S in K(i): {total_primes}; fake S-unit "
    f"ambient dim approx 36+1+{total_primes} = {37+total_primes} "
    f"before norm/local conditions")
log("DONE. Verdict in .md: NO-GO for deciding Phi(extra)/V_ann by "
    "known-point saturation / CT on F / level-2 data; level-4 "
    "detector = dual 4-Selmer object, at least K(i)-scale "
    "class/unit problem, plus level tower.")
