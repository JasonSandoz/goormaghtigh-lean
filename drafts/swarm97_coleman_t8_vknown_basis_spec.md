# swarm97 — Coleman t8 `vKnownDim` basis+jet artefact spec (exact)

Scope: this file only. Light: no Lean/git/heavy/GHA/download run by
author. Parent: `drafts/swarm96_coleman_t8_instance_spec.md` §4 (the
blocker) and §6 item 1 (acceptance). Interface:
`drafts/ColemanTrueAnnihilator.lean`, `JetPromotion` (C1):
`vKnownDim` = "dimension of the exported Stage-1 annihilator basis",
`jetRank` = "rank of the length-e jet map on it" at the named disk
centre, exact mod p; fields `hvKnown : vKnownDim ≤ g`,
`hjet : jetRank ≤ e`, `full_basis`, `jet_rank_computed`,
`promotion : e + deltaR < vKnownDim → ExistsTrueJet`.
t8 numerals fixed by swarm96 §2: g = 7, rSel = 3, rKnown = 1,
deltaR = 2, e = 1, p = 3, gate disks `known_y0_W1`, `known_y0_W-1`.

**Ceiling, quotable whole until swarm96 §6 banks in full:
`true_ann = 0`, `delta_paid = 0`, Stage-1 row only, promotion owed,
t8 not closed, H2 open.** This sheet specs one artefact; landing the
artefact alone moves neither ceiling number. It discharges at most
the data half of C1's `full_basis` / `jet_rank_computed` fields,
modulo the labelled identification in §2 below.

## 1. What `V_known` must be (definition to ratify, then compute)

The only definition under which the C1 dimension argument is the
intended one, and the one this artefact must state verbatim in its
header for main ratification before generation:

> `V_known = { a ∈ H⁰(C₈, Ω¹)⊗Q₃ ≅ Q₃⁷ : a · ℓ = 0 }`, where
> `ℓ ∈ Q₃⁷` is the holomorphic (first-7) part of the formal-log
> row of the known class D0 = [(0,0) − ∞], in the pinned basis
> ω_j = y^j dy/W (j = 0..6), `basis_factor` already folded into the
> exported row exactly once, a₀-normalisation as in swarm96 §1.

Rationale pins: (i) dim ≤ g = 7 forces a subspace of H⁰, not of the
14-coordinate de Rham space; (ii) true annihilator ⊆ V_known with
codimension ≤ deltaR = rSel − rKnown = 2 is exactly "annihilating
the known class is codimension-rKnown, annihilating all of J(Q)
costs at most deltaR more" — any other V_known definition breaks
that sentence and needs a new sheet; (iii) expected
`vKnownDim = g − rKnown = 6`, inside the admissible band
`4 ≤ vKnownDim ≤ 7` (lower bound from `e + deltaR = 3 < vKnownDim`,
upper from `hvKnown`). If main ratifies a different definition,
this spec is void, not edited in place silently.

Explicit non-definitions, pre-registered defects if substituted:
`kernel_dim = 13` (full 14-coordinate D0 kernel; fails `hvKnown`);
rank of `kernel_basis_hol_mod` (= 7 mod 3, 13 rows; its rows are
annihilators only via coordinate 13 — swarm96 §4, `hol_dot_ne_zero`,
length-7 dot 40554 ≠ 0); mod-3 kernel of `ℓ mod 3` (= all of F₃⁷,
since ℓ ≡ 0 mod 3, see §3 — dimension 7 by reduction artefact, not
by mathematics); span of the named gate row (one row, and not even
in V_known: `alphaHol8 · ℓ_exported = 40554 ≠ 0 mod 3^10`).

## 2. Data sources (only these; no new heavy computation needed)

Primary, already landed:
`drafts/coleman_t8_p3_logD0_export_v2.json`, sha256
`3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`,
schema `coleman_d0/v2`, prec 10 / guard 15, `guard_stable = true`,
`ortho_mod_ok = true`, membership "Stage-1 D0-only until
cond2/Route-B promotion". Fields consumed, nothing else:
`t = 8`, `p = 3`, `genus = 7`, `basis`, `basis_factor` (length 14,
recorded, **not re-applied**), `D0_log_row_mod` (length 14),
`D0_log_scaling_exponent = 1`, `D0_log_min_valuation = -1`,
`gate_disks`, `prec`, `guard_prec`. The basis is *derived
algebraically* from `ℓ := D0_log_row_mod[0..6]` by the §3 formula —
no Sage/PARI rerun, no new Coleman integration. That is a feature:
the artefact's entire provenance is one sha-pinned JSON plus a
deterministic generator.

