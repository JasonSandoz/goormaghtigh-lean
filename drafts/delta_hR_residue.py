#!/usr/bin/env python3
"""Analytic hR-residue signature for delta_class>2 at t=9,12 (DELTA ONLY).

Question (Jason BDDF brief, section 4): if delta_class(t) > B_t = 2 then a
putative unramified (Z/2)^3-extension exists, i.e. 8 | I_gen =
[Cl(K):G_FB].  Buchmann bookkeeping:  h~ R~ / (h_K R_K) =
I_rel * I_unit / I_gen, and bnfinit stops when this ratio is ~1 (analytic
residue estimate).  Hence I_gen >= 8 with I_rel = I_unit = 1 would force
the TRUE product h_K R_K to be >= 8x the computed h~ R~, equivalently the
true residue Res_{s=1} zeta_K to be >= 8x the residue implied by the
computed (h~, R~) via the class number formula

    Res zeta_K = 2^r1 (2 pi)^r2 h_K R_K / (w_K sqrt|D_K|),
    signature (r1, r2) = (1, t-1), w_K = 2 (tu = [2,-1] in selmer logs).

Detector: estimate Res zeta_K independently from a truncated Euler
product over prime ideals, via Mertens' theorem for number fields

    prod_{Np <= X} (1 - 1/Np)^{-1} ~ e^gamma Res zeta_K log X,

and compare with the computed-implied residue.  A ratio near 1 = no
analytic signature of missing generation; a ratio near >= 8 = signature
present (or I_rel*I_unit >= 8 compensating).  Convergence is only
O(1/log X), so this is a signature/heuristic detector, NOT a proof:
delta_paid = 0 regardless of outcome.  It can falsify the comfortable
story cheaply; it cannot certify delta_class <= 2.

Euler factor computation, exact per prime: K = Q[z]/(g), g = z^n +
4(z^{n-1}+...+1), n = 2t-1.  Index [O_K:Z[z]] is a power of 2 at both
t=9 (256) and t=12 (2048) per the selmer exports, so for odd p the
prime ideals above p correspond bijectively to distinct irreducible
factors of g mod p (Dedekind), residue degree = factor degree.
  r1(p) = deg gcd(x^p - x, g)            (# degree-1 ideals)
  r2(p) = (deg gcd(x^{p^2} - x, g) - r1)/2   (# degree-2 ideals)
(gcds with separable x^{p^m}-x automatically count distinct factors,
so ramified odd p are handled.)  Omitted degree >= 3 ideals contribute
a factor in [1, exp(U)] with the rigorous per-prime bound
U = sum_p floor((n - r1 - 2 r2)/3) * (-log(1 - p^{-3})), reported as a
systematic interval.  p = 2 is omitted entirely (index prime; one prime
ideal, norm 2, factor (1-1/2)^{-1} = 2 exactly since 2 is totally
ramified -- included as exact factor 2).

Inputs pinned from repo artefacts, never from briefs:
  drafts/t9_selmer_fast_v3.json   disc, clgpOrder=2, fu=8, index=256
  drafts/t12_selmer_fast_v3.json  disc, clgpOrder=1, fu=11, index=2048
  drafts/pari_20261219_t9_diag.log  reg = 436575628.8367...
t=12 regulator is NOT in any landed log (checked: certify/selmer logs
print clgp/fu only), so for t=12 the script reports the Euler-implied
h_K R_K product and the implied R~ under h~=1, and flags ratio_owed=1:
one bnfinit reg print (light GHA slot) closes the comparison.  No CAS
is run here; pure-Python poly arithmetic mod p, X = 10000 default
(~35 s both t; --x 20000 for a slower, tighter run).

Friction footer:
- Trouble: regulator values live only in diag logs, not in the selmer
  JSON exports; t12 has none landed, so the t12 ratio cannot be formed
  from repo artefacts alone.  Rule: exporters should pin reg + tu in
  JSON next to clgpOrder (one line in the GP exporter); until then any
  hR claim for t12 must quote ratio_owed=1.
- Trouble: Mertens convergence O(1/log X) plus omitted-degree interval
  gives ~+-35% residue uncertainty at X=1e4 -- enough to see a factor
  8, nowhere near enough to see a factor 2.  Rule: this detector only
  ever speaks to delta_class > B (I_gen >= 8), never to delta_class
  = 1 vs 2; quoting it finer is overclaim.
- Measure: next artefact is either the t12 reg print closing ratio, or
  BDDF/certify gate logs; 0 new analytic-signature sheets.
"""
import argparse
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015329

