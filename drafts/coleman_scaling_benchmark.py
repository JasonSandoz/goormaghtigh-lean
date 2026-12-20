#!/usr/bin/env python3
"""Coleman scaling benchmark for C_t (H2 critical path).

Friction header (agents.md self-improving loop):
- Purpose: measure Sage BBK Coleman cost vs genus g=t-1 BEFORE
  promising Coleman data at Branch A/B t. One number per
  (t, p, prec): wall time by stage + peak RSS for the log-D0
  integral int_P^Q on basis, P/Q the known points. This is a
  scaling probe, NOT Coleman data: no annihilator rows, no c0,
  no lead gate, nothing here feeds a certificate.
- Model traps, all hit 2026-12-19, do not rediscover:
  (1) Coleman methods live on HyperellipticCurve_padic_field,
      not on the curve over QQ: HK = H.change_ring(Qp(p, prec))
      first, then HK.coleman_integrals_on_basis(P, Q) returns
      2g values int x^i dx/(2y), i=0..2g-1.
  (2) Sage refuses non-monic f ("polynomial must be monic") and
      h != 0 (NotImplementedError), so neither desk model
      x^2+x = f_t(y) nor W^2 = 4 f_t(y)+1 (leading coeff 4)
      works. Use the scaled monic model: desk base y = 4X,
      W = 2x+1 = 4^t V, d = 2t-1,
        V^2 = sum_{i=1}^d X^i / 4^(d-i) + 1/4^(d+1).
      Known points (y,x)=(0,0),(0,-1) become P=(0,1/4^t),
      Q=(0,-1/4^t). Denominators are powers of 4, units at
      odd p, so good reduction is unchanged.
  (3) PolynomialRing variable MUST be 'x': with 'y' the
      Frobenius code dies on a ring mismatch (x-ring vs y-ring).
  (4) Endgame centre P* (Branch B, y=2 mod 9, x=1 mod 3) is
      NOT benchmarked: its residue point mod 3 is Weierstrass
      (W = 2x+1 = 0 mod 3), and both algorithms fail there
      (frobenius: sqrt extension NotImplementedError;
      teichmuller: IndexError, empty lift list). Lead-gate c0
      needs boundary-point machinery, separate design; a
      benchmark that crashes at t=7 measures nothing.
- Prime choice mirrors production: p=3 when 3 does not divide
  t (good reduction), p=5 when 3 | t (p=3 is bad reduction,
  deg gcd(g,g') mod 3 = 2t-2; p=5 good for t=6,9,12,15,18,21).
  Good reduction is rechecked in-script (pure Python gcd)
  before any Sage call; a bad (t,p) case is recorded as
  skipped, never silently re-primed.
- One heavy CAS job at a time (agents.md): run this only when
  the serial CAS queue is free. Per-case timeout via SIGALRM
  (default 600s) so one genus cannot eat the queue; a timeout
  is a recorded result (status=timeout), not a crash, and
  later cases still run only if --continue-after-timeout,
  since scaling past a timeout genus is usually pointless.
- Output: one JSON object per case (JSONL, --out), stage
  timings, peak RSS (ru_maxrss, KiB on Linux), valuations of
  the 2g integrals as a sanity fingerprint (log D0 must not
  vanish to precision), RESULT line last on every exit path.
  Record Sage version + prec in every record: timings without
  them are not citable (CAS logs self-describe rule).
- --self-test and --plan are pure Python, no Sage, safe while
  another CAS job runs. Real runs need the Sage env python:
    PATH=$HOME/miniforge3/envs/sage/bin:$PATH \
      ~/miniforge3/envs/sage/bin/python \
      drafts/coleman_scaling_benchmark.py --ts 7,8,10 --prec 10
  (PATH prefix matters: sage imports gap at startup and dies
  with FileNotFoundError 'gap' without it; Sage 10.10 here.)

Usage:
  python3 drafts/coleman_scaling_benchmark.py --self-test
  python3 drafts/coleman_scaling_benchmark.py --plan
  sage-env python drafts/coleman_scaling_benchmark.py \
      --ts 6,7,8,9,10,11,12,13,14 --prec 10 \
      --out drafts/coleman_scaling_20261219.jsonl
  sage-env python drafts/coleman_scaling_benchmark.py \
      --ts 7 --prec 5,10,20        # precision sweep at fixed t
"""
import argparse
import json
import resource
import signal
import sys
import time
from fractions import Fraction


