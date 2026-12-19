#!/usr/bin/env python3
"""Independent audit: C19 PT star GO vs psi=0 detector dead-end.
2026-12-19, R1.H2.R1.H2. No Lean, no bnfinit (nfinit only).

Different code paths from h2_c19_pt_star.py, by design:
 * Phi/a_j/F/U/c* PARSED from h2_vann_mod2_c19.out (nothing embedded);
   F2 algebra on Python int bitmasks (not list rows).
 * beta=fu1 unit: exact norm by Sylvester/Bareiss resultant in pure
   Python + integrality via pi=z^19/2, pi^2 in Z[z], beta=-(z+3)pi-z-1
   (PARI idealfactor only as cross-check).
 * vec2 by pi-adic filtration on exact K elements: repeatedly read
   i=v_{pr2}(u-1); odd i records level i and divides by (1+pi^i),
   even i<74 divides by the square (1+pi^{i/2})^2, i=74 records and
   divides by (1+pi^74).  (Star used mod-8 pi-coefficient ring code.)
 * Hilbert H at 2 from a DIFFERENT global basis (enlarged candidate
   pool incl. 2-z^k, 3+-z^k, a+bz |a|,|b|<=6; pi first, units
   reversed) with odd-place symbols from PARI nfhilbert (star used a
   hand tame-symbol formula); H then compared entrywise to star .out.
 * pair(L2,units) ALSO directly, with no H and no vec2: alpha_j=a_j^*(z)
   is global, u a unit, so by reciprocity (alpha_j,u)_2 exponent =
   sum_{P|alpha_j, P odd} nfhilbert(alpha_j,u,P) + inf sign term;
   each nfhilbert cross-checked against v_P(alpha_j)*leg_P(u) (tame).
 * Direct leg certificate for star's X: leg_P(beta) recomputed by
   pure mod-p arithmetic at the root r of g mod p defining P=(p,z-r)
   (f=1 primes), beta(r) Legendre symbol; no nfmodpr for the value.
 * Reconciliation dimensions: ranks/intersections of L2, units,
   units_norm, F in vec2 coords; isotropy pair(L2,L2)=0,
   pair(F,units)=0, pair(units_norm,units_norm)=0 via H.
Labelled inputs NOT reproved: Coleman Phi(L2) matrix + Mumford a_j
(transcript, convention pinned by Selmer-combo Phi check), descent
description / F subset Sel^(2), L_p subset U_p (alpha unit class at odd
places; equality L_p=U_p parsed from c19_selmer.out, stronger than
needed), Hilbert reciprocity / tame symbol theorems.
Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c19_pt_audit.py
"""
import os, random, re, time
from fractions import Fraction
from cypari2 import Pari

T0 = time.time()
def log(*a): print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

G, DEG, DIM2 = 18, 37, 39
LEVELS = [0] + [2*j-1 for j in range(1, 38)] + [74]
HOME = os.path.expanduser("~")
VANN = f"{HOME}/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out"
SELMER = f"{HOME}/workspace/tools/pari/c19_selmer.out"
UNITS_TXT = f"{HOME}/workspace/tools/pari/c19_saturation_units.txt"
STAR_OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "h2_c19_pt_star.out")

# ---------- F2 bitmask algebra (bit i = coordinate i) ----------
def bits(v): return sum(b << i for i, b in enumerate(v))
def unbits(x, n): return [(x >> i) & 1 for i in range(n)]
def rank2(rows):
    basis = {}
    for x in rows:
        while x:
            pp = x.bit_length() - 1
            if pp in basis: x ^= basis[pp]
            else: basis[pp] = x; break
    return len(basis)
def solve_combo(rows, target):
    """combo c with xor_{c_j} rows[j] = target, or None."""
    basis = {}
    for j, r in enumerate(rows):
        x, y = r, 1 << j
        while x:
            pp = x.bit_length() - 1
            if pp in basis: x ^= basis[pp][0]; y ^= basis[pp][1]
            else: basis[pp] = (x, y); break
    x, y = target, 0
    while x:
        pp = x.bit_length() - 1
        if pp not in basis: return None
        x ^= basis[pp][0]; y ^= basis[pp][1]
    return y
def combo_xor(rows, c):
    x = 0
    for j, r in enumerate(rows):
        if (c >> j) & 1: x ^= r
    return x
def left_kernel(mat_rows, ncols):
    """Basis (as combo masks over rows) of {c : c^T Mat = 0}."""
    # equations: for each column k, sum_j c_j Mat[j][k] = 0.
    # Gaussian elimination on augmented bitmask rows over variables c_j.
    eqs = []
    for k in range(ncols):
        eq = sum(((mat_rows[j] >> k) & 1) << j for j in range(len(mat_rows)))
        eqs.append(eq)
    piv, where = [], {}
    rows = eqs[:]
    r = 0
    for col in range(len(mat_rows)):
        sel = next((i for i in range(r, len(rows)) if (rows[i] >> col) & 1), None)
        if sel is None: continue
        rows[r], rows[sel] = rows[sel], rows[r]
        for i in range(len(rows)):
            if i != r and ((rows[i] >> col) & 1): rows[i] ^= rows[r]
        where[col] = r; piv.append(col); r += 1
    basis = []
    for free in range(len(mat_rows)):
        if free in where: continue
        c = 1 << free
        for col in piv:
            if (rows[where[col]] >> free) & 1: c |= 1 << col
        basis.append(c)
    return basis
