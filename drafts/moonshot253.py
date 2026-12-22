#!/usr/bin/env python3
"""Moonshot253 -- root-number / parity bypass of the C19 gap: exact test.

Gate: C19 (t=19, genus 18) known MW span 5/6 in the computed
GRH-conditional Selmer kernel (kerDim=6, iso discharged), missing
functional phi=c5+c6=1; delta_class unpaid (B=9 rank-bound slack).

Mechanism (proposed in theories2/t01 N14 and theories2/t14, never
executed in moonshots 230-252; grep 'root number' over
drafts/moonshot*.md + drafts/lane12*.md is empty): compute the global
root number W(J_19) exactly from local factors.  Parity predicts
(-1)^rank = W.  Pre-registered verdict:
  LIVE   iff W = -1: parity then predicts rank odd, and with
         5 <= rank <= 6 (known span / computed kernel) rank = 5,
         i.e. the known span is already full-rank and the missing
         Selmer class is Sha/delta, not a sixth generator -- a
         conditional bypass of the gap (parity is NOT a theorem at
         genus 18; see moonshot253.md for the exact status).
  KILLED iff W = +1: parity predicts rank even, so rank=5 is
         excluded even conditionally; the gap is a genuine sixth
         generator (under the same bounds) and parity gives no
         delta_class information (consistent with kerDim=6 even).

Local factors, all exact:
  * W_inf = (-1)^g = +1 (g=18).
  * p=2: good reduction.  X=2u+1 gives u^2+u = y+...+y^37 over Z;
    affine part smooth mod 2 (d/du = 1 in char 2), RHS degree 37
    odd with leading coefficient 1, so the Artin-Schreier model is
    smooth at infinity too (standard criterion, deg odd).  W_2=+1.
    (The model X^2=f_t(y) is simply a bad model at 2.)
  * odd p | disc(f): disc(f_19) = 2^72 * 433 * 467 * 22259 *
    393611657377 * 362510470041896853815854444840444253302767198698173
    (factorisation asserted by exact product check below; primality
    by deterministic Miller-Rabin for <2^64 and sympy BPSW for the
    51-digit factor).  Every odd bad prime has disc valuation 1, so
    f mod p = (y-r)^2 h(y) with h separable, h(r)!=0: one ordinary
    node, stable reduction, toric rank 1.  Brumer-Kramer-Sabitova
    Prop. 5.4 / Lemma 6.7 (stable curve, one node, irreducible):
    W_p = -(h(r)/p), h(r) = f''(r)/2 mod p, r = unique root of
    gcd(f,f') mod p.  All other odd p: good reduction, W_p=+1.

Calibration (same pipeline, slices with disc of the same shape --
no 3-power, all odd valuations 1 -- and repo kerDim inputs from
STATUS.md:2770-2771, not recomputed here): t=7 kerDim=1, t=8
kerDim=3, t=10 kerDim=2, t=11 kerDim=4.  Assert W = (-1)^kerDim at
all four before trusting the C19 sign.

No Lean, no commit, no producer box.  Writes nothing.
"""
import time

import sympy as sp

Y = sp.symbols("y")

# Claimed disc(f_t) factorisations: sign, {prime: exponent}.
# Verified in-run by exact product = discriminant(f_t).
DISC_FACTORS = {
    7: (1, {2: 24, 17: 1, 30337082355658157: 1}),
    8: (-1, {2: 28, 107: 1, 6357811: 1, 7446626992967: 1}),
    10: (-1, {2: 36, 3253: 1, 346501: 1, 17594986063: 1,
              58665747109: 1}),
    11: (1, {2: 40, 1933: 1, 13128136722805800971319222468217: 1}),
    19: (1, {2: 72, 433: 1, 467: 1, 22259: 1, 393611657377: 1,
              362510470041896853815854444840444253302767198698173: 1}),
}
# Repo inputs (STATUS.md:2770-2771), labelled, not recomputed.
KERDIM_INPUT = {7: 1, 8: 3, 10: 2, 11: 4, 19: 6}


def f_poly(t):
    return 1 + 4 * sum(Y**i for i in range(1, 2 * t))


