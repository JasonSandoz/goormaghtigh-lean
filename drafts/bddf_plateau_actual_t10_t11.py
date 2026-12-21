#!/usr/bin/env python3
"""Actual plateau-f prime-ideal weight sums for t10 and t11 (BDDF).

DELTA ONLY.  Generalisation of drafts/bddf_plateau_actual_t9_large.py
to the next two fields after t9 (certified, delta_class=0) and t12
(B=2, in flight):
  t10: K=Q[z]/(g20), n=19, kerDimUpper=2, threshold 7, slack B=5,
       d=2^(B+1)=64, index=512, rd=73.72,
       S_fin=[2,3,3253,346501,17594986063,58665747109]
  t11: K=Q[z]/(g22), n=21, kerDimUpper=4, threshold 8, slack B=4,
       d=2^(B+1)=32, index=1024, rd=84.14,
       S_fin=[2,3,1933,13128136722805800971319222468217]
g_{2t}=z^(2t-1)+4*sum_{i=0}^{2t-2} z^i, r1=1 both.  delta_paid=0,
GRH label whole; this script certifies no prime.

Density plateau optima (bddf_plateau.optimise, recomputed 2026-12-21):
  t10 A=10.5,  B_taper=27.5,  density B0=488
  t11 A=10.25, B_taper=26.25, density B0=2885
Density B0 was 6-300x optimistic at t9/t12 (corr~4.0 vs actual
deg>=2+m>=2 ~0.5, small-p r_p deficit, S exclusion), so W here is
ACTUAL at B0=100000 default:
  W_all = sum_{prime ideals p, Np<=B0, p not above S_fin}
          sum_{m>=1} 4 log(Np)/(Np^m+1) * f(m log Np),
all residue degrees (distinct factormod factors; index a 2-power so
Dedekind applies at odd p; degree checksum sum f*e=n asserted).
Headline excludes S_fin (skip-safe); labelled mode adds odd S primes
<=B0 (t10: 3,3253; t11: 3,1933; p=2 omitted, 2|index, so incl-S is
a lower bound).  S inclusion is legitimate iff L is the Cl_S
quotient (S classes vanish in Cl_S; pinned in bddf_gs_definition.py)
-- gain printed separately, never folded into headline.
Ceiling exact (-r1=-1): log|D_K|-n(gamma+log4pi)-1+int(1-f)H
+4 int f/d, H=n/sinh x+1/(1+cosh x).

Reported per t: density-opt margin, actual-opt (A,B_taper) margin
(f chosen after seeing prime data is legitimate pricing; a
certificate fixes that f), incl-S-odd margin, checkpoint margins
under actual-opt f, rho_needed=ceil/W_all (fraction of all-ideals
weight certified-split witnesses must capture).

Honest ceiling: W_all counts EVERY ideal as certified split;
certified=0.  Margin>0 necessary-not-sufficient; gate is prime
reduction into G_S+2Cl_S at rho>=rho_needed plus Poitou in Lean.
delta_paid=0 regardless.

Friction: density corr term (~4.25 both t here) is the same size as
the margins being priced and was ~3.5 too large at t9; rule --
density B0 never quoted without actual W_all/margin/rho_needed at
same (A,B_taper), S gain separate, checkpoints measured not
extrapolated.
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

FIELDS = {
    10: dict(n=19, B=5, d=64, index=512, ker=2, thr=7,
             s_fin=[2, 3, 3253, 346501, 17594986063, 58665747109],
             A_dens=10.5, Bt_dens=27.5, rd=73.72),
    11: dict(n=21, B=4, d=32, index=1024, ker=4, thr=8,
             s_fin=[2, 3, 1933, 13128136722805800971319222468217],
             A_dens=10.25, Bt_dens=26.25, rd=84.14),
}
CHECKPOINTS = [500, 1000, 2000, 5000, 10000, 20000, 50000, 100000]


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("gp not found (set GP_BIN)")


def ideals(t, b0, include_s_odd=False):
    F = FIELDS[t]; n = F["n"]
    gp = find_gp()
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i));"
            f"forprime(p=3,{b0},my(f=factormod(g,p));"
            "for(i=1,#f[,1],print(p,\",\",poldegree(f[i,1]),\",\",f[i,2])))};"
            "\nmain();\nquit;\n")
    out = subprocess.run([gp, "-q"], input=prog, capture_output=True,
                         text=True, timeout=900)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode}: {out.stderr[:500]}")
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        if p in F["s_fin"] and not (include_s_odd and p != 2):
            continue
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert all(v == n for v in tot.values()), (t, tot)
    assert res, "no ideals parsed (GP output shape drift?)"
    return res


def terms(idls, b0):
    xs, cs = [], []
    for p, fdeg in idls:
        Q = p ** fdeg
        if Q > b0:
            continue
        lQ = math.log(Q); m = 1
        while True:
            coeff = 4.0 * lQ / (Q ** m + 1)
            if coeff < 1e-13 and m > 1:
                break
            xs.append(m * lQ); cs.append(coeff); m += 1
            if m > 200:
                break
    return np.asarray(xs), np.asarray(cs)


def _G(t, A, Bt):
    S = A + 2.0 * Bt
    return np.where((t < 0.0) | (t > S), 0.0,
                    np.where(t < Bt, t / Bt,
                             np.where(t <= A + Bt, 1.0, (S - t) / Bt)))


def f_fast(x, A, Bt):
    x = np.abs(np.asarray(x, dtype=float)); S = A + 2.0 * Bt; hi = S - x
    raw = [np.zeros_like(x), hi, np.full_like(x, Bt), Bt - x,
           np.full_like(x, A + Bt), A + Bt - x, np.full_like(x, S)]
    pts = np.clip(np.sort(np.stack(raw, axis=1), axis=1),
                  0.0, np.maximum(hi, 0.0)[:, None])
    tot = np.zeros_like(x)
    for j in range(pts.shape[1] - 1):
        a, b = pts[:, j], pts[:, j + 1]; m = 0.5 * (a + b)
        tot += (b - a) / 6.0 * (_G(a, A, Bt) * _G(a + x, A, Bt)
                                + 4.0 * _G(m, A, Bt) * _G(m + x, A, Bt)
                                + _G(b, A, Bt) * _G(b + x, A, Bt))
    return np.where(x >= S, 0.0, tot / (A + 2.0 * Bt / 3.0))


def W(ts, A, Bt):
    xs, cs = ts
    return float(np.dot(cs, f_fast(xs, A, Bt)))


def ceiling(t, logD, A, Bt):
    F = FIELDS[t]
    return (logD - F["n"] * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(F["n"], A, Bt) + 4.0 * int_f_inf(A, Bt) / F["d"])


def optimise(t, ts, logD):
    best = None
    def scan(Avals, Btvals):
        nonlocal best
        for A in Avals:
            for Bt in Btvals:
                marg = W(ts, A, Bt) - ceiling(t, logD, A, Bt)
                if best is None or marg > best[0]:
                    best = (marg, A, Bt)
    scan([0, 2, 4, 6, 8, 10, 14, 20], [4, 6, 8, 10, 12, 14, 17, 20, 25, 30])
    for step in (1.0, 0.25, 0.0625):
        _, A0, Bt0 = best
        scan([max(0.0, A0 + step * i) for i in range(-2, 3)],
             [max(0.5, Bt0 + step * i) for i in range(-2, 3)])
    return best


def gmod(t, r, p):
    n = FIELDS[t]["n"]
    if r == 1:
        return (1 + 4 * n) % p
    a = pow(r, n, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def load(t):
    e = json.loads((ROOT / f"drafts/t{t}_selmer_fast_v3.json").read_text())
    F = FIELDS[t]
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["index"], e["descentPrimes"]) == \
        (t, F["n"], F["ker"], F["thr"], F["index"], F["s_fin"]), t
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / F["n"])
    assert abs(rd - F["rd"]) < 0.01, (t, rd)
    return logD, rd


def self_test():
    xs = np.linspace(0.0, 70.0, 1401)
    for (A, Bt) in [(10.5, 27.5), (10.25, 26.25), (0.0, 10.0), (20.0, 4.0)]:
        ref = np.array([f_plateau(float(x), A, Bt) for x in xs])
        assert np.max(np.abs(f_fast(xs, A, Bt) - ref)) < 1e-12, (A, Bt)
    for t in (10, 11):
        F = FIELDS[t]; logD, rd = load(t)
        idls = ideals(t, 200)
        deg1 = {}
        for p, fdeg in idls:
            if fdeg == 1:
                deg1[p] = deg1.get(p, 0) + 1
        for p in range(3, 201):
            if p in F["s_fin"] or any(p % q == 0
                                      for q in range(2, int(p**.5) + 1)):
                continue
            naive = sum(1 for r in range(p) if gmod(t, r, p) == 0)
            assert deg1.get(p, 0) == naive, (t, p, deg1.get(p, 0), naive)
        ts = terms(idls, 200)
        w = W(ts, F["A_dens"], F["Bt_dens"])
        assert 0 < w < ceiling(t, logD, F["A_dens"], F["Bt_dens"])
        ts1 = terms([(p, f) for p, f in idls if f == 1], 200)
        assert W(ts1, F["A_dens"], F["Bt_dens"]) <= w + 1e-12  # deg>=2 drop
        assert W(terms(idls, 100), F["A_dens"], F["Bt_dens"]) <= w + 1e-12
        print(f"RESULT bddf_plateau_actual_t10_t11 self_test_t{t}=1 "
              f"ideals_le200={len(idls)} W_le200={w:.4f} rd={rd:.2f} "
              f"delta_paid=0")
    print("RESULT bddf_plateau_actual_t10_t11 self_test=1 "
          "f_fast_matches_scalar=1 naive_crosscheck=1 mutations_ok=1 "
          "delta_paid=0")
    return 0


def run_t(t, b0):
    F = FIELDS[t]; logD, rd = load(t)
    idls = ideals(t, b0); ts = terms(idls, b0)
    n_id = sum(1 for p, f in idls if p ** f <= b0)
    n_deg1 = sum(1 for p, f in idls if f == 1 and p <= b0)
    A, Bt = F["A_dens"], F["Bt_dens"]
    w, c = W(ts, A, Bt), ceiling(t, logD, A, Bt)
    print(f"RESULT bddf_plateau_actual_t10_t11 t={t} n={F['n']} "
          f"B={F['B']} d={F['d']} rd={rd:.2f} B0={b0} mode=density_opt "
          f"A={A} B_taper={Bt} support={A+2*Bt:.3f} ideals={n_id} "
          f"deg1={n_deg1} W_all={w:.4f} ceil={c:.4f} margin={w-c:.4f} "
          f"rho_needed={c/w:.4f} certified=0 delta_paid=0 grh=1")
    marg, A, Bt = optimise(t, ts, logD)
    w, c = W(ts, A, Bt), ceiling(t, logD, A, Bt)
    assert abs(marg - (w - c)) < 1e-9
    print(f"RESULT bddf_plateau_actual_t10_t11 t={t} n={F['n']} "
          f"B={F['B']} d={F['d']} rd={rd:.2f} B0={b0} mode=actual_opt "
          f"A={A} B_taper={Bt} support={A+2*Bt:.3f} ideals={n_id} "
          f"deg1={n_deg1} W_all={w:.4f} ceil={c:.4f} margin={marg:.4f} "
          f"rho_needed={c/w:.4f} certified=0 delta_paid=0 grh=1")
    idls_s = ideals(t, b0, include_s_odd=True)
    w_s = W(terms(idls_s, b0), A, Bt)
    s_odd = [p for p in F["s_fin"] if p != 2 and p <= b0]
    print(f"RESULT bddf_plateau_actual_t10_t11 t={t} B0={b0} "
          f"mode=actual_opt_incl_S_odd A={A} B_taper={Bt} "
          f"S_odd={','.join(map(str, s_odd))} W_all={w_s:.4f} "
          f"ceil={c:.4f} margin={w_s-c:.4f} rho_needed={c/w_s:.4f} "
          f"S_odd_gain={w_s-w:.4f} p2_omitted=1 certified=0 "
          f"delta_paid=0 grh=1")
    cross = None
    for b0c in CHECKPOINTS:
        if b0c > b0:
            continue
        wc = W(terms(idls, b0c), A, Bt)
        if cross is None and wc > c:
            cross = b0c
        print(f"RESULT bddf_plateau_actual_t10_t11_checkpoint t={t} "
              f"B0={b0c} A={A} B_taper={Bt} W_all={wc:.4f} ceil={c:.4f} "
              f"margin={wc-c:.4f} rho_needed={c/wc:.4f} delta_paid=0")
    return marg, c / w, cross


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=100000)
    ap.add_argument("--t", type=int, choices=[10, 11], default=None)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    rows = {}
    for t in ([a.t] if a.t else [10, 11]):
        rows[t] = run_t(t, a.b0)
    if len(rows) == 2:
        print(f"RESULT bddf_plateau_actual_t10_t11_summary B0={a.b0} "
              f"t10_margin={rows[10][0]:.4f} t10_rho_needed={rows[10][1]:.4f} "
              f"t10_cross_B0={rows[10][2]} t11_margin={rows[11][0]:.4f} "
              f"t11_rho_needed={rows[11][1]:.4f} t11_cross_B0={rows[11][2]} "
              f"certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
