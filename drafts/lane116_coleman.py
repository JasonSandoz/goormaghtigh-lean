#!/usr/bin/env python3
"""Generate drafts/h2_coleman_t8_promotion.lean (t8 promotion, step 4).

SKELETON (swarm71 2/10; cond2-bridge pins re-pinned post-t4,
swarm72 1/10). Implements the refuse-to-emit asserts of
drafts/t8_promotion_audit_prep.md sections 1-3 plus
drafts/t8_promotion_exec.md section 3.2, cond2-bridge style
(drafts/gen_cond2_bridge.py). Light Python only -- no CAS, no Lean
invocation, no git. Author did not run this script; main owns
sequencing and the serialized Lean checks (exec section 4).

Canonical use (step-3 label text adopted 2026-12-22; presence only):

    python3 drafts/gen_t8_promotion.py --finite-only \
      --out drafts/h2_coleman_t8_promotion.lean
    python3 drafts/gen_t8_promotion.py --finite-only --check \
      --out drafts/h2_coleman_t8_promotion.lean   # diff, exit != 0 on drift

Without --finite-only this skeleton REFUSES: MAIN_LABELS /
MAIN_DECISIONS were adopted 2026-12-22 (OBLIGATIONS section 12 rows
87-97, all OPEN; presence only), but emit_fused() still refuses
unconditionally until fused emission is implemented. Adoption
does not remove the refusal; implement emit_fused(), and only
then drop it.

Refuse-to-emit discipline: every assert below runs before anything is
written; any failure exits 1 and leaves --out untouched (atomic write
via temp file in the same directory). --check never writes. Output is
deterministic: fixed order, no timestamps, hashes only, so --check
proves byte-identical regeneration.

Ceiling (audit_prep preamble): Coleman Stage-1 exports = 4 (C7, C13,
C19, t8); promotions / true-Ann assemblies = 0; curves closed by
Coleman = 0; H2 open. The finite layer emitted here is finite data
only -- not promotion, not true-Ann, not "t8 closed". P0 pass is
necessary-not-sufficient. Nothing committed/pushed/submitted without
Jason approval.
"""

import argparse
import difflib
import hashlib
import json
import math
import os
import sys
import tempfile


class Refuse(Exception):
    """A refuse-to-emit assertion failed; message names the gate."""


def refuse(gate, detail):
    raise Refuse("%s: %s" % (gate, detail))


def check(gate, cond, detail):
    if not cond:
        refuse(gate, detail)


# --------------------------------------------------------------------------
# Section 1 pins (audit_prep section 1, re-verified 2026-12-20;
# cond2-bridge pair re-pinned post-t4, swarm72 1/10: bridge is
# 69 theorems, sha256 prefix 0bc6d5d3, last theorem
# cond2_t4_im_eq_pi2Gamma; the other 16 pins re-verified unchanged,
# 18 pins total).
# Drift = STOP before transcription, re-issue against the new artefact;
# never edit a pin to fit. Superseded bridge shas must not be quoted in
# steps 3-5 artefacts, so they are deliberately absent here and from the
# emitted header. Paths are repo-root-relative.
# --------------------------------------------------------------------------

PINS = {
    "drafts/coleman_t8_p3_logD0_export_v2.json":
        "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768",
    "drafts/coleman_t8_export_fix.py":
        "9c0d9c6a6a4f7e502d2cce3b8f80cca42594b568056c215a8ce759f90813847b",
    "drafts/coleman_t8_p3_validator.py":
        "8fa0dc6a7baa02f1a1f3fd78e4c296637e42d29793c7b9534aef876fc24b7f63",
    "drafts/t8_selmer_fast_v3.json":
        "24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781",
    "drafts/stoll_q_t8_export.json":
        "fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9",
    "drafts/h2_stoll_cond2_bridge.lean":
        "0bc6d5d3301e2249be89bfe5f67d83b640273588199d528ea82171f6b778279a",
    "drafts/gen_cond2_bridge.py":
        "445129f936c1a6a62e0c459bd8d4e748129d815cbd725cb3bb75187fd4d79b83",
    "h2_coleman_branchA_p3_bridge.lean":
        "1cefcc076f4cf4f0f7b8dafac2af95bd166f6d05ac06a37527f618b796045f41",
    "drafts/t8_promotion_queue_exact.md":
        "1eec92b3dd867a404123e8eed0382d20d59b8dce3ff732b2f15bca89a1d10644",
    "drafts/t8_exact_lift.md":
        "c4478dd7b355e5ab5fa275f96c04a4fee0395bce4abfa919fa884a7ee2da5d84",
    "drafts/t8_basis_code_audit.md":
        "c54f7c01c92641711fce6dfb6e2b9b9198f5ef21862a658aa7a0826ea12679ee",
    "drafts/t8_pivot_audit.md":
        "fc7c68347414ead2b3423a04c812da7756c70bfa49ddb54fdef7f60a06c8849c",
    "drafts/coleman_trueann_v2.md":
        "fc7e11fe8be0650c668798241e1e1410b631211e8fd304308fdbe031e598296d",
    "drafts/coleman_promotion_next.md":
        "072eada21b221ba56dd803e0dd10a1e59a6ef9427dbb1b466b5eb5e84472d706",
    "drafts/t8_promotion_exec.md":
        "dd1896792723d8d8ae0bff3f36019c76aa3204706f2698ef9be7297d6abe9084",
    "drafts/t8_promotion_next_exec.md":
        "5e323514a010cb2b76b3371599a267cf3131f23e855ae6fbfb9d78f4a5d43c5e",
    "drafts/theory_fields_b1_design.md":
        "e66cfcb52e3af74622da4277a1a5df829f4f9ab9c3984c57ddc093297381ce48",
    "drafts/coleman_promotion_template.md":
        "520f0cf7be410863561a203a7bde7ffdd15a85f3c640b68ebe4d203fd1ba0fd4",
}

COLEMAN = "drafts/coleman_t8_p3_logD0_export_v2.json"
SELMER = "drafts/t8_selmer_fast_v3.json"
QEXPORT = "drafts/stoll_q_t8_export.json"

# Frozen finite spec (audit_prep section 2, exec 3.2). These are gates,
# not data: an export disagreeing is refused for human review, never
# silently transcribed. A fourth shadow residue, a factor in an
# unlisted exporter location, or a non-RREF kernel means re-design,
# never fit (audit_prep section 2 exit).
MOD = 3 ** 10            # 59049
PREC, GUARD = 10, 15
D0_ROW = [40554, 34263, 33471, 34884, 1944, 19251, 12744, 15300,
          429, 25767, 23790, 36143, 26870, 44465]
ALPHA_FULL = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19980]
ALPHA_HOL = [1, 0, 0, 0, 0, 0, 0]
PIVOT_IDX, PIVOT = 13, 44465
SHADOW = 19980           # c mod 3^10, raw dot; never quote without
                         # "mod 3^10 shadow" (audit_prep 2.2)
WEIGHTED_SHADOWS = (49707, 11880)   # factor re-applied / inverted:
                                     # refused outright, convention
                                     # regression (audit_prep 2.1)
GATE_DISKS = ["known_y0_W1", "known_y0_W-1"]
GATE_REASON = ("slice y=0 mod 12 lands only in y=0 mod 3 disks; "
               "y=1 pair and y=2 ramified disk are slice-disjoint")
LEAD_ZERO_ZERO = [0, 1]      # per-centre sign pin c1 = +1 (theory)
LEAD_ZERO_NEG_ONE = [0, -1]  # per-centre sign pin c1 = -1 (theory)

