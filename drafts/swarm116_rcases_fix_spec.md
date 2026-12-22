# swarm116 — rcases:313 core replacement spec (UNCHECKED, not applied)

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run by author. Target:
`drafts/ColemanTrueAnnihilator.lean`, 428 lines, 18273 bytes,
sha256 `bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`
(recomputed this slot, matches
`drafts/swarm116_coleman_interface_check_prep.md`). H2 OPEN,
`true_ann=0`, promotions=0; this fix, if checked, validates an
interface proof only and discharges no curve/disk/row/delta.

## 0. Correction to prep §2(a): `Nat.le_or_lt` is also not core

Prep §2(a) proposed `cases Nat.le_or_lt m (tailHorizon p V) …`.
That still fails zero-import: grep of the pinned Lean v4.34.1 core
sources (`~/.elan/toolchains/leanprover--lean4---v4.34.1/src/lean/Init/`)
finds **no `Nat.le_or_lt`** (only protected `le_or_lt` for
UInt8/16/32/64, USize, Int8/16/32/64, Fin). So line 313 carries two
invisible Mathlib dependencies, not one: the `rcases` tactic and
(if Mathlib/Batteries supplies it — unverified locally, no `.lake`
packages in this clone) the lemma `Nat.le_or_lt` itself. Do not
dispatch prep §2(a) as written.

Core replacement lemma, verified in core source:
`Nat.lt_or_ge (n m : Nat) : Or (LT.lt n m) (GE.ge n m)`
(`Init/Prelude.lean:2004`, protected theorem — fully qualified name
required, which the replacement uses).

## 1. Exact replacement (lines 313–315 only)

Replace exactly:

```lean
  rcases Nat.le_or_lt m (tailHorizon p V) with h | h
  · exact c2.checked m hm h
  · exact c2.tail_beats m h
```

with exactly:

```lean
  cases Nat.lt_or_ge (tailHorizon p V) m with
  | inl h => exact c2.tail_beats m h
  | inr h => exact c2.checked m hm h
```

Nothing else changes: statement of `gate_dominance` (:305–312),
all structures/fields, and every other line byte-identical.
Line count stays 428 (3 lines → 3 lines, so all downstream line
numbers in prep sheets stay valid); byte count 18273 → **18282**
(+9, computed from the two blocks). New sha256 must be recomputed
by main after applying and quoted everywhere `bea56a38…` appears
(interface prep, fused prep §0/§2) before dispatch; any check of
the old sha is void for the new bytes.

Why this shape, argument by argument:

- Argument order is swapped vs the original on purpose:
  `Nat.lt_or_ge (tailHorizon p V) m : tailHorizon p V < m ∨
  tailHorizon p V ≥ m`. (Unswapped `Nat.lt_or_ge m (tailHorizon p V)`
  gives `m < H ∨ m ≥ H`; the second branch `H ≤ m` does **not**
  imply the `H < m` that `tail_beats` needs — it fails exactly at
  the boundary `m = H`. Do not "tidy" the order back.)
- Branch order therefore flips vs the original: `inl` is now the
  tail case, `inr` the checked case. Keeping the original bullet
  order under the new split would be a type error in both branches
  (good — it cannot silently swap semantics).
- `inl h : tailHorizon p V < m` is exactly the argument type of
  `c2.tail_beats m` (`NewtonGate.tail_beats : ∀ m, tailHorizon p V
  < m → V < coeffVal m`, :288). `exact c2.tail_beats m h : V <
  coeffVal m` = goal.
- `inr h : GE.ge (tailHorizon p V) m`, which is definitionally
  `m ≤ tailHorizon p V` — exactly the third argument of
  `c2.checked m hm` (`checked : ∀ m, e < m → m ≤ tailHorizon p V →
  V < coeffVal m`, :291–292; `hm : e < m` already in context).
  Core precedent for passing an `inr` hypothesis of
  `Nat.lt_or_ge x y` where `y ≤ x` is expected:
  `Init/Data/Nat/Basic.lean:1107–1109` (`Nat.sub.elim`).
