#!/usr/bin/env python3
"""Pin BDDF/Hughes explicit-formula constants, general signature. DELTA ONLY.

Primary source: Belabas--Diaz y Diaz--Friedman, Math. Comp. 77 (2008),
sec.5, Thm 5.1 eq.(16) and eq.(20) (unconditional; BDF08 small-generators
theorem itself is GRH-conditional -- do not conflate).  Hughes
2612.01388 Lemma is the n=24, r1=2, d=11 specialisation.

Weil/Poitou formula (BDDF eq.(3)), F(0)=1, chi trivial, in the form
  sum_rho Phi(rho) = 4*int_0^inf F(x)cosh(x/2)dx
    + log|D_K| - n*gamma - n*log(8*pi) - r1*pi/2
    - 2*sum_{p,m} log(Np)/Np^(m/2) * F(m log Np)
    + r1*int_0^inf (1-F(x))/(2cosh(x/2)) dx
    + n *int_0^inf (1-F(x))/(2sinh(x/2)) dx.
Substitute F(x)=f(x)/cosh(x/2), f(0)=1 (BDDF eq.(20) rewriting):
  prime term:  2/(Q^(m/2)cosh(m logQ/2)) = 4/(Q^m+1), Q=Np, so
    W := sum_{p,m} 4logQ/(Q^m+1) f(m logQ).
  pole term:   4*int_0^inf f(x) dx.
  r1 arch: (1-F)/(2cosh(x/2)) = (1-f)/(2cosh^2(x/2))
             + [1/(2cosh(x/2)) - 1/(2cosh^2(x/2))],
    and int_0^inf [sech u - sech^2 u] du = pi/2 - 1  (u=x/2),
    so -r1*pi/2 + r1*(pi/2-1) = -r1.   Hence c0 = r1 exactly,
    NOT r1*pi/2 (that is the pre-substitution constant).
    Kernel: r1/(2cosh^2(x/2)) = r1/(1+cosh x).
  n arch: (1-F)/(2sinh(x/2)) = (1-f)/sinh x + g(x) with
    int_0^inf g = log 2, so -n log(8pi) + n log2 = -n log(4pi).
    Kernel: n/sinh x.
Result (BDDF eq.(20)), general signature (r1, r2), n=r1+2r2:
  sum_rho Re Phi(rho) = 4*int f + log|D_K| - n*(gamma+log(4pi)) - r1
                        - W_all + int_0^inf (1-f(x)) H(x) dx,
  H(x) = n/sinh(x) + r1/(1+cosh(x)).
Zero sum >= 0 unconditionally (autocorrelation f, BDDF eqs.(18)-(19),
maximum principle), and every prime term is >= 0, so for any subset P
of prime ideals, W_P <= W_all <= ceiling with pole term 4*int f.

Putative unramified L/K, degree d, real places split completely:
  n_L=d*n, r1_L=d*r1, log|D_L|=d*log|D_K|, W_L >= d*W_P
  (each p in P splits into d primes of norm Np; other terms >=0).
Dividing by d, the pinned ceiling consumed by delta_class is
  W_P <= log|D_K| - n*(gamma+log(4pi)) - r1
         + int_0^inf (1-f) H dx + (4*int_0^inf f)/d,
  archTerm := n*(gamma+log(4pi)) + r1,   c0 := r1.
Hughes check: n=24,r1=2 gives D0=log|D_K|-24(gamma+log4pi)-2 and
H=24/sinh x + 2/(1+cosh x), verbatim.  Our fields: signature
(1,t-1), n=2t-1, r1=1, c0=1, archTerm=(2t-1)(gamma+log4pi)+1.
Real-split caveat: if real places do not split, r1_L/d=:a<r1 and
ceiling(a)=log|D_K|-n(gamma+log4pi)-a+n*I_n+a*I_r+pole/d with
I_r=int(1-f)/(1+cosh) < int_0^inf dx/(1+cosh x)=1, so ceiling is
decreasing in a; a=r1 is the smallest ceiling and is only valid
under real splitting (here: ordinary=narrow since r1=1, N(-1)=-1,
to be pinned at discharge).  Safe a=0 ceiling drops both -r1 and
the r1 kernel.  This script asserts the a=r1 form and prices the gap.
No git/Lean/heavy CAS.  delta_paid=0: constants only, no prime certified.
Friction: c0 was left as a free parameter in bddf_poitou_lemma.lean
because Hughes -2 does not by itself distinguish r1 from r1*pi/2-type
constants; BDDF eq.(20) plus the sech integral pins c0=r1.  Rule:
transcribe constants from eq.(20), never extrapolate a specialisation.
"""
import math
import sys