# Main-supplied step-3 text (exec section 2), adopted 2026-12-22
# (OBLIGATIONS §12 rows 87-97, all OPEN); presence only — fused
# emission still unimplemented and refusing below. L2 is audited and
# cited, not re-derived: exporter coleman_t8_export_fix.py L311-313
# (factor once, log row only), L322-328 (kernel of that row, no
# per-coordinate factor), L223-225 (alpha_full unweighted), L207-210
# (plain dot); residual Sage-basis pin X^i dX/(2V), common factor-2
# error cancels in c, travels in the fused field's doc comment.
MAIN_LABELS = {
    "L1": (
        "L1 (t8): The pinned export row D0_log_row_mod (length 14, "
        "prec 10/guard 15, scaling exponent 1, min valuation -1) is "
        "the common-scalar-scaled reduction mod 3^10 of the exact "
        "Coleman-log coordinates (L_0,...,L_13) in Q_3^14 of "
        "D0 = [(0,0) - infinity] on C_8 in desk (x,y) coordinates "
        "(equivalently [(1,0) - infinity] for X = 2x+1; the "
        "Coleman gate centres are (y,W) = (0,1) and (0,-1), and "
        "(0,1) must not be read as a desk (x,y) point), in the "
        "basis dual to "
        "omega_j = y^j dy/W, with F_alpha(P) = <alpha, log[P-infinity]> "
        "and [P-infinity] = +/-D0 at the two known y=0 mod 3 centres. "
        "The /2 halving and the common 3^s scaling are common scalars "
        "applied to every coordinate. This D0 is the same divisor "
        "class as the generator of Stoll's Gamma = <D0> on the Selmer "
        "side (d0Coords [1,0,1]). Labelled theory: not discharged by "
        "the finite shadow, the basis audit, or verifier ok=1."
    ),
    "L3": (
        "L3 (t8): In the coordinates of L1, the Coleman pairing is "
        "<sum a_j omega_j, log D0> = sum a_j L_j, the plain dot "
        "product; no cup-product or residue matrix intervenes. "
        "basis_factor (length 14, entries 2*4^(i+1-8), all 3-adic "
        "units) was applied once, to the log row only, and is never "
        "re-applied to alpha or kernel vectors (L2 audit cited: "
        "exporter L311-313 / L322-328 / L207-210; residual "
        "Sage-basis pin X^i dX/(2V), common-factor-2 cancels in c, "
        "per-index discrepancy none indicated). Labelled theory "
        "beyond the audited code trace."
    ),
    "S1a": (
        "S1a (t8): The exported sigma coordinates are Stoll's sigma "
        "coordinates (delta_2 identification; exported local rows "
        "are the true local conditions at B2a-rows strength, absorbed "
        "here per the B1/B2 disposition), and the computed ambient "
        "is exhaustive: ambient >= Sel^(2)(J_8/Q), at B1-strong "
        "strength, discharged unconditional at t8 via full "
        "bnfcertify=1 per the B1/B2 disposition. isoUsed=0, "
        "depUsed=0: no ISO-ROW-OPEN, GRH, or depUsed label applies. "
        "Finite cond1 evidence cited by theorem name; the "
        "identification itself is labelled theory, not discharged "
        "by cond1 = 1 or verifier ok=1."
    ),
    "S1b": (
        "S1b (t8): qSet >= q(i(X)+Gamma) for Gamma = <D0> and the "
        "Stoll disk X (y=0 mod 4), by halving completeness "
        "(depth 4 < 40), N=1280/1290 stability, and Cor 3.2 "
        "constancy mod 4. Cond2 tag: q_computed, prod N=1280/1290, "
        "verifier ok=1. The Q-verifier PASS does not check "
        "constancy or residuals; cond2_t8 is the finite "
        "intersection check Y cap im sigma <= {0, sigma(d0)} only. "
        "Labelled theory: cond2 PASS does not imply vanishing."
    ),
    "S1c": (
        "S1c (t8): By Stoll Thm 2.1 in its saturation form "
        "(torsion-Gamma form inapplicable; Gamma = <D0> "
        "non-torsion), cond1 + cond2 at t8 imply i(P) in Gamma-bar "
        "for every rational slice point P (y=0 mod 12): exists "
        "n != 0, m in Z, n*i(P) = m*D0. With F_alpha(P) = "
        "<alpha, log[P-infinity]> (basepoint normalisation shared "
        "with shape; [S-infinity] 2-torsion, log zero) and "
        "<alpha, log D0> = 0 exactly, pairing gives n*F_alpha(P) = 0, "
        "hence F_alpha(P) = 0. Labelled theory. This is C1-slice "
        "vanishing on the named slice only: not alpha in Ann, not "
        "vanishing on all of J(Q), not disk-empty, not i(P) in "
        "Gamma on the nose."
    ),
    "shape": (
        "Shape (t8, C2/C3 side): Stoll disk X: y=0 mod 4, slice "
        "y=0 mod 12 subset X written out; Coleman disks exactly "
        "the two known y=0 mod 3 disks known_y0_W1 / known_y0_W-1 "
        "(y=1 pair and y=2 ramified disk slice-disjoint); one "
        "alpha_0=1 unit row gates both disks; per-disk lead "
        "c_1 = +1 at known_y0_W1 and c_1 = -1 at known_y0_W-1 "
        "(finite check is sign-insensitive, lead_spec needs only "
        "not 3|c_1; the sign pin is theory, asserted per centre); "
        "c_0 = 0 exactly at both centres; C2 series_tail_bounds "
        "tail = (y*3)*K and series identification labelled theory "
        "(no Mathlib Coleman library; Sage numerics are not a "
        "shape discharge); C3 diskOf_spec shrunk to proved lemma "
        "if possible (y%12=0 => 3|y; x%3 in {0,2} from equation "
        "mod 3), else labelled field -- either way an OBLIGATIONS "
        "row. One normalisation a_0=1 shared by shape, vanishes, "
        "and P0 gate; any rescale is a new sheet. Labelled theory."
    ),
}
MAIN_DECISIONS = {
    "b1_b2_disposition": (
        "B1 disposition (t8): B1 not-owed for this leaf. Basis: "
        "B1-strong (computed span is K(S,2), delta = 0, S = "
        "exporter's S_fin as pinned in the header) discharged "
        "unconditional at t8 via full bnfcertify=1 "
        "(theory_fields_b1_design.md sections 3.1/5 + certify pin "
        "in header). Sigma consumers still owe S1a/S1b/S1c + "
        "Coleman labels. This record is for t8/S only; it "
        "transfers to no other curve or enlarged S, and says "
        "nothing about B1-weak consumers elsewhere. "
        "B2a disposition (t8): B2a-rows at t8 is fully absorbed "
        "by S1a as adopted above (isoUsed=0, no iso-row soundness "
        "debt; rows_sound/rows_complete/omitted_complete for t8's "
        "exported S are the identification S1a labels). No "
        "separate B2a field or row for this leaf; B2a-ker "
        "consumers elsewhere are unaffected and unrecorded here. "
        "B2b disposition (t8 promotion leaf): not consumed by the "
        "fused sigma/Coleman field; B2b-exact at t8 (kerPsiDim=0, "
        "certify route, modulo B1/B2a) remains recorded for "
        "rank-bound consumers. B3 disposition (t8 promotion "
        "leaf): not consumed by this leaf (no rank bound "
        "asserted); B3 remains OPEN globally, labelled-field "
        "only. Neither N/A record discharges, weakens, or "
        "transfers either field. Bare 'B2' is banned: B2 = "
        "B2a + B2b + B3, disposed by parts above."
    ),
    "fused_field_name_statement": (
        "Fused field name: annihilator_vanishes_of_stoll_t8. "
        "Statement: exists exact alpha in H^1_dR(C_8) tensor Q_3, "
        "alpha_hol = e_0 exactly, <alpha, log D0> = 0 exactly, "
        "and F_alpha(P) = 0 for every rational P on the Branch A "
        "slice y=0 mod 12 -- via c := -L_0/L_13 (unit pivot "
        "44465; shadow c = 19980 mod 3^10, shadow only), "
        "L1/L3/S1a/S1b/S1c/shape as adopted, Gamma = <D0>, "
        "saturation=>vanishing per S1c, cond2 q_computed prod "
        "N=1280/1290 verifier ok=1, unconditional-via-certify, "
        "isoUsed=0/depUsed=0, B1/B2 disposition as adopted, P0 "
        "gate via alpha_0-unit as adopted. Labelled "
        "hypothesis/structure field: c in Q_3 asserted, not "
        "constructed in-Lean from the shadow (no Mathlib Coleman "
        "log); never a vacuous Prop, never sorry/axiom, never "
        "asserting only the mod-3^10 congruence. Ceiling: C1-slice "
        "vanishing at t8 modulo every cited label/disposition; "
        "never 't8 closed', 'alpha in Ann', or 'true-Ann done' "
        "without the label sentence attached."
    ),
    "p0_gate_field_name": (
        "P0 gate field name: p0_gate_t8, carried in the fused "
        "certificate alongside annihilator_vanishes_of_stoll_t8, "
        "cited in its doc comment, own OBLIGATIONS row. "
        "Discharged on the alpha_0-unit disjunct at t8: "
        "alpha0_hol_mod3=1, unique pass row, gate disks "
        "known_y0_W1 / known_y0_W-1, per-disk lead [0,1]/[0,-1], "
        "c_0=0 exactly both centres, finite content alpha0_unit: "
        "not 3|1 with alpha_0 read from the pinned export. c_e "
        "Newton polygon not computed and not needed on this "
        "disjunct; j0 criterion not used and insufficient alone; "
        "no j0 constructor. P0 pass alone is not promotion, not "
        "true-Ann, not 't8 closed'. Mutation alpha_0 1->3 must "
        "bind (gate 6)."
    ),
    "build_mechanism": (
        "Standalone copy, no cross-file import: the fused file "
        "copies the cond2_t8 / cond2_t8_excluded bodies it "
        "consumes (cond2 bridge is Prelude-only, namespace "
        "GoormaghtighH2StollCond2, pinned sha in header) and "
        "states so in its header; length-14 orthogonality shadow "
        "as standalone theorems in the t8 file, consumed by the "
        "fused field's doc comment. Forbidden: instantiating "
        "ColemanLogCertA3.logs with the length-7 truncation "
        "(dot 40554 != 0 mod 3^10) or genCount=0/empty vacuous "
        "fill; full length-14 row mandatory everywhere. "
        "Single-row fused cert (one alpha_0-unit row + vanishes "
        "+ shape, reuse series_ne_zero_known3); no second kernel "
        "row without its own C1; kerDim=3 never quoted as a rank "
        "bound."
    ),
    "lead_spec_source": (
        "lead_spec lives in h2_coleman_branchA_p3_bridge.lean "
        "(series lead_spec field, per-disk c_0 = 0 and not 3|c_1, "
        "consumed at Prime3DiskA.zeroZero / Prime3DiskA.zeroNegOne). "
        "The fused file consumes that shape: finite side checks "
        "only not 3|c_1 per disk; the exact signs c_1 = +1 / -1 "
        "are the theory pin recorded in shape, not read off the "
        "finite check. If the bridge file's lead_spec statement "
        "changes, this decision and shape are re-issued together; "
        "no silent re-pointing at another bridge's lead_spec "
        "(p3/p5/exact3 spellings are different fields)."
    ),
}


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def verify_pins(root):
    """audit_prep section 1: every pin recomputed, drift = STOP."""
    for rel, want in sorted(PINS.items()):
        path = os.path.join(root, rel)
        check("pin-missing", os.path.isfile(path),
              "%s not found under %s" % (rel, root))
        got = sha256_file(path)
        check("pin-drift", got == want,
              "%s sha256 %s != pin %s; STOP, re-issue against the new "
              "artefact, never edit a pin to fit" % (rel, got, want))


