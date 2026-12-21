# Theory fields B2b / B3 — fake-to-true and rank bound (design)

Date: 2026-12-20 (H2 swarm70 2/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Design sheet only — it
authorises no run, no transcription, and no label change.

Sources: `drafts/wall2_selmer_bridge_design.md` §4–5
(B2b `selmer_dim_eq`, B3 `rank_le_selmer` as landed in
`h2_selmer_kernel_cert.lean:137-138`, uninstantiated),
`drafts/theory_fields_b1_design.md` (sibling sheet; same
field discipline, B1-weak/strong strengths),
`drafts/wall1_fake_selmer_reconstruction.md` §4/§7
(proposed ψ, normalisation N0–N6, C7 expected values),
`drafts/bruin_stoll_fake_selmer.md` §0/§5 (three-way
fake-Selmer naming collision, completeness),
`drafts/cert_shape_mapping.md` §3–4 (canonical names,
RankCert dissolution), `drafts/lts_c7_calibration.md`
§0/§3/§5 (C7 numbers, schema v2, honesty labels),
`drafts/obligations_wall_rows.md` rows 102/106/130/131/133,
STATUS.md top fold 2026-12-20 ~08:56 PST (immunity
⟺ δ_class = 0 modulo B1/B2a, ψ = 0 by reciprocity +
square identity), `drafts/c7_selmer_export.json`
provenance/normalisation strings verbatim.

## 0. What B2b and B3 are, in one paragraph each

**B2b (fake-to-true).** The finite layer proves
`dim ker M = fakeDim` for the exported stacked
norm+local matrix M (F2KernelCert, three `decide
+kernel` identities). The mathematics consumes
`selmerDim = dim Sel⁽²⁾(J/Q)`. B2b is the bridge
`selmerDim = fakeDim + kerPsiDim`, where
`kerPsiDim = dim ker ψ`, `ψ : Cl_S(K)[2] ⇢ ⊕_{v∈S}
ker(N_v)/(Im δ_v + loc_v(U_S ∩ ker N))` and
`Sel/Sel_fake ≅ ker ψ` (reconstruction §4, eq. 4.2).
It is **not** a finite check: ψ has no definition in
repo or Mathlib, and the equality is false as stated
if the imported fake normalisation (N0–N6) differs
from the exporter's (obligations row 102 — restate,
do not discharge, in that case).

**B3 (descent).** `rank_le_selmer : rank ≤ selmerDim`,
the dimension shadow of `0 → J(Q)/2J(Q) → Sel⁽²⁾ →
Sha(J)[2] → 0`. No Jacobian of genus ≥ 2, no
Mordell–Weil rank API, and no descent sequence exist
in Mathlib at pin d13f23b7 (wall2 design §1); B3 has
no discharge route today and is a labelled theory
field permanently on current knowledge. It must
never be filled by `decide` on the numerics: at C7
`1 ≤ 1` is arithmetic, not descent.

## 1. Two strengths each — name which one a leaf consumes

Same discipline as B1-weak/strong. Conflating strengths
is the main overclaim risk for both fields.

- **B2b-upper (consumed by the rank-bound route).**
  `selmerDim ≤ fakeDimUpper + kerPsiBound`, where
  `fakeDimUpper = kerDimUpper` (iso rows deleted;
  = kerDim when isoUsed = 0) and `kerPsiBound` is a
  named budget. Assembly needs only
  `fakeDimUpper + kerPsiBound ≤ t - 3`. This is the
  form δ_class ≤ B discharges (see §3): it survives
  normalisation wobble that kills the equality, and
  it never asserts an exact Selmer dimension.
- **B2b-exact (consumed only where exact dim is used).**
  `selmerDim = fakeDim + kerPsiDim` with all three
  numerals pinned. Owed only by exact-dimension
  consumers: C7 `rank = 1` corollary (with separate
  `rank_ge_one`), Sha[2] accounting, any σ argument
  that needs `Sel_fake = Sel` on the nose rather than
  a bound. A B2b-upper discharge must never be quoted
  as B2b-exact, and B2b-exact at a certify curve must
  never be quoted at a GRH neighbour.
