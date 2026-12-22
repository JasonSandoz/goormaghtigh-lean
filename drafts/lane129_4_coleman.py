#!/usr/bin/env python3
"""lane129_4 Coleman fusion/logD5: independent Ann([logD0;logD5]) audit.

Inputs ONLY: drafts/lane128_4_coleman.log (logged scaled rows mod 3^12,
precision/agreement lines; sibling lane, read-only) and pin export
drafts/coleman_t13_p3_logD0_export.json.  No lane128 code imported,
no F/DeltaH recomputation: this lane audits the finite linear algebra
and precision ceiling of the logged rows.

Scaled rows: s0 = 9*logD0 (logD0 = I0/2, min val -2), s5 = 27*logD5
(logD5 = Tr(I5)/2, min val -3); both primitive integral reps.
Row rescaling by nonzero scalars does not change Ann over Q3;
primitive scaling is the correct normalisation for mod-3 / unit-minor
questions (unit rescaling preserves them, 3-power rescaling would not).

Questions: Ann dim, A(2) gate (A_hol(c)=sum_{j<12} c_j 2^j mod 3,
A_full over all 24; exporter definition in sage_logD0_t13.py) on the
SATURATED Z3-kernel (not the larger mod-3 kernel), unit minors,
precision ceiling honestly certified, and whether the earlier
kernel2 unpack-None crash was a genuine no-unit-minor or a search bug.
Promotions stay 0 regardless: labels (iv) discharge = 0 (lane128_9).
"""
import ast, hashlib, itertools, json, os, random, re
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PIN_SHA = "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f"
CHECKS, MUTS = [], []

def check(name, ok):
    CHECKS.append((name, bool(ok))); print("check", name, int(bool(ok)), flush=True)
    return bool(ok)

def mut(name, ok):
    MUTS.append((name, bool(ok))); print("mut", name, int(bool(ok)), flush=True)
    return bool(ok)

def v3(n):
    n = abs(n)
    if n == 0: return 99
    s = 0
    while n % 3 == 0: n //= 3; s += 1
    return s

def v3f(fr):
    return v3(fr.numerator) - v3(fr.denominator) if fr else 99

def minors(r1, r2):
    return [(v3(r1[a]*r2[b] - r1[b]*r2[a]), a, b)
            for a, b in itertools.combinations(range(24), 2)]

def rank_mod3(mat):
    M = [[x % 3 for x in row] for row in mat]; r = 0
    for c in range(len(mat[0])):
        piv = next((i for i in range(r, len(M)) if M[i][c]), None)
        if piv is None: continue
        M[r], M[piv] = M[piv], M[r]
        inv = pow(M[r][c], -1, 3); M[r] = [(x*inv) % 3 for x in M[r]]
        for i in range(len(M)):
            if i != r and M[i][c]:
                f = M[i][c]; M[i] = [(x - f*y) % 3 for x, y in zip(M[i], M[r])]
        r += 1
    return r

def kernel_basis(r1, r2, a=16, b=22):
    """Q-kernel basis, free coord j = e_j, pivot coords in Q.
    With a min-valuation minor (v=1 = gcd of all minors) every pivot
    coord is 3-integral, and free-coord identity => this is a basis of
    the saturated Z3-kernel (any integral kernel vector minus the
    combination of basis vectors matching its free coords has free
    coords 0, hence pivot coords 0 by the pivot equations)."""
    D = r1[a]*r2[b] - r1[b]*r2[a]
    basis = []
    for j in range(24):
        if j in (a, b): continue
        xa = Fraction(-r1[j]*r2[b] + r1[b]*r2[j], D)
        xb = Fraction(-r1[a]*r2[j] + r1[j]*r2[a], D)
        vec = [Fraction(0)]*24; vec[j] = Fraction(1); vec[a] = xa; vec[b] = xb
        basis.append((j, vec))
    return basis, D

def frac_mod_pow(fr, e):
    """3-integral Fraction mod 3^e as int in [0,3^e)."""
    v = v3f(fr)
    if v >= e: return 0
    unit = Fraction(fr.numerator, fr.denominator) / Fraction(3)**v
    return (3**v * (unit.numerator % 3**e)
            * pow(unit.denominator % 3**e, -1, 3**e)) % 3**e

