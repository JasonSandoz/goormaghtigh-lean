#!/usr/bin/env python3
"""BDDF t12 plateau ACTUAL prime-ideal sum at large B0 (delta only).

Large-B0 companion to drafts/bddf_plateau_actual_t12.py (default
B0=500000 there; this file defaults B0=3000000 and streams GP output
instead of storing every factorisation, for the memory-tight VM).

t=12: K=Q[z]/(g24), g24=z^23+4(z^22+...+1), n=23, r1=1,
kerDimUpper=7, threshold 9, honest slack B=2, d=2^(B+1)=8,
index [O_K:Z[z]]=2048, rd=94.70, clgpOrder=1 (GRH ambient).
delta_class<=2 OPEN; delta_paid=0, GRH label whole.

Ceiling (exact constants, -r1=-1 not Hughes -2):
  W <= log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + (4 int f)/d,
  H = n/sinh(x) + 1/(1+cosh(x)),
  W = sum_{split p} sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ), Q=Np,
f = Hughes autocorrelation of trapezoidal plateau G (rise B_taper,
plateau A, fall B_taper; f(0)=1, support A+2*B_taper), from
drafts/bddf_plateau.py.  Density optimum was A=10.000, B_taper=21.125
pricing B0=1.354e5 at rho=1 -- density pricing proved far too
optimistic at t9 (actual margin -10.01 at its density B0), so here
W is ACTUAL: every prime ideal norm<=B0 (distinct factormod factors,
all residue degrees; index a 2-power so Dedekind applies at odd p;
degree checksum sum f*e=23 asserted per prime, parsed prime count
asserted against sieve) counted as if certified split.  W_all is an
upper envelope for any certified subset: margin<0 kills plateau at
that B0 for every subset; margin>=0 only prices the witness lane via
rho_needed = ceiling/W_all (fraction of weight alpha witnesses into
G_S+2Cl_S must capture).  No prime is certified here; certified=0.

S handling (mirrors bddf_plateau_actual_t9.py): headline EXCLUDES
descent primes S_fin={2,3,131,1093,1677323,30156950740058633}
(skip-safe, contributions >=0).  A separate labelled mode adds odd
S prime ideals <=B0 (p=2 omitted, 2|index): legitimate only if G_S
contains the S prime ideals by construction -- that definition is
load-bearing and must be pinned before quoting incl-S margins.
NOTE: bddf_plateau_actual_t12.py ideals() includes S (and p=2 norm-2)
in its headline; numbers here are not directly comparable to it
without the incl-S row.

Modes at B0: density_opt (A,B_taper)=(10,21.125); actual_opt
grid-maximising actual excl-S margin (logQ-binned W for grid, exact
unbinned W reported; choosing f after seeing prime data is legitimate
pricing, a certificate would fix that f); incl_S_odd at actual_opt
params; checkpoints at actual_opt params via per-ideal contribution
prefix sums; tent S=sqrt(d)logB0 comparison on same ideals.

Usage: python3 drafts/bddf_plateau_actual_t12_large.py [--b0 3000000]
       python3 drafts/bddf_plateau_actual_t12_large.py --self-test
No git/Lean/heavy CAS dispatch.  RESULT lines, summary last.
Friction: density B0 assumed rho=1 + average root counts, and the
500k script stored all factorisations + included S silently; rule:
large-B0 plateau claims stream GP, state (A,B_taper,S-inclusion,
rho_needed,W_all,ceiling,margin) whole, never density B0 calibrated.
"""
import argparse, json, math, os, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

EXPORT = ROOT / "drafts" / "t12_selmer_fast_v3.json"
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
N, BSLACK, D, R1 = 23, 2, 8, 1
A_DENS, BT_DENS = 10.000, 21.125   # bddf_plateau t12 density optimum
CHECKPOINTS = [100000, 135400, 250000, 500000, 1000000, 2000000, 3000000]


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT bddf_plateau_actual_t12_large fail=no_gp "
                     "delta_paid=0")


