# lane117-9 — STATUS fold, apply-ready patch text (lane114+115+116 facts)

**Verdict: apply-ready, cumulative. H2 OPEN, closes=0, nothing
solved, nothing uploadable, delta_paid=0 at every slice except
t9, promotions=0, true_ann=0. Judgement unchanged: ~86%
unconditional / ~60% LTS-submittable (judgement only, not
re-measured; no lane116 result moves it — margins, spans,
vacuous cond2 and slot EXIT:0s below close no leaf). Margin !=
paid, span != closed, labels present != promoted, pieces/slots
!= integrated, scope-copy emit != Lean-checked.**

Repo head at brief and verified: `b314a9f`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. This file is the
**only** write. No git writes; `STATUS.md`/`plan.md`/`README.md`/
`OBLIGATIONS.md`/`agents.md` untouched. Sources read in full:
`drafts/lane116_status.md`, `drafts/lane116_t16.md`; verdicts/
RESULT lines skimmed for all other `drafts/lane116_*.md`
(assembly, c19, coleman, moonshot230, poitou, t12, t17, t18).
Slot outcomes at head `b314a9f` verified read-only via `gh run
list/view --log` (target from each run's guard line) — see
warning 2; those runs postdate the lane116 sheets.

**This patch supersedes `drafts/lane116_status.md` (and the
already-superseded `drafts/lane115_status.md`) wholesale — do
not apply more than one.** Neither predecessor was ever applied:
at `b314a9f` none of STATUS/plan/README/OBLIGATIONS/agents.md
contains any `lane114`/`lane115`/`lane116` text (grep count 0
each), so the insertions below are the first fold of all three
lanes, cumulative, at the same anchors lane116_status verified
plus new plan.md/agents.md anchors.

## Anchors verified at head `b314a9f` (exact, counts checked)

| file | anchor (exact substring) | line | count |
|---|---|---:|---:|
| STATUS.md | `**As of 2026-12-21 ~12:15 PST` | 8 | 1 |
| README.md | `## Status delta 2026-12-21 ~09:05 PST` | 18 | 1 |
| OBLIGATIONS.md | ``Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691` `` | 17 | 1 |
| OBLIGATIONS.md | `` `drafts/gen_t8_promotion.py:150-164` `` | 3467 | 1 |
| OBLIGATIONS.md | `` `drafts/gen_t8_promotion.py:158-164` `` | 3489, 3490 | 2 |
| OBLIGATIONS.md | `droppable to decisions-only at adoption (see placement note)` | 3491 | 1 |
| OBLIGATIONS.md | `droppable to decisions-only at adoption, partner row 92` | 3492 | 1 |
| plan.md | `## Execution fold 2026-12-21 ~09:06 PST (supersedes below where conflicts)` | 3 | 1 |
| agents.md | `## Minimal imports rule (Jason, 2026-12-19)` | 716 | 1 |

No stale anchors: every lane116_status anchor is still present
exactly once (twice for the known rows-94/95 citation) at the
same line numbers, despite two intervening commits (`5c75c58`
lane115, `b314a9f` lane116) — those commits touched `drafts/`
only as far as these five files are concerned.

## Coordinator warnings (supersessions — do not fold stale)

1. **lane116_status is stale vs lane116 sibling sheets + the
   `b314a9f` slot wave.** Supersessions, already used below:
   (a) t16: not 31/32 +1.8799 with shard11 in flight — **full
   32/32, margin incl-all-S +2.2167** (lane116_t16, §Patch 1.3).
   The +1.8799 figure survives only as the 31-shard control.
   (b) C19: not 48/72 next 22+31 — cells 22+31 killed,
   **52/72 half-lanes**, next batch 25+32 (lane116_c19).
   (c) t12: not union 1,119 / d9 next — d=±9 ring 89 killed,
   **union 1,208**, next ungated d=±10 ring 90 (lane116_t12).
   (d) t17 cond2 bridge: not merely "generator entry + Lean row
   owed" — bridge row is apply-ready scope-copy AND its slots
   were dispatched at `b314a9f` and **SIGTERMed with no
   verdict** (warning 2); Lean row still owed, never bare
   "cond2=1".
   (e) Poitou: not only the lane114 import-fix PASS — the
   lane116 consumption adapter also **PASSED its slot**
   (51148246381, EXIT:0, standard axioms ×3); still
   delta_paid=0, no cert literal, fields owed.
   (f) Coleman: not lane115's 320-line fused emit — lane116
   audit found/fixed **6 defects** in scope copy, fused now
   378 lines, verify 74/74, still Lean UNCHECKED, promotions=0.
   (g) t18: not pilot 1/3 — wave 1 dispatched at `b314a9f`,
   **19/19 slots EXIT:0** (B1–B7, C0–C7 shape, A1 ×4);
   C nodup_pi chunks not yet dispatched (warning 2).
   (h) Assembly: not two separate scratch patches — single
   combined apply-ready patch `drafts/lane116_assembly.patch`
   (sha256 154fbfec…), apply-check clean, still NOT applied,
   fields still 8.
   (i) Moonshot 230 (Aurifeuillean Φ split) KILLED, joining
   228/229.
   Carried unchanged from lane116_status (lane114/115 facts):
   t17 iso discharged, t15 full-16 +2.4883, t14 +2.144 incl-S,
   phi in pieces only, Poitou import-fix PASS 51140578411,
   Coleman pins clean / labels 11/11 presence only.
2. **Slot wave at `b314a9f` (verified this lane, read-only;
   outcomes, not just dispatch).** 22 heavy-slot runs created
   2026-12-22T19:23:38Z–19:25:20Z, all completed by poll time:
   - t17 bridge `drafts/lane116_t17_bridge.lean` run
     **51148214964: failure, exit code 143 (SIGTERM)** ~146s
     into Run slot; t17 axioms `drafts/lane116_t17_axioms.lean`
     run **51148230432: failure, exit code 143**. No RESULT, no
     EXIT line, no Lean error in either log — **no verdict, not
     a math FAIL**; do not fold as "bridge failed" or "bridge
     passed". Re-dispatch/split decision is main's (protected
     slot, do not cancel ~90–150s in; cf. lane114/115 C0).
   - Poitou adapter `drafts/lane116_poitou.lean` run
     **51148246381: success, EXIT:0**, axioms exactly
     [propext, Classical.choice, Quot.sound] for
     `delta_class_le_of_linkage`, `linkage_to_bddfHyp`,
     `budget_of_linkage`. No RESULT token claimed.
   - t18 wave 1, all success EXIT:0 (no RESULT token claimed):
     B1–B7 runs 51148263484, 51148281493, 51148300400,
     51148317350, 51148334583, 51148355443, 51148367489;
     C0–C7 shape runs 51148382244, 51148403205, 51148419423,
     51148437301, 51148455847, 51148473355, 51148489254,
     51148504584; A1 inv_eq/inv_len/mem_lemma/assembly runs
     51148525044, 51148539183, 51148556650, 51148574359.
     **Not dispatched:** C0–C7 nodup_pi (wave 2, cost
     unmeasured, isolate/do-not-cancel), A1 fallback chunks
     (unneeded unless assembly integration says otherwise).
     t18 bridge as a whole is still not integrated/quoted as
     one theorem; cond2 vacuous pending that integration.
   Head-sensitive: any re-dispatch of t17 bridge/axioms or t18
   nodup_pi after this sheet supersedes the "owed" clauses —
   re-check run list before applying if time has passed.
