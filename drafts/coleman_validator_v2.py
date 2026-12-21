#!/usr/bin/env python3
"""General Coleman D0 export validator, schema coleman_d0/v2.

Contract: drafts/coleman_export_contract.md. Parameterised by
(t,p,branch,gate_disks) -- replaces per-curve copies (t8/p3,
t6/p5 validators) for conforming exports. Recomputes, never
trusts exporter booleans: disk table by enumeration, known-pair
c_e Newton gate, ramified/unramified-unknown d_e series from
alpha via Hensel centre, Branch B A(2) mod 3, hol=full[:g],
D0-orthogonality, combo -> row AND every c0, guard stability,
unit basis factor(s), Selmer table, j0-key ban at any depth.

Gate semantics (contract SS3): PASS_* / NOT_CERTIFIED_TIE /
UNCERTIFIED_PRECISION / REJECT_NONPRIMITIVE. One named row must
gate ALL gate_disks simultaneously. Completeness GATE_ONLY vs
FULL_STAGE1_EXPORT; even full is Stage-1, not true-Ann, until
cond2/finite-index promotion. Gate pass closes no curve/leaf.

Disk ids accepted in gate_disks (strings or {id/type,...} dicts):
  known_y0_W1 / known_y0_W-1 / known_pair   alpha0-unit or c_e polygon
  ramified_y<r>                              c0-unit or c0/d_e polygon
  unknown_y<r>_W<w>                          c0-unit or c0/d_e polygon
  branchB_S / S_disk                         A(2) != 0 mod 3 (p=3)
c0 values: named_gate_row.c0 = {disk_id: int rep}; per-basis
kernel_basis_c0_mod = {disk_id: [ints aligned with hol basis]}.

Usage:
  python3 coleman_validator_v2.py --self-test
  python3 coleman_validator_v2.py [--strict] export.json
Exit 0 iff PASS_ALL_DISKS (and, under --strict, FULL_STAGE1).
RESULT line printed last on every path; missing RESULT = failure.
Light exact Python only. No Lean/git/heavy CAS.
"""
import copy
import json
import sys
from fractions import Fraction

# Selmer table, contract SS5: t -> (kerDim, threshold, provenance tag)
SELMER = {
    5: (2, 2, "unconditional"), 6: (3, 3, "unconditional"),
    7: (1, 4, "unconditional"), 8: (3, 5, "unconditional"),
    9: (4, 6, "GRH"), 10: (2, 7, "GRH"), 11: (4, 8, "GRH"),
    12: (7, 9, "GRH"), 13: (2, 10, "GRH"), 14: (6, 11, "GRH"),
    15: (5, 12, "GRH"), 16: (3, 13, "GRH"), 17: (5, 14, "GRH"),
    18: (11, 15, "GRH"), 19: (6, 16, "GRH"),
}
E_MAX = 80
M_CAP = 5000


def g_coeffs(t):
    c = [4] * (2 * t)
    c[0] -= 3
    return c


def poly_eval(c, x):
    out = 0
    for a in reversed(c):
        out = out * x + a
    return out


def vp(n, p):
    if n == 0:
        return None
    if isinstance(n, Fraction):
        return vp(n.numerator, p) - vp(n.denominator, p)
    n, v = abs(n), 0
    while n % p == 0:
        n //= p
        v += 1
    return v


def is_prime(n):
    return isinstance(n, int) and n > 1 and all(
        n % d for d in range(2, int(n ** 0.5) + 1))


def disk_table(t, p):
    g, out = g_coeffs(t), []
    for y in range(p):
        gy = poly_eval(g, y) % p
        for w in range(p):
            if w * w % p == gy:
                out.append({"y_mod_p": y, "W_mod_p": w,
                            "ramified": w == 0,
                            "known": y == 0 and w in (1, p - 1)})
    return out


