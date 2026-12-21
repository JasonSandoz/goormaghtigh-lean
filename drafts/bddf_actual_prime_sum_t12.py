#!/usr/bin/env python3
"""BDDF t12 ACTUAL prime-ideal sum W(B0) vs exact ceiling (delta only).

Replaces the density estimate in drafts/bddf_exact.py for t=12 with the
actual prime ideals of K=Q[z]/(g24), g24=z^23+4(z^22+...+1), n=23,
r1=1, threshold 9, kerDimUpper=7, honest slack B=2, forbidden
unramified degree d=2^(B+1)=8, rd(K)=94.70 from export fieldDisc
(not the pasted brief's ~54).  GRH-conditional ambient; delta_paid=0.

Ceiling (Hughes 2612.01388 Lemma; BDDF Math.Comp. 77 (2008) sec.5;
Miller Acta Arith. 164 (2014) secs.4-5), f even, f(0)=1, autocorrelation:
  W = sum_{split p} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q), Q=Np,
  W <= log|D_K| - n(gamma+log(4pi)) - r1
       + int_0^inf (1-f) H dx + (4 int_0^inf f dx)/d,
  H(x)=n/sinh(x)+r1/(1+cosh(x)).
The "-2" in Hughes is -r1 with r1=2; here r1=1, term is -1.

ACTUAL SUM: factor g24 mod p for every prime p<=B0 (GP factormod,
subprocess; index [O_K:Z[z]]=2048 so odd-p Dedekind mirrors g mod p;
p=2 is ramified, one prime ideal norm 2, added by hand).  Each factor
degree f gives a prime ideal of norm Q=p^f (all degrees, not only
degree 1).  W_all(B0) sums ALL of them as if split: an upper envelope
for any certified subset P, NOT a proof -- a proof needs alpha
witnesses that each p in P splits (class in G_S+2Cl_S), owed.
Skip-safe: dropping ideals only lowers W.

Test function: tent f_S(x)=max(0,1-|x|/S), priced at S=L=log B0
(literal) and S=sqrt(d)L (support-optimised tent, pole 2S/d).
Crossing B0* = smallest checkpoint with W_all >= ceiling, if reached.

Usage: python3 drafts/bddf_actual_prime_sum_t12.py [--b0 250000]
       python3 drafts/bddf_actual_prime_sum_t12.py --self-test
GP located via $GP, PATH, or ~/miniforge3/envs/sage/bin/gp.
No git/Lean/heavy CAS: default B0=250k is ~22k factormod calls.
Friction: density W hid the O(1) Mertens/root-count shift and the
support choice moved B0 by orders of magnitude; rule: quote actual
ideal sum + both supports, never density B0 as calibrated.
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORT = ROOT / "drafts/t12_selmer_fast_v3.json"
GAMMA = 0.5772156649015328606
N, B, D, R1 = 23, 2, 8, 1

def sieve(n):
    bs = bytearray(b"\x01") * (n + 1); bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i*i::i] = b"\x00" * (((n - i*i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]

def gp_path():
    for c in [os.environ.get("GP"), shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT bddf_actual_prime_sum_t12 fail=no_gp delta_paid=0")

def factor_degrees(b0):
    """{p: [factor degrees of g24 mod p]} for odd primes p<=b0, via GP."""
    gp = gp_path()
    # GP: function-wrapped; multi-line top-level statements parse-fail
    script = (
        "main()={my(g=x^23+4*sum(i=0,22,x^i));"
        f"forprime(p=3,{b0}, my(f=factormod(g,p)); print1(p,\":\");"
        "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
        "print())};\nmain();quit;\n")
    out = subprocess.run([gp, "-q"], input=script, capture_output=True,
                         text=True, timeout=3600)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode} {out.stderr[:200]}")
    res = {}
    for line in out.stdout.splitlines():
        line = line.strip()
        if ":" not in line:
            continue
        p, degs = line.split(":", 1)
        # entries deg^exp; distinct factors = prime ideals, exp=e
        res[int(p)] = [(int(x.split("^")[0]), int(x.split("^")[1]))
                       for x in degs.strip().strip("[]").split(",")
                       if x.strip()]
    expect = [p for p in sieve(b0) if p > 2]
    assert sorted(res) == expect, (len(res), len(expect))
    for p, degs in res.items():
        assert sum(f * e for f, e in degs) == N, (p, degs)
    return res

def ideals(b0):
    """[(Q, logQ)] actual prime ideals norm<=b0; p=2 ramified norm 2."""
    out = [(2, math.log(2))]
    for p, degs in factor_degrees(b0).items():
        for f, _e in degs:
            q = p ** f
            if q <= b0:
                out.append((q, f * math.log(p)))
    return sorted(out)

def f_tent(x, S):
    return max(0.0, 1.0 - x / S)

def w_actual(idls, b0, S):
    """W_all: every ideal norm<=b0 counted as split, all m>=1."""
    tot = 0.0
    for q, lq in idls:
        if q > b0:
            break
        m = 1
        while m * lq < S:
            tot += 4 * lq / (q ** m + 1) * f_tent(m * lq, S)
            m += 1
    return tot

def h_integral(S):
    def g(x):
        if x == 0.0:
            return N / S
        return (1 - f_tent(x, S)) * (N / math.sinh(x)
                                      + R1 / (1 + math.cosh(x)))
    def simp(a, b, fa, fb, fm):
        return (b - a) * (fa + 4 * fm + fb) / 6
    def adapt(a, b, eps, fa, fb, fm, whole, depth):
        m = (a + b) / 2; lm, rm = (a + m) / 2, (m + b) / 2
        flm, frm = g(lm), g(rm)
        left = simp(a, m, fa, fm, flm); right = simp(m, b, fm, fb, frm)
        if depth <= 0 or abs(left + right - whole) <= 15 * eps:
            return left + right + (left + right - whole) / 15
        return (adapt(a, m, eps/2, fa, fm, flm, left, depth-1)
                + adapt(m, b, eps/2, fm, fb, frm, right, depth-1))
    tot = 0.0
    for a, b in [(0.0, 1.0), (1.0, 10.0), (10.0, max(S, 60.0))]:
        fa, fb, fm = g(a), g(b), g((a + b) / 2)
        tot += adapt(a, b, 1e-10, fa, fb, fm, simp(a, b, fa, fb, fm), 24)
    return tot

def ceiling(logD, S):
    return (logD - N * (GAMMA + math.log(4 * math.pi)) - R1
            + h_integral(S) + 2 * S / D)

def evaluate(idls, logD, b0):
    L = math.log(b0)
    rows = {}
    for name, S in [("tent", L), ("opt", math.sqrt(D) * L)]:
        w = w_actual(idls, b0, S); c = ceiling(logD, S)
        rows[name] = (S, w, c, w - c)
    return rows

def self_test():
    # GP degrees vs brute roots at small p; degree sum; W monotonic in B0
    fd = factor_degrees(200)
    def gmod(r, p):
        if r == 1: return 93 % p
        a = pow(r, 23, p)
        return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p
    for p, degs in fd.items():
        roots = sum(1 for r in range(p) if gmod(r, p) == 0)
        assert roots == sum(1 for f, _ in degs if f == 1), (p, roots, degs)
    assert any(f == 1 for f, _ in fd[23])  # (23,19) root, prime-reduction
    idls = ideals(200)
    e = json.loads(EXPORT.read_text())
    logD = math.log(abs(int(e["fieldDisc"])))
    r1 = evaluate(idls, logD, 100); r2 = evaluate(idls, logD, 200)
    assert r2["opt"][1] > r1["opt"][1] > 0
    # mutation: dropping ideals lowers W (skip-safe direction)
    assert w_actual(idls[:10], 200, 15.0) < w_actual(idls, 200, 15.0)
    print(f"RESULT bddf_actual_prime_sum_t12 self_test=1 primes_le200="
          f"{len(fd)} ideals_le200={len(idls)} W_opt_200={r2['opt'][1]:.3f} "
          f"ceil_opt_200={r2['opt'][2]:.3f} mutations_ok=1 delta_paid=0")
    return 0

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=250000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["clgpOrder"], e["index"]) == (12, 23, 7, 9, 1, 2048)
    assert e["threshold"] - e["kerDimUpper"] == B and D == 2 ** (B + 1)
    logD = math.log(abs(int(e["fieldDisc"]))); rd = math.exp(logD / N)
    idls = ideals(a.b0)
    # checkpoints: geometric, plus final b0; crossing = first surplus>=0
    cps = sorted({int(100 * 1.5 ** k) for k in range(40)
                  if 100 * 1.5 ** k < a.b0} | {a.b0})
    cross = {"tent": None, "opt": None}
    for b0 in cps:
        rows = evaluate(idls, logD, b0)
        for name in cross:
            if cross[name] is None and rows[name][3] >= 0:
                cross[name] = b0
    rows = evaluate(idls, logD, a.b0)
    deg1 = sum(1 for q, _ in idls if q <= a.b0)
    for name, (S, w, c, surplus) in rows.items():
        print(f"RESULT bddf_actual_prime_sum_t12 t=12 n=23 B=2 d=8 "
              f"rd={rd:.2f} logD={logD:.3f} B0={a.b0} mode={name} "
              f"S={S:.2f} ideals={deg1} W_all={w:.3f} ceiling={c:.3f} "
              f"surplus={surplus:.3f} cross_B0={cross[name]} "
              f"all_split_assumed=1 witnesses_owed=1 delta_paid=0 grh=1")
    return 0

if __name__ == "__main__":
    sys.exit(main())
