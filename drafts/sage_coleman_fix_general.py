#!/usr/bin/env python3
"""Fixed general Sage Coleman script for C_t disks (H2 critical path).

Friction header (agents.md self-improving loop):
- Supersedes the Sage part of drafts/sage_coleman_general_script.py.
  Verified traps on Sage 10.10 (2026-12-19 probes), do not re-derive:
  (1) Coleman methods live on HyperellipticCurve_padic_field, NOT on
      the curve over QQ: dir(H) has no coleman_* methods. Must
      base-change first: HK = H.change_ring(Qp(p, prec)), then
      HK.coleman_integrals_on_basis(P, Q[, algorithm=...]).
  (2) Sage requires a MONIC model: H = HyperellipticCurve(4*f+1)
      raises NotImplementedError("polynomial must be monic"), and
      the h-model x^2+x=f (HyperellipticCurve(f, 1)) raises bare
      NotImplementedError in coleman_integrals_on_basis. Fix is the
      monic scaling below; coefficients are in QQ with denominator
      a power of 4, a unit at every odd p, so good reduction at odd
      p is unchanged.
  (3) PolynomialRing variable must be "x": Sage internally uses x
      for the hyperelliptic coordinate and a "y"-ring polynomial
      raises TypeError on ring mismatch inside Coleman code.
  (4) sage_version is not exported by sage.all in 10.10; import
      version from sage.version. Sage binary also needs its env
      bin/ on PATH (gap subprocess), else import sage.all dies
      with FileNotFoundError: 'gap'.
  (5) coleman_integrals_on_basis returns 2g integrals
      {int X^i dX/(2V) : i=0..2g-1} (H^1_dR basis), not g.
      Annihilator rows therefore have length 2g and expected count
      2g-rank. The old script's genus-length rows were wrong.
  (6) Endgame centre P* (desk y=2 mod 9, x=1 mod 3, p=3) lies in a
      Weierstrass residue disk (W=2x+1 = 0 mod 3): Sage endpoint
      handling crashes there (algorithm='teichmuller': IndexError
      in teichmuller(); default Frobenius: sqrt NotImplementedError
      in _frob). This script tries both, catches, and reports
      gate=endpoint_weierstrass_disk instead of crashing; c0/lead
      gate then needs boundary-point (P_to_S) or subdisk work,
      NOT a silent centre change. Log-matrix stage (known points,
      W a unit) is unaffected and is exported before that gate.

Model and conventions (pinned; desk coords everywhere in input):
  Desk curve C_t: v^2 + v + 1 = R_{2t}(u), u = base (desk y),
  v = fibre (desk x), genus g = t-1, d = 2t-1 = 2g+1.
  W = 2v+1 gives W^2 = 4*R_{2t}(u) - 3 = 4*f_t(u) + 1,
  f_t = u + ... + u^d. Monic scaling: u = 4X, W = 4^t * V, then
      V^2 = sum_{i=1}^d 4^(i-d) X^i + 4^(-(d+1))   (monic, deg d)
  Point conversion: desk (u, v) -> Sage (X, V) = (u/4, (2v+1)/4^t).
  Known points: (0,0) -> (0, 4^-t), (0,-1) -> (0, -4^-t),
  endgame centre P* (u=y*, v=1) -> (y*/4, 3/4^t).
  Differentials: our omega_i = u^i du/W, i=0..2g-1. In Sage
  coordinates omega_i = 2*4^(i+1-t) * (X^i dX/(2V)), i.e. the
  conversion factor vs Sage's basis is 2*4^(i+1-t) per index
  (a p-adic unit at odd p, so valuations/lead gate unaffected,
  but exported rows/c0 are in the omega basis and say so).

Disk/centre/generators: as in sage_coleman_general_script.py
(presets endgameB/zeroZero/zeroNegOne, custom --y0 --x0 in desk
coords, Hensel centre, slice congruence is a labelled caller
claim). --generators FILE is now a JSON list of endpoint pairs in
DESK coords [[u1,v1],[u2,v2]] (changed from old Sage coords);
log row = int over the pair of omega. Default D0=[(0,0)-inf] via
conjugate pair (0,-1)->(0,0), halved; rank-1 input, labelled.
Annihilator rows are kernel basis vectors over Q_p scaled to
primitive integral rows; saturation of the row lattice is NOT
certified, so ortho/lead congruences are heuristic until the
index/saturation status is recorded (mw_generators_rank_gt1.md).
One heavy CAS job at a time; RESULT line last on every exit path;
--self-test is pure Python, --probe builds HK but runs no
Coleman integrals.

Usage:
  python3 drafts/sage_coleman_fix_general.py --self-test
  PATH=$HOME/miniforge3/envs/sage/bin:$PATH \
    ~/miniforge3/envs/sage/bin/python \
    drafts/sage_coleman_fix_general.py --t 7 --prime 3 --probe
  ... --t 7 --prime 3 --disk endgameB --probe-coleman
  ... --t 7 --prime 3 --disk endgameB --prec 12 --guard 8 \
      --out drafts/coleman_c7_p3_export.json
"""
import argparse
import json
import sys
import time
from fractions import Fraction

