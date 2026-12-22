# crack104f — Coleman t8 labels audit (NOT adopted)

Audit only, 2026-12-22. No adoption, no edit outside this file,
no Lean/CAS/git. Ceiling whole: H2 OPEN, `true_ann=0`,
promotions=0, t8 not closed, `labels_missing=11`,
`lean_fused_ready=0`, slice y=0 mod 12, shadow c=19980 mod 3^10
only, nothing uploadable.

## Verified by grep/read this slot

- **Still missing in code:** `drafts/gen_t8_promotion.py:150-164`
  has exactly 11 `: None` entries (grep count in that range = 11),
  in order: `MAIN_LABELS` = L1, L3, S1a, S1b, S1c, shape (6);
  `MAIN_DECISIONS` = b1_b2_disposition,
  fused_field_name_statement, p0_gate_field_name,
  build_mechanism, lead_spec_source (5). So `labels_missing=11`
  is current fact, not a stale quote.
- **11 texts complete as proposal:** `drafts/swarm117_coleman_labels.md`
  §1 (lines 41–223, paste-ready block replacing gen :150-164)
  assigns all 11 keys above, each a parenthesised string, in gen
  order (grep: 11 key assignments, L1 at block+5 … lead_spec_source
  at block+169). No `<date>`/`<head>`/TODO/TBD/None placeholders
  in the block. §2 gives per-label adopt/edit status with
  edit-both-or-neither partner pairs; §3 states what adoption
  does/does not buy. Quoting any text without "proposal, main
  adoption pending" before adoption is a misquote.
- **One required edit already in the block:** L1 uses desk
  `[(0,0) − ∞]` / `[(1,0) − ∞]` for `X=2x+1`, gate centres
  `(y,W)=(0,±1)` — not swarm110's wrong bare `[(0,1) − ∞]`.
  Paste swarm117 §1, never swarm110 verbatim.
- **Package around the texts (all proposal, none landed):**
  `swarm117_coleman_adoption_package.md` (steps 0–9),
  `swarm117_coleman_obligations_fixed.md` (§12 rows 87–97 +
  companions A/B/C; OBLIGATIONS.md has no rows 87–97 yet —
  grep empty), `swarm117_coleman_package_fixes.md` fixes 1–5,
  `swarm117_coleman_corrections_ab.md` corrections A/B.
  Executing the package alone, without fixes+corrections, is
  wrong. Latest restatements: `swarm121_coleman_t8_labels.md`
  (decision package) and `swarm125_coleman_emission_prep.md`
  (steps 3–8 exact edit set, READY not adopted).

## What Jason's adoption decision is, exactly

Binary go/no-go on the **default combo only**, as one edit set:
11 texts substantially as-is (L1-A unsplit + coordinate fix,
L3-A unfolded, rows 96/97 kept as ledger rows) + rKnown/coeffVal
deferred to emission (no row 98 now; row 98 owed then).
Any non-default — split L1-B, fold L3 into L1, drop row 96/97 to
decisions-only, row-98-now, rename any gen key, edit a label
without re-issued partner row text — ⇒ STOP whole package before
pasting, fresh lane re-issues; no in-edit improvisation.
Main's mathematical review of the 11 texts is the real gate;
the flip itself is presence-only. No cap/prec/GHA/Lean spend is
authorised or needed by adoption itself.

## What adoption would unlock

- Presence flip only, mechanically: `labels_missing 11→0`,
  `lean_fused_ready 0→1` (non-None count; correctness unchecked —
  hence machine check `ADOPTED_BLOCK_OK keys=11 nonempty=11`,
  named light check, updated `--selftest` green).
- Ledger honesty in the same edit set: OBLIGATIONS rows 87–97
  (87–90, 92, 94, 95 OPEN; 91 OPEN-PUBLISHED; 93/96/97 records
  discharging nothing), companions A/B/C, de-staled gen/promotion
  headers + selftest, STATUS stale-quote sweep.
- Removes the first blocker on the closest Coleman promotion
  (t8) and unblocks, in order, the separately gated chain:
  fused emission → serialized Lean check → axioms → mutations.

## What remains after adoption (not bought)

- **No math discharged:** `emit_fused()` in gen :543-564 still
  refuses unconditionally (verified by read this slot: refusal
  names the missing labels; implementing emission is separate
  main work). `true_ann=0`, promotions stay 0, t8 not closed,
  c∈ℚ₃ asserted with shadow only; no "α∈Ann"/"true-Ann done"
  without the label sentence. Rows 87–97 are labelled-hypothesis
  debt LTS reviewers will read as such.
- **Wrong-label risk:** presence check cannot catch a false
  L1/L3/S1a–c/shape claim; a bad adoption poisons downstream
  fused artefacts and must be unwound with its rows. Partner
  pairs (S1a↔93, S1c↔94, shape↔97/95) edit both or neither;
  unstatable label ⇒ dated STOP, not paraphrase.
- **Partial adoption is worse than none:** labels without rows
  (or vice versa), stale selftest/header, surviving placeholders,
  §12 at wrong anchor ⇒ misquoted state. Steps 3–8 land as one
  edit set (swarm125), preflight anchors re-verified first
  (gen :150-164, ledger ends row 86, lead_spec bridge); moved
  anchor ⇒ abort, fresh lane renumbers.
- Then still owed, separately priced/gated: emission
  implementation, serialized Lean check (main/GHA), axioms,
  mutations, rKnown row 98 at emission, and everything else on
  H2 (delta_class, saturation/Coleman fusion, assembly).

RESULT crack104f_coleman_t8_labels state=labels_missing11_verified_gen150-164_11_None,11_texts_complete_swarm117_s1_no_placeholders,proposal_only,obligations_rows87-97_absent,emit_fused_refuses_gen543-564 jason_decision=default_combo_go_no_go_one_edit_set_or_STOP nondefault=STOP_reissue unlocks=presence_flip_11to0_lean_fused_ready1_rows87-97_unblocks_emission_chain remains=true_ann0_promotions0_emission_Lean_axioms_mutations_row98 closes=0 EXIT:0

## Friction footer
- Trouble: label truth is split across ~10 swarm117/121/125
  sheets; each new audit sheet risks becoming another stale
  quote source. Rule: no new t8 label sheet without a recorded
  adopt/STOP decision or a named sourced edit; quote
  `labels_missing` only from gen :150-164 read or a light-check
  RESULT. Measure: next t8 artefact cites gen lines, not sheets.
- Guessed: nothing material; counts grep-verified this slot.
  Not verified: label mathematics (main review is the gate),
  OBLIGATIONS anchor line numbers, light check (not re-run).
