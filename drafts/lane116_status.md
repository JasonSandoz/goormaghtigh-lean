# lane116-10 — STATUS fold, apply-ready patch text (lane115 facts)

Repo head at brief: `7a4d9f3`; lane115 uncommitted. This file is
the **only** write. No git; `STATUS.md`/`README.md`/
`OBLIGATIONS.md` untouched. Sources read in full (sheets, not
logs): `drafts/lane115_{assembly,c19,coleman,moonshot229,poitou,
status,t12,t16,t17,t18}.md`.

**This patch supersedes `drafts/lane115_status.md` wholesale —
do not apply both.** That draft folds lane114 into the same three
anchors, but sibling lane115 lanes then advanced past it in at
least seven places (warnings below). The patches here are
cumulative: lane114 baseline facts carried from lane115_status
(t15 full-16, t14 margin, phi-in-pieces, moonshot 228, t17 iso)
plus lane115 updates, at the same anchors.

## Anchors verified at head `7a4d9f3` (exact, counts checked)

| file | anchor (exact substring) | line | count |
|---|---|---:|---:|
| STATUS.md | `**As of 2026-12-21 ~12:15 PST` | 8 | 1 |
| README.md | `## Status delta 2026-12-21 ~09:05 PST` | 18 | 1 |
| OBLIGATIONS.md | ``Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691` `` | 17 | 1 |
| OBLIGATIONS.md | `` `drafts/gen_t8_promotion.py:150-164` `` | 3467 | 1 |
| OBLIGATIONS.md | `` `drafts/gen_t8_promotion.py:158-164` `` | 3489, 3490 | 2 |
| OBLIGATIONS.md | `droppable to decisions-only at adoption (see placement note)` | 3491 | 1 |
| OBLIGATIONS.md | `droppable to decisions-only at adoption, partner row 92` | 3492 | 1 |

No `lane114`/`lane115` text, and none of runs 51140578411 /
51140591008, is present in any of the three files yet — the
insertions below are the first fold of both lanes.

## Coordinator warnings (stale/conflicting figures — do not fold)

Ceilings throughout, whole: **H2 OPEN, closes=0, nothing solved,
nothing uploadable, delta_paid at t9 only, promotions=0,
true_ann=0.** Span != closed, margin != paid, labels present !=
promoted, vacuous cond2 != leaf closure, pieces != integrated,
scope-copy emit != Lean-checked, judgement % != measured count.

1. **`lane115_status.md` is stale vs its sibling lane115 sheets**
   (it was written folding lane114 before/while lane115 landed).
   Supersessions, already used in the patches below:
   (a) Poitou: not "Lean-unchecked, guard-refused" — the import-fix
   copy **PASSED** (run 51140578411, slot EXIT:0, standard axioms);
   still delta_paid=0, consumption=0.
   (b) Coleman: not "2 pin drifts, `--apply-main` owed" — pins are
   clean at `7a4d9f3` (lane114 fix landed, finite check EXIT:0);
   the refusal was unconditional `emit_fused`, now implemented in
   scope copy only, fused output UNCHECKED, promotions=0.
   (c) t18 pilot: not 0/3 — **B0 PASS** (51140591008, EXIT:0, 8s),
   pilot 1/3; A1 still no verdict, C0 SIGTERMed a third time.
   (d) C19: not 44/72 next 21+29 — cells 21+29 killed, **48/72**,
   next batch 22+31; canonical-log fold now owed for the lane115
   21/29 logs (the lane114 canonical fold did land).
   (e) t12: union not 1,041 — quartic-ternary 78 killed, union
   **1,119**, span 5/7 unchanged, P2 still sign-off gated.
   (f) t16: not "27/32 snapshot, acceptance not established" —
   **31/32 harvested and GP-exact-verified, margin +1.8799 >= +1**
   on 31 shards; shard11 apt-hung, cancelled, redispatched
   (51141781788, in flight at sheet time). Also lane114's
   in-progress list mislabelled shard 25 for 26.
   (g) t17 cond2: not merely "staffing unlocked" — enlarged-Gamma
   cond2 is **vacuous, artefact landed, mutations 111/111**;
   generator entry + Lean row still owed, never bare "cond2=1".
   Plus new since lane115_status: assembly step4 venue blocker +
   scratch-verified patches (fields still 8, nothing applied),
   moonshot 229 killed.
2. **Interpolated/priced figures are not measurements**: t16
   shard11 W≈0.34 and full-32 margin ≈+2.22 are priced/interpolated
   (sheet says so); fold only the measured 31-shard +1.8799.
   Likewise t18 B1–B7 "~seconds each" and C0 shape "~8s" are
   shape-based expectations, not runs.
3. **Verifier labels must not merge**: t16 full set is GP-exact
   (399,595/399,595); canonical-python exact covers shard1 full
   (14,865/14,865) + shard0 partial (15,552/15,552) only. A python
   full-set pass (~2h serial / GHA) is a coordinator decision.
   t16 witness slot.logs live in GHA artifacts + `/tmp`, not banked
   in repo — commit/banking owed before quoting as banked.
4. **No RESULT token** in the Poitou slot.log (EXIT:0 + axioms line
   is the score); do not write "RESULT+EXIT" for run 51140578411.
   Assembly steps 6/7 "green" is brief-only: no banked log names
   bridge sha `0b7fda05…` — unquotable from repo until folded.
5. **Estimates**: STATUS ~84%/~58% and README ~81%/~55% are stale;
   patches carry ~86% unconditional / ~60% LTS-submittable as
   judgement only, not re-measured this lane (assembly sheet:
   wiring 8→7 moves no %).
6. Head-sensitive at apply time (lane115 uncommitted): shard11
   redispatch outcome, C19 canonical log fold, Coleman main
   landing, Poitou original-file import fold, t18 split/B1–B7
   dispatch, assembly venue pre-image sha. Re-check before quoting
   any "owed/in flight" clause as current.

## Patch 1 — `STATUS.md` (insert new headline above the 2026-12-21 one)

```diff
 Labelled hypotheses: `OBLIGATIONS.md`. External references:
 `REFERENCES.md`.
 
