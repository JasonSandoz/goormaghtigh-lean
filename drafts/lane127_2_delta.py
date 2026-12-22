#!/usr/bin/env python3
"""lane127_2 delta: harvest GHA 51184199200/51184330442 slot.logs and
generate checked-ready t11 r4 consumption wiring.

Generated Lean = lane124_5_delta_t11.lean body verbatim (t11 hC,
slot 51184199200 EXIT:0; trailing #eval block stripped only)
+ lane126_2_delta.lean namespace body verbatim (gamma ingredient
(ii), unchecked/not on ref) + Lane127Delta r4 theorems at
certT11sub with the hgamma hypothesis ELIMINATED (discharged by
Lane126Delta.gammaLog4pi_ge). Remaining r4 hypotheses: aPin, r1,
arch, fPole. delta_paid stays t9 only; closes=0.
Exact Fraction checks + slot.log harvest asserts below; no float
load-bearing (floats printed only)."""
import hashlib
import math
import re
from fractions import Fraction as F

# ---------- harvest ----------
runs = {
    51184199200: dict(target="drafts/lane124_5_delta_t11.lean",
                      head="48e55d914d64ac4eebfbdd0b115b6b8c57e7b96c",
                      axioms=6, elapsed=566, rss=5331128,
                      must=["Lane124DeltaT11.check_certT11sub",
                            "Lane124DeltaT11.margin_certT11sub",
                            "Lane124DeltaT11.delta_le_4_of_linkage_t11sub",
                            "Lane124DeltaT11.budget_t11sub"]),
    51184330442: dict(target="drafts/lane123_9_deltaconsume.lean",
                      head="41c876759e74f96c2683081c1801f7514485d488",
                      axioms=13, elapsed=87, rss=4484072,
                      must=["Lane123DeltaT14.delta_le_5_of_linkage_t14",
                            "Lane123DeltaT14.budget_t14",
                            "Lane120Poitou.r4_of_ingredients"]),
}
for rid, exp in runs.items():
    log = open(f"drafts/lane127_2_delta.{rid}.slot.log").read()
    assert f"kind: lean\ntarget: {exp['target']}" in log, rid
    assert f"head: {exp['head']}" in log, rid
    assert log.rstrip().endswith("EXIT:0"), rid
    assert "error:" not in log and "sorryAx" not in log, rid
    ax = re.findall(r"'([^']+)' depends on axioms: \[([^\]]+)\]", log)
    assert len(ax) == exp["axioms"], (rid, len(ax))
    assert all(a[1] == "propext, Classical.choice, Quot.sound"
               for a in ax), rid
    assert all(any(a[0] == m for a in ax) for m in exp["must"]), rid
    assert f"elapsed_seconds: {exp['elapsed']}" in log, rid
    assert f"Maximum resident set size (kbytes): {exp['rss']}" in log
    # RESULT line is ABSENT in both slot.logs (only EXIT:0 + #eval
    # outputs); harvest must not claim RESULT. Negative control:
    assert "RESULT" not in log, rid
    print(f"harvest run={rid} target={exp['target']} "
          f"head={exp['head'][:7]} EXIT=0 axioms={len(ax)}/"
          f"{exp['axioms']}_standard errors=0 sorryAx=0 "
          f"elapsed={exp['elapsed']}s maxRSS_kB={exp['rss']} "
          f"RESULT_line=ABSENT")
# t11 #eval outputs in slot.log pin FP values
log11 = open("drafts/lane127_2_delta.51184199200.slot.log").read()
for v in ["\ntrue\n", "\n31590426\n", "\n31427312\n", "\n2700\n",
          "\n4229\n"]:
    assert v in log11, v
print("harvest t11 evals check=true W_fp=31590426 C_fp=31427312 "
      "len=2700 mult_sum=4229")

