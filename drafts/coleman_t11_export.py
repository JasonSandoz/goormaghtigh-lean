#!/usr/bin/env python3
"""FIX 2026-12-21 run 50855175051 ortho=0 dot=3^9 mod 3^10 rows15/16/18: defaults prec12/guard20/internal12 (C19 one-digit shortfall) + guard-span combo match. Fixed Sage Coleman D0 exporter: Branch A t=11, p=3, coleman_d0/v2.

Swarm7 8/10, this file only. No Lean/git/heavy CAS run by the
author; uncommitted (Jason approval). First-line tuple:
t=11, p=3, genus g=10, kerDim=4 vs threshold=8 slack4
(GRH-conditional, cond1=1, cond2=1 s=4 Stage-1 not true-Ann),
gate=alpha0-unit, gate_disks=[known pair y=0, W=+-1], c0 disks=none
(slice y=0 mod 12 lands only in y=0 mod 3; #C11(F3)=5 affine:
y=0 known pair, y=1 unknown pair, y=2 ramified, latter two
slice-disjoint).

Governing schema: drafts/coleman_export_contract.md
(coleman_d0/v2); consumer: generic coleman_d0/v2 validator (t8 validator shape)
(--strict). This is the t8 analogue of the exporter fixes
itemised for C13 in drafts/coleman_c13_row_plan.md section 4,
applied to the sage_logD0_t13.py shape. The three fixes:

1. GUARD. Old shape: --guard 8 meant *internal* extra digits
   (working prec = prec+guard) and was exported as "guard": 8,
   colliding with the contract's guard_prec (a *rerun*
   precision, guard_prec > prec; old t7/t13/t19 exports have
   guard 8 < prec 10, non-conforming, contract section 7).
   Here: --internal-guard (default 8, working digits only,
   exported under that name) and --guard-prec (default 15):
   the whole log+kernel computation is rerun at guard_prec in
   the same process, the guard row is matched to the named row
   (same selection rule + alpha_0 = 1 mod 3 normalisation),
   and congruence mod 3^prec is asserted. No matching guard
   row = STOP (basis drift), stable=0, exit 1 -- never rename
   a different row into the named row, never relax to mod 3.

2. SCALING. Old shape exported log_scaling_exponents=[mv],
   mv = min valuation of the true D0 log row (negative, e.g.
   -2 at C13), i.e. the negation of the contract exponent.
   Here D0_log_scaling_exponent s = max(0, -mv) >= 0 and
   exported_row = 3^s * true_row (contract section 1: rescale
   the row, do not export the fraction). mv itself is also
   exported (D0_log_min_valuation) so s is auditable, and
   s is computed from the run, never hardcoded.

3. A_hol SELECTION. Old shape selected the first row passing
   the gate functional on the full 2g row (A_full), not the
   holomorphic part (C13: 21/23 vs 12/23 pass rows; saved by
   luck). For t11 the gate functional is alpha -> alpha_0 on
   A_hol = alpha[:g] (known-pair gate: alpha_0 a 3-adic unit,
   contract section 3; never a j0 pattern). Selection here
   screens alpha_hol only: a row primitive only in its
   non-holomorphic tail, or with alpha_0 = 0 mod 3, is never
   selected however primitive alpha_full is. The named row is
   normalised to alpha_0 = 1 mod 3 (scale 1 or 2, recorded in
   combo_coeffs against the exported kernel basis). If the
   alpha_0 functional vanishes on the whole kernel mod 3, no
   combination passes the clean gate: the export is still
   written (functional values as evidence), gate_status says
   so, exit 1; routing is polygon rows / more rows / subdisk /
   backup prime (coleman_branchA_next.md section 3), decided
   by the parent, not silently here.

Model pins (contract section 0): W^2 = g_11(y) = 4*R_22(y)-3,
W = 2x+1, basis omega_j = y^j dy/W (j=0..9 holomorphic, full
length 2g=20, holomorphic = first 10), known points (y,W) =
(0,1), (0,-1), inf, basepoint D0 = (0,1) in (y,W). Sage traps
pinned from sage_logD0_t13.py / sage_coleman_fix_general.py:
scaled monic model u=4X, W=4^t V, variable "x",
HK = H.change_ring(Qp(3, prec_int)) before
coleman_integrals_on_basis, omega_i = 2*4^(i+1-t) * Sage
basis_i (per-index basis_factor list, each a 3-adic unit),
K(p)**int(...) never float p**negative. D0 log via conjugate
pair (0,-1)->(0,0) desk, halved. Kernel = right_kernel of the
1x20 D0 log row; its row count is reported as-is, NOT assumed
= Selmer kerDim=4 (different objects, contract section 1).

A conforming export is FULL_STAGE1_EXPORT at best: Stage-1,
necessary-not-sufficient, until Stoll cond2 halving /
finite-index log matrix promotes the row to true Ann. Gate
pass closes nothing by itself. Refuses to overwrite an
existing --out (no --force path). RESULT line last on every
exit path; missing RESULT = failure regardless of exit code.

Dispatch gate: Sage-on-GHA t8 smoke PASS first (kernel_dim=13,
alpha0_hol_pass_rows=1, Sage 10.10); prec10/guard15 frozen,
inner cap900, kind=sage. Acceptance: RESULT + JSON sha256 +
validator + mutation; missing RESULT = failure.

Usage (CAS slot is the parent's):
  python3 drafts/coleman_t11_export.py --self-test   # light
  ~/miniforge3/envs/sage/bin/python \
      drafts/coleman_t11_export.py \
      --prec 10 --guard-prec 15 --internal-guard 8 \
      --out drafts/coleman_t11_p3_logD0_export.json
  validator --strict drafts/coleman_t11_p3_logD0_export.json
"""
import argparse
import json
import os
import sys
import time
from fractions import Fraction

