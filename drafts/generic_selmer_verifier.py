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
  stollSigma (when present) on the full kernel basis: note line
  prints sigmaCols=<s> kerDim=<kerDim> s=<s> (s = sigmaMatrix
  width), error unless sigmaCols = kerDim (s=1 <d0>-only exports
  make cond1/cond2 vacuous), rows = localDim, d0Coords len kerDim;
  d0 nonzero, S-generator coordinates zero, M*d0 = 0,
  kernelBasis*d0Coords = d0 (kerDim=1 forces d0Coords=[1]);
  localWitnesses: count per place = betaSpanDims, dispatched
  on family (absent family = legacy point, general exporter):
  point -- f(y0) recomputed exactly from y0 and t, matched to
  fY0, Q_v-square rechecked (even valuation; unit 1 mod 8 at
  2 / Legendre 1 at odd v), certificate text matched to the
  actual valuation; quadpair {d,a,b} / divpoly {coeffs} --
  exact shape (no y0/fY0: never fabricated), d nonsquare in
  Q_v, b != 0, P monic separable integer deg 3..6 (<=4 at 2
  under Hensel text, exporter Hensel cap; deg 3..6 at v=2
  under exact-component ideallog text, v=2 only), norm of
  f(a+b*sqrt(d)) resp. f mod P recomputed exactly and
  required Q_v-square, divpoly Hensel certificate re-searched
  when the search space is small (8^m / v^m bounded; skipped
  for exact-component text); the square-in-extension
  certificate itself stays exporter-asserted
  (ideallog/Hensel/exact-component) and is
  warned about, never silently upgraded; iso {poolExponents,
  poolLabels} -- F2 exponents over unique pool labels, not
  all zero, ALGEBRAIC-B2a warning, isoUsed/kerDimUpper/
  kerDimNoIsoRows/depUsed cross-checked when present, with
  kerDimNoIsoRows recomputed as ambientDim - rank(localMatrix
  minus iso-labelled rows), witnesses required in rowLabels
  order for that mapping (quote kerDimUpper, not bare kerDim,
  when iso rows are used);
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
- Friction (2026-12-19 swarm2 3/10, family witnesses): C13
  export (4 quadpair + 11 divpoly of 38, no y0/fY0) could not
  verify at all; point-only parsing also rejected honest
  even-valuation point certificates. Slowed: three witness
  dialects (general exporter: no family key; C7: family, iso
  without squareCertificate; C13: family + certificate) and
  the extension-square certificates (ideallog/Hensel at huge
  v) are not light-recomputable in pure Python. Guessed:
  exact shape + recomputed norm-square necessary condition +
  bounded Hensel re-search + aggregate exporter-asserted
  warning is the honest strictness level; unknown keys/families
  error loudly. Rule: exporters emit family always, and a
  machine-checkable square certificate (sqrt coeffs mod v^k)
  if verifier-side rechecking beyond the norm is ever wanted.
- Friction (2026-12-19 swarm4 1/10, C13 FAIL adjudication): the
  6 errors (3 v=3 divpoly witnesses, drafts/c13_verify_report.md)
  were this verifier's bug, not the exporter's: f_quad looped
  range(1,2t-1) and divpoly used f_coeffs=[1]+[4]*(2t-2), both
  dropping the top term 4y^(2t-1) of f=1+4*sum_{i=1}^{2t-1} y^i
  (exporter fcurve, c13_selmer_fast_json.gp:59, filters on
  issquareQp(resultant(P,f mod P)) + henselSquareCert before
  accepting). With correct f all 12 divpoly + 3 quadpair C13
  witnesses pass norm-square + Hensel; the 3 named witnesses
  fail only under truncated f. Fixed both sites, retuned the
  t=5 divpoly self-test fixture (it had been fit to truncated
  f), added top-term regression pins. No exporter fix owed.
  Slowed: point path (f_curve, correct) vs quad/div paths
  (truncated) disagreed silently; most witnesses passed even
  truncated, masking it. Rule: one shared f-coeffs helper for
  all families, pinned by an f(1)=1+4(2t-1) style test.
- Friction (2026-12-20 swarm11 8/10, sigmaCols note): the
  sigmaCols=kerDim assert already failed t6 v2 (s=1) and passed
  v3 (s=3), but neither run printed s, so logs alone could not
  show which width was checked (stale t6_v2_verify.log PASS
  predates the assert). Slowed: s is spelled three ways across
  drafts (sigmaCols / s / sigmaMatrix cols). Guessed: one note
  line carrying all three spellings, emitted before the assert
  so FAIL logs show it too. Rule: gate asserts print the gated
  quantities in the note line, not only in the error text.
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