- **B3-bound (consumed form).** `rank ≤ selmerBound`
  for the named bound the assembly actually uses
  (then `rank ≤ t - 3`, converted once to
  `rank + 2 ≤ g`). Stating B3 against an exact
  `selmerDim` the leaf does not otherwise know
  forces a fake exactness debt.
- **B3-exact-seq (statement of record).**
  `rank + torsionDim ≤ selmerDim`, `torsionDim =
  dim J(Q)[2]` a named parameter, expected 0
  (f_t irreducible, N3) but never silently 0: the
  descent sequence gives `dim J(Q)/2J(Q) = rank +
  torsionDim`, and a leaf that drops the term has
  assumed N3 without recording it. B3-bound is the
  specialisation the assembly consumes; the torsion
  parameter is where a nonzero `J(Q)[2]` would land
  if a future curve had one.

## 2. Statement shapes (labelled fields)

Constraints inherited from B1 sheet §2: single
self-contained file, forbidden tokens absent, field
proved in-file or carried explicitly in the leaf
statement, never a vacuous Prop, parameters not
existentially hidden, no GRH in the field type (GRH
is a property of a discharge), S and normalisation
part of the statement. Abstract ambient/Jacobian
vocabulary; finite tables never define it.

```lean
/-- B2b-upper, per curve.  `fakeDimUpper` is kerDimUpper
    of the exported matrix (iso rows deleted);
    `kerPsiBound` is the named fake-to-true budget.
    Carrying this field makes the leaf conditional on
    the fake-to-true bridge at this budget; it asserts
    no exact Selmer dimension and no GRH. -/
structure FakeToTrueUpper (t fakeDimUpper kerPsiBound
    selmerDim : ℕ) where
  selmer_le : selmerDim ≤ fakeDimUpper + kerPsiBound

/-- B2b-exact: only where exact dim is consumed.
    Normalisation N0-N6 pinned in the leaf header;
    false as stated under a different normalisation. -/
structure FakeToTrueExact (t fakeDim kerPsiDim
    selmerDim : ℕ) where
  selmer_dim_eq : selmerDim = fakeDim + kerPsiDim

/-- B3, statement of record.  `rank` and `torsionDim`
    are independent parameters tied to the abstract
    Jacobian vocabulary, never defined from selmerDim
    (that would make the field vacuous). -/
structure RankLeSelmer (rank torsionDim selmerDim : ℕ)
    where
  rank_add_torsion_le : rank + torsionDim ≤ selmerDim
```

Decisions, not guesses to silently change at
transcription:

1. **ψ definition must be pinned before first
   instantiation.** Two sheets currently describe ψ
   differently under different assumption sets:
   reconstruction §4 has `ker ψ = 0` strictly weaker
   than `Cl_K[2] = 0` (ψ possibly injective on a
   nonzero class group), while the 4a audit (STATUS
   top fold) proves ψ = 0 by reciprocity + square
   identity **modulo B1/B2a identifications**, hence
   `kerPsiDim = dim Cl_S(K)[2] = δ_class`. Both can
   be right — 4a's ψ = 0 uses exactly the
   identifications B1/B2a owe — but a B2b field
   instantiated without recording which ψ, and
   under which identifications, is ambiguous between
   `kerPsiDim ≤ dim Cl_S[2]` and `kerPsiDim =
   δ_class`. The header records: ψ definition
   source, B1/B2a status assumed, S, N0–N6 values.
2. **Budget/bound parameters are explicit.** An
   `∃ kerPsiBound, …` field closes at any budget.
   Honest budgets are against `kerDimUpper`, never
   bare kerDim (C19/t16/t17 iso curves; B1 sheet §2.2
   honest-slack rule applies verbatim: B = threshold
   − kerDimUpper).
3. **`rank` is never defined from `selmerDim`.** The
   export carries `rank` as a numeral (C7: 1); if the
   leaf sets `rank := selmerDim` or transcribes both
   from one assertion, B3 is vacuous while looking
   proved. `rank_ge_one` (D0 non-torsion) is a
   separate field with separate provenance
   (cert_shape_mapping §4: hypothesis, not cert
   field); B3 alone gives no lower bound and no
   exact rank.