def mat_inv2(rows, n):
    aug = [rows[i] | (1 << (n + i)) for i in range(n)]
    r = 0
    for col in range(n):
        sel = next(i for i in range(r, n) if (aug[i] >> col) & 1)
        aug[r], aug[sel] = aug[sel], aug[r]
        for i in range(n):
            if i != r and ((aug[i] >> col) & 1): aug[i] ^= aug[r]
        r += 1
    return [(aug[i] >> n) & ((1 << n) - 1) for i in range(n)]
def mm2(A, B, n):
    """(A B)[i] as bitmask row, A,B bitmask rows, inner dim n."""
    out = []
    for a in A:
        x = 0
        for t in range(n):
            if (a >> t) & 1: x ^= B[t]
        out.append(x)
    return out
def transpose2(rows, ncols):
    return [sum(((rows[j] >> k) & 1) << j for j in range(len(rows)))
            for k in range(ncols)]
def dot2(a, b): return bin(a & b).count("1") & 1

# ---------- 1. Parse Phi(L2), a_j, F, U, c* from vann .out ----------
log("=== 1. Phi(L2) / lambda0 from parsed vann transcript ===")
txt = open(VANN).read()
PHI, A_LIST = [], []
for m in re.finditer(r"L2\[(\d+)\] a=\[([0-9, ]+)\].*?Phi=\[([0-9, ]+)\]", txt):
    assert int(m.group(1)) == len(PHI)
    A_LIST.append([int(x) for x in m.group(2).split(",")])
    PHI.append(bits([int(x) for x in m.group(3).split(",")]))
assert len(PHI) == G and all(len(a) == 19 and a[18] == 1 for a in A_LIST)
F_COMBO, F_PHI_T, SEL_UNITS = [], [], []
for m in re.finditer(r"Selmer \[([^\]]+)\] L2combo=\[([0-9, ]+)\] Phi=\[([0-9, ]+)\]", txt):
    SEL_UNITS.append([s.strip().strip("'") for s in m.group(1).split(",")])
    F_COMBO.append(bits([int(x) for x in m.group(2).split(",")]))
    F_PHI_T.append(bits([int(x) for x in m.group(3).split(",")]))
assert len(F_COMBO) == 6
# convention pin: Phi(F combo) = xor of Phi rows must match transcript Phi
F_PHI = [combo_xor(PHI, c) for c in F_COMBO]
assert F_PHI == F_PHI_T, "Phi row/combo convention mismatch"
log("Phi convention pinned: xor_j combo_j Phi(L2[j]) = transcript Phi(F) for all 6")
U_ROWS = [bits([int(x) for x in m.group(1).split(",")])
          for m in re.finditer(r"U basis \[([0-9, ]+)\]", txt)]
cstar = bits([int(x) for x in
              re.search(r"example c mod2 = \[([0-9, ]+)\]", txt).group(1).split(",")])
log("rank Phi(L2)", rank2(PHI), "rank Phi(F)", rank2(F_PHI),
    "rank U(transcript)", rank2(U_ROWS))
assert rank2(PHI) == 18 and rank2(F_PHI) == 6 and rank2(U_ROWS) == 12
assert all(dot2(u, f) == 0 for u in U_ROWS for f in F_PHI)
assert rank2(U_ROWS + [cstar]) == 12 and cstar & 1 and (cstar >> 17) & 1 \
    and not (cstar >> 1) & 1
log("U = Phi(F)^perp (dim12, annihilates Phi(F)); c* in U, c0=c17=1, c1=0")
BAD = {"e0": bits([1]+[0]*17), "e0+e1": bits([1,1]+[0]*16),
       "e17": 1 << 17, "e1+e17": (1 << 1) | (1 << 17)}
bad_combo = {}
for name, v in BAD.items():
    assert solve_combo(F_PHI, v) is None, f"{name} in Phi(F)?!"
    c = solve_combo(PHI, v); bad_combo[name] = c
    assert combo_xor(PHI, c) == v
    log(f"bad {name}: not in Phi(F); lambda combo L2 indices "
        f"{[j for j in range(G) if (c>>j)&1]}")
combo0 = bad_combo["e0"]

# ---------- 2. beta = fu1 exact unit (pure Python) ----------
log("=== 2. beta=fu1: exact norm (resultant) + integrality ===")
utxt = open(UNITS_TXT).read()
fu_lift, fu_norm_t = {}, {}
for m in re.finditer(r"^(fu\d+) norm=(-?\d+) lift=(.+)$", utxt, re.M):
    fu_lift[m.group(1)] = m.group(3).replace("x", "z")
    fu_norm_t[m.group(1)] = int(m.group(2))
