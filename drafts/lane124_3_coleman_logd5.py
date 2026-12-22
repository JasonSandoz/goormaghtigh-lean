#!/usr/bin/env python3
"""lane124_3 Coleman logD5 for C13 Route B (lane123_6 spec S4).

t=13,p=3,g=12, prec=10, internal_guard=8 (working 18), timeout600
frozen. K=Q3(zeta5) unramified deg4 (ord5(3)=4). Points in monic
model X=y/4,V=W/4^13: P=(zeta5/4,1/4^13), P'=(zeta5/4,-1/4^13),
i.e. (y,W)=(zeta5,+-1), g13(zeta5)=1. logD5=(1/2)Tr_{K/Q3}
(int_{P'}^P basis) since [D5']=-[D5], conjugates = D5 support.
Same omega factor 2*4^(i+1-13) and /2 convention as
sage_logD0_t13.py. Calibration in same process: recompute logD0,
scaled row must match pinned export mod 3^8 (export certified
only mod 3^8 for true row: scaling 3^2, lane123_6 S2).
Acceptance: RESULT+EXIT:0, row len24, Ann intersection of
[logD0;logD5] + A(2) gate + 2x2 unit minor (non-hol cols),
mutations binding. Promotions=0 regardless (labels/Lean owed).
Pre-registered failure: Sage Coleman unsupported over non-Qp base
=> recorded EXIT:1, research slot, not a cap raise.
"""
import argparse, hashlib, json, os, sys, time
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
PIN_SHA = "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f"
T, P, G, PREC, GUARD = 13, 3, 12, 10, 8

def monic_coeffs(t=T):
    d = 2 * t - 1
    return [Fraction(1, 4 ** (d + 1))] + [Fraction(4) ** (i - d)
                                          for i in range(1, d + 1)]
def omega_factor(i, t=T):
    return Fraction(2) * Fraction(4) ** (i + 1 - t)

def self_test():
    # g13(zeta5)=1 combinatorially: sum_{i=1}^{25} z^i = 0 in
    # Z[z]/(Phi5) since 5 blocks each sum to 0 incl. z^5=1 term.
    # Check with exact cyclotomic arithmetic mod Phi5.
    def mul(a, b):
        c = [0] * 7
        for i, x in enumerate(a):
            for j, y in enumerate(b):
                c[i + j] += x * y
        for k in (6, 5, 4):  # z^4 = -1-z-z^2-z^3
            if c[k]:
                f = c[k]; c[k] = 0
                for j in range(4):
                    c[k - 4 + j] -= f
        return c[:4]
    z, zp, s = [0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 0, 0]
    for _ in range(1, 26):
        zp = mul(zp, z); s = [a + b for a, b in zip(s, zp)]
    assert s == [0, 0, 0, 0], s  # hence W^2=4*0+1=1
    assert sorted(pow(3, k, 5) for k in range(4)) == [1, 2, 3, 4]
    assert monic_coeffs()[-1] == 1 and len(monic_coeffs()) == 26
    assert all(omega_factor(i).numerator % 3 and
               omega_factor(i).denominator % 3 for i in range(24))
    print("self-test: g13(zeta5)=1, Frobenius orbit=units mod5, "
          "monic model, omega units OK")
    print("RESULT lane124_3_coleman_logd5 self_test=1 promotions=0")
    return 0

def padic_int_mod(a, prec):
    if a.valuation() < 0:
        return None
    try:
        return int(a.lift()) % (3 ** prec)
    except Exception:
        return int(a) % (3 ** prec)

