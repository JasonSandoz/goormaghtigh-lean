#!/usr/bin/env python3
"""Generator for the t10 phi finite-layer Lean bridge (prototype).

Sole writer of drafts/h2_phi_t10_bridge.lean.  Implements the
t10 prototype of drafts/phi_gen_prototype_exec.md (which folds
in phi_transcription_prototype_design.md and the G1-G8 gaps of
gen_phi_bridge_design_check.md).  Nothing is hand-copied: every
emitted number derives from the pinned phi log and the pinned
Selmer export through this file, after refuse-to-emit checks
that all run before any byte is written.  On refusal the exit
code is nonzero, the reason is named on stderr, and the out
file is byte-untouched (the write is the last step, via a
temporary file in the same directory plus os.replace).

Pre-slot decisions recorded here and in the emitted header
(exec checklist section 1):

G1  Packaging option taken (lts_packaging_v4 section 2.3,
    middle option): the unit coefficients enter the emitted
    file as unidentified transcribed data, identification is
    carried as an explicit labelled field owed by the future
    labelled layer, and no corollary may be quoted without
    that field discharged or carried.  This is a recorded
    decision, not a silent settlement.
G3  The emitted file carries the finite layer only.  No stub
    labelled structure, no angle-bracket prose fields, no
    corollary against a delta vocabulary that does not exist
    yet.  Structure and corollary wait for written field
    types reviewed against the vacuity trap.
G8  Script-pin ruling: the phi script sha256 pin is dropped
    everywhere (not in this generator, not in the emitted
    header).  Only the two inputs this generator actually
    reads -- log and export -- are pinned and verified.
    No half-pin.  (The owed PINNED-table refactor of the phi
    script therefore moves no pin here.)

Ceiling (exec section 0, carried whole in the emitted
header): t10 phi finite layer only.  delta_unit_hi = 0 is
conditional on the labelled inputs, which are absent from
the emitted file; delta_class is open at t10, honest slack
B = 5, shave 3 owed conditional on unproved two-tower
finiteness if that route is taken; rank-bound use is
provisional on the unit-identification field and the
true-generator field, spelled out in the emitted text;
the sigma / condition-two route at t10 is not
de-conditioned by this file; the GRH label is unmoved.
Nothing here says or implies total delta = 0, GRH removed,
or t10 closed.  Phi contributes zero submittable bytes
until the exec section 8 acceptance passes whole.

ker_trivial status (exec section 5, gap G5, closed by
drafts/phi_ker_trivial_design.md): emitted.  inv_ok is
the combo form N * M = I: invMasks[i] is row i of the
inverse N, bit r of invMasks[i] selects cert row r, and
the XOR of the selected cert masks equals 2^i.  The
lemma stack L1-L6 (own list-map lemmas, dotF zero,
parity linearity dotF_xorF by fuel induction, combo
against a kernel vector, unit-mask steps, vanishing
against all unit masks) derives ker_trivial and
ker_trivial_rows with no core bitwise API and no
1024-case decide.  Python asserts cert masks nonzero,
inverse rows nonzero, and every cert row selected by at
least one inverse row, so the M4 bit-flip mutation is
binding in both directions.

Usage:
  python3 drafts/gen_phi_bridge.py --curve t10 \
      --log drafts/delta_unit_legendre_t10_20261220.log \
      --selmer drafts/t10_selmer_fast_v3.json \
      --out drafts/h2_phi_t10_bridge.lean [--check]
  python3 drafts/gen_phi_bridge.py --row4split [--check]
      [--row4split-dir drafts/phi_t10_split/row4split]

--check regenerates in memory and byte-compares against the
out file; it never writes.  --row4split is the sole writer
of drafts/phi_t10_split/row4split/ (20 files + manifest,
swarm119 spec); run it from the repo root.  It reads only
the sha-pinned drafts/phi_t10_split/row4.lean (and asserts
the parent MANIFEST.sha256 pin), recomputes every emitted
literal from those pinned bytes, and never writes row4.lean
or the parent manifest.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import sys
from fractions import Fraction
from pathlib import Path

# ---------------------------------------------------------------- registry
# t10 row hard-coded (prototype).  Later curves are registry
# rows only, never new code branches; each later row carries
# its own scale factor (t15 denominators {1,2,3,6} break the
# scale-2 / p-odd shortcut), its own index (C13 index
# 2^12 * 269 breaks hard-coded 512), and its honest slack
# recomputed as threshold - kerDimUpper per row.

REGISTRY = {
    "t10": {
        "t": 10,
        "degree": 19,
        "index": 512,
        "threshold": 7,
        "ker_dim_upper": 2,
        "s_fin": [2, 3, 3253, 346501, 17594986063, 58665747109],
        "omitted_model_bad_primes": [],
        "certify_mode": 0,
        "honest_slack": 5,
        "scale_factor": 2,
        "pmax": 2000,
        "expected_result": {
            "rank": "10",
            "t": "10",
            "dunit_hi": "0",
            "rows": "10",
            "pmax_used": "19",
            "GRH_class": "open",
            "slack": "5",
        },
        # Expected sequences derived from CERT_JSON in the
        # pinned phi log (log_sha256 below:
        # 6f83fec2...547918c), not from the design sheet:
        # phi_transcription_prototype_design.md mis-transcribed
        # row 6 (p=13, h=[4, 1], degree 1) as degree 2, which
        # made main retry1 REFUSE.  Swarm61b audit of every
        # other registry expected value against that CERT_JSON
        # / RESULT line and the pinned export found no further
        # mismatch: p sequence, RESULT fields, t/rank/dunit_hi,
        # Pmax, row count, degree/index/threshold/kerDimUpper,
        # S_fin, omitted primes, certifyMode, slack, scale
        # denominators {1, 2}, and both sha256 pins all agree.
        "expected_p_sequence": [5, 5, 7, 7, 7, 11, 13, 13, 17, 19],
        "expected_h_degrees": [2, 2, 1, 1, 17, 3, 1, 2, 2, 1],
        "log_sha256": (
            "6f83fec2cd53e9f8c68ea3583a1e4b85b6c4d972b75f4d4d5180"
            "dffeb547918c"
        ),
        "selmer_sha256": (
            "339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484"
            "aa078ccdaf"
        ),
        "namespace": "GoormaghtighH2PhiT10",
    },
}

FORBIDDEN_WORDS = (
    "sorry", "admit", "axiom", "native_decide",
    "macro", "syntax", "elab", "attribute",
)


class Refusal(Exception):
    """Named refuse-to-emit reason; out file stays untouched."""


def refuse_assert(condition: bool, reason: str) -> None:
    if not condition:
        raise Refusal(reason)


# ------------------------------------------------- pure-Python Fp arithmetic
# Polynomials are ascending coefficient lists mod p, trimmed
# (zero polynomial is []).  Independent recomputation: the
# log bits are never trusted.

def fp_trim(a: list[int], p: int) -> list[int]:
    a = [c % p for c in a]
    while a and a[-1] == 0:
        a.pop()
    return a


def fp_sub(a: list[int], b: list[int], p: int) -> list[int]:
    n = max(len(a), len(b))
    return fp_trim(
        [(a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0)
         for i in range(n)],
        p,
    )


def fp_mul(a: list[int], b: list[int], p: int) -> list[int]:
    if not a or not b:
        return []
    out = [0] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        if ca:
            for j, cb in enumerate(b):
                out[i + j] = (out[i + j] + ca * cb) % p
    return fp_trim(out, p)


def fp_divmod(a: list[int], b: list[int], p: int) -> tuple[list[int], list[int]]:
    refuse_assert(bool(b), "fp_divmod: division by zero polynomial")
    r = fp_trim(a, p)
    if len(r) < len(b):
        return [], r
    q = [0] * (len(r) - len(b) + 1)
    inv_lc = pow(b[-1], -1, p)
    while r and len(r) >= len(b):
        k = len(r) - len(b)
        c = r[-1] * inv_lc % p
        q[k] = c
        for j in range(len(b)):
            r[k + j] = (r[k + j] - c * b[j]) % p
        r = fp_trim(r, p)
    return fp_trim(q, p), r


def fp_mod(a: list[int], b: list[int], p: int) -> list[int]:
    return fp_divmod(a, b, p)[1]


def fp_monic(a: list[int], p: int) -> list[int]:
    if not a:
        return []
    inv = pow(a[-1], -1, p)
    return fp_trim([c * inv % p for c in a], p)


def fp_gcd(a: list[int], b: list[int], p: int) -> list[int]:
    a, b = fp_trim(a, p), fp_trim(b, p)
    while b:
        a, b = b, fp_mod(a, b, p)
    return fp_monic(a, p)


def fp_powmod(a: list[int], e: int, mod: list[int], p: int) -> list[int]:
    result = [1]
    base = fp_mod(a, mod, p)
    while e:
        if e & 1:
            result = fp_mod(fp_mul(result, base, p), mod, p)
        base = fp_mod(fp_mul(base, base, p), mod, p)
        e >>= 1
    return result


def fp_is_irreducible(h: list[int], p: int) -> bool:
    """gcd(x^(p^i) - x, h) = 1 for 1 <= i <= deg(h)/2 (G6)."""
    d = len(h) - 1
    if d < 1:
        return False
    cur = fp_mod([0, 1], h, p)  # x
    for _ in range(d // 2):
        cur = fp_powmod(cur, p, h, p)  # x^(p^i) mod h
        if fp_gcd(fp_sub(cur, [0, 1], p), h, p) != [1]:
            return False
    return True


def symbol_bit_scaled(scaled_coeffs: list[int], scale: int,
                      h: list[int], p: int) -> int:
    """Bit from scaled coefficients, including the scale^-1
    factor mod p (scale = 2 at t10, p odd).  Zero or non-+-1
    residue is a refusal, never a dropped column."""
    inv_scale = pow(scale, -1, p)
    a_mod = fp_trim([(c % p) * inv_scale % p for c in scaled_coeffs], p)
    r = fp_mod(a_mod, h, p)
    refuse_assert(
        bool(r),
        f"symbol: zero residue mod prime ideal above p={p}, h={h}",
    )
    s = fp_powmod(r, (p ** (len(h) - 1) - 1) // 2, h, p)
    if s == [1]:
        return 0
    if s == [p - 1]:
        return 1
    raise Refusal(f"symbol: value {s} at p={p}, h={h} is not +-1")


def symbol_bit_fraction(coeffs: list[Fraction], h: list[int], p: int) -> int:
    """Cross-check straight from the rational coefficients."""
    a_mod = fp_trim(
        [c.numerator % p * pow(c.denominator, -1, p) % p for c in coeffs],
        p,
    )
    r = fp_mod(a_mod, h, p)
    refuse_assert(
        bool(r),
        f"symbol(fraction): zero residue above p={p}, h={h}",
    )
    s = fp_powmod(r, (p ** (len(h) - 1) - 1) // 2, h, p)
    if s == [1]:
        return 0
    if s == [p - 1]:
        return 1
    raise Refusal(f"symbol(fraction): value {s} at p={p}, h={h} is not +-1")


def is_prime(n: int) -> bool:
    if n < 2:
        return False
    d = 2
    while d * d <= n:
        if n % d == 0:
            return False
        d += 1 if d == 2 else 2
    return True


def f2_rank(masks: list[int]) -> int:
    basis: dict[int, int] = {}
    rank = 0
    for mask in masks:
        m = mask
        while m:
            pivot = m.bit_length() - 1
            if pivot in basis:
                m ^= basis[pivot]
            else:
                basis[pivot] = m
                rank += 1
                break
    return rank


def f2_inverse_rows(masks: list[int], n: int) -> list[list[int]]:
    """Inverse matrix N (rows) with N * M = I over F2, where
    M row r has bit i = masks[r] >> i & 1.  Gauss-Jordan on
    [M | I]; refuses if M is singular."""
    aug = [
        [((masks[r] >> i) & 1) for i in range(n)]
        + [1 if r == i else 0 for i in range(n)]
        for r in range(n)
    ]
    row = 0
    for col in range(n):
        piv = next((r for r in range(row, n) if aug[r][col]), None)
        refuse_assert(piv is not None, "inverse witness: mask matrix singular")
        aug[row], aug[piv] = aug[piv], aug[row]
        for r in range(n):
            if r != row and aug[r][col]:
                aug[r] = [x ^ y for x, y in zip(aug[r], aug[row])]
        row += 1
    # Left half is now I, so right half is M^-1.
    return [r[n:] for r in aug]


def f2_mat_mul(a: list[list[int]], b: list[list[int]]) -> list[list[int]]:
    n = len(a)
    return [
        [sum(a[r][k] & b[k][c] for k in range(n)) % 2 for c in range(n)]
        for r in range(n)
    ]


# ------------------------------------------------------------ input parsing

def load_inputs(reg: dict, log_path: Path, selmer_path: Path):
    """Refuse-to-emit asserts, exec section 3 items 1-6.
    Returns (result_line, rows, scaled_coeffs, masks, inv_masks)
    with rows in CERT_JSON order (provenance order, never
    sorted)."""
    # Item 1: pins, exactly one CERT_JSON and one RESULT line.
    try:
        log_bytes = log_path.read_bytes()
    except OSError as exc:
        raise Refusal(f"log unreadable: {exc}") from exc
    try:
        selmer_bytes = selmer_path.read_bytes()
    except OSError as exc:
        raise Refusal(f"selmer export unreadable: {exc}") from exc
    log_sha = hashlib.sha256(log_bytes).hexdigest()
    selmer_sha = hashlib.sha256(selmer_bytes).hexdigest()
    refuse_assert(
        log_sha == reg["log_sha256"],
        f"log sha256 drift: {log_sha} != pin {reg['log_sha256']}",
    )
    refuse_assert(
        selmer_sha == reg["selmer_sha256"],
        f"selmer sha256 drift: {selmer_sha} != pin {reg['selmer_sha256']}",
    )
    try:
        log_text = log_bytes.decode("utf-8")
    except UnicodeDecodeError as exc:
        raise Refusal(f"log is not utf-8: {exc}") from exc
    lines = log_text.splitlines()
    cert_lines = [ln for ln in lines if ln.startswith("CERT_JSON ")]
    result_lines = [ln for ln in lines if ln.startswith("RESULT ")]
    refuse_assert(
        len(cert_lines) == 1,
        f"expected exactly one CERT_JSON line, found {len(cert_lines)}",
    )
    refuse_assert(
        len(result_lines) == 1,
        f"expected exactly one RESULT line, found {len(result_lines)}",
    )
    result_line = result_lines[0].strip()
    tokens = result_line.split()
    refuse_assert(
        len(tokens) >= 3 and tokens[0] == "RESULT"
        and tokens[1] == "delta_unit" and tokens[2] == "t10",
        f"RESULT line head mismatch: {result_line!r}",
    )
    result_fields = {}
    for tok in tokens[3:]:
        refuse_assert("=" in tok, f"RESULT token without =: {tok!r}")
        key, value = tok.split("=", 1)
        refuse_assert(key not in result_fields,
                      f"RESULT field repeated: {key}")
        result_fields[key] = value
    refuse_assert(
        result_fields == reg["expected_result"],
        f"RESULT fields {result_fields} != registry "
        f"{reg['expected_result']}",
    )
    try:
        cert = json.loads(cert_lines[0][len("CERT_JSON "):])
    except json.JSONDecodeError as exc:
        raise Refusal(f"CERT_JSON does not parse: {exc}") from exc
    refuse_assert(isinstance(cert, dict), "CERT_JSON is not an object")
    refuse_assert(cert.get("field") == "t10",
                  f"CERT_JSON field {cert.get('field')!r} != t10")
    refuse_assert(cert.get("t") == reg["t"],
                  f"CERT_JSON t {cert.get('t')!r} != {reg['t']}")
    refuse_assert(cert.get("rank") == int(result_fields["rank"]),
                  "CERT_JSON rank disagrees with RESULT")
    refuse_assert(cert.get("dunit_hi") == int(result_fields["dunit_hi"]),
                  "CERT_JSON dunit_hi disagrees with RESULT")
    refuse_assert(cert.get("Pmax") == reg["pmax"],
                  f"CERT_JSON Pmax {cert.get('Pmax')!r} != {reg['pmax']}")
    rows_raw = cert.get("rows")
    refuse_assert(isinstance(rows_raw, list), "CERT_JSON rows is not a list")

    # Item 2: export facts equal registry; honest slack
    # recomputed, never read from the export slack field alone.
    try:
        export = json.loads(selmer_bytes.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise Refusal(f"selmer export does not parse: {exc}") from exc
    refuse_assert(isinstance(export, dict), "selmer export is not an object")
    for key, reg_key in (
        ("t", "t"), ("degree", "degree"), ("index", "index"),
        ("threshold", "threshold"), ("kerDimUpper", "ker_dim_upper"),
    ):
        refuse_assert(
            export.get(key) == reg[reg_key],
            f"export {key} {export.get(key)!r} != registry {reg[reg_key]}",
        )
    refuse_assert(
        export.get("descentPrimes") == reg["s_fin"],
        f"export descentPrimes (S_fin) {export.get('descentPrimes')!r} "
        f"!= registry {reg['s_fin']}",
    )
    refuse_assert(
        export.get("omittedModelBadPrimes") == reg["omitted_model_bad_primes"],
        f"export omittedModelBadPrimes "
        f"{export.get('omittedModelBadPrimes')!r} != "
        f"{reg['omitted_model_bad_primes']}",
    )
    provenance = export.get("provenance")
    refuse_assert(isinstance(provenance, dict),
                  "export provenance is not an object")
    refuse_assert(
        provenance.get("certifyMode") == reg["certify_mode"],
        f"export provenance certifyMode "
        f"{provenance.get('certifyMode')!r} != {reg['certify_mode']}",
    )
    if "certifyMode" in export:
        refuse_assert(
            export["certifyMode"] == reg["certify_mode"],
            f"export certifyMode {export['certifyMode']!r} != "
            f"{reg['certify_mode']}",
        )
    honest_slack = reg["threshold"] - reg["ker_dim_upper"]
    refuse_assert(
        honest_slack == reg["honest_slack"] == 5,
        f"honest slack threshold - kerDimUpper = {honest_slack} != 5",
    )
    refuse_assert(
        export.get("slack") == honest_slack,
        f"export slack {export.get('slack')!r} != recomputed "
        f"honest slack {honest_slack}",
    )

    # Item 4 (coefficients first; row symbols need them):
    # denominator set of ambientGeneratorCoeffs[0..9] subset
    # of {1,2}, shape 10x19, a0 = -1 row exact.
    ambient = export.get("ambientGeneratorCoeffs")
    refuse_assert(isinstance(ambient, list) and len(ambient) >= reg["t"],
                  "ambientGeneratorCoeffs missing or shorter than t")
    raw_units = ambient[: reg["t"]]
    fractions: list[list[Fraction]] = []
    scaled: list[list[int]] = []
    denominators: set[int] = set()
    for i, gen in enumerate(raw_units):
        refuse_assert(
            isinstance(gen, list) and len(gen) == reg["degree"],
            f"ambientGeneratorCoeffs[{i}] length != {reg['degree']}",
        )
        frac_row: list[Fraction] = []
        scaled_row: list[int] = []
        for j, pair in enumerate(gen):
            refuse_assert(
                isinstance(pair, list) and len(pair) == 2,
                f"ambientGeneratorCoeffs[{i}][{j}] is not a pair",
            )
            try:
                num, den = int(pair[0]), int(pair[1])
            except (TypeError, ValueError) as exc:
                raise Refusal(
                    f"ambientGeneratorCoeffs[{i}][{j}] not integers: "
                    f"{pair!r}"
                ) from exc
            refuse_assert(den > 0,
                          f"ambientGeneratorCoeffs[{i}][{j}] den <= 0")
            denominators.add(den)
            frac_row.append(Fraction(num, den))
            refuse_assert(
                (reg["scale_factor"] * num) % den == 0,
                f"scale factor {reg['scale_factor']} does not clear "
                f"denominator at [{i}][{j}]",
            )
            scaled_row.append(reg["scale_factor"] * num // den)
        fractions.append(frac_row)
        scaled.append(scaled_row)
    refuse_assert(
        denominators <= {1, 2},
        f"denominator set {sorted(denominators)} not subset of {{1, 2}}",
    )
    refuse_assert(
        fractions[0] == [Fraction(-1)] + [Fraction(0)] * (reg["degree"] - 1),
        "a0 row is not exactly -1",
    )
    refuse_assert(
        scaled[0] == [-reg["scale_factor"]] + [0] * (reg["degree"] - 1),
        "scaled a0 row is not exactly [-2, 0, ..., 0]",
    )
    refuse_assert(
        len(scaled) == 10 and all(len(r) == 19 for r in scaled),
        "scaled coefficients are not 10x19",
    )

    # Item 3: row shape, expected p sequence and h degrees.
    refuse_assert(len(rows_raw) == 10,
                  f"expected 10 CERT_JSON rows, found {len(rows_raw)}")
    rows: list[tuple[int, list[int], list[int]]] = []
    for idx, raw in enumerate(rows_raw):
        refuse_assert(
            isinstance(raw, list) and len(raw) == 3,
            f"CERT_JSON row {idx} is not a [p, h, bits] triple",
        )
        p, h, bits = raw
        refuse_assert(isinstance(p, int) and not isinstance(p, bool),
                      f"row {idx}: p is not an int")
        refuse_assert(
            isinstance(h, list)
            and all(isinstance(c, int) and not isinstance(c, bool)
                    for c in h),
            f"row {idx}: h is not a list of ints",
        )
        refuse_assert(
            isinstance(bits, list)
            and all(isinstance(b, int) and not isinstance(b, bool)
                    for b in bits),
            f"row {idx}: bits is not a list of ints",
        )
        refuse_assert(p % 2 == 1, f"row {idx}: p={p} is not odd")
        refuse_assert(is_prime(p), f"row {idx}: p={p} is not prime")
        refuse_assert(p <= reg["pmax"],
                      f"row {idx}: p={p} exceeds Pmax={reg['pmax']}")
        refuse_assert(reg["index"] % p != 0,
                      f"row {idx}: p={p} divides index {reg['index']}")
        refuse_assert(p not in reg["s_fin"],
                      f"row {idx}: p={p} lies in S_fin")
        refuse_assert(
            all(den % p != 0 for den in denominators),
            f"row {idx}: p={p} divides a coefficient denominator",
        )
        refuse_assert(2 <= len(h) <= reg["degree"],
                      f"row {idx}: h length {len(h)} out of range")
        refuse_assert(1 <= len(h) - 1 <= 18,
                      f"row {idx}: deg h {len(h) - 1} out of [1, 18]")
        refuse_assert(h[-1] == 1, f"row {idx}: h is not monic")
        refuse_assert(all(0 <= c < p for c in h),
                      f"row {idx}: h coefficient outside [0, p)")
        refuse_assert(len(bits) == 10,
                      f"row {idx}: bits length {len(bits)} != 10")
        refuse_assert(all(b in (0, 1) for b in bits),
                      f"row {idx}: bits entry outside {{0, 1}}")
        rows.append((p, list(h), list(bits)))
    refuse_assert(
        [p for p, _, _ in rows] == reg["expected_p_sequence"],
        f"p sequence {[p for p, _, _ in rows]} != expected "
        f"{reg['expected_p_sequence']}",
    )
    refuse_assert(
        [len(h) - 1 for _, h, _ in rows] == reg["expected_h_degrees"],
        f"h degrees {[len(h) - 1 for _, h, _ in rows]} != expected "
        f"{reg['expected_h_degrees']}",
    )

    # Item 5: independent recomputation, log bits never
    # trusted.  g = z^19 + 4*(z^18 + ... + 1).
    g = [4] * reg["degree"] + [1]
    masks: list[int] = []
    for idx, (p, h, bits) in enumerate(rows):
        refuse_assert(
            fp_mod(g, h, p) == [],
            f"row {idx}: h does not divide g mod {p}",
        )
        refuse_assert(
            fp_is_irreducible(h, p),
            f"row {idx}: h is not irreducible mod {p} "
            f"(gcd(x^(p^i) - x, h) test)",
        )
        recomputed = [
            symbol_bit_scaled(scaled[i], reg["scale_factor"], h, p)
            for i in range(reg["t"])
        ]
        recomputed_frac = [
            symbol_bit_fraction(fractions[i], h, p)
            for i in range(reg["t"])
        ]
        refuse_assert(
            recomputed == recomputed_frac,
            f"row {idx}: scaled-symbol bits {recomputed} != "
            f"fraction-symbol bits {recomputed_frac}",
        )
        refuse_assert(
            recomputed == bits,
            f"row {idx}: recomputed bits {recomputed} != log bits {bits}",
        )
        masks.append(sum(b << i for i, b in enumerate(bits)))
    refuse_assert(
        f2_rank(masks) == 10,
        f"F2 rank of masks is {f2_rank(masks)}, expected 10",
    )

    # Item 6: inverse witness, both F2 products asserted
    # identity in Python before emission.  Orientation
    # (phi_ker_trivial_design.md section 0): inv_masks[i]
    # is ROW i of the inverse matrix N, bit r of
    # inv_masks[i] = N[i][r] and selects cert row r, so
    # the Lean inv_ok is the combo form N * M = I: the
    # XOR of the cert masks selected by inv_masks[i]
    # equals the unit mask 2^i.  This is the side kernel
    # triviality consumes; M * N = I alone would not be.
    n = reg["t"]
    inv_rows = f2_inverse_rows(masks, n)
    m_mat = [[(masks[r] >> i) & 1 for i in range(n)] for r in range(n)]
    ident = [[1 if r == c else 0 for c in range(n)] for r in range(n)]
    refuse_assert(f2_mat_mul(inv_rows, m_mat) == ident,
                  "inverse witness: N * M is not the identity")
    refuse_assert(f2_mat_mul(m_mat, inv_rows) == ident,
                  "inverse witness: M * N is not the identity")
    inv_masks = [
        sum(inv_rows[i][r] << r for r in range(n)) for i in range(n)
    ]
    # Combo form, entrywise as emitted: XOR of selected
    # cert masks is the unit mask, for every inverse row.
    for i in range(n):
        combo = 0
        for r in range(n):
            if inv_rows[i][r]:
                combo ^= masks[r]
        refuse_assert(
            combo == (1 << i),
            f"inverse witness: combo of row {i} is {combo}, "
            f"expected {1 << i}",
        )
    # Mutation binding (design section 5, M4): flipping a
    # bit of an inverse row changes its combo by XOR with
    # the corresponding cert mask, binding only if that
    # mask is nonzero; flipping a cert-mask bit breaks
    # inv_ok only if some inverse row selects that row.
    # Assert both, plus inverse rows nonzero, explicitly
    # rather than deriving them from invertibility.
    refuse_assert(
        all(m != 0 for m in masks),
        "cert masks: a cert mask is zero (M4 flip not binding)",
    )
    refuse_assert(
        all(s != 0 for s in inv_masks),
        "inverse witness: an inverse row mask is zero",
    )
    refuse_assert(
        all(any(inv_rows[i][r] for i in range(n)) for r in range(n)),
        "inverse witness: a cert row is selected by no "
        "inverse row (M4 flip not binding)",
    )
    refuse_assert(
        all(m < (1 << n) for m in masks)
        and all(s < (1 << n) for s in inv_masks),
        "cert/inverse masks not below 2^n",
    )
    return result_line, rows, scaled, masks, inv_masks


# ------------------------------------------------------------- Lean emission
# Header template is token-clean by construction (G4): block
# comment only, no string literals anywhere in the emitted
# file, no double-quote character, none of the forbidden
# words, no line-initial hash, identification and
# true-generator fields spelled in words (no bare shorthand
# of the banned kind).  The scan in check_emitted_text is
# the backstop; a trip there is a template defect to fix,
# not a refusal to route around.

def fmt_int_list(values: list[int]) -> str:
    return "[" + ", ".join(str(v) for v in values) + "]"


def emit_lean(reg: dict, result_line: str,
              rows: list[tuple[int, list[int], list[int]]],
              scaled: list[list[int]], masks: list[int],
              inv_masks: list[int]) -> str:
    result_fields_quoted = result_line.replace(chr(34), "")
    coeff_lines = "\n".join(
        f"    {fmt_int_list(row)}," for row in scaled
    ).rstrip(",")
    row_lines = "\n".join(
        f"    ({p}, {fmt_int_list(h)}, {mask}),"
        for (p, h, _bits), mask in zip(rows, masks)
    ).rstrip(",")
    # phi_lean_oom_redesign: one decide +kernel per row,
    # emitted cheap-first by h degree (ties in log order)
    # with the max-degree row (deg 17 at t10) last, so no
    # single kernel evaluation carries all rows and the
    # expensive row is reached only after the cheap rows
    # have passed.  rows_ok is then assembled by rewriting
    # with the per-row theorems, never by decide over
    # certRows.all (asserted in check_emitted_text).
    row_literals = [
        f"({p}, {fmt_int_list(h)}, {mask})"
        for (p, h, _bits), mask in zip(rows, masks)
    ]
    row_degrees = [len(h) - 1 for _p, h, _bits in rows]
    row_ok_order = sorted(
        range(len(rows)), key=lambda i: (row_degrees[i], i)
    )
    refuse_assert(
        [row_degrees[i] for i in row_ok_order]
        == sorted(row_degrees),
        "row_ok emission order is not cheap-first",
    )
    refuse_assert(
        row_degrees[row_ok_order[-1]] == max(row_degrees),
        "row_ok max-degree row is not emitted last",
    )
    row_ok_lines = "\n\n".join(
        f"theorem row_ok_{i} : rowOk {row_literals[i]}"
        " = true := by\n  decide +kernel"
        for i in row_ok_order
    )
    rows_ok_chain = " &&\n      ".join(
        f"rowOk {lit}" for lit in row_literals
    ) + " && true"
    rows_ok_simp = ", ".join(
        f"row_ok_{i}" for i in range(len(rows))
    )
    a0_scaled = fmt_int_list(scaled[0])
    s_fin = fmt_int_list(reg["s_fin"])
    inv = fmt_int_list(inv_masks)

    header = f"""/-