def pi_count(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return sum(bs)


def ideals(b0):
    """Stream GP factormod g24 mod p, odd p<=b0.

    Returns (excl, s_odd, n_primes, deg1_excl): lists of (Q, logQ)
    prime ideals norm<=b0, headline excl-S and odd-S separately, plus
    excl-S degree-1 count.  Degree checksum sum f*e=23 per prime;
    parsed count asserted vs pi(b0)-1 (odd)."""
    gp = gp_path()
    prog = ("main()={my(g=x^23+4*sum(i=0,22,x^i));"
            f"forprime(p=3,{b0},my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print())};\nmain();\nquit;\n")
    proc = subprocess.Popen([gp, "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(prog)
    proc.stdin.close()
    excl, s_odd, n_primes, last_p, deg1_excl = [], [], 0, 0, 0
    s_set = set(S_FIN)
    for line in proc.stdout:
        line = line.strip()
        if ":" not in line:
            continue
        ps, degs = line.split(":", 1)
        p = int(ps)
        assert p > last_p, (p, last_p)   # forprime increasing, no dupes
        last_p = p
        n_primes += 1
        tot = 0
        lp = math.log(p)
        for x in degs.strip().strip("[]").split(","):
            if not x.strip():
                continue
            fdeg, exp = (int(v) for v in x.split("^"))
            tot += fdeg * exp
            q = p ** fdeg
            if q <= b0:
                if p in s_set:
                    s_odd.append((q, fdeg * lp))
                else:
                    excl.append((q, fdeg * lp))
                    deg1_excl += (fdeg == 1)
        assert tot == N, (p, tot)
    rc = proc.wait()
    assert rc == 0, rc
    expect = pi_count(b0) - 1            # odd primes only
    assert n_primes == expect, (n_primes, expect)
    assert excl, "no ideals parsed (GP output shape drift?)"
    excl.sort()
    s_odd.sort()
    return excl, s_odd, n_primes, deg1_excl


def contrib(q, lq, A, Bt):
    """Per-ideal W contribution sum_m 4logQ/(Q^m+1) f(m logQ)."""
    supp = A + 2 * Bt
    tot, m = 0.0, 1
    while m * lq < supp:
        coeff = 4.0 * lq / (q ** m + 1)
        if coeff > 1e-13:
            tot += coeff * f_plateau(m * lq, A, Bt)
        elif m > 2:
            break
        m += 1
    return tot


def w_exact(idls, A, Bt):
    return sum(contrib(q, lq, A, Bt) for q, lq in idls)


def ceiling(logD, A, Bt):
    D0 = logD - N * (GAMMA + math.log(4 * math.pi)) - R1
    hint = h_integral(N, A, Bt)
    pole = 4.0 * int_f_inf(A, Bt) / D
    return D0 + hint + pole, D0, hint, pole


def binned_weights(idls, width=0.02):
    """[(x, weight)] W ~= sum weight*f(x), all m folded; q<=2000 exact.
    Grid search only; reported W exact."""
    bins, exact = {}, []
    for q, lq in idls:
        m = 1
        while m * lq <= 90:
            x = m * lq
            wt = 4.0 * lq / (q ** m + 1)
            if wt < 1e-10 and m > 3:
                break
            m += 1
            if q <= 2000:
                exact.append((x, wt))
            else:
                k = int(x / width)
                bins[k] = bins.get(k, 0.0) + wt
    return exact + [((k + 0.5) * width, w) for k, w in sorted(bins.items())]


def optimise_actual(idls, logD):
    bw = binned_weights(idls)
    best = None

    def scan(Avals, Bvals):
        nonlocal best
        for A in Avals:
            for Bt in Bvals:
                supp = A + 2 * Bt
                w = sum(wt * f_plateau(x, A, Bt) for x, wt in bw
                        if x < supp)
                marg = w - ceiling(logD, A, Bt)[0]
                if best is None or marg > best[0]:
                    best = (marg, A, Bt)
    scan([2.0 * i for i in range(16)],
         [2.0, 4.0, 6.0, 8.0, 10.0, 13.0, 16.0, 20.0, 25.0, 30.0, 40.0])
    for step in (0.5, 0.125):
        _, A0, B0 = best
        scan([max(0.0, A0 + step * i) for i in range(-4, 5)],
             [max(0.5, B0 + step * i) for i in range(-4, 5)])
    return best[1], best[2]


def prefix_w(idls, A, Bt, checkpoints):
    """W_all at each checkpoint, one pass (idls sorted by Q)."""
    out, tot, i = {}, 0.0, 0
    for cp in sorted(checkpoints):
        while i < len(idls) and idls[i][0] <= cp:
            tot += contrib(idls[i][0], idls[i][1], A, Bt)
            i += 1
        out[cp] = tot
    return out


def gmod(r, p):
    if r == 1:
        return 93 % p
    a = pow(r, 23, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["clgpOrder"], e["index"], e["descentPrimes"]) == \
        (12, 23, 7, 9, 1, 2048, S_FIN)
    assert e["threshold"] - e["kerDimUpper"] == BSLACK
    logD = math.log(abs(int(e["fieldDisc"])))
    return logD, math.exp(logD / N)


def self_test():
    logD, rd = load_export()
    assert abs(rd - 94.70) < 0.01
    assert abs(f_plateau(0.0, A_DENS, BT_DENS) - 1.0) < 1e-12
    assert f_plateau(A_DENS + 2 * BT_DENS, A_DENS, BT_DENS) == 0.0
    excl, s_odd, npr, _deg1 = ideals(2000)
    # naive degree-1 root counts p<=200, excl S (3,131 in range)
    deg1 = {}
    for q, lq in excl:
        if abs(lq - math.log(q)) < 1e-12:      # f=1 iff logQ=log q
            deg1[q] = deg1.get(q, 0) + 1
    for p in range(3, 201):
        if p in S_FIN or any(p % k == 0 for k in range(2, int(p ** .5) + 1)):
            continue
        naive = sum(1 for r in range(p) if gmod(r, p) == 0)
        assert deg1.get(p, 0) == naive, (p, deg1.get(p, 0), naive)
    def is_s_power(q):
        return any(q == p ** round(math.log(q) / math.log(p))
                   for p in (3, 131, 1093))
    assert s_odd and all(is_s_power(q) for q, _ in s_odd)
    w = w_exact(excl, A_DENS, BT_DENS)
    c, D0, hint, pole = ceiling(logD, A_DENS, BT_DENS)
    assert 0 < w < c                       # no crossing by 2000
    bw = binned_weights(excl)
    supp = A_DENS + 2 * BT_DENS
    wb = sum(wt * f_plateau(x, A_DENS, BT_DENS) for x, wt in bw
             if x < supp)
    assert abs(wb - w) < 0.05, (wb, w)
    # mutations: dropping ideals lowers W; incl-S raises W; -2 shifts
    # ceiling by exactly 1; prefix checkpoints monotone + endpoint=W
    assert w_exact(excl[:10], A_DENS, BT_DENS) < w
    assert w_exact(excl + s_odd, A_DENS, BT_DENS) > w
    assert abs((D0 - 1 + hint + pole) - (c - 1)) < 1e-12
    pw = prefix_w(excl, A_DENS, BT_DENS, [200, 2000])
    assert 0 < pw[200] < pw[2000] and abs(pw[2000] - w) < 1e-9
    print(f"RESULT bddf_plateau_actual_t12_large self_test=1 "
          f"primes_le2000={npr} ideals_exclS={len(excl)} "
          f"s_odd_ideals={len(s_odd)} W_all_2000={w:.4f} "
          f"ceiling={c:.4f} margin={w-c:.4f} bin_err={abs(wb-w):.4f} "
          f"naive_crosscheck=1 mutations_ok=1 rd={rd:.2f} delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=3000000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    t0 = time.time()
    logD, rd = load_export()
    excl, s_odd, npr, deg1 = ideals(a.b0)
    t_gp = time.time() - t0
    rows = {}
    for name, (A, Bt) in [("density_opt", (A_DENS, BT_DENS)),
                          ("actual_opt", optimise_actual(excl, logD))]:
        w = w_exact(excl, A, Bt)
        c, D0, hint, pole = ceiling(logD, A, Bt)
        rows[name] = (A, Bt, w, c, w - c)
        print(f"RESULT bddf_plateau_actual_t12_large t=12 n=23 B=2 d=8 "
              f"rd={rd:.2f} logD={logD:.3f} B0={a.b0} mode={name} "
              f"A={A:.3f} B_taper={Bt:.3f} support={A+2*Bt:.2f} "
              f"primes={npr} ideals_exclS={len(excl)} deg1={deg1} "
              f"W_all={w:.4f} ceil={c:.4f} margin={w-c:.4f} "
              f"rho_needed={c/w:.4f} pole={pole:.4f} h_int={hint:.4f} "
              f"S_excluded=1 certified=0 delta_paid=0 grh=1", flush=True)
    A, Bt, w, c, marg = rows["actual_opt"]
    w_s_gain = w_exact(s_odd, A, Bt)
    w_s = w + w_s_gain
    print(f"RESULT bddf_plateau_actual_t12_large t=12 B0={a.b0} "
          f"mode=actual_opt_incl_S_odd A={A:.3f} B_taper={Bt:.3f} "
          f"s_odd_ideals={len(s_odd)} W_all={w_s:.4f} ceil={c:.4f} "
          f"margin={w_s-c:.4f} rho_needed={c/w_s:.4f} "
          f"S_odd_gain={w_s_gain:.4f} p2_omitted=1 "
          f"gs_contains_S_unpinned=1 certified=0 delta_paid=0 grh=1")
    cps = [cp for cp in CHECKPOINTS if cp < a.b0] + [a.b0]
    pw = prefix_w(excl, A, Bt, cps)
    cross = next((cp for cp in cps if pw[cp] >= c), None)
    for cp in cps:
        print(f"RESULT bddf_plateau_actual_t12_large_checkpoint B0={cp} "
              f"A={A:.3f} B_taper={Bt:.3f} W_all={pw[cp]:.4f} "
              f"ceil={c:.4f} margin={pw[cp]-c:.4f} "
              f"rho_needed={c/pw[cp]:.4f} delta_paid=0")
    # slope over last checkpoint interval -> labelled extrapolation
    if len(cps) >= 2 and cps[-1] > cps[-2]:
        slope = (pw[cps[-1]] - pw[cps[-2]]) / math.log(cps[-1] / cps[-2])
    else:
        slope = float("nan")
    if marg >= 0:
        cross_est = f"crossed_by={cross}"
    elif slope > 0:
        cross_est = (f"extrap_cross_B0="
                     f"{a.b0 * math.exp(-marg / slope):.4g}")
    else:
        cross_est = "extrap_cross_B0=none"
    # tent support-optimised, same excl-S ideals, comparison
    S = math.sqrt(D) * math.log(a.b0)
    wt = 0.0
    for q, lq in excl:
        m = 1
        while m * lq < S:
            wt += 4.0 * lq / (q ** m + 1) * max(0.0, 1.0 - m * lq / S)
            m += 1
    # tent ceiling: D0 + H-int(tent) + 2S/d, H-int by Simpson panels
    def g(x):
        if x == 0.0:
            return N / S
        return (1 - max(0.0, 1.0 - x / S)) * (
            N / math.sinh(x) + R1 / (1.0 + math.cosh(x)))
    hint_t = 0.0
    for lo, hi in [(0.0, 1.0), (1.0, 4.0), (4.0, 16.0), (16.0, 64.0)]:
        nn, h = 400, (hi - lo) / 400
        ssum = g(lo) + g(hi)
        for i in range(1, nn):
            ssum += (4 if i % 2 else 2) * g(lo + i * h)
        hint_t += ssum * h / 3.0
    ct = (logD - N * (GAMMA + math.log(4 * math.pi)) - R1
          + hint_t + 2 * S / D)
    print(f"RESULT bddf_plateau_actual_t12_large_summary B0={a.b0} "
          f"density_margin={rows['density_opt'][4]:.4f} "
          f"actual_margin={marg:.4f} actual_rho_needed={c/w:.4f} "
          f"inclS_margin={w_s-c:.4f} inclS_rho_needed={c/w_s:.4f} "
          f"cross_checkpoint={cross} slope_last={slope:.3f} "
          f"{cross_est} tent_opt_margin={wt-ct:.4f} "
          f"plateau_gain_margin={marg-(wt-ct):.4f} "
          f"gp_elapsed_s={t_gp:.1f} total_elapsed_s={time.time()-t0:.1f} "
          f"certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
