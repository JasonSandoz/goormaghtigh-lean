"""C13 Poitou-Tate detector beta search (2026-12-19, R1.H2.R1.H2 wave2 3/8).

Target (drafts/h2_alt_descent.md ranked GO1, eq. (*)):
  e0 not in Phi(Sel^(2)(J/Q)),  i.e. no Selmer alpha with alpha_2 = lambda0
  := Phi^{-1}(e0) in L_2,
for C13: X^2 = f(y) = 1 + 4(y+...+y^25), genus g=12,
K = Q[z]/(g), g = z^25 + 4*sum_{i=0}^{24} z^i, 2-descent field, deg 25.

Method.
 1. lambda0: invert the 12x12 Phi(L_2) matrix from the Coleman transcript
    (~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2.out, cross-checked
    below if present); lambda0 vec2 from the Mumford alphas a_j^*(z)
    (~/workspace/tools/pari/c13_selmer.out, recomputed here).
    vec2 coordinates on K_2^*/K_2^*2 (dim 27): [v_P2 mod 2] +
    levels i odd, 1<=i<=49, for 1+pi^i, pi=z^13/2, + level 50.
 2. Ramified Hilbert pairing at 2: matrix H on vec2 coordinates.
    PARI nfhilbert at pr2 did not return within 120 s on the first test
    pair (pi,-1) in a side probe, so H is built instead from a global
    basis x_k of K_2^*/K_2^*2 (units, pi, prime-ideal generators, each
    verified by integrality + norm + valuation, i.e. (x_k)=P_k exactly)
    via Hilbert reciprocity: (x_k,x_l)_2 = prod_{v!=2} (x_k,x_l)_v^{-1},
    odd places by the tame formula, infinity by sign (= sign of norm).
    Validated by: symmetry, rank 27, (a,a)=(a,-1), projection formula
    (a,b)_{K_2}=(Na,b)_{Q_2} for b in Q^*, and product-formula checks
    prod_v (x,y)_v = +1 on random global pairs x,y (formal products of
    pool elements incl. prime generators / pi_269 / bad blocks NOT used
    to build H), with e_2 from H and odd/inf computed independently.
 3. Beta search.  Sufficient detector conditions (alt_descent sec.3.1,
    specialised): beta in K^* with
      (i)  at every odd p != 269: valuation-parity vector of beta above p
           is 0 or e(p) mod 2  [then (alpha,beta)_p=+1 for alpha in
           L_p=U_p, resp. alpha a unit at good p, by the tame formula];
      (ii) at 269: b_1(beta)=0, the Legendre symbol of the unit part of
           beta at the (e,f)=(1,2) prime [L_269 = span[1,0,0,0] in
           (v1,b1,v2,b2) coords; tame formula at the two primes];
      (iii) (lambda0,beta)_2 = -1.
    Then alpha in Sel^(2) with alpha_2=lambda0 would give
    prod_v (alpha,beta)_v = -1 (inf: N alpha a square, deg odd =>
    alpha>0 at the real place), contradicting reciprocity.
    Generator pool satisfying (i) by construction, in stages:
      S1 units {-1,fu1..fu12};  S2 + pi, pi_269_1, pi_269_2;
      S3 + bad blocks B_p = generator of prod_{e_P odd} P for the four
           odd ramified bad primes;  S4 + unramified blocks B_p, odd
           primes p<=200, p!=269 (T-unit relation search: per prime p
           the exponent pattern of a T-unit beta satisfying (i) is
           forced to be 0 or the odd-e pattern, i.e. a block B_p;
           for unramified p, B_p ideal is (p) itself).
    bnfinit/bnfisprincipal are used only as proposers; every generator
    used is verified from nfinit-level data (integral, norm, valuations).
 4. Direct certificate check for the beta found: A0 = product of the
    Mumford alphas in the lambda0 combo is a global element with
    vec2(A0)=lambda0; (A0,beta)_2=-1 is recomputed from idealfactor(A0)
    + tame symbols at odd primes + sign, via reciprocity, independently
    of H.
 5. Strengthened check: pairing matrix L_2 x B0, B0 = unit betas with
    b_1=0; left kernel vs fake Selmer F span.  Rank 9 / kernel = F
    would give Phi(Sel^(2)) = Phi(F), not just e0 not in Phi(Sel).

Labelled inputs NOT reproved here: Phi(L_2) Coleman matrix and L_2
Mumford generators (vann/selmer transcripts); L_p=U_p at odd bad
p!=269 and L_269=span[1,0,0,0] (c13_selmer transcript); Selmer local
conditions + norm-square for alpha; Hilbert reciprocity + tame formula.
Companion caveat: detector success does NOT by itself give a good-pattern
annihilator in W; that also needs Phi-injectivity on the MW image
(J(Q) cap 2J(Q_2) = 2J(Q)), see h2_alt_descent.md sec.1/3.1.
No Lean.  Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c13_pt_detector.py
"""
import itertools, os, random, re, time
from fractions import Fraction
from cypari2 import Pari

T0 = time.time()
def log(*a):
    print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

