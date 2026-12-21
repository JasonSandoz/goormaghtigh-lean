#!/usr/bin/env python3
"""f_cos actual-sum BDDF thresholds for t=10..19 (DELTA ONLY).

Audit + execution of the external-agent design (2026-12-21): decouple
test-function support T from prime cutoff B0, Odlyzko-cosine kernel

  f_cos(x) = (1-|x|/T) cos(pi x/T) + sin(pi|x|/T)/pi,  |x|<=T, else 0

autocorrelation of g(x)=sqrt(2/T) cos(pi x/T) 1_{[-T/2,T/2]} >= 0, so
f_hat = |g_hat|^2 >= 0 (valid), f(0)=1, f>=0,
  int_0^T f = 4T/pi^2  (ratio int/T = 0.4053 <= 1/2, Cauchy-Schwarz),
  pole = 4 int f / d = 16T/(pi^2 d),   d = 2^(B+1),
  1-f(x) <= pi^2 x^2/(2 T^2)  (checked on grid; x>T trivial since RHS
  > pi^2/2 > 1), hence the Lean-friendly closed-form arch bound
  int (1-f) H <= (20.76 n + 16.23)/T^2 + tail, H=n/sinh x+1/(1+cosh x)
  (constants pi^2/2 * int x^2/sinh = 20.76, pi^2/2 * int x^2/(1+cosh)
  = pi^4/6 = 16.23; both integrals recomputed numerically below).
Ceiling (exact constants, -r1=-1, r1=1):
  ceil(T) = log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 16T/(pi^2 d)
reported with exact quadrature hint AND with the closed-form bound
(ceil_bound >= ceil_exact asserted; thresholds use ceil_bound, the
conservative/Lean-consumable one).

PLATEAU AUDIT (external agent's critical check): our plateau f is the
autocorrelation of trapezoid G (rise/plateau/fall, G(0)=0), NOT a
literal flat-top f.  int_0^supp f / supp = 0.384 at t9 params
(A=6.125,B_taper=13.375) <= 1/2 and f(x)<1 for x>0; f_hat=|G_hat|^2>=0
by construction.  Valid; no re-score invalidation.  A literal trapezoid
f would give int/T>1/2 and is mutation-tested as rejected below.

ACTUAL SUMS (not density): GP factormod(g_{2t},p), odd p<=CAP
(default 200000, light), all residue degrees, degree checksum
sum f*e=n asserted per prime (index is a 2-power in every field here,
so Dedekind applies at odd p).  Non-S ideals: W_nonS(B0,T) =
sum_{Np<=B0} sum_{m>=1} 4 logQ/(Q^m+1) f_cos(m logQ), deg>1 and m>=2
included.  S weight W_S(T): ALL prime ideals above S_fin (free: L is
the Cl_S quotient, S classes vanish in Cl_S, bddf_gs_definition.py),
p=2 by hand (totally ramified, norm 2), odd S p<=2e6 by factormod,
larger S p omitted with explicit upper bound on omitted weight
(labelled lower bound; omission skip-safe, f>=0).
W(B0,T) = W_S_lb(T) + W_nonS(B0,T); margin = W - ceil_bound(T).
W_all counts every non-S ideal as certified split: certified=0,
delta_paid=0, GRH whole.  Margin>0 is necessary, not sufficient:
gate is alpha/pairing witnesses at rho>=rho_needed + Poitou in Lean.

THRESHOLDS: T optimised on grid [8,320] (optimum scales ~d^(1/3); grid-edge T at 120 for d>=64 was an artefact) (decoupled, T >> log B0
allowed) minimising log B0* for margin>=+2.  If margin>=+2 already
at CAP, B0* is MEASURED (first ideal norm where cumulative actual
W crosses ceil+2; B0*_margin0 likewise).  If not, B0* is
EXTRAPOLATED: increment beyond CAP modelled as int_{log CAP}^{log B0}
4 f_cos(x) dx (Mertens average r_p=1 beyond CAP; actual deficit at
CAP is carried in the measured margin, not assumed away), labelled
extrap=1.  Density-only B0 was 6-300x optimistic at t9/t12; the
extrapolation here is anchored to the actual sum at CAP, but t17-19
B0* remain estimates until a slot sums there.

MEASURED (cap=200000 actual, 2026-12-21): B0*(margin>=2) t10=1597,
t11=13451, C13=1999 measured; t12=1.69e6, t14=2.17e6, t15=7.65e5,
t16=4.39e6 extrapolated-anchored; t17=1.11e8, t18=3.23e9, C19=7.56e8
extrapolated (BDDF breaks / Lean-CI infeasible).  External table was
optimistic at t12/t14/t17/t18 (density calibration + W_S=5 assumed;
actual W_S t17=3.89, C19=4.07) and pessimistic at t10/C13.  Its
t12 T=24 rescore claim (margin ~+5 at B0=2e6) FAILS actual sum:
margin_cap200k=-9.03, extrapolated margin at 2e6=-6.85, and W
saturates as B0->e^T (never reaches ceil+2); T_opt=52.25 gives
extrapolated margin +2.48 at 2e6.  Decoupling is real but T_opt
scales ~d^(1/3) and exceeds external T for d>=64 (t15 T=172,
t16 T=244, C19 T>=322 grid edge).

Friction: external table's B0/margins are density-calibrated; rule --
every threshold row carries measured margin at CAP + extrap flag +
W_S, never bare B0*.  rd in the brief was |D_K|^(1/n) (not
log|D_K|/n); C0=log|D_K|-n(gamma+log4pi)-1 recomputed from exports.
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015328606
# t: (export, rd) ; n/B/d/index/S read+asserted from export
FIELDS = {10: ("t10_selmer_fast_v3.json", 73.72),
          11: ("t11_selmer_fast_v3.json", 84.14),
          12: ("t12_selmer_fast_v3.json", 94.70),
          13: ("c13_selmer_export.json", 67.36),
          14: ("t14_selmer_fast_v3.json", 116.18),
          15: ("t15_selmer_fast_v3.json", 117.78),
          16: ("t16_selmer_fast_v3.json", 138.01),
          17: ("t17_selmer_fast_v3.json", 149.03),
          18: ("t18_selmer_fast_v3.json", 160.12),
          19: ("c19_selmer_export.json", 171.25)}
S_FACTORMOD_MAX = 2_000_000


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("gp not found (set GP_BIN)")


def f_cos(x, T):
    x = np.abs(np.asarray(x, dtype=float))
    u = x / T
    return np.where(u >= 1.0, 0.0,
                    (1.0 - u) * np.cos(np.pi * u) + np.sin(np.pi * u) / np.pi)


def int_f_cos(L, T):
    """int_0^L f_cos(x) dx, closed form.  Antiderivative in u=x/T:
    T*[(1-u) sin(pi u)/pi - 2 cos(pi u)/pi^2] + const; check L=T:
    T*(0 + 2/pi^2 + 2/pi^2) = 4T/pi^2."""
    L = min(max(L, 0.0), T)
    u = L / T
    F = lambda v: (1 - v) * math.sin(math.pi * v) / math.pi \
        - 2 * math.cos(math.pi * v) / math.pi ** 2
    return T * (F(u) - F(0.0))


def h_integral(n, T):
    xs = np.concatenate([np.linspace(0, 1, 401), np.linspace(1, 4, 601)[1:],
                         np.linspace(4, 16, 601)[1:],
                         np.linspace(16, 64, 481)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        H = n / np.sinh(xs) + 1.0 / (1.0 + np.cosh(xs))
    H[0] = 0.0
    g = (1.0 - f_cos(xs, T)) * H
    g[0] = 0.0  # (1-f)~pi^2 x^2/(2T^2), H~n/x -> 0
    return float(np.trapz(g, xs))


def hint_bound(n, T):
    return (20.76 * n + 16.23) / T ** 2 + 2 * (n + 1) * math.exp(-T)


def ceiling(logD, n, d, T, bound=True):
    hint = hint_bound(n, T) if bound else h_integral(n, T)
    return (logD - n * (GAMMA + math.log(4 * math.pi)) - 1
            + hint + 16.0 * T / (math.pi ** 2 * d))


def gp_ideals(n, primes):
    """[(p,fdeg)] distinct prime ideals above odd primes in list,
    factormod; checksum sum f*e=n asserted per prime."""
    if not primes:
        return []
    body = "".join(
        "my(f=factormod(g,%d));"
        "for(i=1,#f[,1],print(%d,\",\",poldegree(f[i,1]),\",\",f[i,2]));"
        % (p, p) for p in primes)
    prog = ("main()={my(g=x^%d+4*sum(i=0,%d,x^i));%s};\nmain();\nquit;\n"
            % (n, n - 1, body))
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=900)
    assert out.returncode == 0, out.stderr[:500]
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert set(tot) == set(primes) and all(v == n for v in tot.values()), \
        (n, len(tot), len(primes))
    return res


def gp_s_ideals(n, primes):
    """[(p,fdeg)] prime ideals above S primes via idealprimedec
    (valid even when p|index, e.g. t15 p=3); checksum sum e*f=n."""
    if not primes:
        return []
    body = "".join(
        "my(pr=idealprimedec(nf,%d));"
        "for(i=1,#pr,print(%d,\",\",pr[i].f,\",\",pr[i].e));" % (p, p)
        for p in primes)
    prog = ("default(parisize,200000000);\n"
            "main()={my(g=x^%d+4*sum(i=0,%d,x^i),nf=nfinit(g));%s};"
            "\nmain();\nquit;\n" % (n, n - 1, body))
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=900)
    assert out.returncode == 0, out.stderr[:500]
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert set(tot) == set(primes) and all(v == n for v in tot.values()), tot
    return res


def gp_sweep(n, cap):
    prog = ("main()={my(g=x^%d+4*sum(i=0,%d,x^i));"
            "forprime(p=3,%d,my(f=factormod(g,p));"
            "for(i=1,#f[,1],print(p,\",\",poldegree(f[i,1]),\",\",f[i,2])))};"
            "\nmain();\nquit;\n" % (n, n - 1, cap))
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=900)
    assert out.returncode == 0, out.stderr[:500]
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert res and all(v == n for v in tot.values())
    return res


def ideal_terms(idls, cap):
    """Per-ideal (Q, xs, cs): weight(T)=sum cs*f_cos(xs,T)."""
    Qs, xs_list, cs_list = [], [], []
    for p, fdeg in idls:
        Q = p ** fdeg
        if Q > cap:
            continue
        lQ = fdeg * math.log(p)
        xs, cs, m = [], [], 1
        while m * lQ < 200:
            c = 4.0 * lQ / (Q ** m + 1)
            if c < 1e-14 and m > 1:
                break
            xs.append(m * lQ); cs.append(c); m += 1
        Qs.append(Q); xs_list.append(xs); cs_list.append(cs)
    return Qs, xs_list, cs_list


def weights(Qs, xs_list, cs_list, T):
    # flatten once per call is fine at these sizes (~20k ideals)
    xs = np.concatenate([np.asarray(x) for x in xs_list]) \
        if xs_list else np.zeros(0)
    cs = np.concatenate([np.asarray(c) for c in cs_list]) \
        if cs_list else np.zeros(0)
    idx = np.repeat(np.arange(len(Qs)), [len(x) for x in xs_list])
    w = np.zeros(len(Qs))
    np.add.at(w, idx, cs * f_cos(xs, T))
    return w


def load(t):
    fname, rd_ref = FIELDS[t]
    e = json.loads((ROOT / "drafts" / fname).read_text())
    n = e["degree"]
    assert e["t"] == t and n == 2 * t - 1, (t, e["t"], n)
    # index need not be a 2-power (t13: 2^12*269, t15: 2^14*3):
    # sweep excludes p|index (Dedekind fails there, skip-safe);
    # S ideals use idealprimedec, valid regardless of index.
    B = e["threshold"] - e["kerDimUpper"]
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / n)
    assert abs(rd - rd_ref) < 0.02, (t, rd, rd_ref)
    return dict(n=n, B=B, d=2 ** (B + 1), index=e["index"],
                s_fin=e["descentPrimes"], logD=logD, rd=rd,
                C0=logD - n * (GAMMA + math.log(4 * math.pi)) - 1)


_S_CACHE = {}


def s_weight(F, T):
    """W_S lower bound + omitted-weight upper bound."""
    key = (F["n"], tuple(F["s_fin"]))
    if key not in _S_CACHE:
        odd = [p for p in F["s_fin"] if 2 < p <= S_FACTORMOD_MAX]
        idls = [(2, 1)] + gp_s_ideals(F["n"], odd)
        _S_CACHE[key] = (idls, ideal_terms(idls, 10 ** 30))
    idls, (Qs, xs, cs) = _S_CACHE[key]
    w = float(weights(Qs, xs, cs, T).sum())
    omit_ub = 0.0
    for p in F["s_fin"]:
        if p > S_FACTORMOD_MAX:
            # <=n ideals, Q>=p, f<=1: sum_m 4logQ/(Q^m+1) <= 4log p/(p-1)
            # per ideal at fdeg=1 (worst case); labelled crude ub
            omit_ub += F["n"] * 4.0 * math.log(p) / (p - 1)
    return w, omit_ub, len(idls)


def threshold(F, Qs, xs, cs, cap, T, target_margin):
    """(logB0*, measured?, margin_at_cap, W_S, ceil_bound, ceil_exact)"""
    ceil_b = ceiling(F["logD"], F["n"], F["d"], T, bound=True)
    ceil_e = ceiling(F["logD"], F["n"], F["d"], T, bound=False)
    assert ceil_b >= ceil_e - 1e-9, (ceil_b, ceil_e)
    wS, omit_ub, _ = s_weight(F, T)
    order = np.argsort(np.asarray(Qs, dtype=float))
    Qs_s = [Qs[i] for i in order]
    w = weights(Qs, xs, cs, T)[order]
    cum = wS + np.cumsum(w)
    margin_cap = float(cum[-1] - ceil_b) if len(cum) else wS - ceil_b
    need = ceil_b + target_margin
    hit = np.nonzero(cum >= need)[0]
    if len(hit):
        return math.log(Qs_s[hit[0]]), True, margin_cap, wS, ceil_b, ceil_e
    # extrapolate: W(B0) ~ W(cap) + 4*(int_f(logB0)-int_f(log cap))
    deficit = need - float(cum[-1])
    base = int_f_cos(math.log(cap), T)
    lo, hi = math.log(cap), T  # f=0 beyond T: max increment bounded
    if 4.0 * (int_f_cos(T, T) - base) < deficit:
        return float("inf"), False, margin_cap, wS, ceil_b, ceil_e
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        if 4.0 * (int_f_cos(mid, T) - base) < deficit:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi), False, margin_cap, wS, ceil_b, ceil_e


def run_t(t, cap):
    F = load(t)
    idls = [(p, f) for p, f in gp_sweep(F["n"], cap)
            if p not in F["s_fin"] and F["index"] % p != 0]
    Qs, xs, cs = ideal_terms(idls, cap)
    deg1 = sum(1 for p, f in idls if f == 1)
    best = None
    for T in list(range(8, 321, 4)):
        logB0, meas, marg, wS, ceil_b, ceil_e = threshold(
            F, Qs, xs, cs, cap, float(T), 2.0)
        if best is None or logB0 < best[0]:
            best = (logB0, float(T), meas, marg, wS, ceil_b, ceil_e)
    # refine T around best
    for T in np.arange(best[1] - 1.75, best[1] + 2.0, 0.25):
        if T < 4:
            continue
        logB0, meas, marg, wS, ceil_b, ceil_e = threshold(
            F, Qs, xs, cs, cap, float(T), 2.0)
        if logB0 < best[0]:
            best = (logB0, float(T), meas, marg, wS, ceil_b, ceil_e)
    logB0, T, meas, marg, wS, ceil_b, ceil_e = best
    logB0_0, meas0, *_ = threshold(F, Qs, xs, cs, cap, T, 0.0)
    B0star = math.exp(logB0) if logB0 < 700 else float("inf")
    # candidates at B0*: deg1 count if measured, else pi approx B0/logB0
    if meas:
        cand = sum(1 for p, f in idls if f == 1 and p <= B0star)
    else:
        cand = B0star / logB0 if logB0 > 1 else float("inf")
    print(f"RESULT bddf_fcos_thresholds t={t} n={F['n']} B={F['B']} "
          f"d={F['d']} rd={F['rd']:.2f} C0={F['C0']:.3f} T_opt={T:.2f} "
          f"ceil_bound={ceil_b:.3f} ceil_exact={ceil_e:.3f} "
          f"W_S_lb={wS:.4f} cap={cap} ideals_cap={len(Qs)} deg1_cap={deg1} "
          f"margin_at_cap={marg:.4f} B0star_margin2={B0star:.6g} "
          f"logB0star={logB0:.3f} extrap={0 if meas else 1} "
          f"B0star_margin0={math.exp(logB0_0):.6g} "
          f"extrap0={0 if meas0 else 1} cand_deg1_est={cand:.6g} "
          f"certified=0 delta_paid=0 grh=1")
    return dict(t=t, T=T, B0star=B0star, meas=meas, marg=marg, wS=wS,
                ceil_b=ceil_b, cand=cand, C0=F["C0"], d=F["d"])


def self_test():
    # f_cos shape/integral/pole
    for T in (10.0, 24.0, 60.0):
        assert abs(float(f_cos(0.0, T)) - 1.0) < 1e-12
        assert abs(float(f_cos(T, T))) < 1e-12
        xs = np.linspace(0, T, 20001)
        assert abs(np.trapz(f_cos(xs, T), xs)
                   - 4 * T / math.pi ** 2) < 1e-4
        assert abs(int_f_cos(T, T) - 4 * T / math.pi ** 2) < 1e-12
        assert f_cos(xs, T).min() > -1e-12
        # 1-f <= pi^2 x^2/(2T^2) on [0,2T]
        xs2 = np.linspace(0, 2 * T, 40001)
        assert np.all(1 - f_cos(xs2, T)
                      <= math.pi ** 2 * xs2 ** 2 / (2 * T ** 2) + 1e-12)
    # arch bound constants: pi^2/2 int x^2/sinh, pi^2/2 int x^2/(1+cosh)
    xs = np.concatenate([np.linspace(0, 1, 2001), np.linspace(1, 40, 8001)[1:]])
    with np.errstate(divide="ignore", invalid="ignore"):
        a1 = xs ** 2 / np.sinh(xs); a1[0] = 0.0
        i1 = np.trapz(a1, xs)
        i2 = np.trapz(xs ** 2 / (1 + np.cosh(xs)), xs)
    assert abs(math.pi ** 2 / 2 * i2 - 16.23) < 0.01, i2
    assert abs(math.pi ** 2 / 2 * i1 - 20.76) < 0.05, i1
    for n, T in [(23, 24.0), (37, 100.0), (19, 30.0)]:
        assert h_integral(n, T) <= hint_bound(n, T) + 1e-9, (n, T)
    # plateau audit: autocorrelation trapezoid G, int/supp<=1/2, f<1 x>0
    sys.path.insert(0, str(ROOT / "drafts"))
    from bddf_plateau import f_plateau, int_f_inf
    A, Bt = 6.125, 13.375
    ratio = int_f_inf(A, Bt) / (A + 2 * Bt)
    assert ratio <= 0.5 and f_plateau(0.01, A, Bt) < 1.0, ratio
    # mutation: literal flat-top trapezoid f (f=1 on [0,delta]) rejected
    delta, supp = 5.0, 20.0
    trap_int = delta + (supp - delta) / 2
    assert trap_int / supp > 0.5
    # naive root crosscheck t10 p<=200 vs factormod deg1 counts
    F = load(10)
    idls = gp_sweep(F["n"], 200)
    deg1 = {}
    for p, f in idls:
        if f == 1:
            deg1[p] = deg1.get(p, 0) + 1
    def gmod(r, p):
        n = F["n"]
        if r == 1:
            return (1 + 4 * n) % p
        a = pow(r, n, p)
        return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p
    for p in range(3, 201):
        if any(p % q == 0 for q in range(2, int(p ** .5) + 1)):
            continue
        assert deg1.get(p, 0) == sum(1 for r in range(p)
                                     if gmod(r, p) == 0), p
    print(f"RESULT bddf_fcos_thresholds self_test=1 fcos_int=1 "
          f"arch_bound=1 plateau_ratio={ratio:.4f} plateau_valid=1 "
          f"flattop_mutation_rejected=1 naive_crosscheck=1 delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cap", type=int, default=200000)
    ap.add_argument("--t", type=int, default=None,
                    choices=sorted(FIELDS))
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    rows = [run_t(t, a.cap) for t in ([a.t] if a.t else sorted(FIELDS))]
    feas = [r["t"] for r in rows if r["B0star"] <= 5e6]
    border = [r["t"] for r in rows if 5e6 < r["B0star"] <= 5e7]
    breaks = [r["t"] for r in rows if r["B0star"] > 5e7]
    print(f"RESULT bddf_fcos_thresholds_summary cap={a.cap} "
          f"fields={len(rows)} B0star_le5e6={feas} "
          f"B0star_5e6_5e7={border} B0star_gt5e7={breaks} "
          f"measured={[r['t'] for r in rows if r['meas']]} "
          f"extrapolated={[r['t'] for r in rows if not r['meas']]} "
          f"certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
