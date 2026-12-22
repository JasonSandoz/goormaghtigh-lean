#!/usr/bin/env python3
"""Generate drafts/h2_stoll_cond2_bridge.lean (Stoll cond1/cond2 finite layer).

Implements drafts/cond2_bridge_t6t8_design.md section 3: the persisted
generator for the C7/C13 sections and their t6/t8 (Branch A) extension.
Light Python only -- no CAS, no Lean invocation, no git.

Canonical use (once the Branch A q exports land):

    python3 drafts/gen_cond2_bridge.py \
      --c7 drafts/stoll_q_c7_export.json \
      --c13 drafts/stoll_q_c13_export.json \
      --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
      --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
      --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
      --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
      --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
      --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
      --t10 drafts/stoll_q_t10_export.json --t10-selmer drafts/t10_selmer_fast_v3.json \
      --t11 drafts/stoll_q_t11_export.json --t11-selmer drafts/t11_selmer_fast_v3.json \
      --t4-selmer drafts/t4_selmer_fast_v3.json \
      --out drafts/h2_stoll_cond2_bridge.lean
    python3 drafts/gen_cond2_bridge.py --check <same inputs> \
      --out drafts/h2_stoll_cond2_bridge.lean   # diff vs --out, exit != 0 on drift

Refuse-to-emit discipline: every assertion below (numbered A1..A6 after
design section 3) is checked for every curve before anything is written;
any failure exits nonzero and leaves --out untouched (the write itself is
atomic via a temp file in the same directory).  --check never writes.

A selmer file may be passed without its q export (e.g. `--t6-selmer
drafts/t6_selmer_fast_v2.json` alone): that validates the Selmer-side
gates only -- in particular A3, the full-kernel s = kerDim gate that the
vacuous s = 1 v2 exports fail -- prints a summary, and emits nothing.
Conversely a t6/t8 q export without its --t*-selmer is refused, because
A3 cannot be checked from the q export alone.  Exception: t4 is
selmer-only (vacuous im_eq_pi2Gamma, no q export exists or is to be
created): `--t4-selmer` passed alongside at least one q curve joins
the emit (one cond2 theorem + sigmaCols4/sigmaD0_4/zero9, no shape/
cond1/ker/sigmaD0 quintet, no pi2Gamma/testLabels/qSet defs); passed
alone it is still validate-only and emits nothing, and a `--t4` q
export is still hard-refused.  Running the old canonical command
without `--t4-selmer` regenerates the pre-t4 file, so `--check`
against a bridge emitted with t4 FAILs -- drift detection working,
not a bug.

Deterministic output (A6): fixed curve order (C7, C13, t6, t8, t5, C19, t12, t14, t10, t11, t4) regardless
of CLI order, Y in export order (never sorted, never deduplicated), Bool
literals only, no timestamps in the emitted file (hashes only), so
re-running from the same inputs is byte-identical and --check proves it.
The C7/C13 data/theorem sections reproduce the pre-extension file
byte-identically; only the header (which now names this generator) and
any new t6/t8 sections differ (design section 1).

Enlarged-Gamma extension (drafts/swarm105_orbit_cond2_lean_bridge_spec.md
+ drafts/swarm111_t18_cond2_lean_spec.md +
drafts/swarm112_t17_cond2_spec.md, tag
im_eq_pi2Gamma_enlarged, C13 basis D0,D5, t15 basis D0,D3,D6,D9,D15,
t17 basis D0,D3,D11,crack21_deg16,crack30_deg8,
t18 basis D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21_deg14,crack24_deg14):
pass BOTH --c13-enlarged-selmer + --c13-enlarged-orbit and/or
--t15-enlarged-selmer + --t15-enlarged-orbit and/or
--t17-enlarged-selmer + --t17-enlarged-orbit and/or
--t18-enlarged-selmer + --t18-enlarged-orbit (C13/t15 orbit artefact =
drafts/swarm105_orbit_cond2_verify.json, the independent verifier
output; t17 artefact = drafts/lane115_t17_enlarged_verify.json,
schema swarm112_t17_enlarged_verify/v1, independent verifier
drafts/lane115_t17_verify.py, isoUsed 2->0 discharged GHA
51136831968; t18 artefact = drafts/swarm111_t18_orbit_cond2_verify.json,
schema swarm111_t18_enlarged_verify/v1, generated from
drafts/swarm111_t18_enlarged_recompute.py -- independent verifier
still OWED, header says so; Selmer files sha256-pinned in ENLARGED
below and passed in, never transcribed pins) alongside the canonical
q curves.  q is not computed for this route: a supplied
--*-enlarged-q, or a qSet/Y/q_computed field in either enlarged
input, is a labelled refusal (S1b not applicable).  Without the
enlarged flags the output is byte-identical to the pre-extension
bridge; with them only the header and the enlarged sections differ
(C13 reuses sigmaCols13/sigmaD0_13/zero27, zero duplicated defs).
"""

import argparse
import difflib
import hashlib
import json
import os
import sys
import tempfile


class Refuse(Exception):
    """A refuse-to-emit assertion failed; message names the gate."""


# --------------------------------------------------------------------------
# Curve registry.  expected_ker_dim is a frozen spec gate, not data: an
# export whose s (or Selmer kerDim) disagrees is refused for human review
# rather than silently transcribed (design section 3, assertion 3).
# --------------------------------------------------------------------------

