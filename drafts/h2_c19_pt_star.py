#!/usr/bin/env python3
"""C19 Poitou-Tate detector, mode A: (star) e0 not in Phi(Sel^(2)),
T-unit search analogous to the C13 success (h2_c13_pt_detector.py).
2026-12-19, R1.H2.R1.H2 wave4 6/8. No Lean, no bnfinit.

Target (h2_alt_descent.md sec.3.1, h2_c19_level4.md sec.1 mode A):
  (star) e0 not in Phi(Sel^(2)(J/Q)), i.e. no Selmer alpha with
  alpha_2 = lambda0 := Phi^{-1}(e0) in L_2,
for C19: X^2 = 1 + 4(y+...+y^37), genus g=18,
K = Q[z]/(g), g = z^37 + 4*sum_{i=0}^{36} z^i, deg 37, signature (1,18).
Companions: h2_c19_pt_detector.md (fake-Selmer test classes are blind,
psi = 0, dim Sel = 6 + dim Cl_K[2], 4 bad cosets e0,e0+e1,e17,e1+e17
mod Phi(F)); h2_c19_level4.md (mode A = level-2 extra class, mode B =
saturation generator; known-point saturation / CT on F cannot decide).

Difference from C13: there is no 269-type prime.  All odd bad primes
433, 467, 22259, 393611657377, 3625...173 have L_p = U_p (unit
norm-square classes; c19_selmer.out).  Hence a plain global UNIT beta
already satisfies the detector sufficient conditions of alt_descent
sec.3.1: for alpha in Sel^(2), alpha_p is a unit class at every odd p
(L_p = U_p at bad p, unramified/unit at good p -- labelled inputs),
beta a unit => tame symbol (alpha,beta)_P = +1 at every odd prime
ideal P; N(alpha) a square and [K:Q]=37 odd => alpha > 0 at the real
place => (alpha,beta)_inf = +1.  Reciprocity forces (alpha_2,beta)_2
= +1.  So any unit beta with (lambda0,beta)_2 = -1 proves (star),
and if the pairing L_2 x {units} has rank 12 with left kernel = F
combos, then alpha_2 lies in the F-span for every alpha in Sel^(2),
i.e. Phi(Sel^(2)) = Phi(F) (mode A eliminated in full; extra classes
are strict modulo F).  Mode B (saturation / Phi-injectivity on MW)
is untouched, exactly as at C13.

Method (no bnfinit anywhere; nfinit only):
 1. lambda0: invert Phi(L_2) (18x18, h2_vann_mod2_c19.out rows,
    cross-checked); L_2 vec2 rows recomputed from Mumford alphas
    a_j^*(z) and matched against c19_selmer.out.  vec2 coordinates
    on K_2^*/K_2^*2 (dim 39): [v_{p2} mod 2] + levels i odd <= 73
    for 1+pi^i, pi = z^19/2, + level 74.
 2. Ramified Hilbert pairing H at 2 on vec2 coordinates, built by
    reciprocity from a global basis of K_2^*/K_2^*2 consisting of
    {-1, fu1..fu18} (lifts from c19_saturation_units.txt, verified
    integral + norm +-1 here; completeness NOT assumed), pi, and
    small-norm elements (1+-z^k, polcyclo(n,z), sum_{i<n} z^i,
    a+bz, ...) greedily chosen by increasing |norm| until vec2
    rank 39.  Each basis element's odd support is computed by
    idealfactor (norms are small by construction, unlike
    idealfactor(A0) for A0 = product of Mumford alphas in the
    lambda0 combo, whose norm has ~400 digits -- not attempted).
    (x,y)_2 exponent = sum_{v != 2} exponent_v, odd places by the
    tame formula with explicit uniformizers / unit parts, infinity
    by sign (= sign of norm).  Validated: H symmetric rank 39,
    (a,a) = (a,-1), projection formula (x,b)_{K2} = (Nx,b)_{Q2},
    product formula on 120 random global pairs from a pool incl.
    extra small elements not used to build H.
 3. T-unit detector search in stages: S1 units {-1,fu1..fu18};
    S2 + pi (odd unit) + rational primes p <= 200 (beta = p has
    valuation pattern e(p) mod 2, the alt_descent condition (i);
    f(p) = (lambda0,p)_2).  Bad-prime blocks B_p (C13 stage S3)
    are not constructed: unnecessary if S1 succeeds, and no
    explicit generator is available without bnfisprincipal.
 4. Direct certificate: X = product of basis elements with
    vec2(X) = lambda0 (small norm, known support); (X,beta)_2 = -1
    recomputed from X's odd support + tame symbols + sign via
    reciprocity, independently of the H matrix assembly.
 5. Strengthened check: pair(L_2, units) rank / left kernel vs F;
    detectors for all 4 bad reps e0, e0+e1, e17, e1+e17.

Labelled inputs NOT reproved: Phi(L_2) Coleman matrix + L_2 Mumford
generators (vann/selmer transcripts, cross-checked/recomputed as
above); L_p = U_p at all odd bad p and Selmer alpha unit at good
odd p, norm-square, F subset Sel^(2) with stated basis/combos
(c19_selmer transcript); Hilbert reciprocity + tame formula.
fu lifts are proposals only: each is verified to be a unit here,
and no completeness of the unit group is used (a detector beta
found among them is valid regardless; the strengthened rank-12
statement uses only that these 19 units are units).
Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c19_pt_star.py
"""
import itertools, os, random, re, time
from fractions import Fraction
from cypari2 import Pari