assert len(fu_lift) == 18
assert fu_lift["fu1"] == "-1/2*z^20 - 3/2*z^19 - z - 1", fu_lift["fu1"]
# g coeffs low->high; h = 2*beta = -(z^20+3z^19+2z+2)
g_c = [4]*37 + [1]
h_c = [0]*21; h_c[0], h_c[1], h_c[19], h_c[20] = -2, -2, -3, -1
def resultant_bareiss(f, h):
    """Res(f,h), f monic deg n, h deg m: Sylvester determinant, Bareiss."""
    n, m = len(f)-1, len(h)-1
    N = n + m
    M = [[0]*N for _ in range(N)]
    for i in range(m):            # h shifts (coeffs high->low rows)
        for j in range(n+1): M[i][i+j] = f[n-j]
    for i in range(n):
        for j in range(m+1): M[m+i][i+j] = h[m-j]
    sign, prev = 1, 1
    for k in range(N-1):
        if M[k][k] == 0:
            sel = next(i for i in range(k+1, N) if M[i][k] != 0)
            M[k], M[sel] = M[sel], M[k]; sign = -sign
        for i in range(k+1, N):
            for j in range(k+1, N):
                M[i][j] = (M[i][j]*M[k][k] - M[i][k]*M[k][j]) // prev
            M[i][k] = 0
        prev = M[k][k]
    return sign * M[N-1][N-1]
res = resultant_bareiss(g_c, h_c)
assert res % 2**37 == 0
Nbeta = res // 2**37
log(f"Res(g,2beta) = 2^37 * {Nbeta};  N(beta) = {Nbeta} (exact, pure Python)")
assert Nbeta == 1
# pi^2 = z^38/4 mod g in Z[z]  => pi integral; beta=-(z+3)pi-z-1 integral
poly = [Fraction(0)]*39; poly[38] = Fraction(1, 4)
for d in range(38, 36, -1):
    cc = poly[d]
    if cc:
        for j in range(38): poly[j+d-37] -= cc * g_c[j]
        poly[d] = Fraction(0)
pi2 = poly[:37]
assert all(c.denominator == 1 for c in pi2), pi2
log("pi^2 = z^38/4 mod g has integer coeffs => pi integral (X^2-pi^2 monic);")
log("beta = -(z+3)pi - z - 1 integral, N(beta)=1 => beta is a unit. QED exact.")

# ---------- PARI setup ----------
p = Pari(); p.allocatemem(2_000_000_000)
log("PARI", p("version()"), "(nfinit only, no bnfinit)")
p("g=z^37+4*sum(i=0,36,z^i); nf=nfinit(g)")
p("pr2=idealprimedec(nf,2)[1]; pi=Mod(z^19/2,g); beta=Mod(-1/2*z^20-3/2*z^19-z-1,g); zkA=nf.zk")
npr2 = int(str(p("#idealprimedec(nf,2)")))
log("primes above 2:", npr2, "(e,f) =", p("pr2.e"), p("pr2.f"),
    "signature", p("nf.sign"), "polsturm(g) =", p("polsturm(g)"),
    "v_pr2(pi) =", p("nfeltval(nf,pi,pr2)"), "N(pi) =", p("nfeltnorm(nf,pi)"))
assert npr2 == 1 and str(p("nf.sign")) == "[1, 18]"
assert str(p("idealfactor(nf,beta)")) == "matrix(0,2)"
assert int(str(p("nfeltnorm(nf,beta)"))) == 1
assert str(p("nfeltsign(nf,beta)")) == "[1]"
log("cross-check: idealfactor(beta) empty, nfeltnorm=1, sign(beta)=+1 at real place")
unit_names = ["-1"] + [f"fu{i}" for i in range(1, 19)]
for name in unit_names[1:]:
    p(f"{name}=Mod({fu_lift[name]},g)")
    assert str(p(f"denominator(nfalgtobasis(nf,{name}))")) == "1", name
    assert int(str(p(f"nfeltnorm(nf,{name})"))) == fu_norm_t[name] in (1, -1), name
    assert str(p(f"idealfactor(nf,{name})")) == "matrix(0,2)", name
log("all fu1..fu18 integral, norm +-1, idealfactor empty => 19 explicit units",
    [fu_norm_t[f"fu{i}"] for i in range(1, 19)])

# ---------- 3. vec2 by pi-adic filtration ----------
log("=== 3. vec2 via pi-adic filtration (exact K arithmetic) ===")
_vec2_cache = {}
def _reduce_cur_mod8():
    """Replace cur by integral-basis representative with coords in 0..7
    congruent mod 8 in Z_(2): changes cur by an element of 8*O_{K,pr2},
    v_pr2 >= 111 > 74, so filtration levels <=74 and square class are
    unchanged; keeps exact coefficients bounded."""
    cv = p("nfalgtobasis(nf,cur)")
    cs = []
    for i in range(DEG):
        x = Fraction(str(cv[i]))
        assert x.denominator % 2 == 1, x
        cs.append((x.numerator % 8) * pow(x.denominator % 8, -1, 8) % 8)
    terms = "+".join(f"{cs[j]}*zkA[{j+1}]" for j in range(DEG) if cs[j])
    p(f"cur=({terms})" if terms else "cur=0")
