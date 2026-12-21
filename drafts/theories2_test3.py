#!/usr/bin/env python3
"""Theories2 test3: N14 parity/root-number and N05 Nagao-Mestre rank bound.

Source claims: drafts/theories2/t01.md N05 and N14.
Curve (pinned normalisation): C_t: X^2 = f_t(y),
  f_t(y) = 4*R_{2t}(y) - 3 = 1 + 4y + 4y^2 + ... + 4y^(2t-1),
genus g = t-1, J_t = Jac(C_t).  Known point class D0 gives rank >= 1
(banked); t9 has a second witnessed class (rank >= 2, banked 2026-12-21).
kerDim below is the computed fake-Selmer dimension from the v3/export
JSONs (D0 counted, J(Q)[2]=0 banked, torsion not subtracted); ambient
is GRH-conditional except t9 (delta_class=0, bnfcertify=1) and the
certify-backed t7/t8 controls.  kerDimUpper adds iso-completion rows
(ALGEBRAIC-B2a, not true witnesses) where isoUsed > 0.

N05 claim tested: Nagao-Mestre sum
  r_hat(N) = -(1/log N) * sum_{good p<=N} a_p log p / p,
  a_p = p + 1 - #C_t(F_p)  (trace of Frobenius on H^1),
certifies rank(J_t) <= 1 (or at least beats Selmer) at feasible N,
for t = 17, 18, 19.  Kill criterion from t01.md: bound gives only
rank <= g-2 (no gain over Selmer) at feasible N.

N14 claim tested: 2-parity (DDMM) + root number W(J_t) shaves the
Selmer threshold / certifies delta_class in tight cases.
Parity shape, stated correctly: dim Sel^(2) = rank + dim Sha[2]
(J(Q)[2]=0), and Cassels-Tate structure gives
dim Sha[2] = corank Sha[2^infty] (mod 2), so dim Sel^(2) parity =
2-Selmer corank parity, which DDMM equates to W(J_t) sign where its
hypotheses hold.  Computed kerDim = true dim Sel^(2) - delta_class
(up to iso rows), so an independent W would force delta_class parity
only.  Kill criteria from t01.md: parity already consistent with
delta=0 everywhere (no information), or DDMM hypotheses fail at 2.

No git / heavy dispatch.  GP is used only for exact poldisc(f_t)
(function-wrapped, RESULT asserted, stdin is the script pipe, never
inherited).  Ceiling whole: delta_paid=0 closes=0; GRH labels retained.
"""
import json
import math
import os
import subprocess
import sys

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Banked kerDim table, asserted against export JSONs where present.
# t: (kerDim, kerDimUpper, isoUsed, threshold, export file or None)
KER = {
    7:  (1, 1, 0, 4, None),                    # C7, certify-backed, summary
    8:  (3, 3, 0, 5, "t8_selmer_fast_v3.json"),
    9:  (4, 4, 0, 6, "t9_selmer_fast_v3.json"),
    10: (2, 2, 0, 7, "t10_selmer_fast_v3.json"),
    11: (4, 4, 0, 8, "t11_selmer_fast_v3.json"),
    12: (7, 7, 0, 9, "t12_selmer_fast_v3.json"),
    13: (2, 2, 0, 10, "c13_selmer_export.json"),
    14: (6, 6, 0, 11, "t14_selmer_fast_v3.json"),
    15: (5, 5, 0, 12, "t15_selmer_fast_v3.json"),
    16: (3, 5, 2, 13, "t16_selmer_fast_v3.json"),
    17: (5, 7, 2, 14, "t17_selmer_fast_v3.json"),
    18: (11, 11, 0, 15, "t18_selmer_fast_v3.json"),
    19: (6, 7, 1, 16, "c19_selmer_export.json"),
}
RANK_LOWER = {t: 1 for t in KER}
RANK_LOWER[9] = 2  # D0 + witnessed T1 class, banked


