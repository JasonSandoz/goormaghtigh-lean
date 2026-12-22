#!/usr/bin/env python3
"""lane129_3_delta mirror: C13 fPole exact constants + mutations.

Recomputes from certC13sub scalars (M=195, plateau 65, h=1/2, d=512):
sum g, R0, autocorr trap sum, trapezoid integral value, poleTerm,
and the fPole algebra 4/d * trap = pole.  Structural checks on the
Lean shard (imports audited, no sorry/admit/native_decide, theorem
inventory).  Mutations must all break the fPole equality.
"""
from fractions import Fraction
import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LEAN = ROOT / "drafts" / "lane129_3_delta.lean"

def plateau(M=195, cap=65):
    return [min(i + 1, M - i, cap) for i in range(M)]

def autocorr(g, k):
    M = len(g)
    return sum(g[i] * g[i + k] for i in range(M) if i + k < M)

def pole(g, h, d):
    S = sum(g); R0 = sum(x * x for x in g)
    return Fraction(2) * h * S * S / (d * R0)

def trap_value(g, h):
    R0 = sum(x * x for x in g)
    return h * sum(Fraction(autocorr(g, k) + autocorr(g, k + 1), 2 * R0)
                   for k in range(len(g)))

def main():
    g = plateau(); M = 195; h = Fraction(1, 2); d = 512
    S = sum(g); R0 = sum(x * x for x in g)
    assert S == 8515, S
    assert R0 == 461955, R0
    # closed forms: 1..64 twice + 67 copies of 65
    assert S == 2 * sum(range(1, 65)) + 67 * 65
    assert R0 == 2 * sum(i * i for i in range(1, 65)) + 67 * 65 * 65
    trap_nat = sum(autocorr(g, k) + autocorr(g, k + 1) for k in range(M))
    assert trap_nat == 72505225 == S * S, trap_nat
    assert autocorr(g, 0) == R0 and autocorr(g, M) == 0
    assert autocorr(g, 1) == 461890  # 1 - fRat 1 = 1/7107 (lane128_5)
    assert 1 - Fraction(autocorr(g, 1), R0) == Fraction(1, 7107)
    tv = trap_value(g, h)
    assert tv == Fraction(1115465, 28428), tv
    assert tv == h * S * S / (2 * R0)
    p = pole(g, h, d)
    assert p == Fraction(1115465, 3638784), p
    assert Fraction(4, d) * tv == p  # fPole algebra, exact
    assert abs(float(p) - 0.306548836) < 5e-10  # lane128_3 pole
    # affine piece spot checks: fStep at sample points = interpolation
    def fstep(x):  # x Fraction >= 0
        t = x / h; k = t.numerator // t.denominator; th = t - k
        fk = Fraction(autocorr(g, k), R0)
        fk1 = Fraction(autocorr(g, k + 1), R0)
        return (1 - th) * fk + th * fk1
    for x in [Fraction(0), Fraction(1, 4), Fraction(37, 10),
              Fraction(195, 2) - Fraction(1, 1000)]:
        t = x / h; k = t.numerator // t.denominator; th = t - k
        assert fstep(x) == (1 - th) * Fraction(autocorr(g, k), R0) \
            + th * Fraction(autocorr(g, k + 1), R0)
    assert fstep(Fraction(195, 2)) == 0 and fstep(Fraction(200)) == 0

    # --- mutations: each must break 4/d * trap == pole ---
    muts = {}
    muts["plateau64"] = Fraction(4, d) * trap_value(plateau(cap=64), h) != p
    muts["plateau66"] = Fraction(4, d) * trap_value(plateau(cap=66), h) != p
    muts["h_eq_1"] = Fraction(4, d) * trap_value(g, Fraction(1)) != p
    muts["d_eq_256"] = Fraction(4, 256) * tv != p
    muts["factor2_not4"] = Fraction(2, d) * tv != p
    muts["pole_num_plus1"] = Fraction(4, d) * tv != p + Fraction(1, 3638784)
    muts["trap_omit_last"] = Fraction(4, d) * h * sum(
        Fraction(autocorr(g, k) + autocorr(g, k + 1), 2 * R0)
        for k in range(M - 1)) != p
    muts["sum_plus1"] = pole([g[0] + 1] + g[1:], h, d) != p
    assert all(muts.values()), muts
    print(f"mutations rejected {sum(muts.values())}/{len(muts)}: "
          + ",".join(sorted(muts)))

    # --- structural audit of Lean shard ---
    src = LEAN.read_text()
    assert not re.search(r"\bsorry\b|\badmit\b|native_decide", src)
    imports = re.findall(r"^import (\S+)", src, re.M)
    expected = ["Mathlib.Algebra.BigOperators.Fin",
                "Mathlib.Algebra.BigOperators.Group.Finset.Basic",
                "Mathlib.Algebra.BigOperators.Group.Finset.Interval",
                "Mathlib.MeasureTheory.Integral.Bochner.Set",
                "Mathlib.Tactic.Linarith", "Mathlib.Tactic.NormNum",
                "Mathlib.Tactic.Ring"]
    assert imports == expected, imports
    # every import already used in lane128_3/128_7 (exists on pin)
    ref = (ROOT / "drafts" / "lane128_3_delta.lean").read_text() \
        + (ROOT / "drafts" / "lane128_7_arch.lean").read_text()
    for imp in imports:
        assert f"import {imp}" in ref, imp
    thms = re.findall(r"^theorem (\w+)", src, re.M)
    assert thms == ["autocorr_eq_zero_of_le", "fStep_eq_affine_on_piece",
                    "fStep_eq_zero_of_ge", "fPole_of_poleIntegral_eq",
                    "sum_gC13", "R0_gC13", "trapNat_c13", "sum_gC13_sq",
                    "trapValue_c13", "poleTerm_c13",
                    "fPole_c13_of_integral_eq", "fPole_c13_of_trap"], thms
    axioms = re.findall(r"^#print axioms (\S+)", src, re.M)
    assert len(axioms) == 11, axioms
    # no repo imports / no other-lane files referenced as deps
    assert "import drafts" not in src and "import Goormaghtigh" not in src
    sha = hashlib.sha256(src.encode()).hexdigest()
    print(f"sum_g={S} R0={R0} trapNat={trap_nat} trapValue={tv} "
          f"poleTerm={p} pole_float={float(p):.9f}")
    print(f"lean_lines={src.count(chr(10))} theorems={len(thms)} "
          f"axiom_prints={len(axioms)} imports={len(imports)} "
          f"repo_deps=0 sha256={sha}")
    print("RESULT lane129_3_delta piece=fPole_C13 "
          "trapNat=72505225 trapValue=1115465/28428 "
          "poleTerm=1115465/3638784 fPole_modulo=hIdent+hAssembly "
          f"mutations={sum(muts.values())}/{len(muts)} "
          "verifier_EXIT=0 lean_checked=pending_dispatch "
          "delta_paid=t9_only closes=0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