3. **Units, stated exactly as sources state them.** C19:
   52/72 **half-lanes** = 26/36 cells killed; tested
   1,520,623,104/2,110,524,416; remaining 20 half-lanes /
   10 cells (0,25,26,27,28,30,32,33,34,35; corners 0/30/35
   G4-held). Do not write "52/72 cells". t16: GP-exact-verified
   412,437/412,437 full set; canonical-python exact still only
   shard1 full + shard0 partial — full python pass remains a
   coordinator decision. t16 witness slot.logs: GHA artifacts +
   scratch, banking/commit of the lane116 t16 logs owed before
   quoting as banked (lane116 files themselves are committed
   at `b314a9f`; the 31 lane115 shard logs were /tmp-resident).
4. **Estimates**: STATUS ~84%/~58%, README/plan ~81%/~55% are
   stale; patches carry ~86%/~60% as judgement only. Nothing in
   lane116 (t16 margin completion, t18 wave-1 EXIT:0s, Poitou
   adapter PASS, C19/t12 box shrinkage, moonshot 230 kill)
   closes a leaf or discharges delta/saturation/Coleman debt,
   so no % move is claimed.
5. Assembly steps 6/7 "green" remains brief-only (no banked log
   naming bridge sha `0b7fda05…`); venue pre-image sha
   `f3a4219b…` must match at apply or STOP/regenerate
   (lane116_assembly re-verified pre-images at `7a4d9f3`;
   re-verify at apply head).

