#!/usr/bin/env python3
"""solve121: fix lane121_poitou slot 51165860718 EXIT:1 (4 error classes).
Transforms, each asserted:
1. mul_lt_mul_left (MulRightStrictMono Q synth fail :702) ->
   by_contra+mul_nonneg (lane122 c13 recipe, no new import).
2. file-level set_option maxRecDepth 100000 after imports
   (length/all examples :2037-38 had none).
3. drop profiler/maxRecDepth `in` chains (parse break :2056 doc
   comment + chain; decide stuck elaborator whnf).
4. decide -> decide +kernel for length/all/probes/check_cert
   (kernel defeq, no ofReduceBool; repo precedent C19QRSieveBench).
5. #eval FP values before check theorem (compiled-code witness
   even if kernel decide is bottleneck).
delta_paid=0 regardless: linkage/gamma/arch/m1 owed.
"""
import hashlib
from pathlib import Path
D = Path(__file__).resolve().parent
src = (D / "lane121_poitou.lean").read_text()
orig_sha = hashlib.sha256(src.encode()).hexdigest()
s = src

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, (old[:80], s.count(old))
    s = s.replace(old, new)

# 1 mul fix
rep("  exact (mul_lt_mul_left hscale).mp hmul\n",
    """  by_contra hnot
  push_neg at hnot
  have hprod : (0 : ℚ) ≤
      (poitouCeilingUpper cert - certWeightLower cert) *
        (marginScale : ℚ) :=
    mul_nonneg (sub_nonneg.mpr hnot) (le_of_lt hscale)
  nlinarith [hmul, hprod]
""")
# 2 file-level maxRecDepth after last import
rep("import Mathlib.RingTheory.Ideal.Basic\n",
    "import Mathlib.RingTheory.Ideal.Basic\n\nset_option maxRecDepth 100000\n")
# 3+4 probes/check/examples
rep("example : certT10sub.witnesses.length = 790 := by decide",
    "example : certT10sub.witnesses.length = 790 := by decide +kernel")
rep("example : certT10sub.witnesses.all checkWitnessValid = true := by decide",
    "example : certT10sub.witnesses.all checkWitnessValid = true := by\n  decide +kernel")
for k in (100, 200, 400):
    rep(f"""set_option profiler true in
set_option maxRecDepth 100000 in
example : checkBDDFMargin (certT10subTake {k}) = false := by decide""",
        f"example : checkBDDFMargin (certT10subTake {k}) = false := by\n  decide +kernel")
rep("""set_option profiler true in
set_option maxRecDepth 100000 in
theorem check_certT10sub : checkBDDFMargin certT10sub = true := by
  decide""",
    """#eval checkBDDFMargin certT10sub
#eval certWeightLowerFP certT10sub
#eval poitouCeilingUpperFP certT10sub
#eval certT10sub.witnesses.length
#eval certT10sub.witnesses.foldl (fun acc w => acc + w.mult) 0

theorem check_certT10sub : checkBDDFMargin certT10sub = true := by
  decide +kernel""")
# header note
rep("-- lane114_poitou.lean -- self-contained check copy of",
    "-- solve121_delta.lean -- lane121_poitou + slot-51165860718 fixes\n"
    "-- (mul_nonneg, file-level maxRecDepth, decide +kernel, no profiler\n"
    "-- chains). delta_paid=0 until linkage/gamma/arch/m1 land.\n"
    "-- lane114_poitou.lean -- self-contained check copy of")
assert "sorry" not in s and "admit" not in s and "native_decide" not in s
assert "mul_lt_mul_left" not in s and "set_option profiler" not in s
assert s.count("by decide +kernel") + s.count("by\n  decide +kernel") == 6
(D / "solve121_delta.lean").write_text(s)
print(f"src_sha256={orig_sha}")
print(f"out_lines={s.count(chr(10))} sha256={hashlib.sha256(s.encode()).hexdigest()}")
print("RESULT solve121_delta_gen transforms=5 decide_kernel=6 sorry=0 delta_paid=0 closes=0")
print("EXIT:0")
