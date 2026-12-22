# lane121-4 delta t11/c13 — both slots FAIL EXIT:1 (maxRecDepth + missing instance)
Date: 2026-12-22 PST. Base caec247; fetched under git lock, local=remote c23062a, lane119 files not on ref.
Committed+pushed 8ccb50f (lane119_delta_t11.lean 7140L sha53063b8e, c13 7390L sha0fdbc2e7, gen.py, gen.log, this md; no pycache/bulk, no force). Imports 23/23 each, sorry/admit grep 0 each.
Dedupe: gh run list heavy-slot, no prior lane119_delta target (not on ref before 8ccb50f).
Dispatched once each on ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 kind=lean:
- t11 run 51161626870 head 8ccb50f elapsed 11s EXIT:1 (drafts/lane121_delta_t11_slot.log)
- c13 run 51161646300 head 8ccb50f elapsed 15s EXIT:1 (drafts/lane121_delta_c13_slot.log)
slot.log has EXIT but no RESULT line (workflow emits none for lean); RESULT below is this lane's.
Errors identical both: (1) line702 synthInstanceFailed MulRightStrictMono ℚ at `(mul_lt_mul_left hscale).mp hmul` in checkBDDFMargin_spec — trimmed imports lack instance; error-recovery sorryAx pollutes axioms: delta_class_le_of_linkage [propext,sorryAx,Classical.choice,Quot.sound], budget_of_linkage same, linkage_to_bddfHyp standard three only. (2) line1233 maxRecDepth on witnesses list literal (5864/6114 entries) -> witnesses/cert/certSub noncomputable cascade, decide examples maxRecDepth, all 7 #eval noncomputable errors. No #eval values produced.
Fix recipe next lane (not redispatched here, once-only): replace mul_lt_mul_left proof (e.g. mul_lt_mul_of_pos_left) or add instance import; `set_option maxRecDepth 100000` before witnesses def and decide examples (cf lane120_t18 pilot) or chunk list; recheck axioms sorryAx-free. Even then delta_paid=0: checkBDDFMargin only #eval, subset margin not kernel-asserted, no Poitou consumption.
RESULT lane121_delta dispatched=2 t11_run=51161626870 t11_EXIT=1 c13_run=51161646300 c13_EXIT=1 axioms_sorryAx=2of3x2 lean_checked=0 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0
## Friction
- imports23/23+keyword sorry=0 gave false confidence: missing typeclass instance -> sorryAx invisible to grep; only #print axioms caught it.
- 5.9-6.1k-entry list literal needs maxRecDepth; gen/lane120 did not flag (t18 chunk0 same failure known).
- Artifact 10.7MB (workflow cp drafts/*.log) + /tmp tmpfs 512M 99% full => gh run download ENOSPC; stream-extracted slot.log only via gh api zip.
- Head moved caec247->c23062a between brief and commit (concurrent lane); git lock+fetch handled it.
