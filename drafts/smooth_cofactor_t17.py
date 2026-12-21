#!/usr/bin/env python3
"""Smooth-cofactor census yield at t17 (delta only).

Theorem shape (external design, audited here only as a counting gate):
census = every prime ideal of O_K, K=Q[z]/(g34), g=x^33+4*sum_{i<33}x^i,
with norm <= B_small=10000, plus S ideals, assumed certified split in the
putative unramified elementary 2-extension L/K (d=2^(B+1)=256, B=7).
If alpha in Z[z] (subset O_K; index=2^16) has |N(alpha)| = q*h with
q prime > B_small, v_q(N)=1, gcd(q,h)=1, and every prime power
r^v || h satisfying r^v <= B_small, then the q-part of (alpha) is a
single degree-1 prime P, every prime ideal dividing (h) has norm
dividing some r^v <= B_small hence lies in the census, and
[P] in G_census in Cl_S/2Cl_S: P is certified split, conditional on
the census certification itself.  No LLL, no a^2 parity check.

This script measures YIELD only: census size/weight, and distinct q
hit by sparse alpha families, with plateau BDDF weight
w(q)=sum_m 4*log(q)/(q^m+1) * f(m*log q), f = autocorrelation of
trapezoid G (drafts/bddf_plateau.py), actual-opt t17 A=40.5 Bt=71.5.
Ceiling: log|D_K|-n(gamma+log4pi)-1+int(1-f)H+(4 int f)/d, n=33.
Prior actual-sum gate: margin -18.35 at B0=1e6 counting EVERY ideal
<=1e6 as split (bddf_plateau_actual_t17_t19.py); extrapolated
all-split crossing B0~1.1e8.  Smooth cofactor must therefore certify
essentially all prime ideals up to ~1e8 to close; this script prices
what sparse families actually deliver against that.

Families (deterministic):
 A exhaustive a+b*z^k, a in [-10,10], b in [-2,2]\\0, k=1..32
 B sample 60000: trinomial a+-z^k+-z^l, a in [-2,2]
 C sample 60000: a + sum of 4 signed z^e (e distinct 1..32), a in [-1,1]
 D sample 40000: a+b*z^k+c*z^l, a in [-3,3], b,c in [-2,2]\\0
 (coefficients must be tiny: |N(alpha)| grows like coeff^33; a first
 run with a in [-100,100] discarded 98% of candidates at |N|>=2^64
 and gained W_smooth=0.04 -- recorded, families rescaled)
Norms by GP norm(Mod(alpha,g)) batch; smoothness by numpy trial
division primes<=10000 (candidates |N|>=2^64 discarded, labelled);
remainder primality deterministic Miller-Rabin <2^64; distinct q
root-identified by exact gcd(g,alpha) mod q of degree 1 asserted.
Census ideals via GP factormod odd p<=10000 (p=2 omitted: 2|index,
Dedekind invalid; census count/weight is a lower bound), degree
checksum sum f*e=n per prime asserted.

Ceiling whole: census certification NOT done here (principal/pairing
witnesses per census ideal owed; computed clgp trivial is GRH),
certified=0, delta_paid=0, GRH retained, Poitou-in-Lean owed.
Usage: python3 drafts/smooth_cofactor_t17.py [--self-test]
No git/Lean/heavy CAS dispatch. RESULT summary last.
Friction: GP factor(N,10000) still fully factors the remainder and
timed out at 20000 candidates; rule: GP for norms only, smoothness
by vectorised trial division, never factor() as a sieve.
"""
import argparse, json, math, os, random, shutil, subprocess, sys, time
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402

T, N, B, D, INDEX = 17, 33, 7, 256, 65536
B_SMALL = 10000
A_PLAT, BT_PLAT = 40.5, 71.5


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT smooth_cofactor_t17 fail=no_gp delta_paid=0")


def load_field():
    e = json.loads((ROOT / "drafts/t17_selmer_fast_v3.json").read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"], e["threshold"],
            e["index"]) == (T, N, 7, 14, INDEX)
    assert e["threshold"] - e["kerDimUpper"] == B and D == 2 ** (B + 1)
    logD = math.log(abs(int(e["fieldDisc"])))
    assert abs(math.exp(logD / N) - 149.03) < 0.01
    return logD, e["descentPrimes"]


def primes_upto(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]


def weight(q):
    lq, tot, m = math.log(q), 0.0, 1
    while True:
        term = 4.0 * lq / (q ** m + 1.0) * f_plateau(m * lq, A_PLAT, BT_PLAT)
        tot += term
        if term < 1e-14 or m > 60:
            return tot
        m += 1


def is_prime_64(n):
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    # deterministic for n < 2^64
    for a in (2, 325, 9375, 28178, 450775, 9780504, 1795265022):
        if a % n == 0:
            continue
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def poly_mod(poly, q):
    p = [c % q for c in poly]
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def poly_rem(a, b, q):
    a = poly_mod(a[:], q)
    inv_lead = pow(b[-1], -1, q)
    while len(a) >= len(b) and a != [0]:
        coeff = a[-1] * inv_lead % q
        shift = len(a) - len(b)
        for i, bc in enumerate(b):
            a[shift + i] = (a[shift + i] - coeff * bc) % q
        a = poly_mod(a, q)
    return a