def load_pinned_json(root, rel, override):
    """Load one of the three JSON inputs; its hash must equal the pin
    even if an override path is passed (no hand-edited JSON)."""
    path = override if override else os.path.join(root, rel)
    check("input-missing", os.path.isfile(path), "%s not found" % path)
    got = sha256_file(path)
    check("input-pin", got == PINS[rel],
          "%s sha256 %s != pin %s for %s" % (path, got, PINS[rel], rel))
    with open(path, "r", encoding="utf-8") as fh:
        return json.load(fh)


def v3(n):
    check("v3-domain", n != 0, "v3(0) undefined in this gate")
    n, e = abs(n), 0
    while n % 3 == 0:
        n //= 3
        e += 1
    return e


def expected_basis_factor():
    """2*4^(i+1-8) as reduced [num, den] pairs, i = 0..13 (2.1)."""
    out = []
    for i in range(14):
        e = 2 * i - 13           # value = 2^e
        out.append([2 ** e, 1] if e >= 0 else [1, 2 ** (-e)])
    return out


def validate_coleman(c):
    """audit_prep 2.1/2.2 + 3 (finite content) + exec 3.2 asserts."""
    # Schema / shape scalars.
    check("schema", c.get("schema") == "coleman_d0/v2",
          "schema %r" % c.get("schema"))
    for key, want in (("t", 8), ("p", 3), ("genus", 7),
                      ("prec", PREC), ("guard_prec", GUARD),
                      ("kernel_dim", 13),
                      ("D0_log_scaling_exponent", 1),
                      ("D0_log_min_valuation", -1),
                      ("alpha0_hol_pass_rows", 1)):
        check("scalar-" + key, c.get(key) == want,
              "%s = %r, want %r" % (key, c.get(key), want))
    check("branch", c.get("branch") == "A", "branch %r" % c.get("branch"))
    check("ortho-flag", c.get("ortho_mod_ok") is True, "ortho_mod_ok")
    check("guard-stable", c.get("guard_stable") is True, "guard_stable")
    # kernel_dim = 13 = 2g-1 (D0-log) is NOT Selmer kerDim = 3;
    # conflating them voids the sheet (2.2). Selmer side checked in
    # validate_selmer_q; here only the export's own summary.
    sel = c.get("selmer") or {}
    check("export-selmer", sel.get("kerDim") == 3
          and sel.get("threshold") == 5,
          "export selmer summary %r" % sel)

    # Basis factor: provenance, never re-apply (2.1). The validator
    # skips the length-14 [num, den] shape, so this pin is load-bearing.
    bf = c.get("basis_factor")
    check("basis-factor-shape",
          isinstance(bf, list) and len(bf) == 14
          and all(isinstance(pr, list) and len(pr) == 2
                  and all(isinstance(x, int) for x in pr) for pr in bf),
          "basis_factor not 14 [num, den] int pairs: %r" % (bf,))
    check("basis-factor-values", bf == expected_basis_factor(),
          "basis_factor %r != 2*4^(i+1-8) table" % (bf,))
    check("basis-factor-endpoints",
          bf[0] == [1, 8192] and bf[13] == [8192, 1],
          "endpoints %r / %r" % (bf[0], bf[13]))
    for num, den in bf:
        # Powers of 2, hence 3-adic units: rescaling cannot create or
        # destroy primitivity; only the code trace discriminates.
        check("basis-factor-unit",
              num % 3 != 0 and den % 3 != 0
              and num & (num - 1) == 0 and den & (den - 1) == 0,
              "basis factor %r not a power-of-2 unit pair" % ([num, den],))

    # D0 row and pivot (2.2).
    row = c.get("D0_log_row_mod")
    check("d0-row", row == D0_ROW, "D0_log_row_mod %r" % (row,))
    check("d0-row-range", all(0 <= x < MOD for x in row),
          "D0 entry outside [0, 59049)")
    check("pivot", row[PIVOT_IDX] == PIVOT and PIVOT % 3 == 2
          and math.gcd(PIVOT, MOD) == 1,
          "pivot D0[13] = %r, want unit 44465 = 2 mod 3" % row[PIVOT_IDX])

    # Named row = kernel row 0 verbatim (2.2). Weighted shadows are
    # refused outright before the dot is even consulted.
    named = c.get("named_gate_row") or {}
    alpha_full, alpha_hol = named.get("alpha_full"), named.get("alpha_hol")
    check("alpha-full-shape",
          isinstance(alpha_full, list) and len(alpha_full) == 14,
          "alpha_full %r" % (alpha_full,))
    check("weighted-shadow", alpha_full[13] not in WEIGHTED_SHADOWS,
          "last entry %r is a weighted shadow (factor re-applied or "
          "inverted); convention regression, refuse outright"
          % alpha_full[13])
    check("alpha-full", alpha_full == ALPHA_FULL,
          "alpha_full %r" % (alpha_full,))
    check("alpha-hol", alpha_hol == ALPHA_HOL
          and alpha_hol == alpha_full[:7],
          "alpha_hol %r not the length-7 prefix" % (alpha_hol,))
    check("named-row-meta",
          named.get("basis_row_index") == 0 and named.get("K") == PREC
          and named.get("mode") == "mod"
          and named.get("combo_coeffs") == [1] + [0] * 12,
          "named_gate_row meta %r" % (named,))
    # alpha0 read from the pinned export, not hard-coded (section 3);
    # mutation 5 (alpha0 1 -> 3) must bind against alpha0_unit.
    check("alpha0", alpha_full[0] == 1 and alpha_hol[0] == 1
          and 1 % 3 != 0, "alpha0 not the unit 1")
    check("shadow-valuation",
          v3(row[0]) == 3 and SHADOW == 3 ** 3 * 740 and 740 % 3 != 0,
          "v3(40554) / 19980 = 3^3*740 pin broken")

    # Raw dot and shadow discrimination (2.1/2.2), recomputed here.
    dot = sum(a * b for a, b in zip(alpha_full, row)) % MOD
    check("raw-dot", dot == 0, "raw dot mod 59049 = %d" % dot)
    check("dot-form", (row[0] + SHADOW * PIVOT) % MOD == 0,
          "40554 + 19980*44465 mod 59049 != 0")
    for bad, want in ((49707, 58239), (11880, 32400), (19981, 44465)):
        got = (row[0] + bad * PIVOT) % MOD
        check("shadow-control", got == want and got != 0,
              "control c=%d gives %d, want nonzero %d" % (bad, got, want))
    # Truncation control: length-7 hol dot = 40554, nonzero. The full
    # length-14 row is load-bearing; length-7 truncation into a log
    # cert, vacuous genCount=0 fill, kerDim=3 as rank bound, and a
    # second kernel row without its own C1 are all forbidden (2.2).
    hol_dot = sum(a * b for a, b in zip(alpha_hol, row[:7])) % MOD
    check("truncation-control", hol_dot == 40554 and hol_dot != 0,
          "length-7 hol dot = %d" % hol_dot)

    # Kernel RREF: 13 rows, identity on cols 0..12, col 13 free, each
    # free entry exactly -D0[r]*D0[13]^-1 mod 59049; full kernel of
    # the exported row, not a sub-basis (2.2). Transcribed only if an
    # ortho-of-basis claim is made -- default: not transcribed.
    ker = c.get("kernel_basis_full_mod")
    check("kernel-shape",
          isinstance(ker, list) and len(ker) == 13
          and all(isinstance(r, list) and len(r) == 14 for r in ker),
          "kernel_basis_full_mod not 13x14")
    inv_pivot = pow(PIVOT, -1, MOD)
    for r, krow in enumerate(ker):
        check("kernel-rref",
              krow[:13] == [1 if j == r else 0 for j in range(13)],
              "kernel row %d not RREF identity on cols 0..12" % r)
        check("kernel-free-entry",
              krow[13] == (-row[r] * inv_pivot) % MOD,
              "kernel row %d free entry %r" % (r, krow[13]))
        check("kernel-ortho",
              sum(a * b for a, b in zip(krow, row)) % MOD == 0,
              "kernel row %d plain dot nonzero" % r)
    check("named-is-kernel-row0", ker[0] == alpha_full,
          "named row is not kernel row 0 verbatim")

    # P0 gate field, finite content (section 3): discharged on the
    # alpha0-unit disjunct; c_e Newton polygon not computed and not
    # needed on this disjunct; j0 criterion not used, insufficient
    # alone. A polygon requirement is a new CAS slot + re-issued
    # sheet, never silently absorbed here.
    check("p0-per-row",
          c.get("alpha0_hol_mod3_per_basis_row") == [1] + [0] * 12,
          "alpha0_hol_mod3_per_basis_row %r"
          % c.get("alpha0_hol_mod3_per_basis_row"))
    check("p0-status", c.get("gate_status") == "PASS_ALPHA0_UNIT",
          "gate_status %r" % c.get("gate_status"))
    check("p0-disks", c.get("gate_disks") == GATE_DISKS,
          "gate_disks %r" % c.get("gate_disks"))
    check("p0-reason", c.get("gate_disks_reason") == GATE_REASON,
          "gate_disks_reason %r" % c.get("gate_disks_reason"))
    # membership still reads Stage-1 until the exec section 5 pass;
    # the P0 field does not upgrade it.
    check("membership-stage1",
          str(c.get("membership", "")).startswith("Stage-1"),
          "membership %r" % c.get("membership"))


