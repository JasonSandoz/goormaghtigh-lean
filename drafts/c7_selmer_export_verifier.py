#!/usr/bin/env python3
"""Verifier for drafts/c7_selmer_export.json.

Spec: drafts/wall1_c7_selmer_pipeline.md section 8, target
F2KernelCert (drafts/wall2_selmer_bridge_design.md section 3):
ambientDim=18, localRows=18, kernelDim=fakeDim=1, M 18x18 over F2,
expected rank 17, ker = <d0>, d0 != 0, and the three identities
  M * kernelBasis = 0
  basisLeftInv * kernelBasis = 1
  kernelBasis * basisLeftInv + projComplement * M = I
checked exactly over F2 (bit-integer rows, no floats).

Usage:
  python3 drafts/c7_selmer_export_verifier.py [export.json]
  python3 drafts/c7_selmer_export_verifier.py --self-test
With no argument: verifies drafts/c7_selmer_export.json if it
exists, else runs the self-test only and says so. Exit 0 = pass,
1 = verification failure, 2 = usage / unreadable input.
This verifies finite data only; B1/B2a/B2b/B3 bridges and the
pairing formula stay labelled obligations, not checked here.

Friction footer:
- Slowed: export JSON does not exist yet and section 8 leaves
  key spellings / localWitnesses length (13 local rows vs 18
  stacked rows) ambiguous; verifier accepts camelCase and
  snake_case keys and warns instead of failing on witness count.
- Guessed: provenance/normalisation may be string or dict;
  rationals [num, den] decimal strings (ints also accepted).
- Rule that would help: export spec pins exact JSON key names
  and witness count before the exporter is written.
"""
import json
import sys
from fractions import Fraction
from pathlib import Path

AMBIENT, ROWS, KER = 18, 18, 1
DESCENT_PRIMES = [2, 3, 17, 30337082355658157]
ROW_LABELS = (["norm_sign", "norm_2", "norm_3", "norm_17", "norm_P"]
              + [f"loc2_{i}" for i in range(1, 7)]
              + [f"loc3_{i}" for i in range(1, 3)]
              + [f"loc17_{i}" for i in range(1, 3)]
              + [f"locP_{i}" for i in range(1, 4)])


# ---------- F2 linear algebra (rows as bit ints, col j = bit j) ----------
def to_bits(mat):
    return [sum(int(x) << j for j, x in enumerate(row)) for row in mat]


