#!/usr/bin/env python3
"""t8 Coleman promotion verifier / certificate emitter (Branch A, p=3).

This is the executable conjunction gate for the t8 slice, not another
design sheet and not a Lean emitter:

  Stage-1 Coleman row alpha (alpha0-unit gate, prec10/guard15)
  + Stoll cond1/cond2 recomputed from the halving export
  + unconditional Selmer ambient labels (bnfcertify=1, isoUsed=0)
  + checked finite Lean layer at its pinned bytes
  => slice-true-Ann modulo the labelled theory fields.

It deliberately does NOT claim the fused Lean promotion is done:
gen_t8_promotion.py MAIN_LABELS / MAIN_DECISIONS were adopted
2026-12-22 (OBLIGATIONS section 12 rows 87-97, all OPEN; presence
only), but emit_fused() still refuses and fused emission is not
yet implemented.  The RESULT therefore separates

  promoted_slice_modulo_theory=1   (finite conjunction verified)
  lean_fused_ready=1               (labels adopted, presence only;
                                    emission/Lean/axioms/mutations owed)

Ceiling, quotable whole: t8 unconditional (bnfcertify=1; lends nothing
to GRH neighbours), gate=alpha0-unit alpha0_hol_mod3=1, c_e Newton
polygon not needed on this disjunct, j0 unused/insufficient, prec10/
guard15, cond2 prod N=1280/1290, shadow c=19980 is mod 3^10 only,
Stage-1 row until fused Lean step closes, fused field is a labelled
hypothesis not proved in Lean.  Closes no curve/leaf; H2 open;
nothing uploadable to Left to Solve from this artefact.

Usage:
  coleman_t8_promotion.py [--out CERT.json] [--check CERT.json]
  coleman_t8_promotion.py --selftest
RESULT line always printed; missing RESULT = failure.  --out refuses
overwrite; all verification runs before any write.

Friction footer:
- Trouble: true_ann_intersection.py already promoted t8, while the
  t8 sheets said promotions=0 -- two different strengths (slice
  modulo theory vs fused Lean) shared one word.  Rule applied here:
  verdict fields name the strength separately, never bare "promoted".
- Trouble: MAIN_LABELS=None was the label-presence blocker; labels
  adopted 2026-12-22 flip presence only, not emission.  Rule: parse
  and count the Nones, report lean_fused_ready=1 /
  labels_missing=0 as presence only, never as promotion.
- Measure: next t8 artefact is emit_fused() implementation +
  serialized fused Lean check EXIT:0/axioms/mutations, not
  another promotion script/sheet.
"""
import argparse
import ast
import copy
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

PINS = {
    "drafts/coleman_t8_p3_logD0_export_v2.json":
        "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768",
    "drafts/stoll_q_t8_export.json":
        "fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9",
    "drafts/t8_selmer_fast_v3.json":
        "24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781",
    "drafts/h2_coleman_t8_finite.lean":
        "ba005bcd598581aa12cfbada8dbb5d255eb80e398e8753b0d4661e574ce23a78",
    "drafts/check_20261220_t8_finite.log":
        "bcbb0294132c2fe990422afc3498beb0be2620d0b0cf20c2b7d08bb1378ac7b8",
}
MOD = 3 ** 10
D0_ROW = [40554, 34263, 33471, 34884, 1944, 19251, 12744, 15300,
          429, 25767, 23790, 36143, 26870, 44465]
ALPHA_FULL = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980]
ALPHA_HOL = [1, 0, 0, 0, 0, 0, 0]
PIVOT_IDX, PIVOT, SHADOW = 13, 44465, 19980
WEIGHTED_SHADOWS = (49707, 11880)  # basis-factor convention regressions


class Refuse(Exception):
    pass


def check(gate, cond, detail=""):
    if not cond:
        raise Refuse("%s %s" % (gate, detail))


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


def load_json(rel):
    with open(os.path.join(ROOT, rel), "rb") as fh:
        raw = fh.read()
    check("pin:" + rel, sha256_bytes(raw) == PINS[rel],
          "sha drift = STOP, never edit pin to fit")
    return json.loads(raw)


