# swarm80 7/10 — pronic ordered manual-edit checklist (FINAL)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by this agent; nothing applied. Final tick-list consolidating
`drafts/swarm78_pronic_apply.md` (apply card / payloads) +
`drafts/swarm79_pronic_ready.md` (readiness + line pins + B1 repair
spec). Where this sheet and swarm78/79 conflict, swarm79 wins;
payload text itself lives in swarm78 / `pronic_hensel_patch.md` /
`h2_check_extension_apply.md` — do not re-derive it here.

## 0. Verdict at writing minute (2026-12-21 ~08:46 PST)

- **GO manual edits** in order below: all anchors re-verified live
  (§1), pre-state unchanged, no partial apply.
- **NO-GO Lean checks now**: `MemAvailable: 551744 kB` (≈539 MiB
  < 1024 MiB gate), `SwapFree: 942560 kB` (≈920 MiB ≥ 512 MiB).
  Worse than swarm79's ≈874 MiB. Edits may proceed below gate;
  checks may not. Re-read `/proc/meminfo` at each launch minute,
  log the pair; never lower gate / extend caps. Practically A2–A4
  gate Patch B, so wait for gate then run stages uninterrupted.
- **NO-GO `git apply`** of `pronic_hensel_patch.md`: B1 corrupt as
  printed, B2–B4/C1/C2 snippets not diffs (swarm79 §3). B1 by hand
  (step B1 below); sheet repair (swarm79 §3.3 Option 1) is a
  separate optional edit, never a precondition.
- Serialized main-agent-only checks, swarm quiesced, one heavy CAS
  at a time. Nothing committed/pushed/submitted without Jason.

## 1. Anchors re-verified this run (all exact, no drift)

| Item | Found |
|---|---|
| `hensel_split.lean` / `h2_pronic_bridge.lean` / extension backup / `.gitignore` | all absent (expected pre-state) |
| `hensel_split_full.lean` | 2050 lines; :9 LinearCombination, :10 NormNum, :11 Ring, :12 `-- import quad_ideal_bridge (concatenated in check assemblies)`, :13 blank, :14 `/-!` |
| `h2_check.sh` | 43 lines (extension unapplied) |
| `^import hensel_split$` | 7×: `composite_certs:4`, `composite_helpers:7`, `h2_trackB_closed:7`, `h2_trackB_engine:8`, `h2_trackB_helpers:10`, `h2_trackB_ruleB:9`, `qadic_aligned_jay:13` |
| `^import hensel_split_full$`, `^import qadic_aligned_jay$` | 0× / 0× |
| `^import qadic_aligned$` | 3×: `composite_certs:5`, `composite_helpers:8`, `h2_trackB_ruleB:10` |
| `h2_pronic_complete_bhv.lean` | 271 lines; header :11-13 (`Zero \`sorry\`…` = :13), docstring :205-207 (`satisfies…` :207), structure :208, `odd_ne_pm_one` :209, `IsCoprime R Q →` :210, `R - 4 * Q < 0 →` :211, `hy2` :226, call :231-232, QuadElt doc :244-246, `#print axioms` :268-269 |
| `h2_pronic_complete_bhv_check.lean` | 5678 lines; header :5418-5420 (insert-after :5420), docstring :5612-5614, structure :5615, `IsCoprime` :5617, `R - 4 * Q` :5618, call :5638-5639, QuadElt doc :5651-5653, `#print axioms` :5675-5676 |
| `Q ≠ 0` in either BHV copy | 0 hits both |
| Bridge `drafts/pronic_general_k_bridge.lean.txt` | 555 lines, 34 thm / 0 lemma / 4 def / 1 structure, sha256 `5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5` |
| B5 refs | `README.md:2485`, `OBLIGATIONS.md:2293-2294`, `h2_free_aligned.lean:14` — all still `hensel_split_full.lean` |

Any row differs at start ⇒ STOP (swarm78 §0): partial apply, diff
against payload docs, do not stack a second apply.

## 2. Ordered checklist (tick in order; stop on first check failure)

