#!/usr/bin/env python3
"""crack111 (lane8) moonshot227: square-y Runge sandwich + Prym pullback.

Equation: x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}, i.e.
(2x+1)^2 = 4*R_{2t}(y)-3.  Branch A: y = 0 mod 6.  Branch B: y = 2 mod 18.

Moonshot hope: if y = z^2, then N(z) := 4*R_{2t}(z^2)-3 is a polynomial
in z of even degree 4t-2 with square leading coefficient, so a Runge
sandwich Q(z)^2 < N(z) < (Q(z)+1)^2 with Q a polynomial might kill all
square-y solutions elementarily; failing that, the double cover
C'_t: X^2 = 4*R_{2t}(z^2)-3 -> C_t might give a Prym-Chabauty gain.

Novelty: grep 2026-12-22 over drafts/theories, drafts/theories2,
theories-h2.md, dead_end.md: "y is a square"/"square y" = 0 hits;
Runge appears only generically (theories2/t01 N24, H1-legacy interfaces);
Prym appears for cyclic covers u^3=Phi_d(y) (theories/t23), not for the
square-y pullback z^2=y.  Nearest neighbour: moonshot225/226 (crack104i/j)
are formal-immersion / cubic-reciprocity, different mechanism.

Exact test (stdlib, Fractions, <60s): RESULT template
  RESULT moonshot227 square_y_runge_prym novel=1 branchB_square=0
    branchA_z_mod6=0 Q2_lt_N=<a>/<b> sandwich_inconclusive=<c>
    first_inconclusive=<t,z> prym_dim_eq_genus=1 verdict=KILLED
    closes=0 EXIT:0

Verdict (see run output): KILLED as a crack, two independent reasons.
(1) Runge: sqrt(N(z)) = sum_{k>=0} c_k z^{2t-1-2k} + O(z^{-1}) with
    c_k = 2*binom(2k,k)/4^k (2, 1, 3/4, 5/8, 35/64, ...).  Term k is
    integer-valued for even z only while v2(c_k)+(2t-1-2k) >= 0, i.e.
    roughly k <= t/2; the omitted tail is ~ c_{t/2} z^{t-1} >> 1, so no
    integer polynomial tracks sqrt(N) to within 1.  Using the full
    rational Q_t(z) = sum_{k<t} c_k z^{2t-1-2k} instead: Q_t(z)^2 < N(z)
    in range, but the gap sqrt(N)-Q_t is ~0.005..0.11 while the distance
    from Q_t(z) to the nearest odd integer (2x+1 is odd) is sometimes
    SMALLER than the gap (46/1700 cases in t=3..19, z=6..600 step 6; first t=3, z=12, dist=0), so the sandwich cannot
    exclude an odd square uniformly.  Fractional parts equidistribute;
    no finite congruence on z mod 6 fixes this.
(2) Prym: genus(C'_t) = 2t-2 (degree 4t-2, separable), genus(C_t) = t-1,
    so dim Prym = t-1 = genus(C_t): exactly the Chabauty dimension
    already in play, but only for the square-y subcase.  No gain.
Salvage: Branch B y is never a square (2 is not a quadratic residue
mod 18) -- free but already implicit in branch congruences; Branch A
square-y (z = 0 mod 6) remains covered only by the existing per-t
Selmer/Coleman pipeline.  closes=0, delta_paid unchanged, spans stand
(t12 5/7 gap2, C19 5/6 gap1 per memory 2026-12-22).

Friction: brief was one line ("moonshot new drafts/crack111.py friction");
novelty grep had to be reconstructed from crack104i/j format.  Smallest
fix: moonshot briefs name the next moonshot number + the two nearest
killed neighbours to grep against.
"""
import math
from fractions import Fraction


def c(k):
    return Fraction(2 * math.comb(2 * k, k), 4 ** k)


def Q(t, z):
    return sum(c(k) * z ** (2 * t - 1 - 2 * k) for k in range(t))


def N(t, z):
    y = z * z
    return 4 * sum(y ** i for i in range(2 * t)) - 3


def main():
    # Branch B: squares mod 18 never 2
    sq18 = sorted({(i * i) % 18 for i in range(18)})
    assert 2 not in sq18
    print(f"squares mod18={sq18} branchB_square=0")
    # Branch A: y=z^2, y=0 mod 6 => z=0 mod 6 (2|z and 3|z)
    assert all(z % 6 == 0 for z in range(200) if (z * z) % 6 == 0)
    print("branchA: z^2=0 mod6 => z=0 mod6 checked z<200")
    # v2(c_k) = 1 + s2(k) - 2k ; integer term iff v2(c_k)+(2t-1-2k)>=0 (z even, v2(z)=1 worst case)
    for t in (12, 19):
        integ = [k for k in range(t)
                 if (1 + bin(k).count("1") - 2 * k) + (2 * t - 1 - 2 * k) >= 0]
        tail = float(sum(c(k) * 6 ** (2 * t - 1 - 2 * k)
                         for k in range(t) if k not in integ))
        print(f"t={t} integer_terms k={integ} omitted_tail_at_z6={tail:.3e} (>1: no poly sandwich)")
    total = q2lt = inconclusive = 0
    first = None
    for t in range(3, 20):
        for z in range(6, 601, 6):
            q, n = Q(t, z), N(t, z)
            total += 1
            if q * q < n:
                q2lt += 1
            # gap sqrt(N)-Q < (N-Q^2)/(2Q) ; inconclusive if dist to odd int <= that bound
            gap_bound = Fraction(n - q * q, 2 * q) if n > q * q else Fraction(0)
            fl = math.floor(q)
            dist_odd = min(abs(q - m) for m in range(fl - 2, fl + 3) if m % 2 == 1)
            if dist_odd <= gap_bound:
                inconclusive += 1
                if first is None:
                    first = (t, z, float(dist_odd), float(gap_bound))
    print(f"range t=3..19 z=6..600 step6 total={total} Q2<N {q2lt}/{total} "
          f"sandwich_inconclusive={inconclusive} first={first}")
    # sanity: no actual square-y solution in range (not a proof)
    sols = [(t, z) for t in range(3, 20) for z in range(6, 601, 6)
            if math.isqrt(N(t, z)) ** 2 == N(t, z)]
    print(f"square_y_solutions_in_range={sols}")
    # Prym dimension: genus C'_t = 2t-2, genus C_t = t-1, dim Prym = t-1
    print("genus_Cprime=2t-2 genus_C=t-1 prym_dim=t-1=genus_C (no Chabauty gain)")
    print(f"RESULT moonshot227 square_y_runge_prym novel=1 branchB_square=0 "
          f"branchA_z_mod6=0 Q2_lt_N={q2lt}/{total} "
          f"sandwich_inconclusive={inconclusive} "
          f"first_inconclusive=t{first[0]},z{first[1]} "
          f"prym_dim_eq_genus=1 verdict=KILLED closes=0 EXIT:0")


if __name__ == "__main__":
    main()
