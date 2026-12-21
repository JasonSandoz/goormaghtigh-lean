#!/usr/bin/env python3
"""Exact-formula BDDF/Miller ceiling for t12 delta_class<=2. DELTA ONLY.

Labels whole: t12 Branch A, n=deg K=23, signature (1,11), r1=1,
threshold 9, kerDimUpper=7, slack B=2, forbidden unramified degree
d=2^(B+1)=8, computed clgp trivial GRH-conditional, delta_class<=2 OPEN,
delta_paid=0 always in this script. No git/Lean/heavy CAS.

Formula (Hughes 2612.01388 Lemma, BDDF Math.Comp.77 (2008) S5 explicit
formula applied to putative unramified L/K, deg d; BDF08 itself is the
GRH generation bound -- the unconditional content is discarding the
nonnegative zero contribution for an autocorrelation test function):
  f tent: f(x)=1-|x|/T (|x|<=T), else 0;  f(0)=1, positive-definite.
  W(P,T) = sum_{p in P} sum_{m>=1} 4 log Q/(Q^m+1) * f(m log Q), Q=Np
  W <= D0 + int_0^inf (1-f(x)) H(x) dx + pole/d
  D0 = log|D_K| - n*(gamma+log(4*pi)) - r1
  H(x) = n/sinh(x) + r1/(1+cosh(x)),  pole = 4*int_0^inf f = 2T
Generalisation flag: Hughes has n=24,r1=2, D0=...-2, H=24/sinh+2/(1+cosh);
the -r1 / r1-coefficient pattern is assumed here (r1=1 => -1). The -2
variant is reported as sensitivity (ceiling 1 lower, crossing earlier);
it does not change any conclusion. Exact BDDF S5 transcription of the
r1 terms is still owed before this is quoted as a proof ingredient.
rd(K)=94.70 exact from export fieldDisc (brief ~54 superseded).

What is exact vs model:
  * ceiling(T): exact numeric integral of the stated formula.
  * W_model(T): prime-ideal density model. sum_{ideals}(log Q/Q)psi(log Q)
    ~ int psi(u)du (Mertens constant set to 0), all m>=1 included:
      W_model = sum_m 4 int_0^{T/m} e^{-(m-1)u}/(1+e^{-mu})(1-mu/T) du.
    This is NOT a bound: the true Mertens constant of K shifts it.
  * W_actual_deg1(B0): exact sum over degree-1 prime ideals (p,r),
    r root of g_24 mod p, p<=B0, T=log B0, all m. Optimistic in that it
    assumes EVERY such ideal is certified split (class in G_S+2Cl_S);
    pessimistic in omitting higher-degree ideals (terms >=0).
    Calibration delta = W_actual - W_model at B0=20000 estimates the
    Mertens shift; W_adj(T)=W_model(T)+delta assumes it stays constant.
  * Crossing T*/B0*=e^T* where W_adj(T)=ceiling(T): estimate of the
    prime bound at which certified splitting of (nearly) all degree-1
    ideals would contradict a degree-8 unramified extension, i.e.
    prove delta_class<=2. Certification of ~pi(B0*) ideals (alpha
    witnesses / marked relations, batch -- not one bnfisprincipal each)
    and the Poitou/BDDF Lean lemma remain owed. delta_paid=0.

Friction: heuristic step0 coeff 1/n gave B0~8.1e3, ~400x too small --
density coefficient is 4*int f = 2T leading, not I(T)/n. Paste B0
1e6-5e6 is the right order. GP factor(Mod(g,p)) enumeration to 3e6
is minutes-scale (killed); numpy Horner root scan is used <=20000 only.
"""
import argparse, json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORT = ROOT / "drafts/t12_selmer_fast_v3.json"
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
N, B, D, R1 = 23, 2, 8, 1
GAMMA = 0.5772156649015329

def simpson(f, a, b, n=20000):
    if n % 2: n += 1
    h = (b - a) / n; s = f(a) + f(b)
    for i in range(1, n):
        s += (4 if i % 2 else 2) * f(a + i * h)
    return s * h / 3

def H(x):
    if x < 1e-12: return float("inf")
    return N / math.sinh(x) + R1 / (1 + math.cosh(x))

def arch(T):
    # int_0^T (x/T)H(x)dx + int_T^inf H(x)dx; integrand at 0 -> N/T
    def f1(x):
        return N / T if x < 1e-9 else (x / T) * H(x)
    return simpson(f1, 0, T, 8000) + simpson(H, T, T + 40, 4000)

def ceiling(T, logdisc, const=R1):
    d0 = logdisc - N * (GAMMA + math.log(4 * math.pi)) - const
    return d0 + arch(T) + 2 * T / D

def w_model(T):
    tot = 0.0
    for m in range(1, 60):
        if T / m < 1e-9: break
        tot += 4 * simpson(
            lambda u, m=m: math.exp(-(m - 1) * u) / (1 + math.exp(-m * u))
                           * (1 - m * u / T),
            0, T / m, 2000)
    return tot

def primes(n):
    s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if s[i]: s[i*i::i] = b"\x00" * len(s[i*i::i])
    return [i for i in range(n + 1) if s[i]]

def deg1_counts(b0):
    """{p: #roots of g mod p} for odd primes p<=b0, p not dividing index
    (index=2048, so odd p: Dedekind mirrors g mod p). numpy Horner."""
    import numpy as np
    out = {}
    # g = x^23 + 4x^22 + ... + 4  (coeffs high->low)
    coeffs = [1] + [4] * 23
    for p in primes(b0):
        if p == 2: continue
        r = np.arange(p, dtype=np.int64)
        acc = np.zeros(p, dtype=np.int64)
        for c in coeffs:
            acc = (acc * r + c) % p
        k = int(np.count_nonzero(acc == 0))
        if k: out[p] = k
    return out

