#!/usr/bin/env python3
"""Coleman gate validator: Branch A t=8, p=3 (first validator).

Scope (drafts/coleman_branchA_next.md §1 item 1, §2-§3):
  t=8, genus g=7, p=3, kerDim=3 < thr 5, UNCONDITIONAL
  (bnfcertify=1), 2 known disks to gate (#C8(F3)=5 affine:
  y=0 known pair, y=1 pair, y=2 ramified -- slice y=0 mod 12
  lands only in y=0 mod 3, so only the known pair is gated). Validates the model /
  basis / gate pipeline end-to-end with no GRH or iso caveat.

Model pins (state these in every export; notation collisions
have burned three audits):
  g_t(y) = 4*R_{2t}(y) - 3,  R_{2t} = sum_{i<2t} y^i,
  W = 2x+1, W^2 = g_t(y),  basis omega_j = y^j dy/W, j<g,
  row alpha = sum_j alpha_j omega_j, A(y) = sum_j alpha_j y^j.
  Known points (y,W) = (0,1), (0,-1) [desk (0,0),(0,-1)], inf.
  Branch A slice y = 0 mod 12 lands in the P0 disks y = 0 mod 3,
  W = +-1; y is a local parameter at both known points.

CORRECTED GATE (never j0). The j0-only criterion
(j0 = min{j : alpha_j not 0 mod p}) is REFUTED at m=1
(drafts/user_thm1_p0_audit.md §3: e.g. alpha=[-3,0,1] at p=3
has j0=2 yet F_alpha has a second zero with v3(y)=1; lower
alpha_j tie/beat the j0 term). This validator therefore
REJECTS any export carrying a j0 gate claim, and certifies
only:
  (a) alpha_0 a 3-adic unit (clean sufficient case), or
  (b) finite Newton-polygon / unique-minimum check on the
      integral's coefficients
          F_alpha(y) = sum_{e>=1} c_e y^e,
          c_e = (1/e) * sum_{j<e} alpha_j a_{e-1-j},
          1/W = sum_i a_i y^i,  a_i in Z (exact, below),
      with tail bound v3(c_e) >= -v3(e) for integral alpha:
      for every m = v3(y) >= 1, min_e (v3(c_e) + e*m) is
      attained at exactly one e. Then F_alpha(y) != 0 for
      y != 0 in the disk; unique zero y=0 on both P0 disks.

Precision soundness. A real Sage row is known only mod 3^K.
Mode "mod" (alpha_j = rep_j + 3^K Z_3): c_e is then known
mod 3^{K-v3(e)}; v3(c_e) is certified exact iff
v3(c_e^rep) < K - v3(e), else only the lower bound
min(v3(c_e^rep), K-v3(e)) is used. A polygon pass in mod
mode additionally requires the winning index e* = 1 (a
smaller uncertified c_e, however divisible, eventually wins
as m -> infinity, so e* > 1 cannot be certified from
truncated data without exact zeros). Mode "exact" (alpha_j
exact integers) allows any e*. Alpha_0-unit needs only K>=1.

What this validator does NOT do: it does not produce Coleman
data and does not prove annihilator membership. A gate pass
on a D0-kernel row is Stage-1 (necessary-not-sufficient)
until Stoll cond2 halving / finite-index log matrix promotes
the row to true Ann (drafts/coleman_true_ann_plan.md §1-§2).
See OWED_DATA at the bottom / `--owed`.

Completeness levels (never conflate): a bare named row that
passes the gate is GATE_ONLY. FULL_STAGE1_EXPORT additionally
requires the §2 contract fields -- D0 log row (length 2g=14,
standard dot product in the stated basis order; scaling
exponent s>=0 means exported_row = 3^s * true_row), full and
holomorphic kernel bases with hol = full[:g] mod 3^prec,
D0-orthogonality of full kernel rows mod 3^prec, combo
coefficients reproducing the named row, guard-prec row
unchanged mod 3^K, unit basis factor, Selmer provenance
(kerDim=3, thr=5, unconditional). Even a full export is
Stage-1 until membership promotion (below). Note kerDim=3
is the Selmer kernel dimension; it is NOT asserted to equal
the D0-kernel dimension, whose row count is reported as-is.

Light exact Python only (fractions/integers). No Lean, no
git, no heavy CAS. Usage:
  python3 coleman_t8_p3_validator.py --self-test
  python3 coleman_t8_p3_validator.py --example   # export shape
  python3 coleman_t8_p3_validator.py export.json # gate + completeness
  python3 coleman_t8_p3_validator.py --strict export.json
Exit 0 = PASS (gate certified; under --strict also complete
Stage-1 export), 1 = FAIL/REJECT/INCOMPLETE-under-strict.
"""

import json
import sys
from fractions import Fraction
from itertools import product
from math import gcd

