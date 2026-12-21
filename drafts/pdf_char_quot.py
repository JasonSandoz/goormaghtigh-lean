#!/usr/bin/env python3
"""B3 character-quotient audit (PDF breakthroughs B3, delta only).

Claim audited: zeta_L/zeta_K = prod_{chi != 1} L(s,chi) is entire,
"deletes the pole bottleneck"; and zeta_K/zeta_Q = L(s,rho_std),
dim n-1, conductor |disc K|, as an alternative explicit-formula route
for t17/t18/C19 (d=256/32/1024, unconditional incl-S deficits at
B0=1e6: 18.3527/28.6218/26.3515, actual-opt plateau operating points
from drafts/delta_s_enlarge.py / bddf_plateau_actual_t17_t19.py).

FINDING 1 (identity, no free pole deletion).  Pin L/K: Gal=(Z/2)^(B+1),
unramified at every finite prime (S primes split in the Cl_S quotient,
non-S unramified) and at the real place (r1=1, narrow=ordinary), so
every nontrivial quadratic Hecke character chi has finite conductor 1
and analytic conductor |D_K| (conductor-discriminant: the |D_K| factor
does NOT cancel per character).  With repo weight
w_m(Q)=4 logQ/(Q^m+1) f(m logQ), f plateau autocorrelation, define
  C(f)   = log|D_K| - n(gamma+log4pi) - 1 + int(1-f)H   (arch+disc)
  pole   = 4 int_0^inf f,   W_all = sum_{all ideals,m} w_m(Np),
  W_split<= sum over certified-split ideals (the BDDF left side),
  Z_K,Z_L,Z_chi >= 0 zero sums in repo scaling (autocorr positivity).
Explicit formulas (equalities, before discarding anything):
  zeta_K:        W_all            = C + pole   - Z_K
  zeta_L / d:    W_split + (nonsplit prime terms)/d
                                  = C + pole/d - Z_L/d
  prod_{chi!=1} L(s,chi) / d, using sum_{chi!=1} chi(g) = d-1 if the
  Frobenius g=1 (split) and -1 if g!=1 (verified on (Z/2)^k below;
  even m: chi(g^m)=1 always, already inside W_all/W_split m-sums):
                 W_split - W_all/d + (same nonsplit terms)/d
                                  = (d-1)/d * C - (Z_L-Z_K)/d
  (each chi: prime_chi = C - Z_chi, no pole, SAME C -- disc/arch do
  not divide by d per character; sum_chi Z_chi = Z_L - Z_K).
Subtracting the zeta_K identity from the character identity returns
the averaged zeta_L identity exactly.  Hence the character route,
with W_all known exactly, improves the averaged ceiling
  W_split <= C + pole/d
by exactly Z_K/d and nothing else:
  W_split <= C + pole/d - Z_K/d.
"Deleting the pole" (gain pole/d, keeping C, dropping -W_all/d) is a
double count unless Z_K = pole.  Realising any gain requires a lower
bound on the zeta_K zero sum Z_K(f), equivalently an upper bound on
the FULL W_all (ideals of norm up to e^{support}, support 89-214 at
the operating points) -- that is Poitou M3/Hadamard input, not
character algebra.  Upper-bounding W_all by its own explicit formula
(W_all <= C+pole, dropping Z_K) recovers the averaged bound exactly.
Per-character data is also not certifiable prime-by-prime: chi(p) for
all chi is the Frobenius/class of p in Cl_S/H_known, i.e. the unknown
delta itself; only the aggregate split/nonsplit dichotomy enters, and
uncertified ideals contribute >= -w_m each, so the tail
(Q>B0) must be upper-bounded, not dropped (density estimate of the
dropped-tail overstatement printed, labelled estimate).

FINDING 2 (priced at operating points, decisive).  pole/d itself is
1.11/4.30/0.34 vs deficits 18.35/28.62/26.35: there is no pole
bottleneck to delete at t17/C19 and only a small one at t18.  Even
crediting the FULL zero sum, Z_K <= C+pole-W_all_partial(B0=1e6)
(banked actual incl-S W_partial = ceiling-deficit, W_all>=W_partial)
bounds the true gain Z_K/d <= 1.18/5.06/0.36 << deficits.  Character
quotient cannot close any of t17/t18/C19 at these operating points;
a revival must exhibit a test function f with a proved lower bound
Z_K(f)/d exceeding the averaged deficit at that same f.

FINDING 3 (rho_std route weaker by >40).  zeta_K/zeta_Q: analytic
conductor |D_K|, gamma/arch = C_K - C_Q, pole cancels, prime side
W_all(K)-W_Q.  Via W_split<=W_all this gives a ceiling exceeding the
averaged ceiling by (gamma+log4pi)+1 - hint_Q + W_Q - pole/d, and
W_Q >= its exact partial sum over p<=1e6 (positive terms, computed
below) already makes the excess >40 at every operating point.  It
contains no class-group information beyond K-splitting already summed.

No git/Lean/heavy CAS.  Light exact sums only (sieve p<=1e6 for W_Q
partial; exports for logD/B/d).  delta_paid=0, GRH labels unchanged,
closes=0.  Friction: quotient-factorisation claims must state analytic
conductor per factor (disc factor survives), the -W_all/d prime-side
term, and gain as Z_K/d at a named (f,B0) operating point -- never
"pole deleted" as a margin.
"""
import json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f, int_f_inf, GAMMA  # noqa: E402

