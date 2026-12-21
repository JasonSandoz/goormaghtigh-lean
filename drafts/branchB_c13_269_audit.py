#!/usr/bin/env python3
"""C13 omitted prime 269 audit, exact light arithmetic only.

Reproduces drafts/prime269_audit.md sections 1-3 from the export:
index/disc factorisation, beta0=14-theta witness (f(14) Taylor
valuations, residual discriminant), kernel supports, alpha0 residue.
Completeness half (PT-269 / enlarged-S) is NOT discharged here;
[269] and GRH labels stay. RESULT required; missing = failure.
"""
import hashlib, json, sys
from fractions import Fraction
from math import comb
from pathlib import Path

P = 269
EXPORT = Path(__file__).with_name("c13_selmer_export.json")

def vp_unit(n, p=P):
    v = 0
    while n % p == 0:
        n //= p; v += 1
    return v, n % p

def legendre(a, p=P):
    return 1 if pow(a % p, (p - 1) // 2, p) == 1 else -1

def main():
    raw = EXPORT.read_bytes()
    j = json.loads(raw[raw.index(b"{"):])
    assert j["t"] == 13 and j["branch"] == "B" and j["kerDim"] == 2
    assert j["omittedModelBadPrimes"] == [269] and j["isoUsed"] == 0
    assert j["descentPrimes"] == [2, 3, 538073, 1167482317, 3456875449, 140841385373621]
    # index/disc: 269 index prime, unramified, model-bad
    assert j["index"] == 2**12 * 269
    discK = 2**24 * 538073 * 1167482317 * 3456875449 * 140841385373621
    assert abs(int(j["fieldDisc"])) == discK and discK % 269 != 0
    # f(y)=1+4y+...+4y^25, Taylor at 14
    c = [1] + [4] * 25
    tay = [vp_unit(sum(c[i] * comb(i, k) * 14**(i - k) for i in range(k, 26)))
           for k in range(3)]
    assert tay == [(2, 233), (1, 136), (0, 199)], tay
    assert legendre(233) == 1          # f(14) square in Q_269, beta0 in Im
    res_disc = (136**2 - 4 * 199 * 233) % P
    assert res_disc == 77 and legendre(77) == -1  # twin prime f=2,e=1
    # kernel basis supports + F2 kernel check
    kbT = j["kernelCert"]["kernelBasis"]; M = j["kernelCert"]["localMatrix"]
    kb = [[kbT[i][k] for i in range(len(kbT))] for k in range(len(kbT[0]))]
    supports = [sorted(i for i, b in enumerate(row) if b) for row in kb]
    assert supports == [[0, 2], [6, 10, 11]], supports
    assert j["d0Coords"] == [1, 1]
    for row in kb:
        assert all(sum(a * b for a, b in zip(m, row)) % 2 == 0 for m in M)
    # alpha0 = -a2, a2 in Z[z], residue at z=1/14 mod 269
    a2 = [Fraction(int(n), int(d)) for n, d in j["ambientGeneratorCoeffs"][2]]
    assert all(x.denominator == 1 for x in a2)
    inv14 = pow(14, -1, P)
    residue = (-sum(int(x) * inv14**i for i, x in enumerate(a2))) % P
    assert residue == 177, residue     # norm 177^2 square => pairing 1
    # mutations must fail
    assert legendre(77) != 1 and residue != 0 and supports[0] != [0, 3]
    print(f"export_sha256={hashlib.sha256(raw).hexdigest()}")
    print("RESULT branchB_c13_269_audit pass=1 index=2^12*269 discK_269=0 "
          "f14_vals=2,1,0 units=233,136,199 leg233=1 res_disc=77 leg77=-1 "
          "supports=0,2|6,10,11 alpha0_residue=177 pairing_alpha0=1 "
          "pairing_alpha1=1_via_d0 completeness=PT269_or_enlargedS_owed "
          "labels=[269]+GRH+B2a cond2_unaffected_modulo_fields")
    return 0

if __name__ == "__main__":
    sys.exit(main())
