#!/usr/bin/env python3
"""True-annihilator intersection prototype: Stage-1 Coleman + Stoll cond2.

Route A (Stoll bypass, drafts/coleman_true_ann_plan.md S1): a Stage-1 row
alpha annihilating log D0 is a true-Ann row *for the endgame slice* iff
  cond1: ker sigma subset <d0>   (exported kerSigmaDim / sigmaD0 != 0), and
  cond2: q(i(X)+Gamma) cap im sigma subset {0, sigma(d0)},
recomputed here from the halving export as  Y cap span(imSigmaBasis)
subset {0, sigmaD0}, pi2Gamma == {0, sigmaD0}, sigmaD0 in span, nonzero.
Then every rational endgame point lies in saturation(<D0>), so
F_alpha(P) = <alpha, log D0> * (index factor) = 0, while the gate
(alpha0 unit mod p, Branch A; A(2) != 0 mod 3, Branch B) forces
F_alpha(P) != 0.  Promotion is therefore a conjunction, never inherited
from either half alone.

Route B hook: intersect_ann(log_rows, p) computes ker of a stacked log
matrix over F_p (extra independent MW classes shrink Ann); dimension
counting alone never exhibits a gate row, so the gate functional is
re-evaluated on the intersected basis and reported, not assumed.

Ceiling: prototype only.  It verifies exported artefacts against each
other (orthogonality mod p^prec, ranks, gate, cond2 recomputation); it
does not recompute logs/halving, does not discharge GRH ambient
exhaustiveness (labels travel whole), and a PROMOTED verdict is
slice-true-Ann modulo the labelled theory fields (Stoll Thm 2.1
application, Coleman identification), not a closed curve/leaf.

Usage:  true_ann_intersection.py [--t 8] [--selftest]
RESULT line always printed; missing RESULT = failure.
"""
import argparse, itertools, json, os, sys
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))

# t -> (coleman export, stoll export); only curves with BOTH halves landed.
PAIRS = {
    7:  ("coleman_t7_p3_logD0_export.json", "stoll_q_c7_export.json"),
    8:  ("coleman_t8_p3_logD0_export_v2.json", "stoll_q_t8_export.json"),
    13: ("coleman_t13_p3_logD0_export.json", "stoll_q_c13_export.json"),
    19: ("coleman_t19_p3_logD0_export.json", "stoll_q_c19_export.json"),
}

# ---------- F2 helpers ----------
def span_f2(basis, n):
    out = set()
    for mask in range(1 << len(basis)):
        v = [0] * n
        for i, b in enumerate(basis):
            if mask >> i & 1:
                v = [x ^ y for x, y in zip(v, b)]
        out.add(tuple(v))
    return out

def rank_f2(rows):
    rows = [list(r) for r in rows]; rank = 0
    if not rows: return 0
    for c in range(len(rows[0])):
        piv = next((i for i in range(rank, len(rows)) if rows[i][c]), None)
        if piv is None: continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        for i in range(len(rows)):
            if i != rank and rows[i][c]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[rank])]
        rank += 1
    return rank

# ---------- F_p kernel (Route B intersection) ----------
def kernel_fp(rows, p, ncols):
    """Basis of {a in F_p^ncols : rows . a = 0} by Gauss-Jordan."""
    A = [[x % p for x in r] for r in rows]; piv_cols = []; r0 = 0
    for c in range(ncols):
        piv = next((i for i in range(r0, len(A)) if A[i][c] % p), None)
        if piv is None: continue
        A[r0], A[piv] = A[piv], A[r0]
        inv = pow(A[r0][c], -1, p)
        A[r0] = [x * inv % p for x in A[r0]]
        for i in range(len(A)):
            if i != r0 and A[i][c]:
                f = A[i][c]
                A[i] = [(a - f * b) % p for a, b in zip(A[i], A[r0])]
        piv_cols.append(c); r0 += 1
    free = [c for c in range(ncols) if c not in piv_cols]
    basis = []
    for f in free:
        v = [0] * ncols; v[f] = 1
        for i, c in enumerate(piv_cols):
            v[c] = (-A[i][f]) % p
        basis.append(v)
    return basis

