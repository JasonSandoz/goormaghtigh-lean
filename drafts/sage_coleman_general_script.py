#!/usr/bin/env python3
"""General Sage Coleman script for C_t disks (H2 critical path).

Friction header (agents.md self-improving loop):
- Generalizes drafts/sage_coleman_c7_script.py (t=7, p=3, endgame
  disk only) to arbitrary t, odd prime p of good reduction, and
  preset/custom residue disks, per drafts/coleman_p3_redesign.md
  sections 1-6. Sage API calls are NOT verified by this draft:
  run --probe first (light: pure-Python disk/Hensel checks plus
  Sage API surface if importable), then --probe-coleman at tiny
  precision, record exact working calls, fix names here before
  trusting any number. Endpoint behaviour for a centre in a
  Weierstrass disk (e.g. P* mod 3, X = 0) is explicitly
  unverified in the redesign, section 7.2.
- Curve C_t: x^2 + x = f_t(y), f_t = y + ... + y^(2t-1),
  genus g = t - 1. Sage model X^2 = g_t(y), g_t = 4 f_t + 1,
  X = 2x + 1. Our basis omega_i = y^i dy/(2x+1) = y^i dy/X is
  2x Sage basis y^i dy/(2X); factor recorded in export and
  applied to integrals. At p = 2 this script refuses to run:
  BBK Coleman in Sage is odd-p only (coleman_c7_data_spec.md).
- Disk: a smooth F_p point (y0, x0). Local parameter is chosen
  by which partial is a unit: v = x - x0 if f_t'(y0) != 0 mod p
  (centre P*: x = x0 exactly, Hensel-solve f_t(y*) = x0^2+x0);
  else v = y - y0 if 2 x0 + 1 != 0 mod p (centre: y = y0
  exactly, Hensel-solve x*^2 + x* = f_t(y0)). Both partials
  0 mod p = singular residue point: refused. Lead gate is
  v_p(c0) = 0 for some annihilator row, c0 = int_base^P* alpha,
  and it only closes a slice whose points satisfy p | v; that
  congruence is caller-supplied (--slice-note), exported as a
  labelled claim, never proved here. Presets: endgameB
  (p=3, (y,x)=(2,1), Branch B y%36=20), zeroZero (0,0),
  zeroNegOne (0,-1); or --disk custom --y0 --x0.
- Generators: default is D0 = [(0,0)-inf] alone (rank-1 input,
  C7 pipeline). --generators FILE supplies a JSON list of
  endpoint pairs in Sage coordinates [[y1,X1],[y2,X2]] whose
  divisor is [(y2,X2)-(y1,X1)]; log row = int omega over the
  pair. For C13/C19 and Branch A t, generator import is a
  Wall 1 prerequisite (redesign section 6); this script does
  not invent generators. Annihilator rows = kernel of the log
  matrix over Q_p, exported mod p^prec; integer rows are
  reductions of true Z_p annihilators, they do not exactly
  annihilate. Export says so.
- One heavy CAS job at a time; stage timings printed; RESULT
  line last on every exit path. --self-test and --probe run no
  Coleman integrals and are safe while another CAS job runs.

Usage:
  python3 drafts/sage_coleman_general_script.py --self-test
  sage drafts/sage_coleman_general_script.py --t 7 --probe
  sage drafts/sage_coleman_general_script.py --t 13 --prime 3 \
      --disk endgameB --probe-coleman
  sage drafts/sage_coleman_general_script.py --t 7 --prime 3 \
      --disk endgameB --prec 12 --guard 8 \
      --out drafts/coleman_c7_p3_export.json
  sage drafts/sage_coleman_general_script.py --t 8 --prime 3 \
      --disk zeroZero --generators drafts/gens_t8.json --prec 8
"""
import argparse
import json
import sys
import time

PRESET_DISKS = {
    # name: (required prime or None, y0, x0, slice note)
    "endgameB": (3, 2, 1, "Branch B y%36=20 => y=2 mod 9, x=1 mod 3, "
                          "so p | v = x-1 (redesign section 1)"),
    "zeroZero": (None, 0, 0, "caller must supply p | v congruence"),
    "zeroNegOne": (None, 0, -1, "caller must supply p | v congruence"),
}


