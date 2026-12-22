#!/usr/bin/env python3
"""BDDF plateau ACTUAL prime-ideal sums for t=15 and t=16 (delta only).

Generalises drafts/bddf_plateau_actual_t12_large.py to the two
large-slack Branch A fields:

  t=15: K=Q[z]/(g30), g30=z^29+4(z^28+...+1), n=29, r1=1,
        kerDimUpper=5, threshold 12, honest slack B=7, d=2^(B+1)=256,
        index [O_K:Z[z]]=49152=2^14*3, rd=117.78, clgpOrder=1 (GRH),
        isoUsed=0, S_fin={2,3,3559559,338336653,43188611737,
        3606249139079}.
  t=16: K=Q[z]/(g32), g32=z^31+4(z^30+...+1), n=31, r1=1,
        kerDimUpper=5 (kerDim=3, isoUsed=2 -- honest B uses the
        UPPER bound), threshold 13, honest slack B=8, d=512,
        index=32768=2^15, rd=138.01, clgpOrder=1 (GRH),
        S_fin={2,3,7,101,107,8651143,
        3093114177462977494686107993820441047204845537}.

delta_class<=B OPEN at both; delta_paid=0, GRH label whole.
All field data asserted against drafts/t{15,16}_selmer_fast_v3.json.

Ceiling (exact constants, -r1=-1 not Hughes -2; L = Cl_S quotient,
S classes vanish in Cl_S per drafts/bddf_gs_definition.py):
  W <= log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + (4 int f)/d,
  H = n/sinh(x) + 1/(1+cosh(x)),
  W = sum_{split p} sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ), Q=Np,
f = Hughes autocorrelation of trapezoidal plateau G (rise B_taper,
plateau A, fall B_taper; f(0)=1, support A+2*B_taper) from
drafts/bddf_plateau.py.  Density optimisation (bddf_plateau.optimise,
measured 2026-12-21) prices t15 B0=2.83e5 and t16 B0=2.51e6 at
rho=1 with (A,B_taper)=(32.5,32.5) at BOTH -- that point is the
edge of the density grid (large d makes the pole term nearly free,
so density wants a very wide plateau); it is reported as a labelled
mode only.  Density pricing was 6-300x optimistic at t9/t12, so W
here is ACTUAL: every prime ideal norm<=B0 counted as if certified
split.  W_all is an upper envelope for any certified subset:
margin<0 kills plateau at that B0 for every subset; margin>=0 only
prices the witness lane via rho_needed = ceiling/W_all (fraction of
weight alpha witnesses into G_S+2Cl_S must capture).  No prime is
certified here; certified=0.

Defaults B0: t15 3e6, t16 6e6 (well past density B0, since actual
crossings at t9/t12 sat far above density pricing).

Ideal enumeration, hybrid (full factormod at degree 29/31 is ~5x
the cost of root counting and deg>=2 ideals of norm<=B0 only occur
above p<=sqrt(B0)):
  p<=sqrt(B0): factormod, all residue degrees, degree checksum
               sum f*e=n asserted per prime;
  p> sqrt(B0): polrootsmod root count r_p = #degree-1 ideals
               (deg>=2 norms p^2>B0 cannot occur); root counts
               cross-checked against factormod degree-1 counts for
               p<=2000 at both t before this script was written
               (mismatch=0, incl. ramified small p).
Parsed prime count asserted against sieve pi(B0)-1 (odd primes).
Dedekind: odd p not dividing index.  t16 index is a 2-power (all
odd p fine); t15 index has odd part 3, and 3 in S_fin, so the
headline excl-S sum is Dedekind-valid at both t.

S handling: headline EXCLUDES S_fin (skip-safe, contributions >=0).
A separate labelled mode adds odd S prime ideals norm<=B0 with
p not dividing index (p=2 omitted, 2|index both t; t15 p=3 omitted,
3|index, Dedekind invalid -- omission is skip-safe, S gain is a
lower bound there).  S inclusion is legitimate for L=Cl_S quotient
(S classes vanish in Cl_S); the gain is printed, never folded into
the headline, and every quote states S-inclusion whole.

Modes per t at B0: density_opt (32.5,32.5, grid-edge flagged);
actual_opt grid-maximising actual excl-S margin over a WIDE grid
(A,B_taper up to 60, since large d pushes the optimum wide;
logQ-binned W for the grid, exact unbinned W reported; choosing f
after seeing prime data is legitimate pricing, a certificate would
fix that f); incl_S_odd at actual_opt params; checkpoints at
actual_opt params; tent S=sqrt(d)logB0 comparison on same ideals.
f evaluated by numpy-vectorised Simpson over the scalar f_plateau
breakpoints, asserted against scalar in self-test (t9_large rule:
vectorise f before raising B0).

Usage: python3 drafts/bddf_plateau_actual_t15_t16.py [--t 15|16]
       python3 drafts/bddf_plateau_actual_t15_t16.py --self-test
       python3 drafts/bddf_plateau_actual_t15_t16.py --b0-15 N --b0-16 N
Partial hardening (swarm122): RESULT ..._partial lines (flush=True)
print at phase=start, every PARTIAL_EVERY_PRIMES primes / 
PARTIAL_EVERY_S seconds during enumeration, and exactly at each
checkpoint B0<target, all at fixed density_opt params (actual_opt
is unknowable pre-enumeration); SIGTERM/SIGINT prints the last
partial state and exits 124/130.  A cap900 timeout therefore
yields a density-params slope, never a final/actual_opt margin:
partial=1 final=0 on every such line.  Density RESULT prints
before the actual_opt grid runs.
No git/Lean/heavy CAS dispatch.  RESULT lines, summary last.
Friction: density optimum sat on the (A,B_taper) grid edge at large
d and density B0 was wildly optimistic at t9/t12; rule: actual-opt
grid must extend past the density edge, B0 quotes carry (A,B_taper,
S-inclusion,rho_needed,W_all,ceiling,margin) whole, and ideal
enumeration states its Dedekind/index exclusions per prime shape.
"""
import argparse, json, math, os, shutil, signal, subprocess, sys, time
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

