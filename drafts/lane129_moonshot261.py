#!/usr/bin/env python3
"""Moonshot261 (lane129): Frobenius charpoly Z-factorisation screen for a
Q-isogeny factor of J_t at the hard slices t=17,18,19 -- cheap kill.

Gate: C19 gap-1 / Coleman / delta all treat J_t as one indivisible
rank-5..11 object.  If J_t were Q-isogenous to A x B (dim A,dim B >= 1)
-- in particular if J_t ~ A^n, n>=2 -- then rank, Selmer, Coleman logs
and the missing-generator problem would split over the factors, and a
low-dimensional factor (dim<=3, say) would admit quotient descent /
Chabauty machinery that genus 16-18 does not.  Necessary condition:
for EVERY good prime p, the Frobenius characteristic polynomial
  P_p(x) = det(x - Frob_p | H^1) = x^{2g} L_p(1/x) in Z[x], deg 2g,
  g=t-1 (PARI hyperellcharpoly returns P_p; factor degrees are the
  same for P_p and L_p),
factors over Z as P_p^A * P_p^B with deg P_p^A = 2 dim A in
{2,4,...,2g-2} (same degree at every p).  Contrapositive: ONE good p
with P_p irreducible over Z proves J_t is Q-simple (no Q-isogeny
factor, no A^n decomposition over Q).  It does NOT prove geometric
simplicity (factors over a field extension, e.g. Weil restriction,
are not excluded), does NOT prove End(J_t)=Z (real multiplication can
have irreducible Frobenius charpoly), and buys no rank/Selmer/Coleman
progress by itself -- it kills the quotient-splitting bypass only.

Distinctness (grepped first): theories2/t20.md sec.4.1 proposed exactly
this charpoly factor test (design only, "light CAS, hours", never run);
theories2/t24.md mentions isogeny factors from Frobenius polynomials
in passing.  Moonshots: 249 factored L_p only mod ell=3,5 looking for
an F_ell root (1-dim quotient of J[ell], different statement);
247 Richelot pair-partition isogeny; 252 extra automorphisms/quotient
curve/Prym (curve-level, not Jacobian isogeny factors); 231/234 mod-2
Galois image.  grep 'simple abelian|isogeny factor|charpoly.*factor'
over drafts/moonshot*.md + lane12*.md: no executed Z-factorisation
screen.  This lane executes t20 sec.4.1 at t=17,18,19.

Method: PARI hyperellcharpoly (sage-env gp, as in moonshot244/249) for
good primes p<=17, sequentially per t, stopping at the first
irreducible P_p (that single p is the proof; further primes add
nothing to the kill).  Independent exact checks in Python on every
P_p used (coeffs as PARI Vec, descending degree): degree 2g, leading
coeff 1, constant term p^g, Weil functional equation
c_{2g-i} = p^{g-i} c_i in Vec indexing, trace check
#C_t(F_p) = p+1+c_1 (c_1 = -tr Frob_p) by brute-force point count, and sympy factor_list
over ZZ with multiply-back verification.  Synthetic controls: a
product of two quadratics is detected reducible with degrees [2,2];
a known irreducible quartic is detected irreducible; mutation
(coeff +1) breaks the functional-equation assert shape.

Pre-registered: KILLED iff each t in {17,18,19} has a good p<=17 with
P_p irreducible over Z.  LIVE (survives, re-brief before spending)
iff some t has every good p<=17 reducible with a common nontrivial
factor degree in {2,4,...,2g-2}.  delta_paid=0, closes=0 either way;
spans/gaps unchanged.  No commit/push, no local Lean, no Magma.
Scope: drafts/lane129_moonshot261.{py,md} only.
"""
import os
import subprocess
import sys
import time