CURVES = {
    "c7": dict(
        key="c7", display="C7", suffix="7", infix="c7", t=7, branch="B",
        local_dim=15, expected_ker_dim=1, tag="q_computed_validation",
        grh=False, disk=(8, 4), emit_qset=False, vacuity=True,
        sigma_cols_note=" (= e\u2081\u2081 in testLabels7 coordinates)",
        sigma_d0_note="",
        labels_note=(":\n    a re-export permuting test elements must "
                     "change this list,\n    so stale vectors cannot "
                     "silently typecheck against it"),
    ),
    "c13": dict(
        key="c13", display="C13", suffix="13", infix="c13", t=13, branch="B",
        local_dim=27, expected_ker_dim=2, tag="q_computed",
        grh=True, disk=(8, 4), emit_qset=True, vacuity=False,
        sigma_cols_note="",
        sigma_d0_note=": xor of the two columns",
        labels_note="",
    ),
    "t6": dict(
        key="t6", display="t6", suffix="6", infix="t6", t=6, branch="A",
        local_dim=13, expected_ker_dim=3, tag="q_computed",
        grh=False, disk=(4, 0), emit_qset=True, vacuity=False,
        sigma_cols_note="", sigma_d0_note="", labels_note="",
    ),
    "t8": dict(
        key="t8", display="t8", suffix="8", infix="t8", t=8, branch="A",
        local_dim=17, expected_ker_dim=3, tag="q_computed",
        grh=False, disk=(4, 0), emit_qset=True, vacuity=False,
        sigma_cols_note="", sigma_d0_note="", labels_note="",
    ),
    "t5": dict(
        key="t5", display="t5", suffix="5", infix="t5", t=5,
        branch="zone3", local_dim=11, expected_ker_dim=2,
        tag="q_computed", grh=False, disk=(4, 0), emit_qset=True,
        vacuity=False, expected_iso_used=0, expected_dep_used=0,
        expected_n_pair=[900, 910],
        expected_certify_mode=2, expected_certify_result=1,
        sigma_cols_note="",
        labels_note=(" (note the ambient_a8 gap:\n    labels are data, "
                     "a re-export permuting test elements must\n    "
                     "change this list)"),
        sigma_d0_note=(": second sigma column; the other kernel\n    "
                       "vector is UNIDENTIFIED (never label d3)"),
        scope_note=("zone3 / closed_small_t slice only (y>2000, 4|y),\n"
                    "    reps 4,8,12,16,20,24,28,32; not all-y "
                    "h_zone3_t5"),
    ),
    "c19": dict(
        key="c19", display="C19", suffix="19", infix="c19", t=19,
        branch="B", local_dim=39, expected_ker_dim=6, tag="q_computed",
        grh=True, disk=(8, 4), emit_qset=True, vacuity=False,
        expected_iso_used=1, expected_dep_used=0,
        expected_ker_dim_upper=7, expected_ker_dim_no_iso=6,
        expected_certify_mode=0, expected_certify_result=0,
        expected_n_pair=[200, 210],
        sigma_cols_note="",
        sigma_d0_note=(": first sigma column, d0Coords = "
                       "[1, 0, 1, 0, 0, 0]"),
        labels_note=(" (note the ambient_a29/a34/a37/a40 gaps:\n    "
                     "labels are data, a re-export permuting test "
                     "elements must\n    change this list)"),
    ),
    "t12": dict(key="t12", display="t12", suffix="12", infix="t12", t=12,
            branch="A", local_dim=25, expected_ker_dim=7,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=False,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=7,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[1970, 1980],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (25 labels; a22/a25 absent, ends ambient_a26)",
            claim_note="quotable under amended gate, benign sqrt-Newton "
                       "sawtooth (drafts/t12_loss_shift_reconcile.md); "
                       "exact-loss gate NOT met as written",
            verifier_log="drafts/stoll_q_t12_prod_v7_verify_20261220.log"),
    "t14": dict(key="t14", display="t14", suffix="14", infix="t14", t=14,
            branch="A", local_dim=29, expected_ker_dim=6,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=6,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[2510, 2520],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (29 labels; a20/a24/a29/a30 absent, "
                        "ends ambient_a32)",
            claim_note="quotable under benign tolerance; Stage-1 not "
                       "true-annihilator",
            verifier_log="drafts/stoll_q_t14_prod_v7_verify_20261220.log"),
    "t10": dict(key="t10", display="t10", suffix="10", infix="t10", t=10,
            branch="A", local_dim=21, expected_ker_dim=2,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=2,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[1340, 1350],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (21 labels; a20/a21 absent, "
                        "ends ambient_a22)",
            claim_note="Stage-1 not true-annihilator; prod claimed "
                       "at N=1340/1350 (diag-to-prod benign loss "
                       "shift precedent, "
                       "drafts/t12_loss_shift_reconcile.md)",
            verifier_log="drafts/stoll_q_t10_verify.log"),
    "t11": dict(key="t11", display="t11", suffix="11", infix="t11", t=11,
            branch="A", local_dim=23, expected_ker_dim=4,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=4,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[4030, 4040],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (23 labels; a20/a21 absent, ends "
                        "one_plus_pi2_pow_3)",
            claim_note="quotable under benign tolerance "
                       "(Lmax=3957); Stage-1 not true-annihilator",
            verifier_log="drafts/stoll_q_t11_prod_v7_verify_20261220.log"),
    "t4": dict(
        key="t4", display="t4", suffix="4", infix="t4", t=4,
        branch="zone3", local_dim=9, expected_ker_dim=1, tag=None,
        grh=False, disk=None, emit_qset=False, vacuity=True,
        selmer_only=True,
        expected_selmer_sha256=(
            "5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818"),
        expected_iso_used=0, expected_dep_used=0,
        expected_certify_mode=2, expected_certify_result=1,
        sigma_cols_note="", sigma_d0_note="", labels_note="",
    ),
}
ORDER = ["c7", "c13", "t6", "t8", "t5", "c19", "t12", "t14", "t10", "t11", "t4"]
CERTIFY_BACKED = {"t5", "t6", "t8"}

# Enlarged-Gamma specs (swarm105 spec sections 0-2; t18 per swarm111
# spec sections 0-2; t17 per swarm112 spec sections 0-2, landed only
# after iso discharge: isoUsed 2->0, kerDimUpper 7->5, GHA
# 51136831968, artefact drafts/lane115_t17_enlarged_verify.json).
# Exactly four slices; no silent generalisation to t16/C19 (C19
# additionally isoUsed=1 + span 5/6).  Every basis generator is
# kind-tagged in
# `generators` (kind D0/orbit/mumford) and generator code branches on
# kind, never on name shape.  basis_coords pins every basis vector
# except t15 D0, which is read from the Selmer export d0Coords and
# pinned in the header at emit (swarm105 spec section 1); t18 D0 is
# pinned explicitly.  Non-orbit (Mumford) generators live in
# `mumford_meta` with exact (u, v) pins; they never enter the orbit
# block or relations A/B.
ENLARGED = {
    "c13": dict(
        key="c13", display="C13", suffix="13", infix="c13", t=13,
        branch="B", local_dim=27, expected_ker_dim=2,
        tag="im_eq_pi2Gamma_enlarged",
        expected_selmer_sha256=(
            "b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192"
            "fafd5967e"),
        expected_omitted=[269], expected_iso_used=0,
        expected_ker_dim_upper=2,
        expected_certify_mode=0, expected_certify_result=0,
        basis=["D0", "D5"],
        generators=[dict(name="D0", kind="D0"),
                    dict(name="D5", kind="orbit", d=5)],
        basis_coords={"D0": [1, 1], "D5": [1, 0]},
        nonbasis_coords={"D23": [1, 1], "D25": [0, 1]},
        orbit_meta={"5": (["A"], 4), "23": (["B"], 22),
                    "25": (["A"], 20)},
        reuse_sigma=True,
    ),
    "t15": dict(
        key="t15", display="t15", suffix="15", infix="t15", t=15,
        branch="A", local_dim=31, expected_ker_dim=5,
        tag="im_eq_pi2Gamma_enlarged",
        expected_selmer_sha256=(
            "ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac11"
            "2fcbbd2c3"),
        expected_omitted=[], expected_iso_used=0,
        expected_ker_dim_upper=5,
        expected_certify_mode=0, expected_certify_result=0,
        basis=["D0", "D3", "D6", "D9", "D15"],
        generators=[dict(name="D0", kind="D0"),
                    dict(name="D3", kind="orbit", d=3),
                    dict(name="D6", kind="orbit", d=6),
                    dict(name="D9", kind="orbit", d=9),
                    dict(name="D15", kind="orbit", d=15)],
        basis_coords={"D3": [0, 1, 1, 1, 0], "D6": [1, 0, 0, 0, 0],
                      "D9": [0, 0, 0, 1, 1], "D15": [0, 0, 1, 0, 0]},
        nonbasis_coords={"D27": [0, 0, 0, 1, 0],
                         "D29": [0, 1, 1, 1, 1],
                         "D30": [1, 1, 0, 0, 0]},
        orbit_meta={"3": (["B", "C"], 2), "6": (["C"], 2),
                    "9": (["B"], 6), "15": (["C"], 8),
                    "27": (["B"], 18), "29": (["A"], 28),
                    "30": (["C"], 8)},
        reuse_sigma=False,
    ),
    "t17": dict(
        key="t17", display="t17", suffix="17", infix="t17", t=17,
        branch="A", local_dim=35, expected_ker_dim=5,
        tag="im_eq_pi2Gamma_enlarged",
        expected_selmer_sha256=(
            "05e636f3731c374ee61abbab2f3e48ea9b5ab925ed1763baea2960c"
            "5748a5829"),
        expected_omitted=[], expected_iso_used=0, expected_dep_used=0,
        expected_ker_dim_upper=5,
        expected_certify_mode=0, expected_certify_result=0,
        expected_artefact_schema="swarm112_t17_enlarged_verify/v1",
        verifier_citation=(
            "drafts/lane115_t17_verify.py (independent verifier; "
            "artefact drafts/lane115_t17_enlarged_verify.json; "
            "isoUsed 2->0 discharged GHA 51136831968)"),
        verifier_owed=False,
        mumford_header_lines=[
            "    generators. verifier: independent (lane115, "
            "mutations",
            "    111/111 rejected); isoUsed 2->0 discharged GHA "
            "51136831968,",
            "    kerDimUpper 7->5 -- this row was iso-gated, not "
            "always",
            "    quotable. Halving/diag lane retired for cond2 "
            "(exclusions",
            "    = 0); do not staff a t17 halving slot for cond2."],
        mumford_gate_lines=[
            "  {gate}. Enlarged t17: independent verifier discharged",
            "     (drafts/lane115_t17_verify.py, mutations 111/111;",
            "     this generator cross-checks its artefact and "
            "re-derives",
            "     span/pi2/im-sigma). Quotable form only, once the",
            "     serialized Lean check + axioms gate land: tag=",
            "     im_eq_pi2Gamma_enlarged, GRH=1, Stage-1, isoUsed=0",
            "     (2->0 discharged GHA 51136831968). S1c "
            "Gamma_enlarged",
            "     restatement (basis-only: t17 <D0, D3, D11,",
            "     crack21_deg16, crack30_deg8>; D31,D33,"
            "crack30_deg12_alt,",
            "     crack30_deg12_nonraising are relation/calibration",
            "     checks, not generators) and S1a remain labelled",
            "     obligations; Coleman logs of the 5 basis "
            "generators,",
            "     saturation beyond span-full, and "
            "delta_class/GRH removal",
            "     are separate owed lanes. Enumerations 32x35 "
            "(t15-scale);",
            "     no size split pre-registered."],
        basis=["D0", "D3", "D11", "crack21_deg16", "crack30_deg8"],
        generators=[dict(name="D0", kind="D0"),
                    dict(name="D3", kind="orbit", d=3),
                    dict(name="D11", kind="orbit", d=11),
                    dict(name="crack21_deg16", kind="mumford",
                         degree=16),
                    dict(name="crack30_deg8", kind="mumford",
                         degree=8)],
        basis_coords={"D0": [1, 0, 1, 0, 0], "D3": [1, 0, 0, 0, 0],
                      "D11": [1, 1, 0, 0, 0],
                      "crack21_deg16": [1, 1, 0, 0, 1],
                      "crack30_deg8": [1, 1, 1, 1, 0]},
        nonbasis_coords={"D31": [1, 0, 1, 0, 0],
                         "D33": [1, 1, 1, 0, 0],
                         "crack30_deg12_alt": [1, 0, 1, 1, 1],
                         "crack30_deg12_nonraising": [1, 1, 1, 0, 1]},
        orbit_meta={"3": (["A"], 2), "11": (["A"], 10),
                    "31": (["B"], 30), "33": (["A"], 20)},
        mumford_meta={
            "crack21_deg16": dict(
                degree=16, basis=True,
                u=[1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1,
                   -1, -1, 1],
                v=[3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2,
                   -2, -4]),
            "crack30_deg8": dict(
                degree=8, basis=True,
                u=[1, -1, -2, 1, 2, 0, -1, 0, 1],
                v=[5, -4, -10, 10, 16, 0, -8, -6]),
            "crack30_deg12_alt": dict(
                degree=12, basis=False,
                u=[1, 1, 2, 0, 0, -2, -1, -2, 0, 0, 2, 1, 1],
                v=[-9, -6, -8, 6, 4, 10, 4, 8, -4, -6, -10, -2]),
            "crack30_deg12_nonraising": dict(
                degree=12, basis=False,
                u=[2, 2, 1, 1, 1, 0, -1, -1, 0, 1, 0, 0, 1],
                v=[1, -2, -4, 0, 4, 4, 4, 4, 4, 0, -4, -4])},
        reuse_sigma=False,
    ),
    "t18": dict(
        key="t18", display="t18", suffix="18", infix="t18", t=18,
        branch="A", local_dim=37, expected_ker_dim=11,
        tag="im_eq_pi2Gamma_enlarged",
        expected_selmer_sha256=(
            "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3"
            "ae0c40850"),
        expected_omitted=[], expected_iso_used=0, expected_dep_used=0,
        expected_ker_dim_upper=11,
        expected_certify_mode=0, expected_certify_result=0,
        expected_artefact_schema="swarm111_t18_enlarged_verify/v1",
        verifier_citation=(
            "drafts/swarm111_t18_enlarged_recompute.py (artefact "
            "generated from recompute; independent verifier OWED)"),
        verifier_owed=True,
        mumford_header_lines=[
            "    generators. verifier: OWED -- artefact generated "
            "from",
            "    swarm111 recompute (producer self-checked only), "
            "row not quotable",
            "    as PASS until independent verifier + serialized "
            "Lean check land.",
            "    Halving/diag lane retired for cond2 only if "
            "those gates pass;",
            "    its caps/decisions are not altered by this row."],
        mumford_gate_lines=[
            "  {gate}. Enlarged t18: artefact generated from "
            "swarm111 recompute;",
            "     independent verifier OWED (producer "
            "self-checked only), so this row",
            "     is not quotable as PASS. Quotable form only, "
            "once verifier +",
            "     serialized Lean check land: tag="
            "im_eq_pi2Gamma_enlarged, GRH=1,",
            "     Stage-1. S1c Gamma_enlarged restatement "
            "(basis-only: t18",
            "     <D0, D3, D5, D6, D7, D9, D11, D12, D18, "
            "crack21_deg14,",
            "     crack24_deg14>; D33,D35,D36,crack21_deg15 are "
            "relation/calibration",
            "     checks, not generators) and S1a remain "
            "labelled obligations;",
            "     Coleman logs of the 11 basis generators, "
            "saturation beyond",
            "     span-full, and delta_class/GRH removal are "
            "separate owed lanes.",
            "     Size risk: 2048x37 enumerations; if the "
            "decide +kernel check",
            "     OOMs/times out, split per-theorem/per-row or "
            "use a GHA heavy",
            "     slot (main's call, caps frozen) -- do not "
            "retry the same shape."],
        basis=["D0", "D3", "D5", "D6", "D7", "D9", "D11", "D12",
               "D18", "crack21_deg14", "crack24_deg14"],
        generators=[dict(name="D0", kind="D0"),
                    dict(name="D3", kind="orbit", d=3),
                    dict(name="D5", kind="orbit", d=5),
                    dict(name="D6", kind="orbit", d=6),
                    dict(name="D7", kind="orbit", d=7),
                    dict(name="D9", kind="orbit", d=9),
                    dict(name="D11", kind="orbit", d=11),
                    dict(name="D12", kind="orbit", d=12),
                    dict(name="D18", kind="orbit", d=18),
                    dict(name="crack21_deg14", kind="mumford",
                         degree=14),
                    dict(name="crack24_deg14", kind="mumford",
                         degree=14)],
        basis_coords={
            "D0": [1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0],
            "D3": [1, 1, 1, 0, 0, 1, 1, 0, 1, 0, 0],
            "D5": [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
            "D6": [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0],
            "D7": [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
            "D9": [1, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0],
            "D11": [0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0],
            "D12": [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0],
            "D18": [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0],
            "crack21_deg14": [1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0],
            "crack24_deg14": [1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1]},
        nonbasis_coords={
            "D33": [0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0],
            "D35": [1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0],
            "D36": [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
            "crack21_deg15": [0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 0]},
        orbit_meta={"3": (["B", "C"], 2), "5": (["A"], 4),
                    "6": (["C"], 2), "7": (["A"], 6),
                    "9": (["C"], 6), "11": (["B"], 10),
                    "12": (["C"], 4), "18": (["C"], 6),
                    "33": (["B"], 20), "35": (["A"], 24),
                    "36": (["C"], 12)},
        mumford_meta={
            "crack21_deg14": dict(
                degree=14, basis=True,
                u=[1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1],
                v=[-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]),
            "crack24_deg14": dict(
                degree=14, basis=True,
                u=[1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1, -1, 1],
                v=[7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2]),
            "crack21_deg15": dict(
                degree=15, basis=False,
                u=[-1, 1, 0, 1, -1, 0, 0, -1, 1, -1, 1, 0, 1, 1,
                   0, 1],
                v=[-1, 0, -4, 0, -2, 4, -2, 0, -2, 0, 0, -2, 0,
                   -2, 2])},
        reuse_sigma=False,
    ),
}
ENLARGED_ORDER = ["c13", "t15", "t17", "t18"]


# --------------------------------------------------------------------------
# Small F2 helpers / JSON loading
# --------------------------------------------------------------------------

def sha256_file(path):
    with open(path, "rb") as fh:
        return hashlib.sha256(fh.read()).hexdigest()


def load_json(path, what, warnings):
    """Load JSON, tolerating the leading 'json\\n' prefix on the legacy
    C7 Selmer export (its sha256 pin covers the prefix, so the file must
    not be 'fixed'; parse around it and flag it)."""
    with open(path, "rb") as fh:
        raw = fh.read()
    text = raw.decode("utf-8")
    if not text.lstrip().startswith("{"):
        idx = text.find("{")
        if idx < 0:
            raise Refuse(f"{what}: {path} contains no JSON object")
        warnings.append(
            f"{what} {path}: non-JSON prefix {text[:idx]!r} skipped for "
            "parsing (sha256 pin still covers the whole file)")
        text = text[idx:]
    try:
        return json.loads(text)
    except json.JSONDecodeError as exc:
        raise Refuse(f"{what}: {path} is not valid JSON: {exc}") from exc


def is_bit(x):
    return isinstance(x, int) and not isinstance(x, bool) and x in (0, 1)


def check_bits(vec, what, length=None):
    if not isinstance(vec, list) or not all(is_bit(x) for x in vec):
        raise Refuse(f"A4 {what}: not a list of 0/1 entries: {vec!r:.120}")
    if length is not None and len(vec) != length:
        raise Refuse(f"A4 {what}: length {len(vec)} != {length}")
    return list(vec)


def check_matrix(mat, what, rows=None, cols=None):
    if not isinstance(mat, list) or not mat:
        raise Refuse(f"A4 {what}: not a non-empty list of rows")
    width = len(mat[0]) if isinstance(mat[0], list) else None
    for i, row in enumerate(mat):
        check_bits(row, f"{what}[{i}]")
        if len(row) != width:
            raise Refuse(f"A4 {what}: row {i} length {len(row)} != {width}")
    if rows is not None and len(mat) != rows:
        raise Refuse(f"A4 {what}: {len(mat)} rows != {rows}")
    if cols is not None and width != cols:
        raise Refuse(f"A4 {what}: width {width} != {cols}")
    return [list(r) for r in mat]


def transpose(mat):
    return [list(col) for col in zip(*mat)]


def combo(cols, coeffs):
    """Mirror of the Lean `combo`: xor of selected columns."""
    if not cols:
        return []
    acc = [0] * len(cols[0])
    for col, c in zip(cols, coeffs):
        if c:
            acc = [a ^ b for a, b in zip(acc, col)]
    return acc


def all_coeffs(s):
    """Mirror of the Lean `allCoeffs` order (first coordinate fastest)."""
    if s == 0:
        return [[]]
    return [[b] + c for c in all_coeffs(s - 1) for b in (0, 1)]


# --------------------------------------------------------------------------
# Selmer-side validation (also usable standalone, q export not yet landed)
# --------------------------------------------------------------------------

def validate_selmer(spec, path, warnings):
    """Check the Selmer export's own gates; return the facts the bridge
    header / cross-checks need.  A3 (full-kernel s = kerDim) lives here so
    a v2-style s = 1 export is refused even before any q export exists."""
    name = spec["display"]
    data = load_json(path, f"{name} Selmer", warnings)
    sigma = data.get("stollSigma")
    if not isinstance(sigma, dict):
        raise Refuse(f"A3 {name} Selmer {path}: no stollSigma object")
    if data.get("t") != spec["t"]:
        raise Refuse(f"A1 {name} Selmer {path}: t={data.get('t')!r} "
                     f"!= {spec['t']}")
    if data.get("branch", spec["branch"]) != spec["branch"]:
        raise Refuse(f"A1 {name} Selmer {path}: branch="
                     f"{data.get('branch')!r} != {spec['branch']!r}")
    local_dim = sigma.get("localDim")
    if local_dim != spec["local_dim"] or local_dim != 2 * spec["t"] + 1:
        raise Refuse(f"A4 {name} Selmer {path}: localDim={local_dim!r} "
                     f"!= 2t+1={2 * spec['t'] + 1}")
    # kerDim: top-level in current schema; the legacy C7 export only has
    # selmerDim/fakeDim, which coincide with kerDim there -- flag the
    # fallback rather than pretending the field was present.
    ker_dim = data.get("kerDim")
    if ker_dim is None:
        ker_dim = data.get("selmerDim")
        warnings.append(
            f"{name} Selmer {path}: no top-level kerDim (legacy schema); "
            f"using selmerDim={ker_dim!r} for the s = kerDim gate")
    if ker_dim != spec["expected_ker_dim"]:
        raise Refuse(f"A3 {name} Selmer {path}: kerDim={ker_dim!r} != "
                     f"frozen spec {spec['expected_ker_dim']} -- refusing "
                     "for human review, not transcribing")
    matrix = check_matrix(sigma.get("sigmaMatrix"),
                          f"{name} Selmer stollSigma.sigmaMatrix",
                          rows=local_dim)
    s = len(matrix[0])
    if s != ker_dim:
        raise Refuse(
            f"A3 {name} Selmer {path}: sigmaMatrix width s={s} != "
            f"kerDim={ker_dim} -- this is the vacuous v2 shape (sigma on "
            "<d0> only); cond1/cond2 on it would be vacuous. Refusing.")
    d0_coords_sigma = check_bits(sigma.get("d0Coords"),
                                 f"{name} Selmer stollSigma.d0Coords")
    if len(d0_coords_sigma) != ker_dim:
        raise Refuse(f"A3 {name} Selmer {path}: stollSigma.d0Coords "
                     f"length {len(d0_coords_sigma)} != kerDim={ker_dim}")
    d0_coords_top = data.get("d0Coords")
    if d0_coords_top is not None:
        check_bits(d0_coords_top, f"{name} Selmer d0Coords")
        if list(d0_coords_top) != d0_coords_sigma:
            raise Refuse(f"A3 {name} Selmer {path}: top-level d0Coords "
                         f"{d0_coords_top} != stollSigma.d0Coords "
                         f"{d0_coords_sigma}")
    if sigma.get("kerSigmaDim") != 0:
        raise Refuse(f"A4 {name} Selmer {path}: kerSigmaDim="
                     f"{sigma.get('kerSigmaDim')!r} != 0")
    sigma_d0 = check_bits(sigma.get("sigmaD0"),
                          f"{name} Selmer stollSigma.sigmaD0", local_dim)
    cols = transpose(matrix)
    if combo(cols, d0_coords_sigma) != sigma_d0:
        raise Refuse(f"A4 {name} Selmer {path}: combo(sigmaCols, "
                     "d0Coords) != sigmaD0")
    labels = sigma.get("testLabels")
    if (not isinstance(labels, list) or len(labels) != local_dim
            or not all(isinstance(x, str) for x in labels)):
        raise Refuse(f"A4 {name} Selmer {path}: testLabels not "
                     f"{local_dim} strings")
    prov = data.get("provenance") or {}
    # Finding C: provenance expectations checked here so selmer-only
    # gates=PASS carries them; exact-int only (bool never passes).
    _exp = {
        "expected_iso_used": data.get("isoUsed"),
        "expected_dep_used": data.get("depUsed"),
        "expected_ker_dim_upper": data.get("kerDimUpper"),
        "expected_ker_dim_no_iso": data.get("kerDimNoIsoRows"),
        "expected_certify_mode": prov.get("certifyMode"),
        "expected_certify_result": prov.get("certifyResult"),
    }
    for _field, _got in _exp.items():
        if _field in spec and not (type(_got) is int
                                   and _got == spec[_field]):
            raise Refuse(f"A1 {name} Selmer {path}: {_field} gate: "
                         f"got {_got!r} != frozen spec {spec[_field]}")
    return dict(
        path=path, sha256=sha256_file(path), ker_dim=ker_dim, s=s,
        local_dim=local_dim, matrix=matrix, cols=cols, sigma_d0=sigma_d0,
        d0_coords=d0_coords_sigma, labels=list(labels),
        dep_used=data.get("depUsed"), iso_used=data.get("isoUsed"),
        certify_mode=prov.get("certifyMode"),
        certify_result=prov.get("certifyResult"),
        certify_log=prov.get("certifyLog"),
        ker_dim_upper=data.get("kerDimUpper"),
        ker_dim_no_iso=data.get("kerDimNoIsoRows"),
        omitted_model_bad_primes=data.get("omittedModelBadPrimes"),
        ker_sigma_dim=sigma.get("kerSigmaDim"),
    )


# --------------------------------------------------------------------------
# q-export validation + theorem simulation (A1, A2, A4, A5)
# --------------------------------------------------------------------------

def gf2_rank(rows):
    rows = [list(r) for r in rows]
    if not rows:
        return 0
    rank = 0
    for c in range(len(rows[0])):
        piv = next((i for i in range(rank, len(rows)) if rows[i][c]), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        for i in range(len(rows)):
            if i != rank and rows[i][c]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[rank])]
        rank += 1
    return rank


def validate_q(spec, q_path, selmer, warnings, allow_synthetic,
               allow_y_missing_pi2):
    name = spec["display"]
    data = load_json(q_path, f"{name} q export", warnings)
    header = data.get("header") or {}
    sigma = data.get("sigma") or {}

    # --- A1: tag / acceptance / branch / disk / GRH / Selmer pin -------
    if data.get("cond2_tag") != spec["tag"]:
        raise Refuse(f"A1 {name}: cond2_tag={data.get('cond2_tag')!r} "
                     f"!= {spec['tag']!r}")
    acceptance = data.get("acceptance") or {}
    if acceptance.get("overall") is not True or not acceptance or \
            not all(v is True for v in acceptance.values()):
        raise Refuse(f"A1 {name}: acceptance not all true: {acceptance!r}")
    if data.get("cond2") is not True:
        raise Refuse(f"A1 {name}: cond2={data.get('cond2')!r} != true")
    if data.get("cond2_excluded_in_Y") != []:
        raise Refuse(f"A1 {name}: cond2_excluded_in_Y="
                     f"{data.get('cond2_excluded_in_Y')!r} != []")
    if header.get("t") != spec["t"] or header.get("branch") != spec["branch"]:
        raise Refuse(f"A1 {name}: header t/branch = {header.get('t')!r}/"
                     f"{header.get('branch')!r} != {spec['t']}/"
                     f"{spec['branch']!r}")
    if header.get("grh") is not spec["grh"]:
        # Branch A halving driver writes header.grh=null (GRH=unknown);
        # GRH status lives in Selmer certify provenance. Accept null
        # only for Branch A with certifyResult=1 in the passed Selmer
        # file (cond2_t6t8_bridge_queue.md SS1); grh=true, or null
        # without certify backing, still hard-refuses.
        if spec["key"] in CERTIFY_BACKED and spec["grh"] is False and \
                "grh" in header and header.get("grh") is None and \
                selmer is not None and \
                selmer["certify_mode"] == 2 and \
                type(selmer["certify_result"]) is int and \
                selmer["certify_result"] == 1:
            warnings.append(
                f"{name}: header.grh=null (driver GRH=unknown) accepted "
                "only because passed Selmer certifyResult=1; GRH-free "
                "status is sourced to Selmer certify, not the q header")
        else:
            raise Refuse(f"A1 {name}: header.grh={header.get('grh')!r} != "
                         f"{spec['grh']!r} (frozen spec; a change here is a "
                         "status change, not a transcription detail)")
    disk = (header.get("disk_mod"), header.get("disk_residue"))
    if disk != spec["disk"]:
        raise Refuse(f"A1 {name}: disk_mod/residue={disk} != "
                     f"branch {spec['branch']!r} disk {spec['disk']} "
                     "(never inherit across branches)")
    if header.get("synthetic") is not False:
        if not allow_synthetic:
            raise Refuse(f"A1 {name}: header.synthetic="
                         f"{header.get('synthetic')!r} != false; refusing "
                         "(pass --allow-synthetic only for a dry-run, "
                         "which is then flagged in the emitted header)")
        warnings.append(f"{name}: SYNTHETIC q export accepted under "
                        "--allow-synthetic (dry-run only, not evidence)")
    if header.get("constancy_at_mod") is None and \
            not header.get("partition_used"):
        raise Refuse(f"A1 {name}: neither constancy_at_mod nor "
                     "partition_used recorded in header; the S1b shape "
                     "must be pinned before transcription")
    if selmer is not None and \
            header.get("selmer_json_sha256") != selmer["sha256"]:
        raise Refuse(f"A1 {name}: header.selmer_json_sha256="
                     f"{header.get('selmer_json_sha256')!r} != sha256 of "
                     f"the Selmer file passed ({selmer['path']}: "
                     f"{selmer['sha256']})")
    if "expected_n_pair" in spec:
        _np = header.get("N_pair")
        if not (isinstance(_np, list)
                and all(type(x) is int for x in _np)
                and _np == spec["expected_n_pair"]):
            raise Refuse(f"A1 {name}: header.N_pair={_np!r} != frozen "
                         f"spec {spec['expected_n_pair']} (diag exports "
                         "refuse here; a prod re-run at another N needs "
                         "human re-pinning)")
    if "expected_iso_used" in spec:
        _iu = header.get("iso_used")
        if not (type(_iu) is int and _iu == spec["expected_iso_used"]):
            raise Refuse(f"A1 {name}: header.iso_used={_iu!r} != frozen "
                         f"spec {spec['expected_iso_used']}")
    if spec["key"] in CERTIFY_BACKED and selmer is not None and \
            not (selmer["certify_mode"] == 2
                 and type(selmer["certify_result"]) is int
                 and selmer["certify_result"] == 1):
        raise Refuse(f"A1 {name}: GRH-free claim but Selmer certify "
                     f"{selmer['certify_mode']!r}/"
                     f"{selmer['certify_result']!r} != 2/1; the "
                     "GRH-free claim is not backed by the Selmer file")

    # --- A2/A3/A4: sigma shape, cross-file identity, full-kernel gate --
    local_dim = spec["local_dim"]
    matrix = check_matrix(sigma.get("sigmaMatrix"),
                          f"{name} sigma.sigmaMatrix", rows=local_dim)
    s = len(matrix[0])
    if sigma.get("s", s) != s:
        raise Refuse(f"A3 {name}: sigma.s={sigma.get('s')!r} != "
                     f"sigmaMatrix width {s}")
    if s != spec["expected_ker_dim"]:
        raise Refuse(f"A3 {name}: s={s} != frozen kerDim spec "
                     f"{spec['expected_ker_dim']} -- vacuous or stale "
                     "export; refusing (the v2 lesson)")
    if selmer is not None and s != selmer["ker_dim"]:
        raise Refuse(f"A3 {name}: s={s} != Selmer kerDim="
                     f"{selmer['ker_dim']}")
    cols = transpose(matrix)
    im_basis = check_matrix(sigma.get("imSigmaBasis"),
                            f"{name} sigma.imSigmaBasis", rows=s,
                            cols=local_dim)
    if cols != im_basis:
        # Exported imSigmaBasis may be an RREF basis of im(sigma), not
        # the sigma columns themselves (t6/t8 v6 exports). Accept only
        # exact span equality at full rank s; bridge enumerates im
        # from the columns. Anything else still hard-refuses.
        if not (gf2_rank(cols) == gf2_rank(im_basis) ==
                gf2_rank(cols + im_basis) == s):
            raise Refuse(f"A2 {name}: transpose(sigmaMatrix) != "
                         "imSigmaBasis and spans differ / rank != s "
                         f"(rank cols={gf2_rank(cols)}, "
                         f"im={gf2_rank(im_basis)}, "
                         f"union={gf2_rank(cols + im_basis)}, s={s})")
        warnings.append(
            f"{name}: imSigmaBasis is an RREF basis, not the sigma "
            "columns; span equality rank=s verified, bridge enumerates "
            "im(sigma) from sigmaMatrix columns")
    sigma_d0 = check_bits(sigma.get("sigmaD0"), f"{name} sigma.sigmaD0",
                          local_dim)
    zero = [0] * local_dim
    pi2 = sigma.get("pi2Gamma")
    if pi2 != [zero, sigma_d0]:
        raise Refuse(f"A2 {name}: sigma.pi2Gamma != [0, sigmaD0]")
    labels = sigma.get("testLabels")
    if labels != header.get("testLabels"):
        raise Refuse(f"A2 {name}: sigma.testLabels != header.testLabels")
    if (not isinstance(labels, list) or len(labels) != local_dim
            or not all(isinstance(x, str) for x in labels)
            or len(set(labels)) != local_dim):
        raise Refuse(f"A4 {name}: testLabels not {local_dim} distinct "
                     "strings")
    if sigma.get("kerSigmaDim") != 0:
        raise Refuse(f"A4 {name}: kerSigmaDim="
                     f"{sigma.get('kerSigmaDim')!r} != 0")
    if sigma.get("rankSigma", s) != s:
        raise Refuse(f"A4 {name}: rankSigma={sigma.get('rankSigma')!r} "
                     f"!= s={s}")
    if sigma_d0 == zero:
        raise Refuse(f"A4 {name}: sigmaD0 = 0")
    if selmer is not None:
        if matrix != selmer["matrix"]:
            raise Refuse(f"A2 {name}: q sigmaMatrix != Selmer "
                         "stollSigma.sigmaMatrix")
        if sigma_d0 != selmer["sigma_d0"]:
            raise Refuse(f"A2 {name}: q sigmaD0 != Selmer sigmaD0")
        if labels != selmer["labels"]:
            raise Refuse(f"A2 {name}: q testLabels != Selmer testLabels")
        d0_coords = selmer["d0_coords"]
    else:
        # No Selmer file passed (canonical C7/C13 regeneration): d0Coords
        # is derived as the unique coefficient vector mapping to sigmaD0
        # -- never hardcoded all-ones -- and the missing s = kerDim
        # cross-check is flagged in the header, not silently skipped.
        preimages = [c for c in all_coeffs(s) if combo(cols, c) == sigma_d0]
        if len(preimages) != 1:
            raise Refuse(f"A4 {name}: sigmaD0 has {len(preimages)} "
                         "preimages under sigma, expected exactly 1")
        d0_coords = preimages[0]
        warnings.append(
            f"{name}: no Selmer file passed; d0Coords derived as the "
            f"unique preimage of sigmaD0 and s = kerDim checked only "
            f"against the frozen spec ({spec['expected_ker_dim']})")
    if len(d0_coords) != s or combo(cols, d0_coords) != sigma_d0:
        raise Refuse(f"A4 {name}: combo(sigmaCols, d0Coords={d0_coords}) "
                     "!= sigmaD0")

    # --- A4: Y ----------------------------------------------------------
    Y = data.get("Y")
    if not isinstance(Y, list) or not Y:
        raise Refuse(f"A4 {name}: Y missing or empty")
    Y = [check_bits(y, f"{name} Y[{i}]", local_dim)
         for i, y in enumerate(Y)]
    missing = [lbl for lbl, vec in (("0", zero), ("sigmaD0", sigma_d0))
               if vec not in Y]
    if missing:
        if not allow_y_missing_pi2:
            raise Refuse(
                f"A4 {name}: {missing} not in Y; cond2 would still be "
                "statable but antecedent coverage changes -- refusing "
                "unless --allow-y-missing-pi2 is passed explicitly "
                "(then flagged in the emitted header)")
        warnings.append(f"{name}: WARNING {missing} not in Y, emitted "
                        "under --allow-y-missing-pi2")
    y_nodup = len({tuple(y) for y in Y}) == len(Y)
    if not y_nodup:
        warnings.append(f"{name}: Y contains duplicates as exported "
                        f"(|Y|={len(Y)}); transcribed as-is, no Nodup "
                        "shape conjunct emitted, never deduplicated")

    curve = dict(
        spec=spec, q_path=q_path, q_sha256=sha256_file(q_path),
        header=header, depth=data.get("depth"), s=s, cols=cols,
        sigma_d0=sigma_d0, zero=zero, labels=list(labels), Y=Y,
        y_nodup=y_nodup, d0_coords=list(d0_coords), selmer=selmer,
    )
    simulate(curve)
    return curve


def simulate(curve):
    """A5: Python-side simulation of every emitted theorem, so a later
    Lean failure is elaboration, not false data."""
    spec, s = curve["spec"], curve["s"]
    name, cols, zero = spec["display"], curve["cols"], curve["zero"]
    sigma_d0, Y = curve["sigma_d0"], curve["Y"]
    coeffs = all_coeffs(s)
    image = [combo(cols, c) for c in coeffs]
    d0 = curve["d0_coords"]

    def need(cond, what):
        if not cond:
            raise Refuse(f"A5 {name}: simulation of {what} is FALSE; "
                         "refusing to emit a false theorem")

    need(len(coeffs) == 2 ** s and all(len(c) == s for c in coeffs),
         f"shape_{spec['infix']} (allCoeffs)")
    need(all(len(col) == spec["local_dim"] for col in cols)
         and len(cols) == s and len(sigma_d0) == spec["local_dim"]
         and all(len(y) == spec["local_dim"] for y in Y)
         and len(curve["labels"]) == spec["local_dim"],
         f"shape_{spec['infix']}")
    need(all(combo(cols, c) != zero or c == [0] * s or c == d0
             for c in coeffs), f"cond1_{spec['infix']}")
    need(all(combo(cols, c) != zero or c == [0] * s for c in coeffs),
         f"ker_sigma_{spec['infix']}_trivial")
    need(combo(cols, d0) == sigma_d0, f"sigmaD0_{spec['infix']}_eq")
    if spec["vacuity"]:
        need(image == [zero, sigma_d0] and sigma_d0 != zero,
             f"cond2_{spec['infix']}_im_eq_pi2Gamma")
    else:
        need(all(y not in image or y in (zero, sigma_d0) for y in Y),
             f"cond2_{spec['infix']}")
        need(all(v in (zero, sigma_d0) or v not in Y for v in image),
             f"cond2_{spec['infix']}_excluded")
        need(len(image) == 2 ** s
             and (not spec.get("enum_nodup", True)
                  or len({tuple(v) for v in image}) == len(image)),
             f"im_sigma_{spec['infix']}_enumeration")


def build_selmer_only_curve(spec, selmer, warnings):
    """Curve dict for a selmer-only vacuity curve (t4), built from
    validate_selmer output instead of validate_q.  Never fabricate a
    q-export JSON: no fake header/N_pair/Y/code_hash -- that would
    manufacture the halving provenance vacuity exists to avoid
    (drafts/t4_bridge_emit_design.md section 2).  `warnings` is taken
    for signature symmetry and deliberately unused: this path must
    contribute 0 warnings, so anything unexpected refuses instead."""
    name = spec["display"]
    # No q header pins the Selmer sha on this path, so the spec does:
    # a re-export refuses here and must be re-pinned by a human, same
    # discipline as expected_n_pair.
    if selmer["sha256"] != spec["expected_selmer_sha256"]:
        raise Refuse(f"A1 {name}: Selmer sha256={selmer['sha256']} != "
                     f"spec-pinned {spec['expected_selmer_sha256']} "
                     f"({selmer['path']}); a re-export must be "
                     "re-pinned by a human, not silently transcribed")
    if list(selmer["d0_coords"]) != [1]:
        raise Refuse(f"A4 {name}: d0Coords={selmer['d0_coords']} != [1] "
                     "(s = 1 vacuity emit asserts it so the header "
                     "never prints an unasserted value)")
    # validate_selmer checks label count/type only; validate_q's
    # distinctness gate must not be lost on this path.  Added here,
    # not in validate_selmer, so other curves' pre-flight behaviour
    # is unchanged.
    labels = selmer["labels"]
    if (len(labels) != spec["local_dim"]
            or not all(isinstance(x, str) for x in labels)
            or len(set(labels)) != spec["local_dim"]):
        raise Refuse(f"A4 {name}: testLabels not {spec['local_dim']} "
                     "distinct strings")
    curve = dict(
        spec=spec, selmer_only=True, q_path=None, q_sha256=None,
        header={}, depth=None, s=selmer["s"], cols=selmer["cols"],
        sigma_d0=selmer["sigma_d0"], zero=[0] * spec["local_dim"],
        labels=list(labels), Y=[], y_nodup=True,
        d0_coords=list(selmer["d0_coords"]), selmer=selmer,
    )
    # Y=[] is an internal sentinel only (no Y was computed); render
    # sites must never print it as |Y| = 0 data.  simulate checks all
    # five quintet contents in Python (shape/cond1/ker/sigmaD0-eq/
    # vacuity, incl. sigmaD0 != 0 at A5) even though only the cond2
    # theorem is transcribed to Lean.
    simulate(curve)
    return curve



# --------------------------------------------------------------------------
# Enlarged-Gamma validation + simulation (swarm105 spec sections 1, 2, 4)
# --------------------------------------------------------------------------

def _refuse_q_fields(obj, what, path=""):
    """Spec section 2: enlarged rows refuse a present q-set, anywhere."""
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k in ("qSet", "Y"):
                raise Refuse(
                    f"E2 {what}: qSet/Y field present at {path}{k} -- "
                    "enlarged route computes no q; S1b must stay "
                    "not-applicable, refusing")
            if k == "q_computed" and v != 0:
                raise Refuse(
                    f"E2 {what}: q_computed={v!r} at {path}{k} -- "
                    "enlarged route computes no q, refusing")
            if k == "cond2_tag" and v == "q_computed":
                raise Refuse(
                    f"E2 {what}: cond2_tag=q_computed at {path}{k} -- "
                    "not an enlarged input, refusing")
            _refuse_q_fields(v, what, f"{path}{k}.")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _refuse_q_fields(v, what, f"{path}[{i}].")


def _poly_mul(a, b):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return out


def _contains_vector(obj, vec):
    if obj == vec:
        return True
    if isinstance(obj, dict):
        return any(_contains_vector(v, vec) for v in obj.values())
    if isinstance(obj, list):
        return any(_contains_vector(v, vec) for v in obj)
    return False


def validate_enlarged(key, selmer_path, orbit_path, warnings):
    """Build one enlarged slice from its two pinned inputs, or refuse.

    The orbit artefact (independent verifier output) is cross-checked
    field by field and never trusted for span/pi2/im-sigma: those are
    re-derived here from the Selmer export + pinned basis coords.
    """
    if key not in ENLARGED:
        raise Refuse(f"E2 enlarged: slice {key!r} not in spec table "
                     f"{ENLARGED_ORDER}; no silent generalisation")
    spec = ENLARGED[key]
    name, s, d = spec["display"], spec["expected_ker_dim"], \
        spec["local_dim"]
    selmer = validate_selmer(spec, selmer_path, warnings)
    _refuse_q_fields(load_json(selmer_path, f"{name} Selmer", []),
                     f"{name}-enlarged Selmer {selmer_path}")
    if selmer["sha256"] != spec["expected_selmer_sha256"]:
        raise Refuse(f"E1 {name}-enlarged: Selmer sha256="
                     f"{selmer['sha256']} != spec pin "
                     f"{spec['expected_selmer_sha256']} ({selmer_path})")
    if selmer["ker_dim_upper"] != s or selmer["ker_sigma_dim"] != 0:
        raise Refuse(f"E2 {name}-enlarged: kerDimUpper="
                     f"{selmer['ker_dim_upper']!r} kerSigmaDim="
                     f"{selmer['ker_sigma_dim']!r} != {s}/0 (label "
                     "flip; emit refused until main re-prices)")
    if selmer["omitted_model_bad_primes"] != spec["expected_omitted"]:
        raise Refuse(f"E2 {name}-enlarged: omittedModelBadPrimes="
                     f"{selmer['omitted_model_bad_primes']!r} != "
                     f"{spec['expected_omitted']!r} (label flip)")
    if len(selmer["labels"]) != d or \
            len(set(selmer["labels"])) != d:
        raise Refuse(f"E1 {name}-enlarged: testLabels not {d} "
                     "distinct strings")

    orbit = load_json(orbit_path, f"{name} orbit artefact", warnings)
    _refuse_q_fields(orbit, f"{name}-enlarged orbit {orbit_path}")
    if orbit.get("schema") != spec.get(
            "expected_artefact_schema",
            "swarm105_orbit_cond2_verify/v1") or \
            orbit.get("imports_orbit_coords_or_cond2") != 0 or \
            not (type(orbit.get("mutations_rejected")) is int
                 and orbit["mutations_rejected"] >= 1):
        raise Refuse(f"E1 {name}-enlarged: orbit artefact schema/"
                     "independence/mutations header not the discharged "
                     f"verifier shape: schema={orbit.get('schema')!r} "
                     "imports="
                     f"{orbit.get('imports_orbit_coords_or_cond2')!r} "
                     f"mutations={orbit.get('mutations_rejected')!r}")
    sl = (orbit.get("slices") or {}).get(str(spec["t"]))
    if not isinstance(sl, dict):
        raise Refuse(f"E1 {name}-enlarged: orbit artefact has no "
                     f"slices[{spec['t']}]")
    labels = sl.get("labels") or {}
    want_labels = {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
                   "omittedModelBadPrimes": spec["expected_omitted"],
                   "q_computed": 0, "tag": spec["tag"]}
    if labels != want_labels:
        raise Refuse(f"E2 {name}-enlarged: orbit labels {labels!r} != "
                     f"{want_labels!r} (tag/q/GRH/certify/iso/omitted "
                     "label flip)")
    if sl.get("t") != spec["t"] or sl.get("branch") != spec["branch"] \
            or sl.get("kerDim") != s or sl.get("local_dim") != d \
            or sl.get("export_sha256") != selmer["sha256"] \
            or sl.get("d0_coords") != selmer["d0_coords"] \
            or sl.get("sigmaD0") != selmer["sigma_d0"]:
        raise Refuse(f"E1 {name}-enlarged: orbit slice t/branch/"
                     "kerDim/local_dim/export_sha256/d0_coords/"
                     "sigmaD0 disagrees with Selmer export")
    if sl.get("basis") != spec["basis"]:
        raise Refuse(f"E2 {name}-enlarged: basis {sl.get('basis')!r} "
                     f"!= spec basis {spec['basis']!r} (name/order; "
                     "non-basis orbit divisors are never promoted)")
    generators = spec.get("generators") or []
    if [g.get("name") for g in generators] != spec["basis"] or \
            any(g.get("kind") not in ("D0", "orbit", "mumford")
                for g in generators) or \
            any(g["kind"] == "orbit"
                and str(g.get("d")) not in spec["orbit_meta"]
                for g in generators) or \
            any(g["kind"] == "mumford"
                and g["name"] not in (spec.get("mumford_meta") or {})
                for g in generators):
        raise Refuse(f"E2 {name}-enlarged: kind-tagged generators "
                     f"{generators!r} do not match basis/kinds "
                     f"{spec['basis']!r}")
    gamma = []
    for gen in generators:
        bname = gen["name"]
        want = selmer["d0_coords"] if gen["kind"] == "D0" and \
            bname not in spec["basis_coords"] else \
            spec["basis_coords"][bname]
        got = (sl.get("basis_coords") or {}).get(bname)
        if got != want or (sl.get("coords") or {}).get(bname) != want:
            raise Refuse(f"E2 {name}-enlarged: basis coords {bname}="
                         f"{got!r} != pinned {want!r}")
        gamma.append(list(want))
    for bname, want in spec["nonbasis_coords"].items():
        if (sl.get("coords") or {}).get(bname) != want:
            raise Refuse(f"E2 {name}-enlarged: non-basis check coords "
                         f"{bname}={(sl.get('coords') or {}).get(bname)!r}"
                         f" != pinned {want!r} (relation/calibration)")
    orbit_meta = sl.get("orbit") or {}
    if set(orbit_meta) != set(spec["orbit_meta"]):
        raise Refuse(f"E1 {name}-enlarged: orbit divisor set "
                     f"{sorted(orbit_meta)} != {sorted(spec['orbit_meta'])}")
    for dstr, (fams, phi) in spec["orbit_meta"].items():
        entry = orbit_meta[dstr]
        cname = f"D{dstr}"
        want_coords = (spec["basis_coords"].get(cname)
                       or spec["nonbasis_coords"].get(cname))
        if entry.get("d") != int(dstr) or \
                entry.get("families") != fams or \
                entry.get("phi") != phi or \
                entry.get("coords") != want_coords or \
                entry.get("pairing") != combo(selmer["cols"],
                                              want_coords):
            raise Refuse(f"E1 {name}-enlarged: orbit {cname} "
                         "d/families/phi/coords/pairing disagrees "
                         "with spec table / sigma*coords "
                         f"({fams}, phi={phi}, {want_coords})")
    mumford_meta = spec.get("mumford_meta") or {}
    mumford = sl.get("mumford") or {}
    if set(mumford) != set(mumford_meta):
        raise Refuse(f"E1 {name}-enlarged: mumford generator set "
                     f"{sorted(mumford)} != {sorted(mumford_meta)} "
                     "(Mumford generator in orbit block / orbit "
                     "divisor in mumford block / non-basis promotion "
                     "all refuse here)")
    for mname, meta in mumford_meta.items():
        entry = mumford[mname]
        want_coords = (spec["basis_coords"].get(mname)
                       or spec["nonbasis_coords"].get(mname))
        u, v, q = meta["u"], meta["v"], entry.get("q")
        # Exact division re-checked from pins alone by integer
        # convolution: v^2 - f_t = u*q, f_t coeffs [1] + [4]*(2t-1).
        # Coords are not re-derived here (no local log in the
        # generator); provenance is the artefact, cross-checked
        # against the registry pins.
        exact = (isinstance(q, list)
                 and all(type(c) is int for c in q)
                 and len(u) == meta["degree"] + 1 and u[-1] == 1
                 and len(v) == meta["degree"] and v[-1] != 0
                 and _poly_mul(u, q) == [
                     a - b for a, b in zip(
                         _poly_mul(v, v) + [0] * (2 * spec["t"]
                                                  - len(_poly_mul(v, v))),
                         [1] + [4] * (2 * spec["t"] - 1))])
        if entry.get("u") != u or entry.get("v") != v or \
                entry.get("coords") != want_coords or \
                entry.get("pairing") != combo(selmer["cols"],
                                              want_coords) or \
                not exact:
            raise Refuse(f"E1 {name}-enlarged: mumford {mname} "
                         "u/v/coords/pairing/exact-division disagrees "
                         f"with mumford_meta pins (deg {meta['degree']}, "
                         f"coords {want_coords}); v sign flip and "
                         "u/v drift refuse, never silently accept")
    if "crack21_deg15" in mumford_meta and _contains_vector(
            orbit, [0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0]):
        raise Refuse(f"E2 {name}-enlarged: crack21_deg15 wrong "
                     "header coords [0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0] "
                     "present in artefact (swarm109 adjudicated "
                     "vector is [0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 0])")
    # Relations A/B in coords: sum over each family = d0Coords.
    # Orbit divisors only -- Mumford generators never enter either sum.
    for fam in ("A", "B"):
        acc = [0] * s
        for dstr, (fams, _phi) in spec["orbit_meta"].items():
            if fam in fams:
                c = (sl["coords"])[f"D{dstr}"]
                acc = [a ^ b for a, b in zip(acc, c)]
        if acc != selmer["d0_coords"]:
            raise Refuse(f"E4 {name}-enlarged: relation {fam} coords "
                         f"sum {acc} != d0Coords "
                         f"{selmer['d0_coords']} (D0 calibration)")
    cols, zero = selmer["cols"], [0] * d
    if combo(cols, selmer["d0_coords"]) != selmer["sigma_d0"]:
        raise Refuse(f"E4 {name}-enlarged: D0 calibration combo"
                     "(sigmaCols, d0Coords) != sigmaD0")
    if gf2_rank(gamma) != s:
        raise Refuse(f"E4 {name}-enlarged: basis coords rank "
                     f"{gf2_rank(gamma)} != s={s} (non-spanning basis)")
    coeffs = all_coeffs(s)
    span = sorted({tuple(combo(gamma, c)) for c in coeffs})
    if span != sorted({tuple(c) for c in coeffs}):
        raise Refuse(f"E4 {name}-enlarged: span(gammaCoords) != F2^{s}")
    pi2 = sorted({tuple(combo(cols, combo(gamma, c)))
                  for c in coeffs})
    im = sorted({tuple(combo(cols, c)) for c in coeffs})
    if pi2 != im or len(pi2) != 2 ** s:
        raise Refuse(f"E4 {name}-enlarged: pi2(Gamma_enlarged) != "
                     f"im(sigma) as sets ({len(pi2)} vs {len(im)}, "
                     f"want {2 ** s}; old pi2(<D0>) has 2)")
    for field, mine in (("pi2_enlarged", pi2), ("im_sigma", im)):
        theirs = sl.get(field)
        if not isinstance(theirs, list) or \
                sorted(tuple(v) for v in theirs) != mine or \
                len(theirs) != len(mine):
            raise Refuse(f"E4 {name}-enlarged: artefact {field} "
                         "enumeration (drop/duplicate/old-pi2 "
                         "substitution) != recomputed enumeration")
    if sl.get("span_enlarged") != s or \
            sl.get("pi2_eq_im_sigma") != 1 or \
            sl.get("cond1_enlarged") != 1 or \
            sl.get("cond2_vacuous_enlarged") != 1:
        raise Refuse(f"E1 {name}-enlarged: artefact span/pi2_eq/"
                     "cond1/cond2 verdict fields not all discharged")
    row = dict(spec=spec, selmer=selmer, orbit_path=orbit_path,
               orbit_sha256=sha256_file(orbit_path),
               mutations_rejected=orbit["mutations_rejected"],
               s=s, cols=cols, sigma_d0=selmer["sigma_d0"], zero=zero,
               gamma=gamma, pi2=[list(v) for v in pi2],
               im=[list(v) for v in im],
               d0_coords=list(selmer["d0_coords"]))
    simulate_enlarged(row)
    return row


def simulate_enlarged(row):
    """Spec section 4: simulate every emitted enlarged theorem."""
    spec, s, d = row["spec"], row["s"], row["spec"]["local_dim"]
    name = spec["display"]
    coeffs = all_coeffs(s)
    span = [combo(row["gamma"], c) for c in coeffs]

    def need(cond, what):
        if not cond:
            raise Refuse(f"E5 {name}-enlarged: simulation of {what} "
                         "is FALSE; refusing to emit")

    need(all(len(c) == d for c in row["cols"]) and len(row["cols"]) == s
         and all(len(v) == s for v in row["gamma"])
         and len(row["gamma"]) == s
         and all(len(v) == d for v in row["pi2"])
         and len(row["pi2"]) == 2 ** s
         and len({tuple(v) for v in row["pi2"]}) == 2 ** s
         and all(len(v) == d for v in row["im"])
         and len(row["im"]) == 2 ** s
         and len({tuple(v) for v in row["im"]}) == 2 ** s,
         f"shape_{spec['infix']}_enlarged")
    need(all(c in span for c in coeffs),
         f"span_gamma_{spec['infix']}_enlarged_eq_univ")
    need(all(combo(row["cols"], c) != row["zero"] or c in span
             for c in coeffs), f"cond1_{spec['infix']}_enlarged")
    need(row["im"] == row["pi2"],
         f"cond2_{spec['infix']}_im_eq_pi2Gamma_enlarged")


# --------------------------------------------------------------------------
# Lean emission.  Templates reproduce the C7/C13 sections byte-identically
# and instantiate the design section 2 shape for t6/t8.
# --------------------------------------------------------------------------

def bools(vec):
    return "[" + ", ".join("true" if x else "false" for x in vec) + "]"


def vec_list_def(name, ty, vecs):
    lines = [f"def {name} : {ty} :=", "  ["]
    for i, vec in enumerate(vecs):
        comma = "," if i < len(vecs) - 1 else ""
        lines.append(f"    {bools(vec)}{comma}")
    lines.append("  ]")
    return "\n".join(lines)


def data_section(curve):
    spec, sfx = curve["spec"], curve["spec"]["suffix"]
    local_dim, s = spec["local_dim"], curve["s"]
    out = []
    if spec.get("selmer_only"):
        out.append(f"/-! ## Generated data: {spec['display']} "
                   f"(localDim {local_dim}, s = {s}, kerSigmaDim = 0)\n"
                   "    Selmer-only vacuity (im_eq_pi2Gamma): no q "
                   "export, no\n"
                   "    halving; GRH-free (bnfcertify=1), isoUsed = "
                   "depUsed = 0 (see\n"
                   f"    header). Note zero{local_dim}'s suffix is the "
                   "localDim, not a curve\n"
                   "    index. -/")
    elif spec["key"] == "c13":
        out.append(f"/-! ## Generated data: C13 (localDim 27, s = 2, "
                   "kerSigmaDim = 0)\n    GRH-ambient; Selmer-verifier "
                   "FAIL unadjudicated (see header). -/")
    elif spec["key"] in CERTIFY_BACKED:
        dep = curve["selmer"]["dep_used"] if curve["selmer"] else None
        out.append(f"/-! ## Generated data: {spec['display']} "
                   f"(localDim {local_dim}, s = {s}, kerSigmaDim = 0)\n"
                   f"    GRH-free (bnfcertify=1); depUsed = {dep} "
                   f"(see header). Note zero{local_dim}'s suffix is the "
                   "localDim,\n    not a curve index. -/")
    elif spec["key"] == "c19":
        out.append(f"/-! ## Generated data: C19 "
                   f"(localDim {local_dim}, s = {s}, kerSigmaDim = 0)\n"
                   "    GRH-ambient + isoUsed = 1 (kerDimUpper = 7); "
                   "see header gates. -/")
    elif spec.get("claim_note"):
        out.append(f"/-! ## Generated data: {spec['display']} "
                   f"(localDim {local_dim}, s = {s}, kerSigmaDim = 0)\n"
                   f"    GRH-conditional (certify 0/0); "
                   f"{spec['claim_note']} (see header gates). -/")
    else:
        out.append(f"/-! ## Generated data: {spec['display']} "
                   f"(localDim {local_dim}, s = {s}, kerSigmaDim = 0) -/")
    out.append("")
    out.append(f"/-- Columns of \u03c3 at {spec['display']}"
               f"{spec['sigma_cols_note']}. -/")
    out.append(vec_list_def(f"sigmaCols{sfx}", "List (List Bool)",
                            curve["cols"]))
    out.append("")
    out.append(f"/-- \u03c3(D0) at {spec['display']}, d0Coords = "
               f"{curve['d0_coords']}{spec['sigma_d0_note']}. -/")
    out.append(f"def sigmaD0_{sfx} : List Bool :=")
    out.append(f"  {bools(curve['sigma_d0'])}")
    if not spec.get("selmer_only"):
        # Selmer-only: no pi2Gamma/testLabels defs -- without a shape
        # theorem they would be unpinned decoration; labels are pinned
        # by the spec-pinned Selmer sha256 in the header instead, and
        # pi2(Gamma) appears as the literal [zero9, sigmaD0_4] in the
        # cond2 theorem, exactly as at C7.
        out.append("")
        out.append(f"/-- \u03c0\u2082(\u0393) at {spec['display']} = "
                   "{0, \u03c3(D0)}. -/")
        out.append(vec_list_def(f"pi2Gamma{sfx}", "List (List Bool)",
                                [curve["zero"], curve["sigma_d0"]]))
    if spec["emit_qset"]:
        out.append("")
        if spec["key"] == "c13":
            out.append("/-- qSet13 = Y, the computed halving q-set at "
                       "C13 (|Y| = 4).\n    Its status as "
                       "q(i(X)+\u0393) is labelled S1b, not proved "
                       "here;\n    only the finite intersection check "
                       "cond2_c13 is. -/")
        else:
            out.append(f"/-- qSet{sfx} = Y, the computed halving q-set "
                       f"at {spec['display']} (|Y| = {len(curve['Y'])}), "
                       "export order.\n    Its status as "
                       "q(i(X)+\u0393) is labelled S1b, not proved "
                       "here;\n    only the finite intersection check "
                       f"cond2_{spec['infix']} is. -/")
        out.append(vec_list_def(f"qSet{sfx}", "List (List Bool)",
                                curve["Y"]))
    if not spec.get("selmer_only"):
        out.append("")
        out.append(f"/-- Pairing-coordinate labels pinning the "
                   f"{spec['display']} vectors above{spec['labels_note']}. -/")
        lines = [f"def testLabels{sfx} : List String :=", "  ["]
        for i, lbl in enumerate(curve["labels"]):
            comma = "," if i < len(curve["labels"]) - 1 else ""
            lines.append(f'    "{lbl}"{comma}')
        lines.append("  ]")
        out.append("\n".join(lines))
    return "\n".join(out)


def shape_theorem(curve):
    spec, sfx, s = curve["spec"], curve["spec"]["suffix"], curve["s"]
    d = spec["local_dim"]
    clauses = [
        f"(∀ col ∈ sigmaCols{sfx}, col.length = {d})",
        f"sigmaCols{sfx}.length = {s}",
        f"sigmaD0_{sfx}.length = {d}",
        f"(∀ v ∈ pi2Gamma{sfx}, v.length = {d})",
        f"pi2Gamma{sfx} = [zero{d}, sigmaD0_{sfx}]",
    ]
    if spec["emit_qset"]:
        clauses.append(f"(∀ y ∈ qSet{sfx}, y.length = {d})")
        clauses.append(f"qSet{sfx}.length = {len(curve['Y'])}")
        # Nodup conjunct only for the t6/t8 extension and only when the
        # generator asserted Y duplicate-free (design section 2); the
        # legacy C13 shape theorem is reproduced without it.
        if (spec["key"] in CERTIFY_BACKED or spec["key"] in {"c19", "t12", "t14", "t10", "t11"}) and curve["y_nodup"]:
            clauses.append(f"qSet{sfx}.Nodup")
    clauses += [
        f"testLabels{sfx}.length = {d}",
        f"(allCoeffs {s}).length = {2 ** s}",
        f"(∀ c ∈ allCoeffs {s}, c.length = {s})",
    ]
    body = " ∧\n    ".join(clauses)
    return (f"theorem shape_{spec['infix']} :\n    {body} := by\n"
            "  decide +kernel")


def cond1_theorem(curve):
    spec, sfx, s = curve["spec"], curve["spec"]["suffix"], curve["s"]
    return (f"theorem cond1_{spec['infix']} :\n"
            f"    ∀ c ∈ allCoeffs {s}, combo sigmaCols{sfx} c = "
            f"zero{spec['local_dim']} →\n"
            f"      c = {bools([0] * s)} ∨ c = {bools(curve['d0_coords'])}"
            " := by\n  decide +kernel")


def ker_theorem(curve):
    spec, sfx, s = curve["spec"], curve["spec"]["suffix"], curve["s"]
    if spec["key"] == "c7":
        doc = ("/-- Stronger finite fact at C7 (kerSigmaDim = 0 in the "
               "export):\n    only the zero coefficients map to zero. -/")
    elif spec["key"] == "c13":
        doc = ("/-- Stronger finite fact at C13 (kerSigmaDim = 0 in the "
               "export):\n    only the zero coefficients map to zero. "
               "GRH-ambient input;\n    see header gates. -/")
    elif spec["key"] in CERTIFY_BACKED:
        dep = curve["selmer"]["dep_used"] if curve["selmer"] else None
        doc = (f"/-- Stronger finite fact at {spec['display']} "
               "(kerSigmaDim = 0 in the export):\n    only the zero "
               f"coefficients map to zero. GRH-free input;\n    "
               f"depUsed = {dep} (see header). -/")
    elif spec["key"] == "c19":
        doc = ("/-- Stronger finite fact at C19 (kerSigmaDim = 0 in "
               "the export):\n    only the zero coefficients map to "
               "zero. GRH-ambient +\n    isoUsed = 1 input; see "
               "header gates. -/")
    elif spec.get("claim_note"):
        doc = (f"/-- Stronger finite fact at {spec['display']} "
               "(kerSigmaDim = 0 in the export):\n    only the zero "
               "coefficients map to zero. GRH-conditional "
               f"(certify 0/0);\n    {spec['claim_note']} "
               "(see header gates). -/")
    else:
        doc = (f"/-- Stronger finite fact at {spec['display']} "
               "(kerSigmaDim = 0 in the export):\n    only the zero "
               "coefficients map to zero. -/")
    return (f"{doc}\n"
            f"theorem ker_sigma_{spec['infix']}_trivial :\n"
            f"    ∀ c ∈ allCoeffs {s}, combo sigmaCols{sfx} c = "
            f"zero{spec['local_dim']} →\n"
            f"      c = {bools([0] * s)} := by\n  decide +kernel")


def sigma_d0_theorem(curve):
    spec, sfx, s = curve["spec"], curve["spec"]["suffix"], curve["s"]
    return (f"theorem sigmaD0_{spec['infix']}_eq :\n"
            f"    combo sigmaCols{sfx} {bools(curve['d0_coords'])} = "
            f"sigmaD0_{sfx} := by\n  decide +kernel")


def cond2_theorems(curve):
    """Returns list of theorem texts for the cond2 section."""
    spec, sfx, s = curve["spec"], curve["spec"]["suffix"], curve["s"]
    d = spec["local_dim"]
    if spec["vacuity"]:
        return [(f"theorem cond2_{spec['infix']}_im_eq_pi2Gamma :\n"
                 f"    (allCoeffs {s}).map (combo sigmaCols{sfx}) = "
                 f"[zero{d}, sigmaD0_{sfx}] ∧\n"
                 f"    sigmaD0_{sfx} ≠ zero{d} := by\n"
                 "  decide +kernel")]
    out = []
    # Design section 4 fallback: |Y| > 512 splits cond2 per element
    # (same statement shape per element, still decide +kernel).
    if len(curve["Y"]) > 512:
        for i, y in enumerate(curve["Y"]):
            out.append(
                f"theorem cond2_{spec['infix']}_{i} :\n"
                f"    {bools(y)} ∈ (allCoeffs {s}).map "
                f"(combo sigmaCols{sfx}) →\n"
                f"      {bools(y)} = zero{d} ∨ {bools(y)} = "
                f"sigmaD0_{sfx} := by\n  decide +kernel")
    else:
        out.append(
            f"theorem cond2_{spec['infix']} :\n"
            f"    ∀ y ∈ qSet{sfx},\n"
            f"      y ∈ (allCoeffs {s}).map (combo sigmaCols{sfx}) →\n"
            f"      y = zero{d} ∨ y = sigmaD0_{sfx} := by\n"
            "  decide +kernel")
    if spec["key"] == "c13":
        out.append(
            "/-- The excluded im-\u03c3 elements at C13 "
            "(cond2_excluded_in_Y = []\n    in the export): neither "
            "\u03c3 column lies in qSet13. -/\n"
            "theorem cond2_c13_columns_excluded :\n"
            "    ∀ col ∈ sigmaCols13, col ∉ qSet13 := by\n"
            "  decide +kernel")
        out.append(
            "/-- Full C13 colspace enumeration, for the labelled layer's\n"
            "    reference: [0, col\u2081, col\u2082, \u03c3(D0)] in "
            "allCoeffs order. -/\n"
            "theorem im_sigma_c13_enumeration :\n"
            "    (allCoeffs 2).map (combo sigmaCols13) =\n"
            "      [zero27] ++ sigmaCols13 ++ [sigmaD0_13] := by\n"
            "  decide +kernel")
    else:
        n_excl = 2 ** s - 2
        out.append(
            f"/-- The {n_excl} excluded im-\u03c3 elements at "
            f"{spec['display']} (cond2_excluded_in_Y = []\n    in the "
            "export): no non-\u03c0\u2082(\u0393) colspace member lies "
            f"in qSet{sfx}. -/\n"
            f"theorem cond2_{spec['infix']}_excluded :\n"
            f"    ∀ v ∈ (allCoeffs {s}).map (combo sigmaCols{sfx}),\n"
            f"      v ≠ zero{d} → v ≠ sigmaD0_{sfx} → v ∉ qSet{sfx} "
            ":= by\n  decide +kernel")
        if spec.get("enum_nodup", True):
            out.append(
                f"/-- Full {spec['display']} colspace enumeration size/"
                "distinctness, for the\n    labelled layer's reference "
                f"(kerSigmaDim = 0 content). -/\n"
                f"theorem im_sigma_{spec['infix']}_enumeration :\n"
                f"    ((allCoeffs {s}).map (combo sigmaCols{sfx})).length "
                f"= {2 ** s} \u2227\n"
                f"    ((allCoeffs {s}).map (combo sigmaCols{sfx})).Nodup "
                ":= by\n  decide +kernel")
        else:
            out.append(
                f"/-- Full {spec['display']} colspace enumeration size, "
                "for the\n    labelled layer's reference "
                f"(kerSigmaDim = 0 content). -/\n"
                f"theorem im_sigma_{spec['infix']}_enumeration :\n"
                f"    ((allCoeffs {s}).map (combo sigmaCols{sfx})).length "
                f"= {2 ** s} := by\n  decide +kernel")
    return out


def enlarged_section(row):
    """Data defs + four theorems for one enlarged slice (spec 3/5).

    C13 reuses sigmaCols13/sigmaD0_13/zero27 from the q_computed row
    (render asserts byte-equality of what would be emitted); t15
    emits sigmaCols15/sigmaD0_15 fresh.  No enlarged q-set def and
    no testLabels analogue: absence is the point (spec section 3).
    """
    spec, sfx, s, d = row["spec"], row["spec"]["suffix"], row["s"], \
        row["spec"]["local_dim"]
    infix = spec["infix"]
    def _annotate(gen):
        if gen["kind"] == "D0":
            return gen["name"]
        if gen["kind"] == "orbit":
            fams_, phi = spec["orbit_meta"][str(gen["d"])]
            return f"{gen['name']} ({'/'.join(fams_)}, phi={phi})"
        return (f"{gen['name']} (Mumford deg {gen['degree']}, "
                f"u|v^2-f_{spec['t']} exact)")
    fams = ", ".join(_annotate(g) for g in spec["generators"])
    out = [f"/-! ## Enlarged Gamma: {spec['display']} "
           f"(localDim {d}, s = {s}, kerSigmaDim = 0)\n"
           "    tag = im_eq_pi2Gamma_enlarged, q_computed = 0; "
           "GRH-ambient,\n"
           "    Stage-1 not true-annihilator (see header ceilings). "
           "Basis-only\n"
           f"    Gamma_enlarged = <{', '.join(spec['basis'])}>; "
           + (f"non-basis {','.join(spec['nonbasis_coords'])} are\n"
              "    relation/calibration checks, not generators. -/"
              if spec.get("mumford_meta") else
              "non-basis orbit\n"
              "    divisors are relation/calibration checks, not "
              "generators. -/")]
    if not spec["reuse_sigma"]:
        out += ["", f"/-- Columns of \u03c3 at {spec['display']} "
                "(enlarged row; no q export). -/",
                vec_list_def(f"sigmaCols{sfx}", "List (List Bool)",
                             row["cols"]),
                "", f"/-- \u03c3(D0) at {spec['display']}, "
                f"d0Coords = {row['d0_coords']}. -/",
                f"def sigmaD0_{sfx} : List Bool :=",
                f"  {bools(row['sigma_d0'])}"]
    out += ["",
            f"/-- Basis coords of Gamma_enlarged at {spec['display']}: "
            f"{fams};\n    basis-only Gamma_enlarged, S1c wording in "
            "header. -/",
            vec_list_def(f"gammaCoords{sfx}Enlarged",
                         "List (List Bool)", row["gamma"]),
            "",
            f"/-- pi2(Gamma_enlarged) at {spec['display']}: sorted "
            f"enumeration,\n    {2 ** s} vectors of length {d}. -/",
            vec_list_def(f"pi2Gamma{sfx}Enlarged", "List (List Bool)",
                         row["pi2"]),
            "",
            f"/-- im(sigma) at {spec['display']}: sorted enumeration, "
            f"{2 ** s} vectors\n    of length {d}. -/",
            vec_list_def(f"imSigma{sfx}", "List (List Bool)",
                         row["im"]),
            "",
            f"theorem shape_{infix}_enlarged :\n"
            f"    (\u2200 col \u2208 sigmaCols{sfx}, col.length = {d}) "
            "\u2227\n"
            f"    sigmaCols{sfx}.length = {s} \u2227\n"
            f"    (\u2200 v \u2208 gammaCoords{sfx}Enlarged, "
            f"v.length = {s}) \u2227\n"
            f"    gammaCoords{sfx}Enlarged.length = {s} \u2227\n"
            f"    (\u2200 v \u2208 pi2Gamma{sfx}Enlarged, "
            f"v.length = {d}) \u2227\n"
            f"    pi2Gamma{sfx}Enlarged.length = {2 ** s} \u2227 "
            f"pi2Gamma{sfx}Enlarged.Nodup \u2227\n"
            f"    (\u2200 v \u2208 imSigma{sfx}, v.length = {d}) "
            "\u2227\n"
            f"    imSigma{sfx}.length = {2 ** s} \u2227 "
            f"imSigma{sfx}.Nodup := by\n"
            "  decide +kernel",
            "",
            f"theorem span_gamma_{infix}_enlarged_eq_univ :\n"
            f"    \u2200 c \u2208 allCoeffs {s},\n"
            f"      c \u2208 (allCoeffs {s}).map "
            f"(combo gammaCoords{sfx}Enlarged) := by\n"
            "  decide +kernel",
            "",
            f"theorem cond1_{infix}_enlarged :\n"
            f"    \u2200 c \u2208 allCoeffs {s}, combo sigmaCols{sfx} "
            f"c = zero{d} \u2192\n"
            f"      c \u2208 (allCoeffs {s}).map "
            f"(combo gammaCoords{sfx}Enlarged) := by\n"
            "  decide +kernel",
            "",
            f"/-- Headline at {spec['display']}: pi2(Gamma_enlarged) "
            "= im(sigma) as\n    sorted lists; cond2 for every q-set "
            "follows at the S1c layer,\n    not in this file. -/",
            f"theorem cond2_{infix}_im_eq_pi2Gamma_enlarged :\n"
            f"    imSigma{sfx} = pi2Gamma{sfx}Enlarged := by\n"
            "  decide +kernel"]
    return "\n".join(out)


DEFS_TEMPLATE = """namespace GoormaghtighH2StollCond2

/-- Coordinatewise xor of two F\u2082 vectors (zipWith; lengths are
    pinned by the shape guards below, so truncation never bites
    on the transcribed data). -/
def xorVec : List Bool → List Bool → List Bool :=
  List.zipWith Bool.xor

/-- F\u2082-linear combination of `cols` selected by `coeffs`:
    fold xor over the selected columns, starting from the zero
    vector of the first column's length (localDim). -/
def combo (cols : List (List Bool)) (coeffs : List Bool) :
    List Bool :=
  (cols.zip coeffs).foldl
    (fun acc p => if p.2 then xorVec acc p.1 else acc)
    (List.replicate
      (match cols with | [] => 0 | c :: _ => c.length) false)

/-- {allcoeffs_doc} -/
def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]
"""

ALLCOEFFS_DOC_LEGACY = (
    "All 2^s coefficient vectors (s \u2264 2 here). Order: for s = 2,\n"
    "    [00, 10, 01, 11] reading each list left-to-right, so the\n"
    "    colspace enumeration is [0, col\u2081, col\u2082, "
    "col\u2081 \u2295 col\u2082].")

ALLCOEFFS_DOC_EXTENDED = (
    "All 2^s coefficient vectors (s \u2264 3 here). Order: first\n"
    "    coordinate fastest; for s = 2, [00, 10, 01, 11] reading each\n"
    "    list left-to-right, so the colspace enumeration is\n"
    "    [0, col\u2081, col\u2082, col\u2081 \u2295 col\u2082]; for "
    "s = 3 it is [000, 100, 010, 110,\n"
    "    001, 101, 011, 111].")

ALLCOEFFS_DOC_S6 = (
    "All 2^s coefficient vectors (s \u2264 6 here). Order: first\n"
    "    coordinate fastest; for s = 2, [00, 10, 01, 11] reading each\n"
    "    list left-to-right, so the colspace enumeration is\n"
    "    [0, col\u2081, col\u2082, col\u2081 \u2295 col\u2082].")

ALLCOEFFS_DOC_GENERIC = (
    "All 2^s coefficient vectors. Order: first coordinate\n"
    "    fastest; for s = 2, [00, 10, 01, 11] reading each list\n"
    "    left-to-right, so the colspace enumeration is\n"
    "    [0, col\u2081, col\u2082, col\u2081 \u2295 col\u2082].")

# Historical friction footers of the pre-extension file, preserved verbatim
# (they are swarm history, not generated data) whenever C7/C13 sections
# are emitted, so regeneration keeps the file tail byte-identical.
LEGACY_FOOTERS = '''/-
  Friction footer (swarm7 4/10, this file only; no Lean run,
  no git, no heavy CAS by author \u2014 main agent serializes the
  \u00a75 step 1 check):
  - Slowed by: plan \u00a71 gates (stoll_q verifier PASS, C13 Selmer
    verifier FAIL adjudication) are still open, yet Stage I
    transcription was tasked now; resolved by transcribing with
    the gates flagged in the header and C13 explicitly not
    certificate-grade, rather than silently freezing disputed
    coordinates as cert data. Also the generator itself could
    not be persisted (disjoint scope: this file only), so
    byte-identical regeneration depends on the header's
    generator description until main homes the script.
  - Guessed: `decide` closes every finite check at these sizes
    (\u226427-bit vectors, \u22644 combos, |Y| = 4), including the
    \u2200-\u2208-list forms via core decidableBAll; fallback
    `decide +kernel` pre-registered in the header. `combo`'s
    zero-vector length taken from the first column (plan \u00a73
    sketch left the localDim source implicit); shape guards
    pin every column/Y/label length so zip truncation in
    xorVec/combo cannot bite on this data.
  - Rule that would help: when a plan's \u00a71-style gates precede
    transcription but a swarm brief tasks transcription first,
    the brief should say whether to transcribe-with-gates-
    flagged (done here) or wait; and generated-file briefs
    should name a home for the generator script so regeneration
    is a diff, not a reconstruction from a header description.
-/

/-
  Friction footer (swarm8 1/10, this file only; no Lean run,
  no git, no heavy CAS by author \u2014 main agent rechecks):
  - Slowed by: the EXIT:1 log's nine `decide` failures look
    like nine problems but are one: the `:86` synthInstanceFailed
    (`OfNat \u2115 0`, absent in Init.Prelude-only/no-import files)
    broke `allCoeffs`, and every failing `decide` is exactly a
    statement mentioning `allCoeffs` (stuck terms all contain
    it); the three `allCoeffs`-free checks passed. Diagnosing
    that correlation, not restating statements, was the work.
  - Guessed: constructor patterns `Nat.zero`/`Nat.succ`
    elaborate Prelude-only (no OfNat/HAdd needed) and
    `decide +kernel` syntax is available wherever plain
    `decide` was (same core tactic); kernel reduction then
    unfolds `allCoeffs`/`combo` at these sizes. Statements
    deliberately unchanged (no Bool-equality restatement):
    the labelled S1a/S1c/S1b layer consumes the \u2200-\u2208 forms,
    and the finite content was verified true by an author-side
    Python simulation of the transcribed Bool data (all shape/
    cond1/ker/\u03c3(D0)/cond2/enumeration checks true), so a
    recheck failure would be elaboration, not false data.
  - Rule that would help: no-import draft briefs should state
    "Prelude-only: no numeral patterns, no OfNat" up front \u2014
    or decide once whether standalone drafts may `import Init`
    (one line, would also have fixed `:86`) instead of each
    author rediscovering the Prelude boundary from a check log.
-/
'''


def header_text(curves, warnings, enlarged=()):
    names = ", ".join(c["spec"]["display"] for c in curves)
    lines = []
    lines.append(f"  H2 Stoll cond1/cond2 finite layer, curves {names}"
                 + (" + enlarged-Gamma rows "
                    + ", ".join(r["spec"]["display"] for r in enlarged)
                    if enlarged else "") + ".")
    lines.append("  Stage I of drafts/lean_cond2_wiring_plan.md "
                 "(\u00a73, \u00a75 step 1), extended per")
    lines.append("  drafts/cond2_bridge_t6t8_design.md: standalone "
                 "finite checks only.")
    lines.append("  NO bridge edit: `curve_B` in "
                 "h2_spectral_bridge_full.lean is")
    lines.append("  unchanged and still open modulo the labelled "
                 "S1a/S1c identification")
    if any(c["spec"]["key"] in {"t12", "t14", "t10", "t11"}
           for c in curves):
        _grh = "C13/C19" + "".join(
            "/" + c["spec"]["display"] for c in curves
            if c["spec"]["key"] in {"t12", "t14", "t10", "t11"})
        lines.append(f"  (+ S1b and GRH at {_grh}, iso row at "
                     "C19) and Coleman")
        lines.append("  shape/vanishes. Nothing here")
    elif any(c["spec"]["key"] == "c19" for c in curves):
        lines.append("  (+ S1b and GRH at C13/C19, iso row at C19) and "
                     "Coleman")
        lines.append("  shape/vanishes. Nothing here")
    else:
        lines.append("  (+ S1b and GRH at C13) and Coleman "
                     "shape/vanishes. Nothing here")
    lines.append(f"  closes {names}.")
    lines.append("")
    lines.append("  GENERATED FILE \u2014 do not hand-edit the Bool lists "
                 "below.")
    lines.append("  Generator: drafts/gen_cond2_bridge.py (persisted; "
                 "refuse-to-emit")
    lines.append("  assertions A1\u2013A6 of cond2_bridge_t6t8_design.md "
                 "\u00a73, incl. the")
    lines.append("  full-kernel s = kerDim gate and a Python simulation "
                 "of every")
    lines.append("  emitted theorem; --check regenerates and diffs). "
                 "Inputs:")
    for c in curves:
        spec = c["spec"]
        if spec.get("selmer_only"):
            lines.append(f"  - {spec['display']} Selmer only (no q "
                         f"export; vacuity): {c['selmer']['path']}")
            continue
        lines.append(f"  - {spec['display']} q export: {c['q_path']}")
        if c["selmer"]:
            lines.append(f"    {spec['display']} Selmer:   "
                         f"{c['selmer']['path']}")
    for r in enlarged:
        lines.append(f"  - {r['spec']['display']}-enlarged Selmer: "
                     f"{r['selmer']['path']}")
        lines.append(f"    {r['spec']['display']}-enlarged orbit "
                     f"verifier artefact: {r['orbit_path']}")
    lines.append("  sigmaCols = transpose of sigma.sigmaMatrix "
                 "(row-major localDim \u00d7 s")
    lines.append("  in JSON, columns here so colspace enumeration is a "
                 "fold);")
    lines.append("  sigmaD0 = sigma.sigmaD0; pi2Gamma = sigma.pi2Gamma; "
                 "qSet = Y in")
    lines.append("  export order (C7's validation-only Y is deliberately "
                 "not")
    lines.append("  transcribed, see below); testLabels = "
                 "header.testLabels.")
    lines.append("  Regeneration from the same JSON must be "
                 "byte-identical.")
    lines.append("")
    lines.append("  Frozen inputs:")
    for c in curves:
        spec, h = c["spec"], c["header"]
        sel = c["selmer"]
        if spec.get("selmer_only"):
            # Absent fields stay absent: no N_pair/disk/depth/|Y|/
            # constancy/code_hash placeholders on this path.
            lines.append(f"  - {spec['display']} selmer_json_sha256 = "
                         f"{sel['sha256']} (spec-pinned),")
            lines.append("    tag = im_eq_pi2Gamma, GRH = "
                         f"{str(spec['grh']).lower()}, branch = "
                         f"{spec['branch']},")
            lines.append(f"    s = kerDim = {c['s']}, d0Coords = "
                         f"{c['d0_coords']},")
            lines.append(f"    depUsed = {sel['dep_used']}, isoUsed = "
                         f"{sel['iso_used']}, certifyMode/Result = "
                         f"{sel['certify_mode']}/{sel['certify_result']} "
                         f"({sel['certify_log'] or 'drafts/pari_20261219_t4_certify2.log'}),")
            lines.append("    scope: zone3 / closed_small_t slice only; "
                         "cond2 vacuous, q not computed, S1b n/a")
            continue
        lines.append(f"  - {spec['display']} export sha256  = "
                     f"{c['q_sha256']}")
        lines.append(f"    selmer_json_sha256 = "
                     f"{h.get('selmer_json_sha256')}"
                     + ("" if sel else " (Selmer file not passed to "
                        "generator; pin transcribed, not re-verified)"))
        lines.append(f"    N_pair = {h.get('N_pair')}, tag = "
                     f"{spec['tag']}, GRH = {str(spec['grh']).lower()}, "
                     f"branch = {spec['branch']}, disk = "
                     f"{spec['disk'][1]} mod {spec['disk'][0]}, "
                     f"depth = {c['depth']}, |Y| = {len(c['Y'])},")
        lines.append(f"    constancy_at_mod = "
                     f"{h.get('constancy_at_mod')}, partition_used = "
                     f"{h.get('partition_used')}, s = kerDim = {c['s']}, "
                     f"d0Coords = {c['d0_coords']},")
        extra = f"    code_hash = {h.get('code_hash')}"
        if sel:
            extra += (f", depUsed = {sel['dep_used']}, isoUsed = "
                      f"{sel['iso_used']}, certifyMode/Result = "
                      f"{sel['certify_mode']}/{sel['certify_result']}"
                      + (f" ({sel['certify_log']})"
                         if sel["certify_log"] else ""))
        lines.append(extra)
        if spec.get("scope_note"):
            lines.append(f"    scope: {spec['scope_note']}")
        if spec["key"] == "c19" and sel:
            lines.append(f"    kerDimUpper = {sel['ker_dim_upper']}, "
                         f"kerDimNoIsoRows = {sel['ker_dim_no_iso']}")
    for r in enlarged:
        spec, sel = r["spec"], r["selmer"]
        lines.append(f"  - {spec['display']}-enlarged selmer_json_"
                     f"sha256 = {sel['sha256']} (passed in, pin "
                     "checked),")
        lines.append(f"    orbit verifier artefact sha256 = "
                     f"{r['orbit_sha256']} ({r['orbit_path']}; "
                     "independent verifier")
        lines.append(f"    {spec.get('verifier_citation', 'drafts/swarm105_orbit_cond2_verify.py')}, "
                     f"mutations_rejected = {r['mutations_rejected']}),")
        lines.append("    tag = im_eq_pi2Gamma_enlarged, q_computed "
                     "= 0 (no q export,")
        lines.append("    no qSet def; generator refuses a supplied "
                     "qSet \u2014 S1b not")
        lines.append("    applicable), GRH = true, isoUsed = 0, "
                     "certifyResult = 0,")
        lines.append(f"    kerDim = kerDimUpper = {r['s']}, "
                     "kerSigmaDim = 0, Stage-1 not")
        lines.append("    true-annihilator, S1a/S1c labelled "
                     "obligations outside this file.")
        lines.append(f"    Nothing here closes {spec['display']}. "
                     f"basis = {spec['basis']},")
        lines.append(f"    basis coords = {r['gamma']}, "
                     f"d0Coords = {r['d0_coords']},")
        lines.append(f"    omittedModelBadPrimes = "
                     f"{spec['expected_omitted']}, branch = "
                     f"{spec['branch']}, localDim = {spec['local_dim']}.")
        if spec["key"] == "c13":
            lines.append("    omittedModelBadPrimes = [269] \u2014 "
                         "completeness")
            lines.append("    debt stands; if discharge finds dim "
                         "Sel = 3 this row is void until")
            lines.append("    recomputed. Second cond2 route beside "
                         "landed q_computed row")
            lines.append("    cond2_c13 (primary until main decides "
                         "otherwise); this row deletes")
            lines.append("    nothing already landed. Reuses "
                         "sigmaCols13/sigmaD0_13/zero27.")
        if spec["key"] == "t15":
            lines.append("    cond2 halving fork retired for cond2 "
                         "(swarm103); do not quote the subset-diag")
            lines.append("    EXIT:4 as cond2 evidence either way.")
        if spec.get("mumford_meta"):
            _orbit_names = [g["name"] for g in spec["generators"]
                            if g["kind"] != "mumford"]
            _mum = [g for g in spec["generators"]
                    if g["kind"] == "mumford"]
            _degs = "/".join(dict.fromkeys(
                str(g["degree"]) for g in _mum))
            lines.append("    depUsed = 0, certifyMode = "
                         "certifyResult = 0, kerDim = kerDimUpper "
                         f"= {r['s']},")
            lines.append(f"    Basis {','.join(_orbit_names)} "
                         "(orbit) + "
                         + " + ".join(g["name"] for g in _mum[:-1])
                         + " +")
            lines.append(f"    {_mum[-1]['name']} (Mumford deg "
                         f"{_degs}, u|v^2-f_{spec['t']} exact); "
                         "non-basis")
            lines.append(f"    {','.join(spec['nonbasis_coords'])} "
                         "are relation/calibration checks, not")
            lines.extend(spec["mumford_header_lines"])
    if warnings:
        lines.append("")
        lines.append("  GENERATOR WARNINGS (flagged, not silently "
                     "absorbed):")
        for w in warnings:
            lines.append(f"  - {w}")
    lines.append("")
    lines.append("  PENDING GATES \u2014 read before citing this file:")
    keys = {c["spec"]["key"] for c in curves}
    gate = 1
    if keys & {"c7", "c13"}:
        lines.append(f"  {gate}. C13 half DISCHARGED: independent "
                     "stoll_q_verifier PASS")
        lines.append("     on record (drafts/stoll_q_c13_verify_20261220"
                     ".log, ok=1,")
        lines.append("     self-test PASS drafts/stoll_q_verifier_"
                     "selftest_c13_20261220.log);")
        lines.append("     this generator does not assert it. C7 half "
                     "DISCHARGED:")
        lines.append("     stoll_q_verifier PASS on record "
                     "(drafts/stoll_q_c7_verify_")
        lines.append("     20261220.log, ok=1; self-test PASS; "
                     "mutations M1-M4 EXIT:1")
        lines.append("     binding=sigmaMatrix/sigmaD0/testLabels/"
                     "selmerSha256,")
        lines.append("     drafts/stoll_q_c7_mutations_20261220.log). "
                     "Validation-only")
        lines.append("     corroboration: vacuity route remains the C7 "
                     "proof, S1b n/a.")
        gate += 1
    if "c13" in keys:
        lines.append(f"  {gate}. C13 Selmer verifier adjudicated: "
                     "generic verifier default")
        lines.append("     mode PASS, 0 errors / 4 warnings "
                     "(drafts/c13_selmer_verify_")
        lines.append("     20261220.log). Ceilings survive: GRH-ambient, "
                     "[269] omitted-")
        lines.append("     model-bad-prime completeness debt (do NOT gate "
                     "on --canonical;")
        lines.append("     canonical FAIL is that known debt), "
                     "exporter-asserted quadpair/")
        lines.append("     divpoly certs, Stage-1 not true-annihilator; "
                     "C13 rows must not")
        lines.append("     shrink `curve_B` on these logs alone.")
        gate += 1
    if keys & {"t6", "t8"}:
        lines.append(f"  {gate}. t6/t8: stoll_q_verifier.py PASS (Slot V) "
                     "is not asserted by")
        lines.append("     this generator and must be on record before "
                     "either curve")
        lines.append("     is quoted as cond2 PASS; S1a/S1b/S1c + Coleman "
                     "assembly")
        lines.append("     remain labelled obligations. t6 depUsed = 1 "
                     "must be quoted")
        lines.append("     with every t6 claim; both curves GRH-free "
                     "(bnfcertify=1).")
        gate += 1
    if "t5" in keys:
        lines.append(f"  {gate}. t5: stoll_q_verifier PASS on record "
                     "(drafts/stoll_q_t5_verify.log,")
        lines.append("     ok=1, binds export sha256 ca570485...2c6); "
                     "this generator does")
        lines.append("     not assert it. zone3/closed_small_t slice "
                     "only (y>2000, 4|y),")
        lines.append("     disk y = 0 mod 4, reps 4,8,...,32; not "
                     "all-y h_zone3_t5.")
        lines.append("     Second kernel vector UNIDENTIFIED "
                     "(d0Coords=[0, 1]; never")
        lines.append("     label d3). isoUsed=0, depUsed=0, GRH-free "
                     "via certify 2/1")
        lines.append("     (drafts/pari_20261219_t5_certify.log), "
                     "header.grh=null;")
        lines.append("     quadpair warning carried; S1a/S1b/S1c + "
                     "Coleman labelled.")
        gate += 1
    if "c19" in keys:
        lines.append(f"  {gate}. C19: stoll_q_verifier PASS on record "
                     "(drafts/stoll_q_c19_verify.log,")
        lines.append("     ok=1, export sha256 362d96ad...542a2); this "
                     "generator does")
        lines.append("     not assert it, and it must be on record "
                     "before C19 is quoted")
        lines.append("     as cond2 PASS. GRH + ALGEBRAIC-B2a iso row "
                     "(isoUsed=1,")
        lines.append("     kerDimUpper=7 -- quote 7, never bare "
                     "kerDim=6) + S1a/S1b/S1c +")
        lines.append("     Coleman remain labelled; depth=1, |Y|=4, "
                     "N=200/210,")
        lines.append("     constancy mod8, disk 4 mod 8, reps "
                     "[4,12,20,28].")
        gate += 1
    for _k in ("t12", "t14", "t10", "t11"):
        if _k in keys:
            _spec = next(c["spec"] for c in curves
                         if c["spec"]["key"] == _k)
            lines.append(f"  {gate}. {_spec['display']}: "
                         "stoll_q_verifier PASS on record "
                         f"({_spec['verifier_log']});")
            lines.append("     this generator does not assert it. "
                         "GRH=true / certify 0/0 owed;")
            lines.append(f"     {_spec['claim_note']};")
            lines.append("     S1a/S1b/S1c + Coleman labelled.")
            gate += 1
    if any(c["spec"].get("selmer_only") for c in curves):
        lines.append(f"  {gate}. t4: Selmer verifier PASS on record "
                     "(drafts/t4_v3_verify.log,")
        lines.append("     0 errors / 1 quadpair warning -- warning "
                     "carried in every")
        lines.append("     t4 claim); this generator does not assert "
                     "it. Unconditional")
        lines.append("     (certify 2/1, isoUsed = depUsed = 0); "
                     "zone3 /")
        lines.append("     closed_small_t slice only; S1a/S1c + "
                     "Coleman labelled;")
        lines.append("     closes nothing.")
        gate += 1
    _en_plain = [r for r in enlarged
                 if not r["spec"].get("mumford_meta")]
    _en_mumford = [r for r in enlarged
                   if r["spec"].get("mumford_meta")]
    if _en_plain:
        _en = "/".join(r["spec"]["display"] for r in _en_plain)
        lines.append(f"  {gate}. Enlarged {_en}: independent "
                     "verifier discharged")
        lines.append("     (drafts/swarm105_orbit_cond2_verify.py, "
                     "mutations 46/46 on record;")
        lines.append("     this generator cross-checks its artefact "
                     "and re-derives span/pi2/im-sigma).")
        lines.append("     Quotable form only: tag="
                     "im_eq_pi2Gamma_enlarged, GRH=1, Stage-1")
        lines.append("     (+ [269] at C13). S1c Gamma_enlarged "
                     "restatement (basis-only:")
        lines.append("     C13 <D0, D5>, t15 <D0, D3, D6, D9, D15>; "
                     "non-basis orbit divisors")
        lines.append("     are relation/calibration checks, not "
                     "generators) and S1a remain")
        lines.append("     labelled obligations; Coleman logs of new "
                     "basis generators,")
        lines.append("     delta_class/GRH removal and the C13 [269] "
                     "discharge are separate")
        lines.append("     owed lanes. Main decides the C13 primary "
                     "row after the serialized")
        lines.append("     Lean check + axioms gate on the enlarged "
                     "theorems.")
        gate += 1
    for r in _en_mumford:
        for _line in r["spec"]["mumford_gate_lines"]:
            lines.append(_line.format(gate=gate))
        gate += 1
    lines.append("  Until the gates clear, this file is a checked-shape "
                 "finite layer")
    lines.append("  awaiting its inputs' adjudication: \"cond1+cond2 "
                 "finite checks")
    lines.append("  Lean-checked\" may only be claimed after the main "
                 "agent's")
    lines.append("  serialized check returns EXIT:0 (with the axiom "
                 "gate, design")
    lines.append("  \u00a75) AND the gates above are recorded.")
    lines.append("")
    for c in curves:
        spec = c["spec"]
        if spec.get("selmer_only"):
            lines.append(f"  {spec['display']} evidence shape: "
                         f"cond2_{spec['infix']}_im_eq_pi2Gamma "
                         "(im \u03c3 = \u03c0\u2082(\u0393), vacuity "
                         "route;")
            lines.append("  S1b not applicable, GRH none). No Y set was "
                         f"computed at {spec['display']}:")
            lines.append("  the Selmer export alone is the evidence; "
                         "wiring a halving")
            lines.append("  qSet would import the S1b obligation "
                         "vacuity avoids.")
        elif spec["vacuity"]:
            lines.append(f"  {spec['display']} evidence shape: "
                         f"cond2_{spec['infix']}_im_eq_pi2Gamma "
                         "(im \u03c3 = \u03c0\u2082(\u0393),")
            lines.append("  vacuity route; S1b not applicable, GRH none). "
                         "The computed")
            lines.append(f"  {spec['display']} Y set is validation-only "
                         f"(tag {spec['tag']}) and")
            lines.append("  is deliberately NOT transcribed as a qSet "
                         "here: wiring it as")
            lines.append(f"  the {spec['display']} proof would import "
                         "the S1b obligation vacuity avoids.")
        else:
            lines.append(f"  {spec['display']} evidence shape: "
                         f"cond2_{spec['infix']} "
                         "(Y \u2229 im \u03c3 \u2286 "
                         "\u03c0\u2082(\u0393)); S1b")
            lines.append(f"  (qSet \u2287 q(i(X)+\u0393), constancy/"
                         "partition shape in the frozen")
            lines.append("  inputs above) remains a labelled obligation "
                         "outside this file"
                         + ("; GRH + isoUsed = 1 (kerDimUpper = 7) "
                            "too." if spec["key"] == "c19"
                            else "; GRH too." if spec["grh"] else "."))
    for r in enlarged:
        spec = r["spec"]
        lines.append(f"  {spec['display']}-enlarged evidence shape: "
                     f"cond2_{spec['infix']}_im_eq_pi2Gamma_enlarged")
        lines.append("  (imSigma = pi2GammaEnlarged sorted-list "
                     "equality; pi2(Gamma_enlarged)")
        lines.append("  = im(sigma), so cond2 holds for every q-set "
                     "at the S1c layer;")
        lines.append("  S1b not applicable, GRH + Stage-1 ceilings "
                     "above).")
    lines.append("  No generic StollCert with a mandatory qSet field: "
                 "the curves'")
    lines.append("  cond2 evidence genuinely differs in shape.")
    lines.append("")
    lines.append("  Imports: none at all (Init.Prelude only; List Bool,")
    lines.append("  decide +kernel; never native_decide). Never "
                 "`import Mathlib`")
    lines.append("  wholesale. Prelude-only means no `OfNat \u2115 0` "
                 "instance, so numeral")
    lines.append("  patterns are banned below: `allCoeffs` matches on "
                 "the")
    lines.append("  `Nat.zero`/`Nat.succ` constructors explicitly (the")
    lines.append("  2026-12-19 check, check_20261219_cond2_bridge.log,")
    lines.append("  EXIT:1, failed exactly there at the old `| 0 =>` "
                 "pattern,")
    lines.append("  leaving `allCoeffs` opaque and every `decide` "
                 "touching it")
    lines.append("  stuck; the three checks not mentioning `allCoeffs`")
    lines.append("  passed). All finite checks use `decide +kernel`")
    lines.append("  (GateCert3 precedent) so kernel reduction, not "
                 "elaborator")
    lines.append("  whnf, unfolds `allCoeffs`/`combo`.")
    return "/-\n" + "\n".join(lines) + "\n-/"


def render(curves, warnings, enlarged=()):
    # C13-enlarged reuse gate: enlarged sigma data must be byte-
    # identical to the landed q_computed row it reuses.
    for r in enlarged:
        if r["spec"]["reuse_sigma"]:
            base = next((c for c in curves
                         if c["spec"]["key"] == r["spec"]["key"]), None)
            if base is None:
                raise Refuse(f"E3 {r['spec']['display']}-enlarged: reuse of "
                             f"sigmaCols{r['spec']['suffix']} requires the "
                             "q_computed row in the same emit")
            if vec_list_def(f"sigmaCols{r['spec']['suffix']}",
                            "List (List Bool)", r["cols"]) != \
                    vec_list_def(f"sigmaCols{r['spec']['suffix']}",
                                 "List (List Bool)", base["cols"]) or \
                    r["sigma_d0"] != base["sigma_d0"]:
                raise Refuse(f"E3 {r['spec']['display']}-enlarged: sigmaCols/"
                             "sigmaD0 not byte-identical to landed row")
    _existing_defs = set()
    for c in curves:
        _existing_defs |= {
            f"sigmaCols{c['spec']['suffix']}",
            f"sigmaD0_{c['spec']['suffix']}",
            f"zero{c['spec']['local_dim']}",
            f"pi2Gamma{c['spec']['suffix']}",
            f"qSet{c['spec']['suffix']}",
            f"testLabels{c['spec']['suffix']}"}
    for r in enlarged:
        if not r["spec"]["reuse_sigma"]:
            _fresh = {f"sigmaCols{r['spec']['suffix']}",
                      f"sigmaD0_{r['spec']['suffix']}",
                      f"zero{r['spec']['local_dim']}"}
            if _fresh & _existing_defs:
                raise Refuse(
                    f"E3 {r['spec']['display']}-enlarged: fresh defs "
                    f"{sorted(_fresh & _existing_defs)} collide with "
                    "an existing def in the same emit")
            _existing_defs |= _fresh
    max_s = max([c["s"] for c in curves]
                + [r["s"] for r in enlarged])
    parts = [header_text(curves, warnings, enlarged), ""]
    doc = (ALLCOEFFS_DOC_GENERIC if max_s > 6 else
           ALLCOEFFS_DOC_S6 if max_s > 3 else
           ALLCOEFFS_DOC_EXTENDED if max_s == 3 else
           ALLCOEFFS_DOC_LEGACY)
    parts.append(DEFS_TEMPLATE.format(allcoeffs_doc=doc).rstrip("\n"))
    parts.append("")
    zero_defs = []
    for c in list(curves) + list(enlarged):
        d = c["spec"]["local_dim"]
        zdef = (f"def zero{d} : List Bool := "
                f"List.replicate {d} false")
        if zdef not in zero_defs:
            zero_defs.append(zdef)
    parts.append("\n\n".join(zero_defs))
    for c in curves:
        parts.append("")
        parts.append(data_section(c))
    parts.append("")
    parts.append("/-! ## Shape guards (all decide +kernel) -/")
    # Selmer-only curves emit no shape/cond1/ker/sigmaD0 theorems:
    # at s = 1 they carry no content beyond the cond2 theorem +
    # allCoeffs/combo (simulate still checks all five in Python).
    # A named quintet later is a separate uniformity decision.
    for c in curves:
        if c["spec"].get("selmer_only"):
            continue
        parts.append("")
        parts.append(shape_theorem(c))
    parts.append("")
    parts.append("/-! ## cond1: ker \u03c3 \u2286 {0, d0Coords} "
                 "(finite layer)\n\n"
                 "    Stoll cond1 at these curves: a coefficient vector "
                 "mapping\n"
                 "    to 0 under \u03c3 is either 0 or the D0 "
                 "coefficient vector.\n"
                 "    The stronger kerSigmaDim = 0 statements are "
                 "recorded\n"
                 "    separately below; cond1 is stated in the form the "
                 "labelled\n"
                 "    S1a/S1c layer consumes. -/")
    for c in curves:
        if c["spec"].get("selmer_only"):
            continue
        parts.append("")
        parts.append(cond1_theorem(c))
    for c in curves:
        if c["spec"].get("selmer_only"):
            continue
        parts.append("")
        parts.append(ker_theorem(c))
    parts.append("")
    parts.append("/-! ## \u03c3(D0) identifications -/")
    for c in curves:
        if c["spec"].get("selmer_only"):
            continue
        parts.append("")
        parts.append(sigma_d0_theorem(c))
    parts.append("")
    keys = {c["spec"]["key"] for c in curves}
    paras = []
    if "c7" in keys:
        paras.append(
            "    C7: im \u03c3 = \u03c0\u2082(\u0393) exactly, and "
            "\u03c3(D0) \u2260 0 \u2014 the vacuity\n"
            "    evidence; no q-set enters the C7 proof shape.")
    if "c13" in keys:
        paras.append(
            "    C13: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "\u2014 the two non-\u03c0\u2082(\u0393) colspace\n"
            "    members (the \u03c3 columns themselves) are absent "
            "from Y;\n"
            "    that absence is cond2 at C13, recorded explicitly in\n"
            "    cond2_c13_columns_excluded.")
    if keys & {"t6", "t8"}:
        names = "/".join(c["spec"]["display"] for c in curves
                         if c["spec"]["key"] in {"t6", "t8"})
        excl = " / ".join(f"cond2_{c['spec']['infix']}_excluded"
                          for c in curves
                          if c["spec"]["key"] in {"t6", "t8"})
        paras.append(
            f"    {names}: Y \u2229 im \u03c3 \u2286 "
            "\u03c0\u2082(\u0393) at s = 3 \u2014 the six "
            "non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            f"    {excl}.")
    if "t5" in keys:
        paras.append(
            "    t5: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 2 \u2014 the two non-\u03c0\u2082(\u0393)\n"
            "    colspace members (col\u2081, col\u2081\u2295col\u2082) "
            "are absent from Y; recorded\n"
            "    explicitly in cond2_t5_excluded.")
    if "c19" in keys:
        paras.append(
            "    C19: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 6 \u2014 the 62 non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            "    cond2_c19_excluded.")
    if "t12" in keys:
        paras.append(
            "    t12: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 7 \u2014 the 126 non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            "    cond2_t12_excluded.")
    if "t14" in keys:
        paras.append(
            "    t14: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 6 \u2014 the 62 non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            "    cond2_t14_excluded.")
    if "t10" in keys:
        paras.append(
            "    t10: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 2 \u2014 the two non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            "    cond2_t10_excluded.")
    if "t11" in keys:
        paras.append(
            "    t11: Y \u2229 im \u03c3 \u2286 \u03c0\u2082(\u0393) "
            "at s = 4 \u2014 the 14 non-\u03c0\u2082(\u0393)\n"
            "    colspace members are absent from Y; recorded "
            "explicitly in\n"
            "    cond2_t11_excluded.")
    if any(c["spec"].get("selmer_only") for c in curves):
        paras.append(
            "    t4: im \u03c3 = \u03c0\u2082(\u0393) exactly, and "
            "\u03c3(D0) \u2260 0 \u2014 the vacuity\n"
            "    evidence; no q-set enters the t4 proof shape.")
    cond2_comment = ("/-! ## cond2 (finite layer)\n\n"
                     + "\n".join(paras) + " -/")
    parts.append(cond2_comment)
    for c in curves:
        for thm in cond2_theorems(c):
            parts.append("")
            parts.append(thm)
    for r in enlarged:
        parts.append("")
        parts.append(enlarged_section(r))
    parts.append("")
    parts.append("end GoormaghtighH2StollCond2")
    text = "\n".join(parts) + "\n"
    if any(c["spec"]["key"] in ("c7", "c13") for c in curves):
        text += "\n" + LEGACY_FOOTERS
    return text


# --------------------------------------------------------------------------
# CLI
# --------------------------------------------------------------------------

def main(argv=None):
    ap = argparse.ArgumentParser(
        description="Generate the Stoll cond2 bridge finite layer "
                    "(refuse-to-emit; see module docstring).")
    for key in ORDER:
        ap.add_argument(f"--{key}", metavar="Q_JSON",
                        help=f"{CURVES[key]['display']} q export")
        ap.add_argument(f"--{key}-selmer", metavar="SELMER_JSON",
                        help=f"{CURVES[key]['display']} Selmer export "
                             "(alone: validate Selmer gates, emit nothing)")
    for key in ENLARGED_ORDER:
        ap.add_argument(f"--{key}-enlarged-selmer",
                        metavar="SELMER_JSON",
                        help=f"{ENLARGED[key]['display']}-enlarged "
                             "Selmer export (sha256-pinned)")
        ap.add_argument(f"--{key}-enlarged-orbit", metavar="ORBIT_JSON",
                        help=f"{ENLARGED[key]['display']}-enlarged "
                             "orbit verifier artefact")
        ap.add_argument(f"--{key}-enlarged-q", metavar="Q_JSON",
                        help="REFUSED: enlarged route computes no q")
    ap.add_argument("--out", default="drafts/h2_stoll_cond2_bridge.lean",
                    help="output .lean path (default %(default)s)")
    ap.add_argument("--check", action="store_true",
                    help="regenerate in memory and diff against --out; "
                         "exit nonzero on drift; never writes")
    ap.add_argument("--allow-synthetic", action="store_true",
                    help="accept header.synthetic != false (dry-run only; "
                         "flagged in emitted header)")
    ap.add_argument("--allow-y-missing-pi2", action="store_true",
                    help="emit even if 0/sigmaD0 not in Y (flagged in "
                         "emitted header)")
    args = ap.parse_args(argv)

    warnings = []
    try:
        if getattr(args, "t4", None):
            raise Refuse(
                "A1 t4: selmer-only (vacuous im_eq_pi2Gamma, no q "
                "export); bridge section awaits selmer-only vacuity "
                "emit design -- refusing")
        for key in ENLARGED_ORDER:
            if getattr(args, f"{key}_enlarged_q"):
                raise Refuse(
                    f"E2 {ENLARGED[key]['display']}-enlarged: qSet "
                    "supplied via --"
                    f"{key}-enlarged-q; enlarged route computes no "
                    "q, S1b not applicable, refusing")
            _es = getattr(args, f"{key}_enlarged_selmer")
            _eo = getattr(args, f"{key}_enlarged_orbit")
            if bool(_es) != bool(_eo):
                raise Refuse(
                    f"E1 {ENLARGED[key]['display']}-enlarged: pass "
                    f"both --{key}-enlarged-selmer and "
                    f"--{key}-enlarged-orbit or neither")
        selmers, curves, enlarged = {}, [], []
        for key in ORDER:
            selmer_path = getattr(args, f"{key}_selmer")
            if selmer_path:
                selmers[key] = validate_selmer(CURVES[key], selmer_path,
                                               warnings)
        for key in ORDER:
            q_path = getattr(args, key)
            if not q_path:
                continue
            if (key in CERTIFY_BACKED or key in {"c19", "t12", "t14", "t10", "t11"}) and key not in selmers:
                raise Refuse(
                    f"A3 {CURVES[key]['display']}: q export given without "
                    f"--{key}-selmer; the full-kernel s = kerDim gate "
                    "cannot be checked from the q export alone. Refusing.")
            curves.append(validate_q(
                CURVES[key], q_path, selmers.get(key), warnings,
                args.allow_synthetic, args.allow_y_missing_pi2))
        # Selmer-only vacuity curves join the emit only inside a
        # multi-curve emit: passed alone they stay validate-only
        # below, so the default --out can never be silently replaced
        # by a 1-theorem file.  ORDER has t4 last, so append = ORDER.
        for key in ENLARGED_ORDER:
            if getattr(args, f"{key}_enlarged_selmer"):
                enlarged.append(validate_enlarged(
                    key, getattr(args, f"{key}_enlarged_selmer"),
                    getattr(args, f"{key}_enlarged_orbit"), warnings))
        if enlarged and not curves:
            raise Refuse(
                "E3 enlarged rows join only a multi-curve emit "
                "(header + enlarged sections diff vs the landed "
                "bridge); refusing an enlarged-only replacement")
        if curves:
            for key in ORDER:
                if CURVES[key].get("selmer_only") and key in selmers:
                    curves.append(build_selmer_only_curve(
                        CURVES[key], selmers[key], warnings))
        if not curves:
            if not selmers:
                ap.error("nothing to do: pass at least one q export or "
                         "one --*-selmer")
            for key in ORDER:
                if key in selmers:
                    s = selmers[key]
                    print(f"RESULT selmer-only {CURVES[key]['display']} "
                          f"s={s['s']} kerDim={s['ker_dim']} "
                          f"localDim={s['local_dim']} "
                          f"d0Coords={s['d0_coords']} "
                          f"depUsed={s['dep_used']} isoUsed={s['iso_used']} "
                          f"certify={s['certify_mode']}/"
                          f"{s['certify_result']} sha256={s['sha256']} "
                          "gates=PASS emitted=nothing")
            for w in warnings:
                print(f"warning: {w}", file=sys.stderr)
            return 0

        text = render(curves, warnings, enlarged)
        for w in warnings:
            print(f"warning: {w}", file=sys.stderr)
        summary = " ".join(
            f"{c['spec']['display']}(s={c['s']},vacuous,"
            f"d0Coords={c['d0_coords']})"
            if c["spec"].get("selmer_only") else
            f"{c['spec']['display']}(s={c['s']},|Y|={len(c['Y'])},"
            f"d0Coords={c['d0_coords']})" for c in curves)
        if enlarged:
            summary += " " + " ".join(
                f"{r['spec']['display']}-enlarged(s={r['s']},"
                f"basis={','.join(r['spec']['basis'])},"
                f"|pi2|=|im|={len(r['pi2'])},q_computed=0)"
                for r in enlarged)
        if args.check:
            try:
                with open(args.out, "r", encoding="utf-8") as fh:
                    existing = fh.read()
            except OSError as exc:
                print(f"REFUSE --check: cannot read {args.out}: {exc}",
                      file=sys.stderr)
                return 1
            if existing == text:
                print(f"RESULT check PASS {args.out} byte-identical "
                      f"sha256={hashlib.sha256(text.encode()).hexdigest()} "
                      f"{summary}")
                return 0
            diff = list(difflib.unified_diff(
                existing.splitlines(keepends=True),
                text.splitlines(keepends=True),
                fromfile=args.out, tofile="regenerated"))
            sys.stdout.writelines(diff[:200])
            if len(diff) > 200:
                print(f"... diff truncated ({len(diff)} lines total)")
            print(f"RESULT check FAIL {args.out} drifts from regenerated "
                  f"output ({summary})", file=sys.stderr)
            return 1
        # Atomic write: temp file in the target directory, then rename.
        out_dir = os.path.dirname(os.path.abspath(args.out))
        fd, tmp = tempfile.mkstemp(dir=out_dir, suffix=".tmp")
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                fh.write(text)
            os.replace(tmp, args.out)
        except BaseException:
            if os.path.exists(tmp):
                os.unlink(tmp)
            raise
        print(f"RESULT emitted {args.out} "
              f"sha256={hashlib.sha256(text.encode()).hexdigest()} "
              f"{summary} warnings={len(warnings)}")
        return 0
    except Refuse as exc:
        print(f"REFUSE {exc}", file=sys.stderr)
        print("RESULT refused; nothing emitted, --out untouched",
              file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
