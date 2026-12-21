# Pronic Hensel patch — exact unapplied patch text

Date: 2026-12-21 (swarm76 7/10). Status: **UNAPPLIED, UNCHECKED**.
Author ran no Lean/git/heavy CAS, edited only this sheet; no
`.lean` file edited. This is the copy-ready patch text distilled
from the two payload sheets below — apply from here, check in the
serialized order in §4, and do not quote any result as proved
until its EXIT:0 log exists (§5).

## Sources (payload owners; do not fork a third copy of payloads)

- `drafts/pronic_hensel_exact.md` — rename+extension+BHV hunks,
  pre-state, rollback, acceptance.
- `drafts/pronic_general_k_exact.md` — general-k bridge artefact
  (555 lines, 36 theorems, sha256
  `5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5`),
  its blocker and exact check slot.
- Extension payload itself: `drafts/h2_check_extension_apply.md`
  (apply verbatim; this sheet pins order/gates, not its ~200 lines).

Pre-state re-verified light-grep at writing, matching both sources:
`hensel_split.lean` absent; `hensel_split_full.lean` 2050 lines,
:12 commented quad import; `h2_check.sh` 43 lines (extension not
applied); exactly 7× `import hensel_split`
(`composite_certs.lean:4`, `composite_helpers.lean:7`,
`h2_trackB_closed.lean:7`, `h2_trackB_engine.lean:8`,
`h2_trackB_helpers.lean:10`, `h2_trackB_ruleB.lean:9`,
`qadic_aligned_jay.lean:13`), 0× `import hensel_split_full`;
exactly 3× `import qadic_aligned` (`composite_certs.lean:5`,
`composite_helpers.lean:8`, `h2_trackB_ruleB.lean:10`);
`h2_pronic_complete_bhv.lean` 271 lines, `odd_ne_pm_one` :209,
sole call :231; concatenated copy 5678 lines.
If any item differs at apply time: partial apply — stop, diff
against payload docs, do not stack a second apply.

Launch gate for every Lean step below (Jason-approved B+D,
2026-12-21): MemAvailable ≥1024 MiB AND SwapFree ≥512 MiB, logged
at launch minute; serialized, main agent only; swarm quiesced;
one heavy CAS at a time (none parallel). File edits may proceed
below gate; checks may not. Do not lower gate / extend caps.

## 1. Extension hunks — Patch A, FIRST (before rename)

Rename alone is not checkable: current 43-line harness builds no
local-dep oleans, so rename-first failure masquerades as rename
fault. Apply `drafts/h2_check_extension_apply.md` verbatim:

- [ ] A1 §1 mechanical extraction (asserts + `bash -n` + diff
      eyeball; never hand-copy the ~200-line script), backup
      `drafts/h2_check_pre_extension_backup.sh`, `.gitignore`
      containing `.h2build/`. Assert fires = doc drifted, stop.
- [ ] A2 §2 lint-only exact expectations: bgk4 exit 3
      `MISSING MODULE bgk3`; `h2_trackB_closed` pre-rename exit 3
      `MISSING MODULE hensel_split`; `h2_c7_certs` exit 0 lint ok;
      RESULT last log line each. Deviation = rollback (§6 of
      hensel_exact), no Lean.
- [ ] A3 §3 first full check `h2_c7_certs` EXIT:0 `rebuilt=1`
      (known-good isolates extension faults; linter-only failure →
      one `H2_MINIMPORTS=0` attribution rerun).
- [ ] A4 §4 rerun EXIT:0 `cached=1`. No synthetic `touch` test
      (manifest is content-hash).

## 2. Rename hunks — Patch B (one change, after A checks pass)

```bash
cd ~/workspace/goormaghtigh-lean
mv hensel_split_full.lean hensel_split.lean   # plain mv, no git
```

Zero importer edits for the rename itself (7 importers already
say `import hensel_split`; 0 say `hensel_split_full`).

Hunk B1 — `hensel_split.lean:12` (QuadBridge symbols used
directly; import is load-bearing, not redundant):

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
```

Hunks B2–B4 — one identical line each; without these the
`open GoormaghtighQAdic` capital-A trap still fails 3 importers.
Do NOT rename jay over the skeleton `qadic_aligned.lean`.
(`qadic_aligned_jay.lean:11-13` imports `small_bases_3_4_7`,
`quad_ideal_bridge`, `hensel_split` — so B2–B4 only check after
the rename.)

```diff
 # composite_certs.lean:5
 # composite_helpers.lean:8
 # h2_trackB_ruleB.lean:10