# ---------- exact arithmetic ----------
assert 31590426 - 31427312 == 163114  # scaled margin, scale 2^20
M = 251
g = [min(i + 1, min(251 - i, 105)) for i in range(M)]
R0 = sum(x * x for x in g)
sg = sum(g)
assert (R0, sg) == (1234835, 15435)
autocorr1 = sum(g[i] * g[i + 1] for i in range(M - 1))
fr1 = F(autocorr1, R0)
pole = F(2) * F(1, 4) * sg ** 2 / (32 * R0)
M1 = 21 * F(24675, 10000) + F(13863, 10000)   # n=21, r1=1
M2 = 21 * F(42072, 10000) + F(32899, 10000)
arch = (1 - fr1) * (M1 / F(1, 4) + M2 / F(1, 16))
ceiling = F(93082083, 1000000) - 21 * F(3108, 1000) - 1 + pole + arch
assert math.ceil(1048576 * ceiling) == 31427312
print(f"exact t11 ceiling={float(ceiling):.9f} pole={float(pole):.9f} "
      f"archUpper={float(arch):.9f} ceil_fp=31427312 "
      f"scaled_margin=163114 margin={163114/1048576:.9f}")
# gamma split exact; t11 multiplied term
assert F(577, 1000) + F(2531, 1000) == F(3108, 1000)
assert 21 * F(3108, 1000) == F(16317, 250)
# negative control: raising gammaLog4piLower by 1/1000 would move
# ceiling by 21/1000 and break the pinned ceil_fp
assert math.ceil(1048576 * (ceiling - F(21, 1000))) != 31427312
print("exact gamma_split=577/1000+2531/1000=3108/1000 "
      "t11_term=21*3108/1000=16317/250 neg_control_3109_breaks_ceil_fp=1")

# ---------- generate Lean ----------
t11 = open("drafts/lane124_5_delta_t11.lean").read()
gamma = open("drafts/lane126_2_delta.lean").read()
# t11: imports + body; strip trailing #eval block only
eval_marker = "\n/- Expected #eval values"
assert eval_marker in t11
t11_body = t11[:t11.index(eval_marker)] + "\n"
imp_end = t11_body.index("set_option maxRecDepth")
imports = t11_body[t11_body.index("import Mathlib"):imp_end]
body = t11_body[imp_end:]
for extra in ["import Mathlib.Analysis.Real.Pi.Bounds\n",
              "import Mathlib.Analysis.Complex.Exponential\n"]:
    assert extra.strip() not in imports
    imports += extra
# gamma: namespace body verbatim, imports/#print stripped
gstart = gamma.index("namespace Lane126Delta")
gend = gamma.index("end Lane126Delta") + len("end Lane126Delta\n")
gamma_body = gamma[gstart:gend]
for name in ["gamma_ge", "log_four_pi_ge", "gammaLog4pi_ge",
             "t11_gamma_term_ge"]:
    assert f"theorem {name}" in gamma_body, name

