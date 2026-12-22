# swarm119 lane10 — Coleman t8 adoption: pre-adoption checklist for main

Checklist only. Nothing adopted, gen file NOT edited, no
Lean/GHA/git/CAS. Source: `drafts/swarm118_coleman_t8_labels.md`
(ready-to-adopt, default only) executing
`drafts/swarm117_coleman_adoption_package.md` steps 0–9 with
corrections A+B (`drafts/swarm117_coleman_corrections_ab.md`)
applied to `drafts/swarm117_coleman_package_fixes.md` first.
H2 OPEN, `true_ann=0`, promotions=0, t8 not closed, nothing
uploadable. Adoption flips presence only
(`labels_missing 11→0`, `lean_fused_ready 0→1`), emits nothing.

## The only executable combination (default)

Adopt-as-is, verbatim: single full `L1` (L1-A, coordinate fix
in), separate `L3`, `S1c` saturation+vanishing both labelled,
full `shape` C2/C3 pins, names `annihilator_vanishes_of_stoll_t8`
+ `p0_gate_t8` (α₀-unit disjunct), standalone-copy
`build_mechanism`, BranchA p3 `lead_spec_source`, rows 87–97
all pasted (93/96/97 as records), rKnown/coeffVal deferred to
emission (row 98 owed then). Anything else ⇒ STOP (below).

## Files touched (one adoption edit set, steps 3–8, do not split)

| File | Edit | Step |
|---|---|---|
| `drafts/swarm117_coleman_package_fixes.md` | Corrections A+B exact-string edits first (incl. echo sites) | pre |
| `drafts/gen_t8_promotion.py` | Replace `:150-164` (11 `None`s) with `swarm117_coleman_labels.md` §1 verbatim; de-stale header (refusal now rests solely on `emit_fused()` `:543-564`) | 3, 4 |
| `drafts/coleman_t8_promotion.py` | De-stale header + selftest `lean_not_ready_labels` (`:276-277`), else stale-red by design | 4 |
| `OBLIGATIONS.md` | A: `:3` header sentence; B: §10 bullet `, 87-92, 94, 95 …` + records bullet; C: dated delta at head (fill `<date>`/`<head>`); §12 rows 87–97 from `swarm117_coleman_obligations_fixed.md` at corrected anchor (below), row-93 nit pre-applied | 5–7 |

Read-only sources, do not edit: labels §1/§2, obligations_fixed,
adoption package, corrections sheet, bridge anchor
`h2_coleman_branchA_p3_bridge.lean:235-241`. No Lean file is
touched by adoption; no fused emission in this edit.

## Steps 0–9, condensed (package owns exact strings)

- [ ] **0 Preflight:** gen `:150-164` = exactly 11 `None`s in
  order `L1,L3,S1a,S1b,S1c,shape` +
  `b1_b2_disposition,fused_field_name_statement,
  p0_gate_field_name,build_mechanism,lead_spec_source`;
  OBLIGATIONS ends row 86, `:3` sentence verbatim, §10 bullet
  ends "82, 84, 86."; `lead_spec` anchor unchanged.
  (Re-verified this lane: 11 `None`s intact; no
  `annihilator_vanishes_of_stoll_t8`/`p0_gate_t8`/§12 in
  OBLIGATIONS; first footer swarm52 at `:3449`.)
- [ ] **1 Per-label gate (main, mathematical):** record
  adopt/edit/STOP for all 11 against labels §2. Partner pairs
  edit-both-or-neither: `S1a`↔`b1_b2_disposition` (89↔93),
  `S1c`↔`fused_field_name_statement` (91↔94),
  `shape`↔`lead_spec_source`+`p0_gate_field_name` a₀=1
  (92↔97,95).
- [ ] **2 rKnown:** confirm deferral to emission in writing
  (§12 intro + delta C say so; row 98 owed then). Silence ≠
  coverage.
- [ ] **3 Paste labels** verbatim into gen `:150-164`. L1 keeps
  desk `[(0,0)-∞]`, `[(1,0)-∞]` for `X=2x+1`, centres
  `(y,W)=(0,±1)` — never bare `[(0,1)-∞]`.
- [ ] **4 De-stale** gen header + `coleman_t8_promotion.py`
  header/selftest, same edit.
- [ ] **5–6 Companion A/B/C** verbatim from package; delta C
  corrected range `87-90, 92, 94, 95 OPEN, 91 OPEN-PUBLISHED,
  93/96/97 OPEN records` (do not reintroduce 91 double-listing);
  fill every `<date>`/`<head>`.
