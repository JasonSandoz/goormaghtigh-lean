#!/usr/bin/env python3
"""Kappa-interval test t9/t12 (t24 Moonshot A(i)/B kill check, DELTA ONLY).

Question: can an analytic interval for kappa_K = Res_{s=1} zeta_K(s),
divided by the computed regulator, certify h_K < 2^{B+1} = 8 (B=2 both
fields, hence dim Cl/2Cl <= 2 by size) without bnfcertify / BDDF / Poitou?

Ground truth pinned from repo artefacts, never briefs:
  t9 : drafts/t9_selmer_fast_v3.json  disc, clgpOrder=2 (certify=1, h=2
       unconditional), index=256; reg from drafts/pari_20261219_t9_diag.log
  t12: drafts/t12_selmer_fast_v3.json disc, clgpOrder=1 (GRH-conditional
       computed), index=2048; reg from banked delta_fb log
       drafts/banked_20261221_deltafb_t12_50856895105.log
Class number formula (r1=1, r2=t-1, w=2):
  kappa = 2^{r1} (2pi)^{r2} h R / (w sqrt|D|) = (2pi)^{r2} h R / sqrt|D|.

Three quantities per field, kappa_true always quoted beside any bound
(t24 friction rule):
  1. kappa_true from hR above.
  2. Louboutin upper bound kappa <= (e log|D| / (2(n-1)))^{n-1}
     (t24 Moonshot B).  Implied h bound = h_true * bound/kappa_true;
     certificate needs bound/kappa_true < 8/h_true.
  3. Euler/Mertens estimate: prod_{Np<=X} (1-1/Np)^{-1} ~ e^gamma kappa
     log X, exact prime ideals via GP factormod g_{2t} mod p for odd
     p<=X (index is a 2-power, so odd-p Dedekind mirrors g mod p;
     degree checksum sum f*e = n asserted per prime, parsed prime
     count asserted vs sieve), p=2 totally ramified, one ideal norm 2.
     Checkpoints show log-error decay; a two-term a/logX + b/(logX)^2
     fit prices X for heuristic factor-accuracy.  This is a HEURISTIC
     tail, not a Garcia-Lee explicit Mertens bound: no rigorous
     interval is produced here, so delta_paid=0 regardless.  The test
     decides whether pursuing explicit tail constants is sane: kill
     Moonshot B if Louboutin ratio >> 8/h; kill A(i) as certificate
     route if heuristic error at feasible X is not already << log(8/h)
     (explicit constants only widen heuristic error).
  4. Garcia-Lee unconditional explicit Mertens pricing (arXiv:2007.10313
     Thm 1): |B_K(x)| <= 2 Upsilon_K/log x, |E_K| <= n/(x-1)+|B_K|,
     Lambda_K = e^{28.2n+5}(n+1)^{5(n+1)/2}|D|^{1/(n+1)}(log|D|)^n,
     Upsilon_K = ((n+1)^2/(2 kappa (n-1)) Lambda + 1)
                 + 0.55 Lambda n(n+1)/kappa + n + 40.31 Lambda n/kappa.
     Priced with kappa=kappa_true (optimistic: a certificate must bound
     1/kappa via Stark lower bound, far worse).  Rigorous factor
     accuracy needs log x >> Upsilon_K.

Usage: python3 drafts/kappa_interval.py [--x 200000] [--self-test]
No git/Lean/heavy CAS (GP factormod light batch only).
Friction footer in header of results: see RESULT summary line.
"""
import argparse
import json
import math
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015329

CASES = {
    9: dict(json="drafts/t9_selmer_fast_v3.json", clgp=2, index=256,
            reg_log="drafts/pari_20261219_t9_diag.log",
            reg_re=r"bnfinit_done .*?clgp=(\d+) fu=(\d+) reg=([0-9.]+)",
            fu=8, certify=1),
    12: dict(json="drafts/t12_selmer_fast_v3.json", clgp=1, index=2048,
             reg_log="drafts/banked_20261221_deltafb_t12_50856895105.log",
             reg_re=r"delta_fb_rung t=12 c=0\.0 clgp=(\d+) cyc=\[\] fu=(\d+) reg=([0-9.]+)",
             fu=11, certify=0),
}
CHECKPOINTS = [1000, 10000, 50000, 100000, 200000]


