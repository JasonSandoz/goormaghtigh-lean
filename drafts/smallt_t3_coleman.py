#!/usr/bin/env python3
"""Sage Coleman exporter: small-t t=3, p=13, genus 2, rank 1.

Tuple: t=3, p=13, g=2, Selmer kerDim=1 vs threshold t-3=0
(slack -1, FAIL_ker_above_threshold EXPECTED, not Exact-3),
unconditional ambient (bnfcertify=1, certify toy2 log),
cond1=1, NO Stoll cond2/halving at t3. Closure route is
rank=1 (labelled B3) + p=13 Coleman/MW-sieve together;
sieve alone does not close, Coleman alone does not close.
Stage-1 necessary-not-sufficient; this exporter closes
nothing by itself. Design: drafts/t3_small_curve_pipeline.md
G4, queue drafts/smallt_t3_exact.md step 6.

Model pins (state everywhere; collisions have burned audits):
desk x^2+x+1 = R_6(y) = 1+y+...+y^5. Coleman model
u = 4y, v = 16(2x+1), v^2 = F(u) =
u^5+4u^4+16u^3+64u^2+256u+256 (monic, degree 5 = 2g+1).
Known points (u,v) = (0,16), (0,-16), inf; mod 13 they are
(0,3), (0,10). D0 = [(0,16) - inf], ord_13(D0)=26 and the
<D0 mod 13> orbit curve points are exactly the known pair
(c3_mod13_sieve.lean, green). Basis omega_i = u^i du/(2v),
i=0,1 holomorphic, full length 2g=4, holomorphic first 2.
Sage basis for odd-degree monic model is x^i dx/(2y) shape,
so basis_factor = 1 per index -- VERIFY at probe: if Sage
basis differs, probe valuations/length will not match the
pins below and production must not run until re-derived.
Never a j0 pattern; gate stated as alpha0-unit (known
disks) + c0-unit (unknown disks), gate= field exported.

Disks: #C3(F13) = 16 total, 15 affine + inf, enumerated in
code (never hand-copied): known (0,3),(0,10); ramified
(2,0); 12 unramified unknown. No slice restriction at t3
(all y>=2), so every affine disk is a gate disk. Unknown
disks are already MW-sieve-excluded (orbit = known pair);
c0 there is belt-and-braces and a c0 failure routes to
subdisk refinement, it does not silently pass.
  known disks: F_alpha(u) = int_D0^P alpha, local param u,
    c1 = alpha_0/(2*16) = alpha_0/32; c1 unit iff alpha_0
    unit mod 13 (simple zero; tail bound is Lean-side
    padic13_tail_strict shape, not exported here).
  unknown unramified disk (u0,v0), v0 != 0: centre
    P* = (u0, sqrt(F(u0))) in Q13, sqrt Hensel-lifted with
    sign = v0 mod 13; c0 = int_D0^{P*} alpha.
  ramified disk (2,0): centre P* = (r,0), r Hensel root of
    F, r = 2 mod 13 (F'(2) = 912 = 2 mod 13, simple root);
    c0 = int_D0^{P*} alpha. Endpoint integral to a
    Weierstrass point is UNOBSERVED in Sage here: probe
    first (--probe), production only after probe RESULT.

Selection: kernel of the D0 log row (1x4) has expected
dim 3 (reported as-is, never assumed = Selmer kerDim=1;
different objects). Combos over F13 with alpha_0 = 1
(normalisation) are enumerated; the named row maximises
the number of unknown disks with c0 unit, tie-break
smallest combo coeffs -- deterministic, no per-disk row.
gate_status PASS only if alpha_0 unit AND all 13 unknown
c0 unit AND guard-stable AND ortho; otherwise the export
is still written as evidence with failing disks named,
exit 1, routing = subdisk mod 13^2 refinement / precision
diagnosis by the parent, never forced here.

Guard: whole computation rerun at guard_prec > prec;
named row matched by alpha_full + every c0 congruent
mod 13^prec under the same selection; drift = STOP,
stable=0, never rename a different row into the named row.
Scaling: D0_log_scaling_exponent s = max(0,-mv) >= 0,
exported_row = 13^s * true_row, mv exported for audit.
Refuses to overwrite --out. RESULT line last on every
exit path; missing RESULT = failure regardless of exit.

Dispatch: probe cap300 first, then production prec10/
guard15 frozen, inner cap900, kind=sage, --ref R1.H2.
Acceptance: RESULT + JSON sha256 + validator recomputing
gate from exported integers + mutation; missing RESULT
= failure. No Lean/git/heavy CAS run by the author.

Usage (CAS slot is the parent's):
  python3 drafts/smallt_t3_coleman.py --self-test  # light
  ~/miniforge3/envs/sage/bin/python \\
      drafts/smallt_t3_coleman.py --probe
  ~/miniforge3/envs/sage/bin/python \\
      drafts/smallt_t3_coleman.py --prec 10 --guard-prec 15 \\
      --internal-guard 8 \\
      --out drafts/coleman_t3_p13_logD0_export.json
"""
import argparse
import itertools
import json
import os
import sys
import time

