# swarm116 — zero-import tactic/lemma provenance grep (queued files)

Light read-only audit 2026-12-21. This note is the only write.
No edits/git/Lean/GHA/dispatch. H2 OPEN; provenance only, closes=0.
Method: comment/string-stripped grep over `drafts/*.lean` (23 files,
15 with 0 `import` lines) for Mathlib-only tactics
(`rcases rintro obtain norm_num norm_cast push_cast exact_mod_cast
ring_nf field_simp linarith nlinarith positivity gcongr aesop
fin_cases interval_cases tauto linear_combination abel group ring
ext`), core tactics, dotted/capitalised names, notation, numerals.
False positives removed by hand (`group`/`delta`/`ring` as variable
or prose, `+` in `decide +kernel`, `>` in `->`).

## Queued set — verdict per file

### 1. Coleman interface `drafts/ColemanTrueAnnihilator.lean` (428 lines, 0 imports) — NOT core-clean
- **Mathlib tactic: `rcases` ×1, line 313** (`gate_dominance`).
  Only Mathlib tactic in the file; no `rintro/obtain/norm_num/ring/…`.
- Core tactics only otherwise: `omega` ×7 (:96,105,212,237,256,258,260),
  `unfold` ×3 (:95,236,255), `have` ×3, `exact` ×2 (code), `rfl` ×1 (:244).
- Lemma names: `Nat.le_or_lt` (:313), `Nat.mul_le_mul_left` (:258),
  `Nat.mul_comm` (:259) — all Lean-core `Nat.*`, no Mathlib lemma.
  `deriving DecidableEq` (:265ff) core. All other capitalised names
  are local decls/abstract `Prop` params.
- **Instance/notation risk the rcases-only prep understates:** file
  uses `3 ≤ t` (:63,128,252,277), `<`, `*`, `-`, `+` and numerals on
  17 code lines with 0 imports. C1 (below) failed EXIT:1 at exactly
  `LE ℕ`/`OfNat ℕ 3`/`HSub` instance synthesis in this shape, so
  Coleman may fail at :63, before `rcases` at :313 — fixing `rcases`
  alone (core `cases`) does **not** make it Prelude-clean. Options
  unchanged in kind: (a) add one minimal Mathlib import (sibling C2
  uses `Mathlib.Tactic.Ring`, which also supplies `rcases`? — C2 uses
  both, EXIT:0 banked; verify transitively, do not assume), or
  (b) rewrite to Prelude discipline like the enlarged bridge
  (no `≤`/numeral patterns — large rewrite, not recommended).
  Prediction, not run-verified: as-is dispatch EXIT:1.

### 2. Theory B1 `drafts/theory_b1_selmer.lean` (93 lines) — NOT zero-import
- 3 imports: `Mathlib.Algebra.Module.LinearMap.Defs`,
  `Mathlib.Data.ZMod.Basic`,
  `Mathlib.LinearAlgebra.FiniteDimensional.Defs`.
- Non-core names, all supplied by those imports: `AddCommGroup`,
  `Module`, `ZMod`, `→ₗ[ZMod 2]` notation, `Module.finrank`.
  `Function.Injective/Surjective`, `Nat`, `Prop`, `≤`, `+` core.
- **Zero tactics of any kind** (statement-only structures/def).
  Nothing to fix; EXIT:0 already recorded (run 50854335906, log
  banking owed per `swarm116_theory_b1c1_logs.md`).

### 3. Theory C1 `drafts/theory_c1_coleman.lean` (153 lines, 0 imports) — tactic-clean, instance-broken
- **No Mathlib tactic, no Mathlib lemma.** Only tactics: `rw` ×1
  (:139), `exact` ×1 code (:140), both core. No dotted names at all;
  capitalised names are local/abstract (`List`, `Prop` core).
- Non-core supply is notation/instances only: `ℕ` ×7, `ℤ` ×8,
  `3 ≤ t` (:67,102), `2 * (t - 1)` (:69,103), `value s = 0`
  (:90,107). Empirically EXIT:1 (run 50854345325): `LE ℕ`,
  `OfNat ℕ 3`, `HSub ℕ`, `OfNat ℤ 0` synthesis failures, rest cascade.
- Fix already specced, still unapplied: exactly one line
  `import Mathlib.Tactic.Ring` (sibling C2-proven, EXIT:0), never
  wholesale Mathlib. After that import the file is no longer
  zero-import and this grep is moot for it.

### 4. Enlarged bridge — core-clean, the Prelude-discipline exemplar
Canonical queued target `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
(5968 lines, 0 imports; Q1 in `swarm116_dispatch_queue.md`), plus
retired `swarm107_…_enlarged.lean` (1748) and
`cond2_enlarged_axioms_scratch.lean` (1756, +8 `#print axioms`):
- **No Mathlib tactic, no Mathlib lemma.** Sole tactic:
  `decide +kernel` ×81 (t18) / ×77 (swarm107/scratch), core.