def vec2(expr):
    if expr in _vec2_cache: return _vec2_cache[expr]
    v = int(str(p(f"nfeltval(nf,{expr},pr2)")))
    p(f"cur=({expr})/pi^{v}" if v >= 0 else f"cur=({expr})*pi^{-v}")
    coords = {0: v & 1}
    for _ in range(300):
        _reduce_cur_mod8()
        if str(p("cur==1")) == "1": break
        i = int(str(p("nfeltval(nf,cur-1,pr2)")))
        if i > 74: break
        assert i >= 1, (expr, i)   # residue field F2: unit = 1 mod pi
        if i == 74:
            coords[74] = 1; p("cur=cur/(1+pi^74)")
        elif i % 2 == 1:
            coords[i] = 1; p(f"cur=cur/(1+pi^{i})")
        else:
            p(f"cur=cur/(1+pi^{i//2})^2")
    else:
        raise AssertionError(f"vec2 filtration did not terminate: {expr}")
    out = bits([coords.get(lev, 0) for lev in LEVELS])
    _vec2_cache[expr] = out
    return out
def vstr(x): return "".join(str((x >> i) & 1) for i in range(DIM2))
assert vec2("pi") == 1
assert vec2("1+pi") == 1 << 1
assert vec2("1+pi^74") == 1 << 38
random.seed(7)
for _ in range(6):
    coeffs = [random.randrange(-3, 4) for _ in range(DEG)]
    e = "Mod(" + "+".join(f"({coeffs[k]})*z^{k}" for k in range(DEG)) + ",g)"
    if int(str(p(f"nfeltnorm(nf,{e})"))) != 0:
        assert vec2(f"({e})^2") == 0
        assert vec2(f"({e})*(1+z)") == vec2(e) ^ vec2("Mod(1+z,g)")
log("vec2(pi), vec2(1+pi), vec2(1+pi^74) unit vectors; vec2(square)=0,",
    "homomorphism spot checks PASS")
# transcript vec2 comparison
stxt = open(SELMER).read()
genv_t = {m.group(1): bits([int(x) for x in m.group(2).split(",")])
          for m in re.finditer(r"gen (\S+) vec2 \(([0-9, ]+)\)", stxt)}
L2V_T = [bits([int(x) for x in m.group(2).split(",")])
         for m in re.finditer(r"L2 generator a=\[([0-9, ]+)\] alpha vec2=\(([0-9, ]+)\)", stxt)]
assert len(L2V_T) == 18
unit_vec = {name: vec2(name) for name in unit_names}
assert all(unit_vec[n] == genv_t[n] for n in unit_names)
log("vec2(units) all 19 match c19_selmer.out (filtration = transcript coords)")
log("vec2(beta=fu1) =", vstr(unit_vec["fu1"]))
alpha_expr = []
for a in A_LIST:
    astar = [a[18-k] for k in range(19)]
    alpha_expr.append("Mod(" + "+".join(f"({astar[k]})*z^{k}"
                                        for k in range(19)) + ",g)")
L2vec = [vec2(e) for e in alpha_expr]
assert L2vec == L2V_T
log("vec2(L2 alpha_j=a_j^*(z)) all 18 match c19_selmer.out; rank", rank2(L2vec))
lam = {name: combo_xor(L2vec, c) for name, c in bad_combo.items()}
for name in BAD:
    log(f"lambda[{name}] vec2 {vstr(lam[name])} levels "
        f"{[LEVELS[i] for i in range(DIM2) if (lam[name]>>i)&1]}")
Fvec = [combo_xor(L2vec, c) for c in F_COMBO]
# F as unit products (fake classes are units), norm +1
for idx, names in enumerate(SEL_UNITS):
    x = 0; nrm = 1
    for n in names:
        x ^= unit_vec[n]
        nrm *= -1 if n == "-1" else fu_norm_t[n]
    assert x == Fvec[idx] and nrm == 1, (idx, names, nrm)
log("F vec2 = Selmer unit-product vec2 (all 6), each product norm +1;",
    "rank F vec2", rank2(Fvec))

# ---------- prime-ideal registry / supports ----------
prime_info, prime_keys = {}, []
def register_prime(pr_expr, prime, e, fdeg):
    alpha = tuple(int(x) for x in
                  str(p(f"Vec({pr_expr}[2])")).strip("[]").split(","))
    key = (prime, e, fdeg, alpha)
    if key in prime_info: return key
    var = f"prA{len(prime_keys)}"
    p(f"{var}={pr_expr}; mpA{len(prime_keys)}=nfmodprinit(nf,{var})")
    prime_info[key] = dict(p=prime, e=e, f=fdeg, var=var,
                           mp=f"mpA{len(prime_keys)}")
    prime_keys.append(key)
    return key
