#!/usr/bin/env python3
"""Moonshot crack100 (delta/Poitou): kappa-interval at the HARD slices.

Filename note: drafts/crack100.py was already taken by a parallel C19
Mumford lane (deg14 w7 c0=+1/half0), so this slot is filed suffixed
rather than clobbering.

Question: kappa_interval.py killed the analytic kappa-interval route
at t9/t12, where honest slack B=2 (certificate needs h_K < 2^{B+1}=8,
since 2^{dim Cl[2]} <= h_K, so h_K < 2^{B+1} => dim Cl[2] <= B =>
delta_class <= B given computed contribution 0).  But B is much more
generous at the slices where BDDF breaks: t17 B=7 (need h<256),
t18 B=4 (h<32), C19 B=9 (h<1024), t15 B=7, t16 B=8, C13 B=8.
That cell was never priced.  This script prices it at every
GRH-conditional slice, optimistically (index=1 granted):

  kappa = Res_{s=1} zeta_K = (2pi)^{r2} h R / sqrt|D|
          (r1=1, r2=t-1, w=2)
  Louboutin: kappa <= (e log|D| / (2(n-1)))^{n-1}
  implied h_upper(index=1) = Louboutin_bound * sqrt|D| / ((2pi)^{r2} R_U)

R_U is computed here from the exported ambient units a1..a_{t-1}
(crack29: exact norm +-1, integral, q-saturated q<=31, so
[O_K^*:U] coprime to primorial 31; index=1 or >=37, and index odd)
via numerical roots of g_t(u)=u^{2t-1}+4*sum_{j<2t-1} u^j.
Cross-check: t12 R_U vs banked regulator 88947716976483.407
(drafts/delta_t12_certified.md / certify diag log); t9 h=2 certified.

Ceiling whole, stated up front: even if implied h_upper < 2^{B+1}
at some slice, that is NOT a certificate: (i) index>=37 not excluded
(h_true = index * kappa*sqrt|D|/((2pi)^{r2} R_U), so any index cap
must multiply in); (ii) R_U here is floating-point, a certificate
needs interval enclosures; (iii) Louboutin constant must be verified
against source before use.  Conversely if implied h_upper >> 2^{B+1}
even at index=1, the route is dead at that slice regardless.
Garcia-Lee explicit Mertens Lambda_K is also priced (kappa_interval
formula) at hard slices.  delta_paid=0 closes=0 regardless; this is
a pricing/kill test for a Poitou alternative, not a proof.

No git/Lean/heavy CAS.  Pure python + mpmath roots (60 digits;
double precision fails by cancellation, see regulator()).

RESULT (2026-12-21, EXIT:0, 13.2s): KILLED at every slice, by
11-27 orders of magnitude, even granting index=1.  kappa_implied
~0.63-1.23 at all 11 slices (h_comp*R_U consistent with kappa~1),
while Louboutin bound grows like ~7^{n}: implied h_upper t17
1.861e27 (need <256, ratio 7.27e24), t18 1.076e29 (need <32,
ratio 3.364e27), C19 8.101e30 (need <1024, ratio 7.911e27);
best slice t9 ratio 6.873e11.  Garcia-Lee log10 Lambda 300-692.
Generous B does not rescue kappa-interval: the bound's n-dependence,
not the threshold, is the obstruction.  Banked datum: log10 R_U
per slice in stdout (t12 cross-check rel_err=0 vs banked regulator;
minor spread 1.000000 all slices).  Poitou/BDDF remains the only
analytic delta route; delta_paid=0 closes=0, GRH labels whole.

Friction footer: (i) crack100 namespace collision again (parallel
C19 lane) -- suffixed filing; check before writing.  (ii) Regulator
via double-precision roots silently corrupts (t9 row-sum error
0.126 from cancellation against |coeff|*3^{n-1} terms); rule:
embedding evaluations of units at degree>=17 need >=60-digit
arithmetic plus row-sum (log|N|=0) and minor-spread asserts before
any regulator is quoted.  (iii) kappa claims must state index
grant: h_true = index * kappa*sqrt|D|/((2pi)^{r2} R_U) with index
coprime to primorial 31 (crack29) but >=37 not excluded -- an
implied-h number without the index factor is optimistic by
construction.
"""
import json
import math
import os

import mpmath as mp

mp.mp.dps = 60

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# slice -> (export json, t) ; B recomputed from threshold-kerDimUpper
SLICES = {
    "t9": ("drafts/t9_selmer_fast_v3.json", 9),
    "t10": ("drafts/t10_selmer_fast_v3.json", 10),
    "t11": ("drafts/t11_selmer_fast_v3.json", 11),
    "t12": ("drafts/t12_selmer_fast_v3.json", 12),
    "C13": ("drafts/c13_selmer_export.json", 13),
    "t14": ("drafts/t14_selmer_fast_v3.json", 14),
    "t15": ("drafts/t15_selmer_fast_v3.json", 15),
    "t16": ("drafts/t16_selmer_fast_v3.json", 16),
    "t17": ("drafts/t17_selmer_fast_v3.json", 17),
    "t18": ("drafts/t18_selmer_fast_v3.json", 18),
    "C19": ("drafts/c19_selmer_export.json", 19),
}
T12_REG_BANKED = 88947716976483.407


