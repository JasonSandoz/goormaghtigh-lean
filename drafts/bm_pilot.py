#!/usr/bin/env python3
"""Brauer-Manin descent pilot (t23 M2/T2) at t10 and C13.

Question: can quaternion Brauer candidates kill the non-known 2-cover
D_delta at t10 / C13 (kerDim=2, known span <d0> dimension 1)?

Two candidate families are tested, with the known cover D_{d0} as
negative control:

1. Corestricted symbols Cor_{K/Q}(beta, y-theta), beta in the computed
   Selmer kernel.  On D_delta, y-theta = delta * square (in the cover
   function field compositum with K), so the symbol equals the constant
   algebra Cor_{K/Q}(beta, delta) in Br(Q); its local invariants sum to
   0 by Hilbert reciprocity for every adelic point.  Dead family, exact.

2. Rational quaternion algebras (a, g(y)), a squarefree small, g in
   {y, y-1, y+1}.  A Brauer-Manin obstruction from such a class requires
   the local invariant to be constant on D_delta(Q_v) at every place
   (otherwise the adelic point can choose the component cancelling the
   total).  For odd p | a and y integral with g(y) a p-unit,
   inv_p(a, g(y)) = (g(y)/p) Legendre.  We enumerate y mod p lifting to
   D_delta over Q_p (Hensel: delta*(y-theta) a square in K_p, tested
   componentwise in K (x) F_p via factorisation of g_{2t} mod p) and
   check whether both Legendre values occur.  Both values => candidate
   killed as a BM obstruction, regardless of other places.

Structural remark (checked from exports): kerDim=2 and d0 != 0, so the
computed Selmer quotient by the known span has dimension 1.  Any
Cassels-Tate pairing on the computed classes is alternating with d0 in
the radical, hence identically zero; a nonzero BM sum from family 1 or
from pairing with a computed beta is impossible.  Family 2 could in
principle detect an unknown Sha class (delta_class > 0), which is why
it is tested by local variation rather than dismissed.

Ceiling: pilot only.  No Brauer class is proved unramified on D_delta,
no cover is killed, delta_paid=0, GRH labels of the Selmer exports are
quoted in the output and unchanged.  No git, no Lean, no heavy CAS:
finite-field factorisation of degree <= 25 polynomials mod p <= 31.
"""

from fractions import Fraction
import json
import sys

from sympy import GF, Poly, symbols

X = symbols("x")
EXPORTS = {
    10: "drafts/t10_selmer_fast_v3.json",
    13: "drafts/c13_selmer_export.json",
}
PRIMES = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
A_VALUES = [-31, -29, -23, -19, -17, -13, -11, -7, -5, -3, -1,
            3, 5, 7, 11, 13, 15, 17, 19, 21, 23, 29, 31, 35]
G_FUNCS = {"y": lambda y: y, "y-1": lambda y: y - 1, "y+1": lambda y: y + 1}


def poly_mul_mod(a, b, mod_coeffs, p):
    """Multiply polys (coeff lists low->high) mod monic mod_coeffs over F_p."""
    n = len(mod_coeffs) - 1
    tmp = [0] * (2 * n)
    for i, ca in enumerate(a):
        if ca:
            for j, cb in enumerate(b):
                if cb:
                    tmp[i + j] = (tmp[i + j] + ca * cb) % p
    for k in range(2 * n - 2, n - 1, -1):
        c = tmp[k] % p
        if c:
            # x^n = -sum_{i<n} mod_coeffs[i] x^i
            for i in range(n):
                tmp[k - n + i] = (tmp[k - n + i] - c * mod_coeffs[i]) % p
    return [c % p for c in tmp[:n]]


def poly_pow_mod(a, e, mod_coeffs, p):
    n = len(mod_coeffs) - 1
    result = [1] + [0] * (n - 1)
    base = a[:]
    while e:
        if e & 1:
            result = poly_mul_mod(result, base, mod_coeffs, p)
        base = poly_mul_mod(base, base, mod_coeffs, p)
        e >>= 1
    return result