def support(expr):
    """odd prime-ideal support {key: v_P} via idealfactor."""
    p(f"faA=idealfactor(nf,{expr})")
    n = int(str(p("matsize(faA)[1]")))
    supp = {}
    for i in range(1, n+1):
        prime = int(str(p(f"faA[{i},1].p")))
        if prime == 2: continue
        e = int(str(p(f"faA[{i},1].e"))); fdeg = int(str(p(f"faA[{i},1].f")))
        expo = int(str(p(f"faA[{i},2]")))
        key = register_prime(f"faA[{i},1]", prime, e, fdeg)
        supp[key] = supp.get(key, 0) + expo
    return supp
def norm_of(expr): return int(str(p(f"nfeltnorm(nf,{expr})")))
def make_el(name, expr):
    nrm = norm_of(expr); assert nrm != 0
    return dict(name=name, expr=expr, vec2=vec2(expr), norm=nrm,
                signneg=1 if nrm < 0 else 0, supp=support(expr))
def hilbert_odd_exp(x_expr, y_expr, key):
    val = int(str(p(f"nfhilbert(nf,{x_expr},{y_expr},{prime_info[key]['var']})")))
    assert val in (1, -1)
    return 0 if val == 1 else 1
def leg_at(key, expr):
    """leg_P(unit expr) exponent via nfmodpr power."""
    info = prime_info[key]; q = info["p"] ** info["f"]
    r = str(p(f"lift((nfmodpr(nf,{expr},{info['mp']}))^(({q}-1)/2))"))
    assert r in ("1", str(info["p"]-1), "-1"), (key, expr, r)
    return 0 if r == "1" else 1

# ---------- 4. Hilbert H from different basis, nfhilbert odd symbols ----------
log("=== 4. Hilbert pairing H at 2: different basis + nfhilbert ===")
units = [make_el(n, n) for n in unit_names]
assert all(u["supp"] == {} for u in units)
pi_el = make_el("pi", "pi"); assert pi_el["supp"] == {}
basis = [pi_el] + list(reversed(units))     # different order from star
log("basis start: pi + units reversed, rank",
    rank2([b["vec2"] for b in basis]))
cands = []
for k in range(0, 37):
    cands += [(f"1+z^{k}", f"Mod(1+z^{k},g)"), (f"1-z^{k}", f"Mod(1-z^{k},g)"),
              (f"2+z^{k}", f"Mod(2+z^{k},g)"), (f"2-z^{k}", f"Mod(2-z^{k},g)"),
              (f"1+2z^{k}", f"Mod(1+2*z^{k},g)"), (f"3+z^{k}", f"Mod(3+z^{k},g)"),
              (f"3-z^{k}", f"Mod(3-z^{k},g)")]
for n in range(2, 91):
    cands.append((f"Phi{n}(z)", f"Mod(polcyclo({n},z),g)"))
    cands.append((f"sum_{n}", f"Mod(sum(i=0,{n-1},z^i),g)"))
for a in range(-6, 7):
    for b in range(-6, 7):
        if a or b: cands.append((f"{a}+{b}z", f"Mod({a}+{b}*z,g)"))
cand_norm, seen = [], set()
for name, expr in cands:
    if name in seen: continue
    seen.add(name)
    nrm = norm_of(expr)
    if nrm != 0 and abs(nrm) != 1: cand_norm.append((abs(nrm), name, expr, nrm))
cand_norm.sort()
log(f"candidate pool {len(cand_norm)} (enlarged vs star), smallest |norm| "
    f"{cand_norm[0][0]} ({cand_norm[0][1]})")
extra, used = [], set()
for absnorm, name, expr, nrm in cand_norm:
    if rank2([b["vec2"] for b in basis]) >= DIM2 and len(extra) >= 24: break
    v = vec2(expr)
    if rank2([b["vec2"] for b in basis]) < DIM2 and \
       rank2([b["vec2"] for b in basis] + [v]) > rank2([b["vec2"] for b in basis]):
        el = make_el(name, expr); assert el["vec2"] == v
        basis.append(el); used.add(name)
        log(f" basis add {name}: norm {nrm} support "
            f"{[(prime_info[k]['p'], prime_info[k]['f'], vv) for k, vv in el['supp'].items()]}"
            f" rank {rank2([b['vec2'] for b in basis])}")
    elif len(extra) < 24 and name not in used:
        extra.append(make_el(name, expr)); used.add(name)
assert len(basis) == DIM2 and rank2([b["vec2"] for b in basis]) == DIM2
log("basis:", [b["name"] for b in basis])
log("extra validation elements:", [e["name"] for e in extra])
# spot-check: both units at odd P => nfhilbert = +1 (tame theorem instance)
spot = 0
for prime in (3, 5, 7, 11, 13):
    p(f"decA=idealprimedec(nf,{prime})")
    for i in range(1, int(str(p("#decA"))) + 1):
        key = register_prime(f"decA[{i}]", prime,
                             int(str(p(f"decA[{i}].e"))),
                             int(str(p(f"decA[{i}].f"))))
        for (x, y) in [(units[1], units[2]), (basis[-1], units[1])]:
            if key not in x["supp"] and key not in y["supp"]:
                assert hilbert_odd_exp(x["expr"], y["expr"], key) == 0
                spot += 1