GAMMA = 0.5772156649015328606

def quad(g, hi=60.0):
    """Simpson on graded mesh; integrands here are smooth/decaying."""
    pts = [0.0]
    x = 1e-8
    while x < hi:
        pts.append(x)
        x = x * 1.05 + 0.001
    pts.append(hi)
    tot = 0.0
    for a, b in zip(pts, pts[1:]):
        m = 0.5 * (a + b)
        tot += (b - a) / 6.0 * (g(a) + 4 * g(m) + g(b))
    return tot

def arch_term(n, r1):
    return n * (GAMMA + math.log(4 * math.pi)) + r1

def H(x, n, r1):
    if x < 1e-10:
        return n / x + r1 / 2.0
    return n / math.sinh(x) + r1 / (1.0 + math.cosh(x))

def main():
    # 1. r1 constant integral: int_0^inf (sech u - sech^2 u) du = pi/2-1
    cr = quad(lambda u: 1/math.cosh(u) - 1/math.cosh(u)**2)
    assert abs(cr - (math.pi/2 - 1)) < 1e-7, cr
    # hence -r1*pi/2 + r1*cr = -r1 for every r1 (c0=r1, not r1*pi/2)
    for r1 in (0, 1, 2, 5):
        assert abs(-r1*math.pi/2 + r1*cr + r1) < 1e-6
    # 2. n constant integral: (1-F)/(2sinh(x/2)) - (1-f)/sinh x
    #    = (cosh(x/2)-1)/(2sinh(x/2)cosh(x/2)) =: g(x), int = log 2
    def g(x):
        if x < 1e-8:
            return 0.0  # limit: O(x)
        return ((math.cosh(x/2) - 1)
                / (2*math.sinh(x/2)*math.cosh(x/2)))
    cn = quad(g)
    assert abs(cn - math.log(2)) < 1e-7, cn
    assert abs(-math.log(8*math.pi) + cn + math.log(4*math.pi)) < 1e-8
    # 3. kernel identities, pointwise
    for x in (0.01, 0.3, 1.0, 3.0, 10.0):
        assert abs(1/(2*math.cosh(x/2)**2) - 1/(1+math.cosh(x))) < 1e-14
        for Q, m in ((2, 1), (3, 2), (101, 1)):
            lhs = 2/(Q**(m/2)*math.cosh(m*math.log(Q)/2))
            assert abs(lhs - 4/(Q**m + 1)) < 1e-14
    # 4. Hughes specialisation verbatim: n=24, r1=2, c0=2
    assert arch_term(24, 2) == 24*(GAMMA + math.log(4*math.pi)) + 2
    assert abs(H(1.0, 24, 2) - (24/math.sinh(1) + 2/(1+math.cosh(1)))) < 1e-15
    # mutation: c0=r1*pi/2 would give Hughes -pi, not -2; rejected
    assert abs(2*math.pi/2 - 2) > 1.0
    # 5. I_r bound: int_0^inf dx/(1+cosh x) = 1 exactly (tanh(x/2))
    ir_max = quad(lambda x: 1/(1+math.cosh(x)))
    assert abs(ir_max - 1.0) < 1e-7, ir_max
    # Fejer f, T=10: I_r<1, so ceiling decreasing in a=r1_L/d;
    # real-split gap at r1=1 is (1-I_r) -- price of the caveat.
    T = 10.0
    ir = quad(lambda x: min(1.0, x/T)/(1+math.cosh(x)))
    assert 0 < ir < 1
    gap = 1.0 - ir
    # 6. our signature rows: archTerm per t, c0=1
    rows = []
    for t in range(9, 20):
        n = 2*t - 1
        rows.append((t, n, arch_term(n, 1)))
        print(f"t={t} n={n} r1=1 c0=1 archTerm={arch_term(n,1):.6f} "
              f"H_coeffs=n/sinh+1/(1+cosh)")
    print(f"const_integrals Cr={cr:.12f} pi/2-1={math.pi/2-1:.12f} "
          f"Cn={cn:.12f} log2={math.log(2):.12f} Ir_max={ir_max:.12f} "
          f"Ir_fejerT10={ir:.6f} realsplit_gap_r1={gap:.6f}")
    print("RESULT bddf_hughes_constants c0=r1 archTerm=n*(gamma+log4pi)+r1 "
          "H=n/sinh+r1/(1+cosh) pole=4intf/d hughes_n24r12=verbatim "
          "our_r1=1_c0=1 realsplit_required=1 delta_paid=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