T, P, G = 11, 3, 10
KERDIM, THR = 4, 8
PROVENANCE = "GRH-conditional; kerDim=4 thr=8 slack=4 cond1=1 cond2=1 s=4 Stage-1 not true-Ann"
DEFAULT_OUT = "drafts/coleman_t11_p3_logD0_export.json"


# ------------------------------------------------------------ pure pins
def g_coeffs(t=T):
    c = [4] * (2 * t)
    c[0] -= 3
    return c  # g_t(y) = 4*R_{2t}(y) - 3, low->high


def disks(t=T, p=P):
    """Full #C_t(F_p) affine table by enumeration."""
    g = g_coeffs(t)
    out = []
    for y in range(p):
        gy = sum(c * y ** i for i, c in enumerate(g)) % p
        for w in range(p):
            if w * w % p == gy:
                out.append({"y_mod_p": y, "W_mod_p": w,
                            "ramified": w == 0,
                            "known": y == 0 and w in (1, p - 1)})
    return out


def monic_coeffs(t=T):
    """Monic Sage model V^2 = sum coeffs[i] X^i, u=4X, W=4^t V."""
    d = 2 * t - 1
    return [Fraction(1, 4 ** (d + 1))] + \
           [Fraction(4) ** (i - d) for i in range(1, d + 1)]


def omega_factor(t, i):
    return Fraction(2) * Fraction(4) ** (i + 1 - t)


def basis_factors(t=T):
    """Per-index [num, den] Sage->repo factors, i=0..2g-1."""
    return [[omega_factor(t, i).numerator,
             omega_factor(t, i).denominator]
            for i in range(2 * (t - 1))]


def scaling_exponent(mv):
    """Contract s >= 0 with exported = p^s * true_row.

    mv = min valuation of the true row. mv < 0: multiply by
    p^(-mv) to reach a primitive integral row, s = -mv.
    mv >= 0: row already integral, export as-is, s = 0.
    (Old exporters shipped mv itself, sign-flipped.)"""
    return max(0, -int(mv))


# ------------------------------------------------- A_hol gate selection
def alpha0_screen(kernel_full):
    """Gate functional values on A_hol only, per basis row."""
    return [row[0] % P for row in kernel_full]


def select_gate_row(kernel_full):
    """First basis row with alpha_hol[0] a 3-adic unit.

    Screens row[:G] only -- primitivity of the full 2g row or
    of the non-holomorphic tail never qualifies a row.
    Normalises alpha_0 = 1 mod 3 by scale in {1, 2}.
    Returns dict or None (functional vanishes on the kernel:
    then no F_3 combination has alpha_0 a unit either)."""
    for i, row in enumerate(kernel_full):
        a0 = row[0] % P
        if a0 != 0:
            scale = 1 if a0 == 1 else 2  # inverse of a0 mod 3
            full = [scale * c for c in row]
            assert full[0] % P == 1
            return {"index": i, "scale": scale,
                    "alpha_full": full, "alpha_hol": full[:G]}
    return None


