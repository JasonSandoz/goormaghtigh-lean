#!/usr/bin/env python3
"""lane131_8 delta hSum/hIdent: assemble fused Lean shard from
lane130_6 main+assembly blocks (verbatim extraction, no
transcription), add unconditional C13 glue, exact-recompute
all margins, mutations, structural audit. EXIT 0 iff all pass.
H2 OPEN, closes=0, delta_paid=t9 only. No Lean run here."""
import re, hashlib, sys
from fractions import Fraction as F
from pathlib import Path

ROOT = Path(__file__).resolve().parent
fails = []
def check(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)

# ---------- exact recompute: C13 constants & margins ----------
M = 195
g = [min(i+1, min(M-i, 65)) for i in range(M)]
def autocorr(k): return sum(g[i]*g[i+k] for i in range(M) if i+k < M)
sumg, R0 = sum(g), sum(x*x for x in g)
trap = sum(autocorr(k)+autocorr(k+1) for k in range(M))
check("sum_g=8515", sumg == 8515)
check("R0=461955", R0 == 461955)
check("trapNat=72505225=(sum g)^2", trap == 72505225 == sumg**2)
check("autocorr195=0,autocorr0=R0", autocorr(195) == 0 and autocorr(0) == R0)
trapval = F(1,2) * F(trap, 2*R0)
check("trapValue=1115465/28428", trapval == F(1115465,28428))
pole = F(2,1)*F(1,2)*sumg**2 / (512*R0)
check("poleTerm=1115465/3638784", pole == F(1115465,3638784))
check("4/512*trapValue=poleTerm", F(4,512)*trapval == pole)
margin, archU = F(1051592,1048576), F(350017,4441875)
allow = margin - 12*archU
check("12*archUpper<margin", 12*archU < margin)
check("allowance=11116962729/194068480000", allow == F(11116962729,194068480000))
check("allowance+12archUpper=margin exact", allow + 12*archU == margin)
check("allowance>0.057", allow > F(57,1000))
print(f"margin={margin}={float(margin):.9f} archUpper={float(archU):.9f} "
      f"12archUpper={float(12*archU):.9f} allowance={float(allow):.9f} "
      f"trapValue={float(trapval):.9f} pole={float(pole):.9f}")
# generic trap identity spot-check (other slices' shape)
import random
random.seed(1318)
ok = True
for _ in range(200):
    m = random.randint(1,40); gg=[random.randint(0,9) for _ in range(m)]
    ac=lambda k: sum(gg[i]*gg[i+k] for i in range(m) if i+k<m)
    ok &= sum(ac(k)+ac(k+1) for k in range(m)) == sum(gg)**2
check("generic trap identity 200 random", ok)
# mutations must be rejected
muts = [trap+1 != sumg**2, F(1115465,28429) != trapval,
        allow+F(1,1000)+12*archU > margin, 13*archU > margin,
        F(4,256)*trapval != pole, (sumg+1)**2 != trap,
        R0+1 != 461955, F(1,1)*F(trap,2*R0) != trapval]
check(f"mutations {sum(muts)}/8 rejected", all(muts))

# ---------- assemble fused Lean from lane130 blocks ----------
def blocks(path):
    txt = (ROOT/path).read_text()
    parts = re.split(r"\n(?=/-- |theorem |def |noncomputable def )", txt)
    out = {}
    for p in parts:
        m = re.search(r"(?:theorem|def)\s+(\w+)", p)
        if m:
            p = re.split(r"\nend ", p)[0]
            p = "\n".join(l for l in p.splitlines()
                          if not l.startswith("#print"))
            out[m.group(1)] = p.strip()
    return out
main = blocks("lane130_6_delta.lean")
asm  = blocks("lane130_6_delta_assembly.lean")
order = [  # (source, name)
 ("main","autocorr"),("main","R0"),("main","fRat"),("main","fStep"),
 ("main","poleTerm"),("main","gC13"),
 ("main","autocorr_zero"),("main","fRat_zero"),("main","fRat_nonneg"),
 ("main","fStep_zero_eq_one"),("main","fStep_nonneg"),
 ("asm","autocorr_eq_zero_of_le"),("asm","fStep_eq_zero_of_ge"),
 ("main","fStep_eq_affine_on_closed_piece"),
 ("main","integral_fStep_piece"),("main","sum_integral_fStep_piece"),
 ("asm","intervalIntegrable_fStep_piece"),("asm","integral_fStep_zero_to"),
 ("asm","integral_fStep_Ioi_eq_sum"),("asm","hSum_c13"),
 ("main","hAssembly_c13_of_sum"),("main","fPole_c13_of_hIdent"),
 ("main","hIdent_of_pointwise"),
 ("main","false_of_joint_budget"),("main","c13_m1_allowance"),
 ("main","c13_m1_allowance_exact_arch"),
]
src = {"main":main, "asm":asm}
missing = [n for s,n in order if n not in src[s]]
check(f"all {len(order)} lane130 blocks found (missing={missing})", not missing)