def stage(name, t0):
    print(f"[stage] {name}: {time.time() - t0:.2f}s", flush=True)
    return time.time()


# ---------- pure-Python arithmetic (no Sage, probe/self-test) ----------

def is_prime(n):
    if n < 2:
        return False
    small = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]
    for q in small:
        if n % q == 0:
            return n == q
    d, r = n - 1, 0
    while d % 2 == 0:
        d //= 2
        r += 1
    for a in small:
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(r - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def f_val(t, y, mod):
    return sum(pow(y, i, mod) for i in range(1, 2 * t)) % mod


def f_deriv(t, y, mod):
    return sum(i * pow(y, i - 1, mod) for i in range(1, 2 * t)) % mod


def poly_mod(coeffs, p):
    """Trim coeff list (low->high) mod p."""
    out = [c % p for c in coeffs]
    while out and out[-1] == 0:
        out.pop()
    return out


def poly_rem(a, b, p):
    a = poly_mod(a[:], p)
    b = poly_mod(b, p)
    if not b:
        raise ZeroDivisionError("poly_rem by zero")
    inv_lead = pow(b[-1], -1, p)
    while len(a) >= len(b) and a:
        coeff = a[-1] * inv_lead % p
        shift = len(a) - len(b)
        for i, bc in enumerate(b):
            a[shift + i] = (a[shift + i] - coeff * bc) % p
        a = poly_mod(a, p)
    return a


def good_reduction(t, p):
    """gcd(g_t, g_t') = 1 mod p, g_t = 4 f_t + 1. Pure Python."""
    g = [1] + [4] * (2 * t - 1)          # 1 + 4y + ... + 4y^(2t-1)
    gp = [4 * i for i in range(1, 2 * t)]  # derivative coeffs
    a, b = poly_mod(g, p), poly_mod(gp, p)
    while b:
        a, b = b, poly_rem(a, b, p)
    return len(a) <= 1  # gcd is constant


def affine_points_mod(t, p):
    return [(y, x) for y in range(p) for x in range(p)
            if (x * x + x - f_val(t, y, p)) % p == 0]


def hensel_centre(t, p, y0, x0, prec_digits):
    """Lift disk centre to P* mod p^prec_digits.

    Returns dict with parameter name, P* in (y, x) and Sage
    (y, X=2x+1) coordinates as ints mod p^prec_digits.
    Raises ValueError on singular residue point / bad disk.
    """
    if (x0 * x0 + x0 - f_val(t, y0, p)) % p != 0:
        raise ValueError(f"disk centre (y,x)=({y0},{x0}) not on "
                         f"C_{t} mod {p}")
    mod = p ** prec_digits
    fp = f_deriv(t, y0, p)
    if fp % p != 0:
        # v = x - x0; fix x = x0, solve f_t(y) = x0^2 + x0.
        target = x0 * x0 + x0
        y = y0 % mod
        for _ in range(prec_digits + 2):
            step = (f_val(t, y, mod) - target) \
                * pow(f_deriv(t, y, mod), -1, mod)
            y = (y - step) % mod
        assert (f_val(t, y, mod) - target) % mod == 0
        return {"parameter": f"v = x - ({x0})", "param_var": "x",
                "y_star": y, "x_star": x0 % mod,
                "sage_y": y, "sage_X": (2 * x0 + 1) % mod,
                "prec_digits": prec_digits}
    if (2 * x0 + 1) % p != 0:
        # v = y - y0; fix y = y0, solve x^2 + x = f_t(y0).
        target = f_val(t, y0, mod)
        x = x0 % mod
        for _ in range(prec_digits + 2):
            step = (x * x + x - target) * pow(2 * x + 1, -1, mod)
            x = (x - step) % mod
        assert (x * x + x - target) % mod == 0
        return {"parameter": f"v = y - ({y0})", "param_var": "y",
                "y_star": y0 % mod, "x_star": x,
                "sage_y": y0 % mod, "sage_X": (2 * x + 1) % mod,
                "prec_digits": prec_digits}
    raise ValueError(f"singular residue point (y,x)=({y0},{x0}) "
                     f"mod {p}: both partials vanish")


def find_minor(rows, genus, p, mod):
    for i in range(len(rows)):
        for j in range(i + 1, len(rows)):
            for a in range(genus):
                for b in range(a + 1, genus):
                    d = rows[i][a] * rows[j][b] - rows[i][b] * rows[j][a]
                    if d % p != 0:
                        return {"rows": [i, j], "cols": [a, b],
                                "det_mod": d % mod}
    return None


def self_test():
    # Disk geometry for Branch B t at p=3 (redesign section 1).
    for t in (7, 13, 19):
        assert good_reduction(t, 3), t
        pts = affine_points_mod(t, 3)
        assert pts == [(0, 0), (0, 2), (2, 1)], (t, pts)
        c = hensel_centre(t, 3, 2, 1, 12)
        assert c["param_var"] == "x" and c["sage_X"] == 3
        assert c["y_star"] % 9 == 2
    # Branch A sample t=8: zeroZero disk, parameter v = y (f'(0)=1
    # is a unit, so x-parameter branch is taken first; either is
    # a valid parameter, record which).
    assert good_reduction(8, 3)
    c = hensel_centre(8, 3, 0, 0, 8)
    assert f_val(8, c["y_star"], 3 ** 8) == 0
    # Singular / off-curve disks refused.
    for bad in ((1, 0), (2, 0)):
        try:
            hensel_centre(7, 3, bad[0], bad[1], 4)
            raise AssertionError(f"bad disk {bad} accepted")
        except ValueError:
            pass
    assert is_prime(3) and not is_prime(9) and not is_prime(1)
    assert find_minor([[1, 0], [0, 1]], 2, 3, 9)["det_mod"] == 1
    assert find_minor([[3, 0], [0, 3]], 2, 3, 9) is None
    print("self-test: disk enumeration, Hensel centres, good "
          "reduction, minor finder all OK")
    print("RESULT exit=0 self_test=1")
    return 0


# ---------- Sage part (probe points; not run by this draft) ----------

def padic_to_int_mod(a, p, prec):
    """Representative in [0, p^prec) of a Q_p element, v >= 0."""
    try:
        return int(a.lift()) % (p ** prec)
    except Exception:
        return int(a) % (p ** prec)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=7)
    ap.add_argument("--prime", type=int, default=3)
    ap.add_argument("--disk", default="endgameB",
                    choices=list(PRESET_DISKS) + ["custom"])
    ap.add_argument("--y0", type=int, default=None)
    ap.add_argument("--x0", type=int, default=None)
    ap.add_argument("--slice-note", default=None,
                    help="labelled p|v congruence claim for the slice")
    ap.add_argument("--generators", default=None,
                    help="JSON list of [[y1,X1],[y2,X2]] Sage-coord "
                         "endpoint pairs; default D0 only")
    ap.add_argument("--probe", action="store_true",
                    help="light probe: disk/Hensel checks + Sage API "
                         "surface, no Coleman integrals")
    ap.add_argument("--probe-coleman", action="store_true",
                    help="tiny-precision Coleman attempt, log only")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--prec", type=int, default=12)
    ap.add_argument("--guard", type=int, default=8)
    ap.add_argument("--out", default=None)
    args = ap.parse_args()
    t_start = time.time()

    if args.self_test:
        return self_test()

    t, p = args.t, args.prime
    genus = t - 1
    if t < 3:
        print("t >= 3 required (genus >= 2)")
        print("RESULT exit=2 bad_t=1")
        return 2
    if p == 2 or not is_prime(p):
        print("prime must be odd prime (Sage BBK is odd-p only)")
        print("RESULT exit=2 bad_prime=1")
        return 2
    if not good_reduction(t, p):
        print(f"bad reduction at p={p} for t={t}: gcd(g,g') != 1")
        print("RESULT exit=1 gate=bad_reduction")
        return 1

    if args.disk == "custom":
        if args.y0 is None or args.x0 is None:
            print("custom disk needs --y0 --x0")
            print("RESULT exit=2 bad_disk=1")
            return 2
        y0, x0, note = args.y0, args.x0, args.slice_note or \
            "caller must supply p | v congruence"
    else:
        req_p, y0, x0, note = PRESET_DISKS[args.disk]
        if req_p is not None and req_p != p:
            print(f"disk {args.disk} requires p={req_p}")
            print("RESULT exit=2 bad_disk=1")
            return 2
        note = args.slice_note or note

    prec_int = args.prec + args.guard
    try:
        centre = hensel_centre(t, p, y0, x0, prec_int)
    except ValueError as e:
        print(e)
        print("RESULT exit=1 gate=bad_disk")
        return 1
    print(f"t={t} genus={genus} p={p} disk={args.disk} "
          f"centre_mod=({y0},{x0}) parameter={centre['parameter']}")
    print(f"#C_t(F_{p}) affine={len(affine_points_mod(t, p))} "
          f"(+inf); P* sage=({centre['sage_y']},"
          f"{centre['sage_X']}) mod {p}^{prec_int}")

    try:
        from sage.all import (HyperellipticCurve, Matrix, PolynomialRing,
                              QQ, Qp )
    except ImportError as e:
        print(f"Sage not available: {e}")
        print("RESULT exit=2 sage=missing")
        return 2
    print("sage_version:", __import__("sage.version",fromlist=["version"]).version)

    R = PolynomialRing(QQ, "y")
    y = R.gen()
    f = sum(y ** i for i in range(1, 2 * t))
    H = HyperellipticCurve(4 * f + 1)
    print("curve:", H, "genus:", H.genus())
    assert H.genus() == genus

    if args.probe:
        names = [n for n in dir(H) if "coleman" in n.lower()
                 or "integral" in n.lower()]
        print("coleman/integral methods:", names)
        for n in names:
            try:
                print(n, getattr(H, n).__doc__.splitlines()[0])
            except Exception as e:
                print(n, "doc unavailable:", e)
        print(f"RESULT exit=0 probe=1 t={t} p={p} disk={args.disk} "
              f"elapsed={time.time() - t_start:.2f}")
        return 0

    Qp_ = Qp(p, prec_int)

    def basis_integrals(Pt, Qt, prec):
        """int_Pt^Qt of Sage basis y^i dy/(2X), i=0..g-1, over Q_p."""
        if hasattr(H, "coleman_integrals_on_basis"):
            return list(H.coleman_integrals_on_basis(Pt, Qt, p, prec))
        raise RuntimeError("no coleman_integrals_on_basis; inspect "
                           "--probe output and adapt basis_integrals")

    if args.probe_coleman:
        raw = basis_integrals((0, -1), (0, 1), 4)
        print("probe log raw (Sage basis):", raw)
        print(f"RESULT exit=0 probe_coleman=1 t={t} p={p} "
              f"elapsed={time.time() - t_start:.2f}")
        return 0

    # Generator endpoint pairs (Sage coords). Default D0 via the
    # conjugate-pair trick: int_(0,-1)^(0,1) omega = 2L and
    # omega = 2 * Sage basis, so L = Sage-basis integral exactly.
    if args.generators:
        with open(args.generators) as fh:
            gen_pairs = json.load(fh)
        gen_note = f"imported from {args.generators}, labelled"
    else:
        gen_pairs = [[[0, -1], [0, 1]]]
        gen_note = "D0=[(0,0)-inf] only, rank-1 input, labelled"

    result = {"t": t, "p": p, "genus": genus, "prec": args.prec,
              "guard": args.guard, "sage_version": str(__import__("sage.version",fromlist=["version"]).version),
              "disk": {"name": args.disk, "centre_mod": [y0, x0],
                       "parameter": centre["parameter"],
                       "slice_note_labelled": note,
                       "P_star_sage": [centre["sage_y"],
                                       centre["sage_X"]],
                       "P_star_prec_digits": prec_int},
              "basis_factor_vs_sage": 2,
              "generators_note": gen_note}
    t0 = time.time()
    log_rows = []
    for (y1, X1), (y2, X2) in gen_pairs:
        raw = basis_integrals((y1, X1), (y2, X2), prec_int)
        if gen_pairs == [[[0, -1], [0, 1]]]:
            row = [Qp_(a) for a in raw]        # halving cancels 2x
        else:
            row = [2 * Qp_(a) for a in raw]    # omega = 2 * Sage
        vals = [a.valuation() for a in row]
        if all(v >= prec_int - 1 for v in vals):
            print("GATE FAIL: a log row is 0 to precision; "
                  "generator/rank input wrong")
            print("RESULT exit=1 gate=log_zero")
            return 1
        mv = min(vals)
        log_rows.append([a / (p ** mv) for a in row])
        result.setdefault("log_scaling_exponents", []).append(int(mv))
    t0 = stage("log matrix", t0)
    result["log_matrix_mod"] = [
        [padic_to_int_mod(a, p, args.prec) for a in row]
        for row in log_rows]
    result["gate_log_nonzero_mod_p"] = any(
        v % p != 0 for row in result["log_matrix_mod"] for v in row)

    M = Matrix(Qp_, len(log_rows), genus,
               [a for row in log_rows for a in row])
    ker = M.right_kernel()
    rows = []
    for v in ker.basis():
        mv_r = min(a.valuation() for a in v)
        v = [a / (p ** mv_r) for a in v]
        rows.append([padic_to_int_mod(a, p, args.prec) for a in v])
    t0 = stage("annihilator kernel", t0)
    print(f"annihilator rows: {len(rows)} "
          f"(expect genus-rank = {genus - len(log_rows)})")
    result["annihilator_rows_mod"] = rows
    mod = p ** args.prec
    result["ortho_mod_ok"] = all(
        sum(r[i] * gen[i] for i in range(genus)) % mod == 0
        for r in rows for gen in result["log_matrix_mod"])
    result["minor"] = find_minor(rows, genus, p, mod)
    print("minor det prime to p:", result["minor"])

    # c0 per row: int_(0,0)^P* alpha, basepoint Sage (0,1).
    raw_c = basis_integrals(
        (0, 1), (Qp_(centre["sage_y"]), Qp_(centre["sage_X"])),
        prec_int)
    c_basis = [2 * Qp_(a) for a in raw_c]
    t0 = stage("disk c0 basis integrals", t0)
    c0s = []
    for r in rows:
        c0 = sum(Qp_(r[i]) * c_basis[i] for i in range(genus))
        c0s.append(padic_to_int_mod(c0, p, args.prec)
                   if c0.valuation() >= 0 else None)
    result["c0_per_row"] = c0s
    lead = [i for i, c in enumerate(c0s)
            if c is not None and c % p != 0]
    result["lead_rows"] = lead
    result["lead_gate_pass"] = bool(lead)
    print("c0 per row mod p:",
          [None if c is None else c % p for c in c0s])
    print("LEAD GATE:", "PASS" if lead else "FAIL (subdisk refinement)")

    result["provenance"] = {
        "tool": f"Sage BBK Coleman, p={p} good reduction (checked "
                "gcd(g,g')=1 mod p in-script)",
        "precision_label": "HEURISTIC until proved-precision recorded",
        "rows_are": f"reductions mod {p}^prec of true Z_p annihilators",
        "slice_congruence": "labelled caller claim, see disk.slice_note",
        "design": "drafts/coleman_p3_redesign.md",
    }
    out = args.out or f"drafts/coleman_t{t}_p{p}_{args.disk}_export.json"
    with open(out, "w") as fh:
        json.dump(result, fh, indent=2)
    print("wrote", out)
    print(f"RESULT exit=0 t={t} p={p} disk={args.disk} "
          f"lead_gate={result['lead_gate_pass']} "
          f"ortho={result['ortho_mod_ok']} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