def rank_fp(rows, p):
    a = [[x % p for x in r] for r in rows]
    rank = 0
    if not a:
        return 0
    for c in range(len(a[0])):
        piv = next((i for i in range(rank, len(a)) if a[i][c]), None)
        if piv is None:
            continue
        a[rank], a[piv] = a[piv], a[rank]
        inv = pow(a[rank][c], -1, p)
        a[rank] = [x * inv % p for x in a[rank]]
        for i in range(len(a)):
            if i != rank and a[i][c]:
                f = a[i][c]
                a[i] = [(x - f * y) % p for x, y in zip(a[i], a[rank])]
        rank += 1
    return rank


def span_f2(basis, n):
    out = set()
    for mask in range(1 << len(basis)):
        v = [0] * n
        for i, b in enumerate(basis):
            if mask >> i & 1:
                v = [x ^ y for x, y in zip(v, b)]
        out.add(tuple(v))
    return out


def missing_main_labels():
    """Count MAIN_LABELS/MAIN_DECISIONS Nones in gen_t8_promotion.py
    by AST, without importing/executing it.  Missing file/shape is a
    refusal, not silently zero."""
    path = os.path.join(HERE, "gen_t8_promotion.py")
    tree = ast.parse(open(path).read())
    missing = []
    seen = set()
    for node in tree.body:
        if not isinstance(node, ast.Assign) or len(node.targets) != 1:
            continue
        name = getattr(node.targets[0], "id", None)
        if name not in ("MAIN_LABELS", "MAIN_DECISIONS"):
            continue
        seen.add(name)
        check("labels_shape", isinstance(node.value, ast.Dict), name)
        for k, v in zip(node.value.keys, node.value.values):
            if isinstance(v, ast.Constant) and v.value is None:
                missing.append("%s.%s" % (name, k.value))
    check("labels_shape", seen == {"MAIN_LABELS", "MAIN_DECISIONS"},
          str(seen))
    return missing