## Patch 1 — `STATUS.md` (insert new headline above the 2026-12-21 one)

```diff
 Labelled hypotheses: `OBLIGATIONS.md`. External references:
 `REFERENCES.md`.
 
+**As of 2026-12-22 (lane114+lane115+lane116 fold at head
+`b314a9f`; supersedes the 2026-12-21 ~12:15 headline below
+where they conflict, all other labels/ceilings stand;
+supersedes the unapplied `drafts/lane115_status.md` and
+`drafts/lane116_status.md` drafts — do not fold more than one).
+H2 OPEN, closes=0, nothing solved, nothing uploadable.
+Judgement estimate only (not a measured count, unchanged):
+~86% unconditional / ~60% LTS-submittable. Landed/changed,
+ceilings whole: (1) t17: iso DISCHARGED (GHA 51136831968,
+RESULT+EXIT:0): kerDim=kerDimUpper=5, isoUsed 2->0, depUsed=0,
+exactTests=72, cap400 set but NOT load-bearing (72 < old cap
+120), cond1=1, sigma 35/35, GRH=1. Enlarged-Gamma cond2
+VACUOUS: Gamma=<D0,D3,D11,crack21_deg16,crack30_deg8> spans
+F2^5, sigma injective, pi2(Gamma)=im(sigma) (32=32, index 1,
+exclusions empty), q_computed=0, halving not applicable/not
+run; independent verifier EXIT:0, artefact
+`drafts/lane115_t17_enlarged_verify.json`, mutations 111/111,
+v4 export banked (sha256 05e636f3...). Bridge row apply-ready
+scope-copy (`drafts/lane116_t17_bridge.lean` sha256 fb450f3f...,
+gen patch + regressions byte-identical, mutations 34/34) but
+its slots at this head gave NO VERDICT: bridge run 51148214964
+and axioms run 51148230432 both SIGTERM exit 143, no RESULT/
+EXIT, no Lean error — not a math FAIL, Lean row still owed.
+Quotable only whole: cond2 vacuous enlarged-route, GRH=1
+(certify 0/0), Stage-1 not true-Ann — never bare "t17
+cond2=1"; delta_class/Coleman/saturation owed, no closure.
+(2) Orbit spans: t17 5/5, t18 11/11 (cond2 vacuous pending
+bridge integration), C19 5/6 gap c5+c6=1, t12 5/7 gap 2; span
+alone closes nothing. C19 crack102 deg17 cells 22+31 killed
+locally, 4/4 half-lanes EXIT:0, hits=0 (batch tested
+116,340,224); banked 52/72 half-lanes (26/36 cells), tested
+1,520,623,104/2,110,524,416, remaining 20 half-lanes / 10
+cells (0,25-28,30,32-35; corners 0/30/35 G4-held), next batch
+25+32; isoUsed=1, kerDimUpper=7, GRH=1; canonical-log fold of
+lane115/116 cell logs owed (canonical re-grep alone under-reads).
+t12 d=+/-9 sparse ring 89 killed EXIT:0 (diagnostic screen,
+not a formal P4/P2 dispatch); banked union 1,208 canonical v;
+next ungated d=+/-10 ring (90); P2 pilot still sign-off gated
+(signed=0, not run). (3) Delta_class: PAID at t9 only.
+t14 margin +2.144 incl-S is a numeric margin, not payment.
+t15 BDDF pairing FULL-16 complete and exact-verified: 78,490
+records, W=44.6768, W_S=6.1000125633, ceiling 48.2885,
+margin_incl_S=+2.4883, acceptance (>= +1) MET numerically;
+delta_paid=0, Poitou formalisation/Lean consumption owed,
+single-harness scorer + artefact banking owed. t16 FULL 32/32:
+shard11 run 51144986621 success (RESULT+EXIT:0 in slot.log;
+prior attempts 51137130905/51141781788 apt-hung, cancelled),
+candidates=paired=412,437, skipped=rejected=dupes=0,
+GP-exact-verified 412,437/412,437 (canonical-python: shard1
+full + shard0 partial only, full python pass is a coordinator
+decision); W_verified32=49.022508, ceiling 55.9937,
+W_S(all)=9.1879288114, margin_incl_allS=+2.2167, >= +1
+acceptance met numerically, no further producer shards/B0
+raise needed; delta_paid=0, poitou_owed=1, grh=1, certified=0.
+Margin != paid at t14/t15/t16. (4) Poitou: import-fix copy
+`drafts/lane114_poitou.lean` Lean PASSED (run 51140578411,
+slot EXIT:0, no RESULT token, axioms standard three), and
+consumption adapter `drafts/lane116_poitou.lean` (1097 lines,
+sha256 dd6a8c14..., lane114 prefix verbatim + 90-line adapter:
+linkage_to_bddfHyp, budget_of_linkage ker+deltaClass<=t-3,
+row arithmetic exact slack 0 at t10/t11/t12/C13/t14) Lean
+PASSED at this head (run 51148246381, EXIT:0, axioms exactly
+[propext, Classical.choice, Quot.sound] x3). Buys wiring only:
+no concrete BDDFCertData literal exists in-repo, linkage
+fields (22 non-trivial; m1 gated on BDF08 waiver-vs-fetch)
+remain owed, consumption into assembly=0, delta_paid=0,
+poitou_owed=1, GRH=1; 3-line import-fix patch for original
+`drafts/PoitouLinkage.lean` apply-ready, unapplied. Next
+substantive step: one cert literal + checkBDDFMargin decide.
+(5) Coleman t8: labels 11/11 verbatim, labels_missing=0
+presence only, rows 87-97 OPEN (91 OPEN-PUBLISHED), row 98
+owed, true_ann=0, promotions=0. Pins clean (finite check
+EXIT:0). `emit_fused` implemented in scope copy, then lane116
+audit found/fixed 6 defects in scope copy
+`drafts/lane116_coleman.py` (hfact rw Lean defect, alpha0-unit
+binding, label digests 11/11, import scan, cond2 extraction
+9/9 independent, consumption honesty documented): fused
+emission 378 lines (sha256 cdf94c94...), emit+check
+byte-identical EXIT:0, verify 74/74, Lean UNCHECKED,
+package_terms=0 (cert layer only). Main landing (apply to gen,
+emit, row 98, Lean check, axioms, mutations) all owed; no
+promotion claim. (6) t18 enlarged bridge: pilot B0 PASS
+(51140591008, EXIT:0, 8s) and wave 1 at this head 19/19 slots
+EXIT:0 — B1-B7 (maxRecDepth 10000 fixed; runs 51148263484,
+51148281493, 51148300400, 51148317350, 51148334583,
+51148355443, 51148367489), C0-C7 shape (51148382244,
+51148403205, 51148419423, 51148437301, 51148455847,
+51148473355, 51148489254, 51148504584), A1 inverse-witness
+inv_eq/inv_len/mem_lemma/assembly (51148525044, 51148539183,
+51148556650, 51148574359). C0-C7 nodup_pi NOT dispatched
+(wave 2 owed, cost unmeasured, isolate/do-not-cancel;
+nodup_im dropped as eq-redundant); bridge not yet integrated/
+quoted as one theorem, delta_paid=0. (7) Assembly: fields
+still 8, step4 NOT applied; single apply-ready patch
+`drafts/lane116_assembly.patch` (sha256 154fbfec..., 2 files
++45/-4: heavy-slot repo_deps venue + bridge step4),
+git apply --check clean both orders/staged/atomic, post shas
+workflow 06287bb2... / bridge 4e3ea054... (fields 8->7);
+venue-first is a dispatch constraint, not a patch conflict;
+pre-image shas must match at apply or STOP/regenerate; steps
+6/7 green brief-only until its slot.log is folded. Wiring
+moves no %, closes=0. (8) Phi checked in pieces only — no
+integrated/monolith claim. (9) Moonshots 228 (Legendre CF/
+Pell), 229 (big Witt ghost integrality) and 230 (Aurifeuillean
+split of Phi_{2t}(y), t=2 mod 4; split requires y=2u^2, prime
+counterexamples t6_y30/t10_y54/t18_y30, no mod-3 obstruction)
+KILLED, no salvage beyond known screens; do not re-staff
+variants. Next: t17 bridge re-dispatch/split (protected slot);
+C19 canonical fold then 25+32 + last gap + iso; t12 P2 sign-off
+or d10 ring; t15 scorer/banking, t16 cert-literal/Poitou
+consumption; Coleman main landing + Lean check; t18 nodup_pi
+wave 2 + bridge integration; assembly venue commit + smoke +
+step4; delta formalisation, saturation/Coleman fusion, LTS
+packaging all still owed.**
+
 **As of 2026-12-21 ~12:15 PST (swarm109 headline fold of
```

