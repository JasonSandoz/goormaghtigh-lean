#!/usr/bin/env python3
"""Verify pasted lead (2026-12-21 13:42 PST), NOT settled fact, for Goormaghtigh R1.H2.

RESULT paste1 claim1=PASS_pi=alpha*(u+3)_in-tree claim2=PASS_poly-disc_t3..8_not-field-disc claim3=FAIL-as-stated_t18-Phi_PASS-Rt-repair_t17,18,19_N(v)=-1_v=-v_tree claim4=M(g)=4_PASS_house=3_FAIL_house-in-(3,3+4/3^n)_f-roots-all-|y|<1-incl-real delta_paid=0 closes=0 EXIT:0

Setup: n=2t-1, g_t(u)=u^n+4*sum_{j=0}^{n-1}u^j, (u-1)g_t=u^n(u+3)-4=:h.
Identities are checked exactly in Z[u]/(g_t) (cross-multiplied); norms are
determinants of multiplication maps on Q[u]/(g_t) (equal to field norms
under the in-tree irreducibility of g_t; no irreducibility is proved here).

Verdicts (proof sketches; script asserts the exact instances):
(1) PASS, already in-tree. alpha=u^t/2 is the in-tree pi2 (e.g.
    drafts/t17_t18_probe_plan.md:29) and u+3 is the known norm-(-1) unit
    (-(u+3) norm 1, drafts/wall1_c19_field_data.md). pi_paste=2u^{1-t}
    equals alpha*(u+3): cross-multiplying by 2u^{t-1} gives
    4=u^{2t-1}(u+3), i.e. h=0 mod g. Hence pi^2=u(u+3)=u^2+3u (same
    identity), N(u)=-4 gives N(alpha)=(-4)^t/2^n=(-1)^t*2 and
    N(pi)=2^n/(-4)^{t-1}=(-1)^{t-1}*2. No new element: pi is pi2 times a
    known unit.
(2) PASS as POLYNOMIAL discriminant, t=3..8 exact vs Sylvester resultant;
    proof for all t: disc(h)=disc(g)*g(1)^2=disc(g)*(8t-3)^2 since
    h=(u-1)g, and h'=u^{n-1}(2tu+3n) gives, via Res(h,h') at the critical
    points 0 (mult. n-1, h(0)=-4) and -3n/(2t) (h=-(3^{2t}n^n+4(2t)^{2t})
    /(2t)^{2t}), exactly the pasted formula. It is NOT the field
    discriminant: disc(g)=index^2*d_K, v2(disc g)=4t-4 exactly (bracket
    odd, denominator odd). E.g. t=19 in-tree index=2^18
    (drafts/branchA_t18_t19_field_data.md) gives v2(d_K)=72-36=36,
    matching the in-tree d_K; the formula alone determines neither index
    nor d_K. Closed form already verified in-repo t=3..19
    (drafts/theories/t03.md:128).
(3) FAIL as stated at composite t, PASS after repair. With
    R_t(u)=1+u+...+u^{t-1} (=(u^t-1)/(u-1); equals Phi_t iff t prime),
    (u^t+2)/(2R_t(u))=u+1+pi_paste for ALL t (exact mod g, t=17,18,19
    and controls t=4,6). With Phi_t it holds at t=17,19 (prime) and
    FAILS at t=18 (nonzero remainder, asserted below; also t=4,6).
    N(v)=-1 exact at t=17,18,19 (determinant); in general
    N(u^t+2)=(-1)^t 2^{2t-1}3^{t-1}, N(R_t(u))=(-1)^{t-1}3^{t-1} by
    resultants against x^t+2 and x^t-1 roots, ratio -1.
    ((u^t-2)/2)((u^t+2)/2)=-3/(u+3) PASS exact mod g (from
    u^{2t}(u+3)=4u). BUT v_paste is already in-tree: the Lean-proved
    universal unit v_t=-(1+u+u^t(3+u)/2) in ct_uniform_unit_selmer.lean
    is exactly -v_paste, since u^t(u+3)/2=alpha*(u+3)=pi_paste
    (N(-v_paste)=+1, matching in-tree N(v_t)=+1). No new unit.
(4) M(g_t)=4 PASS (exact argument + numeric t=17,18,19): every root
    satisfies u^n(u+3)=4, u!=1 (g(1)=8t-3), and |u|<=1 would force
    4=|u|^n|u+3|<=|u|^n(|u|+3)<=4 with equality only at u=1; hence all
    |u|>1 and M(g)=prod|u|=|N(u)|=4. House |u|=3 FAILS exactly: real
    root in (-4,-3) (g(-3)=1, g(-4)<0) so house>3; and |u|>3 implies
    |u|-3<=4/|u|^n<4/3^n, so house in (3,3+4/3^n), ->3 only as t->inf.
    f_t(y)=4R_{2t}(y)-3=y^n g(1/y), so its roots are y=1/u: ALL satisfy
    |y|<1, including the real root y~-1/3; "except real" is false if it
    meant the real root lies outside. Numeric roots corroborate.

Payoff: delta_paid=0 closes=0. Every verified piece is already implied
by in-tree data (pi2, -(u+3) unit, Lean universal unit -v_paste, disc
closed form t=3..19, ambient Selmer/unit data full-rank per STATUS.md);
the only corrections are Phi_t->R_t at composite t and house>3.
Nothing here supplies a class-group relation (delta_class), a saturation
mod-squares independence result, a Coleman local condition, or the
missing C19 orbit-span generator (span 5/6, gap 1, STATUS.md).
"""
from fractions import Fraction

