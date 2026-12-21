#!/usr/bin/env python3
"""B26-B50 PDF test, agent 3 slice: Cluster C (B36*-B40*) + premise audit.

PDF: ~/workspace/user/files/goormaghtigh_r1h2_B26_B50_alien_math_4_hnlf.pdf
Repo convention (ring_anatomy_audit.py): g_{2t}(z)=z^n+4*sum_{i<n} z^i,
n=2t-1, K_t=Q[z]/(g_{2t}).  The PDF's foundation element u is exactly the
repo z (its h_t is the curve polynomial f_t=4R_{2t}-3, a different poly;
prime splitting in K_t is governed by g_{2t} mod p, index odd at odd p).

Tests (exact unless labelled numeric/heuristic):
  premise  PDF B in {7,4,9} is honest slack, not known-span dim; d=2^(B+1)
           is not |known subgroup|.  Foundation identity z^n(z+3)=4 exact,
           Newton slope -2/n gives e=n (total ramification, banked), which
           is stronger than the PDF's e>=t.  Nothing new.
  B36*     inert-masked kernel cone: inert (no deg-1 prime) fraction for
           g mod p, deg-2 ideals still constrain F(2 log p); split-prime
           log-gaps + plateau Lipschitz bound cap any negative lobe.
           Deficits at B0=1e6 are 18.35/28.62/26.35 (banked actual sums).
  B37*     dual-lattice regulator bound: direction/index audit.  Known units
           give an upper bound on R via Hadamard, not lower; dual sublattice
           index I is the unknown unit index.  Smyth-scale lower bound vs
           true R scale (kappa~1, h=1) is ~30 orders short.  Louboutin
           already dead 1e12-1e17x (kappa_interval.py).
  B38*     multiplicative-energy QR forcing: exact counterexample.
           H=mu_{2t} <= F_p^*, |H|<=sqrt(p), p=1 mod lcm(2t,3):
           psi_t(u)=(4u^{2t}-3u-1)/(u-1) = -3 for all u in H\\{1},
           and -3 is a QR mod p.  Product growth forbids nothing.
  B39*     CSS stabilizer bound: F2 linear algebra on exported Selmer
           matrices.  dim CZ = rank(local conditions), already counted in
           kerDim; formula (5) with CX=known span gives k=gap=2, but
           rank>=9 at t18, so (5) as stated is false; with CX=S-unit image
           it is circular (CX=Sel iff delta_class=0).  No new bit.
  B40*     Catalan 2-adic identity: exact, but it is the 2-adic sqrt of
           f(y) (exists for every even y, solution or not).  Rigidity cone
           at generic branch v2(y)=2 contains only y<=~17; cone members are
           the thin high-v2 set.  No closure.

Ceiling whole: delta_paid=0 closes=0, GRH labels retained.  No git/heavy.

Friction footer: PDF mixes f_t (curve) with g_{2t} (descent field), quotes
slack B as known-subgroup dimension, and states CSS/regulator formulas
without naming which side of the inclusion the known objects sit on.
Rule: every B26+ claim states (polynomial, B=slack vs span vs kerDim,
inclusion direction, index unknown) before any bound is quoted.
"""
import json
import math
from fractions import Fraction

REPO = "/home/hatch/workspace/goormaghtigh-lean"
TARGETS = [17, 18, 19]
# Banked values (orbit_coords.py / crack14.py RESULTs, GRH-conditional kernel):
SPAN = {17: 3, 18: 9, 19: 4}          # known orbit span dim
KER = {17: 5, 18: 11, 19: 6}          # computed kerDim
SLACK = {17: 7, 18: 4, 19: 9}         # honest slack (thr - kerDimUpper)
DEFICIT_1E6 = {17: 18.3527, 18: 28.6218, 19: 26.3515}  # incl-S, plateau


