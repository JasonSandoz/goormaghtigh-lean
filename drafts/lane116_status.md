# lane9 — STATUS fold APPLIED (report; supersedes lane115/116/117 drafts)

**Verdict: fold applied to the working tree, uncommitted.
H2 OPEN, closes=0, nothing solved/uploadable, delta_paid at
t9 only, promotions=0, true_ann=0, judgement ~86%
unconditional / ~60% LTS-submittable unchanged.**

Brief was "apply patch `drafts/lane115_status.md`, write
`drafts/lane116_status.md`". That patch was **not** applied
verbatim: by apply time head was `40163f3`, and
`lane116_status.md` + `lane117_status.md` had each superseded
it wholesale (lane117_status itself stale vs lane117 sheets +
moonshots230-239 at `35a99e1`/`40163f3`). Applying lane115
verbatim would have regressed STATUS (t16 27/32 snapshot,
C19 44/72, t12 5/7, Poitou guard-refused, Coleman pin-drift,
t18 pilot 0/3). Instead the cumulative lane114+115+116+117
fold was applied once, updated to head `40163f3` facts.
This file overwrites the superseded lane116 draft (preserved
in git history at `40163f3`).

## Applied (working tree only, no commit)

| file | change |
|---|---|
| `STATUS.md` | new 2026-12-22 headline above 2026-12-21 ~12:15 (anchor :8) |
| `README.md` | new Status delta 2026-12-22 above 2026-12-21 ~09:05 (:18) |
| `OBLIGATIONS.md` | dated delta above §12 delta (:17) + 3b replacements 1/2/1/1 verified (gen :150-164→:149-326; :158-164→adopted block x2; droppable→kept-as-ledger x2) |
| `plan.md` | Execution fold 2026-12-22 above 2026-12-21 fold (:3) |
| `agents.md` | Status-fold/slot-outcome rule above Minimal imports (:716) |

`git diff --stat`: 5 files, 211 insertions, 5 deletions
(deletions = the 5 OBLIGATIONS 3b lines only).
`git diff --check` EXIT:0. Anchors each asserted count=1
before insertion; no prior lane114-117 text was in any file.

## Facts folded (ceilings whole)

- t17 iso DISCHARGED 51136831968 RESULT+EXIT:0, kerDim=
  kerDimUpper=5, isoUsed=0, GRH=1, cap400 not load-bearing;
  enlarged-Gamma cond2 vacuous (32=32, q=0, mutations
  111/111); bridge/axioms slots SIGTERM 143 NO VERDICT,
  split owed, never bare "cond2=1".
- Spans t17 5/5, t18 11/11, C19 5/6 (56/72 half-lanes,
  cells 25+32 killed, next 26+33, canonical fold script
  unrun), **t12 7/7 via moonshot239** v-first (26,996 v,
  40 raising, exact-verified, GRH-conditional kernel;
  banking/saturation/cond2/Coleman/delta owed; C19 arm
  killed). Span != closed.
- Delta paid t9 only; t14 +2.144, t15 full-16 +2.4883,
  t16 full-32/32 +2.2167 margins != paid; lane117 harness
  summary-level only, record-level refused (logs unbanked).
- Poitou import-fix + adapter Lean PASSED EXIT:0 (wiring
  only); t10 cert literal emitted, frozen-ceiling defect
  (corrected +8.887), checker fix + Lean check owed.
- Coleman labels 11/11 presence only, rows 87-97 OPEN,
  row 98 owed, fused 378 lines scope-copy Lean-unchecked,
  promotions=0.
- t18 wave1 19/19 EXIT:0; nodup_pi wave2 0/8 SIGTERM
  no verdict. Assembly fields 8, patches unapplied.
  Phi pieces only. Moonshots 228-238 killed, 239 live t12.

## Coordinator next

Review diff, then commit under Jason's defaults approval
(not done here, per brief). Still owed and named in fold:
~90s slot canceller, t17 bridge split, t12 banking/cond2,
C19 canonical fold + 26+33 + iso, Poitou checker, Coleman
landing, t18 nodup_pi split/integration, assembly venue/
smoke/step4, delta log banking/formalisation, saturation/
Coleman fusion, LTS packaging, BDF08 waiver-vs-fetch.

RESULT lane9_status_fold applied=1 files=STATUS,README,OBLIGATIONS,plan,agents insertions=211 deletions=5(3b_only) diff_check_EXIT:0 anchors=5 replacements_3b=1,2,1,1 supersedes=lane115+lane116+lane117_status_drafts head=40163f3 t12_span=7/7_moonshot239 c19=56/72 t16=full32_+2.2167 t15=full16_+2.4883 closes=0 delta_paid=t9_only promotions=0 true_ann=0 commit=0 EXIT:0

## Friction footer

- Trouble: brief named a patch two supersessions stale and
  an output file that already existed as a superseded draft;
  head had moved `7a4d9f3`->`40163f3` with a live t12 7/7
  result in between. Verbatim compliance would have
  regressed STATUS. Rule (now in agents.md): apply-or-kill
  fold drafts same-turn; a fold brief should name head +
  "apply cumulative latest", not a specific stale draft.
- Trouble: three fold drafts (lane115/116/117) accumulated
  unapplied, each re-deriving anchors. Measure: next fold
  should be a delta on the applied 2026-12-22 headline, not
  a fourth cumulative draft.
- Guessed: nothing numeric; figures from lane117 coordinator
  + sheets and moonshot239 RESULT. Not verified: moonshot239
  independently (lane117 coordinator flagged it unverified
  there; sheet claims in-run + post-run re-verification --
  folded with that provenance), ~86%/~60% judgement, slots
  dispatched after head `40163f3`.