T, P, G = 3, 13, 2
KERDIM, THR = 1, 0
PROVENANCE = ("unconditional (bnfcertify=1); kerDim=1 thr=0 "
              "slack=-1 FAIL_ker_above_threshold expected; "
              "cond1=1; no cond2/halving at t3; rank=1 via "
              "labelled B3; Stage-1 not true-Ann")
DEFAULT_OUT = "drafts/coleman_t3_p13_logD0_export.json"
F_COEFFS = [256, 256, 64, 16, 4, 1]  # F(u), low->high


def poly_eval(coeffs, x):
    out = 0
    for c in reversed(coeffs):
        out = out * x + c
    return out


def disks(p=P):
    """Full affine #C3(F13) table by enumeration (15 disks)."""
    out = []
    for u in range(p):
        fu = poly_eval(F_COEFFS, u) % p
        for v in range(p):
            if v * v % p == fu:
                out.append({"u_mod_p": u, "v_mod_p": v,
                            "ramified": v == 0,
                            "known": u == 0 and v in (3, 10)})
    return out


def disk_key(d):
    return f"u{d['u_mod_p']}_v{d['v_mod_p']}"


def unknown_disks():
    return [d for d in disks() if not d["known"]]


def hensel_sqrt(a, v0, k, p=P):
    """sqrt(a) mod p^k, sign v0 mod p; requires v0^2=a mod p, v0!=0."""
    mod = p ** k
    v = v0 % p
    for _ in range(k + 2):
        v = (v - (v * v - a) * pow(2 * v % mod, -1, mod)) % mod
    assert (v * v - a) % mod == 0 and v % p == v0 % p
    return v


def hensel_root_r(k, p=P):
    """Root r of F mod p^k, r=2 mod 13 (simple root)."""
    mod = p ** k
    deriv = [i * c for i, c in enumerate(F_COEFFS)][1:]
    r = 2
    for _ in range(k + 2):
        r = (r - poly_eval(F_COEFFS, r)
             * pow(poly_eval(deriv, r) % mod, -1, mod)) % mod
    assert poly_eval(F_COEFFS, r) % mod == 0 and r % p == 2
    return r


def scaling_exponent(mv):
    return max(0, -int(mv))


# ------------------------------------------------------------ selection
def select_named_row(kernel_full, c0_by_key, prec):
    """Best F13 combo with alpha_0=1; maximise c0-unit disks.

    kernel_full: basis rows length 4 (ints mod 13^prec).
    c0_by_key: {disk_key: [c0 per basis row]} ints mod 13^prec.
    Returns dict or None if alpha_0 functional vanishes on the
    kernel mod 13 (then no combo has c1 unit on known disks).
    """
    keys = [disk_key(d) for d in unknown_disks()]
    d = len(kernel_full)
    best = None
    for combo in itertools.product(range(P), repeat=d):
        alpha = [sum(combo[i] * kernel_full[i][j]
                     for i in range(d)) for j in range(2 * G)]
        if alpha[0] % P != 1:
            continue
        c0 = {k: sum(combo[i] * c0_by_key[k][i]
                     for i in range(d)) for k in keys}
        failing = [k for k in keys if c0[k] % P == 0]
        score = (len(keys) - len(failing),)
        cand = {"combo_coeffs": list(combo),
                "alpha_full": alpha, "alpha_hol": alpha[:G],
                "c0": c0, "failing_disks": failing,
                "c0_unit_disks": len(keys) - len(failing)}
        if best is None or score > best[0] or (
                score == best[0]
                and cand["combo_coeffs"] < best[1]["combo_coeffs"]):
            best = (score, cand)
    return None if best is None else best[1]