4. **Naming.** Canonical `fakeSelmerDim` (GEN) vs
   landed `fakeDim` (SEL, `h2_selmer_kernel_cert`
   and C7 JSON): rename on integration per
   cert_shape_mapping §1, one name per concept,
   never both as synonyms. Obligation rows 102/130
   are the same B2b content and 106/131 the same B3
   content; canonical rows 130/131 (obligations merge
   plan). Bare `fake_selmer` is banned where the
   Bruin–Stoll set or slice set could be meant
   (fake-selmer sheet §0/§6).
5. **B2b and B1-weak share the δ_class budget — do
   not double-count.** Under 4a, `kerPsiDim =
   δ_class` modulo B1/B2a, so the rank-bound close
   `kerDimUpper + δ_class ≤ t - 3` is one budget
   consumed by B1-weak + B2b-upper jointly, not two
   independent slacks. A leaf carrying both fields
   states the shared budget once. Conversely a
   δ_class ≤ B landing de-conditions neither σ
   (needs δ = 0 total / B1-strong) nor B3.

## 3. What discharges B2b, per route

1. **Certified `Cl_S(K)[2] = 0` (kerPsiDim = 0,
   unconditional).** Full `bnfcertify = 1` with
   trivial class group ⇒ ψ domain zero ⇒ B2b-exact
   at kerPsiDim = 0, modulo B1/B2a identification of
   fake itself. Landed: C7, t6, t8 (t4/t5
   certify-backed). This is the only unconditional
   B2b discharge on record. Note what it does not
   do: it does not prove B1/B2a, and the
   identification `dim ker M = dim Sel_fake` still
   rides on those rows.
2. **Quotient certify / certified class half.**
   `bnfcertify(bnf,1) = 1` giving certified
   `Cl_S[2]` (possibly nonzero, e.g. a certified
   order-2 class) discharges B2b-upper at
   `kerPsiBound = dim Cl_S[2]`, and B2b-exact only
   with the ψ = 0 identification (4a, modulo
   B1/B2a) or an explicit ψ computation. Unattempted
   where caps expired; longer runs are Jason
   machine-commitment decisions, never silently
   extended (C13 @3600s, t9–t12 @900s expiries stand).
3. **δ_class bound (B2b-upper only).** GS shaving or
   any `δ_class^hi ≤ B` bound discharges B2b-upper
   jointly with B1-weak (§2.5), conditional on
   unproved 2-tower finiteness if GS-sourced —
   hypothesis in the same sentence, conditional-
   permanent on current knowledge (B1 sheet §3.3).
   It never discharges B2b-exact and never touches σ.
4. **Explicit ψ / Cl_S[2] representatives
   (Bruin–Stoll completion).** Adding `Cl_S(K)[2]`
   representatives to the ambient (fake-selmer sheet
   §5 option (a), preferred) makes fake = true by
   construction: B2b-exact at kerPsiDim = 0 for the
   enlarged ambient, GRH label travelling with the
   class data. Iso-completion rows (C19/t16/t17) are
   a partial ALGEBRAIC-B2a-flagged version and do
   **not** discharge B2b; quote kerDimUpper.
5. **GRH-conditional trivial class group.** Computed
   `clgp` trivial under uncertified bnfinit gives
   kerPsiDim = 0 **modulo GRH**: B2b stays OPEN in
   obligations, GRH in the same sentence as any PASS
   claim. This is the current status at C13, C19,
   t10–t18 (t9 computed clgp [2]: kerPsiDim ≤
   dim Cl_S[2] ≤ 1 under computed data, GRH-labelled,
   S-killing uncomputed — not asserted as 0 or 1).

**B3 discharge:** none known. No Mathlib Jacobian /
descent API; formalising the 2-descent sequence is
library-scale, not an H2 leaf (wall2 design §1).
B3 is carried as a labelled field in every leaf
that consumes a rank bound, at B3-bound strength
with torsionDim recorded. Any future upstream
descent formalisation upgrades the field to a
theorem; until then a leaf without B3 in its
statement is claiming descent for free.

