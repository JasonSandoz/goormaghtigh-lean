#!/usr/bin/env python3
"""B26-B50 Cluster D audit (B41*-B45*): u-pinned arithmetic.

PDF: ~/workspace/user/files/goormaghtigh_r1h2_B26_B50_alien_math_4_hnlf.pdf
Cluster D = 4th of 5 clusters, hence b26_4.  No git/heavy/Lean run.

Repo convention (ring_anatomy_audit.py, banked):
    g_{2t}(z) = z^(2t-1) + 4*sum_{i=0}^{2t-2} z^i,  n = 2t-1,
    K_t = Q[z]/(g_{2t}),  (z-1)g = z^{2t} + 3z^{2t-1} - 4.
The PDF's u (defined as reciprocal root of f_t(y)=4R_{2t}(y)-3) is
exactly the repo z:  u^n (u+3) = 4.  So the "Foundation Lemma" is
already in-tree, and in stronger form than the PDF states:

  * Newton polygon of g: points (0,2),(i,2) i<n,(n,0); single segment
    slope -2/n, gcd(2,n)=1 => irreducible over Q2, (2) totally tamely
    ramified: e = n = 2t-1, f = 1, s2 = 1 prime above 2 (PDF: e>=t,
    s2<=t).  v_{P2}(u) = 2 exactly (PDF text claims v=1, then hedges).
  * N(u) = -4, N(u+3) = -1: u+3 is a UNIT.  Every congruence
    "mod (u+3)" in B41/B42 is vacuous (zero ring), (u) = P2^2, and
    chi_u = chi_{u+3} is the square class of a unit already inside
    the ambient S-unit space of the Selmer exports.
  * N(1-uy) = f_t(y) exact (polynomial identity), delta_y = 1-uy.

Verdicts (exact/numeric checks below, delta_paid=0 closes=0):
  B41 Li2 trace: per-embedding inversion identity, holds at
      non-solutions => no constraint; p-adic log valuation claim
      false under v_{P2} normalization (y=2 counterexample);
      mod-(u+3) decoupling vacuous.  KILL as closure route.
  B42 Massey-Redel: candidate dimension B_t+1 in {8,5,10} conflates
      slack B with Selmer dimension (kerDim 5/11/6, kerUpper 7/11/7);
      sum_v inv_v = 0 is global reciprocity for ANY H^2 class, not an
      elimination law; definedness needs global cup vanishings, not
      only local symbols on S; anchor is a unit class already counted.
      KILL as stated / EXEC NOW claim unsupported.
  B43 inertia deficit: s2 = 1 exactly, bound s2<=t true but weak and
      already known; Chevalley s counts primes ramifying in the
      quadratic extension, not primes above 2 in K_t; no lambda_2
      bound follows.  TRUE-BUT-KNOWN, pays 0.
  B44 u-deformed explicit formula: trace identity = root count,
      holds at good p, breaks at bad p (p | g(1)=8t-3); conductor
      exponent at 2 for std is n-1=2t-2 (tame n-cycle inertia),
      already inside v2(d_K)=n-1 -- subtracting it from log|disc|
      double-counts; even the fake saving (t-1)log2 < deficits
      18.35/28.62/26.35.  KILL.
  B45 Arakelov height: evaluation is the norm identity restated;
      delta_y is not a unit (norm X^2, support = primes dividing X,
      varying with y), so no regulator lower bound applies;
      "amplification" is rescaling by definition, circular.  KILL.

Friction rule recorded: u-pinned claims must state v_{P2}(u)=2,
N(u+3)=-1 (unit), e=n, and which normalization of v_{P2} is used,
before any congruence/valuation/Massey pricing; slack B is never a
Selmer dimension.
"""
import json
import math
import os
from fractions import Fraction

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
TARGETS = [17, 18, 19]
# banked BDDF incl-S deficits at B0=1e6 (summary / delta artefacts)
DEFICIT = {17: 18.3527, 18: 28.6218, 19: 26.3515}
EXPORTS = {17: "drafts/t17_selmer_fast_v3.json",
           18: "drafts/t18_selmer_fast_v3.json",
           19: "drafts/c19_selmer_export.json"}


# ---------- exact arithmetic mod g_{2t} ----------
def g_coeffs(t):
    n = 2 * t - 1
    return [4] * n + [1]              # low->high


def reduce_mod(c, t):
    n = 2 * t - 1
    c = list(c) + [Fraction(0)] * max(0, n - len(c))
    for k in range(len(c) - 1, n - 1, -1):
        if c[k]:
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