T, P, G = 8, 3, 7          # genus g = t-1
KERDIM, THR = 3, 5         # Selmer kerDim, threshold t-3
PROVENANCE = "unconditional (bnfcertify=1); kerDim=3 < thr=5"


# ---------------------------------------------------------------- series
def g_coeffs(t=T):
    """g_t(y) = 4*sum_{i<2t} y^i - 3, coefficients low->high."""
    c = [4] * (2 * t)
    c[0] -= 3
    return c  # [1,4,4,...,4], degree 2t-1 = 2g+1


def inv_W_series(n, t=T):
    """Exact a_0..a_{n-1} with 1/W = sum a_i y^i, W^2 = g_t(y),
    W(0)=+1. a_i in Z; computed over Q and integrality asserted.
    (P0- disk: W -> -W flips every a_i sign; c_e -> -c_e,
    valuations identical, so one computation gates both disks.)"""
    g = g_coeffs(t)
    # W = sum w_i y^i, w_0=1, W^2=g  =>  w_n = (g_n - sum_{0<i<n} w_i w_{n-i})/2
    w = [Fraction(1)]
    for n_ in range(1, n):
        gn = g[n_] if n_ < len(g) else 0
        s = sum(w[i] * w[n_ - i] for i in range(1, n_))
        w.append((Fraction(gn) - s) / 2)
    # a = 1/W: a_0=1, a_n = -sum_{0<i<=n} w_i a_{n-i}
    a = [Fraction(1)]
    for n_ in range(1, n):
        a.append(-sum(w[i] * a[n_ - i] for i in range(1, n_ + 1)))
    assert all(x.denominator == 1 for x in a), "a_i not integral"
    return [int(x) for x in a]


def vp(n, p=P):
    """v_p of nonzero int/Fraction; None for 0 (= +infinity)."""
    if n == 0:
        return None
    if isinstance(n, Fraction):
        return vp(n.numerator, p) - vp(n.denominator, p)
    n = abs(n)
    v = 0
    while n % p == 0:
        n //= p
        v += 1
    return v


def disk_checksum(t=T, p=P):
    """#C_t(F_p) affine by enumeration + residue disk table."""
    g = g_coeffs(t)
    disks = []
    for y in range(p):
        gy = sum(c * y**i for i, c in enumerate(g)) % p
        roots = [w for w in range(p) if w * w % p == gy]
        for w in roots:
            disks.append({"y_mod_p": y, "W_mod_p": w,
                          "ramified": w == 0,
                          "known": y == 0 and w in (1, p - 1)})
    return disks


# ---------------------------------------------------------------- gate
def c_coeffs(alpha, E, a):
    """c_e = (1/e) sum_{j<e} alpha_j a_{e-1-j}, e=1..E, exact."""
    out = []
    for e in range(1, E + 1):
        s = sum(alpha[j] * a[e - 1 - j] for j in range(min(e, len(alpha))))
        out.append(Fraction(s, e))
    return out