## 4. What does NOT discharge B2b or B3

- `decide` on the numerics (`1 = 1 + 0`, `1 ≤ 1` at
  C7): arithmetic instance, not the bridge
  (lts_selmer_cert_bridge §5).
- Finite Lean checks of exported tables, verifier
  PASS logs, cond1 = 1, σ rank gates: computed-span
  internal linear algebra; cond1's Stoll content is
  S1a, not a Selmer dimension proof.
- Computed `clgpOrder = 1` in an uncertified export
  quoted without GRH; neighbouring curves'
  discharges; nominal-slack arithmetic; bare kerDim
  where kerDimUpper is owed.
- Rank priors (cyclotomic τ(2t−1) − 1), point counts,
  Jacobian-order/torsion data: cross-checks and
  `rank_ge_one` provenance, never B3. Fake dims are
  not compared to rank priors directly
  (reconstruction §6).
- Immunity arguments: dead as a weakening of
  δ_class = 0 (4a/4b/4c); a `SigmaImmunity`-style
  field is legitimate only documented at δ_class = 0
  strength (STATUS top fold), i.e. it is route §3.1/3.2
  in other clothes, not a cheaper B2b discharge.

## 5. C7 calibration — what it does and does not measure

C7 is the calibration curve (lts_c7_calibration §0):
the only curve with unconditional Selmer data,
vacuous cond2, and a Stage-1 GateCert3 row. Export
values (`drafts/c7_selmer_export.json`, pre-v2 schema:
no kerDimUpper field, witness/primality fields still
present — calibration spec §3 fixes owed before
transcription): t = 7, fakeDim = 1, kerPsiDim = 0,
selmerDim = 1, rank = 1, ambientDim = 18,
localRows = 18 (square: 5 norm + 13 local rows),
isoUsed = 0, `bnfcertify = 1`, S_fin =
[2, 3, 17, 30337082355658157], normalisation
verbatim: odd-degree model X^2 = f(y); S-unit
ambient; D0 counted; torsion not subtracted.
Provenance flags already carry the labels this sheet
designs: `selmer_dim_eq THEORY-BRIDGE-B2b kerPsiDim=0
from Cl_S[2]=0; rank_le_selmer THEORY-BRIDGE-B3`.

Calibration instance, field by field:

- **B2b-exact at C7:** `selmerDim = 1 = 1 + 0`.
  Discharge route §3.1: h_K = 1 certified ⇒
  Cl_S[2] = 0 ⇒ ψ domain zero, kerPsiDim = 0 not
  via ψ computation (wall1 C7 pipeline §6). Slack:
  1 + 0 ≤ 4 = t − 3, margin 3. Finite layer proves
  dim ker M = 1 (rank M = 17, ker = ⟨d0⟩, one left-
  kernel dependency = reciprocity cross-check);
  B2b + B1/B2a identify that 1 with dim Sel.
- **B3 at C7:** `rank + torsionDim = 1 + 0 ≤ 1 =
  selmerDim`, tight. Exact rank 1 needs the separate
  `rank_ge_one` (D0 non-torsion anchor, d0 ≠ 0 in
  ker M) — B3 alone calibrates only the upper bound.
  torsionDim = 0 here is N3 (J(Q)[2] = 0, f
  irreducible), recorded, not defaulted.
- **Measured by C7:** field shapes instantiate;
  decide load (3 matrix identities, amb 18, ~2 KB F2
  data); header/provenance wording; assembly
  arithmetic `selmerDim ≤ t − 3 ∧ rank ≤ t − 3`
  (obligations row 133, pure arithmetic from B2b/B3
  fields once stated at consumed strength).
