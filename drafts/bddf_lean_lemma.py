#!/usr/bin/env python3
"""Checker for drafts/bddf_poitou_lemma.lean (statement only).

Delta-class lane only.  Verifies: forbidden-token lint (textual,
comments included), minimal imports, honest slack B from
kerDimUpper with d=2^(B+1), ceiling shape tokens, conditional
prime-sum lower bound (package must not be vacuous), separate
debt fields.  Lean is NOT run here; file is UNCHECKED until a
serialized/GHA slot returns EXIT:0.  delta_paid=0 always.
"""
import re, sys
from pathlib import Path

LEAN = Path(__file__).with_name("bddf_poitou_lemma.lean")
# t: (kerDimUpper, threshold t-3) honest, iso curves use upper
ROWS = {9:(4,6),10:(2,7),11:(4,8),12:(7,9),13:(2,10),14:(6,11),
        15:(5,12),16:(5,13),17:(7,14),18:(11,15),19:(7,16)}
FORBIDDEN = ["sorry","admit","axiom","native_decide","macro",
             "syntax","elab","attribute"]
REQUIRED = ["structure PoitouCeiling","structure BddfExclusion",
  "ceiling : W ≤ logDisc - archTerm + hIntegral + poleTerm",
  "prime_sum_lower : UnramifiedDegreeExists →",
  "theorem no_unramified_degree","theorem delta_le_of_exclusion",
  "delta_le : deltaClass ≤ B","prime_reduction : PrimeReduction",
  "factor_base_rank : FactorBaseRank",
  "class_field_step : ClassFieldStep","BDF08 itself is GRH-conditional",
  "t16 B=8","t17 B=7","STATEMENT ONLY"]

def check(text):
    errs=[]
    for tok in FORBIDDEN:
        if re.search(rf"\b{tok}\b", text): errs.append(f"forbidden:{tok}")
    if '"' in text: errs.append("double_quote")
    if re.search(r"^#", text, re.M): errs.append("hash_command")
    if "@[" in text: errs.append("attribute_bracket")
    imports=[l for l in text.splitlines() if l.startswith("import ")]
    if imports!=["import Mathlib.Data.Real.Basic",
                 "import Mathlib.Tactic.Linarith"]:
        errs.append(f"imports:{imports}")
    for r in REQUIRED:
        if r not in text: errs.append(f"missing:{r[:40]}")
    # vacuity guard: unconditional lower bound would make package empty
    if re.search(r"prime_sum_lower : logDisc", text):
        errs.append("vacuous_package")
    return errs

def main():
    text=LEAN.read_text()
    errs=check(text)
    muts={
      "sorry_inject": text+"\ntheorem x : True := sorry\n",
      "vacuous": text.replace(
        "prime_sum_lower : UnramifiedDegreeExists →\n    logDisc",
        "prime_sum_lower : logDisc"),
      "drop_field": text.replace("  prime_reduction : PrimeReduction\n",""),
      "wholesale": text.replace("import Mathlib.Data.Real.Basic",
                                "import Mathlib"),
    }
    mut_ok=sum(1 for m in muts.values() if check(m))
    tight=[]
    for t,(upper,thr) in sorted(ROWS.items()):
        B=thr-upper; d=2**(B+1)
        print(f"RESULT bddf_lean_lemma_row t={t} kerDimUpper={upper} "
              f"threshold={thr} B={B} d={d}")
        if B==2: tight.append(t)
    ok = not errs and mut_ok==len(muts) and tight==[9,12]
    print(f"RESULT bddf_lean_lemma pass={int(ok)} errors={errs} "
          f"mutations_rejected={mut_ok}/{len(muts)} tight_B2={tight} "
          f"lean_checked=0 delta_paid=0 grh_label=retained")
    return 0 if ok else 1

if __name__=="__main__":
    sys.exit(main())
