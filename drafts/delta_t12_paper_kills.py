#!/usr/bin/env python3
"""Paper kills for delta_class <= 2 at t12 (Branch A, R1.H2.R1.H1).

Scope: arithmetic evaluation only. No CAS, no Lean, no slot authorised.
Every route below is killed ON PAPER at t12 parameters, with the exact
reopen condition named. This pays delta_paid=0: t12 stays GRH-conditional,
cond2=1 Stage-1 not true-Ann, rank-bound and sigma ceilings unchanged.

Pinned inputs (repo artefacts, quoted whole):
  t12 Selmer v3: kerDim=7 kerDimUpper=7 threshold=9 slack B=2 cond1=1
    isoUsed=0 clgp=[1,[],[]] fu=11 certifyMode=0 (GRH-conditional)
  field: deg 23, signature (1,11), index 2048,
    d_K = -2859857208793113001143831148670056952575819776
    S_fin = [2,3,131,1093,1677323,30156950740058633]
  delta_unit^hi = 0 (Legendre sweep EXIT:0, rank=12, slack=2)
  Slot V t12 landed s=0 identification (rankV=27 kerVdim=12), pays nothing
  full bnfcertify EXIT:124 @900s; certify cliff success log10|d_K|<=25.9,
    expiry >=30.7 (t9 diag cap600: 77.87% Phase 1, rate 61886/s)
Target: delta_class <= B = 2 (WEAK, rank-bound only; sigma needs delta=0).
Computed clgp trivial, so delta_class = dim Cl_S(K)[2]_true here.
"""
import math

# ---- pinned inputs -------------------------------------------------------
T, DEG, R1, R2 = 12, 23, 1, 11
KER_UPPER, THRESHOLD = 7, 9
B = THRESHOLD - KER_UPPER
DISC = 2859857208793113001143831148670056952575819776  # |d_K|
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
CLIFF_OK, CLIFF_EXPIRED = 25.9, 30.7      # log10|d_K| certify cliff
T9_LOGD, T9_PHASE1_P, T9_RATE = 30.64, 47685028, 61886

def d_gs(t):
    """Max d with d^2 < 4(d+t): GS bound, CONDITIONAL on 2-tower finiteness."""
    d = 0
    while (d + 1) ** 2 < 4 * (d + 1 + t):
        d += 1
    return d