# ---------- pure-Python helpers (self-test / plan) ----------

def poly_mod(coeffs, p):
    out = [c % p for c in coeffs]
    while out and out[-1] == 0:
        out.pop()
    return out


def poly_rem(a, b, p):
    a = poly_mod(a[:], p)
    b = poly_mod(b, p)
    if not b:
        raise ZeroDivisionError("poly_rem by zero")
    inv_lead = pow(b[-1], -1, p)
    while len(a) >= len(b) and a:
        coeff = a[-1] * inv_lead % p
        shift = len(a) - len(b)
        for i, bc in enumerate(b):
            a[shift + i] = (a[shift + i] - coeff * bc) % p
        a = poly_mod(a, p)
    return a


def good_reduction(t, p):
    """gcd(g_t, g_t') = 1 mod p, g_t = 4 f_t + 1 (desk model)."""
    g = [1] + [4] * (2 * t - 1)
    gp = [4 * i for i in range(1, 2 * t)]
    a, b = poly_mod(g, p), poly_mod(gp, p)
    while b:
        a, b = b, poly_rem(a, b, p)
    return len(a) <= 1


def scaled_model_coeffs(t):
    """Coeffs (low->high) of monic scaled model, as Fractions.

    V^2 = sum_{i=1}^d X^i/4^(d-i) + 1/4^(d+1), d = 2t-1.
    Leading coeff (i=d) is exactly 1: Sage monic requirement.
    """
    d = 2 * t - 1
    coeffs = [Fraction(1, 4 ** (d + 1))]
    coeffs += [Fraction(1, 4 ** (d - i)) for i in range(1, d + 1)]
    return coeffs


def auto_prime(t):
    return 5 if t % 3 == 0 else 3


def make_cases(ts, precs, prime):
    cases = []
    for t in ts:
        p = auto_prime(t) if prime == "auto" else int(prime)
        for prec in precs:
            cases.append({"t": t, "genus": t - 1, "p": p,
                          "prec": prec,
                          "good_reduction": good_reduction(t, p)})
    return cases


def peak_rss_kib():
    return resource.getrusage(resource.RUSAGE_SELF).ru_maxrss


class CaseTimeout(Exception):
    pass


def _alarm(signum, frame):
    raise CaseTimeout()


# ---------- Sage benchmark case ----------

def run_case(case, timeout_s):
    """One Coleman log-D0 integral; returns record dict."""
    t, p, prec = case["t"], case["p"], case["prec"]
    rec = dict(case)
    if not case["good_reduction"]:
        rec.update(status="skipped_bad_reduction", seconds=0.0)
        return rec
    from sage.all import HyperellipticCurve, PolynomialRing, QQ, Qp
    from sage.version import version as sage_version
    rec["sage_version"] = str(sage_version)

    signal.signal(signal.SIGALRM, _alarm)
    signal.setitimer(signal.ITIMER_REAL, timeout_s)
    t0 = time.time()
    try:
        # Variable name 'x' is load-bearing (friction header (3)).
        R = PolynomialRing(QQ, "x")
        x = R.gen()
        f = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
                for i, c in enumerate(scaled_model_coeffs(t)))
        H = HyperellipticCurve(f)
        assert H.genus() == t - 1, (H.genus(), t)
        rec["seconds_build"] = round(time.time() - t0, 3)

        t1 = time.time()
        HK = H.change_ring(Qp(p, prec))
        P = HK(0, QQ(1) / QQ(4) ** t)
        Q = HK(0, -QQ(1) / QQ(4) ** t)
        rec["seconds_change_ring"] = round(time.time() - t1, 3)

        t1 = time.time()
        vals = HK.coleman_integrals_on_basis(P, Q)
        rec["seconds_integral"] = round(time.time() - t1, 3)
    except CaseTimeout:
        rec.update(status="timeout", seconds=round(time.time() - t0, 3),
                   peak_rss_kib=peak_rss_kib())
        return rec
    except Exception as e:  # recorded, not fatal to the sweep
        rec.update(status="error", error=f"{type(e).__name__}: {e}",
                   seconds=round(time.time() - t0, 3),
                   peak_rss_kib=peak_rss_kib())
        return rec
    finally:
        signal.setitimer(signal.ITIMER_REAL, 0)

    vals = list(vals)
    rec["n_integrals"] = len(vals)          # expect 2g
    rec["valuations"] = [int(v.valuation()) for v in vals]
    # Sanity: log D0 must not vanish to working precision.
    rec["log_nonzero"] = any(v < prec - 1 for v in rec["valuations"])
    rec.update(status="ok" if rec["log_nonzero"] else "log_vanished",
               seconds=round(time.time() - t0, 3),
               peak_rss_kib=peak_rss_kib())
    return rec


