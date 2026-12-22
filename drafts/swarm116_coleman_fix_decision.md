# swarm116 — Coleman interface fix decision: core `lt_or_ge`, not minimal import

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run by author. Target:
`drafts/ColemanTrueAnnihilator.lean`, 428 lines, 18273 bytes,
sha256 `bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`
(recomputed this slot), 0 `import` lines. H2 OPEN, `true_ann=0`,
promotions=0, closes=0; either fix validates an interface proof only
and discharges no curve/disk/row/delta.

Prior sheets read: `drafts/swarm116_rcases_fix_spec.md` (core
replacement), `drafts/swarm116_zero_import_grep.md` §1 (instance-risk
warning), `drafts/swarm116_nat_le_or_lt_adjudicate.md` (`Nat.le_or_lt`
not core). This note decides between them and corrects the
instance-risk prediction for this file.

## Decision

**Apply the core `Nat.lt_or_ge` replacement (§1A). Do not add an
import.** The `:63` instance risk that motivated the minimal-import
option does not apply to this file (§2): Coleman is spelled with
core `Nat` throughout, never `ℕ`/`ℤ`/`ℚ` (grep this slot: 0 hits),
and every instance its notation needs is in Lean core `Init/Prelude`
at the v4.34.1 pin. The import option (§1B) is strictly worse here:
it keeps two unverified-supply names, shifts every line number, and
buys a Mathlib-cache dependency for one 3-line proof.

## 1. Exact diffs, either way

### 1A. CHOSEN — core `lt_or_ge`, lines 313–315 only, imports stay 0

```diff
--- a/drafts/ColemanTrueAnnihilator.lean
+++ b/drafts/ColemanTrueAnnihilator.lean
@@ -311,8 +311,8 @@ theorem gate_dominance
     (m : Nat) (hm : e < m) :
     V < coeffVal m := by
-  rcases Nat.le_or_lt m (tailHorizon p V) with h | h
-  · exact c2.checked m hm h
-  · exact c2.tail_beats m h
+  cases Nat.lt_or_ge (tailHorizon p V) m with
+  | inl h => exact c2.tail_beats m h
+  | inr h => exact c2.checked m hm h
 
 /-- C2 gate conclusion, licensed only through dominance. -/
 theorem at_most_e_zeros
```

- 428 → 428 lines (all downstream line citations stay valid);
  18273 → **18282 bytes** (+9, recomputed this slot). New sha256 must
  be recomputed by main after applying and quoted everywhere
  `bea56a38…` appears before dispatch; checks of the old sha are void
  for the new bytes.
- Every name verified core at the pin: `Nat.lt_or_ge`
  (`Init/Prelude.lean:2004`, protected, hence fully qualified),
  `cases … with | inl/inr` on `Or` (core precedent
  `Init/Data/Nat/Basic.lean:1107`). Rest of file already core:
  tactics `unfold/omega/have/exact/rfl` only (grep this slot, sole
  non-core hit was :313); lemmas `Nat.mul_le_mul_left` (:258,
  `Init/Data/Nat/Basic.lean:751`), `Nat.mul_comm` (:259, ibid. :215);
  `deriving DecidableEq` core. No other dotted names in the file
  (grep: only those three `Nat.*`).
- Argument order is load-bearing, do not tidy:
  `Nat.lt_or_ge (tailHorizon p V) m : tailHorizon p V < m ∨
  tailHorizon p V ≥ m`. `inl h` is exactly `c2.tail_beats m`'s
  argument (`NewtonGate.tail_beats`, :288); `inr h : GE.ge H m` is
  definitionally `m ≤ H` (`GE.ge` reducible, `Init/Prelude.lean:1295`),
  exactly `c2.checked m hm`'s third argument (:291–292). Boundary
  `m = H` routes to `checked`, same partition as the original
  presumed-Mathlib split; unswapped `Nat.lt_or_ge m H` would strand
  `m = H` with only `H ≤ m` for `tail_beats` — a type error, not a
  silent swap (full argument: rcases fix spec §§1–2).
- Term-mode fallback if `cases` syntax surprises (not expected),
  also 3 lines, pick one, do not stack:
  `exact (Nat.lt_or_ge (tailHorizon p V) m).elim (fun h => c2.tail_beats m h) (fun h => c2.checked m hm h)`
  (line-wrapped as in rcases fix spec §1).

### 1B. REJECTED — minimal import, 1 line, proof untouched