log(f"tame spot checks (both units at odd P => symbol +1): {spot} PASS")
def odd_inf_exp(x, y):
    """sum_{v != 2} Hilbert exponent, odd via nfhilbert on support union
    (elsewhere both units => +1), inf by sign (signature (1,18))."""
    val = x["signneg"] & y["signneg"]
    for key in set(x["supp"]) | set(y["supp"]):
        val ^= hilbert_odd_exp(x["expr"], y["expr"], key)
    return val
M = [0]*DIM2
for i in range(DIM2):
    for j in range(DIM2):
        if odd_inf_exp(basis[i], basis[j]): M[i] |= 1 << j
assert all(((M[i] >> j) & 1) == ((M[j] >> i) & 1)
           for i in range(DIM2) for j in range(DIM2))
V = [b["vec2"] for b in basis]
Vinv = mat_inv2(V, DIM2)
H = mm2(mm2(Vinv, M, DIM2), transpose2(Vinv, DIM2), DIM2)
assert mm2(mm2(V, H, DIM2), transpose2(V, DIM2), DIM2) == M
log("M (nfhilbert odd+inf) symmetric rank", rank2(M),
    "; H symmetric", all(((H[i]>>j)&1) == ((H[j]>>i)&1)
                         for i in range(DIM2) for j in range(DIM2)),
    "rank", rank2(H), "(39 = nondegenerate)")
for i, row in enumerate(H):
    log(f"H[{i:2d}] level {LEVELS[i]:2d} {vstr(row)}")
# compare to star H parsed from star .out
star_txt = open(STAR_OUT).read()
H_star = [bits([int(ch) for ch in m.group(2)])
          for m in re.finditer(r"H\[\s*(\d+)\] level\s+\d+ ([01]{39})", star_txt)]
assert len(H_star) == DIM2
log("H == star H entrywise:", H == H_star)
assert H == H_star
def pair_vec(a, b):
    # a^T H b = sum_i a_i * (row i of H . b) mod 2
    return sum(((a >> i) & 1) * dot2(H[i], b) for i in range(DIM2)) % 2
vm1 = unit_vec["-1"]
assert all(((H[i] >> i) & 1) == dot2(H[i], vm1) for i in range(DIM2))
log("(a,a)=(a,-1) on vec2 basis vectors: True")
for b in (2, -1, 5, -5, 3, -3):
    vb = vec2(str(b))
    vals = [pair_vec(el["vec2"], vb) for el in basis]
    rhs = [0 if int(str(p(f"hilbert({el['norm']},{b},2)"))) == 1 else 1
           for el in basis]
    assert vals == rhs, b
log("projection formula (x,b)_K2=(Nx,b)_Q2 for b in {2,-1,5,-5,3,-3}: PASS")
# product formula: random global pairs, e2 from H vs odd nfhilbert + inf
pool = basis + extra
random.seed(20261220)
fails = 0
for trial in range(120):
    xi = random.sample(range(len(pool)), random.randrange(0, 7))
    yi = random.sample(range(len(pool)), random.randrange(0, 7))
    xv = 0; xs = 0; xsupp = set()
    for i in xi:
        xv ^= pool[i]["vec2"]; xs ^= pool[i]["signneg"]
        xsupp |= set(pool[i]["supp"])
    yv = 0; ys = 0; ysupp = set()
    for i in yi:
        yv ^= pool[i]["vec2"]; ys ^= pool[i]["signneg"]
        ysupp |= set(pool[i]["supp"])
    xexpr = "*".join(f"({pool[i]['expr']})" for i in xi) or "1"
    yexpr = "*".join(f"({pool[i]['expr']})" for i in yi) or "1"
    eodd = xs & ys
    for key in xsupp | ysupp:
        eodd ^= hilbert_odd_exp(xexpr, yexpr, key)
    if pair_vec(xv, yv) != eodd:
        fails += 1
        log("PRODUCT FORMULA FAIL", trial,
            [pool[i]["name"] for i in xi], [pool[i]["name"] for i in yi])
log(f"product-formula validation: 120 random global pairs (pool {len(pool)} "
    f"incl. {len(extra)} extras), e2(H) vs odd nfhilbert+inf, fails {fails}")
assert fails == 0

