#!/usr/bin/env python3
"""Toy gate for the t16 iso exact square certificate (Route A).

Scope: this file only.  No git/Lean/heavy CAS.

Purpose (drafts/impl_iso_t16_v4.md section 6): freeze the *semantics*
of exactSquareCert(P, R, p=2) before any t16 dispatch -- R is a square
in A = Q_2[y]/(P) iff it is a square in every Q_2-component field of
the factorisation of P over Q_2, zero in a component counting as a
square there.  This toy implements that componentwise test exactly in
pure Python for the component shapes it constructs (Q_2 and
Q_2(sqrt(d))), with a RESULT line as acceptance (missing RESULT =
failure; cf. the GP paircheck lesson that green exit alone is not a
pass).

It is NOT the production cert: production is GP `factorpadic` +
per-component `idealval` parity + `ideallog` even mod pr^(2e+1)
(impl_iso_t16_v4.md section 2), exporter-asserted, verifier-checked
for shape + norm-square only.  What the toy freezes:

  * componentwise AND over components (one bad component => 0);
  * alpha == 0 in a component passes that component;
  * odd valuation in a component => 0 (via norm valuation parity);
  * a non-unit square S^2 (the Hensel-missed edge: henselSquareCert
    searches unit s with s^2 == R mod (P, 8)) is accepted;
  * degree checksum: sum of component degrees == deg P;
  * issquare_Q2(0) == True mathematically, so the zero-beta exclusion
    must stay upstream (rowCode / norm gate) -- recorded, not assumed;
  * unit square test in Q_2 is exact at mod 8 (odd part == 1 mod 8),
    the precision analogue the GP toy must mirror with factorpadic
    precision recorded and frozen before dispatch.

Limitation, stated not hidden: for a quadratic component whose norm
is a Q_2-square but not a rational square, the elementary
(u +/- sqrt(N))/2 criterion needs a 2-adic sqrt this toy does not
construct; it raises ToyInconclusive instead of guessing.  Every
constructed case below is decisive (norm non-square in Q_2, or norm a
rational square).  Production ideallog has no such gap.
"""

from fractions import Fraction
import json
import sys

F = Fraction


class ToyInconclusive(Exception):
    pass


# ---------------------------------------------------------------- Q_2

def v2(x):
    """2-adic valuation of a nonzero Fraction."""
    x = F(x)
    assert x != 0
    n, d = abs(x.numerator), x.denominator
    v = 0
    while n % 2 == 0:
        n //= 2
        v += 1
    while d % 2 == 0:
        d //= 2
        v -= 1
    return v


def is_square_q2(x):
    """Exact square test in Q_2 for rational x (0 is a square)."""
    x = F(x)
    if x == 0:
        return True
    if x < 0:
        return False  # -1 is not a square in Q_2 (odd part 7 mod 8)
    v = v2(x)
    if v % 2 != 0:
        return False
    odd = x / F(2) ** v  # odd numerator / odd denominator
    # unit square in Q_2 iff == 1 mod 8; denominator invertible mod 8
    return (odd.numerator % 8) * pow(odd.denominator % 8, -1, 8) % 8 == 1


def sqrt_rational(x):
    """Rational sqrt of a nonnegative Fraction, or None."""
    x = F(x)
    if x < 0:
        return None
    def isqrt_exact(n):
        r = int(n ** 0.5)
        while (r + 1) * (r + 1) <= n:
            r += 1
        while r * r > n:
            r -= 1
        return r if r * r == n else None
    rn, rd = isqrt_exact(x.numerator), isqrt_exact(x.denominator)
    if rn is None or rd is None:
        return None
    return F(rn, rd)


# ------------------------------------------------- quadratic component

def is_square_quad(u, v, d):
    """Square test for u + v*sqrt(d) in Q_2(sqrt(d)), u,v,d rational.

    (a + b sqrt(d))^2 = u + v sqrt(d)  =>
    a^2 = (u +/- r)/2 AND b^2 = (u -/+ r)/(2d),
    with r^2 = N = u^2 - d v^2.  Both branches must be squares --
    one branch alone is insufficient (u=-1, v=0, d=2 gives branch
    values 0 and -1, yet -1 is not a square in Q_2(sqrt2)).
    Decisive when N is a non-square in Q_2 (=> not square; this also
    covers odd component valuation, since v2(N) = 2*val_component)
    or N is a rational square.  Otherwise ToyInconclusive.
    """
    u, v, d = F(u), F(v), F(d)
    if u == 0 and v == 0:
        return True  # alpha == 0 in this component
    norm = u * u - d * v * v
    if not is_square_q2(norm):
        return False
    r = sqrt_rational(norm)
    if r is None:
        raise ToyInconclusive(
            f"norm {norm} Q2-square but not rational square; "
            "production ideallog decides, toy does not guess")
    return any(is_square_q2((u + s * r) / 2)
               and is_square_q2((u - s * r) / (2 * d))
               for s in (1, -1))


# ------------------------------------------------------- polynomials
# Coefficients low -> high, Fractions.  Only what the toy needs.

def poly_mul(a, b):
    out = [F(0)] * (len(a) + len(b) - 1)
    for i, ca in enumerate(a):
        for j, cb in enumerate(b):
            out[i + j] += ca * cb
    return out


def poly_mod(r, p):
    """Remainder of r modulo monic p."""
    r = list(r) + [F(0)] * max(0, len(p) - len(r))
    for k in range(len(r) - 1, len(p) - 2, -1):
        c = r[k]  # p monic: kill degree-k term
        if c:
            for j in range(len(p)):
                r[k - len(p) + 1 + j] -= c * p[j]
    return r[:len(p) - 1]