def gcd_degree_mod_q(alpha_coeffs, q):
    """deg gcd(g, alpha) mod q; g coeffs [4]*33+[1] low-first."""
    a = poly_mod([4] * N + [1], q)
    b = poly_mod(alpha_coeffs, q)
    while b != [0]:
        a, b = b, poly_rem(a, b, q)
    return len(a) - 1


def census(s_fin):
    """Odd-p prime ideals norm<=B_SMALL via GP factormod. Returns
    (count, weight, deg1_count, n_primes). p=2 omitted (2|index)."""
    prog = (f"main()={{my(g=x^{N}+4*sum(i=0,{N-1},x^i));"
            f"forprime(p=3,{B_SMALL},my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print())};\nmain();\nquit;\n")
    out = subprocess.run([gp_path(), "-q"], input=prog, capture_output=True,
                         text=True, timeout=300)
    assert out.returncode == 0, out.stderr[-500:]
    count = deg1 = npr = 0
    wtot = 0.0
    last = 0
    for line in out.stdout.splitlines():
        if ":" not in line:
            continue
        ps, degs = line.split(":", 1)
        p = int(ps)
        assert p > last
        last, npr = p, npr + 1
        tot = 0
        for x in degs.strip().strip("[]").split(","):
            if not x.strip():
                continue
            fdeg, exp = (int(v) for v in x.split("^"))
            tot += fdeg * exp
            q = p ** fdeg
            if q <= B_SMALL:
                count += 1
                deg1 += fdeg == 1
                wtot += weight(q)
        assert tot == N, (p, tot)
    assert npr == len(primes_upto(B_SMALL)) - 1  # odd primes only
    return count, wtot, deg1, npr


def families():
    """List of (family, coeffs low-first length N)."""
    out = []
    for a in range(-10, 11):
        for b in (-2, -1, 1, 2):
            for k in range(1, N):
                c = [0] * N
                c[0] += a
                c[k] += b
                out.append(("A", c))
    rng = random.Random(17)
    for _ in range(60000):
        c = [0] * N
        c[0] += rng.randint(-2, 2)
        for e in rng.sample(range(1, N), 2):
            c[e] += rng.choice([-1, 1])
        out.append(("B", c))
    for _ in range(60000):
        c = [0] * N
        c[0] += rng.randint(-1, 1)
        for e in rng.sample(range(1, N), 4):
            c[e] += rng.choice([-1, 1])
        out.append(("C", c))
    for _ in range(40000):
        c = [0] * N
        c[0] += rng.randint(-3, 3)
        for e in rng.sample(range(1, N), 2):
            c[e] += rng.choice([-2, -1, 1, 2])
        out.append(("D", c))
    return out


def gp_norms(cands):
    lines = ["default(parisize,500000000);",
             f"main()={{my(g=x^{N}+4*sum(i=0,{N-1},x^i));"]
    for _, c in cands:
        terms = "+".join(f"({v})*x^{i}" for i, v in enumerate(c) if v)
        lines.append(f"print(norm(Mod({terms or '0'},g)));")
    lines += ["};", "main();", "quit;"]
    out = subprocess.run([gp_path(), "-q"], input="\n".join(lines),
                         capture_output=True, text=True, timeout=900)
    assert out.returncode == 0, out.stderr[-500:]
    norms = [int(x) for x in out.stdout.split()
             if x.lstrip("-").isdigit()]
    assert len(norms) == len(cands), (len(norms), len(cands))
    return norms


def sieve(cands, norms):
    """Returns hits list of (family, q, coeffs, max_prime_power_h)."""
    idx = [i for i, v in enumerate(norms) if 1 < abs(v) < 2 ** 64]
    discarded_big = sum(1 for v in norms if abs(v) >= 2 ** 64)
    rem = np.array([abs(norms[i]) for i in idx], dtype=np.uint64)
    max_pp = np.ones(len(idx), dtype=np.uint64)
    bad = np.zeros(len(idx), dtype=bool)
    for p in primes_upto(B_SMALL):
        div = rem % np.uint64(p) == 0
        if not div.any():
            continue
        exp = np.zeros(len(idx), dtype=np.int64)
        while div.any():
            rem[div] //= np.uint64(p)
            exp[div] += 1
            div = rem % np.uint64(p) == 0
        pp = np.power(np.uint64(p), exp.astype(np.uint64),
                      where=exp > 0, out=np.ones(len(idx), dtype=np.uint64))
        # p^exp may overflow uint64 only if exp huge; exp<=63 for p=2,
        # p^exp<=|N|<2^64 by construction since it divided |N|.
        max_pp = np.maximum(max_pp, pp)
        bad |= pp > B_SMALL
    hits, composite_rem, census_only = [], 0, 0
    for j, i in enumerate(idx):
        r = int(rem[j])
        if r == 1:
            census_only += 1
        elif not bad[j] and r > B_SMALL and is_prime_64(r):
            hits.append((cands[i][0], r, cands[i][1], int(max_pp[j])))
        elif r > 1:
            composite_rem += 1
    return hits, discarded_big, census_only, composite_rem