T0 = time.time()
def log(*a):
    print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

G, DEG, DIM2 = 18, 37, 39
LEVELS = [0] + [2*j-1 for j in range(1, 38)] + [74]
assert len(LEVELS) == DIM2
ODD_BAD = [433, 467, 22259, 393611657377,
           362510470041896853815854444840444253302767198698173]

# ---------- labelled transcript inputs (cross-checked below) ----------
PHI = [  # Phi(L2[j]), h2_vann_mod2_c19.out (.out authoritative)
    [0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0],
    [1,0,0,0,0,1,0,0,0,0,1,0,0,1,1,0,1,0],
    [0,1,1,1,1,0,1,1,0,0,1,0,1,1,0,0,0,0],
    [1,0,0,1,1,1,1,1,1,0,0,0,1,0,1,0,1,0],
    [0,1,1,1,1,0,0,0,0,1,0,0,1,0,1,0,0,0],
    [0,0,1,1,0,1,0,1,1,1,0,0,1,0,0,0,0,0],
    [0,0,1,1,1,0,1,1,0,1,1,0,0,0,1,0,0,0],
    [1,1,1,1,1,1,1,1,1,1,0,1,0,1,1,1,1,0],
    [0,0,1,1,1,1,1,0,0,1,0,0,0,1,0,0,0,1],
    [0,1,1,0,1,0,1,0,1,1,0,0,0,1,0,1,0,1],
    [1,0,1,0,0,0,0,1,1,0,1,0,1,0,0,1,0,0],
    [1,0,1,1,0,0,0,0,1,0,1,1,0,1,1,1,1,1],
    [0,0,0,1,1,0,0,0,0,1,0,0,0,0,0,1,0,1],
    [1,1,1,1,1,1,1,1,1,1,1,0,1,0,0,1,0,1],
    [1,1,1,1,1,0,0,0,1,0,0,1,1,1,0,1,1,0],
    [0,1,0,1,1,1,1,1,1,1,1,1,0,0,1,1,0,1],
    [1,0,0,1,1,1,0,0,0,0,1,1,0,0,0,1,0,1],
    [1,1,0,1,1,1,1,0,0,1,1,1,1,1,0,0,1,0],
]
A_LIST = [  # Mumford a_j coeffs low->high (monic deg 18), vann/selmer out
    [0,1,7,7,5,4,6,5,7,1,6,6,3,0,4,3,7,6,1],
    [7,7,5,4,1,2,1,3,6,3,7,7,6,2,3,3,4,7,1],
    [6,3,0,6,7,1,6,6,0,5,7,0,3,4,0,1,4,5,1],
    [2,5,3,1,2,2,6,0,3,6,3,0,3,1,3,6,7,1,1],
    [5,0,4,0,4,6,0,5,5,4,0,3,1,5,1,1,2,4,1],
    [4,3,5,5,5,7,6,6,1,6,3,7,5,2,1,3,1,6,1],
    [6,7,4,6,5,7,5,1,0,2,7,2,1,0,1,0,2,4,1],
    [3,3,0,3,1,1,1,0,1,0,4,6,2,5,1,0,6,3,1],
    [5,2,3,0,3,7,5,2,6,5,6,7,1,4,0,4,5,3,1],
    [2,1,7,3,2,3,4,5,5,5,4,2,0,3,4,7,0,5,1],
    [3,1,2,6,0,3,6,0,0,6,2,0,6,6,3,2,3,1,1],
    [3,2,1,6,6,5,3,7,6,5,2,0,0,5,7,2,7,5,1],
    [5,5,7,3,6,7,1,6,5,0,4,3,5,5,0,1,7,6,1],
    [7,5,1,7,5,0,3,4,6,2,3,4,0,2,4,0,1,4,1],
    [4,3,5,3,2,2,4,3,6,0,6,6,3,2,1,1,2,7,1],
    [6,1,6,7,4,1,0,6,2,5,3,1,7,5,1,5,1,3,1],
    [5,4,4,2,7,0,0,4,2,0,5,0,2,4,1,3,4,7,1],
    [2,1,0,5,2,6,7,7,1,3,5,0,1,3,2,3,6,2,1],
]
F_L2COMBO = [  # fake Selmer F as L2 combos, vann out order
    [1,1,0,0,0,1,0,1,1,0,1,1,1,0,0,1,1,1],
    [0,0,1,0,0,0,1,0,0,0,1,0,1,1,0,1,0,0],
    [1,0,0,0,1,1,1,0,1,1,0,0,0,1,1,1,0,1],
    [1,1,0,0,0,1,0,0,0,1,0,0,1,1,1,1,0,1],
    [1,0,1,1,1,0,0,0,0,1,0,1,0,0,0,1,1,1],
    [0,0,1,0,1,0,1,0,0,0,0,0,1,0,1,1,0,0],
]
SEL_UNITS = [
    ["fu1","fu2","fu3","fu6","fu7","fu9","fu10","fu11"],
    ["-1","fu1","fu2","fu3","fu4","fu6","fu7","fu9","fu12"],
    ["fu1","fu2","fu3","fu7","fu9","fu10","fu14"],
    ["fu1","fu3","fu4","fu7","fu8","fu10","fu16"],
    ["fu1","fu2","fu3","fu6","fu7","fu9","fu10","fu13","fu15","fu17"],
    ["fu1","fu3","fu4","fu5","fu6","fu7","fu9","fu13","fu15","fu18"],
]
PHI_F = [[sum(fc[j]*PHI[j][i] for j in range(G)) % 2 for i in range(G)]
         for fc in F_L2COMBO]

