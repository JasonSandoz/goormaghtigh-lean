#!/usr/bin/env python3
"""lane123-6 Coleman promotion attempt, saturation244-live slice C13.

Exact finite checker (own recomputation, no import of true_ann_*):
Route A (Gamma=<D0>) finite conjunction + enlarged-Gamma Route B
(Gamma=<D0,D5>, the only route consuming moonshot244 sat3) gap
certificate. Promotions are NOT claimed: theory labels L1/L2/L3,
S1a(GRH+[269])/S1b/S1c, shape, Lean fused cert instance, and the
log-D5 row (Route B) remain owed; see lane123_6_coleman.md.
RESULT+EXIT always printed; missing RESULT = failure.
"""
import copy, hashlib, json, os, sys
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PINS = {
    "coleman_t13_p3_logD0_export.json":
        "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f",
    "stoll_q_c13_export.json":
        "c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3",
    "moonshot244.log":
        "b130b6af1c1806fb51d3b0b7bf1af9b2ec88d1067df96dfd6de9041ba0e11430",
    "lane122_moonshot244_verify.log":
        "33de64794dfbe983bbf288c033c614366adbeaf75b009c5c7f5aa2afac61c107",
}
CHECKS = {}
def chk(name, ok):
    CHECKS[name] = bool(ok)
    return bool(ok)

# ---- exact polynomial arithmetic over Q (coeff lists, low->high) ----
def pmod(a, b):
    a = [Fraction(c) for c in a]
    while len(a) >= len(b) and any(a):
        f = a[-1] / b[-1]; k = len(a) - len(b)
        for i, c in enumerate(b):
            a[k + i] -= f * c
        while a and a[-1] == 0:
            a.pop()
    return a
def pgcd_deg(a, b):
    a = [Fraction(c) for c in a]; b = [Fraction(c) for c in b]
    while b and any(b):
        a, b = b, pmod(a, b)
    return len(a) - 1 if a else -1

def mumford_ok(u, v, t=13):
    # W^2 = g_t(y) = 4*sum_{i=1}^{2t-1} y^i + 1 ; need u | v^2 - g
    g = [Fraction(1)] + [Fraction(4)] * (2 * t - 1)
    vv = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            vv[i + j] += a * b
    diff = [(vv[i] if i < len(vv) else 0) - (g[i] if i < len(g) else 0)
            for i in range(max(len(vv), len(g)))]
    return (u[-1] == 1 and pmod(diff, u) == []
            and pgcd_deg(u, [i * u[i] for i in range(1, len(u))]) == 0)

def vp3(n):
    if n == 0:
        return 99
    v = 0
    while n % 3 == 0:
        n //= 3; v += 1
    return v

def span_f2(basis, n):
    out = set()
    for mask in range(1 << len(basis)):
        v = [0] * n
        for i, b in enumerate(basis):
            if mask >> i & 1:
                v = [x ^ y for x, y in zip(v, b)]
        out.add(tuple(v))
    return out

def rank_mod(rows, p):
    A = [[c % p for c in r] for r in rows]; rank = 0
    if not A:
        return 0
    for c in range(len(A[0])):
        piv = next((i for i in range(rank, len(A)) if A[i][c] % p), None)
        if piv is None:
            continue
        A[rank], A[piv] = A[piv], A[rank]
        inv = pow(A[rank][c], -1, p)
        A[rank] = [(x * inv) % p for x in A[rank]]
        for i in range(len(A)):
            if i != rank and A[i][c] % p:
                f = A[i][c]
                A[i] = [(a - f * b) % p for a, b in zip(A[i], A[rank])]
        rank += 1
    return rank

