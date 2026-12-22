# lane115-8 — STATUS fold, apply-ready patch text (lane114 banked facts)

Repo head at brief: `7a4d9f3`. This file is the **only** write.
No git, `STATUS.md`/`README.md`/`OBLIGATIONS.md` untouched.
Sources read in full: `drafts/lane114_status.md` plus
`drafts/lane114_{c19,coleman,moonshot228,poitou,t12,t15,t16,t17,t18}.md`.
Anchors below were checked against the three target files at this head
(STATUS headline still 2026-12-21 ~12:15 PST; README delta still
2026-12-21 ~09:05 PST; OBLIGATIONS top delta is the 2026-12-22 §12 one).

## Coordinator warnings (do not fold these lines)

1. **`lane114_status.md` is stale in two places** — the sibling lane
   sheets supersede it, and the patch below already uses the newer
   facts: (a) t17 iso is **DISCHARGED** (`lane114_t17.md`, GHA run
   51136831968, RESULT+EXIT:0), not "iso discharge still owed";
   (b) t15 is **full-16 complete, margin_incl_S = +2.4883**
   (`lane114_t15.md`), not "partial W=40.1267, margin -2.0618"
   (that was the pre-completion cumulative). Do not fold either stale
   figure.
2. All lane114 sheets were written at head `d1b629d`; the repo has
   since moved to `7a4d9f3`. Facts stated as "owed / not on ref /
   scope copy only" are as of the lane sheets — the patch phrases
   them as verify-at-apply items where head movement could have
   changed them (Poitou/t18 dispatch targets, C19 canonical log
   names, Coleman `--apply-main`). Re-check those four before
   quoting them as current.
3. Ceilings throughout: **H2 OPEN, closes=0, nothing uploadable,
   delta_paid at t9 only, promotions=0, true_ann=0.** Span != closed,
   margin != paid, labels present != promoted, pieces != integrated,
   snapshot != final, judgement % != measured count.

## Patch 1 — `STATUS.md` (insert new headline above the 2026-12-21 one)

```diff
 Labelled hypotheses: `OBLIGATIONS.md`. External references:
 `REFERENCES.md`.
 
+**As of 2026-12-22 (lane114 fold; lane sheets at head `d1b629d`,
+folded at `7a4d9f3`; supersedes the 2026-12-21 ~12:15 headline
+below where they conflict, all other labels/ceilings stand).
+H2 OPEN, closes=0, nothing solved, nothing uploadable.
+Judgement estimate only (not a measured count): ~86%
+unconditional / ~60% LTS-submittable. Landed/changed, ceilings
+whole: (1) t17 iso DISCHARGED (GHA 51136831968, RESULT+EXIT:0,
+head `d1b629d`): kerDim=kerDimUpper=5, isoUsed 2->0, depUsed=0,
+exactTests=72, exactCap=400, exactCapHit=0 (cap400 authorised
+and set but NOT load-bearing; 72 < old cap 120), cond1=1,
+sigma 35/35, GRH=1. Orbit span 5/5 unchanged; this discharges
+only the iso debt and unlocks t17 cond2 staffing — t17 cond2,
+delta_class and any closure remain owed. (2) Orbit spans:
+t17 5/5, t18 11/11 (cond2 vacuous pending Lean row), C19 5/6
+gap c5+c6=1, t12 5/7 gap 2; span alone closes nothing.
+C19 crack102 deg17 cells 20+24 killed locally, 4/4 half-lanes
+EXIT:0, hits=0, banked 44/72 half-lanes (22/36 cells),
+remaining 28 half-lanes / 14 cells (0,21,22,25-35; corners
+0/30/35 G4-held), next batch 21+29; canonical-log-name fold
+owed per lane sheet (verify at apply) before re-dispatch.
+t12 small-sparse remainder 82 killed EXIT:0 (diagnostic factor
+screen, not a formal P4/P2 dispatch); union banked 1,041
+canonical v; P2 pilot still sign-off gated (signed=0).
+(3) Delta_class: PAID at t9 only. t14 margin +2.144 incl-S is
+a numeric margin, not payment. t15 BDDF pairing FULL-16
+complete and exact-verified: 78,490 records, W=44.6768,
+W_S=6.1000125633, ceiling 48.2885, margin_incl_S=+2.4883,
+full-16 acceptance (>= +1) MET numerically; delta_paid=0,
+Poitou formalisation/Lean consumption still owed, single-
+harness scorer + artefact banking owed. t16: all 32 shards
+dispatched at frozen B0=6e6; snapshot 2026-12-22T18:47:43Z
+27/32 completed-success, 5 in progress (11,20,25,27,28),
+0 failed — snapshot only, RESULT lines not yet individually
+grepped except shard0 (paired 16949/16949, skipped=0,
+EXIT:0); shard0 local partial exact-verified 15552/15552,
+W_partial=35.2105, partial margin incl-all-S -11.5953 (partial
+set, not a gate reading); full-set exact verify + dedupe owed,
+acceptance (verified margin >= +1) NOT yet established,
+delta_paid=0. (4) Coleman t8: labels 11/11 verbatim,
+labels_missing=0 presence only, rows 87-97 OPEN (91
+OPEN-PUBLISHED), true_ann=0, promotions=0, fused emission
+still refusing/unimplemented. Two pin drifts found
+(exporter, gen_cond2) block `--finite-only --check`
+(REFUSE pin-drift EXIT:1); fix exists only in scope copy
+`drafts/lane114_coleman.py` (guarded re-pin, diff = 2 lines);
+main `--apply-main` owed (verify at apply). (5) Poitou:
+3-line import fix applied in copy `drafts/lane114_poitou.lean`
+(1007 lines, self-contained, sorry=0, imports 23/23 vs pin);
+GHA dispatch run 51136923693 guard-REFUSED EXIT:2 (target not
+on ref `d1b629d`), no slot.log — Lean-checked=0, neither pass
+nor fail; redispatch only once target confirmed on the pushed
+ref, acceptance = slot.log EXIT + axioms line. delta_paid=0,
+poitou_owed=1, GRH=1. (6) t18 enlarged bridge pilot A1+B0+C0:
+0/3 pass. B0 FAIL EXIT:1 maxRecDepth (256-row literal, 5s,
+slot.log banked); A1/C0 NO VERDICT (SIGTERM 143 x2 each, no
+slot.log; span decide >191s unfinished). Fix copies
+`drafts/lane114_t18_{b0,c0}.lean` generated (maxRecDepth
+10000 prepended, untested); dispatch after confirming on ref;
+do not fan out unfixed B1-B7/C1-C7. Nothing here is
+Lean-checked; t18 bridge still unquoted. (7) Phi checked in
+pieces only — no integrated/monolith claim. (8) Moonshot 228
+(Legendre CF convergent forcing on Pell norm) KILLED in full
+generality; no salvage, do not re-staff Hurwitz/best-
+approximation variants. Next: t17 cond2; C19 next batch 21+29
++ last gap; t12 P2 sign-off or ungated shell; t15 scorer/
+banking, t16 harvest+verify; Coleman --apply-main then
+emission; Poitou + t18 redispatches once targets on ref;
+delta formalisation, saturation/Coleman fusion, assembly,
+LTS packaging all still owed.**
+
 **As of 2026-12-21 ~12:15 PST (swarm109 headline fold of
```