# ---------- F2 linear algebra ----------
def ti(v): return sum(b << i for i, b in enumerate(v))
def rank_f2(rows):
    basis = {}
    for r in rows:
        x = ti(r) if isinstance(r, (list, tuple)) else r
        while x:
            pp = x.bit_length() - 1
            if pp in basis: x ^= basis[pp]
            else: basis[pp] = x; break
    return len(basis)
def nullspace_f2(rows, ncols):
    mat = [list(r) for r in rows]; piv_cols = []; rk = 0
    for c in range(ncols):
        piv = next((i for i in range(rk, len(mat)) if mat[i][c]), None)
        if piv is None: continue
        mat[rk], mat[piv] = mat[piv], mat[rk]
        for i in range(len(mat)):
            if i != rk and mat[i][c]:
                mat[i] = [u ^ v for u, v in zip(mat[i], mat[rk])]
        piv_cols.append(c); rk += 1
    basis = []
    for fc in [c for c in range(ncols) if c not in piv_cols]:
        x = [0]*ncols; x[fc] = 1
        for i, pc in enumerate(piv_cols):
            if mat[i][fc]: x[pc] = 1
        basis.append(x)
    return basis
def solve_f2(rows, target):
    basis = {}
    for i, r in enumerate(rows):
        x, y = ti(r), 1 << i
        while x:
            pp = x.bit_length() - 1
            if pp in basis: x ^= basis[pp][0]; y ^= basis[pp][1]
            else: basis[pp] = (x, y); break
    x, y = ti(target), 0
    while x:
        pp = x.bit_length() - 1
        if pp not in basis: return None
        x ^= basis[pp][0]; y ^= basis[pp][1]
    return [(y >> i) & 1 for i in range(len(rows))]
def xorvec(vs, n=DIM2):
    r = [0]*n
    for v in vs: r = [a ^ b for a, b in zip(r, v)]
    return r
def mat_inv_f2(A):
    n = len(A)
    Mx = [row[:] + [1 if i == j else 0 for j in range(n)]
          for i, row in enumerate(A)]
    rk = 0
    for c in range(n):
        piv = next(i for i in range(rk, n) if Mx[i][c])
        Mx[rk], Mx[piv] = Mx[piv], Mx[rk]
        for i in range(n):
            if i != rk and Mx[i][c]:
                Mx[i] = [x ^ y for x, y in zip(Mx[i], Mx[rk])]
        rk += 1
    return [row[n:] for row in Mx]
def mm(A, B):
    return [[sum(A[i][t]*B[t][j] for t in range(len(B))) % 2
             for j in range(len(B[0]))] for i in range(len(A))]
def transpose(A): return list(map(list, zip(*A)))

# ---------- 1. lambda0 and bad reps ----------
log("=== 1. lambda0 = Phi^{-1}(e0), bad reps, transcript cross-checks ===")
vann_path = os.path.expanduser(
    "~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out")
if os.path.exists(vann_path):
    txt = open(vann_path).read()
    phi_t, a_t, f_t = [], [], []
    for m in re.finditer(r"L2\[(\d+)\] a=\[([0-9, ]+)\].*Phi=\[([0-9, ]+)\]", txt):
        a_t.append([int(x) for x in m.group(2).split(",")])
        phi_t.append([int(x) for x in m.group(3).split(",")])
    for m in re.finditer(r"Selmer \[.*?\] L2combo=\[([0-9, ]+)\] Phi=", txt):
        f_t.append([int(x) for x in m.group(1).split(",")])
    assert phi_t == PHI and a_t == A_LIST and f_t == F_L2COMBO
    log("Phi / a_j / F-combo cross-check vs h2_vann_mod2_c19.out: PASS")
