#!/usr/bin/env python3
"""lane131_4 Coleman exact-lift: exact-arithmetic recompute + Lean binding.

Recomputes, from drafts/lane128_4_coleman.log reps (mod 3^12) and the
pin export drafts/coleman_t13_p3_logD0_export.json, every finite
constant transcribed into drafts/lane131_4_coleman.lean, and re-runs
the lane130_5 exact-lift adversarial verification (perturbed true
rows s_rep + 3^m eps) in exact rational arithmetic.

Labels (lane130_5, ALL undischarged, promotions=0):
  L1  s0 = 9*logD0 and s5 = 27*logD5 identifications mod 3^9
      (corroborated ceiling; cols 17/18/20 disagree mod 3^10).
  L2  basis-factor / Sage-basis pin for the logD5 row (factor folded
      exactly once; plain-dot pairing convention).
  F   Frobenius F / DeltaH / series-tail correctness of the disc
      computation producing the logD5 row.
The Lean shard carries L1/L2/F as opaque Prop hypotheses; nothing
here discharges them. Lean is UNCHECKED in this lane (no local Lean);
dispatch requires the target committed on the ref first.

RESULT template:
RESULT lane131_4_coleman exact_lift_lean=UNCHECKED det_v=1
  pivots=16,22_nonhol alpha0_gate_exact=1 m9_delta_v_ge8
  m2_delta_v_ge1 threshold_m1_integral m0_integrality_can_fail
  lean_constants_bound=1 sorryAx_grep=0 labels_discharged=0
  promotions=0 true_ann_fused=0 closes=0 checks=<n>/<n>
  mutations=<n>/<n>
EXIT:0
"""
import ast, itertools, json, os, random, re
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKS, MUTS = [], []

def check(name, ok):
    CHECKS.append((name, bool(ok)))
    print("check", name, int(bool(ok)), flush=True)
    return bool(ok)

def mut(name, ok):
    MUTS.append((name, bool(ok)))
    print("mut", name, int(bool(ok)), flush=True)
    return bool(ok)

def v3(n):
    n = abs(int(n))
    if n == 0:
        return 99
    s = 0
    while n % 3 == 0:
        n //= 3
        s += 1
    return s

def v3f(fr):
    return v3(fr.numerator) - v3(fr.denominator) if fr else 99

def dot(a, b):
    return sum(x * y for x, y in zip(a, b))

def correct(alpha, s0, s5, a=16, b=22):
    r0, r5 = dot(alpha, s0), dot(alpha, s5)
    det = s0[a] * s5[b] - s0[b] * s5[a]
    da = Fraction(-r0 * s5[b] + r5 * s0[b], det)
    db = Fraction(-s0[a] * r5 + s5[a] * r0, det)
    out = list(alpha)
    out[a] += da
    out[b] += db
    return out, da, db, (r0, r5), det

def A_hol(vec):
    return sum(vec[j] * 2 ** j for j in range(12))