- [ ] **7 Paste §12 rows 87–97** after labels only, at
  **correction-B anchor: after §11 (`:2382-3448`), before first
  friction footer (swarm52, `:3449`) — never EOF, never `:3611`
  (swarm63)**; delta cite is `OBLIGATIONS.md:15`, not `:14`.
  Row-93 nit: "discharged unconditional at t8 via full
  bnfcertify=1; disposition OPEN".
- [ ] **8 Post checks** (next section) before quoting anything.
- [ ] **9 Quote ceiling whole** with any status line (below).

## STOP triggers — halt whole package, re-issue, do not improvise

- Any non-default choice: split L1-B; fold `L3` into `L1`;
  drop row 96/97 to decisions-only; row-98-now;
  **correction A: rename any gen key, or edit any label text
  beyond step-1 partner-paired wording already in the rows
  block** (this overrides package steps 3/8, which still permit
  renaming — do not follow those clauses).
- Any label judged unstatable at step 1: dated STOP naming it;
  rows must not paste ahead of adoption.
- Any step-0 anchor moved (rows 87+ exist, §10 bullet moved,
  `lead_spec` changed, gen block not 11 `None`s): fresh lane
  re-anchors; do not paste over.
- Partial landing (labels without rows or rows without labels,
  A/B/C any one silent, selftest left stale, placeholder
  surviving): stop, complete or revert as one edit set.
- Post check fails (below): do not quote `labels_missing=0`
  from the sheet; presence flip is only real when quoted from
  the check RESULT.

## Post checks (step 8, all required)

- [ ] Key strings `fused_field_name_statement`,
  `p0_gate_field_name` grep-identical in gen file and
  OBLIGATIONS (original names — rename was STOP, above).
- [ ] Rows 87–97 all present in order (87 `L1`, 88 `L3`,
  89 `S1a`, 90 `S1b`, 91 `S1c` OPEN-PUBLISHED, 92 `shape`,
  93/96/97 records, 94 `annihilator_vanishes_of_stoll_t8`,
  95 `p0_gate_t8`), each 7 unescaped pipes / 6 columns; no row
  claims DISCHARGED ("discharged" only negated or qualified
  finite gate, rows 93/95); §12 sits before `:3449` footer;
  §12 intro cites `gen_t8_promotion.py:150-164` + rKnown
  deferral sentence.
- [ ] No `<date>`/`<head>` placeholder anywhere in the edit;
  companion A/B/C all present; both nit strings (6C range,
  row 93 "via") already correct — zero nit-fix commits after.
- [ ] L1 divisor brackets each carry coordinate system in same
  sentence; no bare `[(0,1)-∞]`.
- [ ] Light check (main-run, serialized): RESULT
  `labels_missing=0 lean_fused_ready=1` quoted from check, not
  sheet; updated `--selftest` green. Presence only —
  `missing_main_labels()` does not check correctness.

## What adoption does NOT buy

`emit_fused()` still refuses unconditionally (`:543-564`);
fused emission, row 98 (rKnown/coeffVal), serialized Lean
check, axioms, mutations remain owed in that order. Ceiling:
C1-slice vanishing at t8 (y=0 mod 12) modulo rows 87–97,
shadow c=19980 mod 3^10 only, `true_ann=0`, promotions=0,
t8 not closed, H2 open, nothing uploadable. Never "t8 closed"
or "true-Ann done" without the label sentence.

## Friction footer

- Trouble: this is now the sixth sheet on the same 11 slots
  (swarm118 counted five) and the gen file still reads
  `None`×11 — a checklist for main is one step from the act,
  but it is still not the act, and sheet count must not read
  as progress toward `labels_missing=0`. Rule (swarm118's,
  restated): no further t8-label lane unless it records main's
  per-label adopt/edit/STOP decision or quotes a post-adoption
  light-check RESULT. Measure: next t8 artefact is the adoption
  diff or a RESULT line, not another readiness sheet.
- Trouble: package steps 3/8 still contain the rename
  permission that correction A revokes; main reading the
  package alone would execute a STOP combination. Rule: when
  a correction revokes a package clause, fold the revocation
  into the package text itself, not only the fixes sheet.
  Measure: grep of package for "renamed" returns only the
  STOP clause before main executes.
- Guessed: nothing numeric. Measured this lane: gen 11
  `None`s/order at `:150-164`, OBLIGATIONS grep empty for
  fused/p0 names and §12, first footer swarm52 `:3449`,
  header sentence `:3`, selftest `:276`, `emit_fused` `:543`,
  all by direct read/grep. Taken from cited sheets without
  re-verification: label/row texts and mathematics (main
  step-1 gate), `lead_spec` anchor contents, §10 bullet tail,
  light-check RESULT (not re-run; `labels_missing=11` by
  direct read).