## Patch 2 — `README.md` (insert new status delta above the 2026-12-21 one)

```diff
+## Status delta 2026-12-22 (lane114 fold, head `7a4d9f3`)
+
+H2 remains **OPEN**, closes=0, nothing solved/uploadable;
+estimate ~86% unconditional / ~60% LTS-submittable (judgement
+only). Since the 2026-12-21 delta below: t17 iso discharged
+(GHA 51136831968 RESULT+EXIT:0; kerDim=kerDimUpper=5,
+isoUsed=0, GRH=1; cap400 set but not load-bearing) — unlocks
+t17 cond2 staffing only, t17 not closed. Orbit spans t17 5/5,
+t18 11/11, C19 5/6 (gap 1; crack102 cells 20+24 killed,
+44/72 half-lanes banked), t12 5/7 (gap 2; small-sparse
+remainder 82 killed, P2 sign-off gated); span closes nothing.
+$\delta_{\mathrm{class}}$ paid at t9 only: t14 margin +2.144
+incl-S and t15 full-16 margin_incl_S +2.4883 (78,490 records,
+exact-verified, acceptance >= +1 met numerically) are margins,
+not payments — Poitou formalisation/Lean consumption owed,
+delta_paid=0 there; t16 32 shards dispatched, 27/32 success
+at the 2026-12-22T18:47:43Z snapshot, full-set verify and
+acceptance still owed. Coleman t8 labels 11/11 present
+(presence only; true_ann=0, promotions=0, rows 87-97 OPEN;
+2 pin drifts fixed in scope copy only, main apply owed).
+PoitouLinkage import-fix copy written but Lean-unchecked
+(dispatch guard-refused, target not on ref at lane time);
+t18 bridge pilot 0/3 (B0 maxRecDepth FAIL, A1/C0 no slot.log),
+fix copies generated, unchecked. Phi checked in pieces only.
+Moonshot 228 killed. See `STATUS.md` for the full fold.
+
 ## Status delta 2026-12-21 ~09:05 PST
```

## Patch 3 — `OBLIGATIONS.md`

### 3a. Insert dated delta above the existing 2026-12-22 §12 delta