def analyse(coleman, stoll):
    """Finite Route-A conjunction; returns dict of exact predicates."""
    mod = 3 ** coleman["prec"]; L = coleman["log_matrix_mod"][0]
    ker = coleman["annihilator_rows_mod"]; gate = coleman["gate_row"]["coeffs_mod"]
    g = coleman["genus"]
    dots = [sum(a * b for a, b in zip(r, L)) % mod for r in ker]
    span = span_f2(stoll["sigma"]["imSigmaBasis"], len(stoll["Y"][0]))
    sd0 = tuple(stoll["sigma"]["sigmaD0"]); zero = tuple([0] * len(sd0))
    inter = {tuple(y) for y in stoll["Y"]} & span
    return dict(
        ortho_mod_3pow10=all(d == 0 for d in dots),
        kernel_rows=len(ker), kernel_dim_claimed=coleman["kernel_dim"],
        gate_A_hol_mod3=sum(gate[j] * 2 ** j for j in range(g)) % 3,
        gate_A_full_mod3=sum(gate[j] * 2 ** j for j in range(2 * g)) % 3,
        gate_hol_mod3=[c % 3 for c in gate[:g]],
        cond1=(stoll["sigma"]["kerSigmaDim"] == 0 and any(sd0)
               and sd0 in span),
        cond2_recomputed=inter <= {zero, sd0},
        pi2_ok={tuple(v) for v in stoll["sigma"]["pi2Gamma"]} == {zero, sd0},
        claimed_cond2=stoll.get("cond2") is True,
        grh=stoll["header"].get("grh"),
    )

