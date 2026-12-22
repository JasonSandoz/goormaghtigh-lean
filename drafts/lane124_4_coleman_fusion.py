#!/usr/bin/env python3
"""lane124_4 Coleman label fusion audit (arms L1/L2/L3/S1), t8 instance.

Own-code exact checks only: parses the pinned t8 export JSON and the
lane117 fused Lean text as data; imports/runs no repo code, no Lean,
no CAS, no git. Presence != promotion: this script scores the five
promotion parts (coleman_promotion_template.md s1/s4) and refuses to
count a promotion unless every part is discharged, which it is not.
"""
import hashlib, json, math, re, sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
checks = []
def chk(name, cond):
    checks.append((name, bool(cond)))
    if not cond:
        print(f"FAIL {name}")

exp_path = ROOT / "drafts/coleman_t8_p3_logD0_export_v2.json"
lean_path = ROOT / "drafts/lane117_coleman_t8_promotion.lean"
d = json.loads(exp_path.read_text())
lean = lean_path.read_text()
M = 3 ** 10
L = d["D0_log_row_mod"]; a = d["named_gate_row"]["alpha_full"]

# pins / shape of export
chk("export_sha_pin", hashlib.sha256(exp_path.read_bytes()).hexdigest()
    == "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768")
chk("t8_p3_g7_prec10_guard15", (d["t"], d["p"], d["genus"], d["prec"], d["guard_prec"]) == (8, 3, 7, 10, 15))
chk("log_row_len14_scaling", len(L) == 14 and d["D0_log_scaling_exponent"] == 1
    and d["D0_log_min_valuation"] == -1)
chk("gate_disks_known_pair", d["gate_disks"] == ["known_y0_W1", "known_y0_W-1"])
chk("gate_status_alpha0", d["gate_status"] == "PASS_ALPHA0_UNIT" and d["guard_stable"] is True)

# (i) Stage-1 gate row: alpha0-unit disjunct (c_e polygon NOT computed, j0 unused)
chk("alpha0_unit_bound_row", a[0] == 1 and a[0] % 3 != 0)
chk("alpha0_pass_rows_unique", d["alpha0_hol_pass_rows"] == 1
    and d["alpha0_hol_mod3_per_basis_row"] == [1] + [0] * 12)
chk("polygon_not_computed_recorded", "polygon not computed" in lean and "j0 unused" in lean)
chk("lead_coeffs_signed", "leadCoeffsZeroZero8 : List Int := [0, 1]" in lean
    and "leadCoeffsZeroNegOne8 : List Int := [0, -1]" in lean)

# (ii) exact-lift shadow: plain dot, unit pivot, uniqueness mod 3^10
chk("plain_dot_zero", sum(x * y for x, y in zip(a, L)) % M == 0)
chk("hol_dot_40554", sum(x * y for x, y in zip(a[:7], L[:7])) % M == 40554)
chk("pivot_unit", L[13] % 3 == 2 and math.gcd(L[13], M) == 1)
chk("shadow_c_19980_unique_mod", a[13] == 19980
    and (-L[0] * pow(L[13], -1, M)) % M == 19980)
chk("kernel_rows_13_dot_zero", len(d["kernel_basis_full_mod"]) == 13
    and all(sum(x * y for x, y in zip(r, L)) % M == 0 for r in d["kernel_basis_full_mod"]))
chk("kernel_dim13_ne_selmer_kerdim3", d["kernel_dim"] == 13 and d["selmer"]["kerDim"] == 3)

# L2 arm: basis_factor folded exactly once. Weighted / inverse-weighted
# shadows differ from plain shadow and fail the plain dot: convention
# is load-bearing, and plain is the one the export satisfies.
f = [Fraction(n, dn) for n, dn in d["basis_factor"]]
def modfrac(fr): return (fr.numerator % M) * pow(fr.denominator, -1, M) % M
shadows = {}
for name, fac in [("weighted", f), ("inverse", [1 / x for x in f])]:
    A = modfrac(fac[0]) * L[0] % M; B = modfrac(fac[13]) * L[13] % M
    shadows[name] = (-A) * pow(B, -1, M) % M
chk("L2_weighted_shadow_49707", shadows["weighted"] == 49707)
chk("L2_inverse_shadow_11880", shadows["inverse"] == 11880)
chk("L2_weighted_fails_plain_dot", (L[0] + 49707 * L[13]) % M == 58239)
chk("L2_inverse_fails_plain_dot", (L[0] + 11880 * L[13]) % M == 32400)

# mutation binding (finite arithmetic; Lean mutation slots still owed)
chk("mut_shadow_plus1_dot_44465", (L[0] + 19981 * L[13]) % M == 44465)
chk("mut_alpha0_3_dot_22059", (3 * L[0] + 19980 * L[13]) % M == 22059)
chk("mut_pivot_plus1_nonunit", (L[13] + 1) % 3 == 0)

