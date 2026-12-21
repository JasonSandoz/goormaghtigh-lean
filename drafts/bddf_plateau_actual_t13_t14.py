#!/usr/bin/env python3
"""BDDF plateau ACTUAL prime-ideal sums for C13 (t=13) and t14 (delta only).

Companion to bddf_plateau_actual_t9_large.py / _t12_large.py, same
exact ceiling (Hughes/BDDF S5, -r1=-1, r1=1):
  W <= log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + (4 int f)/d,
  H = n/sinh(x) + 1/(1+cosh(x)),
  W = sum_{split p} sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ), Q=Np,
f = plateau autocorrelation (bddf_plateau.py), (A,B_taper) grid-
maximised on the ACTUAL excl-S margin (binned grid, exact W reported;
a certificate would fix that f).  W_all counts every prime ideal
norm<=B0 as if certified split: upper envelope, margin<0 kills
plateau at that B0 for every certified subset, margin>=0 prices the
witness lane via rho_needed=ceiling/W_all.  certified=0 here.

Fields (exports asserted, honest B=threshold-kerDimUpper):
  C13 t=13 n=25 kerDimUpper=2 thr=10 B=8 d=512 rd=67.36
      index=1101824=2^12*269, S_fin=[2,3,538073,1167482317,
      3456875449,140841385373621] (c13_selmer_export.json)
  t14 t=14 n=27 kerDimUpper=6 thr=11 B=5 d=64 rd=116.18
      index=8192=2^13, S_fin=[2,3,487,48779677,172948729,
      125247914016097,1659235422904441] (t14_selmer_fast_v3.json)
g_{2t}=x^(2t-1)+4*sum_{i=0}^{2t-2} x^i.  Dedekind via factormod is
valid only at p not dividing index: odd p all valid at t14; at C13
p=269 is EXCLUDED from both sums (skip-safe, contributions >=0;
269 is the omitted model-bad prime, not in S_fin).  Degree checksum
sum f*e=n asserted per prime, parsed count vs sieve.

S handling: headline EXCLUDES S_fin (skip-safe).  Labelled incl_S_odd
adds odd S ideals norm<=B0 (p=2 omitted, 2|index; S primes >B0
omitted, so W_S is a lower bound): legitimate since G_S contains S
classes in Cl_S quotient (bddf_gs_definition.py pin, L=Cl_S
quotient required in every quote).  Excl-S margin is the
conservative headline regardless.

Usage: python3 drafts/bddf_plateau_actual_t13_t14.py [--b0 1000000]
       [--t 13|14] [--self-test]
No git/Lean/heavy CAS dispatch.  RESULT lines, summary last.
Friction: index is not always a 2-power (C13 has factor 269);
rule: Dedekind factormod sums exclude every p|index explicitly and
count them, never assume index=2^k from sibling fields.
"""
import argparse, json, math, os, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

FIELDS = {
    13: dict(export="c13_selmer_export.json", n=25, ker=2, thr=10,
             index=1101824, rd=67.36,
             s_fin=[2, 3, 538073, 1167482317, 3456875449,
                    140841385373621]),
    14: dict(export="t14_selmer_fast_v3.json", n=27, ker=6, thr=11,
             index=8192, rd=116.18,
             s_fin=[2, 3, 487, 48779677, 172948729,
                    125247914016097, 1659235422904441]),
}
CHECKPOINTS = [10000, 50000, 100000, 250000, 500000, 1000000]


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT bddf_plateau_actual_t13_t14 fail=no_gp "
                     "delta_paid=0")


def pi_count(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return sum(bs)


def load_field(t):
    cfg = FIELDS[t]
    e = json.loads((ROOT / "drafts" / cfg["export"]).read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["index"], e["descentPrimes"]) == \
        (t, cfg["n"], cfg["ker"], cfg["thr"], cfg["index"],
         cfg["s_fin"]), t
    B = cfg["thr"] - cfg["ker"]
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / cfg["n"])
    assert abs(rd - cfg["rd"]) < 0.01, (t, rd)
    return cfg, B, 2 ** (B + 1), logD, rd