def gate_check(alpha, mode="exact", K=None, E=80):
    """Certify the corrected gate for one row alpha (len g).

    Returns dict: verdict in {PASS_ALPHA0_UNIT, PASS_POLYGON,
    FAIL, UNCERTIFIED}, plus audit fields. FAIL means a tie /
    beaten minimum is exhibited from certified data (gate does
    not hold for this row); UNCERTIFIED means truncated data
    cannot decide (raise prec / use exact lifts) -- the two
    must never be conflated in reports.
    """
    assert len(alpha) == G, f"row length {len(alpha)} != g={G}"
    assert all(isinstance(x, int) for x in alpha), "alpha not integral reps"
    if mode == "mod":
        assert K is not None and K >= 1, "mod mode needs prec K>=1"
    a = inv_W_series(E + 1)
    cs = c_coeffs(alpha, E, a)

    # Per-e valuation info: (exact value or None, certified lower bound).
    info = []  # index e-1
    for e, c in enumerate(cs, start=1):
        v = vp(c)
        if mode == "exact":
            info.append((v, v))  # v None means c_e = 0 exactly
        else:
            cap = K - vp(e)      # c_e known mod 3^cap
            if v is not None and v < cap:
                info.append((v, v))
            else:                # only a lower bound survives truncation
                lb = cap if v is None else min(v, cap)
                info.append((None, lb))

    prim = any(x % P != 0 for x in alpha)  # min v3(alpha_j) = 0
    alpha0_unit = (alpha[0] % P != 0)
    res = {"alpha0_mod3": alpha[0] % P, "primitive_mod3": prim,
           "mode": mode, "K": K}

    if alpha0_unit:
        # c_1 = alpha_0 unit; e>=2: em - v3(e) > m for m>=1
        # since (e-1)m >= e-1 > v3(e). Unique min e=1, all m.
        res.update(verdict="PASS_ALPHA0_UNIT", winner_e=1,
                   margin_at_m1=min(e - vp(e) for e in range(2, 50)) - 1)
        return res
    if not prim:
        res.update(verdict="FAIL", reason="row not primitive mod 3 "
                   "(rescale / re-export; gate is scale-sensitive "
                   "only through primitivity + alpha_0)")
        return res

    # Polygon route. Winner e* = first e with certified exact
    # finite v3(c_e); all e<e* must be exact zeros (exact mode)
    # -- in mod mode that forces e*=1, handled by alpha0 above,
    # so a mod-mode non-unit row can still pass only if c_1 is
    # certified exact (v3(alpha_0) < K) and dominates.
    e_star = None
    for e, (v, _lb) in enumerate(info, start=1):
        if v is not None:
            e_star = e
            break
        if mode == "mod":
            res.update(verdict="UNCERTIFIED",
                       reason=f"c_{e} valuation beyond prec K={K}; "
                              "raise prec or export exact lifts")
            return res
    if e_star is None:
        res.update(verdict="FAIL", reason="all c_e zero to E; "
                   "row is zero or beyond search -- re-export")
        return res
    v_star = info[e_star - 1][0]

    # Finite m range: for e>e*, diff_e(m) = (v_e-v*) + (e-e*)m
    # is increasing in m, so beyond M (where every e<=E and the
    # tail bound already lose) e* wins forever. Tail e>E:
    # v3(c_e) >= -v3(e) and v3(e) <= e/3, so diff >=
    # 2e/3 - e* - v* > 0 once E > 1.5*(e*+v*); E=80 covers
    # any plausible v*, asserted not assumed.
    assert E > 1.5 * (e_star + max(v_star, 0)) + 10, "E too small"
    M = 1
    for e in range(e_star + 1, E + 1):
        lb = info[e - 1][1]
        if lb is None:
            continue  # exact zero, never competes
        # need m > (v* - lb)/(e - e*)
        need = (v_star - lb) // (e - e_star) + 1
        M = max(M, need)
    # Brute unique-minimum audit for m=1..M using lower bounds
    # for competitors (sound in both modes) + tail bound.
    for m in range(1, M + 1):
        win = v_star + e_star * m
        for e in range(1, E + 1):
            if e == e_star:
                continue
            lb = info[e - 1][1]
            if lb is None:
                continue
            if lb + e * m <= win:
                exact = info[e - 1][0] is not None
                res.update(
                    verdict="FAIL" if exact else "UNCERTIFIED",
                    winner_e=e_star, v_star=v_star,
                    first_tie={"m": m, "e": e,
                               "term_val_lower_bound": lb + e * m,
                               "winner_val": win, "exact": exact},
                    c_valuations=[info[i][0]
                                  for i in range(min(E, 12))],
                    routing="row-specific failure only: try other "
                            "D0-kernel combinations / polygon rows "
                            "first; only an empty gate intersection "
                            "in the whole kernel routes to more "
                            "rows (Stoll/parity), subdisk mod 9/27, "
                            "backup prime, Route B (next.md §3)",
                    reason=f"m={m}: e={e} term val "
                           f"{'=' if exact else '>='} {lb + e*m} "
                           f"<= winner {win} (tie/beaten minimum)")
                return res
        # tail e>E at this m: v3(c_e)+e*m >= e*m - v3(e)
        # >= e*(m-1/3) (v3(e) <= e/3), minimised at e=E+1.
        # (The m-independent 2e/3 bound spuriously fails at
        # large m, where the winner value also grows.)
        if not ((E + 1) * (3 * m - 1) > 3 * win):
            res.update(verdict="UNCERTIFIED",
                       reason="tail bound too weak at chosen E; raise E")
            return res
    res.update(verdict="PASS_POLYGON", winner_e=e_star, v_star=v_star,
               m_checked=f"1..{M} (+monotonicity/tail beyond)",
               c_valuations=[info[e][0] for e in range(min(E, 12))])
    return res


def kernel_combo_search(basis_rows):
    """Search F_3 combinations of D0-kernel basis rows for an
    alpha_0-unit row. Dimension gives rows, not a gate pass:
    if the alpha_0 functional vanishes on the whole kernel mod
    3, no combination passes (a) and only polygon rows or
    fallback routing remain -- report that, do not stall."""
    d = len(basis_rows)
    if d > 8:
        # alpha_0 is a linear functional mod 3: a unit combo
        # exists iff some basis row already has alpha_0 != 0.
        for i, r in enumerate(basis_rows):
            if r[0] % P:
                c = pow(r[0] % P, -1, P)
                coeffs = [0] * d; coeffs[i] = c
                return {"found": True, "coeffs_mod3": coeffs,
                        "row_mod3": [c * x % P for x in r]}
        return {"found": False,
                "reason": "alpha_0 functional = 0 on D0 kernel "
                          "mod 3; no alpha_0-unit combination"}
    for coeffs in product(range(P), repeat=d):
        if all(c == 0 for c in coeffs):
            continue
        row = [sum(coeffs[i] * basis_rows[i][j] for i in range(d)) % P
               for j in range(G)]
        if row[0] % P != 0:
            return {"found": True, "coeffs_mod3": list(coeffs),
                    "row_mod3": row}
    return {"found": False,
            "reason": "alpha_0 functional = 0 on D0 kernel mod 3; "
                      "no alpha_0-unit combination exists"}


