# swarm78 7/10 — pronic manual-apply sequence

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by this agent; nothing applied. This is the exact hand-edit +
serialized-check card for the main agent, synthesized from:

- `drafts/pronic_hensel_patch.md` (280 lines, swarm76 7/10) — payloads.
- `drafts/swarm77_pronic_patch_audit.md` (219 lines) — corrections,
  which override the patch sheet where they conflict (marked [audit]).

Anchors below re-verified by light grep/sed at writing (pre-state
unchanged from audit §1). If any anchor differs at apply time: STOP,
partial apply — diff against payload docs, do not stack a second apply.

## 0. How to apply — manual edits ONLY [audit §2, §5.1]

- Do NOT `git apply` the patch sheet. B1 as printed is corrupt
  (`git apply --check`: `error: corrupt patch at line 8`; header
  promises 7 lines, sheet prints 3). B2–B4/C1/C2 are snippets, not
  unified diffs (`No valid patches in input`). Content is verified
  character-for-character; packaging is not machine-applicable.
- Apply every hunk below by hand-edit at the named file:line anchor.
  Ignore the patch sheet's "copy-ready patch text" title claim.
- Corrections to carry into every fold [audit §3–§5]:
  1. Bridge artefact = **34 theorems** (0 lemma, 4 def, 1 structure,
     555 lines), not 36. Sha256 (re-verified at writing):
     `5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5`.
  2. SorryAx logs: **only** `h2_pronic_complete_bhv_check1.log`
     contains `sorryAx` (5 hits); check2/check3/check4 logs are
     sorryAx-free but predate the repair. New log supersedes check4;
     cite none of the old logs as post-repair; do not edit old logs.
  3. BHV label touch added to Patch C (step C0 below) [audit slip 3].
  4. Bridge check log dated by actual apply date:
     `drafts/check_<date>_pronic_bridge.log`, not hard-coded 20261221.
- Gate for every Lean step (Jason-approved B+D, 2026-12-21):
  MemAvailable ≥1024 MiB AND SwapFree ≥512 MiB, logged at launch
  minute; serialized, main agent only; swarm quiesced; no parallel
  heavy CAS. File edits may proceed below gate; checks may not.
  Do not lower gate / extend caps / commit / push / submit.
- Stage order (attribution): A extension → A checks → B rename edits
  → B checks → bridge copy+check → C BHV edits → BHV check →
  grep-clean + md fold. Stop on first check failure; do not skip
  ahead (in particular not to `h2_trackB_closed`).

Pre-state to re-confirm before step A1 (all verified at writing):
`hensel_split.lean` absent; `hensel_split_full.lean` 2050 lines,
:12 `-- import quad_ideal_bridge (concatenated in check assemblies)`
after NormNum :10 / Ring :11; `h2_check.sh` 43 lines; exactly 7×
`import hensel_split` (`composite_certs.lean:4`,
`composite_helpers.lean:7`, `h2_trackB_closed.lean:7`,
`h2_trackB_engine.lean:8`, `h2_trackB_helpers.lean:10`,
`h2_trackB_ruleB.lean:9`, `qadic_aligned_jay.lean:13`), 0×
`import hensel_split_full`; exactly 3× `import qadic_aligned`
(`composite_certs.lean:5`, `composite_helpers.lean:8`,
`h2_trackB_ruleB.lean:10`); `h2_pronic_complete_bhv.lean` 271 lines,
structure :208, `odd_ne_pm_one` :209, sole call :231-232,
`hy2 : 2 ≤ y` :226; concatenated copy
`h2_pronic_complete_bhv_check.lean` 5678 lines, structure :5615,
call :5638-5639; no `Q ≠ 0` in either BHV copy yet.

## 1. Patch A — check-harness extension, FIRST

Rename alone is not checkable (43-line harness builds no local-dep
oleans; rename-first failure masquerades as rename fault). Apply
`drafts/h2_check_extension_apply.md` verbatim — do not re-inline or
hand-copy its ~200 lines here:

- [ ] A1 (its §1): mechanical extraction (asserts + `bash -n` + diff
      eyeball), backup `drafts/h2_check_pre_extension_backup.sh`,
      `.gitignore` containing `.h2build/`. Assert fires = doc
      drifted, stop.
- [ ] A2 (its §2) lint-only, exact expectations: bgk4 exit 3
      `MISSING MODULE bgk3`; `h2_trackB_closed` pre-rename exit 3
      `MISSING MODULE hensel_split`; `h2_c7_certs` exit 0 lint ok;
      RESULT last log line each. Any deviation = rollback (§5),
      no Lean.
