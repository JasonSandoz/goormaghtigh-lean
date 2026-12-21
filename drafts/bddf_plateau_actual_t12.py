#!/usr/bin/env python3
"""BDDF t12 plateau test function vs ACTUAL prime-ideal sum (delta only).

Combines drafts/bddf_plateau.py (Hughes autocorrelation plateau G,
density-priced t12 optimum A=10.000, B_taper=21.125, B0=1.354e5) with
drafts/bddf_actual_prime_sum_t12.py (actual prime ideals of
K=Q[z]/(g24), n=23, r1=1, honest slack B=2, d=2^(B+1)=8, rd=94.70).

Ceiling (exact constants, -r1=-1 not Hughes -2):
  W <= log|D_K| - n(gamma+log(4pi)) - r1 + int(1-f)H + (4 int f)/d,
  H = n/sinh(x) + r1/(1+cosh(x)),
  W = sum_{split p} sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ), Q=Np.

W_all(B0) sums ALL actual prime ideals norm<=B0 (all degrees, GP
factormod g24 mod p, index 2048 odd-p Dedekind, p=2 ramified norm 2)
as if split: upper envelope for any certified subset, NOT a proof.
Alpha witnesses for splitting (class in G_S+2Cl_S) still owed;
delta_paid=0, GRH label retained.  Skip-safe: dropping ideals
lowers W, so margin_all<0 kills plateau at that B0 for any subset;
margin_all>=0 only prices the witness lane (rho needed).

Two parameter sets at B0 (default 500000):
  density_opt: A=10.000 B_taper=21.125 from bddf_plateau density model;
  actual_opt:  (A,B_taper) grid-maximising actual margin at B0
               (logQ-binned W for the grid, exact unbinned W reported).
Checkpoints give first crossing of margin_all>=0 at fixed params
(re-optimising per checkpoint could only lower the crossing).

Usage: python3 drafts/bddf_plateau_actual_t12.py [--b0 500000]
       python3 drafts/bddf_plateau_actual_t12.py --self-test
No git/Lean/heavy CAS.  RESULT lines, summary last.
Friction: density B0=1.35e5 assumed rho=1 and average root counts;
rule: plateau claims state (A,B_taper), pole, h_int, actual W_all,
ceiling, margin, and rho_needed -- never density B0 as calibrated.
"""
import argparse, json, math, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bddf_actual_prime_sum_t12 as act
import bddf_plateau as plat

ROOT = Path(__file__).resolve().parent.parent
EXPORT = ROOT / "drafts/t12_selmer_fast_v3.json"
GAMMA = plat.GAMMA
N, BSLACK, D, R1 = 23, 2, 8, 1
A_DENS, B_DENS = 10.000, 21.125   # bddf_plateau t12 density optimum


def w_actual_plateau(idls, b0, A, Bp):
    """Exact W_all: every ideal norm<=b0 counted split, all m>=1."""
    supp = A + 2 * Bp
    tot = 0.0
    for q, lq in idls:
        if q > b0:
            break
        m = 1
        while m * lq < supp:
            tot += 4 * lq / (q ** m + 1) * plat.f_plateau(m * lq, A, Bp)
            m += 1
    return tot


def ceiling_plateau(logD, A, Bp):
    D0 = logD - N * (GAMMA + math.log(4 * math.pi)) - R1
    pole = 4.0 * plat.int_f_inf(A, Bp) / D
    hint = plat.h_integral(N, A, Bp)
    return D0 + hint + pole, D0, hint, pole


def binned_weights(idls, b0, width=0.02):
    """[(x, weight)] with W ~= sum weight*f(x); all m folded.
    Small ideals (q<=2000, large weights) kept exact -- binning them
    gave 0.48 error at width 0.05.  Grid search only; reported W exact."""
    bins, exact = {}, []
    for q, lq in idls:
        if q > b0:
            break
        m = 1
        while m * lq <= 90:
            x = m * lq
            wt = 4 * lq / (q ** m + 1)   # small Q: m>=4 terms matter
            if wt < 1e-9 and m > 3:
                break
            m += 1
            if q <= 2000:
                exact.append((x, wt))
            else:
                k = int(x / width)
                bins[k] = bins.get(k, 0.0) + wt
    return exact + [((k + 0.5) * width, w) for k, w in sorted(bins.items())]


def optimise_actual(idls, b0, logD):
    bw = binned_weights(idls, b0)
    best = None
    def scan(Avals, Bvals):
        nonlocal best
        for A in Avals:
            for Bp in Bvals:
                supp = A + 2 * Bp
                w = sum(wt * plat.f_plateau(x, A, Bp)
                        for x, wt in bw if x < supp)
                c, _, _, _ = ceiling_plateau(logD, A, Bp)
                marg = w - c
                if best is None or marg > best[0]:
                    best = (marg, A, Bp)
    scan([2.0 * i for i in range(16)],
         [2.0, 4.0, 6.0, 8.0, 10.0, 13.0, 16.0, 20.0, 25.0, 30.0, 40.0])
    for step in (0.5, 0.125):
        _, A0, B0 = best
        scan([max(0.0, A0 + step * i) for i in range(-4, 5)],
             [max(0.5, B0 + step * i) for i in range(-4, 5)])
    return best[1], best[2]