os.environ.setdefault("TMPDIR", os.path.expanduser("~/workspace"))
GP = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
SLICES = [17, 18, 19]
PMAX = 17


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def gp_charpoly(t, p):
    """Coeffs (PARI Vec, descending degree) of P_p, or None if bad."""
    script = (
        "default(parisize, 268435456);\n"
        f"t={t}; p={p}; f=1+4*sum(i=1,2*t-1,y^i);\n"
        "fm=Mod(f,p);\n"
        "if(poldegree(gcd(fm,deriv(fm)))>0, print(\"BAD\"),"
        " print(Vec(hyperellcharpoly(fm))));\n"
        "quit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=900)
    lines = [ln.strip() for ln in out.stdout.splitlines() if ln.strip()]
    assert lines, (t, p, out.stdout, out.stderr)
    if lines[-1] == "BAD":
        return None
    coeffs = [int(x) for x in lines[-1].strip("[]").split(",")]
    g = t - 1
    assert coeffs[0] == 1 and coeffs[-1] == p ** g, (t, p, coeffs[:2])
    return coeffs


def point_count(t, p):
    squares = {}
    for x in range(p):
        squares[x * x % p] = squares.get(x * x % p, 0) + 1
    total = 1  # point at infinity, deg f = 2t-1 odd
    for y in range(p):
        fy = (1 + 4 * sum(pow(y, i, p) for i in range(1, 2 * t))) % p
        total += squares.get(fy, 0)
    return total


def factor_degrees(coeffs):
    """Sorted factor degrees over Z, multiply-back verified exactly.

    Coeffs are read low->high here; PARI Vec is descending, i.e. the
    reciprocal polynomial.  Reciprocation preserves factor degrees
    (constant term p^g != 0), so degrees are those of P_p itself.
    """
    from sympy import Poly, ZZ, symbols
    T = symbols("T")
    poly = Poly(sum(c * T ** i for i, c in enumerate(coeffs)), T, domain=ZZ)
    content, facs = poly.factor_list()
    # multiply back
    prod = Poly(content, T, domain=ZZ)
    degs = []
    for fac, exp in facs:
        prod = prod * fac ** exp
        degs.extend([fac.degree()] * exp)
    assert prod == poly, "factor multiply-back failed"
    return sorted(degs)


def check_charpoly(t, p, coeffs):
    g = t - 1
    assert len(coeffs) == 2 * g + 1, (t, p, len(coeffs))
    assert coeffs[0] == 1 and coeffs[-1] == p ** g, (t, p, coeffs[:2])
    for i in range(g + 1):  # Weil functional equation
        assert coeffs[2 * g - i] == p ** (g - i) * coeffs[i], (t, p, i)
    npc = point_count(t, p)
    assert npc == p + 1 + coeffs[1], (t, p, npc, coeffs[1])
    return npc


def controls():
    # (1-2T+5T^2)(1+3T+7T^2) = 1+T+6T^2+T^3+35T^4 : degrees [2,2]
    assert factor_degrees([1, 1, 6, 1, 35]) == [2, 2]
    # T^4+T+1 irreducible over Z
    assert factor_degrees([1, 1, 0, 0, 1]) == [4]
    # mutation: functional-equation shape must break
    bad = [1, 1, 6, 1, 36]
    assert not all(bad[4 - i] == 5 ** (2 - i) * bad[i] for i in range(3))
    print("controls=PASS (reducible [2,2] detected, irreducible quartic "
          "detected, mutation breaks functional equation)", flush=True)


def main():
    t0 = time.time()
    controls()
    witnesses = {}
    tested = {}
    for t in SLICES:
        g = t - 1
        common = None  # common nontrivial factor degrees across p
        wit = None
        rows = []
        for p in primes_upto(PMAX):
            if p < 3:
                continue
            coeffs = gp_charpoly(t, p)
            if coeffs is None:
                print(f"t={t} p={p} BAD", flush=True)
                rows.append((p, "BAD"))
                continue
            npc = check_charpoly(t, p, coeffs)
            degs = factor_degrees(coeffs)
            nontrivial = {d for d in degs if 2 <= d <= 2 * g - 2}
            print(f"t={t} g={g} p={p} #C={npc} c1={coeffs[1]} "
                  f"factor_degrees={degs}", flush=True)
            rows.append((p, degs))
            if degs == [2 * g]:
                wit = p
                break
            common = nontrivial if common is None else common & nontrivial
        tested[t] = rows
        witnesses[t] = wit
        if wit is not None:
            print(f"t={t} IRREDUCIBLE witness p={wit}: J_{t} Q-simple, "
                  f"no Q-isogeny factor", flush=True)
        else:
            print(f"t={t} NO irreducible p<={PMAX}; common nontrivial "
                  f"factor degrees={sorted(common) if common else []}",
                  flush=True)
    killed = all(witnesses[t] is not None for t in SLICES)
    verdict = "KILLED" if killed else "LIVE"
    print(f"RESULT moonshot261 verdict={verdict} slices={SLICES} "
          f"pmax={PMAX} irreducible_witness_p="
          f"{ {t: witnesses[t] for t in SLICES} } "
          f"tested={ {t: tested[t] for t in SLICES} } "
          f"delta_paid=0 closes=0 grh=1 secs={time.time()-t0:.1f}",
          flush=True)
    print("EXIT:0", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
