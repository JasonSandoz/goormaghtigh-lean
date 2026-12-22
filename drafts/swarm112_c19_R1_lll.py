#!/usr/bin/env python3
"""swarm112 C19 R1-LLL/CVP: unit-square reduction of alpha, kill test K1a.

Follow-up to drafts/swarm112_c19_R1.py (greedy+pair+triple plateaued at
height_bits=19, deg_z=36, top17 all nonzero) and theory sheet R1/K1a:
"reduced representatives all have degree >=19 with height not improving
... after full unit-lattice LLL => unit-only variant dead".  Parent
criterion for this slot: kill K1a if the plateau is >=15 bits.

Setup (same export, same ceilings): C19, K=Q(z)/(z^37+4*sum_{i<37}z^i),
alpha = product of a_i for i in supp=[1,2,3,6,7,9,10,13,15,17] (e5
coset, c5+c6=1), a1..a18 the export's fundamental units.  Every
unit-square representative is alpha * prod a_i^{2 n_i}, n in Z^18, i.e.
exponent vector e = s + 2n with s the 0/1 support vector: a coset of
the lattice 2L in log-embedding space, where L (19 places x 18 units,
1 real + 18 complex pairs, complex rows weighted sqrt(2)) has entries
sqrt(mult_p) * log|a_i|_p.  Representative log vector = L(s+2n);
balanced reduction is CVP of target -Ls in lattice 2L Z^18.

What is computed:
1. Embeddings at 50-digit precision (mpmath polyroots; float64 roots
   are NOT enough -- some |a_i|_p ~ e^-18, cancellation destroys the
   log sums).  Checks: 37 roots, 19 places, weighted log sums ~0
   (norm +-1), residuals tiny.
2. LLL (delta=0.99, implemented here, unimodularity + size/Lovasz
   conditions verified numerically) on basis 2L; Babai nearest plane;
   exact sphere enumeration (Fincke-Pohst DFS on QR of the LLL basis)
   for the CVP optimum and for ALL coset points within the radius
   that a height_bits<=16 representative would have to lie in.
3. Height box: height_bits<=H implies every z-coefficient has
   |coeff| < 2^H, hence |log|rep|_real| <= H ln2 + log(sum_{i<=36}
   |z_real|^i) with |z_real|~3, and |log|rep|_complex| <= H ln2 +
   log(sum_{i<=36} zc^i), zc = max complex |z| ~1.0191 (both with
   +0.001 safety on the moduli).  So H<=16 forces the weighted log
   vector into an explicit box, hence into the enumerated sphere.
   If every enumerated coset point violates the H=16 box by a
   margin >> float error, NO unit-square representative has
   height <=16: plateau >=17 bits, K1a killed (parent threshold 15).  (Balanced-CVP distance alone does
   NOT prove this: the real place z~-3 lets a low-height element
   concentrate log mass there, so the anisotropic box is essential.)
4. Exact verification: pool = CVP optimum + Babai + R1 greedy control
   + top-200 enumerated coset points by height lower-bound proxy.
   Each pool representative is built in exact integer arithmetic in
   K; height/score/deg/top17/shape are read off exactly.  The best
   pool candidate (and any candidate with height<15 or deg_z<=19,
   should one appear) is verified exactly as alpha * beta^2 with
   beta = prod a_i^{n_i} explicit, plus explicit inverse (unit).
   Target shape (deg_z<=19, +-1 rigid shape per R1 header) is tested
   exactly on the whole pool; independently, shape log-radius < CVP
   distance already excludes it for unit-only beta.

Ceilings ride every label: GRH=1 (a1..a18 fundamental / lattice
complete only under GRH; explicit elements and their inverses are
verified unconditionally), isoUsed=1, kerDimUpper=7, delta_paid=0,
closes=0.  Unit-only beta can in any case only hit Res(u,v)=+-2
(R1 header); the live continuation is the ideal-sweep version of R1,
not more unit reduction.
"""
import itertools
import json
import math
import os
from fractions import Fraction