t10 phi finite layer, generator emitted.  Do not hand edit.
Sole writer: drafts/gen_phi_bridge.py, curve selector t10.
Row order is the log order, the greedy rank increasing
provenance order, never sorted.  Every number below derives
from the two pinned inputs through the generator.

Pinned inputs, sha256:
  phi log drafts/delta_unit_legendre_t10_20261220.log
    {reg["log_sha256"]}
  selmer export drafts/t10_selmer_fast_v3.json
    {reg["selmer_sha256"]}
RESULT fields quoted with quote characters removed, not
verbatim:
  {result_fields_quoted}

Ceiling, whole: this file is the t10 phi finite layer
only.  The delta_unit upper bound zero conclusion is
conditional on labelled inputs that are absent from this
file.  delta_class is open at t10 with honest slack value
five, and a shave of three is owed conditional on
unproved two-tower finiteness if that route is taken.
Rank bound use is provisional on the unit-identification
field and on the true-generator field, both spelled out
here and neither discharged here.  The sigma and
condition-two route at t10 is not de-conditioned by this
file, and the GRH label is unmoved.  Nothing in this file
claims a total delta conclusion, a removed GRH label, or
a closed t10.  Phi contributes zero submittable bytes
until the full acceptance gate for this prototype passes.

Packaging decision recorded: the scaled unit coefficients
below enter as unidentified transcribed data.  Their
identification with the true unit generators of the field
is an explicit labelled field owed by a future labelled
layer, and no corollary may be quoted from this file
without that identification field discharged or carried.