### Stage A — harness extension FIRST (payload: `h2_check_extension_apply.md` verbatim)
- [ ] A1 its §1: mechanical extraction (asserts + `bash -n` + diff
      eyeball), backup `drafts/h2_check_pre_extension_backup.sh`,
      `.gitignore` = `.h2build/`. Assert fires = stop.
- [ ] A2 its §2 lint-only exact: bgk4 exit 3 `MISSING MODULE bgk3`;
      `h2_trackB_closed` pre-rename exit 3 `MISSING MODULE hensel_split`;
      `h2_c7_certs` exit 0 lint ok; RESULT last line each.
      Deviation = rollback (§3), no Lean.
- [ ] A3 its §3: `h2_c7_certs` EXIT:0 `rebuilt=1` (linter-only
      failure → one `H2_MINIMPORTS=0` attribution rerun).
- [ ] A4 its §4: rerun EXIT:0 `cached=1`. No synthetic `touch`.
      → Patch B only after A2–A4 pass exactly.

### Stage B — hensel rename + qadic fix (one change, hand edits)
- [ ] B0 `mv hensel_split_full.lean hensel_split.lean` (plain mv).
      Zero importer edits for rename (7 already `import hensel_split`).
- [ ] B1 `hensel_split.lean:12` by hand:
      `-- import quad_ideal_bridge (concatenated in check assemblies)`
      → `import quad_ideal_bridge`. Nothing else moves.
- [ ] B2 `composite_certs.lean:5` `import qadic_aligned` → `import qadic_aligned_jay`
- [ ] B3 `composite_helpers.lean:8` same replacement.
- [ ] B4 `h2_trackB_ruleB.lean:10` same replacement.
      (Kills `GoormaghtighQAdic`/`GoormaghtighQadic` trap; do NOT
      rename jay over skeleton; edit named line only per file.)
- [ ] B5 text refs `hensel_split_full.lean` → `hensel_split.lean` at
      `README.md:2485`, `OBLIGATIONS.md:2293-2294` (keep cited `:950`),
      `h2_free_aligned.lean:14`. Do NOT touch README:157/OBLIGATIONS:138.

### Stage I — checks 1–8 (gated §0, serialized; log `drafts/check_<actual-date>_<module>.log`, RESULT/EXIT last, sha256→STATUS same turn)
- [ ] 1 Lint `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean` ok,
      9-module topo per swarm78 §3.1; bgk4 still exit 3.
- [ ] 2 `quad_ideal_bridge` EXIT:0.
- [ ] 3 `hensel_split` EXIT:0 (long pole). Unknown QuadElt/IdealCert
      = B1 missed; proof failure = drift: log verbatim, don't patch.
- [ ] 4 `small_bases_3_4_7`, then `qadic_aligned_jay`, EXIT:0 each.
- [ ] 5 `h2_free_kills` → `h2_trackB_engine` → `h2_trackB_ruleB` →
      `h2_trackB_helpers`, EXIT:0 each.
- [ ] 6 `h2_trackB_closed` EXIT:0 (assembly prerequisite, not H2 math).
- [ ] 7 `composite_helpers` → `composite_certs`, EXIT:0 each.
- [ ] 8 Bridge only after 1–7 + sha match §1:
      `cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean`
      then `./h2_check.sh h2_pronic_bridge.lean drafts/check_<date>_pronic_bridge.log`
      EXIT:0; axioms scratch-only, ⊆ {propext, Classical.choice,
      Quot.sound}, no sorryAx; keep "Gemini (Google) Neon High"
      credit; replace header "DRAFT, UNCHECKED" same turn w/ log+sha;
      imports stay Ring/Parity/`h2_pronic_universal` (new import =
      single module only). Predicted failures: swarm78 §3.8 order.