# ---------- exact integer polynomial arithmetic, coeffs ascending ----------
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def padd(a, b, s=1):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + s * (b[i] if i < len(b) else 0)
                 for i in range(n)])

def pmul(a, b):
    if a == [0] or b == [0]:
        return [0]
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)

def pmod_monic(a, g):
    """Remainder of a modulo monic g (integer coeffs preserved)."""
    a = trim(a)
    n = len(g) - 1
    while len(a) - 1 >= n and a != [0]:
        d, c = len(a) - 1, a[-1]
        for j in range(n + 1):
            a[d - n + j] -= c * g[j]
        a = trim(a)
    return a

def peval(a, x):
    return sum(c * x ** i for i, c in enumerate(a))

def bareiss(M):
    M = [row[:] for row in M]
    n = len(M)
    sign, prev = 1, 1
    for k in range(n - 1):
        if M[k][k] == 0:
            piv = next((i for i in range(k + 1, n) if M[i][k] != 0), None)
            if piv is None:
                return 0
            M[k], M[piv] = M[piv], M[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                M[i][j] = (M[i][j] * M[k][k] - M[i][k] * M[k][j]) // prev
        prev = M[k][k]
        for i in range(k + 1, n):
            M[i][k] = 0
    return sign * M[n - 1][n - 1]

def norm_poly(p, g):
    """det of multiplication by p(u) on Q[u]/(g), exact integer."""
    n = len(g) - 1
    cols = []
    for j in range(n):
        a = [0] * (j + len(p))
        for i, c in enumerate(p):
            a[j + i] = c
        r = pmod_monic(a, g)
        cols.append(r + [0] * (n - len(r)))
    return bareiss([[cols[j][i] for j in range(n)] for i in range(n)])

def resultant(a, b):
    """Sylvester resultant, exact (Bareiss)."""
    da, db = len(trim(a)) - 1, len(trim(b)) - 1
    n = da + db
    M = [[0] * n for _ in range(n)]
    for i in range(db):
        for j, c in enumerate(a):
            M[i][i + j] = c
    for i in range(da):
        for j, c in enumerate(b):
            M[db + i][i + j] = c
    return bareiss(M)

def mobius(m):
    r, p = 1, 2
    while p * p <= m:
        if m % p == 0:
            m //= p
            if m % p == 0:
                return 0
            r = -r
        p += 1
    if m > 1:
        r = -r
    return r

def cyclotomic(t):
    """Phi_t via prod_{d|t}(x^d-1)^{mu(t/d)}, exact rational division."""
    num, den = [1], [1]
    for d in range(1, t + 1):
        if t % d == 0:
            mu = mobius(t // d)
            f = [-1] + [0] * (d - 1) + [1] if d > 1 else [-1, 1]
            if mu == 1:
                num = pmul(num, f)
            elif mu == -1:
                den = pmul(den, f)
    # exact division num/den over Q, assert integral quotient
    a = [Fraction(c) for c in num]
    q = [Fraction(0)] * (len(num) - len(den) + 1)
    while len(a) >= len(den) and any(a):
        k = len(a) - len(den)
        c = a[-1] / den[-1]
        q[k] = c
        for j in range(len(den)):
            a[k + j] -= c * den[j]
        while a and a[-1] == 0:
            a.pop()
    assert not a, "cyclotomic division not exact"
    assert all(c.denominator == 1 for c in q)
    return trim([int(c) for c in q])

def g_poly(t):
    n = 2 * t - 1
    return [4] * n + [1]          # u^n + 4*sum_{j<n} u^j

def xpow(k):
    return [0] * k + [1]

# ---------- (1) pi, alpha, norms; pi = alpha*(u+3) ----------
for t in (3, 4, 5, 6, 7, 8, 17, 18, 19):
    n, g = 2 * t - 1, g_poly(t)
    # (u-1)g = u^n(u+3)-4 exactly as polynomials
    assert pmul([-1, 1], g) == padd(pmul(xpow(n), [3, 1]), [4], s=-1)
    # pi^2 = u^2+3u  and  pi = alpha*(u+3): both cross-multiply to 4=u^n(u+3)
    key = padd([4], pmul(xpow(n), [3, 1]), s=-1)
    assert pmod_monic(key, g) == [0], t
    assert pmod_monic(padd([4], pmul(xpow(2 * t - 2), [0, 3, 1]), s=-1), g) == [0]
    # negative control: pi^2 = u^2+2u is false
    assert pmod_monic(padd([4], pmul(xpow(2 * t - 2), [0, 2, 1]), s=-1), g) != [0]
    # norms
    assert norm_poly([0, 1], g) == -4                       # N(u)
    n_alpha = Fraction(norm_poly(xpow(t), g), 2 ** n)       # N(u^t/2)
    assert n_alpha == (-1) ** t * 2, (t, n_alpha)
    n_pi = Fraction(2 ** n, (-4) ** (t - 1))                # N(2u^{1-t})
    assert n_pi == (-1) ** (t - 1) * 2, (t, n_pi)
    assert norm_poly([3, 1], g) == -1                       # N(u+3), known unit
    print(f"(1) t={t}: pi^2=u^2+3u, pi=alpha*(u+3), N(pi)={n_pi}, N(alpha)={n_alpha} PASS")

# ---------- (2) discriminant formula, t=3..8 exact ----------
for t in range(3, 9):
    n, g = 2 * t - 1, g_poly(t)
    gp = trim([i * g[i] for i in range(1, len(g))])         # g'
    disc = (-1) ** (n * (n - 1) // 2) * resultant(g, gp)    # monic: /lc=1
    formula = Fraction((-1) ** (t * (2 * t - 1)) * 4 ** (2 * t - 2)
                       * (-4 * (2 * t) ** (2 * t) - (2 * t - 1) ** (2 * t - 1) * 3 ** (2 * t)),
                       (8 * t - 3) ** 2)
    assert formula.denominator == 1 and disc == formula, (t, disc, formula)
    # v2(disc g)=4t-4 exactly: bracket and denominator odd
    bracket = -4 * (2 * t) ** (2 * t) - (2 * t - 1) ** (2 * t - 1) * 3 ** (2 * t)
    assert bracket % 2 == 1 and (8 * t - 3) % 2 == 1
    v2 = 0
    d = abs(disc)
    while d % 2 == 0:
        d //= 2
        v2 += 1
    assert v2 == 4 * t - 4, (t, v2)
    # negative control: mutated denominator (8t-1)^2 does not match
    assert Fraction(formula * (8 * t - 3) ** 2, (8 * t - 1) ** 2) != disc
    print(f"(2) t={t}: disc(g)={disc} formula exact, v2={v2}=4t-4 PASS (poly disc, not d_K)")
# index consistency with in-tree t=19 (index=2^18): v2(d_K)=72-36=36
assert 4 * 19 - 4 - 2 * 18 == 36
print("(2) field-disc note: disc(g)=index^2*d_K; t=19 in-tree index 2^18 -> v2(d_K)=36 consistent")

# ---------- (3) v identity: Phi_t fails composite, R_t repair; N(v)=-1 ----------
for t in (4, 6, 17, 18, 19):
    n, g = 2 * t - 1, g_poly(t)
    num_v = padd(padd(xpow(t), xpow(t - 1)), [2])           # v=(u^t+u^{t-1}+2)/u^{t-1}
    lhs = pmul(padd(xpow(t), [2]), xpow(t - 1))             # (u^t+2)u^{t-1}
    R_t = [1] * t                                           # 1+u+...+u^{t-1}
    rem_R = pmod_monic(padd(lhs, pmul([2], pmul(R_t, num_v)), s=-1), g)
    assert rem_R == [0], (t, rem_R)                         # repaired identity, all t
    Phi = cyclotomic(t)
    rem_Phi = pmod_monic(padd(lhs, pmul([2], pmul(Phi, num_v)), s=-1), g)
    if t in (17, 19):                                       # prime: Phi_t = R_t
        assert Phi == R_t and rem_Phi == [0], t
        verdict = "Phi_t=R_t (prime) PASS"
    else:                                                   # composite: as stated FAILS
        assert Phi != R_t and rem_Phi != [0], (t, rem_Phi)
        verdict = f"Phi_t FAILS (rem deg {len(rem_Phi) - 1} != 0), R_t repair PASS"
    # N(v) = N(num_v)/N(u^{t-1}) = -1 exact
    n_v = Fraction(norm_poly(num_v, g), (-4) ** (t - 1))
    assert n_v == -1, (t, n_v)
    # ((u^t-2)/2)((u^t+2)/2) = -3/(u+3): cross-multiply mod g
    cross = padd(pmul(padd(xpow(2 * t), [-4]), [3, 1]), [12])
    assert pmod_monic(cross, g) == [0], t
    print(f"(3) t={t}: {verdict}; N(v)=-1; ((u^t-2)/2)((u^t+2)/2)=-3/(u+3) PASS")
print("(3) v_paste = -v_tree (ct_uniform_unit_selmer.lean universal unit), since pi=alpha*(u+3)")

# ---------- (4) Mahler measure, house, f_t roots ----------
for t in (17, 18, 19):
    n, g = 2 * t - 1, g_poly(t)
    assert peval(g, 1) == 8 * t - 3 != 0                    # u=1 not a root
    assert peval(g, -3) == 1 and peval(g, -4) < 0           # real root in (-4,-3): house>3
    print(f"(4) t={t}: exact: all |u|>1 => M(g)=|N(u)|=4; house in (3, 3+4/3^{n}) != 3; "
          f"f roots y=1/u all |y|<1 incl. real")
try:
    import numpy as np
    for t in (17, 18, 19):
        n = 2 * t - 1
        rg = np.roots([1] + [4] * n)                        # g, descending coeffs
        rf = np.roots([4] * n + [1])                        # f=4R_{2t}-3
        house, minu = max(abs(rg)), min(abs(rg))
        maxy = max(abs(rf))
        real_f = [r.real for r in rf if abs(r.imag) < 1e-6]
        mahler = float(np.prod([max(1.0, abs(r)) for r in rg]))
        assert minu > 1 and maxy < 1, (t, minu, maxy)
        assert 3 - 1e-9 < house < 3 + 4 / 3 ** n + 1e-9, (t, house)
        assert len(real_f) == 1 and -1 < real_f[0] < 0, (t, real_f)
        assert abs(mahler - 4) < 1e-6, (t, mahler)
        # negative control: M(g)=5 / house exactly 3 are excluded by exact
        # argument above (g(-3)=1, root<-3); numeric house rounds to 3.0.
        print(f"(4) t={t}: numeric house={house:.12f} min|u|={minu:.9f} "
              f"max|y|={maxy:.9f} real_y={real_f[0]:.9f} M={mahler:.9f} PASS")
except ImportError:
    print("(4) numpy unavailable: numeric corroboration skipped, exact argument stands")

print("RESULT paste1 claim1=PASS_pi=alpha*(u+3)_in-tree claim2=PASS_poly-disc_t3..8_not-field-disc "
      "claim3=FAIL-as-stated_t18-Phi_PASS-Rt-repair_t17,18,19_N(v)=-1_v=-v_tree "
      "claim4=M(g)=4_PASS_house=3_FAIL_house-in-(3,3+4/3^n)_f-roots-all-|y|<1-incl-real "
      "delta_paid=0 closes=0 EXIT:0")