Finite layer only: no labelled structure and no corollary
are stated here.  The owed labelled fields are the unit
identification field, the Dedekind rows field, the
symbol-is-Legendre field including the inverse-of-two
scaling, and the delta_unit bound field with its rank and
torsion accounting.  Their types are to be written and
reviewed before any of them is stated.

Generator-asserted items that rowOk does not check: each
row prime p is prime, and p divides no coefficient
denominator.  At t10 the denominators lie in the set
containing one and two, so p odd covers the denominator
item; both items are owed to the future Dedekind rows
field type.  The conditions rowOk checks are not claimed
to be the whole of the Dedekind hypotheses.

Inverse witness orientation: invMasks entry i is row i
of the inverse of the mask matrix, bit r of that entry
is the inverse matrix entry in row i and column r, and
it selects cert row r.  inv_ok states the combo form of
inverse times mask matrix equals identity over the field
of two elements: the xor of the cert masks selected by
invMasks entry i equals the unit mask two to the i.
ker_trivial derives triviality of the kernel of the ten
cert masks from inv_ok by the fuel induction lemma stack
below, with no core bitwise operations named and no case
enumeration decide.  It is a statement about the ten
transcribed masks only; the ceiling above is unchanged.
-/
"""

    body = f"""
namespace {reg["namespace"]}

def t10t : Nat := {reg["t"]}

def t10deg : Nat := {reg["degree"]}

def t10index : Nat := {reg["index"]}

def t10Sfin : List Nat := {s_fin}

def t10slackB : Nat := {reg["honest_slack"]}

/-- Twice the transcribed unit coefficients, ascending,
ten rows of length nineteen.  Unidentified data: see the
header packaging decision. -/
def unitCoeffs2 : List (List Int) :=
  [
{coeff_lines}
  ]

/-- Certificate rows as (p, h, mask), mask the sum over i
of bits i times two to the i, in log order. -/
def certRows : List (Nat × List Nat × Nat) :=
  [
{row_lines}
  ]

/-- Inverse rows: entry i is row i of the inverse of the
mask matrix, bit r selecting cert row r.  See header. -/
def invMasks : List Nat := {inv}

def certMasks : List Nat := certRows.map fun row => row.2.2

/-- Trim trailing zeros; the zero polynomial is []. -/
def trim : List Nat -> List Nat
  | [] => []
  | [x] => if x == 0 then [] else [x]
  | x :: y :: ys =>
      match trim (y :: ys) with
      | [] => if x == 0 then [] else [x]
      | z :: zs => x :: z :: zs

def addMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], b => trim (b.map fun c => c % p)
  | a, [] => trim (a.map fun c => c % p)
  | x :: xs, y :: ys => trim ((x + y) % p :: addMod p xs ys)

def subMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], b => trim (b.map fun c => (p - c % p) % p)
  | a, [] => trim (a.map fun c => c % p)
  | x :: xs, y :: ys =>
      trim (((x % p) + p - (y % p)) % p :: subMod p xs ys)

def scaleMod (p c : Nat) (a : List Nat) : List Nat :=
  trim (a.map fun x => (x * c) % p)