# ---------- 5. pair(L2,units): H route vs direct alpha_j reciprocity ----------
log("=== 5. pair(L2,units) rank12 / left kernel F, two routes ===")
MatH = [bits([pair_vec(L2vec[j], u["vec2"]) for u in units]) for j in range(G)]
MatD = []
for j in range(G):
    supp = support(alpha_expr[j])
    nrm = norm_of(alpha_expr[j])
    signneg = 1 if nrm < 0 else 0
    assert str(p(f"nfeltsign(nf,{alpha_expr[j]})")) == \
        ("[-1]" if signneg else "[1]"), j
    row = []
    for u in units:
        # direct: sum over P|alpha_j odd of nfhilbert + inf
        e = signneg & u["signneg"]
        e_leg = signneg & u["signneg"]
        for key, vP in supp.items():
            e ^= hilbert_odd_exp(alpha_expr[j], u["expr"], key)
            e_leg ^= (vP & 1) * leg_at(key, u["expr"])   # tame: u unit
        assert e == e_leg, (j, u["name"])   # nfhilbert == tame leg formula
        row.append(e)
    MatD.append(bits(row))
    log(f" alpha[{j}] norm digits {len(str(abs(nrm)))} signneg {signneg} "
        f"odd support {[(prime_info[k]['p'], prime_info[k]['f'], v) for k, v in supp.items()]}")
for j in range(G):
    log(f" pair(L2[{j}], units) H-route {vstr(MatH[j])[:19]} "
        f"direct {vstr(MatD[j])[:19]}")
assert MatH == MatD
log("pair(L2,units): H-route == direct alpha_j reciprocity route (18x19)")
Mat_star = [bits([int(ch) for ch in m.group(2)])
            for m in re.finditer(r"pair\(L2\[(\d+)\], units\) ([01]{19})", star_txt)]
assert Mat_star == MatH
log("pair(L2,units) == star .out matrix entrywise: True")
rk = rank2(MatH)
leftker = left_kernel(MatH, len(units))
log(f"pair(L2,units) rank {rk}, left-kernel dim {len(leftker)}")
for c in leftker:
    log(f"  left-kernel L2 combo indices {[j for j in range(G) if (c>>j)&1]}")
assert rk == 12 and len(leftker) == 6
assert all(combo_xor(MatH, fc) == 0 for fc in F_COMBO)
assert rank2(F_COMBO + leftker) == 6
log("F combos in left kernel; rank(F combos + left kernel)=6 => spans EQUAL")
assert all(pair_vec(f, u["vec2"]) == 0 for f in Fvec for u in units)
log("pair(F,units) all zero: True")
for name in BAD:
    singles = [units[k]["name"] for k in range(len(units))
               if sum(((bad_combo[name] >> j) & 1) * ((MatH[j] >> k) & 1)
                      for j in range(G)) % 2 == 1]
    log(f"bad {name}: (lambda,unit)_2=1 for units {singles}")
    assert "fu1" in singles
log("(lambda0,beta=fu1)_2 = -1 via both routes; fu1 detects all 4 bad reps")

# ---------- 6. Direct leg certificate (star X, mod-p root arithmetic) ----------
log("=== 6. direct leg certificate: X (star factors), leg_P(beta) mod p ===")
# factor name -> (expr, poly coeffs low->high or None for units)
X_FACTORS = [("fu1",None),("fu3",None),("fu7",None),("fu8",None),
             ("fu12",None),("fu13",None),("fu15",None),("fu16",None),
             ("fu17",None),
             ("-1-z", [-1,-1]), ("Phi6(z)", [1,-1,1]),
             ("1+z^4", [1,0,0,0,1]), ("Phi12(z)", [1,0,-1,0,1]),
             ("Phi10(z)", [1,-1,1,-1,1]), ("Phi9(z)", [1,0,0,1,0,0,1]),
             ("Phi18(z)", [1,0,0,-1,0,0,1]),
             ("Phi24(z)", [1,0,0,0,-1,0,0,0,1])]
def poly_expr(coeffs):
    return "Mod(" + "+".join(f"({c})*z^{k}" for k, c in enumerate(coeffs)) + ",g)"
xvec, xsign, xsupp = 0, 0, {}
factor_data = []
for name, coeffs in X_FACTORS:
    if coeffs is None:
        el = next(u for u in units if u["name"] == name)
    else:
        el = make_el(name, poly_expr(coeffs))
    factor_data.append((name, coeffs, el))
    xvec ^= el["vec2"]; xsign ^= el["signneg"]
    for k, v in el["supp"].items(): xsupp[k] = xsupp.get(k, 0) + v
assert xvec == lam["e0"]
log("vec2(X) = lambda0 (audit filtration vec2): True; signneg(X) =", xsign)
def eval_mod(coeffs, r, prime):
    return sum(c * pow(r, k, prime) for k, c in enumerate(coeffs)) % prime
