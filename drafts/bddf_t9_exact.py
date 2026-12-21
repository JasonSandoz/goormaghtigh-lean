#!/usr/bin/env python3
"""Exact BDDF/Miller ceiling for t9 delta_class<=2 (DELTA ONLY).

Putative unramified L/K of degree d=2^(B+1)=8 (B=thr-kerDimUpper=6-4=2).
Hughes/BDDF-sec5 explicit-formula ceiling, formula as given in task:
  W = sum_{split p} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q),  Q=Np
  W <= log|D_K| - n(gamma+log(4pi)) - 2 + int_0^inf (1-f) H dx + pole/d
  H(x) = n/sinh(x) + r1/(1+cosh(x)),  n=17, r1=1, pole = 4 int_0^inf f.
f = autocorrelation of G supported on [0,L], bins width h=0.25,
f(kh)=R_k/R_0, R_k=sum_i g_i g_{i+k}, piecewise linear, f(0)=1, B0=e^L.

W computed EXACTLY (discrete sum) assuming ALL degree-1 prime ideals
Q<=B0 split/certified: a_p = #{roots of g mod p} (index=256, so Dedekind
applies at odd p; p=2 totally ramified, a_2=1). Root counts via PARI
factormod subprocess. This is an optimistic upper bound on certifiable W:
margin>0 at B0 is necessary, not sufficient (prime reduction still owed).
Degree>1 prime ideals omitted from headline W (positive bonus reported
separately); S-prime contribution reported as sensitivity.

Optimisation over g is exact: margin = const + Rayleigh quotient of
M = A - (2h/d) J, A_ii=c_0, A_{i,i+k}=c_k/2, c_k=w_k+u_k (k>=1), c_0=w_0,
where W=sum w_k f_k and int(1-f)H = sum_{k>=1} u_k(1-f_k)+tail.
Optimum = largest eigenvalue; g = eigenvector (positivity checked).

Flags: the -2 constant is as given; Hughes had r1=2, so if it is -r1
the t9 ceiling rises by 1 (sensitivity printed). delta_paid=0 always:
this prices B0, it does not certify any prime splitting.

Friction: pasted BDDF brief had rd~36-41 (exact 63.48) and stripped
formulas; constants here recomputed from export fieldDisc and the
Hughes ceiling transcribed in the task. Rule: B0 priced from exact
disc + discrete prime sum, never from scaling-law estimates.
"""
import json, math, re, shutil, subprocess, sys
from pathlib import Path

import numpy as np
from scipy.integrate import quad

ROOT = Path(__file__).resolve().parent.parent
H_BIN = 0.25
L_GRID = [6.0 + 0.25 * i for i in range(33)]  # 6.00 .. 14.00


def Hfun(x, n, r1):
    if x > 1.0:
        e = math.exp(-x)
        return n * 2 * e / (1 - e * e) + r1 * 2 * e / (1 + e) ** 2
    return n / math.sinh(x) + r1 / (1 + math.cosh(x))


def gp_path():
    p = shutil.which("gp")
    if p:
        return p
    cand = Path.home() / "miniforge3/envs/sage/bin/gp"
    if cand.exists():
        return str(cand)
    raise SystemExit("RESULT bddf_t9_exact fail=no_gp delta_paid=0")


def prime_data(bound):
    """Return list of (p, a_p, [factor degrees >1]) for p<=bound, a_p>0 or degs."""
    script = (
        "g=x^17+4*sum(i=0,16,x^i);"
        f"forprime(p=2,{bound}, f=factormod(g,p);"
        " a=sum(i=1,#f[,1],poldegree(f[i,1])==1);"
        " v=[]; for(i=1,#f[,1], if(poldegree(f[i,1])>1, v=concat(v,poldegree(f[i,1]))));"
        " if(a>0||#v>0, print(p,\" \",a,\" \",v))); quit;"
    )
    out = subprocess.check_output([gp_path(), "-q"], input=script.encode(),
                                  timeout=900).decode()
    rows = []
    for line in out.splitlines():
        nums = [int(t) for t in re.findall(r"-?\d+", line)]
        if len(nums) >= 2:
            rows.append((nums[0], nums[1], nums[2:]))
    return rows