def validate_selmer_q(s, q):
    """Exec 3.2 Selmer/q asserts + Gate T hash chain."""
    for key, want in (("t", 8), ("genus", 7), ("threshold", 5),
                      ("kerDim", 3), ("kerDimUpper", 3),
                      ("isoUsed", 0), ("depUsed", 0)):
        check("selmer-" + key, s.get(key) == want,
              "%s = %r, want %r" % (key, s.get(key), want))
    check("selmer-d0coords", s.get("d0Coords") == [1, 0, 1],
          "d0Coords %r" % s.get("d0Coords"))
    prov = s.get("provenance") or {}
    check("selmer-certify",
          prov.get("certifyMode") == 2 and prov.get("certifyResult") == 1,
          "certifyMode/Result %r/%r (unconditional via bnfcertify=1)"
          % (prov.get("certifyMode"), prov.get("certifyResult")))
    hdr = q.get("header") or {}
    check("q-hash-chain", hdr.get("selmer_json_sha256") == PINS[SELMER],
          "q header selmer_json_sha256 %r != v3 pin (Gate T)"
          % hdr.get("selmer_json_sha256"))
    check("q-cond2", q.get("cond2") is True
          and q.get("cond2_tag") == "q_computed",
          "cond2/tag %r/%r" % (q.get("cond2"), q.get("cond2_tag")))
    check("q-halving", hdr.get("N_pair") == [1280, 1290]
          and q.get("depth") == 4 and hdr.get("depth_cap") == 40
          and hdr.get("constancy_at_mod") == 4
          and hdr.get("iso_used") == 0 and hdr.get("t") == 8,
          "halving header drift: N_pair=%r depth=%r cap=%r"
          % (hdr.get("N_pair"), q.get("depth"), hdr.get("depth_cap")))


