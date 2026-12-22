# swarm117 lane51 — review: Coleman adoption package order/gates

Scope: `drafts/swarm117_coleman_adoption_package.md` (lane45)
audited against `drafts/swarm117_coleman_labels.md` §1–§3 and
`drafts/swarm117_coleman_obligations_fixed.md` (companion
A/B/C, §12 rows 87–97, hard gates), plus live anchors in
`drafts/gen_t8_promotion.py`, `drafts/coleman_t8_promotion.py`,
`OBLIGATIONS.md`, `STATUS.md`. Label/row mathematics not
re-audited (main step-1 gate). This file is the only write;
nothing applied, no Lean/GHA/git/CAS.

## Verdict

**Conditionally main-ready.** Ready for main to execute as
written **iff** main's step-1/step-2 decisions are the defaults
the package silently assumes: adopt the 11 texts substantially
as-is (no L1 split, no L3 fold, no dropping rows 96/97 to
decisions-only), rKnown deferred to emission (no row 98 now).
Any of those alternatives breaks the fixed row map 87–97 /
companion B/C text and must halt for a re-issued rows block —
the package does not say this, and must (fix 1). Four further
in-edit fixes below (2–5) are main-fixable inside the adoption
edit; none needs a new drafting lane. Ceilings are correct
throughout and unchanged: H2 OPEN, `true_ann=0`, promotions=0,
t8 not closed, slice y=0 mod 12, shadow c=19980 mod 3^10 only,
nothing uploadable; adoption flips presence only.

## Order audit — PASS

The 0–9 sequence faithfully merges the three source checklists
with no inversion:

- Preflight (0) → per-label adopt/edit/STOP (1) → rKnown
  decision before pasting (2) → labels into gen file (3) →
  header/selftest de-stale (4) → companion A (5) → B/C (6) →
  §12 rows (7) → verification (8) → ceiling restatement (9).
  This respects labels §3 ("paste rows only after adoption";
  selftest goes stale-red unless updated in the same step) and
  the fixed sheet's hard gates (A+B+C same edit; placeholders
  filled in the paste edit; gen-key grep both files).
- Steps 3–8 as one edit set, stop-whole-package on any gate
  failure: correct strengthening of the sources' piecemeal
  "same adoption edit" notes; no partial-adoption state
  (labels without rows or rows without labels) is reachable.
- Edit-both-or-neither pairs in step 1 match labels §2 exactly:
  `S1a`↔`b1_b2_disposition` (89↔93), `S1c`↔
  `fused_field_name_statement` (91↔94), `shape`↔
  `lead_spec_source` + `p0_gate_field_name` a_0=1 (92↔97, 95);
  the general "any label edit forces matching row re-issue"
  covers the remaining couplings (e.g. row 94 citing 87–93, 95).
- Both lane40 paste nits are correctly pre-applied with exact
  strings: step 6C delta reads "87-90, 92, 94, 95 OPEN, 91
  OPEN-PUBLISHED" (no double-listing of 91); step 7 row-93
  replacement attaches "via full bnfcertify=1" to "discharged",
  and the source string it replaces is verbatim in the fixed
  block. Companion A and B texts are byte-identical to the
  fixed sheet. Row↔key map and status leads in step 7 match
  the fixed block (87–90, 92, 94, 95 `OPEN —`; 91
  `OPEN-PUBLISHED —`; 93/96/97 `OPEN — record:`; no DISCHARGED
  claim; "discharged" only negated or row 93/95-qualified).
- Anchors re-verified this slot: gen `MAIN_LABELS` :150 /
  `MAIN_DECISIONS` :158, exactly the 11 `None`s in cited order
  through :164; `emit_fused()` refusal :543–564 unconditional;
  selftest `lean_not_ready_labels` :276–277; `OBLIGATIONS.md:3`
  first sentence verbatim; §10 bullet :2359–2361 ends
  "82, 84, 86."; numbered rows end at 86, no 87+; `lead_spec`
  at `h2_coleman_branchA_p3_bridge.lean:235-241` (repo root,
  not `drafts/` — package step 0 omits the path; add it).

## Gate gaps — fix inside the adoption edit

1. **Default-only scope unstated (blocking for non-defaults).**
   Step 1 lists L1-A vs split L1-B and L3-A vs fold-into-L1 as
   live options, but steps 6–7 hard-code 11 rows numbered
   87–97; a split/fold changes row count, numbering, §10
   ranges, and delta C. Likewise rows 96/97 are "droppable to
   decisions-only" per the fixed block, and labels §2(b) left
   that unresolved — the package silently keeps both rows
   without flagging it as a main decision; dropping either
   changes companion B's records bullet and delta C. And step
   2's row-98-now alternative has no row text and no exact
   §12-intro replacement, so it cannot be executed from this
   package. Fix: add to step 1/2 — "split, fold, drop-96/97,
   or row-98-now ⇒ STOP, re-issue rows block; this package
   executes only adopt-as-is + defer-rKnown."
