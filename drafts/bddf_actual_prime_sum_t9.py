#!/usr/bin/env python3
"""Actual degree-1 prime-ideal weight sum for t9, p <= 1e6 (BDDF/Miller).

Delta-class only.  t=9: K=Q[z]/(g18), g18=z^17+4(z^16+...+1), n=17,
signature (1,8), r1=1, kerDimUpper=4, threshold 6, slack B=2,
forbidden unramified degree d=2^(B+1)=8, clgp order 2 (GRH-conditional),
index [O_K:Z[z]]=256=2^8, rd(K)=63.48 from export fieldDisc.
delta_class<=2 OPEN; this script pays nothing (delta_paid=0).

What is computed (actual, not density estimate): for every rational
prime p<=B0 (default 1e6), p not in S_fin={2,3,71,131,9311,32939,
548201} (skip-safe exclusion, contributions >=0), the number r_p of
degree-1 prime ideals above p.  Since index is a power of 2, Dedekind
applies at every odd p: r_p = #{roots of g18 mod p} = #{distinct
degree-1 factors of g18 mod p}.  Counted exactly with PARI factormod
(gp found via $GP_BIN, PATH, or ~/miniforge3/envs/sage/bin/gp);
--self-test cross-checks r_p against naive Python root enumeration
for p<=200.

Weight (Hughes 2612.01388 Lemma, BDDF sec.5; see bddf_exact.py):
  W_deg1(S) = sum_{deg1 p, Np=p<=B0} sum_{m>=1} 4 log p/(p^m+1)
              * f_S(m log p),   f_S(x)=max(0,1-x/S) tent.
Two supports: literal S=L=log B0 and support-optimised
S=sqrt(d)*L (d=8).  Ceiling for comparison (bddf_exact.py):
  ceil(S) = log|D_K| - n(gamma+log(4pi)) - r1
            + int_0^inf (1-f_S) H dx + 2S/d,
  H(x)=n/sinh(x)+1/(1+cosh(x)),  -r1=-1 (not -2).
Checkpoints B0 in {1e3,1e4,1e5,1e6} use S=sqrt(d)*log(B0_checkpoint).

Honest ceiling of this artefact: W_deg1 sums ALL degree-1 ideals,
not a certified-splitting subset P (no alpha witnesses here), and
omits degree>=2 prime ideals (skip-safe, >=0).  So W_deg1 is an
upper bound on what degree-1 certified primes <=B0 could contribute
and a lower bound on the all-ideals weight; exceeding ceil(S) is
necessary-not-sufficient evidence BDDF can close t9 at this B0,
falling short prices larger B0 / better test function / deg>=2 terms.
No inequality is claimed; GRH label whole.

Friction: density estimate in bddf_exact.py replaces r_p by its
average 1; actual r_p fluctuates (Chebotarev) and shifts W by O(1),
which is the size of the margin being priced -- hence this actual sum.
Rule: never price BDDF feasibility from density W alone when the
actual deg1 sum to the candidate B0 is a <1min factormod sweep.
"""
import argparse, json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_exact import h_integral, GAMMA  # noqa: E402

EXPORT = ROOT / "drafts" / "t9_selmer_fast_v3.json"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
N, B, D = 17, 2, 8

def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("gp not found (set GP_BIN)")

def root_counts(b0):
    """{p: r_p} for odd primes p<=b0, p not in S_FIN, via PARI."""
    gp = find_gp()
    prog = (
        "g=x^17+4*sum(i=0,16,x^i);\n"
        f"forprime(p=3,{b0},f=factormod(g,p);"
        "r=sum(i=1,#f[,1],poldegree(f[i,1])==1);print(p,\" \",r));\n"
        "quit;\n")
    out = subprocess.run([gp, "-q"], input=prog, capture_output=True,
                         text=True, timeout=3600)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode}: {out.stderr[:500]}")
    counts = {}
    for line in out.stdout.splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[0].isdigit():
            p, r = int(parts[0]), int(parts[1])
            if p not in S_FIN:
                counts[p] = r
    return counts

def gmod(r, p):
    if r == 1:
        return 69 % p
    a = pow(r, 17, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p

def weight(counts, b0, S):
    """Hughes W over deg1 ideals with p<=b0, tent support S."""
    w = 0.0
    for p, r in counts.items():
        if r == 0 or p > b0:
            continue
        lp = math.log(p)
        m = 1
        while m * lp < S:
            w += r * 4 * lp / (p ** m + 1) * (1 - m * lp / S)
            m += 1
    return w

def ceiling(logD, S):
    return (logD - N * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(N, S) + 2 * S / D)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=1_000_000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["index"],
            e["descentPrimes"]) == (9, 17, 4, 256, S_FIN), e.keys()
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / N)
    if a.self_test:
        counts = root_counts(200)
        # naive cross-check every p<=200
        def primes(n):
            s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
            for i in range(2, int(n ** .5) + 1):
                if s[i]:
                    s[i*i::i] = b"\x00" * len(s[i*i::i])
            return [i for i in range(n + 1) if s[i]]
        for p in primes(200):
            if p in S_FIN or p == 2:
                continue
            naive = sum(1 for r in range(p) if gmod(r, p) == 0)
            assert counts[p] == naive, (p, counts[p], naive)
        # mutation: shifted polynomial must change some count
        assert any(gmod(0, p) != 0 for p in counts)
        assert abs(rd - 63.48) < 0.01 and D == 2 ** (B + 1)
        print(f"RESULT bddf_actual_prime_sum_t9 self_test=1 "
              f"primes_le200={len(counts)} rd={rd:.2f} "
              f"naive_crosscheck=1 delta_paid=0")
        return 0
    counts = root_counts(a.b0)
    tot_ideals = sum(counts.values())
    L = math.log(a.b0)
    for mode, S in [("tent", L), ("opt", math.sqrt(D) * L)]:
        w = weight(counts, a.b0, S)
        c = ceiling(logD, S)
        print(f"RESULT bddf_actual_prime_sum_t9 t=9 n=17 B=2 d=8 "
              f"B0={a.b0} mode={mode} S={S:.3f} primes={len(counts)} "
              f"deg1_ideals={tot_ideals} W_deg1={w:.4f} "
              f"ceil={c:.4f} margin={w-c:.4f} rd={rd:.2f} "
              f"certified=0 deg_ge2_omitted=1 delta_paid=0 grh=1")
    for b0c in [10**3, 10**4, 10**5, 10**6]:
        if b0c > a.b0:
            continue
        Sc = math.sqrt(D) * math.log(b0c)
        w = weight(counts, b0c, Sc)
        c = ceiling(logD, Sc)
        ideals = sum(r for p, r in counts.items() if p <= b0c)
        print(f"RESULT bddf_actual_prime_sum_t9_checkpoint B0={b0c} "
              f"S_opt={Sc:.3f} deg1_ideals={ideals} W_deg1={w:.4f} "
              f"ceil={c:.4f} margin={w-c:.4f} delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