## Patch 2 — `README.md` (insert new status delta above the 2026-12-21 one)

```diff
+## Status delta 2026-12-22 (lane114+lane115+lane116 fold, head `b314a9f`)
+
+H2 remains **OPEN**, closes=0, nothing solved/uploadable;
+estimate ~86% unconditional / ~60% LTS-submittable (judgement
+only, unchanged; supersedes the 2026-12-21 delta below where
+they conflict). Since then: t17 iso discharged (GHA
+51136831968 RESULT+EXIT:0; kerDim=kerDimUpper=5, isoUsed=0,
+GRH=1, cap400 not load-bearing) and enlarged-$\Gamma$ cond2
+shown vacuous ($\pi_2(\Gamma)=\mathrm{im}(\sigma)$, 32=32,
+$q$=0, artefact + mutations 111/111; bridge-row slots
+51148214964/51148230432 SIGTERMed, no verdict, Lean row owed,
+never bare "cond2=1", t17 not closed). Orbit spans t17 5/5,
+t18 11/11, C19 5/6 (gap 1; crack102 cells through 22+31
+killed, 52/72 half-lanes banked, next 25+32), t12 5/7 (gap 2;
+d=±9 ring killed, union 1,208, P2 sign-off gated); span closes
+nothing. $\delta_{\mathrm{class}}$ paid at t9 only: t14
+margin +2.144 incl-S, t15 full-16 margin_incl_S +2.4883
+(78,490 records, exact-verified) and t16 full-32/32
+margin_incl_allS +2.2167 (412,437 records GP-exact-verified,
+shard11 run 51144986621) are numeric margins, not payments —
+Poitou formalisation/Lean consumption owed, delta_paid=0
+there. PoitouLinkage import-fix copy (51140578411) and
+consumption adapter (51148246381) Lean PASSED (EXIT:0,
+standard axioms; wiring only, no cert literal, consumption=0).
+Coleman t8 labels 11/11 present (presence only; true_ann=0,
+promotions=0, rows 87-97 OPEN; `emit_fused` + 6 audit fixes in
+scope copy, fused output Lean-unchecked). t18 bridge wave 1
+19/19 slots EXIT:0 (B1–B7, C0–C7 shape, A1; nodup_pi wave 2
+owed, bridge not integrated). Assembly fields still 8 (single
+apply-ready patch, nothing applied). Phi checked in pieces
+only. Moonshots 228/229/230 killed. See `STATUS.md` for the
+full fold.
+
 ## Status delta 2026-12-21 ~09:05 PST
```

