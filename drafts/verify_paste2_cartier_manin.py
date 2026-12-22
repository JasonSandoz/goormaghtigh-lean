#!/usr/bin/env python3
"""Verify pasted lead (2026-12-21 13:42 PST, NOT settled fact): Cartier-Manin
collapse for prime slices p=t>=5 of Goormaghtigh R1.H2.

RESULT verify_paste2_cartier_manin primes=5,7,11,13,17,19,23 model_id=1 smooth=1 rowpair=1 rank_eq_m=1 charpoly=1 trace_modp=1 a1_pointcount_int=1 det_product=1 detA_detBtilde_individual=UNTESTABLE_ABtilde_undefined negcontrol=1 in_tree_prior=0 delta_paid=0 closes=0
EXIT:0

Claim tested. p prime >=5, g=p-1, m=(p-1)/2, over F_p
  f_p(y) = 4 (y^p+1) (y-1)^(p-1) - 3,   curve W^2 = f_p(y).
  (i)   Cartier-Manin rows pair: M_{2r-1,j} = M_{2r,j} (r=1..m, all j).
  (ii)  rank(M_p) = p-rank = a-number = m.
  (iii) det(TI-M_p) = T^m prod_{k=1}^m (T-lambda_k),
        lambda_k = C(m,k) (-3)^(m-k) 8^k  (mod p).
  (iv)  trace / a1(p) = (5/p) - (-3/p)   (Legendre symbols).
  (v)   reduced m x m block N_p = A D Btilde with
        det A = (-1)^(m(m-1)/2), D_{k,k}=(-1)^(k-1) C(m,k)(-3)^(m-k) 4^k,
        det Btilde = 2^(m(m+1)/2).

Convention (paste does not state it; this is the standard one and the one
under which (i) is a ROW statement): if f_p^m = sum_n c_n y^n in F_p[y],
  M_{i,j} = c_{i p - j},   i,j = 1..g.
Under the transpose convention (i) becomes column pairing instead; the
script asserts row-pairing holds and column-pairing fails, pinning this.

Model tie to in-tree curve: C_t: W^2 = 4 R_{2t}(y) - 3, R_{2t}=sum_{i<2t} y^i,
genus t-1. For t=p prime, mod p: 4R_{2p}-3 = f_p coefficientwise, because
(y^{2p}-1)/(y-1) = (y^2-1)^p/(y-1) = (y-1)^(p-1)(y^p+1) in F_p[y].
Asserted below, plus deg f_p = 2p-1 and gcd(f_p, f_p')=1 (smooth, good
reduction at p=t itself, genus g=p-1). Relevant slices: C7, C13, C19
(Branch B primes) and prime t=5,11,17; p=23 is an out-of-range control.

In-tree prior art: grep of drafts/ for cartier / p-rank / a-number /
manin (2026-12-21) found NO Cartier-Manin / p-rank / a-number content
(only false positives: colemanIntegralData, Brauer-Manin). Not already
known/implied in-tree as far as that grep reaches.

Sub-claim (v) is only PARTIALLY testable: the paste never defines the
entries of A or Btilde, so det A and det Btilde individually are
UNTESTABLE as stated. What is testable, and asserted: for the natural
reduced block N' = R E (R = odd rows of M, m x 2m; E duplicates a column
index pair, so M = E R by (i) and N' has the nonzero spectrum of M),
charpoly(N') = prod (T-lambda_k) and
  det N' = prod lambda_k = det(A)_claimed * det(D) * det(Btilde)_claimed.
So the three claimed determinants are mutually consistent with (iii);
their individual values rest on the missing definitions.

Payoff assessment: delta_paid=0, closes=0. This is a mod-p fact at the
defining prime p=t. (a) delta_class is a 2-primary S-class-group defect;
no bridge from Cartier/p-rank at odd p=t to Cl_S[2] is stated or known
in-tree. (b) In-tree Coleman runs at p=3 (p=5 if 3|t), not p=t, so the
unit-root/Cartier data here does not feed the existing annihilator;
using p=t as a Chabauty prime would still need MW rank/generators
(the saturation gap itself), disks mod t and precision -- none supplied.
(c) Saturation: p-rank=m does not bound rank J(Q) or generator index
(supersingular elliptic curves already show rank can exceed p-rank).
(d) No new annihilator is produced: row-pairing gives ker M of dim m in
H^0(omega) mod p, not a p-adic annihilator of J(Q) at a Coleman prime.
C19 span gap-1 (5/6) is untouched by this. Verified-but-inert unless a
bridge theorem is supplied.

Note on (ii) wording: p-rank := rank(M) and a-number := g - rank(M);
both equal m only because g=2m. The equality of the three quantities is
numerical coincidence of this genus, not a general identity.
Note on (iv): trace(M) = sum lambda_k = 5^m-(-3)^m = (5/p)-(-3/p) mod p.
Stronger, a1 := p+1-#C(F_p) equals (5/p)-(-3/p) as an INTEGER here,
because f_p(y)=4y+1 for y!=1 in F_p and f_p(1)=-3 (asserted by direct
point count). Both readings of (iv) hold; they are different statements.

Negative controls: f_p + y breaks row-pairing AND rank=m at every p
tested (rank > m). Perturbing only the constant (-3 -> -2) preserves
pairing and rank but moves the trace to its own Legendre value
(6/p)-(-2/p) (different from claimed except p=19, where both are 0),
so pairing/rank are structural for this shape while lambda_k/trace
pin the constants 4,-3.

Exact mod-p arithmetic only; no floating point, no external packages.
"""
from math import comb