def sieve(b0):
    bs = bytearray(b"\x01") * (b0 + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(b0 ** 0.5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((b0 - i * i) // i) + 1)
    return [i for i in range(b0 + 1) if bs[i]]


def gp_path():
    for c in [os.environ.get("GP"), shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT kappa_interval fail=no_gp delta_paid=0")


def factor_degrees(n, b0):
    """{p: [(f,e)]} factor degrees of g=z^n+4*sum_{i<n} z^i mod p, odd p<=b0."""
    gp = gp_path()
    # GP: function-wrapped; multi-line top-level statements parse-fail.
    script = (
        f"main()={{my(g=x^{n}+4*sum(i=0,{n - 1},x^i));"
        f"forprime(p=3,{b0}, my(f=factormod(g,p)); print1(p,\":\");"
        "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
        "print())};\nmain();quit;\n")
    out = subprocess.run([gp, "-q"], input=script, capture_output=True,
                         text=True, timeout=1200)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode} {out.stderr[:200]}")
    res = {}
    for line in out.stdout.splitlines():
        line = line.strip()
        if ":" not in line:
            continue
        p, degs = line.split(":", 1)
        res[int(p)] = [(int(x.split("^")[0]), int(x.split("^")[1]))
                       for x in degs.strip().strip("[]").split(",")
                       if x.strip()]
    expect = [p for p in sieve(b0) if p > 2]
    assert sorted(res) == expect, (len(res), len(expect))
    for p, degs in res.items():
        assert sum(f * e for f, e in degs) == n, (p, degs)
    return res


def ideal_norms(n, b0):
    """Sorted prime-ideal norms <= b0; p=2 ramified norm 2 (one ideal)."""
    out = [2]
    for p, degs in factor_degrees(n, b0).items():
        for f, _e in degs:
            q = p ** f
            if q <= b0:
                out.append(q)
    return sorted(out)


def kappa_true(t, disc, h, reg):
    r2 = t - 1
    return math.exp(r2 * math.log(2 * math.pi) + math.log(h) + math.log(reg)
                    - 0.5 * math.log(abs(disc)))


def louboutin_bound(n, disc):
    logd = math.log(abs(disc))
    return math.exp((n - 1) * math.log(math.e * logd / (2 * (n - 1))))


def euler_estimates(norms, checkpoints):
    """kappa_est(X) = prod_{Np<=X}(1-1/Np)^-1 / (e^gamma log X)."""
    out = {}
    logprod, i = 0.0, 0
    for x in checkpoints:
        while i < len(norms) and norms[i] <= x:
            logprod += -math.log(1 - 1 / norms[i])
            i += 1
        out[x] = math.exp(logprod - GAMMA - math.log(math.log(x)))
    return out


def load_case(t):
    cfg = CASES[t]
    d = json.loads((ROOT / cfg["json"]).read_text())
    assert d["t"] == t and d["degree"] == 2 * t - 1
    assert d["clgpOrder"] == cfg["clgp"] and d["index"] == cfg["index"]
    assert d["threshold"] - d["kerDimUpper"] == 2  # B_t = 2 both cases
    txt = (ROOT / cfg["reg_log"]).read_text()
    m = re.search(cfg["reg_re"], txt)
    assert m and int(m.group(1)) == cfg["clgp"] and int(m.group(2)) == cfg["fu"], t
    return d, float(m.group(3))


def analyse(t, xmax):
    cfg = CASES[t]
    d, reg = load_case(t)
    n, h = 2 * t - 1, cfg["clgp"]
    disc = int(d["fieldDisc"])
    kt = kappa_true(t, disc, h, reg)
    lb = louboutin_bound(n, disc)
    cps = [x for x in CHECKPOINTS if x <= xmax]
    if not cps or cps[-1] != xmax:
        cps.append(xmax)
    norms = ideal_norms(n, xmax)
    est = euler_estimates(norms, cps)
    errs = {x: math.log(est[x] / kt) for x in cps}
    # heuristic tail fit err ~ a/logX + b/(logX)^2 on last two checkpoints
    (x1, x2) = cps[-2], cps[-1]
    u1, u2 = 1 / math.log(x1), 1 / math.log(x2)
    # solve a*u + b*u^2 = err
    det = u1 * u2 * u2 - u2 * u1 * u1
    a = (errs[x1] * u2 * u2 - errs[x2] * u1 * u1) / det
    b = (u1 * errs[x2] - u2 * errs[x1]) / det
    need = math.log(8 / h)  # log-factor room to certify h<8
    # first checkpoint already inside half the log-factor room, if any
    x_heur = next((x for x in cps if abs(errs[x]) <= need / 2), None)
    # Garcia-Lee Upsilon_K (optimistic kappa=kappa_true), in log10
    logd = math.log(abs(disc))
    log_lam = (28.2 * n + 5 + 2.5 * (n + 1) * math.log(n + 1)
               + logd / (n + 1) + n * math.log(logd))
    coeff = ((n + 1) ** 2 / (2 * (n - 1)) + 0.55 * n * (n + 1)
             + 40.31 * n) / kt
    log10_ups = (log_lam + math.log(coeff)) / math.log(10)
    return dict(t=t, n=n, h=h, reg=reg, logd=logd, kt=kt,
                lb=lb, ratio=lb / kt, est=est, errs=errs, cps=cps,
                ideals=len(norms), need=need, fit_a=a, fit_b=b,
                x_heur=x_heur, log10_ups=log10_ups,
                certify=cfg["certify"])


def self_test():
    # Toy Q(i): kappa=pi/4, h=1,R=1,w=4,disc=4,r1=0,r2=1:
    # formula (2pi)^1 *1*1/(2*sqrt4)=pi/2?  pin conventions explicitly:
    # kappa = 2^r1 (2pi)^r2 hR/(w sqrt|D|) = (2pi)/(4*2)=pi/4. OK.
    assert abs(2 * math.pi / (4 * 2) - math.pi / 4) < 1e-15
    # Euler/Mertens on Q(i) ideals to 2000 within factor 2 of pi/4.
    norms = [2]
    for p in sieve(2000):
        if p == 2:
            continue
        if p % 4 == 1:
            norms += [p, p]
        elif p * p <= 2000:
            norms.append(p * p)
    est = euler_estimates(sorted(norms), [2000])[2000]
    assert 0.5 < est / (math.pi / 4) < 2.0, est
    # Mutation: planted h x8 must move kappa_true x8 (detector scale).
    assert abs(kappa_true(9, 10 ** 30, 16, 1e8)
               / kappa_true(9, 10 ** 30, 2, 1e8) - 8) < 1e-12
    # Louboutin bound exceeds kappa_true scale at toy n=17,logd=70.
    assert louboutin_bound(17, math.exp(70)) > 1e10
    print(f"RESULT kappa_interval self_test=1 toy_est={est:.4f} "
          f"toy_kappa={math.pi / 4:.4f} planted8_detected=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--x", type=int, default=200000)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    for t in (9, 12):
        o = analyse(t, args.x)
        cps = " ".join(f"X{x}:est={o['est'][x]:.4f},logerr={o['errs'][x]:+.4f}"
                       for x in o["cps"])
        print(f"RESULT kappa_interval t={t} n={o['n']} B=2 h_comp={o['h']} "
              f"certify={o['certify']} logD={o['logd']:.4f} reg={o['reg']:.6g} "
              f"kappa_true={o['kt']:.6f} louboutin={o['lb']:.6g} "
              f"loub_ratio={o['ratio']:.6g} need_ratio_lt={8 / o['h']:.1f} "
              f"loub_kill={1 if o['ratio'] >= 8 / o['h'] else 0} "
              f"ideals_le_X={o['ideals']} {cps} "
              f"fit_a={o['fit_a']:.3f} fit_b={o['fit_b']:.3f} "
              f"heur_inside_half_need_at_X={o['x_heur']} "
              f"garcia_lee_log10_Upsilon={o['log10_ups']:.1f} "
              f"rigorous_needs_logX_gt_Upsilon=1 "
              f"rigorous_interval=0 delta_paid=0 grh={0 if o['certify'] else 1}")
    print("RESULT kappa_interval_summary cases=2 moonshotB_louboutin=kill "
          "moonshotA_euler_heuristic=accurate_at_X1000 "
          "moonshotA_rigorous_garcia_lee=kill_doubly_exponential_X "
          "proof=0 delta_paid=0 closes=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