else:
    log("vann .out not present; embedded rows used")
log("Phi(L2) rank", rank_f2(PHI), "Phi(F) rank", rank_f2(PHI_F))
assert rank_f2(PHI) == G and rank_f2(PHI_F) == 6
BAD = {"e0": [0], "e0+e1": [0, 1], "e17": [17], "e1+e17": [1, 17]}
bad_combo = {}
for name, coords in BAD.items():
    v = [1 if i in coords else 0 for i in range(G)]
    assert solve_f2(PHI_F, v) is None, f"{name} in Phi(F)?!"
    bad_combo[name] = solve_f2(PHI, v)
    log(f"bad rep {name}: not in Phi(F); L2 combo indices "
        f"{[j for j in range(G) if bad_combo[name][j]]}")
combo0 = bad_combo["e0"]

# ---------- PARI setup, units ----------
p = Pari(); p.allocatemem(2_000_000_000)
log("PARI version", p("version()"), "(nfinit only, no bnfinit)")
p("g=z^37+4*sum(i=0,36,z^i); nf=nfinit(g)")
p("pr2=idealprimedec(nf,2)[1]; pi=Mod(z^19/2,g)")
log("pr2 (e,f) =", int(str(p("pr2.e"))), int(str(p("pr2.f"))),
    "v_pr2(pi) =", int(str(p("nfeltval(nf,pi,pr2)"))),
    "N(pi) =", int(str(p("nfeltnorm(nf,pi)"))))
def norm_of(expr): return int(str(p(f"nfeltnorm(nf,{expr})")))
def is_integral(expr):
    return str(p(f"denominator(nfalgtobasis(nf,{expr}))")) == "1"

units_txt = open(os.path.expanduser(
    "~/workspace/tools/pari/c19_saturation_units.txt")).read()
fu_lift, fu_norm = {}, {}
for m in re.finditer(r"^(fu\d+) norm=(-?\d+) lift=(.+)$", units_txt, re.M):
    fu_lift[m.group(1)] = m.group(3).replace("x", "z")
    fu_norm[m.group(1)] = int(m.group(2))
assert len(fu_lift) == 18
unit_names = ["-1"] + [f"fu{i}" for i in range(1, 19)]
for name in unit_names[1:]:
    p(f"{name}=Mod({fu_lift[name]},g)")
    assert is_integral(name) and norm_of(name) == fu_norm[name] in (1, -1)
log("fu1..fu18 lifts verified integral, norms:",
    [fu_norm[f"fu{i}"] for i in range(1, 19)])

# ---------- vec2 machinery (c19_selmer.py, DEG=37) ----------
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
c37 = zk_coords("pi^37")
rel = [sum(Minv[i][j]*c37[j] for j in range(DEG)) for i in range(DEG)]
assert all(x.denominator == 1 for x in rel)
rel8 = [int(x) % 8 for x in rel]
def pi_coeffs_mod8(expr):
    zk8 = [frac_mod8(x) for x in zk_coords(expr)]
    return [sum(Minv8[i][j]*zk8[j] for j in range(DEG)) % 8
            for i in range(DEG)]
def reduce_ring(r):
    r = r[:] + [0]*max(0, 80 - len(r))
    for d in range(len(r)-1, DEG-1, -1):
        cc = r[d] % 8
        if cc:
            for j in range(DEG):
                r[j+d-DEG] = (r[j+d-DEG] + cc*rel8[j]) % 8
            r[d] = 0
    return r[:DEG]
def mul_ring(a, b):
    r = [0]*(2*DEG-1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i+j] = (r[i+j] + x*y) % 8
    return reduce_ring(r)
def inv_one_plus_pi_pow(i):
    poly = [0]*80; k = 0
    while k*i < 80:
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
    assert len(coords) == DIM2
    return coords
log("vec2(pi)    =", ''.join(map(str, vec2("pi"))))
log("vec2(1+pi)  =", ''.join(map(str, vec2("1+pi"))))
log("vec2(1+pi^74)=", ''.join(map(str, vec2("1+pi^74"))))
log("vec2(-1)    =", ''.join(map(str, vec2("-1"))))
random.seed(0)
for trial in range(5):
    coeffs = [random.randrange(-3, 4) for _ in range(DEG)]
    expr = "Mod(" + "+".join(f"({coeffs[k]})*z^{k}"
                             for k in range(DEG)) + ",g)"
    if norm_of(expr) != 0:
        assert vec2(f"({expr})^2") == [0]*DIM2
log("vec2(square)=0 checks passed (5 random elements)")

