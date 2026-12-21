#!/usr/bin/env python3
"""Sage Coleman D0 exporter: small-t t=5, p=5, Stage-1.

Tuple: t=5, p=5, genus g=4, kerDim=2 = threshold 2, zero slack,
UNCONDITIONAL Selmer ambient (bnfcertify=1, certifyMode/Result
2/1), cond1=1, cond2=1 s=2 (second kernel vector UNIDENTIFIED;
never label it), Stage-1 not true-Ann. Consumer slice is
BridgeInputs.closed_small_t (y>2000, 4|y, t<=5) only -- not
all-y h_zone3_t5, not Branch A/B. That slice imposes no mod-5
restriction, so ALL affine F_5 disks are gate disks:
#C_5(F_5)=5 incl. infinity; affine (y,W)=(0,1),(0,4),(2,2),(2,3).
Known pair (0,+-1): gate alpha_0 a 5-adic unit (c1=+-alpha_0).
Non-known pair (2,+-2): gate c0=F_alpha(P*) a 5-adic unit at
Hensel centres P*=(2,sqrt(g_5(2))) in Q_5, sqrt chosen
==2 resp. 3 mod 5 (g_5(2)=4089). One named row must pass all
disks simultaneously -- an F_5 search over kernel-basis
combos, never a per-disk row, never a j0 pattern. Gate is
c0-unit OR Newton polygon v5(c0)=1 + A(2)=0 mod 5 (F_alpha
exact valuation 1 on both y=2 disks); GHA 50855153856 showed
c0 functionals vanish mod 5 identically, so polygon is the
live shape, unit impossible for integral combos.

Architecture follows coleman_t10_export.py / t8 fix:
--internal-guard (working digits) vs --guard-prec (full rerun,
named row + c0s matched mod 5^prec, drift=STOP);
D0_log_scaling_exponent s=max(0,-mv), exported=5^s*true;
A_hol-only screening (tail primitivity never qualifies).
Model W^2=g_5(y)=4*R_10(y)-3, W=2x+1, omega_j=y^j dy/W,
full length 2g=8, holomorphic first 4. Scaled monic Sage model
X=y/4, V=W/4^5, variable "x", HK=H.change_ring(Qp(5,prec_int))
before coleman_integrals_on_basis, omega_i=2*4^(i+1-5)*basis_i
(5-adic units), K(5)**int(...) never float powers. D0 log via
conjugate pair desk (0,-1)->(0,0) halved; c0 integrals from
D0=desk(0,0)=(y,W)=(0,1) to each P*. Kernel dim reported as-is
(expected 7=2g-1), NOT Selmer kerDim=2.

FULL_STAGE1_EXPORT at best: necessary-not-sufficient until
true-Ann promotion. Refuses overwrite. RESULT last every exit;
missing RESULT=failure. Dispatch: Sage-on-GHA t8 smoke PASS
first; prec10/guard15 frozen, inner cap900, kind=sage.
Acceptance RESULT+JSON sha+validator+mutation.

Usage:
  python3 drafts/coleman_t5_export.py --self-test
  PATH=$HOME/miniforge3/envs/sage/bin:$PATH \
    ~/miniforge3/envs/sage/bin/python \
    drafts/coleman_t5_export.py --prec 10 --guard-prec 15 \
    --internal-guard 8 \
    --out drafts/coleman_t5_p5_logD0_export.json
"""
import argparse, itertools, json, os, sys, time
from fractions import Fraction

T, P, G = 5, 5, 4
KERDIM, THR = 2, 2
PROVENANCE = ("unconditional (bnfcertify=1); kerDim=2 thr=2 "
              "slack=0 cond1=1 cond2=1 s=2 second-vector "
              "UNIDENTIFIED Stage-1 not true-Ann")
DEFAULT_OUT = "drafts/coleman_t5_p5_logD0_export.json"
C0_KEYS = ["unknown_y2_W2", "unknown_y2_W3"]


def g_coeffs(t=T):
    c = [4] * (2 * t); c[0] -= 3; return c


def disks(t=T, p=P):
    g = g_coeffs(t); out = []
    for y in range(p):
        gy = sum(c * y ** i for i, c in enumerate(g)) % p
        for w in range(p):
            if w * w % p == gy:
                out.append({"y_mod_p": y, "W_mod_p": w,
                            "ramified": w == 0,
                            "known": y == 0 and w in (1, p - 1)})
    return out