# ---------------------------------------------------------------- export
EXAMPLE_EXPORT = {
    "schema": "coleman_branchA_t8_p3/v1",
    "t": 8, "p": 3, "genus": 7,
    "model": "W^2 = g_8(y) = 4*R_16(y)-3, W=2x+1",
    "basis": "omega_j = y^j dy/W, j=0..6 (holomorphic truncation)",
    "basis_factor": "<Sage conversion factor, a 3-adic unit; record anyway>",
    "known_points_yW": [[0, 1], [0, -1], "inf"],
    "disks": "<disk_checksum() output; #C8(F3) affine=5, gated=2 known y=0 pair>",
    "prec": 10, "guard_prec": "<rerun prec; gate row must be unchanged>",
    "sage_version": "<version>",
    "selmer": {"kerDim": 3, "threshold": 5, "provenance": PROVENANCE,
               "log_pointer": "drafts/pari_20261219_t8_selmer_fast*.log"},
    "D0_log_row_mod": "<length-2g=14 integer reps mod 3^prec>",
    "D0_log_scaling_exponent": "<int s>=0: exported = 3^s * true row; "
                               "kernel orthogonality is the standard "
                               "dot product in the stated basis order>",
    "kernel_basis_hol_mod": "<rows length g=7, reps mod 3^prec; "
                            "must equal full rows truncated [:7]>",
    "kernel_basis_full_mod": "<rows length 2g=14, D0-orthogonal "
                              "mod 3^prec; row count reported, not "
                              "assumed = kerDim=3>",
    "named_gate_row": {"alpha_hol": "<length-7 integer reps>",
                       "alpha_full": "<length-14 reps; [:7] = alpha_hol "
                                     "mod 3^K, stop on disagreement>",
                       "alpha_hol_guard": "<guard-prec reps; unchanged "
                                          "mod 3^K, same gate verdict>",
                       "mode": "mod", "K": 10,
                       "combo_coeffs": "<exact ints if combination of "
                                       "hol basis; checked mod 3^K>",
                       "combo_coeffs_mod3": "<alternative: checked "
                                            "mod 3 only>"},
    "membership": "Stage-1 D0-only until cond2/Route-B promotion; "
                  "gate pass is necessary-not-sufficient",
    # FORBIDDEN: any "j0" gate field. Validator rejects it.
}

OWED_DATA = """\
REAL COLEMAN DATA STILL OWED for t=8 (nothing below exists yet;
this validator certifies gates on exported rows, it creates none):
1. Sage D0 Coleman log export at p=3, prec 10 + guard rerun,
   scaled monic model, variable 'x', basis length 2g=14,
   differential conversion factor recorded, K(p)**int(...)
   never float p**negative; one long-lived process per
   (t,p,prec). Export D0 log row + scaling exponent s>=0
   (exported = 3^s * true row; orthogonality = standard dot
   in stated basis order -- transform first if Sage uses a
   pairing) and kernel basis (full 2g and holomorphic g
   truncation, hol = full[:7] mod 3^prec; D0-kernel row
   count reported, not assumed = Selmer kerDim=3).
   Validate with --strict: bare gate pass = GATE_ONLY.
2. Named primitive gate row candidate(s) from that kernel
   (combination coefficients reproducing the row, guard row
   unchanged mod 3^K), reps mod 3^K with K=prec stated --
   this file then recomputes the alpha_0-unit / c_e Newton
   gate from the row itself, never from Sage/GP booleans,
   and never from a j0 pattern.
3. Provenance block: kerDim=3/thr=5, unconditional
   (bnfcertify=1), Selmer log pointer, Sage version/prec.
4. Membership promotion (separate, long pole): Stoll cond2
   halving at p=2 or finite-index log matrix, turning the
   Stage-1 D0 row into a true-Ann row. Gate pass alone
   closes nothing.
5. Lean instantiation of the named row in the checked
   Branch A p3 two-disk bridge (serialized, main agent only).
Failure routing if alpha_0 functional = 0 on the kernel and
no polygon row passes: more rows via Stoll/parity, subdisk
refinement mod 9/27, backup prime, Route B -- per
drafts/coleman_branchA_next.md §3. Log failing disk + row
space dimension as evidence."""


def _int_list(x, n=None):
    return (isinstance(x, list) and (n is None or len(x) == n)
            and all(isinstance(v, int) and not isinstance(v, bool)
                    for v in x))


