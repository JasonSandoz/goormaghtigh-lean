#!/usr/bin/env python3
"""Generic verifier for schema-v2 Selmer exports.

Verifies JSON written by drafts/selmer_export_general.gp at any t
(Branch A/B, zone3 t=4/5), parameterised by the export's own fields
-- no hardcoded dims, primes, or kerDim (contrast the C7-specific
drafts/c7_selmer_export_verifier.py). Spec: zone3 design sec. 4
(drafts/zone3_t4_t5_export_design.md) generalised to all t.

Checked exactly (F2 bit arithmetic, Fraction rationals, no floats):
  schema/provenance/normalisation and certify-flag consistency
  (CERTIFIED / CERTIFIED-QUOTIENT / GRH-CONDITIONAL vs
  certifyMode/certifyResult; B2a/B2b/B3 labels present);
  t/genus/degree/threshold/expectedKerDim/kerDim/fakeDim/
  kerPsiDim/selmerDim/rankBound arithmetic;
  descentPrimes (prime, sorted, contains 2), modelBadPrimes,
  omittedModelBadPrimes = modelBad - descent, field-disc primes
  contained in S;
  ambientDim = t + |S_K| recomputed from betaSpanDims
  (span t-1 at 2, #dec-1 at odd v), row budget
  1+|S| norm rows + beta spans = ambientDim, rowLabels in order;
  ambientGeneratorCoeffs ambientDim x degree [num,den] string
  pairs, reduced, den > 0, a0 = -1;
  kernelCert shapes and the three F2KernelCert identities
    M*kernelBasis = 0
    basisLeftInv*kernelBasis = I
    kernelBasis*basisLeftInv + projComplement*M = I
  rank(M) = ambientDim-kerDim, leftKernelBasis annihilates M on
  the left with rank kerDim;
  d0 nonzero, S-generator coordinates zero, M*d0 = 0,
  kernelBasis*d0Coords = d0 (kerDim=1 forces d0Coords=[1]);
  localWitnesses: count per place = betaSpanDims, f(y0)
  recomputed exactly from y0 and t and matched to fY0, square
  certificate rechecked (valuation 0 and unit 1 mod 8 at 2,
  Legendre symbol 1 at odd v);
  isotropyChecks all true; minimalS size/rank/kerDim consistent
  (and present exactly when 3 is an unramified anchor in S).

Usage:
  python3 drafts/generic_selmer_verifier.py EXPORT.json [...]
  python3 drafts/generic_selmer_verifier.py --self-test
  ... --canonical            threshold=t-3, expectedKerDim=kerDim,
                             certifyMode=2, certifyResult=1,
                             omittedModelBadPrimes empty (errors,
                             not warnings)
  ... --expect-t T --expect-primes 2,3,23,282809
  ... --allow-over-threshold exploratory export (kerDim>threshold
                             reported, not an error)
Exit 0 = pass (warnings allowed), 1 = verification failure,
2 = usage / unreadable input.

This verifies finite exported data only. B1/B2a/B2b/B3 bridges,
the pairing formula, ambient-basis completeness, and class-group
certification itself stay labelled obligations / provenance
flags, not checked here; a PASS never upgrades a
GRH-CONDITIONAL export to unconditional.

Friction footer:
- Slowed: three exporter conventions (per-t C7/C13/C19 scripts
  vs general schema v2: leftKernel vs leftKernelBasis, rank vs
  rankBound, betaSpanDims dict vs matrix, null selmerDim when
  uncertified). This verifier accepts schema v2 only and fails
  loudly on v1 shapes rather than guessing -- per-t exports need
  their own verifiers or re-export via the general script.
- Guessed: omitted model-bad primes are a warning by default
  (269-style justified omission) and an error only under
  --canonical/--require-no-omitted; exploratory threshold=99
  exports pass with a warning so zero-slack failures still
  verify as matrices. fieldDisc is checked for prime support
  inside S, not recomputed from g_{2t} (no disc formula pinned
  in the export spec).
- Rule that would help: exporters state schema version and flag
  vocabulary in one place (general script header does; per-t
  scripts should adopt schema v2 verbatim), and verifier specs
  state which conditions are canonical-only vs always-on.
"""
import copy
import json
import re
import sys
from fractions import Fraction
from math import gcd
from pathlib import Path


# ---------- F2 linear algebra (rows as bit ints, col j = bit j) ----------
def to_bits(mat):
    return [sum(int(x) << j for j, x in enumerate(row)) for row in mat]