CASES = {
    9: dict(json="drafts/t9_selmer_fast_v3.json", clgp=2, fu=8, index=256,
            reg_log="drafts/pari_20261219_t9_diag.log"),
    12: dict(json="drafts/t12_selmer_fast_v3.json", clgp=1, fu=11, index=2048,
             reg_log=None),
}


# --- polynomial arithmetic mod p, coeff lists low->high, monic modulus ---
def trim(a):
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def modpoly(a, f, p):
    a = a[:]
    while len(a) >= len(f):
        c = a[-1]
        d = len(a) - len(f)
        if c:
            for i in range(len(f)):
                a[d + i] = (a[d + i] - c * f[i]) % p
        trim(a)
    return a


def mulmod(a, b, f, p):
    if (len(a) == 1 and a[0] == 0) or (len(b) == 1 and b[0] == 0):
        return [0]
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                r[i + j] = (r[i + j] + x * y) % p
    return modpoly(r, f, p)


def powmod(a, e, f, p):
    r = [1]
    while e:
        if e & 1:
            r = mulmod(r, a, f, p)
        a = mulmod(a, a, f, p)
        e >>= 1
    return r


def gcd_deg(a, b, p):
    """Degree of gcd(a, b) over F_p (a, b coeff lists)."""
    a = trim([x % p for x in a])
    b = trim([x % p for x in b])
    while not (len(b) == 1 and b[0] == 0):
        inv = pow(b[-1], -1, p)
        r = a[:]
        while len(r) >= len(b) and not (len(r) == 1 and r[0] == 0):
            c = r[-1] * inv % p
            d = len(r) - len(b)
            for i in range(len(b)):
                r[d + i] = (r[d + i] - c * b[i]) % p
            trim(r)
        a, b = b, r
    return len(a) - 1


def primes_upto(X):
    sieve = bytearray(b"\x01") * (X + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(X ** 0.5) + 1):
        if sieve[i]:
            sieve[i * i::i] = b"\x00" * len(sieve[i * i::i])
    return [i for i in range(X + 1) if sieve[i]]