def ker_dim_without_rows(mat, drop_idx, ambient):
    """ambient - rank_F2(mat minus rows in drop_idx): the Step-0
    kerDimNoIsoRows recomputation (swarm116_c19_iso_step0)."""
    drop = set(drop_idx)
    return ambient - rank_f2([row for i, row in enumerate(mat)
                              if i not in drop])


def sensitive_iso_flip_col(kernel_basis):
    """First column j whose kernelBasis row is nonzero. Flipping
    an iso row there is rank-sensitive when the iso row lies in
    the non-iso row span (C19: col 0; cols 19..51 are vacuous
    because kernelBasis rows there are zero). None if kerDim=0."""
    return next((j for j, row in enumerate(kernel_basis)
                 if any(row)), None)


def first_essential_row(mat, drop_idx, ambient):
    """First non-dropped row whose deletion drops rank (raises
    ker_dim_without_rows by 1); deleting a redundant row is a
    vacuous mutation (C19: only 14/51 non-iso rows essential)."""
    base = ker_dim_without_rows(mat, drop_idx, ambient)
    return next((i for i in range(len(mat)) if i not in drop_idx
                 and ker_dim_without_rows(
                     mat, list(drop_idx) + [i], ambient) == base + 1),
                None)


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


def parse_int_pair(q):
    """Witness rational: [num, den] ints as numerator()/
    denominator() emit them (den > 0, reduced). Returns Fraction
    or raises ValueError."""
    if not (isinstance(q, list) and len(q) == 2
            and all(is_int(x) for x in q)):
        raise ValueError(f"expected [num, den] int pair, got {q!r:.80}")
    num, den = q
    if den <= 0:
        raise ValueError("denominator must be > 0")
    if gcd(abs(num), den) != 1:
        raise ValueError("fraction not reduced")
    return Fraction(num, den)


def f_quad(a, b, d, t):
    """f(a + b*sqrt(d)) = U + V*sqrt(d), exact Fractions."""
    U, V = Fraction(1), Fraction(0)
    pu, pv = Fraction(1), Fraction(0)
    for _ in range(1, 2 * t):  # powers 1..2t-1, incl. top 4y^(2t-1)
        pu, pv = pu * a + pv * b * d, pu * b + pv * a
        U += 4 * pu
        V += 4 * pv
    return U, V


def poly_mod(coeffs, P):
    """coeffs mod monic P, ascending Fraction lists, deg < deg P."""
    m = len(P) - 1
    r = [Fraction(c) for c in coeffs] + [Fraction(0)] * m
    for k in range(len(r) - 1, m - 1, -1):
        if r[k]:
            c = r[k]
            for i in range(m + 1):
                r[k - m + i] -= c * P[i]
    return r[:m]


def poly_resultant(P, R):
    """Resultant of ascending-coeff polys via Sylvester det
    (degrees <= 6 here, exact Fractions)."""
    P = [Fraction(c) for c in P]
    R = [Fraction(c) for c in R]
    while len(P) > 1 and P[-1] == 0:
        P.pop()
    while len(R) > 1 and R[-1] == 0:
        R.pop()
    if all(c == 0 for c in P) or all(c == 0 for c in R):
        return Fraction(0)
    m, n = len(P) - 1, len(R) - 1
    if m == 0:
        return P[0] ** n
    if n == 0:
        return R[0] ** m
    size = m + n
    M = [[Fraction(0)] * size for _ in range(size)]
    for i in range(n):
        for j in range(m + 1):
            M[i][i + j] = P[m - j]
    for i in range(m):
        for j in range(n + 1):
            M[n + i][i + j] = R[n - j]
    out = Fraction(1)
    for c in range(size):
        piv = next((i for i in range(c, size) if M[i][c]), None)
        if piv is None:
            return Fraction(0)
        if piv != c:
            M[c], M[piv] = M[piv], M[c]
            out = -out
        out *= M[c][c]
        for i in range(c + 1, size):
            fac = M[i][c] / M[c][c]
            for j in range(c, size):
                M[i][j] -= fac * M[c][j]
    return out