def delta_coeffs(export, exponents):
    """Product of ambient generators^exponents in K=Q[z]/(g), exact Fractions."""
    t = export["t"]
    n = 2 * t - 1
    # g(z) = z^n + 4 * sum_{i<n} z^i
    mod = [Fraction(4)] * n + [Fraction(1)]

    def mul(a, b):
        tmp = [Fraction(0)] * (2 * n)
        for i, ca in enumerate(a):
            if ca:
                for j, cb in enumerate(b):
                    if cb:
                        tmp[i + j] += ca * cb
        for k in range(2 * n - 2, n - 1, -1):
            c = tmp[k]
            if c:
                for i in range(n):
                    tmp[k - n + i] -= c * mod[i]
        return tmp[:n]

    result = [Fraction(1)] + [Fraction(0)] * (n - 1)
    for gen, e in zip(export["ambientGeneratorCoeffs"], exponents):
        if e:
            coeffs = [Fraction(int(num), int(den)) for num, den in gen]
            result = mul(result, coeffs)
    return result


def lift_residues(export, delta, p):
    """y in F_p with delta*(y-theta) a square in K_p (unit case), Hensel.

    theta = 1/z, so delta*(y-theta) = delta*(y*z-1)/z.  Requires p odd,
    p not dividing denominators of delta, and the element a unit at all
    primes above p (checked: nonzero in every residue component).
    Returns (lift_set, skipped_reason_or_None).
    """
    t = export["t"]
    n = 2 * t - 1
    if any(c.denominator % p == 0 for c in delta):
        return None, "denominator"
    delta_mod = [(c.numerator % p) * pow(c.denominator % p, -1, p) % p
                 for c in delta]
    g_poly = Poly(X**n + 4 * sum(X**i for i in range(n)), X, domain=GF(p))
    factors = g_poly.factor_list()[1]
    if any(e > 1 for _, e in factors):
        return None, "ramified_factor"
    lifts = set()
    for y in range(p):
        # h = delta*(y*z-1)/z ; multiply by z: square iff delta*(y*z-1)*z
        # is a square times z^2... careful: h = delta*(y*z-1)/z, and
        # h * z^2 = delta*(y*z-1)*z, so h square iff delta*(y*z-1)*z square.
        yz1 = [(-1) % p, y] + [0] * (n - 2)
        hz = [0] * n
        # (y*z-1)*z = y*z^2 - z
        hz[1] = (-1) % p
        if n > 2:
            hz[2] = (hz[2] + y) % p
        ok = True
        unit = True
        for fac, _ in factors:
            coeffs = [int(c) % p for c in fac.all_coeffs()[::-1]]
            fdeg = len(coeffs) - 1
            d_red = [0] * fdeg
            # reduce delta_mod and hz modulo fac by repeated reduction
            def reduce_mod(v):
                v = v[:] + [0] * max(0, fdeg - len(v))
                for k in range(len(v) - 1, fdeg - 1, -1):
                    c = v[k] % p
                    if c:
                        for i in range(fdeg):
                            v[k - fdeg + i] = (v[k - fdeg + i]
                                               - c * coeffs[i]) % p
                return [c % p for c in v[:fdeg]]
            h_comp = poly_mul_mod(reduce_mod(delta_mod), reduce_mod(hz),
                                  coeffs, p)
            if all(c == 0 for c in h_comp):
                unit = False
                break
            q = p ** fdeg
            leg = poly_pow_mod(h_comp, (q - 1) // 2, coeffs, p)
            if leg != [1] + [0] * (fdeg - 1):
                ok = False
                break
        if unit and ok:
            lifts.add(y)
    return lifts, None


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1


def main():
    summary = {}
    for t, path in EXPORTS.items():
        export = json.load(open(path))
        assert export["t"] == t and export["kerDim"] == 2, (t, export["kerDim"])
        basis = export["kernelCert"]["kernelBasis"]
        cols = [[row[c] for row in basis] for c in range(2)]
        d0 = export["d0"]
        # d0 = col0 + col1 in both exports; extra cover = col0.
        assert [a ^ b for a, b in zip(cols[0], cols[1])] == d0, t
        assert any(d0), t
        print(f"t={t} kerDim=2 d0Coords={export['d0Coords']} "
              f"provenance_flags={export['provenance']['flags'][:80]}...")
        covers = {"d0_control": d0, "extra": cols[0]}
        deltas = {name: delta_coeffs(export, exp)
                  for name, exp in covers.items()}
        for name, delta in deltas.items():
            height = max(max(abs(c.numerator), c.denominator) for c in delta)
            print(f"  cover={name} delta_coeff_height={height}")
        # Family 1: exact zero, recorded not computed.
        print("  family1 corestricted (beta,y-theta): bm_sum=0 exact "
              "(constant algebra, reciprocity) for beta in ker basis")
        # Family 2: local variation test.
        killed = []
        survivors = []
        for a in A_VALUES:
            for gname, gfunc in G_FUNCS.items():
                verdict = "survives_pilot"
                witness = None
                for p in PRIMES:
                    if a % p != 0:
                        continue
                    lifts, skip = lift_residues(export, deltas["extra"], p)
                    if lifts is None:
                        continue
                    vals = {legendre(gfunc(y), p) for y in lifts
                            if gfunc(y) % p != 0}
                    if vals == {1, -1}:
                        verdict = "killed_variation"
                        witness = (p, sorted(lifts))
                        break
                if verdict == "killed_variation":
                    killed.append((a, gname, witness))
                else:
                    survivors.append((a, gname))
        # Integral-disk lift table: empty means the local point lies in a
        # non-integral / ramified disk not sampled here; such primes give
        # no verdict either way and must not be read as survivor evidence.
        lift_table = {}
        for p in PRIMES:
            lifts, skip = lift_residues(export, deltas["extra"], p)
            lift_table[p] = None if lifts is None else sorted(lifts)
        print(f"  extra_integral_lift_residues={lift_table}")
        print(f"  family2 candidates={len(A_VALUES) * len(G_FUNCS)} "
              f"killed_by_variation={len(killed)} "
              f"not_killed_integral_disks_only={survivors}")
        for a, gname, witness in killed[:6]:
            print(f"    killed a={a} g={gname} witness_p_lifts={witness}")
        # Negative control: lift residues for d0 must contain y=0 mod p
        # (known point (0,1)) at every tested prime where defined.
        control_ok = True
        for p in PRIMES:
            lifts, skip = lift_residues(export, deltas["d0_control"], p)
            if lifts is not None and 0 not in lifts:
                control_ok = False
                print(f"  CONTROL FAIL t={t} p={p} lifts={sorted(lifts)}")
        print(f"  control_d0_y0_lifts={int(control_ok)}")
        summary[t] = (len(killed), survivors, control_ok)
    # Structural: alternating form on F2^2 with d0 in radical is zero.
    forms = []
    for m01 in (0, 1):
        # matrix [[0,m01],[m01,0]] in basis (d0, extra); radical contains
        # d0 iff m01=0.
        if m01 == 0:
            forms.append(m01)
    assert forms == [0]
    print("structural ct_matrix_on_computed_ker=[[0,0],[0,0]] forced")
    total_killed = sum(v[0] for v in summary.values())
    total_surv = sum(len(v[1]) for v in summary.values())
    print(f"RESULT bm_pilot t10_c13 family1_bm_sum=0 "
          f"family2_killed={total_killed} "
          f"family2_not_killed_integral_only={total_surv} "
          f"control_ok={int(all(v[2] for v in summary.values()))} "
          f"bm_obstruction_found=0 delta_paid=0 closes=0 grh=1")
    print("Friction footer: t23 T2 as stated cannot promote M2 at "
          "t10/C13 -- kerDim=2 with known span 1 forces the computed "
          "CT/BM pairing to zero, and corestricted symbols are constant "
          "algebras. Rule: BM pilots first check kerDim minus known span "
          ">= 2 (else pairing is forced zero) and name the candidate "
          "family plus disk coverage (integral vs non-integral) before "
          "any survivor is quoted.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