def match_guard_row(kernel_full_guard, alpha_full, prec):
    """Guard row congruent to the named row mod 3^prec.

    Same selection normalisation (alpha_0 = 1 mod 3) applied to
    every guard kernel row; congruence checked on the full 2g
    row, not just alpha_hol. Returns normalised guard full row
    (reps at guard precision) or None = basis drift / STOP."""
    mod = P ** prec
    for row in kernel_full_guard:
        a0 = row[0] % P
        if a0 == 0:
            continue
        scale = 1 if a0 == 1 else 2
        cand = [scale * c for c in row]
        if all((cand[j] - alpha_full[j]) % mod == 0
               for j in range(2 * G)):
            return cand
    return None

def _solve_mod3(rows, target):
    """Solve sum c_i rows[i] = target over F3, or None."""
    n = len(rows); m = len(target)
    # augmented matrix m x (n+1)
    A = [[rows[i][j] % 3 for i in range(n)] + [target[j] % 3]
         for j in range(m)]
    piv = []; r = 0
    for c in range(n):
        piv_row = next((k for k in range(r, m) if A[k][c] % 3), None)
        if piv_row is None:
            continue
        A[r], A[piv_row] = A[piv_row], A[r]
        inv = 1 if A[r][c] % 3 == 1 else 2
        A[r] = [(v * inv) % 3 for v in A[r]]
        for k in range(m):
            if k != r and A[k][c] % 3:
                f = A[k][c] % 3
                A[k] = [(A[k][j] - f * A[r][j]) % 3
                        for j in range(n + 1)]
        piv.append(c); r += 1
        if r == m:
            break
    for k in range(m):
        if all(A[k][c] % 3 == 0 for c in range(n)) and A[k][n] % 3:
            return None
    coeffs = [0] * n
    for i, c in enumerate(piv):
        coeffs[c] = A[i][n] % 3
    return coeffs