- `cases … with | inl h => … | inr h => …` on an `Or` is Lean core
  syntax/tactic (same core precedent, Basic.lean:1107); no Mathlib
  tactic remains. Post-fix tactic inventory of the whole file:
  `unfold`, `omega`, `rfl`, `have`, `exact`, `cases` — all core;
  `rcases`/`rintro`/`obtain`/`norm_num` grep-clean (only hit was
  :313). Imports stay zero.
- Prep's secondary risk also resolves by reading: core
  `Nat.mul_le_mul_left {n m} (k : Nat) (h : n ≤ m) : k * n ≤ k * m`
  (`Init/Data/Nat/Basic.lean:751`) matches the :258 use
  `Nat.mul_le_mul_left (m - 1) (by omega)` for goal
  `(m - 1) * 1 ≤ (m - 1) * (p - 2)` (omega proves `1 ≤ p - 2` from
  `hp : 3 ≤ p`). No signature drift at the pin.

Fallback if `cases` syntax surprises (not expected): term mode,
same split, also 3 lines:

```lean
  exact (Nat.lt_or_ge (tailHorizon p V) m).elim
    (fun h => c2.tail_beats m h)
    (fun h => c2.checked m hm h)
```

Pick one before dispatch; do not stack both.

## 2. Proof equivalence (paper argument)

- Same theorem: name, binders, and conclusion (:305–312) untouched,
  so every consumer sees the identical type. In-file consumers:
  `at_most_e_zeros` :325 (`gate_dominance c2 m hm`) and, through
  it, `package_at_most_e_zeros` :388. No other file in `drafts/`
  references `gate_dominance` (grep this slot).
- Same case partition of `m` relative to `H := tailHorizon p V`:
  original (under its presumed Mathlib reading
  `Nat.le_or_lt m H : m ≤ H ∨ H < m`) splits `{m ≤ H} ⊎ {H < m}`;
  replacement splits `{H < m} ⊎ {H ≥ m}` = `{H < m} ⊎ {m ≤ H}`.
  Identical partition, branches presented in opposite order.
  Boundary `m = H` routes to `c2.checked` in both versions
  (original `inl` via `≤`; replacement `inr` via `≥`) — the
  finite-check obligation at the horizon is neither dropped nor
  double-counted, and `tail_beats` is never invoked at `m = H`.
- Each branch applies the same structure projection to the same
  arguments (`checked m hm h` / `tail_beats m h`) as the original;
  only the provenance of `h` changes (core `Or` elimination vs
  `rcases` on a Mathlib lemma). The proof is a proof of a `Prop`
  (`V < coeffVal m`): proof irrelevance means no consumer can
  observe the proof term, and there is no computational/`defeq`
  content downstream to preserve. Expected axiom footprint:
  none (Or-elimination + projections only) — to be confirmed by
  the §3 axiom step, not asserted here.
- What equivalence does **not** claim: that the original ever
  compiled (it cannot, zero-import), or that `Nat.le_or_lt` in
  Mathlib has the presumed signature (unverified locally). The
  claim is: replacement proves the same statement by the same
  mathematical split, using only core names verified at the pin.

## 3. Equivalence / acceptance check plan (main runs; none run here)

1. **Patch audit before dispatch.** Apply §1 only. `git diff` must
   show exactly lines 313–315 changed, 428 lines total, 18282
   bytes; recompute sha256 and update every `bea56a38…` quote.
   Grep: `rcases|rintro|obtain|norm_num` clean, `^import` still
   empty, `sorry|admit|axiom|native_decide` still clean.
2. **Signature pin.** Record `#check @ColemanTrueAnnihilator.gate_dominance`
   output from the check run (scratch copy or slot variant — do
   not add `#check` to the committed target) and diff against the
   :305–312 statement text; they must match binder-for-binder.
   This is the machine-checkable form of "same theorem".
