#!/usr/bin/env python3
"""lane125_9 Coleman fusion cert verifier (t8).

Independent recomputation of every numeric claim certified in
drafts/lane125_9_fusion.lean, from source data only: parses the
pinned t8 export JSON and lane117 fused Lean text as data, imports
and runs no repo code, no Lean, no CAS. Also binds the emitted
Lean literals to source (whitespace-insensitive containment) and
checks the shard's hygiene (no sorry/native_decide, #print axioms
present, promotions ceiling stated). Presence != promotion:
promotions stay 0; this script certifies finite shadows only.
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
src_lean_path = ROOT / "drafts/lane117_coleman_t8_promotion.lean"
cert_path = ROOT / "drafts/lane125_9_fusion.lean"
d = json.loads(exp_path.read_text())
src = src_lean_path.read_text()
cert = cert_path.read_text()
M = 3 ** 10
L = d["D0_log_row_mod"]; a = d["named_gate_row"]["alpha_full"]

# pins / export shape
chk("export_sha_pin", hashlib.sha256(exp_path.read_bytes()).hexdigest()
    == "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768")
chk("t8_p3_g7_prec10_guard15",
    (d["t"], d["p"], d["genus"], d["prec"], d["guard_prec"]) == (8, 3, 7, 10, 15))
chk("log_row_len14_scaling", len(L) == 14 and d["D0_log_scaling_exponent"] == 1
    and d["D0_log_min_valuation"] == -1)
chk("gate_disks_known_pair", d["gate_disks"] == ["known_y0_W1", "known_y0_W-1"])
chk("gate_status_alpha0", d["gate_status"] == "PASS_ALPHA0_UNIT" and d["guard_stable"] is True)
chk("alpha_shape", a == [1] + [0] * 12 + [19980]
    and d["named_gate_row"]["alpha_hol"] == [1] + [0] * 6)

# (i) P0 gate alpha0-unit disjunct; polygon NOT computed, j0 unused
chk("alpha0_unit_bound_row", a[0] == 1 and a[0] % 3 != 0)
chk("alpha0_pass_rows_unique", d["alpha0_hol_pass_rows"] == 1
    and d["alpha0_hol_mod3_per_basis_row"] == [1] + [0] * 12
    and sum(1 for x in d["alpha0_hol_mod3_per_basis_row"] if x % 3 != 0) == 1)
chk("polygon_not_computed_recorded",
    "polygon not computed" in src and "j0 unused" in src)
chk("lead_coeffs_signed", "leadCoeffsZeroZero8 : List Int := [0, 1]" in src
    and "leadCoeffsZeroNegOne8 : List Int := [0, -1]" in src)

# (ii) plain dot, hol dot, kernel rows, pivot/inverse, uniqueness
chk("plain_dot_zero", sum(x * y for x, y in zip(a, L)) % M == 0)
chk("hol_dot_40554", sum(x * y for x, y in zip(a[:7], L[:7])) % M == 40554)
chk("kernel_rows_13_dot_zero", len(d["kernel_basis_full_mod"]) == 13
    and all(len(r) == 14 for r in d["kernel_basis_full_mod"])
    and all(sum(x * y for x, y in zip(r, L)) % M == 0
            for r in d["kernel_basis_full_mod"]))
chk("kernel_row0_is_alpha", d["kernel_basis_full_mod"][0] == a)
chk("kernel_dim13_ne_selmer_kerdim3",
    d["kernel_dim"] == 13 and d["selmer"]["kerDim"] == 3)
chk("pivot_unit", L[13] == 44465 and L[13] % 3 == 2 and math.gcd(L[13], M) == 1)
chk("pivot_inverse_911", pow(L[13], -1, M) == 911 and (44465 * 911) % M == 1)
chk("shadow_c_19980_unique_mod", a[13] == 19980
    and (-L[0] * pow(L[13], -1, M)) % M == 19980 and (-40554 * 911) % M == 19980)
# uniqueness brute force over residues (independent of inverse argument)
chk("shadow_unique_bruteforce",
    [c for c in range(M) if (40554 + c * 44465) % M == 0] == [19980])

# L2 arm: basis_factor exactly once. Recompute shadows from the
# fractions, and verify the cleared-denominator equations the Lean
# shard certifies (8192 a unit mod 3, so clearing is legitimate).
f = [Fraction(n, dn) for n, dn in d["basis_factor"]]
chk("basis_factor_head_last_len", len(f) == 14 and f[0] == Fraction(1, 8192)
    and f[13] == Fraction(8192, 1) and 8192 % 3 == 2)
def modfrac(fr): return (fr.numerator % M) * pow(fr.denominator, -1, M) % M
shadows = {}
for name, fac in [("weighted", f), ("inverse", [1 / x for x in f])]:
    A = modfrac(fac[0]) * L[0] % M; B = modfrac(fac[13]) * L[13] % M
    shadows[name] = (-A) * pow(B, -1, M) % M
chk("L2_weighted_shadow_49707", shadows["weighted"] == 49707)
chk("L2_inverse_shadow_11880", shadows["inverse"] == 11880)
chk("L2_weighted_cleared_eq", (40554 + 49707 * 8192 ** 2 * 44465) % M == 0)
chk("L2_inverse_cleared_eq", (8192 ** 2 * 40554 + 11880 * 44465) % M == 0)
chk("L2_weighted_fails_plain_dot", (L[0] + 49707 * L[13]) % M == 58239)
chk("L2_inverse_fails_plain_dot", (L[0] + 11880 * L[13]) % M == 32400)

# mutations
chk("mut_shadow_plus1_dot_44465", (L[0] + 19981 * L[13]) % M == 44465)
chk("mut_alpha0_3_dot_22059", (3 * L[0] + 19980 * L[13]) % M == 22059)
chk("mut_pivot_plus1_nonunit", (L[13] + 1) % 3 == 0)

# (iii) S1 finite cond2 intersection, recomputed from lane117 vectors
def vecs(seg):
    return [[t.strip() == "true" for t in row.split(",")]
            for row in re.findall(r"\[((?:true|false)(?:, (?:true|false))+)\]", seg)]
def seg(name, nxt):
    return src.split(f"def {name}")[1].split(f"def {nxt}")[0]
cols = vecs(seg("sigmaCols8", "sigmaD0_8"))
d0 = vecs(seg("sigmaD0_8", "qSet8"))[0]
qset = vecs(seg("qSet8", "labelDigests8") if "def labelDigests8" in src
            else src.split("def qSet8")[1].split("theorem cond2_t8")[0])
def combo(coeffs):
    out = [False] * 17
    for c, col in zip(coeffs, cols):
        if c: out = [x ^ y for x, y in zip(out, col)]
    return out
image = [combo([bool(i >> k & 1) for k in range(3)]) for i in range(8)]
chk("S1_cond2_shapes", len(cols) == 3 and len(qset) == 4 and len(d0) == 17
    and all(len(c) == 17 for c in cols) and all(len(q) == 17 for q in qset))
chk("S1_cond2_finite_intersection_ordered",
    [y for y in qset if y in image] == [[False] * 17, d0])
chk("S1_qset0_zero_qset1_sigmaD0", qset[0] == [False] * 17 and qset[1] == d0)

# (iv) labels presence; L2 no field, no digest
dig = re.findall(r'\("([A-Za-z0-9_]+)", "([0-9a-f]{64})"\)', src)
keys = [k for k, _ in dig]
chk("labels_11_digests_distinct", len(dig) == 11 and len({h for _, h in dig}) == 11)
chk("label_keys_exact", keys == ["L1", "L3", "S1a", "S1b", "S1c", "shape",
    "b1_b2_disposition", "build_mechanism", "fused_field_name_statement",
    "lead_spec_source", "p0_gate_field_name"])
chk("L2_no_digest_no_field", "L2" not in keys and "l2 :" not in src)

# consumption audit (lane124_4): corollary uses vanishes+shape only
proof = src.split("theorem no_slice_point8_of_fused")[1]
chk("corollary_consumes_vanishes_shape_only",
    "cert.annihilator_vanishes_of_stoll_t8" in proof
    and "cert.series_shape" in proof
    and all(t not in proof for t in ["cert.l1", "cert.l3", "cert.s1a",
        "cert.s1b", "cert.s1c", "cert.shape_theory", "cert.p0_gate_t8",
        "cert.tail_beats", "cond2_t8", "ortho_mod_3pow10", "labelDigests8"]))

# --- bind emitted Lean literals to source (whitespace-insensitive) ---
flat = re.sub(r"\s+", "", cert)
def lit_ints(row): return "[" + ",".join(str(x) for x in row) + "]"
def lit_bools(row): return "[" + ",".join("true" if x else "false" for x in row) + "]"
chk("lean_binds_alpha", lit_ints(a) in flat)
chk("lean_binds_log_row", lit_ints(L) in flat)
chk("lean_binds_kernel_rows",
    all(lit_ints(r) in flat for r in d["kernel_basis_full_mod"]))
chk("lean_binds_basis_factor",
    all(f"({n},{dn})" in flat for n, dn in d["basis_factor"]))
chk("lean_binds_alpha0_per_row",
    lit_ints(d["alpha0_hol_mod3_per_basis_row"]) in flat)
chk("lean_binds_sigma_cols", all(lit_bools(c) in flat for c in cols))
chk("lean_binds_sigmaD0", lit_bools(d0) in flat)
# qSet[0] is emitted as zeroVec17, qSet[1..3] as literals
chk("lean_binds_qset", "qSet8" in cert and "[zeroVec17," in flat
    and all(lit_bools(q) in flat for q in qset[1:]))
chk("lean_binds_digests",
    all(f'("{k}","{h}")' in flat for k, h in dig))
chk("lean_binds_gate_disks_lead",
    '"known_y0_W1","known_y0_W-1"' in flat
    and "leadCoeffsZeroZero8:ListInt:=[0,1]" in flat
    and "leadCoeffsZeroNegOne8:ListInt:=[0,-1]" in flat)
chk("lean_binds_shadow_constants",
    all(s in flat for s in ["49707", "11880", "58239", "32400",
                            "22059", "44466", "911", "8192^2"]))

# --- shard hygiene ---
chk("lean_no_sorry_native", "sorry" not in cert and "native_decide" not in cert)
chk("lean_no_imports", not re.search(r"^import ", cert, re.M))
theorems = re.findall(r"^theorem ([a-z0-9_]+)", cert, re.M)
chk("lean_print_axioms_all",
    len(theorems) >= 10
    and all(f"#print axioms {t}" in cert for t in theorems))
chk("lean_decide_kernel", cert.count("decide +kernel") >= 8)
chk("lean_ceiling_promotions0",
    "promotions=0" in cert and "true_ann=0" in cert
    and "presence_not_promotion" in cert)

n_ok = sum(c for _, c in checks)
print(f"checks {n_ok}/{len(checks)} theorems={len(theorems)}")
ok = n_ok == len(checks)
print(f"RESULT lane125_9_fusion checks={n_ok}/{len(checks)} "
      f"plain_dot=0 hol_dot=40554 shadow_c=19980_mod_3pow10_unique "
      f"pivot_inv=911 kernel_rows=13_dot0 weighted=49707 inverse=11880 "
      f"cond2_finite=PASS labels=11/11_presence_only L2_field=0 "
      f"lean_shard=UNCHECKED promotions=0 true_ann=0 closes=0 "
      f"EXIT:{0 if ok else 1}")
sys.exit(0 if ok else 1)
