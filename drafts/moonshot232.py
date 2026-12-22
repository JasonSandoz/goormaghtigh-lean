#!/usr/bin/env python3
"""Moonshot232: Brauer-Manin / Albanese / etale-Brauer obstruction on the
C19 gap-1 descent covers (not the generic bm_pilot at t10/C13).

Setting (repo state 2026-12-22): C19 (branch B, t=19, genus 18) fake/true
2-Selmer kernel V has kerDim=6 (export drafts/c19_selmer_export.json,
isoUsed=1, kerDimUpper=7, GRH-conditional). Known orbit-divisor span
W subset V has dim 5; in kernel coordinates c=(c1..c6) it is the
hyperplane W = ker(phi), phi(c)=c5+c6 (missing coset phi=1, 32 classes).
Orbit divisors are rational divisor classes, so W <= im(delta:
J(Q)/2J(Q) -> V). H2 open, closes=0.

Hope tested: instead of producing the missing generator (saturation),
kill every cover D_delta, delta in the missing coset, by a Brauer-Manin /
Albanese / etale-Brauer obstruction. That would force im(delta)=W and
close the slice from the obstruction side.

Exact tests:
1. Cassels-Tate / Albanese / algebraic-BM linear algebra. The CT pairing
   on V is alternating with im(delta) in its radical, hence W in radical.
   Enumerate ALL 2^15 alternating bilinear forms on F2^6 with W in the
   radical: count them. (For a J-torsor, Manin/Skorobogatov: the full BM
   obstruction on D_delta is detected by CT pairing of [delta] against
   Sha(J^t)[2]; Albanese obstruction is the same pairing. So if the only
   admissible form is 0, no BM/Albanese obstruction exists on any of the
   32 missing-coset covers -- transcendental Brauer classes included,
   by that theorem, not by computation here.)
2. Concrete quaternion candidates (a, g(y)), a small squarefree,
   g in {y, y-1, y+1, 2y+1}, on an explicit missing-coset representative
   delta = kernel-basis column c5 (phi=1), built exactly from the export
   ambient generators. For odd p | a, inv_p(a,g(y)) = Legendre(g(y)/p)
   on integral disks; if both values occur among y mod p lifting to
   D_delta over Q_p (delta*(y-theta) a square in K_p, tested componentwise
   in K (x) F_p via factorisation of g(z)=z^37+4*sum_{i<37} z^i mod p,
   Hensel for unit disks), the candidate cannot obstruct. Negative
   control: d0 cover must lift y=0 mod p (known point (0,1)).
3. Etale refinement accounting: finite etale covers of D_delta beyond
   Br(D_delta) give descent wrt torsors under linear groups
   (Harari-Skorobogatov); the 2-primary isogeny part is 4-descent
   (lifting [delta] to H^1(Q,J[4]) locally everywhere). The export
   contains no J[4] data (isoUsed=1 even at level 2, kerDimUpper=7),
   genus 18 => dim H^1_et(Dbar,mu2)=36, |J[2]|=2^36. No certificate is
   producible from landed data; this is an infeasibility statement,
   NOT a proof the etale obstruction vanishes.

Ceiling: KILLED as a computable closing route. delta_paid=0, closes=0,
GRH label of the C19 export unchanged. No git, no Lean.
"""
from fractions import Fraction
import json
import sys

from sympy import GF, Poly, symbols

X = symbols("x")
EXPORT = "drafts/c19_selmer_export.json"
PHI = (0, 0, 0, 0, 1, 1)  # c5+c6, 0-indexed coords c1..c6
PRIMES = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
A_VALUES = [-31, -29, -23, -19, -17, -13, -11, -7, -5, -3, -1,
            3, 5, 7, 11, 13, 15, 17, 19, 21, 23, 29, 31, 35]
G_FUNCS = {"y": lambda y: y, "y-1": lambda y: y - 1,
           "y+1": lambda y: y + 1, "2y+1": lambda y: 2 * y + 1}


def phi(c):
    return sum(a * b for a, b in zip(PHI, c)) % 2


def test_ct_forms():
    """Enumerate alternating forms on F2^6 with W=ker(phi) in radical."""
    pairs = [(i, j) for i in range(6) for j in range(i + 1, 6)]
    assert len(pairs) == 15
    W = [tuple((k >> i) & 1 for i in range(6)) for k in range(64)]
    W = [c for c in W if phi(c) == 0]
    coset = [c for c in
             (tuple((k >> i) & 1 for i in range(6)) for k in range(64))
             if phi(c) == 1]
    assert len(W) == 32 and len(coset) == 32
    admissible = []
    for mask in range(1 << 15):
        M = [[0] * 6 for _ in range(6)]
        for bit, (i, j) in enumerate(pairs):
            if (mask >> bit) & 1:
                M[i][j] = M[j][i] = 1
        # radical contains W iff M w = 0 for a basis of W
        basis = [tuple(1 if k == i else 0 for k in range(6))
                 for i in range(4)] + [(0, 0, 0, 0, 1, 1)]
        assert all(phi(b) == 0 for b in basis)
        if all(sum(M[r][k] * b[k] for k in range(6)) % 2 == 0
               for b in basis for r in range(6)):
            admissible.append(mask)
    print(f"ct_forms_total={1 << 15} admissible_W_in_radical="
          f"{len(admissible)} masks={admissible}")
    print(f"W_dim=5 coset_size={len(coset)} quotient_dim=1 "
          f"alternating_on_quotient=0_forced")
    return len(admissible)


