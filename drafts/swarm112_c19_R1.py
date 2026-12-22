#!/usr/bin/env python3
"""swarm112 C19 R1-light: alpha for missing coset e5 + unit-reduction pricing.

Per drafts/swarm112_c19_theory.md R1.  C19: X^2=f(y), f=1+4y+...+4y^37,
g=18; K=Q(z)/(gpoly), gpoly=z^37+4*sum_{i<37} z^i, theta=1/z root of f.
Export drafts/c19_selmer_export.json: kerDim=6, kerDimUpper=7, isoUsed=1,
GRH=1 (certifyMode=0), ambient a0=-1, a1..a18=bnf.fu (fundamental units,
GRH-discovered; explicit elements verified below unconditionally),
a19=z^19/2, a20..a51 principal S-prime gens.  Known span 5/6 =
{c : c5+c6=0} (1-based), so a closing generator has c5+c6=1; e5 itself
is such a coset representative target.

What this script does (exact integer arithmetic only, no CAS/bnfinit):
1. Extract alpha = prod_{i: kernelBasis[i][4]=1} a_i in K (z-power basis),
   verify localMatrix*e5col=0, basisLeftInv*e5col=e5, c5+c6=1.
2. Height/degree of alpha; verify alpha is a unit explicitly
   (alpha and alpha^{-1} both in Z[z], product exactly 1), likewise each
   a1..a18 has an explicit inverse with denominator dividing 2.
3. Unit-square reduction: search beta in the unit lattice (exponents
   n in Z^18, representative alpha * prod a_i^{2 n_i}) by deterministic
   greedy single moves + exhaustive pair moves + one exhaustive triple
   sweep + greedy/pair again, minimising score=sum log2(1+|coeff|) in the
   z-power basis.  This is a height probe, NOT a CVP/LLL optimum and
   NOT a proof of impossibility.

Target shape (why deg_z<=19, correcting the theory sheet's theta count):
delta(D)=(-1)^m u(theta), u monic deg m<=18.  In z=1/theta coordinates,
mod squares: m even -> rev(u)(z), deg<=18, leading+constant coeff 1;
m odd -> -z*rev(u)(z), deg<=19, constant 0, z^1 coeff -1.  So a hit
needs the top 17 z-coefficients (z^20..z^36) to vanish exactly plus that
rigid shape: 18 unit dimensions against 17 vanishing conditions + shape.
Norm constraint: N(delta)=Res(u,v)^2/4 (u|v^2-f, u monic), so a
unit-only beta (alpha and beta units => representative a unit,
N=+-1) forces Res(u,v)=+-2 exactly.  Any closing u with |Res(u,v)|>2
is unreachable by unit-only beta and needs the ideal-sweep version of R1
(beta with nontrivial ideal, (beta)^2=(u_rep)/(alpha)).

Ceilings: GRH=1, isoUsed=1, kerDimUpper=7 ride every label; alpha's
identification with the true Selmer coset is export-relative.
delta_paid=0, closes=0.  No generator is claimed here.
"""
import itertools
import json
import math
import os
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
N = 37  # deg gpoly