def monic_coeffs(t=T):
    d = 2 * t - 1
    return [Fraction(1, 4 ** (d + 1))] + \
           [Fraction(4) ** (i - d) for i in range(1, d + 1)]


def omega_factor(t, i):
    return Fraction(2) * Fraction(4) ** (i + 1 - t)


def basis_factors(t=T):
    return [[omega_factor(t, i).numerator,
             omega_factor(t, i).denominator]
            for i in range(2 * (t - 1))]


def scaling_exponent(mv):
    return max(0, -int(mv))


# ------------------------------------------------ intersection gate
def functionals(kernel_full, c0_by_key):
    """Per-basis-row values mod 5 of (alpha_0, c0+, c0-)."""
    return [[row[0] % P] + [c0_by_key[k][i] % P for k in C0_KEYS]
            for i, row in enumerate(kernel_full)]


def vp5(n):
    n = abs(int(n)); v = 0
    if n == 0:
        return None
    while n % P == 0:
        n //= P; v += 1
    return v


def _combo_row(kernel_full, c0_by_key, combo, prec):
    n = len(kernel_full); mod = P ** prec
    full = [sum(combo[i] * kernel_full[i][j]
                for i in range(n)) % mod
            for j in range(2 * G)]
    c0 = {k: sum(combo[i] * c0_by_key[k][i]
                 for i in range(n)) % mod
          for k in C0_KEYS}
    return full, c0


def select_gate_row(kernel_full, c0_by_key, prec):
    """Combo (coeffs mod 5), normalised alpha_0=1 mod 5, passing
    all disks by (a) c0 units, or (b) Newton polygon: v5(c0)=1
    on both y=2 disks and A(2)=0 mod 5, where A=sum alpha_j y^j.
    In (b) c1=A(2)/W* has v5>=1 and higher terms v5>=e>=2 on
    the disk (u=y-2 in 5Z5, integral series), so F_alpha has
    exact valuation 1 everywhere on both disks: no zero.
    GHA 50855153856: c0 functionals vanish mod 5 identically
    (per-row v5(c0)>=1), so (a) is impossible; (b) is the gate.
    None only if neither shape exists."""
    funcs = functionals(kernel_full, c0_by_key)
    n = len(kernel_full)
    mod = P ** prec
    if not any(all(funcs[i][j] == 0 for i in range(n))
               for j in range(3)):
        for combo in itertools.product(range(P), repeat=n):
            vals = [sum(combo[i] * funcs[i][j]
                        for i in range(n)) % P
                    for j in range(3)]
            if all(vals):
                inv = pow(vals[0], -1, P)
                combo = [(inv * c) % P for c in combo]
                full, c0 = _combo_row(kernel_full, c0_by_key,
                                      combo, prec)
                assert full[0] % P == 1
                assert all(v % P for v in c0.values())
                return {"combo_coeffs": combo,
                        "alpha_full": full,
                        "alpha_hol": full[:G], "c0": c0,
                        "gate_kind": "c0-unit"}
    # Polygon fallback. alpha_0 functional must be nonzero.
    if all(funcs[i][0] == 0 for i in range(n)):
        return None
    for combo in itertools.product(range(P), repeat=n):
        a0 = sum(combo[i] * funcs[i][0] for i in range(n)) % P
        if a0 != 1:
            continue
        full, c0 = _combo_row(kernel_full, c0_by_key,
                              list(combo), prec)
        if full[0] % P != 1:
            continue
        if sum(full[j] * 2 ** j for j in range(G)) % P != 0:
            continue
        if all(vp5(c0[k] % mod) == 1 for k in C0_KEYS):
            return {"combo_coeffs": list(combo),
                    "alpha_full": full,
                    "alpha_hol": full[:G], "c0": c0,
                    "gate_kind": "c0-polygon-v1"}
    return None


