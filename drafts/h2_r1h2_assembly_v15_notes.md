# Assembly v15 — notes (C7 V1 cert wired; count unchanged 34)

Date 2026-12-19. Draft:
`drafts/h2_r1h2_assembly_v15.lean.txt` (1256 lines, no
`sorry` in code, minimal imports = v14 +
`h2_c7_v1_cert`; never `import Mathlib` wholesale).
**No Lean run by author** (task instruction) — serialized
check owed, staging/risks in file footer. Leaf OPEN;
conditional on `RemainingInputs` only; closure
conditional on the mode-B fields does not count toward
R1.H2. Supersedes v14 (checked EXIT:0 conditional,
3 literal fields / 34 atomic, log
`h2_r1h2_assembly_v14_check_wave9.log`, standard-3,
defProp warnings only). C13/C19 certs (v14 names
`C13CertV14`/`C19CertV14` kept inside the v15 namespace,
deliberately unrenamed), glue, spectral/branch-B
dispatch verbatim from v14.

## Input check status (honest)

- `h2_c7_v1_cert`: **wave11 log**
  (`h2_c7_v1_cert_check_wave11.log`): axiom lines only,
  no errors recorded. `cantor_shape_chain`/
  `mumford63_valid` axiom-free,
  `tiny_residue_consistency` propext only,
  `a63Q_eq_rootData`/`b63Q_eq_rootData`/
  `tinyT_eq_63_mul_Lcert63`/`log_D0_four_of_v1`/
  `toVanishesCert` standard-3
  (propext/Classical.choice/Quot.sound). No `sorry`, no
  `native_decide`. (Its `.md` header describing wave10
  errors/recheck-owed is superseded by the wave11 log.)
- The module discharges **no** labelled field. Its sole
  labelled content, `C7V1Cert.log_63D0_zero/four/five`,
  is imported into v15 as labelled content (below);
  everything else it proves (Cantor chain, `a63/b63`
  identification, `tinyT = 63 * Lcert63`, residue
  consistency) is finite/exact-tsum arithmetic.

## What changed

C7 field only. v14's
`c7_vanishes_cert : C7VanishesCertExists c7L` becomes
`∃ J (_ : AddCommGroup J), Nonempty (C7CertV15 J)`,
mirroring the C13/C19 fields, where `C7CertV15` is:

- `v1 : C7V1Cert J` — data `D0`/`logJ` plus labelled
  `logJ ((63:ℤ) • D0) j = tinyT j`, `j = 0,4,5`.
  Packages exactly Cantor/Mumford identification (the
  certified chain `1,2,4,8,16,32,48,56,60,62,63`,
  `d = 1` at every step, computes `63•D₀` in `J(ℚ)`;
  `(a63,b63)` no longer copied/trusted data) + Coleman
  tiny-integral theory (log of that divisor = disk sum
  `tinyT`, signs/`β`-`γ`/cubic trace as in root_data).
  No arithmetic hidden; no GRH. Components `1,2,3`
  still not asserted as log identities. Upstream
  residues mod `2³²`/`2⁶⁴` are audit data — agreement
  to `ErrGe 32/64` is **not** Lean-proved (mod-16
  obligations are the proved precision); do not cite
  them as proved.
- `pt` + (V2) `identification` + (V3)
  `rank_one_relation` — verbatim v14 content, (V2)
  stated at `Lcert63` exactly as upstream
  `toVanishesCert` consumes it, (V3) at `v1.D0`.
  `D0`/`logJ` supplied once, inside `v1`: no
  duplicated-data coherence obligation (flattened
  design rejected for that reason).

Wiring: `c7L_eq_Lcert63 : c7L = Lcert63 := rfl`
(projection vs explicit form, same reduction as checked
v14 `c7L_eq_explicit` and upstream
`Lcert63_eq_projection_form`);
`C7CertV15.toVanishesCertExists` applies upstream
`toVanishesCert` and transports along that equality
(`rw`, not raw defeq, at the existential);
`RemainingInputs.c7_vanishes_cert_exists` derives v14's
field form, and downstream `c7_vanishes`/
`c7_log_vanishes_inputs`/`t = 7` dispatch are unchanged
apart from consuming it. Audit theorem
`C7CertV15.log_D0_four` recovers (V1) component 4 at
`c7L` via upstream `log_D0_four_of_v1`.

## Count honesty

Literal fields **3 → 3** (C7 1 + C13 1 + C19 1),
unchanged — still bundling, **do not quote "3" as
progress.**

Atomic props **34 → 34, unchanged**:

- C7: **5** = `log_63D0`×3 + V2 + V3, no GRH. Given
  checked `tinyT j = 63 * Lcert63 j` and `logJ` a
  homomorphism, `log_63D0` at `j` is **equivalent** to
  v14's (V1) `logJ D0 j = c7L j` (63 a 2-adic unit;
  upstream `log_D0_*_of_v1` is the forward direction) —
  neither stronger (contrast PT+bridge vs bare (V3a))
  nor weaker. **(V1) is not discharged**; the gain is
  explicitness/auditability of the labelled residue,
  not logical strength. Data unchanged (`J`
  existential, `D0`/`logJ` inside `v1`, `pt`;
  `Lcert63`/`tinyT` closed terms).
- C13: **15**, C19: **14** — verbatim v14 (V1, V2,
  bridge, modeB sole GRH-strength, pattern 3/2,
  congruence 1, PT interface 7; PT `cert_id`/
  `phi_inv_id` by checked `decide`, counted 0).

Any future count drop must come from discharging a
labelled prop (formalising Cantor/Mumford or Coleman
tiny integrals, or C13/C19 bridge/modeB), not from
further decomposition.

## Check owed / risks

Serialized staging in footer (v14 wave9 recipe +
`h2_c7_v1_cert` after `h2_c7_root_data`/
`h2_c7_vanishes_cert`, before v15; reuse wave11 olean
if same staging tree, else recompile in sequence, one
Lean at a time; `-j1 -DautoImplicit=false`).
`#print axioms` 26 entries (v14 22 + `c7L_eq_Lcert63`,
`C7CertV15.log_D0_four`,
`C7CertV15.toVanishesCertExists`,
`RemainingInputs.c7_vanishes_cert_exists`), expected
standard-3 conditional on 3 fields/34 props, two v14
defProp warnings recurring verbatim. Main risks:
`c7L_eq_Lcert63 := rfl` defeq (fallback
`by rw [c7L_eq_explicit]; rfl` or unfold both sides;
downstream routes through the theorem, so unaffected);
`identification`/`rank_one_relation` dependent-`v1`
projection vs upstream `toVanishesCert` signature
(copied with fully-qualified `S`/`c7Integral`/
`omegaEval`; fallback eta-expanded lambdas); anonymous
constructor through `C7VanishesCertExists` after `rw`
(same pattern as checked v14 C13/C19; fallback `show`
form); `obtain ⟨J, _, ⟨cert⟩⟩` instance unification
(fallback name + `letI`).