def main():
    exp = json.loads((ROOT / "drafts/t9_selmer_fast_v3.json").read_text())
    n = exp["degree"]; thr = exp["threshold"]; ku = exp["kerDimUpper"]
    B = thr - ku; d = 2 ** (B + 1); r1 = 1
    assert (n, thr, ku, B, d, exp["index"]) == (17, 6, 4, 2, 8, 256)
    logD = math.log(abs(int(exp["fieldDisc"])))
    rd = math.exp(logD / n)
    D0 = logD - n * (np.euler_gamma + math.log(4 * math.pi)) - 2
    Lmax = max(L_GRID); K = int(round(Lmax / H_BIN))
    bound = int(math.exp(Lmax))
    rows = prime_data(bound)
    print(f"t9 n={n} B={B} d={d} rd={rd:.4f} logD={logD:.6f} D0={D0:.6f} "
          f"primes_scanned<={bound} with_deg1={sum(1 for _,a,_ in rows if a>0)}")

    # w_k: W = sum_k w_k f_k, f piecewise linear on lag grid
    w = np.zeros(K + 1)
    for p, a, _ in rows:
        if a == 0:
            continue
        lp = math.log(p); m = 1
        while m * lp <= Lmax:
            x = m * lp; coef = a * 4 * lp / (p ** m + 1)
            k = int(math.floor(x / H_BIN)); frac = x / H_BIN - k
            w[k] += coef * (1 - frac)
            if k + 1 <= K:
                w[k + 1] += coef * frac
            m += 1
    # u_k = int hat_k(x) H(x) dx, k>=1
    u = np.zeros(K + 1)
    for k in range(1, K + 1):
        u[k], _ = quad(lambda x: (1 - abs(x - k * H_BIN) / H_BIN) * Hfun(x, n, r1),
                       (k - 1) * H_BIN, (k + 1) * H_BIN,
                       points=[k * H_BIN], limit=200)

    results = []
    for L in L_GRID:
        N = int(round(L / H_BIN))
        c = w[:N] + u[:N]; c[0] = w[0]
        tail, _ = quad(lambda x: Hfun(x, n, r1), L, np.inf, limit=200)
        const = -D0 - tail - u[1:N].sum()
        M = np.full((N, N), -2 * H_BIN / d)
        for i in range(N):
            M[i, i] += c[0]
            for k in range(1, N - i):
                M[i, i + k] += c[k] / 2
                M[i + k, i] += c[k] / 2
        evals, evecs = np.linalg.eigh(M)
        g = evecs[:, -1]
        if g[np.argmax(np.abs(g))] < 0:
            g = -g
        R = np.array([np.dot(g[:N - k], g[k:]) for k in range(N)])
        f = R / R[0]
        pole = 2 * H_BIN * g.sum() ** 2 / R[0]
        W = float(w[:N] @ f)
        IH = float(u[1:N] @ (1 - f[1:]) + tail)
        ceiling = D0 + IH + pole / d
        margin = W - ceiling
        # exactness check: Rayleigh form must reproduce direct margin
        assert abs(margin - (const + evals[-1])) < 1e-8, (L, margin, const + evals[-1])
        assert abs(f[0] - 1) < 1e-12
        results.append(dict(L=L, B0=math.exp(L), margin=margin, W=W,
                            ceiling=ceiling, pole=pole, IH=IH, f=f, g=g))
        print(f"L={L:.2f} B0={math.exp(L):.0f} margin={margin:+.4f} W={W:.4f} "
              f"ceiling={ceiling:.4f} pole={pole:.3f} intH={IH:.3f} "
              f"g_min={g.min():+.4f} g_max={g.max():.4f}")

    cross = next((r for r in results if r["margin"] > 0), None)
    prev = results[results.index(cross) - 1] if cross and results.index(cross) else None
    if cross and prev:
        # linear interpolation of margin in L for B0 estimate
        frac = -prev["margin"] / (cross["margin"] - prev["margin"])
        Lstar = prev["L"] + frac * (cross["L"] - prev["L"])
    elif cross:
        Lstar = cross["L"]
    else:
        Lstar = float("inf")

    # sensitivities at crossing f: degree>1 bonus, S-prime W share
    bonus = s_share = 0.0
    if cross:
        f = cross["f"]; L = cross["L"]
        def fval(x):
            if x >= L:
                return 0.0
            k = int(math.floor(x / H_BIN)); fr = x / H_BIN - k
            fk = f[k] if k < len(f) else 0.0
            fk1 = f[k + 1] if k + 1 < len(f) else 0.0
            return fk * (1 - fr) + fk1 * fr
        S = set(exp["descentPrimes"])
        for p, a, degs in rows:
            lp = math.log(p)
            for fd in degs:
                Q = p ** fd
                if Q > math.exp(L):
                    continue
                m = 1
                while m * fd * lp <= L:
                    bonus += 4 * fd * lp / (Q ** m + 1) * fval(m * fd * lp)
                    m += 1
            if p in S and a:
                m = 1
                while m * lp <= L:
                    s_share += a * 4 * lp / (p ** m + 1) * fval(m * lp)
                    m += 1
    print(f"RESULT bddf_t9_exact t=9 n=17 B=2 d=8 rd={rd:.2f} D0={D0:.4f} "
          f"L_star={Lstar:.3f} B0_star={math.exp(Lstar):.3g} "
          f"first_pos_L={cross['L'] if cross else -1} "
          f"first_pos_B0={cross['B0']:.0f} margin={cross['margin']:+.4f} "
          f"W={cross['W']:.4f} ceiling={cross['ceiling']:.4f} "
          f"prev_margin={prev['margin']:+.4f} deg_gt1_bonus={bonus:.4f} "
          f"S_prime_W={s_share:.4f} minus2_flag=1 margin_if_minus_r1={cross['margin']-1:+.4f} "
          f"all_deg1_split_assumed=1 delta_paid=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
