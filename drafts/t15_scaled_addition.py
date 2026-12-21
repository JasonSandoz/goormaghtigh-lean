#!/usr/bin/env python3
"""Toy for scaled-coordinate divisor addition (t15 structural-loss lane).

Context (landed, quoted): t15 B diag EXIT:4 at the N=6200 ceiling;
rep32 depth-1 loss split d0=355 / Q+D0 addition=2362 / halve=1307
(total 4024), so addition is the dominant toll (59%).  The structural
candidate is to perform the Mumford/Cantor addition step in a scaled
coordinate X = x / c (c a power of 2) so the polynomials entering the
gcd/resultant sub-step have balanced coefficients, then transform back
exactly.  Per-class N and dedup cut wall time only; rep32 is a
singleton class, so only a loss-cutting change can help it.

This file is a TOY, not the halving driver.  It models the addition
sub-step that dominates the loss -- extended-Euclidean inversion
s = a1^{-1} mod a2 for coprime Mumford a-polynomials -- on exact
rationals whose roots live at widely separated 2-adic scales (the
regime where unscaled coefficients have huge dynamic range and a
fixed absolute p-adic precision budget is spent on the largest
coefficients).  It checks, exactly:

  1. scaling conjugation is exact: unscale(scale(a)) == a;
  2. the scaled inverse, transformed back, equals the unscaled
     inverse as a rational function identity s*a1 + t*a2 == 1;
  3. coefficient dynamic range (max-min 2-adic valuation, and max
     numerator/denominator bit length) of the intermediate inverse
     drops under the balanced scale;
  4. mutations are rejected: wrong scale exponent on the way back,
     and scale=0 (no-op) shows no improvement.

Ceiling: this proves nothing about the real t15 driver loss.  It only
freezes the scaling algebra + a measurable proxy (dynamic range) so a
driver integration can be scored by an actual diag RESULT.  t15 stays
GRH-conditional, s=kerDim=5, cond1=1, isoUsed=0, Stage-1 not
true-annihilator; no cond2 claim, nothing uploadable.  Any rerun above
the frozen N=6200/cap1800 ceiling remains Jason's decision.
"""

from fractions import Fraction

# ---------------------------------------------------------------- polys
# Polynomials are coefficient lists, low degree first, exact Fractions.

def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else Fraction(0))
                 + (b[i] if i < len(b) else Fraction(0)) for i in range(n)])


def pmul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return trim(out)


def pdivmod(a, b):
    a, b = trim(a), trim(b)
    assert b != [Fraction(0)], "division by zero polynomial"
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = list(a)
    while len(r) >= len(b) and r != [Fraction(0)]:
        k = len(r) - len(b)
        c = r[-1] / b[-1]
        q[k] = c
        for j in range(len(b)):
            r[k + j] -= c * b[j]
        r = trim(r)
    return trim(q), trim(r)


def monic_from_roots(roots):
    p = [Fraction(1)]
    for r in roots:
        p = pmul(p, [-r, Fraction(1)])
    return p


def xgcd(a, b):
    """Return (s, t, g) with s*a + t*b == g (exact)."""
    s0, s1 = [Fraction(1)], [Fraction(0)]
    t0, t1 = [Fraction(0)], [Fraction(1)]
    while trim(b) != [Fraction(0)]:
        q, r = pdivmod(a, b)
        a, b = b, r
        s0, s1 = s1, padd(s0, [-c for c in pmul(q, s1)])
        t0, t1 = t1, padd(t0, [-c for c in pmul(q, t1)])
    return s0, t0, a


# ------------------------------------------------------------- scaling
# Scaled coordinate X = x / c, c = 2^e.  For monic a of degree d,
# A(X) = c^{-d} a(c X) is monic with coefficients A_i = a_i c^{i-d}.
# Inverse: a_i = A_i c^{d-i}.  For a general polynomial s of degree
# < d (the inverse mod a2), the conjugated representative is
# S(X) = s(c X)  (no normalisation), so s_i = S_i c^{-i}.

def scale_monic(a, e):
    d = len(a) - 1
    assert a[-1] == 1, "scale_monic expects monic input"
    return [a[i] * Fraction(2) ** (e * (i - d)) for i in range(d + 1)]


def unscale_monic(A, e):
    d = len(A) - 1
    return [A[i] * Fraction(2) ** (e * (d - i)) for i in range(d + 1)]


def scale_general(s, e):
    return [s[i] * Fraction(2) ** (e * i) for i in range(len(s))]


def unscale_general(S, e):
    return [S[i] * Fraction(2) ** (-e * i) for i in range(len(S))]


# ------------------------------------------------------------- metrics

def v2(fr):
    assert fr != 0
    n, d = abs(fr.numerator), fr.denominator
    v = 0
    while n % 2 == 0:
        n //= 2
        v += 1
    while d % 2 == 0:
        d //= 2
        v -= 1
    return v


def dyn_range(p):
    """2-adic valuation spread of nonzero coefficients (bits of range
    a fixed absolute-precision budget must span)."""
    vs = [v2(c) for c in p if c != 0]
    return max(vs) - min(vs)


def max_bits(p):
    return max(max(abs(c.numerator).bit_length(),
                   c.denominator.bit_length()) for c in p)


