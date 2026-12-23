# lane130-3 delta/arch fix (lane128 errors)

**Verdict: H2 OPEN, closes=0, delta_paid unchanged (t9 only,
1/11), fields=0, promotions=0, % unchanged (~86% unconditional /
~60% LTS judgement). All three named lane128 errors diagnosed
from GHA logs and minimally fixed in the working tree;
Lean UNCHECKED here (no local Lean/commit/push/dispatch in
this lane) — coordinator commits, then dispatches (commands
below). No cap/R3/Magma change.**

Head/branch at start: ba7e9c1 on
Goormaghtigh.goormaghtigh_conjecture.R1.H2. The three target
files are byte-identical dd21cc1..ba7e9c1 (`git diff` empty),
so the slot errors below apply verbatim to the current tree.
Lane130-6's skeleton creates a new file and does not edit
these; no overlap. Edited ONLY:
`drafts/lane128_5_delta.lean`, `drafts/lane128_3_delta.lean`,
`drafts/lane128_7_arch.lean` (+ this report).

## Diagnosis (gh run view --log | grep)

1. **gamma** `drafts/lane128_5_delta.lean:122:31` — runs
   51199526985 (@dd21cc1) and 51200652688 (@8d69180), both
   EXIT:1, sole error:
   `Application type mismatch: Real.exp_one_gt_d9 has type
   2.7182818283 < Real.exp 1 but is expected to have type
   27182818283 / 10000000000 < Real.exp 1`.
   Decimal literal (OfScientific) is not defeq to the
   fraction, so `le_of_lt Real.exp_one_gt_d9` does not
   elaborate against the fraction statement. All other
   theorems in the file printed standard axioms;
   `log_twentyone_le`/`gamma_ge` sorryAx came only from
   this error.
2. **C13 parse** `drafts/lane128_3_delta.lean:11:22` — run
   51199537977 (@dd21cc1), EXIT:1, sole errors:
   `unexpected identifier; expected 'false','true',numeral
   or string literal` at :11 and cascade
   `invalid 'import' command, it must be used in the
   beginning of the file` at :19. Root cause is the
   generator (not edited, see below):
   `drafts/lane128_3_delta.py:105`
   `imp_end = c13.index("set_option maxRecDepth")` matches
   the phrase inside the base file's header comment
   (`lane_next_delta_c13.lean:5` `-- margin was #eval only,
   and set_option maxRecDepth placement was`), so the
   emitted body starts mid-comment with the prose
   `set_option maxRecDepth placement was` as code, and the
   real imports after it are then invalid. The file-level
   `set_option maxRecDepth 100000 / maxHeartbeats 0` at
   :44-45 (after all imports, before the `/-!` module doc)
   is fine — same shape as the base file that passed
   EXIT:0 (51180700754). Note the set_option doc-comment
   trap does not apply here: no `set_option` sits between
   a `/-- -/` doc comment and its declaration in any of
   the three files (checked).
3. **arch μ-synth** `drafts/lane128_7_arch.lean:291:13` —
   runs 51199548735 (@dd21cc1) and 51200646456 (@8d69180),
   both EXIT:1: `could not synthesize default value for
   parameter 'μ' using tactics` /
   `failed to synthesize instance of type class
   MeasureSpace ℝ`, plus cascades (`arch_le_of_moments`,
   `arch_le_factor_of_moments`, t11/C13/t14 corollaries
   all unknown constants at #print axioms; unsolved
   goals :298). Imports were Bochner.Set + DerivHyp +
   Linarith + NormNum: nothing provides the
   `MeasureSpace ℝ` (Lebesgue volume) instance that the
   `IntegrableOn`/`∫ x in s, …` μ autoparam needs. Only
   one μ error is printed (at the last corollary) but
   every IntegrableOn theorem failed to be added.
   Unexplained residue: `integrand_le_of_hughes` printed
   sorryAx in the failed run although it uses no
   IntegrableOn/μ; acceptance must require sorryAx=0 on
   all 7 axiom lines — if it persists, it localises there
   (field_simp/ring identity), not to μ.

## Fixes applied (git diff: 3 files, minimal)

- `lane128_5_delta.lean:121-126`: bridge the literal —
  ```lean
  have hexp1 : (27182818283 / 10000000000 : ℝ)
      ≤ Real.exp 1 :=
    le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)
  ```
  (middle term 2.7182818283 inferred from exp_one_gt_d9;
  norm_num proves fraction ≤ decimal). Statement
  unchanged, so downstream hmul/gamma_ge untouched.
- `lane128_3_delta.lean:11`: restore comment marker —
  `-- set_option maxRecDepth placement was`. Imports
  :9-42 are then all in the header (comments between
  imports are fine), set_options at :44-45 after them.
- `lane128_3_delta.lean:3129-3134`: SAME gamma defect at
  the inlined copy (old :3130), masked by the parse
  failure — fixed identically, disclosed here as a 4th
  site in an in-scope file; without it the C13 dispatch
  is guaranteed EXIT:1 at that line. Coordinator may
  revert this hunk if strict three-site scope is wanted,
  at the cost of a wasted slot.
- `lane128_7_arch.lean:41-43`: add
  `import Mathlib.MeasureTheory.Measure.Lebesgue.Basic`
  (with comment). This is the import lane120/PoitouLinkage
  etc. carry for exactly this instance; no statement
  changes, μ becomes Lebesgue volume as intended.

