# swarm116 — C19 verifier recompute + sensitive-mutation spec

Date: 2026-12-21. Light audit per `swarm116_c19_iso_step0.md`
(pricing Step 0, second half). Read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. H2 OPEN; GRH=1,
`delta_paid=0`, `closes=0` unchanged; iso not discharged.

## 0. Verdict

Step 0's recomputation is **confirmed independently** (§1), but
its two suggested verifier mutations are **not sensitive to the
new check** and must not be landed as written (§3.1). The patch
below (§2) plus mutations M1–M3 (§3.2) are the landable spec:
M1/M3 pass the current verifier with `errors=[]` (demonstrated)
and can only be caught by the new code.

## 1. Recomputation confirmed (timeout 300, <1s, pure Python)

Input `drafts/c19_selmer_export.json`, 134399 bytes, sha256
`af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`
(= pin). Using the verifier's own `rank_f2`/`matmul_f2`
(`drafts/generic_selmer_verifier.py` ll.148–176) on the pinned
bytes: `ambientDim=52`, `kerDim=6`, `isoUsed=1`,
`kerDimUpper=7`, field `kerDimNoIsoRows=6`; exactly one iso
witness, index 17 (0-based, v=2) → matrix row 25 (0-based) /
26 (1-based), label `loc2_18`, via row offset `1+|S|=8`
(exporter `c19_exporter_port.gp` ll.1079, 1172–1182).

- rank(M) = 46, ker = 6; rank(M minus `loc2_18`) = 46,
  **kerDimNoIsoRows recomputed = 52−46 = 6 = field** ✓
- Step-0 19-row XOR dependence of `loc2_18` re-verified by
  direct XOR; `M·K=0`, `M_noiso·K=0`, rank(K)=6,
  `basisLeftInv·K=I₆` (K=`kernelBasis`), so
  ker(M_noiso)=ker(M)=span(K).
- Essential non-iso rows (deletion drops rank 46→45): exactly
  the 14 of Step 0 (8 norm + `loc2_4, loc2_5, loc2_8,
  loc2_15, loc3_1, loc3_2`); iso-flip detecting columns
  exactly 0–18 (= nonzero rows of K), 19/52.

So quote s≤6, s∈{5,6} per pricing; exactness s=6 vs 5 and the
missing true v=2 row (span 17/18) remain open.

Current verifier gap, exact: `generic_selmer_verifier.py`
ll.984–991 only range-checks
`kerDim ≤ kerDimNoIsoRows ≤ kerDimUpper`; it never deletes iso
rows or recomputes the rank. Demonstrated consequence: C19
field mutated 6→7 (still in [6,7]) verifies with `errors=[]`
today. `kerDimNoIsoRows` is therefore still exporter-asserted
until §2 lands.

## 2. Patch spec for `drafts/generic_selmer_verifier.py` (main lands)

Insert in `verify()`, in the iso-bookkeeping block (after
ll.961–993, where `fam_counts` is known; `M`, `okM`, `labels`,
`primes`, `spans`, `ambient`, `ker` already in scope). No new
imports; reuse `rank_f2`.

1. **Mapping precondition (new, load-bearing).** The
   witness→row map `row = (1+len(primes)) + witness_index`
   assumes witnesses are grouped by place in `descentPrimes`
   order, matching `rowLabels` (ll.703–708). The verifier does
   not currently enforce witness order (only per-place counts,
   ll.948–950). Add, whenever `kerDimNoIsoRows` is present or
   any iso witness exists:
   `[w.get("v") for w in wit] == [p for p in primes
   for _ in range(spans[str(p)])]`, else error
   `"localWitnesses not grouped by descentPrimes order: "
   "witness->row mapping undefined, kerDimNoIsoRows not "
   "recomputable"`. Regression-safe: all 20 repo JSONs with
   `localWitnesses`+`descentPrimes` are grouped (checked
   2026-12-21), incl. C13/C19/t16/t17 below.
2. **Recompute.** `iso_rows = [1+len(primes)+i for i,w in
   enumerate(wit) if w.get("family")=="iso"]`;
   `keep = [i for i in range(ambient) if i not in iso_rows]`;
   only if `okM` and precondition holds:
   `ker_no_iso_recomp = ambient - rank_f2([M[i] for i in keep])`.
   (Guard: if `okM` false or order broken, skip recompute —
   the shape/order error already fired; do not crash on
   malformed M, matching existing style.)
