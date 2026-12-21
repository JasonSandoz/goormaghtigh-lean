#!/usr/bin/env python3
"""Conforming Sage Coleman D0 re-export: C19 (t=19), Branch B, p=3.

Scope: this file only. No Lean/git/heavy CAS run by the author;
the CAS slot is the parent's (kind=sage on GitHub Actions).
First-line tuple: t=19, p=3, genus g=18, kerDim=6 vs
threshold=16 slack10, kerDimUpper=7 (GRH-conditional, cond1=1,
cond2=1 s=6 isoUsed=1, Stage-1 not true-Ann), gate=A2-unit
(A(2) = sum_{j<g} alpha_j 2^j not 0 mod 3, Branch B S-disk,
slice y = 20 mod 36), prec=12, guard_prec=20 (higher than the
legacy prec10/guard8 export; see below).

Why a re-export: drafts/coleman_t19_p3_logD0_export.json
predates drafts/coleman_export_contract.md (coleman_d0/v2) and
is non-conforming (contract section 7): guard=8 < prec=10,
negative log_scaling_exponents=[-4], legacy field shape, and
ortho_mod_ok=false. Adjudication
(drafts/c19_ortho_adjudication.md): the false flag is a
one-digit precision shortfall in kernel row 34 (dot = 3^9
exactly mod 3^10; all 35 dots 0 mod 3^9; gate row dot 0
mod 3^10) -- a precision-9 entry lifted mod 3^10 silently.
This script implements that sheet's section 3 requirements:

1. HIGHER PREC/GUARD, enforced: defaults prec=12,
   guard_prec=20, internal_guard=12 (working precisions
   24/32 vs legacy internal 18). --prec < 12 or
   --guard-prec < 20 or guard_prec <= prec is refused
   (exit 2): the -4 tail valuations plus kernel-division
   loss must be absorbed, and prec 10 with guard <= 10 is
   refused at review per the adjudication. --internal-guard
   is working digits only, exported under that name, never
   as the contract guard_prec (legacy collision).
2. PER-ENTRY PRECISION: padic_to_int_mod refuses to lift an
   entry whose absolute precision is < prec (raise, no
   export written) -- a lift past known precision is a
   refuse-to-emit, never a silent garbage digit.
3. ORTHO ASSERTED BEFORE WRITING: ortho_mod_ok and the
   worst dot valuation are recomputed from the exported
   integers; if ortho fails (or guard drift / no gate row),
   nothing is written and RESULT exits nonzero. The legacy
   producer wrote the file and printed RESULT exit=0 over a
   false flag; that shape is banned here.
4. SCALING sign fixed: D0_log_scaling_exponent
   s = max(0, -mv) >= 0, exported_row = 3^s * true_row,
   mv exported alongside (legacy shipped mv = -4 itself).
5. A_hol SELECTION: gate functional is A(2) on
   alpha_hol = alpha[:g] only (contract section 3, Branch B
   S-disk; b0 = 2A(2) mod 3 recomputed, not exported).
   A_full(2) is reported as a screen but never selects:
   a row passing only via its non-holomorphic tail is
   skipped. Named row normalised to A_hol(2) = 1 mod 3.
   Guard rerun at guard_prec must contain a row congruent
   to the named row mod 3^prec under the same
   normalisation; no match = STOP (basis drift), never
   rename a different row into the named row.
6. LEGACY CROSS-CHECK (reported, not fatal): adjudication
   acceptance expects gate row shape [1,0,...,0,c] with
   c = 28917 mod 3^5 (i.e. v3(c) >= 5) and A(2) = 1 mod 3.
   Exported as legacy_gate_row_check; drift there is a new
   adjudication, not a silent swap, but a valid gate row in
   a different kernel basis order is not failed on shape.

Model pins (contract section 0): W^2 = g_19(y) = 4*R_38(y)-3,
W = 2x+1, basis omega_j = y^j dy/W (j=0..17 holomorphic,
full length 2g=36), known points (y,W) = (0,1), (0,-1), inf,
basepoint D0 = (0,1) in (y,W). Sage traps pinned from
sage_logD0_t13.py / coleman_t14_export.py: scaled monic model
u=4X, W=4^t V, variable "x", HK = H.change_ring(Qp(3,
prec_int)) before coleman_integrals_on_basis,
omega_i = 2*4^(i+1-t) * Sage basis_i (per-index basis_factor
list, each a 3-adic unit), K(p)**int(...) never float
p**negative. D0 log via conjugate pair (0,-1)->(0,0) desk,
halved. Kernel = right_kernel of the 1x36 D0 log row; its
row count (legacy 35) is reported as-is, NOT assumed =
Selmer kerDim=6 (different objects, contract section 1).
Disks: #C19(F3)=3 affine -- known pair y=0, W=+-1 and the
ramified S-disk y=2, W=0; slice y=20 mod 36 lands in y=2
mod 3, so gate_disks = [S-disk] only. Same D0 data could
serve a Branch A t19 known-pair gate, but that needs its
own named row/gate_disks -- do not reuse this S-disk row.

A conforming export is FULL_STAGE1_EXPORT at best: Stage-1,
necessary-not-sufficient, until true-Ann intersection
promotes the row. Gate pass closes nothing by itself;
C19 stays GRH-conditional, isoUsed=1, quote kerDimUpper=7.
Refuses to overwrite an existing --out (no --force path);
default out is a NEW file, the legacy export is never
touched. RESULT line last on every exit path; missing
RESULT = failure regardless of exit code.

Dispatch: kind=sage, prec12/guard20/internal12 frozen,
inner cap1800 (legacy prec10 run cost 409.04s; working
precision 24/32 at genus 18 will cost more -- cap is the
parent's to freeze, do not silently extend). Acceptance:
RESULT exit=0 + JSON sha256 + validator recomputing all
dots from bytes (worst dot valuation named) + mutation;
missing RESULT = failure.

Usage (CAS slot is the parent's):
  python3 drafts/coleman_c19_reexport.py --self-test  # light
  ~/miniforge3/envs/sage/bin/python \
      drafts/coleman_c19_reexport.py \
      --prec 12 --guard-prec 20 --internal-guard 12 \
      --out drafts/coleman_c19_p3_logD0_export_v2.json
"""
import argparse
import json
import os
import sys
import time
from fractions import Fraction