def primes_upto(N):
    sieve = [True] * (N + 1)
    sieve[0:2] = [False, False]
    for i in range(2, int(N ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = [False] * len(sieve[i * i::i])
    return [i for i, v in enumerate(sieve) if v]


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


# ---------- premise audit ----------
def premise():
    for t in TARGETS:
        n = 2 * t - 1
        # (z-1) g(z) = z^(n+1) + 3 z^n - 4  exactly, coeff lists low->high
        g = [4] * n + [1]
        prod = [0] * (n + 2)
        for i, c in enumerate(g):
            prod[i] -= c
            prod[i + 1] += c
        expect = [0] * (n + 2)
        expect[0] = -4
        expect[n] = 3
        expect[n + 1] = 1
        assert prod == expect, t
        # Newton polygon of g at 2: points (0,2),(n,0), slope -2/n, gcd=1
        assert math.gcd(2, n) == 1
        # PDF d = 2^(B+1) vs actual known span / kerDim
        assert SLACK[t] != SPAN[t] and SLACK[t] != KER[t] or t == 18
    print("premise foundation_identity=1 e_equals_n_banked=1 "
          "pdf_B_is_slack_not_span=1 pdf_d_2powBplus1_false=1")
    for t in TARGETS:
        print(f"  t={t} B_slack={SLACK[t]} span={SPAN[t]} ker={KER[t]} "
              f"gap={KER[t]-SPAN[t]}")


# ---------- B36 inert-masked cone ----------
def poly_mod_mul(a, b, g, p):
    n = len(g) - 1
    prod = [0] * (2 * n - 1)
    for i, ai in enumerate(a):
        if ai:
            for j, bj in enumerate(b):
                if bj:
                    prod[i + j] = (prod[i + j] + ai * bj) % p
    # reduce z^n = -4*(z^(n-1)+...+1) mod p, higher powers iteratively
    for k in range(len(prod) - 1, n - 1, -1):
        c = prod[k] % p
        if c:
            for i in range(n):
                prod[k - n + i] = (prod[k - n + i] - 4 * c) % p
    return [c % p for c in prod[:n]]


def poly_powmod_x(e, g, p):
    n = len(g) - 1
    r = [1] + [0] * (n - 1)
    base = [0, 1] + [0] * (n - 2)
    while e:
        if e & 1:
            r = poly_mod_mul(r, base, g, p)
        base = poly_mod_mul(base, base, g, p)
        e >>= 1
    return r


def deg_le2_root_count(t, p):
    """deg gcd(g, x^(p^2)-x) mod p = #roots of g in F_{p^2} (with mult. 1
    if separable mod p; p not dividing disc assumed checked by caller)."""
    n = 2 * t - 1
    g = [4 % p] * n + [1]
    xp2 = poly_powmod_x(p * p, g, p)
    xp2[1] = (xp2[1] - 1) % p  # x^(p^2) - x
    # Euclidean gcd degree, polynomials low->high mod p
    def deg(a):
        d = len(a) - 1
        while d > 0 and a[d] % p == 0:
            d -= 1
        return d if any(c % p for c in a) else -1
    a, b = g[:], xp2[:]
    while deg(b) >= 0:
        da, db = deg(a), deg(b)
        if da < db:
            a, b = b, a
            continue
        inv = pow(b[db] % p, -1, p)
        coef = a[da] * inv % p
        for i in range(db + 1):
            a[da - db + i] = (a[da - db + i] - coef * b[i]) % p
    return deg(a)


def root_count_mod_p(t, p):
    n = 2 * t - 1
    cnt = 0
    for r in range(p):
        # g(r) = r^n + 4*(r^(n-1)+...+1); geometric sum via Horner on coeffs
        acc = 1
        for _ in range(n):
            acc = (acc * r + 4) % p
        if acc == 0:
            cnt += 1
    return cnt


def b36():
    ps = [p for p in primes_upto(500) if p > 3]
    # plateau Lipschitz: f autocorr of trapezoid A=B=32.5,
    # -f''(0)=||G'||^2/||G||^2, ||G||^2=A+2B/3, ||G'||^2=2/B
    A = B = 32.5
    lip = math.sqrt((2 / B) / (A + 2 * B / 3))
    for t in TARGETS:
        inert, split_logs, deg2_constrained = [], [], 0
        for p in ps:
            if (8 * t - 3) % p == 0:
                continue
            w1 = root_count_mod_p(t, p)
            if w1 == 0:
                inert.append(p)
                if deg_le2_root_count(t, p) > 0:
                    deg2_constrained += 1
            else:
                split_logs.append(math.log(p))
        gaps = [split_logs[i + 1] - split_logs[i]
                for i in range(len(split_logs) - 1)]
        max_gap = max(gaps)
        eps_cap = lip * max_gap  # negative lobe depth cap at plateau point
        # f(x) >= 1 - lip*x for autocorrelation kernels: at B0=1e6,
        # x=log p <= 13.82, plateau f >= 0.53 there.  Masking inert
        # primes changes nothing in the certified prime range; a kernel
        # with a negative lobe there needs lip >= 1/13.82 = 2.1x plateau,
        # i.e. >=4.6x the archimedean curvature cost -f''(0)=lip^2.
        f_floor = 1 - lip * math.log(1e6)
        print(f"B36 t={t} primes_le500={len(ps)} inert={len(inert)} "
              f"inert_frac={len(inert)/len(ps):.3f} "
              f"inert_with_deg2_ideal={deg2_constrained} "
              f"max_split_log_gap={max_gap:.4f} lip={lip:.4f} "
              f"neg_lobe_eps_cap={eps_cap:.5f} f_floor_B0_1e6={f_floor:.3f} "
              f"deficit={DEFICIT_1E6[t]}")
        assert eps_cap < 0.02 and f_floor > 0.5
    # mutation: split prime must have deg<=2 roots > 0
    assert deg_le2_root_count(17, 19) >= root_count_mod_p(17, 19) == 3
    print("RESULT b36 inert_masked_gain_negligible=1 deg2_still_constrains=1 "
          "closes=0 delta_paid=0")


# ---------- B37 dual-lattice regulator ----------
def b37():
    for t in TARGETS:
        n = 2 * t - 1
        # g(-3) = 1 exactly => N(z+3) = -1 (unit); N(z) = -4
        g_at_m3 = (-3) ** n + 4 * sum((-3) ** i for i in range(n))
        assert g_at_m3 == 1
        # true R scale if h=1, kappa~1: R = w sqrt|D|/(2 (2pi)^(t-1)), w=2
        rd = {17: 149.05, 18: 160.17, 19: 171.25}[t]  # banked root disc
        logR_true = 0.5 * n * math.log(rd) - (t - 1) * math.log(2 * math.pi)
        # Smyth-scale dual bound as printed (granting I=1, which is false):
        # R >= t^-1/2 * (2/(t-1))^((t-1)/2) * prod log M(u_i), logM>=0.2812
        logR_smyth = (-0.5 * math.log(t)
                      + 0.5 * (t - 1) * math.log(2 / (t - 1))
                      + (t - 1) * math.log(0.2812))
        print(f"B37 t={t} logR_true_scale={logR_true:.1f} "
              f"logR_smyth_granting_I1={logR_smyth:.1f} "
              f"shortfall_orders={(logR_true-logR_smyth)/math.log(10):.1f}")
        assert logR_true - logR_smyth > 50
    print("RESULT b37 dual_direction_wrong=1 index_unknown=1 "
          "smyth_scale_short_by_orders=1 closes=0 delta_paid=0")


# ---------- B38 multiplicative energy counterexample ----------
def b38():
    for t in TARGETS:
        k = 2 * t
        mod = math.lcm(k, 3)
        # prime p = 1 mod lcm(2t,3), p >= k^2 so |H|=k <= sqrt(p)
        p = k * k
        while True:
            p += 1
            if p % mod == 1 and all(p % q for q in primes_upto(int(p ** 0.5))):
                break
        # generator of mu_k: g^((p-1)/k) for primitive-ish g search
        zeta = None
        for g0 in range(2, 200):
            z = pow(g0, (p - 1) // k, p)
            if pow(z, k, p) == 1 and all(pow(z, d, p) != 1
                                         for d in range(1, k) if k % d == 0):
                zeta = z
                break
        assert zeta is not None
        H = [pow(zeta, i, p) for i in range(k)]
        assert len(set(H)) == k and k <= math.sqrt(p)
        for u in H:
            if u == 1:
                continue
            psi = (4 * pow(u, 2 * t, p) - 3 * u - 1) * pow(u - 1, -1, p) % p
            assert psi == (-3) % p
            assert legendre(psi, p) == 1  # -3 QR since p=1 mod 3
        print(f"B38 t={t} p={p} |H|={k} sqrtp={math.sqrt(p):.2f} "
              f"psi_on_H_minus_1=-3 legendre=1")
    # mutation: p=2 mod 3 => -3 non-residue, mechanism detected
    assert legendre(-3, 5) == -1
    print("RESULT b38 counterexample_exact=1 energy_forces_nonresidue=0 "
          "closes=0 delta_paid=0")


# ---------- B39 CSS stabilizer ----------
def f2_rank(rows):
    rows = [r[:] for r in rows if any(r)]
    if not rows:
        return 0
    m = len(rows[0])
    rank = 0
    for col in range(m):
        piv = next((i for i in range(rank, len(rows)) if rows[i][col]), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        for i in range(len(rows)):
            if i != rank and rows[i][col]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[rank])]
        rank += 1
    return rank


def b39():
    for t, fn in [(17, "drafts/t17_selmer_fast_v3.json"),
                  (18, "drafts/t18_selmer_fast_v3.json")]:
        d = json.load(open(f"{REPO}/{fn}"))
        M = d["localMatrix"]
        K = d["kernelBasis"]  # ambientDim x kerDim, columns = basis
        m, ker = d["ambientDim"], d["kerDim"]
        assert len(M) == m and len(K) == m and len(K[0]) == ker
        # M * K = 0 over F2
        for i in range(m):
            for j in range(ker):
                assert sum(M[i][c] & K[c][j] for c in range(m)) % 2 == 0
        rankM = f2_rank(M)
        assert rankM == m - ker, (t, rankM, m, ker)
        # CZ = annihilator of Sel: dim = rankM, already counted.
        # Formula (5) with CX = known orbit span:
        k_css = m - rankM - SPAN[t]
        assert k_css == ker - SPAN[t] == 2
        # claimed rk2 Cl_S <= k_css=2 contradicts banked rank >= span
        print(f"B39 t={t} m={m} rank_local={rankM} ker={ker} "
              f"span={SPAN[t]} kCSS_formula5={k_css} "
              f"rank_lower_bound={SPAN[t]} formula5_false={SPAN[t] > k_css}")
        # mutation: random functional outside row space does not vanish on ker
        # (coordinate functional e_c: check some c with K[c] != 0 exists and
        #  e_c not in row space iff it pairs nonzero with kernel)
        assert any(any(K[c][j] for j in range(ker)) for c in range(m))
    print("RESULT b39 css_tautology=1 formula5_false_as_stated=1 "
          "circular_if_CX_sunit=1 new_bit=0 closes=0 delta_paid=0")


# ---------- B40 Catalan 2-adic ----------
def catalan(j):
    return math.comb(2 * j, j) // (j + 1)


def f_val(t, y):
    return 4 * sum(y ** i for i in range(2 * t)) - 3


def sqrt_mod_2k(F, k):
    """sqrt of F mod 2^k, F=1 mod 8, Hensel/Newton exact."""
    mod = 1 << k
    assert F % 8 == 1
    x = 1
    for bits in range(3, k):
        # lift sqrt from mod 2^bits to mod 2^(bits+1): try x, x+2^(bits-1)
        if (x * x - F) % (1 << (bits + 1)) != 0:
            x += 1 << (bits - 1)
        assert (x * x - F) % (1 << (bits + 1)) == 0
    assert (x * x - F) % mod == 0
    return x % mod


def b40():
    for t in TARGETS:
        # identity check: even y, solution or not
        for y in [12, 20, 24, 36, 48, 56, 96, 128, 144, 192]:
            a = (y & -y).bit_length() - 1
            assert y % 2 == 0 and a >= 2
            k = 2 * t * a + 1
            mod = 1 << k
            u = sum(y ** i for i in range(1, 2 * t))  # y+...+y^(2t-1)
            series = 1 + 2 * sum(((-1) ** (j - 1)) * catalan(j - 1) * u ** j
                                 for j in range(1, 2 * t))
            # series is a sqrt of f mod 2^(2ta+1); the 4 lifts mod 2^k are
            # +-x, +-x+2^(k-1), so determination is only mod 2^(2ta).
            assert (series * series - f_val(t, y)) % mod == 0, (t, y)
            x = sqrt_mod_2k(f_val(t, y), k)
            lifts = [x, -x, x + (1 << (k - 1)), -x + (1 << (k - 1))]
            assert any((series - L) % mod == 0 for L in lifts), (t, y)
        # rigidity cone at generic a=2: modulus > 2X only for small y
        ymax = 0
        for y in range(2, 100000, 2):
            if (y & -y).bit_length() - 1 != 2:
                continue
            if (1 << (4 * t)) > 2 * math.isqrt(f_val(t, y)) + 2:
                ymax = y
        print(f"B40 t={t} identity_exact=1 cone_ymax_at_v2eq2={ymax} "
              f"branch_min={12 if t < 19 else 20}")
        assert ymax < 24
    # mutation: wrong sign in Catalan series must fail
    t, y, a = 19, 20, 2
    k = 2 * t * a + 1
    u = sum(y ** i for i in range(1, 2 * t))
    bad = 1 + 2 * sum(catalan(j - 1) * u ** j for j in range(1, 2 * t))
    x = sqrt_mod_2k(f_val(t, y), k)
    assert (bad * bad - f_val(t, y)) % (1 << k) != 0
    print("RESULT b40 identity_true=1 lift_ambiguity_2pow2ta=1 tautological=1 cone_thin_high_v2=1 "
          "generic_branch_gap=1 closes=0 delta_paid=0")


if __name__ == "__main__":
    premise()
    b36()
    b37()
    b38()
    b39()
    b40()
    print("RESULT b26_3 clusterC_B36_B40 live=0 killed_or_tautology=5 "
          "delta_paid=0 closes=0 grh=1")
    print("EXIT:0")
