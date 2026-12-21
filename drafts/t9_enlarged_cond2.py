#!/usr/bin/env python3
"""t9 enlarged-Gamma cond2 gate: Gamma = <D0, D1>, H2 Branch A.

Standing state (quote whole): t9 v3 cond1=0 at s=4=kerDim,
kerDim 4 / threshold 6 / slack 2, kerSigmaDim=1, GRH-conditional
(certifyMode=0, clgp order 2), isoUsed=0. ker sigma = <v>,
v=(1,0,1,1), d0Coords=(1,0,0,1), sigma(d0)!=0. Enlarging
Gamma=<D0,D1> repairs cond1 iff coords(D1) in
{T1=v=(1,0,1,1), T2=v+d0=(0,0,1,0)}; off-target classes are the
finite-index exit, NEVER a cond1 repair. No D1 is known: stage
A-int box exhausted 2026-12-21 (run 50854709033, scanned=2000001,
target_hits=0, sole survivor known D0 at y=0); exhaustion is
evidence, never NONE-EXIST.

This file is the downstream gate, built BEFORE any D1 lands so a
hit cannot be quoted past what it buys. It does three things and
claims nothing more:

  1. Recompute from the pinned Selmer export (sha256 checked):
     sigma kernel, kerSigmaDim, cond1=0 under <D0>, targets T1/T2,
     sigmaD0 != 0. Drift from the pinned shape = refusal.
  2. Accept a D1 record ONLY conjunctively: record JSON names the
     pinned Selmer sha, coords in {T1,T2}, label matches coords,
     and the Mumford pair (u,v) satisfies v^2 = 4*f9+1 (mod u)
     exactly over Q (Fraction arithmetic), u monic, deg v < deg u
     <= genus 8. Coords are NOT re-derived here (that is
     t9_exact_verifier.py's GP delta-coords stage, whose RESULT
     must accompany the record as exact_verifier_result bound to a
     landed artefact file + sha256 containing that RESULT); a
     record without that binding, or with a coords/label/Mumford
     mismatch, is refused. The self-test proves refusal paths and
     the pure F2 logic, never acceptance of a synthetic D1.
  3. On acceptance, recompute enlarged cond1
     (kerSigma subset span{d0Coords,d1Coords}), verify
     sigma(d1Coords) in {0,sigmaD0} (T1: sigma=0; T2=v+d0:
     sigma=sigmaD0 -- both give pi2(Gamma)={0,sigmaD0}, cond2 RHS
     unchanged), enumerate the 4 Gamma/2Gamma cosets
     {0,D0,D1,D0+D1}, and emit (--out, refuse-overwrite) the
     enlarged cond2 config: cosets with Mumford data for D0 and
     D1 (D0+D1 composition owed to the driver, named, not faked),
     pricing N = ceil10(44 + Lmax + 15) gated on a landed diag
     Lmax (T=2e+10=44, e=17; starting diag price N=1800 from the
     halving sheet is a price, not an inheritance), labels whole.

What this file does NOT do: run halving, claim cond2, claim
rank/saturation/finite index, or discharge GRH/B2a/B2b. The
halving driver (stoll_halving_v7.py) still implements the
<D0> 2-coset tree; the 4-coset generalisation + D0+D1 Mumford
composition at 2-adic precision + toy/calib re-run under enlarged
Gamma are owed downstream slots, named in the emitted config as
driver_generalisation_owed=1. A <D0> toy PASS does not transfer.

Usage:
  python3 drafts/t9_enlarged_cond2.py --self-test
  python3 drafts/t9_enlarged_cond2.py            # gate check, no D1
  python3 drafts/t9_enlarged_cond2.py --d1-record rec.json --out cfg.json
Every path prints a RESULT line last; missing RESULT = failure.
Exit codes: 0 self-test pass / config emitted; 2 refusal (no D1,
off-target, drift, mismatch); 1 self-test failure.
"""

import argparse
import hashlib
import json
import sys
from fractions import Fraction
from pathlib import Path

SELMER = Path("drafts/t9_selmer_fast_v3.json")
SELMER_SHA256 = ("7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6"
                 "cd0512bd43521944")
T = 9
GENUS = 8
E_RAM = 17            # e = 2t-1, 2 totally ramified
TRUST_FLOOR = 44      # T = 2e+10
DIAG_N_START = 1800   # starting price only, repriced by diag Lmax
D0_COORDS = (1, 0, 0, 1)
V_KERNEL = (1, 0, 1, 1)
T1 = (1, 0, 1, 1)
T2 = (0, 0, 1, 0)
# D0 Mumford data, model W^2 = 4*f9(y)+1, W=2x+1: u=Y, v=1.
D0_MUMFORD = {"u": ["0", "1"], "v": ["1"]}