PRESET_DISKS = {
    # name: (required prime or None, u0, v0, slice note) desk coords
    "endgameB": (3, 2, 1, "Branch B y%36=20 => y=2 mod 9, x=1 mod 3, "
                          "so p | v = x-1 (redesign section 1)"),
    "zeroZero": (None, 0, 0, "caller must supply p | v congruence"),
    "zeroNegOne": (None, 0, -1, "caller must supply p | v congruence"),
}


def stage(name, t0):
    print(f"[stage] {name}: {time.time() - t0:.2f}s", flush=True)
    return time.time()


# ---------- pure-Python arithmetic (no Sage) ----------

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


def f_val(t, u, mod):
    return sum(pow(u, i, mod) for i in range(1, 2 * t)) % mod


def f_deriv(t, u, mod):
    return sum(i * pow(u, i - 1, mod) for i in range(1, 2 * t)) % mod


def poly_mod(coeffs, p):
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
    """gcd(g_t, g_t') = 1 mod p, g_t = 4 f_t + 1. Pure Python.
    Monic scaling divides by powers of 4 (unit at odd p), so this
    is also good reduction of the Sage model at odd p."""
    g = [1] + [4] * (2 * t - 1)
    gp = [4 * i for i in range(1, 2 * t)]
    a, b = poly_mod(g, p), poly_mod(gp, p)
    while b:
        a, b = b, poly_rem(a, b, p)
    return len(a) <= 1


def affine_points_mod(t, p):
    return [(u, v) for u in range(p) for v in range(p)
            if (v * v + v - f_val(t, u, p)) % p == 0]


def hensel_centre(t, p, u0, v0, prec_digits):
    """Lift disk centre to P* mod p^prec_digits, desk coords."""
    if (v0 * v0 + v0 - f_val(t, u0, p)) % p != 0:
        raise ValueError(f"disk centre (u,v)=({u0},{v0}) not on "
                         f"C_{t} mod {p}")
    mod = p ** prec_digits
    if f_deriv(t, u0, p) % p != 0:
        # parameter v - v0; fix v = v0, solve f_t(u) = v0^2+v0.
        target = v0 * v0 + v0
        u = u0 % mod
        for _ in range(prec_digits + 2):
            step = (f_val(t, u, mod) - target) \
                * pow(f_deriv(t, u, mod), -1, mod)
            u = (u - step) % mod
        assert (f_val(t, u, mod) - target) % mod == 0
        return {"parameter": f"v = x - ({v0})", "param_var": "x",
                "u_star": u, "v_star": v0 % mod,
                "prec_digits": prec_digits}
    if (2 * v0 + 1) % p != 0:
        # parameter u - u0; fix u = u0, solve v^2+v = f_t(u0).
        target = f_val(t, u0, mod)
        v = v0 % mod
        for _ in range(prec_digits + 2):
            step = (v * v + v - target) * pow(2 * v + 1, -1, mod)
            v = (v - step) % mod
        assert (v * v + v - target) % mod == 0
        return {"parameter": f"v = y - ({u0})", "param_var": "y",
                "u_star": u0 % mod, "v_star": v,
                "prec_digits": prec_digits}
    raise ValueError(f"singular residue point (u,v)=({u0},{v0}) "
                     f"mod {p}: both partials vanish")


def monic_coeffs(t):
    """Coeffs (low->high, Fractions) of the monic Sage model
    V^2 = sum_{i=1}^d 4^(i-d) X^i + 4^(-(d+1)), d = 2t-1."""
    d = 2 * t - 1
    coeffs = [Fraction(1, 4 ** (d + 1))]
    coeffs += [Fraction(4) ** (i - d) for i in range(1, d + 1)]
    return coeffs


def desk_to_sage(t, u, v):
    """Desk (u, v) -> Sage (X, V) as Fractions (u, v may be
    Fraction/int; for p-adic u pass through sage_point instead)."""
    return (Fraction(u) / 4, Fraction(2 * v + 1, 4 ** t))