# (iii) S1 finite part: cond2 intersection recomputed from lane117 vectors.
# This is the finite check only; S1b completeness / S1a / S1c stay labelled.
def vecs(seg):
    return [[t.strip() == "true" for t in row.split(",")]
            for row in re.findall(r"\[((?:true|false)(?:, (?:true|false))+)\]", seg)]
def seg(name, nxt):
    return lean.split(f"def {name}")[1].split(f"def {nxt}")[0]
cols = vecs(seg("sigmaCols8", "sigmaD0_8"))
d0 = vecs(seg("sigmaD0_8", "qSet8"))[0]
qset = vecs(seg("qSet8", "labelDigests8") if "def labelDigests8" in lean
            else lean.split("def qSet8")[1].split("theorem cond2_t8")[0])
def combo(coeffs):
    out = [False] * 17
    for c, col in zip(coeffs, cols):
        if c: out = [x ^ y for x, y in zip(out, col)]
    return out
image = [combo([bool(i >> k & 1) for k in range(3)]) for i in range(8)]
inter = [tuple(y) for y in qset if y in image]
chk("S1_cond2_finite_intersection", sorted(inter) == sorted([tuple([False] * 17), tuple(d0)]))
chk("S1_cond2_shapes", len(cols) == 3 and len(qset) == 4 and len(d0) == 17)

# (iv) labels: presence/digest only. L2 has NO field and NO digest
# (audited/cited at t8 only); S1 is split S1a/S1b/S1c fields.
dig = re.findall(r'\("([A-Za-z0-9_]+)", "([0-9a-f]{64})"\)', lean)
keys = [k for k, _ in dig]
chk("labels_11_digests_distinct", len(dig) == 11 and len({h for _, h in dig}) == 11)
chk("label_keys_exact", keys == ["L1", "L3", "S1a", "S1b", "S1c", "shape",
    "b1_b2_disposition", "build_mechanism", "fused_field_name_statement",
    "lead_spec_source", "p0_gate_field_name"])
chk("L2_no_digest_no_field", "L2" not in keys and "l2 :" not in lean)
for fld in ["l1 : L1", "l3 : L3", "s1a : S1a", "s1b : S1b", "s1c : S1c",
            "shape_theory : ShapeTheory",
            "annihilator_vanishes_of_stoll_t8", "series_shape", "p0_gate_t8", "tail_beats"]:
    chk(f"field_{fld.split()[0]}", fld in lean)

# consumption audit: corollary proof uses vanishes+shape only, so
# label/gate/cond2 presence cannot be quoted as consumed.
proof = lean.split("theorem no_slice_point8_of_fused")[1]
chk("corollary_consumes_vanishes_shape",
    "cert.annihilator_vanishes_of_stoll_t8" in proof and "cert.series_shape" in proof)
chk("corollary_consumes_no_labels_gate_cond2",
    all(t not in proof for t in ["cert.l1", "cert.l3", "cert.s1a", "cert.s1b",
        "cert.s1c", "cert.shape_theory", "cert.p0_gate_t8", "cert.tail_beats",
        "cond2_t8", "ortho_mod_3pow10", "labelDigests8"]))

# (v) Lean fused check is cited (lane116 update: run 51151868211,
# slot EXIT:0 at sha cdf94c94...), NOT re-run or re-harvested here.
chk("fused_sha_cited_in_lane116", "cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b"
    in (ROOT / "drafts/lane116_coleman.md").read_text())

n_ok = sum(c for _, c in checks)
print(f"checks {n_ok}/{len(checks)}")
# Promotion scoring, honest: finite halves pass; every labelled/exact/
# axioms/mutations/row98/package obligation below is still owed, so 0.
print("parts: (i)gate_finite=PASS_alpha0-unit polygon=NOT-COMPUTED "
      "(ii)shadow=PASS exact_lift=LABELLED (iii)cond2_finite=PASS S1a/S1b/S1c=LABELLED "
      "(iv)labels=11/11_presence L2=no-field discharge=OWED "
      "(v)fused_Lean=cited_EXIT0 axioms=OWED lean_mutations=OWED row98=OWED package=0")
ok = n_ok == len(checks)
print(f"RESULT lane124_4_coleman_fusion arms=L1,L2,L3,S1a,S1b,S1c checks={n_ok}/{len(checks)} "
      f"plain_dot=0 shadow_c=19980_mod_3pow10 weighted=49707 inverse=11880 "
      f"cond2_finite=PASS labels=11/11_presence_only L2_field=0 corollary_consumption=vanishes+shape_only "
      f"promotions=0 true_ann=0 closes=0 EXIT:{0 if ok else 1}")
sys.exit(0 if ok else 1)