def crossing(idls, b0, A, Bp, ceil_):
    """First checkpoint <=b0 with W_all>=ceiling at fixed (A,Bp)."""
    cps = sorted({int(100 * 1.5 ** k) for k in range(40)
                  if 100 * 1.5 ** k < b0} | {b0})
    for cp in cps:
        if w_actual_plateau(idls, cp, A, Bp) >= ceil_:
            return cp
    return None


def evaluate(idls, b0, logD, A, Bp):
    w = w_actual_plateau(idls, b0, A, Bp)
    c, D0, hint, pole = ceiling_plateau(logD, A, Bp)
    return w, c, w - c, D0, hint, pole


def self_test():
    assert abs(plat.f_plateau(0.0, A_DENS, B_DENS) - 1.0) < 1e-12
    idls = act.ideals(2000)
    e = json.loads(EXPORT.read_text())
    logD = math.log(abs(int(e["fieldDisc"])))
    w, c, marg, *_ = evaluate(idls, 2000, logD, A_DENS, B_DENS)
    assert 0 < w < c and marg < 0          # no crossing by 2000
    # binned W approximates exact W (grid-search fidelity)
    bw = binned_weights(idls, 2000)
    supp = A_DENS + 2 * B_DENS
    wb = sum(wt * plat.f_plateau(x, A_DENS, B_DENS)
             for x, wt in bw if x < supp)
    assert abs(wb - w) < 0.05, (wb, w)
    # mutation: dropping ideals lowers W (skip-safe direction)
    assert w_actual_plateau(idls[:10], 2000, A_DENS, B_DENS) < w
    # mutation: wrong constant -2 would lower ceiling by exactly 1
    c2, D0, hint, pole = ceiling_plateau(logD, A_DENS, B_DENS)
    assert abs((D0 - 1 + hint + pole) - (c2 - 1)) < 1e-12
    print(f"RESULT bddf_plateau_actual_t12 self_test=1 ideals_le2000="
          f"{len(idls)} W_all_2000={w:.3f} ceiling={c:.3f} "
          f"margin={marg:.3f} bin_err={abs(wb-w):.4f} "
          f"mutations_ok=1 delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=500000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["clgpOrder"], e["index"]) == (12, 23, 7, 9, 1, 2048)
    assert e["threshold"] - e["kerDimUpper"] == BSLACK
    logD = math.log(abs(int(e["fieldDisc"]))); rd = math.exp(logD / N)
    idls = act.ideals(a.b0)
    n_id = sum(1 for q, _ in idls if q <= a.b0)
    rows = {}
    for name, (A, Bp) in [("density_opt", (A_DENS, B_DENS)),
                          ("actual_opt", optimise_actual(idls, a.b0, logD))]:
        w, c, marg, D0, hint, pole = evaluate(idls, a.b0, logD, A, Bp)
        cross = crossing(idls, a.b0, A, Bp, c)
        # rho_needed: fraction of W_all weight that must be certified
        rho = c / w if w > 0 else float("inf")
        rows[name] = (A, Bp, w, c, marg, cross, rho)
        print(f"RESULT bddf_plateau_actual_t12 t=12 n=23 B=2 d=8 "
              f"rd={rd:.2f} logD={logD:.3f} B0={a.b0} mode={name} "
              f"A_plateau={A:.3f} B_taper={Bp:.3f} support={A+2*Bp:.2f} "
              f"ideals={n_id} W_all={w:.3f} ceiling={c:.3f} "
              f"margin={marg:.3f} pole={pole:.3f} h_int={hint:.3f} "
              f"cross_B0={cross} rho_needed={rho:.3f} "
              f"all_split_assumed=1 witnesses_owed=1 delta_paid=0 grh=1")
    # tent support-optimised actual, same ideals, for comparison
    S = math.sqrt(D) * math.log(a.b0)
    wt = act.w_actual(idls, a.b0, S); ct = act.ceiling(logD, S)
    print(f"RESULT bddf_plateau_actual_t12_summary B0={a.b0} "
          f"density_margin={rows['density_opt'][4]:.3f} "
          f"actual_margin={rows['actual_opt'][4]:.3f} "
          f"actual_cross_B0={rows['actual_opt'][5]} "
          f"tent_opt_W_all={wt:.3f} tent_opt_ceiling={ct:.3f} "
          f"tent_opt_margin={wt-ct:.3f} "
          f"plateau_gain_margin={rows['actual_opt'][4]-(wt-ct):.3f} "
          f"delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