# ------------------------------------------------------------ Newton
def newton(terms, E, p, label):
    """terms: (e, exact_v|None, lower_bound|None); (e,None,None)=exact 0.
    Unique minimum of v+e*m for all m>=1, tail v>=-vp(e)>=-e/p."""
    exact = [(e, v) for e, v, _ in terms if v is not None]
    if not exact:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                "reason": "no certified finite valuation term"}
    e_star = min(e for e, _ in exact)
    for e, v, lb in terms:
        if e < e_star and not (v is None and lb is None):
            return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                    "reason": f"e={e} uncertified below first exact "
                              f"e*={e_star}; eventually competes"}
    v_star = dict(exact)[e_star]
    M = 1
    for e, _v, lb in terms:
        if e > e_star and lb is not None:
            M = max(M, (v_star - lb) // (e - e_star) + 1)
    # tail e>E: value >= e*(m-1/p) >= (E+1)*(m-1/p) > v*+e*m eventually
    M = max(M, int((Fraction(E + 1, p) + v_star) /
                   max(1, (E + 1) - e_star)) + 1)
    if M > M_CAP:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                "reason": f"audit m to {M} > cap {M_CAP}"}
    for m in range(1, M + 1):
        vals = [(v + e * m, e) for e, v in exact]
        vmin = min(v for v, _ in vals)
        win = [e for v, e in vals if v == vmin]
        lbs = [(lb + e * m, e) for e, v, lb in terms
               if lb is not None and not (v is not None and v + e * m == vmin)]
        tail = Fraction(E + 1) * (m - Fraction(1, p))
        if len(win) >= 2 and all(x >= vmin for x, _ in lbs) and tail >= vmin:
            return {"verdict": "NOT_CERTIFIED_TIE", "disk": label,
                    "first_tie": {"m": m, "e": win, "value": vmin},
                    "reason": "exact tied minimum; tie alone proves no zero"}
        if len(win) != 1 or any(x <= vmin for x, _ in lbs) or not tail > vmin:
            return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                    "reason": f"m={m}: bounds/tail cannot exclude tie of {vmin}"}
    return {"verdict": "PASS_POLYGON", "disk": label,
            "winner_e": e_star, "v_star": v_star, "m_checked": f"1..{M}"}


def terms_from_series(coeffs_mod, K, p, e0):
    """coeffs_mod[k] = series coeff of u^(e0+k) numerator (dF/du coeff),
    known mod p^K; integral term e=e0+k+1 has coeff/e. For c0 disk
    caller prepends e=0 term separately and passes e0=0 with odd-only
    filtering done outside via coeffs list of (e, coeff)."""
    terms = []
    for e, c in coeffs_mod:
        v = vp(c % (p ** K), p) if c % (p ** K) else None
        cap = K - vp(e, p)
        if v is not None and v - vp(e, p) < cap:
            terms.append((e, v - vp(e, p), v - vp(e, p)))
        else:
            terms.append((e, None, cap))
    return terms


# ------------------------------------------------------------ series
def hensel_root(t, p, y_res, K):
    """Root r of g_t mod p^K, r=y_res mod p; requires g'(y_res)!=0 mod p."""
    mod, g = p ** K, g_coeffs(t)
    gp = [i * c for i, c in enumerate(g)][1:]
    if poly_eval(gp, y_res) % p == 0:
        return None
    r = y_res % mod
    for _ in range(K + 2):
        r = (r - poly_eval(g, r) *
             pow(poly_eval(gp, r) % mod, -1, mod)) % mod
    assert poly_eval(g, r) % mod == 0
    return r


def _smul(a, b, N, mod):
    out = [0] * (N + 1)
    for i, x in enumerate(a[:N + 1]):
        if x:
            for j in range(N + 1 - i):
                out[i + j] = (out[i + j] + x * b[j]) % mod
    return out


def _seval(coeffs, Y, N, mod):
    out = [0] * (N + 1)
    for c in reversed(coeffs):
        out = _smul(out, Y, N, mod)
        out[0] = (out[0] + c) % mod
    return out