-import qadic_aligned
+import qadic_aligned_jay
```

Text refs, same change (line refs re-grepped 2026-12-21; older
README:157 / OBLIGATIONS:138 are stale): `README.md:2485`,
`OBLIGATIONS.md:2293-2294`, `h2_free_aligned.lean:14` comment:
`hensel_split_full.lean` → `hensel_split.lean` (cited `:950`
inside OBLIGATIONS keeps its number; rename shifts no lines).

NOT in this change: concatenated `*_check.lean` banners (stale
only on regeneration); transitive quad-import minimisation in
the 7 importers (separate measured change, minimal-imports rule);
`bgk3` module (separate H1-legacy call; it is the lint negative
test); shim option B / importer-rename option C (rejected).

## 3. BHV Q ≠ 0 obligation — Patch C (claim discipline only)

Obligation: `BHVOddLehmerHyp.odd_ne_pm_one` is false as stated —
counterexample `(R,Q,ℓ)=(-1,0,15)`; BHV Thm 1.4 needs
`αβ=Q≠0`. Pronic route does not consume BHV (non-Wieferich kill
unconditional); never cite "modulo BHV" before or after. Repair
makes the labelled hypothesis honest; it formalizes nothing and
closes no curve. Both copies must be patched — do not strand
the concatenated copy.

Hunk C1 — `h2_pronic_complete_bhv.lean:208-214` (structure;
`odd_ne_pm_one` :209), plus docstring :204-207 add "with `Q ≠ 0`"
in the same edit:

```diff
 structure BHVOddLehmerHyp : Prop where
   odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
     IsCoprime R Q →
