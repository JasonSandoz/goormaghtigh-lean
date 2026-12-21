#!/usr/bin/env python3
"""Actual plateau-f prime-ideal weight sum for t9, norm <= 5000 (BDDF).

DELTA ONLY.  t=9: K=Q[z]/(g18), g18=z^17+4(z^16+...+1), n=17, r1=1,
kerDimUpper=4, threshold 6, slack B=2, forbidden unramified degree
d=2^(B+1)=8, index [O_K:Z[z]]=256, rd=63.48.  delta_class<=2 OPEN;
delta_paid=0, GRH label whole.

Plateau test function from drafts/bddf_plateau.py (Hughes autocorrelation
of trapezoidal G, rise B_taper / plateau A / fall B_taper, f(0)=1,
support A+2*B_taper; density optimum A=6.125, B_taper=13.375 priced
B0~729 at rho=1).  Here W is ACTUAL, not density:

  W_all(A,Bt,B0) = sum_{prime ideals p, Np<=B0, p not above S_fin}
                   sum_{m>=1} 4 log(Np)/(Np^m+1) * f(m log Np),

all residue degrees (distinct factormod factors; index is a 2-power so
Dedekind applies at odd p; S_fin={2,3,71,131,9311,32939,548201}
excluded skip-safe, contributions >=0).  A separate labelled mode
adds odd S primes (3,71,131; Dedekind-valid, p=2 omitted since
2|index): legitimate only if G_S contains the S prime ideals by
construction -- that inclusion is load-bearing (gain ~3.98).  Ceiling (exact constants,
-r1=-1 not -2):
  ceil = log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + 4 int f / d,
  H = n/sinh x + 1/(1+cosh x).

Reported: (i) margin at the density-optimal (A,Bt); (ii) margin
re-optimised over (A,Bt) for the actual sum at B0=5000 (valid pricing:
the explicit-formula inequality holds for every autocorrelation f, so
choosing f after seeing the prime data is legitimate; a certificate
would then fix that f); (iii) rho_needed = ceil/W_all, the fraction of
the all-ideals weight that certified-split witnesses must capture for
BDDF to close t9 at this B0; (iv) checkpoint margins.

Honest ceiling: W_all counts EVERY prime ideal <=B0 as if certified
split.  No alpha witnesses here, certified=0.  Margin>0 is
necessary-not-sufficient; the real gate is certifying >= rho_needed of
the weight (prime reduction into G_S+2Cl_S(K)), plus Poitou in Lean.

Friction: density W replaces r_p by average 1 and deg>=2 by expected
counts; margin being priced is O(1), same size as Chebotarev
fluctuation -- actual sum to B0=5000 is seconds of factormod, so price
from it.  Rule: BDDF B0 quotes carry (A,B_taper,rho_needed,W model).
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

EXPORT = ROOT / "drafts" / "t9_selmer_fast_v3.json"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
N, B, D = 17, 2, 8
A_DENS, BT_DENS = 6.125, 13.375   # bddf_plateau.py density optimum t9

def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("gp not found (set GP_BIN)")

def ideals(b0, include_s_odd=False):
    """[(p, f)] distinct prime ideals above odd p<=b0, p not in S_fin,
    norm p^f<=b0 kept by caller.  Degree checksum sum f*e = 17."""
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
    """(x=m log Q, coeff=4 log Q/(Q^m+1)) for ideals norm Q<=b0."""
    ts = []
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
            ts.append((m * lQ, coeff))
            m += 1
            if m > 200:
                break
    return ts

def W(ts, A, Bt):
    S = A + 2 * Bt
    return sum(c * f_plateau(x, A, Bt) for x, c in ts if x < S)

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
    for step in (1.0, 0.25):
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
    ap.add_argument("--b0", type=int, default=5000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["index"],
            e["descentPrimes"]) == (9, 17, 4, 256, S_FIN)
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / N)
    if a.self_test:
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
        assert abs(rd - 63.48) < 0.01
        print(f"RESULT bddf_plateau_actual_t9 self_test=1 "
              f"ideals_le200={len(idls)} W_le200={w:.4f} "
              f"naive_crosscheck=1 rd={rd:.2f} delta_paid=0")
        return 0
    idls = ideals(a.b0)
    ts = terms(idls, a.b0)
    n_id = sum(1 for p, f in idls if p ** f <= a.b0)
    n_deg1 = sum(1 for p, f in idls if f == 1 and p <= a.b0)
    for label, (A, Bt) in [("density_opt", (A_DENS, BT_DENS))]:
        w, c = W(ts, A, Bt), ceiling(logD, A, Bt)
        print(f"RESULT bddf_plateau_actual_t9 t=9 n=17 B=2 d=8 B0={a.b0} "
              f"mode={label} A={A} B_taper={Bt} support={A+2*Bt:.3f} "
              f"ideals={n_id} deg1={n_deg1} W_all={w:.4f} ceil={c:.4f} "
              f"margin={w-c:.4f} rho_needed={c/w:.4f} rd={rd:.2f} "
              f"certified=0 delta_paid=0 grh=1")
    marg, A, Bt = optimise(ts, logD)
    w, c = W(ts, A, Bt), ceiling(logD, A, Bt)
    assert abs(marg - (w - c)) < 1e-9
    print(f"RESULT bddf_plateau_actual_t9 t=9 n=17 B=2 d=8 B0={a.b0} "
          f"mode=actual_opt A={A} B_taper={Bt} support={A+2*Bt:.3f} "
          f"ideals={n_id} deg1={n_deg1} W_all={w:.4f} ceil={c:.4f} "
          f"margin={marg:.4f} rho_needed={c/w:.4f} rd={rd:.2f} "
          f"certified=0 delta_paid=0 grh=1")
    idls_s = ideals(a.b0, include_s_odd=True)
    ts_s = terms(idls_s, a.b0)
    w_s = W(ts_s, A, Bt)
    print(f"RESULT bddf_plateau_actual_t9 t=9 B0={a.b0} "
          f"mode=actual_opt_incl_S_odd A={A} B_taper={Bt} "
          f"W_all={w_s:.4f} ceil={c:.4f} margin={w_s-c:.4f} "
          f"rho_needed={c/w_s:.4f} S_odd_gain={w_s-w:.4f} "
          f"p2_omitted=1 certified=0 delta_paid=0 grh=1")
    for b0c in [500, 729, 1000, 2000, 5000]:
        if b0c > a.b0:
            continue
        tsc = terms(idls, b0c)
        wc = W(tsc, A, Bt)
        print(f"RESULT bddf_plateau_actual_t9_checkpoint B0={b0c} "
              f"A={A} B_taper={Bt} W_all={wc:.4f} ceil={c:.4f} "
              f"margin={wc-c:.4f} rho_needed={c/wc:.4f} delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
