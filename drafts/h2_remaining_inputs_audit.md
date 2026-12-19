# Audit — `RemainingInputs` (assembly v6, 47 fields)

Date: 2026-12-19. No Lean run (per task). Sources: `drafts/h2_r1h2_assembly_v6.lean.txt`
(structure at line 218; check log `drafts/h2_r1h2_assembly_v6_check.log`, standard-3,
EXIT:0 per STATUS last line — the file header "DRAFT, UNCHECKED" is stale),
`STATUS.md`, `OBLIGATIONS.md` (row 17), `plan.md`, `dead_end.md`, and the three
Coleman formal drafts + `h2_c7_selmer_cert.lean.txt`,
`h2_c7_selmer_finite_certs.lean.txt`, `h2_c7_log_vanishes.lean.txt`.
Leaf R1.H2.R1.H2 remains OPEN; nothing here discharges anything.

Count verified by parsing the structure: **47 = C7 5 + C13 21 + C19 21**
(not 46; dead_end.md). Route codes: **FC** finite certificate, **CF** Coleman
formalisation, **SB** Selmer/descent bridge, **GRH** GRH/certification,
**DEL** deletable (inert downstream and/or semantically vacuous as stated —
see §2). "Load-bearing" = actually consumed on the assembly path
`h2_of_remaining → no_repunit_{14,26,38}_solution → integral_points`
(traced in the Coleman files), not merely present in a structure or used by a
provenance lemma (`rank_bounds`, `ann_dim_ge_nine`, D0-only differentials,
`rational_points`).

## 1. Headline findings

1. **No literal `: True` field in `RemainingInputs`.** But there are
   *semantically vacuous* fields: data/`Prop` fields not tied to the actual
   mathematical object they name, satisfiable by fiat (details §2):
   `c19_grh_input`/`c19_grh_input_holds` (set `:= True`), all ten C13/C19
   (O1) rank/Selmer fields (set `rank, selmer_dim` to the claimed numbers),
   and — less obviously — `c7_selmer` itself (instantiate
   `SelmerClass := {x : Coord // LocalEquations x}`, `selmer_dim = rank = 1`;
   every `C7SelmerCertificate` field then holds by construction, no descent
   theory). These fields carry provenance, not logical strength. The GRH
   label on C19 and the local-audit label on C13 therefore live only in
   doc-comments and in the *provenance* of `*_integral_vanishes_*`; formally
   nothing stops a supplier writing `True`.
2. **Only 18 of 47 fields are load-bearing** for `h2_of_remaining`
   (17 after the available C7 log shrink 3→2): C7 `c7_log_val0/4/5`,
   `c7_vanishes`; C13 `c13_ann_coeff`, `c13_ann_c0_ne_zero`, `c13_integral`,
   `c13_integral_vanishes_local_audit`, `c13_disk_coeffs`,
   `c13_disk_coeffs_ok`, `c13_affine_expansion`; C19 `c19_ann_coeff`,
   `c19_ann_vanishes_D0`, `c19_integral`, `c19_integral_vanishes`,
   `c19_disk_coeffs`, `c19_disk_coeffs_ok`, `c19_affine_expansion`.
   The other 29 are inert on the assembly path (O1 blocks, full log vectors
   C13/C19, annihilator mod-2 patterns beyond `c13_ann_c0_ne_zero`, GRH Prop
   pair, `c7_selmer`). Deleting them does not weaken the implication
   `RemainingInputs → H2`; it only drops provenance/parameter-tying
   (e.g. `c13_log_val` is what ties `L13` to the true Coleman log — without
   it `L13` is constrained only through the affine centre constant).
   Recommendation: either delete/shrink, or keep explicitly labelled
   "provenance, inert" — do not count them as 29 units of remaining work,
   and do not count deleting them as discharge progress on the mathematics.