def roots_g(t):
    n = 2 * t - 1
    coeff = [mp.mpf(1)] + [mp.mpf(4)] * n  # u^n + 4 u^{n-1} + ... + 4
    r = mp.polyroots(coeff, maxsteps=200, extraprec=50)
    assert len(r) == n
    for z in r:  # residual check at working precision
        val = z**n + 4 * sum(z**j for j in range(n))
        assert abs(val) < mp.mpf(10) ** -40, (t, val)
    return r


def regulator(t, units):
    """units: list of coeff lists (ascending, exact rationals as mp.mpf).
    Places: 1 real root + (t-1) complex pairs (Im>0).  Double precision
    is NOT enough: unit values at some embeddings are tiny against
    terms ~|coeff|*3^{n-1}, cancellation destroyed row sums at t9."""
    r = roots_g(t)
    real = [z for z in r if abs(mp.im(z)) < mp.mpf(10) ** -40]
    assert len(real) == 1, (t, len(real))
    pairs = [z for z in r if mp.im(z) > mp.mpf(10) ** -40]
    assert len(pairs) == t - 1, (t, len(pairs))
    places = [(real[0], 1)] + [(z, 2) for z in pairs]
    M = []
    for u in units:
        row = []
        for z, e in places:
            val = sum(c * z**j for j, c in enumerate(u))
            assert abs(val) > 0
            row.append(e * mp.log(abs(val)))
        M.append(row)
    # row sums must vanish (norm +-1): sum e_v log|.| = log|N| = 0
    for row in M:
        assert abs(sum(row)) < mp.mpf(10) ** -30, (t, sum(row))
    dets = []
    for j in range(t):
        sub = mp.matrix([[M[i][k] for k in range(t) if k != j]
                         for i in range(t - 1)])
        dets.append(abs(mp.det(sub)))
    spread = float(max(dets) / min(dets))
    return float(dets[0]), spread


def main():
    rows = []
    for name, (path, t) in SLICES.items():
        d = json.load(open(os.path.join(ROOT, path)))
        n = 2 * t - 1
        disc = abs(int(d["fieldDisc"]))
        logD = math.log(disc)
        thr, keru = d["threshold"], d["kerDimUpper"]
        B = thr - keru
        amb = d["ambientGeneratorCoeffs"]
        units = []
        for a in amb[1:t]:  # a1..a_{t-1}
            units.append([mp.mpf(int(num)) / int(den) for num, den in a])
        assert len(units) == t - 1
        R, spread = regulator(t, units)
        h_comp = d.get("clgpOrder", 1)
        # implied kappa if h_true=h_comp and index=1
        log_kappa_implied = (t - 1) * math.log(2 * math.pi) + math.log(h_comp) \
            + math.log(R) - 0.5 * logD
        loub = (n - 1) * math.log(math.e * logD / (2 * (n - 1)))
        log_h_upper = loub - log_kappa_implied + math.log(h_comp)
        # Garcia-Lee Lambda (kappa_interval.py formula, optimistic)
        log_lambda = (28.2 * n + 5) + 2.5 * (n + 1) * math.log(n + 1) \
            + logD / (n + 1) + n * math.log(logD)
        rows.append(dict(name=name, t=t, n=n, B=B, thr=thr, keru=keru,
                         h_comp=h_comp, R=R, spread=spread,
                         log10R=math.log10(R),
                         kappa_implied=math.exp(log_kappa_implied),
                         h_upper=math.exp(log_h_upper),
                         need=2 ** (B + 1),
                         ratio=math.exp(log_h_upper) / 2 ** (B + 1),
                         log10_lambda=log_lambda / math.log(10)))
        r = rows[-1]
        print(f"{name:4s} n={n:2d} B={B} need_h<{r['need']:5d} "
              f"log10R={r['log10R']:.4f} spread={spread:.6f} "
              f"kappa_impl={r['kappa_implied']:.4g} "
              f"loub_h_upper(idx1)={r['h_upper']:.4g} "
              f"ratio_to_need={r['ratio']:.4g} "
              f"log10Lambda_GL={r['log10_lambda']:.1f}")

    t12 = [r for r in rows if r["name"] == "t12"][0]
    rel = abs(t12["R"] - T12_REG_BANKED) / T12_REG_BANKED
    print(f"crosscheck t12 R={t12['R']:.6g} banked={T12_REG_BANKED:.6g} "
          f"rel_err={rel:.3g}")
    assert rel < 1e-6, rel

    alive = [r["name"] for r in rows if r["ratio"] < 1]
    hard = {r["name"]: r for r in rows if r["name"] in ("t17", "t18", "C19")}
    print("RESULT crack100_delta_poitou "
          + " ".join(f"{k}_B={v['B']}_need={v['need']}_loub_h_upper="
                     f"{v['h_upper']:.4g}_ratio={v['ratio']:.4g}"
                     for k, v in hard.items())
          + f" alive_slices={alive if alive else 'none'} "
          f"t12_reg_rel_err={rel:.3g} index_granted=1_optimistic "
          f"certified=0 delta_paid=0 closes=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