def verify(coleman, stoll, selmer, finite_text, finite_log):
    c, s, sel = coleman, stoll, selmer
    # ---- Coleman Stage-1 half ----
    check("coleman_schema", c.get("schema") == "coleman_d0/v2")
    check("coleman_curve", (c["t"], c["p"], c["genus"], c["branch"])
          == (8, 3, 7, "A"))
    check("coleman_slice", c["slice"] == "y = 0 mod 12", c["slice"])
    check("coleman_prec", (c["prec"], c["guard_prec"]) == (10, 15))
    check("coleman_guard_stable", c["guard_stable"] is True)
    check("coleman_gate_status", c["gate_status"] == "PASS_ALPHA0_UNIT")
    check("coleman_disks", c["gate_disks"]
          == ["known_y0_W1", "known_y0_W-1"], str(c["gate_disks"]))
    check("coleman_known", c["known_points_yW"] == [[0, 1], [0, -1], "inf"])
    check("d0_row", c["D0_log_row_mod"] == D0_ROW)
    check("pivot_unit", D0_ROW[PIVOT_IDX] == PIVOT and PIVOT % 3 != 0)
    gate = c["named_gate_row"]
    check("alpha_full", gate["alpha_full"] == ALPHA_FULL,
          str(gate["alpha_full"]))
    check("alpha_hol", gate["alpha_hol"] == ALPHA_HOL)
    check("alpha_guard", gate["alpha_hol_guard"] == ALPHA_HOL)
    check("shadow_convention", ALPHA_FULL[PIVOT_IDX] == SHADOW
          and SHADOW not in WEIGHTED_SHADOWS)
    check("alpha0_unit", ALPHA_HOL[0] % 3 == 1)
    kernel = c["kernel_basis_full_mod"]
    check("kernel_shape", len(kernel) == 13
          and all(len(r) == 14 for r in kernel)
          and c["kernel_dim"] == 13)
    check("kernel_dim_guard", c["kernel_dim"] == 2 * c["genus"] - 1
          and c["kernel_dim"] != sel["kerDim"],
          "Stage-1 kernel_dim=13 is not Selmer kerDim=3")
    dots = [sum(a * b for a, b in zip(r, D0_ROW)) % MOD for r in kernel]
    check("ortho_mod_3pow10", all(d == 0 for d in dots), str(dots))
    check("ortho_flag", c["ortho_mod_ok"] is True)
    check("kernel_rank_mod3", rank_fp(kernel, 3) == 13)
    check("gate_unique", c["alpha0_hol_pass_rows"] == 1
          and c["alpha0_hol_mod3_per_basis_row"]
          == [1] + [0] * 12)
    combo = gate["combo_coeffs"]
    check("gate_combo", len(combo) == 13
          and [sum(combo[i] * kernel[i][j] for i in range(13)) % MOD
               for j in range(14)] == ALPHA_FULL)
    # ---- Selmer ambient labels (unconditional at t8 only) ----
    check("selmer_curve", (sel["t"], sel["genus"], sel["kerDim"],
                           sel["threshold"], sel["isoUsed"],
                           sel["kerDimUpper"], sel["clgpOrder"])
          == (8, 7, 3, 5, 0, 3, 1))
    check("selmer_gate", sel["gate"] == "PASS_threshold"
          and sel["kernelCertOk"] == 1)
    check("selmer_unconditional",
          "unconditional (bnfcertify=1)" in c["selmer"]["provenance"]
          and c["selmer"]["kerDim"] == 3)
    # ---- Stoll cond1/cond2 half, recomputed ----
    hdr, sig = s["header"], s["sigma"]
    check("stoll_header", hdr["t"] == 8 and hdr["branch"] == "A"
          and hdr["N_pair"] == [1280, 1290] and hdr["grh"] is None
          and hdr["iso_used"] == 0 and hdr["synthetic"] is False)
    check("stoll_selmer_pin",
          hdr["selmer_json_sha256"] == PINS["drafts/t8_selmer_fast_v3.json"])
    check("stoll_acceptance", s["acceptance"].get("overall") is True
          and s["cond2"] is True and s["cond2_tag"] == "q_computed")
    check("sigma_shape", sig["s"] == 3 and sig["rankSigma"] == 3
          and sig["kerSigmaDim"] == 0)
    amb = len(sig["sigmaD0"])
    span = span_f2(sig["imSigmaBasis"], amb)
    sigma_d0, zero = tuple(sig["sigmaD0"]), tuple([0] * amb)
    cond1 = sig["kerSigmaDim"] == 0 and any(sigma_d0) and sigma_d0 in span
    inter = {tuple(y) for y in s["Y"]} & span
    cond2 = inter <= {zero, sigma_d0}
    pi2_ok = {tuple(v) for v in sig["pi2Gamma"]} == {zero, sigma_d0}
    check("cond1", cond1)
    check("cond2_recomputed", cond2, "intersection=%s" % sorted(inter))
    check("pi2_gamma", pi2_ok)
    # ---- checked finite Lean layer at pinned bytes ----
    for token in ("alphaFull8", "19980", "44465", "ortho_mod_3pow10",
                  "alpha0_unit"):
        check("finite_token:" + token, token in finite_text)
    check("finite_exit", "\nEXIT:0" in finite_log)
    missing = missing_main_labels()
    return {
        "schema": "coleman_t8_promotion/v1",
        "t": 8, "p": 3, "genus": 7, "branch": "A",
        "slice": "y = 0 mod 12",
        "gate": "alpha0-unit", "alpha0_hol_mod3": 1,
        "c_e_needed": False, "j0_used": False,
        "prec": 10, "guard_prec": 15,
        "kernel_dim_stage1": 13, "selmer_kerDim": 3,
        "threshold": 5, "s": 3, "kerSigmaDim": 0,
        "cond1": True, "cond2_recomputed": True, "pi2_ok": True,
        "intersection_size": len(inter),
        "ortho_mod_3pow10": True, "kernel_rank_mod3": 13,
        "gate_pass_rows": 1, "shadow_mod_3pow10": SHADOW,
        "unconditional_bnfcertify": True, "isoUsed": 0,
        "promoted_slice_modulo_theory": True,
        "lean_fused_ready": not missing,
        "main_labels_missing": missing,
        "theory_fields_owed": ["L1", "L3", "S1a", "S1b", "S1c",
                               "shape", "B1/B2 disposition"],
        "pins": PINS,
        "ceiling": ("slice-true-Ann modulo labelled theory fields; "
                    "fused Lean promotion blocked on "
                    "emit_fused() implementation (labels adopted, "
                    "presence only); "
                    "closes no curve/leaf; H2 open; nothing uploadable"),
    }


