#!/usr/bin/env python3
"""lane128_5 delta verifier: gamma standalone mirror + arch/m1
quantification. Exact Fraction for all load-bearing claims;
mpmath only for labelled pricing (true arch integral, moment
constant slacks). delta_paid=t9 only, closes=0."""
import hashlib, math, re
from fractions import Fraction as F
import mpmath as mp
mp.mp.dps = 30

# ---- gamma mirror (lane126_2 route, rechecked) ----
H20 = sum(F(1, k) for k in range(1, 21))
assert H20 == F(55835135, 15519504)
# log21 bound: exp(3+4453/100000) >= 21 via exp1>27182818283/1e10
# and degree-3 Taylor floor for exp(4453/100000)
x = F(4453, 100000)
taylor = sum(x**k / math.factorial(k) for k in range(4))
floor_c = F(1045536177027, 10**12)
assert floor_c <= taylor
assert F(27182818283, 10**10)**3 * floor_c > 21
gamma_lb = H20 - F(304453, 100000) + F(1, 2) * (F(1, 21) - F(1, 100001))
assert gamma_lb > F(577, 1000)
slack = gamma_lb - F(577, 1000)
# negative controls: no tail, weaker log bound
assert H20 - F(304453, 100000) < F(577, 1000)
assert H20 - F(3044549, 1000000) + F(1, 2) * (F(1, 21) - F(1, 100001)) < F(577, 1000)
print(f"gamma_lb={float(gamma_lb):.12f} slack_over_577/1000={float(slack):.3e} "
      f"neg_controls=no_tail_fail,weaker_log_fail")

# ---- archUpper exact per slice from cert scalars ----
def arch_upper(M, cap, h, n, r1=1):
    g = [min(i + 1, min(M - i, cap)) for i in range(M)]
    R0 = sum(v * v for v in g)
    ac1 = sum(g[i] * g[i + 1] for i in range(M - 1))
    d = 1 - F(ac1, R0)
    M1 = n * F(24675, 10000) + r1 * F(13863, 10000)
    M2 = n * F(42072, 10000) + r1 * F(32899, 10000)
    return d, M1, M2, d * (M1 / h + M2 / h**2), g, R0

slices = {
    # name: (M, cap, h, n, scaled margin, archUpper exact, factor k: arch<=k*au suffices)
    "t11": (251, 105, F(1, 4), 21, 163114, F(6296523, 44101250), 2),
    "C13": (195, 65, F(1, 2), 25, 1051592, F(350017, 4441875), 13),
    "t14": (195, 65, F(1, 2), 27, 726401, F(1508887, 17767500), 9),
}
for name, (M, cap, h, n, scaled, au_exp, k) in slices.items():
    d, M1, M2, au, g, R0 = arch_upper(M, cap, h, n)
    assert au == au_exp, (name, au)
    m = F(scaled, 1048576)
    # k*au suffices iff (k-1)*au < m ; k+1 fails (tight factor)
    assert (k - 1) * au < m, name
    assert k * au >= m, (name, "factor not tight")
    # moment-error tolerances: a=d/h, b=d/h^2; delta2 alone < m/b
    a, b = d / h, d / h**2
    print(f"{name} n={n} h={h} 1-fRat1={d}={float(d):.10f} "
          f"M1up={float(M1):.4f} M2up={float(M2):.4f} "
          f"archUpper={float(au):.9f} margin={float(m):.9f} "
          f"arch<={k}*archUpper_suffices {k+1}x_fails "
          f"a={float(a):.3e} b={float(b):.3e} "
          f"d1_tol={float(m/a):.1f} d2_tol={float(m/b):.1f} "
          f"arch_suffices_below={float(au+m):.9f}")

# uniform factor-2 moment loss: arch <= 2*au at every slice absorbed
for name, (M, cap, h, n, scaled, au_exp, k) in slices.items():
    assert au_exp < F(scaled, 1048576), name
print("factor2_moment_loss_absorbed=all_slices (binding t11)")

# ---- pricing only (mpmath, NOT load-bearing) ----
for name, val, c in [
    ("int x/sinh=pi^2/4", mp.pi**2 / 4, F(24675, 10000)),
    ("int x/(1+cosh)=2ln2", 2 * mp.log(2), F(13863, 10000)),
    ("int x^2/sinh=7zeta3/2", mp.mpf(7) / 2 * mp.zeta(3), F(42072, 10000)),
    ("int x^2/(1+cosh)=pi^2/3", mp.pi**2 / 3, F(32899, 10000))]:
    s = mp.mpf(c.numerator) / c.denominator - val
    assert s > 0
    print(f"pricing moment {name} c_slack={mp.nstr(s, 3)}")
for name, (M, cap, h, n, scaled, au_exp, k) in slices.items():
    d, M1, M2, au, g, R0 = arch_upper(M, cap, h, n)
    frs = [mp.mpf(sum(g[i] * g[i + j] for i in range(M - j))) / R0
           if j < M else mp.mpf(0) for j in range(M + 2)]
    hh = mp.mpf(h.numerator) / h.denominator
    def fstep(x, hh=hh, frs=frs, M=M):
        t = x / hh; kk = int(mp.floor(t)); th = t - kk
        return (1 - th) * frs[kk] + th * frs[kk + 1] if kk <= M else mp.mpf(0)
    H = lambda x: n / mp.sinh(x) + 1 / (1 + mp.cosh(x))
    tot = sum(mp.quad(lambda x: (1 - fstep(x)) * H(x), [j * hh, (j + 1) * hh])
              for j in range(M + 1))
    tot += mp.quad(H, [(M + 1) * hh, mp.inf])
    print(f"pricing {name} true_arch={float(tot):.9f} "
          f"archUpper-true={float(au) - float(tot):.9f} "
          f"ratio_au/true={float(au)/float(tot):.4f}")

# ---- joint budget mutation samples (exact) ----
# epsM+epsA<m closes; =m or >m does not (counterexample exists)
for epsM, epsA, m in [(F(1, 10), F(1, 20), F(163114, 1048576)),
                      (F(0), F(0), F(163114, 1048576))]:
    assert epsM + epsA < m
assert not (F(163114, 1048576) + 0 < F(163114, 1048576))  # boundary fails
print("joint_budget samples ok boundary_eps_eq_m_fails=1")

# ---- Lean artefact structure ----
lean = open("drafts/lane128_5_delta.lean").read()
for tok in ["sorry", "admit", "native_decide"]:
    assert not re.search(rf"\b{tok}\b", lean), tok
for s in ["577 / 1000", "6296523 / 44101250", "350017 / 4441875",
          "1508887 / 17767500", "163114 / 1048576",
          "1051592 / 1048576", "726401 / 1048576",
          "theorem gamma_ge", "theorem arch_le_of_moment_errors",
          "theorem false_of_joint_budget"]:
    assert s in lean, s
assert "import Mathlib.Analysis.Real.Pi.Bounds" not in lean
nax = lean.count("#print axioms")
sha = hashlib.sha256(lean.encode()).hexdigest()
print(f"lean lines={len(lean.splitlines())} axioms_prints={nax} sha256={sha[:16]}")
print("RESULT lane128_5_delta gamma_ge=577/1000_standalone "
      "arch_factor_suffices=t11:2,C13:13,t14:9 "
      "moment_factor2_absorbed=1 joint_m1_arch_budget=1 "
      "arch_discharged=0 m1_discharged=0 journal_decided=0 "
      "lean_checked=pending_dispatch delta_paid=t9_only closes=0")
print("EXIT:0")