def _sinv(a, N, mod, p):
    assert a[0] % p != 0
    inv = [0] * (N + 1)
    inv[0] = pow(a[0] % mod, -1, mod)
    for k in range(1, N + 1):
        inv[k] = (-sum(a[i] * inv[k - i] for i in range(1, k + 1))
                  * inv[0]) % mod
    return inv


def local_deriv_coeffs(alpha, t, p, K, kind, y_res):
    """Coefficients (e, coeff) of dF/du = sum coeff*u^(e-1), mod p^K,
    e>=1 (ramified: odd e only). None if centre not simple."""
    mod, N = p ** K, E_MAX
    g = g_coeffs(t)
    gp = [i * c for i, c in enumerate(g)][1:]
    if kind == "ramified":
        r = hensel_root(t, p, y_res, K)
        if r is None:
            return None
        # y(s), s=u^2, g(y)=s; dF/du = 2A(y)/g'(y), even in u
        Y = [r] + [0] * (N // 2)
        inv_gp = pow(poly_eval(gp, r) % mod, -1, mod)
        for k in range(1, N // 2 + 1):
            Y[k] = ((1 if k == 1 else 0) -
                    _seval(g, Y, N // 2, mod)[k]) * inv_gp % mod
        H = _smul([2 * x % mod for x in _seval(
            [x % mod for x in alpha], Y, N // 2, mod)],
            _sinv(_seval(gp, Y, N // 2, mod), N // 2, mod, p),
            N // 2, mod)
        return [(2 * k + 1, H[k]) for k in range(N // 2)
                if 2 * k + 1 <= E_MAX]
    # unramified (incl. known y=0): u=y-y0, W(y) unit series, A/W
    y0 = y_res % mod
    Y = [y0, 1] + [0] * (N - 1)          # y as series in u
    gY = _seval(g, Y, N, mod)
    if gY[0] % p == 0:
        return None
    # W = sqrt(gY), W(0) either sign (valuations sign-invariant)
    W = [0] * (N + 1)
    w0 = next((w for w in range(p) if w * w % p == gY[0] % p), None)
    if w0 is None:
        return None
    # Hensel lift w0 to mod p^K root of gY[0]
    w = w0
    for _ in range(K + 2):
        w = (w - (w * w - gY[0]) * pow(2 * w % mod, -1, mod)) % mod
    W[0] = w
    for k in range(1, N + 1):
        W[k] = ((gY[k] - sum(W[i] * W[k - i] for i in range(1, k)))
                * pow(2 * W[0] % mod, -1, mod)) % mod
    A_Y = _seval([x % mod for x in alpha], Y, N, mod)
    D = _smul(A_Y, _sinv(W, N, mod, p), N, mod)
    return [(e, D[e - 1]) for e in range(1, E_MAX + 1)]


def gate_disk(alpha, t, p, K, disk_id, c0):
    g = t - 1
    if all(x % p == 0 for x in alpha):
        return {"verdict": "REJECT_NONPRIMITIVE", "disk": disk_id,
                "reason": "alpha = 0 mod p; rescale/re-export"}
    if disk_id in ("branchB_S", "S_disk", "branch_b_s"):
        if p != 3:
            return {"verdict": "UNCERTIFIED_PRECISION", "disk": disk_id,
                    "reason": "S-disk gate is p=3 only"}
        a2 = sum(alpha[j] * 2 ** j for j in range(g)) % 3
        return {"verdict": "PASS_A2_UNIT" if a2 else "NOT_CERTIFIED_TIE",
                "disk": disk_id, "A2_mod3": a2,
                "reason": "" if a2 else "A(2)=0 mod 3; other rows/route"}
    if disk_id.startswith("known"):
        kind, y_res, need_c0 = "known", 0, False
    elif disk_id.startswith("ramified_y"):
        kind, y_res, need_c0 = "ramified", int(disk_id[10:]), True
    elif disk_id.startswith("unknown_y"):
        kind = "unknown"
        y_res = int(disk_id[9:].split("_")[0])
        need_c0 = True
    else:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": disk_id,
                "reason": "unrecognised gate_disk id"}
    coeffs = local_deriv_coeffs(alpha, t, p, K, kind, y_res)
    if coeffs is None:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": disk_id,
                "reason": "centre not simple / no Hensel lift"}
    terms = terms_from_series(coeffs, K, p, 0)
    if not need_c0:
        if alpha[0] % p:
            return {"verdict": "PASS_ALPHA0_UNIT", "disk": disk_id,
                    "alpha0_mod_p": alpha[0] % p}
        return newton(terms, E_MAX, p, disk_id)
    if not isinstance(c0, int) or isinstance(c0, bool):
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": disk_id,
                "reason": "missing int c0 for unknown/ramified disk"}
    v0 = vp(c0 % (p ** K), p) if c0 % (p ** K) else None
    if v0 == 0:
        return {"verdict": "PASS_C0_UNIT", "disk": disk_id}
    c0_term = (0, v0, v0) if (v0 is not None and v0 < K) else (0, None, K)
    return newton([c0_term] + terms, E_MAX, p, disk_id)


# ------------------------------------------------------------ export
def _ints(x, n=None):
    return (isinstance(x, list) and (n is None or len(x) == n)
            and all(isinstance(v, int) and not isinstance(v, bool)
                    for v in x))


def _placeholder(x):
    return x is None or (isinstance(x, str) and ("<" in x or not x.strip()))


def _has_j0(o):
    if isinstance(o, dict):
        return any("j0" in str(k).lower() or _has_j0(v) for k, v in o.items())
    return isinstance(o, list) and any(_has_j0(v) for v in o)


REQUIRED = ("schema", "t", "p", "genus", "branch", "slice", "model",
            "basis", "basis_factor", "known_points_yW", "disks",
            "gate_disks", "prec", "guard_prec", "sage_version",
            "selmer", "D0_log_row_mod", "D0_log_scaling_exponent",
            "kernel_basis_full_mod", "kernel_basis_hol_mod",
            "kernel_basis_c0_mod", "named_gate_row", "membership")


def completeness_missing(exp):
    miss = [k for k in REQUIRED if _placeholder(exp.get(k))]
    row = exp.get("named_gate_row") or {}
    for k in ("alpha_hol", "alpha_full", "alpha_hol_guard", "c0", "c0_guard"):
        if _placeholder(row.get(k)):
            miss.append(f"named_gate_row.{k}")
    if _placeholder(row.get("combo_coeffs")) and \
            _placeholder(row.get("combo_coeffs_modp")):
        miss.append("named_gate_row.combo_coeffs[_modp]")
    return miss


def validate(exp):
    errs, notes = [], []
    if not isinstance(exp, dict):
        return ["export not a JSON object"], notes, None
    if _has_j0(exp):
        errs.append("j0 key present: refuted criterion, never export")
    if exp.get("schema") != "coleman_d0/v2":
        errs.append(f"schema={exp.get('schema')!r} != coleman_d0/v2")
    t, p, g = exp.get("t"), exp.get("p"), exp.get("genus")
    if not (isinstance(t, int) and t >= 3 and is_prime(p) and p % 2 == 1
            and g == t - 1):
        errs.append(f"t/p/genus invalid: {t}/{p}/{g} (need odd prime p, g=t-1)")
        return errs, notes, None
    if exp.get("branch") not in ("A", "B"):
        errs.append("branch must be A or B")
    prec, guard = exp.get("prec"), exp.get("guard_prec")
    if not (isinstance(prec, int) and isinstance(guard, int)
            and guard > prec >= 1):
        errs.append("need guard_prec > prec >= 1")
        prec = prec if isinstance(prec, int) and prec >= 1 else 1
    mod = p ** prec
    disks = disk_table(t, p)
    notes.append(f"#C_t(F_{p}) affine={len(disks)}")
    if isinstance(exp.get("disks"), list):
        canon = lambda ds: sorted(
            (d.get("y_mod_p"), d.get("W_mod_p"), bool(d.get("ramified")),
             bool(d.get("known"))) for d in ds if isinstance(d, dict))
        if canon(exp["disks"]) != canon(disks):
            errs.append("disks != recomputed enumeration")
    if not _placeholder(exp.get("known_points_yW")) and \
            exp.get("known_points_yW") != [[0, 1], [0, -1], "inf"]:
        errs.append("known_points_yW != [[0,1],[0,-1],'inf']")
    bf = exp.get("basis_factor")
    factors = bf if isinstance(bf, list) and bf and isinstance(bf[0], list) \
        else [bf]
    if isinstance(bf, list) and bf and isinstance(bf[0], list) \
            and len(bf) != 2 * g:
        errs.append("per-index basis_factor length != 2g")
    for f in factors:
        pair = f if _ints(f, 2) else [f, 1] if isinstance(f, int) else None
        if pair is None or pair[0] % p == 0 or pair[1] % p == 0:
            errs.append(f"basis_factor {f!r} not a p-adic unit")
            break
    sel = exp.get("selmer")
    if isinstance(sel, dict) and t in SELMER:
        kd, thr, tag = SELMER[t]
        if sel.get("kerDim") != kd or sel.get("threshold") != thr:
            errs.append(f"selmer kerDim/threshold != {kd}/{thr}")
        if tag not in str(sel.get("provenance", "")):
            errs.append(f"selmer provenance must contain {tag!r}")
        if _placeholder(sel.get("log_pointer")):
            errs.append("selmer.log_pointer missing")
    elif isinstance(sel, dict):
        notes.append(f"t={t} not in Selmer table: provenance unverified")

    row = exp.get("named_gate_row") or {}
    alpha = row.get("alpha_hol")
    if not _ints(alpha, g):
        errs.append("named_gate_row.alpha_hol must be length-g ints")
        return errs, notes, None
    if row.get("mode", "mod") != "mod" or row.get("K") != prec:
        errs.append("named row mode/K must be mod/prec")
    gate_disks = []
    for d in exp.get("gate_disks") or []:
        gate_disks.append(d if isinstance(d, str)
                          else str(d.get("id", "")) if isinstance(d, dict)
                          else "")
    if not gate_disks or any(not d for d in gate_disks):
        errs.append("gate_disks missing/empty/unparseable")
    c0s = row.get("c0") if isinstance(row.get("c0"), dict) else {}
    gates = [gate_disk(alpha, t, p, prec, d, c0s.get(d)) for d in gate_disks]
    for gt in gates:
        notes.append(f"gate {gt['disk']}: {gt['verdict']} {gt.get('reason','')}")
    verdict = ("PASS_ALL_DISKS" if gates and
               all(x["verdict"].startswith("PASS") for x in gates)
               else "REJECT_NONPRIMITIVE" if any(
                   x["verdict"] == "REJECT_NONPRIMITIVE" for x in gates)
               else "NOT_CERTIFIED_TIE" if any(
                   x["verdict"] == "NOT_CERTIFIED_TIE" for x in gates)
               else "UNCERTIFIED_PRECISION")
    if verdict != "PASS_ALL_DISKS":
        errs.append(f"gate not certified all disks: {verdict}")

    full = row.get("alpha_full")
    if not _placeholder(full) and (not _ints(full, 2 * g) or any(
            (full[j] - alpha[j]) % mod for j in range(g))):
        errs.append("alpha_full[:g] != alpha_hol mod p^prec: basis collision")
    grow = row.get("alpha_hol_guard")
    if not _placeholder(grow) and (not _ints(grow, g) or any(
            (grow[j] - alpha[j]) % mod for j in range(g))):
        errs.append("guard row changed mod p^prec")
    gc0 = row.get("c0_guard") if isinstance(row.get("c0_guard"), dict) else {}
    for d, v in c0s.items():
        if d in gc0 and isinstance(v, int) and isinstance(gc0[d], int) \
                and (gc0[d] - v) % mod:
            errs.append(f"guard c0[{d}] changed mod p^prec")

    basis, fbasis = exp.get("kernel_basis_hol_mod"), \
        exp.get("kernel_basis_full_mod")
    d0, bc0 = exp.get("D0_log_row_mod"), exp.get("kernel_basis_c0_mod")
    if not _placeholder(basis):
        if not (isinstance(basis, list) and basis
                and all(_ints(r, g) for r in basis)):
            errs.append("kernel_basis_hol_mod rows length g")
            basis = None
        else:
            notes.append(f"D0-kernel rows={len(basis)} (not assumed kerDim)")
            if isinstance(exp.get("kernel_dim"), int) and \
                    exp["kernel_dim"] != len(basis):
                errs.append("kernel_dim != len(kernel_basis_hol_mod)")
            screen = exp.get("alpha0_hol_mod3_per_basis_row") or \
                exp.get(f"alpha0_hol_mod{p}_per_basis_row")
            if _ints(screen, len(basis)) and screen != [r[0] % p for r in basis]:
                errs.append("alpha0 screen != recomputed basis alpha0 mod p")
    if not _placeholder(fbasis):
        if not (isinstance(fbasis, list) and fbasis
                and all(_ints(r, 2 * g) for r in fbasis)):
            errs.append("kernel_basis_full_mod rows length 2g")
        else:
            if isinstance(basis, list) and basis and (
                    len(fbasis) != len(basis) or any(
                        (fbasis[i][j] - basis[i][j]) % mod
                        for i in range(len(basis)) for j in range(g))):
                errs.append("kernel hol != full[:g] mod p^prec")
            if _ints(d0, 2 * g):
                bad = [i for i, r in enumerate(fbasis)
                       if sum(d0[j] * r[j] for j in range(2 * g)) % mod]
                if bad:
                    errs.append(f"D0-orthogonality fails rows {bad}")
                if exp.get("ortho_mod_ok") is True and bad:
                    errs.append("ortho_mod_ok=true contradicted")
    if not _placeholder(d0) and not _ints(d0, 2 * g):
        errs.append("D0_log_row_mod length 2g")
    s = exp.get("D0_log_scaling_exponent")
    if not _placeholder(s) and not (isinstance(s, int)
                                    and not isinstance(s, bool) and s >= 0):
        errs.append("D0_log_scaling_exponent int s>=0")
    if isinstance(bc0, dict) and isinstance(basis, list) and basis:
        for d, vals in bc0.items():
            if not _ints(vals, len(basis)):
                errs.append(f"kernel_basis_c0_mod[{d}] not aligned with basis")
    for field, cmod in (("combo_coeffs", mod), ("combo_coeffs_modp", p)):
        coeffs = row.get(field)
        if _placeholder(coeffs):
            continue
        if not (isinstance(basis, list) and basis):
            errs.append(f"{field} given, no hol basis")
            continue
        ok = _ints(coeffs, len(basis)) and all(
            (sum(coeffs[i] * basis[i][j] for i in range(len(basis)))
             - alpha[j]) % cmod == 0 for j in range(g))
        if ok and isinstance(bc0, dict):
            for d, vals in bc0.items():
                if d in c0s and _ints(vals, len(basis)) and (
                        sum(coeffs[i] * vals[i] for i in range(len(basis)))
                        - c0s[d]) % cmod:
                    ok = False
        if not ok:
            errs.append(f"{field} do not reproduce alpha_hol/every c0")
    if "Stage-1" not in str(exp.get("membership", "")):
        errs.append("membership must carry Stage-1 label")
    miss = completeness_missing(exp)
    notes.append("completeness: " + ("FULL_STAGE1_EXPORT" if not miss
                                     else f"GATE_ONLY missing={miss}"))
    return errs, notes, {"verdict": verdict, "gates": gates, "missing": miss}


def synthetic(t=8, p=3, branch="A", gate_disks=("known_y0_W1", "known_y0_W-1"),
              alpha=None, c0=None):
    g = t - 1
    alpha = alpha or [1] + [0] * (g - 1)
    kd, thr, tag = SELMER[t]
    return {
        "schema": "coleman_d0/v2", "t": t, "p": p, "genus": g,
        "branch": branch, "slice": "y = 0 mod 12" if branch == "A"
        else "y = 20 mod 36", "model": f"W^2=g_{t}(y)",
        "basis": "omega_j=y^j dy/W", "basis_factor": 1,
        "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disk_table(t, p), "gate_disks": list(gate_disks),
        "prec": 4, "guard_prec": 6, "sage_version": "synthetic",
        "selmer": {"kerDim": kd, "threshold": thr, "provenance": tag,
                   "log_pointer": "synthetic"},
        "D0_log_row_mod": [0, 1] + [0] * (2 * g - 2),
        "D0_log_scaling_exponent": 0,
        "kernel_basis_hol_mod": [alpha],
        "kernel_basis_full_mod": [alpha + [0] * g],
        "kernel_basis_c0_mod": {d: [v] for d, v in (c0 or {}).items()},
        "kernel_dim": 1, "membership": "Stage-1 synthetic fixture",
        "named_gate_row": {"alpha_hol": alpha,
                           "alpha_full": alpha + [0] * g,
                           "alpha_hol_guard": alpha,
                           "c0": c0 or {}, "c0_guard": c0 or {},
                           "mode": "mod", "K": 4, "combo_coeffs": [1]}}


def self_test():
    # known pair alpha0-unit + polygon + j0 counterexamples (t8/p3)
    e, _, v = validate(synthetic())
    assert not e and v["verdict"] == "PASS_ALL_DISKS", (e, v)
    assert gate_disk([3, 0, 0, 1, 0, 0, 0], 8, 3, 4,
                     "known_y0_W1", None)["verdict"] == "PASS_POLYGON"
    # mod-mode: [0,1] c1 uncertified (exact-mode tie in t8 validator);
    # [-3,0,1] tie is certified at K=4. Neither may PASS.
    assert gate_disk([0, 1, 0, 0, 0, 0, 0], 8, 3, 4,
                     "known_y0_W1", None)["verdict"] == "UNCERTIFIED_PRECISION"
    assert gate_disk([-3, 0, 1, 0, 0, 0, 0], 8, 3, 4,
                     "known_y0_W1", None)["verdict"] == "NOT_CERTIFIED_TIE"
    assert gate_disk([0, 1, 0, 0, 0, 0, 0], 8, 3, 1,
                     "known_y0_W1", None)["verdict"] == "UNCERTIFIED_PRECISION"
    assert gate_disk([3, 6, 0, 0, 0, 0, 0], 8, 3, 4,
                     "known_y0_W1", None)["verdict"] == "REJECT_NONPRIMITIVE"
    # ramified t6/p5: c0 unit passes, c0=5 with A(1)=1 ties, missing c0
    exp = synthetic(6, 5, gate_disks=("known_y0_W1", "ramified_y1"),
                    c0={"ramified_y1": 1})
    e, _, v = validate(exp)
    assert not e and v["verdict"] == "PASS_ALL_DISKS", (e, v)
    assert gate_disk([1, 0, 0, 0, 0], 6, 5, 4, "ramified_y1", 5)["verdict"] \
        == "NOT_CERTIFIED_TIE"
    assert gate_disk([1, 4, 0, 0, 0], 6, 5, 4, "ramified_y1", 5)["verdict"] \
        == "PASS_POLYGON"
    assert gate_disk([1, 0, 0, 0, 0], 6, 5, 4, "ramified_y1", None)["verdict"] \
        == "UNCERTIFIED_PRECISION"
    assert gate_disk([1, 0, 0, 0, 0], 6, 5, 2, "ramified_y1", 0)["verdict"] \
        == "UNCERTIFIED_PRECISION"  # c0=0 mod 5^K never certifies
    # Branch B S-disk A(2)
    exp = synthetic(7, 3, "B", ("branchB_S",))
    e, _, v = validate(exp)
    assert not e and v["gates"][0]["verdict"] == "PASS_A2_UNIT", (e, v)
    assert gate_disk([1, 1, 0, 0, 0, 0], 7, 3, 4,
                     "branchB_S", None)["verdict"] == "NOT_CERTIFIED_TIE"
    # mutations all rejected
    base = synthetic()
    muts = [
        lambda x: x["named_gate_row"].update(nested={"j0": 1}),
        lambda x: x.update(schema="coleman_d0/v1"),
        lambda x: x.update(guard_prec=4),
        lambda x: x.update(D0_log_scaling_exponent=-1),
        lambda x: x.update(basis_factor=3),
        lambda x: x["named_gate_row"].update(combo_coeffs=[2]),
        lambda x: x["named_gate_row"].update(alpha_full=[1, 1] + [0] * 12),
        lambda x: x["named_gate_row"].update(
            alpha_hol_guard=[1, 1] + [0] * 5),
        lambda x: x.update(D0_log_row_mod=[1] + [0] * 13),
        lambda x: x.update(disks=x["disks"][:-1]),
        lambda x: x["selmer"].update(provenance="GRH"),
        lambda x: x.update(membership="true Ann"),
        lambda x: x.update(kernel_basis_hol_mod=[[0] * 7]),
    ]
    for m in muts:
        x = copy.deepcopy(base)
        m(x)
        e, _, _ = validate(x)
        assert e, "mutation not rejected"
    print("SELF-TEST PASS known/ramified/branchB gates, polygon, "
          "j0 ties, truncation, mutations")
    print("RESULT coleman_validator_v2 self_test=1 pass=1")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--strict"]
    strict = "--strict" in sys.argv
    if args == ["--self-test"]:
        self_test()
    elif len(args) == 1:
        try:
            exp = json.load(open(args[0]))
        except Exception as ex:
            print(f"REJECT unreadable: {ex}")
            print("RESULT coleman_validator_v2 pass=0 verdict=REJECT")
            sys.exit(1)
        errs, notes, gate = validate(exp)
        for n in notes:
            print(n)
        miss = completeness_missing(exp) if isinstance(exp, dict) else ["all"]
        if strict and miss:
            errs.append(f"INCOMPLETE under --strict missing={miss}")
        verdict = gate["verdict"] if gate else "REJECT"
        if errs:
            print("REJECT/FAIL:")
            [print(" -", e) for e in errs]
        print(f"RESULT coleman_validator_v2 pass={0 if errs else 1} "
              f"t={exp.get('t')} p={exp.get('p')} verdict={verdict} "
              f"completeness={'FULL_STAGE1_EXPORT' if not miss else 'GATE_ONLY'} "
              f"stage1=1 true_ann=0")
        sys.exit(1 if errs else 0)
    else:
        print(__doc__)
        print("RESULT coleman_validator_v2 pass=0 verdict=USAGE")
        sys.exit(2)

# Friction footer
# - Trouble: three incompatible export shapes (t8 v2, t6 scalar-c0,
#   t7/t13/t19 pre-contract) forced one parameterised validator;
#   per-curve copies drift on verdict names and guard direction.
# - Rule: schema changes land in coleman_export_contract.md first,
#   then here, then exporters; acceptance = RESULT + JSON sha +
#   this validator + mutation, missing RESULT = failure.
# - Measure: next Coleman artefact scored by this validator on a
#   real export (t8 smoke / t10), 0 new per-curve validator copies.