## Patch 3 — `OBLIGATIONS.md`

### 3a. Insert dated delta above the existing 2026-12-22 §12 delta

```diff
+Dated delta 2026-12-22 (lane114+lane115+lane116 fold, head
+`b314a9f`): no row discharged by this fold; H2 open, closes=0,
+nothing uploadable. (i) §12 rows 87-97 unchanged in status
+(OPEN; 91 OPEN-PUBLISHED; 93/96/97 OPEN records): labels 11/11
+verbatim, labels_missing=0 presence only, true_ann=0,
+promotions=0, row 98 still owed. Gen pins clean (finite check
+EXIT:0; any "pin-drift/--apply-main owed" note is superseded).
+`emit_fused` implemented in scope copy and lane116-audited
+(6 defects found/fixed in `drafts/lane116_coleman.py`: hfact
+Lean defect, alpha0 binding, label digests 11/11, import scan,
+cond2 extraction 9/9, consumption documented); fused 378 lines
+sha256 cdf94c94..., emit+check EXIT:0, verify 74/74, Lean
+UNCHECKED, cert layer only (package_terms=0); main landing +
+Lean check + axioms + mutations owed before any promotion
+language. Stale §12 citations corrected in this fold (see 3b).
+(ii) t17 iso debt discharged at the finite layer (GHA
+51136831968 RESULT+EXIT:0, kerDim=kerDimUpper=5, isoUsed=0,
+GRH=1, cap400 not load-bearing) and enlarged-Gamma cond2
+vacuous (pi2=im(sigma) 32=32, q_computed=0, artefact
+`drafts/lane115_t17_enlarged_verify.json`, mutations 111/111);
+bridge row apply-ready scope-copy but slots 51148214964
+(bridge) / 51148230432 (axioms) SIGTERM exit 143, no verdict,
+not a FAIL — Lean row still owed. Any row citing t17
+isoUsed=2 / kerDimUpper=7 / exclusion halving as current is
+superseded; delta_class, saturation, Coleman fusion remain
+owed, no t17 closure, never bare "cond2=1". (iii) Delta
+margins are not payments: t15 full-16 +2.4883 exact-verified,
+t16 full-32/32 +2.2167 GP-exact-verified 412,437/412,437
+(canonical-python full-set pass not done), t14 +2.144 incl-S
+all leave delta_paid=0 outside t9. PoitouLinkage import-fix
+copy (51140578411) and consumption adapter
+`drafts/lane116_poitou.lean` (51148246381) Lean PASSED EXIT:0
+standard axioms as wiring only: no BDDFCertData literal
+in-repo, linkage fields (m1 BDF08-gated) + assembly
+consumption still owed, delta_paid=0, poitou_owed=1;
+original-file import-fix patch apply-ready, unapplied.
+(iv) Spans t18 11/11 / C19 5/6 (52/72 half-lanes, next 25+32)
+/ t12 5/7 (union 1,208) discharge no row; t18 wave 1 19/19
+slots EXIT:0 (B1-B7, C0-C7 shape, A1), nodup_pi wave 2 +
+bridge integration still owed. (v) Assembly fields still 8;
+combined venue+step4 patch apply-ready
+(`drafts/lane116_assembly.patch` sha256 154fbfec...), nothing
+applied, steps 6/7 log unfolded — no assembly row moves.
+
 Dated delta 2026-12-22: §12 rows 87-97 added at head `3204691`
```

