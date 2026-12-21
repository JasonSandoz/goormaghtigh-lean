#!/usr/bin/env python3
"""BDDF plateau ACTUAL prime-ideal sums t17/t18/C19 (delta only).

Generalises drafts/bddf_plateau_actual_t12_large.py to the three
largest-rd fields.  K_t=Q[z]/(g_{2t}), g=x^(2t-1)+4*sum_{i<2t-1}x^i,
n=2t-1, r1=1, index a 2-power (Dedekind at odd p).  Honest slack
B=threshold-kerDimUpper from landed exports (never kerDim):
  t17 n=33 kerDimUpper=7  thr=14 B=7 d=2^(B+1)=256  rd=149.03
  t18 n=35 kerDimUpper=11 thr=15 B=4 d=32           rd=160.12
  C19 n=37 kerDimUpper=7  thr=16 B=9 d=1024         rd=171.25
delta_class<=B OPEN all three; delta_paid=0, GRH whole.

Ceiling (exact, -r1=-1): W <= log|D_K|-n(gamma+log4pi)-r1
  +int(1-f)H+(4 int f)/d, H=n/sinh x+1/(1+cosh x),
f = plateau autocorrelation (drafts/bddf_plateau.py).  W ACTUAL:
every prime ideal norm<=B0 (streamed GP factormod, all residue
degrees, degree checksum sum f*e=n per prime, prime count vs sieve)
counted as if certified split -- upper envelope, certified=0.
margin<0 kills plateau at that B0 for every certified subset;
margin>=0 prices witness lane via rho_needed=ceiling/W_all.

S: L is a Cl_S quotient, S classes vanish in Cl_S, S prime ideals
split free (drafts/bddf_gs_definition.py pin).  Headline incl_S_odd
adds odd S ideals <=B0; p=2 omitted (2|index) so W is a lower bound
for the incl-S envelope; huge S primes >B0 likewise omitted (lb).
Excl-S row also printed.  Density plateau pricing (grid-capped
A=Bt=32.5) gave B0~1.6e7/3.6e8/6.0e8 -- density was 6-300x
optimistic at t9/t12, so default B0=1e6 here only measures actual
margin/slope and extrapolates crossing (labelled), it does not
expect to cross.  actual_opt grid allows A,Bt up to 64 (large d
makes pole cheap; capping the grid at t12 sizes would understate W).

Usage: python3 drafts/bddf_plateau_actual_t17_t19.py [--b0 1000000]
       python3 drafts/bddf_plateau_actual_t17_t19.py --self-test
No git/Lean/heavy CAS dispatch.  RESULT per t, summary last.
Friction: density B0 at large rd is astronomically optimistic and
grid caps bind silently at large d; rule: actual W/margin/rho/slope
whole, grid range stated, extrapolation labelled, never density B0.
"""
import argparse, json, math, os, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

# t, export, n, kerDimUpper, threshold, B, d, index, rd(2dp)
FIELDS = [
    (17, "t17_selmer_fast_v3.json", 33, 7, 14, 7, 256, 65536, 149.03),
    (18, "t18_selmer_fast_v3.json", 35, 11, 15, 4, 32, 131072, 160.12),
    (19, "c19_selmer_export.json", 37, 7, 16, 9, 1024, 262144, 171.25),
]
CHECKPOINTS = [10000, 50000, 100000, 250000, 500000, 1000000]


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT bddf_plateau_actual_t17_t19 fail=no_gp "
                     "delta_paid=0")


def pi_count(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return sum(bs)


def load_field(spec):
    t, fname, n, kdu, thr, B, d, index, rd2 = spec
    e = json.loads((ROOT / "drafts" / fname).read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["index"]) == (t, n, kdu, thr, index), (t, fname)
    assert thr - kdu == B and d == 2 ** (B + 1)
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / n)
    assert abs(rd - rd2) < 0.01, (t, rd)
    return dict(t=t, n=n, B=B, d=d, logD=logD, rd=rd,
                s_fin=e["descentPrimes"])