suffix = r'''
/-! === lane127_2: t11 r4 consumption, gamma hypothesis eliminated ===

  lane120 `r4_of_ingredients` (checked in slot 51184330442 as
  part of lane123_9, EXIT:0) decomposes linkage field r4 into
  r1 + gamma + arch + fPole. Here ingredient (ii) gamma is
  discharged by Lane126Delta.gammaLog4pi_ge above (lane126_2,
  unchecked/not on ref), so the t11 r4 field shape below carries
  NO hgamma hypothesis. Remaining hypotheses, verbatim shapes:
  aPin (linkage field), r1 (linkage field), arch (owed analytic
  integral bound), fPole (linkage field). hC at certT11sub is
  already kernel-discharged above (slot 51184199200 EXIT:0).
  This does NOT pay delta at t11: m1/l5/fDom/witnessData/arch
  and the remaining linkage fields are still owed. -/

namespace Lane127Delta

open PoitouBDDF PoitouLinkageNs

/-- gammaLog4piLower cast pin: the rational constant in
    poitouCeilingUpper is exactly 3108/1000 over R. -/
theorem gammaLog4piLower_cast :
    ((gammaLog4piLower : ℚ) : ℝ) = 3108 / 1000 := by
  unfold gammaLog4piLower
  norm_num

/-- r4 ingredient (ii) in the exact hgamma shape lane120
    consumes, discharged unconditionally. -/
theorem hgamma_discharged :
    (gammaLog4piLower : ℝ) ≤
      Real.eulerMascheroniConstant + Real.log (4 * Real.pi) := by
  rw [gammaLog4piLower_cast]
  exact Lane126Delta.gammaLog4pi_ge

/-- t11 cert scalar pins (n, r1, d, B), for aPin/r1/arch/fPole
    matching at certT11sub. -/
theorem certT11sub_scalars :
    Lane124DeltaT11.certT11sub.n = 21 ∧
    Lane124DeltaT11.certT11sub.r1 = 1 ∧
    Lane124DeltaT11.certT11sub.d = 32 ∧
    Lane124DeltaT11.certT11sub.B = 4 ∧
    Lane124DeltaT11.certT11sub.logDKUpper = 93082083 / 1000000 := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- r4 at certT11sub from the three remaining ingredients
    (r1, arch, fPole) plus aPin; gamma discharged above.
    Proof is lane120 r4_of_ingredients specialised, with
    hgamma := hgamma_discharged. -/
theorem r4_t11sub_of_remaining
    (fAnalytic : ℝ → ℝ) (discK : ℤ) (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (Lane124DeltaT11.certT11sub.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) -
      (Lane124DeltaT11.certT11sub.r1 : ℝ) +
      archIntegralOf fAnalytic Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 +
      4 * poleIntegral / (Lane124DeltaT11.certT11sub.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤
      (Lane124DeltaT11.certT11sub.logDKUpper : ℝ))
    (harch : archIntegralOf fAnalytic
        Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 ≤
      (archUpper Lane124DeltaT11.certT11sub.M
        Lane124DeltaT11.certT11sub.g
        Lane124DeltaT11.certT11sub.stepH
        Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 : ℝ))
    (hfPole : 4 * poleIntegral /
        (Lane124DeltaT11.certT11sub.d : ℝ) =
      (poleTerm Lane124DeltaT11.certT11sub.M
        Lane124DeltaT11.certT11sub.g
        Lane124DeltaT11.certT11sub.stepH
        Lane124DeltaT11.certT11sub.d : ℝ)) :
    A ≤ (poitouCeilingUpper Lane124DeltaT11.certT11sub : ℝ) := by
  have hn : (0 : ℝ) ≤ (Lane124DeltaT11.certT11sub.n : ℝ) := by
    positivity
  have hmul : (Lane124DeltaT11.certT11sub.n : ℝ) *
        (gammaLog4piLower : ℝ) ≤
      (Lane124DeltaT11.certT11sub.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) :=
    mul_le_mul_of_nonneg_left hgamma_discharged hn
  have hceil : (poitouCeilingUpper Lane124DeltaT11.certT11sub : ℝ) =
      (Lane124DeltaT11.certT11sub.logDKUpper : ℝ) -
        (Lane124DeltaT11.certT11sub.n : ℝ) *
          (gammaLog4piLower : ℝ) -
        (Lane124DeltaT11.certT11sub.r1 : ℝ) +
        (poleTerm Lane124DeltaT11.certT11sub.M
          Lane124DeltaT11.certT11sub.g
          Lane124DeltaT11.certT11sub.stepH
          Lane124DeltaT11.certT11sub.d : ℝ) +
        (archUpper Lane124DeltaT11.certT11sub.M
          Lane124DeltaT11.certT11sub.g
          Lane124DeltaT11.certT11sub.stepH
          Lane124DeltaT11.certT11sub.n
          Lane124DeltaT11.certT11sub.r1 : ℝ) := by
    unfold poitouCeilingUpper
    push_cast
    ring
  rw [hceil]
  linarith

/-- The r4 linkage-field shape at t11 (B = 4), ready to supply
    as the `r4` field of a PoitouLinkage term at certT11sub
    once aPin/r1/arch/fPole land. The 4 < deltaClass hypothesis
    is unused, matching r4's statement. No gamma hypothesis. -/
theorem r4_field_t11sub_of_remaining
    (deltaClass : ℕ) (fAnalytic : ℝ → ℝ) (discK : ℤ)
    (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (Lane124DeltaT11.certT11sub.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) -
      (Lane124DeltaT11.certT11sub.r1 : ℝ) +
      archIntegralOf fAnalytic Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 +
      4 * poleIntegral / (Lane124DeltaT11.certT11sub.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤
      (Lane124DeltaT11.certT11sub.logDKUpper : ℝ))
    (harch : archIntegralOf fAnalytic
        Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 ≤
      (archUpper Lane124DeltaT11.certT11sub.M
        Lane124DeltaT11.certT11sub.g
        Lane124DeltaT11.certT11sub.stepH
        Lane124DeltaT11.certT11sub.n
        Lane124DeltaT11.certT11sub.r1 : ℝ))
    (hfPole : 4 * poleIntegral /
        (Lane124DeltaT11.certT11sub.d : ℝ) =
      (poleTerm Lane124DeltaT11.certT11sub.M
        Lane124DeltaT11.certT11sub.g
        Lane124DeltaT11.certT11sub.stepH
        Lane124DeltaT11.certT11sub.d : ℝ)) :
    4 < deltaClass →
      A ≤ (poitouCeilingUpper Lane124DeltaT11.certT11sub : ℝ) :=
  fun _ => r4_t11sub_of_remaining fAnalytic discK A poleIntegral
    haPin hr1 harch hfPole

end Lane127Delta

#print axioms Lane127Delta.gammaLog4piLower_cast
#print axioms Lane127Delta.hgamma_discharged
#print axioms Lane127Delta.certT11sub_scalars
#print axioms Lane127Delta.r4_t11sub_of_remaining
#print axioms Lane127Delta.r4_field_t11sub_of_remaining
#print axioms Lane126Delta.gamma_ge
#print axioms Lane126Delta.gammaLog4pi_ge
#print axioms Lane124DeltaT11.check_certT11sub
'''

