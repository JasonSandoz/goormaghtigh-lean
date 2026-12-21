#!/usr/bin/env python3
"""Audit: discriminant closed form, pi2 = z^t/2, and 2-maximal order R2.

Definitions (repo convention):
    g_{2t}(z) = z^(2t-1) + 4 * sum_{i=0}^{2t-2} z^i,   n = 2t-1,
    K_t = Q[z]/(g_{2t}),   pi2 = z^t/2,
    R2 = Z[z] + pi2 * Z[z].

Claims audited (external derivation, formulas reconstructed and checked here):
  (D)  disc(g) = (-1)^(t-1) * 2^(4t-4)
                 * (4*(2t)^(2t) + 3^(2t)*(2t-1)^(2t-1)) / (8t-3)^2,
       in particular v2(disc g) = 4t-4 (bracket and denominator odd).
       Derivation: h = (z-1) g = z^(2t) + 3 z^(2t-1) - 4,
       disc(h) = disc(g) * g(1)^2, g(1) = 8t-3,
       h' = z^(2t-2) (2t z + 3(2t-1)), roots 0 (mult 2t-2) and
       z_c = -3(2t-1)/(2t); resultant evaluation gives (D).
  (P)  pi2^2 = z^(2t)/4 = 1 + 3 * sum_{j=0}^{2t-2} z^j  in Z[z],
       so pi2 is integral (monic X^2 - (1+3S) over Z[z]);
       z^k pi2 = z^(t+k)/2 integral for 0 <= k <= t-2;
       N(z) = -4, N(pi2) = (-1)^t * 2, so (pi2) is the prime above 2
       (principal, uniformizer); with u2 := S = sum_{j=0}^{2t-2} z^j,
       S * (-z) = pi2^2 exactly, N(u2) = 1 (unit), and
       delta(D0) = -z = pi2^2 / u2, i.e. -z = u2^(-1) mod squares.
  (R)  R2 has Z-basis {1, z, ..., z^(t-1), z^t/2, ..., z^(2t-2)/2},
       [R2 : Z[z]] = 2^(t-1), R2 is a ring (basis products land in R2),
       v2(disc R2) = (4t-4) - 2(t-1) = 2t-2 = n-1.
  (M)  2-adic Newton polygon of g: single segment (0,2)-(n,0), slope
       -2/n, gcd(2,n)=1: irreducible over Q2, (2) totally tamely
       ramified (e=n odd), v2(d_K) = n-1. Since R2 <= O_K and
       disc(R2) = [O_K:R2]^2 d_K with equal 2-adic valuations,
       [O_K:R2] is odd: R2 is 2-maximal.

Method: exact Fraction arithmetic in the power basis mod g; discriminant
formula cross-checked against Sylvester/Bareiss resultant for t <= 8 only
(never a CAS discriminant at large degree). Norms via exact determinant
of the multiplication matrix (Bareiss on scaled integer matrix).
Negative controls: mutated pi2 and mutated basis must be rejected.

Ceiling: this audits the algebra identities and the 2-maximality
argument shape; it does not by itself discharge anything in Lean, and
delta_paid = 0. The Newton-polygon/different step (M) is verified at
the level of polygon data + gcd + tameness; the implication
"totally tamely ramified => v2(d_K) = n-1" is standard theory quoted,
not re-proved here.
"""
from fractions import Fraction
from math import gcd

# ---------- exact linear algebra helpers ----------