eodd = 0
for key in sorted(xsupp, key=lambda k: prime_info[k]["p"]):
    info = prime_info[key]; prime, vP = info["p"], xsupp[key]
    assert info["e"] == 1 and info["f"] == 1, (key, info)
    r = int(str(p(f"lift(nfmodpr(nf,Mod(z,g),{info['mp']}))")))
    assert eval_mod(g_c, r, prime) == 0          # P = (p, z-r), g(r)=0 mod p
    vanishing = [name for name, coeffs, el in factor_data
                 if coeffs is not None and eval_mod(coeffs, r, prime) == 0]
    beta_r = eval_mod(h_c, r, prime) * pow(2, -1, prime) % prime
    leg = 0 if pow(beta_r, (prime-1)//2, prime) == 1 else 1
    assert leg == leg_at(key, "beta")            # mod-p root = nfmodpr leg
    contrib = (vP & 1) * leg
    eodd ^= contrib
    log(f" P|{prime} r={r} v_P(X)={vP} vanishing factors {vanishing} "
        f"beta(r)={beta_r} leg_P(beta)={leg} contrib {contrib}")
einf = xsign & 0    # beta > 0 at real place (sign check in sec.2)
log(f"sum odd leg exponents {eodd}, inf exponent {einf} "
    f"=> (X,beta)_2 exponent {eodd ^ einf} by reciprocity")
assert (eodd ^ einf) == 1
log("direct certificate PASS: (lambda0,beta)_2 = -1, leg values by mod-p roots")

# ---------- 7. Reconciliation dimensions / isotropy ----------
log("=== 7. psi=0 vs units: dimension + isotropy reconciliation ===")
units_norm_vec = []
# norm+1 unit combos: kernel of norm-parity on unit_names
norm_par = [1 if n == "-1" else (0 if fu_norm_t[n] == 1 else 1)
            for n in unit_names]
# kernel of norm-parity functional on unit combos (dim 18):
i0 = norm_par.index(1)
ker = [(1 << i) | ((1 << i0) if norm_par[i] else 0)
       for i in range(len(units)) if i != i0]
assert all(dot2(c, bits(norm_par)) == 0 for c in ker) and len(ker) == 18
units_norm_vec = [combo_xor([u["vec2"] for u in units], c) for c in ker]
log("dim units vec2", rank2([u["vec2"] for u in units]),
    "dim units_norm (norm+1 combos)", rank2(units_norm_vec),
    "dim L2", rank2(L2vec), "dim F", rank2(Fvec))
log("rank(L2+units_norm)", rank2(L2vec + units_norm_vec),
    "=> dim(L2 cap units_norm) =", 18 + 18 - rank2(L2vec + units_norm_vec))
log("rank(L2+units)", rank2(L2vec + [u["vec2"] for u in units]),
    "=> dim(L2 cap units) =", 18 + 19 - rank2(L2vec + [u["vec2"] for u in units]))
assert rank2([u["vec2"] for u in units]) == 19
assert rank2(units_norm_vec) == 18
assert rank2(L2vec + units_norm_vec) == 30
assert rank2(L2vec + [u["vec2"] for u in units]) == 31
# F span = intersection: F subset both, dims match
assert rank2(Fvec + L2vec) == 18 and rank2(Fvec + units_norm_vec) == 18
log("F = L2 cap units_norm = L2 cap units (dim 6, inclusions + dim count)")
assert all(pair_vec(a, b) == 0 for a in L2vec for b in L2vec)
log("pair(L2,L2) identically 0 (L2 isotropic: F-test classes inside L2 "
    "cannot see position inside L2)")
assert all(pair_vec(a, b) == 0 for a in units_norm_vec for b in units_norm_vec)
log("pair(units_norm,units_norm) identically 0 (reciprocity, detector note)")
# odd bad primes / L_p=U_p transcript parse
lp = {int(m.group(1)): m.group(2) == "True" for m in
      re.finditer(r"p=(\d+) L_p=U_p: (True|False)", stxt)}
disc_line = re.search(r"factor\(bnf\.disc\) = \[(.*?)\]", stxt).group(1)
disc_primes = [int(x) for x in re.findall(r"(\d+), \d+", disc_line)]
poldisc_line = re.search(r"factor\(poldisc\(g\)\) = \[(.*?)\]", stxt).group(1)
poldisc_primes = [int(x) for x in re.findall(r"(\d+), \d+", poldisc_line)]
log("odd bad primes (disc):", [q for q in disc_primes if q != 2])
log("L_p=U_p transcript:", lp)
assert disc_primes == poldisc_primes
assert set(lp) == {q for q in disc_primes if q != 2} and all(lp.values())
log("all five odd bad primes L_p=U_p=True in c19_selmer.out (labelled input;")
log(" detector logic needs only alpha unit-class at odd P, i.e. L_p subset U_p)")

log("=== VERDICT ===")
log("PASS: Phi(L2) rank18, lambda0 combo/levels, beta=fu1 exact unit, "
    "H rank39 = star H, product formula 120/120, pair(L2,units) rank12 "
    "left kernel = F (H-route = direct alpha_j route = star matrix), "
    "direct mod-p leg certificate (lambda0,beta)_2=-1. "
    "GO mode A Phi(Sel^(2))=Phi(F) stands modulo labelled Phi/local/descent "
    "inputs; psi=0 (fake test space) and unit detector are compatible: "
    "F sees Q_loc=V/(L2+units_norm), units see L2/F. Mode B untouched.")
log("total s", round(time.time() - T0, 1))