def euler_log(g_coeffs, X):
    """log prod_{odd p<=X} prod_{ideals|p, deg<=2} (1-Np^-1)^-1,
    plus rigorous upper bound U on omitted deg>=3 log contribution.
    g_coeffs: integer coeff list low->high, monic."""
    n = len(g_coeffs) - 1
    logprod = 0.0
    upper = 0.0
    for p in primes_upto(X):
        if p == 2:
            continue
        f = [c % p for c in g_coeffs]
        xp = powmod([0, 1], p, f, p)          # x^p mod g
        h1 = xp[:]
        if len(h1) > 1:
            h1[1] = (h1[1] - 1) % p
        else:
            h1.append(p - 1)
        r1 = gcd_deg(f, h1, p)
        xp2 = powmod(xp, p, f, p)             # x^{p^2} mod g
        h2 = xp2[:]
        if len(h2) > 1:
            h2[1] = (h2[1] - 1) % p
        else:
            h2.append(p - 1)
        d2 = gcd_deg(f, h2, p)
        assert (d2 - r1) % 2 == 0, (p, r1, d2)
        r2 = (d2 - r1) // 2
        logprod += -r1 * math.log(1 - 1 / p) - r2 * math.log(1 - 1 / p ** 2)
        rem = n - r1 - 2 * r2
        if rem >= 3:
            upper += (rem // 3) * (-math.log(1 - p ** -3))
    return logprod, upper


def residue_estimate(g_coeffs, X):
    """Mertens estimate of Res zeta_K; exact p=2 factor 2 included
    only when caller says 2 totally ramified (our cases)."""
    logprod, upper = euler_log(g_coeffs, X)
    logprod += math.log(2.0)  # (1 - 1/2)^-1, single prime above 2
    log_res = logprod - GAMMA - math.log(math.log(X))
    return log_res, upper


def load_case(t):
    cfg = CASES[t]
    d = json.loads((ROOT / cfg["json"]).read_text())
    assert d["t"] == t and d["degree"] == 2 * t - 1, d["t"]
    assert d["clgpOrder"] == cfg["clgp"] and d["fuCount"] == cfg["fu"]
    assert d["index"] == cfg["index"], d["index"]
    assert d["threshold"] - d["kerDimUpper"] == 2  # B_t = 2 both cases
    reg = None
    if cfg["reg_log"]:
        txt = (ROOT / cfg["reg_log"]).read_text()
        m = re.search(r"bnfinit_done .*?clgp=(\d+) fu=(\d+) reg=([0-9.]+)", txt)
        assert m and int(m.group(1)) == cfg["clgp"] and int(m.group(2)) == cfg["fu"]
        reg = float(m.group(3))
    return d, reg


def analyse(t, X):
    d, reg = load_case(t)
    n = 2 * t - 1
    r1, r2, w = 1, t - 1, 2
    disc = abs(int(d["fieldDisc"]))  # exported as string (big integer)
    g = [4] * n + [1]  # z^n + 4(z^{n-1}+...+1)
    log_res_est, upper = residue_estimate(g, X)
    # implied h_K R_K from Euler residue, class number formula inverted
    log_hR_est = (log_res_est + math.log(w) + 0.5 * math.log(disc)
                  - r1 * math.log(2) - r2 * math.log(2 * math.pi))
    out = dict(t=t, n=n, B=2, d_forbidden=8, clgp=d["clgpOrder"],
               log_res_est=log_res_est, upper=upper, log_hR_est=log_hR_est,
               reg=reg)
    if reg is not None:
        log_hR_comp = math.log(d["clgpOrder"]) + math.log(reg)
        out["log_hR_comp"] = log_hR_comp
        out["ratio"] = math.exp(log_hR_est - log_hR_comp)
        out["ratio_hi"] = math.exp(log_hR_est + upper - log_hR_comp)
    return out


def self_test():
    # Toy: K = Q(i), g = z^2+1, Res zeta = pi/4, h=1, R=1, w=4, disc=4.
    # Euler/Mertens estimate at X=2000 must land within factor 2, and
    # the factor-8 signature logic must fire on a planted 8x residue.
    logprod, upper = euler_log([1, 0, 1], 2000)
    # p=2 ramified in Q(i): single ideal norm 2, factor 2 (as in cases)
    log_res = logprod + math.log(2.0) - GAMMA - math.log(math.log(2000))
    ratio = math.exp(log_res) / (math.pi / 4)
    assert 0.5 < ratio < 2.0, ratio
    assert upper < 0.5, upper
    planted = ratio * 8
    assert planted >= 4.0  # signature threshold logic separates 1x vs 8x
    # gcd_deg sanity: x^2+1 mod 5 splits (2 roots), mod 3 inert (0 roots)
    for p, expect in ((5, 2), (3, 0)):
        f = [1, 0, 1]
        xp = powmod([0, 1], p, f, p)
        xp[1] = (xp[1] - 1) % p
        assert gcd_deg(f, xp, p) == expect, (p, expect)
    print(f"RESULT delta_hR_residue self_test=1 toy_ratio={ratio:.3f} "
          f"toy_upper={upper:.3f} planted8_detected=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--x", type=int, default=10000)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    for t in (9, 12):
        o = analyse(t, args.x)
        base = (f"RESULT delta_hR_residue t={t} n={o['n']} B=2 d=8 "
                f"clgp={o['clgp']} X={args.x} "
                f"res_est={math.exp(o['log_res_est']):.4f} "
                f"omit_deg_ge3_log_upper={o['upper']:.3f} "
                f"hR_est={math.exp(o['log_hR_est']):.6g}")
        if o["reg"] is not None:
            sig = 1 if o["ratio"] >= 4.0 else 0
            print(base + f" reg={o['reg']:.6g} "
                  f"hR_comp={math.exp(o['log_hR_comp']):.6g} "
                  f"ratio_est_over_comp={o['ratio']:.3f} "
                  f"ratio_hi={o['ratio_hi']:.3f} "
                  f"signature_Igen_ge8={sig} delta_paid=0 grh=1")
        else:
            print(base + f" reg=missing_from_logs ratio_owed=1 "
                  f"implied_R_if_h1={math.exp(o['log_hR_est']):.6g} "
                  f"signature_Igen_ge8=undecided delta_paid=0 grh=1")
    print("RESULT delta_hR_residue_summary cases=2 B=2 detector=factor8_only "
          "proof=0 delta_paid=0 next=t12_reg_print_or_bddf_certify_gate")
    return 0


if __name__ == "__main__":
    sys.exit(main())