def c_alone(t, b):
    """Smallest relation shave c with (b+1)^2 >= 4(b+1+t-c): excludes d=b+1."""
    d = b + 1
    return max(0, d + t - (d * d) // 4)

def main():
    logd = math.log10(DISC)
    root_disc = DISC ** (1.0 / DEG)
    assert DEG == 2 * T - 1 and R1 + 2 * R2 == DEG and B == 2
    assert abs(logd - 45.46) < 0.01 and abs(root_disc - 94.70) < 0.01
    for p in S_FIN:  # every S prime ramified/model-bad divisor of d_K
        assert DISC % p == 0, p
    print(f"t12: deg={DEG} sig=({R1},{R2}) B={B} log10|d_K|={logd:.2f} "
          f"root_disc={root_disc:.2f} clgp=trivial delta_unit=0")
    print("target delta_class<=2 (rank-bound only); exclude dim Cl_S[2]>=3")
    print()

    kills = []

    # 1. Longer / quotient bnfcertify: past cliff, no measured rate at t12.
    gap = logd - CLIFF_EXPIRED
    # Sensitivity ONLY (unmeasured term named): scale t9 Phase-1 bound by
    # (log|d|)^2 ratio; t12 Phase 1/2 costs are both unmeasured.
    sens_p = T9_PHASE1_P * (logd / T9_LOGD) ** 2
    sens_s = sens_p / T9_RATE
    kills.append(("certify_longer_or_quotient",
        f"log10|d_K|={logd:.2f} is {gap:.1f} orders past expiry cliff "
        f"{CLIFF_EXPIRED}; full EXIT:124@900 already; sensitivity-scaled "
        f"Phase-1 alone ~{sens_s:.0f}s at t9 rate (Phase 2 unpriced, "
        f"scaling unmeasured) -- no cap-feasible case on spec",
        "t9 cap1800 success + Phase-2 measurement + Jason cap decision "
        "naming t12 cap; quotient needs its own diag pricing first"))

    # 2. Minkowski generation enumeration.
    log_m = (math.log10(math.factorial(DEG) / DEG ** DEG)
             + R2 * math.log10(4 / math.pi) + 0.5 * logd)
    m_k = 10 ** log_m
    pi_scale = m_k / math.log(m_k)  # scale of rational primes <= M_K
    kills.append(("minkowski_generation",
        f"M_K=(n!/n^n)(4/pi)^r2 sqrt|d_K|, log10 M_K={log_m:.2f} "
        f"(M_K~{m_k:.1e}); factor base scale pi(M_K)~{pi_scale:.1e} "
        f"rational primes before prime-ideal splitting in deg {DEG} -- "
        f"enumeration/relation search infeasible",
        "none: generation theorem with feasible explicit bound, cited"))

    # 3. Bach generation: circular.
    bach = 12 * math.log(DISC) ** 2
    kills.append(("bach_generation",
        f"12(log|d_K|)^2={bach:.3g} is GRH-conditional generation -- "
        f"exactly what bnfinit assumes; invoking it to remove GRH is "
        f"circular. Unconditional verification to that bound IS "
        f"bnfcertify Phase 1 (kill 1)",
        "none as stated; unconditional check = certify route"))

    # 4. Relation saturation via analytic index bound.
    kills.append(("relation_saturation_analytic",
        "needs saturation index [R_true:R] odd, via index<2 from "
        "unconditional h_K*R_K upper bound (Louboutin/Odlyzko type); "
        f"at root_disc={root_disc:.1f}, deg={DEG} such bounds are orders "
        "too weak (killed standalone before); no cited evaluation at "
        "this field shows index<2",
        "cited explicit bound evaluated at t12 showing index<2, "
        "paper first, no slot"))

    # 5. Odlyzko / unramified 2-extension degree bound (Route 3c at t12).
    kills.append(("odlyzko_tower_degree",
        "excluding dim Cl_S[2]>=3 needs: no unramified (outside S) "
        f"elementary abelian 2-extension of degree 8 at root_disc="
        f"{root_disc:.1f} preserved, sig ratio r1/n=1/{DEG}; explicit "
        "Odlyzko/Martinet lower-bound thresholds sit far below 94.7, "
        "so degree-8 (indeed far larger) extensions are not excluded "
        "-- bound points the wrong way at this root discriminant",
        "cited explicit threshold >94.70 at this signature (none known); "
        "GRH-conditional Odlyzko is circular, never progress"))

    # 6. Golod-Shafarevich shaving: arithmetic.
    dgs, shave, c = d_gs(T), d_gs(T) - B, c_alone(T, B)
    assert (dgs, shave, c) == (9, 7, 13), (dgs, shave, c)
    kills.append(("gs_shaving",
        f"d_GS={dgs} (conditional on unproved 2-tower finiteness; root "
        f"disc {root_disc:.1f} is infinite-tower territory), shave "
        f"s+c needed={shave}; Route A s=0 proved (reciprocity), Slot V "
        f"s=0 landed, c_alone={c} with no known mechanism (c=1 pays "
        "nowhere, c>=2 literature pays only C13); immunity iff "
        "delta_class=0; R1/R5 killed",
        "new shave mechanism with cited theorem; nfhilbert at P2 banned "
        "e>=13 regardless"))

    # 7. Genus theory: wrong direction.
    kills.append(("genus_theory",
        f"ramified primes in S_fin={S_FIN} give genus characters = a "
        "quotient of dual Cl_K[2]: structure/lower-bound information, "
        "cannot upper-bound dim Cl_S[2] or exclude non-genus classes",
        "none as upper-bound route; consistency check only"))

    # 8. Frobenius spanning / character enumeration.
    kills.append(("frobenius_spanning_and_enumeration",
        "spanning Cl_S/2Cl_S by small-norm prime ideals IS the "
        "generation term (kill 2/3); unconditional effective Chebotarev "
        "norm caps are astronomical, GRH caps circular. Enumerating "
        "unramified quadratics lower-bounds dim Cl[2], never upper; "
        "saturation of enumeration is delta_class itself",
        "cited feasible unconditional Chebotarev bound at deg 23"))

    # 9. Subfield / norm descent.
    kills.append(("subfield_norm_descent",
        f"stem field deg {DEG} (prime) has no nontrivial subfields "
        "regardless of Galois group; no norm trick exists. Galois-group "
        "computation justified only by a cited mechanism needing it",
        "none: degree is prime"))

    # 10. Already-landed artefacts that pay nothing (anti-requote guard).
    kills.append(("slotv_and_t12_probe_requote",
        "Slot V s=0 = S-unit identification, pays 0 toward delta_class; "
        "t12 probe (gram-diag assert repaired: Hilbert Gram symmetric, "
        "diag=(a,-1) nonzero) has s_needed=7 pays=0 by its own header "
        "-- neither may be quoted as delta progress",
        "probe only as v=2 row defect check, labelled as such"))

    for i, (name, why, reopen) in enumerate(kills, 1):
        print(f"KILL {i} {name}: {why}.")
        print(f"  reopen: {reopen}.")
    print()
    print("Verdict: t12 has NO live delta_class route on paper. Live "
          "options are exactly: (a) Jason cap decision after t9 certify "
          "pricing lands, (b) genuinely new method cited, (c) R6 "
          "GRH-conditional labelled leaf at delta-exhaustion/pre-R3 "
          "(deferred default). Do not staff t12 delta slots meanwhile; "
          "B=2 tightness does not create a route.")
    print(f"RESULT delta_t12_paper_kills t=12 B={B} log10dK={logd:.2f} "
          f"root_disc={root_disc:.2f} log10M_K={log_m:.2f} bach={bach:.0f} "
          f"d_GS_cond={dgs} shave_needed={shave} c_alone={c} "
          f"kills={len(kills)} live_routes=0 delta_paid=0 authorised=0 "
          f"grh_label=retained")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())

# Friction footer:
# - Trouble: design sheet quoted log10 M_K(t12)~15.7; exact formula gives
#   14.97. Rule: paper-kill numbers recomputed in-script from pinned disc,
#   never copied from sheets; discrepancy noted, verdict unchanged (still
#   infeasible by ~13 orders over any feasible factor base).
# - Trouble: B=2 tightness tempts staffing t12 delta slots with no route.
#   Rule: kill list is binding until a reopen condition is cited in the
#   brief; measure next t12 artefact by gate log / cited reopen, target
#   0 new t12 delta sheets.
# - Measure: RESULT line above; delta_paid=0 until certify/new-method/R6.
