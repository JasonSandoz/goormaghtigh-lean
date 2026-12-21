# Coleman membership promotion — t8 Stage-1 row + cond2 → true-Ann-on-slice

Date: 2026-12-20. H2 swarm19 10/10, this file only. No Lean,
no git, no heavy CAS by author (read/grep/light python
recomputation of exported integers only); nothing
committed/pushed/submitted. H2 remains OPEN; t8 is not
closed. This sheet is the exact promotion argument and Lean
instantiation plan now that both halves exist for t8; it
discharges no identification gate by itself.

## 0. Landed inputs (quote with labels, do not upgrade)

**Row half — Stage-1, necessary-not-sufficient.**
`drafts/coleman_t8_p3_logD0_export_v2.json`
(sha256 `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`),
schema `coleman_d0/v2`, t=8, p=3, g=7, Branch A,
slice `y = 0 mod 12`, model `W^2 = g_8(y) = 4*R_16(y)-3`,
`W=2x+1`, basis `omega_j = y^j dy/W, j=0..13`,
holomorphic = first 7. Export RESULT
(`coleman_t8_p3_export_20261220.log`): `exit=0
gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
prec=10 guard_prec=15 stable=1 ortho=1 elapsed=29.08`,
EXIT:0. Validator `--strict` EXIT:0, exact PASS string
`PASS: gate certified on named row; FULL_STAGE1_EXPORT
shape (Stage-1 until membership promotion)`
(`coleman_t8_p3_validate_20261220.log`); gate recomputed
α₀-unit/c_e polygon (never j0), `alpha0_mod3=1`,
`PASS_ALPHA0_UNIT`, winner_e=1.
Named row: `alpha_hol = [1,0,0,0,0,0,0]`,
`alpha_full = [1,0,…,0,19980]` (length 14, combo = basis
row 0 alone, normalised α₀=1 mod 3), `c0 = {}` (known-disk
route, no c0 owed), `gate_disks =
[known_y0_W1, known_y0_W-1]`, guard hol row unchanged
mod 3^10. `kernel_dim=13 = 2g−1` is the D0-log kernel
dimension — **not** Selmer kerDim 3; conflating them voids
every sentence below. `membership` field still reads
Stage-1; that string is correct until §3 acceptance.

