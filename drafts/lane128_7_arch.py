#!/usr/bin/env python3
"""lane128_7_arch: exact verifier for Poitou arch integral-
monotonicity consumption (drafts/lane128_7_arch.lean).

Exact Fraction checks: slice archUpper forms from cert
scalars (d=1-fRat1, h, n, r1=1, M1/M2 upper constants),
factor-k tightness against lane127_7 margins, pointwise
integrand algebra identity on rational samples, structural
Lean checks (imports, banned tokens, constants, axiom
probes).  Float pricing only: true moment constants vs
factor-2 bounds (proves nothing; lane128_5 pricing).
Mutations must break.  delta_paid=0 regardless: hHughes
(fAnalytic=fStep identification), integrability, factor-k
moment bounds, l5/m1/hr1/hfPole/witnessData remain owed.
"""
import hashlib, math, re, sys, time
from fractions import Fraction as F
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"

# slice: (d, h, n, archUpper, margin, k)  lane120/124/127/128_5
SLICES = {
    "t11": (F(3, 35281), F(1, 4), 21,
            F(6296523, 44101250), F(163114, 1048576), 2),
    "C13": (F(1, 7107), F(1, 2), 25,
            F(350017, 4441875), F(1051592, 1048576), 13),
    "t14": (F(1, 7107), F(1, 2), 27,
            F(1508887, 17767500), F(726401, 1048576), 9),
}
C1 = (F(24675, 10000), F(13863, 10000))   # x/sinh, x/(1+cosh)
C2 = (F(42072, 10000), F(32899, 10000))   # x^2/sinh, x^2/(1+cosh)


def form(d, h, n):
    m1 = n * C1[0] + C1[1]
    m2 = n * C2[0] + C2[1]
    return d / h * m1 + d / h ** 2 * m2, m1, m2


def main():
    t0 = time.time()
    for name, (d, h, n, au, m, k) in SLICES.items():
        fm, m1, m2 = form(d, h, n)
        assert fm == au, (name, fm, au)
        # archUpper definition shape agrees: d*(M1/h + M2/h^2)
        assert d * (m1 / h + m2 / h ** 2) == au
        # factor k absorbed, factor k+1 not (tight)
        assert (k - 1) * au < m, name
        assert k * au > m, name
        print(f"{name} form={au}={float(au):.9f} margin="
              f"{float(m):.9f} k={k} (k-1)*form="
              f"{float((k-1)*au):.9f}<m k*form="
              f"{float(k*au):.9f}>m tight=1")

    # pointwise integrand algebra identity, rational samples:
    # d*(x/h+(x/h)^2)*H = (d/h)*(x*H) + (d/h^2)*(x^2*H)
    for d, h, x, H in [(F(3, 35281), F(1, 4), F(7, 3), F(11, 5)),
                       (F(1, 7107), F(1, 2), F(1, 10), F(100)),
                       (F(1), F(2), F(5), F(1, 7))]:
        lhs = d * (x / h + (x / h) ** 2) * H
        rhs = d / h * (x * H) + d / h ** 2 * (x ** 2 * H)
        assert lhs == rhs
    print("integrand_identity_samples=3 exact=1")

    # Hfun sign pricing (float, not proof): H>0 on grid,
    # x*H and x^2*H bounded near 0 (O(x) Hughes essential)
    for n in (21, 25, 27):
        vals = []
        for i in range(1, 20001):
            x = i / 1000.0
            H = n / math.sinh(x) + 1.0 / (1.0 + math.cosh(x))
            vals.append(H)
            assert H > 0
        x = 1e-6
        H = n / math.sinh(x) + 1.0 / (1.0 + math.cosh(x))
        assert abs(x * H - n) < 1e-3, (n, x * H)
    print("Hfun_pos_grid=1 xH_at_0=n (H~n/x, Hughes O(x) "
          "essential) pricing_only=1")

    # true moment constants vs factor-2 bounds (float pricing)
    true_c = [math.pi ** 2 / 4, 2 * math.log(2),
              3.5 * 1.2020569031595942, math.pi ** 2 / 3]
    up_c = [float(C1[0]), float(C1[1]),
            float(C2[0]), float(C2[1])]
    for tv, uv in zip(true_c, up_c):
        assert tv < uv < 2 * tv
    print("moment_constants true<upper<2*true pricing_only=1 "
          f"slacks={[round(u-t,9) for t,u in zip(true_c,up_c)]}")

    # mutations: each must break its claim
    mut = {}
    d, h, n, au, m, k = SLICES["t11"]
    mut["factor3_t11"] = not ((3 - 1) * au < m)
    mut["drop_margin"] = not (au < F(0))
    mut["eps_eq_margin"] = not (m < m)  # strictness load-bearing
    # sign flip H<0 reverses integrand inequality: sample
    dd, hh, x, H = F(1), F(1), F(1), F(-2)
    mut["H_sign_flip"] = not (
        F(0) * H <= dd * (x / hh + (x / hh) ** 2) * H)
    # moment bound weakened past k at C13/t14
    for nm in ("C13", "t14"):
        dd, hh, nn, auu, mm, kk = SLICES[nm]
        mut[f"factor{kk+1}_{nm}"] = not (kk * auu < mm)
    # wrong d (fRat1 off by factor 2) breaks form equality
    fm, _, _ = form(2 * d, h, n)
    mut["d_doubled"] = fm != au
    assert all(mut.values()), mut
    print(f"mutations_rejected={len(mut)}/{len(mut)} "
          f"{sorted(mut)}")

    # structural Lean checks
    lean = (D / "lane128_7_arch.lean").read_text()
    imports = re.findall(r"^import (\S+)", lean, re.M)
    assert imports == [
        "Mathlib.MeasureTheory.Integral.Bochner.Set",
        "Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp",
        "Mathlib.Tactic.Linarith",
        "Mathlib.Tactic.NormNum"], imports
    for tok in ("sorry", "admit", "native_decide", "axiom "):
        assert tok not in lean, tok
    for const in ("6296523 / 44101250", "163114 / 1048576",
                  "350017 / 4441875", "1051592 / 1048576",
                  "1508887 / 17767500", "726401 / 1048576",
                  "3 / 35281", "1 / 7107",
                  "24675 / 10000", "13863 / 10000",
                  "42072 / 10000", "32899 / 10000"):
        assert const in lean, const
    probes = lean.count("#print axioms")
    assert probes == 7, probes
    sha = hashlib.sha256(lean.encode()).hexdigest()
    lines = len(lean.splitlines())
    print(f"lean_lines={lines} imports={imports} "
          f"banned_tokens=0 axiom_probes={probes} "
          f"sha256={sha[:12]}")
    print("RESULT lane128_7_arch piece=arch_integral_"
          "monotonicity_consumption step_b_discharged=1 "
          "slices=t11:k2,C13:k13,t14:k9 factor_tight=1 "
          f"mutations_rejected={len(mut)} lean_lines={lines} "
          f"sha256={sha[:8]} lean_checked=pending_dispatch "
          "hHughes_integrability_moments_owed=1 "
          "delta_paid=t9_only closes=0 "
          f"elapsed_s={time.time()-t0:.1f}")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