# L2 alphas recomputed + transcript match; lambda vectors
sel_path = os.path.expanduser("~/workspace/tools/pari/c19_selmer.out")
L2V_T, genv_T = [], {}
if os.path.exists(sel_path):
    stxt = open(sel_path).read()
    for m in re.finditer(r"L2 generator a=\[([0-9, ]+)\] alpha vec2=\(([0-9, ]+)\)", stxt):
        assert [int(x) for x in m.group(1).split(",")] == A_LIST[len(L2V_T)]
        L2V_T.append([int(x) for x in m.group(2).split(",")])
    for m in re.finditer(r"gen (\S+) vec2 \(([0-9, ]+)\)", stxt):
        genv_T[m.group(1)] = [int(x) for x in m.group(2).split(",")]
L2vec = []
for idx, a in enumerate(A_LIST):
    astar = [a[18-k] for k in range(19)]
    expr = "Mod(" + "+".join(f"({astar[k]})*z^{k}"
                             for k in range(19)) + ",g)"
    p(f"alphaL2_{idx}={expr}")
    v = vec2(expr); L2vec.append(v)
    if L2V_T: assert v == L2V_T[idx], idx
log("L2 alpha vec2 recomputed from a_j^*(z):",
    "all 18 match c19_selmer.out;" if L2V_T else "(no transcript)",
    "rank", rank_f2(L2vec))
lam = {}
for name, combo in bad_combo.items():
    lam[name] = xorvec([L2vec[j] for j in range(G) if combo[j]])
    log(f"lambda[{name}] vec2 {''.join(map(str, lam[name]))} "
        f"support levels {[LEVELS[i] for i in range(DIM2) if lam[name][i]]}")
lam0 = lam["e0"]
Fvecs = [xorvec([L2vec[j] for j in range(G) if fc[j]])
         for fc in F_L2COMBO]
log("F vec2 rank", rank_f2(Fvecs))

# ---------- prime-ideal registry, Legendre, support ----------
prime_info = {}   # key -> dict(p,e,f,var,mp,unif,leg_minus1)
prime_keys = []   # keys in registration order
def register_prime(pr_expr, prime, e, fdeg):
    for key in prime_keys:
        if prime_info[key]["p"] != prime: continue
        if str(p(f"{prime_info[key]['var']} == {pr_expr}")) == "1":
            return key
    key = f"P{len(prime_keys)}"
    p(f"pr_{key}={pr_expr}; mp_{key}=nfmodprinit(nf,pr_{key})")
    # uniformizer: p itself if e=1 (v_P(p)=e), else idealhnf column search
    if e == 1:
        unif = str(prime)
    else:
        p(f"H_{key}=idealhnf(nf,pr_{key})")
        unif = None
        for j in range(1, DEG+1):
            p(f"unif_{key}=nfbasistoalg(nf,H_{key}[,{j}])")
            if int(str(p(f"nfeltval(nf,unif_{key},pr_{key})"))) == 1:
                unif = f"unif_{key}"; break
        assert unif is not None, (key, prime, e, fdeg)
    assert int(str(p(f"nfeltval(nf,{unif},pr_{key})"))) == 1
    prime_info[key] = dict(p=prime, e=e, f=fdeg, var=f"pr_{key}",
                           mp=f"mp_{key}", unif=unif,
                           leg_minus1=0 if (prime**fdeg) % 4 == 1 else 1)
    prime_keys.append(key)
    return key
_leg_cache = {}
def legendre_at(key, expr):
    """Legendre symbol exponent of a UNIT expr at prime ideal key."""
    ck = (key, expr)
    if ck in _leg_cache: return _leg_cache[ck]
    info = prime_info[key]; prime, q = info["p"], info["p"]**info["f"]
    r = str(p(f"lift((nfmodpr(nf,{expr},{info['mp']}))^(({q}-1)/2))"))
    assert r in ("1", str(prime-1), "-1"), (key, expr, r)
    val = 0 if r == "1" else 1
    _leg_cache[ck] = val
    return val
def leg_unit_part(key, expr, v):
    """leg_P(u), x = unif^v * u, u unit at P (v = v_P(x))."""
    if v == 0: return legendre_at(key, expr)
    unif = prime_info[key]["unif"]
    return legendre_at(key, f"({expr})/({unif}^{v})")

def make_element(name, expr):
    """Global element with vec2, norm, sign, odd support via idealfactor."""
    norm = norm_of(expr)
    assert norm != 0
    p(f"fa_tmp=idealfactor(nf,{expr})")
    n = int(str(p("matsize(fa_tmp)[1]")))
    supp = {}   # key -> v_P
    for i in range(1, n+1):
        prime = int(str(p(f"fa_tmp[{i},1].p")))
        if prime == 2: continue
        e = int(str(p(f"fa_tmp[{i},1].e")))
        fdeg = int(str(p(f"fa_tmp[{i},1].f")))
        expo = int(str(p(f"fa_tmp[{i},2]")))
        key = register_prime(f"fa_tmp[{i},1]", prime, e, fdeg)
        supp[key] = supp.get(key, 0) + expo
    return dict(name=name, expr=expr, vec2=vec2(expr), norm=norm,
                signneg=1 if norm < 0 else 0, supp=supp)