- [ ] A3 (its §3): first full check `h2_c7_certs` EXIT:0
      `rebuilt=1` (known-good isolates extension faults;
      linter-only failure → one `H2_MINIMPORTS=0` attribution rerun).
- [ ] A4 (its §4): rerun EXIT:0 `cached=1`. No synthetic `touch`
      test (manifest is content-hash).

Proceed to Patch B only after A2–A4 pass exactly.

## 2. Patch B — hensel rename + qadic import fix (one change)

- [ ] B0 rename (plain mv, no git):
      `mv hensel_split_full.lean hensel_split.lean`
      Zero importer edits for the rename itself (7 importers already
      say `import hensel_split`).
- [ ] B1 `hensel_split.lean:12`: replace the commented line
      `-- import quad_ideal_bridge (concatenated in check assemblies)`
      with `import quad_ideal_bridge`
      (load-bearing: `QuadElt`/`IdealCert` used directly in body).
      Leave NormNum :10 / Ring :11 and all other lines untouched.
- [ ] B2 `composite_certs.lean:5`: `import qadic_aligned` →
      `import qadic_aligned_jay`
- [ ] B3 `composite_helpers.lean:8`: `import qadic_aligned` →
      `import qadic_aligned_jay`
- [ ] B4 `h2_trackB_ruleB.lean:10`: `import qadic_aligned` →
      `import qadic_aligned_jay`
      (B2–B4 kill the `open GoormaghtighQAdic` capital-A trap vs
      skeleton `namespace GoormaghtighQadic` in `qadic_aligned.lean:44`;
      jay is `GoormaghtighQAdic` :33. Do NOT rename jay over the
      skeleton. Note surrounding context differs per file — edit the
      single named line in each, nothing else.)
- [ ] B5 text refs, same change: `hensel_split_full.lean` →
      `hensel_split.lean` at `README.md:2485`,
      `OBLIGATIONS.md:2293-2294` (rows 69/70; cited `:950` inside
      keeps its number — rename shifts no lines), and
      `h2_free_aligned.lean:14` comment. Do NOT touch stale
      README:157 / OBLIGATIONS:138 (unrelated lines now).

NOT in this change: concatenated check-file banners (stale only on
regeneration); transitive quad-import minimisation in the 7 importers
(separate measured change); `bgk3` module (lint negative test);
shim option B / importer-rename option C (rejected); any proof patch.

## 3. Check order I — rename chain, then bridge (serialized, gated)

Logs `drafts/check_<date>_<module>.log` with actual date, RESULT/EXIT
last line, sha256 of checked file folded into STATUS same turn.
Each step adds one module over cached deps. Stop on first failure.

- [ ] 1. Lint: `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean`
      ok, 9-module topo `small_bases_3_4_7, quad_ideal_bridge,
      hensel_split, h2_free_kills, h2_trackB_engine,
      qadic_aligned_jay, h2_trackB_ruleB, h2_trackB_helpers,
      h2_trackB_closed`; bgk4 still exit 3 `MISSING bgk3`.
- [ ] 2. `quad_ideal_bridge` EXIT:0 (leaf; isolates pin issues).
- [ ] 3. `hensel_split` EXIT:0 — expect long pole (2050 lines).
      Unknown `QuadElt`/`IdealCert` = B1 missed. Proof-internal
      failure = concatenation-era drift: log first error verbatim
      in STATUS, do not patch proofs in this change.
- [ ] 4. `small_bases_3_4_7` EXIT:0, then `qadic_aligned_jay` EXIT:0.
- [ ] 5. `h2_free_kills` → `h2_trackB_engine` → `h2_trackB_ruleB`
      (first edited-qadic importer; `GoormaghtighQAdic` open failure
      = B2–B4 missed) → `h2_trackB_helpers`, EXIT:0 each.
- [ ] 6. `h2_trackB_closed` EXIT:0 + RESULT — assembly prerequisite
      milestone, not H2 math progress; record exactly that.
- [ ] 7. `composite_helpers` → `composite_certs`, EXIT:0 each
      (decide cost is the risk; harness timeout stands).
