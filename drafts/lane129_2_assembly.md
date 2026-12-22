# lane129_2 assembly harvest + UNCHECKED fallbacks (2026-12-22)

Verdict: **H2 OPEN, closes=0, BridgeInputs fields=6, delta_paid=t9
only, promotions=0 — nothing moves yet, but closed_small_assembly
is one parse-fix + redispatch from discharge.** GHA 51197619657
@b456dad completed failure: deps 18/18 EXIT:0, target
`drafts/lane123_7_assembly.lean` EXIT:1 (567s, maxRSS 4313572kB)
sole error a parse error, yet the theorem elaborated fully: all
3 axiom lines standard, sorryAx=0. 51194952623 @1f052bc zombie
NO-VERDICT, not assembly (below). No duplicate dispatch, no
commit/push/local Lean/shared edits; own files only
`drafts/lane129_2_assembly.*`. Patches mirror-verified, UNCHECKED
as files (fallback proof body byte-identical to the elaborated
one).

## Run harvest (artifact 17605903655, slot.log sha8 c2fc8d62,
extract `drafts/lane129_2_assembly.slot.log`; repo-deps sha8
31a4c75d, oai 526c51ca; bulk 761 files left in gh_tmp)

| run | headSha | verdict |
|---|---|---|
| 51197619657 | b456dad6941870b8277aee65748ee6ec7d6d61f7 | deps 18/18 EXIT:0 (Build repo deps 23:29:15–23:32:47Z); target EXIT:1 elapsed 567s, errors=1 sole, warnings=1 (defProp linter :765), sorryAx=0, axioms 3/3 [propext, Classical.choice, Quot.sound] (smallBases_cover, closed_small_assembly_of_rawSol, no_rawSol5). No RESULT line (kind=lean, normal). |
| 51194952623 | 1f052bc9f7875de70b37b6b653f1c9e42bf3eb83 | zombie NO-VERDICT: job 158123236913 all steps completed 23:18:42Z (Run slot failure 23:16:09–23:18:41Z, Upload skipped) yet run/job in_progress, no artifact, log unavailable. Install OAI skipped ⇒ oai=false ⇒ NOT assembly; target unknown, quote nothing. Coordinator may cancel zombie. |

Sole error verbatim: `lane123_7_assembly.lean:81:55: error:
unexpected token 'set_option'; expected 'lemma'` — b456dad put
`set_option maxRecDepth 10000 in` between the doc comment
(:80-81) and the theorem; doc comments must attach directly to a
decl. Parser recovered, maxRecDepth presumably never applied, and
the 323-branch simp+rcases still elaborated (567s vs 6s
maxRecDepth failure @412cff3 — the option may have applied to a
recovered command or recursion just fits at high cost; either
way axioms clean). Do NOT quote fields=5 until a redispatch
EXIT:0 and integrator applies.

## Prepared patches (UNCHECKED, mirror-verified 29/29)

Generator+mirror: `drafts/lane129_2_assembly.py` →
`drafts/lane129_2_assembly.log` EXIT:0 (git apply --check+apply
on /tmp copies + structural counts). Shared HEAD moved
b456dad → dd21cc1 during lane; assembly+bridge byte-identical
across it, patches apply to current tree.

1. `drafts/lane129_2_assembly_fallback.patch` (PRIMARY, minimal):
   move `set_option maxRecDepth 10000 in` above the doc comment.
   Proof body byte-identical to 51197619657's elaborated proof.
   Apply + commit + redispatch same shape; expect EXIT:0 in
   ~9.5 min target time.
2. `drafts/lane129_2_assembly_simpavoid.patch` (speed variant,
   riskier, NOT first choice): replace `simp only [smallBases,
   List.mem_cons, List.not_mem_nil, or_false] at hmem` with
   `unfold smallBases at hmem` + `repeat rw [List.mem_cons] at
   hmem` + `rw [List.not_mem_nil, or_false] at hmem`. Mirror:
   list/rcases/branches all 323. Only if 567s is unacceptable;
   combine with patch 1 if used.
3. `drafts/lane129_2_assembly_apply.patch` — BridgeInputs 6→5,
   coordinator applies ONLY after target EXIT:0 + sorryAx=0.
   Bridge imports += frontier/closed52/trackB_closed (no cycle,
   mirror-checked), field+doc deleted, smallBases/cover/theorem
   inlined verbatim as §4b before §5 (with patch-1 parse fix
   included; deps RawSol/pronic19/not_mod12_four/
   repunit_sum_eq_of_rawSol/closed_mod4_of_rawSol all ≤:3269),
   use site → `closed_small_assembly_of_rawSol`. Mirror fields
   exactly [hg, pronic_large_t, closed_small_t, curve_A, curve_B],
   323 branches. BridgeInputs5/no_rawSol5 in the draft then
   stale — integrator retires/updates.

## Dispatch cards (coordinator only; none dispatched here)

Assembly redispatch (after patch 1 + commit; same as 51197619657):
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane123_7_assembly.lean -f oai=true -f timeout_minutes=120 -f repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean"`
Acceptance: EXIT:0, 3 axiom lines std, sorryAx=0 → then patch 3.

Post-apply bridge check (after patch 3 + commit; 17 deps):
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=h2_spectral_bridge_full.lean -f oai=true -f timeout_minutes=120 -f repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean"`
Acceptance: EXIT:0 + sorryAx=0 → fields=5 quotable, closes still
0 (hg/pronic_large_t/closed_small_t/curve_A/curve_B remain).

RESULT lane129_2_assembly run51197619657_b456dad_deps18of18_EXIT0_target_EXIT1_sole_parse_error_81:55_doc_set_option_elaborated_axioms_std3of3_sorryAx0_567s run51194952623_zombie_NO_VERDICT_not_assembly fallback_parsefix_UNCHECKED_body_identical simpavoid_variant_UNCHECKED apply_6to5_UNCHECKED mirror29of29 closes=0 fields=6 delta_paid=t9_only promotions=0
EXIT:0

## Friction footer
- Trouble: `set_option ... in` inserted between doc comment and
  theorem = parse error, yet parser recovery elaborated the
  proof clean — EXIT:1 with std axioms/sorryAx=0 is neither PASS
  nor math FAIL; read the sole error before quoting either.
  Rule: set_option-in goes above the doc comment.
- Trouble: zombie run (steps done, status in_progress, no
  log/artifact); target identified as not-assembly via skipped
  Install-OAI step. NO VERDICT ≠ FAIL.
- What worked: verbatim-anchor patch generation + /tmp mirror
  git-apply/counts; catching that the apply patch inlined the
  same parse bug and fixing it there too.
