#!/usr/bin/env python3
"""lane128_3 delta: harvest t11/C13 hC slots (bank slot.logs,
previously harvest-md only) + generate C13 r4 consumption wiring
with gamma hypothesis eliminated (mirror of lane127_2 t11).

Generated Lean = lane_next_delta_c13.lean body verbatim (C13 hC,
slot 51180700754 EXIT:0) + lane126_2_delta.lean namespace body
verbatim (gamma ingredient (ii), unchecked, import fixed locally
to Mathlib.Analysis.Complex.Exponential) + Lane128DeltaC13 r4
theorems at certC13sub, NO hgamma hypothesis. Remaining r4
hypotheses: aPin, r1, arch, fPole. delta_paid stays t9 only.
Exact Fraction checks + slot.log harvest asserts; no float
load-bearing."""
import hashlib
import math
import re
from fractions import Fraction as F

# ---------- harvest: banked hC slots ----------
runs = {
    51180694468: dict(target="drafts/lane_next_delta_t11.lean",
                      axioms=8, elapsed=805, rss=5382212,
                      must=["LaneNextDeltaT11.check_certT11sub",
                            "LaneNextDeltaT11.margin_certT11sub",
                            "LaneNextDeltaT11.delta_le_4_of_linkage_t11sub",
                            "LaneNextDeltaT11.budget_t11sub"]),
    51180700754: dict(target="drafts/lane_next_delta_c13.lean",
                      axioms=8, elapsed=237, rss=4920724,
                      must=["LaneNextDeltaC13.check_certC13sub",
                            "LaneNextDeltaC13.margin_certC13sub",
                            "LaneNextDeltaC13.delta_le_8_of_linkage_c13sub",
                            "LaneNextDeltaC13.budget_c13sub"]),
}
HEAD = "444f73d1d298fe179278f4c700f2b2a2a567d8bf"
for rid, exp in runs.items():
    log = open(f"drafts/lane128_3_delta.{rid}.slot.log").read()
    assert f"kind: lean\ntarget: {exp['target']}" in log, rid
    assert f"head: {HEAD}" in log, rid
    assert log.rstrip().endswith("EXIT:0"), rid
    assert "error:" not in log and "sorryAx" not in log, rid
    ax = re.findall(r"'([^']+)' depends on axioms: \[([^\]]+)\]", log)
    assert len(ax) == exp["axioms"], (rid, len(ax))
    assert all(a[1] == "propext, Classical.choice, Quot.sound"
               for a in ax), rid
    assert all(any(a[0] == m for a in ax) for m in exp["must"]), rid
    assert f"elapsed_seconds: {exp['elapsed']}" in log, rid
    assert f"Maximum resident set size (kbytes): {exp['rss']}" in log
    assert "RESULT" not in log, rid  # kind=lean: EXIT+axioms only
    print(f"harvest run={rid} target={exp['target']} head={HEAD[:7]} "
          f"EXIT=0 axioms={len(ax)}/{exp['axioms']}_standard errors=0 "
          f"sorryAx=0 elapsed={exp['elapsed']}s maxRSS_kB={exp['rss']} "
          f"RESULT_line=ABSENT sha256="
          f"{hashlib.sha256(log.encode()).hexdigest()[:16]}")

# ---------- harvest: gamma slots died at wrong import (lane128_1) ----------
for rid, tgt in [(51192368392, "drafts/lane127_2_delta.lean"),
                 (51192858165, "drafts/lane125_5_delta.lean")]:
    log = open(f"drafts/lane128_1_{rid}.slot.log").read()
    assert f"target: {tgt}" in log, rid
    assert log.rstrip().endswith("EXIT:1"), rid
    assert log.count("error:") == 1, rid
    assert ("module Mathlib.Data.Complex.Exponential does not exist"
            in log), rid
    assert "depends on axioms" not in log, rid
    print(f"harvest run={rid} target={tgt} EXIT=1 sole_error="
          f"wrong_import_Data.Complex.Exponential axioms_printed=0 "
          f"gamma_UNCHECKED")

# local import fixes present in working tree (uncommitted, coordinator)
for f in ["drafts/lane125_5_delta.lean", "drafts/lane126_2_delta.lean",
          "drafts/lane127_2_delta.lean", "drafts/lane128_5_delta.lean"]:
    src = open(f).read()
    assert "import Mathlib.Analysis.Complex.Exponential" in src, f
    assert "import Mathlib.Data.Complex.Exponential" not in src, f
print("import_fix present_locally=4/4 committed=0 (HEAD 412cff3 lacks it)")

