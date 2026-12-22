# lane128_1 HARVEST (2026-12-22)

Verdict: **H2 OPEN, closes=0, delta_paid=t9 only, BridgeInputs
fields=6, promotions=0, C19 span 5/6 gap c5+c6=1 — none moves.**
Real progress in this batch, exactly one slot PASS + one dep-chain
advance: (1) t18 merged AS tree shard `drafts/lane125_6_t18.lean`
EXIT:0 (51192864282 @6084dae, 49s, axioms clean, sorryAx=0) —
`cond2_t18_tree : imSigma18Tree = pi2Gamma18EnlargedTree` (no
axioms) and shape-rest/nodup (propext+Quot.sound) are now
Lean-checked in tree form; the concrete S1c bridge row
(lane127_4) is NOT checked (51192362018 SIGTERM, no verdict), so
bridge integration / canonical pi<->gamma binding still owed and
t18 closes nothing. (2) Assembly dep7 `h2_small_unit_and_squares`
EXIT:0 inside 51192408192 (GeomSum import fix verified; dep8 also
EXIT:0), chain now dies at dep9 frontier (Nat.Prime norm_num
extension missing; fix already committed at 1f052bc by lane128_2).
Other 6 runs: 2x same wrong Mathlib import name (delta gamma),
1x `List.eraseDup` typo (Coleman fusion), 1x pronic shard 4 errors
(2 root causes), 1x repo_deps ordering omission (pronic lane127_8,
target never ran), 1x SIGTERM no-artifact (t18 lane127_4).
No RESULT line in any slot.log (all kind=lean; RESULT absence is
normal, acceptance = EXIT+target/head+axioms+sorryAx).
Brief head 6084dae verified in history; shared tree advanced
6084dae -> af24cea -> 1f052bc during harvest (lane128_2 dep9 fix),
untouched by this lane. No commit/push/redispatch/local Lean.

## Per-run table (artifact slot.log unless noted; TMPDIR=~/workspace/gh_tmp)

| run | head | target (kind=lean) | EXIT | errors | sorryAx | axioms | disposition |
|---|---|---|---|---|---|---|---|
| 51192858165 | 6084dae | drafts/lane125_5_delta.lean | 1 (1s) | 1 sole | 0 | none printed | fix import name, redispatch |
| 51192864282 | 6084dae | drafts/lane125_6_t18.lean | **0 (49s)** | 0 | 0 | 3 clean | **PASS, banked; no redispatch** |
| 51192871176 | 6084dae | drafts/lane125_9_fusion.lean | 1 (1s) | 1 sole | 1/13 | 12 clean | fix eraseDups, redispatch |
| 51192877584 | 6084dae | drafts/lane125_8_pronic.lean | 1 (1s) | 4 (2 causes) | 5/5 | 0 clean | fix simp+hy, redispatch |
| 51192408192 | 4f2a21e | drafts/lane123_7_assembly.lean (oai+18 repo_deps) | deps-stage 1, target never ran | dep9: 100 unsolved + maxErrors | 0 in deps | deps std | superseded by 1f052bc fix; redispatch at >=1f052bc (check newer runs first) |
| 51192362018 | 4f2a21e | drafts/lane127_4_t18.lean (3 repo_deps) | **143 SIGTERM, no slot.log/artifact** | 0 Lean errors seen | unknown | none | NO VERDICT; redispatch prescribed shape |
| 51192373520 | 4f2a21e | drafts/lane127_8_pronic.lean (7 repo_deps) | deps-stage 1, target never ran | 1 sole | 0 in deps | deps std (22 lines) | dispatch-only fix (deps order), redispatch |
| 51192368392 | 4f2a21e | drafts/lane127_2_delta.lean | 1 (1s) | 1 sole | 0 | none printed | fix import name (+generator), redispatch |

Extracts (verbatim, re-hashed): `drafts/lane128_1_<run>.slot.log`
for the 5 slot.log runs; for 51192408192/51192373520 the extract
is the artifact `repo-deps.log` verbatim (no slot.log exists —
Run-slot step never ran); 51192362018 has NO extract (no artifact
uploaded, Upload-log step skipped after SIGTERM; evidence is
`gh run view --log`). sha256 prefixes: 51192858165 80133ad1,
51192864282 4b4e622c, 51192871176 141156f5, 51192877584 a5796397,
51192368392 dc58b70d, 51192408192 b58207bc (repo-deps),
51192373520 6e4f4f9a (repo-deps). Bulk artifact (750 files / 49MB
per run, `cp drafts/*.log slot-out/` in workflow) left in
~/workspace/gh_tmp/lane128_1/, not copied into repo.

