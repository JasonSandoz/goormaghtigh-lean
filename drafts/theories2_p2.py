#!/usr/bin/env python3
"""Theories2 T12 test: Chabauty-Coleman at p=2 (drafts/theories2/t12.md).

Claim under test: on x^2+x+1=R_{2t}(y), X=2x+1, X^2=4R_{2t}(y)-3,
integral points have y even and lie in one of two dyadic branch disks
(y in 2Z_2, X(0)=+-1).  For a Coleman annihilator
omega=sum_{i=0}^{t-2} a_i y^i dy/X with a_i in Z_2, F(y)=int_0^y omega,
G(z)=F(2z)/(2z) satisfies G(z) = a0 + a1 z (mod 2) in F_2[[z]].
Hence a0 odd, a1 even => G a unit => only integral point per branch
is y=0.  Condition (1.1) is projection of W cap Z_2^g mod 2 (W the
annihilator space, dim m=g-rank) to coords (a0,a1) containing (1,0).

Scope: exact light arithmetic + export audit only.  No git, no heavy
run, no Lean.  delta_paid=0 closes=0 throughout.

Findings (see RESULT): series mechanism is exact; the annihilator
half is untestable from landed exports -- every annihilator basis in
tree is at p=3 in a scaled 2g de Rham basis, none at p=2 in the
holomorphic lattice sum Z_2 y^i dy/X.  Kill criterion (a) of t12.md
therefore fires for every slice as currently staffed.  Two corrections
to the note: (i) m>=g-1 does NOT dimension-force (1,0) (counterexample
W={a0=0}, dim g-1, projection misses (1,0)); only m=g forces it, and
rank>=1 (D0) excludes that.  Random-subspace heuristic is nevertheless
favourable at the landed rank bounds.  (ii) The Neron-lattice risk is
misframed: (1.1) for a in the stated lattice is sufficient regardless
of the Neron lattice; lattice index only affects existence of such a.

Friction footer: t12.md priced (1.1) as checkable by F_2 linear algebra
on landed exports, but landed annihilator exports are p=3 / 2g-basis /
Stage-1, so their mod-2 projection is meaningless for p=2.  Rule:
annihilator exports must state (prime, basis, lattice scaling,
provenance) in the filename/schema, and a parity condition at p is
only testable from an export at the same p in the same lattice --
add annihilatorBasisMod2 with provenance before staffing p=2 Chabauty.
"""
import glob
import json
import os
from fractions import Fraction

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
N = 40  # series truncation order


def v2(fr):
    """2-adic valuation of a Fraction (None for 0)."""
    if fr == 0:
        return None
    n, d = abs(fr.numerator), fr.denominator
    v = 0
    while n % 2 == 0:
        n //= 2
        v += 1
    while d % 2 == 0:
        d //= 2
        v -= 1
    return v


def inv_x_series(t, s, n=N):
    """1/X(y) truncated, X(0)=s=+-1, X^2=1+4*(y+...+y^{2t-1}). Exact."""
    A = [Fraction(0)] * (n + 1)
    A[0] = Fraction(1)
    for i in range(1, min(n, 2 * t - 1) + 1):
        A[i] = Fraction(4)
    X = [Fraction(0)] * (n + 1)
    X[0] = Fraction(s)
    for k in range(1, n + 1):
        X[k] = (A[k] - sum(X[j] * X[k - j] for j in range(1, k))) / (2 * s)
    # verify X^2 = A truncated
    for k in range(n + 1):
        assert sum(X[j] * X[k - j] for j in range(k + 1)) == A[k], (t, s, k)
    inv = [Fraction(0)] * (n + 1)
    inv[0] = Fraction(s)
    for k in range(1, n + 1):
        inv[k] = -s * sum(X[j] * inv[k - j] for j in range(1, k + 1))
    for k in range(n + 1):
        assert sum(X[j] * inv[k - j] for j in range(k + 1)) == (1 if k == 0 else 0)
    return inv


def g_coeffs(t, s, a, n=24):
    """Coeffs of G(z)=F(2z)/(2z), F=int_0^y (sum a_i y^i)/X dy. Exact."""
    inv = inv_x_series(t, s, n + 2)
    # integrand coeff of y^k
    integ = [sum(a[i] * inv[k - i] for i in range(min(len(a), k + 1)))
             for k in range(n + 1)]
    # F coeff of y^{k+1} is integ[k]/(k+1); G coeff of z^k is
    # integ[k]/(k+1) * 2^k  (F(2z)/(2z): y^{k+1} -> 2^k z^k)
    return [integ[k] * Fraction(2) ** k / (k + 1) for k in range(n + 1)]


