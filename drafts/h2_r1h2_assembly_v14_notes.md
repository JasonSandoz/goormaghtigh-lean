# Assembly v14 — notes (vanishes cert + PT detector wired; GRH = mode B only)

Date 2026-12-19. Draft:
`drafts/h2_r1h2_assembly_v14.lean.txt` (1140 lines, no
`sorry` in code, minimal imports = v13 +
`h2_c13_c19_vanishes_cert` + `h2_pt_detector_cert`;
never `import Mathlib` wholesale).
**No Lean run by author** (task instruction) — serialized
check owed, staging/risks in file footer. Leaf OPEN;
conditional on `RemainingInputs` only; closure
conditional on the mode-B fields does not count toward
R1.H2. Supersedes v13 (checked EXIT:0 conditional,
10 fields, log `h2_r1h2_assembly_v13_check_wave8.log`,
standard-3, defProp warnings only; root_data green
wave8, v13's "10 modulo root_data fix" retired).
C7 block, glue, spectral/branch-B dispatch verbatim
from v13.

## Input check status (honest)

- `h2_c13_c19_vanishes_cert`: **EXIT:0** wave5 log,
  standard-3 (`vanishes_of_cert`, `centre_const_eq_zero`,
  `exists_annCoeff_of_certExists`,
  `modeB_generator_obstructs_lift`,
  `c13/c19_exists_annCoeff`).
- `h2_pt_detector_cert`: **EXIT:0** wave6 log (empty —
  no errors/warnings; file has no `#print axioms`, so no
  axiom claim beyond kernel `decide` + transport).
  Wave5 errors superseded.
- Neither module discharges any labelled field; both are
  transport/finite-certificate interfaces. v14 claims no
  discharge beyond consuming their theorems.

## What changed

Deleted v13's nine C13/C19 fields (coeff, pattern,
merged `*_integral_vanishes_grh_ker_psi_eq_zero`).
Per curve, one cert field
`c13_vanishes_pt_cert`/`c19_vanishes_pt_cert` :
`∃ J (_ : AddCommGroup J), Nonempty (C13CertV14 J L13)`
(resp. C19), where `C13CertV14`/`C19CertV14` is the
checked `VanishesCert` with (V3a) decomposed:

- (V1) `logJ D0 = L`, (V2) identification ∀c —
  Coleman-formal labels, as in vanishes cert.
- (V3a) split into `ptInputs : C13Inputs ptSel ptTest`
  (checked PT interface; `cert_id`/`phi_inv_id`
  discharged by checked `decide`, counted 0) + labelled
  bridge `ann_mod_four_of_pt` taking the checked PT
  conclusions (`Phi(Sel)=Phi(F)`, `e0 ∉ Phi(Sel)`;
  C19 also bad reps) as antecedents.
  `C13CertV14.ann_mod_four` applies bridge to
  `c13_phiSel_eq_phiFake`/`c13_e0_not_mem` (C19:
  + `c19_bad_not_mem`), so PT field is load-bearing.
  **PT alone does not prove (V3a)** — no Φ→Coleman-pairing
  bridge (`cPattern mod 2 ∈ U_F`, `ell(D) ∈ 2ℤ₂^g`,
  `Phi(delta D)=ell(D)/2 mod 2`, `delta D ∈ Sel`) is
  formalised in either checked module; bridge names
  exactly that gap. PT+bridge is stronger than bare
  (V3a), not weaker.
- (V3b) `modeB_lift_of_ann_mod_four` — **sole
  GRH-strength field per curve** (`ker ψ=0`-strength
  C13, `Cl_K[2]=0`-strength C19), pattern/congruence/
  annihilation in its conclusion inherit the label.
  No GRH label on (V1)/(V2)/PT/bridge; mode A dead
  both curves. No unconditional Selmer/rank bound.

`toVanishesCert`/`toC13VanishesCertExists` wire into
checked transport; `ann_coeff` is **chosen**
(`RemainingInputs.c13_ann_coeff` def) from checked
`c13_exists_annCoeff` package, not supplied and not
`cPattern` itself. Pattern, merged vanishes (renamed
`c13_integral_vanishes`/`c19_integral_vanishes`, GRH
suffix retired, label inherited via chosen lift),
centre constant (now (V1)+(V3b), not vanishes-at-(0,0))
are derived theorems of identical shape; downstream
disk-weak/branch-B/dispatch unchanged.

## Count honesty

Literal fields **10 → 3** (C7 1 + C13 1 + C19 1) =
bundling/decomposition, **not discharge — do not quote
"3" as progress.**

Atomic props (labelled statements; pattern conjunctions
expanded as v11–v13; mode-B congruence counted,
annihilation part of mode-B statement):

- C7: **5** (V1×3 + V2 + V3), no GRH.
- C13: **15** = V1 + V2 + bridge + modeB + pattern 3 +
  congruence 1 + PT interface 7 (`test_admissible`,
  `product_formula`, `odd_vanishes`, `inf_vanishes`,
  `pairing_eq`, `phiSel_eq`, `fake_subset`).
- C19: **14** = same, pattern 2.
- **Total 34**, up from v13's 12 (C7 5 + C13 4 + C19 3;
  coeff data 2). Vanishes-only intermediate (bare V3a,
  no PT split) would be 20; PT decomposition costs
  +7/curve net (7 PT props + bridge − bare V3a) to
  source mode A. Data explicit per curve: `J/D0/pt/
  logJ/cPattern`, `ptSel/ptTest`, PT `loc/phiSel/test/
  admissible/expTwo/expOdd/expInf` (11 data + 3 types +
  instance); coeff chosen.

## Check owed / risks

Serialized staging in footer (v13 wave8 recipe + two
cert modules before v14; vanishes after affine/disk
coeffs, PT anywhere before v14). `#print axioms`
22 entries (v13 16 + cert `ann_mod_four`/
`exists_annCoeff` ×2 + `c13/c19_integral_vanishes`),
expected standard-3 conditional on 3 fields/34 props.
Main risks: `open scoped Matrix` bridge statements
(copied verbatim from checked PT theorems; fallback
explicit `Matrix.mulVec`/`transpose`); anonymous
constructor through `C13VanishesCertExists` def
(fallback `show VanishesCertExists …` or
`exists_annCoeff_of_cert` + manual pattern unpack);
`identification` beta-reduction in `toVanishesCert`
(fallback eta-expanded lambda); `obtain ⟨J, _, ⟨cert⟩⟩`
instance unification (fallback name + `letI`).