PRIMES = [5, 7, 11, 13, 17, 19, 23]


# ---------- exact F_p polynomial / matrix helpers ----------
def polymul(a, b, p):
    c = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                c[i + j] = (c[i + j] + x * y) % p
    return c


def polypow(a, e, p):
    r = [1]
    while e:
        if e & 1:
            r = polymul(r, a, p)
        a = polymul(a, a, p)
        e >>= 1
    return r


def trim(a, p):
    a = [x % p for x in a]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def polymod(a, b, p):
    a, b = trim(a, p), trim(b, p)
    while len(a) >= len(b) and any(a):
        coef = a[-1] * pow(b[-1], -1, p) % p
        shift = len(a) - len(b)
        for i in range(len(b)):
            a[shift + i] = (a[shift + i] - coef * b[i]) % p
        a = trim(a, p)
    return a


def gcd_deg(a, b, p):
    x, y = trim(a, p), trim(b, p)
    while not (len(y) == 1 and y[0] == 0):
        x, y = y, polymod(x, y, p)
    return len(x) - 1


def rank(M, p):
    A = [row[:] for row in M]
    r = 0
    for col in range(len(A[0])):
        piv = next((i for i in range(r, len(A)) if A[i][col] % p), None)
        if piv is None:
            continue
        A[r], A[piv] = A[piv], A[r]
        inv = pow(A[r][col], -1, p)
        A[r] = [x * inv % p for x in A[r]]
        for i in range(len(A)):
            if i != r and A[i][col]:
                f = A[i][col]
                A[i] = [(x - f * y) % p for x, y in zip(A[i], A[r])]
        r += 1
    return r


def det(M, p):
    A = [row[:] for row in M]
    n, d = len(A), 1
    for col in range(n):
        piv = next((i for i in range(col, n) if A[i][col] % p), None)
        if piv is None:
            return 0
        if piv != col:
            A[col], A[piv] = A[piv], A[col]
            d = -d
        d = d * A[col][col] % p
        inv = pow(A[col][col], -1, p)
        for i in range(col + 1, n):
            f = A[i][col] * inv % p
            A[i] = [(x - f * y) % p for x, y in zip(A[i], A[col])]
    return d % p


def charpoly(M, p):
    """Coeffs of det(TI-M), descending, via Faddeev-LeVerrier mod p.
    Divisions by k<=len(M)=p-1 are invertible mod p. Cayley-Hamilton
    residual asserted zero as an internal check."""
    n = len(M)
    B = [[1 if i == j else 0 for j in range(n)] for i in range(n)]
    coeffs = [1]
    for k in range(1, n + 1):
        MB = [[sum(M[i][t] * B[t][j] for t in range(n)) % p
               for j in range(n)] for i in range(n)]
        ck = (-sum(MB[i][i] for i in range(n)) * pow(k, -1, p)) % p
        coeffs.append(ck)
        B = [[(MB[i][j] + (ck if i == j else 0)) % p
              for j in range(n)] for i in range(n)]
    assert all(x == 0 for row in B for x in row), "FL/CH residual nonzero"
    return coeffs


def poly_from_roots(roots, p):
    poly = [1]
    for L in roots:
        nxt = [0] * (len(poly) + 1)
        for i, x in enumerate(poly):
            nxt[i] = (nxt[i] + x) % p
            nxt[i + 1] = (nxt[i + 1] - x * L) % p
        poly = nxt
    return poly


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