def _has_j0_key(obj):
    """Any dict key mentioning j0, at any nesting depth.
    (Values are not scanned: a note saying 'j0 refuted' is fine.)"""
    if isinstance(obj, dict):
        return any("j0" in str(k).lower() or _has_j0_key(v)
                   for k, v in obj.items())
    if isinstance(obj, list):
        return any(_has_j0_key(v) for v in obj)
    return False


def _is_placeholder(x):
    return x is None or (isinstance(x, str)
                         and ("<" in x or x.strip() == ""))


def completeness_missing(exp):
    """§2 contract fields absent/placeholder. Empty list =
    FULL_STAGE1_EXPORT shape (still not true-Ann)."""
    row = exp.get("named_gate_row", {})
    miss = []
    for k in ("schema", "model", "basis", "basis_factor",
              "known_points_yW", "disks", "prec", "guard_prec",
              "sage_version", "selmer", "D0_log_row_mod",
              "D0_log_scaling_exponent", "kernel_basis_hol_mod",
              "kernel_basis_full_mod"):
        if _is_placeholder(exp.get(k)):
            miss.append(k)
    for k in ("alpha_hol", "alpha_full", "alpha_hol_guard"):
        if _is_placeholder(row.get(k)):
            miss.append(f"named_gate_row.{k}")
    if _is_placeholder(row.get("combo_coeffs")) and \
       _is_placeholder(row.get("combo_coeffs_mod3")):
        miss.append("named_gate_row.combo_coeffs[_mod3] "
                    "(or state row is a basis row itself)")
    return miss