3. **The genuine mathematical content is concentrated in 5 fields**:
   `c7_vanishes`, `c13_integral_vanishes_local_audit`,
   `c13_affine_expansion`, `c19_integral_vanishes`, `c19_affine_expansion`
   (Coleman identification + annihilation of `J(ℚ)`), plus the C7 log
   valuations and the two `disk_coeffs_ok` (elementary once coefficients are
   explicit, as C7 already shows). For C13/C19, `integral`/`disk_coeffs` are
   *chosen* data: individually `integral := 0` makes `*_vanishes` trivial and
   a bare `DiskCoeffs` sequence is easy, but jointly
   vanishes + affine + disk_ok imply `diskIntegral d y = const` at every
   integral point, contradicting `diskIntegral_ne_zero` for even `y ≠ 0` —
   i.e. the triple is conclusion-strength, not vacuous. Discharge must
   *define* integral/disk coefficients from the annihilating differential
   (as C7 now does), not choose them ad hoc; any "construction" of these
   fields not coming from Coleman theory should be treated as suspect.
4. **Two (O1) claims may be false as mathematics, not just unproved**
   (STATUS v6 wave, dead_end.md): C13 `dim Sel = 3` — saturation gives
   `dim = 3 + dim image(Cl(K)[2])`, local audit passed arithmetic but the
   unconditional dim=3 claim fails; quotient bound suggests `dim ≤ 6`
   (reconcile). C19 `dim Sel = 6` is the *fake* Selmer dim; true
   `6 ≤ dim ≤ 12`, `rank ≤ 12` unconditional mod local audit. Since the
   formal fields are vacuous (finding 1), this does not make v6 unsound,
   but nobody should spend effort "discharging"
   `c13_selmer_dim_eq_three_local_audit` / `c19_selmer_dim_eq_six` as
   stated. If (O1) is ever tied to real objects, restate as bounds
   (`rank ≤ 6` / `rank ≤ 12` — still `≪ g`, so `V_ann` dimension margin
   survives) rather than exact dims. Full `bnfcertify` is futile for C13
   (~3000 yr ETA, do not restart) and not attempted/hard for C19 (deg 37).
5. **Adjacent `True` placeholders (not in the 47):**
   `FiniteCertBridge.rabin_bridge`, `.resultant_of_prs`,
   `.local_finite_readings` in `h2_c7_selmer_finite_certs.lean.txt`
   (checked EXIT:0) are literal `True` fields carrying no content; G7 is
   **not** discharged by that file (STATUS agrees). They must be restated
   with real propositions before wiring into `c7_selmer`.

## 2. Vacuous / placeholder flags (explicit)

| Field(s) | Flag |
|---|---|
| `c19_grh_input`, `c19_grh_input_holds` | **Vacuous.** Arbitrary `Prop` + proof; `True`/`trivial` satisfies. GRH content is doc-only. |
| `c13_rank`, `c13_rank_ge_two`, `c13_selmer_dim`, `c13_selmer_dim_eq_three_local_audit`, `c13_rank_le_selmer` | **Vacuous as stated** (`rank:=2, selmer_dim:=3`); inert. Math claim dim=3 possibly false (Cl(K)[2] gap). |
| `c19_rank`, `c19_rank_ge_one`, `c19_selmer_dim`, `c19_selmer_dim_eq_six`, `c19_rank_le_selmer` | **Vacuous as stated** (`rank:=1, selmer_dim:=6`); inert. Math claim dim=6 = fake dim, true dim ∈ [6,12]. |
| `c7_selmer` | **Vacuous as stated** (subtype instantiation above; `SelmerClass`/`selmer_dim`/`rank` untied to `J`). Genuine only as provenance for `c7_vanishes`; inert downstream (`c7_o1` feeds only inert Coleman (O1) slots). Sub-structure has 9 fields (coord, coord_injective, coord_local, coord_surjective, selmer_dim, rank, dim_eq_one_of_two, rank_le_selmer, rank_ge_one) — the finite F₂ kernel is proved in the cert file, G1/G2/G6 bridge is the labelled content. |
| `c13_ann_coeff`, `c13_integral`, `c13_disk_coeffs`, `c19_ann_coeff`, `c19_integral`, `c19_disk_coeffs` | Data carriers, not vacuous jointly with their constraint fields (finding 3); individually freely choosable. |
| `c13_log_val`, `c19_log_val`, `c19_log_val_eleven`, `c19_log_val_zero_add_seventeen`, ann-pattern fields | Genuine statements about `L13`/`L19`/chosen `ann_coeff`, but **inert** on assembly path; pattern fields satisfiable by an explicit pattern vector (e.g. C13 `c = e₀+e₁₀+e₁₁`) once `ann_coeff` is chosen for provenance only. |

