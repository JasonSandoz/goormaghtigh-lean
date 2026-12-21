#!/usr/bin/env python3
"""t12 S-ideal parity identification from the Selmer export.  Light, pure Python.

Scope (one lane only): verify, from drafts/t12_selmer_fast_v3.json alone
plus the pinned splitting types printed by its exporter, that the
computed ambient basis has the S-ideal valuation-parity shape its
accounting claims:

    t = 12, deg K = 23, signature (1, 11), genus 11
    S_fin = [2, 3, 131, 1093, 1677323, 30156950740058633]
    |S_K| = 27 prime ideals above S_fin (1 dyadic + 26 odd)
    ambientDim = 39 = 1 (a0 = -1) + 11 (fundamental units a1..a11)
                      + 27 (one generator per S-prime)
    B12 = threshold - kerDimUpper = 9 - 7 = 2   (honest slack)

Ambient order is pinned by the exporter (t12_selmer_fast_v3.gp):
a0 = -1, a1..a11 = bnf.fu, a12 = z^12/2 (dyadic prime generator),
a13..a38 = bnfisprincipal generators for the 26 odd S-primes, in
idealprimedec order per rational prime.  The claimed parity map

    V : F2^39 -> F2^27,   V(e_j)_P = v_P(a_j) mod 2   (P in S_K)

is therefore: columns 0..11 zero (units), column 12 = e_{P2},
columns 13..38 = the 26 odd unit vectors.  Hence rank(V) = 27 and
ker(V) = span of the 12 unit columns, dim 12.  This script checks
that matrix (rank/kernel over F2) and cross-checks every column
against the export by EXACT norm computation (Bareiss resultant
Res(g, A_j), g = z^23 + 4(z^22 + ... + 1), no CAS):

    |N(a_j)| = 1        j = 0..11   (units)
    N(a12)   = 2
    |N(a_{13+k})| = p_k^{f_k}       (principal gen of P_k | p_k,
                                     residue degree f_k)
    sign(N(a_j)) and v_p(N(a_j)) mod 2 match export normRows exactly.

Splitting types (e, f) per rational prime are pinned below from the
exporter log `dec` lines; each prime must satisfy sum e*f = 23 and
the counts must total |S_K| = 27.  Exact norm = p^f is a strong
consistency check on the pinned (p, f) per column, but it does not
by itself prove (a_{13+k}) = P_k as ideals (another combination of
primes above p_k with the same weighted f-sum has the same norm),
and columns with equal (p, f) are interchangeable.  The parity
matrix is therefore verified up to that identification, resting on
the exporter's bnfisprincipal order for the column-to-prime naming.

CEILING, whole: identification/accounting only.  This pays NOTHING
toward delta_class <= B12 = 2: the class group (computed trivial,
clgpOrder = 1) and the principal-generator existence are
GRH-conditional bnfinit output (certifyMode = 0; t12 full certify
EXIT:124 @900 on record), so GRH label at t12 is unchanged, the
rank-bound leaf does not close, and sigma/cond2 is untouched
(delta = 0 total would be needed there, not delta_class <= 2).
Quote only with route + B12 = 2 + GRH-conditional in one sentence.

Mutations: --self-test (default) runs the validator on in-memory
mutated copies (flipped norm bit/sign, wrong ambientDim/fuCount/
clgpOrder/slack, altered a12, swapped principal columns, altered
splitting type, altered descent prime); every mutation must be
rejected.  A mutation that passes is a script failure.

Acceptance: EXIT:0 and
  RESULT delta_t12_sideal_parity pass=1 t=12 deg=23 B12=2 SK=27
         ambient=39 parity_rank=27 parity_ker=12 norms_exact=39
         mutations_rejected=<n>/<n> delta_paid=0 grh=conditional
Missing RESULT = failure even on EXIT:0.

Friction footer: first run failed col a1 norm sign -- Sylvester
block order in the resultant flips sign when deg(g)*deg(A) is odd,
and a1 (deg 13) was the only odd-degree column among the units, so
every even-degree column passed and masked the convention bug.
Rule: resultant/norm code ships a sign witness with odd deg(A)
against a known norm (here a1, N = -1 per export normRows and the
delta_unit t12 log) before any column is trusted.
"""

