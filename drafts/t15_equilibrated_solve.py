#!/usr/bin/env python3
"""t15 equilibrated-solve toy (structural loss lever #2).

Context: t15 cond2 halving diag EXIT:4 at N=6200 ceiling, rep32 depth-1
loss split d0=355 / Q+D0 addition=2362 (59%) / halve=1307 (32%).
drafts/t15_scaled_addition.py toys lever #1 (addition). This toys lever #2:
the halving linear solve (Stoll (5.1)-type system) whose coefficient matrix
inherits disparate 2-adic scales from Mumford coordinates, so naive
elimination pays valuation spread = precision loss. Row/column equilibration
by powers of 2 (exact, invertible over Q) should collapse the spread before
solving; solution recovered by exact unscaling.

Toy: A = Dr * A0 * Dc, A0 small-integer matrix (valuation-tame), Dr/Dc
diagonal powers of 2 with disparate exponents (rows ~2^+-40, cols ~2^+-35,
mimicking scaled Mumford coefficient profiles). b = A x_true exact.
Solve naive vs equilibrated (estimate row/col scales from v2 profile,
iterate), exact Fraction Gaussian elimination both ways.
Measure: v2 spread of matrix entries, intermediate pivot/entry v2 spread
during elimination, max numerator bit length. Equilibration must recover
A0 up to row/col unit scalings and identical exact solution.

Ceiling: toy only. Proves nothing about real driver loss; t15 remains
GRH-conditional, s=5, cond1=1, isoUsed=0, Stage-1, no cond2 claim.
Rerun above N=6200/cap1800 remains Jason's decision. Before driver
integration, measure real (5.1) matrix v2 row/col profiles: if spread is
intrinsic (not row/col-separable), equilibration won't pay.
"""
from fractions import Fraction
import random

random.seed(15)
n = 8
A0 = [[Fraction(random.randint(-9, 9) or 3) for _ in range(n)] for _ in range(n)]
row_exp = [40, -35, 25, -15, 30, -40, 10, -20]
col_exp = [-30, 35, -25, 15, -10, 40, -35, 20]
x_true = [Fraction(random.randint(-5, 5) or 2) for _ in range(n)]


def v2(fr):
    if fr == 0:
        return None
    num, den = abs(fr.numerator), fr.denominator
    v = 0
    while num % 2 == 0:
        num //= 2; v += 1
    while den % 2 == 0:
        den //= 2; v -= 1
    return v


def spread(mat):
    vs = [v2(e) for row in mat for e in row if e != 0]
    return max(vs) - min(vs)


def maxbits(mat):
    return max(max(abs(e.numerator).bit_length(), e.denominator.bit_length())
               for row in mat for e in row)


def solve_track(A, b):
    """Exact Gaussian elimination; track intermediate v2 spread + bits."""
    M = [row[:] + [b[i]] for i, row in enumerate(A)]
    peak_spread, peak_bits = spread(M), maxbits(M)
    for c in range(n):
        piv = next(r for r in range(c, n) if M[r][c] != 0)
        M[c], M[piv] = M[piv], M[c]
        for r in range(n):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]
                M[r] = [M[r][j] - f * M[c][j] for j in range(n + 1)]
        peak_spread = max(peak_spread, spread(M))
        peak_bits = max(peak_bits, maxbits(M))
    return [M[i][n] / M[i][i] for i in range(n)], peak_spread, peak_bits


def equilibrate(A, b, iters=6):
    """Row/col power-of-2 equilibration from v2 medians; exact."""
    A = [row[:] for row in A]; b = b[:]
    col_scale = [0] * n
    for _ in range(iters):
        for i in range(n):  # row: centre v2 profile at 0
            vs = sorted(v2(e) for e in A[i] if e != 0)
            med = vs[len(vs) // 2]
            if med:
                A[i] = [e / Fraction(2) ** med for e in A[i]]
                b[i] /= Fraction(2) ** med
        for j in range(n):  # col: centre v2 profile at 0
            vs = sorted(v2(A[i][j]) for i in range(n) if A[i][j] != 0)
            med = vs[len(vs) // 2]
            if med:
                for i in range(n):
                    A[i][j] /= Fraction(2) ** med
                col_scale[j] += med
    return A, b, col_scale


A = [[Fraction(2) ** row_exp[i] * A0[i][j] * Fraction(2) ** col_exp[j]
      for j in range(n)] for i in range(n)]
b = [sum(A[i][j] * x_true[j] for j in range(n)) for i in range(n)]

x_naive, sp_naive, bits_naive = solve_track(A, b)
assert x_naive == x_true

Ae, be, col_scale = equilibrate(A, b)
y, sp_eq, bits_eq = solve_track(Ae, be)
x_eq = [y[j] / Fraction(2) ** col_scale[j] for j in range(n)]
assert x_eq == x_true, "equilibrated solution mismatch"

sp_A, sp_Ae = spread(A), spread(Ae)
assert sp_Ae <= spread(A0) + 2, (sp_Ae, spread(A0))
assert sp_eq < sp_naive // 2, (sp_eq, sp_naive)

# Mutations: each must break exactness or the spread claim.
mut = 0
# 1. Forget column unscaling -> wrong solution.
if [y[j] for j in range(n)] != x_true:
    mut += 1
# 2. Row-only equilibration leaves column spread largely intact.
Ar = [row[:] for row in A]; br = b[:]
for i in range(n):
    vs = sorted(v2(e) for e in Ar[i] if e != 0)
    med = vs[len(vs) // 2]
    Ar[i] = [e / Fraction(2) ** med for e in Ar[i]]; br[i] /= Fraction(2) ** med
if spread(Ar) > sp_Ae + 20:
    mut += 1
# 3. Wrong-sign column scale in recovery -> wrong solution.
if [y[j] * Fraction(2) ** col_scale[j] for j in range(n)] != x_true:
    mut += 1
assert mut == 3, mut

print(f"matrix v2 spread naive={sp_A} equilibrated={sp_Ae} A0={spread(A0)}")
print(f"elimination peak v2 spread naive={sp_naive} equilibrated={sp_eq}")
print(f"max numerator bits naive={bits_naive} equilibrated={bits_eq}")
print(f"RESULT t15_equilibrated_solve_toy pass=1 n={n} spread_matrix={sp_A}->{sp_Ae} "
      f"spread_elim={sp_naive}->{sp_eq} bits={bits_naive}->{bits_eq} "
      f"mutations_rejected=3 cond2_claim=none")
