# Assembly v12 — notes (C7 log certs + vanishes V1–V3 wired)

Date 2026-12-19. Draft:
`drafts/h2_r1h2_assembly_v12.lean.txt` (972 lines, no
`sorry` in code — the two `sorryAx` mentions are header
log citations; minimal imports = v11 +
`h2_c7_log_tsum_cert`, `h2_c7_log_inf_cert`,
`h2_c7_vanishes_cert`; never `import Mathlib` wholesale).
**No Lean run by author** (task instruction) — serialized
check owed, staging/risks in file footer
(`/tmp/r1h2_asm_v12`). Leaf OPEN; conditional on
`RemainingInputs` only; C13/C19 annihilator/pattern/
vanishes fields remain GRH/kerψ=0-conditional, labels
verbatim from v11 — closure conditional on them does not
count toward R1.H2. Supersedes v11 (checked EXIT:0
conditional, `drafts/h2_r1h2_assembly_v11_check_wave3.log`,
standard-3, 12 fields; `h2_disk_weakened` fix landed,
wave3 log standard-3). C13/C19 fields and all non-C7
proofs verbatim from v11.

## What changed: C7 3 fields → 4, content down

Deleted as fields, now derived theorems about the
**defined** exact-tsum vector
`RemainingInputs.c7L = lcertOf (taffOf α₁ α₂)
(tinfLinOf · tLin) (tinfCubOf · τ)` (free parameter `L`
deleted; `RemainingInputs` now parameterised by
`L13, L19` only):

- `c7_log_val4`, `c7_log_val_zero_add_five` →
  `RemainingInputs.c7_log_val4` /
  `c7_log_val_zero_add_five`, from the nine mod-16
  obligations assembled in
  `RemainingInputs.c7_tsum_obligations`
  (`obligationsOfAffine` + `infObligationsOfData`).
- `c7_vanishes` (merged conclusion) →
  `RemainingInputs.c7_vanishes`, from
  `vanishes_of_cert_exists` + derived `log_val4`.
- `c7_log_vanishes_inputs` now constructed by
  `coreOfInfData`, not verbatim field supply; dispatch in
  `h2_of_remaining` otherwise unchanged.

New labelled fields (the shrink target: root/inf data +
vanishes V1–V3):

| Field | Type | Supplier content |
|---|---|---|
| `c7_root` | `C7AffineRootData` | α₁,α₂ + 2 valuations + 2 mod-16 residues (Hensel `ErrGe 14/12` route; valuations then redundant) |
| `c7_inf_lin` | `C7InfLinData` | `tLin` + `ErrGe 4 (tLin-10)` only |
| `c7_inf_cub` | `C7InfCubData` | `τ` + decay ∀m + 7 finite trace data |
| `c7_vanishes_cert` | `C7VanishesCertExists c7L` (dependent field) | ∃J, D0/pt/logJ + V1×3 (log D₀ comps 0,4,5 = c7L) + V2 identification + V3 rank-one relation |

## Input check status (honest)

- `h2_c7_log_tsum_cert`: **EXIT:0**, wave3 log, standard-3,
  linter warnings only. Affine obligations are theorems.
- `h2_c7_log_inf_cert`: **fixing, shapes assumed.** Wave3
  log errors: `DecidableEq ι` synthesis
  (`errGe_finset_sum`), `ErrGe 0 1` simp form, `ecoeff_low`
  rewrite, 4 `Nat.choose` numerals, `ecoeffTerm_errGe`
  cast mismatch, `ring`/`HDiv Prop` at `linTerm_four_one`,
  2 finite-sum `ring` failures; `sorryAx` downstream.
  Shapes used: `C7InfLinData`, `C7InfCubData`, `tinfLinOf`,
  `tinfCubOf`, `infObligationsOfData`, `coreOfInfData`.
- `h2_c7_vanishes_cert`: **shapes assumed.** Wave3 log:
  `Pi.zsmul_apply` unknown at 3 sites + knock-ons,
  `sorryAx` downstream. Shapes used:
  `C7VanishesCertExists`, `vanishes_of_cert_exists`.
- v12 cannot go green until both fixes land and re-check
  EXIT:0 standard-3. Use sites if shapes change are listed
  in footer item 4.

## Count honesty

Literal fields **12 → 13** (C7 4 + C13 5 + C19 4). Do not
quote 10/11/12 for v12: bundling the four C7 fields into
one certificate field would report 10 with identical
content — refused, as v11 refused pattern bundling. The
+1 buys: two valuation conclusions and the merged
vanishes conclusion become theorems, free `L` becomes a
definition. Sub-obligation denominator: C7 18 prop
obligations (root 4, inf_lin 1, inf_cub 8, V1–V3 5) +
data (α₁, α₂, tLin, τ, J/D0/pt/logJ); C13 coeff + 4 props
(vanishes = identification + annihilation); C19 coeff +
3 props. **Total 25 prop sub-obligations + 6 data items.**

No discharge claimed for any sub-obligation. Root/inf
fields are approximation data only — no root equation,
`tLin = b(β)/(2β⁷)`, or `τ = Tr(t_cub^·)` asserted there;
identification with the true Coleman log is exactly
V1/V2 (junk approximations would falsify V1, so the
conjunction is as strong as v11's surface, more
auditable). V3 source dim Sel⁽²⁾ = 1 unconditional, no
GRH in C7; no saturation/generator/torsion-triviality
needed, D₀ non-torsion derived. `c7_selmer` remains
provenance for V3.

## Check owed / risks

Serialized staging in footer (v11 recipe +
tsum → inf → vanishes_cert after `h2_c7_log_vanishes`,
fixed inf/vanishes versions). `#print axioms` 15 entries
(v11 12 + derived C7 trio), expected standard-3
conditional on the 13 fields. Main risks: inf/vanishes
shape changes (footer use sites); dependent-field
supplier order; `c7L` defeq at `c7_log_val4`/`c7_vanishes`/
`hvan` argument (fallback `show` explicit `lcertOf …` /
`unfold RemainingInputs.c7L`); argument orders verified
against source signatures (`obligationsOfAffine R H`,
`infObligationsOfData D C`, `coreOfInfData R D C hvan`,
`vanishes_of_cert_exists H h4`).