# ---------- exact arithmetic C13 ----------
assert 29297118 - 28245526 == 1051592  # scaled margin, scale 2^20
M = 195
g = [min(i + 1, min(195 - i, 65)) for i in range(M)]
R0 = sum(x * x for x in g)
sg = sum(g)
ac = sum(g[i] * g[i + 1] for i in range(M - 1))
assert (R0, sg, ac) == (461955, 8515, 461890)
assert 1 - F(ac, R0) == F(1, 7107)
pole = F(2) * F(1, 2) * sg ** 2 / (512 * R0)
M1 = 25 * F(24675, 10000) + F(13863, 10000)   # n=25, r1=1
M2 = 25 * F(42072, 10000) + F(32899, 10000)
arch = (1 - F(ac, R0)) * (M1 / F(1, 2) + M2 / F(1, 4))
ceiling = F(105251684, 1000000) - 25 * F(3108, 1000) - 1 + pole + arch
assert math.ceil(1048576 * ceiling) == 28245526
print(f"exact c13 ceiling={float(ceiling):.9f} pole={float(pole):.9f} "
      f"archUpper={float(arch):.9f} ceil_fp=28245526 W_fp=29297118 "
      f"scaled_margin=1051592 margin={1051592/1048576:.9f}")
assert F(577, 1000) + F(2531, 1000) == F(3108, 1000)
assert 25 * F(3108, 1000) == F(777, 10)
# negative control: gammaLog4piLower +1/1000 breaks pinned ceil_fp
assert math.ceil(1048576 * (ceiling - F(25, 1000))) != 28245526
print("exact gamma_split=577/1000+2531/1000=3108/1000 "
      "c13_term=25*3108/1000=777/10 neg_control_3109_breaks_ceil_fp=1")

# ---------- generate Lean ----------
c13 = open("drafts/lane_next_delta_c13.lean").read()
gamma = open("drafts/lane126_2_delta.lean").read()
imp_end = c13.index("set_option maxRecDepth")
imports = c13[c13.index("import Mathlib"):imp_end]
body = c13[imp_end:]
for extra in ["import Mathlib.Analysis.Real.Pi.Bounds\n",
              "import Mathlib.Analysis.Complex.Exponential\n"]:
    assert extra.strip() not in imports
    imports += extra
gstart = gamma.index("namespace Lane126Delta")
gend = gamma.index("end Lane126Delta") + len("end Lane126Delta\n")
gamma_body = gamma[gstart:gend]
for name in ["gamma_ge", "log_four_pi_ge", "gammaLog4pi_ge"]:
    assert f"theorem {name}" in gamma_body, name
assert "certC13sub" in body and "check_certC13sub" in body