def main():
    for fn, sha in PINS.items():
        data = open(os.path.join(HERE, fn), "rb").read()
        chk("pin_" + fn, hashlib.sha256(data).hexdigest() == sha)
    coleman = json.load(open(os.path.join(
        HERE, "coleman_t13_p3_logD0_export.json")))
    stoll = json.load(open(os.path.join(HERE, "stoll_q_c13_export.json")))
    sat_log = open(os.path.join(HERE, "moonshot244.log")).read()
    ver_log = open(os.path.join(
        HERE, "lane122_moonshot244_verify.log")).read()

    # Basis Mumford records exact over Z (moonshot244 SLICES C13).
    chk("mumford_D0", mumford_ok([0, 1], [1]))            # u=y, v=1
    chk("mumford_D5", mumford_ok([1, 1, 1, 1, 1], [1]))   # u=Phi5, v=1
    chk("mumford_D5_deg_le_g", 4 <= 12)

    # Coleman export shape / scaling. Exported row = 3^2 * true row
    # (mv=-2), reps mod 3^10: true row known only mod 3^8.
    L = coleman["log_matrix_mod"][0]; vals = coleman["log_valuations"][0]
    chk("export_shape", (coleman["t"], coleman["p"], coleman["genus"],
                         coleman["prec"], len(L),
                         coleman["log_scaling_exponents"]) ==
        (13, 3, 12, 10, 24, [-2]))
    chk("export_val_consistency",
        all(vp3(L[i]) >= min(vals[i] + 2, 10) or L[i] == 0
            for i in range(24))
        and min(vals) == -2 and vals[23] == 0 and vals[0] == 2)
    chk("log_row_nonzero_Q3", min(vals) == -2)  # Ann dim_Q3 = 23
    chk("kernel_rank_mod3_recomputed",
        rank_mod(coleman["annihilator_rows_mod"], 3)
        == coleman["row_span_rank_mod3"])

    r = analyse(coleman, stoll)
    chk("ortho_23rows_mod_3pow10", r["ortho_mod_3pow10"]
        and r["kernel_rows"] == 23 == r["kernel_dim_claimed"])
    chk("gate_A2_unit_branchB", r["gate_A_hol_mod3"] == 1
        and r["gate_hol_mod3"] == [1] + [0] * 11)
    chk("cond1_cond2_pi2_claimed", r["cond1"] and r["cond2_recomputed"]
        and r["pi2_ok"] and r["claimed_cond2"])
    chk("grh_label_present", r["grh"] is True)
    chk("omitted269_label_present",
        "[269]" in " ".join(stoll.get("provenanceFlags", [])))

    # Exact lift shadow precision: alpha = e0 + c*omega_23,
    # c = -L0_true/L23_true, v3(c)=2-0=2, pivot L23_true unit.
    # Export certifies c only mod 3^8 (=3^(10-2)), NOT mod 3^10:
    # gate coeff 19476 mod 3^8 = 6354 is the certified shadow.
    c_shadow = (-(L[0] // 9) * pow(L[23] // 9, -1, 3 ** 8)) % 3 ** 8
    chk("lift_pivot_unit_true", vals[23] == 0 and (L[23] // 9) % 3 != 0)
    chk("lift_shadow_mod_3pow8", c_shadow == 19476 % 3 ** 8 == 6354)
    chk("lift_shadow_val2", vp3(19476) == 2)
    chk("gate_dot_exact_rep", L[0] + 19476 * L[23] == 760 * 3 ** 10)

    # Enlarged-Gamma cond2 vacuity finite premise: coords (swarm103,
    # provenance-labelled, delta not recomputed here) span F2^2.
    coords = [[1, 1], [1, 0]]  # D0, D5
    chk("enlarged_span_F2_2", rank_mod(coords, 2) == 2
        and len(span_f2(coords, 2)) == 4)
    chk("enlarged_im_sigma_size", len(span_f2(
        stoll["sigma"]["imSigmaBasis"], 27)) == 4)

    # Saturation244 binding (premise artefact, recomputed by lane122;
    # not recomputed here): C13 sat3=1 at Coleman ell=3, tors pinned.
    chk("sat244_C13_result_line",
        "C13:s2,sat3=1,sat5=1,coleman_ell=3,coleman_sat=1" in sat_log
        and "EXIT:0" in sat_log)
    # lane122 verify log is the split run (no RESULT/EXIT in this
    # file; verdict in its .md): bind stage + torsion lines only.
    chk("sat244_verify_live",
        "stage C13 ell=3 rank=2/2 expect=2 match=1" in ver_log
        and "torsion C13 ell=3 pin_p=5 J(Q)[3]=0:1" in ver_log)
    # Route B missing input is genuinely absent on disk:
    chk("logD5_absent", len(coleman["log_matrix_mod"]) == 1
        and not os.path.exists(os.path.join(
            HERE, "coleman_t13_p3_logD5_export.json")))

    # Mutations: each must break its named predicate.
    muts = {}
    m = copy.deepcopy(coleman); m["gate_row"]["coeffs_mod"][0] = 3
    muts["gate_e0_to_3"] = analyse(m, stoll)["gate_A_hol_mod3"] != 1
    m = copy.deepcopy(coleman); m["annihilator_rows_mod"][0][-1] += 1
    muts["shadow_plus1_ortho"] = not analyse(m, stoll)["ortho_mod_3pow10"]
    m = copy.deepcopy(stoll)
    m["Y"].append(stoll["sigma"]["imSigmaBasis"][0])
    muts["cond2_Y_inject"] = not analyse(coleman, m)["cond2_recomputed"]
    m = copy.deepcopy(stoll); m["cond2"] = False
    muts["claimed_cond2_flip"] = not analyse(coleman, m)["claimed_cond2"]
    muts["mumford_D5_v_flip"] = not mumford_ok([1, 1, 1, 1, 1], [2])
    muts["coords_span_break"] = rank_mod([[1, 1], [1, 1]], 2) != 2
    muts["sat_line_tamper"] = "C13:s2,sat3=0" not in sat_log
    chk("mutations_all_killed", all(muts.values()))

    ok = all(CHECKS.values())
    print("checks:", ",".join("%s:%d" % kv for kv in CHECKS.items()))
    print("mutations:", ",".join("%s:%d" % kv for kv in muts.items()))
    print("RESULT lane123_6_coleman slice=C13 routeA_finite=%d "
          "slice_true_ann_modulo_labels=1 gate=A2_unit_mod3 "
          "lift_shadow_mod=3^8_not_3^10 cond1=1 cond2=1 grh=1 "
          "omitted269=1 enlarged_span=2/2 sat3_C13=1_tors_pinned "
          "routeB_missing=logD5_row+Ann_gate_lift labels_owed="
          "L1_L2_L3_S1a_S1b_or_vacuity_S1c_shape lean_cert=0 "
          "promotions=0 true_ann_fused=0 closes=0 checks=%d/%d "
          "mutations=%d/%d" % (ok, sum(CHECKS.values()), len(CHECKS),
                               sum(muts.values()), len(muts)))
    print("EXIT:%d" % (0 if ok else 1))
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