def rank_f2(mat):
    if not mat:
        return 0
    rows, r = to_bits(mat), 0
    ncols = len(mat[0])
    for c in range(ncols):
        piv = next((i for i in range(r, len(rows)) if rows[i] >> c & 1), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        rows = [x ^ rows[r] if i != r and (x >> c & 1) else x
                for i, x in enumerate(rows)]
        r += 1
    return r


def transpose(mat):
    return [list(col) for col in zip(*mat)] if mat else []


def matmul_f2(a, b):
    if not a:
        return []
    if not b:
        return [[] for _ in a]
    bt = transpose(b)
    return [[sum(x & y for x, y in zip(row, col)) % 2 for col in bt]
            for row in a]


def matvec_f2(a, x):
    return [sum(v & xi for v, xi in zip(row, x)) % 2 for row in a]


def identity(n):
    return [[int(i == j) for j in range(n)] for i in range(n)]


def add_f2(a, b):
    return [[x ^ y for x, y in zip(ra, rb)] for ra, rb in zip(a, b)]


def zeros(nrows, ncols):
    return [[0] * ncols for _ in range(nrows)]


# ---------- number helpers ----------
def is_prime(n):
    """Deterministic Miller-Rabin for n < 3.3e24 (first 13 prime
    bases); strong probable-prime test above that (P51-scale)."""
    if not isinstance(n, int) or isinstance(n, bool) or n < 2:
        return False
    small = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]
    for p in small:
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in small + [41]:
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def prime_divisors(n):
    """Distinct prime divisors by trial division to 1e6, then the
    remaining cofactor is reported whole (flagged by caller if it
    is composite-looking); field discs here factor over S primes
    already known, so this is a support check, not factoring."""
    n = abs(n)
    out = []
    p = 2
    while p * p <= n and p <= 10 ** 6:
        if n % p == 0:
            out.append(p)
            while n % p == 0:
                n //= p
        p += 1 if p == 2 else 2
    if n > 1:
        out.append(n)
    return out


def valuation_frac(q, p):
    if q == 0:
        return None
    v = 0
    num, den = abs(q.numerator), q.denominator
    while num % p == 0:
        num //= p
        v += 1
    while den % p == 0:
        den //= p
        v -= 1
    return v


def f_curve(y0, t):
    """f(y) = 1 + 4y + ... + 4y^(2t-1), exact Fraction."""
    deg = 2 * t - 1
    return 1 + 4 * sum(y0 ** i for i in range(1, deg + 1))