T, P, G = 19, 3, 18
KERDIM, THR = 6, 16
MIN_PREC, MIN_GUARD_PREC = 12, 20
PROVENANCE = ("GRH-conditional; kerDim=6 kerDimUpper=7 thr=16 "
              "slack=10 cond1=1 cond2=1 s=6 isoUsed=1 "
              "Stage-1 not true-Ann")
DEFAULT_OUT = "drafts/coleman_c19_p3_logD0_export_v2.json"
LEGACY_GATE_C = 28917  # legacy gate row last entry, prec10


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

    mv = min valuation of the true row (legacy C19: -4).
    mv < 0: s = -mv. mv >= 0: s = 0. (Legacy shipped mv.)"""
    return max(0, -int(mv))


def vp_int(n, p=P):
    """p-adic valuation of an int; vp(0) = +inf as None."""
    if n == 0:
        return None
    v = 0
    while n % p == 0:
        n //= p
        v += 1
    return v


# ------------------------------------------------- A(2) gate selection
def a2_hol(row):
    """Gate functional A(2) mod 3 on alpha_hol = row[:g]."""
    return sum(row[j] * 2 ** j for j in range(G)) % P


def a2_full(row):
    """Screen only, never selects: A(2) over the full 2g row."""
    return sum(row[j] * 2 ** j for j in range(2 * G)) % P


def select_gate_row(kernel_full):
    """First basis row with A_hol(2) a 3-adic unit.

    Screens row[:G] only -- passing via the non-holomorphic
    tail never qualifies. Normalises A_hol(2) = 1 mod 3 by
    scale in {1, 2}. Returns dict or None (functional
    vanishes on the kernel: then no F_3 combination has
    A(2) a unit either)."""
    for i, row in enumerate(kernel_full):
        a2 = a2_hol(row)
        if a2 != 0:
            scale = 1 if a2 == 1 else 2  # inverse of a2 mod 3
            full = [scale * c for c in row]
            assert a2_hol(full) == 1
            return {"index": i, "scale": scale,
                    "alpha_full": full, "alpha_hol": full[:G]}
    return None


def match_guard_row(kernel_full_guard, alpha_full, prec):
    """Guard row congruent to the named row mod 3^prec.

    Same selection normalisation (A_hol(2) = 1 mod 3) applied
    to every guard kernel row; congruence on the full 2g
    row. Returns normalised guard full row or None = drift."""
    mod = P ** prec
    for row in kernel_full_guard:
        a2 = a2_hol(row)
        if a2 == 0:
            continue
        scale = 1 if a2 == 1 else 2
        cand = [scale * c for c in row]
        if all((cand[j] - alpha_full[j]) % mod == 0
               for j in range(2 * G)):
            return cand
    return None


def ortho_report(kernel_full, log_row_mod, prec):
    """(ok, worst_dot_valuation capped at prec) from bytes.

    Worst valuation is exported alongside the boolean so a
    3^9-style shortfall is priced in digits, not buried."""
    mod = P ** prec
    worst = prec
    for r in kernel_full:
        dot = sum(r[j] * log_row_mod[j]
                  for j in range(2 * G)) % mod
        v = vp_int(dot)
        worst = min(worst, prec if v is None else v)
    return worst >= prec, worst


# ------------------------------------------------------------ export
def build_export(prec, guard_prec, internal_guard, sage_version,
                 primary, guard_kernel_full):
    """Assemble the coleman_d0/v2 dict from computed data.

    primary: {log_row_mod, min_valuation, kernel_full_mod}
    at prec; guard_kernel_full: kernel rows at guard_prec.
    Pure function -- self-test drives it with synthetic rows."""
    kernel_full = primary["kernel_full_mod"]
    kernel_hol = [row[:G] for row in kernel_full]
    screen = [a2_hol(row) for row in kernel_full]
    screen_full = [a2_full(row) for row in kernel_full]
    sel = select_gate_row(kernel_full)
    mod = P ** prec
    ortho_ok, worst = ortho_report(
        kernel_full, primary["log_row_mod"], prec)
    if sel is None:
        named = None
        stable = False
        legacy_ok = False
        gate_status = ("NOT_CERTIFIED_FUNCTIONAL_ZERO: A(2) "
                       "functional = 0 on D0 kernel mod 3; no "
                       "A(2)-unit combination exists")
    else:
        guard_full = match_guard_row(guard_kernel_full,
                                     sel["alpha_full"], prec)
        stable = guard_full is not None
        combo = [0] * len(kernel_full)
        combo[sel["index"]] = sel["scale"]
        alpha_full_mod = [c % mod for c in sel["alpha_full"]]
        legacy_ok = (
            alpha_full_mod[0] % P == 1
            and all(c % P == 0 for c in alpha_full_mod[1:-1])
            and (alpha_full_mod[-1] - LEGACY_GATE_C) % (P ** 5) == 0
            and a2_hol(alpha_full_mod) == 1)
        named = {
            "alpha_hol": [c % mod for c in sel["alpha_hol"]],
            "alpha_full": alpha_full_mod,
            "alpha_hol_guard": ([c % (P ** guard_prec)
                                 for c in guard_full[:G]]
                                if stable else None),
            "c0": {}, "c0_guard": {},
            "mode": "mod", "K": prec,
            "combo_coeffs": combo,
            "basis_row_index": sel["index"],
            "normalisation": "A_hol(2) = 1 mod 3",
        }
        gate_status = ("PASS_A2_UNIT" if stable else
                       "UNCERTIFIED_GUARD_DRIFT: no guard-prec "
                       "kernel row congruent to named row "
                       "mod 3^prec; STOP, do not rename a row")
    return {
        "schema": "coleman_d0/v2",
        "t": T, "p": P, "genus": G,
        "branch": "B", "slice": "y = 20 mod 36",
        "model": "W^2 = g_19(y) = 4*R_38(y)-3, W=2x+1",
        "basis": "omega_j = y^j dy/W, j=0..35 full, "
                 "holomorphic = first 18",
        "basis_factor": basis_factors(),
        "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disks(),
        "gate_disks": ["S_disk_y2_W0_ramified"],
        "gate_disks_reason": "slice y=20 mod 36 lands only in "
                             "y=2 mod 3 (ramified S-disk, "
                             "w=W, b0=2A(2) mod 3 recomputed, "
                             "not exported); known y=0 pair is "
                             "slice-disjoint",
        "prec": prec, "guard_prec": guard_prec,
        "internal_guard": internal_guard,
        "sage_version": sage_version,
        "selmer": {"kerDim": KERDIM, "kerDimUpper": 7,
                   "threshold": THR,
                   "provenance": PROVENANCE,
                   "log_pointer":
                       "drafts/pari_20261219_c19_selmer_fast3.log",
                   "certify_log_pointer":
                       "GRH-conditional, bnfcertify not run "
                       "(C13 timeout precedent)"},
        "D0_log_row_mod": primary["log_row_mod"],
        "D0_log_scaling_exponent":
            scaling_exponent(primary["min_valuation"]),
        "D0_log_min_valuation": int(primary["min_valuation"]),
        "kernel_basis_full_mod": kernel_full,
        "kernel_basis_hol_mod": kernel_hol,
        "kernel_basis_c0_mod": {},
        "kernel_dim": len(kernel_full),
        "A2_hol_mod3_per_basis_row": screen,
        "A2_full_mod3_per_basis_row": screen_full,
        "A_hol_pass_rows": sum(v != 0 for v in screen),
        "A_full_pass_rows": sum(v != 0 for v in screen_full),
        "gate": "A2-unit",
        "ortho_mod_ok": ortho_ok,
        "ortho_worst_dot_valuation": worst,
        "named_gate_row": named,
        "gate_status": gate_status,
        "guard_stable": stable,
        "legacy_gate_row_check": legacy_ok,
        "legacy_export_pointer":
            "drafts/coleman_t19_p3_logD0_export.json "
            "(prec10/guard8, non-conforming, superseded "
            "only on conforming re-export PASS)",
        "membership": "Stage-1 D0-only until true-Ann "
                      "intersection; gate pass is "
                      "necessary-not-sufficient",
    }


def export_ok(exp):
    return (exp["named_gate_row"] is not None
            and exp["guard_stable"] and exp["ortho_mod_ok"])


# ------------------------------------------------------------ Sage part
def padic_to_int_mod(a, prec):
    """Lift to int mod 3^prec; refuse past known precision.

    The legacy defect was exactly this lift done silently at
    precision 9 for a prec-10 export."""
    if a.valuation() < 0:
        raise ValueError("negative-valuation entry reached "
                         "export; scaling bug, do not ship nulls")
    try:
        known = a.precision_absolute()
    except Exception:
        known = None
    if known is not None and known < prec:
        raise ValueError(
            f"entry known only to precision {known} < prec "
            f"{prec}; refusing to lift a garbage top digit "
            f"(raise internal_guard, do not emit)")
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
    assert len(raw) == 2 * G, f"basis length {len(raw)} != 36"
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
    ap.add_argument("--prec", type=int, default=12,
                    help=f"export precision, >= {MIN_PREC} "
                         f"(legacy 10 refused)")
    ap.add_argument("--guard-prec", type=int, default=20,
                    help=f"rerun precision, >= {MIN_GUARD_PREC} "
                         f"and > --prec")
    ap.add_argument("--internal-guard", type=int, default=12,
                    help="internal working digits only; NOT "
                         "the contract guard_prec")
    ap.add_argument("--out", default=DEFAULT_OUT)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    t_start = time.time()
    if args.self_test:
        return self_test()
    if not (args.guard_prec >= MIN_GUARD_PREC
            and args.guard_prec > args.prec >= MIN_PREC) \
            or args.internal_guard < 0:
        print(f"need guard_prec >= {MIN_GUARD_PREC} > prec "
              f">= {MIN_PREC}, internal_guard >= 0; legacy "
              f"prec10/guard8 shape refused")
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
    ok = export_ok(exp)
    a2 = (a2_hol(exp["named_gate_row"]["alpha_full"])
          if exp["named_gate_row"] else -1)
    if ok:
        with open(args.out, "w") as fh:
            json.dump(exp, fh, indent=2)
        print("wrote", args.out)
    else:
        # Assert-before-write: no file, no RESULT-pass shape.
        print(f"REFUSING to write {args.out}: "
              f"gate_status={exp['gate_status']} "
              f"ortho_ok={exp['ortho_mod_ok']} "
              f"worst_dot_valuation="
              f"{exp['ortho_worst_dot_valuation']} "
              f"guard_stable={exp['guard_stable']}")
    print(f"RESULT exit={0 if ok else 1} schema=coleman_d0/v2 "
          f"t=19 p=3 gate=A2-unit A2_hol_mod3={a2} GRH=1 "
          f"kernel_dim={exp['kernel_dim']} "
          f"A_hol_pass_rows={exp['A_hol_pass_rows']} "
          f"A_full_pass_rows={exp['A_full_pass_rows']} "
          f"gate_row={exp['named_gate_row']['basis_row_index'] if exp['named_gate_row'] else -1} "
          f"prec={args.prec} guard_prec={args.guard_prec} "
          f"internal_guard={args.internal_guard} "
          f"stable={int(exp['guard_stable'])} "
          f"ortho={int(exp['ortho_mod_ok'])} "
          f"worst_dot_val={exp['ortho_worst_dot_valuation']} "
          f"legacy_check={int(exp['legacy_gate_row_check'])} "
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
    # Disk table: #C19(F3)=3 affine, gated = ramified S-disk.
    ds = disks()
    assert len(ds) == 3, ds
    assert [(d["y_mod_p"], d["W_mod_p"]) for d in ds
            if d["known"]] == [(0, 1), (0, 2)]
    assert [(d["y_mod_p"], d["W_mod_p"]) for d in ds
            if d["ramified"]] == [(2, 0)]
    # Monic model + known points + basis factors are 3-adic units.
    coeffs = monic_coeffs()
    assert coeffs[-1] == 1 and len(coeffs) == 2 * T
    for (u, v) in ((0, 0), (0, -1)):
        X, V = Fraction(u, 4), Fraction(2 * v + 1, 4 ** T)
        assert V * V == sum(coeffs[i] * X ** i
                            for i in range(len(coeffs)))
    for num, den in basis_factors():
        assert num % P and den % P
    # Scaling fix: legacy mv=-4 -> s=+4, clamped at 0.
    assert [scaling_exponent(mv) for mv in (-4, -1, 0, 3)] \
        == [4, 1, 0, 0]
    # Legacy gate row shape passes A(2) and the legacy check
    # arithmetic: [1,0,...,0,28917], A_hol(2)=1 mod 3.
    legacy = [1] + [0] * 34 + [LEGACY_GATE_C]
    assert a2_hol(legacy) == 1 and a2_full(legacy) == 1
    assert (LEGACY_GATE_C - LEGACY_GATE_C) % (P ** 5) == 0
    # A_hol selection trap: row 0 with A_hol(2)=0 but passing
    # A_full(2) via the tail (alpha_18=1: 2^18=1 mod 3) must
    # be skipped; row 1 alpha_0=2 (A(2)=2) selected,
    # normalised by scale 2 to A(2)=1.
    trap = [0] * 18 + [1] + [0] * 17
    assert a2_hol(trap) == 0 and a2_full(trap) == 1
    good = [2] + [0] * 35
    sel = select_gate_row([trap, good])
    assert sel["index"] == 1 and sel["scale"] == 2
    assert a2_hol(sel["alpha_full"]) == 1
    assert select_gate_row([trap, [0, 1, 1] + [0] * 33]) is None
    # Guard match: congruent row found under normalisation;
    # drifted row (differs mod 3^prec) is not a match.
    prec = 2
    guard_row = [c + (9 if j == 1 else 0)
                 for j, c in enumerate(sel["alpha_full"])]
    assert match_guard_row([trap, guard_row],
                           sel["alpha_full"], prec) == guard_row
    drift = [1, 5] + [0] * 34
    assert match_guard_row([drift], sel["alpha_full"], prec) \
        is None
    # Ortho report prices the legacy defect shape: one row
    # with dot exactly 3^(prec-1) -> ok=False, worst=prec-1.
    ok, worst = ortho_report([[1] + [0] * 35],
                             [3 ** 9] + [0] * 35, 10)
    assert not ok and worst == 9
    ok, worst = ortho_report([[1] + [0] * 35],
                             [0] * 36, 10)
    assert ok and worst == 10
    # Synthetic full export shape (shape test only, NOT data):
    # D0 row e_1, kernel rows trap + e_0, mv=-4 -> s=4.
    primary = {"log_row_mod": [0, 1] + [0] * 34,
               "min_valuation": -4,
               "kernel_full_mod": [trap, [1] + [0] * 35]}
    exp = build_export(prec, 3, 12, "synthetic-fixture",
                       primary, [[1] + [0] * 35])
    assert exp["schema"] == "coleman_d0/v2"
    assert exp["branch"] == "B" and exp["gate"] == "A2-unit"
    assert exp["guard_prec"] > exp["prec"] >= 1
    assert exp["D0_log_scaling_exponent"] == 4
    assert exp["kernel_basis_hol_mod"] == \
        [r[:G] for r in exp["kernel_basis_full_mod"]]
    assert exp["kernel_basis_c0_mod"] == {}
    assert exp["named_gate_row"]["c0"] == {}
    assert exp["named_gate_row"]["combo_coeffs"] == [0, 1]
    assert exp["ortho_mod_ok"] and exp["guard_stable"]
    assert exp["ortho_worst_dot_valuation"] == prec
    assert export_ok(exp) and not _has_forbidden_key(exp)
    # Functional-zero, guard-drift, and ortho-fail exports
    # are not ok (main refuses to write any of them).
    exp0 = build_export(prec, 3, 12, "synthetic-fixture",
                        {"log_row_mod": [0, 1] + [0] * 34,
                         "min_valuation": 0,
                         "kernel_full_mod": [trap]},
                        [[1] + [0] * 35])
    assert exp0["named_gate_row"] is None and not export_ok(exp0)
    assert exp0["D0_log_scaling_exponent"] == 0
    expd = build_export(prec, 3, 12, "synthetic-fixture",
                        primary, [drift])
    assert not expd["guard_stable"] and not export_ok(expd)
    expo = build_export(10, 20, 12, "synthetic-fixture",
                        {"log_row_mod": [3 ** 9] + [0] * 35,
                         "min_valuation": -4,
                         "kernel_full_mod": [[1] + [0] * 35]},
                        [[1] + [0] * 35])
    assert not expo["ortho_mod_ok"] and not export_ok(expo)
    assert expo["ortho_worst_dot_valuation"] == 9
    print("self-test: disks (#C19(F3)=3, S-disk ramified), "
          "monic model, basis-factor units, scaling "
          "s=max(0,-mv) (legacy -4 -> +4), A_hol(2)-only "
          "selection (tail-passing trap skipped, normalised), "
          "guard match/drift, ortho worst-dot pricing "
          "(3^9 defect shape), v2 export shape, "
          "functional-zero/drift/ortho refusal all OK")
    print("RESULT exit=0 self_test=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