## 3. All 47 fields, ordered by cheapest discharge

Tier 0 = delete/shrink (no mathematics). Tier 1 = finite certificate /
elementary formal. Tier 2 = Selmer bridge (real content behind the label).
Tier 3 = Coleman formalisation. Tier 4 = GRH/certification.
Within a tier, cheapest first. `#` = position in the v6 structure.

### Tier 0 — deletable / shrinkable now (29 fields, zero discharge content)

| # | Field | Route | Note |
|---|---|---|---|
| 27 | `c19_grh_input` | DEL (GRH label) | Vacuous `Prop` data. Delete, or replace by a real statement (e.g. `Cl(K)[2]=0` for a named field) if the label must be formal. |
| 28 | `c19_grh_input_holds` | DEL | Vacuous with above. |
| 6 | `c13_rank` | DEL (SB label) | Vacuous data, inert. |
| 7 | `c13_rank_ge_two` | DEL | `2 ≤ 2`. |
| 8 | `c13_selmer_dim` | DEL | Vacuous data. |
| 9 | `c13_selmer_dim_eq_three_local_audit` | DEL; SB/GRH provenance | Possibly false as math (finding 4); do not discharge as stated. |
| 10 | `c13_rank_le_selmer` | DEL | Arithmetic on chosen data. |
| 29 | `c19_rank` | DEL (SB/GRH label) | Vacuous data, inert. |
| 30 | `c19_rank_ge_one` | DEL | `1 ≤ 1`. |
| 31 | `c19_selmer_dim` | DEL | Vacuous data. |
| 32 | `c19_selmer_dim_eq_six` | DEL; GRH provenance | Fake dim; true dim ∈ [6,12]. Do not discharge as stated. |
| 33 | `c19_rank_le_selmer` | DEL | Arithmetic on chosen data. |
| 1 | `c7_selmer` | DEL; SB provenance | Vacuous as stated, inert downstream. Keep only if provenance for `c7_vanishes` is wanted in-structure; real bridge = Tier 2. |
| 11 | `c13_log_val` | DEL; FC provenance | Full 12-vector; inert (not even `ann_vanishes_D0` uses it — derived from vanishes+affine at (0,0)). Ties `L13` to true log. |
| 34 | `c19_log_val` | DEL; FC provenance | 17 entries; inert (only provenance lemmas `log_val_zero/two`). Ties `L19`. |
| 35 | `c19_log_val_eleven` | DEL; FC | `v₂(L19 11) ≥ 3`; inert. |
| 36 | `c19_log_val_zero_add_seventeen` | DEL; FC | D0-only differential provenance; inert. |
| 13 | `c13_ann_integral` | DEL; FC | Pattern; inert. |
| 15 | `c13_ann_c0_val` | DEL; FC | Inert (assembly uses only `c0 ≠ 0`, #14). |
| 16 | `c13_ann_c1_even` | DEL; FC | Pattern; inert (disk tail control already inside `disk_coeffs_ok`). |
| 17 | `c13_ann_mid_even` | DEL; FC | Pattern; inert (doc admits "inert beyond provenance"). |
| 18 | `c13_ann_c10_ne_zero` | DEL; FC | Pattern; inert. |
| 19 | `c13_ann_c10_val` | DEL; FC | Pattern; inert. |
| 20 | `c13_ann_c11_ne_zero` | DEL; FC | Only `rational_points` (O5, not assembly); inert here. |
| 21 | `c13_ann_c11_val` | DEL; FC | Pattern; inert. |
| 38 | `c19_ann_c0` | DEL; FC | Normalisation `c₀=1`; inert (assembly never uses it — no `c₀` factor in C19 affine). |
| 39 | `c19_ann_odd` | DEL; FC | Pattern; inert (`ann_c17_unit` provenance only). |
| 40 | `c19_ann_even` | DEL; FC | Pattern; inert (`ann_c1_even` provenance only). |
| 41 | `c19_ann_integral` | DEL; FC | Pattern; inert. |

### Tier 1 — finite certificate / elementary formal (load-bearing, tractable)

| # | Field | Route | Note |
|---|---|---|---|
| 2–4 | `c7_log_val0`, `c7_log_val4`, `c7_log_val5` | FC | Exact-tsum certificate: obligations skeleton + mod-16 data checked conditional (`h2_c7_log_vanishes`, EXIT:0); full cert est. 1250–2000 lines. **Shrink first**: replace by `log_val4` + `v₂(L₀+L₅)=1` (available, STATUS) → 47→46 and drops the `v₂(L₅)=3` cancellation from the labelled surface. `L` must be exact tsum, never truncated rational (dead_end: truncated ⇒ vanishes false). |
| 25 | `c13_disk_coeffs_ok` | FC/CF-elementary | Load-bearing. Discharge by explicit `c13_disk_coeffs` from `ω/c₀` + coefficient bounds, mirroring checked C7 `c7DiskCoeffs_annA4_ok`. Needs `ann_coeff` pattern (Tier 0 fields become inputs to the construction, not assumptions). |
| 46 | `c19_disk_coeffs_ok` | FC/CF-elementary | Load-bearing. Same, mirroring C7; needs `c19_ann_c0/odd/even/integral` as construction inputs. |
| 14 | `c13_ann_c0_ne_zero` | FC | Load-bearing but trivial once `ann_coeff` explicit (unit `c₀`). |
| 42 | `c19_ann_vanishes_D0` | FC/CF-algebraic | Load-bearing. One linear equation `∑ cⱼL19ⱼ = 0` over `ℚ_[2]` given explicit `ann_coeff`/`L19`; the content is existence of pattern `c` satisfying it (= D0-annihilation), finite linear algebra once `L19` is a certified exact value. Note C13 analogue is *derived*, C19's is a field only because C19 affine normalisation differs. |
| 12, 24 | `c13_ann_coeff`, `c13_disk_coeffs` | CF (data) | Carriers; discharged by explicit definition from Coleman theory, not by proof. Cost = Tier 3 identification. |
| 37, 45 | `c19_ann_coeff`, `c19_disk_coeffs` | CF (data) | Same. |
| 22, 44 | `c13_integral`, `c19_integral` | CF (data) | Carriers; must be defined as Coleman integral of `ω` (cf. C7 `c7Integral`), else finding 3 packaging risk. |

### Tier 2 — Selmer bridge (real content; currently only provenance for Tier 3)

| # | Field | Route | Note |
|---|---|---|---|
| 1 | `c7_selmer` (real content) | SB | G1 descent description, G2 `h_K=1`/units (`bnfcertify=1`, unconditional computation exists), G6 rank bounds; G7 finite certs checked but `FiniteCertBridge` is `True`-placeholder (§2) — restate Rabin/resultant/local-readings bridges first. No GRH. Only needed to *justify* `c7_vanishes`, not consumed by assembly. |
| 9/23 | C13 Selmer input behind `c13_integral_vanishes_local_audit` | SB (+GRH residue) | 2-saturation + local audit gives fake dim 3; true dim = 3 + Cl(K)[2] image, bound `≤ 6` to reconcile. Needed: `V_ann` existence (`W=U`) with rank bound, not dim=3 exactly. `bnfcertify` futile — do not restart. |
| 32/43 | C19 Selmer input behind `c19_integral_vanishes` | SB + GRH | Fake dim 6, true dim ∈ [6,12], rank ≤ 12 mod local audit. `V_ann` margin (`g=18`) survives rank ≤ 12; exact dim/rank not needed. |

### Tier 3 — Coleman formalisation (the hard core; no Mathlib Jacobian/Coleman)

| # | Field | Route | Note |
|---|---|---|---|
| 5 | `c7_vanishes` | CF | Identification of `c7Integral L` with true Coleman integral + annihilation (rank 1, D0 finite index, saturation not required). Cheapest of the five: disk/integral already explicit definitions, Selmer input unconditional. |
| 26 | `c13_affine_expansion` | CF | Centre constant `∑ cⱼL13ⱼ`, tiny-integral coefficient identification, sign. Mirror C7 definitional route once `c13_integral`/`disk_coeffs` are defined from `ω`. |
| 47 | `c19_affine_expansion` | CF | Same, `g=18`. |
| 23 | `c13_integral_vanishes_local_audit` | CF + SB | Annihilation of full `J(ℚ)` (rank 2–3, finite-index trick fails); inherits Tier 2 C13 gap. |
| 43 | `c19_integral_vanishes` | CF + SB + GRH | Annihilation of full `J(ℚ)`; inherits Tier 2/4 C19 gap. Hardest field. |

### Tier 4 — GRH / certification (avoid; restate around it)

| # | Field | Route | Note |
|---|---|---|---|
| 27–28 | `c19_grh_input(_holds)` (real content: `h_K=1`, deg-37 field) | GRH | `bnfcertify` not attempted, log\|disc\| ≈ 190; sequence last / likely infeasible. Formally vacuous today. Preferred route: Tier 2 bound (rank ≤ 12) makes exact certification unnecessary for `V_ann`. |
| 9 | C13 `h_K=1` residue (deg-25) | GRH | Not needed for descent per STATUS; `bnfcertify` ~3000 yr ETA — dead end, do not restart. Cl(K)[2] image bound is the live question. |

## 4. Recommended order of work

1. **Shrink the structure** (Tier 0): C7 log 3→2 (→46 fields), delete or
   provenance-tag the 29 inert/vacuous fields; restate (O1) as bounds if
   kept. This is bookkeeping, not progress — record it as such. Core
   becomes 17 load-bearing fields.
2. **C7 log tsum certificate** (Tier 1, design + obligations already
   checked conditional) — first genuine discharge available.
3. **Explicit C13/C19 disk coefficients + `disk_coeffs_ok`** mirroring C7
   (Tier 1), and `c19_ann_vanishes_D0` as finite linear algebra given
   certified `L19`.
4. **Restate `FiniteCertBridge` `True` fields** and finish C7 Selmer
   bridge G1/G2/G6 (Tier 2, unconditional) to justify `c7_vanishes`.
5. **Coleman identification/annihilation** (Tier 3), order C7 → C13 → C19;
   C13/C19 annihilation additionally needs the Tier 2 `V_ann` input with
   corrected dim/rank bounds (Cl(K)[2] gap reconciled, esp. C13 `dim ≤ 6`).
6. **GRH removal last, by avoidance** (Tier 4): bounds instead of exact
   dims/`h_K=1`; no `bnfcertify` restart for C13, none planned for C19
   unless the bound route fails.

## 5. Caveats

- "Inert/vacuous" is a statement about the formal fields as written in v6,
  not about the mathematics: the computations behind the labels (Selmer
  dims, log valuations, annihilator patterns) are real and mostly
  unconditional (C7) or local-audit/GRH-labelled (C13/C19) per STATUS.
- Deleting Tier 0 fields removes the only formal tie between `L13`/`L19`
  and the true Coleman logs; if deleted, that tie must be re-established
  inside the Tier 1/3 constructions (explicit `L` definitions), or the
  remaining fields become easier to satisfy ad hoc (finding 3).
- Assembly v6 itself: EXIT:0 conditional, standard-3 (check log + STATUS);
  header/footer "UNCHECKED / serialized check owed" in the file is stale.
  OBLIGATIONS row 17 still says "OPEN, DRAFT UNCHECKED" — superseded by
  STATUS v6-wave line; ledger update owed by coordinator (not done here).