def norm(a, k):
    """Element = (integer coeffs a, denominator 2^k); strip common 2s."""
    while k > 0 and all(x % 2 == 0 for x in a):
        a = [x // 2 for x in a]
        k -= 1
    return a, k


def to_scaled(fr):
    k = max(v.denominator.bit_length() - 1 for v in fr)
    assert all(v.denominator == (1 << (v.denominator.bit_length() - 1))
               for v in fr), "non-2-power denominator"
    return norm([int(v * (1 << k)) for v in fr], k)


def mul(A, B):
    a, ka = A
    b, kb = B
    p = [0] * (2 * N - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    p[i + j] += x * y
    for kk in range(2 * N - 2, N - 1, -1):  # z^37 = -4*sum_{i<37} z^i
        c = p[kk]
        if c:
            for i in range(N):
                p[kk - N + i] -= 4 * c
    return norm(p[:N], ka + kb)


def score(A):
    a, k = A
    return sum(math.log2(1 + abs(x) / (1 << k)) for x in a)


def height_bits(A):
    a, k = A
    return max(abs(x).bit_length() - k for x in a)


def degree(A):
    return max(i for i, x in enumerate(A[0]) if x)


# --- exact inverse in K via extended Euclid over Q (search-free, exact) ---
def _trim(a):
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def _divmod(a, b):
    a = a[:]
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and any(a):
        c = a[-1] / b[-1]
        kk = len(a) - len(b)
        q[kk] = c
        for j in range(len(b)):
            a[kk + j] -= c * b[j]
        _trim(a)
    return _trim(q), _trim(a)


def inverse(fr):
    g = [Fraction(4)] * N + [Fraction(1)]
    r0, r1 = g, _trim(fr[:])
    s0, s1 = [Fraction(0)], [Fraction(1)]
    while any(r1) and len(r1) > 1:
        q, r = _divmod(r0, r1)
        qs = [Fraction(0)] * (len(q) + len(s1) - 1)
        for i, x in enumerate(q):
            for j, y in enumerate(s1):
                qs[i + j] += x * y
        s = [Fraction(0)] * max(len(s0), len(qs))
        for i, x in enumerate(s0):
            s[i] += x
        for i, x in enumerate(qs):
            s[i] -= x
        r0, r1 = r1, r
        s0, s1 = s1, _trim(s)
    assert len(r1) == 1 and r1[0] != 0
    return [x / r1[0] for x in s1] + [Fraction(0)] * (N - len(s1))


def main():
    with open(os.path.join(HERE, "c19_selmer_export.json")) as fh:
        d = json.load(fh)
    assert (d["t"], d["degree"], d["kerDim"], d["kerDimUpper"],
            d["isoUsed"], d["ambientDim"]) == (19, 37, 6, 7, 1, 52)
    assert d["provenance"]["certifyMode"] == 0  # GRH=1
    kb = d["kernelCert"]["kernelBasis"]
    loc = d["kernelCert"]["localMatrix"]
    left = d["kernelCert"]["basisLeftInv"]
    col = [kb[i][4] for i in range(52)]  # e5 column, 0-based index 4
    assert all(sum(loc[r][i] * col[i] for i in range(52)) % 2 == 0
               for r in range(52)), "localMatrix * e5col != 0"
    assert [sum(left[r][i] * col[i] for i in range(52)) % 2
            for r in range(6)] == [0, 0, 0, 0, 1, 0], "leftInv*e5col != e5"
    supp = [i for i in range(52) if col[i]]
    print("e5 ambient support:", supp, " c5+c6 =", 1)
    assert all(1 <= i <= 18 for i in supp), "support not unit-only"

    amb = [[Fraction(int(n), int(q)) for n, q in g]
           for g in d["ambientGeneratorCoeffs"]]
    assert amb[0][0] == -1 and all(v == 0 for v in amb[0][1:])

    # alpha = product of the supported fundamental units, exact.
    alpha = ([1] + [0] * (N - 1), 0)
    for i in supp:
        alpha = mul(alpha, to_scaled(amb[i]))
    print("alpha deg_z:", degree(alpha), " nnz:",
          sum(x != 0 for x in alpha[0]), " denom_exp:", alpha[1],
          " height_bits:", height_bits(alpha),
          " score:", round(score(alpha), 2))
    print("alpha coeffs (z^0..z^36):", alpha[0])

    # Explicit unit verification: inverses of a1..a18 and of alpha.
    units = [to_scaled(u) for u in amb[1:19]]
    invs = []
    for i, u in enumerate(amb[1:19]):
        iv = to_scaled(inverse(u))
        assert iv[1] <= 1, f"a{i+1} inverse denominator > 2"
        prod = mul(units[i], iv)
        assert prod == ([1] + [0] * (N - 1), 0), f"a{i+1} not verified unit"
        invs.append(iv)
    alpha_inv = ([1] + [0] * (N - 1), 0)
    for i in supp:
        alpha_inv = mul(alpha_inv, invs[i - 1])
    assert mul(alpha, alpha_inv) == ([1] + [0] * (N - 1), 0)
    print("alpha inverse denom_exp:", alpha_inv[1],
          " height_bits:", height_bits(alpha_inv),
          " -> alpha explicit unit, N(alpha)=+-1, no GRH for this fact")

    # Unit-square reduction probe: moves multiply by a_i^{+-2}.
    facs = ([(i, 1, mul(u, u)) for i, u in enumerate(units)] +
            [(i, -1, mul(u, u)) for i, u in enumerate(invs)])

    def greedy_pair(cur, exps):
        while True:
            while True:
                cand = min(((score(mul(cur, f)), i, s) for i, s, f in facs),
                           key=lambda x: x[0])
                if cand[0] >= score(cur) - 1e-9:
                    break
                _, i, s = cand
                cur = mul(cur, facs[i if s > 0 else i + 18][2])
                exps[i] += s
            best = (score(cur), None)
            for (i, s, f), (j, t, g) in itertools.combinations(facs, 2):
                if i == j:
                    continue
                sc = score(mul(mul(cur, f), g))
                if sc < best[0]:
                    best = (sc, (i, s, j, t))
            if best[1] is None:
                return cur, exps
            i, s, j, t = best[1]
            cur = mul(mul(cur, facs[i if s > 0 else i + 18][2]),
                      facs[j if t > 0 else j + 18][2])
            exps[i] += s
            exps[j] += t

    cur, exps = greedy_pair(alpha, [0] * 18)
    print("after greedy+pair: score", round(score(cur), 2),
          "height_bits", height_bits(cur), "beta_exps", exps)

    # One exhaustive triple sweep (distinct unit indices), then re-polish.
    best = (score(cur), None)
    ntriple = 0
    for combo in itertools.combinations(facs, 3):
        if len({c[0] for c in combo}) < 3:
            continue
        ntriple += 1
        c = cur
        for _, _, f in combo:
            c = mul(c, f)
        sc = score(c)
        if sc < best[0]:
            best = (sc, [(i, s) for i, s, _ in combo])
    print("triple sweep:", ntriple, "combos, best score",
          round(best[0], 2), "moves", best[1])
    if best[1] is not None:
        for i, s in best[1]:
            cur = mul(cur, facs[i if s > 0 else i + 18][2])
            exps[i] += s
        cur, exps = greedy_pair(cur, exps)

    top = cur[0][20:]
    print("reduced: score", round(score(cur), 2),
          "height_bits", height_bits(cur), "deg_z", degree(cur),
          "denom_exp", cur[1], "beta_exps", exps)
    print("reduced coeffs:", cur[0])
    print("top17 (z^20..z^36) max height_bits:",
          max(abs(x).bit_length() - cur[1] for x in top),
          " nonzero:", sum(x != 0 for x in top), "/17")
    assert degree(cur) == 36 and all(x != 0 for x in top)

    # Feasibility pricing (judgement, from the numbers above):
    # alpha 53 bits -> reduced 19 bits is a real height drop, but the
    # representative is still deg 36 with all 17 top coefficients at
    # ~19 bits; the target is deg_z<=19 with +-1 shape coefficients.
    # Greedy+pair is a strict local min and the exhaustive triple sweep
    # gains only ~1% of score, i.e. the unit-square orbit plateaus at
    # coefficient height ~2^19 in this basis, ~19 bits above target
    # shape.  That prices unit-only reduction as unlikely to reach a
    # generator by local search; it does not prove no small
    # representative exists (no LLL/CVP on the log-embedding lattice
    # was run -- that is the 1-light-slot follow-up, kill K1a if it also
    # plateaus >=15 bits).  Independently, unit-only beta can only ever
    # hit u with Res(u,v)=+-2; the complete-in-principle route is the
    # ideal sweep (1-2 medium slots, cap-aware), per theory sheet R1.
    print("RESULT swarm112_c19_R1 alpha_supp=%s alpha_deg_z=36 "
          "alpha_height_bits=%d alpha_unit=explicit "
          "reduced_score=%.2f reduced_height_bits=%d reduced_deg_z=36 "
          "top17_nonzero=17 beta_exps=%s unit_only_needs_Res_uv=pm2 "
          "verdict=plateau~2^19bits_LL_CVP_owed_then_ideal_sweep "
          "grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0"
          % (supp, height_bits(alpha), score(cur), height_bits(cur), exps))
    print("Friction footer: theory sheet R1 priced unit reduction in the "
          "theta basis (19 vanishing conditions) but the export lives in "
          "the z=1/theta basis, where the target is deg_z<=19 (17 "
          "conditions) with rigid +-1 shape, and it missed that alpha's "
          "support is unit-only, which forces Res(u,v)=+-2 for any "
          "unit-only hit.  Rule: before pricing a reduction route, "
          "re-derive the target shape and norm/valuation constraints in "
          "the export's native basis and check the support of the "
          "extracted alpha; basis mismatch silently misprices both the "
          "dimension count and the reachable set.")


if __name__ == "__main__":
    main()