# ---------------------------------------------------------------- toy

def main():
    # Roots at separated 2-adic scales: the unscaled Mumford
    # a-polynomials have coefficients spanning ~2^60 in valuation.
    # Disparate operands: Q-like roots at scale 2^20, D0-like roots O(1).
    # (If roots span BOTH extremes inside one polynomial, scaling only
    # tilts the valuation profile and barely helps -- measured during
    # development: range 31 -> 26.  The driver integration must first
    # check which regime the real a_Q / a_D0 coefficient valuations
    # are in; this toy freezes the favourable-regime algebra.)
    a1 = monic_from_roots([Fraction(2**20), Fraction(3 * 2**20),
                           Fraction(-5 * 2**19), Fraction(7 * 2**20)])
    a2 = monic_from_roots([Fraction(-1), Fraction(7, 2),
                           Fraction(3), Fraction(11, 2)])

    # Unscaled addition sub-step: s = a1^{-1} mod a2.
    s, t, g = xgcd(a1, a2)
    assert len(g) == 1 and g[0] != 0, "a1, a2 must be coprime"
    s = [c / g[0] for c in s]
    t = [c / g[0] for c in t]
    assert padd(pmul(s, a1), pmul(t, a2)) == [Fraction(1)]

    # Balanced scale: choose e minimising dynamic range of scaled a1,a2.
    best_e, best_range = None, None
    for e in range(-30, 31):
        r = max(dyn_range(scale_monic(a1, e)), dyn_range(scale_monic(a2, e)))
        if best_range is None or r < best_range:
            best_e, best_range = e, r
    e = best_e

    # Exact conjugation round-trip.
    assert unscale_monic(scale_monic(a1, e), e) == a1
    assert unscale_monic(scale_monic(a2, e), e) == a2

    # Scaled inverse, transformed back, must satisfy the same identity.
    A1, A2 = scale_monic(a1, e), scale_monic(a2, e)
    S, T, G = xgcd(A1, A2)
    assert len(G) == 1 and G[0] != 0
    S = [c / G[0] for c in S]
    T = [c / G[0] for c in T]
    # s(x) = S(x/c) / c^{deg a2} * ... careful: A_i(X) = c^{-d} a_i(cX),
    # so S A1 + T A2 = 1 gives, at X = x/c,
    # S(x/c) a1(x) + T(x/c) a2(x) = c^{d}.  Hence divide by c^d.
    d = len(a1) - 1
    s_back = [c / Fraction(2) ** (e * d) for c in unscale_general(S, e)]
    t_back = [c / Fraction(2) ** (e * d) for c in unscale_general(T, e)]
    assert padd(pmul(s_back, a1), pmul(t_back, a2)) == [Fraction(1)], \
        "scaled inverse does not transform back to an inverse"
    # And it agrees with the unscaled inverse modulo a2 (uniqueness):
    _, rem = pdivmod(padd(s_back, [-c for c in s]), a2)
    assert rem == [Fraction(0)], "scaled/unscaled inverses differ mod a2"

    # Proxy measurement: dynamic range / bit size of intermediates.
    range_unscaled = max(dyn_range(a1), dyn_range(a2), dyn_range(s))
    range_scaled = max(dyn_range(A1), dyn_range(A2), dyn_range(S))
    bits_unscaled = max(max_bits(a1), max_bits(a2), max_bits(s))
    bits_scaled = max(max_bits(A1), max_bits(A2), max_bits(S))
    print(f"scale exponent e={e} (c=2^{e})")
    print(f"dynamic range (v2 spread): unscaled={range_unscaled} "
          f"scaled={range_scaled}")
    print(f"max coeff bits:            unscaled={bits_unscaled} "
          f"scaled={bits_scaled}")
    assert range_scaled < range_unscaled, "scaling did not balance range"

    # Mutation 1: wrong exponent on the way back must break identity.
    s_bad = [c / Fraction(2) ** ((e + 1) * d)
             for c in unscale_general(S, e + 1)]
    t_bad = [c / Fraction(2) ** ((e + 1) * d)
             for c in unscale_general(T, e + 1)]
    assert padd(pmul(s_bad, a1), pmul(t_bad, a2)) != [Fraction(1)], \
        "mutation accepted: wrong scale exponent"

    # Mutation 2: e=0 is a no-op (no range improvement claimed).
    assert scale_monic(a1, 0) == a1 and dyn_range(scale_monic(a1, 0)) \
        == dyn_range(a1)

    # Mutation 3: dropping the c^d normalisation must break identity
    # whenever e != 0 (guards the exact factor in the transform-back).
    if e != 0:
        s_nonorm = unscale_general(S, e)
        t_nonorm = unscale_general(T, e)
        assert padd(pmul(s_nonorm, a1), pmul(t_nonorm, a2)) \
            != [Fraction(1)], "mutation accepted: missing c^d factor"

    print("RESULT t15_scaled_addition_toy pass=1 "
          f"e={e} range_unscaled={range_unscaled} "
          f"range_scaled={range_scaled} bits_unscaled={bits_unscaled} "
          f"bits_scaled={bits_scaled} mutations_rejected=3 "
          "cond2_claim=none")


if __name__ == "__main__":
    main()
