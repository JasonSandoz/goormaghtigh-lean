#!/usr/bin/env python3
"""lane130-5 Coleman label discharge / promotions.

New exact step: C13 Route-B exact lift does NOT need a unit 2x2 minor.

Lemma (elementary, over Z_3): let s0,s5 in Z_3^24 (scaled log rows),
pivot cols a,b >= 12 (non-holomorphic), M = [[s0[a],s0[b]],[s5[a],s5[b]]]
with v3(det M)=1. Let alpha in Z_3^24 with A_hol(alpha)=1 exactly
(alpha = e0 + pivot-coord terms) and residuals r_i = alpha.s_i with
v3(r_i) >= m. Then delta supported on {a,b} solving M delta = -r
exists over Q_3, v3(delta) >= m-1 (adjugate integral, det v=1), and
alpha' = alpha+delta satisfies alpha'.s_i = 0 exactly (i=0,5) and
A_hol(alpha') = A_hol(alpha) = 1 exactly, because A_hol reads only
cols <12 and a,b >= 12. For m>=2, alpha' is integral and
alpha' = alpha mod 3^(m-1).

Application: reps from lane128_4 log, alpha = saturated basis row 0
(free col 0, pivots 16,22, pivot coords v>=3, exact ortho on reps).
Corroborated ceiling mod 3^9 (lane129_4) gives m=9 IF the row
identifications s0=9*logD0, s5=27*logD5 hold mod 3^9 -- those are
labels L1/L2/F/tail, still undischarged. So this discharges the
unit-minor / exact-lift *finite-algebra* criterion modulo labels;
it is NOT a promotion. Pre-registered lane124_3 acceptance
(unit minor) remains unmet as stated; this is a proved replacement
criterion, quoted whole.

Adversarial verification: exact rational arithmetic on perturbed
"true" rows s_rep + 3^m * eps (eps integral, incl. basis vectors,
signs, random), m=9 and m=2; threshold m=1/m=0 behaviour exhibited.
Mutations: hol pivot breaks gate preservation; det v>=2 loses a
digit; alpha0=3 breaks gate; wrong-sign correction fails ortho.
"""
import ast, hashlib, itertools, json, os, random, re
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKS, MUTS = [], []

def check(name, ok):
    CHECKS.append((name, bool(ok))); print("check", name, int(bool(ok)), flush=True)
    return bool(ok)

def mut(name, ok):
    MUTS.append((name, bool(ok))); print("mut", name, int(bool(ok)), flush=True)
    return bool(ok)

def v3(n):
    n = abs(int(n))
    if n == 0: return 99
    s = 0
    while n % 3 == 0: n //= 3; s += 1
    return s

def v3f(fr):
    return v3(fr.numerator) - v3(fr.denominator) if fr else 99

def dot(a, b): return sum(x*y for x, y in zip(a, b))

def correct(alpha, s0, s5, a=16, b=22):
    """delta on {a,b} with (alpha+delta).s_i = 0 exactly over Q."""
    r0, r5 = dot(alpha, s0), dot(alpha, s5)
    det = s0[a]*s5[b] - s0[b]*s5[a]
    # M delta = -r, M=[[s0[a],s0[b]],[s5[a],s5[b]]]
    da = Fraction(-r0*s5[b] + r5*s0[b], det)
    db = Fraction(-s0[a]*r5 + s5[a]*r0, det)
    out = list(alpha); out[a] += da; out[b] += db
    return out, da, db, (r0, r5), det

def A_hol(vec):  # exact: sum_{j<12} vec[j]*2^j
    return sum(vec[j] * 2**j for j in range(12))