def validate_export(exp):
    errs, notes = [], []
    if _has_j0_key(exp):
        errs.append("j0 gate claim present: REFUTED criterion, "
                    "never export (user_thm1_p0_audit.md §3)")
    for k, v in [("t", T), ("p", P), ("genus", G)]:
        if exp.get(k) != v:
            errs.append(f"{k}={exp.get(k)!r} != {v}")
    disks = disk_checksum()
    notes.append(f"#C8(F3) affine={len(disks)} disks={disks}")
    gated = [d for d in disks if d["y_mod_p"] == 0]
    if len(disks) != 5 or len(gated) != 2 or \
       not all(d["known"] for d in gated):
        errs.append("disk checksum mismatch: expected #C8(F3)=5 "
                    "affine, gated pair = 2 known y=0 disks")
    # Provided contract fields, when present, must match the
    # recomputed pins -- placeholders count as missing (below),
    # wrong values count as errors. Known points: substitution
    # g_8(0)=1, so W=+-1; slice y=0 mod 12 gates only y=0 pair.
    assert g_coeffs()[0] == 1  # g_8(0)=1, W=+-1 at known points
    if isinstance(exp.get("disks"), list):
        canon = lambda ds: sorted(
            (d.get("y_mod_p"), d.get("W_mod_p"),
             bool(d.get("ramified")), bool(d.get("known")))
            for d in ds if isinstance(d, dict))
        if canon(exp["disks"]) != canon(disks):
            errs.append("exported disks != recomputed #C8(F3) table")
    if not _is_placeholder(exp.get("known_points_yW")) and \
       exp.get("known_points_yW") != [[0, 1], [0, -1], "inf"]:
        errs.append("known_points_yW != [[0,1],[0,-1],'inf'] "
                    "(coordinate order y,W; desk (0,0),(0,-1))")
    sel = exp.get("selmer")
    if isinstance(sel, dict):
        if sel.get("kerDim") != KERDIM or sel.get("threshold") != THR:
            errs.append(f"selmer kerDim/threshold != {KERDIM}/{THR}")
        if "unconditional" not in str(sel.get("provenance", "")):
            errs.append("selmer provenance must state unconditional "
                        "(bnfcertify=1) for t8; GRH label = stale")
        if _is_placeholder(sel.get("log_pointer")):
            errs.append("selmer.log_pointer missing")
    prec, guard = exp.get("prec"), exp.get("guard_prec")
    if isinstance(prec, int) and isinstance(guard, int) \
       and not guard > prec >= 1:
        errs.append("need guard_prec > prec >= 1 (rerun +guard)")
    bf = exp.get("basis_factor")
    if isinstance(bf, int) and bf % P == 0:
        errs.append("basis_factor not a 3-adic unit")
    if _int_list(bf, 2) and (bf[0] % P == 0 or bf[1] % P == 0):
        errs.append("basis_factor [num,den] not a 3-adic unit")
    row = exp.get("named_gate_row", {})
    if row.get("mode") == "mod" and isinstance(prec, int) \
       and row.get("K") != prec:
        errs.append("named row K != prec: state one precision")
    alpha = row.get("alpha_hol")
    if not (isinstance(alpha, list) and len(alpha) == G
            and all(isinstance(x, int) for x in alpha)):
        errs.append("named_gate_row.alpha_hol must be length-7 ints")
        return errs, notes, None
    # A_full / A_hol agreement on ALL holomorphic coefficients
    # mod 3^K (2g vs g convention trap; alpha_0-only agreement
    # can hide a basis permutation).
    if row.get("mode", "exact") not in ("exact", "mod") or \
       (row.get("mode") == "mod"
        and not (isinstance(row.get("K"), int) and row["K"] >= 1)):
        errs.append("named row mode/K invalid: mode exact|mod, "
                    "mod needs integer K>=1")
        return errs, notes, None
    K = row.get("K") if row.get("mode") == "mod" else None
    mod = P ** K if K else P
    full = row.get("alpha_full")
    if not _is_placeholder(full):
        if not _int_list(full, 2 * G) or \
           any((full[j] - alpha[j]) % mod if K
               else full[j] != alpha[j] for j in range(G)):
            errs.append("A_full[:7]/A_hol disagreement"
                        f"{f' mod {mod}' if K else ' (exact)'}: "
                        "STOP, basis convention collision")
    # Guard-prec row: unchanged mod 3^K, same gate verdict.
    grow = row.get("alpha_hol_guard")
    if not _is_placeholder(grow):
        if not _int_list(grow, G) or \
           any((grow[j] - alpha[j]) % mod if K
               else grow[j] != alpha[j] for j in range(G)):
            errs.append("guard row changed mod 3^K: precision "
                        "unstable, do not export gate row")
        elif gate_check(grow, mode=row.get("mode", "exact"),
                        K=K)["verdict"][:4] != \
                gate_check(alpha, mode=row.get("mode", "exact"),
                           K=K)["verdict"][:4]:
            errs.append("guard row gate verdict differs")
    gate = gate_check(alpha, mode=row.get("mode", "exact"),
                      K=row.get("K"))
    notes.append(f"gate: {gate}")
    if not gate["verdict"].startswith("PASS"):
        errs.append(f"gate not certified: {gate['verdict']} "
                    f"{gate.get('reason', '')}")
    basis = exp.get("kernel_basis_hol_mod")
    full_basis = exp.get("kernel_basis_full_mod")
    d0 = exp.get("D0_log_row_mod")
    pmod = P ** prec if isinstance(prec, int) and prec >= 1 else mod
    if not _is_placeholder(basis):
        if not (isinstance(basis, list) and basis
                and all(_int_list(r, G) for r in basis)):
            errs.append("kernel_basis_hol_mod: nonempty rows length 7")
            basis = None
        else:
            notes.append(f"D0-kernel hol rows={len(basis)} "
                         "(not assumed = kerDim=3); combo search: "
                         f"{kernel_combo_search(basis)}")
    if not _is_placeholder(full_basis):
        if not (isinstance(full_basis, list) and full_basis
                and all(_int_list(r, 2 * G) for r in full_basis)):
            errs.append("kernel_basis_full_mod: nonempty rows length 14")
        else:
            if isinstance(basis, list) and basis and (
                    len(full_basis) != len(basis) or any(
                        (full_basis[i][j] - basis[i][j]) % pmod
                        for i in range(len(basis))
                        for j in range(G))):
                errs.append("kernel hol != full[:7] mod 3^prec: "
                            "STOP, basis convention collision")
            if _int_list(d0, 2 * G):
                bad = [i for i, r in enumerate(full_basis)
                       if sum(d0[j] * r[j] for j in range(2 * G))
                       % pmod]
                if bad:
                    errs.append(f"D0-orthogonality fails mod 3^prec "
                                f"for full kernel rows {bad} "
                                "(standard dot, stated basis order)")
    if not _is_placeholder(d0) and not _int_list(d0, 2 * G):
        errs.append("D0_log_row_mod must be length-14 ints")
    s = exp.get("D0_log_scaling_exponent")
    if not _is_placeholder(s) and not (isinstance(s, int) and s >= 0):
        errs.append("D0_log_scaling_exponent: int s>=0 "
                    "(exported = 3^s * true row)")
    # Combo coefficients must actually reproduce the named row:
    # exact coeffs mod 3^K, mod3 coeffs only mod 3.
    for field, cmod in (("combo_coeffs", mod),
                        ("combo_coeffs_mod3", P)):
        coeffs = row.get(field)
        if _is_placeholder(coeffs):
            continue
        if not isinstance(basis, list) or not basis:
            errs.append(f"{field} given but no hol kernel basis")
        elif not _int_list(coeffs, len(basis)) or any(
                (sum(coeffs[i] * basis[i][j]
                     for i in range(len(basis))) - alpha[j]) % cmod
                if (K or field.endswith("_mod3"))
                else sum(coeffs[i] * basis[i][j]
                         for i in range(len(basis))) != alpha[j]
                for j in range(G)):
            errs.append(f"{field} do not reproduce alpha_hol "
                        f"{'mod ' + str(cmod) if K or field.endswith('_mod3') else 'exactly'}")
    if "Stage-1" not in str(exp.get("membership", "")):
        errs.append("membership must carry Stage-1 label until "
                    "cond2/Route-B promotion")
    miss = completeness_missing(exp)
    notes.append("completeness: " + (
        "FULL_STAGE1_EXPORT shape (still not true-Ann)"
        if not miss else
        f"GATE_ONLY/incomplete, missing {miss}"))
    return errs, notes, gate


