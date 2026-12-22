# lane123-7 assembly — curve_B_small apply verified; next field closed_small_assembly attacked
Verdict: H2 OPEN ~86% uncond / ~60% LTS (judgement), closes=0,
delta_paid t9 only. curve_B_small apply was ALREADY DONE
(c95ce64); this lane harvested the owed post-apply bridge slot
EXIT:0, then attacked next field `closed_small_assembly`
(assembly artefact landed, Lean-unchecked: new file not on ref,
no commit/push this lane — integrator commits + dispatches).

## curve_B_small apply verification (already done, proved)
- Commit c95ce64 "apply curve_B_small discharge, BridgeInputs
  7->6 (slot 51168232789 EXIT:0)"; in-tree
  `h2_spectral_bridge_full.lean`: `finite_kill_curve_B_small`
  :3309, `curve_B_small_of_rawSol` :3321, use site in
  `no_rawSol` :3481; no `curve_B_small` field in structure.
- STATUS.md lane123-1 fold agrees (7->6, post-apply recheck owed).
- Prior post-apply attempt 51169728433 @c95ce64 EXIT:1 was
  dispatch error only: oai=false → "unknown module prefix OAI"
  at bridge :1; repo_deps 3/3 EXIT:0. Not a math failure.
- This lane: heavy-slot kind=lean oai=true
  target=h2_spectral_bridge_full.lean
  repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean
  h2_y_mod4_eq2_kill.lean" --ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2
  → run 51175063366 @88b7b30, slot.log EXIT:0 elapsed=50s,
  axioms standard [propext, Classical.choice, Quot.sound],
  sorryAx=0. Log: drafts/lane123_7_assembly.slot.log.
  Post-apply bridge recheck now DISCHARGED.

## BridgeInputs field count before/after
Before curve_B_small apply: 7. After (current tree, verified by
drafts/lane123_7_assembly.verify.py): **6** — hg,
closed_small_assembly, pronic_large_t, closed_small_t, curve_A,
curve_B. After this lane's next-field attack, if its slot passes
and integrator applies: **5** (drop closed_small_assembly).
No field count change claimed yet for the attack.

## Next field attacked: `closed_small_assembly`
Cheapest-first among the 6: hg needs SpectralBound.Inequality/
LocalEstimate/Bridge (774-module closure, workflow oai closure
is 7 modules — out of lane scope); pronic_large_t Matveev
external; closed_small_t/curve_A/curve_B Chabauty/Coleman/δ
walls. closed_small_assembly is finite assembly of existing
pieces; the audit's hensel_split import blocker is stale
(hensel_split.lean exists, imports quad_ideal_bridge).
Artefact drafts/lane123_7_assembly.lean (784 lines):
`closed_small_assembly_of_rawSol` (field type verbatim) via
y≤60 `h2_trackB_closed`, y%4=2 `closed_mod4_of_rawSol`,
y%12=4 `not_mod12_four`, remaining 323 bases (269 frontier
per-base False + 52 `closed_small_52` + {128,512}
`h2_prime_power_impossible`/`h2_quad_eq`), coverage one
`decide +kernel` over List.range 2001; `BridgeInputs5` +
`toBridgeInputs` + `no_rawSol5`; #print axioms ×3.
Verifier drafts/lane123_7_assembly.verify.py →
drafts/lane123_7_assembly.verify.log:
RESULT lane123_7_verify coverage=1 branches=323 frontier=538
closed52=52 rem=647 EXIT:0 (coverage exact: 323 = even
62..2000, y%4≠2, y%12≠4; 269+52+2 decomposition checked).
Risks (Lean-unchecked): defeq of pieces' local `repunit` vs
bridge sum form at 323 `exact`s; `pronic19` defeq vs closed52
literal list; 323-branch rcases elaboration cost; imported
pieces themselves must check in repo_deps order (frontier/
closed52/trackB closure not previously GHA-checked as oleans
in this order, to this lane's knowledge).

## Integrator dispatch (after committing the draft)
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane123_7_assembly.lean -f oai=true -f timeout_minutes=120 -f repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean"
On EXIT:0 + standard axioms: apply = delete
closed_small_assembly field from bridge, inline
closed_small_assembly_of_rawSol (+ its imports/smallBases) or
import the assembly file, use site in no_rawSol; fields 6->5;
redispatch bridge target oai=true as above; fold STATUS/
OBLIGATIONS. On EXIT:1: first error decides (defeq vs piece
check vs elaboration); do not quote 5 fields.

RESULT lane123_7_assembly verdict=curve_B_small_apply_verified_postapply_bridge_EXIT0_next_closed_small_assembly_artefact_unchecked slot=51175063366 EXIT:0 fields=6_now_5_on_next_slot closes=0 delta_paid=t9_only H2_open
EXIT:0
## Friction footer
- Trouble: brief state stale (apply already c95ce64, STATUS
  superseded it); prior post-apply slot EXIT:1 was oai=false
  dispatch error, easily misread as apply failure; /tmp 99%
  full (512M tmpfs) broke gh run download — harvested via
  gh api artifact zip to workspace instead; first coverage
  script conflated 592 listed bases with 323 reachable
  (269 frontier bases are mod-filtered), caught by verifier.
- Rule: assembly briefs pin head sha + field list; bridge
  target always oai=true (imports OAI at :1); artifact harvest
  via gh api zip when /tmp full; reachable-base count =
  filter survivors, verify decomposition before generating
  branches.
- Measure: integrator slot for drafts/lane123_7_assembly.lean
  EXIT:0 + axioms, then fields 6->5; re-deriving coverage or
  re-applying curve_B_small = failure.