def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i:n + 1:i] = b"\x00" * (((n - i * i) // i) + 1)
    return [i for i in range(2, n + 1) if sieve[i]]


def poly_gcd_deg(a, b, p):
    """Degree of gcd over F_p; coeffs low-to-high.  -1 if both zero."""
    def trim(v):
        v = [c % p for c in v]
        while v and v[-1] == 0:
            v.pop()
        return v
    a, b = trim(a), trim(b)
    while b:
        r = a[:]
        inv_lead = pow(b[-1], -1, p)
        while r and len(r) >= len(b):
            coeff = r[-1] * inv_lead % p
            shift = len(r) - len(b)
            for i in range(len(b)):
                r[shift + i] = (r[shift + i] - coeff * b[i]) % p
            r = trim(r)
        a, b = b, r
    return len(a) - 1 if a else -1


def ap_curve(t, p):
    """a_p = p+1-#C_t(F_p) for good odd p; None if bad (f not separable mod p)."""
    if p == 2:
        return None
    f = [1] + [4] * (2 * t - 1)
    fp = [(i * f[i]) % p for i in range(1, len(f))]
    if poly_gcd_deg(f, fp, p) > 0:
        return None
    y = np.arange(p, dtype=np.int64)
    val = np.full(p, 4, dtype=np.int64)
    for _ in range(2 * t - 2):
        val = (val * y + 4) % p
    val = (val * y + 1) % p
    squares = np.zeros(p, dtype=bool)
    squares[(np.arange(p, dtype=np.int64) ** 2) % p] = True
    leg = np.where(val == 0, 0, np.where(squares[val], 1, -1))
    count = int(1 + np.sum(1 + leg))  # + point at infinity (odd degree)
    return p + 1 - count


def ap_curve_naive(t, p):
    """Independent Legendre-symbol count, small p only."""
    n = 1
    for y in range(p):
        fy = (1 + 4 * sum(pow(y, i, p) for i in range(1, 2 * t))) % p
        if fy == 0:
            n += 1
        elif pow(fy, (p - 1) // 2, p) == 1:
            n += 2
    return p + 1 - n


def nagao(t, checkpoints=(2000, 10000)):
    """Nagao estimator at checkpoints; a_p computed once up to max."""
    total = 0.0
    bad = []
    out = {}
    last_prime = {n: primes_upto(n)[-1] for n in checkpoints}
    for p in primes_upto(max(checkpoints)):
        a = ap_curve(t, p)
        if a is None:
            bad.append(p)
        else:
            total += -a * math.log(p) / p
        for n in checkpoints:
            if p == last_prime[n]:
                out[n] = total / math.log(n)
    return out, bad


def nagao_elliptic(rhs_coeffs, conductor, n=2000):
    """Calibration: y^2+y = rhs(x), rhs coeffs low-to-high over Z.
    Count via (2y+1)^2 = 4*rhs(x)+1."""
    total = 0.0
    for p in primes_upto(n):
        if conductor % p == 0 or p == 2:
            continue
        x = np.arange(p, dtype=np.int64)
        val = np.zeros(p, dtype=np.int64)
        for c in reversed(rhs_coeffs):
            val = (val * x + c) % p
        val = (4 * val + 1) % p
        squares = np.zeros(p, dtype=bool)
        squares[(np.arange(p, dtype=np.int64) ** 2) % p] = True
        # solutions y per x: 1 if val==0, 2 if nonzero square, else 0
        cnt = int(1 + np.sum(np.where(val == 0, 1,
                                       np.where(squares[val], 2, 0))))
        total += -(p + 1 - cnt) * math.log(p) / p
    return total / math.log(n)


def gp_discriminants(ts):
    """Exact disc(f_t) via PARI poldisc; function-wrapped, RESULT asserted."""
    gp = None
    for cand in ("gp", os.path.expanduser("~/miniforge3/envs/sage/bin/gp")):
        try:
            r = subprocess.run([cand, "--version"], capture_output=True,
                               text=True, timeout=30)
            if r.returncode == 0:
                gp = cand
                break
        except Exception:
            pass
    assert gp, "gp not found"
    tlist = ",".join(str(t) for t in ts)
    code = (
        "main()={\n"
        f"  ts=[{tlist}];\n"
        "  for(i=1,#ts, t=ts[i];"
        " f=1+4*sum(j=1,2*t-1,x^j);"
        " print(t,\" \",poldisc(f)););\n"
        "  print(\"RESULT gp_disc ok=1\");\n"
        "}\nmain();\nquit;\n"
    )
    r = subprocess.run([gp, "-q"], input=code, capture_output=True,
                       text=True, timeout=120)
    assert r.returncode == 0, r.stderr[-500:]
    assert "RESULT gp_disc ok=1" in r.stdout, r.stdout[-500:]
    disc = {}
    for line in r.stdout.splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[0].isdigit():
            disc[int(parts[0])] = int(parts[1])
    assert sorted(disc) == sorted(ts), disc.keys()
    return disc


def mr_composite_witness(n):
    """True if a Miller-Rabin witness proves n composite (deterministic
    proof of compositeness); False means probable prime only."""
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n != p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return True
    return False


def main():
    # ---- banked kerDim table vs exports ----
    for t, (ker, upper, iso, thr, fname) in sorted(KER.items()):
        if fname:
            with open(os.path.join(REPO, "drafts", fname)) as fh:
                d = json.load(fh)
            assert d["t"] == t and d["kerDim"] == ker, (t, fname)
            assert d["kerDimUpper"] == upper and d["isoUsed"] == iso, (t, fname)
            assert d["threshold"] == thr, (t, fname)
    print("self_test ker_table_matches_exports=1")

    # ---- a_p validation: numpy count vs naive Legendre, bad detection ----
    for t in (17, 18, 19):
        for p in (3, 5, 7, 11, 13):
            a = ap_curve(t, p)
            if a is not None:
                assert a == ap_curve_naive(t, p), (t, p, a)
    assert ap_curve(18, 3) is None      # 3 | disc f_18
    assert ap_curve(19, 433) is None    # 433 | disc f_19
    assert ap_curve(17, 3) is not None
    print("self_test ap_numpy_vs_naive=1 bad_prime_gcd=1")

    # ---- elliptic calibration of the Nagao estimator sign/shape ----
    cal = [
        ("11a_rank0", [-20, -10, -1, 1], 11, 0),
        ("37a_rank1", [0, -1, 0, 1], 37, 1),
        ("389a_rank2", [0, -2, 1, 1], 389, 2),
    ]
    for name, coeffs, cond, rank in cal:
        est = nagao_elliptic(coeffs, cond, 2000)
        print(f"calibration {name} N=2000 nagao_est={est:.4f} rank={rank}")
        assert abs(est - rank) < 0.35, (name, est)

    # ---- N05: Nagao estimates for J_t ----
    print("N05 nagao: t genus kerDim kerUpper rank_lower est2000 est10000 bad<=10000")
    est = {}
    for t in (7, 8, 9, 13, 17, 18, 19):
        out, bad = nagao(t)
        est[t] = out
        ker, upper, iso, thr, _ = KER[t]
        print(f"N05 t={t} g={t-1} ker={ker} upper={upper} "
              f"rank_lower={RANK_LOWER[t]} est2000={out[2000]:.4f} "
              f"est10000={out[10000]:.4f} bad={bad}")
    # Known-rank control: t7 rank = 1 exactly (ker=1, D0, certify-backed).
    err_t7 = abs(est[7][10000] - 1)
    # C13 rank <= ker = 2 (GRH ambient): estimator overshoots the bound.
    overshoot_c13 = est[13][10000] - KER[13][0]
    print(f"N05 control t7_rank1_err10000={err_t7:.4f} "
          f"c13_est_minus_ker={overshoot_c13:.4f}")
    assert err_t7 > 1.0            # estimator error > 1 at N=1e4, genus 6
    assert overshoot_c13 > 0.4     # estimate exceeds Selmer rank bound
    # Target fields: no estimate certifies rank<=1; t18 estimate is ~6.
    assert est[18][10000] > 5.0
    assert est[17][10000] > 2.0 and est[19][10000] > 1.5

    # ---- discriminant scale: why the explicit-formula error is huge ----
    disc = gp_discriminants(list(range(9, 20)))
    primes_1e6 = primes_upto(10 ** 6)
    print("disc: t log10|disc| v2 v3 small_odd_factors cofactor_digits "
          "cofactor_composite_proven")
    cofactor_composite = {}
    for t in range(9, 20):
        d = abs(disc[t])
        v2 = (d & -d).bit_length() - 1
        assert d % (2 ** v2) == 0 and (d // 2 ** v2) % 2 == 1
        v3 = 0
        m = d
        while m % 3 == 0:
            m //= 3
            v3 += 1
        cof = d
        small = []
        for p in primes_1e6:
            if p * p > cof:
                break
            while cof % p == 0:
                cof //= p
                if p > 3:
                    small.append(p)
        comp = mr_composite_witness(cof) if cof > 1 else False
        cofactor_composite[t] = comp
        print(f"disc t={t} log10={math.log10(d):.3f} v2={v2} v3={v3} "
              f"small_odd={small} cofactor_digits={len(str(cof))} "
              f"cofactor_composite_proven={int(comp)}")
        assert v2 == 4 * t - 4, (t, v2)
    # t17/t18/C19: odd disc part has a composite cofactor with no prime
    # factor <= 1e6, so listing bad primes (needed for a naive local
    # root-number product) requires factoring a 43-63 digit composite.
    assert cofactor_composite[17] and cofactor_composite[18] \
        and cofactor_composite[19]
    log_disc = {t: math.log(abs(disc[t])) for t in disc}
    for t in (17, 18, 19):
        scale = log_disc[t] / math.log(log_disc[t])
        print(f"N05 scale t={t} log|disc|={log_disc[t]:.1f} "
              f"log|disc|/loglog|disc|={scale:.1f} genus={t-1} "
              f"kerUpper={KER[t][1]}")
        # Brumer-Murty/Mestre-shape bounds are O(log N_J / log log N_J);
        # even at constant 1 and conductor ~ disc scale this exceeds
        # g-2, i.e. no gain over Selmer (kill criterion).  Conductor
        # itself is not computed here; disc is the bad-reduction scale.
        assert scale > (t - 1) - 2

    # ---- N14: parity table, slack, iso ambiguity, 2-adic cluster ----
    print("N14 parity: t ker kerUpper iso thr slack ker_parity upper_parity "
          "rank_lower predicted_W_if_delta_even")
    slacks = {}
    iso_parity_flip = []
    for t in range(9, 20):
        ker, upper, iso, thr, _ = KER[t]
        slack = thr - upper
        slacks[t] = slack
        if ker % 2 != upper % 2:
            iso_parity_flip.append(t)
        w = -1 if ker % 2 else 1
        print(f"N14 t={t} ker={ker} upper={upper} iso={iso} thr={thr} "
              f"slack={slack} ker_parity={ker % 2} upper_parity={upper % 2} "
              f"rank_lower={RANK_LOWER[t]} W_pred_delta_even={w:+d}")
    assert min(slacks.values()) == 2
    # Slack >= 2 everywhere: delta parity (the only output parity can
    # give) is compatible with delta <= slack for both parities
    # (delta = 0,1,2 all close at slack=2).  Parity cannot prove
    # delta=0, cannot shave the threshold, and a mismatch would only
    # falsify delta even -- bad news, not a closure mechanism.
    for t, slack in slacks.items():
        assert any(d <= slack and d % 2 == 0 for d in range(slack + 1))
        assert any(d <= slack and d % 2 == 1 for d in range(slack + 1))
    # Iso-completion rows flip the input parity itself at C19
    # (isoUsed=1; t16/t17 isoUsed=2 preserves parity): kerDim vs
    # kerDimUpper have opposite parity there, so even the quantity
    # whose parity W would constrain is not pinned at C19.
    assert iso_parity_flip == [19], iso_parity_flip
    print(f"N14 iso_parity_flip_t={iso_parity_flip} slack_min=2")

    # 2-adic cluster: f_t coeffs c0=1 (v2=0), ci=4 (v2=2) for i>=1.
    # Newton polygon lower hull is the single segment (0,0)-(2t-1,2):
    # all 2t-1 roots have v2 = -2/(2t-1), one cluster of odd size
    # 2t-1.  Reduction at 2 is wild/non-semistable; DDMM hypotheses
    # and the local root number at 2 are not elementary here.
    for t in range(9, 20):
        coeffs_v2 = [0] + [2] * (2 * t - 1)
        # check every point lies on/above segment (0,0)-(2t-1,2)
        for i, v in enumerate(coeffs_v2):
            assert v * (2 * t - 1) >= 2 * i, (t, i, v)
    print("N14 newton2 single_segment=1 root_v2=-2/(2t-1) cluster_size=2t-1")

    print(
        "RESULT theories2_test3 "
        f"nagao_est10000_t17={est[17][10000]:.3f} "
        f"t18={est[18][10000]:.3f} c19={est[19][10000]:.3f} "
        f"t7_rank1_err={err_t7:.3f} c13_overshoot={overshoot_c13:.3f} "
        "nagao_certifies_rank_le_1=0 nagao_beats_selmer=0 "
        "parity_slack_min=2 parity_shaves_threshold=0 "
        "iso_parity_flip=19 root_number_computed=0 "
        "disc_cofactor_composite_t17_t18_c19=1 "
        "n05_kill=1 n14_kill=1 delta_paid=0 closes=0 grh=1"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