## Diagnoses + exact next fix (no redispatch by this lane)

1. **51192864282 PASS t18**: target/head as table, timeout720,
   elapsed 49s, maxRSS 3030948kB. Axioms verbatim:
   `cond2_t18_tree` none; `nodup_piTree`,
   `shape_t18_enlarged_tree_rest` [propext, Quot.sound].
   Ceiling whole: tree pi/im form only (lane125_6 md); concrete
   S1c/bridge consumption owed (see 51192362018). Independently
   re-built EXIT:0 as repo_dep inside 51192362018.
2. **51192858165 + 51192368392 delta import (sole error each)**:
   `lane125_5_delta.lean:24:0` / `lane127_2_delta.lean:17:0`
   (import-block anchor) `object file .../Mathlib/Data/Complex/
   Exponential.olean of module Mathlib.Data.Complex.Exponential
   does not exist`. Root cause verified at Mathlib pin d13f23b7:
   that module does not exist (`Mathlib/Data/Complex/` has only
   Basic/BigOperators); `Real.exp_bound'` lives in
   `Mathlib/Analysis/Complex/Exponential.lean:522`. Fix one line
   in each: `import Mathlib.Analysis.Complex.Exponential`
   (lane125_5:26, lane127_2:43 + generator lane127_2_delta.py:102;
   same bug latent in lane126_2_delta.lean:39 and untracked
   lane128_5_delta.lean:18 — fix all copies or it recurs).
   Gamma/log ingredient remains Lean-UNCHECKED; delta_paid t9 only.
3. **51192871176 fusion (sole error)**: `lane125_9_fusion.lean:
   257:38 Invalid field eraseDup: environment does not contain
   List.eraseDup`. Core name is `List.eraseDups` (plural; Mathlib
   Data/List/Defs.lean:244). Fix `:257 .eraseDup -> .eraseDups`
   (keeps core-only/no-import design; fallback `.Nodup`).
   Other 12/13 axiom lines clean/none; sole sorryAx is
   `label_presence_shape` (error recovery). promotions=0 either way.
4. **51192877584 pronic lane125_8 (4 errors, 2 root causes)**;
   repo_deps 8/8 EXIT:0 std axioms first. (a) `:73:58 subst
   failed: y = 1980 ∨ y ∈ []` — `simp only [pronic19,
   List.mem_cons, List.mem_singleton]` leaves final `∨ y ∈ []`
   (mem_singleton unused, warning :71:38). Fix simp line to
   `simp only [pronic19, List.mem_cons, List.not_mem_nil,
   or_false] at hy`. (b) omega x3 at :135:55/:137:21/:140:37,
   all `no usable constraints` for `0 < s.y-1` / `1 ≤ s.y` /
   `0 < s.y`: `s.hy : 2 ≤ s.y` never brought into context
   (final omega :141 itself succeeded). Fix: add `have hy := s.hy`
   as first tactic line of `rawsol_repunit`. All 5 printed
   theorems sorryAx-tainted until then; fields=6, labels stand.
5. **51192408192 assembly (deps-stage)**: OAI 7/7 EXIT:0;
   REPO_DEP EXIT:0 x8 (t20_t21, t22, mod4, bridge, free_kills,
   real_quad, **small_unit dep7**, zone5 dep8 — GeomSum fix at
   4f2a21e verified, dep7 saga closed); dep9
   `h2_frontier_62_to_2000_rq.lean` 100x `unsolved goals
   ⊢ Nat.Prime <p>` (first :21:37 Prime 23, then 5,5,5,29,...)
   + maxErrors cap (101 error lines, censored — true count
   unknown >100). Cause: frontier imports NormNum but not its
   Prime extension, so `(by norm_num)` leaves Nat.Prime goals
   (decide+kernel fallback never reached). Fix already in tree:
   1f052bc adds NormNum.Prime import (lane128_2). This run is
   SUPERSEDED; redispatch assembly (same oai+18 deps) at
   >=1f052bc only after identifying newer in-progress runs
   51194413174/51194952623 @1f052bc (targets not in gh log at
   23:14Z check — likely this redispatch; do not duplicate).
   Target never ran; fields=6, never quote 5.