def is_prime_exact_or_bpsw(p):
    """Deterministic MR bases for p < 2^64; sympy BPSW above that."""
    if p < 2**64:
        # Known deterministic base set for < 2^64.
        for a in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]:
            if p % a == 0:
                return p == a
        d, s = p - 1, 0
        while d % 2 == 0:
            d //= 2
            s += 1
        for a in [2, 325, 9375, 28178, 450775, 9780504, 1795265022]:
            x = pow(a % p, d, p)
            if x in (1, p - 1):
                continue
            for _ in range(s - 1):
                x = x * x % p
                if x == p - 1:
                    break
            else:
                return False
        return True
    return bool(sp.isprime(p))  # BPSW; no known counterexample


def root_number(t):
    """Return (W, rows) with rows = [(p, eps_p, W_p)] for odd bad p."""
    f = f_poly(t)
    g = t - 1
    assert sp.degree(f, Y) == 2 * t - 1
    sign, fac = DISC_FACTORS[t]
    disc = sp.discriminant(f, Y)
    prod = sign
    for p, e in fac.items():
        assert is_prime_exact_or_bpsw(p), (t, p)
        prod *= p**e
    assert prod == disc, (t, "disc factorisation product mismatch")
    # p=2 model: X=2u+1, u^2+u = (f-1)/4 = y+...+y^(2t-1).
    rhs = sp.expand((f - 1) / 4)
    assert rhs == sum(Y**i for i in range(1, 2 * t))
    assert sp.degree(rhs, Y) == 2 * t - 1 and (2 * t - 1) % 2 == 1
    assert sp.LC(rhs) == 1
    # affine smoothness mod 2: d(u^2+u)/du = 2u+1 = 1 (mod 2).
    w = (-1) ** g  # W_inf; W_2 = +1 (good reduction, see docstring)
    rows = []
    f2 = sp.diff(f, Y, 2)
    for p, e in sorted(fac.items()):
        if p == 2:
            continue
        assert e == 1, (t, p, "odd disc valuation != 1: not one node")
        fp = sp.Poly(f, Y, domain=sp.GF(p))
        gcd = sp.gcd(fp, fp.diff())
        assert gcd.degree() == 1, (t, p, "gcd(f,f') mod p not linear")
        c = gcd.all_coeffs()
        r = (-int(c[1]) * pow(int(c[0]), -1, p)) % p
        assert int(f.subs(Y, r)) % p == 0
        assert int(sp.diff(f, Y).subs(Y, r)) % p == 0
        h_r = int(f2.subs(Y, r)) % p * pow(2, -1, p) % p
        assert h_r != 0, (t, p, "h(r)=0: worse than a node")
        eps = 1 if pow(h_r, (p - 1) // 2, p) == 1 else -1
        rows.append((p, eps, -eps))
        w *= -eps  # BKS Prop. 5.4 / Lemma 6.7
    return w, rows


def main():
    t0 = time.time()
    for t in (7, 8, 10, 11):
        w, rows = root_number(t)
        expect = (-1) ** KERDIM_INPUT[t]
        print(f"calib t={t} g={t-1} W={w:+d} kerDim_input="
              f"{KERDIM_INPUT[t]} (-1)^kerDim={expect:+d} "
              f"eps={[e for _, e, _ in rows]} match={int(w == expect)}")
        assert w == expect, (t, "calibration sign mismatch")
    w, rows = root_number(19)
    for p, eps, wp in rows:
        print(f"C19 p={p} eps=(h(r)/p)={eps:+d} W_p={wp:+d}")
    print(f"C19 g=18 W_inf=+1 W_2=+1 (good reduction) "
          f"W_odd={w:+d} W_global={w:+d}")
    verdict = "LIVE" if w == -1 else "KILLED"
    print(f"RESULT moonshot253 verdict={verdict} W_J19={w:+d} "
          f"parity_predicts_rank={'odd' if w == -1 else 'even'} "
          f"calib=t7,t8,t10,t11_all_match span=5/6->5/6 "
          f"delta_paid=0 closes=0 grh=1 "
          f"elapsed={time.time()-t0:.1f}s EXIT:0")


if __name__ == "__main__":
    main()