class Refuse(Exception):
    pass


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


# ---------- F2 linear algebra (small, exact) ----------

def f2_rank(rows):
    rows = [list(r) for r in rows if any(r)]
    rank = 0
    if not rows:
        return 0
    ncol = len(rows[0])
    for c in range(ncol):
        piv = next((i for i in range(rank, len(rows)) if rows[i][c]), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        for i in range(len(rows)):
            if i != rank and rows[i][c]:
                rows[i] = [(a ^ b) for a, b in zip(rows[i], rows[rank])]
        rank += 1
    return rank


def f2_kernel(matrix, ncol):
    """Basis of {x : matrix @ x = 0} over F2, as list of tuples."""
    rows = [list(r) for r in matrix]
    pivots = []
    r = 0
    for c in range(ncol):
        piv = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [(a ^ b) for a, b in zip(rows[i], rows[r])]
        pivots.append(c)
        r += 1
    free = [c for c in range(ncol) if c not in pivots]
    basis = []
    for f in free:
        x = [0] * ncol
        x[f] = 1
        for i, c in enumerate(pivots):
            if rows[i][f]:
                x[c] = 1
        basis.append(tuple(x))
    return basis


def f2_matvec(matrix, x):
    return tuple(sum(a * b for a, b in zip(row, x)) % 2 for row in matrix)


def in_span(vec, gens):
    return f2_rank(list(gens) + [vec]) == f2_rank(list(gens))


def cond1_enlarged(ker_basis, d0, d1):
    """kerSigma subset span{d0,d1}; d1=None is the <D0> shape."""
    gens = [d0] if d1 is None else [d0, d1]
    return all(in_span(v, gens) for v in ker_basis)


# ---------- pinned export recomputation ----------

def load_pinned():
    raw = SELMER.read_bytes()
    if sha256_bytes(raw) != SELMER_SHA256:
        raise Refuse("selmer_sha_drift")
    d = json.loads(raw)
    s = d["stollSigma"]
    checks = [
        (d["t"], T), (d["kerDim"], 4), (d["threshold"], 6),
        (d["slack"], 2), (d["isoUsed"], 0), (d["clgpOrder"], 2),
        (tuple(d["d0Coords"]), D0_COORDS),
        (s["kerSigmaDim"], 1), (bool(s["cond1"]), False),
    ]
    if any(got != want for got, want in checks):
        raise Refuse("selmer_shape_drift")
    sigma = s["sigmaMatrix"]
    ker = f2_kernel(sigma, 4)
    if ker != [V_KERNEL]:
        raise Refuse(f"ker_sigma_recompute={ker}")
    if f2_matvec(sigma, D0_COORDS) != tuple(s["sigmaD0"]):
        raise Refuse("sigma_d0_recompute_mismatch")
    if not any(s["sigmaD0"]):
        raise Refuse("sigma_d0_zero_unexpected")
    if f2_matvec(sigma, T1) != (0,) * len(sigma):
        raise Refuse("t1_not_in_ker_sigma")
    if tuple(a ^ b for a, b in zip(V_KERNEL, D0_COORDS)) != T2:
        raise Refuse("t2_not_v_plus_d0")
    if cond1_enlarged(ker, D0_COORDS, None):
        raise Refuse("cond1_d0_only_unexpectedly_true")
    for tgt in (T1, T2):
        if not cond1_enlarged(ker, D0_COORDS, tgt):
            raise Refuse("target_does_not_repair_cond1")
    return d, sigma, ker


# ---------- exact Mumford identity over Q ----------

def _trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def _deg(p):
    p = _trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1


def _mul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return _trim(out)


def _mod(p, u):
    p = _trim(p)
    du = _deg(u)
    while _deg(p) >= du and p != [Fraction(0)]:
        k = _deg(p) - du
        coeff = p[-1] / u[-1]
        for i in range(len(u)):
            p[i + k] -= coeff * u[i]
        p = _trim(p)
    return p


def mumford_ok(u_strs, v_strs):
    """v^2 = 4*f9+1 (mod u) exactly; u monic, deg v < deg u <= g."""
    try:
        u = [Fraction(s) for s in u_strs]
        v = [Fraction(s) for s in v_strs]
    except (ValueError, ZeroDivisionError):
        return False
    if not u or not v or u[-1] != 1:
        return False
    if not (1 <= _deg(u) <= GENUS and _deg(v) < _deg(u)):
        return False
    # 4*f9(y)+1 = 1 + 4(y+...+y^17), low-to-high.
    g = [Fraction(1)] + [Fraction(4)] * 17
    return _mod(_mul(v, v), u) == _mod(g, u)


# ---------- D1 record acceptance ----------

def accept_d1(rec, sigma, ker):
    if not isinstance(rec, dict):
        raise Refuse("d1_record_not_object")
    if rec.get("selmer_sha256") != SELMER_SHA256:
        raise Refuse("d1_selmer_sha_mismatch")
    coords = tuple(rec.get("coords") or ())
    if coords not in (T1, T2):
        raise Refuse(f"d1_coords_off_target={coords}")
    label = "T1" if coords == T1 else "T2"
    if rec.get("label") != label:
        raise Refuse("d1_label_mismatch")
    evr = rec.get("exact_verifier_result") or ""
    if "RESULT t9_exact_verifier" not in evr or f"label={label}" not in evr:
        raise Refuse("d1_exact_verifier_result_missing_or_mismatch")
    # Bind coords claim to a landed verifier artefact file+sha, not
    # a bare string in the record (coords are asserted here, derived
    # there; an unbound string would let D0's Mumford data pass
    # with T1 coords claimed).
    art = Path(rec.get("exact_verifier_artefact") or "")
    if not art.is_file():
        raise Refuse("d1_exact_verifier_artefact_missing")
    raw = art.read_bytes()
    if sha256_bytes(raw) != rec.get("exact_verifier_artefact_sha256"):
        raise Refuse("d1_exact_verifier_artefact_sha_mismatch")
    if evr.encode() not in raw:
        raise Refuse("d1_exact_verifier_result_not_in_artefact")
    mum = rec.get("mumford") or {}
    if not mumford_ok(mum.get("u") or [], mum.get("v") or []):
        raise Refuse("d1_mumford_identity_fail")
    sig_d1 = f2_matvec(sigma, coords)
    if sig_d1 not in ((0,) * len(sigma), f2_matvec(sigma, D0_COORDS)):
        raise Refuse("d1_sigma_outside_pi2_rhs_would_change")
    if not cond1_enlarged(ker, D0_COORDS, coords):
        raise Refuse("d1_cond1_not_repaired")
    return coords, label


def ceil10(n):
    return ((n + 9) // 10) * 10


def emit_config(coords, label, rec, diag_lmax):
    cosets = [
        {"name": "0", "coords": [0, 0, 0, 0], "mumford": "identity"},
        {"name": "D0", "coords": list(D0_COORDS), "mumford": D0_MUMFORD},
        {"name": "D1", "coords": list(coords), "mumford": rec["mumford"]},
        {"name": "D0+D1",
         "coords": [a ^ b for a, b in zip(D0_COORDS, coords)],
         "mumford": "OWED: Cantor composition in driver, 2-adic precision"},
    ]
    return {
        "schema": "t9_enlarged_cond2_config/v1",
        "t": T, "branch": "A", "gamma": "<D0,D1>", "d1_label": label,
        "selmer": str(SELMER), "selmer_sha256": SELMER_SHA256,
        "labels": ("GRH-conditional s=4=kerDim kerDim=4 threshold=6 "
                   "slack=2 kerSigmaDim=1 isoUsed=0 clgp=2 "
                   "cond1_repaired_enlarged_gamma_only "
                   "cond2_not_run Stage-1/halving not true-Ann"),
        "cond1_enlarged": 1,
        "pi2_gamma": "{0,sigmaD0} RHS unchanged, sigma(d1) in {0,sigmaD0} verified",
        "cosets": cosets,
        "pricing": {
            "e": E_RAM, "trust_floor_T": TRUST_FLOOR,
            "diag_N_start": DIAG_N_START,
            "diag_lmax": diag_lmax,
            "prod_N": (ceil10(TRUST_FLOOR + diag_lmax + 15)
                       if diag_lmax is not None else None),
            "prod_N_rule": "ceil10(44+Lmax+15), Lmax from landed diag only",
        },
        "driver_generalisation_owed": 1,
        "owed": ["4-coset halving tree in driver (v7 is <D0> 2-coset)",
                 "D0+D1 Mumford composition at 2-adic precision",
                 "toy/calib re-run under enlarged Gamma",
                 "cond2 diag then prod, verifier same slot",
                 "Coleman p=5 rows annihilating log D0 and log D1",
                 "Lean cond1 field naming Gamma=<D0,D1>"],
    }


# ---------- self-test: logic + refusals, never acceptance ----------

def self_test():
    ok = True

    def check(name, cond):
        nonlocal ok
        print(f"check {name}={'PASS' if cond else 'FAIL'}")
        ok = ok and bool(cond)

    d, sigma, ker = load_pinned()
    check("pinned_recompute_ker_sigma", ker == [V_KERNEL])
    check("cond1_d0_only_false", not cond1_enlarged(ker, D0_COORDS, None))
    check("cond1_t1_repairs", cond1_enlarged(ker, D0_COORDS, T1))
    check("cond1_t2_repairs", cond1_enlarged(ker, D0_COORDS, T2))
    check("cond1_offtarget_no_repair",
          not cond1_enlarged(ker, D0_COORDS, (0, 1, 0, 0)))
    check("sigma_t1_zero_t2_eq_sigma_d0",
          f2_matvec(sigma, T1) == (0,) * 19
          and f2_matvec(sigma, T2) == f2_matvec(sigma, D0_COORDS)
          and any(f2_matvec(sigma, D0_COORDS)))
    check("mumford_d0_ok", mumford_ok(D0_MUMFORD["u"], D0_MUMFORD["v"]))
    check("mumford_mutation_rejected", not mumford_ok(["0", "1"], ["2"]))
    check("mumford_nonmonic_rejected", not mumford_ok(["0", "2"], ["1"]))

    base = {"selmer_sha256": SELMER_SHA256, "coords": list(T1),
            "label": "T1",
            "exact_verifier_result":
                "RESULT t9_exact_verifier status=ok label=T1",
            "mumford": D0_MUMFORD}
    # Base record carries D0's own Mumford data with T1 coords
    # claimed and NO verifier artefact binding: it must refuse.
    # Self-test checks refusal paths only, plus config shape from
    # the pure-logic layer.
    for name, mut in [
            ("offtarget_coords", {"coords": [0, 1, 0, 0], "label": "T1"}),
            ("label_mismatch", {"label": "T2"}),
            ("sha_mismatch", {"selmer_sha256": "0" * 64}),
            ("verifier_result_missing", {"exact_verifier_result": ""}),
            ("verifier_artefact_unbound", {}),
            ("mumford_fail", {"mumford": {"u": ["0", "1"], "v": ["2"]}})]:
        rec = dict(base, **mut)
        try:
            accept_d1(rec, sigma, ker)
            check(f"refuse_{name}", False)
        except Refuse:
            check(f"refuse_{name}", True)
    cfg = emit_config(T1, "T1", base, diag_lmax=None)
    check("config_cosets_4", len(cfg["cosets"]) == 4)
    check("config_prod_N_gated", cfg["pricing"]["prod_N"] is None)
    check("config_prod_N_priced",
          emit_config(T2, "T2", base, 100)["pricing"]["prod_N"] == 160)
    print(f"RESULT t9_enlarged_cond2 self_test={1 if ok else 0} "
          f"s=4 cond1_d0=0 cond1_enlarged_T1T2=1 d1_known=0 GRH=1 "
          f"cond2_claim=none")
    return 0 if ok else 1


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--d1-record")
    ap.add_argument("--out")
    ap.add_argument("--diag-lmax", type=int)
    args = ap.parse_args(argv)
    try:
        if args.self_test:
            return self_test()
        d, sigma, ker = load_pinned()
        if not args.d1_record:
            raise Refuse("no_d1_record_gamma_cannot_enlarge")
        rec = json.loads(Path(args.d1_record).read_text())
        coords, label = accept_d1(rec, sigma, ker)
        cfg = emit_config(coords, label, rec, args.diag_lmax)
        if args.out:
            out = Path(args.out)
            if out.exists():
                raise Refuse("out_exists_refuse_overwrite")
            out.write_text(json.dumps(cfg, indent=1) + "\n")
        print(f"RESULT t9_enlarged_cond2 pass=1 d1_label={label} "
              f"cond1_enlarged=1 cosets=4 pi2_rhs_unchanged=1 "
              f"prod_N={cfg['pricing']['prod_N']} s=4 GRH=1 "
              f"cond2_claim=none driver_generalisation_owed=1")
        return 0
    except Refuse as exc:
        print(f"RESULT t9_enlarged_cond2 pass=0 refuse={exc} s=4 "
              f"cond1_d0=0 d1_known=0 GRH=1 cond2_claim=none")
        return 2


if __name__ == "__main__":
    sys.exit(main())