def load_all():
    finite = open(os.path.join(
        ROOT, "drafts/h2_coleman_t8_finite.lean"), "rb").read()
    log = open(os.path.join(
        ROOT, "drafts/check_20261220_t8_finite.log"), "rb").read()
    for rel, raw in (("drafts/h2_coleman_t8_finite.lean", finite),
                     ("drafts/check_20261220_t8_finite.log", log)):
        check("pin:" + rel, sha256_bytes(raw) == PINS[rel])
    return (load_json("drafts/coleman_t8_p3_logD0_export_v2.json"),
            load_json("drafts/stoll_q_t8_export.json"),
            load_json("drafts/t8_selmer_fast_v3.json"),
            finite.decode(), log.decode())


def selftest():
    base = load_all()
    cert = verify(*base)
    checks = [("base_promoted_slice", cert["promoted_slice_modulo_theory"]),
              ("lean_ready_labels_adopted", cert["lean_fused_ready"]
               and cert["main_labels_missing"] == [])]

    def mutated(fn):
        args = [copy.deepcopy(base[0]), copy.deepcopy(base[1]),
                copy.deepcopy(base[2]), base[3], base[4]]
        fn(args)
        try:
            verify(*args)
            return False
        except Refuse:
            return True

    checks.append(("mut_alpha0", mutated(
        lambda a: a[0]["named_gate_row"]["alpha_full"].__setitem__(0, 3))))
    checks.append(("mut_shadow", mutated(
        lambda a: a[0]["named_gate_row"]["alpha_full"].__setitem__(13, 19981))))
    checks.append(("mut_weighted_shadow", mutated(
        lambda a: a[0]["named_gate_row"]["alpha_full"].__setitem__(13, 49707))))
    checks.append(("mut_ortho", mutated(
        lambda a: a[0]["kernel_basis_full_mod"][1].__setitem__(
            13, a[0]["kernel_basis_full_mod"][1][13] + 1))))
    checks.append(("mut_cond2_claimed", mutated(
        lambda a: a[1].__setitem__("cond2", False))))
    def break_cond2(a):
        outside = next(v for v in a[1]["sigma"]["imSigmaBasis"]
                       if tuple(v) not in (tuple([0] * len(v)),
                                           tuple(a[1]["sigma"]["sigmaD0"])))
        a[1]["Y"].append(outside)
    checks.append(("mut_cond2_intersection", mutated(break_cond2)))
    checks.append(("mut_cond1", mutated(
        lambda a: a[1]["sigma"].__setitem__("kerSigmaDim", 1))))
    checks.append(("mut_iso", mutated(
        lambda a: a[2].__setitem__("isoUsed", 1))))
    ok = all(v for _, v in checks)
    print("RESULT coleman_t8_promotion selftest=%d checks=%s "
          "labels_missing=%d" % (ok, ",".join(
              "%s:%d" % kv for kv in checks),
              len(cert["main_labels_missing"])))
    return 0 if ok else 1


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--out")
    ap.add_argument("--check")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args(argv)
    try:
        if a.selftest:
            return selftest()
        cert = verify(*load_all())
        text = json.dumps(cert, indent=2, sort_keys=True) + "\n"
        if a.check:
            existing = open(a.check).read()
            check("check_byte_identical", existing == text,
                  "certificate drift")
        if a.out:
            check("out_refuse_overwrite", not os.path.exists(a.out), a.out)
            with open(a.out, "x") as fh:
                fh.write(text)
        print("RESULT coleman_t8_promotion t=8 gate=alpha0-unit "
              "alpha0_hol_mod3=1 kernel_dim=13 gate_pass_rows=1 "
              "ortho_mod_3pow10=1 s=3 cond1=1 cond2=1 pi2=1 "
              "unconditional=1 isoUsed=0 "
              "promoted_slice_modulo_theory=1 lean_fused_ready=%d "
              "labels_missing=%d"
              % (cert["lean_fused_ready"],
                 len(cert["main_labels_missing"])))
        print("ceiling: " + cert["ceiling"])
        return 0
    except Refuse as exc:
        print("RESULT coleman_t8_promotion promoted_slice_modulo_theory=0 "
              "refuse=%s" % exc)
        return 1


if __name__ == "__main__":
    sys.exit(main())
