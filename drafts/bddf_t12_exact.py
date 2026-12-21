#!/usr/bin/env python3
"""Exact-formula BDDF/Miller ceiling for t12 delta_class<=2. DELTA ONLY.

Labels whole: t12 Branch A, n=deg K=23, signature (1,11), r1=1,
threshold 9, kerDimUpper=7, slack B=2, forbidden unramified degree
d=2^(B+1)=8, computed clgp trivial GRH-conditional, delta_class<=2 OPEN,
delta_paid=0 always. No git/Lean/heavy CAS.

Formula (Hughes 2612.01388 Lemma; BDDF Math.Comp.77 (2008) S5 explicit
formula for zeta_L, L/K putative unramified degree d; BDF08 itself is
the GRH generation bound -- unconditional content = discarding the
nonnegative zero contribution for an autocorrelation test function):
  f tent: f(x)=1-|x|/T (|x|<=T), else 0.  T = support, NOT log B0.
  W(P,T) = sum_{p in P} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q), Q=Np
  W <= D0 + int_0^inf (1-f(x)) H(x) dx + pole/d
  D0 = log|D_K| - n*(gamma+log(4*pi)) - r1
  H(x) = n/sinh(x) + r1/(1+cosh(x)),  pole = 4 int_0^inf f = 2T
Generalisation flag: Hughes n=24,r1=2: D0=...-2, H=24/sinh+2/(1+cosh).
The -r1/r1-coefficient pattern is assumed (r1=1 => -1); -2 variant is
reported as sensitivity. BDDF S5 r1-term transcription still owed
before quoting as proof ingredient. rd(K)=94.70 exact from export
fieldDisc (brief ~54 superseded).

Exact vs model:
  * ceiling(T): exact numeric integral of stated formula.
  * W_actual_deg1(B0,T): exact sum over degree-1 prime ideals (p,r),
    r root of g_24 mod p, p<=B0, all m. Optimistic: assumes EVERY such
    ideal certified split (class in G_S+2Cl_S). Pessimistic: omits
    higher-degree ideals (terms >=0) and S-exclusion is reported.
  * Extrapolation to B0>20000: m=1 by density integral
      4 int_0^L (1-u/T)/(1+e^-u) du,  L=log B0,
    plus constant shift calibrated at B0=20000,T=sqrt(d)*L (Mertens
    constant of K, assumed constant); m>=2 from actual counts at each
    T (tail beyond 20000 is <~1e-3: sum logQ/Q^2 tail ~ e^-L).
    Density model for m>=2 is INVALID (concentrated at small u) and
    is not used. T optimised per L (optimum near sqrt(d)*L: f~1 on
    [0,L] at pole cost 2T/d). Crossing L* where extrapolated W beats
    ceiling estimates B0*=e^L* for a contradiction => delta_class<=2,
    IF ~pi(B0*) degree-1 ideals can be certified split in batch
    (alpha witnesses/marked relations; one bnfisprincipal each is
    not the plan) and Poitou/BDDF Lean lemma is supplied.
    Optimised autocorrelation f (Hughes weights) can only improve
    constants vs tent. delta_paid=0, GRH label whole.

Friction: (1) heuristic step0 coeff 1/n B0~8.1e3 ~4000x too small;
(2) setting T=log B0 (tent vanishing at cutoff) inflates B0 to ~1e11
-- T and log B0 are separate parameters, optimise T; (3) m>=2 density
integral overcounts by ~8 at calibration (small-u concentration);
(4) GP factor(Mod(g,p)) enumeration to 3e6 is minutes-scale (killed),
numpy Horner root scan used only <=20000 (~15s).
"""
import argparse, json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORT = ROOT / "drafts/t12_selmer_fast_v3.json"
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
N, B, D, R1 = 23, 2, 8, 1
GAMMA = 0.5772156649015329

def simpson(f, a, b, n=4000):
    if n % 2: n += 1
    h = (b - a) / n; s = f(a) + f(b)
    for i in range(1, n):
        s += (4 if i % 2 else 2) * f(a + i * h)
    return s * h / 3

def H(x):
    return N / math.sinh(x) + R1 / (1 + math.cosh(x))

def arch(T):
    def f1(x):
        return N / T if x < 1e-9 else (x / T) * H(x)
    return simpson(f1, 0, T, 4000) + simpson(H, T, T + 40, 2000)

