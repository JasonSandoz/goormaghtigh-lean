#!/usr/bin/env python3
"""C19 Poitou-Tate detector: F2 linear algebra from .out Phi rows.

Rows transcribed from main-workspace drafts/h2_vann_mod2_c19.out
(the .md sec.3 C19 Phi rows are wrong per STATUS.md; .out is authoritative).
If that file is present, rows are cross-checked against it by parsing.
Pure Python, no PARI, no Lean.
"""
import itertools, os, re
from math import comb

G = 18
# Selmer (fake F) basis labels and Phi rows, .out order
SEL_LABELS = [
    "fu1 fu2 fu3 fu6 fu7 fu9 fu10 fu11",
    "-1 fu1 fu2 fu3 fu4 fu6 fu7 fu9 fu12",
    "fu1 fu2 fu3 fu7 fu9 fu10 fu14",
    "fu1 fu3 fu4 fu7 fu8 fu10 fu16",
    "fu1 fu2 fu3 fu6 fu7 fu9 fu10 fu13 fu15 fu17",
    "fu1 fu3 fu4 fu5 fu6 fu7 fu9 fu13 fu15 fu18",
]
PHI_SEL = [
    [0,1,1,0,1,0,0,0,1,0,0,0,1,1,0,0,0,1],
    [0,1,0,1,1,0,0,1,1,0,1,1,1,1,0,0,0,1],
    [1,0,1,0,1,0,0,0,1,0,0,0,1,0,1,0,0,0],
    [0,1,0,0,1,0,0,1,1,0,0,0,0,0,0,1,1,0],
    [0,1,0,1,0,1,1,1,0,0,1,1,0,0,0,0,1,0],
    [1,0,0,0,0,1,1,1,0,0,1,0,1,0,1,1,1,0],
]
PHI_L2 = [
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
PHI_KNOWN = [1,1,0,0,0,0,0,0,0,0,0,0,0,1,1,0,0,1]  # L/2 mod 2, .out
U_BASIS_OUT = [
    [1,1,0,0,1,1,0,0,0,0,0,0,0,0,0,0,0,0],
    [1,1,0,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0],
    [1,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0],
    [0,0,0,0,1,0,0,0,1,0,0,0,0,0,0,0,0,0],
    [0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0],
    [0,0,0,1,0,0,0,0,0,0,0,1,0,0,0,0,0,0],
    [1,1,1,1,1,0,0,0,0,0,0,0,1,0,0,0,0,0],
    [0,1,1,1,1,0,0,0,0,0,0,0,0,1,0,0,0,0],
    [1,0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,0,0],
    [1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,1,0,0],
    [0,0,1,0,1,0,0,0,0,0,1,0,0,0,0,0,1,0],
    [0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,1],
]
C_STAR = [1,0,1,1,0,1,0,0,0,0,0,0,0,0,0,0,0,1]

def to_int(v): return sum(b << i for i, b in enumerate(v))
def dot(a, b): return bin(a & b).count("1") & 1
def rank(rows):
    basis = {}
    for r in rows:
        x = r
        while x:
            p = x.bit_length() - 1
            if p in basis: x ^= basis[p]
            else: basis[p] = x; break
    return len(basis)
def span_set(rows):
    s = {0}
    for r in rows: s |= {x ^ r for x in list(s)}
    return s
def nullspace(rows, n=G):
    # basis of {c in F2^n : dot(r,c)=0 for all r}
    piv, mat = [], [r for r in rows]
    # RREF over columns 0..n-1 (bit i = coord i)
    where = [-1]*n; row = 0
    m = mat[:]
    for col in range(n):
        sel = next((i for i in range(row, len(m)) if (m[i] >> col) & 1), None)
        if sel is None: continue
        m[row], m[sel] = m[sel], m[row]; where[col] = row
        for i in range(len(m)):
            if i != row and ((m[i] >> col) & 1): m[i] ^= m[row]
        row += 1
    basis = []
    for free in range(n):
        if where[free] != -1: continue
        c = 1 << free
        for col in range(n):
            if where[col] != -1 and ((m[where[col]] >> free) & 1): c |= 1 << col
        basis.append(c)
    return basis
def solve(rows, target):
    # coeffs x with sum x_i rows_i = target, or None
    n = len(rows); aug = [(rows[i], 1 << i) for i in range(n)]
    basis = {}
    for v, c in aug:
        x, y = v, c
        while x:
            p = x.bit_length() - 1
            if p in basis: x ^= basis[p][0]; y ^= basis[p][1]
            else: basis[p] = (x, y); break
    x, y = target, 0
    while x:
        p = x.bit_length() - 1
        if p not in basis: return None
        x ^= basis[p][0]; y ^= basis[p][1]
    return y

# --- cross-check transcription against .out if present ---
src = os.path.expanduser("~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out")
if os.path.exists(src):
    txt = open(src).read()
    sel = [list(map(int, m.split(","))) for m in
           re.findall(r"Selmer \[.*?\] L2combo=\[.*?\] Phi=\[([0-9, ]+)\]", txt)]
    l2 = [list(map(int, m.split(","))) for m in
          re.findall(r"L2\[\d+\] a=\[.*?\] ell vals \[.*?\] Phi=\[([0-9, ]+)\]", txt)]
    ub = [list(map(int, m.split(","))) for m in
          re.findall(r"U basis \[([0-9, ]+)\]", txt)]
    assert sel == PHI_SEL, "Selmer Phi transcription mismatch vs .out"
    assert l2 == PHI_L2, "L2 Phi transcription mismatch vs .out"
    assert ub == U_BASIS_OUT, "U basis transcription mismatch vs .out"
    print("transcription cross-check vs h2_vann_mod2_c19.out: PASS "
          f"({len(sel)} Selmer rows, {len(l2)} L2 rows, {len(ub)} U rows)")
else:
    print("transcription cross-check: .out not found, embedded rows used")

phi_sel = [to_int(v) for v in PHI_SEL]
phi_l2 = [to_int(v) for v in PHI_L2]
u_out = [to_int(v) for v in U_BASIS_OUT]
c_star = to_int(C_STAR); known = to_int(PHI_KNOWN)

print(f"\nPhi(L2) rank = {rank(phi_l2)} (g={G})  -> Phi: L2 -> F2^18 iso")
print(f"Phi(F) rank = {rank(phi_sel)} (dim F=6) -> loc|_F injective, F cap strict = 0")
for lab, v in zip(SEL_LABELS, PHI_SEL): print(f"  Phi[{lab}] = {v}")
combo = solve(phi_sel, known)
print(f"known point Phi(D0) in Phi(F): {combo is not None}, "
      f"coeffs (basis order) = {[ (combo>>i)&1 for i in range(6) ] if combo is not None else None}")

U = nullspace(phi_sel)
print(f"\ndim U_F = Phi(F)^perp = {len(U)}")
assert rank(u_out) == 12 and all(dot(u, r) == 0 for u in u_out for r in phi_sel)
assert span_set(u_out) == span_set(U)
print("U_F span equals .out U-basis span: PASS")
assert all(dot(c_star, r) == 0 for r in phi_sel)
print(f"c* = {C_STAR} in U_F: True, coords (c0,c1,c17) = "
      f"({C_STAR[0]},{C_STAR[1]},{C_STAR[17]}) good pattern")

# projection pi: U_F -> F2^3, coords (0,1,17)
Uset = span_set(U)
pi_image = sorted({((c>>0)&1, (c>>1)&1, (c>>17)&1) for c in Uset})
good = [c for c in Uset if (c&1) and not ((c>>1)&1) and ((c>>17)&1)]
print(f"\npi(U_F) = {pi_image}  (rank {rank([to_int(list(p)) for p in pi_image])})")
print(f"good-pattern affine space G in U_F: |G| = {len(good)}, dim = {len(good).bit_length()-1}")
assert len(good) == 512

# bad functionals on U_F: v|_U constant 1 on G
# v|_U = lam0 ev0 + lam1 ev1 + lam17 ev17, lam0+lam17=1
bad_reps = {}
for lam in [(1,0,0),(1,1,0),(0,0,1),(0,1,1)]:
    v = (lam[0]<<0) | (lam[1]<<1) | (lam[2]<<17)
    assert all(dot(v, c) == 1 for c in good)
    bad_reps[lam] = v
print("\nbad functionals (single extra class kills pattern iff Phi(xi) mod Phi(F)")
print("is one of these 4 cosets; reps e0, e0+e1, e17, e1+e17):")
spanF = span_set(phi_sel)
cosets = []
for lam, v in bad_reps.items():
    coset = frozenset(v ^ s for s in spanF); cosets.append(coset)
    print(f"  lam={lam} rep coords {[i for i in range(G) if (v>>i)&1]}")
assert len(set(cosets)) == 4
print(f"quotient F2^18/Phi(F): {2**12} classes, bad = 4, "
      f"fraction {4/4096:.6f} = 1/1024")
# verify exhaustively: v kills G iff v in a bad coset
kill = [v for v in range(1 << G) if all(dot(v, c) == 1 for c in good)]
assert set(kill) == set().union(*[set(c) for c in cosets])
print(f"exhaustive check over all 2^18 v: #v constant-1 on G = {len(kill)} "
      f"= 4 cosets x |Phi(F)|={len(spanF)}: PASS")
# c* survival: one linear condition
print(f"c* survives extra xi iff dot(Phi(xi), c*) = 0 (1 linear condition; "
      f"{sum(1 for v in range(1<<G) if dot(v,c_star)==0)} of 2^18 v)")

# pattern survival vs k extra classes: span of functionals on U_F (dim-12 dual)
# contains no bad functional. Exact count of k-dim subspaces of F2^12
# avoiding the 4 bad vectors (inclusion-exclusion over bad subsets;
# bad span = span{ev0,ev1,ev17} dim 3, bad = 4 of its 7 nonzero vectors).
def gauss_binom(n, k):
    if k < 0 or k > n: return 0
    num = den = 1
    for i in range(k):
        num *= (1 << (n - i)) - 1; den *= (1 << (k - i)) - 1
    return num // den
# identify bad functionals with vectors in F2^12 via restriction coords on U basis;
# only their span dims per subset matter:
bad_vecs = [bad_reps[lam] for lam in [(1,0,0),(1,1,0),(0,0,1),(0,1,1)]]
# restriction map v -> (dot(v,u))_u is iso F2^18/Phi(F) -> (U_F)^*; span dim preserved
print("\nk = dim span Phi(extra) functionals on U_F (k <= dim ker psi,")
print("    k = dim ker psi - dim strict): #k-subspaces of (U_F)^* (dim 12)")
print("    containing no bad functional / total  [heuristic only, not a proof]")
for k in range(0, 13):
    total = gauss_binom(12, k); avoid = 0
    for r in range(5):
        for subset in itertools.combinations(bad_vecs, r):
            d = rank(list(subset))
            # #k-subspaces containing span(subset): gauss_binom(12-d, k-d)
            avoid += ((-1) ** r) * gauss_binom(12 - d, k - d)
    print(f"  k={k:2d}  avoid={avoid:>12d}  total={total:>12d}  "
          f"frac={avoid/total if total else 0:.6f}")

# PT dimension bookkeeping (cohomology; see .md for derivation/labels)
print("""
PT bookkeeping (g=18, dim F=6, k=dim ker psi, r=dim im psi<=6,
s=dim strict Selmer at 2, s<=k since F cap strict=0):
  dim H1(Q2,J[2]) = 36 = dim norm-square classes in K2*/sq
  dim L2 = 18 maximal isotropic; dim units_norm = 18 maximal isotropic
  dim(L2+units_norm) = 30, dim(L2 cap units_norm) = 6 = dim F
  dim Q_loc = 36-30 = 6;  (L2+units_norm)^perp = L2 cap units_norm = F
  => Hilbert pairing F x Q_loc perfect; detector rank 6, kernel = ker psi
  dim Sel = 6+k;  dim loc2(Sel) = 6+k-s <= 18  =>  k-s <= 12
  Greenberg-Wiles: dim Sel_relaxed(2) - dim Sel_strict(2) = 18 (identity)
  no bound on k, s, or Phi(extra) position follows""")
print("\nALL CHECKS PASS")