- [ ] 8. General-k bridge, only after 1–7 pass and sha matches §0:
      ```sh
      cd ~/workspace/goormaghtigh-lean
      sha256sum drafts/pronic_general_k_bridge.lean.txt
      cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean
      ./h2_check.sh h2_pronic_bridge.lean drafts/check_<date>_pronic_bridge.log
      ```
      EXIT:0; axioms in scratch only (never in file), standard
      subset of {propext, Classical.choice, Quot.sound}, no
      sorryAx; keep credit line "Gemini (Google) Neon High" (header
      :3) verbatim; header "DRAFT, UNCHECKED" replaced same turn
      with log + sha; imports stay `Mathlib.Tactic.Ring`,
      `Mathlib.Algebra.Ring.Parity`, `h2_pronic_universal` (any fix
      needing a new import adds the single module, never wholesale
      Mathlib; fixes stay in `h2_pronic_bridge.lean`). Predicted
      first failures, in order: simp on `(2m)/2` / `((2m+1)−1)/2`
      parity S2; `dsimp [phi]`; `linarith` on `hy_eq` after
      `dsimp [QuadElt.mul]`; ext/dsimp alphaElt goal shape.

## 4. Patch C — BHV `Q ≠ 0` repair (claim discipline only)

`BHVOddLehmerHyp.odd_ne_pm_one` is false as stated (counterexample
`(R,Q,ℓ)=(-1,0,15)`, verified against the def [audit §4]); BHV
Thm 1.4 needs `αβ=Q≠0`. Pronic route does not consume BHV; never
cite "modulo BHV" before or after. Repair makes the labelled
hypothesis honest; it formalizes nothing, closes no curve, status
stays OPEN-PUBLISHED. Theorem statements unchanged. Patch BOTH
copies — do not strand the concatenated copy. No other consumer
exists (grep-verified [audit §4]); do not edit the warning label at
`h2_spectral_bridge_full.lean:3052-3056` in this change.

Apply in `h2_pronic_complete_bhv.lean`, then mirror in
`h2_pronic_complete_bhv_check.lean` (regenerate from patched source
if the process is reproducible; else hand-apply at the copy anchors
and note hand-patch in the new log header):

- [ ] C0 label touch [audit slip 3], both copies, label only:
      - Header (:11-13 source / :5418-5420 copy): after
        `Zero \`sorry\`, zero \`nlinarith\`, standard axioms only.`
        insert line:
        `Closure theorems are modulo labelled \`BHVOddLehmerHyp\` (OPEN-PUBLISHED).`
      - QuadElt docstring (:244-246 source / :5651-5653 copy):
        append to `all unknown Wieferich primes). -/` the clause
        ` Modulo labelled \`BHVOddLehmerHyp\` (OPEN-PUBLISHED). -/`
        i.e. replace final `). -/` with
        `). Modulo labelled \`BHVOddLehmerHyp\` (OPEN-PUBLISHED). -/`
- [ ] C1 structure docstring (:205-207 source; copy docstring
      immediately above :5615): add `with \`Q ≠ 0\`` — exact edit:
      `satisfies \`|L_{2ℓ+1}(√R, Q)| > 1\`` →
      `with \`Q ≠ 0\` satisfies \`|L_{2ℓ+1}(√R, Q)| > 1\``
- [ ] C2 hypothesis field (:208-214 source / :5615-5621 copy):
      insert one line `    Q ≠ 0 →` immediately after
      `    IsCoprime R Q →` (4-space indent, before
      `    R - 4 * Q < 0 →`). Nothing else in the structure moves.
- [ ] C3 sole call site (:231-232 source / :5638-5639 copy;
      `hy2 : 2 ≤ y` in scope, no new imports): replace
      ```
          (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
      ```
      with
      ```
          (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
          (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
      ```
      (6-space indent preserved. `pow_ne_zero` shape is
      elaboration-unverified until check 9; fallback, only if it
      fails: `(by positivity : (0:ℤ) < y ^ 2).ne'` in the same slot.)

## 5. Check order II — BHV, grep-clean, md fold, rollback

- [ ] 9. BHV check (gated, serialized):
      `./h2_check.sh h2_pronic_complete_bhv_check.lean drafts/check_<date>_h2_pronic_complete_bhv_qrepair.log`
      EXIT:0. `#print axioms` for both closure theorems
      (`h2_pronic_complete_all_k`, `h2_pronic_quadElt_complete_all_k`)
      already exists in-file (:268-269 source, :5675-5676 copy) —
      read it from the log, do not add a duplicate scratch print
      [audit §4]. Expect only
      `[propext, Classical.choice, Quot.sound]`, no `sorryAx`, no
      new sorry/admit/axiom/native_decide in the diff. C3 failure =
      `pow_ne_zero` shape (fallback above), not hypothesis change.