def intersect_ann(log_rows, p, ncols):
    """Ann mod p = ker of stacked log rows. Returns (basis, dim)."""
    b = kernel_fp(log_rows, p, ncols)
    return b, len(b)

# ---------- artefact parsing (both Coleman schemas) ----------
def parse_coleman(d):
    if d.get("schema") == "coleman_d0/v2":
        return dict(t=d["t"], p=d["p"], genus=d["genus"], prec=d["prec"],
                    branch=d.get("branch"), log_row=d["D0_log_row_mod"],
                    kernel=d["kernel_basis_full_mod"],
                    kernel_dim=d["kernel_dim"],
                    gate_row=d["named_gate_row"]["alpha_full"],
                    gate_kind="alpha0-unit",
                    labels=d.get("membership", ""))
    return dict(t=d["t"], p=d["p"], genus=d["genus"], prec=d["prec"],
                branch="B", log_row=d["log_matrix_mod"][0],
                kernel=d["annihilator_rows_mod"],
                kernel_dim=d["kernel_dim"],
                gate_row=d["gate_row"]["coeffs_mod"],
                gate_kind="A(2)-mod3",
                labels=d.get("provenance", ""))

def gate_value(c, row):
    """Gate functional mod p on holomorphic truncation (first g coeffs)."""
    g, p = c["genus"], c["p"]; hol = row[:g]
    if c["gate_kind"] == "alpha0-unit":
        return hol[0] % p
    return sum(a * pow(2, j, p) for j, a in enumerate(hol)) % p  # A(2)

def analyse(t, coleman, stoll):
    c = parse_coleman(coleman); p, prec = c["p"], c["prec"]; mod = p ** prec
    n = len(c["log_row"])
    assert n == 2 * c["genus"], (n, c["genus"])
    # Stage-1 verification: kernel rows orthogonal to log D0 mod p^prec,
    # independent mod p, count matches exported kernel_dim.
    dots = [sum(a * b for a, b in zip(r, c["log_row"])) % mod
            for r in c["kernel"]]
    ortho = all(v == 0 for v in dots)
    def vp(x):
        v = 0
        while x and x % p == 0: x //= p; v += 1
        return prec if x == 0 else v
    ortho_vp = min((vp(v) for v in dots), default=prec)
    krank = rank_f2([[x % 2 for x in r] for r in c["kernel"]])  # sanity only
    # rank over F_p via kernel of transpose trick: use Gauss on rows mod p
    krank_p = n - len(kernel_fp(c["kernel"], p, n))
    gate = gate_value(c, c["gate_row"])
    gate_pass_rows = sum(1 for r in c["kernel"] if gate_value(c, r) != 0)
    # cond2 recomputation from halving export
    sig = stoll["sigma"]; Y = [tuple(y) for y in stoll["Y"]]
    amb = len(Y[0]); span = span_f2(sig["imSigmaBasis"], amb)
    sigma_d0 = tuple(sig["sigmaD0"]); zero = tuple([0] * amb)
    inter = set(Y) & span
    cond2 = inter <= {zero, sigma_d0}
    pi2_ok = {tuple(v) for v in sig["pi2Gamma"]} == {zero, sigma_d0}
    cond1 = (sig["kerSigmaDim"] == 0 and any(sigma_d0)
             and sigma_d0 in span)
    claimed = stoll.get("cond2")
    promoted = bool(ortho and gate != 0 and cond1 and cond2 and pi2_ok
                    and claimed is True)
    return dict(t=t, p=p, genus=c["genus"], kernel_dim=c["kernel_dim"],
                kernel_rows=len(c["kernel"]), ortho_mod=ortho, ortho_vp=ortho_vp,
                kernel_rank_fp=krank_p, gate_kind=c["gate_kind"],
                gate_value=gate, gate_pass_rows=gate_pass_rows,
                s=sig["s"], kerSigmaDim=sig["kerSigmaDim"],
                cond1=bool(cond1), cond2_recomputed=bool(cond2),
                cond2_claimed=claimed, pi2_ok=bool(pi2_ok),
                intersection_size=len(inter), promoted=promoted,
                grh_header=stoll["header"].get("grh"),
                provenance=stoll.get("provenanceFlags", []),
                coleman_labels=c["labels"])