Supporting, cited not consumed as data:
`drafts/h2_coleman_t8_finite.lean` (checked, EXIT:0 per swarm96 §1)
for `d0LogRow8`, `alphaHol8`, `hol_dot_ne_zero`, lead signs;
`drafts/t8_basis_code_audit.md` for the basis-factor-folded-once and
common-scalar-cancels pins; `drafts/t8_selmer_fast_v3.json` only for
the ambient labels (rSel = 3, certify = 1, unconditional — lends
nothing to this artefact's correctness). Cond2 exports are **not**
inputs here; cond2 enters at `same_row` (swarm96 §3), not at C1 data.

Identification debt, labelled, travels with the artefact: the
exported `ℓ` is a mod-3^10 shadow of the exact p-adic log row
(exported = 3^1 · true row, per `D0_log_scaling_exponent`; common
scalar 3 cancels in `a · ℓ = 0`, so V_known is unaffected, but the
header must say so). The basis in §3 is exact as a formula in the
exact `ℓ`; its exported numerals are shadows at the precision §3
states. Identifying shadow with exact row is the same owed
formal-log identification as swarm96 `LogKernel`/`KnownPointC0` —
pay once, cite here, do not double-count, and do not quote this
artefact as having proved it.

## 3. Exact construction (deterministic; generator implements this)

Exported holomorphic row (copy from JSON by generator, never by
hand into any file):
`ℓ = [40554, 34263, 33471, 34884, 1944, 19251, 12744]`
(shown here only so a reader can check the pivot claim; the
generator reads the JSON and asserts equality with its own parse).
3-adic valuations: `[3, 6, 2, 3, 5, 3, 3]`. Hence:

- **Pivot j\* = 2**, unique minimum valuation v₃(ℓ₂) = 2;
  ℓ₂/9 = 3719 ≡ 2 mod 3, a unit. In particular ℓ ≠ 0 in Q₃⁷
  (shadow-level: ℓ₂ ≢ 0 mod 3^10; exact-level: part of the §2
  identification label). This is also the artefact's evidence that
  the known log is nonzero in the holomorphic dual — it does
  **not** by itself prove rKnown = 1 in J(Q) (swarm96 §2 pin
  stands: D0 ≠ 0 citation still owed separately).
- **Basis vectors**, for each j ∈ {0, 1, 3, 4, 5, 6} in this order:
  `b_j = e_j − (ℓ_j/ℓ₂) · e_2 ∈ Q₃⁷`.
  Every coefficient ℓ_j/ℓ₂ ∈ Z₃ because v₃(ℓ_j) ≥ 3 > 2 = v₃(ℓ₂)
  for all j ≠ 2 (valuations above) — the basis is integral, no
  denominators to clear, no lattice saturation step needed or
  permitted to be skipped silently: integrality is asserted per
  coefficient by the generator from the valuation table.
- **Dimension**: the 6×7 basis matrix with column 2 deleted is the
  6×6 identity, so rank 6 over Q₃ and mod 3; completeness is the
  one-line argument the header must carry: `a · ℓ = 0` and ℓ₂ ≠ 0
  determine a₂ from (a_j)_{j≠2}, so V_known = span{b_j} exactly,
  **`vKnownDim = 6`**, satisfying `hvKnown : 6 ≤ 7` and the
  promotion side condition `e + deltaR = 1 + 2 = 3 < 6` with
  margin 2. Values 4, 5, 7 are *not* acceptable outcomes of this
  construction — if the generator produces anything but 6, the
  definition or the input row is wrong; stop and reprice per
  swarm96 §6 failure routing, do not adjust numerals to fit.
- **Precision of exported coefficients**: ℓ known mod 3^10,
  ℓ₂ has valuation 2, so each ratio ℓ_j/ℓ₂ is determined mod
  3^(10−2) = 3^8. Export coefficients as integer reps mod 3^8
  (canonical 0 ≤ rep < 6561), state `coeff_prec = 8` in the
  header, and state the residual bound: with truncated
  coefficients, `b_j · ℓ_exported ≡ 0 mod 3^10` (error
  3^8 · v₃(ℓ₂) = 3^10) — the generator asserts this congruence
  exactly, per row. Claiming coeff_prec 10 is a defect; using
  guard_prec 15 to claim more requires the guard row itself to be
  exported and sha-pinned, which it currently is not for ℓ
  (only `alpha_hol_guard` exists) — do not borrow it.
- **Jet matrix** (length-e = length-1, per gate disk): the jet
  functional must be defined in the header as the coefficient c₁
  of y¹ in the Coleman integral series at the disk centre, in the
  pinned normalisation. For a = Σ a_j ω_j, ω_j = y^j dy/W, local
  parameter y at (0, ±1), W(centre) = ±1, so c₁ = a₀/W(centre)
  = ±a₀ (sign = centre's W sign; if main's ratified jet
  definition is instead the a₀-coordinate itself, the matrix
  differs only by that sign — header states which, rank is
  unaffected, but `same_row` later consumes the signed version,
  so the choice is recorded, not left implicit). On the §3 basis
  order [b₀, b₁, b₃, b₄, b₅, b₆], a₀-coordinates are
  [1, 0, 0, 0, 0, 0], hence:
  - `known_y0_W1`: jet row `[+1, 0, 0, 0, 0, 0]`
  - `known_y0_W-1`: jet row `[−1, 0, 0, 0, 0, 0]`
  (under the c₁ convention; flip both signs under a₀ convention
  at W−1 only — generator emits from the formula ±a₀, never from
  a typed table). Each row has rank exactly 1 mod 3:
  **`jetRank = 1`** at both disks, `hjet : 1 ≤ e = 1` tight.
  Note what this does and does not say: jetRank 1 is a property
  of this basis (b₀ carries a₀ = 1); it is *not* the Stage-1
  `alpha0_hol_pass_rows = 1` statistic (a count over the 13-row
  kernel basis, swarm96 §3) and must never be quoted as it, nor
  vice versa. The named gate row is not a basis vector and its
  alpha0-unit gate (C2) is a separate field; conflating the two
  "1"s is a pre-registered misquote.

## 4. Artefact files and schema (exact)

Two new files, generator-emitted, nothing hand-edited:

1. `drafts/gen_t8_vknown_basis.py` — reads only
   `drafts/coleman_t8_p3_logD0_export_v2.json`; refuse-to-emit
   asserts *before any write*: input sha256 equals §2 value;
   t/p/genus/basis/gate_disks/prec match §2; ℓ length 7, valuation
   table exactly [3,6,2,3,5,3,3], unique pivot j\* = 2;
   per-row residual `b_j · ℓ ≡ 0 mod 3^10` with mod-3^8 reps;
   deleted-column minor = identity; jet rows from formula, rank 1
   mod 3 each; `vKnownDim = 6`, `3 < 6 ≤ 7`, `jetRank = 1 ≤ 1`.
   `--check` mode: regenerate in memory, byte-identical to landed
   JSON, exit nonzero on any drift. No network, no Sage/PARI, no
   randomness, sorted keys, fixed formatting (byte-stability is
   the point).
2. `drafts/coleman_t8_vknown_basis_v1.json` — schema
   `coleman_vknown/v1`, fields exactly:
   `schema, t, p, genus, slice, basis, basis_factor_applied:
   "already folded into D0_log_row_mod; not reapplied",
   definition` (§1 text verbatim), `jet_definition` (§3 text +
   convention choice), `source_export, source_sha256, source_prec,
   coeff_prec: 8, scaling_note` (exported = 3^1·true, cancels),
   `ell_hol_mod` (length 7, transcribed by generator),
   `ell_valuations` ([3,6,2,3,5,3,3]), `pivot: 2`,
   `basis_order: [0,1,3,4,5,6]`, `basis_matrix_mod` (6×7 reps,
   column 2 entries are the −ℓ_j/ℓ₂ reps mod 3^8, other columns
   0/1 exact — header field `basis_matrix_note` says which entries
   are exact vs shadow), `vKnownDim: 6`, `rank_certificate`
   (deleted column 2, minor = I₆, completeness sentence),
   `jet_rows: {known_y0_W1: [...], known_y0_W-1: [...]}`,
   `jetRank: 1`, `side_conditions: {hvKnown: "6<=7",
   promotion: "1+2<6", hjet: "1<=1"}`,
   `labels` (§5 list verbatim), `ceiling: "true_ann=0,
   delta_paid=0"`. No extra fields without a spec amendment;
   in particular no `alpha` row, no cond2 fields, no m.

Downstream consumption (not this artefact, recorded so the shape
fits): the fused t8 emission (swarm96 §6 item 3) transcribes
`basis_matrix_mod`/`jet_rows` by generator from this JSON with its
sha256 in the discharge header; `FullBasisExported`'s concrete
definition cites this file + §1 definition + §2 identification
label; `JetRankComputed` cites `jet_rows` + rank certificate.
Neither Prop may be `True` (swarm96 ceiling paragraph).

## 5. Labels that travel whole, every quote of this artefact

Stage-1 D0-only until cond2/Route-B promotion · V_known = H⁰
annihilator of known class D0 only (not of J(Q); true annihilator
is a labelled-theory codimension-≤2 subspace, not computed here) ·
vKnownDim = 6 = g − rKnown *under the §1 definition and §2
identification label* · coeff_prec 8, residual mod 3^10, source
prec 10/guard 15 not borrowed · basis integral, pivot j\* = 2 ·
jetRank = 1 per disk, c₁ = ±a₀ convention as header states ·
named gate row ∉ V_known holomorphically (dot 40554), alpha0 gate
is C2, not this artefact · slice y ≡ 0 mod 12, disks known_y0_W±1
only · unconditional ambient (certify = 1) lends nothing ·
`true_ann = 0`, `delta_paid = 0`.

## 6. Acceptance (all required; missing RESULT/EXIT = failure)

1. Main ratifies §1 definition + §3 jet convention (recorded in
   artefact header fields, not in chat only). Unratified ⇒
   generator does not run.
2. Generator landed; run log shows input sha256, valuation table,
   pivot, per-row residuals, rank/jet asserts, output sha256,
   EXIT:0. `--check` rerun byte-identical, EXIT:0, logged.
3. Independent validator pass (separate code path from generator,
   e.g. extend `drafts/coleman_t8_p3_validator.py` pattern):
   re-reads both JSONs, recomputes valuations/pivot/basis/jet
   from source row, compares every field; EXIT:0 logged. A
   validator that imports the generator's basis code does not
   count as independent.
4. Mutations, scratch copies, original shas unchanged, each
   quoted with MUT_EXIT (any MUT_EXIT:0 on a must-fail mutation =
   logged shape defect, reprice, never silently drop):
   - pivot 2→0: must fail (ℓ₀/ℓ₀ pivot forces coefficients
     ℓ₂/ℓ₀ with v₃ = −1, non-integral; integrality assert fires).
   - ℓ₂ 33471→33472 (unit perturbation): must fail residual or
     valuation-table assert. ℓ₂→0 mod 3^10: must fail pivot-unit
     assert (this is the "ℓ = 0, dim 7" trap; it must be caught,
     not accommodated).
   - drop basis row b₆ (dim 5): must fail completeness/rank
     certificate even though 3 < 5 still satisfies the promotion
     inequality — inequality-only acceptance is a defect.
   - add seventh row e₂: must fail orthogonality
     (e₂·ℓ = 33471 ≢ 0 mod 3^10).
   - substitute `kernel_basis_hol_mod` rows (any 6 of 13, or all
     13): must fail orthogonality against ℓ and/or shape asserts.
   - insert named row alphaHol8 as a basis row: must fail
     orthogonality (dot 40554).
   - `vKnownDim` field 6→13, 6→7, 6→3: must fail validator
     recomputation (13/7 are the §1 non-definitions; 3 fails
     3 < vKnownDim side condition).
   - jet row sign swap between disks, and jet row → all zeros:
     must fail formula recomputation (sign) / rank assert (zero).
     jetRank field 1→0 and 1→2: must fail (2 also breaks hjet).
   - reapply `basis_factor` to ℓ before construction: must fail
     residual against unmodified source row (factor folded once).
   - coeff_prec field 8→10: must fail validator precision
     recomputation.
   - `D0_log_scaling_exponent` 1→2 in a scratch source copy:
     **must still pass** basis/jet recomputation (common scalar
     cancels) but must fail the source-sha assert — both halves
     quoted; this pins that scaling is a label, not data.
5. Only then may swarm96 §6 item 1 count its §4-basis half as
   landed. Ceiling unchanged by this artefact alone:
   `true_ann = 0`, `delta_paid = 0` until swarm96 §6 items 1–6
   bank entire (m pin, label text, fused emission, serialized
   Lean check, axiom gate, package mutations still owed).
6. Docs same turn as landing: STATUS/plan/README/OBLIGATIONS/
   agents.md t8/C1 row superseded in place. Nothing
   committed/pushed/submitted without Jason approval (standing
   H2 scope as briefed by parent).

Failure routing, pre-registered: generator asserts firing on the
*unmutated* source (valuation table, pivot uniqueness, residuals)
⇒ source row or §1 definition is wrong somewhere; stop, log,
reprice — do not widen coeff_prec, change pivot, or drop
integrality to make it pass. Main declining §1 definition ⇒
artefact not generated; C1 stays uninstantiable at t8 by design
(swarm96 §4), ceiling exactly §5.

Friction footer:
- Trouble: three different "dimensions" sit within reach of the
  vKnownDim slot — 13 (full kernel), 7 (holomorphic projection
  rank / mod-3 kernel, since ℓ ≡ 0 mod 3), 6 (true H⁰
  annihilator) — and the two smaller wrong answers both satisfy
  or nearly satisfy the interface inequalities, so inequality
  checking alone cannot catch them; likewise two different "1"s
  (jetRank, alpha0 pass rows) invite conflation.
- Rule: spec the definition before the numeral, derive the basis
  by a pivot formula whose integrality/residual/completeness
  asserts fail on every tempting substitute, and pre-register
  mutations for each wrong dimension (13/7/3, dropped row, e₂
  row, kernel-row and named-row substitution); measure by whether
  the generator slot can run without re-deriving any value here.
- Status: spec only, UNCHECKED, no Lean/heavy run in this slot per
  brief; blockers are main ratification of §1/§3 conventions, then
  generator+validator landing; `true_ann = 0`, `delta_paid = 0`,
  closes no curve.