def rank_f2(mat):
    rows, r = to_bits(mat), 0
    ncols = len(mat[0]) if mat else 0
    for c in range(ncols):
        piv = next((i for i in range(r, len(rows)) if rows[i] >> c & 1), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        rows = [x ^ rows[r] if i != r and (x >> c & 1) else x
                for i, x in enumerate(rows)]
        r += 1
    return r


def kernel_f2(mat):
    """Basis of {x : M x = 0} as list of 0/1 column vectors."""
    ncols = len(mat[0]) if mat else 0
    rows, pivots, r = to_bits(mat), [], 0
    for c in range(ncols):
        piv = next((i for i in range(r, len(rows)) if rows[i] >> c & 1), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        rows = [x ^ rows[r] if i != r and (x >> c & 1) else x
                for i, x in enumerate(rows)]
        pivots.append(c)
        r += 1
    basis = []
    for free in (c for c in range(ncols) if c not in pivots):
        x = [0] * ncols
        x[free] = 1
        for i, pc in enumerate(pivots):
            if rows[i] >> free & 1:
                x[pc] = 1
        basis.append(x)
    return basis


def matmul_f2(a, b):
    bt = list(zip(*b)) if b else []
    return [[sum(x & y for x, y in zip(row, col)) % 2 for col in bt]
            for row in a]


def matvec_f2(a, x):
    return [sum(v & xi for v, xi in zip(row, x)) % 2 for row in a]


def identity(n):
    return [[int(i == j) for j in range(n)] for i in range(n)]


def add_f2(a, b):
    return [[x ^ y for x, y in zip(ra, rb)] for ra, rb in zip(a, b)]


# ---------- schema helpers ----------
def get(d, *names):
    for n in names:
        if isinstance(d, dict) and n in d:
            return d[n]
    return None


class Report:
    def __init__(self):
        self.errors, self.warnings, self.notes = [], [], []

    def err(self, msg):
        self.errors.append(msg)

    def warn(self, msg):
        self.warnings.append(msg)

    def note(self, msg):
        self.notes.append(msg)

    def check(self, cond, msg):
        if not cond:
            self.err(msg)
        return bool(cond)


def check_f2_matrix(rep, name, mat, nrows, ncols):
    if not rep.check(isinstance(mat, list) and len(mat) == nrows,
                     f"{name}: expected {nrows} rows, got "
                     f"{len(mat) if isinstance(mat, list) else type(mat).__name__}"):
        return False
    ok = True
    for i, row in enumerate(mat):
        if not (isinstance(row, list) and len(row) == ncols
                and all(x in (0, 1) and isinstance(x, int)
                        and not isinstance(x, bool) for x in row)):
            rep.err(f"{name}[{i}]: expected {ncols} entries in {{0,1}}")
            ok = False
    return ok


def check_rational_row(rep, name, row, ncols):
    if not (isinstance(row, list) and len(row) == ncols):
        rep.err(f"{name}: expected {ncols} rationals")
        return False
    ok = True
    for j, q in enumerate(row):
        try:
            if isinstance(q, (list, tuple)) and len(q) == 2:
                num, den = int(str(q[0])), int(str(q[1]))
                if den == 0:
                    raise ValueError("zero denominator")
                Fraction(num, den)
            elif isinstance(q, int) and not isinstance(q, bool):
                pass
            elif isinstance(q, str):
                Fraction(q)
            else:
                raise ValueError(f"bad rational {q!r}")
        except (ValueError, ZeroDivisionError) as e:
            rep.err(f"{name}[{j}]: {e}")
            ok = False
    return ok


# ---------- main verification ----------
def verify(data):
    rep = Report()
    if not rep.check(isinstance(data, dict), "top level must be a JSON object"):
        return rep

    prov = get(data, "provenance")
    rep.check(prov is not None, "missing provenance")
    if prov is not None:
        text = json.dumps(prov)
        for token in ("PARI", "CERTIFIED", "B2a"):
            if token not in text:
                rep.warn(f"provenance does not mention {token}")
    norm = get(data, "normalisation", "normalization") or (
        prov.get("normalisation") if isinstance(prov, dict) else None)
    if norm is None:
        rep.warn("no normalisation declaration (bare dim is not importable)")
    else:
        text = json.dumps(norm)
        for token in ("S-unit", "D0"):
            if token not in text:
                rep.warn(f"normalisation does not mention {token}")

    primes = get(data, "descentPrimes", "descent_primes")
    rep.check(primes == DESCENT_PRIMES,
              f"descentPrimes: expected {DESCENT_PRIMES}, got {primes}")

    dims = {k: get(data, k) for k in
            ("t", "fakeDim", "kerPsiDim", "selmerDim", "rank",
             "ambientDim", "localRows")}
    expected = {"t": 7, "fakeDim": 1, "kerPsiDim": 0, "selmerDim": 1,
                "rank": 1, "ambientDim": AMBIENT, "localRows": ROWS}
    for k, v in expected.items():
        if dims[k] is None:
            rep.warn(f"missing {k} (expected {v})")
        elif dims[k] != v:
            rep.err(f"{k}: expected {v}, got {dims[k]}")
    if None not in (dims["fakeDim"], dims["kerPsiDim"], dims["selmerDim"]):
        rep.check(dims["selmerDim"] == dims["fakeDim"] + dims["kerPsiDim"],
                  "selmerDim != fakeDim + kerPsiDim")
        rep.check(dims["fakeDim"] + dims["kerPsiDim"] <= 4,
                  "Exact-3 threshold fake+ker <= t-3 = 4 fails")

    coeffs = get(data, "ambientGeneratorCoeffs", "ambient_generator_coeffs")
    if coeffs is None:
        rep.err("missing ambientGeneratorCoeffs")
    elif rep.check(isinstance(coeffs, list) and len(coeffs) == AMBIENT,
                   f"ambientGeneratorCoeffs: expected {AMBIENT} rows"):
        for i, row in enumerate(coeffs):
            check_rational_row(rep, f"ambientGeneratorCoeffs[{i}]", row, 13)
        if all(isinstance(r, list) and len(r) == 13 for r in coeffs):
            rep.check(coeffs[0][0] in ([-1, 1], ["-1", "1"], -1, "-1")
                      and all(q in ([0, 1], ["0", "1"], 0, "0")
                              for q in coeffs[0][1:]),
                      "a0 must be -1 (torsion generator, pinned order)")

    cert = get(data, "kernelCert", "kernel_cert") or data
    M = get(cert, "localMatrix", "local_matrix")
    B = get(cert, "kernelBasis", "kernel_basis")
    L = get(cert, "basisLeftInv", "basis_left_inv")
    C = get(cert, "projComplement", "proj_complement")
    labels = get(cert, "rowLabels", "row_labels") or get(
        data, "rowLabels", "row_labels")
    if labels is None:
        rep.warn("missing rowLabels")
    elif labels != ROW_LABELS:
        rep.err(f"rowLabels: expected {ROW_LABELS}, got {labels}")

    okM = check_f2_matrix(rep, "localMatrix", M, ROWS, AMBIENT) \
        if M is not None else rep.err("missing kernelCert.localMatrix")
    okB = check_f2_matrix(rep, "kernelBasis", B, AMBIENT, KER) \
        if B is not None else rep.err("missing kernelCert.kernelBasis")
    okL = check_f2_matrix(rep, "basisLeftInv", L, KER, AMBIENT) \
        if L is not None else rep.err("missing kernelCert.basisLeftInv")
    okC = check_f2_matrix(rep, "projComplement", C, AMBIENT, ROWS) \
        if C is not None else rep.err("missing kernelCert.projComplement")

    d0 = get(data, "d0")
    if d0 is None:
        rep.err("missing d0 vector")
    elif not (isinstance(d0, list) and len(d0) == AMBIENT
              and all(x in (0, 1) for x in d0)):
        rep.err(f"d0: expected {AMBIENT} entries in {{0,1}}")
        d0 = None
    if d0 is not None:
        rep.check(any(d0), "d0 = 0: D0 anchor / unit decomposition wrong (N1/N2)")
        rep.check(d0[7:] == [0] * 11,
                  "d0 S-generator exponents (a7..a17) must be 0 mod 2 "
                  "(pipeline sec. 3); nonzero means basis/order mismatch")

    if okM:
        rk = rank_f2(M)
        ker = kernel_f2(M)
        rep.note(f"rank(M) = {rk}, dim ker(M) = {len(ker)}")
        rep.check(rk == 17, f"rank(M): expected 17, got {rk} "
                            "(<=16: beta span short / missing rows, N6)")
        rep.check(len(ker) == 1, f"dim ker(M): expected 1, got {len(ker)}")
        if d0 is not None:
            rep.check(matvec_f2(M, d0) == [0] * ROWS,
                      "d0 not in ker(M): pairing sign/formula, basis order, "
                      "or generator mismatch (pipeline bug, stop)")
            if len(ker) == 1:
                rep.check(ker[0] == d0, "ker(M) != <d0>")
        left = kernel_f2([list(col) for col in zip(*M)])
        rep.note(f"dim left ker(M) = {len(left)} (expect 1, reciprocity)")
        rep.check(len(left) == 1, "left kernel dim != 1")
        dep = get(data, "leftKernel", "left_kernel",
                  "leftKernelDependency", "dependencyVector")
        if dep is None:
            rep.warn("missing left-kernel dependency vector")
        elif isinstance(dep, list) and len(dep) == ROWS \
                and all(x in (0, 1) for x in dep):
            rep.check(any(dep) and matvec_f2(
                [list(col) for col in zip(*M)], dep) == [0] * AMBIENT,
                "leftKernel is not a nonzero left null vector of M")
        else:
            rep.err(f"leftKernel: expected {ROWS} entries in {{0,1}}")

    if okM and okB:
        rep.check(matmul_f2(M, B) == [[0] * KER for _ in range(ROWS)],
                  "identity 1 fails: localMatrix * kernelBasis != 0")
        if d0 is not None:
            rep.check([row[0] for row in B] == d0,
                      "kernelBasis column != d0")
    if okB and okL:
        rep.check(matmul_f2(L, B) == identity(KER),
                  "identity 2 fails: basisLeftInv * kernelBasis != 1")
        ones = [j for j, x in enumerate(L[0]) if x]
        rep.check(len(ones) == 1,
                  "basisLeftInv: expected unit vector at a d0 coordinate")
        if len(ones) == 1 and d0 is not None:
            rep.check(d0[ones[0]] == 1,
                      "basisLeftInv coordinate is not a 1 of d0")
    if okM and okB and okL and okC:
        rep.check(add_f2(matmul_f2(B, L), matmul_f2(C, M)) == identity(AMBIENT),
                  "identity 3 fails: kernelBasis*basisLeftInv + "
                  "projComplement*localMatrix != I")

    wit = get(data, "localWitnesses", "local_witnesses")
    if wit is None:
        rep.warn("missing localWitnesses")
    elif not isinstance(wit, list):
        rep.err("localWitnesses must be a list")
    else:
        if len(wit) not in (13, ROWS):
            rep.warn(f"localWitnesses: {len(wit)} entries, expected 13 "
                     "local rows (or 18 stacked rows); spec ambiguous")
        for i, w in enumerate(wit):
            if not isinstance(w, (dict, list)):
                rep.err(f"localWitnesses[{i}]: expected object or tuple")

    spans = get(data, "betaSpanDims", "beta_span_dims")
    if spans is None:
        rep.warn("missing betaSpanDims (expect 2:6, 3:2, 17:2, P:3)")
    else:
        want = {"2": 6, "3": 2, "17": 2, str(DESCENT_PRIMES[3]): 3}
        got = {str(k): v for k, v in spans.items()} \
            if isinstance(spans, dict) else {}
        if got != want:
            rep.err(f"betaSpanDims: expected {want}, got {spans}")
    iso = get(data, "isotropyChecks", "isotropy_checks")
    if iso is None:
        rep.warn("missing isotropyChecks")
    elif iso is not True and not (isinstance(iso, dict)
                                  and all(v is True for v in iso.values())):
        rep.err(f"isotropyChecks not all true: {iso}")
    mini = get(data, "minimalS", "minimal_s", "minimalSCheck")
    if mini is None:
        rep.warn("missing minimal-S cross-check (expect rank 14, ker <d0>)")
    return rep


# ---------- self-test ----------
def synthetic_export():
    """Full-size toy: M = I + e0-row-shift with ker <e0>, d0 = e0.
    Rows 1..17 are e1..e17, row 0 duplicates row 1: rank 17."""
    M = [[0] * AMBIENT for _ in range(ROWS)]
    for i in range(1, ROWS):
        M[i][i] = 1
    M[0][1] = 1
    d0 = [1] + [0] * (AMBIENT - 1)
    B = [[x] for x in d0]
    L = [d0[:]]
    # C*M must equal I + B*L = diag(0,1,...,1): C rows e_i (i>=1), row0 = 0
    C = [[0] * ROWS for _ in range(AMBIENT)]
    for i in range(1, AMBIENT):
        C[i][i] = 1
    coeffs = [[["0", "1"]] * 13 for _ in range(AMBIENT)]
    coeffs[0] = [["-1", "1"]] + [["0", "1"]] * 12
    return {
        "provenance": {"tool": "PARI/gp 2.15.4", "flags":
                       "field CERTIFIED, pairing THEORY-BRIDGE-B2a"},
        "normalisation": "S-unit ambient, S_fin=[2,3,17,P], D0 counted",
        "t": 7, "fakeDim": 1, "kerPsiDim": 0, "selmerDim": 1, "rank": 1,
        "ambientDim": AMBIENT, "localRows": ROWS,
        "descentPrimes": DESCENT_PRIMES,
        "ambientGeneratorCoeffs": coeffs,
        "kernelCert": {"localMatrix": M, "kernelBasis": B,
                       "basisLeftInv": L, "projComplement": C,
                       "rowLabels": ROW_LABELS},
        "d0": d0,
        "leftKernel": [1, 1] + [0] * 16,
        "localWitnesses": [{"v": 2, "y0": [0, 1]}] * 13,
        "betaSpanDims": {"2": 6, "3": 2, "17": 2,
                         str(DESCENT_PRIMES[3]): 3},
        "isotropyChecks": True,
        "minimalS": {"rank": 14},
    }


def self_test():
    failures = []

    def expect(name, cond):
        print(f"  {'ok' if cond else 'FAIL'}: {name}")
        if not cond:
            failures.append(name)

    print("self-test: F2 primitives")
    expect("rank identity", rank_f2(identity(4)) == 4)
    expect("kernel of [[1,1],[1,1]]", kernel_f2([[1, 1], [1, 1]]) == [[1, 1]])
    expect("matmul", matmul_f2([[1, 1]], [[1], [1]]) == [[0]])

    print("self-test: synthetic full-size export passes clean")
    good = synthetic_export()
    rep = verify(good)
    for e in rep.errors:
        print(f"    error: {e}")
    for w in rep.warnings:
        print(f"    warning: {w}")
    expect("no errors", not rep.errors)
    expect("no warnings", not rep.warnings)

    print("self-test: mutations are caught")
    import copy
    mut = copy.deepcopy(good)
    mut["kernelCert"]["localMatrix"][2][2] = 0
    expect("rank drop caught", bool(verify(mut).errors))
    mut = copy.deepcopy(good)
    mut["d0"] = [0] * AMBIENT
    expect("d0 = 0 caught", bool(verify(mut).errors))
    mut = copy.deepcopy(good)
    mut["kernelCert"]["projComplement"][1][1] = 0
    expect("proj identity caught", bool(verify(mut).errors))
    mut = copy.deepcopy(good)
    mut["descentPrimes"] = [2, 3, 17, 19]
    expect("wrong primes caught", bool(verify(mut).errors))
    mut = copy.deepcopy(good)
    mut["ambientGeneratorCoeffs"][3][0] = ["1", "0"]
    expect("zero denominator caught", bool(verify(mut).errors))
    mut = copy.deepcopy(good)
    del mut["kernelCert"]["kernelBasis"]
    expect("missing kernelBasis caught", bool(verify(mut).errors))

    print(f"self-test: {'PASS' if not failures else 'FAIL ' + str(failures)}")
    return 0 if not failures else 1


def main(argv):
    args = [a for a in argv[1:] if a != "--self-test"]
    if "--self-test" in argv or not args:
        default = Path(__file__).with_name("c7_selmer_export.json")
        if args or not default.exists():
            if not args and not default.exists():
                print(f"note: {default} does not exist yet; self-test only")
            return self_test()
        args = [str(default)]
    try:
        data = json.loads(Path(args[0]).read_text())
    except (OSError, json.JSONDecodeError) as e:
        print(f"cannot read {args[0]}: {e}")
        return 2
    rep = verify(data)
    for n in rep.notes:
        print(f"note: {n}")
    for w in rep.warnings:
        print(f"warning: {w}")
    for e in rep.errors:
        print(f"ERROR: {e}")
    print(f"{args[0]}: {'PASS' if not rep.errors else 'FAIL'} "
          f"({len(rep.errors)} errors, {len(rep.warnings)} warnings)")
    return 0 if not rep.errors else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
