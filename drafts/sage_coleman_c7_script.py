#!/usr/bin/env python3
"""Sage Coleman p=3 script for C7 (Branch B endgame disk).

Friction header (agents.md self-improving loop):
- Sage was still installing when this was written; script is
  python-syntax-checked only, NOT run under Sage. Every Sage API
  call below is therefore a probe point: run --probe first, record
  exact working calls in the log, fix names here before trusting
  any number. API names used (HyperellipticCurve,
  coleman_integrals_on_basis / coleman_integral) are from Sage
  BBK documentation as cited in drafts/coleman_c7_data_spec.md
  and drafts/coleman_p3_redesign.md; endpoint behaviour for P*
  (Weierstrass disk mod 3) is explicitly unverified there.
- Design: drafts/coleman_p3_redesign.md sections 1-4, 8.
  Curve C7: x^2+x = f(y), f = y+...+y^13, genus 6.
  Sage model X^2 = g(y), g = 4f+1, X = 2x+1.
  Our basis omega_i = y^i dy/(2x+1) = y^i dy/X is 2x Sage basis
  y^i dy/(2X); factor recorded in export, applied to integrals.
  Log vector L_i = int_inf^(0,0) omega_i, computed as
  (1/2) int_(0,-1)^(0,0) omega_i to avoid infinity endpoint
  (Sage coords: (0,-1) and (0,1) since X=2x+1).
  Annihilator rows: kernel of L over Z_3, exported mod 3^prec.
  Disk centre P*=(y*,1), f(y*)=2 Hensel, parameter v=x-1.
  c0 per row = int_(0,0)^P* alpha; lead gate: some c0 not 0 mod 3.
- Integer rows are reductions mod 3^prec of true Z_3 annihilators;
  they do not exactly annihilate. Export says so.
- One heavy CAS job at a time; probe timing printed per stage.
  RESULT line last on every exit path.

Usage (once Sage installed):
  sage drafts/sage_coleman_c7_script.py --probe
  sage drafts/sage_coleman_c7_script.py --prec 2 --guard 4 \
      --out drafts/coleman_c7_p3_probe.json
  sage drafts/sage_coleman_c7_script.py --prec 12 --guard 8 \
      --out drafts/coleman_c7_p3_export.json
"""
import argparse
import json
import sys
import time

T = 7
P = 3
GENUS = 6


def stage(name, t0):
    print(f"[stage] {name}: {time.time() - t0:.2f}s", flush=True)
    return time.time()


def hensel_y_star(prec_digits):
    """Solve f(y)=2 in Z_3 by Newton, f=y+...+y^13, y0=2.

    Pure integer arithmetic mod 3^prec_digits; no Sage needed.
    f'(2) is a 3-adic unit, v3(f(2)-2)=2, so Newton converges.
    Returns y* as int mod 3^prec_digits.
    """
    mod = 3 ** prec_digits
    y = 2
    for _ in range(prec_digits + 2):
        f = sum(pow(y, i, mod * mod) for i in range(1, 14))
        fp = sum(i * pow(y, i - 1, mod * mod) for i in range(1, 14))
        # Newton step in integers, then reduce; fp invertible mod 3.
        step = (f - 2) * pow(fp % mod, -1, mod)
        y = (y - step) % mod
    assert (sum(pow(y, i, mod) for i in range(1, 14)) - 2) % mod == 0
    return y