# ---------------------------------------------------------------- tests
def self_test():
    a = inv_W_series(9)
    assert a[:8] == [1, -2, 4, -10, 26, -70, 192, -534], a
    disks = disk_checksum()
    assert len(disks) == 5, disks  # y=0 pair, y=1 pair, y=2 ramified
    assert [d["known"] for d in disks if d["y_mod_p"] == 0] == [True, True]

    pad = lambda r: r + [0] * (G - len(r))
    # (a) alpha_0 unit passes, both modes, K=1 suffices.
    assert gate_check(pad([1, 5, -7]))["verdict"] == "PASS_ALPHA0_UNIT"
    assert gate_check(pad([2, 0, 0]), "mod", K=1)["verdict"] \
        == "PASS_ALPHA0_UNIT"
    # j0 counterexamples MUST fail (audit §3 rows, p=3).
    for bad in ([0, 1], [-3, 0, 1], [0, 3, 0, 1]):
        v = gate_check(pad(bad))
        assert v["verdict"] == "FAIL", (bad, v)
    # Polygon pass without unit alpha_0: v3(c_1)=1 linear term
    # dominates (pattern j0 cannot see; primitivity via alpha_3).
    v = gate_check(pad([3, 0, 0, 1]))
    assert v["verdict"] == "PASS_POLYGON" and v["winner_e"] == 1, v
    # Same row truncated mod 3^1: c_1 valuation uncertified.
    v = gate_check(pad([0, 1]), "mod", K=1)
    assert v["verdict"] == "UNCERTIFIED", v
    # [3,0,0,1] mod 3^2: v3(c_1)=1 < K certified, polygon passes.
    v = gate_check(pad([3, 0, 0, 1]), "mod", K=2)
    assert v["verdict"] == "PASS_POLYGON", v
    # Non-primitive row fails loudly, not silently rescaled.
    assert gate_check(pad([3, 6, 9]))["verdict"] == "FAIL"
    assert gate_check(pad([0, 3, 0]))["verdict"] == "FAIL"
    # Kernel combo search: functional zero vs nonzero.
    assert not kernel_combo_search([pad([0, 1]), pad([0, 0, 1])])["found"]
    hit = kernel_combo_search([pad([0, 1]), pad([1, 1])])
    assert hit["found"] and hit["row_mod3"][0] % 3 != 0
    # Export validation: good shape passes, j0 claim rejected.
    good = {"t": 8, "p": 3, "genus": 7, "membership": "Stage-1 D0-only",
            "named_gate_row": {"alpha_hol": pad([1, 0, 0]),
                               "mode": "mod", "K": 10}}
    errs, _, _ = validate_export(good)
    assert not errs, errs
    bad = dict(good, named_gate_row={"alpha_hol": pad([0, 0, 1]),
                                     "j0": 2, "mode": "exact"})
    errs, _, _ = validate_export(bad)
    assert any("j0" in e for e in errs), errs
    # --- extensions: tail bound, both disks, brute Newton audit
    a60 = inv_W_series(61)
    for row in (pad([1, 5, -7]), pad([0, 1]), pad([-3, 0, 1]),
                pad([3, 0, 0, 1]), [2, -1, 4, 0, 3, -5, 1]):
        cs = c_coeffs(row, 60, a60)
        for e, c in enumerate(cs, start=1):
            assert c == 0 or vp(c) >= -vp(e), (row, e, c)
        # P0- disk: a_i -> -a_i, c_e -> -c_e, valuations equal.
        cs_neg = c_coeffs(row, 60, [-x for x in a60])
        assert [vp(c) for c in cs] == [vp(c) for c in cs_neg]
    # Brute unique-minimum audit m=1..12 agrees with verdicts:
    # PASS rows have unique min at winner_e; FAIL counter-
    # examples exhibit a tie/beaten min at first_tie.m.
    for row, want in ((pad([1, 5, -7]), "PASS"),
                      (pad([3, 0, 0, 1]), "PASS"),
                      (pad([0, 1]), "FAIL"), (pad([-3, 0, 1]), "FAIL")):
        v = gate_check(row)
        assert v["verdict"].startswith(want), v
        cs = c_coeffs(row, 60, a60)
        vals = lambda m: [(vp(c) + e * m, e)
                          for e, c in enumerate(cs, start=1)
                          if c != 0]
        if want == "PASS":
            for m in range(1, 13):
                mn = min(x for x, _ in vals(m))
                assert [e for x, e in vals(m) if x == mn] == \
                    [v["winner_e"]], (row, m)
        else:
            m = v["first_tie"]["m"]
            mn = min(x for x, _ in vals(m))
            assert len([e for x, e in vals(m) if x == mn]) >= 2 \
                or mn < v["first_tie"]["winner_val"], (row, v)
    # Lift stability: mod-3^K verdicts survive +3^K perturbations.
    for k in range(-2, 3):
        assert gate_check([3 + 9 * k, 9 * k, 0, 1 + 9 * k, 0, 0, 0],
                          "mod", K=2)["verdict"] == "PASS_POLYGON"
        assert gate_check([1 + 3 * k, 3 * k, 0, 0, 0, 0, 0],
                          "mod", K=1)["verdict"] == "PASS_ALPHA0_UNIT"
    # Completeness: bare row is GATE_ONLY, never full export.
    assert completeness_missing(good), "bare row must be incomplete"
    # Synthetic FULL_STAGE1 shape fixture (shape test only,
    # NOT Coleman data): D0 row e_1, kernel row e_0, prec 2.
    full_exp = {
        "schema": "coleman_branchA_t8_p3/v1", "t": 8, "p": 3,
        "genus": 7, "model": "W^2=g_8(y)", "basis": "y^j dy/W",
        "basis_factor": 1, "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disks, "prec": 2, "guard_prec": 3,
        "sage_version": "synthetic-fixture",
        "selmer": {"kerDim": 3, "threshold": 5,
                   "provenance": PROVENANCE,
                   "log_pointer": "drafts/pari_20261219_t8_selmer_fast.log"},
        "D0_log_row_mod": [0, 1] + [0] * 12,
        "D0_log_scaling_exponent": 0,
        "kernel_basis_hol_mod": [pad([1])],
        "kernel_basis_full_mod": [[1] + [0] * 13],
        "membership": "Stage-1 D0-only",
        "named_gate_row": {"alpha_hol": pad([1]),
                           "alpha_full": [1] + [0] * 13,
                           "alpha_hol_guard": pad([1]),
                           "mode": "mod", "K": 2,
                           "combo_coeffs": [1]}}
    errs, notes, _ = validate_export(full_exp)
    assert not errs and not completeness_missing(full_exp), (errs, notes)
    # Each contract violation is rejected, not silently passed.
    import copy
    for mutate in (
            lambda e: e["named_gate_row"].update(combo_coeffs=[2]),
            lambda e: e["named_gate_row"].update(
                alpha_full=[1, 1] + [0] * 12),
            lambda e: e["named_gate_row"].update(
                alpha_hol_guard=pad([1, 1])),
            lambda e: e.update(D0_log_row_mod=[1] + [0] * 13),
            lambda e: e.update(selmer=dict(e["selmer"],
                                           provenance="GRH")),
            lambda e: e["named_gate_row"].update(nested={"j0": 1})):
        e2 = copy.deepcopy(full_exp); mutate(e2)
        errs, _, _ = validate_export(e2)
        assert errs, "contract violation not rejected"
    print("SELF-TEST PASS: series, disk checksum (#C8(F3)=5, gated=2 known), "
          "alpha0-unit, polygon, j0 counterexamples rejected, "
          "truncation soundness, combo search, export shape, "
          "tail bound, both-disk sign, brute Newton m=1..12, "
          "lift stability, GATE_ONLY vs FULL_STAGE1 completeness, "
          "combo/guard/D0-orthogonality/provenance rejection")


if __name__ == "__main__":
    if "--self-test" in sys.argv:
        self_test()
    elif "--example" in sys.argv:
        print(json.dumps(EXAMPLE_EXPORT, indent=2))
    elif "--owed" in sys.argv:
        print(OWED_DATA)
    elif len(sys.argv) in (2, 3) and \
            (len(sys.argv) == 2 or sys.argv[1] == "--strict"):
        strict = len(sys.argv) == 3
        with open(sys.argv[-1]) as f:
            exp = json.load(f)
        errs, notes, _gate = validate_export(exp)
        for n in notes:
            print(n)
        miss = completeness_missing(exp)
        if strict and miss:
            errs = errs + [f"INCOMPLETE under --strict, "
                           f"missing {miss}"]
        if errs:
            print("REJECT/FAIL:"); [print(" -", e) for e in errs]
            sys.exit(1)
        print("PASS: gate certified on named row"
              + ("; FULL_STAGE1_EXPORT shape" if not miss
                 else "; GATE_ONLY (incomplete export, see above)")
              + " (Stage-1 until membership promotion)")
    else:
        print(__doc__); print(OWED_DATA); sys.exit(2)