2. **Step-8 verification is weaker than the presence measure.**
   `missing_main_labels()` (`coleman_t8_promotion.py:130-152`)
   counts only `None`-constant values among keys present; a
   dropped key, renamed key (other than the two grepped), or
   empty-string value still flips `lean_fused_ready=1`. Step 8
   must add the labels-sheet machine check: adopted block
   compiles, exactly the 11 keys in gen order, every value a
   non-empty string. Also name the commands whose RESULT is
   quoted (`python3 drafts/coleman_t8_promotion.py` and
   `--selftest`), and specify the selftest replacement
   assertion (`lean_fused_ready and main_labels_missing == []`)
   so "updated --selftest green" cannot be met by deleting the
   check.
3. **De-stale scope (step 4) is incomplete.** Beyond the two
   headers: gen comment :143–144 ("None = not yet supplied;
   refuses while any entry is None"), `emit_fused()` docstring
   TODO :546–550 and its refusal message :560–564 (post-adoption
   it refuses with "main-supplied text/decisions owed: " +
   empty list under gate `fused-not-staffed` — misleading;
   rename/reword to emission-not-implemented), and
   `coleman_t8_promotion.py` `verify()` ceiling string :253
   ("fused Lean promotion blocked on MAIN_LABELS") which the
   RESULT print would keep quoting stale. Add all four to
   step 4; the refusal itself stays, only its wording changes.
4. **No insertion anchors for §12 or delta C.** Step 7 does not
   say where §12 lands: `OBLIGATIONS.md` §11 runs :2382–3448,
   then friction footers to EOF (:3840), so "paste §12" is
   ambiguous between after-§11 and EOF-after-footers. Step 6C
   "dated delta at file head" likewise lacks an anchor among
   the existing head deltas (first at :14). Fix: state both
   anchors (suggested: §12 immediately after §11, before the
   friction footers; delta C as the newest head delta, before
   the 2026-12-21 ~09:03 PST delta) or explicitly delegate
   placement to main in the checklist.
5. **STATUS.md not in the edit set.** `STATUS.md:67-68,124`
   quote `lean_fused_ready=0, labels_missing=11`; adoption
   makes both stale, and repo convention is to update relevant
   .md files on material change. Package is silent. Fix: add
   a step-8 item — grep `labels_missing|lean_fused_ready`
   across STATUS/README/plan and fold the presence flip at its
   ceiling (emission/Lean/axioms/mutations still owed), or
   record an explicit same-turn deferral. Minor, same class:
   step 0 "OBLIGATIONS.md still ends at row 86" should read
   "numbered rows end at 86" (file continues §10/§11/footers);
   step 3's divisor-bracket grep should be scoped to the D0
   brackets (`[(0,0)…]`, `[(1,0)…]`), since `[P-infinity]` /
   `[S-infinity]` in S1c carry no coordinate tag and would
   false-flag.

## What was checked / not checked

Measured: package vs labels §1–§3 and fixed A/B/C/rows/gates
line-by-line; both nit strings against fixed block and lane40
review; live anchors listed above; `missing_main_labels()`
semantics; STATUS stale quotes. Not verified: label/row
mathematics, finite claims inside texts, light-check RESULT
(not re-run; `labels_missing=11` by direct read), whether
main prefers default vs alternative decisions in fix 1.

## Friction footer

- Trouble: the package merges three checklists faithfully but
  inherits their unstated defaults (11 rows, 96/97 kept, rKnown
  deferred) while presenting the alternatives as live options
  in step 1 — a main choosing L1-B mid-edit would discover the
  breakage at step 7. Rule: an adoption package must state
  which decision combinations it can execute and STOP on the
  rest, at the decision step, not the paste step. Measure:
  next package's decision step carries an explicit
  executable-combinations line.
- Trouble: presence-flip verification (`labels_missing=0`) was
  treated as the post-paste gate although the counter cannot
  see dropped/renamed/empty entries — the stronger AST check
  existed only in the labels sheet's provenance prose. Rule:
  post-paste gates re-run the strongest check any source sheet
  applied to the block, named in the checklist. Measure: next
  adoption checklist quotes key-order/non-empty assert next to
  the RESULT line.
- Guessed: fixes 1–5 classified main-fixable in-edit rather
  than re-issue-blocking, conditional on default decisions;
  §12/delta placement suggestions in fix 4. Measured: anchors,
  nit strings, counter semantics, stale-quote greps this slot.
  Not verified: mathematics (main gate), RESULT lines.