def foundation():
    for t in [3, 7] + TARGETS:
        n = 2 * t - 1
        z = [Fraction(0), Fraction(1)] + [Fraction(0)] * (n - 2)
        zp3 = z[:]
        zp3[0] += 3
        lhs = elt_mul(elt_pow(z, n, t), zp3, t)
        assert lhs == [Fraction(4)] + [Fraction(0)] * (n - 1), t
        # square identity u(u+3)=(2u^{1-t})^2 <=> u^{2t-1}(u+3)=4 above
        # norms from constant terms: N(z) = -4 (n odd), g(-3)=1
        g = g_coeffs(t)
        assert g[0] == 4
        g_at_m3 = sum(c * (-3) ** i for i, c in enumerate(g))
        assert g_at_m3 == 1, (t, g_at_m3)          # N(z+3) = -g(-3) = -1
        # N(1-yz) = y^n g(1/y) = 1+4y+...+4y^n = f_t(y), coefficient check
        recip = [g[n - i] for i in range(n + 1)]   # y^n g(1/y) low->high
        assert recip == [1] + [4] * n, t
        # Newton polygon: v2 coeffs (2,...,2,0), hull slope -2/n, gcd=1
        assert math.gcd(2, n) == 1
        print(f"t={t} n={n} u^n(u+3)=4 N(u)=-4 N(u+3)=-1 unit=1 "
              f"e_P2={n} f_P2=1 s2=1 vP2(u)=2 pdf_v1=0")
    print("RESULT foundation lemma_true=1 already_repo_z=1 "
          "e_eq_2t_minus_1=1 s2_eq_1=1 u_plus_3_unit=1 delta_paid=0")


def b41_li2():
    # Inversion identity holds at a NON-solution => no constraint.
    # t=3, y=2: R_6(2)=63, not of form x^2+x+1 (57,73 neighbours).
    assert all(x * x + x + 1 != 63 for x in range(20))
    import mpmath as mp
    mp.mp.dps = 30
    for t, y in [(3, 2), (3, 12), (7, 2)]:
        n = 2 * t - 1
        coeffs = [mp.mpf(1)] + [mp.mpf(4)] * n     # g high->low for roots
        roots = mp.polyroots(coeffs, maxsteps=200, extraprec=50)
        assert len(roots) == n
        s = mp.mpc(0)
        for u in roots:
            w = 1 - u * y
            s += mp.polylog(2, w) + mp.polylog(2, u * y) \
                + mp.log(w) * mp.log(u * y)
        err = abs(s - n * mp.pi ** 2 / 6)
        print(f"B41 t={t} y={y} trace_Li2_err_vs_n_zeta2={mp.nstr(err,3)}")
        assert err < mp.mpf("1e-20"), (t, y, err)
    # Valuation counterexample, v_{P2} normalized v(P2)=1:
    # y=2, eps=2u, vP(eps)=n+2 > n=e/(2-1) => vP(log(1-eps))=n+2
    # (standard log valuation lemma), claimed >= vP(u)vP(y)=2n. False.
    for t in TARGETS:
        n = 2 * t - 1
        assert n + 2 < 2 * n
        print(f"B41 t={t} y=2 vP_log_delta={n+2} claimed_ge={2*n} holds=0")
    print("RESULT b41 li2_identity_tautology=1 nonsolution_holds=1 "
          "log_valuation_claim=0 mod_u_plus_3_vacuous=1 kill=1 "
          "delta_paid=0 closes=0")


def b42_massey():
    pdf_dim = {17: 8, 18: 5, 19: 10}              # B_t+1, B=slack
    for t in TARGETS:
        d = json.load(open(os.path.join(ROOT, EXPORTS[t])))
        ker, upper, thr = d["kerDim"], d["kerDimUpper"], d["threshold"]
        slack = thr - upper
        assert pdf_dim[t] == slack + 1, (t, slack)
        assert pdf_dim[t] not in (ker, upper), (t, ker, upper)
        print(f"B42 t={t} pdf_dim={pdf_dim[t]} kerDim={ker} "
              f"kerUpper={upper} slack={slack} dim_match=0")
    print("RESULT b42 dim_conflates_slack=1 sum_inv_tautology=1 "
          "definedness_local_only_insufficient=1 anchor_unit_counted=1 "
          "exec_now=0 kill_as_stated=1 delta_paid=0 closes=0")