- [ ] 10. Grep clean: `^import qadic_aligned$` 0 hits;
      `^import hensel_split_full$` 0 hits; `hensel_split_full`
      only in concatenated banners + drafts/history; `Q ≠ 0`
      present in both BHV copies; bridge count quoted as 34.
- [ ] 11. Same-turn md fold: STATUS (extension+rename applied,
      per-module logs/elapsed, delete "hensel_split missing" /
      "h2_check cannot build local deps"; BHV repaired+rechecked,
      status stays OPEN-PUBLISHED; bridge log+sha, 34 theorems),
      OBLIGATIONS rows 69/70 filename + row 24 `Q ≠ 0` — resolving
      row 24's "blocks 19 pronic bases" tension explicitly
      (pronic route needs no BHV), not just appending [audit §4];
      plan/README only if contradicting; `dead_end.md:8` resolution
      note appended (keep original line). agents.md trouble log
      for any deviation, incl. sorryAx wording fix (§0.2).
- [ ] 12. Tree left uncommitted, `.h2build/` gitignored.
      Defaults-go is NOT commit/push/submit approval; R3 held.
      Next step named in STATUS: u-order lemma / one-split gate,
      not bulk certs.

Rollback (exact inverse, any point, reverse stage order): BHV
remove C0–C3 in source + copy; bridge delete `h2_pronic_bridge.lean`
(artefact in drafts untouched); hensel
`mv hensel_split.lean hensel_split_full.lean`, re-comment :12,
revert B2–B5, delete `.h2build/hensel_split.olean` + manifest row;
extension restore `drafts/h2_check_pre_extension_backup.sh`,
`rm -rf .h2build`, remove gitignore line. Pin change without
rollback: `rm -rf .h2build` mandatory (manifest hashes source only).

## 6. Claim ceiling

- Until its EXIT:0 log exists, nothing here may be quoted as proved.
- Even after checks 1–9 all EXIT:0: extension+rename = assembly
  prerequisite, closes no curve, discharges no `pronic_large_t`;
  bridge proves closed-form data + orientation-conditional
  consumers only (`pronic_bridge_of_orientation` :487,
  `pronic_no_sol_of_orientation` :525, for `y=k(k+1)`, `m=1`) —
  orientation fields (`hN/hR/hCA0/hCB0/hC4m/hC8m/hEta0_A/hPsi0_A/
  hA_mem/hB_mem`) stay labelled, even-t pronic uncovered, no
  assembly `BridgeInputs` field discharged by itself; BHV repair =
  honest hypothesis, formalizes nothing, OPEN-PUBLISHED.
- Acceptance = RESULT+EXIT:0 log per module in check order 1–9 +
  axioms standard-only where stated + grep-clean (10) + same-turn
  md fold (11). Patch applied without its check log is not done;
  check without memory-gate reading logged is not quotable.
- Do not: `git apply` the patch sheet; check before extension;
  rename jay over skeleton; patch proofs inside rename change;
  cite BHV or old check logs as post-repair; quote 36 theorems;
  hand-copy survivor/cert tables; lower memory gate; extend
  timeouts; commit/push/submit without Jason approval; record any
  of this as curve closure / `pronic_large_t` discharge.

## Friction footer

- Slowed: reconciling two sheets where the audit overrides the
  patch (manual-only, 34 not 36, sorryAx log 1 only, C0 labels,
  log dating) without forking a third payload copy; C0/C1 exact
  wording had to be pinned here since audit recommended the touch
  without giving text — applier should treat C0/C1 wording as
  label-only and freely adjust phrasing, never statements.
- Guessed: nothing about Lean elaboration. Still check-time
  unknowns, as both sources state: `pow_ne_zero` shape (fallback
  C3), hensel standalone drift/cost, `composite_certs` decide
  cost, concatenated-copy regeneration reproducibility, bridge
  first-failure order. No Lean/git/CAS run by this agent.
- Rule candidate: an apply card distilled from a patch sheet +
  its audit must carry an explicit override list (§0 here) naming
  every audit correction, or the applier re-imports the audited
  slips (36 theorems, sorryAx logs, "copy-ready") at fold time;
  and label-touch recommendations get exact replacement text in
  the audit itself, not left for the next sheet to invent.