### Stage C — BHV `Q ≠ 0` repair, BOTH copies (source then copy anchors; regenerate copy if reproducible else hand-apply + note in log)
Claim discipline only: hypothesis false as stated (`(-1,0,15)`);
repair formalizes nothing, BHV stays OPEN-PUBLISHED, never cite
"modulo BHV". Statements unchanged; don't edit
`h2_spectral_bridge_full.lean:3052-3056`.
- [ ] C0 labels both copies: insert after `Zero \`sorry\`, zero
      \`nlinarith\`, standard axioms only.` (source :13 / copy :5420)
      [swarm79 pin] the line
      `Closure theorems are modulo labelled \`BHVOddLehmerHyp\` (OPEN-PUBLISHED).`
      QuadElt doc (:244-246 / :5651-5653): `all unknown Wieferich
      primes). -/` → `all unknown Wieferich primes). Modulo labelled
      \`BHVOddLehmerHyp\` (OPEN-PUBLISHED). -/`
- [ ] C1 docstring :205-207 / :5612-5614: `satisfies \`|L_{2ℓ+1}(√R, Q)| > 1\``
      → `with \`Q ≠ 0\` satisfies \`|L_{2ℓ+1}(√R, Q)| > 1\``
- [ ] C2 insert `    Q ≠ 0 →` between `    IsCoprime R Q →`
      (:210 / :5617) and `    R - 4 * Q < 0 →` (:211 / :5618)
      [swarm79 pin]. Nothing else in structure moves.
- [ ] C3 call :231-232 / :5638-5639: replace
      `      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)`
      with
      `      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))`
      `      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)`
      Fallback only if elaboration fails:
      `(by positivity : (0:ℤ) < y ^ 2).ne'` same slot.

### Stage II — BHV check, grep, fold
- [ ] 9 `./h2_check.sh h2_pronic_complete_bhv_check.lean drafts/check_<date>_h2_pronic_complete_bhv_qrepair.log`
      EXIT:0; read in-file `#print axioms` (:268-269/:5675-5676)
      from log, no duplicate scratch; expect
      `[propext, Classical.choice, Quot.sound]`, no sorryAx/new
      sorry/admit/axiom/native_decide.
- [ ] 10 Grep-clean: `^import qadic_aligned$` 0, `^import hensel_split_full$`
      0, `hensel_split_full` only banners+drafts/history, `Q ≠ 0`
      in both BHV copies, bridge quoted as 34 (not 36), only
      `h2_pronic_complete_bhv_check1.log` cited as sorryAx-bearing
      (old logs never post-repair, never edited).
- [ ] 11 Same-turn md fold per swarm78 §5.11 (STATUS, OBLIGATIONS
      69/70 + row 24 tension resolved explicitly, plan/README only
      if contradicting, `dead_end.md:8` note appended, agents.md
      trouble log for deviations).
- [ ] 12 Tree uncommitted, `.h2build/` gitignored. Next step named
      in STATUS: u-order lemma / one-split gate, not bulk certs.

## 3. Rollback / claim ceiling (pointers, unchanged)
Rollback = exact inverse, reverse stage order, swarm78 §5 final
para (incl. `.h2build` olean/manifest removal; pin change without
rollback ⇒ `rm -rf .h2build`). Ceiling = swarm78 §6: until EXIT:0
log exists nothing quotable as proved; even 1–9 green closes no
curve, discharges no `pronic_large_t`, bridge = orientation-
conditional only, BHV OPEN-PUBLISHED. Acceptance = logs 1–9 +
axioms + grep (10) + fold (11) + gate reading logged.

## Friction footer
- Slowed: nothing material; all anchors exact in one light pass
  (final `ls` of expected-absent files exits 2 — expected, not a
  failure). Memory gate fell further since swarm79 (≈874→≈539 MiB),
  so verdict stays split edits-GO/checks-NO-GO.
- Guessed: nothing. Check-time unknowns unchanged: `pow_ne_zero`
  shape (fallback C3), hensel drift/cost, `composite_certs` decide
  cost, copy regeneration, bridge first-failure order. No
  Lean/git/CAS run.
- Rule candidate: final checklist sheets should carry the
  timestamped gate pair in the verdict (swarm79 rule, applied §0)
  and insert-after line numbers for every insertion (C0/C2 pins
  applied); expected-absent `ls` probes should be `|| true`-guarded
  so exit code doesn't masquerade as anchor failure.