header = """-- lane127_2_delta.lean -- GENERATED by drafts/lane127_2_delta.py.
-- t11 delta consumption: r4 field shape at certT11sub with the
-- gamma ingredient (ii) hypothesis eliminated.
-- Composition: lane124_5_delta_t11.lean body verbatim (imports
-- plus Pi.Bounds + Analysis.Complex.Exponential added for the gamma
-- block; trailing #eval block stripped) + lane126_2_delta.lean
-- Lane126Delta namespace verbatim + Lane127Delta suffix
-- (gammaLog4piLower_cast, hgamma_discharged, certT11sub_scalars,
-- r4_t11sub_of_remaining, r4_field_t11sub_of_remaining).
-- Harvest: slot 51184199200 (lane124_5, head 48e55d9) EXIT:0,
-- 6/6 axioms standard, 566s; slot 51184330442 (lane123_9 t14,
-- head 41c8767) EXIT:0, 13/13 axioms standard, 87s. Neither
-- slot.log carries a RESULT line. This file is UNCHECKED and
-- not on ref; dispatch only after coordinator commit/push.
-- Even on PASS delta_paid stays t9 only, closes=0: arch/m1/l5/
-- fDom/witnessData + remaining linkage fields still owed.
"""
out = header + imports + "\n" + body + "\n" + gamma_body + suffix
for banned in ["sorry", "admit", "native_decide"]:
    assert not re.search(rf"\b{banned}\b", out), banned
# hgamma must not appear as a hypothesis in the suffix theorems
assert "(hgamma" not in suffix
assert out.count("theorem r4_field_t11sub_of_remaining") == 1
open("drafts/lane127_2_delta.lean", "w").write(out)
sha = hashlib.sha256(out.encode()).hexdigest()
print(f"generated drafts/lane127_2_delta.lean lines="
      f"{out.count(chr(10))} sha256={sha} banned_grep=0 "
      f"hgamma_hypothesis=0")
print("RESULT lane127_2_delta harvest_51184199200=EXIT0_axioms6/6_"
      "566s harvest_51184330442=EXIT0_axioms13/13_87s "
      "RESULT_line=ABSENT_both slice=t11 "
      "piece=r4_field_gamma_eliminated remaining=aPin_r1_arch_fPole "
      "lean_checked=pending_dispatch_not_on_ref "
      "delta_paid=t9_only closes=0")