3. **Note line always** (gate asserts print gated quantities,
   per header friction rule ll.132–140):
   `rep.note(f"kerDimNoIsoRows recomputed={ker_no_iso_recomp} "
   f"field={ker_no_iso!r} isoRows={[labels[i] for i in iso_rows]} "
   f"rankNoIso={ambient-ker_no_iso_recomp}")`.
4. **Equality, not range.** If field present:
   `rep.check(ker_no_iso == ker_no_iso_recomp,
   f"kerDimNoIsoRows: field {ker_no_iso!r} != recomputed "
   f"ambientDim-rank(M minus iso rows)={ker_no_iso_recomp}")`.
   Keep the existing range check (cheap, catches
   `kerDimUpper` inconsistency first). If field absent but iso
   witnesses exist: warn, do not error (back-compat, §4):
   `"iso witnesses present but kerDimNoIsoRows absent; "
   "recomputed value in note line, quote that, not kerDimUpper
   arithmetic"`.
5. **Header doc** ll.50–53: replace "cross-checked when
   present" with "kerDimNoIsoRows recomputed from localMatrix
   minus iso-labelled rows and required equal when present".
   Append friction entry naming M1 (below) as the regression
   pin. Do not touch `verify_t16_v4.py`/`verify_t17_v4.py`
   forks in the same edit — they carry the identical
   range-check-only gap (ll.1002–1009 / 1027–1034); main
   decides fork sync separately, flagged here so it is not
   silently assumed fixed.

Expected note values on current artefacts (recomputed here):
C19 `recomputed=6 field=6 isoRows=['loc2_18'] rankNoIso=46`;
C13 (`c13_selmer_export.json`, isoUsed=0) `2/2, isoRows=[],
rankNoIso=43`; t16 v3 / t17 v3 (isoUsed=2, field absent →
warning path) recomputed 3 (`loc2_14,loc2_15`, rankNoIso=53,
ambient 56, ker 3) and 5 (`loc2_15,loc2_16`, rankNoIso=26,
ambient 31, ker 5) respectively. Note t16/t17 recomputed =
kerDim too — recorded as regression values only; no s-quote
for those slices is authorised by this note.

## 3. Mutations

### 3.1 Step-0 suggestions: rejected as verifier mutations

- **Flip one iso-row entry** (even at a detecting column
  0–18): the iso row is *deleted* before the new rank, so
  `ker_no_iso_recomp` is invariant by construction. At C19
  col 0 it moves rank(M) 46→47; on the synthetic fixture
  (below) col 0 leaves rank(M)=6 and is caught only by
  pre-existing `M·d0` / identity-1 / identity-3 errors
  (demonstrated). Either way it passes/fails identically with
  the new check absent — vacuous as a regression test for §2.
  Keep it, if at all, as a full-matrix mutation, labelled as
  testing pre-existing checks.
- **Delete a certified (essential) row from the export:**
  breaks matrix shape, `rowLabels`, row budget and identities
  — caught by pre-existing checks, isolates nothing. As a
  helper-level rank test it is a tautology. Rejected.
- Also rejected after measurement: swapping C19 witnesses
  16↔17 (iso label moves to `loc2_17`) leaves rank_noiso=46,
  ker=6 — insensitive at C19, detects nothing.

