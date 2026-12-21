#!/usr/bin/env python3
"""t9 T1 D1 exact record + enlarged-Gamma gate. H2 Branch A.

Distinct survivor from drafts/t9_survivors.md (GHA 50855564578,
slot.log sha256 6d0ee881...; B2/B3 records identical, ONE distinct
divisor, never two D1s). Coefficients low-to-high, v INTEGER coeffs
(not -7/2,...: the SURVIVOR JSON v list is strings of integers):
  u = [1,-1,-1,1,0,1,-1,-2,1]        deg 8 monic
  v = [-7,2,8,-2,-2,-10,-2,12]       deg 7
  label=T1 coords=[1,0,1,1] ambient support {0,2,4,5,6,8}
  selmer_sha256=7158fdee...21944 saturation=UNKNOWN GRH=1

Default run: exact Fraction checks only (no GP): Mumford identity
v^2 = 4*f9+1 (mod u), u separable, gcd(u,4*f9+1)=1, ambient vector
in ker(localMatrix) and = kernelBasis @ coords T1, from pinned
Selmer export (sha256 asserted). Mutations must fail.

--emit-gate: additionally runs t9_exact_verifier.verify_candidate
(GP delta-coords + exact square cert; light, timeout-guarded by
caller), writes refuse-overwrite artefacts
  drafts/t9_t1_exact_verifier.log   (contains verifier RESULT)
  drafts/t9_t1_record.json          (gate record, bound to log sha)
  drafts/t9_t1_enlarged_config.json (via t9_enlarged_cond2.py)
and runs the enlarged gate. Acceptance = gate RESULT pass=1.
Ceiling whole: cond1 repaired only under enlarged Gamma=<D0,D1>;
cond2 NOT run, saturation UNKNOWN, GRH-conditional, s=4, slack=2,
clgp=2; closes no curve/leaf, nothing uploadable.
Every path prints RESULT last; missing RESULT = failure.
"""
import hashlib
import json
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SELMER = ROOT / "drafts/t9_selmer_fast_v3.json"
SELMER_SHA = ("7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6"
              "cd0512bd43521944")
U = [1, -1, -1, 1, 0, 1, -1, -2, 1]
V = [-7, 2, 8, -2, -2, -10, -2, 12]
COORDS = [1, 0, 1, 1]
AMBIENT = [1, 0, 1, 0, 1, 1, 1, 0, 1, 0] + [0] * 22
H9 = [Fraction(1)] + [Fraction(4)] * 17  # 4*f9+1, f9=sum y^i i=1..17


def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def mul(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] += x * y
    return trim(r)


def divmodp(a, b):
    a, b = trim(a), trim(b)
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and a != [Fraction(0)]:
        k = len(a) - len(b)
        c = a[-1] / b[-1]
        q[k] = c
        for j in range(len(b)):
            a[k + j] -= c * b[j]
        a = trim(a)
    return trim(q), a


def gcdp(a, b):
    a, b = trim(a), trim(b)
    while b != [Fraction(0)]:
        a, b = b, divmodp(a, b)[1]
    return a


def deriv(p):
    return trim([Fraction(i) * p[i] for i in range(1, len(p))] or
                [Fraction(0)])


def mumford(u, v):
    u = [Fraction(c) for c in u]
    v = [Fraction(c) for c in v]
    if u[-1] != 1 or not (1 <= len(u) - 1 <= 8) or len(v) >= len(u):
        return False
    return divmodp(mul(v, v), u)[1] == divmodp(H9, u)[1]


def exact_checks(u=U, v=V, ambient=AMBIENT, coords=COORDS):
    raw = SELMER.read_bytes()
    assert hashlib.sha256(raw).hexdigest() == SELMER_SHA, "selmer_sha"
    d = json.loads(raw)
    uf = [Fraction(c) for c in u]
    checks = {
        "mumford": mumford(u, v),
        "separable": len(gcdp(uf, deriv(uf))) == 1,
        "coprime_h": len(gcdp(uf, H9)) == 1,
        "ambient_ker": all(
            sum(row[j] & ambient[j] for j in range(32)) % 2 == 0
            for row in d["localMatrix"]),
        "coords_T1": all(
            sum(d["kernelBasis"][i][k] & coords[k] for k in range(4)) % 2
            == ambient[i] for i in range(32)),
        "support": [i for i, b in enumerate(ambient) if b]
                   == [0, 2, 4, 5, 6, 8],
        "labels": (d["kerDim"], d["threshold"], d["slack"]) == (4, 6, 2),
    }
    return checks