def test_series():
    print("== series audit t=3..19, both branches ==")
    for t in range(3, 20):
        for s in (1, -1):
            inv = inv_x_series(t, s)
            assert inv[0] == s
            for k in range(1, N + 1):
                assert inv[k].denominator == 1, (t, s, k, inv[k])
                assert inv[k] % 2 == 0, (t, s, k, inv[k])
    print("1/X: const +-1, all higher coeffs even integers, order", N)
    # G(z) mod 2 = a0 + a1 z for arbitrary integral a (deterministic set)
    import random
    rng = random.Random(20261221)
    trials = 0
    for t in (3, 5, 7, 8, 12, 17, 18, 19):
        g = t - 1
        for s in (1, -1):
            cases = [[1] + [0] * (g - 1), [0, 1] + [0] * (g - 2),
                     [1, 1] + [0] * (g - 2), [0] * g]
            cases += [[rng.randint(-8, 8) for _ in range(g)]
                      for _ in range(6)]
            for a in cases:
                G = g_coeffs(t, s, a)
                assert v2(G[0] - a[0]) is None or v2(G[0] - a[0]) >= 1, (t, s, a)
                assert v2(G[1] - a[1]) is None or v2(G[1] - a[1]) >= 1, (t, s, a)
                for k in range(2, len(G)):
                    assert G[k] == 0 or v2(G[k]) >= 1, (t, s, a, k, G[k])
                trials += 1
    print(f"G(z)=a0+a1*z mod 2 verified exact, {trials} (t,branch,a) cases")
    # mutation controls: parity patterns that do NOT give a unit
    for a, expect in (([1, 0], "unit: y=0 only"),
                      ([1, 1], "1+z: z=1 mod 2 not excluded"),
                      ([0, 1], "z: no info beyond z even"),
                      ([0, 0], "0 mod 2: no info")):
        G = g_coeffs(7, 1, a + [0] * 4)
        mod2 = [int(G[k]) % 2 if G[k].denominator == 1 else None
                for k in range(2)]
        assert mod2 == [a[0] % 2, a[1] % 2]
        print(f"  a0,a1={a} -> G mod2 coeffs {mod2}  ({expect})")
    # y odd impossible mod 2; y even => x=0 or 1 mod 2
    for yy in (0, 1):
        sols = []
        for t in (3, 7, 19):
            R = sum(yy ** i for i in range(2 * t)) % 2
            sols.append([x for x in (0, 1) if (x * x + x + 1 - R) % 2 == 0])
        print(f"  y={yy} mod2: x solutions per t=3,7,19: {sols}")
    assert all(sum(1 for _ in range(2 * t)) % 2 == 0 for t in range(3, 20))


def load_json(path):
    txt = open(path).read()
    return json.loads(txt[txt.index("{"):])


def test_exports():
    print("== annihilator export audit ==")
    found = []
    for path in sorted(glob.glob(os.path.join(ROOT, "drafts", "*.json"))):
        try:
            d = load_json(path)
        except Exception:
            continue
        if isinstance(d, dict) and "annihilator_rows_mod" in d:
            found.append((os.path.basename(path), d.get("p"), d.get("genus"),
                          len(d["annihilator_rows_mod"]),
                          len(d["annihilator_rows_mod"][0]),
                          d.get("basis")))
    for row in found:
        print(" ", row)
    assert found and all(p == 3 for _, p, *_ in found), found
    # row length 2g (full de Rham), not g (holomorphic): mod-2 projection
    # of these rows is not the (a0,a1) of (1.1) even ignoring prime.
    assert all(rowlen == 2 * g for _, _, g, _, rowlen, _ in found)
    print("p2 annihilator basis in tree: 0; p3 2g-basis Stage-1 only")
    return found


def qbinom(n, k, q=2):
    if k < 0 or k > n:
        return 0
    num = den = 1
    for i in range(k):
        num *= q ** (n - i) - 1
        den *= q ** (k - i) - 1
    return num // den


def test_dimension():
    print("== dimension read-off (m_lb = g - kerDimUpper) ==")
    slices = []
    # C7: kerDim nested under minimalS; genus 6
    d = load_json(os.path.join(ROOT, "drafts/c7_selmer_export.json"))
    slices.append(("C7", 7, 6, d["minimalS"]["kerDim"], "certified"))
    for name, fn, label in (
            ("t6", "t6_selmer_fast_v3.json", "certified"),
            ("t8", "t8_selmer_fast_v3.json", "certified"),
            ("t17", "t17_selmer_fast_v3.json", "GRH"),
            ("t18", "t18_selmer_fast_v3.json", "GRH"),
            ("C19", "c19_selmer_export.json", "GRH")):
        d = load_json(os.path.join(ROOT, "drafts", fn))
        slices.append((name, d["t"], d["genus"], d["kerDimUpper"], label))
    for name, t, g, ker_up, label in slices:
        m = g - ker_up
        # P(random m-subspace of F2^g projects onto a set containing (1,0)):
        # miss iff W subset preimage of span(0,1) or span(1,1) (union;
        # intersection = preimage of 0, dim g-2).
        bad = 2 * qbinom(g - 1, m) - qbinom(g - 2, m)
        p_hit = 1 - bad / qbinom(g, m)
        print(f"  {name}: g={g} kerUpper={ker_up} m_lb={m} ({label}) "
              f"P_random_contains_(1,0)={p_hit:.4f} "
              f"dim_forced={int(m == g)}")
    # correction: m=g-1 does not force (1,0)
    # W={a0=0} has dim g-1 and projection {(0,0),(0,1)} misses (1,0);
    # W={a0=a1} likewise.  Only m=g (rank 0, excluded by D0) forces it.
    print("  counterexample W={a0=0}: dim g-1, projection misses (1,0);"
          " note's m>=g-1 guarantee is false")


def main():
    test_series()
    test_exports()
    test_dimension()
    print("RESULT theories2_p2 series_mechanism=1 g_mod2_a0_a1z=1 "
          "p2_annihilator_basis_in_tree=0 p3_stage1_2g_only=1 "
          "dim_guarantee_m_ge_gminus1=0 heuristic_favourable=1 "
          "kill_criterion_a_fires_all_slices=1 live_conditional_on_"
          "p2_annihilator_export=1 delta_paid=0 closes=0")
    print("EXIT:0")


if __name__ == "__main__":
    main()