General rule (Step 0's friction, sharpened): a mutation for
check X must (a) change the quantity X recomputes, and
(b) assert X's specific error substring — existing
`fam_mutated` (ll.1202–1205) asserts only `bool(errors)`,
which any pre-existing check can satisfy. Add a
`fam_mutated_msg(name, fn, substring)` helper for M1–M3.

### 3.2 Landable mutations (synthetic `fam_export`, ll.1163–1183)

Fixture facts (measured): ambient 8, ker 2, iso witness index
4 (v=3) → row 7 `loc3_1` = e₇, rank(M)=6, rank_noiso=5,
field `kerDimNoIsoRows=3` (iso row essential: 3=ker+1, the
opposite regime from C19 — good, both regimes then covered:
fixture 3>ker, C19 6=ker).

- **M1 (isolating, field-in-range):**
  `kerDimNoIsoRows 3→2`. In range [2,3]; current verifier:
  `errors=[]` (demonstrated; C19 analogue 6→7 likewise).
  After §2: exactly the §2.4 equality error; assert substring
  `"kerDimNoIsoRows: field 2 != recomputed"`. This replaces
  ll.1246–1247's out-of-range-only mutation (keep that too).
- **M2 (row-sensitive):** flip essential non-iso row
  `norm_3` (row 2) col 2, 1→0. rank_noiso 5→4,
  recomputed ker 3→4 ≠ field 3. Pre-existing errors also fire
  (rank(M) 6→5, identity 3 — demonstrated), so assert
  substring `"kerDimNoIsoRows: field 3 != recomputed
  ambientDim-rank(M minus iso rows)=4"`, not mere failure.
  (C19 analogue if a data-level test is ever wanted: flip
  `loc3_1` col 21 or `loc3_2` col 21/22 — the only
  essential-row single flips measured to drop rank_noiso
  46→45; flips in the 8 norm rows and `loc2_4/5/8/15` never
  drop it. Do not guess a site.)
- **M3 (mapping precondition):** swap witnesses 3↔4
  (v=2 point ↔ v=3 iso). Per-place counts and family checks
  still pass; current verifier `errors=[]` (demonstrated).
  After §2.1: assert substring `"witness->row mapping
  undefined"`.

## 4. Acceptance for the landing edit (main, light)

```
timeout 300 python3 drafts/generic_selmer_verifier.py --self-test
timeout 300 python3 drafts/generic_selmer_verifier.py drafts/c19_selmer_export.json
timeout 300 python3 drafts/generic_selmer_verifier.py drafts/c13_selmer_export.json
timeout 300 python3 drafts/generic_selmer_verifier.py drafts/t16_selmer_fast_v3.json drafts/t17_selmer_fast_v3.json
```
Require: self-test PASS incl. M1–M3 substring asserts; C19
note line exactly as §2 with 0 errors (ALGEBRAIC-B2a warning
remains — recompute does not discharge iso); C13 0 errors;
t16/t17 0 errors + absent-field warning + §2 note values.
Any other outcome = patch bug or exporter drift; stop, do not
edit pins/fields to fit. Landing §2 makes `kerDimNoIsoRows=6`
verifier-recomputed and the s∈{5,6} quote fully backed; it
changes no GRH/delta/closes label and authorises no cap/slot
(cap400 decision still Jason/main per pricing §5).

RESULT swarm116_c19_verifier_mutation_spec recompute_confirmed=kerDimNoIsoRows6_rank46of52_iso_loc2_18_dep19xor_kernel_unchanged verifier_gap=range_check_only_ll984_991_field6to7_passes_today patch=witness_order_precondition_plus_rank_M_minus_iso_rows_equality_plus_note_line_plus_absent_field_warn step0_mutations_rejected=flip_iso_row_invariant_under_deletion,delete_essential_row_preexisting_checks,swap_wit16_17_insensitive mutations_M1_field3to2_isolating_errors_empty_today M2_flip_norm3_col2_ranknoiso5to4_substring_assert M3_swap_wit3_4_mapping_undefined_errors_empty_today regression=C19_6_C13_2_t16_3_t17_5 forks_t16t17_gap_flagged_not_synced iso_discharged=0 verifier_edited=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: witness→row mapping is nowhere stated in the
  verifier (order assumption implicit in exporter + rowLabels);
  had to survey all 20 witness-bearing JSONs to confirm the
  grouped-order precondition is regression-safe before
  specifying it as an error.
- Guessed: nothing numerical — every rank/mutation outcome
  above was measured on the pinned C19 bytes or the actual
  synthetic fixture via the verifier's own functions. The
  absent-field warn-not-error choice is a judgement
  (back-compat for t16/t17 v3), flagged for main.
- Rule that would help: every new verifier check lands with
  an isolating mutation that passes the old verifier
  (`errors=[]` demonstrated pre-patch) and asserts the new
  error substring — measure: next verifier patch names its
  M1-style mutation and its pre-patch pass in the commit/note.