def hensel_square_cert(P, R, p, cap=200000):
    """Exporter henselSquareCert replica: some integer s, deg <
    deg P, coeffs in [0, mod0), with s^2 = R mod P coefficientwise
    mod mod0 (8 at p=2 else p) and resultant(P, s) not 0 mod p.
    Returns True/False, or None when mod0^m exceeds cap (huge v:
    exporter search is early-exit, not light-recomputable)."""
    m = len(P) - 1
    mod0 = 8 if p == 2 else p
    if mod0 ** m > cap:
        return None
    for code in range(mod0 ** m):
        s, tmp = [], code
        for _ in range(m):
            s.append(tmp % mod0)
            tmp //= mod0
        if poly_resultant(P, s) % p == 0:
            continue
        sq = [0] * (2 * m - 1)
        for i in range(m):
            for j in range(m):
                sq[i + j] += s[i] * s[j]
        diff = poly_mod(sq, P)
        if all((diff[i] - R[i]) % mod0 == 0 for i in range(m)):
            return True
    return False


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

    # --- stollSigma must be on the FULL kernel basis (s=kerDim);
    # Bmat=<d0> exports (s=1, t4/t5/t6/t8 v2) make cond1/cond2 vacuous.
    ss = data.get("stollSigma")
    if isinstance(ss, dict):
        sm = ss.get("sigmaMatrix")
        if rep.check(isinstance(sm, list) and bool(sm)
                     and all(isinstance(r, list) for r in sm),
                     "stollSigma.sigmaMatrix must be a nonempty matrix"):
            widths = [len(r) for r in sm]
            # s = sigma width; ragged rows have no single s
            s = widths[0] if len(set(widths)) == 1 else None
            # note before the assert so PASS and FAIL logs both
            # show sigmaCols/kerDim/s (stale PASS logs predate it)
            rep.note(f"stollSigma sigmaCols={s} kerDim={ker} s={s}"
                     + ("" if s is not None
                        else f" (ragged row widths {widths})"))
            rep.check(all(len(r) == ker for r in sm),
                      f"stollSigma.sigmaMatrix cols "
                      f"{widths} != kerDim {ker}: "
                      "sigma not on full kernel basis (cond1/cond2 vacuous)")
            rep.check(len(sm) == ss.get("localDim"),
                      "stollSigma.sigmaMatrix rows != localDim")
        dc = ss.get("d0Coords")
        rep.check(isinstance(dc, list) and len(dc) == ker,
                  f"stollSigma.d0Coords len != kerDim {ker}")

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

    # --- local witnesses: family dispatch (point/quadpair/
    # divpoly/iso; absent family = legacy point) ---
    wit = data.get("localWitnesses")
    if not rep.check(isinstance(wit, list),
                     "localWitnesses must be a list"):
        wit = []
    rep.check(len(wit) == local_total,
              f"localWitnesses: expected {local_total} (sum of "
              f"betaSpanDims), got {len(wit)}")
    per_v = {p: 0 for p in primes}
    fam_counts = {"point": 0, "quadpair": 0, "divpoly": 0, "iso": 0}
    # exact key sets per family: no fabricated y0/fY0 on divisor
    # or iso rows, no silent extra fields (fail loudly, schema v2)
    fam_keys = {
        "point": {"v", "family", "y0", "fY0", "squareCertificate"},
        "quadpair": {"v", "family", "d", "a", "b", "squareCertificate"},
        "divpoly": {"v", "family", "coeffs", "squareCertificate"},
        "iso": {"v", "family", "poolExponents", "poolLabels",
                "squareCertificate"},
    }
    for i, w in enumerate(wit):
        if not rep.check(isinstance(w, dict),
                         f"localWitnesses[{i}] must be an object"):
            continue
        v = w.get("v")
        if v not in per_v:
            rep.err(f"localWitnesses[{i}].v={v!r} not in descentPrimes")
            continue
        per_v[v] += 1
        fam = w.get("family", "point")
        if fam not in fam_counts:
            rep.err(f"localWitnesses[{i}].family={fam!r} unknown "
                    "(point/quadpair/divpoly/iso only)")
            continue
        fam_counts[fam] += 1
        keys = set(w)
        # legacy point (general exporter) and C7 iso omit one key
        allowed = fam_keys[fam]
        required = allowed - {"family"} if fam == "point" else \
            allowed - ({"squareCertificate"} if fam == "iso" else set())
        if not (required <= keys <= allowed):
            rep.err(f"localWitnesses[{i}] family={fam}: keys "
                    f"{sorted(keys)} != expected {sorted(allowed)} "
                    "(no y0/fY0 on quadpair/divpoly/iso rows)")
            continue
        cert_text = str(w.get("squareCertificate", ""))
        if fam == "point":
            try:
                y0 = parse_int_pair(w.get("y0"))
            except ValueError as e:
                rep.err(f"localWitnesses[{i}].y0: {e}")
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
            rep.check(is_square_qp(fy, v),
                      f"localWitnesses[{i}] (v={v}, y0={y0}): f(y0) "
                      f"is not a Q_{v} square (even valuation + unit "
                      "1 mod 8 / Legendre 1 fails); beta not in "
                      "Im delta_v")
            if valuation_frac(fy, v) == 0:
                want_text = "1 mod 8" if v == 2 else "Legendre"
                rep.check(want_text in cert_text,
                          f"localWitnesses[{i}].squareCertificate "
                          f"must state {want_text!r} (valuation 0), "
                          f"got {cert_text!r:.80}")
            else:
                rep.check("even valuation" in cert_text,
                          f"localWitnesses[{i}].squareCertificate "
                          "must state 'even valuation' (valuation "
                          f"{valuation_frac(fy, v)} != 0), got "
                          f"{cert_text!r:.80}")
        elif fam == "quadpair":
            d = w.get("d")
            if not rep.check(is_int(d) and d != 0,
                             f"localWitnesses[{i}].d must be a "
                             f"nonzero int, got {d!r}"):
                continue
            rep.check(not is_square_qp(Fraction(d), v),
                      f"localWitnesses[{i}] (v={v}): d={d} is a "
                      f"Q_{v} square, not a quad pair")
            try:
                a, b = parse_int_pair(w.get("a")), \
                    parse_int_pair(w.get("b"))
            except ValueError as e:
                rep.err(f"localWitnesses[{i}] quadpair a/b: {e}")
                continue
            rep.check(b != 0,
                      f"localWitnesses[{i}] quadpair b=0: degenerate "
                      "to a point witness, export it as one")
            U, V = f_quad(a, b, d, t)
            norm = U * U - d * V * V
            rep.check((U, V) != (0, 0) and is_square_qp(norm, v),
                      f"localWitnesses[{i}] (v={v}, d={d}, a={a}, "
                      f"b={b}): norm of f(a+b*sqrt(d)) is not a "
                      f"Q_{v} square; square-in-Q_v(sqrt(d)) "
                      "certificate cannot hold")
            rep.check("Q_v(sqrt(d))" in cert_text
                      and ("ideallog" in cert_text
                           or "exporter-asserted" in cert_text),
                      f"localWitnesses[{i}].squareCertificate must "
                      "state the Q_v(sqrt(d)) ideallog / "
                      f"exporter-asserted cert, got {cert_text!r:.80}")
        elif fam == "divpoly":
            coeffs = w.get("coeffs")
            if not rep.check(isinstance(coeffs, list)
                             and all(is_int(c) for c in coeffs),
                             f"localWitnesses[{i}].coeffs must be "
                             f"ints, got {coeffs!r:.80}"):
                continue
            m = len(coeffs) - 1
            if not rep.check(3 <= m <= 6 and coeffs[-1] == 1,
                             f"localWitnesses[{i}] divpoly: P must "
                             f"be monic deg 3..6, got coeffs "
                             f"{coeffs!r:.80}"):
                continue
            # Patch E (swarm122 sec.6): exact-component ideallog
            # text opens m=5,6 at v=2 only, skips Hensel
            # re-search, and must not claim Hensel; shape +
            # norm-square below stay enforced. Honesty in kind
            # unchanged: exporter-asserted like quadpair.
            exact = "exact-component ideallog" in cert_text
            if exact:
                rep.check(v == 2,
                          f"localWitnesses[{i}] divpoly exact-"
                          f"component cert at v={v}: exact route "
                          "is v=2 only")
                rep.check("Q_v[y]/(P)" in cert_text
                          and "exporter-asserted" in cert_text
                          and "Hensel" not in cert_text,
                          f"localWitnesses[{i}].squareCertificate "
                          "must state Q_v[y]/(P) exact-component "
                          "ideallog, exporter-asserted, and must "
                          f"not claim Hensel, got {cert_text!r:.80}")
            else:
                rep.check(not (v == 2 and m > 4),
                          f"localWitnesses[{i}] divpoly deg {m} "
                          "at v=2: exporter Hensel cap is m<=4 "
                          "there")
            deriv = [coeffs[k] * k for k in range(1, m + 1)]
            rep.check(poly_resultant(coeffs, deriv) != 0,
                      f"localWitnesses[{i}] divpoly P not separable")
            f_coeffs = [1] + [4] * (2 * t - 1)  # deg 2t-1, top 4y^(2t-1)
            R = poly_mod(f_coeffs, coeffs)
            norm = poly_resultant(coeffs, R)
            rep.check(is_square_qp(norm, v),
                      f"localWitnesses[{i}] (v={v}, coeffs="
                      f"{coeffs}): norm of f mod P is not a Q_{v} "
                      "square; square certificate cannot hold")
            if not exact:
                hensel = hensel_square_cert(coeffs, R, v)
                rep.check(hensel is not False,
                          f"localWitnesses[{i}] (v={v}, coeffs="
                          f"{coeffs}): bounded Hensel re-search "
                          "found no sqrt of f mod P (exporter "
                          "cert fails)")
                rep.check("Q_v[y]/(P)" in cert_text
                          and "Hensel" in cert_text,
                          f"localWitnesses[{i}].squareCertificate "
                          "must state the Q_v[y]/(P) Hensel cert, "
                          f"got {cert_text!r:.80}")
        else:  # iso
            exps, labels = w.get("poolExponents"), w.get("poolLabels")
            ok_exps = isinstance(exps, list) and bool(exps) and \
                all(is_int(x) and x in (0, 1) for x in exps)
            rep.check(ok_exps,
                      f"localWitnesses[{i}].poolExponents must be a "
                      f"nonempty F2 vector, got {exps!r:.80}")
            ok_labels = isinstance(labels, list) and bool(labels) \
                and all(isinstance(s, str) and s for s in labels)
            rep.check(ok_labels,
                      f"localWitnesses[{i}].poolLabels must be "
                      f"nonempty strings, got {labels!r:.80}")
            if ok_exps and ok_labels:
                rep.check(len(exps) == len(labels),
                          f"localWitnesses[{i}] iso: "
                          f"{len(exps)} exponents vs {len(labels)} "
                          "pool labels")
                rep.check(len(set(labels)) == len(labels),
                          f"localWitnesses[{i}] iso: pool labels "
                          "not unique")
                rep.check(any(exps),
                          f"localWitnesses[{i}] iso: poolExponents "
                          "all zero (beta = 1, row = 0)")
            if "squareCertificate" in w:
                rep.check("maximal-isotropic" in cert_text
                          and "ALGEBRAIC-B2a" in cert_text,
                          f"localWitnesses[{i}].squareCertificate "
                          "must state maximal-isotropic / "
                          f"ALGEBRAIC-B2a, got {cert_text!r:.80}")
    for p in primes:
        rep.check(per_v[p] == spans[str(p)],
                  f"localWitnesses at v={p}: expected "
                  f"betaSpanDims={spans[str(p)]}, got {per_v[p]}")
    rep.note("witness families: " + ", ".join(
        f"{k}={n}" for k, n in fam_counts.items() if n))
    if fam_counts["quadpair"] or fam_counts["divpoly"]:
        rep.warn(f"{fam_counts['quadpair']} quadpair + "
                 f"{fam_counts['divpoly']} divpoly witness(es): "
                 "square-in-extension certificate exporter-asserted "
                 "(ideallog/Hensel/exact-component); verifier "
                 "recomputed shape + "
                 "norm-square necessary condition (+ bounded Hensel "
                 "re-search) only, beta in Im delta_v not "
                 "independently rechecked")
    # iso bookkeeping: ALGEBRAIC-B2a rows bound kerDim from above
    iso_used = data.get("isoUsed")
    if fam_counts["iso"]:
        rep.warn(f"{fam_counts['iso']} iso witness(es): "
                 "maximal-isotropic completion, ALGEBRAIC-B2a; "
                 "quote kerDimUpper=kerDim+isoUsed, not bare kerDim")
        rep.check("ALGEBRAIC-B2a" in flags,
                  "iso witnesses present but provenance.flags does "
                  "not label ALGEBRAIC-B2a")
        rep.check(iso_used == fam_counts["iso"],
                  f"isoUsed: expected {fam_counts['iso']} (iso "
                  f"witness count), got {iso_used!r}")
    elif iso_used is not None:
        rep.check(iso_used == 0,
                  f"isoUsed={iso_used!r} but no iso witnesses")
    if iso_used is not None:
        rep.check(is_int(iso_used) and iso_used >= 0,
                  f"isoUsed must be a nonneg int, got {iso_used!r}")
    ker_upper = data.get("kerDimUpper")
    if ker_upper is not None:
        rep.check(is_int(iso_used)
                  and ker_upper == ker + iso_used,
                  f"kerDimUpper: expected kerDim+isoUsed="
                  f"{ker}+{iso_used}, got {ker_upper!r}")
    ker_no_iso = data.get("kerDimNoIsoRows")
    if ker_no_iso is not None:
        rep.check(is_int(ker_no_iso) and is_int(ker_upper)
                  and ker <= ker_no_iso <= ker_upper,
                  f"kerDimNoIsoRows must lie in [kerDim, "
                  f"kerDimUpper]=[{ker}, {ker_upper}], got "
                  f"{ker_no_iso!r}")
    # Step-0 recomputation (swarm116_c19_iso_step0, landed
    # swarm122): kerDimNoIsoRows is recomputed from localMatrix
    # minus the iso-labelled witness rows, not just range-checked.
    # Witness i maps to row (1+|S|)+i, which requires witnesses in
    # rowLabels order (grouped by prime in descentPrimes order);
    # fail closed if that mapping cannot be established. Exports
    # with iso rows but no kerDimNoIsoRows field (t16/t17 v3) get
    # the recomputed value as a note, not a new requirement.
    if okM and (ker_no_iso is not None or fam_counts["iso"]):
        want_v = [p for p in primes
                  for _ in range(spans[str(p)])]
        got_v = [w.get("v") if isinstance(w, dict) else None
                 for w in wit]
        if rep.check(got_v == want_v,
                     "localWitnesses not in rowLabels order "
                     "(grouped by descent prime): cannot map iso "
                     "witnesses to localMatrix rows for "
                     "kerDimNoIsoRows recomputation"):
            n_norm = 1 + len(primes)
            iso_rows = [n_norm + i for i, w in enumerate(wit)
                        if isinstance(w, dict)
                        and w.get("family") == "iso"]
            recomputed = ker_dim_without_rows(M, iso_rows, ambient)
            # NB: `labels` is shadowed by iso poolLabels above;
            # want_labels is the validated rowLabels order
            iso_labels = [want_labels[i] for i in iso_rows]
            rep.note(f"kerDimNoIsoRows recomputed={recomputed} "
                     f"(ambientDim {ambient} - rank(M minus iso "
                     f"rows {iso_labels} "
                     f"{ambient - recomputed}))")
            if ker_no_iso is not None:
                rep.check(recomputed == ker_no_iso,
                          f"kerDimNoIsoRows: recomputed "
                          f"ambientDim-rank(M minus iso rows)="
                          f"{recomputed}, field says "
                          f"{ker_no_iso!r}")
    dep_used = data.get("depUsed")
    if dep_used is not None:
        rep.check(is_int(dep_used) and dep_used >= 0,
                  f"depUsed must be a nonneg int, got {dep_used!r}")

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
    # top-term regression (2026-12-19 C13 adjudication): f_quad and
    # the divpoly f_coeffs once dropped 4y^(2t-1), falsely failing
    # 3 v=3 C13 divpoly witnesses; pin both against f_curve / the
    # actual C13 witness [-1,0,0,-1,1] at t=13, v=3.
    expect("f_quad keeps top term 4y^(2t-1)",
           f_quad(Fraction(1), Fraction(0), 5, 13)
           == (f_curve(Fraction(1), 13), Fraction(0)))
    _P = [-1, 0, 0, -1, 1]
    _R = poly_mod([1] + [4] * (2 * 13 - 1), _P)
    expect("C13 v=3 divpoly [-1,0,0,-1,1] norm Q3 square + Hensel",
           is_square_qp(poly_resultant(_P, _R), 3)
           and hensel_square_cert(_P, _R, 3) is True)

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

    print("self-test: stollSigma sigmaCols/kerDim/s note line")
    # full-basis sigma (s=kerDim=2) passes and notes all spellings;
    # <d0>-only sigma (s=1, t6 v2 shape) fails, note still printed
    sigma_full = synthetic_export(5, 2)
    sigma_full["stollSigma"] = {
        "localDim": 3, "sigmaMatrix": [[1, 0], [0, 1], [1, 1]],
        "d0Coords": [1, 0]}
    rep = verify(sigma_full)
    expect("stollSigma s=kerDim passes, note sigmaCols=2 kerDim=2 s=2",
           not rep.errors and "stollSigma sigmaCols=2 kerDim=2 s=2"
           in rep.notes)
    sigma_d0only = copy.deepcopy(sigma_full)
    sigma_d0only["stollSigma"] = {
        "localDim": 3, "sigmaMatrix": [[1], [0], [1]],
        "d0Coords": [1]}
    rep = verify(sigma_d0only)
    expect("stollSigma s=1<kerDim fails, note sigmaCols=1 kerDim=2 s=1",
           bool(rep.errors) and "stollSigma sigmaCols=1 kerDim=2 s=1"
           in rep.notes)

    print("self-test: family witnesses (C13 shapes, t=5 fixture)")
    # point (explicit family) + quadpair + divpoly at v=2, point
    # at v=2, iso at v=3; quad/div norms are Q_2 squares and the
    # divpoly Hensel cert re-searches clean (light fixtures for
    # shape + necessary conditions, not C13 data)
    fam_export = synthetic_export(5, 2)
    fam_export["localWitnesses"][0]["family"] = "point"
    fam_export["localWitnesses"][1] = {
        "v": 2, "family": "quadpair", "d": -10, "a": [-2, 1],
        "b": [1, 1],
        "squareCertificate": "f(a+b*sqrt(d)) square in "
        "Q_v(sqrt(d)), idealstar ideallog; exporter-asserted"}
    fam_export["localWitnesses"][2] = {
        "v": 2, "family": "divpoly", "coeffs": [-3, -3, -2, 1],
        "squareCertificate": "f mod P square in Q_v[y]/(P), "
        "Hensel; exporter-asserted"}
    fam_export["localWitnesses"][4] = {
        "v": 3, "family": "iso", "poolExponents": [1, 0, 1],
        "poolLabels": ["ambient_a0", "ambient_a1", "minus1"],
        "squareCertificate": "maximal-isotropic completion, "
        "ALGEBRAIC-B2a"}
    fam_export.update(isoUsed=1, kerDimUpper=3, kerDimNoIsoRows=3,
                      depUsed=0)
    fam_export["provenance"]["flags"] += \
        "; iso rows ALGEBRAIC-B2a, quote kerDimUpper"
    rep = verify(fam_export)
    for e in rep.errors:
        print(f"    error: {e}")
    expect("quadpair/divpoly/iso fixture: no errors", not rep.errors)
    expect("exporter-asserted + ALGEBRAIC-B2a warnings present",
           any("exporter-asserted" in w for w in rep.warnings)
           and any("ALGEBRAIC-B2a" in w for w in rep.warnings))
    # C7-style iso without squareCertificate also accepted
    c7_iso = copy.deepcopy(fam_export)
    del c7_iso["localWitnesses"][4]["squareCertificate"]
    expect("iso without squareCertificate (C7 shape) passes",
           not verify(c7_iso).errors)
    # C13-style isoUsed=0 / kerDimUpper=kerDim, point-only
    c13_like = synthetic_export(5, 2)
    c13_like.update(isoUsed=0, kerDimUpper=2, kerDimNoIsoRows=2,
                    depUsed=0)
    expect("isoUsed=0 bookkeeping passes", not verify(c13_like).errors)

    def fam_mutated(name, fn):
        mut = copy.deepcopy(fam_export)
        fn(mut)
        expect(name, bool(verify(mut).errors))

    fam_mutated("quadpair with fabricated y0",
                lambda m: m["localWitnesses"][1].update(y0=[0, 1]))
    fam_mutated("quadpair d a Q_v square",
                lambda m: m["localWitnesses"][1].update(d=1))
    fam_mutated("quadpair b=0",
                lambda m: m["localWitnesses"][1].update(b=[0, 1]))
    fam_mutated("quadpair a unreduced",
                lambda m: m["localWitnesses"][1].update(a=[-4, 2]))
    fam_mutated("quadpair norm not Q_v square",
                lambda m: m["localWitnesses"][1].update(
                    a=[-5, 1], b=[1, 2]))
    fam_mutated("quadpair cert text dropped",
                lambda m: m["localWitnesses"][1].update(
                    squareCertificate="trust me"))
    fam_mutated("divpoly non-monic",
                lambda m: m["localWitnesses"][2].update(
                    coeffs=[-2, -2, -1, 2]))
    fam_mutated("divpoly deg 2",
                lambda m: m["localWitnesses"][2].update(
                    coeffs=[-2, -1, 1]))
    fam_mutated("divpoly coeffs changed (norm/Hensel fails)",
                lambda m: m["localWitnesses"][2].update(
                    coeffs=[0, 0, 0, 1]))
    fam_mutated("divpoly cert text dropped",
                lambda m: m["localWitnesses"][2].update(
                    squareCertificate="trust me"))
    # Patch E exact-component branch (swarm122 sec.6): exact
    # text accepted at m=3 and m=5 (v=2, norm Q_2 square,
    # Hensel re-search skipped); the four text/place abuses
    # below must reject. m5 fixture norm checked square above
    # by the same necessary-condition path.
    _exact_text = ("f mod P square in Q_v[y]/(P), "
                   "exact-component ideallog, exporter-asserted")
    _exact_m3 = copy.deepcopy(fam_export)
    _exact_m3["localWitnesses"][2].update(
        squareCertificate=_exact_text)
    expect("divpoly exact-component m3 accepted",
           not verify(_exact_m3).errors)
    _exact_m5 = copy.deepcopy(fam_export)
    _exact_m5["localWitnesses"][2].update(
        coeffs=[-3, -3, -3, -2, -3, 1],
        squareCertificate=_exact_text)
    expect("divpoly exact-component m5 at v=2 accepted",
           not verify(_exact_m5).errors)
    fam_mutated("divpoly exact text missing exporter-asserted",
                lambda m: m["localWitnesses"][2].update(
                    squareCertificate=_exact_text.replace(
                        ", exporter-asserted", "")))
    fam_mutated("divpoly exact text claiming Hensel",
                lambda m: m["localWitnesses"][2].update(
                    squareCertificate=_exact_text + "; Hensel"))
    fam_mutated("divpoly Hensel text at v=2,m=5",
                lambda m: m["localWitnesses"][2].update(
                    coeffs=[-3, -3, -3, -2, -3, 1]))
    def _exact_at_v3(m):
        # move exact witness to the v=3 slot (index 4, iso) and
        # put a point witness in its v=2 slot, keeping spans /
        # row order; iso bookkeeping must be neutralised so the
        # only error source is exact-at-odd-v
        m["localWitnesses"][2] = {
            "v": 2, "family": "point", "y0": [0, 1],
            "fY0": str(f_curve(Fraction(0), 5)),
            "squareCertificate": "valuation 0 and unit 1 mod 8"}
        m["localWitnesses"][4] = {
            "v": 3, "family": "divpoly",
            # coeffs chosen norm-Q_3-square so exact-at-odd-v
            # is the sole rejection reason
            "coeffs": [-3, -3, -3, 1],
            "squareCertificate": _exact_text}
        m.update(isoUsed=0, kerDimUpper=2, kerDimNoIsoRows=2)
        m["provenance"]["flags"] = m["provenance"]["flags"].replace(
            "; iso rows ALGEBRAIC-B2a, quote kerDimUpper", "")
    fam_mutated("divpoly exact text at v=3", _exact_at_v3)
    fam_mutated("iso exponents all zero",
                lambda m: m["localWitnesses"][4].update(
                    poolExponents=[0, 0, 0]))
    fam_mutated("iso label/exponent length mismatch",
                lambda m: m["localWitnesses"][4].update(
                    poolLabels=["ambient_a0"]))
    fam_mutated("iso duplicate pool labels",
                lambda m: m["localWitnesses"][4].update(
                    poolLabels=["x", "x", "y"]))
    fam_mutated("isoUsed mismatch",
                lambda m: m.update(isoUsed=0))
    fam_mutated("kerDimUpper mismatch",
                lambda m: m.update(kerDimUpper=2))
    fam_mutated("kerDimNoIsoRows out of range",
                lambda m: m.update(kerDimNoIsoRows=4))
    # Step-0 recomputation (swarm122): in-range but wrong value
    # (fixture recomputes 3) must be caught, not range-passed
    fam_mutated("kerDimNoIsoRows in range but != recomputed",
                lambda m: m.update(kerDimNoIsoRows=2))
    expect("kerDimNoIsoRows recomputed note on iso fixture",
           any("kerDimNoIsoRows recomputed=3" in n
               for n in verify(fam_export).notes))
    # sensitive-site mutations: flip iso row (row 7 = loc3_1) at
    # first column with nonzero kernelBasis row (col 0); a flip
    # at a zero-kernelBasis-row column can be vacuous (C19:
    # 33/52 flips, 37/51 deletions undetectable, swarm116 step0)
    _flip_col = sensitive_iso_flip_col(
        fam_export["kernelCert"]["kernelBasis"])
    expect("sensitive iso flip col = 0 on fixture", _flip_col == 0)
    fam_mutated(
        "flip iso row at sensitive col",
        lambda m: m["kernelCert"]["localMatrix"][7].__setitem__(
            _flip_col,
            m["kernelCert"]["localMatrix"][7][_flip_col] ^ 1))
    # dependent-iso regime (C19 shape: iso row in non-iso span,
    # kerDimNoIsoRows == kerDim): sensitive flip raises full
    # rank, deleting first essential non-iso row raises the
    # recomputed kerDimNoIsoRows; both must move the value
    _dep_M = [[1, 0, 0], [0, 1, 0], [1, 1, 0]]
    _dep_B = [[0], [0], [1]]
    _dep_col = sensitive_iso_flip_col(_dep_B)
    _dep_flip = copy.deepcopy(_dep_M)
    _dep_flip[2][_dep_col] ^= 1
    expect("dependent iso: kerDimNoIsoRows recomputes 1",
           ker_dim_without_rows(_dep_M, [2], 3) == 1)
    expect("dependent iso: sensitive flip raises rank 2->3",
           _dep_col == 2 and rank_f2(_dep_M) == 2
           and rank_f2(_dep_flip) == 3)
    _ess = first_essential_row(_dep_M, [2], 3)
    expect("dependent iso: deleting first essential non-iso "
           "row raises recomputed kerDimNoIsoRows 1->2",
           _ess == 0 and ker_dim_without_rows(
               _dep_M, [2, _ess], 3) == 2)
    fam_mutated("ALGEBRAIC-B2a flag dropped",
                lambda m: m["provenance"].update(
                    flags=m["provenance"]["flags"].replace(
                        "ALGEBRAIC-B2a", "ALGEBRAIC-B2x")))
    fam_mutated("unknown family",
                lambda m: m["localWitnesses"][1].update(
                    family="divisor"))
    fam_mutated("point cert text vs valuation mismatch",
                lambda m: m["localWitnesses"][0].update(
                    squareCertificate="even valuation 2"))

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