def is_square_qp(q, p):
    """q a Q_p square: even valuation and unit part 1 mod 8 (p=2)
    or Legendre symbol 1 (odd p). Export witnesses have v=0."""
    if q == 0:
        return False
    v = valuation_frac(q, p)
    if v % 2 != 0:
        return False
    unit = q / Fraction(p) ** v
    if p == 2:
        return (unit.numerator % 8) * pow(unit.denominator % 8, -1, 8) % 8 == 1
    a = (unit.numerator % p) * pow(unit.denominator % p, -1, p) % p
    return pow(a, (p - 1) // 2, p) == 1


# ---------- report / schema helpers ----------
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


def is_int(x):
    return isinstance(x, int) and not isinstance(x, bool)


def check_f2_matrix(rep, name, mat, nrows, ncols):
    if not rep.check(isinstance(mat, list) and len(mat) == nrows,
                     f"{name}: expected {nrows} rows, got "
                     f"{len(mat) if isinstance(mat, list) else type(mat).__name__}"):
        return False
    ok = True
    for i, row in enumerate(mat):
        if not (isinstance(row, list) and len(row) == ncols
                and all(is_int(x) and x in (0, 1) for x in row)):
            rep.err(f"{name}[{i}]: expected {ncols} entries in {{0,1}}")
            ok = False
    return ok


def check_f2_vector(rep, name, vec, n):
    ok = isinstance(vec, list) and len(vec) == n \
        and all(is_int(x) and x in (0, 1) for x in vec)
    if not ok:
        rep.err(f"{name}: expected {n} entries in {{0,1}}, got {vec!r:.120}")
    return ok


def parse_rational_pair(q):
    """Schema v2 coeff: [num, den] decimal strings. Returns
    Fraction or raises ValueError."""
    if not (isinstance(q, list) and len(q) == 2
            and all(isinstance(s, str) for s in q)):
        raise ValueError(f"expected [num, den] string pair, got {q!r:.80}")
    num, den = int(q[0]), int(q[1])
    if den <= 0:
        raise ValueError("denominator must be > 0")
    if gcd(abs(num), den) != 1:
        raise ValueError("fraction not reduced")
    return Fraction(num, den)


# ---------- main verification ----------
def verify(data, canonical=False, allow_over_threshold=False,
           expect_t=None, expect_primes=None, require_no_omitted=False):
    rep = Report()
    if not rep.check(isinstance(data, dict), "top level must be a JSON object"):
        return rep
    if data.get("schemaVersion") != 2:
        rep.err(f"schemaVersion: expected 2, got {data.get('schemaVersion')!r} "
                "(per-t v1 exports are not accepted; re-export schema v2)")
        return rep

    # --- provenance / normalisation / certify flags ---
    prov = data.get("provenance")
    if not rep.check(isinstance(prov, dict), "provenance must be an object"):
        prov = {}
    rep.check("PARI" in str(prov.get("tool", "")),
              f"provenance.tool must name PARI, got {prov.get('tool')!r}")
    rep.check(bool(prov.get("script")), "provenance.script missing")
    sha = str(prov.get("sha256", ""))
    # exporter writes the full sha256sum line "<hash>  <path>"
    if not re.match(r"^[0-9a-f]{64}\b", sha):
        rep.warn(f"provenance.sha256 not a sha256 hex digest: {sha!r:.80}")
    rep.check(bool(prov.get("date")), "provenance.date missing")
    cert_mode, cert_result = prov.get("certifyMode"), prov.get("certifyResult")
    rep.check(cert_mode in (0, 1, 2),
              f"provenance.certifyMode must be 0/1/2, got {cert_mode!r}")
    rep.check(is_int(cert_result),
              f"provenance.certifyResult must be an int, got {cert_result!r}")
    flags = str(prov.get("flags", ""))
    for token in ("B2a", "B2b", "B3"):
        rep.check(token in flags,
                  f"provenance.flags must label THEORY-BRIDGE-{token}")
    if cert_result == 1 and cert_mode == 2:
        want_flag = "CERTIFIED"
        rep.check("CERTIFIED" in flags and "GRH-CONDITIONAL" not in flags
                  and "CERTIFIED-QUOTIENT" not in flags,
                  "flags inconsistent with full certify (want CERTIFIED)")
    elif cert_result == 1:
        want_flag = "CERTIFIED-QUOTIENT"
        rep.check("CERTIFIED-QUOTIENT" in flags,
                  "flags inconsistent with quotient/external certify "
                  "(want CERTIFIED-QUOTIENT, units uncertified)")
    else:
        want_flag = "GRH-CONDITIONAL"
        rep.check("GRH-CONDITIONAL" in flags and "CERTIFIED" not in
                  flags.replace("GRH-CONDITIONAL", ""),
                  "flags inconsistent with uncertified class/units "
                  "(want GRH-CONDITIONAL, never CERTIFIED)")
        rep.warn("class/units GRH-CONDITIONAL: dim Sel conclusion "
                 "stays conditional")
    rep.note(f"certify flag: {want_flag} (mode={cert_mode}, "
             f"result={cert_result})")
    if canonical:
        rep.check(cert_mode == 2 and cert_result == 1,
                  "canonical export requires certifyMode=2, certifyResult=1")
    norm = str(data.get("normalisation", ""))
    for token in ("S-unit", "D0", "torsion not subtracted"):
        rep.check(token in norm,
                  f"normalisation must mention {token!r} (bare dim "
                  "is not importable)")

    # --- scalar fields ---
    t = data.get("t")
    if not rep.check(is_int(t) and t >= 3, f"t must be int >= 3, got {t!r}"):
        return rep
    if expect_t is not None:
        rep.check(t == expect_t, f"t: expected {expect_t}, got {t}")
    rep.check(isinstance(data.get("branch"), str) and data["branch"],
              "branch label missing")
    rep.check(data.get("genus") == t - 1,
              f"genus: expected {t-1}, got {data.get('genus')!r}")
    deg = 2 * t - 1
    rep.check(data.get("degree") == deg,
              f"degree: expected {deg}, got {data.get('degree')!r}")
    threshold = data.get("threshold")
    rep.check(is_int(threshold), f"threshold must be int, got {threshold!r}")
    ker = data.get("kerDim")
    if not rep.check(is_int(ker) and ker >= 0,
                     f"kerDim must be int >= 0, got {ker!r}"):
        return rep
    expected_ker = data.get("expectedKerDim")
    rep.check(expected_ker is None or is_int(expected_ker),
              f"expectedKerDim must be int or null, got {expected_ker!r}")
    if is_int(expected_ker):
        rep.check(ker == expected_ker,
                  f"kerDim {ker} != expectedKerDim {expected_ker} "
                  "(never round kerDim to expected)")
    for key in ("fakeDim", "selmerDim", "rankBound"):
        rep.check(data.get(key) == ker,
                  f"{key}: expected kerDim={ker}, got {data.get(key)!r} "
                  f"(under {want_flag} + B2b/B3)")
    rep.check(data.get("kerPsiDim") == 0,
              f"kerPsiDim: expected 0, got {data.get('kerPsiDim')!r}")
    rep.check("rank" not in data,
              "rank must not be exported as a value (rankBound only, B3)")
    if is_int(threshold):
        if ker > threshold and not allow_over_threshold:
            rep.err(f"kerDim {ker} > threshold {threshold}: Exact-3 "
                    "fails as computed (exploratory export? pass "
                    "--allow-over-threshold and label it non-canonical)")
        elif ker > threshold:
            rep.warn(f"kerDim {ker} > threshold {threshold}: "
                     "exploratory export, Exact-3 dead at this t")
        if threshold != t - 3:
            msg = (f"threshold {threshold} != t-3 = {t-3}: "
                   "non-canonical (exploratory) export")
            rep.err(msg) if canonical else rep.warn(msg)
    if canonical:
        rep.check(expected_ker == ker,
                  "canonical export requires expectedKerDim = kerDim")

    ambient = data.get("ambientDim")
    if not rep.check(is_int(ambient) and ambient > 0,
                     f"ambientDim must be positive int, got {ambient!r}"):
        return rep
    rep.check(data.get("localRows") == ambient,
              f"localRows: expected ambientDim={ambient} (square M), "
              f"got {data.get('localRows')!r}")
    rep.check(ker <= ambient, "kerDim > ambientDim")

    # --- primes / S set ---
    primes = data.get("descentPrimes")
    primes_ok = isinstance(primes, list) and bool(primes) \
        and all(is_int(p) for p in primes)
    if not rep.check(primes_ok, f"descentPrimes must be a list of ints, "
                                f"got {primes!r:.120}"):
        return rep
    rep.check(primes == sorted(set(primes)),
              "descentPrimes must be sorted and duplicate-free")
    rep.check(primes[0] == 2, "descentPrimes must contain 2 first")
    for p in primes:
        rep.check(is_prime(p), f"descent prime {p} is not prime")
    if expect_primes is not None:
        rep.check(primes == expect_primes,
                  f"descentPrimes: expected pinned S {expect_primes}, "
                  f"got {primes}")
    model_bad = data.get("modelBadPrimes")
    omitted = data.get("omittedModelBadPrimes")
    if rep.check(isinstance(model_bad, list)
                 and all(is_int(p) for p in model_bad),
                 "modelBadPrimes must be a list of ints"):
        for p in model_bad:
            rep.check(is_prime(p), f"model-bad prime {p} is not prime")
        want_omitted = sorted(set(model_bad) - set(primes))
        rep.check(omitted == want_omitted,
                  f"omittedModelBadPrimes: expected {want_omitted}, "
                  f"got {omitted}")
        if want_omitted:
            msg = (f"omitted model-bad primes {want_omitted}: omission "
                   "must be justified (269 rule) before import")
            if canonical or require_no_omitted:
                rep.err(msg)
            else:
                rep.warn(msg)
    disc_raw, index = data.get("fieldDisc"), data.get("index")
    try:
        disc = int(str(disc_raw))
        rep.check(disc != 0, "fieldDisc must be nonzero")
        support = prime_divisors(disc)
        # trial-division remainder may be a product of large S
        # primes; only flag support primes provably outside S
        outside = [p for p in support
                   if p not in primes and is_prime(p)]
        rep.check(not outside,
                  f"field-disc prime(s) {outside} not in descentPrimes: "
                  "S must contain all ramified primes")
        if any(p not in primes and not is_prime(p) for p in support):
            rep.warn("fieldDisc has a large cofactor not resolved "
                     "against S by trial division; check ramified "
                     "support in the CAS log")
    except (TypeError, ValueError):
        rep.err(f"fieldDisc must be an integer string, got {disc_raw!r}")
        disc = None
    rep.check(is_int(index) and index > 0,
              f"index must be positive int, got {index!r}")
    if 3 not in primes:
        rep.warn("3 not in S: no anchor prime, minimal-S cross-check "
                 "unavailable")

    # --- beta spans / row budget / ambient recomputation ---
    spans = data.get("betaSpanDims")
    spans_ok = isinstance(spans, dict) \
        and set(spans) == {str(p) for p in primes} \
        and all(is_int(v) and v >= 0 for v in spans.values())
    if not rep.check(spans_ok,
                     f"betaSpanDims must map each descent prime to a "
                     f"nonneg int, got {spans!r:.160}"):
        return rep
    rep.check(spans["2"] == t - 1,
              f"betaSpanDims[2]: expected t-1={t-1} (2 totally "
              f"ramified), got {spans['2']}")
    n_sk = 1 + sum(spans[str(p)] + 1 for p in primes if p != 2)
    rep.check(ambient == t + n_sk,
              f"ambientDim {ambient} != t+|S_K| = {t}+{n_sk} "
              "recomputed from betaSpanDims")
    local_total = sum(spans.values())
    rep.check(1 + len(primes) + local_total == ambient,
              f"row budget: 1+|S|+beta spans = "
              f"{1+len(primes)+local_total} != ambientDim {ambient}")
    iso = data.get("isotropyChecks")
    rep.check(isinstance(iso, dict)
              and set(iso) == {str(p) for p in primes}
              and all(v is True for v in iso.values()),
              f"isotropyChecks must be all true per descent prime, "
              f"got {iso!r:.160}")

    # --- ambient generator coefficients ---
    coeffs = data.get("ambientGeneratorCoeffs")
    if rep.check(isinstance(coeffs, list) and len(coeffs) == ambient,
                 f"ambientGeneratorCoeffs: expected {ambient} rows"):
        parsed = []
        for i, row in enumerate(coeffs):
            if not (isinstance(row, list) and len(row) == deg):
                rep.err(f"ambientGeneratorCoeffs[{i}]: expected "
                        f"{deg} [num,den] pairs")
                parsed.append(None)
                continue
            vals = []
            for j, q in enumerate(row):
                try:
                    vals.append(parse_rational_pair(q))
                except ValueError as e:
                    rep.err(f"ambientGeneratorCoeffs[{i}][{j}]: {e}")
                    vals.append(None)
            parsed.append(vals)
        if parsed and parsed[0] and all(v is not None for v in parsed[0]):
            rep.check(parsed[0][0] == -1
                      and all(v == 0 for v in parsed[0][1:]),
                      "a0 must be -1 (torsion generator, pinned order)")

    # --- kernel certificate matrices ---
    cert = data.get("kernelCert")
    if not rep.check(isinstance(cert, dict), "kernelCert must be an object"):
        return rep
    M, B = cert.get("localMatrix"), cert.get("kernelBasis")
    L, C = cert.get("basisLeftInv"), cert.get("projComplement")
    labels = cert.get("rowLabels")
    want_labels = ["norm_sign"] + [f"norm_{p}" for p in primes] + \
        [f"loc{p}_{k}" for p in primes
         for k in range(1, spans[str(p)] + 1)]
    rep.check(labels == want_labels,
              f"rowLabels mismatch: expected norm labels in S order "
              f"then loc<p>_<k> per betaSpanDims, got {labels!r:.200}")
    okM = check_f2_matrix(rep, "localMatrix", M, ambient, ambient) \
        if M is not None else rep.err("missing kernelCert.localMatrix")
    okB = check_f2_matrix(rep, "kernelBasis", B, ambient, ker) \
        if B is not None else rep.err("missing kernelCert.kernelBasis")
    okL = check_f2_matrix(rep, "basisLeftInv", L, ker, ambient) \
        if L is not None else rep.err("missing kernelCert.basisLeftInv")
    okC = check_f2_matrix(rep, "projComplement", C, ambient, ambient) \
        if C is not None else rep.err("missing kernelCert.projComplement")

    d0, d0coords = data.get("d0"), data.get("d0Coords")
    ok_d0 = check_f2_vector(rep, "d0", d0, ambient) \
        if d0 is not None else rep.err("missing d0")
    ok_coords = check_f2_vector(rep, "d0Coords", d0coords, ker) \
        if d0coords is not None else rep.err("missing d0Coords")
    if ok_d0:
        rep.check(any(d0), "d0 = 0: D0 anchor / unit decomposition wrong")
        rep.check(d0[t:] == [0] * (ambient - t),
                  "d0 S-generator coordinates (a_t..) must be 0 "
                  "(-z = uD0 * pi_2^2); nonzero means basis/order "
                  "mismatch")
    if ker == 1 and ok_coords:
        rep.check(d0coords == [1],
                  "kerDim=1 forces d0Coords=[1] (ker = <d0>)")

    if okM:
        rk = rank_f2(M)
        rep.note(f"t={t} ambientDim={ambient} rank(M)={rk} "
                 f"kerDim={ker} threshold={threshold}")
        rep.check(rk == ambient - ker,
                  f"rank(M): expected ambientDim-kerDim="
                  f"{ambient-ker}, got {rk} (beta span short / "
                  "missing rows, or kerDim misstated)")
        if ok_d0:
            rep.check(matvec_f2(M, d0) == [0] * ambient,
                      "d0 not in ker(M): pairing sign/formula, basis "
                      "order, or generator mismatch (pipeline bug, stop)")
    left = data.get("leftKernelBasis")
    ok_left = check_f2_matrix(rep, "leftKernelBasis", left, ambient, ker) \
        if left is not None else rep.err("missing leftKernelBasis")
    if okM and ok_left:
        rep.check(matmul_f2(transpose(M), left) == zeros(ambient, ker),
                  "leftKernelBasis does not annihilate M on the left "
                  "(M^T * leftKernelBasis != 0)")
        rep.check(rank_f2(left) == ker,
                  f"leftKernelBasis rank != kerDim {ker} "
                  "(reciprocity: left ker dim = ker dim, square M)")
    if okM and okB:
        rep.check(matmul_f2(M, B) == zeros(ambient, ker),
                  "identity 1 fails: localMatrix*kernelBasis != 0")
        rep.check(rank_f2(B) == ker, "kernelBasis columns dependent")
    if okB and okL:
        rep.check(matmul_f2(L, B) == identity(ker),
                  "identity 2 fails: basisLeftInv*kernelBasis != I")
    if okM and okB and okL and okC:
        rep.check(add_f2(matmul_f2(B, L), matmul_f2(C, M))
                  == identity(ambient),
                  "identity 3 fails: kernelBasis*basisLeftInv + "
                  "projComplement*localMatrix != I")
    if okB and ok_d0 and ok_coords:
        rep.check(matvec_f2(B, d0coords) == d0,
                  "kernelBasis*d0Coords != d0")

    # --- local witnesses: recompute f(y0) and square certificate ---
    wit = data.get("localWitnesses")
    if not rep.check(isinstance(wit, list),
                     "localWitnesses must be a list"):
        wit = []
    rep.check(len(wit) == local_total,
              f"localWitnesses: expected {local_total} (sum of "
              f"betaSpanDims), got {len(wit)}")
    per_v = {p: 0 for p in primes}
    for i, w in enumerate(wit):
        if not rep.check(isinstance(w, dict),
                         f"localWitnesses[{i}] must be an object"):
            continue
        v = w.get("v")
        if v not in per_v:
            rep.err(f"localWitnesses[{i}].v={v!r} not in descentPrimes")
            continue
        per_v[v] += 1
        y0_raw = w.get("y0")
        try:
            if not (isinstance(y0_raw, list) and len(y0_raw) == 2
                    and all(is_int(x) for x in y0_raw)
                    and y0_raw[1] != 0):
                raise ValueError(f"y0 must be [num, den] ints, den!=0, "
                                 f"got {y0_raw!r:.80}")
            y0 = Fraction(y0_raw[0], y0_raw[1])
        except ValueError as e:
            rep.err(f"localWitnesses[{i}]: {e}")
            continue
        fy = f_curve(y0, t)
        try:
            claimed = Fraction(str(w.get("fY0")))
        except (ValueError, ZeroDivisionError):
            rep.err(f"localWitnesses[{i}].fY0 unparsable: "
                    f"{w.get('fY0')!r:.80}")
            continue
        rep.check(claimed == fy,
                  f"localWitnesses[{i}] (v={v}, y0={y0}): fY0 "
                  f"{claimed} != recomputed f(y0) {fy}")
        rep.check(valuation_frac(fy, v) == 0,
                  f"localWitnesses[{i}] (v={v}, y0={y0}): "
                  f"valuation of f(y0) at {v} != 0")
        rep.check(is_square_qp(fy, v),
                  f"localWitnesses[{i}] (v={v}, y0={y0}): f(y0) is "
                  f"not a Q_{v} square (unit 1 mod 8 / Legendre 1 "
                  "fails); beta not in Im delta_v")
        cert_text = str(w.get("squareCertificate", ""))
        want_text = "1 mod 8" if v == 2 else "Legendre"
        rep.check(want_text in cert_text,
                  f"localWitnesses[{i}].squareCertificate must state "
                  f"{want_text!r}, got {cert_text!r:.80}")
    for p in primes:
        rep.check(per_v[p] == spans[str(p)],
                  f"localWitnesses at v={p}: expected "
                  f"betaSpanDims={spans[str(p)]}, got {per_v[p]}")

    # --- minimal-S cross-check ---
    mini = data.get("minimalS")
    anchor = 3 in primes and disc is not None and disc % 3 != 0
    if mini is None:
        rep.check(not anchor,
                  "minimalS null but 3 is an unramified anchor in S: "
                  "cross-check owed")
    elif rep.check(isinstance(mini, dict),
                   "minimalS must be an object or null"):
        size, mrk, mker = mini.get("size"), mini.get("rank"), \
            mini.get("kerDim")
        rep.check(all(is_int(x) for x in (size, mrk, mker)),
                  f"minimalS size/rank/kerDim must be ints, got {mini!r}")
        if all(is_int(x) for x in (size, mrk, mker)):
            rep.check(size - mrk == mker,
                      "minimalS size-rank != minimalS kerDim")
            rep.check(mker == ker,
                      f"minimalS kerDim {mker} != kerDim {ker}")
            if anchor:
                want_size = ambient - (spans["3"] + 1)
                rep.check(size == want_size,
                          f"minimalS size: expected {want_size} "
                          f"(drop #dec(3)={spans['3']+1} columns/rows), "
                          f"got {size}")
    return rep


# ---------- self-test ----------
def synthetic_export(t=4, ker=1, cert_mode=2, threshold=None):
    """Schema-v2 toy: S=[2,3], spans {2:t-1, 3:1}, M = diag(0_ker,
    I), B/L/C the matching projection certificate, d0 = e0,
    witnesses y0 even at v=2 (f=1 mod 8) and y0=0 at v=3."""
    primes = [2, 3]
    spans = {"2": t - 1, "3": 1}
    ambient = t + 1 + (spans["3"] + 1)  # t + |S_K|, |S_K| = 1+2
    assert 1 + len(primes) + sum(spans.values()) == ambient
    M = zeros(ambient, ambient)
    for i in range(ker, ambient):
        M[i][i] = 1
    B = [[int(i == j) for j in range(ker)] for i in range(ambient)]
    L = [[int(i == j) for j in range(ambient)] for i in range(ker)]
    C = zeros(ambient, ambient)
    for i in range(ker, ambient):
        C[i][i] = 1
    d0 = [1] + [0] * (ambient - 1)
    coeffs = [[["0", "1"]] * (2 * t - 1) for _ in range(ambient)]
    coeffs[0] = [["-1", "1"]] + [["0", "1"]] * (2 * t - 2)
    wit = []
    for k in range(spans["2"]):
        y0 = Fraction(2 * k)
        wit.append({"v": 2, "y0": [y0.numerator, y0.denominator],
                    "fY0": str(f_curve(y0, t)),
                    "squareCertificate": "valuation 0 and unit 1 mod 8"})
    wit.append({"v": 3, "y0": [0, 1], "fY0": str(f_curve(Fraction(0), t)),
                "squareCertificate": "valuation 0 and Legendre symbol 1"})
    cert_result = 1 if cert_mode else 0
    flag = {2: "CERTIFIED", 1: "CERTIFIED-QUOTIENT (h_K=1; units "
            "uncertified)", 0: "GRH-CONDITIONAL (bnfinit)"}[cert_mode]
    return {
        "schemaVersion": 2,
        "provenance": {
            "tool": "PARI/gp 2.15.4",
            "script": "drafts/selmer_export_general.gp",
            "sha256": "0" * 64 + "  drafts/selmer_export_general.gp",
            "date": "2026-12-19T11:17:05-08:00",
            "certifyMode": cert_mode, "certifyResult": cert_result,
            "flags": f"field EXACT (nfinit); class/units {flag}; "
                     "pairing rows THEORY-BRIDGE-B2a; fake=true "
                     f"{flag} via Cl_S[2]=0, THEORY-BRIDGE-B2b; "
                     "rankBound THEORY-BRIDGE-B3"},
        "normalisation": "odd-degree model X^2=f(y); S-unit ambient; "
                         "D0 counted; torsion not subtracted",
        "t": t, "branch": "zone3", "genus": t - 1, "degree": 2 * t - 1,
        "threshold": t - 3 if threshold is None else threshold,
        "expectedKerDim": ker, "kerDim": ker, "fakeDim": ker,
        "kerPsiDim": 0, "selmerDim": ker, "rankBound": ker,
        "ambientDim": ambient, "localRows": ambient,
        "descentPrimes": primes, "modelBadPrimes": [2, 3],
        "omittedModelBadPrimes": [], "fieldDisc": "-8", "index": 1,
        "ambientGeneratorCoeffs": coeffs,
        "kernelCert": {
            "localMatrix": M, "kernelBasis": B, "basisLeftInv": L,
            "projComplement": C,
            "rowLabels": ["norm_sign", "norm_2", "norm_3"]
            + [f"loc2_{k}" for k in range(1, spans["2"] + 1)]
            + ["loc3_1"]},
        "d0": d0, "d0Coords": [1] + [0] * (ker - 1),
        "leftKernelBasis": copy.deepcopy(B),
        "localWitnesses": wit, "betaSpanDims": spans,
        "isotropyChecks": {"2": True, "3": True},
        "minimalS": {"size": ambient - 2, "rank": ambient - 2 - ker,
                     "kerDim": ker},
    }


def self_test():
    failures = []

    def expect(name, cond):
        print(f"  {'ok' if cond else 'FAIL'}: {name}")
        if not cond:
            failures.append(name)

    print("self-test: F2 / number primitives")
    expect("rank identity", rank_f2(identity(4)) == 4)
    expect("matmul", matmul_f2([[1, 1]], [[1], [1]]) == [[0]])
    expect("is_prime 30337082355658157", is_prime(30337082355658157))
    expect("is_prime composite", not is_prime(30337082355658157 * 3))
    expect("f(0)=1 square everywhere",
           all(is_square_qp(f_curve(Fraction(0), 7), p)
               for p in (2, 3, 17)))
    expect("f(1) not Q2 square", not is_square_qp(f_curve(Fraction(1), 4), 2))

    print("self-test: synthetic schema-v2 exports pass")
    for name, data, kw in [
            ("t=4 ker=1 canonical", synthetic_export(4, 1), {"canonical": True}),
            ("t=5 ker=2 canonical", synthetic_export(5, 2), {"canonical": True}),
            ("t=8 ker=5", synthetic_export(8, 5), {}),
            ("GRH-conditional warns, passes",
             synthetic_export(4, 1, cert_mode=0), {}),
            ("exploratory threshold=99 warns, passes",
             synthetic_export(4, 1, threshold=99), {})]:
        rep = verify(data, **kw)
        for e in rep.errors:
            print(f"    error: {e}")
        expect(f"{name}: no errors", not rep.errors)
    rep = verify(synthetic_export(4, 1, cert_mode=0))
    expect("GRH export carries warning", bool(rep.warnings))
    rep = verify(synthetic_export(4, 1, threshold=99), canonical=True)
    expect("exploratory fails --canonical", bool(rep.errors))

    print("self-test: mutations are caught")
    good = synthetic_export(5, 2)

    def mutated(name, fn, **kw):
        mut = copy.deepcopy(good)
        fn(mut)
        expect(name, bool(verify(mut, **kw).errors))

    mutated("schemaVersion 1",
            lambda m: m.update(schemaVersion=1))
    mutated("flip localMatrix entry",
            lambda m: m["kernelCert"]["localMatrix"][3].__setitem__(3, 0))
    mutated("flip kernelBasis entry",
            lambda m: m["kernelCert"]["kernelBasis"][0].__setitem__(0, 0))
    mutated("flip basisLeftInv entry",
            lambda m: m["kernelCert"]["basisLeftInv"][0].__setitem__(1, 1))
    mutated("flip projComplement entry",
            lambda m: m["kernelCert"]["projComplement"][4].__setitem__(4, 0))
    mutated("flip d0 coordinate",
            lambda m: m["d0"].__setitem__(1, 1))
    mutated("d0 S-coordinate nonzero",
            lambda m: m["d0"].__setitem__(6, 1))
    mutated("d0 = 0", lambda m: m.update(d0=[0] * len(m["d0"])))
    mutated("flip d0Coords", lambda m: m.update(d0Coords=[0, 1]))
    mutated("leftKernelBasis not left kernel",
            lambda m: m["leftKernelBasis"][4].__setitem__(0, 1))
    mutated("kerDim misstated", lambda m: m.update(kerDim=1))
    mutated("fakeDim != kerDim", lambda m: m.update(fakeDim=3))
    mutated("rank value exported", lambda m: m.update(rank=2))
    mutated("expectedKerDim mismatch",
            lambda m: m.update(expectedKerDim=1))
    mutated("kerDim over threshold",
            lambda m: m.update(threshold=1))
    mutated("rowLabel renamed",
            lambda m: m["kernelCert"]["rowLabels"].__setitem__(1, "norm_5"))
    mutated("betaSpanDims at 2 wrong",
            lambda m: m["betaSpanDims"].update({"2": 3}))
    mutated("isotropy false",
            lambda m: m["isotropyChecks"].update({"3": False}))
    mutated("witness y0 changed (fY0 stale)",
            lambda m: m["localWitnesses"][0].update(y0=[2, 1]))
    mutated("witness fY0 changed",
            lambda m: m["localWitnesses"][0].update(fY0="5"))
    mutated("witness not a local square",
            lambda m: m["localWitnesses"].__setitem__(
                0, {"v": 2, "y0": [1, 1],
                    "fY0": str(f_curve(Fraction(1), 5)),
                    "squareCertificate": "valuation 0 and unit 1 mod 8"}))
    mutated("witness dropped", lambda m: m["localWitnesses"].pop())
    mutated("coeff zero denominator",
            lambda m: m["ambientGeneratorCoeffs"][2].__setitem__(0, ["1", "0"]))
    mutated("coeff unreduced",
            lambda m: m["ambientGeneratorCoeffs"][2].__setitem__(0, ["2", "4"]))
    mutated("a0 != -1",
            lambda m: m["ambientGeneratorCoeffs"][0].__setitem__(0, ["1", "1"]))
    mutated("omitted model-bad hidden",
            lambda m: m.update(modelBadPrimes=[2, 3, 269]))
    mutated("descent prime composite",
            lambda m: m.update(descentPrimes=[2, 9]))
    mutated("minimalS kerDim mismatch",
            lambda m: m["minimalS"].update(kerDim=1))
    mutated("minimalS missing with anchor",
            lambda m: m.update(minimalS=None))
    mutated("CERTIFIED flag on GRH export",
            lambda m: (m["provenance"].update(certifyMode=0,
                                              certifyResult=0)))
    mutated("B2a label dropped",
            lambda m: m["provenance"].update(
                flags=m["provenance"]["flags"].replace("B2a", "B2x")))
    mutated("normalisation dropped",
            lambda m: m.update(normalisation=""))
    expect("expect-t mismatch caught",
           bool(verify(good, expect_t=4).errors))
    expect("expect-primes mismatch caught",
           bool(verify(good, expect_primes=[2, 3, 23]).errors))
    expect("over-threshold allowed only when flagged",
           not verify({**copy.deepcopy(good), "threshold": 1},
                      allow_over_threshold=True).errors)

    print(f"self-test: {'PASS' if not failures else 'FAIL ' + str(failures)}")
    return 0 if not failures else 1


def main(argv):
    args, kw = [], {}
    i = 1
    while i < len(argv):
        a = argv[i]
        if a == "--self-test":
            return self_test()
        elif a == "--canonical":
            kw["canonical"] = True
        elif a == "--allow-over-threshold":
            kw["allow_over_threshold"] = True
        elif a == "--require-no-omitted":
            kw["require_no_omitted"] = True
        elif a == "--expect-t" and i + 1 < len(argv):
            i += 1
            try:
                kw["expect_t"] = int(argv[i])
            except ValueError:
                print(f"--expect-t needs an integer, got {argv[i]!r}")
                return 2
        elif a == "--expect-primes" and i + 1 < len(argv):
            i += 1
            try:
                kw["expect_primes"] = [int(x) for x in argv[i].split(",")]
            except ValueError:
                print(f"--expect-primes needs comma primes, got {argv[i]!r}")
                return 2
        elif a.startswith("--"):
            print(f"unknown option {a}")
            return 2
        else:
            args.append(a)
        i += 1
    if not args:
        print(__doc__.split("Usage:")[1].split("Exit 0")[0].strip())
        return 2
    status = 0
    for path in args:
        try:
            data = json.loads(Path(path).read_text())
        except (OSError, json.JSONDecodeError) as e:
            print(f"cannot read {path}: {e}")
            status = 2
            continue
        rep = verify(data, **kw)
        for n in rep.notes:
            print(f"note: {n}")
        for w in rep.warnings:
            print(f"warning: {w}")
        for e in rep.errors:
            print(f"ERROR: {e}")
        print(f"{path}: {'PASS' if not rep.errors else 'FAIL'} "
              f"({len(rep.errors)} errors, {len(rep.warnings)} warnings)")
        if rep.errors and status == 0:
            status = 1
    return status


if __name__ == "__main__":
    sys.exit(main(sys.argv))