/-- Schoolbook product, coefficients reduced mod p at
each step.  Structural recursion on the first factor. -/
def mulMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], _ => []
  | x :: xs, b => addMod p (scaleMod p x b) (0 :: mulMod p xs b)

def lastOrZero : List Nat -> Nat
  | [] => 0
  | [x] => x
  | _ :: xs => lastOrZero xs

def shiftPoly : Nat -> List Nat -> List Nat
  | 0, a => a
  | k + 1, a => 0 :: shiftPoly k a

/-- Remainder modulo a monic polynomial, fuel bounded.
Each step cancels the leading coefficient, so the degree
drops; the fuel supplied by modPoly is the input length
plus two.  The divisor must be monic: rowOk checks this
for h, and gcdFuel normalises its divisor.  Fuel
exhaustion returns the trimmed input; in divisibility
position that fails the equality with [] unless the
input was already [], and symbol residues are
re-reduced by powMod before classification. -/
def modFuel : Nat -> Nat -> List Nat -> List Nat -> List Nat
  | 0, p, a, _ => trim (a.map fun c => c % p)
  | fuel + 1, p, a, h =>
      let a' := trim (a.map fun c => c % p)
      if decide (a'.length < h.length) then a'
      else if h == [] then a'
      else
        let k := a'.length - h.length
        let c := lastOrZero a'
        modFuel fuel p
          (subMod p a' (shiftPoly k (scaleMod p c h))) h

def modPoly (p : Nat) (a h : List Nat) : List Nat :=
  modFuel (a.length + 2) p a h

def powNat (p : Nat) : Nat -> Nat
  | 0 => 1
  | n + 1 => p * powNat p n

/-- Binary exponentiation mod h, recursing on exponent
bits by halving, never unary.  Fuel sixty-four covers
every exponent below two to the sixty-four; rowOk checks
that bound for the symbol exponent.  Fuel exhaustion on
a positive exponent returns the empty sentinel, which
fails the symbol classification. -/
def powModFuel :
    Nat -> Nat -> List Nat -> Nat -> List Nat -> List Nat
  | _, _, _, 0, _ => [1]
  | 0, _, _, _ + 1, _ => []
  | fuel + 1, p, base, e + 1, h =>
      let half :=
        powModFuel fuel p
          (modPoly p (mulMod p base base) h) ((e + 1) / 2) h
      if (e + 1) % 2 == 1 then
        modPoly p (mulMod p half base) h
      else
        half

def powMod (p : Nat) (base : List Nat) (e : Nat)
    (h : List Nat) : List Nat :=
  powModFuel 64 p (modPoly p base h) e h

/-- Binary exponentiation of a natural mod p, fuel
bounded, for the leading coefficient inverse in
monicPoly.  Fuel exhaustion returns zero. -/
def powModNatFuel : Nat -> Nat -> Nat -> Nat -> Nat
  | _, _, _, 0 => 1
  | 0, _, _, _ + 1 => 0
  | fuel + 1, p, c, e + 1 =>
      let half := powModNatFuel fuel p ((c * c) % p) ((e + 1) / 2)
      if (e + 1) % 2 == 1 then (half * c) % p else half

def monicPoly (p : Nat) (a : List Nat) : List Nat :=
  let a' := trim (a.map fun c => c % p)
  if a' == [] then []
  else
    scaleMod p (powModNatFuel 16 p (lastOrZero a') (p - 2)) a'

/-- Euclidean gcd mod p, fuel bounded.  The divisor is
normalised to monic before each reduction: modFuel
cancels the leading term assuming a monic divisor, and
successive remainders are generally non-monic, so
reducing modulo the raw remainder need not drop the
degree and would exhaust fuel into the sentinel.  The
monic normalisation uses the Fermat inverse of the
leading coefficient, valid for prime p and nonzero
leading coefficient, both holding for the emitted rows
with primality generator-asserted.  Fuel exhaustion
returns the empty sentinel, which is not [1] and so
fails the irreducibility check, never passes it. -/
def gcdFuel :
    Nat -> Nat -> List Nat -> List Nat -> List Nat
  | 0, _, _, _ => []
  | fuel + 1, p, a, b =>
      let b' := trim (b.map fun c => c % p)
      if b' == [] then monicPoly p a
      else gcdFuel fuel p b' (modPoly p a (monicPoly p b'))

/-- Gcd with fuel deg h plus two, written as h.length
plus one since deg h is h.length minus one. -/
def gcdPoly (p : Nat) (a h : List Nat) : List Nat :=
  gcdFuel (h.length + 1) p a h

/-- Irreducibility by the gcd of x to the p to the i
minus x with h equalling [1], for i from one to half
the degree of h.  The current power is carried along. -/
def irredFuel :
    Nat -> Nat -> List Nat -> List Nat -> Bool
  | 0, _, _, _ => true
  | n + 1, p, cur, h =>
      let cur' := powMod p cur p h
      (gcdPoly p (subMod p cur' [0, 1]) h == [1])
        && irredFuel n p cur' h

def irreducible (p : Nat) (h : List Nat) : Bool :=
  irredFuel ((h.length - 1) / 2) p (modPoly p [0, 1] h) h

def intCoeffMod (p : Nat) : Int -> Nat
  | Int.ofNat n => n % p
  | Int.negSucc n => (p - ((n + 1) % p)) % p

/-- One symbol bit from scaled coefficients: multiply by
the inverse of two mod p, namely (p + 1) / 2 for odd p,
reduce mod h, raise to (p to the deg h minus one) / 2.
Exactly [1] gives bit zero, exactly [p - 1] gives bit
one, anything else, including a zero residue, gives
none and so fails the row check. -/
def symbolBit (p : Nat) (h : List Nat)
    (coeffs : List Int) : Option Nat :=
  let scaled :=
    coeffs.map fun c => (intCoeffMod p c * ((p + 1) / 2)) % p
  let r := modPoly p scaled h
  if r == [] then none
  else
    let s := powMod p r ((powNat p (h.length - 1) - 1) / 2) h
    if s == [1] then some 0
    else if s == [p - 1] then some 1
    else none

def symbolMaskAux (p : Nat) (h : List Nat) :
    List (List Int) -> Nat -> Option Nat
  | [], _ => some 0
  | coeffs :: rest, bit =>
      match symbolBit p h coeffs,
          symbolMaskAux p h rest (bit * 2) with
      | some b, some m => some (b * bit + m)
      | _, _ => none

def symbolMask (p : Nat) (h : List Nat) : Option Nat :=
  symbolMaskAux p h unitCoeffs2 1

/-- Row validity.  Primality of p and the denominator
item are generator-asserted, not checked here; see the
header.  The polynomial g is z to the nineteen plus
four times the sum of z to the i for i below nineteen,
coefficients ascending, reduced mod p. -/
def rowOk (row : Nat × List Nat × Nat) : Bool :=
  let p := row.1
  let h := row.2.1
  let mask := row.2.2
  decide (p ≤ {reg["pmax"]})
    && (p % 2 == 1)
    && !(t10index % p == 0)
    && !(t10Sfin.contains p)
    && decide (2 ≤ h.length)
    && decide (h.length ≤ {reg["degree"]})
    && (lastOrZero h == 1)
    && (h.all fun c => decide (c < p))
    && (modPoly p
          (trim (List.replicate {reg["degree"]} (4 % p)
            ++ [1 % p])) h == [])
    && irreducible p h
    && decide (powNat p (h.length - 1)
          ≤ 18446744073709551616)
    && (symbolMask p h == some mask)

/-- Kernel triviality routine.  Own fuel-recursive bit
operations using only remainder and division by two,
Bool.xor, and lists; no core bitwise operation is named,
so no pin-drifting bitwise lemma names are relied on.
Fuel is the dimension throughout. -/
def pow2 : Nat -> Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

/-- Parity of the bitwise and of the low n bits: the
field-of-two-elements dot product of two masks.  Reads
only the low n bits of each argument. -/
def dotF : Nat -> Nat -> Nat -> Bool
  | 0, _, _ => false
  | n + 1, a, b =>
      Bool.xor ((a % 2 == 1) && (b % 2 == 1))
        (dotF n (a / 2) (b / 2))

/-- Xor of the low n bits, as a natural below pow2 n. -/
def xorF : Nat -> Nat -> Nat -> Nat
  | 0, _, _ => 0
  | n + 1, a, b =>
      (if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
        then 1 else 0) + 2 * xorF n (a / 2) (b / 2)

/-- Xor of the masks in ms selected by the bits of s:
bit j of the result is the sum over r of bit r of s
times bit j of the r-th mask, over the field of two
elements.  Bits of s beyond the list are ignored. -/
def comboF (n : Nat) : Nat -> List Nat -> Nat
  | _, [] => 0
  | s, m :: ms =>
      if s % 2 = 1
        then xorF n m (comboF n (s / 2) ms)
        else comboF n (s / 2) ms

/-- Unit masks one, two, four, and so on, built
recursively to match the vanishing induction below. -/
def unitMasks : Nat -> List Nat
  | 0 => []
  | n + 1 => 1 :: (unitMasks n).map (fun u => 2 * u)

/-- Inverse witness in combo form: inverse times mask
matrix equals identity, row by row as mask equalities.
This is the side kernel triviality consumes. -/
theorem inv_ok :
    invMasks.map (fun s => comboF 10 s certMasks)
      = unitMasks 10 := by
  decide +kernel

/-- L1: own list-map membership lemmas, so no core
lemma names are relied on. -/
theorem exists_of_mem_map {{α β : Type}} {{f : α -> β}}
    {{l : List α}} {{y : β}} (h : y ∈ l.map f) :
    ∃ x ∈ l, f x = y := by
  revert h
  induction l with
  | nil => intro h; cases h
  | cons x xs ih =>
    intro h
    simp only [List.map_cons, List.mem_cons] at h
    cases h with
    | inl h => exact ⟨x, by simp, h.symm⟩
    | inr h =>
      cases ih h with
      | intro x' hx' =>
        cases hx' with
        | intro hxmem hxeq =>
          exact ⟨x', by
            simp only [List.mem_cons]
            exact Or.inr hxmem, hxeq⟩

theorem mem_map_of_mem {{α β : Type}} {{f : α -> β}}
    {{x : α}} {{l : List α}} (h : x ∈ l) :
    f x ∈ l.map f := by
  revert h
  induction l with
  | nil => intro h; cases h
  | cons y ys ih =>
    intro h
    simp only [List.mem_cons] at h
    simp only [List.map_cons, List.mem_cons]
    cases h with
    | inl h => exact Or.inl (by rw [h])
    | inr h => exact Or.inr (ih h)

/-- L2: dot against the zero mask vanishes. -/
theorem dotF_zero_left :
    ∀ (n : Nat) (b : Nat), dotF n 0 b = false := by
  intro n
  induction n with
  | zero => intro b; rfl
  | succ n ih => intro b; simp [dotF, ih]

/-- L3: parity is linear in the first argument over
xorF.  Fuel induction; the step is a Bool identity in
the three low bits and the two tail dots, closed by
cases on all five Bools.  No bounds are needed. -/
theorem dotF_xorF :
    ∀ (n a b e : Nat),
      dotF n (xorF n a b) e
        = Bool.xor (dotF n a e) (dotF n b e) := by
  intro n
  induction n with
  | zero => intro a b e; rfl
  | succ n ih =>
    intro a b e
    have hx : xorF (n + 1) a b
        = (if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
            then 1 else 0)
          + 2 * xorF n (a / 2) (b / 2) := rfl
    have hmod : (xorF (n + 1) a b) % 2
        = if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
            then 1 else 0 := by
      rw [hx]
      by_cases hc :
          Bool.xor (a % 2 == 1) (b % 2 == 1) = true <;>
        simp [hc] <;> omega
    have hdiv : (xorF (n + 1) a b) / 2
        = xorF n (a / 2) (b / 2) := by
      rw [hx]
      by_cases hc :
          Bool.xor (a % 2 == 1) (b % 2 == 1) = true <;>
        simp [hc] <;> omega
    have hd : ∀ x y : Nat, dotF (n + 1) x y
        = Bool.xor ((x % 2 == 1) && (y % 2 == 1))
            (dotF n (x / 2) (y / 2)) :=
      fun x y => rfl
    rw [hd, hd, hd, hmod, hdiv, ih]
    cases ha : (a % 2 == 1) <;>
      cases hb : (b % 2 == 1) <;>
      cases he : (e % 2 == 1) <;>
      cases hx2 : dotF n (a / 2) (e / 2) <;>
      cases hy2 : dotF n (b / 2) (e / 2) <;> rfl

/-- L4: a combo of masks each orthogonal to e is
orthogonal to e.  No bound on s or on the list length
is needed for the proof. -/
theorem dotF_comboF {{n : Nat}} {{e : Nat}} :
    ∀ (ms : List Nat) (s : Nat),
      (∀ m ∈ ms, dotF n m e = false) ->
      dotF n (comboF n s ms) e = false := by
  intro ms
  induction ms with
  | nil => intro s _; exact dotF_zero_left n e
  | cons m ms ih =>
    intro s h
    have hm : dotF n m e = false := h m (by simp)
    have htail : ∀ x ∈ ms, dotF n x e = false :=
      fun x hx => h x (by
        simp only [List.mem_cons]
        exact Or.inr hx)
    by_cases hs : s % 2 = 1
    · have hcombo : comboF n s (m :: ms)
          = xorF n m (comboF n (s / 2) ms) := by
        simp [comboF, hs]
      rw [hcombo, dotF_xorF, hm, ih (s / 2) htail]
      rfl
    · have hcombo : comboF n s (m :: ms)
          = comboF n (s / 2) ms := by
        simp [comboF, hs]
      rw [hcombo]
      exact ih (s / 2) htail

/-- L5: unit-mask steps for the vanishing induction. -/
theorem dotF_succ_one (n e : Nat) :
    dotF (n + 1) 1 e = (e % 2 == 1) := by
  show Bool.xor (e % 2 == 1) (dotF n 0 (e / 2))
      = (e % 2 == 1)
  rw [dotF_zero_left]
  cases h : (e % 2 == 1) <;> rfl

theorem dotF_succ_double (n u e : Nat) :
    dotF (n + 1) (2 * u) e = dotF n u (e / 2) := by
  show Bool.xor (((2 * u) % 2 == 1) && (e % 2 == 1))
      (dotF n ((2 * u) / 2) (e / 2)) = dotF n u (e / 2)
  have h1 : (2 * u) % 2 = 0 := by omega
  have h2 : (2 * u) / 2 = u := by omega
  rw [h1, h2]
  simp

/-- L6: vanishing against all unit masks, below the
bound, forces zero.  The bound is sharp: dotF reads
only low bits, so without it pow2 n is a
counterexample. -/
theorem eq_zero_of_dotF_units :
    ∀ {{n e : Nat}}, e < pow2 n ->
      (∀ u ∈ unitMasks n, dotF n u e = false) -> e = 0 := by
  intro n
  induction n with
  | zero =>
    intro e he _
    have hpow : pow2 0 = 1 := rfl
    omega
  | succ n ih =>
    intro e he h
    have h1 : dotF (n + 1) 1 e = false :=
      h 1 (by simp [unitMasks])
    rw [dotF_succ_one] at h1
    have heven : e % 2 = 0 := by
      by_cases hmod : e % 2 = 1
      · rw [hmod] at h1
        cases h1
      · omega
    have htail : ∀ u ∈ unitMasks n,
        dotF n u (e / 2) = false := by
      intro u hu
      have hmem : 2 * u ∈ unitMasks (n + 1) := by
        show 2 * u
            ∈ 1 :: (unitMasks n).map (fun u => 2 * u)
        simp only [List.mem_cons]
        exact Or.inr (mem_map_of_mem hu)
      have hdu := h (2 * u) hmem
      rwa [dotF_succ_double] at hdu
    have hbound : e / 2 < pow2 n := by
      have hpow : pow2 (n + 1) = 2 * pow2 n := rfl
      omega
    have hhalf : e / 2 = 0 := ih hbound htail
    omega

/-- Kernel triviality of the ten transcribed cert
masks, from inv_ok via L1, L4, and L6.  A statement
about these masks only; see the header ceiling. -/
theorem ker_trivial (e : Nat) (he : e < 1024)
    (h : ∀ m ∈ certMasks, dotF 10 m e = false) :
    e = 0 := by
  apply eq_zero_of_dotF_units (n := 10) he
  intro u hu
  have hu' : u ∈ invMasks.map
      (fun s => comboF 10 s certMasks) := by
    rw [inv_ok]; exact hu
  cases exists_of_mem_map hu' with
  | intro s hs =>
    cases hs with
    | intro _ hs_eq =>
      rw [← hs_eq]
      exact dotF_comboF certMasks s h

/-- Row form of ker_trivial, for consumers that talk
about cert rows rather than masks. -/
theorem ker_trivial_rows (e : Nat) (he : e < 1024)
    (h : ∀ r ∈ certRows, dotF 10 r.2.2 e = false) :
    e = 0 := by
  apply ker_trivial e he
  intro m hm
  have hm' : m ∈ certRows.map (fun row => row.2.2) := hm
  cases exists_of_mem_map hm' with
  | intro r hr =>
    cases hr with
    | intro hrmem hreq =>
      rw [← hreq]
      exact h r hrmem

/-- Per-row rowOk checks, cheap-first by h degree with
the degree seventeen row last; each decide +kernel
carries one row only.  rows_ok below is assembled by
rewriting with these, with no decide over certRows.all. -/
{row_ok_lines}

theorem rows_ok : certRows.all rowOk = true := by
  show ({rows_ok_chain}) = true
  simp only [{rows_ok_simp}, Bool.true_and]

theorem shape_ok :
    certRows.length = 10
      ∧ unitCoeffs2.length = 10
      ∧ (unitCoeffs2.all fun r => r.length == 19) = true
      ∧ certMasks.length = 10
      ∧ invMasks.length = 10
      ∧ (certMasks.all fun m => decide (m < 1024)) = true
      ∧ (invMasks.all fun s => decide (s < 1024)) = true
      ∧ (certMasks.all fun m => !(m == 0)) = true
      ∧ (invMasks.all fun s => !(s == 0)) = true := by
  decide +kernel

theorem a0_row_ok :
    unitCoeffs2.head? = some {a0_scaled} := by
  decide +kernel

theorem constants_ok :
    t10t = {reg["t"]} ∧ t10deg = {reg["degree"]}
      ∧ t10index = {reg["index"]}
      ∧ t10slackB = {reg["honest_slack"]} := by
  decide +kernel

end {reg["namespace"]}
"""
    return header + body


def check_emitted_text(text: str, row_count: int) -> None:
    """Exec section 3 item 7: forbidden-token backstop over
    the full emitted text including comments.  Word-boundary
    regex is the pinned matching rule.  Also the
    phi_lean_oom_redesign section 6 item 6 count /
    completeness / order backstop over the emitted text
    (phi_split_static_audit section 4): exactly row_count
    per-row theorems, cheap-first, and a rows_ok assembly
    mentioning every one of them."""
    refuse_assert(
        chr(34) not in text,
        "emitted text contains a double-quote character",
    )
    for word in FORBIDDEN_WORDS:
        refuse_assert(
            re.search(r"\b" + re.escape(word) + r"\b", text) is None,
            f"emitted text contains forbidden token: {word}",
        )
    for line in text.splitlines():
        refuse_assert(
            not line.startswith("#"),
            "emitted text contains a line-initial hash",
        )
    refuse_assert(text.endswith("\n"), "emitted text lacks final newline")
    # phi_lean_oom_redesign backstop: rows_ok must be
    # assembled from the per-row row_ok_i theorems, never
    # proved by a decide over the whole certRows.all.
    refuse_assert(
        re.search(
            r"certRows\.all\s+rowOk\s*=\s*true\s*:=\s*by"
            r"\s*(?:\n\s*)?decide",
            text,
        ) is None,
        "emitted text decides over certRows.all rowOk",
    )
    # Count / completeness / order over the emitted text
    # itself, not over the Python lists that built it, so a
    # template refactor that drops, duplicates, reorders, or
    # rewrites a row theorem refuses here instead of at the
    # serialized Lean slot.  Degrees are re-parsed from the
    # emitted h literals; nothing is taken on trust from
    # emit_lean.
    refuse_assert(
        row_count >= 1,
        f"row_count {row_count} is not positive",
    )
    tuple_pat = r"\(\d+, \[[0-9, ]*\], \d+\)"
    emitted = [
        int(i)
        for i in re.findall(r"^theorem row_ok_(\d+)\b", text, re.M)
    ]
    refuse_assert(
        len(emitted) == row_count,
        f"emitted text has {len(emitted)} row_ok theorems, "
        f"expected {row_count}",
    )
    refuse_assert(
        sorted(emitted) == list(range(row_count)),
        f"row_ok theorem indices {emitted} are not exactly "
        f"0..{row_count - 1} each once",
    )
    strict = re.findall(
        r"^theorem row_ok_(\d+) : rowOk (" + tuple_pat + r")"
        r" = true := by\n  decide \+kernel$",
        text,
        re.M,
    )
    refuse_assert(
        [int(i) for i, _lit in strict] == emitted,
        "a row_ok theorem is not the single-row "
        "decide +kernel shape",
    )
    literal_by_index = {int(i): lit for i, lit in strict}
    degree_by_index = {}
    for i, lit in literal_by_index.items():
        h_coeffs = [
            c for c in re.search(r"\[([0-9, ]*)\]", lit).group(1)
            .split(",") if c.strip()
        ]
        refuse_assert(
            bool(h_coeffs),
            f"row_ok_{i} literal has an empty h list",
        )
        degree_by_index[i] = len(h_coeffs) - 1
    expected_order = sorted(
        range(row_count), key=lambda i: (degree_by_index[i], i)
    )
    refuse_assert(
        emitted == expected_order,
        f"row_ok emission order {emitted} is not cheap-first "
        f"by h degree with log-order ties {expected_order}",
    )
    # The same literals, in log order, at the other two
    # sites: certRows and the rows_ok show chain.  A drift
    # at any site refuses here, not as a defeq failure after
    # the expensive row decide has been paid for.
    log_order_literals = [
        literal_by_index[i] for i in range(row_count)
    ]
    cert_block = re.search(
        r"^def certRows[^\n]*:=\n(.*?)(?=^\S|\Z)",
        text,
        re.M | re.S,
    )
    refuse_assert(
        cert_block is not None,
        "emitted text has no certRows definition",
    )
    refuse_assert(
        re.findall(tuple_pat, cert_block.group(1))
        == log_order_literals,
        "certRows literals differ from the row_ok literals "
        "in log order",
    )
    refuse_assert(
        len(re.findall(r"^theorem rows_ok\b", text, re.M)) == 1,
        "emitted text does not have exactly one rows_ok theorem",
    )
    rows_ok_match = re.search(
        r"^theorem rows_ok : certRows\.all rowOk = true := by\n"
        r"(.*?)(?=^theorem |\Z)",
        text,
        re.M | re.S,
    )
    refuse_assert(
        rows_ok_match is not None,
        "rows_ok theorem is not the certRows.all statement",
    )
    rows_ok_block = rows_ok_match.group(1)
    refuse_assert(
        re.search(r"\bdecide\b", rows_ok_block) is None,
        "rows_ok assembly contains decide; it must assemble "
        "by rewriting with the row_ok theorems only",
    )
    refuse_assert(
        re.findall(tuple_pat, rows_ok_block) == log_order_literals,
        "rows_ok show chain literals differ from the row_ok "
        "literals in log order",
    )
    refuse_assert(
        rows_ok_block.count("&&") == row_count
        and "&& true) = true" in rows_ok_block,
        "rows_ok show chain is not one rowOk per row ending "
        "in && true",
    )
    simp_matches = re.findall(r"simp only \[([^\]]*)\]", rows_ok_block)
    refuse_assert(
        len(simp_matches) == 1,
        "rows_ok assembly does not have exactly one simp only",
    )
    simp_entries = [e.strip() for e in simp_matches[0].split(",")]
    refuse_assert(
        simp_entries
        == [f"row_ok_{i}" for i in range(row_count)]
        + ["Bool.true_and"],
        f"rows_ok simp list {simp_entries} does not mention "
        "every row_ok theorem in log order plus Bool.true_and",
    )
    refuse_assert(
        rows_ok_match.start()
        > max(
            m.start()
            for m in re.finditer(r"^theorem row_ok_\d+\b", text, re.M)
        ),
        "rows_ok is not emitted after every row_ok theorem",
    )


# ------------------------------------------------- row4 re-split (swarm119)
# Sole writer of drafts/phi_t10_split/row4split/: 20 standalone
# import-free files + MANIFEST.sha256, per
# drafts/swarm119_phi_row4_resplit.md.  The original row4.lean
# (single decide +kernel over the degree-17 row, SIGTERM in GHA
# run 50969121413) is sha-pinned and byte-untouched; each new
# slot is strictly smaller (<=1 symbol powMod, or <=1 irred
# step+gcd, or 0 decides in assembly4).  Every literal below
# (cur_i, symbol bits, coeffs rows, h, p, mask) is recomputed
# or parsed from the pinned row4.lean bytes, never transcribed
# from the spec note: a wrong literal would fail its own
# decide, and --check byte-compares the whole re-derivation.
#
# One deliberate deviation from swarm119 section 3d: the spec's
# List.Forall₂ is not in the import-free Init prelude (it is a
# Batteries/Mathlib inductive), so assembly4 defines a local
# SymbolBits inductive with the same nil/cons shape and the
# same induction proof.  Nothing else in the spec changes.

ROW4SPLIT_SOURCE = "drafts/phi_t10_split/row4.lean"
ROW4SPLIT_SOURCE_SHA256 = (
    "6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e"
    "319041a5e8a5d"
)
ROW4SPLIT_PARENT_MANIFEST = "drafts/phi_t10_split/MANIFEST.sha256"
ROW4SPLIT_PARENT_MANIFEST_SHA256 = (
    "eae67f516f17d4e24188b3e7cf3b43ee9771872def418339ad3"
    "56fb014d42a6b"
)
ROW4SPLIT_DIR = "drafts/phi_t10_split/row4split"
# Prefix classes: verbatim head -n N of row4.lean (swarm119 §3).
ROW4SPLIT_PREFIX_PINS = {
    262: (
        "299f8b27fd31ac8ec1f40203fe4123b8e7afbd3361ae81d1"
        "1560dfa417c9a679"
    ),
    284: (
        "094b29eaa328bf946f183abd156f12b548d14ecc0c372d11"
        "290f3fbedba1d30a"
    ),
    321: (
        "5fe3e009eb25aa3a44252a72449d281b596b41fe07cba9aea"
        "5fe438c18dae8b6"
    ),
}
ROW4SPLIT_ORDER = (
    ["shape_div.lean"]
    + [f"irred{i}.lean" for i in range(1, 9)]
    + [f"symbol{i}.lean" for i in range(10)]
    + ["assembly4.lean"]
)
ROW4SPLIT_PREFIX_LINES = {
    **{"shape_div.lean": 321, "assembly4.lean": 321},
    **{f"irred{i}.lean": 262 for i in range(1, 9)},
    **{f"symbol{i}.lean": 284 for i in range(10)},
}
# decide +kernel census per file (swarm119 §4 item 3).  The
# verbatim prefixes contain no decide +kernel, so the census
# counts exactly the emitted body theorems.
ROW4SPLIT_CENSUS = {
    **{"shape_div.lean": 2, "assembly4.lean": 0, "irred1.lean": 3},
    **{f"irred{i}.lean": 2 for i in range(2, 9)},
    **{f"symbol{i}.lean": 1 for i in range(10)},
}


def _nat_lit(xs: list[int]) -> str:
    return "[" + ", ".join(str(x) for x in xs) + "]"


def _row4_chain(p: str, h: str) -> str:
    """Conjuncts 1-9 of rowOk (row4.lean lines 307-317) with
    p/h substituted.  && is infixl:35 in Init, so the chain is
    left-nested and this whole text is a subterm of the full
    rowOk chain; assembly4 rewrites it as one subterm."""
    return (
        f"decide ({p} ≤ 2000)\n"
        f"      && ({p} % 2 == 1)\n"
        f"      && !(t10index % {p} == 0)\n"
        f"      && !(t10Sfin.contains {p})\n"
        f"      && decide (2 ≤ {h}.length)\n"
        f"      && decide ({h}.length ≤ 19)\n"
        f"      && (lastOrZero {h} == 1)\n"
        f"      && ({h}.all fun c => decide (c < {p}))\n"
        f"      && (modPoly {p}\n"
        f"            (trim (List.replicate 19 (4 % {p})\n"
        f"              ++ [1 % {p}])) {h} == [])"
    )


def build_row4split_files() -> tuple[dict[str, bytes], bytes]:
    """Re-derive all 20 row4split files + manifest in memory
    from the pinned row4.lean.  Refuses (Refusal) on any pin
    drift or failed recomputation; writes nothing."""
    try:
        src_bytes = Path(ROW4SPLIT_SOURCE).read_bytes()
        parent_manifest = Path(ROW4SPLIT_PARENT_MANIFEST).read_bytes()
    except OSError as exc:
        raise Refusal(f"row4split input unreadable: {exc}") from exc
    refuse_assert(
        hashlib.sha256(src_bytes).hexdigest()
        == ROW4SPLIT_SOURCE_SHA256,
        "row4split: row4.lean sha256 drift from pin "
        f"{ROW4SPLIT_SOURCE_SHA256}",
    )
    refuse_assert(
        hashlib.sha256(parent_manifest).hexdigest()
        == ROW4SPLIT_PARENT_MANIFEST_SHA256,
        "row4split: parent MANIFEST.sha256 drift from pin "
        f"{ROW4SPLIT_PARENT_MANIFEST_SHA256}",
    )
    src_lines = src_bytes.splitlines(keepends=True)
    refuse_assert(
        len(src_lines) == 584,
        f"row4split: row4.lean has {len(src_lines)} lines, "
        "expected 584",
    )
    prefixes: dict[int, str] = {}
    for n, pin in ROW4SPLIT_PREFIX_PINS.items():
        prefix = b"".join(src_lines[:n])
        refuse_assert(
            hashlib.sha256(prefix).hexdigest() == pin,
            f"row4split: prefix head -n {n} sha256 drift",
        )
        prefixes[n] = prefix.decode("utf-8")
    text = src_bytes.decode("utf-8")
    lines = text.splitlines()

    # Row 4 tuple, parsed from its theorem statement (line 581).
    m = re.fullmatch(
        r"theorem row_ok_4 : rowOk \((\d+), (\[[0-9, ]*\]), "
        r"(\d+)\) = true := by",
        lines[580],
    )
    refuse_assert(m is not None, "row4split: row_ok_4 line drift")
    p = int(m.group(1))
    h = [int(x) for x in m.group(2).strip("[]").split(", ")]
    mask = int(m.group(3))
    refuse_assert(
        (p, len(h), mask) == (7, 18, 637),
        f"row4split: parsed row (p={p}, len h={len(h)}, "
        f"mask={mask}), expected (7, 18, 637)",
    )
    h_lit = _nat_lit(h)
    refuse_assert(
        m.group(2) == h_lit, "row4split: h literal not canonical"
    )
    fuel = (len(h) - 1) // 2
    refuse_assert(fuel == 8, f"row4split: irred fuel {fuel} != 8")

    # unitCoeffs2 rows, verbatim literals (lines 86-95).
    coeffs: list[list[int]] = []
    coeffs_lits: list[str] = []
    in_coeffs = False
    for line in lines:
        if line.startswith("def unitCoeffs2"):
            in_coeffs = True
            continue
        if in_coeffs:
            stripped = line.strip()
            if stripped == "]":
                break
            if stripped == "[":
                continue
            if stripped.startswith("["):
                lit = stripped.rstrip(",")
                row = [int(x) for x in re.findall(r"-?\d+", lit)]
                refuse_assert(
                    lit == _nat_lit(row),
                    f"row4split: coeffs literal not canonical: {lit}",
                )
                coeffs.append(row)
                coeffs_lits.append(lit)
    refuse_assert(
        len(coeffs) == 10 and all(len(r) == 19 for r in coeffs),
        "row4split: unitCoeffs2 is not 10 rows of length 19",
    )

    # t10index / t10Sfin, parsed for the shape recomputation.
    index_m = re.search(r"^def t10index : Nat := (\d+)$", text, re.M)
    sfin_m = re.search(
        r"^def t10Sfin : List Nat := (\[[0-9, ]*\])$", text, re.M
    )
    refuse_assert(
        index_m is not None and sfin_m is not None,
        "row4split: t10index/t10Sfin lines drift",
    )
    t10index = int(index_m.group(1))
    t10sfin = [int(x) for x in re.findall(r"\d+", sfin_m.group(1))]

    # Recompute conjuncts 1-9, the irred chain, and the symbol
    # bits with the Python Fp mirror.  Sanity only: soundness
    # comes from the emitted decide theorems themselves.
    g = fp_trim([4 % p] * 19 + [1 % p], p)
    refuse_assert(
        p <= 2000 and p % 2 == 1 and t10index % p != 0
        and p not in t10sfin and 2 <= len(h) <= 19
        and h[-1] == 1 and all(c < p for c in h)
        and fp_mod(g, h, p) == [],
        "row4split: shape/divisibility recomputation failed",
    )
    refuse_assert(
        p ** (len(h) - 1) <= 18446744073709551616,
        "row4split: pow bound recomputation failed",
    )
    cur = [fp_mod([0, 1], h, p)]
    refuse_assert(
        cur[0] == [0, 1], "row4split: cur0 recomputation failed"
    )
    for i in range(1, fuel + 1):
        cur.append(fp_powmod(cur[-1], p, h, p))
        refuse_assert(
            fp_gcd(fp_sub(cur[i], [0, 1], p), h, p) == [1],
            f"row4split: irred gcd {i} recomputation != [1]",
        )
    bits: list[int] = []
    for i, row in enumerate(coeffs):
        # Lean symbolBit exactly: scale by (p+1)/2, reduce,
        # raise to (p^(len h - 1) - 1)/2, classify +-1.
        scaled = [((c % p) * ((p + 1) // 2)) % p for c in row]
        r = fp_mod(scaled, h, p)
        refuse_assert(
            bool(r), f"row4split: symbol{i} zero residue"
        )
        s = fp_powmod(r, (p ** (len(h) - 1) - 1) // 2, h, p)
        if s == [1]:
            bits.append(0)
        elif s == [p - 1]:
            bits.append(1)
        else:
            raise Refusal(
                f"row4split: symbol{i} value {s} is not +-1"
            )
    refuse_assert(
        sum(b << i for i, b in enumerate(bits)) == mask,
        "row4split: recomputed mask != row mask",
    )

    chain_concrete = _row4_chain(str(p), h_lit)
    chain_abstract = _row4_chain("p", "h")
    bodies: dict[str, str] = {}

    bodies["shape_div.lean"] = (
        "/-- Row4 re-split piece: rowOk conjuncts 1-9 and the\n"
        "pow bound, isolated from the irreducibility and\n"
        "symbol loads.  Generator emitted; see\n"
        "drafts/swarm119_phi_row4_resplit.md. -/\n"
        "theorem row4_shape_div :\n"
        f"    ({chain_concrete}) = true := by\n"
        "  decide +kernel\n"
        "\n"
        "theorem row4_pow_bound :\n"
        f"    decide (powNat {p} ({h_lit}.length - 1)\n"
        "      ≤ 18446744073709551616) = true := by\n"
        "  decide +kernel\n"
    )

    for i in range(1, fuel + 1):
        body = (
            f"/-- Row4 re-split piece: irreducibility step {i}\n"
            f"of {fuel} only (one exponent-{p} powMod, one gcd).\n"
            "Generator emitted; see\n"
            "drafts/swarm119_phi_row4_resplit.md. -/\n"
        )
        if i == 1:
            body += (
                f"theorem row4_cur0 : modPoly {p} [0, 1] {h_lit}"
                " = [0, 1] := by\n"
                "  decide +kernel\n"
                "\n"
            )
        body += (
            f"theorem row4_irred_step_{i} :\n"
            f"    powMod {p} {_nat_lit(cur[i - 1])} {p} {h_lit}"
            f" = {_nat_lit(cur[i])} := by\n"
            "  decide +kernel\n"
            "\n"
            f"theorem row4_irred_gcd_{i} :\n"
            f"    (gcdPoly {p} (subMod {p} {_nat_lit(cur[i])}"
            f" [0, 1]) {h_lit} == [1]) = true := by\n"
            "  decide +kernel\n"
        )
        bodies[f"irred{i}.lean"] = body

    for i in range(len(coeffs)):
        bodies[f"symbol{i}.lean"] = (
            f"/-- Row4 re-split piece: symbol bit {i} only (one\n"
            "47-bit-exponent powMod at degree 17).  Generator\n"
            "emitted; see drafts/swarm119_phi_row4_resplit.md. -/\n"
            f"theorem row4_symbol_bit_{i} :\n"
            f"    symbolBit {p} {h_lit} {coeffs_lits[i]}"
            f" = some {bits[i]} := by\n"
            "  decide +kernel\n"
        )

    irred_hyps = [f"(row4_cur0 : modPoly {p} [0, 1] {h_lit} = [0, 1])"]
    irred_hyps += [
        f"(row4_irred_step_{i} : powMod {p} {_nat_lit(cur[i - 1])}"
        f" {p} {h_lit} = {_nat_lit(cur[i])})"
        for i in range(1, fuel + 1)
    ]
    irred_hyps += [
        f"(row4_irred_gcd_{i} :\n"
        f"      (gcdPoly {p} (subMod {p} {_nat_lit(cur[i])}"
        f" [0, 1]) {h_lit} == [1]) = true)"
        for i in range(1, fuel + 1)
    ]
    irred_proof = (
        "  unfold irreducible\n"
        f"  rw [show ({h_lit}.length - 1) / 2 = {fuel} from rfl,"
        " row4_cur0,\n"
        "    irredFuel_succ_eq, row4_irred_step_1,"
        " row4_irred_gcd_1]\n"
        "  simp only [Bool.true_and]\n"
    )
    for i in range(2, fuel + 1):
        irred_proof += (
            f"  rw [irredFuel_succ_eq, row4_irred_step_{i},"
            f" row4_irred_gcd_{i}]\n"
            "  simp only [Bool.true_and]\n"
        )
    irred_proof += "  rfl\n"

    symbol_hyps = [
        f"(row4_symbol_bit_{i} : symbolBit {p} {h_lit}"
        f" {coeffs_lits[i]} = some {bits[i]})"
        for i in range(len(coeffs))
    ]

    def cons_expr(i: int, indent: str) -> str:
        if i == len(coeffs):
            return "SymbolBits.nil"
        return (
            f"(SymbolBits.cons row4_symbol_bit_{i}\n"
            f"{indent}  {cons_expr(i + 1, indent + '  ')})"
        )

    rows_lit = (
        "[\n"
        + ",\n".join(f"        {lit}" for lit in coeffs_lits)
        + "]"
    )
    bodies["assembly4.lean"] = (
        "/-- Row4 re-split assembly piece: implication only,\n"
        "no kernel computation.  The hypothesis types are\n"
        "exactly the decide pieces' conclusions; row4 counts\n"
        "as proved only when all 20 pieces pass and this\n"
        "chain is cited (swarm119 section 5).  Generator\n"
        "emitted; see drafts/swarm119_phi_row4_resplit.md. -/\n"
        "def bitsValue : List Nat -> Nat -> Nat\n"
        "  | [], _ => 0\n"
        "  | b :: bs, bit => b * bit + bitsValue bs (bit * 2)\n"
        "\n"
        "/-- Local nil/cons relation between coefficient rows\n"
        "and symbol bits.  List.Forall₂ is not in the\n"
        "import-free Init prelude, so it is not used here. -/\n"
        "inductive SymbolBits (p : Nat) (h : List Nat) :\n"
        "    List (List Int) -> List Nat -> Prop\n"
        "  | nil : SymbolBits p h [] []\n"
        "  | cons {c : List Int} {b : Nat}\n"
        "      {rows : List (List Int)} {bits : List Nat} :\n"
        "      symbolBit p h c = some b\n"
        "        -> SymbolBits p h rows bits\n"
        "        -> SymbolBits p h (c :: rows) (b :: bits)\n"
        "\n"
        "theorem symbolMaskAux_of_symbolBits {p : Nat}"
        " {h : List Nat}\n"
        "    {rows : List (List Int)} {bits : List Nat}\n"
        "    (H : SymbolBits p h rows bits) (bit : Nat) :\n"
        "    symbolMaskAux p h rows bit\n"
        "      = some (bitsValue bits bit) := by\n"
        "  induction H generalizing bit with\n"
        "  | nil => rfl\n"
        "  | cons hc _ ih =>"
        " simp [symbolMaskAux, bitsValue, hc, ih]\n"
        "\n"
        "theorem irredFuel_succ_eq (n p : Nat)"
        " (cur h : List Nat) :\n"
        "    irredFuel (n + 1) p cur h =\n"
        "      ((gcdPoly p (subMod p (powMod p cur p h) [0, 1]) h\n"
        "          == [1])\n"
        "        && irredFuel n p (powMod p cur p h) h) := rfl\n"
        "\n"
        "theorem rowOk_of_parts {p : Nat} {h : List Nat}"
        " {mask : Nat}\n"
        f"    (hA : ({chain_abstract}) = true)\n"
        "    (hI : irreducible p h = true)\n"
        "    (hP : decide (powNat p (h.length - 1)\n"
        "            ≤ 18446744073709551616) = true)\n"
        "    (hS : (symbolMask p h == some mask) = true) :\n"
        "    rowOk (p, h, mask) = true := by\n"
        f"  show ({chain_abstract}\n"
        "      && irreducible p h\n"
        "      && decide (powNat p (h.length - 1)\n"
        "            ≤ 18446744073709551616)\n"
        "      && (symbolMask p h == some mask)) = true\n"
        "  simp only [hA, hI, hP, hS, Bool.true_and]\n"
        "\n"
        "theorem row4_irreducible_of\n"
        "    " + "\n    ".join(irred_hyps) + " :\n"
        f"    irreducible {p} {h_lit} = true := by\n"
        + irred_proof
        + "\n"
        "theorem row4_symbolMask_of\n"
        "    " + "\n    ".join(symbol_hyps) + " :\n"
        f"    symbolMask {p} {h_lit} = some {mask} := by\n"
        "  unfold symbolMask\n"
        f"  show symbolMaskAux {p} {h_lit}\n"
        f"      {rows_lit} 1 = some {mask}\n"
        "  exact symbolMaskAux_of_symbolBits\n"
        f"    {cons_expr(0, '    ')} 1\n"
        "\n"
        "theorem row_ok_4_of\n"
        f"    (row4_shape_div : ({chain_concrete}) = true)\n"
        "    (row4_pow_bound :\n"
        f"      decide (powNat {p} ({h_lit}.length - 1)\n"
        "        ≤ 18446744073709551616) = true)\n"
        f"    (row4_irreducible : irreducible {p} {h_lit}"
        " = true)\n"
        f"    (row4_symbolMask : symbolMask {p} {h_lit}"
        f" = some {mask}) :\n"
        f"    rowOk ({p}, {h_lit}, {mask}) = true := by\n"
        "  exact rowOk_of_parts row4_shape_div"
        " row4_irreducible\n"
        "    row4_pow_bound (by simp [row4_symbolMask])\n"
    )

    refuse_assert(
        sorted(bodies) == sorted(ROW4SPLIT_ORDER),
        "row4split: body set != 20-file order set",
    )
    files: dict[str, bytes] = {}
    for name in ROW4SPLIT_ORDER:
        text_out = (
            prefixes[ROW4SPLIT_PREFIX_LINES[name]]
            + "\n"
            + bodies[name]
            + "\nend GoormaghtighH2PhiT10\n"
        )
        files[name] = text_out.encode("utf-8")
    manifest = "".join(
        f"{hashlib.sha256(files[name]).hexdigest()}"
        f"  {ROW4SPLIT_DIR}/{name}\n"
        for name in ROW4SPLIT_ORDER
    ).encode("utf-8")
    check_row4split_files(files, manifest, h_lit)
    return files, manifest


def check_row4split_files(
    files: dict[str, bytes], manifest: bytes, h_lit: str
) -> None:
    """Structural assertions over the re-derived bytes
    (swarm119 §4 item 3): prefix pins, decide census, h
    literal in every piece, theorem names unique across the
    20 files, no imports, manifest binds every file."""
    refuse_assert(
        sorted(files) == sorted(ROW4SPLIT_ORDER)
        and len(files) == 20,
        "row4split check: file set is not the 20 pieces",
    )
    theorem_names: list[str] = []
    for name in ROW4SPLIT_ORDER:
        data = files[name]
        text = data.decode("utf-8")
        n = ROW4SPLIT_PREFIX_LINES[name]
        head = b"".join(data.splitlines(keepends=True)[:n])
        refuse_assert(
            hashlib.sha256(head).hexdigest()
            == ROW4SPLIT_PREFIX_PINS[n],
            f"row4split check: {name} prefix pin drift",
        )
        refuse_assert(
            text.count("decide +kernel") == ROW4SPLIT_CENSUS[name],
            f"row4split check: {name} decide census "
            f"{text.count('decide +kernel')} != "
            f"{ROW4SPLIT_CENSUS[name]}",
        )
        refuse_assert(
            h_lit in text,
            f"row4split check: {name} lacks the h literal",
        )
        refuse_assert(
            re.search(r"^import ", text, re.M) is None,
            f"row4split check: {name} has an import line",
        )
        refuse_assert(
            text.count("\nend GoormaghtighH2PhiT10\n") == 1
            and text.endswith("end GoormaghtighH2PhiT10\n"),
            f"row4split check: {name} namespace end drift",
        )
        for word in FORBIDDEN_WORDS:
            refuse_assert(
                re.search(r"\b" + re.escape(word) + r"\b", text)
                is None,
                f"row4split check: {name} has forbidden {word}",
            )
        theorem_names += re.findall(
            r"^theorem ([A-Za-z0-9_]+)", text, re.M
        )
    refuse_assert(
        len(theorem_names) == len(set(theorem_names)),
        f"row4split check: theorem names not unique: "
        f"{theorem_names}",
    )
    expected_manifest = "".join(
        f"{hashlib.sha256(files[name]).hexdigest()}"
        f"  {ROW4SPLIT_DIR}/{name}\n"
        for name in ROW4SPLIT_ORDER
    ).encode("utf-8")
    refuse_assert(
        manifest == expected_manifest,
        "row4split check: manifest does not bind the 20 files",
    )


def row4split_main(check: bool, out_dir: Path) -> int:
    try:
        files, manifest = build_row4split_files()
    except Refusal as exc:
        print(f"REFUSE {exc}", file=sys.stderr)
        print("RESULT phi_t10_row4split FAIL")
        return 2
    expected = {**files, "MANIFEST.sha256": manifest}
    if check:
        ok = True
        on_disk = (
            sorted(p.name for p in out_dir.iterdir() if p.is_file())
            if out_dir.is_dir()
            else []
        )
        if on_disk != sorted(expected):
            ok = False
            print(
                f"DRIFT file set on disk {on_disk} != "
                f"{sorted(expected)}"
            )
        for name in ROW4SPLIT_ORDER + ["MANIFEST.sha256"]:
            path = out_dir / name
            got = path.read_bytes() if path.is_file() else b""
            match = got == expected[name]
            ok = ok and match
            print(
                f"{'OK' if match else 'DRIFT'} {name} "
                f"bytes={len(got)} "
                f"lines={got.decode(errors='replace').count(chr(10))} "
                f"sha256={hashlib.sha256(got).hexdigest()}"
            )
        print(
            "RESULT phi_t10_row4split_check "
            + ("PASS" if ok else "FAIL")
        )
        return 0 if ok else 2
    # Emit: sole writer.  Refuse unexpected files in the target
    # directory; write each file via tmp + os.replace.
    try:
        out_dir.mkdir(parents=True, exist_ok=True)
        extra = sorted(
            p.name
            for p in out_dir.iterdir()
            if p.is_file() and p.name not in expected
        )
        if extra:
            print(
                f"REFUSE row4split emit: unexpected files in "
                f"{out_dir}: {extra}",
                file=sys.stderr,
            )
            print("RESULT phi_t10_row4split_emit FAIL")
            return 2
        for name in ROW4SPLIT_ORDER + ["MANIFEST.sha256"]:
            tmp_path = out_dir / (name + ".tmp")
            tmp_path.write_bytes(expected[name])
            os.replace(tmp_path, out_dir / name)
    except OSError as exc:
        print(f"REFUSE row4split emit failed: {exc}", file=sys.stderr)
        print("RESULT phi_t10_row4split_emit FAIL")
        return 2
    # The pinned inputs must be byte-untouched by the emit.
    for path, pin in (
        (ROW4SPLIT_SOURCE, ROW4SPLIT_SOURCE_SHA256),
        (
            ROW4SPLIT_PARENT_MANIFEST,
            ROW4SPLIT_PARENT_MANIFEST_SHA256,
        ),
    ):
        digest = hashlib.sha256(Path(path).read_bytes()).hexdigest()
        if digest != pin:
            print(
                f"REFUSE row4split emit: {path} changed",
                file=sys.stderr,
            )
            print("RESULT phi_t10_row4split_emit FAIL")
            return 2
    for name in ROW4SPLIT_ORDER + ["MANIFEST.sha256"]:
        data = expected[name]
        print(
            f"EMITTED {out_dir}/{name} bytes={len(data)} "
            f"lines={data.decode().count(chr(10))} "
            f"sha256={hashlib.sha256(data).hexdigest()}"
        )
    print("RESULT phi_t10_row4split_emit PASS")
    return 0


# --------------------------------------------------------------------- main

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Emit the t10 phi finite-layer Lean bridge."
    )
    parser.add_argument("--curve", required=False,
                        help="curve selector; prototype supports t10 only")
    parser.add_argument(
        "--row4split",
        action="store_true",
        help="emit the row4 re-split (20 files + manifest) "
        "instead of the bridge; run from repo root",
    )
    parser.add_argument(
        "--row4split-dir",
        default=ROW4SPLIT_DIR,
        help="row4 re-split output directory",
    )
    parser.add_argument(
        "--log",
        default="drafts/delta_unit_legendre_t10_20261220.log",
        help="pinned phi log path",
    )
    parser.add_argument(
        "--selmer",
        default="drafts/t10_selmer_fast_v3.json",
        help="pinned Selmer export path",
    )
    parser.add_argument(
        "--out",
        default="drafts/h2_phi_t10_bridge.lean",
        help="emitted Lean path",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="regenerate and byte-compare; never write",
    )
    args = parser.parse_args(argv)

    if args.row4split:
        return row4split_main(args.check, Path(args.row4split_dir))
    if args.curve not in REGISTRY:
        print(
            f"REFUSE curve selector {args.curve!r} not in registry "
            f"{sorted(REGISTRY)}",
            file=sys.stderr,
        )
        return 2
    reg = REGISTRY[args.curve]
    out_path = Path(args.out)
    # Record out-file state before anything, so a refusal
    # report can state untouched-ness from evidence.  The
    # write below is the only mutation and happens last.
    out_before = (
        hashlib.sha256(out_path.read_bytes()).hexdigest()
        if out_path.exists() else None
    )
    try:
        result_line, rows, scaled, masks, inv_masks = load_inputs(
            reg, Path(args.log), Path(args.selmer)
        )
        text = emit_lean(reg, result_line, rows, scaled, masks, inv_masks)
        check_emitted_text(text, len(rows))
    except Refusal as exc:
        out_after = (
            hashlib.sha256(out_path.read_bytes()).hexdigest()
            if out_path.exists() else None
        )
        untouched = "untouched" if out_after == out_before else "CHANGED"
        print(
            f"REFUSE {exc} (out file {untouched}: "
            f"sha256 before={out_before} after={out_after})",
            file=sys.stderr,
        )
        return 2

    data = text.encode("utf-8")
    digest = hashlib.sha256(data).hexdigest()
    if args.check:
        if not out_path.exists():
            print(
                f"REFUSE check mode: out file {out_path} does not exist",
                file=sys.stderr,
            )
            return 2
        existing = out_path.read_bytes()
        if existing != data:
            print(
                f"REFUSE check mode: {out_path} differs from "
                f"regenerated bytes (existing sha256 "
                f"{hashlib.sha256(existing).hexdigest()}, "
                f"regenerated sha256 {digest})",
                file=sys.stderr,
            )
            return 2
        print(f"CHECK OK {out_path} byte-identical sha256 {digest}")
        return 0

    tmp_path = out_path.with_name(out_path.name + ".tmp")
    try:
        tmp_path.write_bytes(data)
        os.replace(tmp_path, out_path)
    except OSError as exc:
        print(f"REFUSE write failed: {exc}", file=sys.stderr)
        return 2
    print(
        f"EMITTED {out_path} bytes={len(data)} "
        f"lines={text.count(chr(10))} sha256 {digest}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer
# Trouble: the first template hid two defects where the
# exec checklist was vaguest (gen_phi_bridge_audit.md):
# gcdFuel reduced modulo non-monic remainders while
# modFuel assumes a monic divisor, and inv_ok emitted the
# M * N column form while kernel triviality needs the
# N * M row/combo form.  Either burns the serialized Lean
# slot or leaves ker_trivial unquotable after a pass.
# Rule: every Python-side arithmetic normalisation gets a
# Lean-side twin (monicPoly in gcdFuel), inverse witnesses
# are emitted in the orientation the consumer proof needs
# (combo form, phi_ker_trivial_design.md), finite F2
# routines define own fuel-recursive bit operations with
# linearity by fuel induction, and mutation-binding
# nonzero/selection facts are asserted, not hand-waved.
# Expected effect: the prototype slot runs once on a
# template that can pass rows_ok and quote ker_trivial;
# remaining failures are timing/shape measurements.
# Guessed: Lean routine spellings (structural recursion,
# equation-lemma simp unfolding, omega, Bool case bash,
# decide +kernel) are untested by this agent per scope --
# compile check of this generator only, no Lean run, no
# generator run -- so the serialized main check is the
# first test of the emitted shape.  Not guessed: pins,
# registry numbers, row sequence, denominator set, symbol
# and irreducibility algorithms, inverse orientation,
# combo identity (asserted in Python before emission).
# Addendum (swarm61): row 0 refused with p=5 dividing a
# denominator because the assert read p % den != 0, which
# is false for every p when den = 1; p divides den is
# den % p == 0.  Rule: read every divisibility assert
# aloud as "Y does not divide X" for X % Y != 0 and test
# the den = 1 / X = 1 edge before the first generator
# run; audit found no other inverted refuse assert.
# Addendum (swarm61b): main retry1 then refused on h
# degrees: registry expected row 6 degree 2, copied from
# the design sheet, but CERT_JSON row 6 is h=[4, 1],
# degree 1.  Rule: registry expected values are derived
# mechanically from the pinned CERT_JSON/RESULT/export
# (sha256 pins in REGISTRY), never transcribed from a
# design sheet; a sheet sequence is a claim to audit
# against the pinned bytes before the first run, exactly
# as swarm61b re-audited p sequence, RESULT fields,
# Pmax, slack, S_fin, certifyMode, denominators, pins
# (all agree; h row 6 was the sole mismatch).  Generator
# not run by this agent per scope; main rerun is the test.
# Addendum (swarm65): rows_ok was one decide +kernel over
# certRows.all rowOk, so the kernel carried all ten rows
# (incl. the deg-17 row) in a single evaluation -- the
# OOM shape.  Rule: split finite checks per row, emit
# cheap-first by h degree with the max-degree row last,
# reassemble the .all statement by rewriting only, and
# assert in check_emitted_text that no decide over
# certRows.all re-enters the emitted text.  Generator
# and Lean not run by this agent per scope; py_compile
# only, so show/simp-only assembly is untested until the
# serialized main check.
# Addendum (swarm71): the swarm65 backstop banned only an
# immediate decide over certRows.all; count, completeness,
# and emission order of the row_ok theorems lived only in
# the Python lists that built them, so a template refactor
# could drop, duplicate, reorder, or desync a row and the
# first witness would be the serialized Lean slot
# (phi_split_static_audit section 4, redesign section 6
# item 6).  Rule: check_emitted_text re-derives count,
# index set, cheap-first order (degrees re-parsed from the
# emitted h literals, log-order ties), literal identity
# across certRows / row_ok / show chain, simp-list
# completeness, and no-decide-anywhere in the rows_ok
# block, from the emitted text alone.  Generator and Lean
# not run by this agent per scope; py_compile only, so a
# false refuse at main emit is the first test -- loud,
# named, and out-file-untouched by construction.
# Addendum (swarm120): row4 re-split mode (--row4split) added
# per swarm119.  Trouble: the spec's assembly lemma used
# List.Forall₂, which is not in the import-free Init prelude
# (Batteries/Mathlib), so the spec as written would not
# elaborate in a standalone file.  Rule: in import-free
# pieces, verify every non-prefix name against the Init
# sources before emitting; where a spec names a library
# inductive, emit a local nil/cons inductive with the same
# shape (SymbolBits) and record the deviation in the file
# and the report, never silently.  Also verified from Init
# sources: && is infixl:35 (left-nested chain, so conjuncts
# 1-9 are one subterm) and Bool.true_and / BEq.rfl are core
# simp lemmas.  Lean not run by this agent per scope; the
# 20 GHA slots are the first test of the assembly proof
# scripts, each decide piece is self-binding.