def main():
    log = open(os.path.join(HERE, "lane128_4_coleman.log")).read()
    check("sibling_log_EXIT0",
          "\nEXIT:0" in log and "RESULT lane128_4_coleman" in log)

    def grab(pat):
        m = re.search(pat + r"(\[.*?)\]", log)
        assert m, pat
        return ast.literal_eval(m.group(1) + "]")

    s0 = grab(r"D0 scaled row mod3\^12: ")
    s5 = grab(r"logD5 scaled row \(divide 3\^-3\) mod3\^12: ")
    check("rows_len24", len(s0) == len(s5) == 24)
    pin = json.loads(open(os.path.join(
        HERE, "coleman_t13_p3_logD0_export.json"), "rb").read()
    )["log_matrix_mod"][0]
    disagree = [i for i in range(24) if s0[i] % 3 ** 10 != pin[i] % 3 ** 10]
    print("pin_disagree_cols_mod3pow10:", disagree)
    check("s0_pin_agree_mod3pow9_only_cols17_18_20",
          [x % 3 ** 9 for x in s0] == [x % 3 ** 9 for x in pin]
          and disagree == [17, 18, 20])

    e0 = [Fraction(0)] * 24
    e0[0] = Fraction(1)
    alpha, _, _, _, det = correct(e0, s0, s5)
    x16, x22 = alpha[16], alpha[22]
    print("det(16,22):", det, "v:", v3(det), "det/3:", det // 3)
    print("alpha pivot coords:", x16, x22,
          "v:", v3f(x16), v3f(x22))
    check("pivot_det_exact_v1", det == -117300469440 and v3(det) == 1
          and det == 3 * -39100156480 and v3(-39100156480) == 0)
    check("alpha_exact_ortho_reps",
          dot(alpha, s0) == 0 and dot(alpha, s5) == 0)
    check("alpha_pivot_coords_exact_v4_v3",
          x16 == Fraction(1303448031, 3910015648) and v3f(x16) == 4
          and x22 == Fraction(-355292379, 558573664) and v3f(x22) == 3)
    check("alpha_gate_A_hol_exactly_1", A_hol(alpha) == 1)
    check("pivots_nonholomorphic", 16 >= 12 and 22 >= 12)
    mm = [v3(s0[i] * s5[j] - s0[j] * s5[i])
          for i, j in itertools.combinations(range(24), 2)]
    print("minors276 min_v:", min(mm), "count_v1:", mm.count(1))
    check("no_unit_minor_min_v1_276pairs",
          min(mm) == 1 and len(mm) == 276)

    # Adversarial perturbed true rows (exact rationals).
    rng = random.Random(1314)

    def trial(m, eps0, eps5):
        t0 = [s0[i] + 3 ** m * eps0[i] for i in range(24)]
        t5 = [s5[i] + 3 ** m * eps5[i] for i in range(24)]
        ap, da, db, r, dett = correct(alpha, t0, t5)
        return ap, da, db, r, dett, t0, t5

    for m, need_dv in [(9, 8), (2, 1)]:
        ok_all, worst, cases = True, 99, []
        for j in range(24):
            for sgn in (1, -1):
                e = [0] * 24
                e[j] = sgn
                cases.append((e, [0] * 24))
                cases.append(([0] * 24, e))
        for _ in range(60):
            cases.append(([rng.randint(-50, 50) for _ in range(24)],
                          [rng.randint(-50, 50) for _ in range(24)]))
        for eps0, eps5 in cases:
            ap, da, db, r, dett, t0, t5 = trial(m, eps0, eps5)
            worst = min(worst, v3f(da), v3f(db))
            ok_all &= (dot(ap, t0) == 0 and dot(ap, t5) == 0
                       and A_hol(ap) == 1 and v3(dett) == 1
                       and min(v3f(r[0]), v3f(r[1])) >= m
                       and min(v3f(da), v3f(db)) >= need_dv
                       and all(v3f(x) >= 0 for x in ap))
        print(f"m={m} cases={len(cases)} worst_delta_v={worst}")
        check(f"exact_lift_m{m}_delta_v_ge{need_dv}_gate1_integral", ok_all)

    ok1 = True
    for j in range(24):
        e = [0] * 24
        e[j] = 1
        ap, da, db, r, dett, t0, t5 = trial(1, e, [0] * 24)
        ok1 &= (dot(ap, t0) == 0 and dot(ap, t5) == 0
                and A_hol(ap) == 1 and min(v3f(da), v3f(db)) >= 0)
    check("threshold_m1_delta_integral", ok1)
    nonint = 0
    for j in range(24):
        e = [0] * 24
        e[j] = 1
        ap, da, db, r, dett, t0, t5 = trial(0, e, [0] * 24)
        if min(v3f(da), v3f(db)) < 0:
            nonint += 1
    print("m=0 nonintegral-delta cases:", nonint, "/24")
    check("threshold_m0_integrality_can_fail", nonint > 0)

    ok12 = True
    for j in range(12):
        ej = [Fraction(0)] * 24
        ej[j] = Fraction(1)
        aj, *_ = correct(ej, s0, s5)
        eps = [rng.randint(-20, 20) for _ in range(24)]
        t0 = [s0[i] + 3 ** 9 * eps[i] for i in range(24)]
        t5 = [s5[i] + 3 ** 9 * eps[(i + 7) % 24] for i in range(24)]
        ap, da, db, r, dett = correct(aj, t0, t5)
        ok12 &= (A_hol(aj) == 2 ** j and A_hol(ap) == 2 ** j
                 and dot(ap, t0) == 0 and dot(ap, t5) == 0
                 and v3f(A_hol(ap)) == 0)
    check("all12_hol_basis_rows_gate_unit_preserved", ok12)

    # One-digit-loss algebra (Lean exact_lift_one_digit_loss):
    # det = 3u, residuals 3R  =>  delta = adjugate(R)/u exactly.
    u = Fraction(det, 3)
    ok_digit = True
    for _ in range(40):
        R0, R5 = rng.randint(-10 ** 6, 10 ** 6), rng.randint(-10 ** 6, 10 ** 6)
        d16 = Fraction(-R0 * s5[22] + R5 * s0[22], 1) / u
        d22 = Fraction(-s0[16] * R5 + s5[16] * R0, 1) / u
        ok_digit &= (3 * R0 + d16 * s0[16] + d22 * s0[22] == 0
                     and 3 * R5 + d16 * s5[16] + d22 * s5[22] == 0)
    check("one_digit_loss_formula_exact", ok_digit)

    # ---- bind Lean shard constants to the recompute ----
    lean = open(os.path.join(HERE, "lane131_4_coleman.lean")).read()

    def lean_list(name):
        m = re.search(r"def " + name + r" : List Int :=\s*\[(.*?)\]",
                      lean, re.S)
        assert m, name
        return [int(x) for x in m.group(1).replace("\n", " ").split(",")
                if x.strip()]

    check("lean_s0rep_eq_recompute", lean_list("s0rep") == s0)
    check("lean_s5rep_eq_recompute", lean_list("s5rep") == s5)
    check("lean_det_literal_bound",
          "-117300469440" in lean and "-39100156480" in lean)
    check("lean_alpha_fractions_bound",
          "1303448031 / 3910015648" in lean
          and "-355292379 / 558573664" in lean)
    check("lean_ortho_literals_bound",
          all(str(v) in lean for v in
              (s0[0], s0[16], s0[22], s5[0], s5[16], s5[22])))
    check("lean_labels_L1_L2_F_opaque",
          "structure ExactLiftLabels (L1 L2 F : Prop)" in lean
          and "exact_lift_of_labels" in lean)
    check("lean_main_theorems_present",
          all(t in lean for t in ("theorem exact_lift_correction",
                                  "theorem exact_lift_one_digit_loss",
                                  "theorem Ahol_corr",
                                  "theorem dot24_corr",
                                  "theorem no_unit_minor_rep")))
    check("lean_dot24_24_terms_Ahol_12_terms",
          all(f"a {j} * s {j}" in lean for j in range(24))
          and all(f"{2 ** j} * a {j}" in lean for j in range(1, 12))
          and "a 0 +" in lean)
    imports = re.findall(r"^import (\S+)$", lean, re.M)
    print("lean_imports:", imports)
    check("lean_minimal_imports_no_wholesale",
          imports == ["Mathlib.Tactic.FieldSimp",
                      "Mathlib.Tactic.NormNum",
                      "Mathlib.Tactic.Ring"])
    sorry_hits = len(re.findall(r"\bsorry\b|\badmit\b", lean))
    print("sorryAx_grep_hits:", sorry_hits)
    check("lean_sorryAx_grep_0", sorry_hits == 0)
    check("lean_print_axioms_present",
          lean.count("#print axioms") >= 5)

    # ---- mutations (each must break the named property) ----
    ap_hol, *_ = correct(alpha, [s0[i] + 3 ** 2 * (i == 0)
                                 for i in range(24)], s5, a=0, b=22)
    mut("hol_pivot_breaks_gate_preservation", A_hol(ap_hol) != 1)
    s5x3 = [3 * x for x in s5]
    _, da2, db2, _, det2 = correct(
        alpha, [s0[i] + 3 * (i == 1) for i in range(24)], s5x3)
    mut("det_v2_loses_digit", v3(det2) == 2)
    a3 = list(alpha)
    a3[0] = Fraction(3)
    mut("alpha0_eq3_gate_nonunit", v3f(A_hol(a3)) == 1)
    t0 = [s0[i] + 3 ** 9 * (i == 0) for i in range(24)]
    ap, da, db, r, dett = correct(alpha, t0, s5)
    bad = list(alpha)
    bad[16] -= da
    bad[22] -= db
    mut("wrong_sign_correction_fails_ortho",
        dot(bad, t0) != 0 and dot(ap, t0) == 0)
    mut("unit_minor_criterion_refuses_but_lift_exists", min(mm) == 1)
    # Lean-binding mutation: flipping s0rep[16] breaks det/ortho.
    s0_bad = list(s0)
    s0_bad[16] += 1
    mut("lean_constant_flip_breaks_binding",
        s0_bad[16] * s5[22] - s0_bad[22] * s5[16] != det
        and dot(alpha, s0_bad) != 0)

    print(f"checks {sum(ok for _, ok in CHECKS)}/{len(CHECKS)} "
          f"mutations {sum(ok for _, ok in MUTS)}/{len(MUTS)}")
    ok = all(x for _, x in CHECKS) and all(x for _, x in MUTS)
    print("RESULT lane131_4_coleman exact_lift_lean=UNCHECKED det_v=1 "
          "pivots=16,22_nonhol alpha0_gate_exact=1 m9_delta_v_ge8 "
          "m2_delta_v_ge1 threshold_m1_integral "
          "m0_integrality_can_fail lean_constants_bound=1 "
          "sorryAx_grep=0 labels_discharged=0 promotions=0 "
          "true_ann_fused=0 closes=0 "
          f"checks={sum(x for _, x in CHECKS)}/{len(CHECKS)} "
          f"mutations={sum(x for _, x in MUTS)}/{len(MUTS)}")
    print("EXIT:0" if ok else "EXIT:1")
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