**Membership half — cond2 finite layer discharged,
identification labelled.** t8 Selmer v3
(`t8_selmer_fast_v3.json`, sha256 `24c65626…f781`):
kerDim=3 < thr=5, slack 2, kerDimUpper=3, isoUsed=0,
depUsed=0, localDim=17, σ 17×3 (s=kerDim=3),
kerSigmaDim=0, cond1 true, d0Coords `[1,0,1]`,
**unconditional** (certifyMode=2/certifyResult=1,
`pari_20261219_t8_certify.log`; never source
unconditionality to the halving log's `GRH=unknown` tag).
Cond2 prod N=1280/1290, depth=4, |Y|=4, constancy mod4,
disk `0 mod 4`, Q-verifier `ok=1 VERIFY_EXIT:0`
(`stoll_q_t8_verify.log`, export sha256 `fca3a3c1…fb9`).
Lean finite layer EXIT:0 + axiom gate EXIT:0
(`check_20261220_cond2_bridge_t6t8.log`,
`check_20261220_cond2_t6t8_axioms.log`):
`GoormaghtighH2StollCond2.cond2_t8` (Y ∩ im σ ⊆ π₂(Γ))
and `cond2_t8_excluded` are **propext-only** (never quote
axiom-free); shape/cond1/ker-triviality/sigmaD0/im-enum
axiom-free. Diag N=1400 is pricing history, quote prod
only.

**Bridge shape in hand.** `h2_coleman_branchA_p3_bridge.lean`
checked EXIT:0 (`check_20261219_coleman_branchA_p3_bridge.log`,
48s): `CurveSolA3` (y>2000, y%12=0, 3∤t), two known disks
zeroZero/zeroNegOne, `series_ne_zero_known3` proved,
assembly `no_curve_solA3_t8` modulo labelled fields
C1 `annihilator_vanishes`, C2 `series_tail_bounds`
(tail = (y·3)·K), C3 `diskOf_spec`. §4 lists two shape
mismatches that block naive instantiation with the t8 data.

## 1. What promotion means here (and what it does not)

Promotion is **not** "Stage-1 row + cond2 PASS ⇒ true
annihilator" as a slogan. The claim to earn, exactly:

> There is an exact 3-adic differential α on C₈, with
> holomorphic part ω₀ (α_hol = [1,0,…,0] exactly, not
> mod 3^10) and ⟨α, log D0⟩ = 0 exactly, such that for
> every rational point P in the Branch A slice y≡0 mod 12,
> F_α(P) = 0 — because Stoll cond1+cond2 force
> i(P) ∈ Γ̄, Γ=⟨D0⟩, and α kills log D0.

That is true-Ann-**on-the-slice** via Route A (Stoll).
It does not assert α annihilates all of J(ℚ) (no MW
generators, no rank claim, no saturation index — a draft
needing one has left the Stoll route), does not close t8
until shape C2/C3 + Lean instantiation also land, and
carries labels S1a+S1b+S1c forever in the fused field's
doc comment (t8: no GRH, no iso, no depUsed label — the
cleanest label set on Branch A, which is why t8 goes
first; do not import t6's depUsed=1 or C13's GRH here).

## 2. Promotion chain, in order (no step consumes a later one)

1. **Gate-0 pins for t8 (paper, blocking).** Record in the
   instantiation header + OBLIGATIONS row: curve/slice/
   disks as §0; Stoll disk X: y≡0 mod 4 with slice⊆X
   (y≡0 mod 12 ⇒ y≡0 mod 4) written out; Coleman disks
   exactly the two known y≡0 mod 3 disks (y=1 pair and
   y=2 ramified disk are slice-disjoint — export
   `gate_disks_reason`, #C₈(𝔽₃) affine=5 checksum);
   **full-row pin**: α is the length-14 row, GateCert/
   bridge length-7 row is its holomorphic truncation,
   orthogonality lives in the full row (§4.1);
   **basis-factor pin**: `alpha_full` coordinates are
   already in the ω_j basis and `basis_factor`
   ([1/8192,…,8192], all 3-adic units) must not be
   re-applied — author verified raw dot
   ⟨alpha_full, D0_log_row_mod⟩ ≡ 0 mod 3^10 while
   basis-factor-weighted dots do not vanish; exporter-code
   audit must confirm this reading before transcription,
   since the validator does not check the length-14
   [num,den] `basis_factor` shape (gate audit §1.3);
   **proxy pin**: one normalisation for shape+vanishes,
   F_α(P)=⟨α, log[P−∞]⟩, basepoint identity F_α=0 at
   both known centres via [P−∞]=±D0.
2. **Exact α lift (precision → exactness).** One equation
   ⟨α, log D0⟩=0 over ℚ₃, pivot column 13:
   `D0_log_row_mod[13]=44465`, ¬3∣44465 (unit shadow);
   `D0_log_row_mod[0]=40554`, v₃=3; scaling exponent 1 /
   min valuation −1 cancels in the ratio. Hence exact
   α = ω₀ + c·ω₁₃ with c = −L₀/L₁₃ ∈ ℚ₃ uniquely
   determined by the α₀=1 normalisation, v₃(c)=3, and
   finite shadow c ≡ 19980 (mod 3^10), i.e.
   40554 + 19980·44465 ≡ 0 (mod 3^10) — author-recomputed
   from the JSON, to become a Lean `decide +kernel` lemma
   (§4.3). Crucially α_hol = [1,0,…,0] **exactly**
   regardless of c, because ω₁₃ is non-holomorphic: the
   α₀-unit gate (α₀=1) is an exact statement, not a
   mod-3^10 approximation. Pivot-unit failure route is
   pre-registered and not triggered here; if the
   basis-factor audit (step 1) changes the pivot reading,
   STOP and re-choose the combo — never lower precision
   claims silently.
3. **Cond1/cond2 consumption (Gate T + S1a + S1b).**
   Finite evidence: `cond1_t8`/`ker_sigma_t8_trivial`
   (ker σ trivial at s=3 — injective case, not
   ker σ=⟨d0⟩), `sigmaD0_t8_eq`, `cond2_t8` +
   `cond2_t8_excluded` over the full im-σ enumeration,
   Gate T hash chain (§0 shas; q-export
   `selmer_json_sha256` must equal the v3 hash halving
   consumed). Labelled theory: S1a (exported σ is Stoll's
   σ, δ₂/B2a coordinates, ambient ⊇ Sel⁽²⁾ exhaustive —
   unconditional at t8, isoUsed=0 so no ISO-ROW-OPEN),
   S1b (qSet ⊇ q(i(X)+Γ): halving completeness depth 4<40,
   N=1280/1290 stability, Cor 3.2 constancy mod4 —
   verifier PASS does not check constancy; say so).
   RESULT lines alone never feed this step; verifier
   `ok=1` with saved log does.
4. **S1c + saturation ⇒ vanishing.** Stoll Thm 2.1
   (exact form cited; torsion-Γ form inapplicable):
   cond1+cond2 ⇒ i(P) ∈ Γ̄ for slice points. Then
   ∃n≠0, m: n·i(P)=m·D0; apply log (torsion kernel),
   pair with α, use step 2 + basepoint identity:
   n·F_α(P)=0, n≠0, char 0 ⇒ F_α(P)=0. This is the
   membership promotion proper: the Stage-1 row, exact-
   lifted, vanishes on the slice. No generator search
   (Route B) is staffed — Route A has not failed.
5. **Shape on both disks (C2/C3 side).** One row gates
   both known disks simultaneously (α₀=1 unit; per-disk
   c₁=±α₀=±1, sign per centre 2x+1=±1 — sign pin is
   theory, `lead_spec` only needs ¬3∣c₁ so a sign flip
   cannot silently void the finite check, but the header
   must state which sign was asserted where). c₀=0
   exactly at both centres. C2 tail=(y·3)·K and series
   identification remain labelled theory (no Mathlib
   Coleman library); Sage numerics are not a shape
   discharge. C3: shrink to proved lemma if possible
   (y%12=0 ⇒ 3∣y already `three_dvd_y_of_sol`; x%3∈{0,2}
   from equation mod 3) — else labelled field, either
   way an OBLIGATIONS row.

Acceptance for "t8 promotion done": steps 1–5 written
with labels, §4 Lean instantiation checked EXIT:0 by
main (serialized) with axiom scratch standard-only, and
docs updated same turn. Anything less is quoted as
"t8 Stage-1 D0 row (α₀-unit, prec 10/guard 15 stable) +
cond2 finite layer EXIT:0; promotion gates S1a/S1b/S1c +
exact lift + shape/vanishes open" — never "t8 closed",
never "true-Ann" unqualified, never a % bump from this
sheet.

## 3. Failure routing (pre-registered)

- Basis-factor/pivot audit contradicts step 1/2 reading ⇒
  exporter fix + fresh export slot under new name; do not
  hand-edit JSON, do not patch the row in Lean.
- Exact-lift writeup finds L₁₃ not a unit after correct
  scaling ⇒ re-choose gate combo from the 13-row kernel
  basis (α₀ pass rows=1, so expect Route: polygon rows →
  subdisk → backup prime, per `coleman_branchA_next.md`
  §3); cond2 half is unaffected and stays banked.
- S1a/S1b audit finds ambient/local-row defect ⇒ label
  travels, promotion pauses at that gate; finite layers
  (cond2 bridge, Stage-1 export) remain valid as finite
  data. Enlarging Γ restates S1c + orthogonality target
  before any consumption.
- Lean finite layer fails `decide +kernel` on transcribed
  data ⇒ transcription/generator bug until proved
  otherwise; regenerate, never hand-merge lists.

## 4. Lean instantiation plan (main agent, serialized)

### 4.1 Shape mismatches to resolve first (do not paper over)

1. **Log-cert truncation.** `ColemanLogCertA3` demands
   `logMatrix` rows of length g=7 with
   3^prec ∣ dot a gen for length-7 annihilator rows.
   The t8 orthogonality is length-14:
   ⟨[1,0,…,0,19980], D0_log_row_mod⟩ ≡ 0 mod 3^10,
   whereas the holomorphic truncation dot is
   40554 ≢ 0 mod 3^10. Instantiating `logs` with the
   truncated D0 row **fails**; instantiating with
   `genCount=0`/empty matrix passes vacuously and
   destroys provenance. Forbidden: vacuous fill.
   Fix (pick one, record in header): (a) amend bridge
   with a full-row log cert (rows length 2g, annihilator
   full rows carried beside hol truncations), or
   (b) keep bridge untouched and put the finite ortho
   shadow as standalone theorems in the t8 file,
   consumed only by the fused vanishes field's doc
   comment. Recommendation: (b) for t8 (no checked-file
   edit, fastest serialized check), (a) only when ≥3
   curves need the same shape.
2. **Two-row/rank shape.** `AnnihilatorCertA3.rows_card`
   + `no_curve_solA3_t8 (hrank : rank+2 ≤ 7)` want two
   independent rows and a rank bound. Stage-1 supplies
   one named row; kerDim=3 does not by itself give
   rank≤5 in-Lean (that is descent theory, OBLIGATIONS
   row 49 — do not silently substitute). Options:
   (a) single-row fused cert for t8 (rank dropped,
   GateCert3 precedent: one α₀-unit row + vanishes +
   shape excludes the slice; assembly reuses
   `series_ne_zero_known3`), recommended; or
   (b) second row = kernel basis row 1
   (hol e₁, full e₁+23328·e₁₃; minor cols (0,1) det=1,
   ¬3∣det finite-checkable), which promotes by the
   identical §2 chain (any exact D0-orthogonal row
   vanishes on the slice) — but then C1 must be asserted
   for **both** rows and hrank still needs a labelled
   rank field. (b) buys nothing mathematically; staff
   only if assembly wiring already consumes the two-row
   shape.

### 4.2 File and structure (proposed, not created here)

`drafts/h2_coleman_t8_promotion.lean.txt` → main copies
to root name only at check time. Imports: minimal only
(never `import Mathlib` wholesale); reuse bridge
definitions by the repo's existing mechanism — main
confirms whether root bridge/cond2 files are importable
modules or standalone, and records it in the header
before staffing (cond2 bridge is Prelude-only,
namespace `GoormaghtighH2StollCond2`; referencing
`cond2_t8` cross-file is a build-mechanism question, not
to be discovered mid-check). Contents, in order:

1. Header: §0 pins/shas/labels verbatim, Stage-1 vs
   promotion status, what is finite vs labelled.
2. Generator-transcribed data (never hand-copied;
   generator script + refuse-to-emit asserts in the
   cond2-bridge style, regeneration byte-identical):
   `alphaFull8`, `alphaHol8`, `d0LogRow8`, pivot index
   13, prec=10. Kernel basis (13×14) transcribed only
   if option 4.1.2(b) or ortho-of-basis is claimed.
3. Finite lemmas, `decide +kernel`, no `native_decide`:
   `alphaHol8_eq`, `ortho_mod_3pow10`
   (dot ≡ 0 mod 59049), `pivot_unit` (¬3∣44465),
   `alpha0_unit` (¬3∣1), `lead_zeroZero`/`lead_zeroNegOne`
   coeffs [0,1]/[0,−1] satisfying `lead_spec` shape,
   minor det if 4.1.2(b). Axioms scratch: standard only
   (propext/Classical/Quot as applicable; cond2_t8's
   propext label inherited if consumed, stated).
4. Fused labelled field
   `annihilator_vanishes_of_stoll_t8`: one field, doc
   comment citing §2 steps 2–4 (exact lift, S1a/S1b/S1c,
   Γ=⟨D0⟩, saturation⇒vanishing, cond2 tag q_computed,
   unconditional-via-certify, isoUsed=0/depUsed=0),
   consuming finite lemmas above + `cond2_t8` evidence
   shape. Never a vacuous `Prop` field, never
   sorry/axiom; per-field OBLIGATIONS rows created at
   structure creation (C1-fused, C2, C3-or-lemma).
5. Assembly corollary: `CurveSolA3 8 → False` modulo
   the labelled fields, via `series_ne_zero_known3`
   (single-row route) or `no_curve_solA3_t8`
   (two-row route). Wiring into `curve_A` dispatch is
   a separate last gate with rows 47/49 — not this file.

### 4.3 Slot order

1. Light/paper: §2 step 1–2 audit (basis-factor reading
   against exporter code; exact-lift writeup) — no CAS.
2. Light/code: transcription generator + finite-layer
   draft (§4.2.2–3), self-simulated in Python like the
   cond2 generator before any Lean slot is consumed.
3. Main serialized Lean check (one at a time, memory
   pre-flight, `free -h` sane): finite layer first,
   EXIT:0 + axioms log; failure routing §3.
4. Fused field + assembly corollary added, second
   serialized check; OBLIGATIONS/STATUS/plan/README/
   agents.md updated same turn; nothing committed/
   pushed/submitted without Jason approval.
5. Then template t6 p5 (multi-disk, ramified y≡1 disk,
   c0 owed, depUsed=1 label) and C7 calibration only
   where disk/evidence shape genuinely matches — t8's
   known-pair/no-c0 shape does not transfer by copy.

## Friction footer

- Friction: both halves landing (Stage-1 export +
  cond2 bridge) makes "promote t8" sound like a wiring
  exercise, but the checked Branch A bridge cannot be
  instantiated with the landed data as-is: its log cert
  is length-g while orthogonality is length-2g
  (truncated dot 40554 ≢ 0 mod 3^10), and its two-row/
  rank shape wants inputs Stage-1 + kerDim do not
  supply. The vacuous fills (empty logMatrix, invented
  second row without C1, kerDim-as-rank) all typecheck
  or nearly so — exactly the silent non-proof class.
  Rule: every promotion/instantiation brief first
  dot-checks the exported row against the target
  structure's finite fields at the exported precision
  (light python, quoted numbers) and lists shape
  mismatches before proposing file contents; a field
  that can only be filled vacuously is a structure
  amendment decision for main, never a fill.
  Expected effect: mismatch found in the brief, not in
  the serialized Lean slot.
- Friction: status_2217 still says Coleman t8 slot
  "launched, result pending, no claim" while the export
  + validator logs on disk show EXIT:0 PASS — a brief
  staffed from the status sheet alone would re-queue a
  landed slot or under-quote the row half. Rule:
  promotion briefs pin input state from the RESULT/
  validator logs + sha256 of the JSON itself, and flag
  status-sheet lag in §0 rather than inheriting it.
  Expected effect: no re-run of landed CAS; quote
  strength follows logs, not sheet recency.
- Guessed: basis-factor reading (raw alpha_full already
  in ω basis — inferred from raw-dot vanishing, exporter
  code not audited by author; hence §2 step 1 audit
  gate), c₁ signs ±1 per disk (theory pin, finite check
  sign-insensitive), and single-row fused cert as the
  recommended shape (judgement vs two-row bridge reuse;
  main decides at staffing).