- **Not measured by C7 — do not extrapolate:**
  nonzero kerPsiDim path (ψ domain zero here; the
  ψ-definition ambiguity §2.1 is invisible at C7);
  iso-row handling (isoUsed = 0, kerDimUpper =
  kerDim); GRH labelling (unconditional here);
  δ_class budget consumption (budget unused, slack
  3 idle); torsionDim ≠ 0; 56×56 decide timing (t16,
  timed separately); any discharge of B1/B2a/B3
  theory. A green C7 file with B2b/B3 carried as
  labelled hypotheses is the honest calibration
  outcome; presenting it as C7/H3 closed is a spec
  violation (calibration spec §0/§6 do-not-write
  list applies verbatim).

## 6. Per-curve status at writing (2026-12-20)

- **B2b-exact discharged at kerPsiDim = 0
  (unconditional, modulo B1/B2a):** C7, t6, t8;
  t4/t5 certify-backed. t6 zero slack (kerDim 3 =
  t − 3) makes its certify load-bearing.
- **B2b-upper: no GRH curve discharged.** kerPsiDim
  = δ_class (modulo B1/B2a, 4a) unbounded everywhere;
  honest budgets B: t9 = 2, t12 = 2, t11 = 4, t18 = 4,
  t10 = 5, t14 = 5, t15 = 7, t17 = 7, t16 = 8,
  C13 = 8, C19 = 9 (B1 sheet §5). Computed clgp
  trivial GRH-conditional except t9 [2] (§3.5).
  t9 additionally cond1 = 0-blocked on the σ route
  regardless of B2b.
- **B3: OPEN per curve, all curves including C7.**
  Carried labelled at B3-bound strength; no discharge
  route (§3). First consumer: C7 calibration leaf
  statement naming B2b-exact + B3 + B1/B2a explicitly,
  per calibration spec §2.7.

## 7. Acceptance for a B2b/B3 claim

Claim sentence names: curve, strength (upper/exact;
bound/exact-seq), fakeDimUpper vs kerDim, kerPsi
budget vs honest B, S, N0–N6 normalisation, ψ
definition source and B1/B2a status assumed,
torsionDim value and its provenance, route (§3.1–3.5
for B2b; labelled-field for B3), and every conditional
hypothesis (GRH, 2-tower finiteness, iso/[269] flags)
in the same sentence. STATUS/OBLIGATIONS updated in
the swarm that lands it, rows 130/131 split by
strength and curve, never wholesale. A B2b claim
without strength/budget, or a B3 claim without
torsionDim, is a ceiling-drop defect and reverts to
labelled/OPEN on sight.

## Friction footer

- Trouble: B2b landed in Lean as one equality field
  (`selmer_dim_eq`) although the rank route consumes
  only an upper bound and the equality is the form
  that breaks under normalisation mismatch (row
  102); ψ is described with two different behaviours
  in reconstruction §4 vs the 4a audit, and C7 —
  the calibration curve — cannot distinguish them
  because its ψ domain is zero; B3's landed form
  drops torsionDim silently and its C7 instance
  `1 ≤ 1` invites decide-filling; δ_class is one
  budget shared by B1-weak and B2b-upper but is
  quoted in both sheets' slacks as if independent.
- Rule: every B2b mention names strength
  (upper/exact), curve, S, normalisation, ψ source,
  and budget vs honest B in the same sentence; every
  B3 mention names torsionDim; field shapes above
  (upper/exact split, torsion parameter, rank never
  defined from selmerDim, no GRH in type) are the
  shapes to instantiate or explicitly supersede in
  writing before first use; shared δ_class budget
  stated once per leaf.
- Expected effect: δ_class or quotient-certify
  landings discharge B2b-upper without being quoted
  as exact Selmer dims or σ de-conditioning; C7
  calibration measures shapes/decides without
  certifying the nonzero-kerPsi, iso, or GRH paths
  it never exercises; no leaf claims descent (B3)
  or fake-to-true (B2b) for free via numeric decide.
- Guessed: Lean vocabulary names
  (`FakeToTrueUpper/Exact`, `RankLeSelmer`), whether
  B3-bound should be a separate structure or a
  corollary of the exact-seq form at transcription
  time, and which consumer instantiates B2b-upper
  first (rank-bound leaf vs φ prototype). Not
  guessed: strengths, budgets, C7 values, discharge
  routes, and ceilings, all read from the sheets and
  export cited above.
