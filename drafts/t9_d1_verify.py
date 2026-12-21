#!/usr/bin/env python3
"""Exact verifier for t9 D1 candidate u=y^2-y+1, v=2y-1.

Labels whole: t9 GRH-conditional, kerDim s=4/threshold 6/slack 2,
cond1=0, kerSigmaDim=1, isoUsed=0, clgp order 2 (GRH).
Repair iff coords(D1) in {T1=(1,0,1,1), T2=(0,0,1,0)}; off-target
= finite-index exit, never cond1 repair. Verified D1 alone closes
nothing (delta_class<=2 + theory fields owed); no LTS upload.

Default run is LIGHT and exact, no GP/heavy: Mumford identity
v^2 = 4*f9+1 (mod u), f9=y+...+y^17, over Q by Fraction polynomial
division, with quotient certificate. Indeed f9 = -1 (mod u)
(y^3=-1, y^6=1 mod u) so 4*f9+1 = -3 = v^2 (mod u); the code
recomputes this, it does not trust the comment.
Mutations must fail: v+1, u=y^2-y+2, u=y^2+y+1. Sign flip -v must
pass (same u, same delta=(-1)^2 u(1/z), same coords).

--coords (parent heavy/GP slot only, NOT run by default): delegates
to drafts/t9_exact_verifier.verify_candidate([1,-1,1],[-1,2]),
which solves ambient/coords against pinned export sha256
7158fdee...21944 and re-verifies square certificate exactly.
Acceptance: RESULT line below with status=ok and label T1/T2 for
repair; missing RESULT = failure at any EXIT.
"""
import hashlib, sys
from fractions import Fraction

U = [Fraction(1), Fraction(-1), Fraction(1)]   # y^2-y+1, low->high
V = [Fraction(-1), Fraction(2)]                # 2y-1
H9 = [Fraction(1)] + [Fraction(4)] * 17        # 4*f9+1, deg 17
T1, T2 = (1, 0, 1, 1), (0, 0, 1, 0)


def ptrim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def pmul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        for j, cb in enumerate(b):
            out[i + j] += ca * cb
    return ptrim(out)


def psub(a, b):
    n = max(len(a), len(b))
    return ptrim([(a[i] if i < len(a) else Fraction(0)) -
                  (b[i] if i < len(b) else Fraction(0)) for i in range(n)])


def pdivmod(a, b):
    a, b = ptrim(a), ptrim(b)
    if b == [Fraction(0)]:
        raise ZeroDivisionError("div by zero poly")
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = list(a)
    while len(r) >= len(b) and r != [Fraction(0)]:
        k = len(r) - len(b)
        c = r[-1] / b[-1]
        q[k] = c
        r = psub(r, [Fraction(0)] * k + [c * x for x in b])
        if len(r) < len(b):
            break
    return ptrim(q), ptrim(r)


def identity(u, v):
    """Return (ok, quotient, remainder) for u | v^2-(4*f9+1)."""
    q, r = pdivmod(psub(pmul(v, v), H9), u)
    return r == [Fraction(0)], q, r


def main(argv):
    ok, q, r = identity(U, V)
    # independent reduction check: f9 mod u, v^2 mod u
    _, f9r = pdivmod([Fraction(0)] + [Fraction(1)] * 17, U)
    _, v2r = pdivmod(pmul(V, V), U)
    muts = {
        "v_plus_1": identity(U, [Fraction(0), Fraction(2)])[0],
        "u_const_2": identity([Fraction(2), Fraction(-1), Fraction(1)], V)[0],
        "u_plus_y": identity([Fraction(1), Fraction(1), Fraction(1)], V)[0],
        "neg_v": identity(U, [Fraction(1), Fraction(-2)])[0],
    }
    mut_ok = (not muts["v_plus_1"] and not muts["u_const_2"]
              and not muts["u_plus_y"] and muts["neg_v"])
    qhash = hashlib.sha256(
        ",".join(str(c) for c in q).encode()).hexdigest()[:16]
    light_ok = ok and f9r == [Fraction(-1)] and v2r == [Fraction(-3)] and mut_ok
    print(f"RESULT t9_d1_verify identity={int(ok)} f9_mod_u={f9r} "
          f"v2_mod_u={v2r} quotient_deg={len(q)-1} quotient_sha={qhash} "
          f"mutations_ok={int(mut_ok)} coords_run=0 "
          f"labels=GRH-conditional,s=4,cond1=0,slack=2")
    if not light_ok:
        return 1
    if "--coords" in argv:
        sys.path.insert(0, "drafts")
        from t9_exact_verifier import verify_candidate
        res = verify_candidate([1, -1, 1], v_coeffs=[-1, 2])
        coords = res.get("coords")
        label = res.get("label", "NONE")
        repair = int(coords in (T1, T2))
        print(f"RESULT t9_d1_verify coords_status={res['status']} "
              f"coords={coords} label={label} repair={repair} "
              f"ambient_support={[i for i,b in enumerate(res.get('ambient',[])) if b]}")
        return 0 if res["status"] == "ok" else 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

# Friction: candidate arrived as bare (u,v) with no coords; identity
# alone must never be quoted as D1 repair -- coords stage is explicit
# --coords GP slot, default RESULT carries coords_run=0. Rule: bare
# Mumford pair acceptance = identity RESULT + coords RESULT, both.