def padic_to_int_mod(a, prec):
    """Representative in [0, 3^prec) of a Q_3 element with v>=0."""
    # Sage p-adic: a.lift() / ZZ(a) shapes vary by version; probe.
    try:
        return int(a.lift()) % (3 ** prec)
    except Exception:
        return int(a) % (3 ** prec)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--probe", action="store_true",
                    help="print Sage version + Coleman API surface, exit")
    ap.add_argument("--prec", type=int, default=12,
                    help="exported precision exponent, mod 3^prec")
    ap.add_argument("--guard", type=int, default=8,
                    help="extra internal precision digits")
    ap.add_argument("--out", default="drafts/coleman_c7_p3_export.json")
    args = ap.parse_args()
    t_start = time.time()
    result = {"t": T, "p": P, "prec": args.prec, "guard": args.guard}

    try:
        from sage.all import (GF, HyperellipticCurve, Matrix, QQ, Qp,
                              PolynomialRing, ZZ )
    except ImportError as e:
        print(f"Sage not available: {e}")
        print("RESULT exit=2 sage=missing")
        return 2

    result["sage_version"] = str(__import__("sage.version",fromlist=["version"]).version)
    print("sage_version:", __import__("sage.version",fromlist=["version"]).version)

    R = PolynomialRing(QQ, "y")
    y = R.gen()
    f = sum(y ** i for i in range(1, 14))
    g = 4 * f + 1
    H = HyperellipticCurve(g)
    print("curve:", H, "genus:", H.genus())
    assert H.genus() == GENUS

    if args.probe:
        names = [n for n in dir(H) if "coleman" in n.lower()
                 or "integral" in n.lower()]
        print("coleman/integral methods:", names)
        for n in names:
            try:
                print(n, getattr(H, n).__doc__.splitlines()[0])
            except Exception as e:
                print(n, "doc unavailable:", e)
        print(f"RESULT exit=0 probe=1 elapsed={time.time()-t_start:.2f}")
        return 0

    prec_int = args.prec + args.guard
    Q3 = Qp(P, prec_int)
    t0 = time.time()

    # Points in Sage coords X^2=g(y): (0,0)->(0,1), (0,-1)->(0,-1).
    # Coleman basis integrals between affine points; API probe point.
    def basis_integrals(Pt, Qt):
        """int_Pt^Qt of Sage basis y^i dy/(2X), i=0..5, over Q_3."""
        if hasattr(H, "coleman_integrals_on_basis"):
            return list(H.coleman_integrals_on_basis(Pt, Qt, P, prec_int))
        if hasattr(H, "coleman_integral"):
            raise RuntimeError(
                "only coleman_integral found; inspect signature in "
                "--probe output and adapt basis_integrals")
        raise RuntimeError("no Coleman API found; see --probe")

    # Log vector: 2L = int_(0,-1)^(0,0) omega, omega = 2 * Sage basis,
    # so L_i = int_(0,-1)^(0,0) (Sage basis)_i exactly. Nice: the
    # factor 2 and the halving cancel; record both in export.
    raw = basis_integrals((0, -1), (0, 1))
    L = [Q3(a) for a in raw]
    t0 = stage("log vector", t0)
    vals = [a.valuation() for a in L]
    print("L valuations:", vals)
    if all(v >= prec_int - 1 for v in vals):
        print("GATE FAIL: L = 0 to precision; generator/rank wrong")
        print("RESULT exit=1 gate=log_zero")
        return 1
    # Primitivise: scale by 3^-min_val.
    mv = min(vals)
    Lprim = [a / (P ** mv) for a in L]
    result["log_scaling_exponent"] = int(mv)
    result["basis_factor_vs_sage"] = 2
    result["log_vector_mod"] = [padic_to_int_mod(a, args.prec)
                                for a in Lprim]
    result["gate_log_nonzero_mod3"] = any(
        v % P != 0 for v in result["log_vector_mod"])

    # Annihilator rows: kernel of Lprim over Q_3, scaled integral.
    M = Matrix(Q3, 1, GENUS, Lprim)
    ker = M.right_kernel()
    rows = []
    for v in ker.basis():
        mv_r = min(a.valuation() for a in v)
        v = [a / (P ** mv_r) for a in v]
        rows.append([padic_to_int_mod(a, args.prec) for a in v])
    t0 = stage("annihilator kernel", t0)
    print(f"annihilator rows: {len(rows)} (expect {GENUS - 1})")
    result["annihilator_rows_mod"] = rows
    mod = P ** args.prec
    result["ortho_mod_ok"] = all(
        sum(r[i] * result["log_vector_mod"][i]
            for i in range(GENUS)) % mod == 0 for r in rows)
    # Named 2x2 minor, det not divisible by 3.
    minor = None
    for i in range(len(rows)):
        for j in range(i + 1, len(rows)):
            for a in range(GENUS):
                for b in range(a + 1, GENUS):
                    d = rows[i][a] * rows[j][b] - rows[i][b] * rows[j][a]
                    if d % P != 0:
                        minor = {"rows": [i, j], "cols": [a, b],
                                 "det_mod": d % mod}
                        break
                if minor:
                    break
            if minor:
                break
        if minor:
            break
    result["minor"] = minor
    print("minor det prime to 3:", minor)

    # Disk centre P* = (y*, x=1), Sage coords (y*, X=3).
    y_star = hensel_y_star(prec_int)
    result["disk"] = {"centre_mod3": [2, 1], "parameter": "v = x-1",
                      "P_star": {"x": 1, "y_star_mod": y_star,
                                 "y_star_prec": prec_int}}
    # Basis integrals (0,0)->P* in our basis = 2 * Sage basis.
    raw_c = basis_integrals((0, 1), (Q3(y_star), Q3(3)))
    c_basis = [2 * Q3(a) for a in raw_c]
    t0 = stage("disk c0 basis integrals", t0)
    c0s = []
    for r in rows:
        c0 = sum(Q3(r[i]) * c_basis[i] for i in range(GENUS))
        c0s.append(padic_to_int_mod(c0, args.prec)
                   if c0.valuation() >= 0 else None)
    result["c0_per_row"] = c0s
    lead = [i for i, c in enumerate(c0s) if c is not None and c % P != 0]
    result["lead_rows"] = lead
    result["lead_gate_pass"] = bool(lead)
    print("c0 per row mod 3:", [None if c is None else c % P for c in c0s])
    print("LEAD GATE:", "PASS" if lead else "FAIL (subdisk refinement)")

    # Verification: F_alpha((0,-1)) = -int_inf^(0,0) alpha = -row.L = 0
    # mod 3^prec is exactly ortho_mod_ok above; recorded, not rerun.
    result["provenance"] = {
        "tool": "Sage BBK Coleman, p=3 good reduction",
        "precision_label": "HEURISTIC until proved-precision recorded",
        "rows_are": "reductions mod 3^prec of true Z_3 annihilators",
        "generator": "D0=[(0,0)-inf], rank 1 Wall 1 input, labelled",
        "design": "drafts/coleman_p3_redesign.md",
    }
    with open(args.out, "w") as fh:
        json.dump(result, fh, indent=2)
    print("wrote", args.out)
    print(f"RESULT exit=0 lead_gate={result['lead_gate_pass']} "
          f"ortho={result['ortho_mod_ok']} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