def match_guard(kernel_guard, c0_guard, kernel_full, prec):
    """Match each primary kernel row to a guard row up to unit
    u in F_5^* congruent mod 5^prec on all 2g entries; scale
    guard c0 by same u. Returns (matched_rows, matched_c0)
    aligned with primary order, or None = drift/STOP."""
    mod = P ** prec
    rows, c0 = [], {k: [] for k in C0_KEYS}
    used = set()
    for prow in kernel_full:
        hit = None
        for gi, grow in enumerate(kernel_guard):
            if gi in used:
                continue
            # u is a unit mod 5^prec, not just an F_5 rep:
            # determine it from a unit entry of the primary row.
            for j in range(2 * G):
                if prow[j] % P and grow[j] % P:
                    u = prow[j] * pow(grow[j] % mod, -1, mod) % mod
                    if all((u * grow[k] - prow[k]) % mod == 0
                           for k in range(2 * G)):
                        hit = (gi, u)
                    break
            if hit:
                break
        if hit is None:
            return None
        gi, u = hit; used.add(gi)
        rows.append([(u * c) % (P ** (prec + 5))
                     for c in kernel_guard[gi]])
        for k in C0_KEYS:
            c0[k].append(u * c0_guard[k][gi])
    return rows, c0


def build_export(prec, guard_prec, internal_guard, sage_version,
                 primary, guard):
    kernel_full = primary["kernel_full_mod"]
    kernel_hol = [r[:G] for r in kernel_full]
    c0 = primary["c0_mod"]
    funcs = functionals(kernel_full, c0)
    sel = select_gate_row(kernel_full, c0, prec)
    mod = P ** prec
    ortho_ok = all(sum(r[j] * primary["log_row_mod"][j]
                       for j in range(2 * G)) % mod == 0
                   for r in kernel_full)
    if sel is None:
        named, stable = None, False
        gate_status = ("NOT_CERTIFIED_NO_GATE_ROW: neither "
                       "c0-unit nor c0-polygon-v1 (v5(c0)=1, "
                       "A(2)=0 mod 5) combo on D0 kernel")
    else:
        matched = match_guard(guard["kernel_full_mod"],
                              guard["c0_mod"], kernel_full, prec)
        stable = matched is not None
        if stable:
            grows, gc0 = matched
            gmod = P ** guard_prec
            combo = sel["combo_coeffs"]
            gfull = [sum(combo[i] * grows[i][j]
                         for i in range(len(combo))) % gmod
                     for j in range(2 * G)]
            # combo was normalised mod 5 only; guard alpha_0
            # must still be 1 mod 5 by congruence mod 5^prec.
            assert gfull[0] % P == 1
            gc0_named = {k: sum(combo[i] * gc0[k][i]
                                for i in range(len(combo))) % gmod
                         for k in C0_KEYS}
            assert all((gc0_named[k] - sel["c0"][k]) % mod == 0
                       for k in C0_KEYS)
        named = {"alpha_hol": sel["alpha_hol"],
                 "alpha_full": sel["alpha_full"],
                 "alpha_hol_guard": (gfull[:G] if stable else None),
                 "c0": sel["c0"],
                 "c0_guard": (gc0_named if stable else None),
                 "mode": "mod", "K": prec,
                 "combo_coeffs": sel["combo_coeffs"],
                 "gate_kind": sel["gate_kind"],
                 "normalisation": "alpha_0 = 1 mod 5"}
        gate_status = (("PASS_ALPHA0_C0_UNIT"
                        if sel["gate_kind"] == "c0-unit"
                        else "PASS_ALPHA0_C0_POLYGON_V1")
                       if stable else
                       "UNCERTIFIED_GUARD_DRIFT: guard kernel "
                       "rows do not match primary up to units "
                       "mod 5^prec; STOP")
    return {
        "schema": "coleman_d0/v2", "t": T, "p": P, "genus": G,
        "branch": "zone3-small-t",
        "slice": "closed_small_t: y>2000, 4|y (no mod-5 restriction)",
        "model": "W^2 = g_5(y) = 4*R_10(y)-3, W=2x+1",
        "basis": "omega_j = y^j dy/W, j=0..7 full, holomorphic first 4",
        "basis_factor": basis_factors(),
        "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disks(),
        "gate_disks": ["known_y0_W1", "known_y0_W-1",
                       "unknown_y2_W2", "unknown_y2_W3"],
        "gate_disks_reason": "slice gives no mod-5 restriction; "
                             "all 4 affine disks gated, one row",
        "c0_centres": {k: "P*=(2,sqrt(g_5(2))) in Q_5, "
                          "sqrt==%d mod 5, g_5(2)=4089"
                       % (2 if k == "unknown_y2_W2" else 3)
                       for k in C0_KEYS},
        "prec": prec, "guard_prec": guard_prec,
        "internal_guard": internal_guard,
        "sage_version": sage_version,
        "selmer": {"kerDim": KERDIM, "threshold": THR,
                   "provenance": PROVENANCE,
                   "log_pointer": "drafts/pari_20261220_t5_selmer_v3.log",
                   "certify_log_pointer":
                       "drafts/pari_20261219_t5_certify.log"},
        "D0_log_row_mod": primary["log_row_mod"],
        "D0_log_scaling_exponent":
            scaling_exponent(primary["min_valuation"]),
        "D0_log_min_valuation": int(primary["min_valuation"]),
        "kernel_basis_full_mod": kernel_full,
        "kernel_basis_hol_mod": kernel_hol,
        "kernel_basis_c0_mod": c0,
        "kernel_dim": len(kernel_full),
        "functionals_mod5_per_basis_row": funcs,
        "alpha0_hol_pass_rows": sum(f[0] != 0 for f in funcs),
        "c0_pass_rows": {k: sum(c0[k][i] % P != 0
                                for i in range(len(kernel_full)))
                         for k in C0_KEYS},
        "gate": "alpha0-unit+c0-unit-or-polygon-v1",
        "ortho_mod_ok": ortho_ok,
        "named_gate_row": named,
        "gate_status": gate_status,
        "guard_stable": stable,
        "membership": "Stage-1 D0-only until true-Ann "
                      "promotion; gate pass necessary-not-"
                      "sufficient; second kernel vector "
                      "UNIDENTIFIED",
    }