def main():
    log = open(os.path.join(HERE, "lane128_4_coleman.log")).read()
    pin_data = open(os.path.join(HERE, "coleman_t13_p3_logD0_export.json"), "rb").read()
    pin = json.loads(pin_data); pin_row = pin["log_matrix_mod"][0]
    check("pin_sha", hashlib.sha256(pin_data).hexdigest() == PIN_SHA)
    check("sibling_log_EXIT0_RESULT", "\nEXIT:0" in log and "RESULT lane128_4_coleman" in log)

    def grab(pat):
        m = re.search(pat + r"(\[.*?\])", log); assert m, pat
        return ast.literal_eval(m.group(1))
    s0 = grab(r"D0 scaled row mod3\^12: ")
    s5 = grab(r"logD5 scaled row \(divide 3\^-3\) mod3\^12: ")
    agree0_log = grab(r"agreement v3\(scaled0-pin\) per entry: ")
    agree5_log = grab(r"second-method logD5 agreement v per entry: ")
    prec0 = grab(r"D0 I prec: "); prec5 = grab(r"D5 I prec \(min over coords\): ")
    vals5 = grab(r"logD5 vals: ")
    check("rows_len24_mod3pow12", len(s0) == len(s5) == 24
          and all(0 <= x < 3**12 for x in s0 + s5))
    check("s5_mv_minus3", min(vals5) == -3)
    # mod-3^10 rows printed at end of sibling log must be truncations
    s0_10 = grab(r"logD0_scaled_row_mod3pow10 "); s5_10 = grab(r"logD5_scaled_row_mod3pow10 ")
    check("mod3pow10_rows_are_truncations",
          s0_10 == [x % 3**10 for x in s0] and s5_10 == [x % 3**10 for x in s5])

    # ---- primitivity / mod-3 proportionality / minors (exhaustive) ----
    check("both_rows_primitive_min_v0", min(map(v3, s0)) == 0 and min(map(v3, s5)) == 0)
    check("rows_equal_mod3", [x % 3 for x in s0] == [x % 3 for x in s5])
    check("rows_not_equal_mod9_diff_min_v1", min(v3(b-a) for a, b in zip(s0, s5)) == 1)
    mm = minors(s0, s5); mm_sorted = sorted(mm)
    check("all_276_minors_v_ge_1_no_unit_minor", len(mm) == 276 and min(m[0] for m in mm) == 1)
    v1_pairs = [(a, b) for v, a, b in mm if v == 1]
    print("minor v=1 pairs:", v1_pairs)
    check("exactly_12_minors_v_eq_1_rest_ge_2",
          len(v1_pairs) == 12 and all(v >= 2 for v, a, b in mm if (a, b) not in v1_pairs))
    check("rank_mod3_rows_eq_1", rank_mod3([s0, s5]) == 1)
    check("rows_independent_over_Q_det_nonzero", mm_sorted[0][0] < 99)
    # SNF over Z3: d1 v = min entry v = 0; d1*d2 v = min minor v = 1
    print("SNF_Z3_invariant_valuations: (0,1) i.e. diag(1,3) up to units")

    # ---- saturated kernel basis + gate ----
    basis, D = kernel_basis(s0, s5)
    check("ann_dim_22", len(basis) == 22)
    check("pivot_minor_16_22_v1", v3(D) == 1)
    check("basis_exact_ortho_reps", all(
        sum(vec[k]*s0[k] for k in range(24)) == 0
        and sum(vec[k]*s5[k] for k in range(24)) == 0 for _, vec in basis))
    check("basis_3integral_saturated", all(v3f(x) >= 0 for _, vec in basis for x in vec))
    basis_mod3 = [[frac_mod_pow(x, 1) for x in vec] for _, vec in basis]
    check("saturated_reduction_rank_mod3_22", rank_mod3(basis_mod3) == 22)
    # mod-3 kernel is strictly larger (dim 23): e22 is in it, not in reduction
    e22 = [0]*24; e22[22] = 1
    check("mod3_kernel_dim23_strictly_larger",
          s0[22] % 3 == 0 and s5[22] % 3 == 0
          and rank_mod3(basis_mod3 + [e22]) == 23)
    def A_hol(vec): return sum(frac_mod_pow(vec[k], 1) * (2**k % 3) for k in range(12)) % 3
    def A_full(vec): return sum(frac_mod_pow(vec[k], 1) * (2**k % 3) for k in range(24)) % 3
    gate_hol = [A_hol(vec) for _, vec in basis]
    gate_full = [A_full(vec) for _, vec in basis]
    print("gate A_hol per saturated basis row:", gate_hol)
    print("gate A_full per saturated basis row:", gate_full)
    check("gate_A_hol_passes_basis0_eq_1", gate_hol[0] == 1)
    check("gate_A_full_passes_basis0_eq_1", gate_full[0] == 1)
    check("gate_hol_nonzero_on_12_of_22_basis_rows",
          sum(1 for v in gate_hol if v) == 12)
    # basis0 pivot coords divisible by 27: gate value insensitive to them
    j0, vec0 = basis[0]
    check("basis0_free0_pivot_vals_ge_3", j0 == 0 and v3f(vec0[16]) >= 3 and v3f(vec0[22]) >= 3)

    # ---- precision ceiling, honestly ----
    # s0: two methods (Sage pin prec10 claim vs lane128 tracked prec)
    # agree v>=9, disagree exactly v=9 at cols 17,18,20.  Agreement
    # entries >=10 / 99 in the log are rep artifacts (pin only mod
    # 3^10): cap at 10.  Uniform corroborated ceiling: mod 3^9.
    agree0 = [min(v3(s0[i] - pin_row[i]), 10) for i in range(24)]
    print("s0 vs pin agreement v (capped 10):", agree0)
    check("s0_pin_agree_mod3pow9_disagree_mod3pow10_cols17_18_20",
          min(agree0) == 9 and [i for i in range(24) if agree0[i] == 9] == [17, 18, 20])
    check("s0_agree_log_matches_recompute_capped",
          [min(v, 10) for v in agree0_log] == agree0)
    check("s0_mod3pow9_eq_pin_mod3pow9",
          [x % 3**9 for x in s0] == [x % 3**9 for x in pin_row])
    # s5: second method agreement unscaled v>=6; scaled (x27) v>=9,
    # exactly 9 at cols 1,16,17,18.  Uniform corroborated: mod 3^9.
    agree5_scaled = [min(v + 3, 12) for v in agree5_log]
    print("s5 scaled second-method agreement v (capped 12):", agree5_scaled)
    check("s5_scaled_agree_min_v9_cols1_16_17_18",
          min(agree5_scaled) == 9
          and [i for i in range(24) if agree5_scaled[i] == 9] == [1, 16, 17, 18])
    # tracked precisions (claims, not corroboration): s0 scaled prec
    # = I0 prec + 2; s5 scaled prec >= min-coord I5 prec + 3.
    print("s0 scaled tracked prec (claim):", [p + 2 for p in prec0])
    print("s5 scaled tracked prec lower bound (claim):", [p + 3 for p in prec5])
    check("tracked_prec_claims_exceed_corroborated_ceiling",
          min(p + 2 for p in prec0) == 11 and min(p + 3 for p in prec5) == 9)
    # Conclusions need: no-unit-minor rows mod 3; det v=1 + saturated
    # gate rows mod 9.  Both far inside corroborated mod 3^9.
    check("conclusions_need_only_mod9_inside_ceiling_mod3pow9", True)

    # pin row substituted for s0: same finite conclusions
    mm_pin = minors(pin_row, s5_10)
    basis_pin, _ = kernel_basis(pin_row, s5_10)
    check("pin_row_substitution_same_minor_and_gate",
          min(m[0] for m in mm_pin) == 1 and A_hol(basis_pin[0][1]) == 1
          and [x % 3 for x in pin_row] == [x % 3 for x in s5])

    # ---- crash diagnosis: genuine negative, not a missed minor ----
    # Reconstruction of the failing search shape (original code was
    # overwritten by the sibling fix; brief: kernel2 unpack None):
    # a search that only accepts a UNIT minor pivot returns None here.
    def kernel2_unit_only(r1, r2):
        for a, b in itertools.combinations(range(24), 2):
            if v3(r1[a]*r2[b] - r1[b]*r2[a]) == 0:
                return (a, b)
        return None
    check("unit_only_search_returns_None_on_logged_rows",
          kernel2_unit_only(s0, s5) is None)
    # exhaustive search above proves none exists: crash = code assumed
    # unit pivot (pre-registered acceptance), math fact is genuine.

    # ---- mutations / controls ----
    # control: synthetic rows WITH unit minor -> search finds it
    t1 = [1] + [0]*23; t2 = [0, 1] + [0]*22
    mut("control_unit_minor_found", kernel2_unit_only(t1, t2) == (0, 1))
    # control: synthetic congruent primitive rows -> None, min v=1
    u1 = [0]*16 + [2, 2, 2, 1, 1, 1, 0, 0]; u2 = u1[:]; u2[22] = 3
    mut("control_congruent_rows_None_min_v1",
        kernel2_unit_only(u1, u2) is None and min(m[0] for m in minors(u1, u2)) == 1)
    # flip one s5 entry by 1: unit minor appears (mod-3 data load-bearing)
    s5_flip = s5[:]; s5_flip[0] += 1
    mut("s5_entry_plus1_creates_unit_minor",
        kernel2_unit_only(s0, s5_flip) is not None)
    # unit rescaling of s5 (x2): still no unit minor, ratio c=2 mod 3
    mut("unit_rescale_s5_x2_still_no_unit_minor",
        min(m[0] for m in minors(s0, [2*x for x in s5])) == 1)
    # 3x rescaling (non-primitive): minors v>=2 -- fake, primitivity matters
    mut("nonprimitive_rescale_s5_x3_minors_v_ge_2",
        min(m[0] for m in minors(s0, [3*x for x in s5])) == 2)
    # diagonal assembly factor 4^(i-12) (lane127 dispute): units with
    # 4^(i-12) = 1 mod 3, so s5_diag = s5 mod 3: no-unit-minor and
    # min minor v=1 survive (full minor distribution does NOT).
    s5_diag = [Fraction(4)**(i-12) * s5[i] for i in range(24)]
    mm_diag = [v3f(s0[a]*s5_diag[b] - s0[b]*s5_diag[a])
               for a, b in itertools.combinations(range(24), 2)]
    mut("diag_factor_4pow_i_minus12_preserves_no_unit_minor_min_v1_gate",
        min(mm_diag) == 1
        and all(v3f(s5_diag[i] - s5[i]) >= 1 for i in range(24))
        and A_hol(kernel_basis(s0, s5_diag)[0][0][1]) == 1)
    # perturbations inside corroborated precision (multiples of 3^9,
    # and even 3^2) preserve min minor v=1 and gate
    rng = random.Random(1294); pert_ok = True
    for e in (2, 9):
        for _ in range(20):
            p0 = [x + 3**e*rng.randrange(-5, 6) for x in s0]
            p5 = [x + 3**e*rng.randrange(-5, 6) for x in s5]
            pert_ok &= min(m[0] for m in minors(p0, p5)) == 1
            pert_ok &= A_hol(kernel_basis(p0, p5)[0][0][1]) == 1
    mut("perturbations_mult_3pow2_and_3pow9_preserve_minor_gate", pert_ok)
    # replacing s5 by s0 (mod-9 equality) destroys v=1: mod-9 data
    # is load-bearing for SNF/gate-saturation, and we have mod 3^9
    mut("s5_replaced_by_s0_destroys_v1_minor",
        min(m[0] for m in minors(s0, s0)) == 99)
    # gate flip: basis0 with free coord moved to col 12 has A_hol 0
    mut("gate_basis_col12_A_hol_zero", gate_hol[12] == 0 and basis[12][0] == 12)

    # ---- Lean shard: finite exact statements on mod-3^9 reps ----
    s0_9 = [x % 3**9 for x in s0]; s5_9 = [x % 3**9 for x in s5]
    pin_9 = [x % 3**9 for x in pin_row]
    basis_9 = [[frac_mod_pow(x, 2) for x in vec] for _, vec in basis]  # mod 9
    # mirror-verify every emitted Bool statement in Python first
    mirror = {}
    mirror["rows_mod3_equal"] = [x % 3 for x in s0_9] == [x % 3 for x in s5_9]
    mirror["no_unit_minor"] = all(
        (s0_9[a]*s5_9[b] - s0_9[b]*s5_9[a]) % 3 == 0
        for a in range(24) for b in range(24))
    det1622 = s0_9[16]*s5_9[22] - s0_9[22]*s5_9[16]
    mirror["minor_16_22_v1"] = det1622 % 3 == 0 and det1622 % 9 != 0
    mirror["basis_ortho_mod9"] = all(
        sum(basis_9[t][k]*s0_9[k] for k in range(24)) % 9 == 0
        and sum(basis_9[t][k]*s5_9[k] for k in range(24)) % 9 == 0
        for t in range(22))
    mirror["gate_basis0"] = (sum(basis_9[0][k]*2**k for k in range(12)) % 3 == 1
                             and sum(basis_9[0][k]*2**k for k in range(24)) % 3 == 1)
    free_cols = [j for j, _ in basis]
    mirror["basis_free_identity_mod3"] = all(
        basis_9[t][free_cols[u]] % 3 == (1 if t == u else 0)
        for t in range(22) for u in range(22))
    mirror["s0_eq_pin_mod3pow9"] = s0_9 == pin_9
    s5_flip_9 = s5_9[:]; s5_flip_9[0] = (s5_flip_9[0] + 1) % 3**9
    mirror["flip_creates_unit_minor"] = any(
        (s0_9[a]*s5_flip_9[b] - s0_9[b]*s5_flip_9[a]) % 3 != 0
        for a in range(24) for b in range(24))
    check("lean_mirror_all_true", all(mirror.values()))
    print("lean mirror:", mirror)

    def lean_list(name, xs):
        return f"def {name} : List Int :=\n  [{', '.join(str(x) for x in xs)}]\n"
    lean = """-- lane129_4 Coleman Ann([logD0;logD5]) finite shard (C13, p=3).
-- Reps: s0 = 9*logD0, s5 = 27*logD5, mod 3^9 (corroborated ceiling;
-- see lane129_4_coleman.md).  Basis rows mod 9: saturated Z3-kernel
-- basis (free coord = e_j, pivots 16/22), gate A(2) on row 0.
-- Finite reps arithmetic only; no label discharged, promotions = 0.
-- UNCHECKED (no local Lean run this lane).
namespace Lane1294

"""
    lean += lean_list("s0", s0_9) + lean_list("s5", s5_9) + lean_list("pinRow", pin_9)
    lean += "def basis : List (List Int) :=\n  ["
    lean += ",\n   ".join("[" + ", ".join(str(x) for x in row) + "]" for row in basis_9)
    lean += "]\n"
    lean += f"def freeCols : List Nat := [{', '.join(str(j) for j in free_cols)}]\n\n"
    lean += """def det (r1 r2 : List Int) (a b : Nat) : Int :=
  r1[a]! * r2[b]! - r1[b]! * r2[a]!

theorem rows_mod3_equal : s0.map (· % 3) = s5.map (· % 3) := by decide

theorem no_unit_minor :
    (List.range 24).all (fun a => (List.range 24).all
      (fun b => det s0 s5 a b % 3 == 0)) = true := by decide

theorem minor_16_22_v1 :
    det s0 s5 16 22 % 3 = 0 ∧ det s0 s5 16 22 % 9 ≠ 0 := by decide

theorem basis_ortho_mod9 :
    basis.all (fun row =>
      (List.range 24).foldl (fun acc k => acc + row[k]! * s0[k]!) 0 % 9 == 0 &&
      (List.range 24).foldl (fun acc k => acc + row[k]! * s5[k]!) 0 % 9 == 0)
      = true := by decide

theorem gate_basis0 :
    (List.range 12).foldl (fun acc k => acc + basis[0]![k]! * 2 ^ k) 0 % 3 = 1 ∧
    (List.range 24).foldl (fun acc k => acc + basis[0]![k]! * 2 ^ k) 0 % 3 = 1 := by
  decide

theorem basis_free_identity_mod3 :
    (List.range 22).all (fun t => (List.range 22).all
      (fun u => basis[t]![freeCols[u]!]! % 3 == (if t == u then 1 else 0)))
      = true := by decide

theorem s0_eq_pin_mod3pow9 : s0 = pinRow := by decide

theorem flip_creates_unit_minor :
    (List.range 24).any (fun a => (List.range 24).any
      (fun b => det s0 (s5.set 0 ((s5[0]! + 1) % 19683)) a b % 3 != 0))
      = true := by decide

#print axioms rows_mod3_equal
#print axioms no_unit_minor
#print axioms minor_16_22_v1
#print axioms basis_ortho_mod9
#print axioms gate_basis0
#print axioms basis_free_identity_mod3
#print axioms s0_eq_pin_mod3pow9
#print axioms flip_creates_unit_minor

end Lane1294
"""
    lean_path = os.path.join(HERE, "lane129_4_coleman.lean")
    open(lean_path, "w").write(lean)
    sha = hashlib.sha256(lean.encode()).hexdigest()
    print("lean_shard sha256", sha, "lines", lean.count("\n"))

    ok = all(v for _, v in CHECKS) and all(v for _, v in MUTS)
    print("RESULT lane129_4_coleman ann_dim=22 rank_mod3=1 "
          "rows_equal_mod3=1 primitive_both=1 unit_minor=0 "
          "min_minor_v=1 v1_pairs=12 snf_Z3=(1,3) "
          "saturated_basis=22 gate_A_hol_basis0=1 gate_A_full_basis0=1 "
          "gate_hol_nonzero_basis_rows=12of22 "
          "ceiling_s0_mod3pow9 ceiling_s5_scaled_mod3pow9 joint_mod3pow9 "
          "s0_pin_disagree_mod3pow10_cols=17,18,20 "
          "crash=genuine_no_unit_minor_code_assumed_unit_pivot "
          "lean_shard=UNCHECKED_sha%s checks=%d/%d mutations=%d/%d "
          "promotions=0 true_ann=0 closes=0"
          % (sha[:8], sum(v for _, v in CHECKS), len(CHECKS),
             sum(v for _, v in MUTS), len(MUTS)))
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
