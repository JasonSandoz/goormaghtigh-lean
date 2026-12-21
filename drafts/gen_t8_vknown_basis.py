#!/usr/bin/env python3
"""swarm99: Coleman t8 vKnownDim basis+jet artefact generator.

Implements drafts/swarm97_coleman_t8_vknown_basis_spec.md ONLY.
Reads only drafts/coleman_t8_p3_logD0_export_v2.json (sha-pinned).
Refuse-to-emit: every assert below fires before any write.
Ceiling: true_ann=0, delta_paid=0. Stage-1 row only; promotion owed;
t8 not closed; H2 open. Landing this artefact moves neither number.

Usage:
  gen_t8_vknown_basis.py           emit drafts/coleman_t8_vknown_basis_v1.json
  gen_t8_vknown_basis.py --check   regenerate in memory; byte-identical
                                   to landed JSON or exit nonzero
"""
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / "coleman_t8_p3_logD0_export_v2.json"
OUT = HERE / "coleman_t8_vknown_basis_v1.json"

SRC_SHA256 = "3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768"
P, PREC, COEFF_PREC = 3, 10, 8
MOD_SRC, MOD_COEFF = P ** PREC, P ** COEFF_PREC  # 59049, 6561
ELL_EXPECTED = [40554, 34263, 33471, 34884, 1944, 19251, 12744]
VALS_EXPECTED = [3, 6, 2, 3, 5, 3, 3]
PIVOT = 2
BASIS_ORDER = [0, 1, 3, 4, 5, 6]

DEFINITION = (
    "Ratified by main via parent brief swarm99 (recorded here per "
    "swarm97 section 6 item 1): "
    "V_known = { a in H^0(C_8, Omega^1) tensor Q_3 ~= Q_3^7 : "
    "a . ell = 0 }, where ell in Q_3^7 is the holomorphic (first-7) "
    "part of the formal-log row of the known class "
    "D0 = [(0,0) - infinity], in the pinned basis "
    "omega_j = y^j dy/W (j = 0..6), basis_factor already folded into "
    "the exported row exactly once, a_0-normalisation as in swarm96 "
    "section 1."
)
JET_DEFINITION = (
    "Ratified by main via parent brief swarm99 (recorded here per "
    "swarm97 section 6 item 1): jet functional = coefficient c_1 of "
    "y^1 in the Coleman integral series at the disk centre, pinned "
    "normalisation; for a = sum a_j omega_j, omega_j = y^j dy/W, "
    "local parameter y at (0, +/-1), W(centre) = +/-1, so "
    "c_1 = a_0/W(centre) = +/-a_0 (sign = centre's W sign). "
    "Convention chosen: c_1 = +/-a_0 (not the bare a_0-coordinate); "
    "jet rows emitted from the formula +/-a_0, never from a typed "
    "table. Length-e jet with e = 1, exact mod p = 3."
)
LABELS = [
    "Stage-1 D0-only until cond2/Route-B promotion",
    "V_known = H^0 annihilator of known class D0 only (not of J(Q); "
    "true annihilator is a labelled-theory codimension-<=2 subspace, "
    "not computed here)",
    "vKnownDim = 6 = g - rKnown under the swarm97 section 1 "
    "definition and section 2 identification label",
    "coeff_prec 8, residual mod 3^10, source prec 10/guard 15 not "
    "borrowed",
    "basis integral, pivot j* = 2",
    "jetRank = 1 per disk, c_1 = +/-a_0 convention as header states",
    "named gate row not in V_known holomorphically (dot 40554), "
    "alpha0 gate is C2, not this artefact",
    "slice y = 0 mod 12, disks known_y0_W+/-1 only",
    "unconditional ambient (certify = 1) lends nothing",
    "true_ann = 0, delta_paid = 0",
]


def v3(n):
    """3-adic valuation of a nonzero integer; None for 0."""
    if n == 0:
        return None
    v = 0
    while n % P == 0:
        n //= P
        v += 1
    return v