### 3b. Exact substring replacements (stale §12 citations)

Carried from lane116_status Patch 3b; occurrence counts
re-verified at head `b314a9f` above (1/2/1/1, same lines).
Apply each to **all** occurrences; no other text on those
lines changes, and no row status changes:

| # | Find (exact) | Replace with (exact) | Occurrences |
|---|---|---|---:|
| 1 | `` `drafts/gen_t8_promotion.py:150-164` `` | `` `drafts/gen_t8_promotion.py:149-326` `` | 1 (§12 intro, :3467) |
| 2 | `` `drafts/gen_t8_promotion.py:158-164` `` | `` adopted block `drafts/gen_t8_promotion.py:149-326` (key subrange not re-pinned) `` | 2 (rows 94, 95; :3489-3490) |
| 3 | `droppable to decisions-only at adoption (see placement note)` | `kept as a ledger row under the adopted default combo (not dropped)` | 1 (row 96, :3491) |
| 4 | `droppable to decisions-only at adoption, partner row 92` | `kept as a ledger row under the adopted default combo (not dropped), partner row 92` | 1 (row 97, :3492) |

Note on #2: sheets give only the adopted-block range
(gen :149-326), not per-key subranges — the replacement says so
rather than inventing line numbers.

## Patch 4 — `plan.md` (insert execution fold above the 2026-12-21 one)