# ---------- 2. global basis of K_2^*/sq ----------
log("=== 2. global basis of K_2^*/sq (dim 39) for H ===")
units = []
for name in unit_names:
    el = make_element(name, name)
    assert el["supp"] == {}, (name, el["supp"])  # unit: no odd support
    if name in genv_T: assert el["vec2"] == genv_T[name], name
    units.append(el)
    log(f"unit {name}: norm {el['norm']} signneg {el['signneg']} "
        f"vec2 {''.join(map(str, el['vec2']))}")
log("unit vec2 rank", rank_f2([u["vec2"] for u in units]),
    "(transcript match)" if genv_T else "")
pi_el = make_element("pi", "pi")
assert pi_el["supp"] == {}
log(f"pi: norm {pi_el['norm']} vec2 {''.join(map(str, pi_el['vec2']))}")
basis = units + [pi_el]
log("rank units+pi", rank_f2([b["vec2"] for b in basis]))

cands = []
for k in range(0, 37):
    cands += [(f"1+z^{k}", f"Mod(1+z^{k},g)"),
              (f"1-z^{k}", f"Mod(1-z^{k},g)"),
              (f"2+z^{k}", f"Mod(2+z^{k},g)"),
              (f"1+2z^{k}", f"Mod(1+2*z^{k},g)")]
for n in range(2, 80):
    cands.append((f"Phi{n}(z)", f"Mod(polcyclo({n},z),g)"))
    cands.append((f"sum_{n}", f"Mod(sum(i=0,{n-1},z^i),g)"))
for a in range(-3, 4):
    for b in range(-3, 4):
        if a or b: cands.append((f"{a}+{b}z", f"Mod({a}+{b}*z,g)"))
cand_norm = []
seen = set()
for name, expr in cands:
    if name in seen: continue
    seen.add(name)
    norm = norm_of(expr)
    if norm != 0 and abs(norm) != 1:
        cand_norm.append((abs(norm), name, expr, norm))
cand_norm.sort()
log(f"small-element candidates: {len(cand_norm)}, "
    f"smallest |norm| {cand_norm[0][0]} ({cand_norm[0][1]})")
extra = []
for absnorm, name, expr, norm in cand_norm:
    if rank_f2([b["vec2"] for b in basis]) >= DIM2 and len(extra) >= 24:
        break
    v = vec2(expr)
    if rank_f2([b["vec2"] for b in basis]) < DIM2 and \
       rank_f2([b["vec2"] for b in basis] + [v]) > \
       rank_f2([b["vec2"] for b in basis]):
        el = make_element(name, expr)
        assert el["vec2"] == v and el["norm"] == norm
        basis.append(el)
        log(f"basis add {name}: norm {norm} odd support "
            f"{[(prime_info[k]['p'], prime_info[k]['f'], vv) for k, vv in el['supp'].items()]} "
            f"rank {rank_f2([b['vec2'] for b in basis])}")
    elif len(extra) < 24 and all(e["name"] != name for e in extra):
        el = make_element(name, expr)
        extra.append(el)
assert rank_f2([b["vec2"] for b in basis]) == DIM2 and len(basis) == DIM2
log("basis:", [b["name"] for b in basis])
log("extra validation elements:", [e["name"] for e in extra],
    "norms", [e["norm"] for e in extra])
log(f"registered odd prime ideals: {len(prime_keys)}",
    [(prime_info[k]["p"], prime_info[k]["e"], prime_info[k]["f"])
     for k in prime_keys])

# ---------- 3. Hilbert pairing H at 2 ----------
log("=== 3. ramified Hilbert pairing H at 2 (via reciprocity on basis) ===")
def odd_inf_exponent(x, y):
    """sum_{v != 2} exponent of (x,y)_v for global elements x,y
    given as dicts with supp/signneg/expr.  Equals exponent at 2
    by reciprocity."""
    val = x["signneg"] & y["signneg"]
    for key in set(x["supp"]) | set(y["supp"]):
        va, vb = x["supp"].get(key, 0), y["supp"].get(key, 0)
        val ^= (va*vb*prime_info[key]["leg_minus1"]
                ^ vb*leg_unit_part(key, x["expr"], va)
                ^ va*leg_unit_part(key, y["expr"], vb)) % 2
    return val % 2
M = [[odd_inf_exponent(basis[i], basis[j]) for j in range(DIM2)]
     for i in range(DIM2)]
log("M symmetric:", all(M[i][j] == M[j][i]
                        for i in range(DIM2) for j in range(DIM2)),
    "rank", rank_f2(M))
V = [b["vec2"] for b in basis]
Vinv = mat_inv_f2(V)
H = mm(mm(Vinv, M), transpose(Vinv))
assert mm(mm(V, H), transpose(V)) == M
log("H symmetric:", all(H[i][j] == H[j][i]
                        for i in range(DIM2) for j in range(DIM2)),
    "rank", rank_f2(H), "(nondegenerate iff 39)")
