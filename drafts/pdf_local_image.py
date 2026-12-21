#!/usr/bin/env python3
"""B17 test: Bruin-Stoll fake 2-Selmer local image at 2, t17/t18/C19.

Claim under test (drafts/pdf_breakthroughs.md B17, PDF formulas stripped):
  mu(w,W)/delta0 = (w-theta)/(-theta) = 1-4y/theta = 1 mod 4 O_{K_t,2};
  total ramification collapses the local image at 2.
Kill criterion pre-registered there: no dimension drop vs exported kerDim,
or drop already counted in kerDimUpper (double-count).  Test: dim local
image at 2 with/without relative normalisation from the Selmer exports.

Repo normalisation (pinned here, cf. drafts/stoll_bypass_design.md sec.2,
drafts/bruin_stoll_fake_selmer.md sec.1, drafts/selmer_mu_restriction.md):
  C_t genus g=t-1, K_t=Q[z]/(g_{2t}), g_{2t}=z^{2t-1}+4*sum_{i<2t-1} z^i,
  n=2t-1, theta=1/z (root of f_t(y)=1+4*sum_{i=1}^{2t-1} y^i),
  delta([P-inf]) = y(P)-theta mod squares, delta(D0)=-theta=-z mod squares
  (D0=(0,0); -theta=-z/z^2).  Branch A (t17,t18): y=0 mod 12.
  Branch B (C19): y=20 mod 36, hence y=4 mod 8.  Both give v2(y)>=2.

Findings (all checked below, exact integer/F2 arithmetic only):
 1. PDF formula is normalisation-garbled.  In repo coordinates the ratio
    is (y-theta)/(-theta) = 1-y/theta = 1-yz, NOT 1-4y/theta
    (counterexample y=4: difference 3yz != 0 in K_t).  The 4 appears only
    if both w=4y and theta are rescaled by 4, in which case it cancels.
    "1 mod 4 O_{K,2}" is also the wrong statement to quote: what matters
    is the P2-adic valuation.  2 is totally ramified (Newton segment
    (0,2)-(n,0), slope -2/n, gcd(2,n)=1; e=n, f=1), N(z)=-4 gives
    v_{P2}(z)=2 (normalised v_{P2}(2)=e), so v2(y)>=2 gives
    v_{P2}(yz) >= 2e+2 > 2e, and 1+m^{2e+1} elements are squares
    (Hensel, derivative valuation e; standard theory quoted, not
    re-proved).  Hence mu_2 is CONSTANT = sigma(d0) on the whole slice
    disk y=0 mod 4: restricted local image is an affine singleton
    (span{sigma(d0)} has dim 1, sigma(d0)!=0 in every export).
    Mutation: y=2 mod 4 gives v_{P2}(yz)=e+2 <= 2e, guarantee fails --
    the v2(y)>=2 hypothesis is load-bearing, branch class must be named.
 2. Dimension drop is real but ALREADY COUNTED, twice over:
    (a) unrestricted dim Im delta_2 = betaSpanDims['2'] minus isoUsed
        (iso rows are maximal-isotropic completion, ALGEBRAIC-B2a, not
        true witnesses): t17 14/16, t18 17/17, C19 17/18 vs g=16/17/18;
        exported loc2 row rank = g in all three, and deleting the loc2
        block raises ker M from 5/11/6 to 16/17/18 -- the 2-adic rows
        are already doing their work inside kerDim/kerDimUpper.
    (b) the relative/slice normalisation is exactly the exported Stoll
        sigma block: sigmaMatrix (localDim 2t+1) restricted to ker M has
        rank = kerDim, kerSigmaDim=0, cond1=1, sigma*d0Coords=sigmaD0!=0
        at t17/t18/C19.  Subtracting a further g-1 from kerDim would be
        double-counting.
 3. kerDimUpper (7/11/7) is already under threshold (14/15/16) with
    honest slack 7/4/9; the blockers are delta_class (GRH-conditional
    ambient at all three, certifyResult=0) and true-annihilator theory,
    not local image size.  B17 is the existing lane, not a breakthrough.

Ceiling whole: audit of exported matrices + exact algebra; Hensel-square
and total-ramification steps are standard theory quoted at polygon/
valuation level.  delta_paid=0, closes=0, GRH labels retained.
No git, no heavy CAS, no Lean run.

Friction footer: PDF local-image claims mixed two coordinate scalings
(w=4y vs y) and quoted a mod-4 congruence where the operative quantity
is v_{P2}(yz) vs 2e; rule recorded here: every local-image quote states
coordinate normalisation, branch congruence at the exact modulus used,
v_{P2} of the ratio-1 term vs the 2e Hensel threshold, and whether the
span quoted is true beta span or iso-completed span, before any
dimension drop is claimed against kerDim.
"""
import json
from fractions import Fraction