```diff
 # Plan — R1.H2 (even length)
 
+## Execution fold 2026-12-22 (lane114+lane115+lane116, head `b314a9f`; supersedes below where conflicts)
+
+H2 OPEN, closes=0, nothing solved/uploadable; judgement
+unchanged ~86% unconditional / ~60% LTS-submittable. Caps
+frozen; R3/cap raises/BDF08 waiver-vs-fetch Jason decisions.
+Done since 2026-12-21 fold: t17 iso discharged
+(51136831968) + enlarged-Gamma cond2 vacuous (bridge slots
+51148214964/51148230432 SIGTERM no verdict — re-dispatch/split
+protected, Lean row owed); t15 full-16 margin +2.4883 and t16
+full-32/32 margin +2.2167 exact/GP-verified (margins != paid,
+delta_paid=0 outside t9; next: cert literal + Poitou field
+discharge + assembly consumption, adapter slot 51148246381
+EXIT:0); C19 52/72 half-lanes (next 25+32, gap c5+c6=1, iso
+owed), t12 union 1,208 span 5/7 (next d10 ring or P2
+sign-off); Coleman emit_fused + 6 audit fixes scope-copy only
+(main landing + Lean check owed, promotions=0); t18 wave 1
+19/19 EXIT:0 (nodup_pi wave 2 + integration owed); assembly
+combined patch apply-ready, unapplied, fields 8 (venue commit
++ smoke, then step4 8->7); moonshots 228/229/230 killed.
+Queue: t17 bridge verdict; t18 nodup_pi; Poitou cert literal
+(t10 first suggested); Coleman landing; assembly venue/step4;
+C19 25+32 + iso; t12 d10/P2; saturation/Coleman fusion; delta
+formalisation; LTS packaging. Full fold: STATUS.md headline
+2026-12-22.
+
 ## Execution fold 2026-12-21 ~09:06 PST (supersedes below where conflicts)
```

## Patch 5 — `agents.md` (one friction-derived rule, insert above Minimal imports)