def export_ok(exp):
    return (exp["named_gate_row"] is not None
            and exp["guard_stable"] and exp["ortho_mod_ok"])


# ------------------------------------------------------------ Sage
def padic_to_int_mod(a, prec):
    if a.valuation() < 0:
        raise ValueError("negative-valuation entry reached "
                         "export; scaling bug, do not ship nulls")
    try:
        return int(a.lift()) % (P ** prec)
    except Exception:
        return int(a) % (P ** prec)


def compute_at_prec(H, Qp, prec, internal_guard):
    prec_int = prec + internal_guard
    K = Qp(P, prec_int)
    HK = H.change_ring(K)

    def desk_point(u, v):  # (y=u,x=v) -> X=u/4, V=(2v+1)/4^t
        return HK(K(u) / 4, K(2 * v + 1) / K(4) ** T)

    def apply_factors(raw):
        assert len(raw) == 2 * G
        return [K(omega_factor(T, i).numerator)
                / K(omega_factor(T, i).denominator) * raw[i]
                for i in range(2 * G)]

    raw = list(HK.coleman_integrals_on_basis(
        desk_point(0, -1), desk_point(0, 0)))
    row = [a / 2 for a in apply_factors(raw)]
    vals = [a.valuation() for a in row]
    if all(v >= prec_int - 1 for v in vals):
        raise ValueError("D0 log row 0 to precision; model wrong")
    mv = int(min(vals)); s = scaling_exponent(mv)
    log_row = [a * K(P) ** int(s) for a in row]
    from sage.all import Matrix
    M = Matrix(K, 1, 2 * G, log_row)
    kernel_full, kernel_pad = [], []
    for vec in M.right_kernel().basis():
        mvr = int(min(a.valuation() for a in vec))
        vec = [a / K(P) ** int(mvr) for a in vec]
        kernel_pad.append(vec)
        kernel_full.append([padic_to_int_mod(a, prec) for a in vec])
    # c0 integrals D0 -> P*=(2, +-sqrt(g_5(2)))
    g2 = sum(c * 2 ** i for i, c in enumerate(g_coeffs()))
    assert g2 == 4089
    root = K(g2).sqrt()
    if int(root.lift()) % P == 3:
        root = -root
    assert int(root.lift()) % P == 2
    c0 = {}
    for key, W in (("unknown_y2_W2", root), ("unknown_y2_W3", -root)):
        Pstar = HK(K(2) / 4, W / K(4) ** T)
        I = apply_factors(list(HK.coleman_integrals_on_basis(
            desk_point(0, 0), Pstar)))[:G]
        c0[key] = [padic_to_int_mod(
            sum(vec[j] * I[j] for j in range(G)), prec)
            for vec in kernel_pad]
    return {"log_row_mod": [padic_to_int_mod(a, prec)
                            for a in log_row],
            "min_valuation": mv,
            "kernel_full_mod": kernel_full, "c0_mod": c0}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--prec", type=int, default=10)
    ap.add_argument("--guard-prec", type=int, default=15)
    ap.add_argument("--internal-guard", type=int, default=8)
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    t0 = time.time()
    if args.self_test:
        return self_test()
    if not (args.guard_prec > args.prec >= 1) \
            or args.internal_guard < 0:
        print("RESULT exit=2 bad_prec=1"); return 2
    if os.path.exists(args.out):
        print(f"refusing to overwrite {args.out}")
        print("RESULT exit=2 out_exists=1"); return 2
    try:
        from sage.all import HyperellipticCurve, PolynomialRing, QQ, Qp
        from sage.version import version as sage_version
    except Exception as e:  # incl. gap/PATH FileNotFoundError
        print(f"Sage missing: {type(e).__name__}: {e} "
              "(PATH must include sage-env bin for gap)")
        print("RESULT exit=2 sage=missing"); return 2
    print("sage_version:", sage_version)
    R = PolynomialRing(QQ, "x"); x = R.gen()
    coeffs = monic_coeffs()
    f = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
            for i, c in enumerate(coeffs))
    H = HyperellipticCurve(f)
    assert H.genus() == G and f.is_monic()
    try:
        primary = compute_at_prec(H, Qp, args.prec,
                                  args.internal_guard)
        print(f"prec={args.prec} kernel_dim="
              f"{len(primary['kernel_full_mod'])} "
              f"mv={primary['min_valuation']}")
        guard = compute_at_prec(H, Qp, args.guard_prec,
                                args.internal_guard)
        print(f"guard_prec={args.guard_prec} kernel_dim="
              f"{len(guard['kernel_full_mod'])}")
    except Exception as e:
        print(f"coleman failed: {type(e).__name__}: {e}")
        print("RESULT exit=1 gate=coleman"); return 1
    exp = build_export(args.prec, args.guard_prec,
                       args.internal_guard, str(sage_version),
                       primary, guard)
    with open(args.out, "w") as fh:
        json.dump(exp, fh, indent=2)
    print("wrote", args.out)
    ok = export_ok(exp)
    named = exp["named_gate_row"]
    print(f"RESULT exit={0 if ok else 1} schema=coleman_d0/v2 "
          f"t=5 p=5 gate=alpha0-unit+c0-unit-or-polygon "
          f"status={exp['gate_status'].split(':')[0]} "
          f"alpha0_mod5={named['alpha_hol'][0] % P if named else 'none'} "
          f"c0_v5={','.join(str(vp5(named['c0'][k])) for k in C0_KEYS) if named else 'none'} "
          f"GRH=0 kernel_dim={exp['kernel_dim']} "
          f"alpha0_pass_rows={exp['alpha0_hol_pass_rows']} "
          f"prec={args.prec} guard_prec={args.guard_prec} "
          f"stable={int(exp['guard_stable'])} "
          f"ortho={int(exp['ortho_mod_ok'])} "
          f"elapsed={time.time() - t0:.2f}")
    return 0 if ok else 1