def omega_factor(t, i):
    """omega_i = factor * Sage basis_i, factor = 2*4^(i+1-t)."""
    return Fraction(2) * Fraction(4) ** (i + 1 - t)


def find_minor(rows, ncols, p, mod):
    for i in range(len(rows)):
        for j in range(i + 1, len(rows)):
            for a in range(ncols):
                for b in range(a + 1, ncols):
                    d = rows[i][a] * rows[j][b] - rows[i][b] * rows[j][a]
                    if d % p != 0:
                        return {"rows": [i, j], "cols": [a, b],
                                "det_mod": d % mod}
    return None


def self_test():
    for t in (7, 13, 19):
        assert good_reduction(t, 3), t
        assert affine_points_mod(t, 3) == [(0, 0), (0, 2), (2, 1)]
        c = hensel_centre(t, 3, 2, 1, 12)
        assert c["param_var"] == "x" and c["v_star"] == 1
        assert c["u_star"] % 9 == 2
        # Monic model: leading coeff 1, and substitution identity
        # V^2 - monic(X) = (W^2 - (4 f_t(u)+1)) / 4^(2t) at a
        # rational test point u=2, v=3 (off-curve is fine: both
        # sides are the same polynomial identity).
        coeffs = monic_coeffs(t)
        assert coeffs[-1] == 1 and len(coeffs) == 2 * t
        u, v = Fraction(2), Fraction(3)
        X, V = desk_to_sage(t, u, v)
        lhs = V * V - sum(coeffs[i] * X ** i
                          for i in range(len(coeffs)))
        f = sum(u ** i for i in range(1, 2 * t))
        rhs = ((2 * v + 1) ** 2 - (4 * f + 1)) / Fraction(4) ** (2 * t)
        assert lhs == rhs, (t, lhs, rhs)
        # Known points land on the monic model exactly.
        for (uu, vv) in ((0, 0), (0, -1)):
            X, V = desk_to_sage(t, uu, vv)
            assert V * V == sum(coeffs[i] * X ** i
                                for i in range(len(coeffs)))
        # omega conversion factors are units at p=3 (num/den
        # powers of 2 only).
        for i in range(2 * (t - 1)):
            fr = omega_factor(t, i)
            assert fr.numerator % 3 != 0 and fr.denominator % 3 != 0
    assert good_reduction(8, 3)
    c = hensel_centre(8, 3, 0, 0, 8)
    assert f_val(8, c["u_star"], 3 ** 8) == 0
    for bad in ((1, 0), (2, 0)):
        try:
            hensel_centre(7, 3, bad[0], bad[1], 4)
            raise AssertionError(f"bad disk {bad} accepted")
        except ValueError:
            pass
    assert is_prime(3) and not is_prime(9) and not is_prime(1)
    assert find_minor([[1, 0], [0, 1]], 2, 3, 9)["det_mod"] == 1
    assert find_minor([[3, 0], [0, 3]], 2, 3, 9) is None
    print("self-test: disks, Hensel centres, monic scaling identity, "
          "point conversion, omega factors, minor finder all OK")
    print("RESULT exit=0 self_test=1")
    return 0


# ---------- Sage part ----------