NOT edited (flagged): `drafts/lane128_3_delta.py` rerun
regresses both C13 defects (imp_end anchor at :105 should
be `"\nset_option maxRecDepth 100000"`, and gamma_body is
copied verbatim from `lane126_2_delta.lean`, which still
has the exp_one_gt_d9 defect at its :143; `lane127_2_delta.lean:5083`
likewise). Those files are outside this lane's scope;
owner/coordinator should apply the same one-line bridge
there before any dispatch of lane126_2/lane127_2, and fix
the generator anchor before regenerating lane128_3.

## Static checks (no local Lean, per rules)

- `git diff` = only the hunks above (3 files).
- Python header check, all 3 files: every `import` before
  first command/set_option/namespace; sorry/admit/
  native_decide grep 0; doc-comment→set_option trap 0;
  exp-bug pattern 0; bad set_option prose 0.
  lane128_5: 272 lines, 5 imports, 10 #print axioms,
  sha256 ab202a8a7a1163bf…; lane128_3: 3336 lines,
  26 imports, 16 #print axioms, sha256 113e152d9c78b7d6…;
  lane128_7_arch: 326 lines, 5 imports, 7 #print axioms,
  sha256 59c29035a0535048….
- Identifiers in fixes resolve by prior evidence:
  `Real.exp_one_gt_d9` elaborated in the failed slot
  (type mismatch, not unknown); `Lebesgue.Basic` is the
  import used by lane120_poitou/PoitouLinkage for
  MeasureSpace ℝ; lane128_3 already imports Pi.Bounds +
  Analysis.Complex.Exponential for the gamma/log block
  (pi_gt_d6 use at :3194 already norm_num-bridges).
- Masked-risk honesty: lane128_5 high confidence (sole
  error, rest clean). Arch medium: `arch_le_of_moments`
  body (setIntegral_mono_on argument order,
  IntegrableOn.const_mul/add, integral_add/const_mul)
  never elaborated past its binders, so further errors
  may surface; integrand sorryAx unexplained (above).
  C13 medium: parse masked everything; base body passed
  as lane_next_delta_c13 (51180700754 EXIT:0) but gamma
  namespace + Lane128DeltaC13 suffix are unelaborated.

## Dedupe + dispatch (coordinator, post-commit)

Dedupe by target+head: failing runs are @dd21cc1
(51199526985 lane128_5, 51199537977 lane128_3,
51199548735 arch) and @8d69180 re-runs (51200652688
lane128_5, 51200646456 arch; lane128_3 not re-run), all
pre-fix with byte-identical files. In-progress at check
time: 51204205704 @ba7e9c1 and 51204030200 @92866b3,
targets not log-visible — both pre-fix heads, so neither
duplicates a post-commit dispatch; coordinator rechecks
target+head at dispatch time. No run can exist yet at
the future fixed head. Do not blind-redispatch at
ba7e9c1: files there still contain all three defects.

Order: small gamma first, then arch, then C13 monolith.
```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane128_5_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane128_7_arch.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane128_3_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance per slot: slot.log target/head match the
committed head, EXIT:0, error grep 0, sorryAx 0, axiom
lines all exactly [propext, Classical.choice, Quot.sound]
(10 / 7 / 16 lines respectively). Note kind=lean slot.log
emits EXIT+axioms only, no RESULT line (asserted in
lane128_3 generator) — do not wait for RESULT.
Expected: lane128_5/arch seconds-scale, lane128_3 ~237s+
(C13 chunks, per 51180700754) + gamma seconds.
On PASS: gamma half paid standalone, arch step (b)
wiring checked, C13 r4 gamma-eliminated checked;
arch (a)/(c)/integrability, m1/l5/fDom/witnessData and
linkage fields still owed — delta_paid stays t9 only,
closes=0 either way.

RESULT lane130_3_delta_arch_fix gamma_122=fixed_norm_num_bridge c13_11_parse=fixed_comment_restored arch_291_mu=fixed_Lebesgue_Basic_import masked_gamma_in_c13=fixed_disclosed generator_py=flagged_not_edited lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief named error sites by lane shorthand
  ("gamma lane128_5:122, arch :291") without filenames
  or run ids; locating files+runs cost the first chunk
  of the lane. Rule: fix briefs carry target path + run
  id per error site (coordinator has both at dispatch).
- Trouble: same gamma defect exists in 4 files
  (lane126_2, lane127_2, lane128_3, lane128_5) because
  blocks are copied verbatim between drafts; fixing the
  named file leaves identical guaranteed failures in
  siblings. Rule: when a copied-block defect is found,
  grep the defect pattern repo-wide in the same round
  and fix/flag every copy (done here: flagged, scope).
- Trouble: generator `index("set_option maxRecDepth")`
  matched prose in a comment. Rule: generators anchor
  slices on line-start patterns (`\nset_option … 100000`)
  and assert the emitted header parses structurally
  (imports before first command) before writing.
- What worked: `gh run view --log | grep 'target ok:'`
  mapped the anonymous heavy-slot batch to targets in
  seconds; sole-error logs made all three diagnoses
  exact without local Lean.