def ideals(fld, b0):
    """Stream GP factormod g mod p, odd p<=b0 -> (excl, s_odd, npr, deg1)."""
    n, s_set = fld["n"], set(fld["s_fin"])
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i));"
            f"forprime(p=3,{b0},my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print())};\nmain();\nquit;\n")
    proc = subprocess.Popen([gp_path(), "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(prog)
    proc.stdin.close()
    excl, s_odd, n_primes, last_p, deg1 = [], [], 0, 0, 0
    for line in proc.stdout:
        line = line.strip()
        if ":" not in line:
            continue
        ps, degs = line.split(":", 1)
        p = int(ps)
        assert p > last_p
        last_p = p
        n_primes += 1
        tot, lp = 0, math.log(p)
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
                    deg1 += (fdeg == 1)
        assert tot == n, (fld["t"], p, tot)
    assert proc.wait() == 0
    assert n_primes == pi_count(b0) - 1, (n_primes, b0)
    assert excl
    excl.sort()
    s_odd.sort()
    return excl, s_odd, n_primes, deg1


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


def ceiling(fld, A, Bt):
    D0 = fld["logD"] - fld["n"] * (GAMMA + math.log(4 * math.pi)) - 1
    hint = h_integral(fld["n"], A, Bt)
    pole = 4.0 * int_f_inf(A, Bt) / fld["d"]
    return D0 + hint + pole, D0, hint, pole


def binned_weights(idls, width=0.05):
    bins, exact = {}, []
    for q, lq in idls:
        m = 1
        while m * lq <= 200:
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


def optimise_actual(fld, idls):
    """Grid-maximise incl-S-odd actual margin; A,Bt up to 64 coarse."""
    bw = binned_weights(idls)
    best = [None]

    def scan(Avals, Bvals):
        for A in Avals:
            for Bt in Bvals:
                supp = A + 2 * Bt
                w = sum(wt * f_plateau(x, A, Bt) for x, wt in bw
                        if x < supp)
                marg = w - ceiling(fld, A, Bt)[0]
                if best[0] is None or marg > best[0][0]:
                    best[0] = (marg, A, Bt)
    scan([0.0, 8.0, 16.0, 24.0, 32.0, 48.0, 64.0],
         [4.0, 8.0, 16.0, 24.0, 32.0, 48.0, 64.0])
    for step in (2.0, 0.5):
        _, A0, B0 = best[0]
        scan([max(0.0, A0 + step * i) for i in range(-3, 4)],
             [max(0.5, B0 + step * i) for i in range(-3, 4)])
    return best[0][1], best[0][2]


def prefix_w(idls, A, Bt, checkpoints):
    out, tot, i = {}, 0.0, 0
    for cp in sorted(checkpoints):
        while i < len(idls) and idls[i][0] <= cp:
            tot += contrib(idls[i][0], idls[i][1], A, Bt)
            i += 1
        out[cp] = tot
    return out


def gmod(r, p, n):
    if r == 1:
        return (1 + 4 * n) % p
    a = pow(r, n, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def self_test():
    for spec in FIELDS:
        fld = load_field(spec)
        excl, s_odd, npr, _ = ideals(fld, 2000)
        deg1 = {}
        for q, lq in excl:
            if abs(lq - math.log(q)) < 1e-12:
                deg1[q] = deg1.get(q, 0) + 1
        for p in range(3, 201):
            if p in fld["s_fin"] or any(p % k == 0
                                        for k in range(2, int(p ** .5) + 1)):
                continue
            naive = sum(1 for r in range(p)
                        if gmod(r, p, fld["n"]) == 0)
            assert deg1.get(p, 0) == naive, (fld["t"], p)
        A, Bt = 16.0, 16.0
        w = w_exact(excl + s_odd, A, Bt)
        c, D0, hint, pole = ceiling(fld, A, Bt)
        assert 0 < w < c                      # no crossing by 2000
        bw = binned_weights(excl + s_odd)
        wb = sum(wt * f_plateau(x, A, Bt) for x, wt in bw
                 if x < A + 2 * Bt)
        assert abs(wb - w) < 0.05, (fld["t"], wb, w)
        assert w_exact(excl[:10], A, Bt) < w_exact(excl, A, Bt)
        assert abs((D0 - 1 + hint + pole) - (c - 1)) < 1e-12  # -2 mut.
        print(f"RESULT bddf_plateau_actual_t17_t19 self_test_t{fld['t']}=1 "
              f"n={fld['n']} B={fld['B']} d={fld['d']} rd={fld['rd']:.2f} "
              f"primes_le2000={npr} ideals_exclS={len(excl)} "
              f"s_odd_ideals={len(s_odd)} W_all_2000={w:.4f} "
              f"ceiling={c:.4f} margin={w-c:.4f} bin_err={abs(wb-w):.4f} "
              f"naive_crosscheck=1 mutations_ok=1 delta_paid=0")
    print("RESULT bddf_plateau_actual_t17_t19 self_test=1 rows=3 "
          "delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=1000000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    summary = []
    for spec in FIELDS:
        t0 = time.time()
        fld = load_field(spec)
        excl, s_odd, npr, deg1 = ideals(fld, a.b0)
        t_gp = time.time() - t0
        A, Bt = optimise_actual(fld, excl + s_odd)
        c, D0, hint, pole = ceiling(fld, A, Bt)
        w_ex = w_exact(excl, A, Bt)
        w_s_gain = w_exact(s_odd, A, Bt)
        w = w_ex + w_s_gain
        for mode, ww in [("actual_opt_exclS", w_ex),
                         ("actual_opt_incl_S_odd_lb", w)]:
            print(f"RESULT bddf_plateau_actual_t17_t19 t={fld['t']} "
                  f"n={fld['n']} B={fld['B']} d={fld['d']} "
                  f"rd={fld['rd']:.2f} logD={fld['logD']:.3f} B0={a.b0} "
                  f"mode={mode} A={A:.3f} B_taper={Bt:.3f} "
                  f"support={A+2*Bt:.2f} primes={npr} "
                  f"ideals_exclS={len(excl)} deg1={deg1} "
                  f"s_odd_ideals={len(s_odd)} W_all={ww:.4f} "
                  f"ceil={c:.4f} margin={ww-c:.4f} "
                  f"rho_needed={c/ww:.4f} pole={pole:.4f} "
                  f"h_int={hint:.4f} S_odd_gain={w_s_gain:.4f} "
                  f"p2_omitted=1 certified=0 delta_paid=0 grh=1",
                  flush=True)
        cps = [cp for cp in CHECKPOINTS if cp < a.b0] + [a.b0]
        pw = prefix_w(sorted(excl + s_odd), A, Bt, cps)
        for cp in cps:
            print(f"RESULT bddf_plateau_actual_t17_t19_checkpoint "
                  f"t={fld['t']} B0={cp} W_all_inclS_lb={pw[cp]:.4f} "
                  f"ceil={c:.4f} margin={pw[cp]-c:.4f} "
                  f"rho_needed={c/pw[cp]:.4f} delta_paid=0")
        slope = ((pw[cps[-1]] - pw[cps[-2]])
                 / math.log(cps[-1] / cps[-2])) if len(cps) >= 2 else 0.0
        marg = w - c
        if marg >= 0:
            cross = f"crossed_by={a.b0}"
        elif slope > 0:
            cross = (f"extrap_cross_B0="
                     f"{a.b0 * math.exp(-marg / slope):.4g}")
        else:
            cross = "extrap_cross_B0=none"
        summary.append((fld["t"], marg, c / w, cross))
        print(f"RESULT bddf_plateau_actual_t17_t19_t{fld['t']}_summary "
              f"B0={a.b0} inclS_margin={marg:.4f} "
              f"inclS_rho_needed={c/w:.4f} exclS_margin={w_ex-c:.4f} "
              f"slope_last={slope:.3f} {cross} "
              f"gp_elapsed_s={t_gp:.1f} "
              f"total_elapsed_s={time.time()-t0:.1f} "
              f"certified=0 delta_paid=0 grh=1", flush=True)
    print("RESULT bddf_plateau_actual_t17_t19_summary rows=3 "
          + " ".join(f"t{t}_margin={m:.3f} t{t}_rho={r:.3f} t{t}_{x}"
                     for t, m, r, x in summary)
          + " certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