for i, row in enumerate(H):
    log(f"H[{i:2d}] level {LEVELS[i]:2d} {''.join(map(str, row))}")
def pair_vec(a, b):
    return sum(a[i]*H[i][j]*b[j]
               for i in range(DIM2) for j in range(DIM2)) % 2
vm1 = vec2("-1")
diag = [H[i][i] for i in range(DIM2)]
diag_rhs = [sum(H[i][j]*vm1[j] for j in range(DIM2)) % 2
            for i in range(DIM2)]
log("(a,a)=(a,-1) on vec2 basis vectors:", diag == diag_rhs)
assert diag == diag_rhs
for b in (2, -1, 5, -5, 3, -3):
    vb = vec2(str(b))
    vals = [pair_vec(el["vec2"], vb) for el in basis]
    rhs = [0 if int(str(p(f"hilbert({el['norm']},{b},2)"))) == 1 else 1
           for el in basis]
    log(f"projection formula (x,b)_K2=(Nx,b)_Q2, b={b}: match {vals == rhs}")
    assert vals == rhs
# product-formula validation on random global pairs
pool = basis + extra
def combo_data(idxs):
    gens = [pool[i] for i in idxs]
    vec = xorvec([g["vec2"] for g in gens])
    signneg = sum(g["signneg"] for g in gens) % 2
    supp = {}
    for g in gens:
        for key, v in g["supp"].items():
            supp[key] = supp.get(key, 0) + v
    return gens, vec, signneg, supp
def combo_leg_unit(gens, key):
    return sum(leg_unit_part(key, g["expr"], g["supp"].get(key, 0))
               for g in gens) % 2
random.seed(20261219)
npairs, fails = 120, 0
for trial in range(npairs):
    xi = random.sample(range(len(pool)), random.randrange(0, 9))
    yi = random.sample(range(len(pool)), random.randrange(0, 9))
    xg, xv, xs, xsupp = combo_data(xi)
    yg, yv, ys, ysupp = combo_data(yi)
    e2 = pair_vec(xv, yv)
    eodd_inf = xs & ys
    for key in set(xsupp) | set(ysupp):
        va, vb = xsupp.get(key, 0), ysupp.get(key, 0)
        eodd_inf ^= (va*vb*prime_info[key]["leg_minus1"]
                     ^ vb*combo_leg_unit(xg, key)
                     ^ va*combo_leg_unit(yg, key)) % 2
    if (e2 ^ eodd_inf) != 0:
        fails += 1
        log("PRODUCT FORMULA FAIL", trial,
            [pool[i]["name"] for i in xi], [pool[i]["name"] for i in yi])
log(f"product-formula validation: {npairs} random global pairs "
    f"(pool {len(pool)} incl. {len(extra)} extra elements not in basis), "
    f"fails {fails}")
assert fails == 0

# ---------- 4. T-unit detector search ----------
log("=== 4. T-unit detector search: f(beta) = (lambda0,beta)_2 exponent ===")
def f_of_vec(v): return pair_vec(lam0, v)
for el in units + [pi_el]:
    log(f"gen {el['name']}: norm {el['norm']} f {f_of_vec(el['vec2'])}")
def primes_upto(n):
    s = [True]*(n+1); o = []
    for i in range(2, n+1):
        if s[i]:
            o.append(i)
            for j in range(i*i, n+1, i): s[j] = False
    return o
rat_primes = [q for q in primes_upto(200) if q != 2]
rat_f = {q: f_of_vec(vec2(str(q))) for q in rat_primes}
log(f"rational prime blocks beta=p, odd p<=200 ({len(rat_primes)} primes): "
    f"f values {sorted(set(rat_f.values()))} "
    f"(f(p)=(lambda0,p)_2; all +1 iff N(lambda0) square class trivial here)")
stages = [("S1 units", units),
          ("S2 units+pi", units + [pi_el])]
for label, gens in stages:
    eqs = [[f_of_vec(g["vec2"]) for g in gens]]
    singles = [g["name"] for g in gens if f_of_vec(g["vec2"]) == 1]
    log(f"{label}: ngens {len(gens)} f-map rank {rank_f2(eqs)} "
        f"single-generator detectors {singles}")
singles_units = [u for u in units if f_of_vec(u["vec2"]) == 1]
assert singles_units, "no single unit detector -- search would need T-units"
# choose cleanest: norm +1 (beta > 0 at real place) if available, else first
beta = next((u for u in singles_units if u["norm"] == 1), singles_units[0])
log(f"chosen beta = {beta['name']} (single unit, norm {beta['norm']}, "
    f"signneg {beta['signneg']}, f {f_of_vec(beta['vec2'])})")