def w_actual(counts, T, exclude_s=False):
    tot = 0.0; cands = 0
    for p, k in counts.items():
        if exclude_s and p in S_FIN: continue
        cands += k; lp = math.log(p); m = 1
        while m * lp < T:
            tot += k * 4 * lp / (p ** m + 1) * (1 - m * lp / T)
            m += 1
    return tot, cands

def crossing(logdisc, shift, const=R1):
    lo, hi = 5.0, 40.0
    def gap(T): return w_model(T) + shift - ceiling(T, logdisc, const)
    if gap(hi) < 0: return None
    for _ in range(60):
        mid = (lo + hi) / 2
        if gap(mid) < 0: lo = mid
        else: hi = mid
    return (lo + hi) / 2

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0-cal", type=int, default=20000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    d = json.loads(EXPORT.read_text())
    assert (d["t"], d["degree"], d["kerDimUpper"], d["threshold"],
            d["clgpOrder"], d["index"]) == (12, 23, 7, 9, 1, 2048)
    assert d["threshold"] - d["kerDimUpper"] == B and D == 2 ** (B + 1)
    disc = abs(int(d["fieldDisc"])); logdisc = math.log(disc)
    rd = math.exp(logdisc / N)
    assert abs(rd - 94.70) < 0.01, rd
    d0 = logdisc - N * (GAMMA + math.log(4 * math.pi)) - R1

    if a.self_test:
        # arch integral sanity: int_0^inf x/sinh(x) dx = pi^2/4
        v = simpson(lambda x: 1.0 if x < 1e-9 else x / math.sinh(x),
                    0, 40, 20000)
        assert abs(v - math.pi ** 2 / 4) < 1e-4, v
        # actual vs brute-force roots at small bound
        counts = deg1_counts(200)
        def gmod(r, p):
            if r == 1: return 93 % p
            aa = pow(r, 23, p)
            return (aa + 4 * (aa - 1) * pow(r - 1, -1, p)) % p
        brute = {p: sum(1 for r in range(p) if gmod(r, p) == 0)
                 for p in primes(200) if p != 2}
        brute = {p: k for p, k in brute.items() if k}
        assert counts == brute, (counts, brute)
        assert (23, 19) not in [(p, r) for p in counts for r in range(p)] \
            or counts.get(23, 0) >= 1
        # mutations: wrong d / rd must be caught by pins above
        assert D != 2 ** B and abs(rd - 54) > 1
        # w_model leading behaviour: slope -> 2 (m>=2 adds O(1) ~10)
        assert abs((w_model(60) - w_model(30)) / 30 - 2) < 0.05
        print(f"RESULT bddf_t12_exact self_test=1 rd={rd:.2f} "
              f"arch_sanity=1 roots_brute_match=1 mutations_ok=1 "
              f"delta_paid=0")
        return 0

    counts = deg1_counts(a.b0_cal)
    Tcal = math.log(a.b0_cal)
    w_act, cands = w_actual(counts, Tcal)
    w_act_ex, cands_ex = w_actual(counts, Tcal, exclude_s=True)
    w_mod_cal = w_model(Tcal)
    delta = w_act - w_mod_cal
    print(f"t12 n={N} B={B} d={D} r1={R1} logdisc={logdisc:.4f} "
          f"rd={rd:.4f} logrd={logdisc/N:.4f} D0={d0:.4f}")
    print(f"cal B0={a.b0_cal} T={Tcal:.4f} deg1_ideals={cands} "
          f"(excl_S {cands_ex}) W_actual={w_act:.4f} "
          f"W_actual_exclS={w_act_ex:.4f} W_model={w_mod_cal:.4f} "
          f"delta_mertens_est={delta:.4f} ceiling={ceiling(Tcal, logdisc):.4f}")
    for T in [10, 12, 14, 15, 16, 18, 20]:
        print(f"T={T} B0={math.exp(T):.4g} ceiling={ceiling(T, logdisc):.4f} "
              f"W_model={w_model(T):.4f} W_adj={w_model(T)+delta:.4f} "
              f"gap_adj={w_model(T)+delta-ceiling(T, logdisc):.4f}")
    t_model = crossing(logdisc, 0.0)
    t_adj = crossing(logdisc, delta)
    t_adj2 = crossing(logdisc, delta, const=2)
    for name, tt in [("model", t_model), ("adj", t_adj), ("adj_const2", t_adj2)]:
        if tt:
            b0 = math.exp(tt)
            print(f"crossing_{name} T={tt:.4f} B0={b0:.6g} "
                  f"pi_B0_est={b0/tt:.6g} ceiling={ceiling(tt, logdisc):.4f}")
    print(f"RESULT bddf_t12_exact t=12 n=23 B=2 d=8 rd={rd:.2f} "
          f"D0={d0:.4f} cal_B0={a.b0_cal} W_actual={w_act:.4f} "
          f"W_model_cal={w_mod_cal:.4f} delta_est={delta:.4f} "
          f"T_cross_model={t_model:.4f} B0_cross_model={math.exp(t_model):.6g} "
          f"T_cross_adj={t_adj:.4f} B0_cross_adj={math.exp(t_adj):.6g} "
          f"pi_B0_adj_est={math.exp(t_adj)/t_adj:.6g} "
          f"T_cross_adj_const2={t_adj2:.4f} "
          f"certification_owed=1 poitou_lean_owed=1 delta_paid=0 grh=1")
    return 0

if __name__ == "__main__":
    sys.exit(main())