# ---------- self-test / plan / main ----------

def self_test():
    assert good_reduction(7, 3) and good_reduction(13, 3)
    assert good_reduction(19, 3) and good_reduction(8, 3)
    assert not good_reduction(6, 3) and good_reduction(6, 5)
    assert not good_reduction(21, 3) and good_reduction(21, 5)
    for t in (6, 7, 13, 21):
        coeffs = scaled_model_coeffs(t)
        assert len(coeffs) == 2 * t
        assert coeffs[-1] == 1                      # monic
        assert coeffs[0] == Fraction(1, 4 ** (2 * t))
        # P=(0,1/4^t) on curve: (1/4^t)^2 = const term.
        assert Fraction(1, 4 ** t) ** 2 == coeffs[0]
    cases = make_cases([6, 7, 12], [10], "auto")
    assert [(c["t"], c["p"]) for c in cases] == [(6, 5), (7, 3), (12, 5)]
    assert all(c["good_reduction"] for c in cases)
    bad = make_cases([6], [10], "3")
    assert bad[0]["good_reduction"] is False
    print("self-test: good reduction, scaled monic model, "
          "auto-prime cases all OK")
    print("RESULT exit=0 self_test=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ts", default="6,7,8,9,10,11,12,13,14",
                    help="comma list of t values")
    ap.add_argument("--prec", default="10",
                    help="comma list of p-adic precisions")
    ap.add_argument("--prime", default="auto",
                    help="'auto' (5 if 3|t else 3) or a prime")
    ap.add_argument("--timeout-per-case", type=float, default=600.0)
    ap.add_argument("--continue-after-timeout", action="store_true")
    ap.add_argument("--out", default=None, help="JSONL output path")
    ap.add_argument("--plan", action="store_true",
                    help="print cases, run nothing (pure Python)")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    if args.self_test:
        return self_test()

    ts = [int(s) for s in args.ts.split(",") if s.strip()]
    precs = [int(s) for s in args.prec.split(",") if s.strip()]
    if any(t < 3 for t in ts) or any(pr < 2 for pr in precs):
        print("need t >= 3 and prec >= 2")
        print("RESULT exit=2 bad_args=1")
        return 2
    cases = make_cases(ts, precs, args.prime)

    if args.plan:
        for c in cases:
            print(f"t={c['t']} genus={c['genus']} p={c['p']} "
                  f"prec={c['prec']} "
                  f"good_reduction={c['good_reduction']}")
        print(f"RESULT exit=0 plan=1 cases={len(cases)}")
        return 0

    out_fh = open(args.out, "a") if args.out else None
    n_ok = n_timeout = n_error = 0
    t_start = time.time()
    try:
        for case in cases:
            rec = run_case(case, args.timeout_per_case)
            print(json.dumps(rec), flush=True)
            if out_fh:
                out_fh.write(json.dumps(rec) + "\n")
                out_fh.flush()
            if rec["status"] == "ok":
                n_ok += 1
            elif rec["status"] == "timeout":
                n_timeout += 1
                if not args.continue_after_timeout:
                    print("stopping sweep after timeout "
                          "(--continue-after-timeout to override)")
                    break
            elif rec["status"] in ("error", "log_vanished"):
                n_error += 1
    finally:
        if out_fh:
            out_fh.close()
    print(f"RESULT exit=0 cases={len(cases)} ok={n_ok} "
          f"timeout={n_timeout} error={n_error} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