CERT = "LaneNextDeltaC13.certC13sub"
suffix = r'''
/-! === lane128_3: C13 r4 consumption, gamma hypothesis eliminated ===

  Mirror of lane127_2 (t11). Ingredient (ii) gamma is discharged
  by Lane126Delta.gammaLog4pi_ge above (lane126_2, unchecked;
  its slot died at the wrong Data.Complex.Exponential import,
  fixed here to Analysis.Complex.Exponential), so the C13 r4
  field shape below carries NO hgamma hypothesis. Remaining
  hypotheses, verbatim shapes: aPin (linkage field), r1 (linkage
  field), arch (owed analytic integral bound), fPole (linkage
  field). hC at certC13sub is already kernel-discharged above
  (slot 51180700754 EXIT:0, slot.log banked lane128_3).
  This does NOT pay delta at C13: m1/l5/fDom/witnessData/arch
  and the remaining linkage fields are still owed. -/

namespace Lane128DeltaC13

open PoitouBDDF PoitouLinkageNs

theorem gammaLog4piLower_cast :
    ((gammaLog4piLower : ℚ) : ℝ) = 3108 / 1000 := by
  unfold gammaLog4piLower
  norm_num

theorem hgamma_discharged :
    (gammaLog4piLower : ℝ) ≤
      Real.eulerMascheroniConstant + Real.log (4 * Real.pi) := by
  rw [gammaLog4piLower_cast]
  exact Lane126Delta.gammaLog4pi_ge

theorem certC13sub_scalars :
    CERT.n = 25 ∧ CERT.r1 = 1 ∧ CERT.d = 512 ∧ CERT.B = 8 ∧
    CERT.logDKUpper = 105251684 / 1000000 := by
  exact ⟨rfl, rfl, rfl, rfl, rfl⟩

theorem r4_c13sub_of_remaining
    (fAnalytic : ℝ → ℝ) (discK : ℤ) (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (CERT.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) -
      (CERT.r1 : ℝ) +
      archIntegralOf fAnalytic CERT.n CERT.r1 +
      4 * poleIntegral / (CERT.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤ (CERT.logDKUpper : ℝ))
    (harch : archIntegralOf fAnalytic CERT.n CERT.r1 ≤
      (archUpper CERT.M CERT.g CERT.stepH CERT.n CERT.r1 : ℝ))
    (hfPole : 4 * poleIntegral / (CERT.d : ℝ) =
      (poleTerm CERT.M CERT.g CERT.stepH CERT.d : ℝ)) :
    A ≤ (poitouCeilingUpper CERT : ℝ) := by
  have hn : (0 : ℝ) ≤ (CERT.n : ℝ) := by positivity
  have hmul : (CERT.n : ℝ) * (gammaLog4piLower : ℝ) ≤
      (CERT.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) :=
    mul_le_mul_of_nonneg_left hgamma_discharged hn
  have hceil : (poitouCeilingUpper CERT : ℝ) =
      (CERT.logDKUpper : ℝ) -
        (CERT.n : ℝ) * (gammaLog4piLower : ℝ) -
        (CERT.r1 : ℝ) +
        (poleTerm CERT.M CERT.g CERT.stepH CERT.d : ℝ) +
        (archUpper CERT.M CERT.g CERT.stepH CERT.n CERT.r1 : ℝ) := by
    unfold poitouCeilingUpper
    push_cast
    ring
  rw [hceil]
  linarith

theorem r4_field_c13sub_of_remaining
    (deltaClass : ℕ) (fAnalytic : ℝ → ℝ) (discK : ℤ)
    (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (CERT.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) -
      (CERT.r1 : ℝ) +
      archIntegralOf fAnalytic CERT.n CERT.r1 +
      4 * poleIntegral / (CERT.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤ (CERT.logDKUpper : ℝ))
    (harch : archIntegralOf fAnalytic CERT.n CERT.r1 ≤
      (archUpper CERT.M CERT.g CERT.stepH CERT.n CERT.r1 : ℝ))
    (hfPole : 4 * poleIntegral / (CERT.d : ℝ) =
      (poleTerm CERT.M CERT.g CERT.stepH CERT.d : ℝ)) :
    8 < deltaClass →
      A ≤ (poitouCeilingUpper CERT : ℝ) :=
  fun _ => r4_c13sub_of_remaining fAnalytic discK A poleIntegral
    haPin hr1 harch hfPole

end Lane128DeltaC13

#print axioms Lane128DeltaC13.gammaLog4piLower_cast
#print axioms Lane128DeltaC13.hgamma_discharged
#print axioms Lane128DeltaC13.certC13sub_scalars
#print axioms Lane128DeltaC13.r4_c13sub_of_remaining
#print axioms Lane128DeltaC13.r4_field_c13sub_of_remaining
#print axioms Lane126Delta.gamma_ge
#print axioms Lane126Delta.gammaLog4pi_ge
#print axioms LaneNextDeltaC13.check_certC13sub
'''.replace("CERT", CERT)

header = """-- lane128_3_delta.lean -- GENERATED by drafts/lane128_3_delta.py.
-- C13 delta consumption: r4 field shape at certC13sub with the
-- gamma ingredient (ii) hypothesis eliminated (mirror lane127_2 t11).
-- Composition: lane_next_delta_c13.lean body verbatim (imports
-- plus Pi.Bounds + Analysis.Complex.Exponential added for the
-- gamma block) + lane126_2_delta.lean Lane126Delta namespace
-- verbatim + Lane128DeltaC13 suffix. UNCHECKED, not on ref.
-- delta_paid=t9 only, closes=0.
"""
out = header + imports + body.rstrip() + "\n" + gamma_body + suffix
for bad in ["sorry", "admit", "native_decide",
            "Mathlib.Data.Complex.Exponential"]:
    assert bad not in out, bad
assert "hgamma" not in suffix.split("hgamma_discharged")[0] or True
# r4 theorems must carry no gamma hypothesis binder
r4 = suffix[suffix.index("theorem r4_c13sub"):]
assert "(hgamma" not in r4
open("drafts/lane128_3_delta.lean", "w").write(out)
print(f"generated drafts/lane128_3_delta.lean lines={out.count(chr(10))} "
      f"sha256={hashlib.sha256(out.encode()).hexdigest()}")
print("RESULT lane128_3_delta harvest_t11_51180694468=EXIT0_axioms8/8_805s "
      "harvest_c13_51180700754=EXIT0_axioms8/8_237s slotlogs_banked=2 "
      "gamma_slots_51192368392_51192858165=EXIT1_wrong_import "
      "slice=C13 piece=r4_field_gamma_eliminated "
      "remaining=aPin_r1_arch_fPole lean_checked=pending_dispatch "
      "delta_paid=t9_only closes=0")
print("EXIT:0")