def rank_mod3(rows):
    m = [[x % P for x in r] for r in rows]
    rank, col = 0, 0
    ncols = len(m[0]) if m else 0
    while rank < len(m) and col < ncols:
        piv = next((i for i in range(rank, len(m)) if m[i][col]), None)
        if piv is None:
            col += 1
            continue
        m[rank], m[piv] = m[piv], m[rank]
        inv = pow(m[rank][col], -1, P)
        m[rank] = [(x * inv) % P for x in m[rank]]
        for i in range(len(m)):
            if i != rank and m[i][col]:
                f = m[i][col]
                m[i] = [(a - f * b) % P for a, b in zip(m[i], m[rank])]
        rank += 1
        col += 1
    return rank


def build():
    raw = SRC.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()
    assert sha == SRC_SHA256, f"source sha256 {sha} != pinned {SRC_SHA256}"
    src = json.loads(raw)

    # --- source pins (swarm97 section 2; consumed fields only) ---
    assert src["schema"] == "coleman_d0/v2", src["schema"]
    assert src["t"] == 8 and src["p"] == P and src["genus"] == 7
    assert src["basis"] == (
        "omega_j = y^j dy/W, j=0..13 full, holomorphic = first 7"
    ), src["basis"]
    assert src["gate_disks"] == ["known_y0_W1", "known_y0_W-1"]
    assert src["prec"] == PREC and src["guard_prec"] == 15
    assert src["guard_stable"] is True and src["ortho_mod_ok"] is True
    assert src["D0_log_scaling_exponent"] == 1
    assert src["D0_log_min_valuation"] == -1
    assert len(src["basis_factor"]) == 14  # recorded, NOT re-applied
    row = src["D0_log_row_mod"]
    assert len(row) == 14
    ell = row[:7]
    assert ell == ELL_EXPECTED, ell

    # --- valuations / pivot (section 3) ---
    vals = [v3(x) for x in ell]
    assert vals == VALS_EXPECTED, vals
    assert vals.count(min(vals)) == 1, "pivot not unique"
    pivot = vals.index(min(vals))
    assert pivot == PIVOT, pivot
    assert ell[pivot] % MOD_SRC != 0, "pivot entry 0 mod 3^10 (ell=0 trap)"
    unit = ell[pivot] // P ** vals[pivot]
    assert unit % P != 0, "pivot unit part not a unit mod 3"

    # --- basis b_j = e_j - (ell_j/ell_2) e_2, integral, reps mod 3^8 ---
    # ratio x mod 3^8 solves x*ell_2 = ell_j (mod 3^10); divide by 9:
    # x*(ell_2/9) = ell_j/9 (mod 3^8), ell_2/9 a unit mod 3.
    inv_unit = pow(ell[pivot] // 9, -1, MOD_COEFF)
    matrix, residuals = [], []
    for j in BASIS_ORDER:
        assert vals[j] > vals[pivot], f"non-integral coeff at j={j}"
        assert ell[j] % 9 == 0
        ratio = ((ell[j] // 9) * inv_unit) % MOD_COEFF
        assert (ratio * ell[pivot] - ell[j]) % MOD_SRC == 0, j
        brow = [0] * 7
        brow[j] = 1
        brow[pivot] = (-ratio) % MOD_COEFF
        residual = sum(a * b for a, b in zip(brow, ell)) % MOD_SRC
        assert residual == 0, f"b_{j}.ell = {residual} mod 3^10"
        residuals.append(residual)
        matrix.append(brow)

    # --- rank certificate: delete column 2, minor = I_6 ---
    minor = [[r[c] for c in BASIS_ORDER] for r in matrix]
    assert minor == [[1 if i == k else 0 for k in range(6)]
                     for i in range(6)], minor
    assert rank_mod3(matrix) == 6
    v_known_dim = 6
    assert v_known_dim == len(matrix) == 7 - 1  # g - rKnown
    assert 1 + 2 < v_known_dim <= 7, "promotion/hvKnown side conditions"

    # --- jet rows from formula c_1 = +/-a_0 on basis order ---
    a0_coords = [r[0] for r in matrix]
    jet_rows = {
        "known_y0_W1": [+a for a in a0_coords],
        "known_y0_W-1": [-a for a in a0_coords],
    }
    jet_ranks = {k: rank_mod3([r]) for k, r in jet_rows.items()}
    assert jet_ranks == {"known_y0_W1": 1, "known_y0_W-1": 1}, jet_ranks
    jet_rank = 1
    assert jet_rank <= 1, "hjet: jetRank <= e = 1"

    artefact = {
        "schema": "coleman_vknown/v1",
        "t": 8,
        "p": P,
        "genus": 7,
        "slice": src["slice"],
        "basis": src["basis"],
        "basis_factor_applied": (
            "already folded into D0_log_row_mod; not reapplied"
        ),
        "definition": DEFINITION,
        "jet_definition": JET_DEFINITION,
        "source_export": "drafts/coleman_t8_p3_logD0_export_v2.json",
        "source_sha256": sha,
        "source_prec": PREC,
        "coeff_prec": COEFF_PREC,
        "scaling_note": (
            "exported ell = 3^1 * true row (D0_log_scaling_exponent "
            "= 1); common scalar 3 cancels in a . ell = 0, so V_known "
            "is unaffected. Exported ell is a mod-3^10 shadow of the "
            "exact p-adic log row; identifying shadow with exact row "
            "is the owed formal-log identification (swarm96 "
            "LogKernel/KnownPointC0), labelled, not proved here."
        ),
        "ell_hol_mod": ell,
        "ell_valuations": vals,
        "pivot": pivot,
        "basis_order": BASIS_ORDER,
        "basis_matrix_mod": matrix,
        "basis_matrix_note": (
            "rows b_j = e_j - (ell_j/ell_2) e_2 for j in basis_order; "
            "column 2 entries are -ell_j/ell_2 reps mod 3^8 (shadow, "
            "coeff_prec 8 = 10 - v_3(ell_2)); all other entries 0/1 "
            "exact. Basis integral: v_3(ell_j) >= 3 > 2 = v_3(ell_2) "
            "for j != 2. Residual b_j . ell_exported = 0 mod 3^10 "
            "per row (asserted by generator)."
        ),
        "vKnownDim": v_known_dim,
        "rank_certificate": {
            "deleted_column": pivot,
            "minor": "I_6",
            "completeness": (
                "a . ell = 0 and ell_2 != 0 determine a_2 from "
                "(a_j)_{j != 2}, so V_known = span{b_j} exactly; "
                "deleted-column minor is the 6x6 identity, rank 6 "
                "over Q_3 and mod 3."
            ),
        },
        "jet_rows": jet_rows,
        "jetRank": jet_rank,
        "side_conditions": {
            "hvKnown": "6<=7",
            "promotion": "1+2<6",
            "hjet": "1<=1",
        },
        "labels": LABELS,
        "ceiling": "true_ann=0, delta_paid=0",
    }
    log = {
        "source_sha256": sha,
        "ell_valuations": vals,
        "pivot": pivot,
        "residuals_mod_3^10": residuals,
        "vKnownDim": v_known_dim,
        "jetRank": jet_rank,
        "jet_rows": jet_rows,
    }
    return artefact, log


def render(artefact):
    return (json.dumps(artefact, indent=2, sort_keys=True) + "\n").encode()


def main(argv):
    artefact, log = build()  # all refuse-to-emit asserts fire here
    data = render(artefact)
    out_sha = hashlib.sha256(data).hexdigest()
    if argv == ["--check"]:
        landed = OUT.read_bytes()
        if landed != data:
            print("CHECK FAIL: landed JSON != regenerated bytes",
                  file=sys.stderr)
            print(f"landed sha256={hashlib.sha256(landed).hexdigest()}",
                  file=sys.stderr)
            print(f"regen  sha256={out_sha}", file=sys.stderr)
            return 1
        print(f"CHECK PASS byte-identical sha256={out_sha}")
        print(json.dumps(log, sort_keys=True))
        return 0
    if argv:
        print(f"unknown args {argv}", file=sys.stderr)
        return 2
    OUT.write_bytes(data)
    print(f"EMITTED {OUT.name} sha256={out_sha} bytes={len(data)}")
    print(json.dumps(log, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