from __future__ import annotations

import copy
import json
import sys
from fractions import Fraction
from math import gcd
from pathlib import Path

EXPORT = Path(__file__).with_name("t12_selmer_fast_v3.json")

S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
# (e, f) per prime ideal above p, exporter `dec` lines, idealprimedec order.
SPLITTING = {
    2: [(23, 1)],
    3: [(2, 1), (3, 1), (3, 2), (3, 2), (3, 2)],
    131: [(1, 1), (2, 1), (1, 2), (1, 4), (1, 14)],
    1093: [(1, 1), (2, 1), (1, 2), (1, 3), (1, 7), (1, 8)],
    1677323: [(2, 1), (1, 5), (1, 16)],
    30156950740058633: [(1, 1), (1, 1), (2, 1), (1, 2), (1, 3), (1, 7), (1, 7)],
}
DEG = 23
B12 = 2


def fail(msg: str) -> None:
    raise ValueError(msg)


def exact_norm(coeffs: list[list[str]]) -> Fraction:
    """N(A(z)) for A ascending coeff pairs, K = Q[z]/(g), g monic deg 23.

    N(A(z)) = Res(g, A) / lc(g)^deg(A) = Res(g, A) since g is monic,
    computed as a Sylvester determinant by fraction-free Bareiss.
    A is scaled to integers first; the scale is divided back out.
    """
    a = [Fraction(int(n), int(d)) for n, d in coeffs]
    while a and a[-1] == 0:
        a.pop()
    if not a:
        fail("zero ambient generator")
    den = 1
    for c in a:
        den = den * c.denominator // gcd(den, c.denominator)
    ai = [int(c * den) for c in a]            # ascending
    gi = [4] * DEG + [1]                     # g ascending
    m, n = DEG, len(ai) - 1
    size = m + n
    mat = [[0] * size for _ in range(size)]
    ad, gd = ai[::-1], gi[::-1]              # descending for Sylvester
    # Res(g, A): deg(A) rows of g shifts, then deg(g) rows of A shifts.
    # Block order matters: swapping blocks flips the sign when
    # deg(g)*deg(A) is odd (t12 col a1, deg 13, is the witness).
    for i in range(n):
        for k, c in enumerate(gd):
            mat[i][i + k] = c
    for i in range(m):
        for k, c in enumerate(ad):
            mat[n + i][i + k] = c
    sign, prev = 1, 1
    for k in range(size - 1):
        if mat[k][k] == 0:
            piv = next((r for r in range(k + 1, size) if mat[r][k] != 0), None)
            if piv is None:
                return Fraction(0)
            mat[k], mat[piv] = mat[piv], mat[k]
            sign = -sign
        for i in range(k + 1, size):
            mik = mat[i][k]
            if mik:
                for j in range(k + 1, size):
                    mat[i][j] = (mat[i][j] * mat[k][k] - mik * mat[k][j]) // prev
            else:
                for j in range(k + 1, size):
                    mat[i][j] = (mat[i][j] * mat[k][k]) // prev
            mat[i][k] = 0
        prev = mat[k][k]
    return Fraction(sign * mat[size - 1][size - 1], den ** DEG)