glue = r'''
/-- Generic hAssembly shape, unconditional: the Ioi-0 integral
    of fStep is its trapezoid sum, for every M/g/h>0.  Other
    slices need only their trapNat/R0 decide to numerify. -/
theorem integral_fStep_Ioi_eq_trap (M : ℕ) (g : Fin M → ℕ)
    {h : ℚ} (hh : 0 < h) :
    (∫ x in Set.Ioi (0 : ℝ), fStep M g h x)
      = (h : ℝ) * ∑ k ∈ Finset.range M,
          ((fRat M g k : ℝ) + (fRat M g (k + 1) : ℝ)) / 2 := by
  rw [integral_fStep_Ioi_eq_sum M g hh,
    sum_integral_fStep_piece M g hh]

/-- C13 exact constants (lane129_3, kernel decide). -/
theorem sum_gC13 : (∑ i : Fin 195, gC13 i) = 8515 := by
  decide +kernel

theorem R0_gC13 : R0 195 gC13 = 461955 := by
  decide +kernel

theorem trapNat_c13 :
    (∑ k ∈ Finset.range 195,
      (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
      = 72505225 := by
  decide +kernel

/-- hAssembly at C13, UNCONDITIONAL (hSum + exact constants
    discharged in this file). -/
theorem hAssembly_c13 :
    (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = 1115465 / 28428 :=
  hAssembly_c13_of_sum hSum_c13 R0_gC13 trapNat_c13

/-- fPole at C13 modulo hIdent ONLY: no hSum, no hAssembly,
    no constant hypotheses remain.  hIdent is the pin/F2
    identification (hIdent_of_pointwise), not a theorem of
    the linkage fields; m1 stays journal-gated (Jason). -/
theorem fPole_c13_of_hIdent_only (poleIntegral : ℝ)
    (hIdent : poleIntegral
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) :=
  fPole_c13_of_hIdent poleIntegral hIdent hSum_c13 R0_gC13
    trapNat_c13 sum_gC13

/-- Instantiation bundle: under fAnalytic := fStep C13 and
    poleIntegral := its Ioi-0 integral, the f2 clauses hold
    and hIdent is rfl.  This is the exact sense in which
    hIdent is a pin, not an owed analytic theorem. -/
theorem c13_instantiation_bundle :
    (fStep 195 gC13 (1 / 2) 0 = 1
      ∧ ∀ x : ℝ, 0 ≤ fStep 195 gC13 (1 / 2) x)
    ∧ (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
      = ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x :=
  ⟨⟨fStep_zero_eq_one 195 gC13 (1 / 2)
      (by rw [R0_gC13]; norm_num),
    fun x => fStep_nonneg 195 gC13 (by norm_num) x⟩, rfl⟩
'''
header = """-- lane131_8_delta.lean -- delta hSum/hIdent fused shard.
-- H2 OPEN, closes = 0, delta_paid = t9 only (1/11).
-- Lean UNCHECKED (no local Lean/GHA/commit in lane);
-- coordinator commits this file first, then dispatches.
-- Fuses lane130_6_delta.lean + lane130_6_delta_assembly.lean
-- blocks verbatim (extracted by lane131_8_delta.py) with
-- lane129_3 exact constants, yielding UNCONDITIONAL
-- hAssembly_c13 and fPole_c13_of_hIdent_only (hIdent = pin/
-- F2 identification, see hIdent_of_pointwise and
-- c13_instantiation_bundle; m1 journal-gated, Jason decides
-- waiver-vs-fetch, not decided here).
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open MeasureTheory

namespace Lane131Delta

"""
thms = [n for s,n in order if n not in
        ("autocorr","R0","fRat","fStep","poleTerm","gC13")]
thms += ["integral_fStep_Ioi_eq_trap","sum_gC13","R0_gC13",
         "trapNat_c13","hAssembly_c13","fPole_c13_of_hIdent_only",
         "c13_instantiation_bundle"]
body = "\n\n".join(src[s][n] for s,n in order)
# glue after hIdent_of_pointwise block position: append before budget
# (order already places budget last; glue uses only earlier names
#  except none from budget, so appending glue before budget is
#  cosmetic -- simpler: glue after all extracted blocks)
lean = (header + body + "\n" + glue + "\nend Lane131Delta\n\n"
        + "\n".join(f"#print axioms Lane131Delta.{t}" for t in thms)
        + "\n")
out = ROOT/"lane131_8_delta.lean"
out.write_text(lean)
sha = hashlib.sha256(lean.encode()).hexdigest()
print(f"lean_lines={lean.count(chr(10))} theorems={len(thms)} sha256={sha[:16]}")

# ---------- structural audit ----------
for bad in ["sorry","admit","native_decide","axiom "]:
    # 'axiom ' would match '#print axioms' -> check decl form only
    pat = r"(?m)^axiom\s" if bad=="axiom " else bad
    check(f"no {bad.strip()} in lean", not re.search(pat, lean))
check("single end, no Lane130 residue",
      lean.count("end Lane131Delta")==1 and "Lane130" not in lean)
check("imports before namespace",
      lean.index("namespace") > lean.rindex("import"))
check("axiom prints = theorems",
      lean.count("#print axioms") == len(thms))
for name in ["hSum_c13","hAssembly_c13","fPole_c13_of_hIdent_only",
             "hIdent_of_pointwise","c13_instantiation_bundle",
             "integral_fStep_Ioi_eq_trap"]:
    check(f"theorem {name} present", f"theorem {name}" in lean)
api = ["intervalIntegral.integral_congr","integral_eq_sub_of_hasDerivAt",
       "intervalIntegrable.congr","integral_add_adjacent_intervals",
       "intervalIntegrable_iff_integrableOn_Ioc_of_le",
       "Set.Ioc_union_Ioi_eq_Ioi","integral_union",
       "intervalIntegral.integral_of_le","IntegrableOn.congr_fun",
       "setIntegral_congr_fun","intervalIntegrable_refl","integrableOn_zero"]
print("API inventory (guessed names, dispatch will verdict):",
      {a: lean.count(a) for a in api})
check("all inventoried API names present", all(a in lean for a in api))
print("RESULT lane131_8_delta piece=hSum+hAssembly_uncond+fPole_mod_hIdent_only "
      f"trapValue=1115465/28428 allowance={allow} mutations=8/8 "
      f"lean_sha256={sha[:16]} lean_checked=pending_dispatch "
      "delta_paid=t9_only closes=0")
print("EXIT:" + ("1" if fails else "0"))
sys.exit(1 if fails else 0)