```diff
--- a/drafts/ColemanTrueAnnihilator.lean
+++ b/drafts/ColemanTrueAnnihilator.lean
@@ -39,4 +39,5 @@
   Credit: Gemini (Google) Neon High theorem guidance.
 -/
+import Mathlib.Tactic.Ring
 
 namespace ColemanTrueAnnihilator
```

- 428 → 429 lines (every citation `:63/:258/:288/:305–315` in prep
  sheets shifts +1); 18273 → 18300 bytes (+27). Line 313 unchanged.
- `Mathlib.Tactic.Ring` is the only candidate with in-repo evidence:
  sibling `drafts/theory_c2_disk.lean:52` has it as sole import and
  uses `rcases`/`obtain`/`ring` + `ℕ`/`ℤ` with EXIT:0 banked. The
  narrower `Mathlib.Tactic.RCases` (prep §2(b), +29 bytes → 18302)
  has **no** in-repo precedent and, worse, may supply the tactic
  without supplying the lemma `Nat.le_or_lt` — that lemma is not
  core (adjudication sheet: 0 hits in toolchain `src/`, 11
  `le_or_lt` decls, none `Nat`) and its Mathlib/Batteries supply and
  signature are **unverified locally** (no `.lake/packages` in this
  clone). Even under `Ring`, supply of `Nat.le_or_lt` specifically
  is inferred from C2's transitive closure, not observed: C2 never
  uses that lemma. So 1B's correctness rests on an unobserved
  transitive-supply claim that 1A does not need.
- Costs 1A avoids: Mathlib cache on the slot (C2-like ~1.7 GB RSS
  precedent vs core-only), LTS import-minimality debt (a `Ring`
  import in a file with no ring proof is exactly the kind of
  unneeded import Jason's rule targets), and permanent loss of the
  file's zero-import property, which is what makes its eventual
  EXIT:0 cheap and unambiguous to bank.
- 1B becomes correct only if 1A's slot check fails at a name this
  audit verified core — i.e. evidence the pin differs from the
  toolchain sources read here. Then STOP, report the exact error,
  and re-decide; do not silently stack import + core fix.

## 2. Instance risk at :63 — predicted by zero-import grep, refuted for this file

Zero-import grep §1 warned Coleman "may fail at :63, before `rcases`
at :313", by analogy with `drafts/theory_c1_coleman.lean` EXIT:1
(run 50854345325: `LE ℕ`/`OfNat ℕ 3`/`HSub ℕ`/`OfNat ℤ 0` synthesis
failures). The analogy breaks on spelling:

- C1 uses Mathlib notation `ℕ` ×7, `ℤ` ×8 (`theory_c1_coleman.lean`
  :38–40, :54–57, …). Zero-import, `ℕ`/`ℤ` are unknown identifiers,
  so `3 ≤ t` at its :67 elaborates against a metavariable type and
  `LE ?m`/`OfNat ?m 3` synthesis fails — cascade from the unknown
  type notation, not absence of Nat instances. C1 genuinely needs
  its specced 1-line import; that verdict stands.
- Coleman uses `Nat` explicitly everywhere (`SelmerRankBound`
  binders :61, `ht : 3 ≤ t` :63, `hg : g = t - 1` :64, `hrSel : rSel ≤ g`
  :68) and contains no `ℕ`/`ℤ`/`ℚ` (grep this slot: 0 hits), no
  `Int`, no `Finset`/`ZMod`. With the type known to be `Nat`, every
  instance resolves in core `Init/Prelude.lean` at v4.34.1 (read this
  slot):
  - `OfNat Nat n`: `instOfNatNat`, :1281 (covers `3`, `1`, `0`, …)
  - `LE Nat` (`≤`): `instLENat`, :1909 (`le := Nat.le`, :1903)
  - `LT Nat` (`<`): `instLTNat`, :1920
  - `Add Nat` / `Mul Nat`: `instAddNat` :1777, `instMulNat` :1798
    (with `instHAdd`/`instHMul` :1670s)
  - `Sub Nat` (`t - 1`): `instSubNat`, :2140, via `instHSub` :1674
  - `GE.ge` reducible to `LE.le` flipped: :1295
- Same-shape corroboration: `drafts/FormalGroupLog.lean` (395 lines,
  0 imports) is spelled identically — `(t g p : Nat)`, `ht : 3 ≤ t`
  :51 — and its header (:10) claims "proved here, in core Lean with
  no imports". That is a claim, not a banked EXIT:0 (no log found
  this slot), so it corroborates intent/spelling only; the Prelude
  citations above are the load-bearing evidence.