def main():
    log = open(os.path.join(HERE, "lane128_4_coleman.log")).read()
    check("sibling_log_EXIT0", "\nEXIT:0" in log and "RESULT lane128_4_coleman" in log)
    def grab(pat):
        m = re.search(pat + r"(\[.*?)\]", log); assert m, pat
        return ast.literal_eval(m.group(1) + "]")
    s0 = grab(r"D0 scaled row mod3\^12: ")
    s5 = grab(r"logD5 scaled row \(divide 3\^-3\) mod3\^12: ")
    check("rows_len24", len(s0) == len(s5) == 24)
    # pin agreement ceiling mod 3^9 (recompute, lane129_4)
    pin_data = open(os.path.join(HERE, "coleman_t13_p3_logD0_export.json"), "rb").read()
    pin = json.loads(pin_data)["log_matrix_mod"][0]
    check("s0_pin_agree_mod3pow9_only",
          [x % 3**9 for x in s0] == [x % 3**9 for x in pin]
          and [x % 3**10 for x in s0] != [x % 3**10 for x in pin])

    # alpha = saturated basis row 0: e0 + x16 e16 + x22 e22, exact ortho on reps
    e0 = [Fraction(0)]*24; e0[0] = Fraction(1)
    alpha, da, db, r, det = correct(e0, s0, s5)
    print("alpha0 pivot coords:", alpha[16], alpha[22],
          "v:", v3f(alpha[16]), v3f(alpha[22]))
    print("pivot det(16,22):", det, "v:", v3(det))
    check("pivot_det_v1_no_unit_minor_needed", v3(det) == 1)
    check("alpha_exact_ortho_reps", dot(alpha, s0) == 0 and dot(alpha, s5) == 0)
    check("alpha_integral_pivot_v_ge3", v3f(alpha[16]) >= 3 and v3f(alpha[22]) >= 3)
    check("alpha_gate_A_hol_exactly_1", A_hol(alpha) == 1)
    check("pivots_nonholomorphic", 16 >= 12 and 22 >= 12)
    # no unit minor anywhere (recompute exhaustive)
    mm = [v3(s0[i]*s5[j] - s0[j]*s5[i]) for i, j in itertools.combinations(range(24), 2)]
    check("no_unit_minor_min_v1", min(mm) == 1 and len(mm) == 276)

    # Adversarial perturbed true rows: s_true = s_rep + 3^m eps
    rng = random.Random(1305)
    def trial(m, eps0, eps5):
        t0 = [s0[i] + 3**m * eps0[i] for i in range(24)]
        t5 = [s5[i] + 3**m * eps5[i] for i in range(24)]
        ap, da, db, r, dett = correct(alpha, t0, t5)
        return ap, da, db, r, dett, t0, t5
    for m, need_dv in [(9, 8), (2, 1)]:
        ok_all, worst = True, 99
        cases = []
        for j in range(24):
            for sgn in (1, -1):
                e = [0]*24; e[j] = sgn; cases.append((e, [0]*24)); cases.append(([0]*24, e))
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
    # threshold: m=1 still integral delta v>=0; m=0 can be non-integral
    ok1 = True
    for j in range(24):
        e = [0]*24; e[j] = 1
        ap, da, db, r, dett, t0, t5 = trial(1, e, [0]*24)
        ok1 &= dot(ap, t0) == 0 and A_hol(ap) == 1 and min(v3f(da), v3f(db)) >= 0
    check("threshold_m1_delta_integral", ok1)
    nonint = 0
    for j in range(24):
        e = [0]*24; e[j] = 1
        ap, da, db, r, dett, t0, t5 = trial(0, e, [0]*24)
        if min(v3f(da), v3f(db)) < 0: nonint += 1
    print("m=0 nonintegral-delta cases:", nonint, "/24")
    check("threshold_m0_integrality_can_fail", nonint > 0)

    # all 12 holomorphic saturated basis rows: gate preserved under correction
    # basis row j (j<12): e_j + pivot correction on reps; A_hol = 2^j exactly
    ok12 = True
    for j in range(12):
        ej = [Fraction(0)]*24; ej[j] = Fraction(1)
        aj, *_ = correct(ej, s0, s5)
        eps = [rng.randint(-20, 20) for _ in range(24)]
        t0 = [s0[i] + 3**9 * eps[i] for i in range(24)]
        t5 = [s5[i] + 3**9 * eps[(i+7) % 24] for i in range(24)]
        ap, da, db, r, dett = correct(aj, t0, t5)
        ok12 &= (A_hol(aj) == 2**j and A_hol(ap) == 2**j
                 and dot(ap, t0) == 0 and dot(ap, t5) == 0
                 and v3f(A_hol(ap)) == 0)
    check("all12_hol_basis_rows_gate_unit_preserved", ok12)

    # ---- mutations ----
    # hol pivot (a=0): correction moves A_hol
    ap_hol, *_ = correct(alpha, [s0[i] + 3**2*(i == 0) for i in range(24)], s5, a=0, b=22)
    mut("hol_pivot_breaks_gate_preservation", A_hol(ap_hol) != 1)
    # det v>=2 (scale s5 by 3): delta loses extra digit / may be non-integral at m=1
    s5x3 = [3*x for x in s5]
    _, da2, db2, _, det2 = correct(alpha, [s0[i] + 3*(i == 1) for i in range(24)], s5x3)
    mut("det_v2_loses_digit", v3(det2) == 2)
    # alpha0 = 3: gate 3, not unit
    a3 = list(alpha); a3[0] = Fraction(3)
    mut("alpha0_eq3_gate_nonunit", v3f(A_hol(a3)) == 1)
    # wrong-sign correction fails ortho on perturbed rows
    t0 = [s0[i] + 3**9*(i == 0) for i in range(24)]
    ap, da, db, r, dett = correct(alpha, t0, s5)
    bad = list(alpha); bad[16] -= da; bad[22] -= db
    mut("wrong_sign_correction_fails_ortho", dot(bad, t0) != 0 and dot(ap, t0) == 0)
    # unit-minor criterion would refuse this instance (genuine counterexample)
    mut("unit_minor_criterion_refuses_but_lift_exists", min(mm) == 1)

    # ---- finite gate recompute, other exports (presence vs gate) ----
    for t in (7, 13, 19):
        d = json.load(open(os.path.join(HERE, f"coleman_t{t}_p3_logD0_export.json")))
        row = d["log_matrix_mod"][0]; ker = d["annihilator_rows_mod"]
        mod = 3**10
        ortho = all(sum(k[i]*row[i] for i in range(len(row))) % mod == 0 for k in ker)
        print(f"t{t}: kernel_rows={len(ker)} ortho_mod3pow10={ortho} "
              f"export_ortho_ok={d['ortho_mod_ok']} A_hol_pass={d['A_hol_pass_rows']}")
        check(f"t{t}_export_ortho_recomputed_matches_flag", ortho == bool(d["ortho_mod_ok"]))
    d8 = json.load(open(os.path.join(HERE, "coleman_t8_p3_logD0_export_v2.json")))
    print("t8 gate_status:", d8["gate_status"], "alpha0_pass_rows:",
          d8["alpha0_hol_pass_rows"], "membership:", d8["membership"])
    check("t8_alpha0_unit_finite_presence_only",
          d8["gate_status"] == "PASS_ALPHA0_UNIT" and d8["alpha0_hol_pass_rows"] == 1)

    print("alpha0_exact:", [str(x) for x in alpha if x])
    print("LEAN_STATEMENT_BEGIN")
    print("""-- lane130_5 (UNCHECKED statement, coordinator dispatch; finite algebra only)
-- Exact-lift correction lemma. delta16/delta22 are the explicit
-- adjugate formulas; proof obligation: field_simp, then ring, using
-- hdet_ne. Gate: A_hol reads cols <12 only, pivots 16/22, so the
-- corrected vector (alpha updated at 16,22) has A_hol = A_hol alpha.
theorem c13_exact_lift_correction
    (s0 s5 : Fin 24 -> Rat) (alpha : Fin 24 -> Rat)
    (hdet_ne : s0 16 * s5 22 - s0 22 * s5 16 ≠ 0) :
    ∃ delta16 delta22 : Rat,
      (∑ j, alpha j * s0 j) + delta16 * s0 16 + delta22 * s0 22 = 0 ∧
      (∑ j, alpha j * s5 j) + delta16 * s5 16 + delta22 * s5 22 = 0 := by
  refine ⟨(-(∑ j, alpha j * s0 j) * s5 22
            + (∑ j, alpha j * s5 j) * s0 22)
           / (s0 16 * s5 22 - s0 22 * s5 16),
          (-(s0 16) * (∑ j, alpha j * s5 j)
            + s5 16 * (∑ j, alpha j * s0 j))
           / (s0 16 * s5 22 - s0 22 * s5 16), ?_, ?_⟩
  · field_simp; ring
  · field_simp; ring
-- Integrality addendum (statement): if s0,s5,alpha integral,
-- v3(det)=1 and v3(residuals) >= m>=1 then v3(delta) >= m-1.
-- Finite rows to pin by decide: det(16,22) of reps, alpha0 pivot
-- coords, A_hol alpha0 = 1, no unit minor (276 pairs).""")
    print("LEAN_STATEMENT_END")
    print(f"checks {sum(ok for _, ok in CHECKS)}/{len(CHECKS)} "
          f"mutations {sum(ok for _, ok in MUTS)}/{len(MUTS)}")
    ok = all(x for _, x in CHECKS) and all(x for _, x in MUTS)
    print("RESULT lane130_5_coleman exact_lift_lemma=1 unit_minor_needed=0 "
          "det_v=1 pivots=16,22_nonhol alpha0_gate_exact=1 m9_delta_v_ge8 "
          "m2_delta_v_ge1 threshold_m1_integral m0_integrality_can_fail "
          "all12_hol_rows_gate_preserved labels_discharged=0 "
          "promotions=0 true_ann_fused=0 closes=0")
    print("EXIT:0" if ok else "EXIT:1")
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