def match_guard(kernel_guard, c0_guard, named, prec, guard_prec):
    """Guard combo congruent to named row mod 13^prec, or None.

    Same selection rule at guard precision; congruence on
    alpha_full and every c0. A different maximiser at guard
    precision is drift = STOP, never a rename.
    """
    sel = select_named_row(kernel_guard, c0_guard, guard_prec)
    if sel is None:
        return None
    mod = P ** prec
    if any((sel["alpha_full"][j] - named["alpha_full"][j]) % mod
           for j in range(2 * G)):
        return None
    if any((sel["c0"][k] - named["c0"][k]) % mod
           for k in named["c0"]):
        return None
    return sel


# ------------------------------------------------------------ export
def build_export(prec, guard_prec, internal_guard, sage_version,
                 primary, guard):
    kernel = primary["kernel_full_mod"]
    hol = [r[:G] for r in kernel]
    c0s = primary["c0_mod"]
    mod = P ** prec
    ortho = all(sum(r[j] * primary["log_row_mod"][j]
                    for j in range(2 * G)) % mod == 0
                for r in kernel)
    sel = select_named_row(kernel, c0s, prec)
    if sel is None:
        named, stable = None, False
        status = ("NOT_CERTIFIED_ALPHA0_FUNCTIONAL_ZERO: alpha_0 "
                  "= 0 on D0 kernel mod 13; known-disk c1 never "
                  "unit; stop and diagnose rank/generator")
    else:
        gsel = match_guard(guard["kernel_full_mod"],
                           guard["c0_mod"], sel, prec, guard_prec)
        stable = gsel is not None
        named = {
            "alpha_hol": [c % mod for c in sel["alpha_hol"]],
            "alpha_full": [c % mod for c in sel["alpha_full"]],
            "alpha_hol_guard": ([c % (P ** guard_prec)
                                 for c in gsel["alpha_hol"]]
                                if stable else None),
            "c0": {k: v % mod for k, v in sel["c0"].items()},
            "c0_guard": ({k: v % (P ** guard_prec)
                          for k, v in gsel["c0"].items()}
                         if stable else None),
            "c1_known_disks_mod13": (sel["alpha_hol"][0]
                                     * pow(32, -1, P)) % P,
            "failing_disks": sel["failing_disks"],
            "mode": "mod", "K": prec,
            "combo_coeffs": sel["combo_coeffs"],
            "normalisation": "alpha_0 = 1 mod 13",
        }
        if not stable:
            status = ("UNCERTIFIED_GUARD_DRIFT: guard selection "
                      "not congruent mod 13^prec; STOP")
        elif sel["failing_disks"]:
            status = ("PARTIAL_C0_FAIL: alpha0 unit, c0 = 0 "
                      "mod 13 on " + ",".join(sel["failing_disks"])
                      + "; subdisk refinement queue, not a pass")
        else:
            status = "PASS_ALPHA0_UNIT_C0_UNIT_ALL_DISKS"
    return {
        "schema": "coleman_d0/v2",
        "t": T, "p": P, "genus": G,
        "branch": "small-t", "slice": "all y>=2, no mod restriction",
        "model": "v^2=F(u)=u^5+4u^4+16u^3+64u^2+256u+256, "
                 "u=4y, v=16(2x+1)",
        "basis": "omega_i=u^i du/(2v), i=0..3 full, "
                 "holomorphic first 2",
        "basis_factor": [[1, 1]] * (2 * G),
        "basis_factor_note": "Sage odd-degree basis x^i dx/(2y) "
                             "shape; verify at probe",
        "known_points_uv": [[0, 16], [0, -16], "inf"],
        "disks": disks(),
        "gate_disks": [disk_key(d) for d in disks()],
        "gate_disks_reason": "no slice restriction; all 15 affine "
                             "disks gated, unknown 13 also "
                             "MW-sieve-excluded (orbit=known pair)",
        "c0_centres": "unramified: (u0, Hensel sqrt(F(u0)) sign v0); "
                      "ramified u2_v0: (r,0), r Hensel root F, "
                      "r=2 mod 13; basepoint D0=(0,16)",
        "prec": prec, "guard_prec": guard_prec,
        "internal_guard": internal_guard,
        "sage_version": sage_version,
        "selmer": {"kerDim": KERDIM, "threshold": THR,
                   "provenance": PROVENANCE,
                   "log_pointer": "drafts/t3_selmer_fast_v3.json",
                   "certify_log_pointer":
                       "drafts/pari_20261219_t3_certify_toy2.log"},
        "D0_log_row_mod": primary["log_row_mod"],
        "D0_log_scaling_exponent":
            scaling_exponent(primary["min_valuation"]),
        "D0_log_min_valuation": int(primary["min_valuation"]),
        "kernel_basis_full_mod": kernel,
        "kernel_basis_hol_mod": hol,
        "kernel_basis_c0_mod": c0s,
        "kernel_dim": len(kernel),
        "alpha0_mod13_per_basis_row": [r[0] % P for r in hol],
        "gate": "alpha0-unit+c0-unit-all-disks",
        "ortho_mod_ok": ortho,
        "named_gate_row": named,
        "gate_status": status,
        "guard_stable": stable,
        "membership": "Stage-1 D0-only until rank=1 (B3) + "
                      "MW-sieve promotion; gate pass is "
                      "necessary-not-sufficient",
    }