R1 = 1
FIELDS = {
    15: dict(n=29, ker_upper=5, threshold=12, clgp=1, index=49152,
             iso=0, rd=117.78, b0=3_000_000,
             s_fin=[2, 3, 3559559, 338336653, 43188611737,
                    3606249139079]),
    16: dict(n=31, ker_upper=5, threshold=13, clgp=1, index=32768,
             iso=2, rd=138.01, b0=6_000_000,
             s_fin=[2, 3, 7, 101, 107, 8651143,
                    3093114177462977494686107993820441047204845537]),
}
A_DENS, BT_DENS = 32.5, 32.5   # density optimum, GRID EDGE, both t
CHECKPOINTS = [100_000, 250_000, 500_000, 1_000_000, 2_000_000,
               3_000_000, 6_000_000]
PARTIAL_EVERY_PRIMES = 20_000
PARTIAL_EVERY_S = 120.0
_PARTIAL_STATE = {}   # last partial fields, for the signal handler


def _emit_partial(t, b0, ctx, phase, p_partial, n_primes, excl,
                  deg1, with_w=True):
    """One flushed partial RESULT at fixed density_opt params.
    excl must be complete for prime ideals of norm<=p_partial
    (true at checkpoint crossings and after each processed prime,
    since enumeration is in increasing p).  Never a final margin."""
    w = w_exact(terms(excl), A_DENS, BT_DENS) if (with_w and excl) \
        else (0.0 if with_w else _PARTIAL_STATE.get("W", 0.0))
    c = ctx["ceil"]
    rho = f"{c / w:.4f}" if w > 0 else "none"
    _PARTIAL_STATE.update(t=t, B0=b0, phase=phase,
                          p_partial=p_partial, n_primes=n_primes,
                          ideals=len(excl), deg1=deg1, W=w, ceil=c,
                          t0=ctx["t0"])
    print(f"RESULT bddf_plateau_actual_t15_t16_partial t={t} "
          f"B={ctx['bslack']} d={ctx['d']} B0={b0} phase={phase} "
          f"partial=1 final=0 p_partial={p_partial} "
          f"primes_seen={n_primes} ideals_exclS={len(excl)} "
          f"deg1={deg1} mode=density_opt_partial A={A_DENS:.3f} "
          f"B_taper={BT_DENS:.3f} W_all_partial={w:.4f} "
          f"ceil={c:.4f} margin_partial={w - c:.4f} "
          f"rho_needed_partial={rho} S_excluded=1 "
          f"elapsed_s={time.time() - ctx['t0']:.1f} "
          f"certified=0 delta_paid=0 grh=1", flush=True)


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT bddf_plateau_actual_t15_t16 fail=no_gp "
                     "delta_paid=0")