def load(t):
    cf, sf = PAIRS[t]
    return (json.load(open(os.path.join(HERE, cf))),
            json.load(open(os.path.join(HERE, sf))))

def selftest():
    checks = []
    # Route B: extra independent log row shrinks Ann by exactly 1
    rows = [[1, 0, 2, 0], [0, 1, 0, 3]]
    b, dim = intersect_ann(rows, 5, 4); checks.append(("ann_dim", dim == 2))
    b2, dim2 = intersect_ann(rows + [[1, 1, 1, 1]], 5, 4)
    checks.append(("ann_shrinks", dim2 == 1))
    checks.append(("ann_ortho", all(
        sum(a * x for a, x in zip(r, v)) % 5 == 0
        for r in rows + [[1, 1, 1, 1]] for v in b2)))
    # gate hyperplane trap: large Ann can lie inside gate kernel
    trap = [[0, 1, 0], [0, 0, 1]]  # alpha0 = 0 on whole basis
    checks.append(("gate_trap", all(r[0] % 3 == 0 for r in trap)))
    # mutations on real t8 artefacts must kill promotion
    coleman, stoll = load(8)
    base = analyse(8, coleman, stoll)
    checks.append(("t8_promoted", base["promoted"]))
    import copy
    m = copy.deepcopy(stoll); m["Y"].append(m["sigma"]["imSigmaBasis"][0])
    # only a genuine mutation if that class is outside {0, sigmaD0}
    if tuple(m["sigma"]["imSigmaBasis"][0]) not in (
            tuple([0] * len(m["Y"][0])), tuple(m["sigma"]["sigmaD0"])):
        checks.append(("mut_cond2", not analyse(8, coleman, m)["promoted"]))
    m2 = copy.deepcopy(coleman)
    m2["named_gate_row"]["alpha_full"][0] = 3  # alpha0 no longer unit
    checks.append(("mut_gate", not analyse(8, m2, stoll)["promoted"]))
    m3 = copy.deepcopy(coleman); m3["kernel_basis_full_mod"][0][-1] += 1
    checks.append(("mut_ortho", not analyse(8, m3, stoll)["ortho_mod"]))
    m4 = copy.deepcopy(stoll); m4["cond2"] = False
    checks.append(("mut_claimed", not analyse(8, coleman, m4)["promoted"]))
    ok = all(v for _, v in checks)
    print("RESULT true_ann_intersection selftest=%d checks=%s"
          % (ok, ",".join("%s:%d" % (k, v) for k, v in checks)))
    return 0 if ok else 1

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=None)
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args()
    if a.selftest:
        return selftest()
    ts = [a.t] if a.t else sorted(PAIRS)
    for t in ts:
        if t not in PAIRS:
            print("RESULT true_ann_intersection t=%d promoted=0 "
                  "reason=no_paired_stage1_cond2_artefacts" % t); continue
        r = analyse(t, *load(t))
        print("RESULT true_ann_intersection t=%(t)d p=%(p)d genus=%(genus)d "
              "kernel_dim=%(kernel_dim)d ortho=%(ortho_mod)d ortho_vp=%(ortho_vp)d "
              "gate=%(gate_kind)s:%(gate_value)d gate_pass_rows=%(gate_pass_rows)d "
              "s=%(s)d kerSigmaDim=%(kerSigmaDim)d cond1=%(cond1)d "
              "cond2=%(cond2_recomputed)d pi2=%(pi2_ok)d "
              "promoted_slice_true_ann=%(promoted)d" % r)
        print("  labels: grh_header=%r provenance=%s coleman=%r"
              % (r["grh_header"], r["provenance"], r["coleman_labels"]))
    print("ceiling: slice promotion modulo labelled theory fields + GRH "
          "ambient labels; closes no curve/leaf, nothing uploadable")
    return 0

if __name__ == "__main__":
    sys.exit(main())