def emit_gate():
    sys.path.insert(0, str(ROOT / "drafts"))
    from t9_exact_verifier import verify_candidate
    r = verify_candidate(U, v_coeffs=V)
    result = (f"RESULT t9_exact_verifier status={r['status']} "
              f"coords={r.get('coords')} label={r.get('label')}")
    print(result, flush=True)
    if r["status"] != "ok" or r.get("label") != "T1" or \
            list(r["coords"]) != COORDS or r["ambient"] != AMBIENT:
        print("RESULT t9_t1_record gate=0 reason=exact_verifier_mismatch "
              "cond1_repaired=0 GRH=1 saturation=UNKNOWN")
        return 3
    log = ROOT / "drafts/t9_t1_exact_verifier.log"
    rec_p = ROOT / "drafts/t9_t1_record.json"
    cfg_p = ROOT / "drafts/t9_t1_enlarged_config.json"
    for p in (log, rec_p, cfg_p):
        if p.exists():
            print(f"RESULT t9_t1_record gate=0 reason=refuse_overwrite_{p.name}")
            return 2
    log.write_text(result + "\n"
                   "source=drafts/t9_survivors.md run=50855564578 "
                   "distinct_survivors=1\n")
    rec = {
        "selmer_sha256": SELMER_SHA, "coords": COORDS, "label": "T1",
        "mumford": {"u": [str(c) for c in U], "v": [str(c) for c in V]},
        "exact_verifier_result": result,
        "exact_verifier_artefact": "drafts/t9_t1_exact_verifier.log",
        "exact_verifier_artefact_sha256":
            hashlib.sha256(log.read_bytes()).hexdigest(),
        "saturation": "UNKNOWN", "GRH": 1,
    }
    rec_p.write_text(json.dumps(rec, indent=1) + "\n")
    out = subprocess.run(
        [sys.executable, "drafts/t9_enlarged_cond2.py",
         "--d1-record", "drafts/t9_t1_record.json",
         "--out", "drafts/t9_t1_enlarged_config.json"],
        cwd=ROOT, capture_output=True, text=True)
    print(out.stdout, end="")
    if out.returncode != 0 or "RESULT t9_enlarged_cond2 pass=1" not in out.stdout:
        print("RESULT t9_t1_record gate=0 reason=enlarged_gate_refused "
              "cond1_repaired=0 GRH=1 saturation=UNKNOWN")
        return out.returncode or 3
    print("RESULT t9_t1_record gate=1 label=T1 coords=1,0,1,1 "
          "cond1_enlarged=1 cond2=not_run GRH=1 s=4 slack=2 "
          "saturation=UNKNOWN closes=none")
    return 0


def main():
    checks = exact_checks()
    muts = {
        "v_plus1": not mumford(U, [V[0] + 1] + V[1:]),
        "u_const": not mumford([2] + U[1:], V),
        "neg_v_passes": mumford(U, [-c for c in V]),
        "coords_off": not exact_checks(coords=[0, 0, 1, 0])["coords_T1"],
    }
    ok = all(checks.values()) and all(muts.values())
    print("checks " + " ".join(f"{k}={int(v)}" for k, v in checks.items()))
    print("mutations " + " ".join(f"{k}={int(v)}" for k, v in muts.items()))
    if not ok:
        print("RESULT t9_t1_record exact=0 gate=not_run")
        return 1
    if "--emit-gate" in sys.argv:
        return emit_gate()
    print("RESULT t9_t1_record exact=1 label=T1 coords=1,0,1,1 "
          "support=0,2,4,5,6,8 gate=not_run cond1_repaired=0 "
          "GRH=1 s=4 slack=2 saturation=UNKNOWN")
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: parent brief misparsed v as [-7/2,8,...] from the JSON
#   string list; survivors.md verbatim shows integer coeffs. Rule:
#   coeff lists copied from artefact JSON types, never re-punctuated.
# - Trouble: survivors=2 is B2/B3 records of ONE divisor. Rule:
#   dedupe on (u,v,coords,label) before quoting hit counts.
# - Measure: gate RESULT pass=1 + config emitted, or exact=1 only;
#   cond2/halving is the next artefact, 0 new survivor sheets.