+**As of 2026-12-22 (lane114+lane115 fold at head `7a4d9f3`;
+supersedes the 2026-12-21 ~12:15 headline below where they
+conflict, all other labels/ceilings stand; supersedes the
+unapplied `drafts/lane115_status.md` draft — do not fold both).
+H2 OPEN, closes=0, nothing solved, nothing uploadable.
+Judgement estimate only (not a measured count): ~86%
+unconditional / ~60% LTS-submittable. Landed/changed, ceilings
+whole: (1) t17: iso DISCHARGED (GHA 51136831968, RESULT+EXIT:0):
+kerDim=kerDimUpper=5, isoUsed 2->0, depUsed=0, exactTests=72,
+cap400 set but NOT load-bearing (72 < old cap 120), cond1=1,
+sigma 35/35, GRH=1. Enlarged-Gamma cond2 now VACUOUS:
+Gamma=<D0,D3,D11,crack21_deg16,crack30_deg8> spans F2^5, sigma
+injective, pi2(Gamma)=im(sigma) (32=32, index 1, exclusions
+empty), q_computed=0, halving not applicable/not run;
+independent verifier EXIT:0, artefact
+`drafts/lane115_t17_enlarged_verify.json`, mutations 111/111,
+v4 export banked (sha256 05e636f3...). Quotable only whole:
+cond2 vacuous enlarged-route, GRH=1 (certify 0/0), Stage-1 not
+true-Ann — never bare "t17 cond2=1"; generator entry + Lean
+bridge row still owed, delta_class/Coleman/saturation owed,
+no closure. (2) Orbit spans: t17 5/5, t18 11/11 (cond2 vacuous
+pending Lean row), C19 5/6 gap c5+c6=1, t12 5/7 gap 2; span
+alone closes nothing. C19 crack102 deg17 cells 21+29 killed
+locally, 4/4 half-lanes EXIT:0, hits=0; banked 48/72 half-lanes
+(24/36 cells), tested 1,404,282,880/2,110,524,416 (66.5%),
+remaining 24 half-lanes / 12 cells (0,22,25-28,30-35; corners
+0/30/35 G4-held), next batch 22+31; isoUsed=1, kerDimUpper=7,
+GRH=1; canonical-log fold of the lane115 21/29 logs owed before
+re-dispatch (canonical re-grep alone reads 44/72). t12
+quartic-ternary remainder 78 killed EXIT:0 (diagnostic factor
+screen, not a formal P4/P2 dispatch); banked union 1,119
+canonical v (full deg<=4 ternary box covered); cheapest next
+ungated cell d=+/-9 sparse ring (89); P2 pilot still sign-off
+gated (signed=0, not run). (3) Delta_class: PAID at t9 only.
+t14 margin +2.144 incl-S is a numeric margin, not payment.
+t15 BDDF pairing FULL-16 complete and exact-verified: 78,490
+records, W=44.6768, W_S=6.1000125633, ceiling 48.2885,
+margin_incl_S=+2.4883, acceptance (>= +1) MET numerically;
+delta_paid=0, Poitou formalisation/Lean consumption owed,
+single-harness scorer + artefact banking owed. t16: 31/32
+shards harvested (RESULT+EXIT:0 in every slot.log),
+candidates=paired=399,595, skipped=0, dupes=0, GP-exact-verified
+399,595/399,595 (canonical-python: shard1 full + shard0 partial
+only, full python pass is a coordinator decision); W_verified31
+=48.6857, ceiling 55.9937, W_S(all)=9.1879288114,
+margin_incl_allS=+1.8799 on 31 shards, >= +1 acceptance met
+numerically without shard11; shard11 apt-hung in Install
+PARI/GP, cancelled, redispatched unchanged as run 51141781788
+(in flight at lane time; harvest + verify owed, no cap change
+authorised); delta_paid=0, poitou_owed=1, grh=1, certified=0.
+(4) Poitou: import-fix copy `drafts/lane114_poitou.lean` (1007
+lines, sorry=0) Lean PASSED, run 51140578411 at head 7a4d9f3,
+slot EXIT:0 (no RESULT token in slot.log), axioms exactly
+[propext, Classical.choice, Quot.sound], 2 cosmetic linter
+warnings. Buys pin-correct imports only:
+`delta_class_le_of_linkage` is hypothesis-projection, linkage
+fields (incl. m1, gated on BDF08 waiver-vs-fetch) remain owed,
+consumption=0, delta_paid=0, poitou_owed=1, GRH=1; folding the
+3-line fix into original `drafts/PoitouLinkage.lean` still owed.
+(5) Coleman t8: labels 11/11 verbatim, labels_missing=0 presence
+only, rows 87-97 OPEN (91 OPEN-PUBLISHED), true_ann=0,
+promotions=0. Pins clean at this head (finite check EXIT:0);
+refusal diagnosed as unconditional `emit_fused` refusal, now
+implemented in scope copy `drafts/lane115_coleman.py` only:
+fused emission 320 lines, emit+check byte-identical EXIT:0,
+verify toy 47/47, Lean UNCHECKED, package_terms=0 (cert layer
+only, package layer is a separate main decision), row 98 still
+owed. Main landing (apply to gen, emit, row 98, Lean check,
+axioms, mutations) all owed; no promotion claim. (6) t18
+enlarged bridge pilot 1/3: B0 PASS (run 51140591008, slot
+EXIT:0, 8s, eq_chunk0 decide+kernel; maxRecDepth 10000 measured
+sufficient); A1 still NO VERDICT; C0 NO VERDICT, SIGTERM 143 a
+third time (~91s, no slot.log, not a math FAIL). Split copies
+`drafts/lane115_t18_c0_{shape,nodup_pi}.lean` generated
+(nodup_im dropped as eq-redundant), unchecked; B1-B7 should
+pass in ~seconds each once maxRecDepth prepended (expectation,
+not measured); do not dispatch any C chunk same-shape bundled.
+t18 bridge still unquoted, delta_paid=0. (7) Assembly: fields
+still 8, step4 NOT applied; sole blocker is venue (heavy-slot
+builds no repo deps, kill olean absent, local RSS exceeds host).
+Venue patch + step4 patch scratch-verified (applier dry-run
+fields 8->7, out sha 4e3ea054...; venue pre-image sha f3a4219b...
+must match at apply or STOP/regenerate); steps 6/7 green is
+brief-only until its slot.log is folded. Wiring moves no %,
+closes=0. (8) Phi checked in pieces only — no integrated/
+monolith claim. (9) Moonshots 228 (Legendre CF/Pell) and 229
+(big Witt ghost integrality; a_p integral iff p∤y-1, integral
+iff y=2, false on t=1 solutions e.g. x=2,y=6) KILLED, no
+salvage beyond known parity/mod-3 screens; do not re-staff
+variants. Next: t17 generator+Lean row; C19 canonical fold then
+22+31 + last gap; t12 P2 sign-off or d9 ring; t15 scorer/banking,
+t16 shard11 harvest; Poitou field discharge + consumption;
+Coleman main landing; t18 B1-B7 + C0 splits + A1; assembly venue
+commit + smoke + step4; delta formalisation, saturation/
+Coleman fusion, LTS packaging all still owed.**
+
 **As of 2026-12-21 ~12:15 PST (swarm109 headline fold of
```

## Patch 2 — `README.md` (insert new status delta above the 2026-12-21 one)

```diff
+## Status delta 2026-12-22 (lane114+lane115 fold, head `7a4d9f3`)
+
+H2 remains **OPEN**, closes=0, nothing solved/uploadable;
+estimate ~86% unconditional / ~60% LTS-submittable (judgement
+only; supersedes the 2026-12-21 delta below where they
+conflict). Since then: t17 iso discharged (GHA 51136831968
+RESULT+EXIT:0; kerDim=kerDimUpper=5, isoUsed=0, GRH=1, cap400
+not load-bearing) and enlarged-$\Gamma$ cond2 shown vacuous
+($\pi_2(\Gamma)=\mathrm{im}(\sigma)$, 32=32, $q$=0, artefact +
+mutations 111/111; generator/Lean row owed, never bare
+"cond2=1", t17 not closed). Orbit spans t17 5/5, t18 11/11,
+C19 5/6 (gap 1; crack102 cells 21+29 killed, 48/72 half-lanes
+banked, next 22+31), t12 5/7 (gap 2; quartic-ternary 78 killed,
+union 1,119, P2 sign-off gated); span closes nothing.
+$\delta_{\mathrm{class}}$ paid at t9 only: t14 margin +2.144
+incl-S, t15 full-16 margin_incl_S +2.4883 (78,490 records,
+exact-verified) and t16 margin_incl_allS +1.8799 on 31/32
+shards (399,595 records GP-exact-verified, shard11 redispatched
+51141781788) are numeric margins, not payments — Poitou
+formalisation/Lean consumption owed, delta_paid=0 there.
+PoitouLinkage import-fix copy Lean PASSED (51140578411, slot
+EXIT:0, standard axioms; hypothesis-projection only,
+consumption=0). Coleman t8 labels 11/11 present (presence only;
+true_ann=0, promotions=0, rows 87-97 OPEN; `emit_fused`
+implemented in scope copy, fused output Lean-unchecked).
+t18 bridge pilot 1/3 (B0 PASS EXIT:0 8s; A1/C0 no verdict, C0
+SIGTERMed a third time; split copies generated, unchecked).
+Assembly fields still 8 (step4 venue-blocked, patches
+scratch-verified, nothing applied). Phi checked in pieces only.
+Moonshots 228/229 killed. See `STATUS.md` for the full fold.
+
 ## Status delta 2026-12-21 ~09:05 PST
```

## Patch 3 — `OBLIGATIONS.md`

### 3a. Insert dated delta above the existing 2026-12-22 §12 delta

```diff
+Dated delta 2026-12-22 (lane114+lane115 fold, head `7a4d9f3`):
+no row discharged by this fold; H2 open, closes=0, nothing
+uploadable. (i) §12 rows 87-97 unchanged in status (OPEN; 91
+OPEN-PUBLISHED; 93/96/97 OPEN records): labels 11/11 verbatim,
+labels_missing=0 presence only, true_ann=0, promotions=0. Gen
+pins clean at this head (finite check EXIT:0; the lane114 pin
+drifts have landed — any "pin-drift/--apply-main owed" note is
+superseded). `emit_fused` refusal diagnosed (unconditional) and
+implemented in scope copy `drafts/lane115_coleman.py` only:
+fused emission 320 lines, emit+check EXIT:0, verify toy 47/47,
+Lean UNCHECKED, cert layer only (package_terms=0), row 98 still
+owed; main landing + Lean check + axioms + mutations owed
+before any promotion language. Stale §12 citations corrected in
+this fold (see 3b). (ii) t17 iso debt discharged at the finite
+layer (GHA 51136831968 RESULT+EXIT:0, kerDim=kerDimUpper=5,
+isoUsed=0, GRH=1, cap400 not load-bearing) and enlarged-Gamma
+cond2 vacuous (pi2=im(sigma) 32=32, q_computed=0, artefact
+`drafts/lane115_t17_enlarged_verify.json`, mutations 111/111);
+any row citing t17 isoUsed=2 / kerDimUpper=7 / 30- or
+16-exclusion halving as current is superseded — generator entry
++ Lean row, delta_class, saturation, Coleman fusion remain
+owed, no t17 closure, never bare "cond2=1". (iii) Delta margins
+are not payments: t15 full-16 +2.4883 exact-verified, t16
++1.8799 on 31/32 shards GP-exact-verified (shard11 redispatched
+51141781788, harvest owed; canonical-python full-set pass not
+done), t14 +2.144 incl-S all leave delta_paid=0 outside t9.
+PoitouLinkage import-fix copy Lean PASSED (51140578411, slot
+EXIT:0, standard axioms) as hypothesis-projection only:
+linkage fields + consumption still owed, delta_paid=0,
+poitou_owed=1; original-file import fold owed. (iv) Spans
+t18 11/11 / C19 5/6 (48/72 half-lanes, next 22+31) / t12 5/7
+(union 1,119) discharge no row; t18 bridge pilot 1/3 (B0 PASS,
+A1/C0 no verdict), bridge Lean row still owed. (v) Assembly
+fields still 8; step4 venue/step4 patches scratch-verified,
+nothing applied, steps 6/7 log unfolded — no assembly row
+moves.
+
 Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691`
```

### 3b. Exact substring replacements (stale §12 citations)

Carried from `lane115_status.md` Patch 3b (per
`lane114_coleman.md`); occurrence counts re-verified at head
`7a4d9f3` above (1/2/1/1). Apply each to **all** occurrences; no
other text on those lines changes, and no row status changes:

| # | Find (exact) | Replace with (exact) | Occurrences |
|---|---|---|---:|
| 1 | `` `drafts/gen_t8_promotion.py:150-164` `` | `` `drafts/gen_t8_promotion.py:149-326` `` | 1 (§12 intro, :3467) |
| 2 | `` `drafts/gen_t8_promotion.py:158-164` `` | `` adopted block `drafts/gen_t8_promotion.py:149-326` (key subrange not re-pinned) `` | 2 (rows 94, 95; :3489-3490) |
| 3 | `droppable to decisions-only at adoption (see placement note)` | `kept as a ledger row under the adopted default combo (not dropped)` | 1 (row 96, :3491) |
| 4 | `droppable to decisions-only at adoption, partner row 92` | `kept as a ledger row under the adopted default combo (not dropped), partner row 92` | 1 (row 97, :3492) |

Note on #2: sheets give only the adopted-block range
(gen :149-326), not per-key subranges — the replacement says so
rather than inventing line numbers.

## Apply checklist for main

1. Apply Patch 1, 2, 3a as insertions at the anchors shown;
   apply 3b substring replacements (verify counts 1/2/1/1).
   Do **not** also apply `drafts/lane115_status.md`.
2. Before committing, re-verify the head-sensitive items
   (warning 6): shard11 run 51141781788 outcome, C19 canonical
   log fold for cells 21/29, Coleman main landing, Poitou
   original-file fold, t18 B1–B7/C0-split dispatch, assembly
   venue pre-image sha `f3a4219b…`. Amend any clause that has
   already landed — do not fold it stale.
3. Bank/commit lane115 artefacts the patches cite (t16 witness
   logs are GHA/`/tmp` only; C19 logs under lane names) or the
   folded text cites unbanked evidence.
4. `plan.md` not patched here (out of brief scope: STATUS/
   README/OBLIGATIONS only) — fold separately if main wants it
   synced, per agents.md material-change rule.

RESULT lane116_status patch_ready=1 files=STATUS,README,OBLIGATIONS anchors_verified=7 supersedes=lane115_status_wholesale stale_items=7(poitou,coleman_pins,t18_pilot,c19_48of72,t12_union1119,t16_31of32_+1.8799,t17_cond2_vacuous) plus_new=assembly_venue,moonshot229 closes=0 delta_paid=t9_only promotions=0 true_ann=0 head=7a4d9f3 git=0 status_md_edited=0 EXIT:0

## Friction footer

- Trouble: two consecutive status-fold drafts (lane115_status
  folding lane114, this one folding lane115) each had to supersede
  the previous unapplied draft, because sibling lanes land faster
  than the fold is applied and the anchors never move. Rule: a
  status-fold patch should state up front whether it supersedes
  or stacks on any unapplied predecessor (done here), and main
  should apply-or-kill fold drafts same-turn; two live fold drafts
  at the same anchor is a double-apply waiting to happen.
- Trouble: the same figures recur at three strengths across
  sheets (measured / priced-interpolated / shape-expectation:
  t16 +1.8799 vs ≈+2.22, t18 B0 8s vs B1–B7 "~seconds", GP-exact
  vs python-exact). Rule: fold patches label each number's
  strength inline (done: warnings 2–3) rather than letting the
  strongest reading win by default.
- Guessed: nothing numeric; every figure copied from the lane115
  sheets (lane114 baseline figures via lane115_status, flagged as
  such). Not verified: shard11 redispatch outcome and the other
  head-sensitive items in warning 6 (no git / no dispatch per
  brief), per-key gen line ranges for rows 94/95 (not in sheets),
  and whether ~86%/~60% still reflects main's judgement.
