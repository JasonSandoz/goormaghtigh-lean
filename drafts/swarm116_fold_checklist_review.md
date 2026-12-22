# swarm116 fold-apply checklist review (audit only; this note only)

Target: `drafts/swarm116_fold_apply_checklist.md` at head `850d710`.
Verdict: **apply_after_checklist_corrections** — content ceilings
(closes=0, delta_paid=0, cap400×2 unbundled, no % movement) are
sound, but 2 line pins are off, §4 greps have false-negative holes
that would pass stale claims, one citation pin points at the wrong
sheet, and the C19 queue line is already superseded in part.
No edits/git/Lean/GHA/CAS in this lane.

## Verified correct

- Target sizes/heads exact: STATUS 3588 ln (~12:15, ~84%/~58%),
  README 2763 (L18 ~09:05 ~81%/~55%), plan 5256 (L3 ~09:06
  ~81%/~55%), OBLIGATIONS 3840 (L15 ~09:03; L31 ~81%/~55%),
  agents 4487. STATUS:3-4 "link here, never contradict" exact.
- STATUS pins: L8 headline, L51-52 77-vs-69 Lean-UNCHECKED,
  L53-62 gap-1/t18 9/11→10/11/vacuity-NO, L70-72 phi per-row
  spec/EXIT:-9, L80 t10 quotient cap900, L86-90 09:11 ~81%/~55%.
  README L282 ~85%/~57% dated; plan L35 rejudge30 ~81%/~55%;
  OBLIGATIONS L1791-1793 isoUsed=1 / t16,t17 isoUsed=2 /
  kerDimUpper; agents L2767 ~82%/~55% dated.
- Inputs exist with stated shape: fold2 (227 ln), fixes (194 ln,
  3 FIND→REPLACE at L21/62/90 + citation add-on L170, verdict
  apply_after_3_wording_fixes), fold1 (83 ln; cell7-only and
  single-decision claims indeed present and correctly killed).
- Spot RESULTs match checklist: phi 0/11 + sha ad4cde04…;
  t17 run 50900521298 verdict/kerDimUpper=7/control 7/7;
  t18 11/11, mutations 136, sha afa12638…c6d7e (recomputed
  sha256 of the 81-theorem file matches; `grep -c ^theorem`=81);
  t12 basis/w/screen/sha b5efe3fd…fb01 (recomputed, matches);
  C19 step0 sha af8a7938…c3286 (recomputed, matches),
  rank46/ker6, mutations rank47/rank45; cap400 caps/kills both
  lanes; crack70 box 20×46,189,440+16×43,486,080=1,619,566,080;
  crack100/101 379,222,272+2×36,516,480=452,255,232.
- §4 grep block really has 14 greps, as RESULT claims.
  `next_critical.md` §9 does contain the stale "t18 10/11
  gap-1" line (L153) — that pin is substantively right.

## Corrections owed before / during apply

1. **Line pins off**: "L46 vacuous at C13+t15 only" is actually
   STATUS L41-42 (L46 is the tag= line); "Next list L74-79"
   starts L73 ("Next:"), one-more-generator is L76-77;
   "Jason decisions owed L80-83" starts L79. README debts line
   (cond2 t15/t16-iso/t17/t18 + t9 enlarged-Γ) is L39-41,
   unpinned in checklist. Minor, but main editing by pin would
   annotate the wrong lines.
2. **Dangling §6**: checklist L56 and L227 cite "(§6)" for the
   supersession greps; there is no §6 — greps are §4. Fix refs.