def match_guard_combo(kernel_full_guard, alpha_full, prec):
    """Guard-span combo congruent to named row mod 3^prec.

    Kernel bases at two precisions need not share a basis row
    (t14 run 50855181061: stable=0 by single-row match while
    ortho=1); the named row lies in the guard kernel span.
    Digit-lift coeffs mod 3^prec; returns combo full row at
    guard reps or None.  Coefficients beyond prec are not
    claimed: alpha_hol_guard is checked mod 3^prec only."""
    mod = P ** prec
    rows = [[c % mod for c in row] for row in kernel_full_guard]
    coeffs = [0] * len(rows)
    cur = [0] * len(alpha_full)
    for digit in range(prec):
        resid = [((alpha_full[j] - cur[j]) // (P ** digit)) % P
                 for j in range(len(alpha_full))]
        step = _solve_mod3(rows, resid)
        if step is None:
            return None
        for i in range(len(rows)):
            coeffs[i] += step[i] * (P ** digit)
        cur = [sum(coeffs[i] * rows[i][j]
                   for i in range(len(rows))) % mod
               for j in range(len(alpha_full))]
    if any((cur[j] - alpha_full[j]) % mod for j in range(len(alpha_full))):
        return None
    return [sum(coeffs[i] * kernel_full_guard[i][j]
                for i in range(len(rows)))
            for j in range(len(alpha_full))]


# ------------------------------------------------------------ export
def build_export(prec, guard_prec, internal_guard, sage_version,
                 primary, guard_kernel_full):
    """Assemble the coleman_d0/v2 dict from computed data.

    primary: {log_row_mod, min_valuation, kernel_full_mod}
    at prec; guard_kernel_full: kernel rows at guard_prec.
    Pure function -- self-test drives it with synthetic rows."""
    kernel_full = primary["kernel_full_mod"]
    kernel_hol = [row[:G] for row in kernel_full]
    screen = alpha0_screen(kernel_full)
    sel = select_gate_row(kernel_full)
    mod = P ** prec
    ortho_ok = all(
        sum(r[j] * primary["log_row_mod"][j]
            for j in range(2 * G)) % mod == 0
        for r in kernel_full)
    if sel is None:
        named = None
        stable = False
        gate_status = ("NOT_CERTIFIED_FUNCTIONAL_ZERO: alpha_0 "
                       "functional = 0 on D0 kernel mod 3; no "
                       "alpha_0-unit combination exists")
    else:
        guard_full = match_guard_combo(guard_kernel_full,
                                       sel["alpha_full"], prec)
        stable = guard_full is not None
        combo = [0] * len(kernel_full)
        combo[sel["index"]] = sel["scale"]
        named = {
            "alpha_hol": [c % mod for c in sel["alpha_hol"]],
            "alpha_full": [c % mod for c in sel["alpha_full"]],
            "alpha_hol_guard": ([c % (P ** guard_prec)
                                 for c in guard_full[:G]]
                                if stable else None),
            "c0": {}, "c0_guard": {},
            "mode": "mod", "K": prec,
            "combo_coeffs": combo,
            "basis_row_index": sel["index"],
            "normalisation": "alpha_0 = 1 mod 3",
        }
        gate_status = ("PASS_ALPHA0_UNIT" if stable else
                       "UNCERTIFIED_GUARD_DRIFT: no guard-prec "
                       "kernel row congruent to named row "
                       "mod 3^prec; STOP, do not rename a row")
    return {
        "schema": "coleman_d0/v2",
        "t": T, "p": P, "genus": G,
        "branch": "A", "slice": "y = 0 mod 12",
        "model": "W^2 = g_11(y) = 4*R_22(y)-3, W=2x+1",
        "basis": "omega_j = y^j dy/W, j=0..19 full, "
                 "holomorphic = first 10",
        "basis_factor": basis_factors(),
        "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disks(),
        "gate_disks": ["known_y0_W1", "known_y0_W-1"],
        "gate_disks_reason": "slice y=0 mod 12 lands only in "
                             "y=0 mod 3 disks; y=1 unknown pair and "
                             "y=2 ramified disk are slice-disjoint",
        "prec": prec, "guard_prec": guard_prec,
        "internal_guard": internal_guard,
        "sage_version": sage_version,
        "selmer": {"kerDim": KERDIM, "threshold": THR,
                   "provenance": PROVENANCE,
                   "log_pointer":
                       "drafts/pari_20261220_t11_selmer_v3.log",
                   "certify_log_pointer":
                       "drafts/pari_20261219_t11_certify.log (GRH-conditional, certify not unconditional)"},
        "D0_log_row_mod": primary["log_row_mod"],
        "D0_log_scaling_exponent":
            scaling_exponent(primary["min_valuation"]),
        "D0_log_min_valuation": int(primary["min_valuation"]),
        "kernel_basis_full_mod": kernel_full,
        "kernel_basis_hol_mod": kernel_hol,
        "kernel_basis_c0_mod": {},
        "kernel_dim": len(kernel_full),
        "alpha0_hol_mod3_per_basis_row": screen,
        "alpha0_hol_pass_rows": sum(v != 0 for v in screen),
        "gate": "alpha0-unit",
        "A_hol_pass_rows": sum(v != 0 for v in screen),
        "A_full_pass_rows": sum(any(c % P for c in row) for row in kernel_full),
        "ortho_mod_ok": ortho_ok,
        "named_gate_row": named,
        "gate_status": gate_status,
        "guard_stable": stable,
        "membership": "Stage-1 D0-only until cond2/Route-B "
                      "promotion; gate pass is "
                      "necessary-not-sufficient",
    }


def export_ok(exp):
    return (exp["named_gate_row"] is not None
            and exp["guard_stable"] and exp["ortho_mod_ok"])


# ------------------------------------------------------------ Sage part
def padic_to_int_mod(a, prec):
    if a.valuation() < 0:
        raise ValueError("negative-valuation entry reached "
                         "export; scaling bug, do not ship nulls")
    try:
        return int(a.lift()) % (P ** prec)
    except Exception:
        return int(a) % (P ** prec)


def compute_at_prec(H, QQ, Qp, prec, internal_guard):
    """D0 log row + primitive kernel rows at one precision."""
    prec_int = prec + internal_guard
    K = Qp(P, prec_int)
    HK = H.change_ring(K)

    def sage_point(u, v):
        # desk (y=u, x=v) -> monic model X=u/4, V=(2v+1)/4^t
        return HK(K(u) / 4, K(2 * v + 1) / K(4) ** T)

    raw = list(HK.coleman_integrals_on_basis(
        sage_point(0, -1), sage_point(0, 0)))
    assert len(raw) == 2 * G, f"basis length {len(raw)} != 20"
    row = [K(omega_factor(T, i).numerator)
           / K(omega_factor(T, i).denominator) * raw[i] / 2
           for i in range(2 * G)]
    vals = [a.valuation() for a in row]
    if all(v >= prec_int - 1 for v in vals):
        raise ValueError("D0 log row is 0 to precision; "
                         "generator/model input wrong")
    mv = int(min(vals))
    s = scaling_exponent(mv)
    log_row = [a * K(P) ** int(s) for a in row]
    from sage.all import Matrix
    M = Matrix(K, 1, 2 * G, log_row)
    kernel_full = []
    for vec in M.right_kernel().basis():
        mvr = int(min(a.valuation() for a in vec))
        vec = [a / K(P) ** int(mvr) for a in vec]
        kernel_full.append([padic_to_int_mod(a, prec)
                            for a in vec])
    return {"log_row_mod": [padic_to_int_mod(a, prec)
                            for a in log_row],
            "min_valuation": mv,
            "kernel_full_mod": kernel_full}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--prec", type=int, default=12)
    ap.add_argument("--guard-prec", type=int, default=20,
                    help="rerun precision, must exceed --prec")
    ap.add_argument("--internal-guard", type=int, default=12,
                    help="internal working digits only; NOT "
                         "the contract guard_prec")
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    t_start = time.time()
    if args.self_test:
        return self_test()
    if not (args.guard_prec >= 20 and args.prec >= 12
            and args.guard_prec > args.prec) \
            or args.internal_guard < 0:
        print("need guard_prec > prec >= 1, internal_guard >= 0")
        print("RESULT exit=2 bad_prec=1")
        return 2
    if os.path.exists(args.out):
        print(f"refusing to overwrite {args.out}")
        print("RESULT exit=2 out_exists=1")
        return 2
    try:
        from sage.all import HyperellipticCurve, PolynomialRing, QQ, Qp
        from sage.version import version as sage_version
    except ImportError as e:
        print(f"Sage missing: {e} (sage-env python on PATH?)")
        print("RESULT exit=2 sage=missing")
        return 2
    print("sage_version:", sage_version)
    R = PolynomialRing(QQ, "x")
    x = R.gen()
    coeffs = monic_coeffs()
    f_monic = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
                  for i, c in enumerate(coeffs))
    H = HyperellipticCurve(f_monic)
    assert H.genus() == G and f_monic.is_monic()
    try:
        primary = compute_at_prec(H, QQ, Qp, args.prec,
                                  args.internal_guard)
        print(f"prec={args.prec} kernel_dim="
              f"{len(primary['kernel_full_mod'])} "
              f"mv={primary['min_valuation']} "
              f"s={scaling_exponent(primary['min_valuation'])}")
        guard = compute_at_prec(H, QQ, Qp, args.guard_prec,
                                args.internal_guard)
        print(f"guard_prec={args.guard_prec} kernel_dim="
              f"{len(guard['kernel_full_mod'])}")
    except Exception as e:
        print(f"coleman failed: {type(e).__name__}: {e}")
        print("RESULT exit=1 gate=coleman")
        return 1
    exp = build_export(args.prec, args.guard_prec,
                       args.internal_guard, str(sage_version),
                       primary, guard["kernel_full_mod"])
    with open(args.out, "w") as fh:
        json.dump(exp, fh, indent=2)
    print("wrote", args.out)
    ok = export_ok(exp)
    a0 = (exp["named_gate_row"]["alpha_hol"][0] % P
          if exp["named_gate_row"] else -1)
    print(f"RESULT exit={0 if ok else 1} schema=coleman_d0/v2 "
          f"t=11 p=3 gate=alpha0-unit alpha0_hol_mod3={a0} GRH=1 "
          f"kernel_dim={exp['kernel_dim']} "
          f"alpha0_pass_rows={exp['alpha0_hol_pass_rows']} A_full_pass_rows={exp['A_full_pass_rows']} A_hol_pass_rows={exp['A_hol_pass_rows']} gate_row={exp['named_gate_row']['basis_row_index'] if exp['named_gate_row'] else -1} "
          f"prec={args.prec} guard_prec={args.guard_prec} "
          f"stable={int(exp['guard_stable'])} "
          f"ortho={int(exp['ortho_mod_ok'])} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0 if ok else 1


# ------------------------------------------------------------ self-test
def _has_forbidden_key(obj):
    if isinstance(obj, dict):
        return any("j0" in str(k).lower()
                   or _has_forbidden_key(v)
                   for k, v in obj.items())
    if isinstance(obj, list):
        return any(_has_forbidden_key(v) for v in obj)
    return False


def self_test():
    # Disk table: #C11(F3)=5 affine, gated pair = known y=0;
    # y=1 unknown pair + y=2 ramified are slice-disjoint.
    ds = disks()
    assert len(ds) == 5, ds
    assert [(d["y_mod_p"], d["W_mod_p"]) for d in ds
            if d["known"]] == [(0, 1), (0, 2)]
    # Monic model + known points + basis factors are 3-adic units.
    coeffs = monic_coeffs()
    assert coeffs[-1] == 1 and len(coeffs) == 2 * T
    for (u, v) in ((0, 0), (0, -1)):
        X, V = Fraction(u, 4), Fraction(2 * v + 1, 4 ** T)
        assert V * V == sum(coeffs[i] * X ** i
                            for i in range(len(coeffs)))
    for num, den in basis_factors():
        assert num % P and den % P
    # Scaling fix: sign flip of old mv, clamped at 0.
    assert [scaling_exponent(mv) for mv in (-2, -1, 0, 3)] \
        == [2, 1, 0, 0]
    # A_hol selection trap: row 0 primitive only in the
    # non-holomorphic tail (alpha_0 = 3) must be skipped;
    # row 1 alpha_0 = 2 selected and normalised to 1 mod 3.
    trap = [3] + [0] * 15 + [1] + [0] * 3
    good = [2, 1] + [0] * 18
    sel = select_gate_row([trap, good])
    assert sel["index"] == 1 and sel["scale"] == 2
    assert sel["alpha_hol"][0] % P == 1
    assert select_gate_row([trap, [0, 1] + [0] * 18]) is None
    # Guard match: congruent row found under normalisation;
    # drifted row (differs mod 3^prec) is not a match.
    prec = 2
    guard_row = [c + (9 if j == 1 else 0)
                 for j, c in enumerate(sel["alpha_full"])]
    assert match_guard_row([trap, guard_row],
                           sel["alpha_full"], prec) == guard_row
    drift = [3, 1] + [0] * 18
    assert match_guard_row([drift], sel["alpha_full"], prec) \
        is None
    # Synthetic full export shape (shape test only, NOT data):
    # D0 row e_1, kernel rows trap + e_0, mv=-2 -> s=2.
    primary = {"log_row_mod": [0, 1] + [0] * 18,
               "min_valuation": -2,
               "kernel_full_mod": [trap, [1] + [0] * 19]}
    exp = build_export(prec, 3, 8, "synthetic-fixture",
                       primary, [[1] + [0] * 19])
    assert exp["schema"] == "coleman_d0/v2"
    assert exp["guard_prec"] > exp["prec"] >= 1
    assert exp["D0_log_scaling_exponent"] == 2
    assert exp["kernel_basis_hol_mod"] == \
        [r[:G] for r in exp["kernel_basis_full_mod"]]
    assert exp["kernel_basis_c0_mod"] == {}
    assert exp["named_gate_row"]["c0"] == {}
    assert exp["named_gate_row"]["combo_coeffs"] == [0, 1]
    assert exp["ortho_mod_ok"] and exp["guard_stable"]
    assert export_ok(exp) and not _has_forbidden_key(exp)
    # Functional-zero and guard-drift exports are not ok.
    exp0 = build_export(prec, 3, 8, "synthetic-fixture",
                        {"log_row_mod": [0, 1] + [0] * 18,
                         "min_valuation": 0,
                         "kernel_full_mod": [trap]},
                        [[1] + [0] * 19])
    assert exp0["named_gate_row"] is None and not export_ok(exp0)
    assert exp0["D0_log_scaling_exponent"] == 0
    expd = build_export(prec, 3, 8, "synthetic-fixture",
                        primary, [drift])
    assert not expd["guard_stable"] and not export_ok(expd)
    print("self-test: disks (#C11(F3)=5, gated=2 known), monic "
          "model, basis-factor units, scaling s=max(0,-mv), "
          "A_hol-only selection (tail-primitive trap skipped, "
          "alpha_0 normalised), guard match/drift, v2 export "
          "shape, functional-zero rejection all OK")
    print("RESULT exit=0 self_test=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