def poly_mul_mod(a, b, mod_coeffs, p):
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
    """Product of ambient generators^exponents in K=Q[z]/(g), exact."""
    t = export["t"]
    n = 2 * t - 1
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
            result = mul(result, [Fraction(int(a), int(b))
                                  for a, b in gen])
    return result


def lift_residues(export, delta, p):
    """y in F_p with delta*(y-theta) a square in K_p (unit disks, Hensel).

    theta=1/z; delta*(y-theta) square iff delta*(y*z-1)*z square
    (differ by z^2). Returns (set, skip_reason)."""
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
        hz = [0] * n
        hz[1] = (-1) % p
        hz[2] = (hz[2] + y) % p
        ok = unit = True
        for fac, _ in factors:
            coeffs = [int(c) % p for c in fac.all_coeffs()[::-1]]
            fdeg = len(coeffs) - 1

            def reduce_mod(v, coeffs=coeffs, fdeg=fdeg):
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
            if poly_pow_mod(h_comp, (q - 1) // 2, coeffs, p) != \
                    [1] + [0] * (fdeg - 1):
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
    export = json.load(open(EXPORT))
    assert export["t"] == 19 and export["branch"] == "B"
    assert export["kerDim"] == 6 and export["genus"] == 18
    assert phi(export["d0Coords"]) == 0, export["d0Coords"]
    print(f"C19 kerDim=6 kerDimUpper={export['kerDimUpper']} "
          f"isoUsed={export['isoUsed']} genus=18 d0Coords="
          f"{export['d0Coords']} phi(d0)=0")
    n_adm = test_ct_forms()
    assert n_adm == 1  # only the zero form

    basis = export["kernelCert"]["kernelBasis"]  # 52 x 6
    assert len(basis) == export["ambientDim"] == 52
    assert all(len(row) == 6 for row in basis)
    # missing-coset representative: column c5 (index 4), phi(e5)=1
    extra_exp = [row[4] for row in basis]
    assert any(extra_exp)
    delta_extra = delta_coeffs(export, extra_exp)
    delta_d0 = delta_coeffs(export, export["d0"])
    for name, d in (("extra_c5", delta_extra), ("d0_control", delta_d0)):
        height = max(max(abs(c.numerator), c.denominator) for c in d)
        print(f"cover={name} delta_coeff_height={height}")

    lift_table, control_ok = {}, True
    for p in PRIMES:
        lifts, skip = lift_residues(export, delta_extra, p)
        lift_table[p] = None if lifts is None else sorted(lifts)
        lifts0, skip0 = lift_residues(export, delta_d0, p)
        if lifts0 is not None and 0 not in lifts0:
            control_ok = False
            print(f"CONTROL FAIL p={p} d0_lifts={sorted(lifts0)}")
    print(f"extra_integral_lift_residues={lift_table}")
    print(f"control_d0_y0_lifts={int(control_ok)}")

    killed, survivors = [], []
    for a in A_VALUES:
        for gname, gfunc in G_FUNCS.items():
            witness = None
            for p in PRIMES:
                if a % p != 0 or lift_table[p] is None:
                    continue
                vals = {legendre(gfunc(y), p) for y in lift_table[p]
                        if gfunc(y) % p != 0}
                if vals == {1, -1}:
                    witness = p
                    break
            (killed if witness else survivors).append(
                (a, gname, witness) if witness else (a, gname))
    print(f"quaternion_candidates={len(A_VALUES) * len(G_FUNCS)} "
          f"killed_by_variation={len(killed)} "
          f"not_killed_integral_disks_only={survivors}")

    print("etale_layer: 2-primary isogeny part = 4-descent; export has "
          "no J[4] data, isoUsed=1, genus=18, dimH1_et_mu2=36, "
          "|J[2]|=2^36; no certificate producible (infeasibility, "
          "not vanishing)")
    print(f"RESULT moonshot232 verdict=KILLED ct_admissible_forms=1"
          f"(zero_only) coset_covers=32 bm_albanese_obstruction=0_forced "
          f"quaternion_killed={len(killed)}/"
          f"{len(A_VALUES) * len(G_FUNCS)} "
          f"quaternion_survivors_integral_only={len(survivors)} "
          f"control_ok={int(control_ok)} etale_certificate=none "
          f"delta_paid=0 closes=0 grh=1 EXIT:0")
    print("Friction footer: gap=1 is exactly where BM/Albanese dies -- "
          "quotient V/W is 1-dim and CT is alternating, so the pairing "
          "that detects the full BM obstruction on a J-torsor is forced "
          "to zero before any Brauer class is computed; bm_pilot's "
          "kerDim-minus-span>=2 rule already implied this at C19. "
          "Etale-Brauer beyond Br is higher descent in disguise and "
          "needs J[4] data the export does not carry. Rule: before any "
          "obstruction-side moonshot, check dim(V/im) >= 2 for CT-type "
          "pairings, and name the descent level whose data actually "
          "exists in the export.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