3. **§4 grep false negatives** (run at audit on the 5 targets):
   - `gap ?1` misses the repo's dominant spelling `gap-1`
     (checklist itself uses gap-1 at L103/105/187). Use `gap[- ]?1`.
   - t18 pattern requires t18 *before* the stale phrase, so it
     misses STATUS L76-77 "one more independent generator at
     each of t17/t18/C19" and L60-61 "vacuity NO at t17/t18/C19
     … exactly one independent generator short" — the two main
     lines §3 says to supersede. Audit run: only 1 hit (L54).
     Add reverse-order + `vacuity NO` patterns.
   - Single-line greps miss wrapped claims generally (targets
     wrap ~70 cols; e.g. "s ∈\n{5,6,7}", "cell7 as the only\n
     unaccounted"). Patterns also miss `s∈{5,6,7}` (no spaces),
     `cell7-only`, `single cap400`, `one decision`, capital
     `Phi … split checked`, `inner=1800`, `toy=120`. Widen or
     state greps are a floor, not the acceptance gate §5 implies.
   - `cap400 … # expect ×2` is unmeasurable as written: after a
     correct apply across 5 files there will be ≫2 hits. Expect
     "≥2 distinct Jason items, separately stated", not count=2.
   - `bare (kerDim=5|kerDim=6)` only catches never-quote
     phrasing; a genuinely bare `kerDim=5` passes. Add plain
     `kerDim=[56]` with manual ceiling inspection.
4. **Wrong citation pin, item (2)**: basis/w/screen/sha/
   sixth_record are in `drafts/swarm116_t12_D0_recompute.md`
   RESULT (L125); cited `swarm116_t12_gap_next.md` RESULT says
   the opposite state (`w=unrecorded`, `sixth_record=not_found`,
   6/7 unverified). Cite D0 sheet for the numbers, gap_next
   only for gate/payoff. Same pattern weaker in item (1):
   verifier tokens are not all in t18_next/ledger RESULTs.
5. **C19 queue already reranked**: checklist §1/plan say live
   territory = "deg17 w7 |3| (72 lanes) then deg18 + deferred
   (15,6)/(16,6) |3|, w8 |2|". `swarm116_c19_queue_recheck.md`
   (landed just before checklist) strikes (16,6)|3|c0>0,
   (16,7)/(14,8)/(15,8) dead, reranks deg17 pilot **4 of 72**,
   then (16,8)|2|c0>0, then deg18; `swarm116_swarm117_brief.md`
   (after checklist) confirms survivors. §0 pre-flight would
   catch this only if main re-reads; checklist queue text as
   written would re-staff dead (16,6). Amend queue line.
6. **Cap400 card tension**: `swarm116_cap400_decision_card.md`
   states C19 frozen caps incl. toy120/ver300 and cost
   "1to2light prep + 1GHA", while Fix 3 (checklist §2(5b))
   labels toy120/verifier300 body-only. Main must pick one
   labelling in the fold; do not fold both sheets verbatim.
7. **Blanket grh=1 / delta_paid=0 wording**: STATUS 12:15 has
   t9 grh=0, delta PAID STRONG. Checklist "grh=1 on every fold
   line" + §5 acceptance could be read as overwriting t9.
   Scope it: grh=1 on items (1)-(5)/phi lines; t9 row untouched.
8. **Residual stale sheets beyond §9**: `next_critical.md` §5
   (phi "bank assembly, dispatch 1", L77) and §6 (enlarged
   C13+t15 promotion, L96) are as stale as §9 post-fold;
   checklist only flags §9 + enlarged_axioms_prep. Flag §5/§6
   do-not-use too. agents.md has no existing superseded/
   do-not-use list to append to (grep: none) — §3 agents item
   should say create-or-skip, not "if main keeps that list".

## Not rechecked

Fold2 body arithmetic beyond spot RESULTs above; crack97
per-cell sheets; whether post-checklist sheets (a2_laneA,
verifier_patch_fixes, crack73 rerun, amended_order) move any
§0 trigger — their RESULTs show span 5/6, iso_discharged=0,
closes=0, no t18/t12/C19-s/phi movement, so §0 answer is
currently "no" except items 5-6 above.

RESULT swarm116_fold_checklist_review verdict=apply_after_checklist_corrections pins_verified=STATUS_L8_L51to62_L70to72_L80_L90,README_L18_L282,plan_L3_L35,OBLIG_L15_L31_L1792,agents_L2767 sizes_exact=5of5 shas_recomputed=3of3_match pin_errors=STATUS_L46_is_L41to42,Next_L73,Jason_L79 dangling_ref=section6_twice grep_holes=gap_hyphen,t18_reverse_order,wrap_miss,cap400_count,bare_kerDim citation_error=t12_gap_next_vs_D0_recompute stale_queue=c19_recheck_deg17pilot4of72_16_6dead cap_tension=cap400_card_vs_fix3_bodyonly grh_scope=t9_grh0_must_survive status_edited=0 git_run=0 lean_run=0 gha_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer
- Trouble: checklist is internally careful but its acceptance
  greps were apparently never run against the current targets —
  they miss the exact STATUS lines the checklist itself lists
  for supersession (L60-61, L76-77) due to word order + gap-1
  spelling. Rule: a fold checklist ships each §4 grep with its
  pre-apply hit count on current targets; a grep with 0 hits
  where stale text is known to exist is a failed grep, not a
  clean tree. Measure: pre-apply, every known-stale pin is hit
  by ≥1 grep.
- Guessed: nothing numeric; post-checklist sheets assessed by
  RESULT lines only.