- Residual risk after 1A is therefore not instances but the usual
  unrun-elaboration risk: `omega`/`unfold` behaviour on the
  arithmetic theorems (:89–260) and `cases` on `Or` — all core
  tactics with core precedent, none run-verified here (no Lean this
  slot per brief). Prediction: 1A dispatch EXIT:0; if EXIT:1, the
  error line distinguishes the causes — :63 would refute §2 and
  revive 1B, :313–315 would refute the rcases spec, anything else
  is a new defect neither sheet predicted. Report the line verbatim
  either way; do not pre-emptively add the import "for safety",
  which would destroy the diagnostic.

## 3. Acceptance (main runs; none run here)

1. Apply §1A only. `git diff` = lines 313–315 exactly, 428 lines,
   18282 bytes; recompute sha256, update every `bea56a38…` quote.
   Greps: `rcases|rintro|obtain|norm_num|ℕ|ℤ` clean, `^import`
   empty, `sorry|admit|axiom|native_decide` clean.
2. Commit + push on R1.H2 ref, then heavy-slot dispatch
   (`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `kind=lean`,
   `target=drafts/ColemanTrueAnnihilator.lean`, `oai=false`; caps
   inner 600 / job 30 proposed-not-frozen, main adopts explicitly).
   Accept only `slot.log` EXIT:0 + head-blob sha256 = post-patch sha
   + main RESULT line. EXIT:1 → §2 diagnostic above, STOP.
3. Scratch `#print axioms` on the 11 theorems; expect
   none/propext-only, `gate_dominance` no axioms. Any `sorryAx` STOP.
4. On PASS: interface checked-at-new-sha only; `true_ann`,
   `delta_paid`, promotions move by 0. Annotate, do not edit checked
   bytes (header edit re-owes the check).

RESULT swarm116_coleman_fix_decision target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf decision=core_Nat.lt_or_ge_swapped_313_315 imports_after=0 lines_after=428 bytes_after=18282 instance_risk_63=refuted_Nat_spelling_core_instances_Prelude_1281_1909_1920_2140 c1_analogy_broken=unicode_Nat_Int_notation_unknown minimal_import=rejected_Ring_429lines_18300bytes_Nat.le_or_lt_supply_unverified boundary_m_eq_H_routes_checked=1 true_ann=0 promotions=0 closes=0 H2_open lean_run=0 EXIT:0

## Friction footer

- Trouble: the instance-risk warning generalised from C1's EXIT:1 by
  surface shape (`3 ≤ t`, 0 imports) without checking type spelling —
  C1's failure is unknown `ℕ`/`ℤ` notation cascading into instance
  synthesis, Coleman's `Nat` spelling resolves every instance in
  Prelude. Acting on the warning would have added a needless Mathlib
  import and masked which defect actually existed. Rule: an
  instance-risk claim names the exact type at the site and cites the
  instance declaration (or its absence) at the pin; analogy to
  another file's EXIT:1 requires same spelling, not same shape.
  Measure = risk sheet carries one Prelude/core citation per
  instance claimed missing.
- Trouble: "minimal import" was underspecified in a way that hides
  risk — `Mathlib.Tactic.RCases` and `Mathlib.Tactic.Ring` differ in
  whether they plausibly supply the non-core lemma `Nat.le_or_lt`,
  and neither supply is locally verifiable without `.lake/packages`.
  Rule: an import-fix spec states, per non-core name, whether the
  chosen import is observed (in-repo precedent using that name under
  that sole import) or merely inferred to supply it; inferred supply
  of a lemma is flagged as a dispatch risk, not a fix. Measure =
  spec has a name-by-name supply table.
- Guessed: that `Mathlib.Tactic.Ring` transitively supplies
  `Nat.le_or_lt` (inferred, unobserved — C2 uses `rcases` under it,
  never the lemma); that `omega` closes :96/:105/:212/:237/:256–260
  as written (core tactic, unrun). Measured/read this slot: target
  sha/lines/bytes, :42–79 and :305–316, tactic/dotted-name/unicode
  greps over the whole file, C1 :38–107 spelling, C2 :52 import +
  `rcases` uses, FormalGroupLog :10/:49–53, Prelude
  :1281/:1674/:1777/:1798/:1903–1920/:2004/:2140, diff byte deltas
  (+9 core, +27 Ring, +29 RCases). Not verified: compilation, axiom
  list, Mathlib-side supply/signatures, pushed state.