- Names all core/local: `List Bool/String/Nat`, `List.zipWith`,
  `List.replicate`, `Bool.xor`, `Nat.zero/Nat.succ` constructor
  patterns (deliberately no numeral patterns — the 2026-12-19
  EXIT:1 mode), `List.Nodup` (`.Nodup`), `.length/.map/.zip/.foldl/
  .flatMap`. Notation `∀ ∈ ∧ ∨ →` core. Numerals only as raw `Nat`
  literals in data/`List.replicate` positions (predecessor EXIT:0
  in this exact shape). No `sorry/admit/axiom/native_decide` in code.
- Verdict: dispatch as zero-import is sound on provenance grounds;
  remaining risks are size/RSS and binding, not imports.

## Appendix — all 15 zero-import `drafts/*.lean`, Mathlib-tactic hits
Comment/string-stripped; `group`/`ring` prose/variable hits excluded.

| file | lines | Mathlib tactics | note |
|---|---:|---|---|
| ColemanTrueAnnihilator.lean | 428 | `rcases` :313 | + `≤`/numeral instance risk above |
| theory_c1_coleman.lean | 153 | none | instance-broken, EXIT:1 on record |
| swarm111_…_enlarged_t18.lean | 5968 | none | `decide +kernel` ×81, clean |
| swarm107_…_enlarged.lean | 1748 | none | retired, ×77 |
| cond2_enlarged_axioms_scratch.lean | 1756 | none | retired, ×77 + `#print` ×8 |
| h2_stoll_cond2_bridge.lean | 1497 | none | `decide +kernel` ×69, clean shape |
| h2_phi_t10_bridge.lean | 645 | none | core `simp/omega/rw/cases` only |
| phi_axioms_scratch.lean | 652 | none | same + `#print` |
| FormalGroupLog.lean | 395 | none | but `3 ≤ t`-style instance risk as Coleman |
| M2_HeckeTheta.lean | 370 | none | `Nat.*` core lemmas only |
| C19QRSieveBench.lean | 332 | none (`group` = variable) | `Nat.land/lor/shift*` core |
| w1_checka_snippet.lean | 326 | `rcases rintro obtain norm_num push_cast interval_cases ring` | snippet, never dispatch zero-import; also `Finset.*`, `ZMod.*`, `Nat.prime_dvd_prime_iff_eq` |
| PoitouGateAndChecker.lean | 268 | none | `decide` core |
| kronecker_checker.lean | 200 | none (`ring` = prose) | — |
| h2_coleman_t8_finite.lean | 121 | none | `decide` core |

Non-zero-import drafts (8) not audited here except B1 above;
`theory_c2_disk.lean` (1 import, `Mathlib.Tactic.Ring`) is the
sibling that proves that import supplies `rcases/obtain/ring` +
Nat/Int instances.

RESULT swarm116_zero_import_grep queued=4 coleman_mathlib_tactics=rcases:313 coleman_instance_risk=LE_OfNat_HSub_at_63 b1_imports=3 b1_tactics=0 b1_noncore=AddCommGroup,Module,ZMod,finrank,linearMapNotation c1_mathlib_tactics=0 c1_failure=instances_EXIT1_recorded enlarged_mathlib_tactics=0 enlarged_tactic=decide+kernel_x81 zero_import_files=15 zero_import_mathlib_tactic_files=2 closes=0 lean_run=0 EXIT:0

## Friction footer
- Trouble: "zero-import" was read as one property, but it splits
  into tactic provenance (Coleman `rcases`), instance/notation
  supply (C1, and Coleman at :63 before :313), and true Prelude
  discipline (enlarged bridge). A prep sheet fixing only the tactic
  would still buy an EXIT:1. Rule: zero-import check-prep greps all
  three — Mathlib tactics, `≤`/`<`/`*`/`-`/numeral/`ℕ`/`ℤ`
  instance constructs, dotted lemma names — and names which class
  each hit is; measure = prep sheet has the three lists or states
  each grep-clean.
- Trouble: naive grep false-positives (`group` variable in
  C19QRSieveBench, `delta` field in B1/Coleman, `ring` prose in
  kronecker_checker, `+` in `decide +kernel`) would have flagged
  6+ clean files. Rule: strip comments/strings and hand-check hits
  before quoting a non-core list; measure = every quoted hit has a
  line number verified in code, not comment.
- Guessed: Coleman fails at :63 instance synthesis before :313
  (inferred from C1's recorded EXIT:1 in the same shape, not
  run-verified — no Lean run this slot); `Mathlib.Tactic.Ring`
  transitively supplying `rcases` (C2 uses both under that sole
  import and banked EXIT:0, so likely, but main verifies at fix
  time). Measured: imports, tactic/name/notation greps above.
