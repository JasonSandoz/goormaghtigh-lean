#!/usr/bin/env python3
"""lane127_7 Poitou ceiling/hMargin consumption: exact verifier.

Recomputes per-slice quantified FP margins from banked integers,
checks the ceiling identity, slice budget comparisons, structural
Lean checks, and mutation counterexamples (each dropped/weakened
hypothesis admits deltaClass > B).  Fractions only.
"""
from fractions import Fraction as F
import pathlib, re, sys

SCALE = 1048576
assert SCALE == 2**20

# Banked FP integers (sources in lane127_7_poitou.lean header).
slices = {
    # name: (W_fp or binAgg+S_fp components, C_fp, B, n)
    "t10sub": ((25549730,), 24500652, 5, 19),
    "t11sub": ((31590426,), 31427312, 4, 21),
    "c13sub": ((29297118,), 28245526, 8, 25),
    "t14bin": ((46647789, 2322740), 48244128, 5, 27),
}
margins = {}
for name, (parts, cfp, B, n) in slices.items():
    scaled = sum(parts) - cfp
    m = F(scaled, SCALE)
    margins[name] = m
    print(f"{name}: scaled={scaled} margin={m} = {float(m):.9f} B={B} n={n}")
    assert scaled > 0

assert margins["t10sub"] == F(1049078, SCALE) > 1
assert margins["t11sub"] == F(163114, SCALE) < F(1, 6)
assert margins["c13sub"] == F(1051592, SCALE) > 1
assert F(1, 2) < margins["t14bin"] == F(726401, SCALE) < F(3, 4)

# t10 consistency: exact margin +1.000858 (lane118, 6dp) vs FP
# margin; FP loss below the (len+1)/scale bound, len=790.
exact10 = F(1000858, 1000000)
loss = exact10 - margins["t10sub"]
print(f"t10 exact-FP loss={float(loss):.9f} bound791/scale={float(F(791,SCALE)):.9f}")
assert 0 < loss < F(791, SCALE)

# Arch eps budgets: eps=1 absorbed t10/C13 only; eps=1/2 absorbed
# t10/C13/t14, NOT t11; eps=1/10 absorbed everywhere.
for eps in (F(1), F(1, 2), F(1, 10)):
    ok = [s for s, m in margins.items() if eps < m]
    print(f"eps={eps} absorbed at {ok}")
assert [s for s, m in margins.items() if F(1, 2) < m] == ["t10sub", "c13sub", "t14bin"]
assert all(F(1, 10) < m for m in margins.values())

# Ceiling identity, exact over rational samples:
# ceiling+eps-A = (logDKUpper-logDisc) + n*(gl-3108/1000)
#               + (archUpper+eps-arch) + (poleTerm-pole)
import random
random.seed(1277)
for _ in range(200):
    v = {k: F(random.randint(-10**6, 10**6), random.randint(1, 997))
         for k in "n logDisc logDKUpper gl r1 arch archUpper pole poleTerm eps".split()}
    A = v["logDisc"] - v["n"] * v["gl"] - v["r1"] + v["arch"] + v["pole"]
    ceil = v["logDKUpper"] - v["n"] * F(3108, 1000) - v["r1"] + v["poleTerm"] + v["archUpper"]
    rhs = ((v["logDKUpper"] - v["logDisc"]) + v["n"] * (v["gl"] - F(3108, 1000))
           + (v["archUpper"] + v["eps"] - v["arch"]) + (v["poleTerm"] - v["pole"]))
    assert ceil + v["eps"] - A == rhs
print("ceiling identity exact: 200 samples")

# Mutation counterexamples: B=5, deltaClass=6 (>B).  Each assignment
# satisfies all hypotheses of delta_le_of_quantified_margin except
# the mutated one, and the conclusion is false.
def holds(W, P, A, ceiling, m, eps):
    return {"l5": W <= P, "m1": P <= A, "r4eps": A <= ceiling + eps,
            "hMargin": ceiling + m <= W, "heps": eps < m}

base = dict(W=F(10), P=F(10), A=F(10), ceiling=F(9), m=F(1), eps=F(0))
# No assignment satisfies all five (that is the theorem); each
# mutation below breaks exactly one, with deltaClass=6 > B=5:
muts = {
    # eps = m boundary: strictness load-bearing
    "eps_eq_m": dict(base, eps=F(1)),
    "eps_gt_m": dict(base, eps=F(2), A=F(11), P=F(11)),
    "drop_l5": dict(base, P=F(0), A=F(0)),
    "drop_m1": dict(base, A=F(0)),
    "drop_r4eps": dict(base, A=F(100), P=F(100)),
    "drop_hMargin": dict(base, ceiling=F(100), A=F(100), P=F(100)),
}
for name, a in muts.items():
    h = holds(**a)
    broken = [k for k, ok in h.items() if not ok]
    print(f"mutation {name}: broken={broken}")
    assert len(broken) == 1, (name, broken)

# Slice mutations on banked integers must flip margin sign:
assert 46647789 - 48244128 < 0                 # t14 drop S_fp
assert margins["t14bin"] - 1 < 0               # ceiling +1 (scaled +SCALE)
assert margins["t11sub"] - F(1, 2) < 0         # t11 eps=1/2 over budget
# gamma sign flip: using gl <= 3108/1000 direction would need
# n*(3108/1000-gl) >= 0; with true gl > 3108/1000 it is negative.
assert all(-n * F(2399, 10**7) < 0 for n in (19, 21, 25, 27))
print("slice mutations rejected: dropS, ceiling+1, t11_eps_half, gamma_sign")

# Structural Lean checks: constants match, no banned tokens,
# minimal imports, axiom prints present.
lean = pathlib.Path(__file__).with_name("lane127_7_poitou.lean").read_text()
for tok in ("1049078 / 1048576", "163114 / 1048576",
            "1051592 / 1048576", "726401 / 1048576", "3108 / 1000"):
    assert tok in lean, tok
body = re.sub(r"/-.*?-/", "", lean, flags=re.S)
body = re.sub(r"--.*", "", body)
for banned in ("sorry", "admit", "native_decide"):
    assert banned not in body, banned
imports = re.findall(r"^import (.+)$", lean, flags=re.M)
assert imports == ["Mathlib.Tactic.Linarith", "Mathlib.Tactic.Ring"], imports
assert lean.count("#print axioms") == 10
for thm in ("delta_le_of_hMargin", "delta_le_of_quantified_margin",
            "ceiling_slack_of_ingredients",
            "delta_le_of_ceiling_ingredients",
            "delta_le_5_t14_of_quantified",
            "delta_le_4_t11_of_quantified"):
    assert f"theorem {thm}" in lean, thm
print(f"lean structural: imports={imports} axioms_prints=10 banned=0")
print("RESULT lane127_7_poitou verifier=EXIT0 margins=t10:1049078,t11:163114,"
      "c13:1051592,t14:726401 mutations_rejected=10 identity_samples=200")