def ceiling(T, logdisc, const=R1):
    d0 = logdisc - N * (GAMMA + math.log(4 * math.pi)) - const
    return d0 + arch(T) + 2 * T / D

def primes(n):
    s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if s[i]: s[i*i::i] = b"\x00" * len(s[i*i::i])
    return [i for i in range(n + 1) if s[i]]

def deg1_counts(b0):
    """{p:#roots of g mod p}, odd p<=b0 (index 2048: Dedekind=g mod p)."""
    import numpy as np
    out = {}; coeffs = [1] + [4] * 23
    for p in primes(b0):
        if p == 2: continue
        r = np.arange(p, dtype=np.int64)
        acc = np.zeros(p, dtype=np.int64)
        for c in coeffs:
            acc = (acc * r + c) % p
        k = int(np.count_nonzero(acc == 0))
        if k: out[p] = k
    return out

def w_actual(counts, T, m_min=1, exclude_s=False):
    tot = 0.0; cands = 0
    for p, k in counts.items():
        if exclude_s and p in S_FIN: continue
        cands += k; lp = math.log(p); m = m_min
        while m * lp < T:
            tot += k * 4 * lp / (p ** m + 1) * (1 - m * lp / T)
            m += 1
    return tot, cands

def w_m1_model(L, T):
    return 4 * simpson(lambda u: (1 - u / T) / (1 + math.exp(-u)),
                       0, L, 2000)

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
        v = simpson(lambda x: 1.0 if x < 1e-9 else x / math.sinh(x),
                    0, 40, 8000)  # = pi^2/4
        assert abs(v - math.pi ** 2 / 4) < 1e-4, v
        counts = deg1_counts(200)
        def gmod(r, p):
            if r == 1: return 93 % p
            aa = pow(r, 23, p)
            return (aa + 4 * (aa - 1) * pow(r - 1, -1, p)) % p
        brute = {p: sum(1 for r in range(p) if gmod(r, p) == 0)
                 for p in primes(200) if p != 2}
        brute = {p: k for p, k in brute.items() if k}
        assert counts == brute
        assert D != 2 ** B and abs(rd - 54) > 1  # mutation pins
        print(f"RESULT bddf_t12_exact self_test=1 rd={rd:.2f} "
              f"arch_sanity=1 roots_brute_match=1 mutations_ok=1 "
              f"delta_paid=0")
        return 0

    counts = deg1_counts(a.b0_cal)
    Lcal = math.log(a.b0_cal); Tcal = math.sqrt(D) * Lcal
    w_act, cands = w_actual(counts, Tcal)
    w_act_ex, cands_ex = w_actual(counts, Tcal, exclude_s=True)
    w_m1_act, _ = w_actual(counts, Tcal, m_min=1)
    # m>=2 actual: total minus m=1-only recomputation
    w_m1_only = sum(k * 4 * math.log(p) / (p + 1)
                    * (1 - math.log(p) / Tcal)
                    for p, k in counts.items() if math.log(p) < Tcal)
    shift = w_m1_only - w_m1_model(Lcal, Tcal)
    print(f"t12 n={N} B={B} d={D} r1={R1} logdisc={logdisc:.4f} "
          f"rd={rd:.4f} logrd={logdisc/N:.4f} D0={d0:.4f}")
    print(f"cal B0={a.b0_cal} L={Lcal:.4f} T_opt={Tcal:.4f} "
          f"deg1_ideals={cands} excl_S={cands_ex} W_actual={w_act:.4f} "
          f"W_actual_exclS={w_act_ex:.4f} W_m1={w_m1_only:.4f} "
          f"W_mge2={w_act-w_m1_only:.4f} shift_mertens={shift:.4f} "
          f"ceiling={ceiling(Tcal, logdisc):.4f} "
          f"gap={w_act-ceiling(Tcal, logdisc):.4f}")

    # Fast forms (exact arch() retained for reported points):
    # arch(T)=A1/T+O(e^-T), A1=int_0^inf xH(x)dx, T>=10 error <1e-3.
    A1 = simpson(lambda x: 0.0 if x < 1e-9 else x * H(x), 0, 40, 8000)
    # m>=2 actual = Age2 - Bge2/T (truncation error negligible, T>=28)
    def ge2_coeffs(sub):
        Age2 = Bge2 = 0.0
        for pp, k in sub.items():
            lp = math.log(pp); m = 2
            while m * lp < 200:
                Age2 += k * 4 * lp / (pp ** m + 1)
                Bge2 += k * 4 * m * lp * lp / (pp ** m + 1)
                m += 1
        return Age2, Bge2
    Age2, Bge2 = ge2_coeffs(counts)
    counts_ex = {pp: k for pp, k in counts.items() if pp not in S_FIN}
    Age2_ex, Bge2_ex = ge2_coeffs(counts_ex)
    w_m1_ex = sum(k * 4 * math.log(pp) / (pp + 1)
                  * (1 - math.log(pp) / Tcal)
                  for pp, k in counts_ex.items() if math.log(pp) < Tcal)
    shift_ex = w_m1_ex - w_m1_model(Lcal, Tcal)
    _c1cache = {}
    def w_adj(L, T, shift_=None, age2=None, bge2=None):
        # m=1 density: 4[L-L^2/(2T)-C0+C1/T], C0/C1 Fermi integrals
        C0 = math.log(2) - math.log1p(math.exp(-L))
        if L not in _c1cache:
            _c1cache[L] = simpson(lambda u: u / (math.exp(u) + 1), 0, L, 1000)
        C1 = _c1cache[L]
        return 4 * (L - L * L / (2 * T) - C0 + C1 / T) \
            + (shift if shift_ is None else shift_) \
            + (Age2 if age2 is None else age2) \
            - (Bge2 if bge2 is None else bge2) / T
    def ceiling_fast(T, const=R1):
        return d0 - (const - R1) + A1 / T + 2 * T / D
    def best_gap(L, const=R1, excl=False):
        best = None
        for i in range(141):
            T = L * (1 + i / 20)
            g = (w_adj(L, T, shift_ex, Age2_ex, Bge2_ex) if excl
                 else w_adj(L, T)) - ceiling_fast(T, const)
            if best is None or g > best[0]: best = (g, T)
        return best

    for L in [Lcal, 12, 14, 16, 17, 18, 20]:
        g, T = best_gap(L)
        print(f"L={L:.4f} B0={math.exp(L):.4g} T_best={T:.3f} "
              f"W_adj={w_adj(L,T):.4f} ceiling={ceiling(T,logdisc):.4f} "
              f"gap={g:.4f}")
    def crossing(const=R1, excl=False):
        lo, hi = Lcal, 30.0
        if best_gap(hi, const, excl)[0] < 0: return None
        for _ in range(40):
            mid = (lo + hi) / 2
            if best_gap(mid, const, excl)[0] < 0: lo = mid
            else: hi = mid
        L = (lo + hi) / 2; g, T = best_gap(L, const, excl)
        return L, T
    Lx, Tx = crossing(); Lx2, Tx2 = crossing(const=2)
    Lxe, Txe = crossing(excl=True)
    b0x = math.exp(Lx)
    print(f"crossing_adj L={Lx:.4f} B0={b0x:.6g} T={Tx:.4f} "
          f"pi_B0_est={b0x/Lx:.6g} ceiling={ceiling(Tx,logdisc):.4f}")
    print(f"crossing_adj_const2 L={Lx2:.4f} B0={math.exp(Lx2):.6g} T={Tx2:.4f}")
    print(f"crossing_adj_exclS L={Lxe:.4f} B0={math.exp(Lxe):.6g} "
          f"T={Txe:.4f} pi_B0_est={math.exp(Lxe)/Lxe:.6g} "
          f"shift_exclS={shift_ex:.4f}")
    print(f"RESULT bddf_t12_exact t=12 n=23 B=2 d=8 rd={rd:.2f} "
          f"D0={d0:.4f} cal_B0={a.b0_cal} deg1_ideals={cands} "
          f"W_actual_cal={w_act:.4f} ceiling_cal={ceiling(Tcal,logdisc):.4f} "
          f"gap_cal={w_act-ceiling(Tcal,logdisc):.4f} shift={shift:.4f} "
          f"L_cross_adj={Lx:.4f} B0_cross_adj={b0x:.6g} T_cross={Tx:.4f} "
          f"pi_B0_est={b0x/Lx:.6g} L_cross_const2={Lx2:.4f} "
          f"L_cross_exclS={Lxe:.4f} B0_cross_exclS={math.exp(Lxe):.6g} "
          f"certification_owed=1 poitou_lean_owed=1 delta_paid=0 grh=1")
    return 0

if __name__ == "__main__":
    sys.exit(main())