log(f"lift(beta) = {p('lift(' + beta['expr'] + ')')}")
log(f"vec2(beta) = {''.join(map(str, beta['vec2']))}")
p(f"fa_beta=idealfactor(nf,{beta['expr']})")
log("idealfactor(beta) =", p("fa_beta"), "(empty => unit ideal)")
assert beta["supp"] == {} and is_integral(beta["expr"])

# ---------- 5. direct certificate via X with vec2(X)=lambda0 ----------
log("=== 5. direct (X,beta)_2 via support of X + tame + sign ===")
comboX = solve_f2(V, lam0)
assert comboX is not None
xgens = [basis[i] for i in range(DIM2) if comboX[i]]
assert xorvec([g["vec2"] for g in xgens]) == lam0
log("X = product of basis elements:", [g["name"] for g in xgens],
    "vec2(X)=lambda0 OK")
xg, xv, xs, xsupp = combo_data([pool.index(g) for g in xgens])
log(f"signneg(X) {xs} (norm sign {'-' if xs else '+'}), "
    f"signneg(beta) {beta['signneg']}")
eodd = 0
for key in sorted(xsupp, key=lambda k: prime_info[k]["p"]):
    va = xsupp[key]
    leg_beta = legendre_at(key, beta["expr"])  # beta unit everywhere odd
    contrib = (va % 2) * leg_beta
    eodd ^= contrib
    log(f" P|{prime_info[key]['p']} e={prime_info[key]['e']} "
        f"f={prime_info[key]['f']} v_P(X)={va} leg_P(beta)={leg_beta} "
        f"contrib {contrib}")
einf = xs & beta["signneg"]
log(f"sum odd exponents {eodd}, inf exponent {einf} "
    f"=> (X,beta)_2 exponent {eodd ^ einf} by reciprocity "
    f"(vec2(X)=lambda0, so (lambda0,beta)_2 = -1)")
assert (eodd ^ einf) == 1
log("pair(F,beta) exponents:",
    [pair_vec(v, beta["vec2"]) for v in Fvecs],
    "(0 required by reciprocity against fake classes)")

# ---------- 6. strengthened: Phi(Sel) = Phi(F); bad reps ----------
log("=== 6. strengthened check: pair(L2, units) rank / kernel ===")
Mat = [[pair_vec(L2vec[j], u["vec2"]) for u in units] for j in range(G)]
for j, row in enumerate(Mat):
    log(f" pair(L2[{j}], units) {''.join(map(str, row))}")
rk = rank_f2(Mat)
leftker = nullspace_f2(transpose(Mat), G)
log(f"pair(L2,units) rank {rk} (expect 12 = 18-6), "
    f"left-kernel dim {len(leftker)} (expect 6)")
for c in leftker:
    log(f"  left-kernel L2 combo indices {[j for j in range(G) if c[j]]}")
assert all(sum(fc[j]*Mat[j][k] for j in range(G)) % 2 == 0
           for fc in F_L2COMBO for k in range(len(units)))
log("F L2-combos lie in left kernel: True; "
    "rank(F combos + left kernel) =", rank_f2(F_L2COMBO + leftker),
    "(=6 iff spans equal)")
log("pair(F,units) all zero:",
    all(pair_vec(v, u["vec2"]) == 0 for v in Fvecs for u in units))
for name in BAD:
    fs = {u["name"]: pair_vec(lam[name], u["vec2"]) for u in units}
    singles = [nm for nm, v in fs.items() if v == 1]
    log(f"bad rep {name}: unit detectors (singles) {singles}; "
        f"f(pi) {pair_vec(lam[name], pi_el['vec2'])}")
common = [u["name"] for u in units
          if all(pair_vec(lam[name], u["vec2"]) == 1 for name in BAD)]
log("single units detecting all 4 bad reps simultaneously:", common)

log("=== VERDICT ===")
if rk == 12 and rank_f2(F_L2COMBO + leftker) == 6:
    log("GO (mode A, unconditional modulo labelled Phi/local inputs): "
        f"beta={beta['name']} is an explicit unit Poitou-Tate detector, "
        "(star) e0 not in Phi(Sel^(2)); strengthened pair(L2,units) "
        "rank 12 / kernel F gives Phi(Sel^(2)) = Phi(F), so every "
        "extra Selmer class is strict modulo F and the good pattern "
        "in Phi(Sel^(2))^perp = U_F survives in full.")
else:
    log(f"GO for (star) via beta={beta['name']} only; strengthened "
        f"rank is {rk}, left-kernel dim {len(leftker)} -- "
        "Phi(Sel)=Phi(F) NOT established by units alone.")
log("NO-GO / not claimed: mode B (saturation generator, "
    "Phi-injectivity on MW image J(Q) cap 2J(Q_2) = 2J(Q)), "
    "annihilator pattern in W, GRH removal for dim Sel / rank. "
    "Coleman Phi matrix and odd local conditions are labelled "
    "transcript inputs, not reproved here. No bnfinit, no Lean.")
log("total s", round(time.time() - T0, 1))