def cartier_matrix(f, p):
    g = p - 1
    h = polypow(f, (p - 1) // 2, p)          # f_p^{(p-1)/2}
    c = lambda n: h[n] if 0 <= n < len(h) else 0
    return [[c(i * p - j) for j in range(1, g + 1)] for i in range(1, g + 1)]


def claimed_f(p):
    a = [0] * (p + 1)
    a[0] = a[p] = 1                            # y^p + 1
    b = [comb(p - 1, i) * (-1) ** (p - 1 - i) % p
         for i in range(p)]                    # (y-1)^(p-1)
    f = [4 * x % p for x in polymul(a, b, p)]
    f[0] = (f[0] - 3) % p
    return trim(f, p)


def main():
    for p in PRIMES:
        m, g = (p - 1) // 2, p - 1
        f = claimed_f(p)

        # model identity: f_p = 4 R_{2p}(y) - 3 (mod p), smooth, genus g
        model = [4] * (2 * p)
        model[0] = (4 - 3) % p
        assert f == trim(model, p), (p, "model identity")
        assert len(f) - 1 == 2 * p - 1, (p, "degree")
        fp = trim([i * f[i] % p for i in range(1, len(f))], p)
        assert gcd_deg(f, fp, p) == 0, (p, "not separable/smooth")

        M = cartier_matrix(f, p)
        lam = [comb(m, k) * pow(-3, m - k, p) * pow(8, k, p) % p
               for k in range(1, m + 1)]
        assert all(L != 0 for L in lam), (p, "lambda_k = 0")

        # (i) row pairing; column pairing must fail (convention pin)
        assert all(M[2 * r] == M[2 * r + 1] for r in range(m)), (p, "rowpair")
        assert not all(M[i][2 * r] == M[i][2 * r + 1]
                       for i in range(g) for r in range(m)), (p, "colpair")

        # (ii) rank = p-rank = a-number = m
        rk = rank(M, p)
        assert rk == m and g - rk == m, (p, "rank", rk)

        # (iii) characteristic polynomial
        assert charpoly(M, p) == poly_from_roots(lam + [0] * m, p), (p, "cp")

        # (v) testable part: natural reduced block N' = R E, det product
        R = [M[2 * r] for r in range(m)]
        Np = [[(R[r][2 * s] + R[r][2 * s + 1]) % p for s in range(m)]
              for r in range(m)]
        assert charpoly(Np, p) == poly_from_roots(lam, p), (p, "cp N'")
        det_a_claimed = (-1) ** (m * (m - 1) // 2) % p
        det_d = 1
        for k in range(1, m + 1):
            det_d = det_d * ((-1) ** (k - 1) * comb(m, k)
                             * pow(-3, m - k, p) * pow(4, k, p)) % p
        det_bt_claimed = pow(2, m * (m + 1) // 2, p)
        prod_lam = 1
        for L in lam:
            prod_lam = prod_lam * L % p
        assert det(Np, p) == prod_lam, (p, "det N'")
        assert det_a_claimed * det_d % p * det_bt_claimed % p == prod_lam, \
            (p, "det product consistency")

        # (iv) trace mod p, and a1 as an integer via point count
        legdiff = legendre(5, p) - legendre(-3, p)
        trace = sum(M[i][i] for i in range(g)) % p
        assert trace == sum(lam) % p == legdiff % p, (p, "trace")
        assert trace == (pow(5, m, p) - pow(-3, m, p)) % p, (p, "trace2")
        cnt = 1  # point at infinity (odd degree)
        for y in range(p):
            v = sum(f[i] * pow(y, i, p) for i in range(len(f))) % p
            assert v == ((4 * y + 1) % p if y != 1 else (-3) % p), (p, y, v)
            cnt += 1 + legendre(v, p)
        a1 = p + 1 - cnt
        assert a1 == legdiff, (p, "a1 integer", a1, legdiff)

        # negative controls
        f_pert = f[:]
        f_pert[1] = (f_pert[1] + 1) % p        # f_p + y
        Mp = cartier_matrix(f_pert, p)
        assert not all(Mp[2 * r] == Mp[2 * r + 1] for r in range(m)), \
            (p, "negctrl pairing should break")
        assert rank(Mp, p) > m, (p, "negctrl rank should exceed m")
        f_const = f[:]
        f_const[0] = (f_const[0] + 1) % p      # constant -3 -> -2
        Mc = cartier_matrix(f_const, p)
        assert all(Mc[2 * r] == Mc[2 * r + 1] for r in range(m)), \
            (p, "const-pert pairing (structural)")
        assert rank(Mc, p) == m, (p, "const-pert rank (structural)")
        pert_legdiff = legendre(6, p) - legendre(-2, p)
        assert sum(Mc[i][i] for i in range(g)) % p == pert_legdiff % p, \
            (p, "const-pert trace = own Legendre formula")
        if p != 19:  # p=19 coincidence: claimed and perturbed traces both 0
            assert pert_legdiff % p != legdiff % p, \
                (p, "const-pert trace should differ from claimed")

        print(f"p={p:2d} m={m:2d} g={g:2d} rowpair=1 rank={rk} "
              f"a_number={g - rk} trace_modp={trace} a1={a1} "
              f"legdiff={legdiff} detNp={det(Np, p)} "
              f"negctrl_rank_fplusy={rank(Mp, p)} lambda={lam}")

    print("RESULT verify_paste2_cartier_manin "
          "primes=5,7,11,13,17,19,23 model_id=1 smooth=1 rowpair=1 "
          "rank_eq_m=1 charpoly=1 trace_modp=1 a1_pointcount_int=1 "
          "det_product=1 detA_detBtilde_individual=UNTESTABLE_ABtilde_undefined "
          "negcontrol=1 in_tree_prior=0 delta_paid=0 closes=0")


if __name__ == "__main__":
    main()