C_ARCH = GAMMA + math.log(4 * math.pi)
# t, export, n, B, d, A, Bt (actual-opt), deficit incl-S @B0=1e6
FIELDS = [
    (17, "t17_selmer_fast_v3.json", 33, 7, 256, 40.5, 71.5, 18.3527),
    (18, "t18_selmer_fast_v3.json", 35, 4, 32, 16.5, 36.5, 28.6218),
    (19, "c19_selmer_export.json", 37, 9, 1024, 71.5, 71.5, 26.3515),
]
B0 = 1_000_000


def sieve(n):
    bs = bytearray(b"\x01") * (n + 1)
    bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]:
            bs[i * i::i] = b"\x00" * (((n - i * i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]


PRIMES = sieve(B0)


def w_q_partial(A, Bt):
    """Exact sum_{p<=B0,M>=1} 4logp/(p^M+1) f(M logp); tail >0 omitted,
    so a lower bound for full W_Q(f)."""
    tot = 0.0
    for p in PRIMES:
        lp = math.log(p)
        m = 1
        while m * lp < A + 2 * Bt:
            tot += 4.0 * lp / (p ** m + 1) * f_plateau(m * lp, A, Bt)
            m += 1
            if p ** m > 10 ** 18:
                break
    return tot


def self_test():
    # character sum identity on (Z/2)^k, k=1..5: sum_{chi!=1} chi(g)
    for k in range(1, 6):
        d = 2 ** k
        for g in range(d):
            s = sum(((-1) ** bin(chi & g).count("1"))
                    for chi in range(1, d))
            assert s == (d - 1 if g == 0 else -1), (k, g, s)
    # EF algebra toy: synthetic numbers satisfying zeta_K and zeta_L
    # identities; character ceiling gain must equal Z_K/d exactly, and
    # pole-deletion claim overstates by pole/d - Z_K/d.
    for d, C, pole, Z_K, Z_L, nonsplit in [
            (32, 67.8, 137.6, 40.0, 900.0, 3.0),
            (256, 61.6, 284.6, 200.0, 15000.0, 1.0),
            (8, 20.0, 50.0, 50.0, 300.0, 0.5)]:  # Z_K=pole edge case
        W_all = C + pole - Z_K
        W_split_max_avg = C + pole / d - Z_L / d - nonsplit / d
        # character identity solved for W_split:
        W_split_max_char = ((d - 1) / d * C - (Z_L - Z_K) / d
                            + W_all / d - nonsplit / d)
        assert abs(W_split_max_char - W_split_max_avg) < 1e-9
        gain_true = Z_K / d
        ceiling_char = C + pole / d - gain_true
        assert abs((C + pole / d) - ceiling_char - gain_true) < 1e-12
        # mutation: delete pole, keep C, drop -W_all/d -> ceiling C,
        # claimed gain pole/d; overstatement vs true gain:
        assert abs(pole / d - gain_true
                   - (pole - Z_K) / d) < 1e-12
    # rho_std prime coefficient toy: factorisation degrees [1,1,3,5],
    # n=10; coeff_m = sum_{f_i|m} f_i - 1; m=1 gives r_p-1 = 1.
    degs = [1, 1, 3, 5]
    assert sum(degs) == 10
    assert sum(f for f in degs if 1 % f == 0) - 1 == 1
    assert sum(f for f in degs if 3 % f == 0) - 1 == 4
    assert sum(f for f in degs if 2 % f == 0) - 1 == 1
    print("RESULT pdf_char_quot self_test=1 char_sum_identity=1 "
          "ef_algebra_gain_eq_ZK_over_d=1 pole_delete_doublecount=1 "
          "rho_coeff_toy=1 delta_paid=0")
    return 0


def main():
    self_test()
    rows = []
    for t, fname, n, B, d, A, Bt, deficit in FIELDS:
        e = json.loads((ROOT / "drafts" / fname).read_text())
        assert (e["t"], e["degree"]) == (t, n)
        assert e["threshold"] - e["kerDimUpper"] == B
        assert d == 2 ** (B + 1)
        logD = math.log(abs(int(e["fieldDisc"])))
        D0 = logD - n * C_ARCH - 1
        hint = h_integral(n, A, Bt)
        C = D0 + hint
        pole = 4.0 * int_f_inf(A, Bt)
        pole_d = pole / d
        ceiling = C + pole_d
        w_partial = ceiling - deficit   # banked actual incl-S, B0=1e6
        assert w_partial > 0
        # Z_K = C + pole - W_all <= C + pole - W_partial (W_all>=partial)
        zk_ub = C + pole - w_partial
        gain_ub = zk_ub / d
        # density estimate (labelled) of tail dropped if uncertified
        # ideals Q>B0 are omitted from character prime sum: overstates
        # margin by ~ (4 int_{logB0}^{supp} f)/d.
        tail_est = 4.0 * (int_f_inf(A, Bt) - int_f(math.log(B0), A, Bt))
        # rho_std excess over averaged ceiling, W_Q partial lower bound
        hint_q = h_integral(1, A, Bt)
        wq = w_q_partial(A, Bt)
        rho_excess_lb = C_ARCH + 1 - hint_q + wq - pole_d
        closes = int(gain_ub >= deficit)
        rows.append((t, gain_ub, deficit, closes))
        print(f"RESULT pdf_char_quot t={t} n={n} B={B} d={d} "
              f"chars={d-1} A={A} B_taper={Bt} support={A+2*Bt:.1f} "
              f"logD={logD:.3f} C_disc_arch={C:.3f} pole={pole:.3f} "
              f"pole_over_d={pole_d:.4f} ceiling_avg={ceiling:.3f} "
              f"W_partial_1e6={w_partial:.3f} deficit={deficit} "
              f"ZK_ub={zk_ub:.3f} gain_ub_ZK_over_d={gain_ub:.4f} "
              f"gain_ub_lt_deficit={int(gain_ub < deficit)} "
              f"tail_drop_overstate_est={tail_est/d:.4f} "
              f"rho_excess_lb={rho_excess_lb:.3f} "
              f"closes={closes} delta_paid=0 grh=1")
    ok = all(g < df for _, g, df, _ in rows)
    print(f"RESULT pdf_char_quot_summary identity_gain_eq_ZK_over_d=1 "
          f"pole_bottleneck=0 gain_ub="
          f"{[round(g,3) for _,g,_,_ in rows]} deficits="
          f"{[df for _,_,df,_ in rows]} closes_any={int(not ok)} "
          f"rho_std_weaker=1 per_char_certifiable=0 "
          f"delta_paid=0 closes=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