# --------------------------------------------------------------------------
# Emission: finite layer (exec 3.2). Prelude-only, minimal imports (none),
# decide +kernel only. Forbidden in the emitted file: native_decide,
# sorry/admit/axiom/macro/syntax/elab/attribute/#-commands (the axiom
# scratch file is separate, exec 4.1), wholesale Mathlib import,
# length-7 log-cert truncation, vacuous fills, weighted shadows.
# --------------------------------------------------------------------------

FORBIDDEN = ("native_decide", "sorry", "admit", "axiom", "macro",
             "syntax", "elab", "attribute", "#print", "#check",
             "#eval", "import Mathlib", "ColemanLogCertA3", "genCount",
             "49707", "11880")


def lean_int_list(xs):
    return "[" + ", ".join(str(x) for x in xs) + "]"


def emit_header():
    lines = [
        "/-",
        "  H2 t8 Coleman promotion -- FINITE LAYER ONLY (exec 3.2).",
        "  GENERATED by drafts/gen_t8_promotion.py; do not hand-edit.",
        "  Refuse-to-emit asserts: drafts/t8_promotion_audit_prep.md",
        "  sections 1-3 + drafts/t8_promotion_exec.md section 3.2.",
        "  Regeneration from the pinned inputs is byte-identical",
        "  (--check). No timestamps; hashes only.",
        "",
        "  Ceiling: both halves landed, promotion owed. This file is",
        "  finite data only -- not promotion, not true-Ann, not",
        "  \"t8 closed\", H2 open. The fused labelled field (exec 3.3)",
        "  and assembly corollary are NOT in this emission: main-",
        "  supplied label text (L1, L3, S1a, S1b, S1c, shape pins;",
        "  L2 cited from drafts/t8_basis_code_audit.md) and the B1/B2",
        "  disposition are still owed. One normalisation a0 = 1 is",
        "  shared by shape, vanishes, and P0; any rescale of alpha",
        "  is a new sheet.",
        "",
        "  P0 gate discharged via alpha0-unit (alpha0_hol_mod3=1,",
        "  unique pass row); c_e Newton polygon not computed and not",
        "  needed on this disjunct; j0 criterion not used and",
        "  insufficient alone. Gate disks: known_y0_W1, known_y0_W-1",
        "  (slice y=0 mod 12 lands only in y=0 mod 3 disks; y=1 pair",
        "  and y=2 ramified disk slice-disjoint). One row gates both",
        "  disks. Per-centre lead signs c1 = +1 / -1 asserted here",
        "  (finite check is sign-insensitive; the pin is theory);",
        "  c0 = 0 exactly at both centres. P0 pass alone is",
        "  necessary-not-sufficient, not promotion.",
        "",
        "  Shadow: c = 19980 is the mod 3^10 shadow only (raw dot,",
        "  basis factor folded into the D0 row once, never",
        "  re-applied; exporter coleman_t8_export_fix.py L311-313,",
        "  L322-328, L223-225, L207-210). Residual Sage-basis pin:",
        "  X^i dX/(2V) is a repo pin; a common factor-2 error cancels",
        "  in c, only a per-index discrepancy could move the shadow,",
        "  none indicated. Exact c := -L0/L13 is asserted by the",
        "  fused field, not constructed in Lean from the shadow.",
        "",
        "  Input pins (sha256, audit_prep section 1):",
    ]
    for rel in (COLEMAN, SELMER, QEXPORT,
                "drafts/h2_stoll_cond2_bridge.lean",
                "h2_coleman_branchA_p3_bridge.lean"):
        lines.append("  - %s" % rel)
        lines.append("    %s" % PINS[rel])
    lines += ["-/", ""]
    return lines


def emit_finite():
    lines = emit_header()
    lines += [
        "namespace GoormaghtighH2T8Promotion",
        "",
        "/-- Full length-14 alpha row, mod 3^10 shadow coordinates.",
        "    Last entry is the mod 3^10 shadow c, nothing exact. -/",
        "def alphaFull8 : List Int := " + lean_int_list(ALPHA_FULL),
        "",
        "/-- Holomorphic length-7 prefix of `alphaFull8`. -/",
        "def alphaHol8 : List Int := " + lean_int_list(ALPHA_HOL),
        "",
        "/-- D0 Coleman log row mod 3^10 (common-scalar scaled;",
        "    scaling exponent 1, min valuation -1). Length 14 is",
        "    load-bearing: the length-7 dot is 40554, nonzero. -/",
        "def d0LogRow8 : List Int := " + lean_int_list(D0_ROW),
        "",
        "def pivotIndex8 : Nat := 13",
        "def prec8 : Nat := 10",
        "",
        "/-- P0 gate disks (finite transcription; see header). -/",
        "def p0GateDisks8 : List String :=",
        "  [\"known_y0_W1\", \"known_y0_W-1\"]",
        "",
        "/-- Per-centre lead coefficients [c0, c1]; signs pinned. -/",
        "def leadCoeffsZeroZero8 : List Int := " + lean_int_list(LEAD_ZERO_ZERO),
        "def leadCoeffsZeroNegOne8 : List Int := "
        + lean_int_list(LEAD_ZERO_NEG_ONE),
        "",
        "theorem alphaFull8_length : alphaFull8.length = 14 := by",
        "  decide +kernel",
        "",
        "theorem alphaHol8_length : alphaHol8.length = 7 := by",
        "  decide +kernel",
        "",
        "theorem alphaHol8_prefix : alphaFull8.take 7 = alphaHol8 := by",
        "  decide +kernel",
        "",
        "/-- Full length-14 raw dot vanishes mod 3^10. Equivalent form:",
        "    40554 + 19980 * 44465 = 0 (mod 59049); quote this one. -/",
        "theorem ortho_mod_3pow10 :",
        "    (alphaFull8.zip d0LogRow8).foldl",
        "      (fun acc p => acc + p.1 * p.2) 0 % 59049 = 0 := by",
        "  decide +kernel",
        "",
        "theorem ortho_mod_3pow10_form :",
        "    (40554 + 19980 * 44465) % 59049 = 0 := by",
        "  decide +kernel",
        "",
        "/-- Unit pivot: the mod 3^10 shadow residue is unique. -/",
        "theorem pivot_unit : ¬ (3 : Int) ∣ 44465 := by",
        "  decide +kernel",
        "",
        "/-- P0 finite content: alpha0 = 1 is a 3-adic unit.",
        "    Mutation alpha0 1 -> 3 must fail here. -/",
        "theorem alpha0_unit : ¬ (3 : Int) ∣ 1 := by",
        "  decide +kernel",
        "",
        "theorem lead_zeroZero :",
        "    leadCoeffsZeroZero8 = [0, 1] ∧ ¬ (3 : Int) ∣ 1 := by",
        "  decide +kernel",
        "",
        "theorem lead_zeroNegOne :",
        "    leadCoeffsZeroNegOne8 = [0, -1] ∧ ¬ (3 : Int) ∣ (-1) := by",
        "  decide +kernel",
        "",
        "/-- Truncation control: the length-7 hol dot does not vanish,",
        "    so the full length-14 row cannot be truncated away. -/",
        "theorem hol_dot_ne_zero :",
        "    (alphaHol8.zip (d0LogRow8.take 7)).foldl",
        "      (fun acc p => acc + p.1 * p.2) 0 % 59049 = 40554 := by",
        "  decide +kernel",
        "",
        "end GoormaghtighH2T8Promotion",
        "",
    ]
    text = "\n".join(lines)
    for bad in FORBIDDEN:
        check("forbidden-shape", bad not in text,
              "emitted text contains forbidden %r" % bad)
    return text