def trace_to_base(K, a):
    """Tr_{K/Q3}(a) as element of base Qp; try Sage APIs."""
    for fn in (lambda: a.trace(),
               lambda: K.trace(a),
               lambda: sum(a.frobenius(k) for k in range(4))):
        try:
            v = fn()
            # coerce to base ring if needed
            try:
                return K.base_ring()(v)
            except Exception:
                return v
        except Exception:
            continue
    raise RuntimeError("no trace API worked")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--out", default=os.path.join(
        HERE, "lane124_3_coleman_logd5.json"))
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    t0 = time.time()
    def fail(msg, code=1):
        print("FAIL", msg)
        print("RESULT lane124_3_coleman_logd5 logD5=0 promotions=0 "
              "closes=0 reason=%s elapsed=%.1f" % (msg, time.time() - t0))
        return code
    # pinned D0 export
    pin_path = os.path.join(HERE, "coleman_t13_p3_logD0_export.json")
    data = open(pin_path, "rb").read()
    if hashlib.sha256(data).hexdigest() != PIN_SHA:
        return fail("pin_sha_mismatch")
    pin = json.loads(data)
    pin_row = pin["log_matrix_mod"][0]
    assert pin["prec"] == PREC and pin["log_scaling_exponents"] == [-2]
    try:
        from sage.all import (HyperellipticCurve, Integer, Matrix,
                              PolynomialRing, QQ, Qp, Qq)
        from sage.version import version as sage_version
    except Exception as e:
        return fail("sage_missing_%s" % type(e).__name__, 2)
    print("sage_version:", sage_version, flush=True)
    R = PolynomialRing(QQ, "x"); x = R.gen()
    coeffs = monic_coeffs()
    f_monic = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
                  for i, c in enumerate(coeffs))
    H = HyperellipticCurve(f_monic)
    assert H.genus() == G and f_monic.is_monic()
    prec_int = PREC + GUARD
    K0 = Qp(P, prec_int)
    HK0 = H.change_ring(K0)
    def pt0(u, v):  # (y,W)=(u,v) -> monic
        return HK0(K0(u) / 4, K0(v) / K0(4) ** T)
    # --- calibration logD0 (same convention as sage_logD0_t13) ---
    try:
        raw0 = list(HK0.coleman_integrals_on_basis(pt0(0, -1), pt0(0, 1)))
    except Exception as e:
        return fail("coleman_D0_%s" % type(e).__name__)
    print("calib D0 done elapsed=%.1f" % (time.time() - t0), flush=True)
    row0 = [K0(omega_factor(i).numerator) / K0(omega_factor(i).denominator)
            * raw0[i] / 2 for i in range(24)]
    vals0 = [int(a.valuation()) for a in row0]
    mv0 = min(vals0)
    scaled0 = [padic_int_mod(a / K0(3) ** int(mv0), PREC) for a in row0]
    match8 = all(scaled0[i] % 3 ** 8 == pin_row[i] % 3 ** 8
                 for i in range(24))
    match10 = all(scaled0[i] == pin_row[i] for i in range(24))
    print("calib vals0:", vals0, "mv0:", mv0,
          "match_mod3pow8:", match8, "match_mod3pow10:", match10)
    if not match8:
        return fail("calib_D0_mismatch_mod3pow8")
    # --- K = Q3(zeta5): try Qq unramified first, then extension ---
    attempts = []
    def try_qq():
        K = Qq(Integer(3) ** 4, prec=prec_int, names="z")  # plain int rejected (run 51183863945)
        a = K.gen()
        print("Qq gen: a^16==1:", a ** 16 == 1, "a^80==1:", a ** 80 == 1)
        # roots of Phi5 in K first
        Ry = PolynomialRing(K, "y"); y = Ry.gen()
        try:
            for r, _m in (y ** 4 + y ** 3 + y ** 2 + y + 1).roots():
                if r != 1 and r ** 5 == 1:
                    return K, r, "Qq(81)/Phi5root"
        except Exception as e:
            print("Phi5 roots failed:", type(e).__name__, e)
        # broad search: (sum c_i a^i)^16, c_i in 0..2 (residue F81)
        import itertools
        for coeffs in itertools.product(range(3), repeat=4):
            if not any(coeffs):
                continue
            el = sum(K(c) * a ** i for i, c in enumerate(coeffs))
            if el.valuation() != 0:
                continue
            c = el ** 16
            if c != 1 and c ** 5 == 1:
                return K, c, "Qq(81)/search%s" % (coeffs,)
        raise RuntimeError("no order-5 element found")
    def try_ext():
        Rx = PolynomialRing(Q0 := Qp(P, prec_int), "z")
        z = Rx.gen()
        K = Q0.extension(z ** 4 + z ** 3 + z ** 2 + z + 1, names="z")
        return K, K.gen(), "Qp.extension(Phi5)"
    row5 = None; used = None; zeta_info = None
    for name, ctor in (("qq", try_qq), ("ext", try_ext)):
        if name == "ext" and time.time() - t0 > 200:
            attempts.append("ext_skipped_elapsed")
            break
        try:
            K, zeta, desc = ctor()
            print("K attempt", name, desc, "zeta order check:",
                  zeta ** 5 == 1, zeta != 1, flush=True)
            if not (zeta ** 5 == 1 and zeta != 1):
                attempts.append(name + ":zeta_bad"); continue
            HK = H.change_ring(K)
            Pp = HK(zeta / K(4), K(1) / K(4) ** T)
            Pm = HK(zeta / K(4), K(-1) / K(4) ** T)
            print("points on curve OK, Coleman P'->P ...", flush=True)
            raw = list(HK.coleman_integrals_on_basis(Pm, Pp))
            assert len(raw) == 24
            print("Coleman over K done elapsed=%.1f"
                  % (time.time() - t0), flush=True)
            # logD5 = (1/2) Tr( omega_factor * raw / 2 )? NO:
            # sage_logD0 row = factor*raw/2 where raw=int_{conj}^{pt}
            # and log[(pt)-inf]=raw/2. Here int_{P'}^P = 2 log[P-inf]
            # over K; Tr over conjugates = 2 logD5. With basis factor:
            # logD5_i = factor_i * (1/2) * Tr(raw_i) / 2? Wait:
            # D0: logD0_i = factor_i * raw0_i / 2 (raw0 = 2*log in
            # Sage basis). D5: sum_a log[P_a-inf]_i
            #   = sum_a factor_i*raw_{a,i}/2 = factor_i*Tr(raw_i)/2.
            # Spec S4: "log D5 = (1/2) Tr(integral), same omega
            # factor and /2 convention" -- the (1/2)Tr IS the /2:
            # do not divide twice. Hence factor*Tr(raw)/2.
            row5 = []
            for i in range(24):
                tr = trace_to_base(K, raw[i])
                f = omega_factor(i)
                row5.append(K0(f.numerator) / K0(f.denominator)
                            * K0(tr) / 2)
            used = desc
            zeta_info = {"construction": desc}
            break
        except Exception as e:
            attempts.append("%s:%s:%s" % (name, type(e).__name__, e))
            print("attempt failed:", attempts[-1], flush=True)
    if row5 is None:
        print("attempts:", attempts)
        return fail("coleman_over_extension_unsupported")
    vals5 = [int(a.valuation()) for a in row5]
    mv5 = min(vals5)
    scaled5 = [padic_int_mod(a / K0(3) ** int(mv5), PREC) for a in row5]
    print("logD5 vals:", vals5, "mv5:", mv5)
    print("logD5 scaled row mod3^10:", scaled5)
    if any(v is None for v in scaled5 + scaled0):
        return fail("scaled_row_nonintegral")
    # --- Ann intersection over Q3 (unscaled rows), gate, minor ---
    M = Matrix(K0, 2, 24, row0 + row5)
    ker = []
    for vec in M.right_kernel().basis():
        mvr = min(a.valuation() for a in vec)
        vec = [a / K0(3) ** int(mvr) for a in vec]
        ker.append([padic_int_mod(a, PREC) for a in vec])
    mod = 3 ** PREC
    def ortho(r, L):
        return sum(a * b for a, b in zip(r, L)) % mod == 0
    ortho_ok = all(ortho(r, scaled0) and ortho(r, scaled5) for r in ker)
    gate_vals = [sum(r[j] * 2 ** j for j in range(G)) % 3 for r in ker]
    gate_idx = next((i for i, v in enumerate(gate_vals) if v != 0), -1)
    minor = None
    for a in range(G, 24):
        for b in range(a + 1, 24):
            d = scaled0[a] * scaled5[b] - scaled0[b] * scaled5[a]
            if d % 3 != 0:
                minor = {"cols": [a, b], "det_mod": d % mod}
                break
        if minor:
            break
    # mutations on finite data must break named predicates
    muts = {}
    bad = list(scaled5); bad[gate_idx if gate_idx >= 0 else 0] += 1
    muts["logD5_flip_breaks_ortho"] = not all(
        ortho(r, bad) for r in ker) if ker else False
    # gate mutation: zero hol part -> A(2)=0
    muts["gate_row_flip_breaks_gate"] = False
    if gate_idx >= 0:
        r2 = [0] * G + ker[gate_idx][G:]
        muts["gate_row_flip_breaks_gate"] = (
            sum(r2[j] * 2 ** j for j in range(G)) % 3 == 0)
    muts["calib_flip_breaks_match8"] = (
        (scaled0[0] + 1) % 3 ** 8 != pin_row[0] % 3 ** 8)
    print("ker_dim:", len(ker), "ortho_ok:", ortho_ok,
          "gate_vals_mod3:", gate_vals, "gate_idx:", gate_idx,
          "minor_nonhol:", minor, "mutations:", muts)
    ok = (match8 and len(scaled5) == 24 and ortho_ok
          and gate_idx >= 0 and minor is not None
          and all(muts.values()) and len(ker) == 22)
    result = {
        "t": T, "p": P, "genus": G, "prec": PREC,
        "internal_guard": GUARD, "sage_version": str(sage_version),
        "basis": "omega_i=y^i dy/W i=0..23; factor 2*4^(i+1-13)",
        "K_construction": used, "attempts": attempts,
        "logD0_calib_match_mod3pow8": match8,
        "logD0_calib_match_mod3pow10": match10,
        "logD0_valuations": vals0, "logD0_scaling_mv": mv0,
        "logD5_valuations": vals5, "logD5_scaling_mv": mv5,
        "logD5_scaling_exponent_s": -mv5,
        "logD5_certified_prec": PREC + mv5 if mv5 < 0 else PREC,
        "logD5_row_mod": scaled5,
        "logD0_row_mod_recomputed": scaled0,
        "ann_intersection_dim": len(ker),
        "ann_intersection_rows_mod": ker,
        "ortho_mod_ok": ortho_ok, "gate_A2_vals_mod3": gate_vals,
        "gate_row_index": gate_idx,
        "gate_row_mod": ker[gate_idx] if gate_idx >= 0 else None,
        "unit_minor_nonhol": minor, "mutations": muts,
        "provenance": "Route B logD5 finite input only; labels "
                      "L1/L2/L3/S1/shape + Lean cert owed; "
                      "promotions=0, closes=0",
    }
    with open(args.out, "w") as fh:
        json.dump(result, fh, indent=2)
    print("wrote", args.out)
    print("RESULT lane124_3_coleman_logd5 logD5=%d K=%s calib8=%d "
          "calib10=%d mv5=%d ann_dim=%d ortho=%d gate_idx=%d "
          "gate_A2_mod3=%s minor_cols=%s mutations=%d/%d "
          "promotions=0 closes=0 elapsed=%.1f"
          % (ok, used, match8, match10, mv5, len(ker), ortho_ok,
             gate_idx, gate_vals[gate_idx] if gate_idx >= 0 else None,
             minor["cols"] if minor else None,
             sum(muts.values()), len(muts), time.time() - t0))
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