def pi_count(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return sum(bs)


def load_export(t):
    f = FIELDS[t]
    e = json.loads((ROOT / f"drafts/t{t}_selmer_fast_v3.json")
                   .read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["clgpOrder"], e["index"], e["isoUsed"],
            e["descentPrimes"]) == \
        (t, f["n"], f["ker_upper"], f["threshold"], f["clgp"],
         f["index"], f["iso"], f["s_fin"]), t
    bslack = f["threshold"] - f["ker_upper"]
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / f["n"])
    assert abs(rd - f["rd"]) < 0.01, (t, rd)
    return logD, rd, bslack, 2 ** (bslack + 1)


def ideals(t, b0, partial=None):
    """Stream hybrid GP enumeration, odd p<=b0.

    Returns (excl, s_odd, n_primes, deg1_excl, s_omitted): lists of
    (Q, logQ) prime ideals norm<=b0, headline excl-S and odd-S
    (p not dividing index) separately, excl-S degree-1 count, and
    S primes <=b0 omitted from s_odd (p=2 or p|index).
    partial: optional ctx dict (bslack, d, ceil, t0, every_primes,
    every_s); when given, flushed partial RESULTs print during
    enumeration (checkpoint-exact + progress), so a timeout still
    yields a density-params slope."""
    f = FIELDS[t]
    n, s_set = f["n"], set(f["s_fin"])
    lim = int(math.isqrt(b0))
    gp = gp_path()
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i),lim={lim});"
            f"forprime(p=3,{b0},if(p<=lim,"
            "my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print(),print(p,\":R\",#polrootsmod(g,p))))};\n"
            "main();\nquit;\n")
    proc = subprocess.Popen([gp, "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(prog)
    proc.stdin.close()
    excl, s_odd, n_primes, last_p, deg1_excl = [], [], 0, 0, 0
    s_omitted = [p for p in f["s_fin"]
                 if p <= b0 and (p == 2 or f["index"] % p == 0)]
    if partial is not None:
        _PARTIAL_STATE["_proc"] = proc
        _PARTIAL_STATE["_excl"] = excl
        _PARTIAL_STATE["_live"] = [0, 0, 0]  # last_p, n_primes, deg1
    cps = [cp for cp in CHECKPOINTS if cp < b0]
    cp_idx, last_emit = 0, time.time()

    def maybe_progress():
        nonlocal last_emit
        if partial is None:
            return
        if (n_primes % partial["every_primes"] == 0
                or time.time() - last_emit >= partial["every_s"]):
            _emit_partial(t, b0, partial, "enumerating", last_p,
                          n_primes, excl, deg1_excl)
            last_emit = time.time()
    for line in proc.stdout:
        line = line.strip()
        if ":" not in line:
            continue
        ps, rest = line.split(":", 1)
        p = int(ps)
        assert p > last_p, (p, last_p)
        if partial is not None:
            # excl is complete for norm<=cp once p>cp is seen
            while cp_idx < len(cps) and cps[cp_idx] < p:
                _emit_partial(t, b0, partial, "checkpoint",
                              cps[cp_idx], n_primes, excl, deg1_excl)
                cp_idx += 1
                last_emit = time.time()
        last_p = p
        n_primes += 1
        lp = math.log(p)
        in_s = p in s_set
        s_ok = in_s and p != 2 and f["index"] % p != 0
        if rest.startswith("R"):
            r_p = int(rest[1:])
            assert p > lim
            if p <= b0:
                if s_ok:
                    s_odd += [(p, lp)] * r_p
                elif not in_s:
                    excl += [(p, lp)] * r_p
                    deg1_excl += r_p
            if partial is not None:
                _PARTIAL_STATE["_live"][:] = [last_p, n_primes,
                                              deg1_excl]
            maybe_progress()
            continue
        tot = 0
        for x in rest.strip().strip("[]").split(","):
            if not x.strip():
                continue
            fdeg, exp = (int(v) for v in x.split("^"))
            tot += fdeg * exp
            q = p ** fdeg
            if q <= b0:
                if s_ok:
                    s_odd.append((q, fdeg * lp))
                elif not in_s:
                    excl.append((q, fdeg * lp))
                    deg1_excl += (fdeg == 1)
        assert tot == n, (t, p, tot)
        if partial is not None:
            _PARTIAL_STATE["_live"][:] = [last_p, n_primes, deg1_excl]
        maybe_progress()
    rc = proc.wait()
    assert rc == 0, rc
    expect = pi_count(b0) - 1            # odd primes only
    assert n_primes == expect, (t, n_primes, expect)
    assert excl, "no ideals parsed (GP output shape drift?)"
    excl.sort()
    s_odd.sort()
    return excl, s_odd, n_primes, deg1_excl, s_omitted


def terms(idls):
    """(x=m logQ, coeff=4logQ/(Q^m+1), Q) arrays over all ideals."""
    xs, cs, qs = [], [], []
    for q, lq in idls:
        m = 1
        while True:
            coeff = 4.0 * lq / (q ** m + 1)
            if coeff < 1e-13 and m > 1:
                break
            xs.append(m * lq)
            cs.append(coeff)
            qs.append(q)
            m += 1
            if m > 300:
                break
    return np.asarray(xs), np.asarray(cs), np.asarray(qs, dtype=float)


def _G(tv, A, Bt):
    S = A + 2.0 * Bt
    return np.where((tv < 0.0) | (tv > S), 0.0,
                    np.where(tv < Bt, tv / Bt,
                             np.where(tv <= A + Bt, 1.0,
                                      (S - tv) / Bt)))


def f_fast(x, A, Bt):
    """f_plateau(x,A,Bt) vectorised: Simpson exact per breakpoint
    piece, same breakpoint set as scalar f_plateau."""
    x = np.abs(np.asarray(x, dtype=float))
    S = A + 2.0 * Bt
    hi = S - x
    raw = [np.zeros_like(x), hi, np.full_like(x, Bt), Bt - x,
           np.full_like(x, A + Bt), A + Bt - x, np.full_like(x, S)]
    pts = np.sort(np.stack(raw, axis=1), axis=1)
    pts = np.clip(pts, 0.0, np.maximum(hi, 0.0)[:, None])
    tot = np.zeros_like(x)
    for j in range(pts.shape[1] - 1):
        a, b = pts[:, j], pts[:, j + 1]
        mid = 0.5 * (a + b)
        tot += (b - a) / 6.0 * (_G(a, A, Bt) * _G(a + x, A, Bt)
                                + 4 * _G(mid, A, Bt) * _G(mid + x, A, Bt)
                                + _G(b, A, Bt) * _G(b + x, A, Bt))
    return np.where(hi > 0, tot / (A + 2.0 * Bt / 3.0), 0.0)


def w_exact(trm, A, Bt):
    xs, cs, _ = trm
    return float(np.sum(cs * f_fast(xs, A, Bt)))


_ceil_cache = {}


def ceiling(t, logD, d, A, Bt):
    key = (t, round(A, 6), round(Bt, 6))
    if key not in _ceil_cache:
        n = FIELDS[t]["n"]
        D0 = logD - n * (GAMMA + math.log(4 * math.pi)) - R1
        hint = h_integral(n, A, Bt)
        pole = 4.0 * int_f_inf(A, Bt) / d
        _ceil_cache[key] = (D0 + hint + pole, D0, hint, pole)
    return _ceil_cache[key]


def binned_weights(trm, width=0.02):
    """(x, weight) arrays, W ~= sum weight*f(x); q<=2000 terms exact.
    Grid search only; reported W exact."""
    xs, cs, qs = trm
    exact = qs <= 2000
    bx, bw = list(xs[exact]), list(cs[exact])
    bins = {}
    for x, c in zip(xs[~exact], cs[~exact]):
        k = int(x / width)
        bins[k] = bins.get(k, 0.0) + c
    for k, w in sorted(bins.items()):
        bx.append((k + 0.5) * width)
        bw.append(w)
    return np.asarray(bx), np.asarray(bw)


def optimise_actual(t, trm, logD, d):
    bx, bw = binned_weights(trm)
    best = None

    def scan(Avals, Bvals):
        nonlocal best
        for A in Avals:
            for Bt in Bvals:
                w = float(np.sum(bw * f_fast(bx, A, Bt)))
                marg = w - ceiling(t, logD, d, A, Bt)[0]
                if best is None or marg > best[0]:
                    best = (marg, A, Bt)
    # wide grid: large d (256/512) makes pole nearly free, density
    # optimum already sat at A=Bt=32.5 grid edge
    scan([4.0 * i for i in range(16)],
         [2.0, 4.0, 6.0, 9.0, 13.0, 18.0, 24.0, 32.0, 42.0, 55.0])
    for step in (1.0, 0.25):
        _, A0, B0 = best
        scan([max(0.0, A0 + step * i) for i in range(-4, 5)],
             [max(0.5, B0 + step * i) for i in range(-4, 5)])
    return best[1], best[2]


def checkpoint_w(trm, A, Bt, checkpoints):
    xs, cs, qs = trm
    contrib = cs * f_fast(xs, A, Bt)
    order = np.argsort(qs)
    qs_s, cum = qs[order], np.cumsum(contrib[order])
    out = {}
    for cp in checkpoints:
        i = int(np.searchsorted(qs_s, cp, side="right"))
        out[cp] = float(cum[i - 1]) if i else 0.0
    return out


def gmod(t, r, p):
    n = FIELDS[t]["n"]
    if r == 1:
        return (1 + 4 * n) % p
    a = pow(r, n, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def self_test():
    # f_fast vs scalar on a shape grid incl. wide shapes
    for A, Bt in [(0.0, 10.0), (6.125, 13.375), (32.5, 32.5),
                  (60.0, 55.0), (3.0, 5.0)]:
        xs = np.linspace(0.0, A + 2 * Bt + 1.0, 200)
        err = max(abs(float(f_fast(np.array([x]), A, Bt)[0])
                      - f_plateau(x, A, Bt)) for x in xs)
        assert err < 1e-12, (A, Bt, err)
    for t in (15, 16):
        f = FIELDS[t]
        logD, rd, bslack, d = load_export(t)
        assert (bslack, d) == ((7, 256) if t == 15 else (8, 512))
        excl, s_odd, npr, deg1, s_omitted = ideals(t, 2000)
        # naive degree-1 root counts p<=200, excl S
        deg1_by_p = {}
        for q, lq in excl:
            if abs(lq - math.log(q)) < 1e-12:
                deg1_by_p[q] = deg1_by_p.get(q, 0) + 1
        for p in range(3, 201):
            if p in f["s_fin"] or any(p % k == 0
                                      for k in range(2, int(p ** .5) + 1)):
                continue
            naive = sum(1 for r in range(p) if gmod(t, r, p) == 0)
            assert deg1_by_p.get(p, 0) == naive, (t, p, naive)
        # s_odd only above odd S primes not dividing index
        s_ok_primes = [p for p in f["s_fin"]
                       if p != 2 and f["index"] % p != 0]
        for q, lq in s_odd:
            assert any(q == p ** round(lq / math.log(p))
                       for p in s_ok_primes if p <= 2000), (t, q)
        assert s_omitted == ([2, 3] if t == 15 else [2]), (t, s_omitted)
        trm = terms(excl)
        w = w_exact(trm, A_DENS, BT_DENS)
        c, D0, hint, pole = ceiling(t, logD, d, A_DENS, BT_DENS)
        assert 0 < w < c                    # no crossing by 2000
        bx, bw = binned_weights(trm)
        wb = float(np.sum(bw * f_fast(bx, A_DENS, BT_DENS)))
        assert abs(wb - w) < 0.05, (t, wb, w)
        # mutations: dropping ideals lowers W; incl-S raises W;
        # -2 constant shifts ceiling by exactly 1; checkpoints
        # monotone with endpoint = W
        assert w_exact(terms(excl[:10]), A_DENS, BT_DENS) < w
        if s_odd:   # t15: no Dedekind-valid odd S ideal <=2000
            assert w_exact(terms(excl + s_odd), A_DENS, BT_DENS) > w
        assert abs((D0 - 1 + hint + pole) - (c - 1)) < 1e-12
        pw = checkpoint_w(trm, A_DENS, BT_DENS, [200, 2000])
        assert 0 < pw[200] < pw[2000] and abs(pw[2000] - w) < 1e-9
        print(f"RESULT bddf_plateau_actual_t15_t16 self_test=1 t={t} "
              f"n={f['n']} B={bslack} d={d} rd={rd:.2f} "
              f"primes_le2000={npr} ideals_exclS={len(excl)} "
              f"s_odd_ideals={len(s_odd)} s_omitted={s_omitted} "
              f"W_all_2000={w:.4f} ceiling={c:.4f} margin={w-c:.4f} "
              f"bin_err={abs(wb-w):.4f} f_fast_err_lt=1e-12 "
              f"naive_crosscheck=1 mutations_ok=1 delta_paid=0")
    return 0


def run_t(t, b0, every_primes=PARTIAL_EVERY_PRIMES,
          every_s=PARTIAL_EVERY_S):
    t0 = time.time()
    f = FIELDS[t]
    logD, rd, bslack, d = load_export(t)
    ctx = dict(bslack=bslack, d=d, t0=t0, every_primes=every_primes,
               every_s=every_s,
               ceil=ceiling(t, logD, d, A_DENS, BT_DENS)[0])
    _emit_partial(t, b0, ctx, "start", 0, 0, [], 0)

    def _on_signal(signum, _frame):
        proc = _PARTIAL_STATE.pop("_proc", None)
        if proc is not None:
            proc.terminate()
        st = _PARTIAL_STATE
        w, c = st.get("W", 0.0), st.get("ceil", ctx["ceil"])
        live, excl_ref = st.get("_live"), st.get("_excl")
        if live and excl_ref and live[0] > st.get("p_partial", 0):
            try:  # fresher than last emit; excl complete to live[0]
                w = w_exact(terms(excl_ref), A_DENS, BT_DENS)
                st.update(p_partial=live[0], n_primes=live[1],
                           ideals=len(excl_ref), deg1=live[2], W=w)
            except Exception:
                pass
        rho = f"{c / w:.4f}" if w > 0 else "none"
        print(f"RESULT bddf_plateau_actual_t15_t16_partial t={t} "
              f"B={bslack} d={d} B0={b0} phase=signal "
              f"signal={signum} partial=1 final=0 "
              f"p_partial={st.get('p_partial', 0)} "
              f"primes_seen={st.get('n_primes', 0)} "
              f"ideals_exclS={st.get('ideals', 0)} "
              f"deg1={st.get('deg1', 0)} "
              f"mode=density_opt_partial A={A_DENS:.3f} "
              f"B_taper={BT_DENS:.3f} W_all_partial={w:.4f} "
              f"ceil={c:.4f} margin_partial={w - c:.4f} "
              f"rho_needed_partial={rho} S_excluded=1 "
              f"elapsed_s={time.time() - t0:.1f} "
              f"certified=0 delta_paid=0 grh=1", flush=True)
        raise SystemExit(124 if signum == signal.SIGTERM else 130)

    old = {s: signal.signal(s, _on_signal)
           for s in (signal.SIGTERM, signal.SIGINT)}
    try:
        excl, s_odd, npr, deg1, s_omitted = ideals(t, b0, partial=ctx)
    finally:
        for s, h in old.items():
            signal.signal(s, h)
        for k in ("_proc", "_excl", "_live"):
            _PARTIAL_STATE.pop(k, None)
    t_gp = time.time() - t0
    _emit_partial(t, b0, ctx, "enumerated", b0, npr, excl, deg1)
    trm = terms(excl)
    rows = {}
    # density RESULT first: actual_opt grid must not gate it
    for name, params in [("density_opt", (A_DENS, BT_DENS)),
                         ("actual_opt", None)]:
        A, Bt = params or optimise_actual(t, trm, logD, d)
        w = w_exact(trm, A, Bt)
        c, D0, hint, pole = ceiling(t, logD, d, A, Bt)
        rows[name] = (A, Bt, w, c, w - c)
        print(f"RESULT bddf_plateau_actual_t15_t16 t={t} n={f['n']} "
              f"B={bslack} d={d} rd={rd:.2f} logD={logD:.3f} B0={b0} "
              f"mode={name} A={A:.3f} B_taper={Bt:.3f} "
              f"support={A+2*Bt:.2f} primes={npr} "
              f"ideals_exclS={len(excl)} deg1={deg1} W_all={w:.4f} "
              f"ceil={c:.4f} margin={w-c:.4f} rho_needed={c/w:.4f} "
              f"pole={pole:.4f} h_int={hint:.4f} S_excluded=1 "
              f"certified=0 delta_paid=0 grh=1", flush=True)
    A, Bt, w, c, marg = rows["actual_opt"]
    w_s_gain = w_exact(terms(s_odd), A, Bt) if s_odd else 0.0
    w_s = w + w_s_gain
    print(f"RESULT bddf_plateau_actual_t15_t16 t={t} B0={b0} "
          f"mode=actual_opt_incl_S_odd A={A:.3f} B_taper={Bt:.3f} "
          f"s_odd_ideals={len(s_odd)} s_omitted={s_omitted} "
          f"W_all={w_s:.4f} ceil={c:.4f} margin={w_s-c:.4f} "
          f"rho_needed={c/w_s:.4f} S_odd_gain_lb={w_s_gain:.4f} "
          f"L_is_ClS_quotient=1 certified=0 delta_paid=0 grh=1",
          flush=True)
    cps = [cp for cp in CHECKPOINTS if cp < b0] + [b0]
    pw = checkpoint_w(trm, A, Bt, cps)
    cross = next((cp for cp in cps if pw[cp] >= c), None)
    for cp in cps:
        print(f"RESULT bddf_plateau_actual_t15_t16_checkpoint t={t} "
              f"B0={cp} A={A:.3f} B_taper={Bt:.3f} W_all={pw[cp]:.4f} "
              f"ceil={c:.4f} margin={pw[cp]-c:.4f} "
              f"rho_needed={c/pw[cp]:.4f} delta_paid=0", flush=True)
    if len(cps) >= 2 and cps[-1] > cps[-2]:
        slope = (pw[cps[-1]] - pw[cps[-2]]) / math.log(cps[-1] / cps[-2])
    else:
        slope = float("nan")
    if marg >= 0:
        cross_est = f"crossed_by={cross}"
    elif slope > 0:
        cross_est = f"extrap_cross_B0={b0 * math.exp(-marg / slope):.4g}"
    else:
        cross_est = "extrap_cross_B0=none"
    # tent support-optimised, same excl-S ideals, comparison
    S = math.sqrt(d) * math.log(b0)
    xs, cs, _ = trm
    wt = float(np.sum(cs * np.maximum(0.0, 1.0 - xs / S)))

    def g(x):
        if x == 0.0:
            return f["n"] / S
        return (1 - max(0.0, 1.0 - x / S)) * (
            f["n"] / math.sinh(x) + R1 / (1.0 + math.cosh(x)))
    hint_t = 0.0
    for lo, hi in [(0.0, 1.0), (1.0, 4.0), (4.0, 16.0), (16.0, 64.0),
                   (64.0, 256.0)]:
        nn, h = 400, (hi - lo) / 400
        ssum = g(lo) + g(hi)
        for i in range(1, nn):
            ssum += (4 if i % 2 else 2) * g(lo + i * h)
        hint_t += ssum * h / 3.0
    ct = (logD - f["n"] * (GAMMA + math.log(4 * math.pi)) - R1
          + hint_t + 2 * S / d)
    print(f"RESULT bddf_plateau_actual_t15_t16_summary t={t} B0={b0} "
          f"density_margin={rows['density_opt'][4]:.4f} "
          f"actual_margin={marg:.4f} actual_rho_needed={c/w:.4f} "
          f"inclS_margin={w_s-c:.4f} inclS_rho_needed={c/w_s:.4f} "
          f"cross_checkpoint={cross} slope_last={slope:.3f} "
          f"{cross_est} tent_opt_margin={wt-ct:.4f} "
          f"plateau_gain_margin={marg-(wt-ct):.4f} "
          f"gp_elapsed_s={t_gp:.1f} total_elapsed_s={time.time()-t0:.1f} "
          f"certified=0 delta_paid=0 grh=1", flush=True)
    return rows, w_s - c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, choices=[15, 16], default=None)
    ap.add_argument("--b0-15", type=int, default=FIELDS[15]["b0"])
    ap.add_argument("--b0-16", type=int, default=FIELDS[16]["b0"])
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--partial-every-primes", type=int,
                    default=PARTIAL_EVERY_PRIMES)
    ap.add_argument("--partial-every-s", type=float,
                    default=PARTIAL_EVERY_S)
    a = ap.parse_args()
    assert a.partial_every_primes > 0 and a.partial_every_s > 0
    if a.self_test:
        return self_test()
    ts = [a.t] if a.t else [15, 16]
    b0s = {15: a.b0_15, 16: a.b0_16}
    out = {}
    for t in ts:
        out[t] = run_t(t, b0s[t], a.partial_every_primes,
                       a.partial_every_s)
    if len(ts) == 2:
        print(f"RESULT bddf_plateau_actual_t15_t16_all "
              f"t15_actual_margin={out[15][0]['actual_opt'][4]:.4f} "
              f"t15_inclS_margin={out[15][1]:.4f} "
              f"t16_actual_margin={out[16][0]['actual_opt'][4]:.4f} "
              f"t16_inclS_margin={out[16][1]:.4f} "
              f"certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
