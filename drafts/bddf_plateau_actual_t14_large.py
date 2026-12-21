#!/usr/bin/env python3
"""BDDF t14 plateau ACTUAL prime-ideal sum at B0=5,000,000 (delta only).

Large-B0 companion to drafts/bddf_plateau_actual_t13_t14.py (default
B0=1e6 there): t14 only, default B0=5000000, checkpoints extended to
5e6.  All field data, GP factormod streaming, degree checksum
sum f*e=27 per prime, parsed-count vs sieve, (A,B_taper) actual-opt
grid, exact unbinned W and ceiling are inherited from that module --
this file only fixes t=14/B0/checkpoints and adds the plateau-validity
audit requested 2026-12-21: f is the autocorrelation of trapezoidal
plateau G (bddf_plateau.py), NOT a literal flat-top f, so fhat=|Ghat|^2
>=0; audit asserts int_0^supp f / supp <= 0.5 (Cauchy-Schwarz bound
for every valid autocorrelation) at the reported optimum.

t14: n=27, kerDimUpper=6, threshold=11, honest B=5, d=64, rd=116.18,
index=8192=2^13 (Dedekind valid at all odd p),
S_fin=[2,3,487,48779677,172948729,125247914016097,1659235422904441]
(t14_selmer_fast_v3.json, asserted in load_field).

Ceiling (exact, -r1=-1): W <= log|D_K|-n(gamma+log4pi)-1
  + int(1-f)H + (4 int f)/d,  H=n/sinh(x)+1/(1+cosh(x)).
W_all counts every prime ideal norm<=B0 as if certified split:
upper envelope; margin>=0 prices witness lane via
rho_needed=ceiling/W_all.  Headline excl-S (skip-safe); incl_S_odd
labelled (L=Cl_S quotient, S classes vanish, p=2 omitted, S>B0
omitted so gain is a lower bound).  certified=0, delta_paid=0,
GRH whole; closes nothing.  Poitou-in-Lean still owed for any margin.

Usage: python3 drafts/bddf_plateau_actual_t14_large.py [--b0 5000000]
       python3 drafts/bddf_plateau_actual_t14_large.py --self-test
No git/Lean/heavy CAS dispatch.  RESULT lines, summary last.
Friction: density B0 for t14 (~1e6 in pasted feasibility table) is a
calibration, not a measurement; rule: quote actual W_all/margin/
rho_needed at stated (A,B_taper,S-inclusion) only, and audit plateau
validity (autocorrelation, int f/supp<=0.5) in the same artefact.
"""
import argparse, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
import bddf_plateau_actual_t13_t14 as base  # noqa: E402
from bddf_plateau import int_f_inf  # noqa: E402

base.CHECKPOINTS = [10000, 50000, 100000, 250000, 500000, 1000000,
                    2000000, 3000000, 5000000]


def validity_audit():
    # int_0^supp f / supp <= 0.5 must hold for any autocorrelation;
    # check across the optimiser's (A,B_taper) range, incl. extremes.
    worst = 0.0
    for A in (0.0, 2.0, 8.0, 16.0, 30.0):
        for Bt in (0.5, 2.0, 8.0, 16.0, 30.0, 40.0):
            ratio = int_f_inf(A, Bt) / (A + 2 * Bt)
            assert ratio <= 0.5 + 1e-12, (A, Bt, ratio)
            worst = max(worst, ratio)
    print(f"RESULT bddf_plateau_actual_t14_large validity_audit=1 "
          f"autocorr_trapezoid_G=1 literal_flattop_f=0 "
          f"max_intf_over_supp={worst:.4f} bound=0.5 delta_paid=0")
    return worst


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=5000000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    validity_audit()
    if a.self_test:
        cfg, B, d, logD, rd = base.load_field(14)
        excl, s_odd, npr, deg1, skipped = base.ideals(14, cfg, 2000)
        assert skipped == 0 and excl
        w = base.w_exact(excl, 8.0, 16.0)
        c, D0, hint, pole = base.ceiling(cfg, d, logD, 8.0, 16.0)
        print(f"RESULT bddf_plateau_actual_t14_large self_test=1 "
              f"t=14 n={cfg['n']} B={B} d={d} rd={rd:.2f} "
              f"primes_le2000={npr} ideals_exclS={len(excl)} "
              f"s_odd_ideals={len(s_odd)} W_all_2000={w:.4f} "
              f"ceiling={c:.4f} margin={w-c:.4f} delta_paid=0")
        return 0
    marg, rho, incl = base.run_field(14, a.b0)
    print(f"RESULT bddf_plateau_actual_t14_large_summary t=14 "
          f"B0={a.b0} actual_margin={marg:.4f} rho_needed={rho:.4f} "
          f"inclS_margin={incl:.4f} certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
