#!/usr/bin/env python3
"""Actual plateau-f prime-ideal weight sum for t9, norm <= 50000 (BDDF).

DELTA ONLY.  Large-B0 companion to drafts/bddf_plateau_actual_t9.py
(B0=5000); same mathematics, cutoff raised to B0=50000 so the
rho_needed curve and checkpoint margins can be read at a cutoff where
prime reduction would actually be run.  t=9: K=Q[z]/(g18),
g18=z^17+4(z^16+...+1), n=17, r1=1, kerDimUpper=4, threshold 6,
slack B=2, forbidden unramified degree d=2^(B+1)=8,
index [O_K:Z[z]]=256, rd=63.48.  delta_class<=2 OPEN; delta_paid=0,
GRH label whole.

Plateau test function from drafts/bddf_plateau.py (Hughes
autocorrelation of trapezoidal G, rise B_taper / plateau A / fall
B_taper, f(0)=1, support A+2*B_taper; density optimum A=6.125,
B_taper=13.375 priced B0~729 at rho=1).  W is ACTUAL, not density:

  W_all(A,Bt,B0) = sum_{prime ideals p, Np<=B0, p not above S_fin}
                   sum_{m>=1} 4 log(Np)/(Np^m+1) * f(m log Np),

all residue degrees (distinct factormod factors; index is a 2-power
so Dedekind applies at odd p; S_fin={2,3,71,131,9311,32939,548201}
excluded skip-safe, contributions >=0).  A separate labelled mode
adds the odd S primes <=B0 (3,71,131,9311,32939 at B0=50000;
Dedekind-valid, p=2 omitted since 2|index): legitimate only if G_S
contains the S prime ideals by construction -- that inclusion is
load-bearing and its gain is printed, never folded into the headline.
Ceiling (exact constants, -r1=-1 not -2):
  ceil = log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + 4 int f / d,
  H = n/sinh x + 1/(1+cosh x).

Reported: (i) margin at the density-optimal (A,Bt); (ii) margin
re-optimised over (A,Bt) for the actual sum at B0=50000 (valid
pricing: the explicit-formula inequality holds for every
autocorrelation f, so choosing f after seeing the prime data is
legitimate; a certificate would then fix that f); (iii)
rho_needed = ceil/W_all, the fraction of the all-ideals weight that
certified-split witnesses must capture for BDDF to close t9 at this
B0; (iv) checkpoint margins at B0=500..50000 under the actual-opt f,
so the crossing / rho decay is measured, not extrapolated.

Implementation note: f is evaluated by a numpy-vectorised Simpson
over the same breakpoints as bddf_plateau.f_plateau (integrand
piecewise quadratic, Simpson exact per piece); self-test asserts
agreement with the scalar f_plateau to <1e-12 on a grid of shapes.
This keeps the (A,Bt) re-optimisation over ~5k ideals cheap; the
only CAS is one factormod sweep over odd primes <=50000.

Honest ceiling: W_all counts EVERY prime ideal <=B0 as if certified
split.  No alpha witnesses here, certified=0.  Margin>0 is
necessary-not-sufficient; the real gate is certifying >= rho_needed
of the weight (prime reduction into G_S+2Cl_S(K)), plus Poitou in
Lean.  delta_paid=0 regardless of margin.

Friction: at B0=5000 the scalar f_plateau inside the optimiser grid
is the bottleneck, not factormod; raising B0 10x with the scalar
path would price the optimiser, not the mathematics.  Rule: BDDF
actual-sum scripts vectorise f (asserted against scalar) before
raising B0; B0 quotes carry (A,B_taper,rho_needed,W model).
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

EXPORT = ROOT / "drafts" / "t9_selmer_fast_v3.json"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
N, B, D = 17, 2, 8
A_DENS, BT_DENS = 6.125, 13.375   # bddf_plateau.py density optimum t9
CHECKPOINTS = [500, 729, 1000, 2000, 5000, 10000, 20000, 50000]


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("gp not found (set GP_BIN)")


def ideals(b0, include_s_odd=False):
    """[(p, f)] distinct prime ideals above odd p<=b0, p not in S_fin
    (unless include_s_odd), norm p^f<=b0 kept by caller.
    Degree checksum sum f*e = 17 asserted per prime."""
    gp = find_gp()
    prog = ("main()={my(g=x^17+4*sum(i=0,16,x^i));"
            f"forprime(p=3,{b0},my(f=factormod(g,p));"
            "for(i=1,#f[,1],print(p,\",\",poldegree(f[i,1]),\",\",f[i,2])))};"
            "\nmain();\nquit;\n")
    out = subprocess.run([gp, "-q"], input=prog, capture_output=True,
                         text=True, timeout=600)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode}: {out.stderr[:500]}")
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        if p in S_FIN and not (include_s_odd and p != 2):
            continue
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert all(v == N for v in tot.values()), tot
    assert res, "no ideals parsed (GP output shape drift?)"
    return res


def terms(idls, b0):
    """(x=m log Q, coeff=4 log Q/(Q^m+1)) arrays, ideals norm Q<=b0."""
    xs, cs = [], []
    for p, fdeg in idls:
        Q = p ** fdeg
        if Q > b0:
            continue
        lQ = math.log(Q)
        m = 1
        while True:
            coeff = 4.0 * lQ / (Q ** m + 1)
            if coeff < 1e-13 and m > 1:
                break
            xs.append(m * lQ)
            cs.append(coeff)
            m += 1
            if m > 200:
                break
    return np.asarray(xs), np.asarray(cs)


def _G(t, A, Bt):
    """Trapezoidal weight G(t), vectorised (t ndarray)."""
    S = A + 2.0 * Bt
    return np.where((t < 0.0) | (t > S), 0.0,
                    np.where(t < Bt, t / Bt,
                             np.where(t <= A + Bt, 1.0, (S - t) / Bt)))


def f_fast(x, A, Bt):
    """f_plateau(x, A, Bt) for ndarray x>=0: Simpson (exact, piecewise
    quadratic integrand) over breakpoint intervals, vectorised.
    Breakpoints of G(t)G(t+x) in t: {0,Bt,A+Bt,S} and those minus x,
    clipped to [0, S-x]; same set as scalar f_plateau."""
    x = np.abs(np.asarray(x, dtype=float))
    S = A + 2.0 * Bt
    hi = S - x
    raw = [np.zeros_like(x), hi,
           np.full_like(x, Bt), Bt - x,
           np.full_like(x, A + Bt), A + Bt - x,
           np.full_like(x, S)]
    pts = np.sort(np.stack(raw, axis=1), axis=1)
    pts = np.clip(pts, 0.0, np.maximum(hi, 0.0)[:, None])
    tot = np.zeros_like(x)
    for j in range(pts.shape[1] - 1):
        a, b = pts[:, j], pts[:, j + 1]
        m = 0.5 * (a + b)
        tot += (b - a) / 6.0 * (_G(a, A, Bt) * _G(a + x, A, Bt)
                                + 4.0 * _G(m, A, Bt) * _G(m + x, A, Bt)
                                + _G(b, A, Bt) * _G(b + x, A, Bt))
    out = tot / (A + 2.0 * Bt / 3.0)     # int G^2 = A + 2Bt/3
    return np.where(x >= S, 0.0, out)


def W(ts, A, Bt):
    xs, cs = ts
    return float(np.dot(cs, f_fast(xs, A, Bt)))


def ceiling(logD, A, Bt):
    return (logD - N * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(N, A, Bt) + 4.0 * int_f_inf(A, Bt) / D)


def optimise(ts, logD):
    best = None

    def scan(Avals, Btvals):
        nonlocal best
        for A in Avals:
            for Bt in Btvals:
                marg = W(ts, A, Bt) - ceiling(logD, A, Bt)
                if best is None or marg > best[0]:
                    best = (marg, A, Bt)

    scan([0, 2, 4, 6, 8, 10, 14, 20],
         [4, 6, 8, 10, 12, 14, 17, 20, 25, 30])
    for step in (1.0, 0.25, 0.0625):
        _, A0, Bt0 = best
        scan([max(0.0, A0 + step * i) for i in range(-2, 3)],
             [max(0.5, Bt0 + step * i) for i in range(-2, 3)])
    return best  # (margin, A, Bt)


def gmod(r, p):
    if r == 1:
        return 69 % p
    a = pow(r, 17, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=50000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["index"],
            e["descentPrimes"]) == (9, 17, 4, 256, S_FIN)
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / N)
    if a.self_test:
        # f_fast == scalar f_plateau on shapes incl. density optimum
        xs = np.linspace(0.0, 45.0, 901)
        for (A, Bt) in [(A_DENS, BT_DENS), (0.0, 10.0), (3.0, 5.0),
                        (20.0, 4.0), (6.0, 0.5)]:
            ref = np.array([f_plateau(float(x), A, Bt) for x in xs])
            assert np.max(np.abs(f_fast(xs, A, Bt) - ref)) < 1e-12, (A, Bt)
        idls = ideals(200)
        deg1 = {}
        for p, fdeg in idls:
            if fdeg == 1:
                deg1[p] = deg1.get(p, 0) + 1
        for p in range(3, 201):
            if p in S_FIN or any(p % q == 0 for q in range(2, int(p**.5)+1)):
                continue
            naive = sum(1 for r in range(p) if gmod(r, p) == 0)
            assert deg1.get(p, 0) == naive, (p, deg1.get(p, 0), naive)
        assert abs(f_plateau(0.0, A_DENS, BT_DENS) - 1.0) < 1e-12
        assert f_plateau(A_DENS + 2 * BT_DENS, A_DENS, BT_DENS) == 0.0
        ts = terms(idls, 200)
        w = W(ts, A_DENS, BT_DENS)
        assert 0 < w < ceiling(logD, A_DENS, BT_DENS)
        # mutation: dropping deg>=2 ideals must not increase W
        ts1 = terms([(p, f) for p, f in idls if f == 1], 200)
        assert W(ts1, A_DENS, BT_DENS) <= w + 1e-12
        # mutation: W non-decreasing in B0 at fixed f
        assert W(terms(idls, 100), A_DENS, BT_DENS) <= w + 1e-12
        assert abs(rd - 63.48) < 0.01
        print(f"RESULT bddf_plateau_actual_t9_large self_test=1 "
              f"ideals_le200={len(idls)} W_le200={w:.4f} "
              f"f_fast_matches_scalar=1 naive_crosscheck=1 rd={rd:.2f} "
              f"delta_paid=0")
        return 0
    idls = ideals(a.b0)
    ts = terms(idls, a.b0)
    n_id = sum(1 for p, f in idls if p ** f <= a.b0)
    n_deg1 = sum(1 for p, f in idls if f == 1 and p <= a.b0)
    A, Bt = A_DENS, BT_DENS
    w, c = W(ts, A, Bt), ceiling(logD, A, Bt)
    print(f"RESULT bddf_plateau_actual_t9_large t=9 n=17 B=2 d=8 "
          f"B0={a.b0} mode=density_opt A={A} B_taper={Bt} "
          f"support={A+2*Bt:.3f} ideals={n_id} deg1={n_deg1} "
          f"W_all={w:.4f} ceil={c:.4f} margin={w-c:.4f} "
          f"rho_needed={c/w:.4f} rd={rd:.2f} certified=0 "
          f"delta_paid=0 grh=1")
    marg, A, Bt = optimise(ts, logD)
    w, c = W(ts, A, Bt), ceiling(logD, A, Bt)
    assert abs(marg - (w - c)) < 1e-9
    print(f"RESULT bddf_plateau_actual_t9_large t=9 n=17 B=2 d=8 "
          f"B0={a.b0} mode=actual_opt A={A} B_taper={Bt} "
          f"support={A+2*Bt:.3f} ideals={n_id} deg1={n_deg1} "
          f"W_all={w:.4f} ceil={c:.4f} margin={marg:.4f} "
          f"rho_needed={c/w:.4f} rd={rd:.2f} certified=0 "
          f"delta_paid=0 grh=1")
    idls_s = ideals(a.b0, include_s_odd=True)
    ts_s = terms(idls_s, a.b0)
    w_s = W(ts_s, A, Bt)
    s_odd = [p for p in S_FIN if p != 2 and p <= a.b0]
    print(f"RESULT bddf_plateau_actual_t9_large t=9 B0={a.b0} "
          f"mode=actual_opt_incl_S_odd A={A} B_taper={Bt} "
          f"S_odd={','.join(map(str, s_odd))} W_all={w_s:.4f} "
          f"ceil={c:.4f} margin={w_s-c:.4f} rho_needed={c/w_s:.4f} "
          f"S_odd_gain={w_s-w:.4f} p2_omitted=1 certified=0 "
          f"delta_paid=0 grh=1")
    for b0c in CHECKPOINTS:
        if b0c > a.b0:
            continue
        tsc = terms(idls, b0c)
        wc = W(tsc, A, Bt)
        print(f"RESULT bddf_plateau_actual_t9_large_checkpoint "
              f"B0={b0c} A={A} B_taper={Bt} W_all={wc:.4f} "
              f"ceil={c:.4f} margin={wc-c:.4f} "
              f"rho_needed={c/wc:.4f} delta_paid=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