# ------------------------------------------------------------ test
def _has_forbidden_key(obj):
    if isinstance(obj, dict):
        return any("j0" in str(k).lower()
                   or _has_forbidden_key(v)
                   for k, v in obj.items())
    if isinstance(obj, list):
        return any(_has_forbidden_key(v) for v in obj)
    return False


def self_test():
    ds = disks()
    assert [(d["y_mod_p"], d["W_mod_p"]) for d in ds] == \
        [(0, 1), (0, 4), (2, 2), (2, 3)], ds
    coeffs = monic_coeffs()
    assert coeffs[-1] == 1 and len(coeffs) == 2 * T
    for (u, v) in ((0, 0), (0, -1)):
        X, V = Fraction(u, 4), Fraction(2 * v + 1, 4 ** T)
        assert V * V == sum(coeffs[i] * X ** i
                            for i in range(len(coeffs)))
    assert sum(c * 2 ** i for i, c in enumerate(g_coeffs())) == 4089
    for num, den in basis_factors():
        assert num % P and den % P
    assert [scaling_exponent(m) for m in (-2, -1, 0, 3)] == [2, 1, 0, 0]
    # Synthetic kernel: trap row tail-primitive alpha_0=5,
    # rows e0 (alpha0 unit, c0+ unit, c0- zero) and e1
    # (alpha0 zero, c0- unit): only a combo passes all three.
    trap = [5] + [0] * 6 + [1]
    e0 = [1] + [0] * 7
    e1 = [0, 1] + [0] * 6
    kernel = [trap, e0, e1]
    c0 = {"unknown_y2_W2": [0, 1, 0], "unknown_y2_W3": [0, 0, 2]}
    sel = select_gate_row(kernel, c0, 2)
    assert sel["alpha_full"][0] % P == 1
    assert all(v % P for v in sel["c0"].values())
    assert sel["combo_coeffs"][0] == 0  # trap never needed
    # Functional identically zero -> None.
    assert select_gate_row(kernel,
                           {"unknown_y2_W2": [0, 0, 0],
                            "unknown_y2_W3": [0, 0, 2]}, 2) is None
    # Polygon shape (real GHA 50855153856 pattern): c0 mod 5
    # identically zero, v5(c0)=1, A(2)=0 mod 5 combo exists.
    pkernel = [[1] + [0] * 7, [0, 0, 0, 1] + [0] * 4]
    pc0 = {"unknown_y2_W2": [5, 5], "unknown_y2_W3": [5, 10]}
    psel = select_gate_row(pkernel, pc0, 3)
    assert psel["gate_kind"] == "c0-polygon-v1"
    assert psel["combo_coeffs"] == [1, 3]
    assert all(vp5(v) == 1 for v in psel["c0"].values())
    # Mutation: c0 valuation >=2 everywhere -> no polygon row.
    assert select_gate_row(pkernel,
                           {"unknown_y2_W2": [25, 0],
                            "unknown_y2_W3": [25, 0]}, 3) is None
    # Guard match up to unit + drift rejection.
    guard_kernel = [[(2 * c) % 125 for c in trap],
                    e0, [(3 * c) % 125 for c in e1]]
    guard_c0 = {"unknown_y2_W2": [0, 1, 0], "unknown_y2_W3": [0, 0, 6]}
    matched = match_guard(guard_kernel, guard_c0, kernel, 2)
    assert matched is not None
    assert match_guard([[1] + [0] * 7] * 3, guard_c0,
                       kernel, 2) is None
    # Full synthetic export (shape only, NOT data).
    primary = {"log_row_mod": [0, 0, 1] + [0] * 5,
               "min_valuation": -1,
               "kernel_full_mod": kernel, "c0_mod": c0}
    guard = {"kernel_full_mod": guard_kernel, "c0_mod": guard_c0}
    exp = build_export(2, 3, 8, "synthetic-fixture", primary, guard)
    assert exp["schema"] == "coleman_d0/v2"
    assert exp["D0_log_scaling_exponent"] == 1
    assert exp["kernel_basis_hol_mod"] == \
        [r[:G] for r in kernel]
    assert exp["ortho_mod_ok"] and exp["guard_stable"]
    assert export_ok(exp) and not _has_forbidden_key(exp)
    assert "unconditional" in exp["selmer"]["provenance"]
    # Drift guard -> not ok.
    expd = build_export(2, 3, 8, "synthetic-fixture", primary,
                        {"kernel_full_mod": [[1] + [0] * 7] * 3,
                         "c0_mod": guard_c0})
    assert not expd["guard_stable"] and not export_ok(expd)
    print("self-test: disks #C5(F5)=5 (4 affine gated), monic "
          "model, g5(2)=4089 centre, basis 5-units, scaling, "
          "all-disks intersection combo (trap excluded), "
          "functional-zero rejection, guard unit-match/drift, "
          "v2 shape all OK")
    print("RESULT exit=0 self_test=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
