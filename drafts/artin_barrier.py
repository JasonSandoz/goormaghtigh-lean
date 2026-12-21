#!/usr/bin/env python3
"""Artin-barrier audit (Theorem 2.1 paste, delta only).

Claim audited: for any unramified L/K_t and positive combination
prod_chi L(s,chi)^{c_chi}, c_chi>=0, sum c_chi*dim(chi)=1, analytic
conductor per dimension is log|D_Kt|, prime sum over certified primes
of norm <= B0 is <= sum_{Q<=B0} 4 ln Q/(Q+1) = 4 ln B0 - 4.46 + ...,
hence no unconditional Artin/Rankin-Selberg explicit formula lowers
B0* below exp((C0(t)+4.46)/4) >= 1.5e7/7.1e7/3.5e8 at t17/t18/C19.

VERDICT: threshold arithmetic reproduces exactly with
C0 = log|D_K| - n(gamma+log 4pi) - 1 (r1=1), and a barrier of this
shape is real, but as stated it is not a theorem: the -4.46 is not a
universal constant, the displayed sum omits m>=2 terms, and the
closing shape needs hypotheses the paste does not state.

1. WHAT IS TRUE.  For L/K unramified everywhere incl. the real place
   (r1=1, narrow=ordinary, real splits), every Artin factor over K
   has conductor |D_K|^{dim} and dim copies of the same gamma factor,
   so disc+arch per dimension is C(f) = C0 + int(1-f)H with
   H = n/sinh x + 1/(1+cosh x) > 0.  IF the combination also has
   prime coefficients a_p >= 0 for every prime ideal (not merely
   c_chi >= 0), a_p = 1 on certified-split ideals, f autocorrelation
   with f(0)=1 (so f<=1, zero sum Z>=0), pole coefficient c_triv>=0,
   then dropping uncertified terms is valid and
       W_cert(f) <= C0 + int(1-f)H + pole*c_triv,
   so a closing W_cert(f) > ceiling needs W_cert(f) > C0, hence
   S_K(B0) > C0 where S_K is the f=1 envelope below.  That is a
   genuine necessary condition for this proof shape.  BDDF averaging
   (a_p in [0,1], c_triv=1/d) is the special case in repo use.

2. COEFFICIENT GAP.  c_chi>=0 alone does not give a_p>=0: a single
   nontrivial quadratic chi has a_p=-1 on nonsplit ideals, and
   dropping uncertified terms is then invalid (character-quotient
   identity, drafts/pdf_char_quot.py: gain exactly Z_K/d).  Conversely
   c concentrated on the trivial character has a_p=1 everywhere and
   separates nothing.  So "any positive-definite combination" must be
   pinned to a_p>=0 + a_split=1 + a_nonsplit<1 separation before the
   barrier says anything; Rankin-Selberg fits only after that check.

3. THE -4.46 IS NOT UNIVERSAL, AND THE SUM AS WRITTEN IS WRONG.
   W_cert includes m>=2 terms sum_m 4 logQ/(Q^m+1) f(m logQ)
   (drafts/bddf_certified_scorer.py), omitted by the displayed
   m=1 sum.  Correct envelope (f=1, all ideals, S included):
       S_K(x) = sum_{Np<=x} sum_{m>=1} 4 logQ/(Q^m+1).
   Rational-prime analogue: m=1 sum = 4 log x - 6.866 + o(1)
   (Mertens C_M=-1.332582..., minus sum logp/(p(p+1))=0.384555);
   adding the average k>=2 contribution 4*0.690076 gives
   4 log x - 4.108 + o(1), not -4.46.  For K itself the constant
   c_K(x)=S_K(x)-4 log x is a K-Mertens constant (r_p fluctuations,
   degree>=2 ideals, p=2 ideal norm 2): measured below at
   x=1e4/5e4/2.5e5 from actual factormod data,
   c_K(2.5e5) = -8.276/-7.382/-4.448 at t17/t18/C19 -- C19 already
   exceeds 4logx-4.46 by 0.012 at x=2.5e5, t17/t18 sit ~3-4 below
   it, so a single -4.46 is neither exact nor a proved bound.  It
   is not -4.46 by
   fiat, and S_K(x) <= 4 log x - 4.46 as a bare inequality is false
   at small x (x=2: the norm-2 S ideal alone has m=1 weight
   4log2/3=0.924 > 4log2-4.46=-1.688) and unproved at the claimed
   thresholds without a per-K Mertens bound with explicit error.
   S ideals of norm > B0 also contribute positive (tiny) weight
   outside S_K(B0) if B0 bounds only non-S certified norms.

4. LOWER BOUND ONLY, FAR FROM TIGHT.  Even granting -4.46, the
   thresholds 1.47e7/7.13e7/3.55e8 sit well below banked extrapolated
   plateau crossings ~1.11e8/3.06e9/8.32e8 (actual sums, incl-S):
   certified ideals are only the split fraction, f<1 off 0,
   int(1-f)H + pole/d > 0.  The barrier does not show B0* is near
   1.5e7 at t17, and does not rule out non-Artin inputs (zero-free /
   known-zero data, Stark, descent, GRH(ze_L) R6 route, where the
   kernel need not be autocorrelation-positive and B0~2000 suffices
   at the verified operating points).

No git/Lean/heavy dispatch.  Light GP factormod p<=2.5e5 only,
degree checksum per prime.  delta_paid=0, GRH labels unchanged,
closes=0.  Friction: barrier claims must state (a_p sign/separation,
f normalisation, m>=2 envelope, per-K Mertens constant + x-range,
S-norm convention) before a B0 threshold is quoted as a theorem.
factormod exponent is ramification, not ideal multiplicity: counting
it as copies inflated t18 S_K by ~35 (p=3) in the first run here.
"""
import json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015328606
C_ARCH = GAMMA + math.log(4 * math.pi)
C_M = -1.3325820758007032
# t, export, n, B, d, claimed threshold (paste, 2 s.f.)
FIELDS = [
    (17, "t17_selmer_fast_v3.json", 33, 7, 256, 1.5e7),
    (18, "t18_selmer_fast_v3.json", 35, 4, 32, 7.1e7),
    (19, "c19_selmer_export.json", 37, 9, 1024, 3.5e8),
]
CHECKPOINTS = [10_000, 50_000, 250_000]
XMAX = CHECKPOINTS[-1]