def self_test():
    # known: N(1+z^16)=641*6700417, h=641<=B_SMALL, q prime
    assert 641 * 6700417 == 4294967297 and is_prime_64(6700417)
    assert not is_prime_64(6700417 * 641)
    c = [0] * N
    c[0] = 1
    c[16] = 1
    assert gp_norms([("A", c)])[0] == 4294967297
    assert gcd_degree_mod_q(c, 6700417) == 1
    # mutation: scaled alpha 2^14*(1+z^16): prime power 2^14>B_SMALL bad
    c2 = [v * 2 ** 14 for v in c]
    hits, *_ = sieve([("A", c2)], [4294967297 * 2 ** 14])
    assert hits == []
    hits, *_ = sieve([("A", c)], [4294967297])
    assert len(hits) == 1 and hits[0][1] == 6700417 and hits[0][3] == 641
    # mutation: q^2 remainder is not a hit
    hits, *_ = sieve([("A", c)], [641 * 6700417 ** 2])
    assert hits == []
    print("RESULT smooth_cofactor_t17 self_test=1 known_hit=6700417 "
          "mutations_rejected=2 delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    t0 = time.time()
    logD, s_fin = load_field()
    ceil = (logD - N * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(N, A_PLAT, BT_PLAT)
            + 4 * int_f_inf(A_PLAT, BT_PLAT) / D)
    cen_count, cen_w, cen_deg1, cen_npr = census(s_fin)
    print(f"census B_small={B_SMALL} ideals_odd={cen_count} "
          f"deg1={cen_deg1} primes={cen_npr} W_census_lb={cen_w:.4f} "
          f"ceiling={ceil:.4f} deficit_after_census={ceil - cen_w:.4f}")
    cands = families()
    norms = gp_norms(cands)
    hits, big, census_only, comp = sieve(cands, norms)
    by_fam = {}
    for fam, q, coeffs, mpp in hits:
        by_fam.setdefault(fam, []).append((q, coeffs, mpp))
    distinct = {}
    for fam, q, coeffs, mpp in hits:
        distinct.setdefault(q, (fam, coeffs, mpp))
    # exact root identification on distinct q
    bad_gcd = 0
    for q, (fam, coeffs, mpp) in distinct.items():
        if gcd_degree_mod_q(coeffs, q) != 1:
            bad_gcd += 1
    assert bad_gcd == 0, bad_gcd
    w_smooth = sum(weight(q) for q in distinct)
    decades = {}
    for q in distinct:
        decades[int(math.log10(q))] = decades.get(int(math.log10(q)), 0) + 1
    fam_str = ",".join(
        f"{f}:hits{len(by_fam.get(f, []))}/distinct"
        f"{len({q for q, _, _ in by_fam.get(f, [])})}"
        for f in "ABCD")
    dec_str = ",".join(f"1e{d}:{decades[d]}" for d in sorted(decades))
    total_w = cen_w + w_smooth
    print(f"candidates={len(cands)} discarded_ge2^64={big} "
          f"census_only={census_only} composite_remainder={comp} "
          f"hits={len(hits)} distinct_q={len(distinct)} {fam_str}")
    print(f"distinct_by_decade {dec_str}")
    useful = {q: v for q, v in distinct.items() if q <= 10 ** 8}
    w_useful = sum(weight(q) for q in useful)
    print(f"useful_q_le1e8 distinct={len(useful)} W_useful={w_useful:.4f}")
    print(f"W_smooth={w_smooth:.4f} W_census_plus_smooth_lb={total_w:.4f} "
          f"ceiling={ceil:.4f} margin={total_w - ceil:.4f} "
          f"witnesses_census_plus_distinct={cen_count + len(distinct)}")
    # linear-scaling price: candidates to gain remaining deficit at
    # observed distinct-weight per candidate (saturation makes this a
    # lower bound on candidates, labelled)
    per_cand = w_smooth / len(cands) if w_smooth else 0.0
    need = (ceil - total_w) / per_cand if per_cand else float("inf")
    print(f"RESULT smooth_cofactor_t17 t=17 B=7 d=256 B_small={B_SMALL} "
          f"census_ideals_lb={cen_count} W_census_lb={cen_w:.4f} "
          f"candidates={len(cands)} hits={len(hits)} "
          f"distinct_q={len(distinct)} distinct_q_le1e8={len(useful)} W_smooth={w_smooth:.4f} "
          f"ceiling={ceil:.4f} margin={total_w - ceil:.4f} "
          f"closes_numeric={int(total_w > ceil)} "
          f"linear_candidates_needed_lb={need:.3g} "
          f"census_certified=0 certified=0 delta_paid=0 grh=1 "
          f"elapsed_s={time.time() - t0:.0f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