def padic_to_int_mod(a, p, prec):
    """Representative in [0, p^prec) of a Q_p element with
    valuation >= 0, else None."""
    if a.valuation() < 0:
        return None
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
    ap.add_argument("--y0", type=int, default=None,
                    help="custom disk desk u0")
    ap.add_argument("--x0", type=int, default=None,
                    help="custom disk desk v0")
    ap.add_argument("--slice-note", default=None)
    ap.add_argument("--generators", default=None,
                    help="JSON list of [[u1,v1],[u2,v2]] DESK-coord "
                         "endpoint pairs; default D0 only")
    ap.add_argument("--probe", action="store_true",
                    help="build HK over Qp, list Coleman methods, "
                         "no integrals")
    ap.add_argument("--probe-coleman", action="store_true",
                    help="D0 log pair only, tiny precision, log only")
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
    nbasis = 2 * genus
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
            print("custom disk needs --y0 --x0 (desk coords)")
            print("RESULT exit=2 bad_disk=1")
            return 2
        u0, v0 = args.y0, args.x0
        note = args.slice_note or "caller must supply p | v congruence"
    else:
        req_p, u0, v0, note = PRESET_DISKS[args.disk]
        if req_p is not None and req_p != p:
            print(f"disk {args.disk} requires p={req_p}")
            print("RESULT exit=2 bad_disk=1")
            return 2
        note = args.slice_note or note

    prec_int = args.prec + args.guard
    try:
        centre = hensel_centre(t, p, u0, v0, prec_int)
    except ValueError as e:
        print(e)
        print("RESULT exit=1 gate=bad_disk")
        return 1
    print(f"t={t} genus={genus} p={p} disk={args.disk} "
          f"centre_mod=({u0},{v0}) parameter={centre['parameter']}")
    print(f"#C_t(F_{p}) affine={len(affine_points_mod(t, p))} (+inf); "
          f"P* desk=({centre['u_star']},{centre['v_star']}) "
          f"mod {p}^{prec_int}")

    try:
        from sage.all import (HyperellipticCurve, Matrix,
                              PolynomialRing, QQ, Qp)
        from sage.version import version as sage_version
    except ImportError as e:
        print(f"Sage not available: {e} (env bin/ on PATH? gap?)")
        print("RESULT exit=2 sage=missing")
        return 2
    print("sage_version:", sage_version)

    # Monic model over QQ, variable MUST be "x" (friction (3)).
    R = PolynomialRing(QQ, "x")
    x = R.gen()
    coeffs = monic_coeffs(t)
    f_monic = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
                  for i, c in enumerate(coeffs))
    H = HyperellipticCurve(f_monic)
    print("curve over QQ:", H, "genus:", H.genus())
    assert H.genus() == genus
    assert f_monic.is_monic()

    # Base-change FIRST: Coleman methods live on HK (friction (1)).
    K = Qp(p, prec_int)
    HK = H.change_ring(K)
    print("base-changed curve type:", type(HK).__name__)

    def sage_point(u, v):
        """Desk (u, v) (ints/Fractions/Qp) -> point on HK."""
        return HK(K(u) / 4, K(2 * v + 1) / K(4) ** t)

    if args.probe:
        names = [n for n in dir(HK) if "coleman" in n.lower()
                 or "integral" in n.lower()]
        print("coleman/integral methods on HK:", names)
        print("known points:", sage_point(0, 0), sage_point(0, -1))
        print(f"RESULT exit=0 probe=1 t={t} p={p} disk={args.disk} "
              f"methods={len(names)} "
              f"elapsed={time.time() - t_start:.2f}")
        return 0

    def basis_integrals(Pt, Qt):
        """int_Pt^Qt of omega_i (our basis), i=0..2g-1, over Q_p.
        Tries default (Frobenius) then teichmuller; raises
        RuntimeError with both errors if Sage cannot handle an
        endpoint (Weierstrass residue disk, friction (6))."""
        errors = []
        for algo in (None, "teichmuller"):
            try:
                if algo is None:
                    raw = HK.coleman_integrals_on_basis(Pt, Qt)
                else:
                    raw = HK.coleman_integrals_on_basis(
                        Pt, Qt, algorithm=algo)
                raw = list(raw)
                assert len(raw) == nbasis, len(raw)
                return [K(omega_factor(t, i).numerator)
                        / K(omega_factor(t, i).denominator) * raw[i]
                        for i in range(nbasis)]
            except Exception as e:  # Sage endpoint crashes: report
                errors.append(f"{algo}: {type(e).__name__}: {e}")
        raise RuntimeError("coleman_integrals_on_basis failed: "
                           + " | ".join(errors))

    if args.probe_coleman:
        try:
            row = basis_integrals(sage_point(0, -1), sage_point(0, 0))
        except RuntimeError as e:
            print(e)
            print("RESULT exit=1 gate=coleman_endpoint")
            return 1
        print("probe D0 pair integral (omega basis):", row)
        print("valuations:", [a.valuation() for a in row])
        print(f"RESULT exit=0 probe_coleman=1 t={t} p={p} "
              f"elapsed={time.time() - t_start:.2f}")
        return 0

    if args.generators:
        with open(args.generators) as fh:
            gen_pairs = json.load(fh)
        gen_note = (f"imported from {args.generators} (desk coords), "
                    "labelled")
        halve = [False] * len(gen_pairs)
    else:
        gen_pairs = [[[0, -1], [0, 0]]]
        gen_note = "D0=[(0,0)-inf] via conjugate pair, halved, rank-1"
        halve = [True]

    result = {"t": t, "p": p, "genus": genus, "nbasis": nbasis,
              "prec": args.prec, "guard": args.guard,
              "sage_version": str(sage_version),
              "model": "V^2=sum_{i=1}^{2t-1} 4^(i-(2t-1)) X^i"
                       "+4^(-2t), X=u/4, V=(2v+1)/4^t (monic)",
              "basis": "omega_i=u^i du/(2v+1), i=0..2g-1; "
                       "factor vs Sage basis 2*4^(i+1-t)",
              "disk": {"name": args.disk, "centre_mod_desk": [u0, v0],
                       "parameter": centre["parameter"],
                       "slice_note_labelled": note,
                       "P_star_desk": [centre["u_star"],
                                       centre["v_star"]],
                       "P_star_prec_digits": prec_int},
              "generators_note": gen_note}
    out = args.out or f"drafts/coleman_t{t}_p{p}_{args.disk}_export.json"

    def write_out():
        with open(out, "w") as fh:
            json.dump(result, fh, indent=2)
        print("wrote", out)

    t0 = time.time()
    log_rows = []
    for ((u1, v1), (u2, v2)), hv in zip(gen_pairs, halve):
        try:
            row = basis_integrals(sage_point(u1, v1),
                                  sage_point(u2, v2))
        except RuntimeError as e:
            print(e)
            print("RESULT exit=1 gate=coleman_endpoint")
            return 1
        if hv:
            row = [a / 2 for a in row]
        vals = [a.valuation() for a in row]
        if all(val >= prec_int - 1 for val in vals):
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
    result["log_valuations"] = [
        [int(a.valuation()) for a in row] for row in log_rows]

    M = Matrix(K, len(log_rows), nbasis,
               [a for row in log_rows for a in row])
    ker = M.right_kernel()
    rows = []
    for vec in ker.basis():
        mv_r = min(a.valuation() for a in vec)
        vec = [a / (p ** mv_r) for a in vec]
        rows.append([padic_to_int_mod(a, p, args.prec) for a in vec])
    t0 = stage("annihilator kernel", t0)
    print(f"annihilator rows: {len(rows)} "
          f"(expect 2g-rank = {nbasis - len(log_rows)})")
    result["annihilator_rows_mod"] = rows
    mod = p ** args.prec
    result["ortho_mod_ok"] = all(
        sum(r[i] * gen[i] for i in range(nbasis)) % mod == 0
        for r in rows for gen in result["log_matrix_mod"]
        if all(c is not None for c in r + gen))
    result["minor"] = find_minor(
        [[c or 0 for c in r] for r in rows], nbasis, p, mod)
    print("minor det prime to p:", result["minor"])
    result["provenance"] = {
        "tool": f"Sage {sage_version} BBK Coleman on HK=H.change_ring"
                f"(Qp({p},{prec_int})), monic scaling, p={p} good "
                "reduction checked in-script",
        "precision_label": "HEURISTIC until proved-precision recorded",
        "rows_are": f"primitive reductions mod {p}^prec of Q_p "
                    "annihilator kernel basis; lattice saturation "
                    "NOT certified",
        "slice_congruence": "labelled caller claim, see disk note",
        "design": "drafts/coleman_p3_redesign.md",
    }

    # c0 per row: int_(0,0)^P* alpha. Endpoint may be in a
    # Weierstrass residue disk (friction (6)): export what we
    # have and report the gate, do not crash or move the centre.
    try:
        c_basis = basis_integrals(
            sage_point(0, 0),
            sage_point(K(centre["u_star"]), K(centre["v_star"])))
    except RuntimeError as e:
        print(e)
        result["lead_gate_pass"] = None
        result["lead_gate_blocker"] = (
            "endpoint P* in Weierstrass residue disk; Sage "
            "coleman_integrals_on_basis fails (Frobenius sqrt / "
            "teichmuller IndexError). Needs boundary-point "
            "P_to_S integral or subdisk refinement.")
        write_out()
        print(f"RESULT exit=1 gate=endpoint_weierstrass_disk "
              f"t={t} p={p} disk={args.disk} "
              f"elapsed={time.time() - t_start:.2f}")
        return 1
    t0 = stage("disk c0 basis integrals", t0)
    c0s = []
    for r in rows:
        if any(c is None for c in r):
            c0s.append(None)
            continue
        c0 = sum(K(r[i]) * c_basis[i] for i in range(nbasis))
        c0s.append(padic_to_int_mod(c0, p, args.prec))
    result["c0_per_row"] = c0s
    lead = [i for i, c in enumerate(c0s)
            if c is not None and c % p != 0]
    result["lead_rows"] = lead
    result["lead_gate_pass"] = bool(lead)
    print("c0 per row mod p:",
          [None if c is None else c % p for c in c0s])
    print("LEAD GATE:", "PASS" if lead else "FAIL (subdisk refinement)")
    write_out()
    print(f"RESULT exit=0 t={t} p={p} disk={args.disk} "
          f"lead_gate={result['lead_gate_pass']} "
          f"ortho={result['ortho_mod_ok']} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