def export_ok(exp):
    return (exp["named_gate_row"] is not None
            and exp["guard_stable"] and exp["ortho_mod_ok"]
            and exp["gate_status"].startswith("PASS_"))


# ------------------------------------------------------------ Sage part
def padic_to_int_mod(a, prec):
    if a.valuation() < 0:
        raise ValueError("negative-valuation entry reached "
                         "export; scaling bug, do not ship nulls")
    try:
        return int(a.lift()) % (P ** prec)
    except Exception:
        return int(a) % (P ** prec)


def compute_at_prec(H, Qp, prec, internal_guard, probe_only=False):
    prec_int = prec + internal_guard
    K = Qp(P, prec_int)
    HK = H.change_ring(K)
    d0 = HK(K(0), K(16))
    conj = HK(K(0), K(-16))
    # Disk centres in Q13.
    centres = {}
    for d in unknown_disks():
        if d["ramified"]:
            centres[disk_key(d)] = HK(K(hensel_root_r(prec_int)), K(0))
        else:
            u0 = d["u_mod_p"]
            v = hensel_sqrt(poly_eval(F_COEFFS, u0),
                            d["v_mod_p"], prec_int)
            centres[disk_key(d)] = HK(K(u0), K(v))
    integrals = {}
    for key, pt in centres.items():
        raw = list(HK.coleman_integrals_on_basis(d0, pt))
        assert len(raw) == 2 * G, f"basis length {len(raw)} != 4"
        integrals[key] = raw[:G]  # c0 uses holomorphic part only
    if probe_only:
        return {"basis_len": 2 * G,
                "c0_integral_valuations":
                    {k: [int(a.valuation()) for a in v]
                     for k, v in integrals.items()},
                "centres": sorted(centres)}
    # D0 log row: int_conj^d0 = 2 * int_inf^d0 (involution).
    raw = list(HK.coleman_integrals_on_basis(conj, d0))
    assert len(raw) == 2 * G
    row = [a / 2 for a in raw]
    vals = [a.valuation() for a in row]
    if all(v >= prec_int - 1 for v in vals):
        raise ValueError("D0 log row is 0 to precision; "
                         "generator/model input wrong")
    mv = int(min(vals))
    s = scaling_exponent(mv)
    log_row = [a * K(P) ** int(s) for a in row]
    from sage.all import Matrix
    M = Matrix(K, 1, 2 * G, log_row)
    kernel, c0s = [], {k: [] for k in centres}
    for vec in M.right_kernel().basis():
        mvr = int(min(a.valuation() for a in vec))
        vec = [a / K(P) ** int(mvr) for a in vec]
        reps = [padic_to_int_mod(a, prec) for a in vec]
        kernel.append(reps)
        for key, integ in integrals.items():
            c0 = sum(K(reps[j]) * integ[j] for j in range(G))
            c0s[key].append(padic_to_int_mod(c0, prec))
    return {"log_row_mod": [padic_to_int_mod(a, prec)
                            for a in log_row],
            "min_valuation": mv,
            "kernel_full_mod": kernel, "c0_mod": c0s}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--prec", type=int, default=10)
    ap.add_argument("--guard-prec", type=int, default=15)
    ap.add_argument("--internal-guard", type=int, default=8)
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--probe", action="store_true",
                    help="disk-centre endpoint integrals only, "
                         "no export; run before production")
    args = ap.parse_args(argv)
    t0 = time.time()
    if args.self_test:
        return self_test()
    if not (args.guard_prec > args.prec >= 6) \
            or args.internal_guard < 0:
        print("need guard_prec > prec >= 6 (pipeline pin), "
              "internal_guard >= 0")
        print("RESULT exit=2 bad_prec=1")
        return 2
    if not args.probe and os.path.exists(args.out):
        print(f"refusing to overwrite {args.out}")
        print("RESULT exit=2 out_exists=1")
        return 2
    try:
        from sage.all import HyperellipticCurve, PolynomialRing, QQ, Qp
        from sage.version import version as sage_version
    except Exception as e:
        print(f"Sage missing: {type(e).__name__}: {e} "
              "(sage-env python on PATH?)")
        print("RESULT exit=2 sage=missing")
        return 2
    print("sage_version:", sage_version)
    R = PolynomialRing(QQ, "u")
    u = R.gen()
    f = sum(QQ(c) * u ** i for i, c in enumerate(F_COEFFS))
    H = HyperellipticCurve(f)
    assert H.genus() == G and f.is_monic()
    try:
        if args.probe:
            pr = compute_at_prec(H, Qp, 4, args.internal_guard,
                                 probe_only=True)
            print(pr)
            print(f"RESULT exit=0 t=3 p=13 probe=1 "
                  f"basis_len={pr['basis_len']} "
                  f"centres={len(pr['centres'])} "
                  f"elapsed={time.time() - t0:.2f}")
            return 0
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
        print("RESULT exit=1 gate=coleman")
        return 1
    exp = build_export(args.prec, args.guard_prec,
                       args.internal_guard, str(sage_version),
                       primary, guard)
    with open(args.out, "w") as fh:
        json.dump(exp, fh, indent=2)
    print("wrote", args.out)
    ok = export_ok(exp)
    named = exp["named_gate_row"]
    print(f"RESULT exit={0 if ok else 1} schema=coleman_d0/v2 "
          f"t=3 p=13 gate=alpha0-unit+c0-unit-all-disks "
          f"kernel_dim={exp['kernel_dim']} "
          f"c0_unit_disks={(13 - len(named['failing_disks'])) if named else -1}/13 "
          f"prec={args.prec} guard_prec={args.guard_prec} "
          f"stable={int(exp['guard_stable'])} "
          f"ortho={int(exp['ortho_mod_ok'])} "
          f"status={exp['gate_status'].split(':')[0]} "
          f"elapsed={time.time() - t0:.2f}")
    return 0 if ok else 1