```diff
+## Status-fold and slot-outcome rule (2026-12-22, lane115/116/117 friction)
+
+- A status-fold patch states up front whether it supersedes or
+  stacks on any unapplied predecessor fold at the same anchor;
+  main applies-or-kills fold drafts same-turn. Two live fold
+  drafts at one anchor is a double-apply waiting to happen
+  (lane115_status and lane116_status both went unapplied and
+  stale within one lane each).
+- "Dispatched" is not an outcome: before folding any slot,
+  record run id + target + conclusion from the run itself
+  (guard-line target, slot.log RESULT/EXIT). SIGTERM 143 with
+  no RESULT/EXIT and no Lean error is NO VERDICT, never a math
+  FAIL and never a PASS (t17 bridge/axioms 51148214964/
+  51148230432; t18 C0 x3). Protected pilot/bridge slots are not
+  cancelled ~90-150s in; a canceller leaves run id/target/
+  reason in the lane sheet.
+- Fold numbers at their measured strength with units inline
+  (half-lanes vs cells, GP-exact vs python-exact, margin vs
+  paid, span vs closed); interpolated/priced figures are
+  labelled as such or not folded.
+
 ## Minimal imports rule (Jason, 2026-12-19)
```

## Apply checklist for main

1. Apply Patches 1, 2, 3a, 4, 5 as insertions at the anchors
   shown; apply 3b substring replacements (verify counts
   1/2/1/1). Do **not** also apply `drafts/lane115_status.md`
   or `drafts/lane116_status.md`.
2. Before committing, re-check the head-sensitive items: t17
   bridge/axioms re-dispatch outcome, t18 nodup_pi wave 2,
   Coleman main landing, Poitou cert literal / original-file
   import fold, assembly venue pre-image sha, C19 canonical
   log fold. Amend any clause that has already landed — do
   not fold it stale.
3. Bank t16 witness evidence (GHA artifacts/scratch) or the
   folded text cites unbanked logs; lane116 sheets/artefacts
   themselves are committed at `b314a9f`.
4. No % move is claimed by this fold; if main re-judges
   ~86%/~60%, amend all five patches consistently in the
   same commit (STATUS is source of truth).

RESULT lane117_status patch_ready=1 files=STATUS,plan,README,OBLIGATIONS,agents anchors_verified=10 stale_anchors=0 supersedes=lane116_status_wholesale+lane115_status t16=full32/32_margin+2.2167_records412437_shard11run51144986621 t15=full16_+2.4883 c19=52/72_half-lanes_26/36cells_next25+32 t12=d9ring89killed_union1208_span5/7 t17=iso_discharged_bridge51148214964+axioms51148230432_SIGTERM143_no_verdict poitou_adapter=51148246381_EXIT0 t18_wave1=19/19_EXIT0_nodup_pi_owed coleman=6defects_fixed_scopecopy_lean_unchecked assembly=patch154fbfec_apply_ready_unapplied_fields8 moonshot230=KILLED pct=~86/~60_judgement_unchanged closes=0 delta_paid=t9_only promotions=0 true_ann=0 head=b314a9f git_writes=0 status_md_edited=0 EXIT:0

## Friction footer

- Trouble: third consecutive status-fold draft superseding an
  unapplied predecessor, and this lane's brief ("slots
  dispatched ids") was already stale on arrival — the 22-run
  `b314a9f` wave had completed (19 EXIT:0, 1 adapter PASS, 2
  SIGTERM) before the fold was written, and run ids alone
  carry no target (artifact name is generic `heavy-slot-log`;
  target only in each run's guard log line, ~2-3s/run to
  recover). Rule: Patch 5 above (apply-or-kill folds same-turn;
  record id+target+conclusion, SIGTERM=no verdict). Measure:
  next fold should need zero `gh run view --log` archaeology.
- Trouble: same figures at three strengths across sheets
  (t16 +1.8799 measured-31 vs +2.2167 measured-32 vs priced
  +2.2168; C19 half-lanes vs cells; GP-exact vs python-exact).
  Rule: units/strength inline in every folded number (done).
- Guessed: nothing numeric; every figure copied from lane116
  sheets (lane114/115 baseline via lane116_status, flagged) or
  verified this lane from run logs. Not verified: why t17
  bridge/axioms SIGTERMed (inner timeout vs external cancel —
  logs show no reason; not claimed), t18 nodup_pi cost,
  per-key gen line ranges for OBLIGATIONS rows 94/95, whether
  ~86%/~60% still reflects main's judgement, and any slot
  dispatched after 2026-12-22T19:25:20Z.