+    Q ≠ 0 →
     R - 4 * Q < 0 →
     (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
     15 ≤ ℓ →
     lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

Hunk C2 — sole call site `h2_pronic_complete_bhv.lean:231-232`
(`hy2 : 2 ≤ y` in scope; no new imports):

```diff
     have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
-      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
+      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
+      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Fallback if `pow_ne_zero` shape differs at pin:
`(by positivity : (0:ℤ) < y ^ 2).ne'` — try `pow_ne_zero` first.
No other consumer: grep `odd_ne_pm_one` /
`h2_pronic_complete_all_k` / `import h2_pronic_complete_bhv`
hits only this file + concatenated copy; theorem statements
unchanged, only the labelled hypothesis becomes true.

Concatenated copy: regenerate `h2_pronic_complete_bhv_check.lean`
(5678 lines) from patched source if the process is reproducible;
else apply C1+C2 verbatim at :5615-5621 (structure) and
:5638-5639 (call) and note hand-patch in the new log header.
New log supersedes `check4.log`; logs 1–3 contain `sorryAx`,
never cite, do not edit old logs.

General-k bridge note (step 2, not a hunk here): promotion is
`cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean`
only after §4 rename checks pass; keep Gemini (Google) Neon High
credit line in header verbatim; imports as drafted
(`Mathlib.Tactic.Ring`, `Mathlib.Algebra.Ring.Parity`,
`h2_pronic_universal`) — any fix needing a new import adds the
single module, never wholesale Mathlib.

## 4. Serialized check card (main agent only)

Gate every step: B+D memory gate + swarm quiesced + no other
Lean/heavy CAS. Stop on first failure; each step adds one module
over cached deps for clean attribution. Do not skip to
`h2_trackB_closed`. Logs `drafts/check_<date>_*.log`, RESULT/EXIT
last line, sha256 of checked file folded into STATUS same turn.

- [ ] Lint: `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean`
      ok, 9-module topo `small_bases_3_4_7, quad_ideal_bridge,
      hensel_split, h2_free_kills, h2_trackB_engine,
      qadic_aligned_jay, h2_trackB_ruleB, h2_trackB_helpers,
      h2_trackB_closed`; bgk4 still exit 3 `MISSING bgk3`.
- [ ] `quad_ideal_bridge` EXIT:0 (leaf; isolates pin issues).
- [ ] `hensel_split` EXIT:0 — fix target, expect long pole
      (2050 lines). Unknown `QuadElt`/`IdealCert` = B1 missed.
      Proof-internal failure = concatenation-era drift: log first
      error verbatim in STATUS, do not patch proofs in this change.
- [ ] `small_bases_3_4_7`, then `qadic_aligned_jay` EXIT:0.
- [ ] `h2_free_kills` → `h2_trackB_engine` → `h2_trackB_ruleB`
      (first edited-qadic importer; `GoormaghtighQAdic` open
      failure = B2–B4 missed) → `h2_trackB_helpers`, EXIT:0 each.
- [ ] `h2_trackB_closed` EXIT:0 + RESULT — assembly prerequisite
      milestone, not H2 math progress; record exactly that.
- [ ] `composite_helpers` → `composite_certs` EXIT:0
      (decide cost is the risk; harness timeout stands).
- [ ] General-k bridge (only after all above; sha must match §0):
      ```sh
      cd ~/workspace/goormaghtigh-lean
      sha256sum drafts/pronic_general_k_bridge.lean.txt   # 5c124c4c…
      cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean
      ./h2_check.sh h2_pronic_bridge.lean drafts/check_20261221_pronic_bridge.log
      ```
      EXIT:0; axioms in scratch only (never in file), standard
      subset of {propext, Classical.choice, Quot.sound}, no
      sorryAx; header "DRAFT, UNCHECKED" replaced same turn with
      log + sha. Predicted first failures, in order: simp on
      `(2m)/2` / `((2m+1)−1)/2` parity S2; `dsimp [phi]`;
      `linarith` on `hy_eq` after `dsimp [QuadElt.mul]`;
      ext/dsimp alphaElt goal shape. Fixes stay in
      `h2_pronic_bridge.lean`.
- [ ] BHV: `./h2_check.sh h2_pronic_complete_bhv_check.lean
      drafts/check_<date>_h2_pronic_complete_bhv_qrepair.log`
      EXIT:0; `#print axioms` both closure theorems only
      `[propext, Classical.choice, Quot.sound]`, no `sorryAx`,
      no new sorry/admit/axiom/native_decide in diff. C2 failure
      = `pow_ne_zero` shape (fallback §3), not hypothesis change.
- [ ] Grep clean: `^import qadic_aligned$` 0 hits,
      `^import hensel_split_full$` 0 hits, `hensel_split_full`
      only in concatenated banners + drafts/history; `Q ≠ 0`
      present in both BHV copies.
- [ ] Same-turn md fold: STATUS (extension+rename applied,
      per-module logs/elapsed, delete "hensel_split missing" /
      "h2_check cannot build local deps"; BHV repaired+rechecked,
      status stays OPEN-PUBLISHED), OBLIGATIONS rows 69/70
      filename + row 24 `Q ≠ 0`, plan/README only if
      contradicting, `dead_end.md:8` resolution note appended
      (keep original). agents.md trouble log for any deviation.
- [ ] Tree left uncommitted, `.h2build/` gitignored.
      Defaults-go is NOT commit/push/submit approval; R3 held.
      Next step named in STATUS: u-order lemma / one-split gate,
      not bulk certs.

Rollback (exact inverse, any point): BHV remove C1/C2 in source
+ copy; hensel `mv hensel_split.lean hensel_split_full.lean`,
re-comment :12, revert B2–B4 + text refs, delete
`.h2build/hensel_split.olean` + manifest row; extension restore
`drafts/h2_check_pre_extension_backup.sh`, `rm -rf .h2build`,
remove gitignore line. Pin change without rollback:
`rm -rf .h2build` mandatory (manifest hashes source only).

## 5. Claim ceiling (unchecked)

- This sheet: patch text only. Nothing applied, nothing checked;
  no theorem name in it may be quoted as proved.
- Even after §4 all EXIT:0: extension+rename = assembly
  prerequisite, closes no curve, discharges no `pronic_large_t`;
  general-k bridge proves closed-form data + orientation-
  conditional consumers only (`pronic_bridge_of_orientation`,
  `pronic_no_sol_of_orientation` for `y=k(k+1)`, `m=1`) —
  orientation dispatch fields (`hN`, `hR`, Hensel
  `hCA0/hCB0/hC4m/hC8m`, `hEta0_A`, `hPsi0_A`, `hA_mem`/`hB_mem`)
  stay labelled, even-t pronic uncovered, no `BridgeInputs`
  field discharged by itself; BHV repair = honest hypothesis,
  formalizes nothing, BHV status stays OPEN-PUBLISHED.
- Acceptance = RESULT+EXIT:0 log per module in §4 order + axioms
  scratch standard-only where stated + grep-clean + same-turn md
  fold. Patch applied without its check log is not done; check
  without memory-gate reading logged is not quotable.
- Do not: check before extension; rename jay over skeleton;
  patch proofs inside rename change; cite BHV / `check4.log`
  logs 1–3; hand-copy survivor/cert tables; lower memory gate;
  extend timeouts; commit/push/submit without Jason approval;
  record any of this as curve closure / `pronic_large_t` discharge.

## Friction footer

- Slowed: nothing in the payloads — work was re-verifying
  pre-state still matches both 2026-12-21 sources (it does,
  light grep above) and merging two sheets without forking a
  third payload copy; extension script deliberately referenced,
  not re-inlined.
- Guessed: hensel standalone check cost / concatenation-era
  drift; `composite_certs` decide cost non-concatenated;
  `pow_ne_zero` elaboration at pin (fallback in §3);
  `_check.lean` regeneration reproducibility; bridge first-check
  failure order (from draft footer, untested). No Lean run.
- Rule candidate: patch sheets that merge ≥2 exact cards state
  claim ceiling per artefact (rename / bridge / BHV separately),
  since a single "unchecked" banner lets the strongest artefact
  lend credibility to the weakest at fold time.