6. **51192373520 pronic lane127_8 (deps-stage, sole error)**:
   deps quad_ideal_bridge + hensel_split EXIT:0, then
   `qadic_aligned_jay.lean:1:0 unknown module prefix
   'small_bases_3_4_7'` — qadic imports small_bases (its :12)
   but dispatch repo_deps omitted it. Dispatch-only fix: insert
   `small_bases_3_4_7.lean` before `qadic_aligned_jay.lean`
   (order as in 51192877584, where qadic then EXIT:0). No code
   change. Target never ran; pronic_large_t LABELLED, fields=6.
7. **51192362018 t18 lane127_4 NO VERDICT**: repo_deps 3/3
   EXIT:0 (lane123_8, lane125_6 60s, lane126_4); Run-slot
   started 23:02:19Z, process exit 143 (SIGTERM) 23:05:39Z
   (~200s in slot, inner timeout was 720), Upload-log skipped,
   no artifact, no Lean error/axioms/RESULT in gh log. Cause
   not in evidence (job timeout_minutes as dispatched unknown;
   file prescribes timeout_minutes=30). Do NOT quote as FAIL of
   the mathematics and do NOT quote t18 bridge/S1c as checked.
   Next: redispatch exact prescribed shape in lane127_4 header
   (kind=lean, same 3 repo_deps, inner 720, timeout_minutes=30);
   if SIGTERM recurs ~200s, split cond1/span decide+kernel
   re-proofs into a repo_dep shard to isolate/preserve artifact.

## Cross-check vs STATUS fold
fields=6 ✓ (assembly+pronic targets never passed/ran),
closes=0 ✓, delta_paid t9 only ✓ (both delta slots died at
import), promotions=0 ✓ (fusion presence shard failed; presence
≠ promotion regardless), C19 5/6 ✓ (no C19 run in batch).
STATUS top fold (lane124+125+126) statements superseded by this
batch: "merged AS shard lane125_6 Lean-NOT_RUN / t18 cond2 not
quotable until merged slot EXIT:0" — now EXIT:0, tree-form cond2
quotable with ceiling above; "dep7 EXIT:1 ... GeomSum next" —
dep7 EXIT:0, frontier dep9 is the new assembly blocker (fix in
tree at 1f052bc, slot pending). Sibling runs @4f2a21e not in
brief (51192351753 lane127_6_sat success, 51192356769
lane127_3_coleman failure, 51192345379 lane127_7_poitou failure)
not harvested here — other lanes own them.

RESULT lane128_1_harvest pass51192864282_t18_EXIT0_axioms_clean_sorryAx0 dep7_EXIT0_in51192408192_dep9_frontier_NatPrime_x100_fix1f052bc delta_import_wrong_x2 fusion_eraseDup_sole pronic125_8_errors4_causes2 pronic127_8_deps_order_sole t18_127_4_SIGTERM143_no_verdict closes=0 fields=6 delta_paid=t9_only promotions=0 C19=5/6
EXIT:0

## Friction footer
- Trouble: artifact shape is inconsistent by failure stage —
  slot.log (5 runs) vs repo-deps.log-only (2, Run-slot never ran)
  vs NO artifact (1, SIGTERM skipped Upload despite if:always()).
  Harvest rule: identify stage from gh steps/log first; never
  assume slot.log exists, and a missing artifact + exit143 is
  NO VERDICT, not a Lean FAIL. Bulk: workflow `cp drafts/*.log
  slot-out/` makes every artifact ~49MB/750 files; extract
  slot.log/repo-deps.log only, bulk stays in gh_tmp.
- Trouble: wrong import name `Mathlib.Data.Complex.Exponential`
  propagated through 4 files incl. a generator and a fresh
  lane128_5 copy — grep-fix all copies, and verify import module
  exists at pin before dispatch (1s slots wasted x2 here).
- What worked: gh-log TARGET/REPO_DEPS lines identified
  deps-stage targets that slot.log never names; error-count
  recomputation (101 = 100+censor) kept frontier count honest.
