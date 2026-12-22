# solve121 assembly step4 — venue blocker re-check
2026-12-22. Scope: drafts/solve121_assembly.* only; canonical
bridge/workflow read-only. Verdict so far: H2 OPEN, closes=0;
the 8-field venue blocker is ALREADY resolved — do not re-apply.

## Patches: already landed (apply = verify ancestry, no re-apply)
- Venue e0c6233 + noglob fix 9444783, step4 7fb9205 + omega fix
  3e5dc4c, fold b7fabd8: all ancestors of HEAD=remote 20a83e2
  (merge-base --is-ancestor YES x5). Re-applying would be a
  duplicate/conflict, not progress.
- BridgeInputs (h2_spectral_bridge_full.lean:3104) fields=7:
  hg, closed_small_assembly, pronic_large_t, closed_small_t,
  curve_A, curve_B, curve_B_small. closed_mod4 discharged as
  theorem closed_mod4_of_rawSol (:3276), used :3382.
- Prior evidence: smoke2 51162234573 EXIT:0, bridge2
  51164128146 EXIT:0, OAI 7/7, axioms 25 standard, sorryAx=0
  (drafts/lane121_assembly.md). Next field curve_B_small is
  lane122-9 artefact (BridgeInputs6), not this lane.
- Shas: workflow 75e42d84 (repo_deps x4), bridge a4e2584d,
  kill 7cd49811, smoke target f863d33d.

## Smoke dispatch (this lane)
- Dedupe: 2 heavy-slot in_progress (51167351416, 51166991232),
  neither identifiable as this smoke target; concurrency group
  is per kind+target, cancel-in-progress=false.
- Dispatched 2026-12-22T20:56:02Z on ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2 @20a83e2:
  run 51167700181, kind=lean oai=false
  target=h2_eisenstein_inert_locks.lean
  repo_deps=h2_y_mod4_eq2_kill.lean inner=3600 timeout=180.
  Initially queued. Harvest pending: slot.log EXIT + repo-deps
  REPO_DEP EXIT required; workflow emits no RESULT literal.
RESULT pending
- Smoke 51167700181 SUCCESS in 2m13s (watch EXIT:0): slot.log
  head=20a83e2 target=h2_eisenstein_inert_locks.lean
  elapsed_seconds=4 EXIT:0; repo-deps.log kill sha 7cd49811
  REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0. Logs:
  drafts/solve121_assembly_51167700181/{slot,repo-deps}.log
  (artifact 17592043651, 10.8MB drafts-log sweep; zip deleted,
  only named logs extracted). Venue re-confirmed live on ref.
- No canonical file edited, nothing committed by this lane:
  patches were already on ref; a commit would be empty/dup.
  Docs top sections already say 8->7; historical sections
  (STATUS:139, README:63, OBLIGATIONS:70 "fields still 8")
  are superseded-but-unlabelled at point of reading.
RESULT solve121_assembly verdict=already_landed_no_reapply_smoke_EXIT0_venue_live fields=7 closed_mod4=discharged venue=e0c6233+9444783 step4=7fb9205+3e5dc4c head=20a83e2 smoke=51167700181_EXIT0 repo_dep_EXIT:0 slot_elapsed=4 closes=0 H2_open
EXIT:0
## Friction footer
- Trouble: brief was stale (8-field venue blocker) — lane121-6
  already landed it and lane122-9 already took the next field;
  unlabelled historical "fields still 8" lines in STATUS/README/
  OBLIGATIONS likely seeded the brief. Artifact still 10.8MB
  from drafts/*.log sweep (known, unfixed).
- Rule: assembly briefs must pin head + field count as-of spawn
  and cite the superseding headline line, not a historical
  section; historical field counts get "(superseded, see top)"
  at point of reading. Smoke re-dispatch is the cheap proof a
  venue is live — ancestry + slot EXIT, never re-apply.
- Measure: next assembly lane = curve_B_small slot/integration
  (lane122-9) or hg OAI-closure venue; a second step4 lane =
  failure of this rule.