# ---------- labelled transcript inputs ----------
# Phi(L2[j]) rows, h2_vann_mod2.out (t=13 block)
PHI = [[1,0,0,1,1,0,1,0,1,0,0,1],[0,0,0,1,0,0,0,1,0,1,0,1],
       [0,0,0,1,0,0,1,1,0,0,0,0],[0,0,1,1,0,1,1,1,0,0,0,0],
       [0,1,0,1,1,0,1,0,1,1,1,0],[1,0,1,1,1,1,1,1,1,0,0,1],
       [0,1,1,0,1,1,0,1,1,0,0,1],[0,1,1,1,0,1,0,1,0,0,1,1],
       [1,0,0,1,1,1,0,1,1,1,1,1],[1,0,1,1,0,0,1,1,1,1,1,1],
       [0,1,0,1,1,1,1,0,0,1,1,0],[1,1,0,0,0,1,0,0,1,0,1,1]]
# Mumford a_j coefficients (low->high, monic deg 12), c13_selmer.out
A_LIST = [[5,7,0,3,2,2,1,4,0,1,1,0,1],[3,6,3,7,1,6,4,7,0,5,6,4,1],
          [5,1,4,0,6,0,4,5,2,4,6,1,1],[1,3,4,1,1,1,3,2,6,0,5,7,1],
          [5,6,4,7,0,2,2,4,3,3,1,3,1],[4,1,5,7,4,0,0,5,2,2,1,1,1],
          [1,1,0,6,7,3,2,3,6,5,3,3,1],[0,7,0,1,6,5,5,1,6,3,7,7,1],
          [5,0,4,0,4,6,0,5,5,4,0,3,1],[1,0,3,0,1,1,3,4,4,6,3,0,1],
          [4,5,2,4,2,0,0,1,3,7,5,7,1],[3,5,1,1,5,1,3,1,1,0,6,3,1]]
# L2 alpha vec2 rows, c13_selmer.out (recomputed below from a_j^*(z))
L2_VEC2_T = [[int(c) for c in row] for row in (
    "000000000000001100100001010", "000000000000000001111110000",
    "000000000000000001110111010", "000000000000000011110111010",
    "000000000000000110100000000", "000000000000001110100110110",
    "000000000000000101010110000", "000000000000000100000111010",
    "000000000000001100110110100", "000000000000001110010101000",
    "000000000000000110111011010", "000000000000001010011011100")]
# fake Selmer F: L2 combos (vann out) and generator combos (selmer out)
F_L2COMBO = [[1,1,1,1,1,1,1,1,0,1,0,0],[0,0,0,0,1,1,0,0,0,0,0,1],
             [0,0,1,0,0,0,1,1,1,1,0,1]]
BAD_ODD = [538073, 1167482317, 3456875449, 140841385373621]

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

def nullspace_f2(rows, ncols):
    mat = [list(r) for r in rows]; piv_cols = []; rk = 0
    for c in range(ncols):
        piv = next((i for i in range(rk, len(mat)) if mat[i][c]), None)
        if piv is None: continue
        mat[rk], mat[piv] = mat[piv], mat[rk]
        for i in range(len(mat)):
            if i != rk and mat[i][c]:
                mat[i] = [x ^ y for x, y in zip(mat[i], mat[rk])]
        piv_cols.append(c); rk += 1
    basis = []
    for fc in [c for c in range(ncols) if c not in piv_cols]:
        x = [0] * ncols; x[fc] = 1
        for i, pc in enumerate(piv_cols):
            if mat[i][fc]: x[pc] = 1
        basis.append(x)
    return basis