def _extract_block(text, kind, name):
    """Extract one top-level def/theorem block (to first blank line)
    from the pinned cond2 bridge; no hand-copied tables."""
    import re
    m = re.search(r"(?m)^%s %s\b" % (kind, re.escape(name)), text)
    check("cond2-extract", m is not None,
          "%s %s not in pinned bridge" % (kind, name))
    rest = text[m.start():]
    block = rest.split("\n\n", 1)[0].rstrip()
    check("cond2-extract-shape", block.startswith(kind + " " + name),
          "extracted block for %s malformed" % name)
    # lane116 audit guards: blank-line truncation must not pass
    # silently (the lane115 verifier used the same split, so a
    # truncated block would have agreed with itself).
    check("cond2-extract-brackets",
          block.count("[") == block.count("]")
          and block.count("(") == block.count(")"),
          "extracted block for %s bracket-unbalanced" % name)
    if kind == "theorem":
        check("cond2-extract-proof", "decide +kernel" in block,
              "extracted theorem %s lacks its proof" % name)
    tail = rest[len(block):].lstrip("\n")
    check("cond2-extract-boundary",
          not tail[:1].isspace() or tail.startswith("/--")
          or tail.startswith("/-"),
          "extracted block for %s may be truncated at a blank "
          "line inside the declaration" % name)
    return block


FUSED_BODY = r"""
/-! ## Fused labelled certificate (exec 3.3, lane116 scope copy)

Numerals (swarm96 order, m/vKnownDim/jetRank banked swarm99/109):
t=8 p=3 g=7 rSel=3 rKnown=1 delta=0 deltaR=2 vKnownDim=6 e=1
jetRank=1 gateE=1 V=0 m=374, gate alpha0-unit. rKnown=1 is the
known class D0; its rank citation is row 98, owed at emission.
coeffVal 0 is a dummy 0 (c0 = 0 exactly, valuation infinite, no
Nat value), consumed nowhere, never quoted as a valuation.
Consumption honesty (lane116 audit): no_slice_point8_of_fused
consumes ONLY annihilator_vanishes_of_stoll_t8 + series_shape
(+ SlicePoint8 hy2000/hmod). The six label fields, p0_gate_t8,
tail_beats, cond2_t8/excluded and the finite ortho shadow are
provenance/gate records, NOT consumed by the corollary;
series_shape already assumes the unit c1 and the (y*3) tail
that the alpha0-unit polygon gate is meant to justify. Mutating
gateE/alpha0 therefore cannot break the corollary, only the
finite/gate theorems. value and coeffValRaw are uninterpreted
parameters: nothing here ties them to alphaFull8/d0LogRow8 or
to actual series coefficients; that binding is the labelled
discharge (package layer), not this emission. -/

def rKnown8 : Nat := 1

/-- Coefficient valuations with the index-0 dummy made explicit:
    the raw function supplied by a discharge is read only at
    indices >= 1. -/
def coeffVal8 (v : Nat -> Nat) : Nat -> Nat :=
  fun m => if m = 0 then 0 else v m

theorem coeffVal8_zero_dummy (v : Nat -> Nat) :
    coeffVal8 v 0 = 0 := rfl

theorem coeffVal8_one (v : Nat -> Nat) :
    coeffVal8 v 1 = v 1 := rfl

theorem fused_numerals :
    rKnown8 = 1 /\ (8 : Nat) = 7 + 1 /\ (2 : Nat) = 3 - 1
      /\ (6 : Nat) <= 7 /\ (1 : Nat) <= 1 /\ 1 + 2 < 6
      /\ (1 : Nat) <= 374 := by
  decide +kernel

/-- Alpha0 binding (lane116 audit): the finite alpha0_unit is
    the literal not-3-dvd-1 and does not mention the alpha row,
    so mutation alphaFull8[0] 1 -> 3 would not fail it (the
    ortho dot would). This theorem binds the gate to the row
    heads; mutating either head to 3 fails here. -/
theorem alpha0_unit_bound :
    alphaFull8.head? = some 1 /\ alphaHol8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1 := by
  decide +kernel

/-- Repunit for the t8 endgame equation, recursive so the
    statement below needs no big-operator import. -/
def repunit8 : Nat -> Nat -> Nat
  | _, 0 => 0
  | y, n + 1 => y * repunit8 y n + 1

/-- A putative t8 slice point: y = 0 mod 12, y > 2000, on
    x^2 + x + 1 = repunit y 16. Rational slice points with
    y <= 2000 are not this type, x is Nat (negative-x points
    excluded), and no disk/centre field is carried: which of
    the two y=0 mod 3 centres a point lies in, hence the c1
    sign, is inside the labelled series_shape, not here. The
    vanishes field below is stated at this consumed strength
    only; CurveSolA3 8 wiring is a separate gate. -/
structure SlicePoint8 where
  x : Nat
  y : Nat
  hy2000 : 2000 < y
  hmod : y % 12 = 0
  heq : x ^ 2 + x + 1 = repunit8 y 16

/-- Fused t8 certificate. The six Prop parameters are the
    adopted labels L1, L3, S1a, S1b, S1c, shape (OBLIGATIONS
    section 12 rows 87-92; L2 audited and cited in the header,
    not a field), supplied by whoever instantiates this
    structure: no instance is constructed here, and supplying
    an empty proposition for a label is a shape defect the
    instantiation header must not commit. `value` is the
    integer series-value packaging of the exact row
    alpha = omega_0 + c * omega_13, c asserted exact in the
    labels, shadow c = 19980 mod 3^10 only; one normalisation
    a0 = 1 is shared by shape, vanishes, and the P0 gate.
    Citations in order: t8_exact_lift.md sections 2-4
    (L1-L3, L2 exporter pointers L311-313 / L322-328 /
    L207-210, residual Sage-basis pin, common factor-2 cancels
    in c); S1a/S1b/S1c; cond2 q_computed prod N=1280/1290
    verifier ok=1, finite part copied below as cond2_t8 and
    cond2_t8_excluded; unconditional via certify,
    isoUsed=0, depUsed=0; shape pins (two known y=0 mod 3
    disks, lead c1 = +1 / -1 per centre, c0 = 0 exactly);
    P0 alpha0-unit disjunct, polygon not computed, j0 unused.
    Ceiling: C1-slice vanishing modulo rows 87-97 plus row 98
    (rKnown/coeffVal) owed; not t8 closed, H2 open. -/
structure T8FusedCert
    (L1 L3 S1a S1b S1c ShapeTheory : Prop)
    (value : SlicePoint8 -> Int)
    (coeffValRaw : Nat -> Nat) where
  l1 : L1
  l3 : L3
  s1a : S1a
  s1b : S1b
  s1c : S1c
  shape_theory : ShapeTheory
  /-- The fused field (row 94): exact-row vanishing on the
      slice, at the consumed integer packaging. Labelled
      hypothesis field, not proved here and not the bare
      mod-3^10 congruence (that is ortho_mod_3pow10 above). -/
  annihilator_vanishes_of_stoll_t8 :
    forall s : SlicePoint8, value s = 0
  /-- Series shape (row 92, C2 side): per slice point the
      value is c0 + c1 * y + y^2 * K + (y * 3) * K' with
      c0 = 0 exactly and c1 = +1 or -1 by disk. The tail
      factor (y * 3) is load-bearing. -/
  series_shape :
    forall s : SlicePoint8, exists c1 K K' : Int,
      (c1 = 1 \/ c1 = -1)
        /\ value s = 0 + c1 * (s.y : Int)
            + (s.y : Int) ^ 2 * K + ((s.y : Int) * 3) * K'
  /-- P0 gate (row 95), alpha0-unit disjunct: finite lead
      data plus the identification coeffVal 1 = 0 in the
      pinned normalisation. The finite conjuncts alone are
      p0_gate_t8_finite below; the identification is the
      labelled half. P0 alone is not promotion. -/
  p0_gate_t8 :
    leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1]
      /\ alphaFull8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1
      /\ coeffVal8 coeffValRaw 1 = 0
  /-- Tail dominance beyond the alpha0-unit horizon
      (gateE = 1, V = 0): every later coefficient valuation
      beats 0. Labelled; the checked range inside the
      horizon is empty (checked_range_empty_t8). -/
  tail_beats :
    forall m : Nat, 1 < m -> 0 < coeffVal8 coeffValRaw m

/-- Finite half of the P0 gate, proved from the finite layer.
    Mutation alphaFull8[0] 1 -> 3 must fail the third conjunct
    (lane116: previously the literal not-3-dvd-1 only). -/
theorem p0_gate_t8_finite :
    leadCoeffsZeroZero8 = [0, 1]
      /\ leadCoeffsZeroNegOne8 = [0, -1]
      /\ alphaFull8.head? = some 1
      /\ ¬ (3 : Int) ∣ 1 := by
  exact ⟨rfl, rfl, rfl, alpha0_unit⟩

/-- Empty checked range at gateE = 1, V = 0, horizon 1. -/
theorem checked_range_empty_t8 (v : Nat -> Nat) :
    forall m : Nat, 1 < m -> m <= 1 -> 0 < coeffVal8 v m := by
  intro m h1 h2
  omega

/-- Assembly corollary: no t8 slice point, modulo the fused
    certificate fields. Single-row route; the bracket is
    c1 mod 3, a unit, and y is a nonzero multiple of 3. -/
theorem no_slice_point8_of_fused
    {L1 L3 S1a S1b S1c ShapeTheory : Prop}
    {value : SlicePoint8 -> Int}
    {coeffValRaw : Nat -> Nat}
    (cert : T8FusedCert L1 L3 S1a S1b S1c ShapeTheory
      value coeffValRaw)
    (s : SlicePoint8) : False := by
  obtain ⟨c1, K, K', hc1, hshape⟩ := cert.series_shape s
  have hvan := cert.annihilator_vanishes_of_stoll_t8 s
  have hy3 : (3 : Int) ∣ (s.y : Int) := by
    have h := s.hmod
    omega
  have hy0 : (s.y : Int) ≠ 0 := by
    have h := s.hy2000
    omega
  have hc1u : ¬ (3 : Int) ∣ c1 := by
    rcases hc1 with rfl | rfl
    · decide +kernel
    · decide +kernel
  rw [hvan] at hshape
  have hfact : (s.y : Int)
      * (c1 + (s.y : Int) * K + 3 * K') = 0 := by
    -- lane116 audit: rw [<- hshape] here cannot fire, the
    -- unfolded RHS of hshape is not syntactically present in
    -- the factored goal; calc through it instead.
    calc (s.y : Int) * (c1 + (s.y : Int) * K + 3 * K')
        = 0 + c1 * (s.y : Int) + (s.y : Int) ^ 2 * K
            + ((s.y : Int) * 3) * K' := by ring
      _ = 0 := hshape.symm
  rcases mul_eq_zero.mp hfact with hy | hbracket
  · exact hy0 hy
  · apply hc1u
    obtain ⟨q, hq⟩ := hy3
    refine ⟨-(q * K + K'), ?_⟩
    have h1 : c1 = -((s.y : Int) * K + 3 * K') := by
      linarith [hbracket]
    rw [h1, hq]
    ring
"""