```diff
+Dated delta 2026-12-22 (lane114 fold, head `7a4d9f3`; lane
+sheets at `d1b629d`): no row discharged by this fold; H2 open,
+closes=0, nothing uploadable. (i) §12 rows 87-97 unchanged in
+status (OPEN; 91 OPEN-PUBLISHED; 93/96/97 OPEN records):
+labels verified 11/11 verbatim, labels_missing=0 presence
+only, true_ann=0, promotions=0, fused emission still
+refusing. Two gen pin drifts (exporter, gen_cond2) make
+`--finite-only --check` REFUSE pin-drift EXIT:1; guarded fix
+in `drafts/lane114_coleman.py` scope copy only (2-line diff,
+labels byte-unchanged) — main `--apply-main` owed (verify at
+apply), then gen check EXIT:0 must be quoted before emission
+work. Stale §12 citations corrected in this fold (see 3b).
+(ii) t17 iso debt discharged at the finite layer (GHA
+51136831968 RESULT+EXIT:0, kerDim=kerDimUpper=5, isoUsed=0,
+GRH=1, cap400 not load-bearing); any row citing t17
+isoUsed=2 / kerDimUpper=7 as current is superseded — t17
+cond2, delta_class, saturation, Coleman fusion remain owed,
+no t17 closure. (iii) Delta margins are not payments:
+t15 full-16 margin_incl_S +2.4883 exact-verified and t14
++2.144 incl-S leave delta_paid=0 outside t9; t16 acceptance
+not yet established (27/32 snapshot, verify owed); Poitou
+formalisation/Lean consumption still owed, PoitouLinkage fix
+copy Lean-unchecked (guard-refused dispatch, no slot.log).
+(iv) Spans t18 11/11 / C19 5/6 / t12 5/7 discharge no row;
+t18 bridge pilot 0/3, bridge Lean row still owed.
+
 Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691`
```

### 3b. Exact substring replacements (stale §12 citations, per `lane114_coleman.md`)

Apply each replacement to **all** occurrences; no other text on
those lines changes, and no row status changes:

| # | Find (exact) | Replace with (exact) | Occurrences |
|---|---|---|---|
| 1 | `` `drafts/gen_t8_promotion.py:150-164` `` | `` `drafts/gen_t8_promotion.py:149-326` `` | 1 (§12 intro) |
| 2 | `` `drafts/gen_t8_promotion.py:158-164` `` | `` adopted block `drafts/gen_t8_promotion.py:149-326` (key subrange not re-pinned) `` | 2 (rows 94, 95) |
| 3 | `droppable to decisions-only at adoption (see placement note)` | `kept as a ledger row under the adopted default combo (not dropped)` | 1 (row 96) |
| 4 | `droppable to decisions-only at adoption, partner row 92` | `kept as a ledger row under the adopted default combo (not dropped), partner row 92` | 1 (row 97) |

Note on #2: the lane sheet gives only the adopted-block range
(gen :149-326), not per-key subranges — the replacement says so
rather than inventing line numbers. Re-pin exact key ranges at
emission time if wanted.

## Apply checklist for main

1. Apply Patch 1, 2, 3a as insertions at the anchors shown;
   apply 3b substring replacements (verify counts 1/2/1/1).
2. Before committing, re-verify the four head-sensitive items
   (warning 2): Poitou target on ref, t18 b0/c0 on ref, C19
   canonical log fold, Coleman `--apply-main` status. If any
   has already landed, amend that clause — do not fold it stale.
3. Do not carry over `lane114_status.md`'s t17-iso-owed or
   t15-partial figures anywhere (warning 1).
4. `plan.md` not patched here (out of brief scope: STATUS/
   README/OBLIGATIONS only) — fold separately if main wants it
   synced, per agents.md material-change rule.

RESULT lane115_status patch_ready=1 files=STATUS,README,OBLIGATIONS anchors_verified=1 stale_lane114_status_items=2(t17_iso_owed,t15_partial) superseded_by=t17_iso_DISCHARGED,t15_full16_+2.4883 closes=0 delta_paid=t9_only promotions=0 true_ann=0 head=7a4d9f3 git=0 status_md_edited=0 EXIT:0

## Friction footer

- Trouble: the lane114 status draft and its sibling sheets
  disagree on t17 iso and t15 (draft written from an earlier
  banked-facts brief than the lanes that then landed). Folding
  the draft verbatim would have regressed STATUS. Rule: a
  status-fold lane must diff its draft against every sibling
  sheet's RESULT line and list supersessions explicitly (done
  here, warning 1) — or be sequenced after all sibling lanes.
- Trouble: lane sheets at `d1b629d`, fold at `7a4d9f3` — four
  "owed/not-on-ref" items may already be stale at apply time.
  Rule: fold patches should mark head-sensitive clauses
  verify-at-apply (done, warning 2) rather than asserting them
  as current.
- Guessed: nothing numeric; every figure copied from the lane
  sheets. Not verified: whether the four head-sensitive items
  landed between `d1b629d` and `7a4d9f3` (no git per brief),
  and per-key gen line ranges for rows 94/95 (not in sheets).