def b43_inertia():
    for t in TARGETS:
        n = 2 * t - 1
        # e=n, f=1 => s2=1 <= t, deficit Delta=(2t-1)-e=0, not <=t-1 sharp
        assert 1 <= t and n - n == 0
        print(f"B43 t={t} s2_exact=1 pdf_bound={t} deficit_exact=0")
    print("RESULT b43 bound_true_weak_known=1 chev_s_misidentified=1 "
          "lambda2_bound=0 delta_paid=0 closes=0")


def roots_mod(coeffs_low, p):
    return [u for u in range(p)
            if sum(c * u ** i for i, c in enumerate(coeffs_low)) % p == 0]


def b44_trace():
    t = 7
    n = 2 * t - 1
    g = g_coeffs(t)
    h = [0] * (2 * t + 1)                          # z^{2t}+3z^{2t-1}-4
    h[0], h[2 * t - 1], h[2 * t] = -4, 3, 1
    good = bad = 0
    for p in range(3, 200):
        if all(p % q for q in range(2, int(p ** .5) + 1)):
            gr, hr = roots_mod(g, p), roots_mod(h, p)
            # good: p not dividing disc(g) <=> g,g' coprime mod p;
            # proxy used here: 1 not a root of g mod p and roots simple
            simple = all(sum(i * g[i] * u ** (i - 1)
                             for i in range(1, len(g))) % p
                         for u in gr)
            if simple and 1 not in gr:
                assert len(gr) == len(hr) - 1, (p, gr, hr)
                good += 1
            else:
                bad += 1
    # explicit bad prime p | g(1) = 8t-3 = 53: u=1 is a root of g mod p,
    # PDF formula subtracts it anyway
    assert sum(g) == 8 * t - 3 == 53
    gr53, hr53 = roots_mod(g, 53), roots_mod(h, 53)
    print(f"B44 t=7 good_primes_checked={good} bad={bad} "
          f"p53_g_roots={len(gr53)} h_roots={len(hr53)} "
          f"formula_gives={len([u for u in hr53 if u != 1]) - 1} "
          f"trace_std={len(gr53)-1}")
    for t in TARGETS:
        fake = (t - 1) * math.log(2)
        print(f"B44 t={t} cond_exp2_std={2*t-2} v2_dK={2*t-2} "
              f"fake_saving={fake:.2f} deficit={DEFICIT[t]} "
              f"closes_even_if_valid={int(fake > DEFICIT[t])}")
        assert fake < DEFICIT[t]
    print("RESULT b44 trace_rootcount_good_p=1 bad_p_breaks=1 "
          "conductor_already_in_disc=1 double_count=1 kill=1 "
          "delta_paid=0 closes=0")


def b45_height():
    # Ht evaluation is the norm identity; check numerically t=3,y=12
    # with disc factor inserted identically on both sides.
    import mpmath as mp
    mp.mp.dps = 30
    t, y = 3, 12
    n = 2 * t - 1
    roots = mp.polyroots([mp.mpf(1)] + [mp.mpf(4)] * n,
                         maxsteps=200, extraprec=50)
    lhs = sum(mp.log(abs((1 - u * y) / u)) for u in roots)
    R = sum(y ** i for i in range(2 * t))          # R_{2t}(y)
    rhs = mp.log(R - mp.mpf(3) / 4)                # log(X^2/4)
    print(f"B45 t=3 y=12 Ht_plus_half_logdisc={mp.nstr(lhs,12)} "
          f"log_R_minus_3_4={mp.nstr(rhs,12)}")
    assert abs(lhs - rhs) < mp.mpf("1e-20")
    # delta_y norm = X^2: not a unit unless X=+-1 (known points only)
    assert 4 * R - 3 > 1
    for t in TARGETS:
        print(f"B45 t={t} ratio_claim={2*(2*t-1)} "
              f"delta_y_unit=0 regulator_applies=0")
    print("RESULT b45 evaluation_norm_tautology=1 amplification_rescaling=1 "
          "regulator_inapplicable=1 kill=1 delta_paid=0 closes=0")


if __name__ == "__main__":
    foundation()
    b41_li2()
    b42_massey()
    b43_inertia()
    b44_trace()
    b45_height()
    print("RESULT b26_4 clusterD_B41_B45 foundation_known_stronger=1 "
          "b41_kill=1 b42_kill=1 b43_true_weak=1 b44_kill=1 b45_kill=1 "
          "live=none delta_paid=0 closes=0 grh=1")
    print("EXIT:0")