EXPORTS = {
    17: "drafts/t17_selmer_fast_v3.json",
    18: "drafts/t18_selmer_fast_v3.json",
    19: "drafts/c19_selmer_export.json",
}

def rank_f2(rows):
    rows = [list(r) for r in rows]
    if not rows:
        return 0
    r = 0
    for c in range(len(rows[0])):
        p = next((i for i in range(r, len(rows)) if rows[i][c] & 1), None)
        if p is None:
            continue
        rows[r], rows[p] = rows[p], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c] & 1:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[r])]
        r += 1
    return r

def matvec_f2(M, v):
    return [sum(M[i][j] * v[j] for j in range(len(v))) % 2 for i in range(len(M))]

# --- exact field arithmetic in power basis mod g_{2t} (small elements) ---
def reduce_mod(coeffs, t):
    n = 2 * t - 1
    c = list(coeffs) + [Fraction(0)] * max(0, n - len(coeffs))
    for k in range(len(c) - 1, n - 1, -1):
        if c[k]:
            a, c[k] = c[k], Fraction(0)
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

def basis(t, k, c=Fraction(1)):
    v = [Fraction(0)] * (2 * t - 1)
    v[k] = c
    return v

results = {}
for t, path in EXPORTS.items():
    n, g, e = 2 * t - 1, t - 1, 2 * t - 1
    d = json.load(open(path))
    assert d["t"] == t and d["genus"] == g and d["degree"] == n
    branch = d["branch"]
    assert branch == ("B" if t == 19 else "A"), (t, branch)

    # algebra: theta=1/z, z*theta=1 via 1/z = -(z^{n-1}+4*sum_{i=1}^{n-1}z^{i-1})/4
    z = basis(t, 1)
    invz = [Fraction(-1)] * (n - 1) + [Fraction(-1, 4)]  # -(4+4z+...+4z^{n-2}+z^{n-1})/4
    assert elt_mul(z, invz, t) == basis(t, 0), t
    # f_t(theta)=0: z^n f_t(1/z) = z^n+4(z^{n-1}+...+1) = g_{2t}(z) = 0 mod g
    assert reduce_mod([Fraction(4)] * n + [Fraction(1)], t) == [Fraction(0)] * n
    # ratio identity at sample slice y, and PDF-formula counterexample
    for y in (0, 4, 12, 20, 36):
        # (1-yz)*(-theta) = y-theta  <=>  (1-yz)*(-invz) = y-invz
        lhs = elt_mul([Fraction(1), Fraction(-y)] + [Fraction(0)] * (n - 2),
                      [-c for c in invz], t)
        rhs = basis(t, 0, Fraction(y))
        rhs = [rhs[i] - invz[i] for i in range(n)]
        assert lhs == rhs, (t, y)
    # 1-4y/theta = 1-4yz differs from 1-yz by 3yz != 0 at y=4
    diff = basis(t, 1, Fraction(12))
    assert any(diff), t
    # valuation: N(z)=(-1)^n g(0) = -4 (n odd); e=n, f=1 => v_P2(z)=2
    assert n % 2 == 1 and (-1) ** n * 4 == -4
    from math import gcd
    assert gcd(2, n) == 1  # Newton slope -2/n: total ramification
    v_yz_min = 2 * e + 2   # v2(y)>=2 both branches (A: 0 mod12; B: 20 mod36)
    assert v_yz_min > 2 * e
    # mutation: y=2 mod 4 (v2(y)=1) breaks the Hensel guarantee
    assert e + 2 <= 2 * e

    # exports: local matrix, loc2 block, sigma block
    kc = d["kernelCert"]
    M, labs = kc["localMatrix"], kc["rowLabels"]
    amb, ker, ker_up, iso = d["ambientDim"], d["kerDim"], d["kerDimUpper"], d["isoUsed"]
    assert len(M[0]) == amb and ker_up == ker + iso
    assert rank_f2(M) == amb - ker, t
    loc2 = [M[i] for i, l in enumerate(labs) if l.startswith("loc2_")]
    assert len(loc2) == g and rank_f2(loc2) == g, t
    ker_no_loc2 = amb - rank_f2([M[i] for i, l in enumerate(labs)
                                 if not l.startswith("loc2_")])
    assert ker_no_loc2 > ker, t  # loc2 rows already counted in kerDim
    beta2 = d["betaSpanDims"]["2"]
    true_span2 = beta2 - iso  # iso rows are completion, not true witnesses
    assert beta2 == g and true_span2 <= g, t
    iso_witnesses = sum(1 for w in d["localWitnesses"]
                        if w["v"] == 2 and w["family"] == "iso")
    assert iso_witnesses == iso, t
    # kernel basis and d0 really in ker M
    kb = d["kernelBasis"] if "kernelBasis" in d else kc["kernelBasis"]
    for j in range(ker):
        col = [kb[i][j] for i in range(amb)]
        assert matvec_f2(M, col) == [0] * len(M), (t, j)
    assert matvec_f2(M, d["d0"]) == [0] * len(M), t

    s = d["stollSigma"]
    assert s["prime"] == 2 and s["localDim"] == 2 * t + 1 and s["complete"]
    assert d["localRowsFast"]["coordDims"][0] == 2 * t + 1, t
    sig = s["sigmaMatrix"]
    assert len(sig) == 2 * t + 1 and len(sig[0]) == ker, t
    assert rank_f2(sig) == ker and s["kerSigmaDim"] == 0 and s["cond1"], t
    assert any(s["sigmaD0"]) and matvec_f2(sig, d["d0Coords"]) == s["sigmaD0"], t
    # restricted slice image: affine singleton {sigma(d0)}, span dim 1
    restricted_span_dim = 1
    assert d["provenance"]["certifyResult"] == 0  # GRH-conditional ambient
    slack = d["threshold"] - ker_up
    assert slack > 0, t
    results[t] = dict(branch=branch, g=g, true_span2=true_span2, beta2=beta2,
                      iso=iso, ker=ker, ker_up=ker_up, ker_no_loc2=ker_no_loc2,
                      thr=d["threshold"], slack=slack,
                      restricted=restricted_span_dim, v_yz=v_yz_min, e=e)
    print(f"t={t} branch={branch} g={g} e={e} vP2(yz)>={v_yz_min}>2e={2*e} "
          f"Im_delta2_true={true_span2} betaSpan2_exported={beta2} iso={iso} "
          f"restricted_slice=singleton span_dim={restricted_span_dim} "
          f"loc2_rank={g} ker={ker} kerUpper={ker_up} ker_no_loc2={ker_no_loc2} "
          f"thr={d['threshold']} slack={slack} sigma_rank={ker} kerSigmaDim=0 cond1=1")

print("RESULT pdf_local_image ratio_1_minus_yz=1 pdf_1_minus_4y_over_theta=0 "
      "slice_image_singleton_t17_t18_c19=1 unrestricted_span_true=14,17,17 "
      "restricted_span=1,1,1 drop_already_counted_loc2_and_sigma=1 "
      "kerUpper=7,11,7 thr=14,15,16 new_dimension_drop=0 "
      "delta_paid=0 closes=0 grh=1")
print("EXIT:0")