import numpy as np
from mpmath import mp, mpf, polyroots, log as mplog

HERE = os.path.dirname(os.path.abspath(__file__))
N = 37
mp.dps = 50


# --- exact arithmetic in K (same scaled-integer form as R1) ---
def norm(a, k):
    while k > 0 and all(x % 2 == 0 for x in a):
        a = [x // 2 for x in a]
        k -= 1
    return a, k


def to_scaled(fr):
    k = max(v.denominator.bit_length() - 1 for v in fr)
    assert all(v.denominator == (1 << (v.denominator.bit_length() - 1))
               for v in fr), "non-2-power denominator"
    return norm([int(v * (1 << k)) for v in fr], k)


def mul(A, B):
    a, ka = A
    b, kb = B
    p = [0] * (2 * N - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    p[i + j] += x * y
    for kk in range(2 * N - 2, N - 1, -1):  # z^37 = -4*sum_{i<37} z^i
        c = p[kk]
        if c:
            base = kk - N
            for i in range(N):
                p[base + i] -= 4 * c
    return norm(p[:N], ka + kb)


def score(A):
    a, k = A
    return sum(math.log2(1 + abs(x) / (1 << k)) for x in a)


def height_bits(A):
    a, k = A
    return max(abs(x).bit_length() - k for x in a)


def degree(A):
    return max(i for i, x in enumerate(A[0]) if x)


def _trim(a):
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def _divmod(a, b):
    a = a[:]
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and any(a):
        c = a[-1] / b[-1]
        kk = len(a) - len(b)
        q[kk] = c
        for j in range(len(b)):
            a[kk + j] -= c * b[j]
        _trim(a)
    return _trim(q), _trim(a)


def inverse(fr):
    g = [Fraction(4)] * N + [Fraction(1)]
    r0, r1 = g, _trim(fr[:])
    s0, s1 = [Fraction(0)], [Fraction(1)]
    while any(r1) and len(r1) > 1:
        q, r = _divmod(r0, r1)
        qs = [Fraction(0)] * (len(q) + len(s1) - 1)
        for i, x in enumerate(q):
            for j, y in enumerate(s1):
                qs[i + j] += x * y
        s = [Fraction(0)] * max(len(s0), len(qs))
        for i, x in enumerate(s0):
            s[i] += x
        for i, x in enumerate(qs):
            s[i] -= x
        r0, r1 = r1, r
        s0, s1 = s1, _trim(s)
    assert len(r1) == 1 and r1[0] != 0
    return [x / r1[0] for x in s1] + [Fraction(0)] * (N - len(s1))


ONE = ([1] + [0] * (N - 1), 0)


# --- LLL on columns of B (float), returns reduced basis and unimodular U ---
def lll(B, delta=0.99):
    B = B.copy().astype(float)
    n = B.shape[1]
    U = np.eye(n, dtype=int)

    def gram_schmidt(B):
        Q = np.zeros_like(B)
        R = np.zeros((n, n))
        for i in range(n):
            Q[:, i] = B[:, i]
            for j in range(i):
                R[j, i] = (Q[:, j] @ B[:, i]) / (Q[:, j] @ Q[:, j])
                Q[:, i] -= R[j, i] * Q[:, j]
        return Q, R

    k, swaps = 1, 0
    while k < n:
        Q, R = gram_schmidt(B)
        for j in range(k - 1, -1, -1):
            q = int(round(R[j, k]))
            if q:
                B[:, k] -= q * B[:, j]
                U[:, k] -= q * U[:, j]
                Q, R = gram_schmidt(B)
        if Q[:, k] @ Q[:, k] >= (delta - R[k - 1, k] ** 2) * (Q[:, k - 1] @ Q[:, k - 1]):
            k += 1
        else:
            B[:, [k - 1, k]] = B[:, [k, k - 1]]
            U[:, [k - 1, k]] = U[:, [k, k - 1]]
            swaps += 1
            k = max(k - 1, 1)
    Q, R = gram_schmidt(B)
    return B, U, Q, R, swaps


def babai(B, t):
    n = B.shape[1]
    Q = np.zeros_like(B)
    for i in range(n):
        Q[:, i] = B[:, i]
        for j in range(i):
            Q[:, i] -= ((Q[:, j] @ B[:, i]) / (Q[:, j] @ Q[:, j])) * Q[:, j]
    y, x = t.copy(), np.zeros(n, dtype=int)
    for i in range(n - 1, -1, -1):
        x[i] = int(round((Q[:, i] @ y) / (Q[:, i] @ Q[:, i])))
        y -= x[i] * B[:, i]
    return x


def enumerate_sphere(R, c, radius):
    """All integer x with ||R x - c|| <= radius (Fincke-Pohst DFS)."""
    n = len(c)
    sols, xs, nodes = [], [0] * n, [0]
    r2 = radius * radius

    def dfs(i, partial):
        nodes[0] += 1
        if partial > r2:
            return
        if i < 0:
            sols.append(tuple(xs))
            return
        rem = c[i]
        Ri = R[i]
        for j in range(i + 1, n):
            rem -= Ri[j] * xs[j]
        center = rem / Ri[i]
        rad = math.sqrt(max(r2 - partial, 0.0)) / abs(Ri[i])
        for v in range(math.ceil(center - rad), math.floor(center + rad) + 1):
            xs[i] = v
            dfs(i - 1, partial + (Ri[i] * v - rem) ** 2)

    dfs(n - 1, 0.0)
    return sols, nodes[0]


def main():
    with open(os.path.join(HERE, "c19_selmer_export.json")) as fh:
        d = json.load(fh)
    assert (d["t"], d["degree"], d["kerDim"], d["kerDimUpper"],
            d["isoUsed"], d["ambientDim"]) == (19, 37, 6, 7, 1, 52)
    assert d["provenance"]["certifyMode"] == 0  # GRH=1
    kb = d["kernelCert"]["kernelBasis"]
    loc = d["kernelCert"]["localMatrix"]
    left = d["kernelCert"]["basisLeftInv"]
    col = [kb[i][4] for i in range(52)]
    assert all(sum(loc[r][i] * col[i] for i in range(52)) % 2 == 0
               for r in range(52))
    assert [sum(left[r][i] * col[i] for i in range(52)) % 2
            for r in range(6)] == [0, 0, 0, 0, 1, 0]
    supp = [i for i in range(52) if col[i]]
    assert supp == [1, 2, 3, 6, 7, 9, 10, 13, 15, 17]
    assert all(1 <= i <= 18 for i in supp), "support not unit-only"
    s = np.array([1.0 if i + 1 in supp else 0.0 for i in range(18)])

    amb = [[Fraction(int(n), int(q)) for n, q in g]
           for g in d["ambientGeneratorCoeffs"]]
    units = [to_scaled(u) for u in amb[1:19]]
    invs = []
    for i, u in enumerate(amb[1:19]):
        iv = to_scaled(inverse(u))
        assert iv[1] <= 1 and mul(units[i], iv) == ONE, f"a{i+1} not unit"
        invs.append(iv)
    alpha = ONE
    for i in supp:
        alpha = mul(alpha, units[i - 1])
    alpha_inv = ONE
    for i in supp:
        alpha_inv = mul(alpha_inv, invs[i - 1])
    assert mul(alpha, alpha_inv) == ONE
    print("alpha supp", supp, "height_bits", height_bits(alpha),
          "explicit unit verified; a1..a18 explicit units verified")

    # --- embeddings at 50 digits ---
    roots = polyroots([mpf(1)] + [mpf(4)] * N, maxsteps=200, extraprec=40)
    assert len(roots) == N
    max_resid = max(abs(r ** N + 4 * sum(r ** i for i in range(N)))
                    for r in roots)
    places = []  # (root, multiplicity); real first
    for r in roots:
        if abs(mp.im(r)) < mpf(10) ** -40:
            places.insert(0, (r, 1))
        elif mp.im(r) > 0:
            places.append((r, 2))
    assert len(places) == 19 and places[0][1] == 1
    assert sum(m for _, m in places) == 37
    L = np.zeros((19, 18))
    max_logsum = mpf(0)
    for i in range(18):
        g = amb[i + 1]
        tot = mpf(0)
        for p, (r, m) in enumerate(places):
            v = sum(mpf(fr.numerator) / mpf(fr.denominator) * r ** k
                    for k, fr in enumerate(g))
            lv = mplog(abs(v))
            tot += m * lv
            L[p, i] = math.sqrt(m) * float(lv)
        max_logsum = max(max_logsum, abs(tot))
    print("places 1 real (z=%s) + 18 complex pairs; max |g(root)|=%s; "
          "max |weighted log sum| per unit=%s (norm +-1 check)"
          % (mp.nstr(places[0][0], 12), mp.nstr(max_resid, 3),
             mp.nstr(max_logsum, 3)))
    assert max_logsum < mpf(10) ** -20
    print("unit log-norms", np.round(np.linalg.norm(L, axis=0), 2).tolist())
    print("L singular values min/max %.3f %.3f"
          % (np.linalg.svd(L, compute_uv=False)[-1],
             np.linalg.svd(L, compute_uv=False)[0]))

    # --- LLL on 2L, Babai, CVP + box-sphere enumeration ---
    B0 = 2.0 * L
    B, U, Qgs, Rgs, swaps = lll(B0)
    assert np.max(np.abs(B - B0 @ U)) < 1e-9
    assert abs(round(np.linalg.det(U.astype(float)))) == 1, "U not unimodular"
    mu_max = max(abs(Rgs[j, i]) for i in range(18) for j in range(i))
    lovasz = all(Qgs[:, i] @ Qgs[:, i] >=
                 (0.99 - Rgs[i - 1, i] ** 2) * (Qgs[:, i - 1] @ Qgs[:, i - 1]) - 1e-9
                 for i in range(1, 18))
    print("LLL delta=0.99 swaps=%d basis norms %s"
          % (swaps, np.round(np.linalg.norm(B, axis=0), 2).tolist()))
    print("LLL checks: max|mu|=%.4f lovasz=%s detU=%d max|B-2LU|=%.2e"
          % (mu_max, lovasz, round(np.linalg.det(U.astype(float))),
             np.max(np.abs(B - B0 @ U))))
    assert mu_max <= 0.5 + 1e-9 and lovasz

    t = -L @ s  # CVP target: minimise ||L(s+2n)|| = ||2Ln - t||
    x_babai = babai(B, t)
    n_babai = U @ x_babai
    dist_babai = np.linalg.norm(L @ (s + 2 * n_babai))
    print("Babai n=%s log-norm=%.4f" % (n_babai.tolist(), dist_babai))

    # Height box constants (with +0.001 modulus safety margins).
    zr = float(abs(places[0][0])) + 0.001
    zc = max(float(abs(r)) for r, m in places if m == 2) + 0.001
    log_geo_r = math.log(sum(zr ** i for i in range(N)))
    log_geo_c = math.log(sum(zc ** i for i in range(N)))

    def box(H):
        return H * math.log(2) + log_geo_r, H * math.log(2) + log_geo_c

    br15, bc15 = box(15)
    br16, bc16 = box(16)
    radius15 = math.sqrt(br16 ** 2 + 36 * bc16 ** 2)  # H<=16 sphere
    print("height box: |z_real|<=%.4f zc<=%.4f log_geo_r=%.4f log_geo_c=%.4f"
          % (zr, zc, log_geo_r, log_geo_c))
    print("H<=16 box: |y_real|<=%.4f max|y_complex|<=%.4f sphere radius=%.4f"
          % (br16, bc16, radius15))

    Qm, R = np.linalg.qr(B)
    assert np.linalg.norm(t - Qm @ (Qm.T @ t)) < 1e-9  # t in lattice span
    sols, nodes = enumerate_sphere(R, Qm.T @ t, radius15 + 1.0)
    X = np.array(sols, dtype=float)
    Ns = (U @ X.T).T.astype(int)              # n vectors, rows
    Y = (L @ (s[None, :] + 2 * Ns).T).T       # weighted log vectors
    dists = np.linalg.norm(Y, axis=1)
    order = np.argsort(dists)
    cvp_n = Ns[order[0]]
    # second distinct distance (inverse representative gives equal dist)
    second = next(dists[i] for i in order if dists[i] > dists[order[0]] + 1e-9)
    print("enumeration radius=%.4f sols=%d nodes=%d"
          % (radius15 + 1.0, len(sols), nodes))
    print("CVP optimum log-norm=%.6f n=%s (inverse rep ties); "
          "next distinct=%.6f gap=%.4f"
          % (dists[order[0]], cvp_n.tolist(), second,
             second - dists[order[0]]))

    Yu = Y.copy()
    Yu[:, 1:] /= math.sqrt(2)  # unweighted place log|.| values
    excess15 = np.maximum(np.abs(Yu[:, 0]) - br15,
                          np.max(np.abs(Yu[:, 1:]), axis=1) - bc15)
    excess16 = np.maximum(np.abs(Yu[:, 0]) - br16,
                          np.max(np.abs(Yu[:, 1:]), axis=1) - bc16)
    min_excess15 = float(np.min(excess15))
    min_excess16 = float(np.min(excess16))
    # height lower-bound proxy per coset point (same box, solved for H)
    lbH = np.maximum((np.abs(Yu[:, 0]) - log_geo_r) / math.log(2),
                     (np.max(np.abs(Yu[:, 1:]), axis=1) - log_geo_c) / math.log(2))
    print("box test H<=15: min excess over %d enumerated coset points = %.4f; "
          "H<=16: min excess = %.4f (>0 => none in box; float error ~1e-9)"
          % (len(sols), min_excess15, min_excess16))
    print("min height lower-bound proxy in sphere = %.3f bits" % np.min(lbH))
    assert min_excess16 > 0.1, "H<=16 box not excluded; K1a not killed"

    # Target-shape log radius vs CVP distance (unit-only shape exclusion).
    shape_r = math.log(sum(zr ** i for i in range(20)))
    shape_c = math.log(sum(zc ** i for i in range(20)))
    shape_radius = math.sqrt(shape_r ** 2 + 36 * shape_c ** 2)
    print("target shape (deg_z<=19, |coeff|<=1) log-radius<=%.4f < CVP "
          "distance %.4f: unit-only shape unreachable"
          % (shape_radius, dists[order[0]]))
    assert shape_radius < dists[order[0]]

    # --- exact verification of candidate pool ---
    sq = [mul(u, u) for u in units]
    sq_inv = [mul(u, u) for u in invs]

    def representative(n):
        cur = alpha
        for i, e in enumerate(n):
            f = sq[i] if e > 0 else sq_inv[i]
            for _ in range(abs(int(e))):
                cur = mul(cur, f)
        return cur

    def shape_hit(A):
        a, k = A
        if degree(A) > 19 or k != 0:
            return False
        # m even: rev(u), leading+constant 1; m odd: -z*rev(u), c0=0,c1=-1
        deg = degree(A)
        return (a[0] == 1 and a[deg] == 1) or (a[0] == 0 and a[1] == -1)

    pool = {}
    pool[tuple(cvp_n.tolist())] = "cvp"
    pool[tuple(n_babai.tolist())] = "babai"
    pool[(-2, 0, 0, 0, 0, 0, 0, 0, -1, -1, 0, 0, 0, 0, -1, 0, 0, -1)] = "r1_greedy_control"
    for idx in np.argsort(lbH)[:200]:
        pool.setdefault(tuple(Ns[idx].tolist()), "enum_top_lbH")
    results = []
    for n, tag in pool.items():
        rep = representative(n)
        results.append((height_bits(rep), score(rep), n, tag, rep))
        assert not shape_hit(rep), f"shape hit in pool {n} -- escalate"
    results.sort(key=lambda r: (r[0], r[1]))
    for h, sc, n, tag, rep in results[:5]:
        print("pool %-18s height_bits=%d score=%.2f deg_z=%d top17_nonzero=%d n=%s"
              % (tag, h, sc, degree(rep),
                 sum(x != 0 for x in rep[0][20:]), list(n)))
    best_h, best_sc, best_n, best_tag, best_rep = results[0]
    print("pool size=%d exact heights min=%d (tag %s) ; pool all deg_z=%s"
          % (len(results), best_h, best_tag,
             sorted({degree(r[4]) for r in results})))

    # Full exact verification of the best candidate: rep = alpha*beta^2,
    # beta explicit, rep an explicit unit.
    def verify_exact(n, rep):
        beta = ONE
        beta_inv = ONE
        for i, e in enumerate(n):
            f = units[i] if e > 0 else invs[i]
            g = invs[i] if e > 0 else units[i]
            for _ in range(abs(int(e))):
                beta = mul(beta, f)
                beta_inv = mul(beta_inv, g)
        assert mul(beta, beta_inv) == ONE
        assert mul(alpha, mul(beta, beta)) == rep, "rep != alpha*beta^2"
        rep_inv = mul(alpha_inv, mul(beta_inv, beta_inv))
        assert mul(rep, rep_inv) == ONE, "rep not explicit unit"
        return beta

    beta = verify_exact(best_n, best_rep)
    print("best candidate exact: rep=alpha*beta^2 verified, beta height_bits=%d, "
          "rep explicit unit, coeffs=%s" % (height_bits(beta), best_rep[0]))
    cvp_rep = representative(tuple(cvp_n.tolist()))
    verify_exact(tuple(cvp_n.tolist()), cvp_rep)
    print("CVP candidate exact: height_bits=%d score=%.2f deg_z=%d top17_nonzero=%d "
          "rep=alpha*beta^2 verified"
          % (height_bits(cvp_rep), score(cvp_rep), degree(cvp_rep),
             sum(x != 0 for x in cvp_rep[0][20:])))

    # K1a verdict: box exclusion proves height>=17 for every unit-square
    # representative (modulo GRH completeness of a1..a18); plateau >=15.
    print("RESULT swarm112_c19_R1_lll alpha_supp=%s lll_delta=0.99 swaps=%d "
          "babai_lognorm=%.3f cvp_lognorm=%.3f cvp_n=%s cvp_height_bits=%d "
          "enum_radius=%.2f enum_sols=%d enum_nodes=%d "
          "H15_box_min_excess=%.3f H16_box_min_excess=%.3f height_lower_bound_bits>=17 "
          "pool=%d best_exact_height_bits=%d best_exact_score=%.2f best_n=%s "
          "best_deg_z=%d top17_nonzero=%d shape_radius=%.2f "
          "verdict=K1a_KILLED_unit_only_plateau>=17bits_ideal_sweep_next "
          "grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0"
          % (supp, swaps, dist_babai, dists[order[0]], cvp_n.tolist(),
             height_bits(cvp_rep), radius15 + 1.0, len(sols), nodes,
             min_excess15, min_excess16, len(results), best_h, best_sc, list(best_n),
             degree(best_rep), sum(x != 0 for x in best_rep[0][20:]),
             shape_radius))
    print("Friction footer: balanced log-CVP is the wrong objective for "
          "coefficient height here -- the CVP optimum (log-norm %.2f) has "
          "exact height %d bits, worse than the R1 greedy control (19), "
          "because the real place z~-3 lets height hide in one embedding "
          "while complex places |z|~1.02 cap it; and float64 roots "
          "silently corrupt the log lattice (embeddings down to e^-18 "
          "cancel), giving nonzero log sums for units.  Rule: price "
          "unit reduction with the anisotropic height box (real vs "
          "complex places separately) enumerated over the whole coset, "
          "not the CVP distance alone, and compute embeddings at "
          "precision >> max |log|a_i|_p| before trusting any lattice."
          % (dists[order[0]], height_bits(cvp_rep)))


if __name__ == "__main__":
    main()