def emit_fused(root):
    """Exec 3.3 fused labelled field + assembly corollary.

    lane116 scope-copy implementation (audit of lane115:
    hfact rw defect, alpha0 binding, label digests, import
    scan tightening, extraction guards, consumption honesty).
    Labels are cited by
    OBLIGATIONS row, not embedded verbatim: the adopted label
    prose contains FORBIDDEN substrings, and the scan stays
    whole-file (swarm116 decision (a)); dropping scan entries
    would be a shape defect. cond2_t8 bodies are extracted
    from the pinned bridge at emit time (build_mechanism:
    standalone copy, no cross-file import), never hand-copied.
    No TrueAnnihilatorPackage terms here: that layer (15 Prop
    parameters, two disks) is a separate main decision; this
    emission is the exec 3.3 single-row fused cert only.
    """
    missing = [k for k, v in list(MAIN_LABELS.items())
               + list(MAIN_DECISIONS.items())
               if not (isinstance(v, str) and v.strip())]
    check("labels-missing", not missing,
          "labels/decisions missing or empty: %s" % missing)
    check("fused-numerals", 1 + 2 < 6 and 2 == 3 - 1 and 6 <= 7,
          "promotion arithmetic broken")
    with open(os.path.join(root, "drafts/h2_stoll_cond2_bridge.lean"),
              encoding="utf-8") as fh:
        bridge = fh.read()
    cond2_blocks = [
        _extract_block(bridge, "def", name)
        for name in ("xorVec", "combo", "allCoeffs", "zero17",
                     "sigmaCols8", "sigmaD0_8", "qSet8")
    ] + [
        _extract_block(bridge, "theorem", name)
        for name in ("cond2_t8", "cond2_t8_excluded")
    ]
    finite = emit_finite()
    body = finite.split("namespace GoormaghtighH2T8Promotion\n", 1)[1]
    body = body.rsplit("\nend GoormaghtighH2T8Promotion", 1)[0]
    header = [
        "/-",
        "  H2 t8 Coleman promotion -- FUSED LAYER (exec 3.3),",
        "  lane116 scope copy, UNCHECKED. GENERATED; do not",
        "  hand-edit. Finite body below is byte-identical to",
        "  the exec 3.2 finite layer; cond2_t8 /",
        "  cond2_t8_excluded bodies are standalone copies",
        "  extracted from the pinned cond2 bridge (sha in",
        "  pins), no cross-file import.",
        "",
        "  Labels L1/L3/S1a/S1b/S1c/shape and decisions",
        "  (OBLIGATIONS section 12 rows 87-97, all OPEN) are",
        "  cited by row, not embedded verbatim: label prose",
        "  trips the forbidden-shape scan, which stays",
        "  whole-file. Presence only; no label is discharged",
        "  by this emission. Row 98 (rKnown/coeffVal) owed",
        "  at emission; rKnown=1, coeffVal 0 dummy, m=374,",
        "  vKnownDim=6, jetRank=1 recorded in the fused body.",
        "",
        "  Ceiling: promotions=0, true_ann=0, t8 not closed,",
        "  H2 open, shadow c=19980 mod 3^10 only, nothing",
        "  uploadable. No package terms in this emission.",
        "  Label/decision texts are bound by sha256 digest",
        "  (labelDigests8 below), not embedded: an instantiation",
        "  quoting different label text must not reuse this file.",
        "  Corollary consumes vanishes + series_shape only;",
        "  gate/labels/cond2 are provenance (see fused body).",
        "  Imports are minimal tactic imports only; the",
        "  forbidden scan is line-exact for wholesale",
        "  Mathlib import in fused mode (recorded).",
        "  Input pins (sha256):",
    ]
    for rel in (COLEMAN, SELMER, QEXPORT,
                "drafts/h2_stoll_cond2_bridge.lean",
                "h2_coleman_branchA_p3_bridge.lean"):
        header.append("  - %s" % rel)
        header.append("    %s" % PINS[rel])
    header += ["-/", "",
               "import Mathlib.Tactic.Ring",
               "import Mathlib.Tactic.Linarith", "",
               "namespace GoormaghtighH2T8Promotion", ""]
    text = "\n".join(header) + body + "\n"
    text += ("\n/-! ## cond2 finite layer, standalone copy from the"
             "\n    pinned bridge; S1b is the labelled half. -/\n\n")
    text += "\n\n".join(cond2_blocks) + "\n"
    digests = []
    for group in (MAIN_LABELS, MAIN_DECISIONS):
        for key in sorted(group):
            digests.append(
                '    ("%s", "%s")'
                % (key, hashlib.sha256(
                    group[key].encode("utf-8")).hexdigest()))
    text += ("\n/-- sha256 digests of the adopted label/decision"
             "\n    texts (OBLIGATIONS rows 87-97), binding this"
             "\n    emission to that exact prose without embedding"
             "\n    it (forbidden-shape scan stays whole-file). -/"
             "\ndef labelDigests8 : List (String × String) := [\n"
             + ",\n".join(digests) + "\n  ]\n")
    text += FUSED_BODY
    text += "\nend GoormaghtighH2T8Promotion\n"
    for bad in FORBIDDEN:
        if bad == "import Mathlib":
            # Scan-scope decision (recorded, swarm116 trap 3):
            # the substring also bans minimal tactic imports,
            # which exec 3.3 allows; wholesale import is the
            # defect. lane116 tightening: line-exact was evadable
            # ("import Mathlib -- x", trailing space); now every
            # import line must be one of the two allowed tactic
            # imports exactly. Finite mode scan unchanged.
            import re as _re
            allowed = {"import Mathlib.Tactic.Ring",
                       "import Mathlib.Tactic.Linarith"}
            bad_imports = [
                ln for ln in text.splitlines()
                if _re.match(r"\s*import\b", ln)
                and ln.strip() not in allowed]
            check("forbidden-shape", not bad_imports,
                  "fused text has disallowed imports %r"
                  % bad_imports)
            continue
        check("forbidden-shape", bad not in text,
              "fused text contains forbidden %r" % bad)
    for bad in (":= True", "trivial"):
        check("vacuous-shape", bad not in text,
              "fused text contains vacuous shape %r" % bad)
    for name in ("annihilator_vanishes_of_stoll_t8", "p0_gate_t8",
                 "cond2_t8", "cond2_t8_excluded",
                 "no_slice_point8_of_fused", "ortho_mod_3pow10"):
        check("fused-present", name in text, "%s absent" % name)
    return text