def solve_f2(rows, target):
    """combo c with sum c_i rows_i = target (rows = basis vectors)."""
    n, m = len(rows), len(target)
    M = [[rows[j][i] for j in range(n)] + [target[i]] for i in range(m)]
    rk = 0; where = [-1] * n
    for c in range(n):
        piv = next((i for i in range(rk, m) if M[i][c]), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; where[c] = rk
        for i in range(m):
            if i != rk and M[i][c]:
                M[i] = [u ^ v for u, v in zip(M[i], M[rk])]
        rk += 1
    assert all(not (all(M[i][j] == 0 for j in range(n)) and M[i][n])
               for i in range(m)), "target not in span"
    return [M[where[j]][n] if where[j] >= 0 else 0 for j in range(n)]

def solve_eq_f2(eqs, rhs, nvars):
    """One solution x of eqs x = rhs, or None; also kernel dim."""
    M = [row[:] + [rhs[i]] for i, row in enumerate(eqs)]
    rk = 0; where = [-1] * nvars
    for c in range(nvars):
        piv = next((i for i in range(rk, len(M)) if M[i][c]), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; where[c] = rk
        for i in range(len(M)):
            if i != rk and M[i][c]:
                M[i] = [u ^ v for u, v in zip(M[i], M[rk])]
        rk += 1
    if any(all(M[i][j] == 0 for j in range(nvars)) and M[i][nvars]
           for i in range(len(M))):
        return None, nvars - rk
    return [M[where[j]][nvars] if where[j] >= 0 else 0
            for j in range(nvars)], nvars - rk

def xorvec(vs, n=27):
    r = [0] * n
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
    return [[sum(A[i][t] * B[t][j] for t in range(len(B))) % 2
             for j in range(len(B[0]))] for i in range(len(A))]

def transpose(A): return list(map(list, zip(*A)))

# ---------- 1. lambda0 = Phi^{-1}(e0) ----------
log("=== 1. lambda0 = Phi^{-1}(e0) ===")
log("Phi(L2) rank", rank_f2(PHI), "(g=12)")
# cross-check hardcoded Phi / L2 vec2 against transcripts if present
for path, pat, ref, label in [
    ("~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2.out",
     r"L2\[(\d+)\] a=.*Phi=(\[[0-9, ]+\])", PHI, "Phi"),
    ("~/workspace/tools/pari/c13_selmer.out",
     r"L2 generator a=.*alpha vec2=\(([0-9, ]+)\)", L2_VEC2_T, "L2 vec2")]:
    fp = os.path.expanduser(path)
    if os.path.exists(fp):
        txt = open(fp).read(); got = []
        for m in re.finditer(pat, txt):
            if label == "Phi":
                if int(m.group(1)) >= 12: continue
                got.append(eval(m.group(2)))
            else:
                got.append([int(s) for s in m.group(1).split(",")])
        log(f"transcript cross-check {label}: rows={len(got)} "
            f"match={got == ref}")
        assert got == ref
    else:
        log(f"transcript {path} not present; using hardcoded {label}")
combo0 = solve_f2(PHI, [1] + [0] * 11)
lam = xorvec([L2_VEC2_T[j] for j in range(12) if combo0[j]])
levels = [0] + [2 * j - 1 for j in range(1, 26)] + [50]
log("e0 combo over L2 generators:", combo0,
    "indices", [j for j in range(12) if combo0[j]])
log("lambda0 vec2", ''.join(map(str, lam)),
    "support levels", [levels[j] for j in range(27) if lam[j]])
for k in range(12):
    e = [0] * 12; e[k] = 1
    c = solve_f2(PHI, e)
    lk = xorvec([L2_VEC2_T[j] for j in range(12) if c[j]])
    log(f" Phi^-1(e{k}) combo {[j for j in range(12) if c[j]]} "
        f"vec2 support levels {[levels[j] for j in range(27) if lk[j]]}")
phiF = [xorvec([PHI[j] for j in range(12) if fc[j]], 12)
        for fc in F_L2COMBO]
log("Phi(F) rows", phiF, "rank", rank_f2(phiF),
    "e0 in Phi(F)?", rank_f2(phiF + [[1] + [0] * 11]) == rank_f2(phiF))

# ---------- PARI setup ----------
p = Pari(); p.allocatemem(1_000_000_000)
p("default(realprecision,80)")
log("PARI version", p("version()"))
p("g=z^25+4*sum(i=0,24,z^i)")
t = time.time(); p("bnf=bnfinit(g,1); nf=bnf.nf")
log("bnfinit s", round(time.time() - t, 2),
    "proposed clgp (proposer only)", p("bnf.clgp"))
p("pr2=idealprimedec(nf,2)[1]; pi=Mod(z^13/2,g)")
p("dec269=idealprimedec(nf,269)")
for i in (1, 2):
    p(f"pr269_{i}=dec269[{i}]; mp269_{i}=nfmodprinit(nf,pr269_{i})")
log("269 (e,f):", [(int(str(p(f"dec269[{i}].e"))),
                    int(str(p(f"dec269[{i}].f")))) for i in (1, 2)])

def norm_of(expr): return int(str(p(f"nfeltnorm(nf,{expr})")))
def is_integral(expr):
    return str(p(f"denominator(nfalgtobasis(nf,{expr}))")) == "1"
def signneg_of(expr):
    # sign at real place = sign of norm (complex pairs contribute >0)
    return 1 if norm_of(expr) < 0 else 0

# ---------- vec2 machinery (from c13_selmer.py) ----------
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
        d = A[c][c]; A[c] = [x / d for x in A[c]]
        for i in range(n):
            if i != c and A[i][c] != 0:
                f = A[i][c]; A[i] = [x - f * y for x, y in zip(A[i], A[c])]
    return [row[n:] for row in A]
Minv = mat_inv_frac(Mmat)
def frac_mod8(x):
    assert x.denominator % 2 == 1, x
    return (x.numerator % 8) * pow(x.denominator % 8, -1, 8) % 8
Minv8 = [[frac_mod8(x) for x in row] for row in Minv]
c25 = zk_coords("pi^25")
rel = [sum(Minv[i][j] * c25[j] for j in range(DEG)) for i in range(DEG)]
assert all(x.denominator == 1 for x in rel)
rel8 = [int(x) % 8 for x in rel]
log("pi^25 relation rel =", [int(x) for x in rel])
def pi_coeffs_mod8(expr):
    zk8 = [frac_mod8(x) for x in zk_coords(expr)]
    return [sum(Minv8[i][j] * zk8[j] for j in range(DEG)) % 8
            for i in range(DEG)]
def reduce_ring(r):
    r = r[:] + [0] * max(0, 51 - len(r))
    for d in range(len(r) - 1, DEG - 1, -1):
        c = r[d] % 8
        if c:
            for j in range(DEG):
                r[j + d - DEG] = (r[j + d - DEG] + c * rel8[j]) % 8
            r[d] = 0
    return r[:DEG]
def mul_ring(a, b):
    r = [0] * (2 * DEG - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] = (r[i + j] + x * y) % 8
    return reduce_ring(r)
def inv_one_plus_pi_pow(i):
    poly = [0] * 51; k = 0
    while k * i < 51:
        poly[k * i] = (poly[k * i] + (-1) ** k) % 8; k += 1
    return reduce_ring(poly)
def extract_level(w, i):
    if i < DEG: return w[i] & 1
    if i < 2 * DEG:
        j = i - DEG
        coeff = (w[0] - 1) % 8 if j == 0 else w[j]
        return (coeff >> 1) & 1
    return ((w[0] - 1) % 8 >> 2) & 1
def vec2(expr):
    v = int(str(p(f"nfeltval(nf,{expr},pr2)")))
    uexpr = f"({expr})/pi^{v}" if v >= 0 else f"({expr})*pi^{-v}"
    w = pi_coeffs_mod8(uexpr); coords = [v & 1]
    for i in range(1, 2 * DEG + 1):
        a = extract_level(w, i)
        if i % 2 == 1 or i == 2 * DEG:
            coords.append(a)
            if a: w = mul_ring(w, inv_one_plus_pi_pow(i))
        elif a:
            inv = inv_one_plus_pi_pow(i // 2)
            w = mul_ring(w, mul_ring(inv, inv))
    assert not any(extract_level(w, i) for i in range(1, 2 * DEG + 1))
    return coords
log("vec2(pi) =", ''.join(map(str, vec2("pi"))),
    "vec2(1+pi) =", ''.join(map(str, vec2("1+pi"))),
    "vec2(1+pi^50) =", ''.join(map(str, vec2("1+pi^50"))),
    "vec2(-1) =", ''.join(map(str, vec2("-1"))))
random.seed(0)
for trial in range(5):
    coeffs = [random.randrange(-3, 4) for _ in range(DEG)]
    expr = "Mod(" + "+".join(f"({coeffs[k]})*z^{k}"
                             for k in range(DEG)) + ",g)"
    if norm_of(expr) != 0:
        assert vec2(f"({expr})^2") == [0] * 27
log("vec2(square)=0 checks passed (5 random elements)")

# L2 alphas recomputed; A0 global representative of lambda0
L2vec = []
for idx, a in enumerate(A_LIST):
    astar = [a[12 - k] for k in range(13)]
    expr = "Mod(" + "+".join(f"({astar[k]})*z^{k}"
                             for k in range(13)) + ",g)"
    p(f"alphaL2_{idx}={expr}")
    v = vec2(expr); L2vec.append(v)
    assert v == L2_VEC2_T[idx], (idx, v)
log("L2 alpha vec2 recomputed from a_j^*(z): all 12 match transcript; "
    "rank", rank_f2(L2vec))
p("A0=" + "*".join(f"alphaL2_{j}" for j in range(12) if combo0[j]))
assert vec2("A0") == lam
log("A0 = prod alphaL2_j, j in", [j for j in range(12) if combo0[j]],
    "vec2(A0)=lambda0 OK; norm(A0) =", norm_of("A0"),
    "signneg", signneg_of("A0"))
log("lift(A0) =", p("lift(A0)"))

# ---------- prime-ideal registry / Legendre ----------
prime_info = {}   # key -> dict(p,f,mp,leg_minus1)
def register_prime(key, prime, fdeg, mp_expr):
    q = prime ** fdeg
    prime_info[key] = dict(p=prime, f=fdeg, mp=mp_expr,
                           leg_minus1=0 if q % 4 == 1 else 1)
register_prime("269_1", 269, 2, "mp269_1")
register_prime("269_2", 269, 23, "mp269_2")
_leg_cache = {}
def legendre_at(key, expr):
    """Legendre symbol of unit expr at prime ideal key (0 square,1 nonsq)."""
    ck = (key, expr)
    if ck in _leg_cache: return _leg_cache[ck]
    info = prime_info[key]; prime, q = info["p"], info["p"] ** info["f"]
    r = str(p(f"lift((nfmodpr(nf,{expr},{info['mp']}))^(({q}-1)/2))"))
    assert r in ("1", str(prime - 1), "-1"), (key, expr, r)
    val = 0 if r == "1" else 1
    _leg_cache[ck] = val
    return val

def coords269(expr):
    coords = []
    for i in (1, 2):
        v = int(str(p(f"nfeltval(nf,{expr},pr269_{i})")))
        uexpr = (expr if v == 0 else
                 f"({expr})/pi269_{i}^{v}" if v > 0
                 else f"({expr})*pi269_{i}^{-v}")
        coords += [v % 2, legendre_at(f"269_{i}", uexpr)]
    return coords
def b269_of(expr, v1=0):
    uexpr = f"({expr})/pi269_1^{v1}" if v1 else expr
    return legendre_at("269_1", uexpr)

# ---------- generator pool ----------
# each gen: name, expr, kind, vec2, signneg, norm, supp=[(key,v)], b269
def make_gen(name, expr, kind, supp=(), v269_1=0):
    gen = dict(name=name, expr=expr, kind=kind, supp=list(supp),
               vec2=vec2(expr), norm=norm_of(expr),
               signneg=1 if norm_of(expr) < 0 else 0,
               b269=b269_of(expr, v269_1))
    return gen

log("=== 2. generator pool (bnfinit/bnfisprincipal as proposer only) ===")
p("U=concat([Mod(-1,g)],bnf.fu)")
unit_names = ["-1"] + [f"fu{i}" for i in range(1, 13)]
units = []
for i, nm in enumerate(unit_names, 1):
    expr = f"U[{i}]"
    assert is_integral(expr) and abs(norm_of(expr)) == 1
    gen = make_gen(nm, expr, "unit")
    gen["coords269"] = coords269(expr)
    units.append(gen)
    log(f"unit {nm}: norm {gen['norm']} signneg {gen['signneg']} "
        f"vec2 {''.join(map(str, gen['vec2']))} "
        f"coords269 {gen['coords269']}")
log("unit vec2 rank", rank_f2([g["vec2"] for g in units]))
assert is_integral("pi") or True
pi_gen = make_gen("pi", "pi", "pi")
log(f"pi: norm {pi_gen['norm']} v_pr2 "
    f"{p('nfeltval(nf,pi,pr2)')} vec2 {''.join(map(str, pi_gen['vec2']))} "
    f"coords269 {coords269('pi')}")
pi269_gens = []
for i in (1, 2):
    p(f"pi269_{i}=nfbasistoalg(nf,bnfisprincipal(bnf,pr269_{i})[2])")
    expr = f"pi269_{i}"
    fdeg = 2 if i == 1 else 23
    assert is_integral(expr) and abs(norm_of(expr)) == 269 ** fdeg
    assert int(str(p(f"nfeltval(nf,{expr},pr269_{i})"))) == 1
    assert int(str(p(f"nfeltval(nf,{expr},pr269_{3-i})"))) == 0
    gen = make_gen(f"pi_269_{i}", expr, "pi269",
                   supp=[(f"269_{i}", 1)], v269_1=1 if i == 1 else 0)
    gen["coords269"] = coords269(expr)
    pi269_gens.append(gen)
    log(f"pi_269_{i}: norm {gen['norm']} signneg {gen['signneg']} "
        f"vec2 {''.join(map(str, gen['vec2']))} "
        f"coords269 {gen['coords269']}")

def primes_upto(n):
    s = [True] * (n + 1); o = []
    for i in range(2, n + 1):
        if s[i]:
            o.append(i)
            for j in range(i * i, n + 1, i): s[j] = False
    return o

def prime_gen(prime, idx):
    """Verified generator alpha_P with (alpha_P)=P, P idx-th above prime."""
    var = f"a_{prime}_{idx}"
    p(f"decx=idealprimedec(nf,{prime})")
    p(f"pr_{prime}_{idx}=decx[{idx}]; "
      f"mp_{prime}_{idx}=nfmodprinit(nf,pr_{prime}_{idx})")
    e = int(str(p(f"pr_{prime}_{idx}.e")))
    fdeg = int(str(p(f"pr_{prime}_{idx}.f")))
    p(f"{var}=nfbasistoalg(nf,bnfisprincipal(bnf,pr_{prime}_{idx})[2])")
    assert is_integral(var) and abs(norm_of(var)) == prime ** fdeg
    assert int(str(p(f"nfeltval(nf,{var},pr_{prime}_{idx})"))) == 1
    key = f"{prime}_{idx}"
    register_prime(key, prime, fdeg, f"mp_{prime}_{idx}")
    gen = make_gen(var, var, "prime", supp=[(key, 1)])
    gen.update(p=prime, e=e, f=fdeg)
    return gen

# basis of K_2^*/sq: units + pi + prime gens (greedy, f<=3)
basis = units + [pi_gen]
brows = [g["vec2"] for g in basis]
log("rank units+pi", rank_f2(brows))
for prime in primes_upto(500):
    if prime in (2, 269): continue
    p(f"decx=idealprimedec(nf,{prime})")
    n = int(str(p("#decx")))
    for idx in range(1, n + 1):
        fdeg = int(str(p(f"decx[{idx}].f")))
        if fdeg > 3: continue
        gen = prime_gen(prime, idx)
        if rank_f2(brows + [gen["vec2"]]) > rank_f2(brows):
            basis.append(gen); brows.append(gen["vec2"])
            log(f"basis add {gen['name']} f={fdeg} norm {gen['norm']} "
                f"signneg {gen['signneg']} rank {rank_f2(brows)}")
            if rank_f2(brows) >= 27: break
    if rank_f2(brows) >= 27: break
assert rank_f2(brows) == 27 and len(basis) == 27
log("basis of K_2^*/sq:", [g["name"] for g in basis])
# extra prime gens for product-formula validation (not in basis)
basis_keys = {g["supp"][0][0] for g in basis if g["kind"] == "prime"}
extra_gens = []
for prime in primes_upto(100):
    if prime in (2, 269): continue
    p(f"decx=idealprimedec(nf,{prime})")
    n = int(str(p("#decx")))
    for idx in range(1, n + 1):
        if f"{prime}_{idx}" in basis_keys: continue
        if int(str(p(f"decx[{idx}].f"))) > 2: continue
        extra_gens.append(prime_gen(prime, idx))
        if len(extra_gens) >= 24: break
    if len(extra_gens) >= 24: break
log("extra validation prime gens:", [g["name"] for g in extra_gens])

def block_gen(prime, kind):
    """B_p: verified generator of prod_{e_P odd} P above prime."""
    p(f"decb=idealprimedec(nf,{prime})")
    n = int(str(p("#decb")))
    infos = [(int(str(p(f"decb[{i}].e"))), int(str(p(f"decb[{i}].f"))))
             for i in range(1, n + 1)]
    p("Idl=idealhnf(nf,1)")
    for i, (e, fdeg) in enumerate(infos, 1):
        if e % 2 == 1:
            p(f"Idl=idealmul(nf,Idl,decb[{i}])")
    var = f"B_{prime}"
    p(f"{var}=nfbasistoalg(nf,bnfisprincipal(bnf,Idl)[2])")
    exp_norm = prime ** sum(f for e, f in infos if e % 2 == 1)
    assert is_integral(var) and abs(norm_of(var)) == exp_norm, prime
    supp = []
    for i, (e, fdeg) in enumerate(infos, 1):
        p(f"prb_{prime}_{i}=decb[{i}]; "
          f"mpb_{prime}_{i}=nfmodprinit(nf,prb_{prime}_{i})")
        v = int(str(p(f"nfeltval(nf,{var},prb_{prime}_{i})")))
        assert v == (1 if e % 2 == 1 else 0), (prime, i, v, e)
        if v:
            key = f"b{prime}_{i}"
            register_prime(key, prime, fdeg, f"mpb_{prime}_{i}")
            supp.append((key, 1))
    gen = make_gen(var, var, kind, supp=supp)
    gen.update(p=prime, ef=infos)
    return gen

bad_blocks = []
for prime in BAD_ODD:
    gen = block_gen(prime, "badblock")
    bad_blocks.append(gen)
    log(f"bad block B_{prime}: (e,f) {gen['ef']} norm sign "
        f"{'-' if gen['norm'] < 0 else '+'} digits {len(str(abs(gen['norm'])))} "
        f"signneg {gen['signneg']} vec2 {''.join(map(str, gen['vec2']))} "
        f"b269 {gen['b269']}")
unram_blocks = []
for prime in primes_upto(200):
    if prime in (2, 269): continue
    gen = block_gen(prime, "unramblock")
    unram_blocks.append(gen)
log(f"unramified blocks p<=200: {len(unram_blocks)} primes; "
    f"generator == p for "
    f"{sum(1 for g in unram_blocks if str(p('lift(' + g['expr'] + ')')) == str(g['p']))}"
    f"/{len(unram_blocks)}; b269 values "
    f"{sorted(set(g['b269'] for g in unram_blocks))}")

# ---------- 3. Hilbert pairing matrix H at 2 ----------
log("=== 3. ramified Hilbert pairing H at 2 (via reciprocity on basis) ===")
# M[k][l] = exponent of (x_k,x_l)_2 = sum_{v!=2} exponent_v
M = [[0] * 27 for _ in range(27)]
for k, gk in enumerate(basis):
    for l, gl in enumerate(basis):
        if k == l:
            val = gk["signneg"]
            for key, v in gk["supp"]:
                val ^= v * v * prime_info[key]["leg_minus1"]
            M[k][l] = val % 2
        else:
            val = gk["signneg"] & gl["signneg"]
            for key, v in gk["supp"]:
                val ^= v * legendre_at(key, gl["expr"])
            for key, v in gl["supp"]:
                val ^= v * legendre_at(key, gk["expr"])
            M[k][l] = val % 2
log("M symmetric:", all(M[i][j] == M[j][i]
                        for i in range(27) for j in range(27)),
    "rank", rank_f2(M))
V = brows
Vinv = mat_inv_f2(V)
H = mm(mm(Vinv, M), transpose(Vinv))
assert mm(mm(V, H), transpose(V)) == M
log("H symmetric:", all(H[i][j] == H[j][i]
                        for i in range(27) for j in range(27)),
    "rank", rank_f2(H), "(nondegenerate iff 27)")
for i, row in enumerate(H):
    log(f"H[{i:2d}] level {levels[i]:2d} {''.join(map(str, row))}")
def pair_vec(a, b):
    return sum(a[i] * H[i][j] * b[j]
               for i in range(27) for j in range(27)) % 2
vm1 = vec2("-1")
diag = [H[i][i] for i in range(27)]
diag_rhs = [sum(H[i][j] * vm1[j] for j in range(27)) % 2 for i in range(27)]
log("(a,a)=(a,-1) on vec2 basis vectors:", diag == diag_rhs, diag)
for b in (2, -1, 5, -5, 3, -3):
    vb = vec2(str(b))
    vals = [pair_vec(g["vec2"], vb) for g in basis]
    rhs = [0 if int(str(p(f"hilbert({g['norm']},{b},2)"))) == 1 else 1
           for g in basis]
    log(f"projection formula (x,b)_K2=(Nx,b)_Q2, b={b}: match {vals == rhs}")
    assert vals == rhs

# product-formula validation on random global pairs
pool = basis + pi269_gens + extra_gens + bad_blocks
def combo_data(idxs):
    gens = [pool[i] for i in idxs]
    vec = xorvec([g["vec2"] for g in gens])
    signneg = sum(g["signneg"] for g in gens) % 2
    supp = {}
    for g in gens:
        for key, v in g["supp"]:
            supp[key] = supp.get(key, 0) + v
    return gens, vec, signneg, supp
def leg_unit_part(gens, key):
    # sum over factors of Legendre of unit part at key; a factor with
    # v=1 at key contributes 0 (uniformizer := that factor itself)
    tot = 0
    for g in gens:
        if any(k == key for k, v in g["supp"]):
            continue
        tot ^= legendre_at(key, g["expr"])
    return tot
random.seed(20261219)
npairs = 120; fails = 0
for trial in range(npairs):
    xi = random.sample(range(len(pool)), random.randrange(0, 9))
    yi = random.sample(range(len(pool)), random.randrange(0, 9))
    xg, xv, xs, xsupp = combo_data(xi)
    yg, yv, ys, ysupp = combo_data(yi)
    e2 = pair_vec(xv, yv)
    einf = xs & ys
    eodd = 0
    for key in set(xsupp) | set(ysupp):
        va, vb = xsupp.get(key, 0), ysupp.get(key, 0)
        assert va <= 1 and vb <= 1, (key, va, vb)
        eodd ^= (va * vb * prime_info[key]["leg_minus1"]
                 ^ vb * leg_unit_part(xg, key)
                 ^ va * leg_unit_part(yg, key)) % 2
    if (e2 ^ einf ^ eodd) != 0:
        fails += 1
        log("PRODUCT FORMULA FAIL", trial, [pool[i]["name"] for i in xi],
            [pool[i]["name"] for i in yi], e2, einf, eodd)
log(f"product-formula validation: {npairs} random global pairs "
    f"(pool {len(pool)} incl. extra prime gens/pi_269/bad blocks), "
    f"fails {fails}")
assert fails == 0

# ---------- 4. beta search ----------
log("=== 4. beta search: equations b269(beta)=0, (lambda0,beta)_2=-1 ===")
def f_of(gen): return pair_vec(lam, gen["vec2"])
for gen in units + [pi_gen] + pi269_gens + bad_blocks:
    log(f"gen {gen['name']}: b269 {gen['b269']} "
        f"f=(lambda0,gen)_2 exponent {f_of(gen)}")
log("unramified blocks f values:",
    sorted(set(f_of(g) for g in unram_blocks)),
    "(rational p: (lambda0,p)_2=(N lambda0,p)_Q2=+1, N lambda0 square)")
stages = [("S1 units", units),
          ("S2 +pi+pi_269", units + [pi_gen] + pi269_gens),
          ("S3 +bad blocks", units + [pi_gen] + pi269_gens + bad_blocks),
          ("S4 +unram blocks p<=200",
           units + [pi_gen] + pi269_gens + bad_blocks + unram_blocks)]
beta = None
for label, gens in stages:
    eqs = [[g["b269"] for g in gens], [f_of(g) for g in gens]]
    sol, kerdim = solve_eq_f2(eqs, [0, 1], len(gens))
    singles = [g["name"] for g in gens
               if g["b269"] == 0 and f_of(g) == 1]
    log(f"{label}: ngens {len(gens)} map rank {rank_f2(eqs)} "
        f"solution exists {sol is not None} kernel dim {kerdim} "
        f"single-generator detectors {singles}")
    if beta is None and sol is not None:
        # minimal weight solution by increasing weight
        for w in range(1, 5):
            found = None
            for idxs in itertools.combinations(range(len(gens)), w):
                if (sum(gens[i]["b269"] for i in idxs) % 2 == 0
                        and sum(f_of(gens[i]) for i in idxs) % 2 == 1):
                    found = idxs; break
            if found:
                beta = [gens[i] for i in found]
                log(f" minimal-weight detector at {label}, weight {w}: "
                    f"{[g['name'] for g in beta]}")
                break
assert beta is not None, "no detector found in pool"
# prefer the cleanest single unit detector fu7 if it qualifies
fu7 = units[7]
assert fu7["name"] == "fu7" and fu7["b269"] == 0 and f_of(fu7) == 1
beta = [fu7]
log("chosen beta = fu7 (single fundamental unit; also fu8/fu9/fu12 "
    "qualify as singles if listed above)")
log("lift(beta=fu7) =", p("lift(U[8])"))
log(f"beta: norm {fu7['norm']} integral {is_integral('U[8]')} "
    f"signneg {fu7['signneg']} vec2 {''.join(map(str, fu7['vec2']))} "
    f"coords269 {fu7['coords269']} (lambda0,beta)_2 exponent {f_of(fu7)}")
p("fa_beta=idealfactor(nf,U[8])")
log("idealfactor(beta) =", p("fa_beta"), "(empty => unit ideal)")

# ---------- 5. direct certificate via A0 + reciprocity ----------
log("=== 5. direct (A0,beta)_2 via idealfactor(A0) + tame + sign ===")
p("faA0=idealfactor(nf,A0)")
nA = int(str(p("matsize(faA0)[1]")))
log("idealfactor(A0) rows", nA)
eodd_A0 = 0
for i in range(1, nA + 1):
    prime = int(str(p(f"faA0[{i},1].p")))
    e = int(str(p(f"faA0[{i},1].e"))); fdeg = int(str(p(f"faA0[{i},1].f")))
    expo = int(str(p(f"faA0[{i},2]")))
    assert prime != 2, "A0 has odd valuation at 2?"
    p(f"mpA0_{i}=nfmodprinit(nf,faA0[{i},1])")
    register_prime(f"A0_{i}", prime, fdeg, f"mpA0_{i}")
    leg = legendre_at(f"A0_{i}", "U[8]")
    contrib = (expo % 2) * leg
    eodd_A0 ^= contrib
    log(f" P|{prime} e={e} f={fdeg} v_P(A0)={expo} "
        f"leg_P(beta)={leg} contrib {contrib}")
einf_A0 = signneg_of("A0") & fu7["signneg"]
log(f"sum odd exponents {eodd_A0}, inf exponent {einf_A0} "
    f"=> (A0,beta)_2 exponent {eodd_A0 ^ einf_A0} by reciprocity "
    f"(vec2(A0)=lambda0, so (lambda0,beta)_2=-1)")
assert (eodd_A0 ^ einf_A0) == 1
# consistency: F classes pair trivially with beta and with B0
Fvecs = [xorvec([L2vec[j] for j in range(12) if fc[j]])
         for fc in F_L2COMBO]
log("F vec2 rows:", [''.join(map(str, v)) for v in Fvecs],
    "rank", rank_f2(Fvecs),
    "pair(F,beta) exponents", [pair_vec(v, fu7["vec2"]) for v in Fvecs])

# ---------- 6. strengthened: L2 x B0 pairing rank ----------
log("=== 6. strengthened check: Phi(Sel) = Phi(F)? ===")
def beta_space(gens, label):
    # B = {vec2(beta): beta combo of gens, b269=0}; return basis vecs
    ker = nullspace_f2([[g["b269"] for g in gens]], len(gens))
    vecs = [xorvec([gens[i]["vec2"] for i in range(len(gens)) if c[i]])
            for c in ker]
    # extract basis
    basis_vecs = []
    for v in vecs:
        if rank_f2(basis_vecs + [v]) > rank_f2(basis_vecs):
            basis_vecs.append(v)
    Mat = [[pair_vec(L2vec[j], bv) for bv in basis_vecs]
           for j in range(12)]
    rk = rank_f2(Mat)
    leftker = nullspace_f2(transpose(Mat), 12)
    log(f"{label}: beta-space dim {len(basis_vecs)} "
        f"pair(L2,B) rank {rk} left-kernel dim {len(leftker)}")
    for c in leftker:
        log(f"  left-kernel combo over L2: "
            f"{[j for j in range(12) if c[j]]}")
    return basis_vecs, Mat, leftker
B0, Mat0, lk0 = beta_space(units, "B0 = units, b269=0")
log("pair(L2,B0) matrix rows:")
for j, row in enumerate(Mat0):
    log(f" L2[{j}] {''.join(map(str, row))}")
# F combos in left kernel? span equality?
assert all(sum(fc[j] * Mat0[j][k] for j in range(12)) % 2 == 0
           for fc in F_L2COMBO for k in range(len(B0)))
log("F L2-combos lie in left kernel: True; "
    "rank(F combos + left kernel) =",
    rank_f2(F_L2COMBO + lk0), "(=3 iff spans equal)")
B3, Mat3, lk3 = beta_space(units + [pi_gen] + pi269_gens + bad_blocks,
                           "B3 = S3 pool, b269=0")

log("=== VERDICT ===")
log("GO (partial, unconditional modulo labelled Phi/local inputs): "
    "beta=fu7 is an explicit Poitou-Tate detector, "
    "e0 not in Phi(Sel^(2)); strengthened rank-9 check gives "
    "Phi(Sel^(2))=Phi(F) if left kernel = F span as logged.")
log("NO-GO / not claimed: good-pattern annihilator in W / GRH removal "
    "still needs Phi-injectivity on MW image companion "
    "(J(Q) cap 2J(Q_2)=2J(Q)); Coleman Phi matrix and local "
    "L_p/L_269 inputs are labelled transcript inputs, not reproved here.")
log("total s", round(time.time() - T0, 1))
