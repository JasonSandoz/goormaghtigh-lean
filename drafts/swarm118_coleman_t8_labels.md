# swarm118 lane5 — Coleman t8 labels_missing=11: source/readiness

Write-early sheet; this file is the only write. No Lean/GHA/git/CAS,
no gen-file edit. H2 OPEN, `true_ann=0`, promotions=0, t8 not
closed, nothing uploadable.

## Verdict (read first)

**READY-TO-ADOPT (default combination only); NOT fused-ready.**
No label is missing text, numerals, or a named source artefact.
The blocker is not drafting — it is main's adopt/edit/STOP act,
which has not happened: re-verified this slot,
`drafts/gen_t8_promotion.py:150-164` still holds exactly the 11
`None`s in order below, and `OBLIGATIONS.md` still has no
`annihilator_vanishes_of_stoll_t8` / `p0_gate_t8` / §12 rows
(grep empty). Hence `labels_missing=11`, `lean_fused_ready=0`
still, by direct read (light check not re-run this lane).

Executable path is the single default combination — adopt-as-is,
no key rename, no non-verbatim label edit, rKnown/coeffVal
deferred to emission (row 98 owed then) — via
`drafts/swarm117_coleman_adoption_package.md` steps 0–9 with
corrections A+B from `drafts/swarm117_coleman_corrections_ab.md`
applied to the fixes sheet first (reviewed PASS,
`drafts/swarm117_coleman_ab_review.md`: "main-ready for the
default combination only … No new drafting lane"). Any
non-default choice (split L1-B, fold L3 into L1, drop row 96/97
to decisions-only, row-98-now, rename any gen key, edit any
label text beyond partner-paired row wording) ⇒ STOP whole
package, re-issue; do not improvise at paste time.

Adoption flips presence only (`labels_missing 11→0`,
`lean_fused_ready 0→1`; `missing_main_labels()` counts
non-`None`, does not check correctness). It emits nothing:
`emit_fused()` still refuses unconditionally
(`gen_t8_promotion.py:543-564`), and fused emission, serialized
Lean check, axioms, mutations remain owed in that order.
Ceiling after a clean flip, whole: C1-slice vanishing at t8
(y=0 mod 12) modulo rows 87–97, shadow c=19980 mod 3^10 only,
t8 not closed, H2 open.

## The 11 labels: source for each, exact missing datum

Common source: paste-ready texts in
`drafts/swarm117_coleman_labels.md` §1 (replaces
`gen_t8_promotion.py:150-164` wholesale), originating in
`drafts/swarm110_coleman_labels_draft.md` §1 lines 41–214
(decision marks §2 lines 217–294), audited in
`drafts/swarm116_coleman_t8_labels_prep.md`. Ten texts verbatim
from swarm110; the one required edit is pre-applied in swarm117
`L1` only (coordinate fix, row 1 below). Obligation rows 87–97
in `drafts/swarm117_coleman_obligations_fixed.md` (paste only
after labels, same edit set, with the two pre-applied nits in
adoption-package steps 6C/7). "Missing datum" below means
beyond main's adoption decision, which is owed for all 11.

| # | Key (gen slot) | Source / anchor for the text | Exact missing datum | Decision owed / partner |
|---|---|---|---|---|
| 1 | `L1` (`MAIN_LABELS`) | swarm117 §1; swarm110 §1 + coordinate fix from `swarm110_coleman_rknown.md` §2: desk `[(0,0)-∞]`, `[(1,0)-∞]` for `X=2x+1`, gate centres `(y,W)=(0,±1)` — never bare `[(0,1)-∞]` | none textual; mathematical correctness is main's review gate (not re-audited here) | adopt single full label L1-A (default) vs split L1-B (⇒ STOP/re-issue); OBLIGATIONS row 87 |
| 2 | `L3` | swarm117 §1 verbatim swarm110; exporter trace cited in-text (`coleman_t8_export_fix.py` L311-313/L322-328/L207-210, also gen header L145-149) | none textual; residual Sage-basis pin `X^i dX/(2V)` travels in fused doc comment, not discharged | separate label L3-A (default) vs fold into L1 (⇒ STOP); row 88 |
| 3 | `S1a` | swarm117 §1 verbatim; B1-strong/`bnfcertify=1` basis named in-text (`theory_fields_b1_design.md` §§3.1/5 + certify pin in gen header) | none textual | full text, dispositions inline; edit-both-or-neither with `b1_b2_disposition` (rows 89↔93) |
| 4 | `S1b` | swarm117 §1 verbatim; tag `q_computed`, prod N=1280/1290, verifier ok=1 inside text | none textual; Q-verifier does not check constancy/residuals (stated in text) | single label as-is; row 90 |
| 5 | `S1c` | swarm117 §1 verbatim; Stoll Thm 2.1 saturation form, `Γ=<D0>` non-torsion | none textual; rKnown must not be cited from S1c (circular, rknown §2) | saturation+vanishing both labelled S1c-A; partner `fused_field_name_statement` (rows 91↔94); row 91 OPEN-PUBLISHED |
| 6 | `shape` | swarm117 §1 verbatim; per-disk lead anchor `h2_coleman_branchA_p3_bridge.lean:235-241` (`getD 0 = 0`, `¬3∣getD 1`, re-verified swarm116/117) | none textual; exact signs c₁=±1 are theory pin in text, finite check sign-insensitive; C3 shrink-to-lemma preferred, else labelled field | full C2/C3 pins; partners `lead_spec_source`, `p0_gate_field_name` (a₀=1 normalisation); row 92 |
| 7 | `b1_b2_disposition` (`MAIN_DECISIONS`) | swarm117 §1 verbatim; B1 not-owed + B2a absorbed by S1a + B2b/B3 N/A-this-leaf; bare "B2" banned in text | none textual | as-is (default); partner `S1a`; row 93 (record, discharges nothing) |
| 8 | `fused_field_name_statement` | swarm117 §1 verbatim; name `annihilator_vanishes_of_stoll_t8`, F-stmt-1, c:=-L₀/L₁₃, unit pivot 44465, shadow c=19980 mod 3^10 | none textual; c∈Q₃ asserted, not constructed in-Lean (no Mathlib Coleman log) | as-is, no rename (rename ⇒ STOP per correction A); partner `S1c`; row 94 |
| 9 | `p0_gate_field_name` | swarm117 §1 verbatim; name `p0_gate_t8`, α₀-unit disjunct, `alpha0_hol_mod3=1`, per-disk lead [0,1]/[0,-1], c₀=0 both centres | none textual; c_e Newton polygon not computed/not needed on this disjunct; j0 not used | as-is, own OBLIGATIONS row 95; partner `shape`; mutation α₀ 1→3 must bind (gate 6, post-emission) |
| 10 | `build_mechanism` | swarm117 §1 verbatim; standalone copy, no cross-file import, full length-14 row mandatory (length-7 truncation dot 40554≠0 mod 3^10 forbidden) | none textual | as-is; row 96 (record) — dropping to decisions-only ⇒ STOP |
| 11 | `lead_spec_source` | swarm117 §1 verbatim; BranchA p3 bridge `lead_spec` (`h2_coleman_branchA_p3_bridge.lean:235-241`, `Prime3DiskA.zeroZero`/`zeroNegOne`) | none textual; if bridge statement changes, this + `shape` re-issued together | as-is; partner `shape`; row 97 (record) — dropping ⇒ STOP |

## What is actually still owed (in order, none of it drafting)

1. Main per-label adopt/STOP decision (step 1 of adoption
   package) — the only gate on the texts themselves. Any label
   judged unstatable gets a dated STOP naming it; package halts.
2. One adoption edit set (package steps 3–8, do not split):
   paste §1 block into `gen_t8_promotion.py:150-164`; de-stale
   both headers + `coleman_t8_promotion.py` selftest
   `lean_not_ready_labels` (`:276-277`, else stale-red by
   design); companion edits A/B/C to `OBLIGATIONS.md`; paste
   §12 rows 87–97 at the corrected anchor (after §11, before
   first friction footer, swarm52 at `:3449` — correction B);
   fill every `<date>`/`<head>`; dated adoption record.
3. Post-paste verification (package step 8): key-string grep
   both sides, rows 87–97 pipe/column check, light check
   RESULT `labels_missing=0 lean_fused_ready=1` quoted from the
   check, updated `--selftest` green.
4. Only then, separately: `emit_fused()` implementation
   (currently unconditional refusal), rKnown/coeffVal row 98 at
   emission, fused emission, serialized Lean check, axioms,
   mutations. None is unblocked by this sheet.

## Friction footer

- Trouble: this is at least the fifth sheet on the same 11
  slots (swarm73 menu, swarm110 draft, swarm116 prep, swarm117
  labels+package+corrections+reviews, now swarm118) while the
  gen file still reads `None`×11 — each new lane re-verifies
  readiness instead of the adoption happening, and a reader
  counting sheets could mistake them for progress toward
  `labels_missing=0`. Rule (restating swarm117's, now with a
  count): no further t8-label lane is spawned unless it either
  (a) records main's per-label adopt/edit/STOP decision, or
  (b) quotes a post-adoption light-check RESULT; a readiness
  re-audit like this one should be answered from
  `swarm117_coleman_ab_review.md`'s verdict without a new file.
  Measure: next t8 artefact quotes `labels_missing` from a
  check RESULT, or is the adoption diff itself.
- Trouble: the executable path is narrower than the package
  text suggests — corrections A+B live in separate sheets from
  the package they amend, so "main-ready" is true only of
  package+fixes+corrections read together, default combination
  only. Rule: fold corrections into the package/fixes sheets
  (exact-string replacements, as swarm117's own friction rule
  already says) before main executes; measure = adoption diff
  needs zero nit-fix commits after.
- Guessed: nothing numeric. Measured this slot: gen-file
  `None` keys/order/lines 150–164 by direct read, OBLIGATIONS
  grep for fused/p0 names and §12 (empty). Taken from cited
  sheets without re-verification: label-text provenance/compile
  checks, `lead_spec` anchor, `emit_fused()` refusal lines,
  selftest assert lines, correction anchors. Not verified:
  mathematical correctness of the 11 texts (main step-1 gate),
  light-check RESULT (not re-run; `labels_missing=11` by direct
  read of the gen file).
