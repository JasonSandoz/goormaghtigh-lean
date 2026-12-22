# lane121-10 — lane120 status fold (combined patch) + moonshot248 audit

**Verdict: H2 OPEN, closes=0, delta_paid t9 only, ~86/60
unchanged. `drafts/lane121_status.patch` is ONE combined
apply-ready patch, 5 canonical files (STATUS/README/
OBLIGATIONS/plan/agents.md), 9 hunks, 19 replacements,
including the unapplied lane120 patch (itself including
lane119) — apply lane121 ONLY, never lane119/lane120 also.
Generator `drafts/lane121_status.py` EXIT:0: canonical
WT==HEAD asserted, source anchors asserted, lane120 patch
applied in temp, lane121 patch `git apply --check` + apply
PASS in temp with exact post-images, canonical files NOT
edited, nothing committed by this lane. Moonshot248 audit
of lane120 claims vs logs: 42 checks PASS, EXIT:0
(`drafts/moonshot248.{py,log,md}`).**

## Folded lane120 facts (ceilings whole)
1. C19 70/72 half-lanes (35/36 cells), cells 0+30 EXIT:0
   hits=0, tested 2,048,254,208/2,110,524,416, remaining
   cell 35 only (62,270,208, G4 corner), span 5/6 gap
   c5+c6=1, isoUsed=1/kerDimUpper=7/GRH=1, logs on ref.
2. t17 cond2 LANDED vacuous enlarged-route (51154123260/
   51154130775 EXIT:0, re-harvested lane120, GRH=1,
   Stage-1, never bare cond2=1).
3. t18 nodup: pilot 51155637174 EXIT:1; lane120 fixed
   pilot+c0-c7 gen/verify EXIT:0, now on ref, UNDISPATCHED,
   pilot-first gate, Lean-untested.
4. Coleman mutations 14/14 (2 nonbinding), axioms scratch
   19 thms on ref, slot owed, promotions=0, true_ann=0.
5. Poitou t10 subset margin +1.000858 (790 entries) +
   lane120 r4 wiring exact-verified, on ref, Lean-UNCHECKED,
   dispatch pending; margin != paid, delta_paid=0 outside t9.
6. Delta t11/C13 imports 23/23 x2, sorry=0, sha-verified,
   on ref, Lean-unchecked.
7. Assembly venue LANDED on ref post-caec247; step4 bridge
   still applied-uncommitted, smoke owed, fields 8.
   (Brief's "assembly patches uncommitted" superseded for
   venue by lane121 commits during this lane; head
   caec247 -> 9444783 by final re-run.)
8. Moonshots 245/246 KILLED. agents.md: combined-patch +
   audit-vs-logs + fold-current-on-ref rule added.

## Apply order (coordinator)
1. Re-run `python3 drafts/moonshot248.py` and
   `python3 drafts/lane121_status.py` (both EXIT:0 required;
   fail closed if canonical/head moved — regenerate, never force).
2. `git apply --check drafts/lane121_status.patch`, apply
   5 files only. Do NOT also apply lane119/lane120 patches.
3. Grep headlines: `70/72`, `cell 35`, `245`, `lane121_status`
   present; `66/72`, `venue NOT on pushed ref`,
   `27/34 logs still untracked` absent from headlines.
4. Commit canonical 5 files exact-path, exclude pycache/bulk.

RESULT lane121_status head=9444783 base=caec247 combined_patch=drafts/lane121_status.patch files=5 hunks=9 replacements=19 includes_lane120_patch=1 apply_check=temp_PASS canonical_edited=0 committed=0 c19=70/72_cell35 t17_cond2=LANDED_GRH t18=on_ref_undispatched coleman_mut14_prom0 poitou=+1.000858_unchecked delta_imports23 assembly=venue_landed_step4_uncommitted moon245_246=KILLED audit=moonshot248_PASS delta_paid=t9_only closes=0 judgement=86/60_unchanged EXIT:0

Friction footer: head moved caec247->972a2b3 mid-lane (9
lane121 commits landing lane120 artefacts), staling brief
facts (assembly/delta/t18 not-on-ref) — audit first-run
FAIL caught it, fold updated to on-ref state; canonical
headlines still lag three folds, hence combined patch.
Rule folded into agents.md: one combined anchor-checked
patch, audit claims vs logs, fold current on-ref state,
re-run generator at apply time.
