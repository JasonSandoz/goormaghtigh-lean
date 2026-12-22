# lane121-6 assembly venue/step4 — IN PROGRESS
2026-12-22. Head caec247. Scope: .github/workflows/heavy-slot.yml + h2_spectral_bridge_full.lean + drafts/lane121_assembly*.
Plan per lane120: verify WT shas 06287bb2.../4e3ea054... = patches exactly; commit1 workflow only push; dedupe; dispatch smoke (h2_eisenstein_inert_locks + repo_deps kill); harvest slot.log RESULT+EXIT; if green commit2 bridge only push. No local Lean, caps frozen.
RESULT pending
- WT shas exact lane120: workflow 06287bb2, bridge 4e3ea054, kill 7cd49811, smoke tgt f863d33d; rev-apply venue/step4 EXIT:0/0; dedupe clean.
- commit1 venue e0c6233 pushed (workflow only +33), repo_deps x4 on HEAD, bridge still M.
- smoke1 51161470470 @e0c6233 FAIL Build repo deps: unknown module prefix Batteries; LEAN_PATH missing package oleans. Cause: set -ef (noglob) kills DEPS glob. Artifact drafts/lane121_smoke_51161470470/heavy-slot-log/repo-deps.log. No slot.log (step failed before Run slot), no RESULT.
- fix commit 9444783 pushed (workflow only +2: set +f/set -f around DEPS), yaml ok.
- dedupe: 3 other in_progress, all repo_deps skipped => no smoke duplicate.
- smoke2 51162234573 dispatched @9444783, watching.
- smoke2 51162234573 @9444783 SUCCESS: repo-deps.log kill sha 7cd49811 REPO_DEP EXIT:0, slot.log head=9444783 target=h2_eisenstein_inert_locks elapsed=5 EXIT:0 (no RESULT literal emitted by workflow; EXIT is the marker). Logs drafts/lane121_smoke_51162234573/{slot,repo-deps}.log. gh run download failed /tmp full (artifact 10.8MB drafts-log sweep); harvested via gh api artifact zip to workspace, extracted 2 logs, zip removed.
- commit2 bridge 7fb9205 pushed (bridge only +12/-4, sha gate 4e3ea054).
- bridge slot1 51163112709 @7fb9205 oai=true repo_deps=kill: OAI 7/7 EXIT:0, REPO_DEP EXIT:0, slot EXIT:1 elapsed=47, sole error 3279:19 omega could not prove 2<=s.t (s.ht not in context). Axioms printed pre-error all standard, sorryAx=0. Logs drafts/lane121_bridge_51163112709/.
- fix 3e5dc4c pushed (bridge only 1 line: by have := s.ht; omega).
- bridge slot2 51164128146 @3e5dc4c SUCCESS: slot.log EXIT:0 elapsed=24, OAI 7/7 EXIT:0, REPO_DEP h2_y_mod4_eq2_kill EXIT:0 kill sha 7cd49811, axioms 25 lines all [propext, Classical.choice, Quot.sound], sorryAx=0. Logs drafts/lane121_bridge_51164128146/.
- BridgeInputs fields now 7: hg, closed_small_assembly, pronic_large_t, closed_small_t, curve_A, curve_B, curve_B_small. closed_mod4 DISCHARGED + Lean-checked on GHA. Docs 8->7 (STATUS/plan/README/OBLIGATIONS) owed to docs lane (out of scope here).
RESULT lane121_assembly verdict=venue_and_step4_landed_bridge_EXIT0_closed_mod4_discharged venue_commit=e0c6233 venue_fix=9444783 step4_commit=7fb9205 step4_fix=3e5dc4c smoke1=51161470470_EXIT1_Batteries_noglob smoke2=51162234573_EXIT0 bridge1=51163112709_EXIT1_omega bridge2=51164128146_EXIT0 oai=7/7 repo_dep_EXIT:0 kill_sha=7cd49811 axioms=25_standard sorryAx=0 fields=8->7 closes=0 H2_open
EXIT:0
## Friction footer
- Trouble: venue patch shipped with set -ef noglob breaking DEPS glob (never smoke-tested in 7 audit lanes); step4 patch omega missing s.ht; /tmp 99% full broke gh run download; artifact 10.8MB from drafts/*.log sweep.
- Rule: patches applied-uncommitted >1 lane must be smoke-dispatched same cycle; omega goals over structure fields need explicit have := s.<field>; harvest artifacts via gh api zip to workspace + extract named logs only.
- Measure: next assembly = docs 8->7 + next field discharge; re-audit of venue/step4 = failure.