def f2_rank(rows: list[list[int]]) -> int:
    rows = [r[:] for r in rows if any(r)]
    rank = 0
    if not rows:
        return 0
    for col in range(len(rows[0])):
        piv = next((i for i in range(rank, len(rows)) if rows[i][col]), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        for i in range(len(rows)):
            if i != rank and rows[i][col]:
                rows[i] = [x ^ y for x, y in zip(rows[i], rows[rank])]
        rank += 1
    return rank


def validate(data: dict, splitting: dict) -> dict:
    # --- pinned export accounting -------------------------------------
    pins = {
        "t": 12, "branch": "A", "genus": 11, "degree": DEG,
        "threshold": 9, "kerDimUpper": 7, "slack": B12,
        "ambientDim": 39, "fuCount": 11, "clgpOrder": 1,
        "isoUsed": 0, "index": 2048,
    }
    for key, want in pins.items():
        if data.get(key) != want:
            fail(f"pin {key}={data.get(key)!r} != {want!r}")
    if data["threshold"] - data["kerDimUpper"] != B12:
        fail("B12 = threshold - kerDimUpper != 2")
    if data.get("descentPrimes") != S_FIN:
        fail(f"descentPrimes {data.get('descentPrimes')} != S_fin")
    if data.get("provenance", {}).get("certifyMode") != 0:
        fail("certifyMode != 0: GRH ceiling statement would be wrong")

    # --- splitting types: |S_K| = 27, sum e*f = deg per prime --------
    if sorted(splitting) != S_FIN:
        fail("splitting prime set != S_fin")
    primes = []  # (p, e, f) in pinned order, dyadic first
    for p in S_FIN:
        types = splitting[p]
        if sum(e * f for e, f in types) != DEG:
            fail(f"splitting at {p}: sum e*f != {DEG}")
        primes += [(p, e, f) for e, f in types]
    if len(primes) != 27:
        fail(f"|S_K| = {len(primes)} != 27")
    if primes[0] != (2, 23, 1):
        fail("dyadic prime is not the unique totally ramified (23,1)")
    odd = primes[1:]
    if len(odd) != 26 or any(p == 2 for p, _, _ in odd):
        fail("odd S-prime count != 26")
    if 1 + data["fuCount"] + len(primes) != data["ambientDim"]:
        fail("ambient accounting 1 + fu + |S_K| != ambientDim")

    # --- ambient generator shapes --------------------------------------
    gens = data.get("ambientGeneratorCoeffs")
    if not isinstance(gens, list) or len(gens) != 39:
        fail("ambientGeneratorCoeffs length != 39")
    for j, g in enumerate(gens):
        if len(g) != DEG or any(len(c) != 2 for c in g):
            fail(f"generator {j}: coeff shape != {DEG} fraction pairs")
    if gens[0][0] != ["-1", "1"] or any(c != ["0", "1"] for c in gens[0][1:]):
        fail("a0 != -1")
    a12 = gens[12]
    if a12[12] != ["1", "2"] or any(
            c != ["0", "1"] for i, c in enumerate(a12) if i != 12):
        fail("a12 != z^12/2")

    # --- parity matrix V: 27 x 39 over F2 ------------------------------
    parity = [[0] * 39 for _ in range(27)]
    parity[0][12] = 1                       # a12 at the dyadic prime
    for k in range(26):
        parity[1 + k][13 + k] = 1           # principal gen at its prime
    rank = f2_rank(parity)
    if rank != 27:
        fail(f"parity rank {rank} != 27")
    for j in range(12):                     # unit columns in kernel
        if any(parity[i][j] for i in range(27)):
            fail(f"unit column {j} not in parity kernel")
    if 39 - rank != 12:
        fail("parity kernel dim != 12 (unit span)")

    # --- exact norms vs pinned (p, f) and export normRows --------------
    norm_rows = data.get("normRows")
    if (not isinstance(norm_rows, list) or len(norm_rows) != 7
            or any(len(r) != 39 for r in norm_rows)):
        fail("normRows shape != 7x39")
    if data.get("rowLabels", [])[:7] != (
            ["norm_sign"] + [f"norm_{p}" for p in S_FIN]):
        fail("norm row labels mismatch")
    for j in range(39):
        norm = exact_norm(gens[j])
        if j < 12:
            want_abs, want_p, want_f = 1, None, 0
        elif j == 12:
            want_abs, want_p, want_f = 2, 2, 1
        else:
            want_p, _e, want_f = odd[j - 13]
            want_abs = want_p ** want_f
        if norm.denominator != 1 or abs(norm) != want_abs:
            fail(f"col {j}: |N| = {abs(norm)} != {want_abs} "
                 f"(pinned p={want_p} f={want_f})")
        if norm_rows[0][j] != (1 if norm < 0 else 0):
            fail(f"col {j}: norm_sign row disagrees with exact norm")
        for i, p in enumerate(S_FIN):
            want_bit = (want_f % 2) if p == want_p else 0
            if norm_rows[1 + i][j] != want_bit:
                fail(f"col {j}: norm_{p} parity {norm_rows[1 + i][j]} "
                     f"!= {want_bit} from exact norm")
    return {"SK": 27, "parity_rank": rank, "parity_ker": 39 - rank,
            "norms_exact": 39}


def mutations(data: dict) -> list[tuple[str, dict, dict]]:
    out = []

    def add(name, mutate_data=None, mutate_split=None):
        d, s = copy.deepcopy(data), copy.deepcopy(SPLITTING)
        if mutate_data:
            mutate_data(d)
        if mutate_split:
            mutate_split(s)
        out.append((name, d, s))

    add("flip_norm_bit", lambda d: d["normRows"][2].__setitem__(
        13, d["normRows"][2][13] ^ 1))
    add("flip_sign_bit", lambda d: d["normRows"][0].__setitem__(
        0, d["normRows"][0][0] ^ 1))
    add("ambient_dim", lambda d: d.__setitem__("ambientDim", 38))
    add("fu_count", lambda d: d.__setitem__("fuCount", 10))
    add("clgp_order", lambda d: d.__setitem__("clgpOrder", 2))
    add("slack_B", lambda d: d.__setitem__("slack", 3))
    add("a12_coeff", lambda d: d["ambientGeneratorCoeffs"][12]
        .__setitem__(12, ["1", "4"]))
    add("swap_principal_cols", lambda d: d["ambientGeneratorCoeffs"]
        .__setitem__(slice(13, 19), [d["ambientGeneratorCoeffs"][18]]
                     + d["ambientGeneratorCoeffs"][14:18]
                     + [d["ambientGeneratorCoeffs"][13]]))
    add("descent_prime", lambda d: d["descentPrimes"].__setitem__(1, 5))
    add("splitting_f", mutate_split=lambda s: s[3].__setitem__(0, (2, 2)))
    add("splitting_drop", mutate_split=lambda s: s[131].pop())
    return out


def main(argv: list[str]) -> int:
    path = Path(argv[1]) if len(argv) > 1 else EXPORT
    data = json.loads(path.read_text())
    stats = validate(data, SPLITTING)
    print(f"t12 export {path.name}: ambient=39 = 1+11+27, "
          f"|S_K|=27 (1 dyadic (23,1) + 26 odd), B12=2")
    print("parity V 27x39: unit cols 0..11 in ker, a12=e_P2, "
          "a13..a38 odd unit vectors; exact norms |N|=1 / 2 / p^f "
          "match normRows sign+parity all 39 cols")
    rejected = 0
    muts = mutations(data)
    for name, d, s in muts:
        try:
            validate(d, s)
        except ValueError as exc:
            rejected += 1
            print(f"mutation {name}: rejected ({exc})")
        else:
            print(f"mutation {name}: ACCEPTED -- script failure")
    if rejected != len(muts):
        print("RESULT delta_t12_sideal_parity pass=0 "
              f"mutations_rejected={rejected}/{len(muts)} delta_paid=0")
        return 1
    print("ceiling: identification only, delta_paid=0, "
          "delta_class<=2 still open, GRH-conditional (certifyMode=0), "
          "sigma untouched")
    print(f"RESULT delta_t12_sideal_parity pass=1 t=12 deg=23 B12=2 "
          f"SK={stats['SK']} ambient=39 parity_rank={stats['parity_rank']} "
          f"parity_ker={stats['parity_ker']} "
          f"norms_exact={stats['norms_exact']} "
          f"mutations_rejected={rejected}/{len(muts)} "
          f"delta_paid=0 grh=conditional")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