def ideals(t, cfg, b0):
    """Stream GP factormod g_{2t} mod p, odd p<=b0, p not | index.
    Returns (excl, s_odd, n_primes, deg1_excl, n_skipped_index)."""
    n = cfg["n"]
    gp = gp_path()
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i));"
            f"forprime(p=3,{b0},my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print())};\nmain();\nquit;\n")
    proc = subprocess.Popen([gp, "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(prog)
    proc.stdin.close()
    excl, s_odd, n_primes, last_p, deg1, skipped = [], [], 0, 0, 0, 0
    s_set = set(cfg["s_fin"])
    for line in proc.stdout:
        line = line.strip()
        if ":" not in line:
            continue
        ps, degs = line.split(":", 1)
        p = int(ps)
        assert p > last_p
        last_p = p
        n_primes += 1
        tot, lp, rows = 0, math.log(p), []
        for x in degs.strip().strip("[]").split(","):
            if not x.strip():
                continue
            fdeg, exp = (int(v) for v in x.split("^"))
            tot += fdeg * exp
            rows.append((fdeg, p ** fdeg))
        assert tot == n, (t, p, tot)
        if cfg["index"] % p == 0:      # Dedekind invalid: skip-safe
            skipped += 1
            continue
        for fdeg, q in rows:
            if q <= b0:
                if p in s_set:
                    s_odd.append((q, fdeg * lp))
                else:
                    excl.append((q, fdeg * lp))
                    deg1 += (fdeg == 1)
    assert proc.wait() == 0
    assert n_primes == pi_count(b0) - 1, (n_primes, pi_count(b0) - 1)
    assert excl
    excl.sort(); s_odd.sort()
    return excl, s_odd, n_primes, deg1, skipped


def contrib(q, lq, A, Bt):
    supp, tot, m = A + 2 * Bt, 0.0, 1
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


def ceiling(cfg, d, logD, A, Bt):
    D0 = logD - cfg["n"] * (GAMMA + math.log(4 * math.pi)) - 1
    hint = h_integral(cfg["n"], A, Bt)
    pole = 4.0 * int_f_inf(A, Bt) / d
    return D0 + hint + pole, D0, hint, pole


def binned_weights(idls, width=0.02):
    bins, exact = {}, []
    for q, lq in idls:
        m = 1
        while m * lq <= 90:
            x, wt = m * lq, 4.0 * lq / (q ** m + 1)
            if wt < 1e-10 and m > 3:
                break
            m += 1
            if q <= 2000:
                exact.append((x, wt))
            else:
                k = int(x / width)
                bins[k] = bins.get(k, 0.0) + wt
    return exact + [((k + 0.5) * width, w) for k, w in sorted(bins.items())]


def optimise_actual(cfg, d, idls, logD):
    bw, best = binned_weights(idls), None

    def scan(Avals, Bvals):
        nonlocal best
        for A in Avals:
            for Bt in Bvals:
                supp = A + 2 * Bt
                w = sum(wt * f_plateau(x, A, Bt) for x, wt in bw
                        if x < supp)
                marg = w - ceiling(cfg, d, logD, A, Bt)[0]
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
    out, tot, i = {}, 0.0, 0
    for cp in sorted(checkpoints):
        while i < len(idls) and idls[i][0] <= cp:
            tot += contrib(idls[i][0], idls[i][1], A, Bt)
            i += 1
        out[cp] = tot
    return out


def gmod(n, r, p):
    if r == 1:
        return (1 + 4 * n) % p
    a = pow(r, n, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def self_test():
    for t in (13, 14):
        cfg, B, d, logD, rd = load_field(t)
        excl, s_odd, npr, _deg1, skipped = ideals(t, cfg, 2000)
        assert skipped == (1 if t == 13 else 0), (t, skipped)  # p=269
        deg1 = {}
        for q, lq in excl:
            if abs(lq - math.log(q)) < 1e-12:
                deg1[q] = deg1.get(q, 0) + 1
        for p in range(3, 201):
            if p in cfg["s_fin"] or cfg["index"] % p == 0 or \
                    any(p % k == 0 for k in range(2, int(p ** .5) + 1)):
                continue
            naive = sum(1 for r in range(p) if gmod(cfg["n"], r, p) == 0)
            assert deg1.get(p, 0) == naive, (t, p)
        A, Bt = 8.0, 16.0
        w = w_exact(excl, A, Bt)
        c, D0, hint, pole = ceiling(cfg, d, logD, A, Bt)
        bw = binned_weights(excl)
        wb = sum(wt * f_plateau(x, A, Bt) for x, wt in bw
                 if x < A + 2 * Bt)
        assert abs(wb - w) < 0.05
        assert w_exact(excl[:10], A, Bt) < w
        assert w_exact(excl + s_odd, A, Bt) > w
        assert abs((D0 - 1 + hint + pole) - (c - 1)) < 1e-12
        pw = prefix_w(excl, A, Bt, [200, 2000])
        assert 0 < pw[200] < pw[2000] and abs(pw[2000] - w) < 1e-9
        print(f"RESULT bddf_plateau_actual_t13_t14 self_test_t{t}=1 "
              f"n={cfg['n']} B={B} d={d} rd={rd:.2f} primes_le2000={npr} "
              f"ideals_exclS={len(excl)} s_odd_ideals={len(s_odd)} "
              f"skipped_index={skipped} W_all_2000={w:.4f} "
              f"ceiling={c:.4f} margin={w-c:.4f} "
              f"bin_err={abs(wb-w):.4f} naive_crosscheck=1 "
              f"mutations_ok=1 delta_paid=0")
    print("RESULT bddf_plateau_actual_t13_t14 self_test=1 fields=13,14 "
          "delta_paid=0")
    return 0


def run_field(t, b0):
    t0 = time.time()
    cfg, B, d, logD, rd = load_field(t)
    excl, s_odd, npr, deg1, skipped = ideals(t, cfg, b0)
    t_gp = time.time() - t0
    A, Bt = optimise_actual(cfg, d, excl, logD)
    w = w_exact(excl, A, Bt)
    c, D0, hint, pole = ceiling(cfg, d, logD, A, Bt)
    marg = w - c
    print(f"RESULT bddf_plateau_actual_t13_t14 t={t} n={cfg['n']} B={B} "
          f"d={d} rd={rd:.2f} logD={logD:.3f} B0={b0} mode=actual_opt "
          f"A={A:.3f} B_taper={Bt:.3f} support={A+2*Bt:.2f} "
          f"primes={npr} ideals_exclS={len(excl)} deg1={deg1} "
          f"skipped_index={skipped} W_all={w:.4f} ceil={c:.4f} "
          f"margin={marg:.4f} rho_needed={c/w:.4f} pole={pole:.4f} "
          f"h_int={hint:.4f} S_excluded=1 certified=0 delta_paid=0 "
          f"grh=1", flush=True)
    gain = w_exact(s_odd, A, Bt)
    print(f"RESULT bddf_plateau_actual_t13_t14 t={t} B0={b0} "
          f"mode=actual_opt_incl_S_odd A={A:.3f} B_taper={Bt:.3f} "
          f"s_odd_ideals={len(s_odd)} W_all={w+gain:.4f} ceil={c:.4f} "
          f"margin={w+gain-c:.4f} rho_needed={c/(w+gain):.4f} "
          f"S_odd_gain_lb={gain:.4f} p2_omitted=1 "
          f"L_is_ClS_quotient=1 certified=0 delta_paid=0 grh=1")
    cps = [cp for cp in CHECKPOINTS if cp < b0] + [b0]
    pw = prefix_w(excl, A, Bt, cps)
    cross = next((cp for cp in cps if pw[cp] >= c), None)
    for cp in cps:
        print(f"RESULT bddf_plateau_actual_t13_t14_checkpoint t={t} "
              f"B0={cp} A={A:.3f} B_taper={Bt:.3f} W_all={pw[cp]:.4f} "
              f"ceil={c:.4f} margin={pw[cp]-c:.4f} "
              f"rho_needed={c/pw[cp]:.4f} delta_paid=0")
    slope = (pw[cps[-1]] - pw[cps[-2]]) / math.log(cps[-1] / cps[-2]) \
        if len(cps) >= 2 else float("nan")
    cross_est = f"crossed_by={cross}" if marg >= 0 else \
        (f"extrap_cross_B0={b0*math.exp(-marg/slope):.4g}"
         if slope > 0 else "extrap_cross_B0=none")
    print(f"RESULT bddf_plateau_actual_t13_t14_summary t={t} B0={b0} "
          f"actual_margin={marg:.4f} rho_needed={c/w:.4f} "
          f"inclS_margin={w+gain-c:.4f} inclS_rho_needed={c/(w+gain):.4f} "
          f"cross_checkpoint={cross} slope_last={slope:.3f} {cross_est} "
          f"gp_elapsed_s={t_gp:.1f} total_elapsed_s={time.time()-t0:.1f} "
          f"certified=0 delta_paid=0 grh=1")
    return marg, c / w, w + gain - c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=1000000)
    ap.add_argument("--t", type=int, choices=[13, 14])
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    ts = [a.t] if a.t else [13, 14]
    rows = {t: run_field(t, a.b0) for t in ts}
    print("RESULT bddf_plateau_actual_t13_t14_summary_all B0=%d %s "
          "certified=0 delta_paid=0 grh=1" % (a.b0, " ".join(
              f"t{t}_margin={rows[t][0]:.4f} t{t}_rho={rows[t][1]:.4f} "
              f"t{t}_inclS_margin={rows[t][2]:.4f}" for t in ts)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