def bareiss_det(mat):
    """Exact integer determinant (fraction-free)."""
    n = len(mat)
    a = [row[:] for row in mat]
    if n == 0:
        return 1
    sign = 1
    prev = 1
    for k in range(n - 1):
        if a[k][k] == 0:
            piv = next((i for i in range(k + 1, n) if a[i][k] != 0), None)
            if piv is None:
                return 0
            a[k], a[piv] = a[piv], a[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                a[i][j] = (a[i][j] * a[k][k] - a[i][k] * a[k][j]) // prev
            a[i][k] = 0
        prev = a[k][k]
    return sign * a[n - 1][n - 1]

def v2_int(m):
    assert m != 0
    m = abs(m)
    e = 0
    while m % 2 == 0:
        m //= 2
        e += 1
    return e

# ---------- field arithmetic in power basis mod g ----------

def g_coeffs(t):
    """g coefficients low->high, degree n=2t-1."""
    n = 2 * t - 1
    return [4] * n + [1]          # z^n + 4*(z^(n-1)+...+1)

def reduce_mod(coeffs, t):
    """Reduce polynomial (low->high Fractions) mod g to degree < n."""
    n = 2 * t - 1
    c = list(coeffs) + [Fraction(0)] * max(0, n - len(coeffs))
    # z^n = -4*(z^(n-1)+...+1); higher powers via z^k = z^(k-n) * z^n
    for k in range(len(c) - 1, n - 1, -1):
        if c[k] != 0:
            a = c[k]
            c[k] = Fraction(0)
            for i in range(n):
                c[k - n + i] -= 4 * a
    return c[:n]

def elt_mul(a, b, t):
    n = 2 * t - 1
    prod = [Fraction(0)] * (2 * n - 1)
    for i, ai in enumerate(a):
        if ai:
            for j, bj in enumerate(b):
                if bj:
                    prod[i + j] += ai * bj
    return reduce_mod(prod, t)

def elt_pow(a, e, t):
    n = 2 * t - 1
    r = [Fraction(1)] + [Fraction(0)] * (n - 1)
    while e:
        if e & 1:
            r = elt_mul(r, a, t)
        a = elt_mul(a, a, t)
        e >>= 1
    return r

def basis_elt(t, i, scale=Fraction(1)):
    n = 2 * t - 1
    v = [Fraction(0)] * n
    v[i] = scale
    return v

def norm_elt(a, t):
    """Norm = det of multiplication-by-a matrix, exact."""
    n = 2 * t - 1
    cols = [elt_mul(a, basis_elt(t, j), t) for j in range(n)]
    # scale to integers columnwise by common denominator
    from math import lcm
    dens = []
    mat = [[Fraction(0)] * n for _ in range(n)]
    for j in range(n):
        d = 1
        for i in range(n):
            d = lcm(d, cols[j][i].denominator)
        dens.append(d)
        for i in range(n):
            mat[i][j] = cols[j][i] * d
    imat = [[int(mat[i][j]) for j in range(n)] for i in range(n)]
    det = bareiss_det(imat)
    den = 1
    for d in dens:
        den *= d
    return Fraction(det, den)

# ---------- discriminant ----------

def disc_formula(t):
    bracket = 4 * (2 * t) ** (2 * t) + 3 ** (2 * t) * (2 * t - 1) ** (2 * t - 1)
    num = (-1) ** (t - 1) * 2 ** (4 * t - 4) * bracket
    den = (8 * t - 3) ** 2
    assert bracket % 2 == 1, (t, "bracket not odd")
    assert num % den == 0, (t, "disc formula not integral")
    return num // den, bracket

def disc_sylvester(t):
    """disc(g) = (-1)^(n(n-1)/2) Res(g, g') via Sylvester/Bareiss. Small t only."""
    n = 2 * t - 1
    g = g_coeffs(t)                       # low->high
    gp = [i * g[i] for i in range(1, n + 1)]  # derivative, low->high, deg n-1
    # Sylvester matrix (deg g' rows of g, deg g rows of g'), high->low coeffs
    gh = g[::-1]
    gph = gp[::-1]
    size = n + (n - 1)
    mat = [[0] * size for _ in range(size)]
    for r in range(n - 1):
        for j, c in enumerate(gh):
            mat[r][r + j] = c
    for r in range(n):
        for j, c in enumerate(gph):
            mat[n - 1 + r][r + j] = c
    res = bareiss_det(mat)
    return ((-1) ** (n * (n - 1) // 2)) * res

# ---------- R2 basis coordinates ----------

def r2_coords(v, t):
    """Coordinates of power-basis vector v in claimed R2 basis.
    Basis: z^i (i<t), z^i/2 (t<=i<=n-1). Returns list of Fractions;
    v in R2 iff all coordinates integral."""
    return [v[i] if i < t else 2 * v[i] for i in range(2 * t - 1)]

def in_r2(v, t):
    return all(c.denominator == 1 for c in r2_coords(v, t))

def r2_basis(t):
    n = 2 * t - 1
    return [basis_elt(t, i) if i < t else basis_elt(t, i, Fraction(1, 2))
            for i in range(n)]

# ---------- audit ----------

def audit_t(t, sylvester=False):
    n = 2 * t - 1
    z = basis_elt(t, 1)
    pi2 = basis_elt(t, t, Fraction(1, 2))          # z^t / 2
    S = [Fraction(1)] * n                          # sum_{j=0}^{n-1} z^j
    one = basis_elt(t, 0)

    # (D) discriminant formula + v2
    disc, bracket = disc_formula(t)
    assert v2_int(disc) == 4 * t - 4, (t, "v2 disc")
    assert (disc > 0) == (t % 2 == 1), (t, "disc sign != (-1)^(t-1)")
    if sylvester:
        assert disc_sylvester(t) == disc, (t, "sylvester mismatch")
    # h = (z-1)g coefficients and g(1)
    assert sum(g_coeffs(t)) == 8 * t - 3
    h = [Fraction(0)] * (2 * t + 1)
    g = g_coeffs(t)
    for i, c in enumerate(g):
        h[i] -= c
        h[i + 1] += c
    assert h[0] == -4 and h[2 * t - 1] == 3 and h[2 * t] == 1
    assert all(h[i] == 0 for i in range(1, 2 * t - 1)), (t, "h shape")

    # (P) pi2 identities
    pi2_sq = elt_mul(pi2, pi2, t)
    expect = [Fraction(1 + 3)] + [Fraction(3)] * (n - 1)   # 1 + 3S
    assert pi2_sq == expect, (t, "pi2^2 != 1+3S")
    assert all(c.denominator == 1 for c in pi2_sq), (t, "pi2^2 not in Z[z]")
    for k in range(0, t - 1):                              # 0<=k<=t-2
        zk_pi2 = elt_mul(elt_pow(z, k, t), pi2, t)
        assert zk_pi2 == basis_elt(t, t + k, Fraction(1, 2)), (t, k)
    # norms
    assert norm_elt(z, t) == -4, (t, "N(z)")
    assert norm_elt(pi2, t) == (-1) ** t * 2, (t, "N(pi2)")
    assert norm_elt(S, t) == 1, (t, "N(u2)")
    neg_z = [-c for c in z]
    assert elt_mul(S, neg_z, t) == pi2_sq, (t, "u2*(-z) != pi2^2")

    # (R) R2 basis, index, ring closure, containment both ways
    basis = r2_basis(t)
    # basis elements lie in R2 = Z[z] + pi2 Z[z]:
    # low: in Z[z]; high z^i/2 = pi2 * z^(i-t), i-t <= t-2.
    for i in range(t, n):
        assert elt_mul(pi2, elt_pow(z, i - t, t), t) == basis[i], (t, i)
    # generators of R2 lie in span of basis with integral coords:
    for k in range(n):                                     # z^k in Z[z]
        assert in_r2(basis_elt(t, k), t), (t, "z^k not in R2 span", k)
    for k in range(n):                                     # pi2 z^k
        assert in_r2(elt_mul(pi2, elt_pow(z, k, t), t), t), (t, "pi2 z^k", k)
    # ring closure: all basis products in R2
    for i in range(n):
        for j in range(n):
            assert in_r2(elt_mul(basis[i], basis[j], t), t), (t, "closure", i, j)
    # index: basis transformation vs power basis is diag(1,...,1,1/2,...,1/2)
    index = 2 ** (t - 1)
    disc_r2 = Fraction(disc, index * index)
    assert disc_r2.denominator == 1, (t, "disc R2 not integral")
    assert v2_int(int(disc_r2)) == 2 * t - 2 == n - 1, (t, "v2 disc R2")

    # (M) Newton polygon data
    pts = [(i, v2_int(g[i])) for i in range(n + 1)]        # (i, v2 coeff)
    assert pts[0] == (0, 2) and pts[n] == (n, 0)
    assert all(pts[i][1] == 2 for i in range(n)), (t, "coeff valuations")
    # every intermediate point strictly above segment (0,2)-(n,0):
    # line value at i is 2 - 2i/n < 2 for i>=1
    assert all(Fraction(2) - Fraction(2 * i, n) < 2 for i in range(1, n))
    assert gcd(2, n) == 1 and n % 2 == 1, (t, "gcd/tame")
    return disc

def negative_controls():
    t = 7
    n = 2 * t - 1
    z = basis_elt(t, 1)
    S = [Fraction(1)] * n
    expect = [Fraction(4)] + [Fraction(3)] * (n - 1)
    # mutation 1: pi2' = z^(t-1)/2 must fail pi2^2 = 1+3S and |N|=2
    bad = basis_elt(t, t - 1, Fraction(1, 2))
    assert elt_mul(bad, bad, t) != expect
    assert abs(norm_elt(bad, t)) != 2
    # mutation 2: halving a low basis element instead (z^(t-1)/2 in basis,
    # z^(2t-2) unhalved) must fail ring closure or generator containment
    mut_basis = [basis_elt(t, i) if i < t - 1 else
                 basis_elt(t, i, Fraction(1, 2)) if i < n - 1 else
                 basis_elt(t, i) for i in range(n)]
    def mut_coords(v):
        return [v[i] if i < t - 1 else 2 * v[i] if i < n - 1 else v[i]
                for i in range(n)]
    def mut_in(v):
        return all(c.denominator == 1 for c in mut_coords(v))
    pi2 = basis_elt(t, t, Fraction(1, 2))
    closure_ok = all(mut_in(elt_mul(mut_basis[i], mut_basis[j], t))
                     for i in range(n) for j in range(n))
    gen_ok = all(mut_in(elt_mul(pi2, elt_pow(z, k, t), t)) for k in range(n))
    assert not (closure_ok and gen_ok), "mutated basis not rejected"
    # mutation 3: disc formula with (8t-3)^1 must fail integrality/value
    bracket = 4 * (2 * t) ** (2 * t) + 3 ** (2 * t) * (2 * t - 1) ** (2 * t - 1)
    wrong = Fraction((-1) ** (t - 1) * 2 ** (4 * t - 4) * bracket, 8 * t - 3)
    assert wrong != disc_formula(t)[0]
    return 3

def main():
    rows = []
    for t in range(3, 20):
        disc = audit_t(t, sylvester=(t <= 8))
        rows.append((t, 2 * t - 1, v2_int(disc), len(str(abs(disc)))))
        print(f"t={t} n={2*t-1} v2disc={4*t-4} v2discR2={2*t-2} "
              f"index=2^{t-1} disc_digits={len(str(abs(disc)))} "
              f"sylvester={'1' if t <= 8 else '0'} ok=1")
    mut = negative_controls()
    print(f"RESULT ring_anatomy_audit t_range=3..19 disc_formula=1 "
          f"sylvester_checked_t_le_8=1 pi2_sq=1 N_pi2_abs=2 u2_norm=1 "
          f"u2_negz_eq_pi2sq=1 r2_basis=1 r2_closure=1 index_2pow_tminus1=1 "
          f"v2discR2_eq_nminus1=1 newton_single_segment=1 tame=1 "
          f"r2_2maximal_argument=1 mutations_rejected={mut} "
          f"delta_paid=0 grh=1 closes=0")
    print("EXIT:0")

if __name__ == "__main__":
    main()
