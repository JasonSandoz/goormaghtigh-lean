#!/usr/bin/env python3
"""t9 extra witness: 1 independent resolved ker pattern. NO heavy CAS.

Route2a counting (delta_t9_sideal_parity.py): kerDim=4, D0 line
resolved, unresolved=3 > B9=2, need >=1 more witness or row.
FOUND (witness, not row): Mumford divisor
  u = y^2-y+1,  v = 2y-1,  h = 1+4*sum_{i=1}^{17} y^i  (=4*f9+1),
  u | v^2-h exactly (h mod u = -3 = v^2 mod u), u separable,
  gcd(u,h)=1, deg u=2 <= genus 8.
Its delta = (-1)^2 u(1/z) = (1-z+z^2)/z^2 in K=Q[z]/(g),
g=z^17+4(z^16+...+1), equals ambient a1*a2 mod squares:
exact square certificate w embedded below, verified here by
Fraction polynomial arithmetic mod g:
  w^2 * (a1*a2) * z^2 == 1-z+z^2   (mod g).
Ambient vector support {1,2} = kernelBasis column 0, so ker
coords (1,0,0,0), independent of D0 coords (1,0,0,1).
Resolved span dim 2, unresolved = 4-2 = 2 <= B9=2: Route2a
counting pays. Labels whole: ambient GRH-conditional, coords
off-target (not T1=(1,0,1,1)/T2=(0,0,1,0), so cond1 repair
NOT claimed), delta_class<=2 NOT proved by this alone
(Route2a identification + theory fields still owed).
Discovery: generalised aux-ell sieve over all 16 ker combos
(box search sieves T1/T2 only, hence missed this u at H=1);
w found by one nfinit nffactor, proof here is exact recheck.
"""
import copy, hashlib, json, sys
from fractions import Fraction as F

PATH = "drafts/t9_selmer_fast_v3.json"
U = [1, -1, 1]            # y^2-y+1, low->high
V = [-1, 2]               # 2y-1
SUPPORT = [1, 2]          # ambient generators a1*a2
COORDS = (1, 0, 0, 0)     # ker coords of witness
W = [F(1), F(0), F(2), F(0), F(2), F(0), F(2), F(0), F(1, 2),
     F(1), F(-1, 2), F(1, 2), F(-1, 2), F(1, 2), F(-1, 2),
     F(1, 2), F(1, 4)]   # w(z), low->high, deg 16

def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

def pmul(a, b):
    c = [F(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[i + j] += x * y
    return trim(c)

def pmod(a, m):
    a = [F(x) for x in a]
    while len(a) >= len(m) and any(a):
        k = len(a) - len(m)
        coef = a[-1] / m[-1]
        for i in range(len(m)):
            a[k + i] -= coef * m[i]
        a = trim(a)
    return a

def rank(rows):
    rows = [r[:] for r in rows if any(r)]
    r = 0
    for c in range(len(rows[0])):
        p = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if p is None:
            continue
        rows[r], rows[p] = rows[p], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [x ^ y for x, y in zip(rows[i], rows[r])]
        r += 1
    return r

def analyse(d, u=U, v=V, support=SUPPORT, w=W, coords=COORDS):
    assert d["t"] == 9 and d["degree"] == 17 and d["slack"] == 2
    assert d["kerDim"] == 4 and d["d0Coords"] == [1, 0, 0, 1]
    # Mumford identity: u | v^2 - h, h = 1 + 4*sum_{i=1}^{17} y^i
    h = [F(1)] + [F(4)] * 17
    diff = pmul([F(x) for x in v], [F(x) for x in v])
    diff = [ (diff[i] if i < len(diff) else F(0)) - h[i]
             for i in range(len(h)) ]
    assert pmod(diff, [F(x) for x in u]) == [F(0)], "mumford"
    assert pmod(h, [F(x) for x in u]) == [F(-3)], "h_mod_u"  # gcd(u,h)=1
    # u separable: gcd(u,u')=1 via resultant-free check u' = 2y-1,
    # u(1/2)=3/4 != 0
    assert F(1, 4) - F(1, 2) + 1 != 0
    # square certificate mod g: w^2 * prod a_i * z^2 == 1-z+z^2
    g = [F(4)] * 17 + [F(1)]
    lhs = pmul(w, w)
    for i in support:
        gen = [F(int(n), int(q)) for n, q in d["ambientGeneratorCoeffs"][i]]
        lhs = pmul(lhs, gen)
    lhs = pmul(lhs, [F(0), F(0), F(1)])          # * z^2
    assert pmod(lhs, g) == [F(1), F(-1), F(1)], "square_cert"
    # coords: ambient support vector = sum coords_j * kernelBasis col j
    amb = [0] * 32
    for i in support:
        amb[i] = 1
    kb = [[d["kernelBasis"][i][j] for i in range(32)] for j in range(4)]
    combo = [sum(coords[j] * kb[j][i] for j in range(4)) % 2
             for i in range(32)]
    assert combo == amb, "coords"
    M = d["localMatrix"]
    assert all(sum(a * b for a, b in zip(row, amb)) % 2 == 0
               for row in M), "in_ker"
    # independence from D0, unresolved count
    assert rank([list(coords), d["d0Coords"]]) == 2
    unresolved = d["kerDim"] - 2
    assert unresolved == 2 <= d["slack"]
    return unresolved

def main():
    raw = open(PATH, "rb").read()
    d = json.loads(raw)
    unresolved = analyse(d)
    if "--self-test" in sys.argv:
        muts = 0
        bad_w = W[:]; bad_w[0] += 1
        for kw in [dict(w=bad_w), dict(v=[1, 2]), dict(support=[1, 3]),
                   dict(coords=(0, 1, 0, 0)), dict(u=[1, 1, 1])]:
            try:
                analyse(d, **kw)
            except AssertionError:
                muts += 1
        m = copy.deepcopy(d); m["slack"] = 1
        try:
            analyse(m)
        except AssertionError:
            muts += 1
        assert muts == 6, muts
        print(f"RESULT delta_t9_extra_row selftest=1 mutations_rejected={muts}")
    print("RESULT delta_t9_extra_row t=9 witness=1 row=0 "
          "u=y^2-y+1 v=2y-1 support=1,2 coords=1,0,0,0 "
          "d0_coords=1,0,0,1 independent=1 kerDim=4 resolved_dim=2 "
          f"unresolved={unresolved} B9=2 pays_counting=1 "
          "off_target=1 cond1_repair_claimed=0 grh=1 "
          "delta_class_proved=0 "
          f"sha256={hashlib.sha256(raw).hexdigest()[:12]}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
# Friction: box-search sieve masks only T1/T2 targets, so an
# H=1 witness at coords (1,0,0,0) was invisible to stage B;
# generalised 16-combo sieve found 9 H=1 survivors in 0.2s.
# Rule: witness searches sieve all ker combos and exact-verify
# every survivor class, target labels applied after, not before.
# Measure: next t9 artefact = exact-verifier record for this u
# (bnfinit slot) + cond2/enlarged-Gamma recompute with
# Gamma=<D0,D1>, 0 new delta counting sheets.