def poly_deg(p):
    d = len(p) - 1
    while d > 0 and p[d] == 0:
        d -= 1
    return d


# --------------------------------------------------- exact certificate
# Component spec: ("lin", root)  -> factor (y - root), field Q_2
#                 ("quad", d)    -> factor (y^2 - d), field Q_2(sqrt(d))
# Caller asserts these are the Q_2-irreducible factors (toy shapes:
# d = 2, 3 are non-squares in Q_2, so y^2-d is Q_2-irreducible).

def component_factor(spec):
    if spec[0] == "lin":
        return [-F(spec[1]), F(1)]
    if spec[0] == "quad":
        assert not is_square_q2(spec[1]), "y^2-d must be Q2-irreducible"
        return [-F(spec[1]), F(0), F(1)]
    raise ValueError(spec)


def exact_square_cert(components, r_coeffs):
    """Mirror of exactSquareCert(P, R, 2): 1 iff R square in every
    component.  Returns (verdict, certificate dict)."""
    p = [F(1)]
    for spec in components:
        p = poly_mul(p, component_factor(spec))
    deg_sum = sum(poly_deg(component_factor(s)) for s in components)
    assert deg_sum == poly_deg(p), "degree checksum failed"
    cert = {"degP": poly_deg(p), "degChecksum": deg_sum, "components": []}
    verdict = 1
    for spec in components:
        rem = poly_mod(r_coeffs, component_factor(spec))
        if spec[0] == "lin":
            alpha = rem[0] if rem else F(0)
            ok = is_square_q2(alpha)
            entry = {"kind": "Q2", "alpha": str(alpha), "square": ok}
        else:
            u = rem[0] if len(rem) > 0 else F(0)
            v = rem[1] if len(rem) > 1 else F(0)
            ok = is_square_quad(u, v, spec[1])
            entry = {"kind": f"Q2(sqrt{spec[1]})", "u": str(u),
                     "v": str(v), "square": ok}
        cert["components"].append(entry)
        if not ok:
            verdict = 0
    cert["verdict"] = verdict
    return verdict, cert


# ---------------------------------------------------------------- toy

def main():
    tests = []

    def check(name, components, r, expected):
        verdict, cert = exact_square_cert(components, [F(c) for c in r])
        ok = verdict == expected
        tests.append(ok)
        print(f"{'PASS' if ok else 'FAIL'} {name}: verdict={verdict} "
              f"expected={expected} cert={json.dumps(cert)}")
        return ok

    quad2 = [("quad", 2)]            # P = y^2 - 2, one component
    split = [("lin", 0), ("lin", 1)]  # P = y(y-1), splits over Q_2
    mixed = [("quad", 2), ("lin", 1)]  # deg 3, quad + linear

    # 1. Hensel-missed edge: R = S^2, S = y non-unit in Q_2(sqrt2)
    #    (S^2 = 2 mod P); unit-search Hensel cannot see it.
    check("nonunit_square_quad", quad2, [2], 1)
    #    S = 2 + y (also non-unit-ish), S^2 = 6 + 4y mod P.
    check("constructed_square_quad", quad2, [6, 4], 1)
    # 2. Odd valuation in the component: R = y (uniformiser).
    check("odd_valuation_quad", quad2, [0, 1], 0)
    #    Unit non-square with square norm: R = -1 (norm 1).  Direct:
    #    -1 = (a+b sqrt2)^2 needs 2ab=0 and a^2+2b^2=-1, impossible
    #    over Q_2 since -1 and -1/2 are non-squares.  This is the
    #    case that falsifies a one-branch (u+/-r)/2 criterion.
    check("minus_one_quad", quad2, [-1], 0)
    check("three_quad", quad2, [3], 0)  # norm 9; branches 3, 0/2..

    # 3. Splitting P: square in one component, not the other => 0.
    check("split_one_bad", split, [1, 1], 0)    # values (1, 2)
    check("split_both_good", split, [1, 8], 1)  # values (1, 9)
    check("split_both_bad", split, [2, 1], 0)   # values (2, 3)
    # 4. alpha == 0 in one component only: that component passes.
    check("zero_one_component", split, [0, 1], 1)   # values (0, 1)
    check("zero_plus_bad", split, [0, 2], 0)        # values (0, 2)
    #    Mixed quad+lin: R = (y-1)^2 * 1 constructed square mod P?
    #    Use R = S^2 with S = y: mod y^2-2 -> 2 (square), at y=1 -> 1.
    check("mixed_constructed_square", mixed, [0, 0, 1], 1)
    #    R = y: quad component odd valuation => 0 despite lin value 1.
    check("mixed_one_bad", mixed, [0, 1], 0)

    # 5/6. Recorded constants: degree checksum asserted in cert;
    # issquare_Q2(0) is True, so zero-beta exclusion stays upstream.
    zero_is_square = is_square_q2(0)
    tests.append(zero_is_square is True)
    print(f"issquare_Q2(0)={int(zero_is_square)} "
          "(zero exclusion must stay upstream of exactSquareCert)")

    passed = all(tests)
    print(f"RESULT iso_t16_exact_toy pass={int(passed)} "
          f"tests={len(tests)} components=quad+split+mixed "
          f"issquareQp0={int(zero_is_square)} "
          f"production=GP-factorpadic-ideallog exporter-asserted")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