def atomic_write(path, text):
    directory = os.path.dirname(os.path.abspath(path))
    fd, tmp = tempfile.mkstemp(dir=directory, prefix=".gen_t8_",
                               suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text)
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=None,
                    help="repo root (default: parent of drafts/)")
    ap.add_argument("--coleman", default=None)
    ap.add_argument("--selmer", default=None)
    ap.add_argument("--q", default=None)
    ap.add_argument("--out", default="drafts/h2_coleman_t8_promotion.lean")
    ap.add_argument("--finite-only", action="store_true",
                    help="emit exec 3.2 finite layer only (Check A)")
    ap.add_argument("--check", action="store_true",
                    help="regenerate and diff vs --out; never writes")
    args = ap.parse_args(argv)

    root = args.root or os.path.dirname(
        os.path.dirname(os.path.abspath(__file__)))
    try:
        verify_pins(root)
        coleman = load_pinned_json(root, COLEMAN, args.coleman)
        selmer = load_pinned_json(root, SELMER, args.selmer)
        qexport = load_pinned_json(root, QEXPORT, args.q)
        validate_coleman(coleman)
        validate_selmer_q(selmer, qexport)
        text = emit_finite() if args.finite_only else emit_fused(root)
    except Refuse as exc:
        print("REFUSE %s" % exc, file=sys.stderr)
        return 1

    out = args.out if os.path.isabs(args.out) else os.path.join(root, args.out)
    if args.check:
        if not os.path.isfile(out):
            print("CHECK FAIL: %s does not exist" % out, file=sys.stderr)
            return 1
        with open(out, "r", encoding="utf-8") as fh:
            current = fh.read()
        if current != text:
            diff = difflib.unified_diff(
                current.splitlines(True), text.splitlines(True),
                fromfile=out, tofile="regenerated")
            sys.stderr.writelines(list(diff)[:200])
            print("CHECK FAIL: drift vs %s" % out, file=sys.stderr)
            return 1
        print("CHECK OK byte-identical: %s" % out)
        return 0
    atomic_write(out, text)
    print("WROTE %s (%s; promotion still owed)"
          % (out, "finite layer only" if args.finite_only
             else "fused layer, UNCHECKED lane116 scope copy"))
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer (swarm71 2/10, skeleton only; author did not run it)
# - Trouble: a generator skeleton written before label text exists
#   tempts its author to improvise the fused field so the file looks
#   complete. Rule applied: MAIN_LABELS/MAIN_DECISIONS default None
#   and emit_fused() refuses naming every owed item; --finite-only is
#   the only emitting path, and its header states the ceiling.
#   Expected effect: staffing gap is a loud refusal, not prose drift.
# - Trouble: pin tables decay into copy-forward ritual (audit_prep
#   friction). Rule applied: verify_pins() recomputes all 18 hashes
#   at generation time and refuses on drift; override JSON paths must
#   still hash to the pin. Expected effect: mismatch stops emission.
# - Trouble: basis-factor shape is skipped by the existing validator,
#   so it is easy to leave unasserted here too. Rule applied: exact
#   14-pair table, endpoints, and power-of-2 unit checks are explicit
#   gates, and weighted shadows refuse before the dot is consulted.
#   Expected effect: convention regression cannot pass as a dot fail.
# - Guessed: namespace, theorem/data names beyond exec 3.2's list,
#   foldl dot form, lead-coeff def names (main pins at staffing;
#   lead_spec source is a MAIN_DECISIONS entry, not assumed).
#   Measured: nothing -- not run, per brief. All values inherited
#   from audit_prep/exec pins and the pinned JSON shapes.
#
# Friction footer (swarm72 1/10, post-t4 re-pin; author did not run it)
# - Trouble: a bridge landing (t4) silently stales every downstream
#   pin table, and re-pinning on trust would quote a sha nobody
#   recomputed. Rule applied: recompute all 18 pins first; exactly
#   the cond2-bridge pair drifted, the other 16 matched, bridge
#   theorem count recounted at 69 (line-initial `theorem`), and only
#   then were the two pins replaced -- superseded shas deleted, not
#   quoted. Expected effect: re-pin is evidence-backed, and the
#   emitted header picks up the new bridge sha via PINS alone.
# - Guessed: nothing. Counts updated in the Section 1 comment only;
#   no gate logic changed. Measured: sha256 of both artefacts and
#   the 69-theorem count; script itself not run, per brief.