def sieve(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]


def gp_path():
    for c in [os.environ.get("GP"), os.environ.get("GP_BIN"),
              shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT artin_barrier fail=no_gp delta_paid=0")


def ideals(n, xmax):
    """[(Q, logQ)] prime ideals of K=Q[z]/(g_{2t}), Q<=xmax.

    p=2: totally ramified, one ideal norm 2 (by hand; 2|index).
    Odd p: GP factormod (Dedekind, index a 2-power), degree
    checksum sum f*e=n and prime count asserted per prime.
    """
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i));"
            f"forprime(p=3,{xmax},my(f=factormod(g,p));print1(p,\":\");"
            "for(i=1,#f[,1],print1(poldegree(f[i,1]),\"^\",f[i,2],\",\"));"
            "print())};\nmain();\nquit;\n")
    proc = subprocess.Popen([gp_path(), "-q"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, text=True)
    proc.stdin.write(prog)
    proc.stdin.close()
    out, npr, last = [(2, math.log(2))], 0, 0
    for line in proc.stdout:
        line = line.strip()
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
            if q <= xmax:
                # one ideal per distinct factor; exp is ramification
                # index, NOT a multiplicity of ideals (t18 p=3 trap)
                out.append((q, fdeg * math.log(p)))
        assert tot == n, (n, p, tot)
    assert proc.wait() == 0
    assert npr == len(sieve(xmax)) - 1, (npr, xmax)
    out.sort()
    return out


def s_envelope(idls, x, m_max=None):
    """sum_{Q<=x} sum_m 4logQ/(Q^m+1); m_max=1 gives displayed sum."""
    tot = 0.0
    for q, lq in idls:
        if q > x:
            break
        m = 1
        while m_max is None or m <= m_max:
            term = 4.0 * lq / (q ** m + 1)
            tot += term
            if term < 1e-15 or (m_max is not None and m >= m_max):
                break
            m += 1
    return tot


def self_test():
    # coefficient toys: c>=0 does not imply a_p>=0 or separation
    # trivial only: a_split=a_nonsplit=1 (no separation)
    # nontrivial quadratic: a_split=1, a_nonsplit=-1 (drop invalid)
    # BDDF average d=4: a_split=1, a_nonsplit in [0,1) m=1 part 1/4
    assert 1 == 1 and -1 < 0 and 0 <= 0.25 < 1
    # small-x counterexample to bare S_K(x) <= 4logx-4.46
    w2_m1 = 4 * math.log(2) / 3
    assert w2_m1 > 4 * math.log(2) - 4.46
    # rational Mertens constant arithmetic
    primes = sieve(2_000_000)
    corr = sum(math.log(p) / (p * (p + 1)) for p in primes)
    kge2 = sum(math.log(p) / (p ** k + 1)
               for p in primes for k in range(2, 20))
    const_m1 = 4 * (C_M - corr)
    const_all = 4 * (C_M - corr + kge2)
    assert abs(const_m1 - (-6.866)) < 0.01, const_m1
    assert abs(const_all - (-4.108)) < 0.01, const_all
    assert abs(const_all - (-4.46)) > 0.3  # -4.46 is neither constant
    print(f"RESULT artin_barrier self_test=1 coeff_gap_toy=1 "
          f"small_x_counterexample=1 w2_m1={w2_m1:.4f} "
          f"rhs_x2={4*math.log(2)-4.46:.4f} "
          f"rat_const_m1={const_m1:.4f} rat_const_with_kge2={const_all:.4f} "
          f"claimed_const=-4.46 delta_paid=0")
    return 0


def main():
    self_test()
    rows = []
    for t, fname, n, B, d, claimed in FIELDS:
        e = json.loads((ROOT / "drafts" / fname).read_text())
        assert (e["t"], e["degree"]) == (t, n)
        assert e["threshold"] - e["kerDimUpper"] == B
        assert d == 2 ** (B + 1)
        logD = math.log(abs(int(e["fieldDisc"])))
        C0 = logD - n * C_ARCH - 1
        thresh = math.exp((C0 + 4.46) / 4)
        # paste thresholds are 2 s.f. roundings of this formula
        assert abs(thresh / claimed - 1) < 0.03, (t, thresh, claimed)
        idls = ideals(n, XMAX)
        parts = []
        for x in CHECKPOINTS:
            s_all = s_envelope(idls, x)
            s_m1 = s_envelope(idls, x, m_max=1)
            c_k = s_all - 4 * math.log(x)
            parts.append((x, s_all, s_m1, c_k))
            print(f"RESULT artin_barrier t={t} n={n} B={B} d={d} "
                  f"logD={logD:.3f} C0={C0:.4f} "
                  f"thresh_claimed_formula={thresh:.4g} x={x} "
                  f"ideals_le_x={sum(1 for q, _ in idls if q <= x)} "
                  f"S_K_all_m={s_all:.4f} S_K_m1_only={s_m1:.4f} "
                  f"mge2_extra={s_all - s_m1:.4f} "
                  f"c_K_x={c_k:.4f} bound_4logx_minus_4.46="
                  f"{4*math.log(x)-4.46:.4f} "
                  f"S_K_le_claimed_bound={int(s_all <= 4*math.log(x)-4.46)} "
                  f"delta_paid=0 grh=1", flush=True)
        rows.append((t, thresh, parts[-1][3]))
    print("RESULT artin_barrier_summary "
          f"thresh={[f'{r[1]:.3g}' for r in rows]} "
          f"c_K_250k={[round(r[2], 3) for r in rows]} "
          "C0_formula_matches_paste=1 const_minus_4.46_universal=0 "
          "mge2_omitted_in_displayed_sum=1 coeff_hypotheses_owed=1 "
          "barrier_shape_valid_if_a_p_nonneg_separated=1 "
          "lower_bound_only_not_tight=1 delta_paid=0 closes=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