3. **Slot check.** Dispatch per interface prep §3 (heavy-slot,
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
   `kind=lean`, `target=drafts/ColemanTrueAnnihilator.lean`,
   `oai=false`; caps inner 600 / job 30 are proposed-not-frozen,
   main adopts explicitly). Precondition: patched bytes committed
   **and pushed** on the R1.H2 ref. Acceptance: `slot.log` shows
   kind/target/head/Lean 4.34.1/`EXIT:0`/elapsed/RSS, plus binding
   `git show <head>:drafts/ColemanTrueAnnihilator.lean | sha256sum`
   = post-patch sha, plus main-supplied RESULT line (Lean targets
   emit none). EXIT:1 at :313–315 = spec wrong, STOP and report
   the exact error; EXIT:124 = cap, record + reprice, no silent
   raise/retry of identical shape.
4. **Axiom step (scratch, separate).** `#print axioms` on all 11
   theorems in a scratch copy; expect none/propext-only, in
   particular `gate_dominance` = no axioms. Any `sorryAx` = STOP.
5. **Optional boundary sanity (scratch only, never in target).**
   `example (m H : Nat) : (m ≤ H ∨ H < m) := by
   cases Nat.lt_or_ge H m with | inl h => exact Or.inr h
   | inr h => exact Or.inl h` — machine-checks the partition claim
   of §2 including the `GE.ge` defeq, in isolation, if main wants
   the split verified independently of the full file. (A two-proof
   equality check `gate_dominance … = gate_dominance' …` would
   only re-test proof irrelevance; not worth a slot.)
6. **Status flip discipline.** On PASS: interface is
   checked-at-new-sha only; annotate STATUS/OBLIGATIONS, leave
   checked bytes untouched (header edit would re-owe the check).
   `true_ann`/`delta_paid`/promotions move by 0.

RESULT swarm116_rcases_fix_spec target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf defect=rcases_plus_Nat.le_or_lt_both_noncore_line313 prep_fix_a_invalid=1 core_lemma=Nat.lt_or_ge_Init_Prelude_2004 replacement=cases_Nat.lt_or_ge_tailHorizon_m_inl_tail_beats_inr_checked lines_after=428 bytes_after=18282 boundary_m_eq_H_routes_checked=1 mul_le_mul_left_258_core_signature_ok=1 equivalence=same_statement_same_partition_proof_irrelevant check_plan=patch_audit+signature_pin+slot_EXIT0_sha_binding+axioms true_ann=0 promotions=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: prep §2(a)'s "core" fix kept a non-core lemma —
  `cases` is core but `Nat.le_or_lt` is not, so the recommended
  pre-fix would have bought the same EXIT:1 it was meant to avoid,
  one name later. Rule: a zero-import fix spec must verify **every
  name** in the replacement against core sources at the pin
  (tactic and lemmas), citing file:line for each; measure = spec
  carries a core citation per new name, or flags it unverified.
- Trouble: the swapped-argument form is a trap for a later
  "tidy-up" — `Nat.lt_or_ge m H` reads more naturally but its
  `inr` branch is too weak at `m = H`, and the failure would only
  surface at check time. Rule: when a core lemma forces swapped
  arguments, the spec states the boundary case explicitly (done
  §1/§2); measure = spec names which branch owns the equality
  case.
- Guessed: Mathlib signature of `Nat.le_or_lt` (presumed
  `m ≤ n ∨ n < m`, no local `.lake` to verify); that `cases`
  elaborates exactly as in core's own use (strong precedent, not
  run-verified — no Lean this slot per brief). Measured/read:
  target bytes/sha/lines 300–325, tactic/import greps, core
  `Init/Prelude.lean:2004` and `Init/Data/Nat/Basic.lean:751,1107`,
  absence of `Nat.le_or_lt` in core `Init/`, consumer grep,
  replacement byte delta (+9 → 18282). Not verified: compilation,
  axiom list, pushed state, Mathlib-side names.