# ------------------------------------------------------------ self-test
def _has_forbidden_key(obj):
    if isinstance(obj, dict):
        return any("j0" in str(k).lower()
                   or _has_forbidden_key(v) for k, v in obj.items())
    if isinstance(obj, list):
        return any(_has_forbidden_key(v) for v in obj)
    return False


def self_test():
    # Disk table: 15 affine + inf = 16; known pair; one ramified.
    ds = disks()
    assert len(ds) == 15, ds
    assert [(d["u_mod_p"], d["v_mod_p"]) for d in ds
            if d["known"]] == [(0, 3), (0, 10)]
    assert [(d["u_mod_p"], d["v_mod_p"]) for d in ds
            if d["ramified"]] == [(2, 0)]
    assert len(unknown_disks()) == 13
    # Model: known points on curve; F(4y) identity vs desk.
    assert poly_eval(F_COEFFS, 0) == 16 ** 2
    for y in range(-3, 6):
        desk = 1 + sum(y ** i for i in range(1, 6))  # R_6(y)
        assert poly_eval(F_COEFFS, 4 * y) == 256 * (4 * desk - 3)
    # Hensel centres: sqrt signs and ramified root.
    for d in unknown_disks():
        if d["ramified"]:
            r = hensel_root_r(6)
            assert poly_eval(F_COEFFS, r) % P ** 6 == 0
        else:
            v = hensel_sqrt(poly_eval(F_COEFFS, d["u_mod_p"]),
                            d["v_mod_p"], 6)
            assert v % P == d["v_mod_p"]
            assert (v * v - poly_eval(F_COEFFS, d["u_mod_p"])) \
                % P ** 6 == 0
    assert [scaling_exponent(mv) for mv in (-2, 0, 3)] == [2, 0, 0]
    # Selection: kernel e0,e1,e2 (full len 4); c0 all unit only
    # for combo with coeff e1 present; alpha0=1 forces e0 coeff 1.
    keys = [disk_key(d) for d in unknown_disks()]
    kernel = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0]]
    c0 = {k: [0, 1, 0] for k in keys}
    sel = select_named_row(kernel, c0, 2)
    assert sel["alpha_hol"][0] % P == 1
    assert sel["failing_disks"] == []
    assert sel["combo_coeffs"][0] == 1
    assert sel["combo_coeffs"][1] != 0
    # alpha0 functional zero -> None; c0 identically zero -> all fail.
    assert select_named_row([[0, 1, 0, 0]], {k: [1] for k in keys},
                            2) is None
    sel0 = select_named_row(kernel, {k: [0, 0, 0] for k in keys}, 2)
    assert len(sel0["failing_disks"]) == 13
    # Synthetic export: log row e3, kernel e0,e1,e2, mv=-1 -> s=1.
    prec = 2
    primary = {"log_row_mod": [0, 0, 0, 1], "min_valuation": -1,
               "kernel_full_mod": kernel, "c0_mod": c0}
    guard = {"kernel_full_mod": kernel, "c0_mod": c0}
    exp = build_export(prec, 3, 8, "synthetic-fixture",
                       primary, guard)
    assert exp["schema"] == "coleman_d0/v2"
    assert exp["D0_log_scaling_exponent"] == 1
    assert exp["kernel_basis_hol_mod"] == \
        [r[:G] for r in exp["kernel_basis_full_mod"]]
    assert exp["ortho_mod_ok"] and exp["guard_stable"]
    assert export_ok(exp) and not _has_forbidden_key(exp)
    assert exp["named_gate_row"]["c1_known_disks_mod13"] == \
        pow(32, -1, P)
    # Guard drift: c0 shifted by 13^(prec-1) (same mod 13, so
    # same selection; not congruent mod 13^prec) -> not stable.
    guard_bad = {"kernel_full_mod": kernel,
                 "c0_mod": {k: [0, 1 + P ** (prec - 1), 0]
                            for k in keys}}
    expd = build_export(prec, 3, 8, "synthetic-fixture",
                        primary, guard_bad)
    assert not expd["guard_stable"] and not export_ok(expd)
    # Partial c0 failure is evidence, never PASS.
    expp = build_export(prec, 3, 8, "synthetic-fixture",
                        {"log_row_mod": [0, 0, 0, 1],
                         "min_valuation": 0,
                         "kernel_full_mod": kernel,
                         "c0_mod": {k: [0, 0, 0] for k in keys}},
                        {"kernel_full_mod": kernel,
                         "c0_mod": {k: [0, 0, 0] for k in keys}})
    assert expp["gate_status"].startswith("PARTIAL_C0_FAIL")
    assert not export_ok(expp)
    print("self-test: disks (15 affine, known pair, ramified "
          "(2,0)), model identity F(4y)=256(4R6(y)-3), Hensel "
          "centres, scaling, alpha0=1 selection maximising "
          "c0-unit disks, functional-zero rejection, guard "
          "match/drift, partial-c0 not PASS, v2 shape OK")
    print("RESULT exit=0 self_test=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
# Friction: t3 gate is 14 functionals (alpha0 + 13 c0) on a
# 1-dim true annihilator direction, so c0 failure on some disk
# is a live outcome, not a bug; selection maximises and names
# failing disks instead of forcing PASS. Ramified endpoint
# integral + Sage basis_factor=1 are unobserved: probe RESULT
# gates production. Measure by probe + production slot.log
# RESULT/JSON/validator, 0 new t3 Coleman sheets.
