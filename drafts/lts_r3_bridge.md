# LTS H2 bridge 1/10 — R3 glue finish plan/code

Date: 2026-12-19. Scope: this file only. No Lean check run, no git.
Target file (not edited here):
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`
(312 lines, 12,256 bytes at audit time).
Parent agent applies + runs the one serialized check; nothing is
submitted without Jason approval, and Jason's standing instruction
is leave everything uncommitted until both walls finish. R3 is the
last reduction slot for step R1.H2 (R1, R2 exist; leaf cap 4, this
split already uses 4), so the leaf choice below is the decision
that must not be spent casually.

## 0. Verified state (grep/log evidence, not re-checked here)

- Glue already CHECKED EXIT:0 in 7s at Lean v4.34.1 with the parent
  module stubbed (repunit + R1.H2 statement copied from
  `lab/tree/R1.lean`); axioms exactly
  `[propext, Classical.choice, Quot.sound]`
  (`drafts/check_20261219_r3_glue.log`, `_r3_axioms.log`).
  One rewrite fix (t+t vs 2*t) was needed during that check.
- NOT checked at the submission pin v4.33.1, NOT submitted.
- Lint shape at audit: 4 leaf defs H1–H4, one `theorem main`,
  namespace matches id, zero hits for forbidden tokens / line-initial
  `#` / double-quote characters (grep this session), `decide` count 2
  (both tiny: ZMod 9 and ZMod 2 generalisations). Budget is a
  non-issue for the glue itself: 312 lines, 7s stubbed check.
- Header is stale (STATUS.md: "R3 imports 16->10 target, LTS lint
  clean, header stale"): it says UNCHECKED pending check, omits the
  @JasonSandoz credit, and does not disclose which slices already
  have repo proofs that are not embedded in the file.
- Imports: 16 lines = parent module + 15 Mathlib modules copied
  verbatim from `lab/tree/R1.H2.R1.lean:1-16`. Most are unused by
  the R3 body (see §2).

Exact parent statement the glue lands on (`lab/tree/R1.lean:32-36`):

```lean
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

Leaves as written (multiplied equation
`(y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1` throughout):
H1 spectral tail t ≥ 23, 4 ∣ y, y > 2000, y % 12 ∈ {0,8};
H2 Branch A y % 12 = 0, 6 ≤ t ≤ 22, y > 2000;
H3 Branch B y % 36 = 20, t ∈ {7,13,19}, y > 2000;
H4 y % 4 = 2 ∨ y ≤ 2000 ∨ t ≤ 5 (guard 2 ≤ t essential: t = 1,
x = 2, y = 6 is a genuine solution of the multiplied equation).
Dispatch in `main` is exhaustive and already checked; do not
restructure it for cosmetic reasons.

## 1. Decision: keep the four leaves exactly as stated

Do NOT shrink H2 to t ≤ 19, even though t = 20/21 Branch A are now
closed in-repo modulo assembly wiring (height constA = 202/100
EXIT:0 + finite certificate EXIT:0; `drafts/assembly_wiring_ready.md`).
Reasons:

1. The t = 20/21 proof cannot be embedded in the R3 file: the
   finite certificate alone is `h2_t20_t21_finite.lean`
   (39,149 bytes, 300 `decide` uses) and the height bound rides on
   the spectral adapter (`h2_spectral_bridge_full.lean`,
   128,910 bytes, OAI imports forbidden in LTS files). Shrinking
   H2 therefore forces the t ∈ {20,21} slice somewhere else.
2. The only somewhere else within the 4-leaf cap is H4, e.g.
   adding `∨ (y % 12 = 0 ∧ (t = 20 ∨ t = 21))` to H4 and a
   dispatch case before the H2 call. That moves a proved slice
   into the already hardest leaf (y ≤ 2000 frontier/pronic) and
   re-labels a proved slice as a hypothesis — the exact move the
   assembly rules forbid internally (`curve_A ≤ 19`, NOT ≤ 21,
   because proved slices must not be re-labelled; the converse
   also holds: do not manufacture a hypothesis out of a proof).
   Total leaf work is unchanged; honesty and genuine-piece risk
   both get worse.
3. Keeping t ≤ 22 in H2 is honest provided the header discloses
   (§3) that t = 20/21 and t = 22 have repo proofs not embedded
   here, so a leaf solver knows the remaining mathematical content
   is t ∈ {6..19} plus re-derivation or import of the two closed
   slices in LTS form. Same disclosure pattern for H1 (spectral
   tail unconditional in repo, hg_full 798-module closure not
   built/checked on this machine, not embeddable) and for the
   y % 4 = 2 part of H4 (repo proof
   `h2_y_mod4_eq2_impossible`, Eisenstein file ~1,938 lines, not
   embedded).

Rejected variant, recorded so it is not re-proposed: H2 with
`t ≤ 19`, H4 with the extra disjunct above, dispatch
`by_cases ht2021 : t = 20 ∨ t = 21` routed to H4 before the
y % 12 split. Glue cost is ~6 lines; the cost is the re-labelling,
not the code.

Timing decision for the parent/Jason, not made here: spending R3
now publishes the split while H2 is still open (leaves are genuine
open steps); waiting until both walls finish may make R3 moot if
H2 closes in-repo first, but then no LTS reduction of this shape
is needed at all. Either way the finish work below (imports,
header, pin check) is identical and should be done before the
slot is spent, not after.

## 2. Import minimisation: 16 -> 9 candidate (deletion test owed)

Tactics actually used in the body (grep counts): omega 27, ring 10,
norm_num 5, simp 5, push_cast 3, decide 2, generalize 2,
interval_cases 1. Named lemmas: Finset.sum_range_succ,
Finset.sum_range_add, Finset.mul_sum, Finset.sum_congr,
ZMod.natCast_eq_zero_iff, ZMod.val_natCast,
ZMod.pow_card_sub_one_eq_one, Nat.prime_dvd_prime_iff_eq,
Nat.recOnMul, plus Nat.add_mod / pow_mod / mul_mod / mod_lt /
dvd_of_mod_eq_zero / one_le_pow (core or near-core).

Candidate replacement for lines 1-16 (parent + 8 Mathlib):

```lean
import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
```

Dropped, with reason each is expected unused:
`Mathlib.Tactic.NormNum.Prime` (no primality norm_num extension
call; the two `by norm_num` prime facts are `Nat.prime_dvd_prime_iff_eq`
arguments — this is the riskiest drop, see fallback),
`Mathlib.Tactic.Linarith` (no linarith; omega covers arithmetic),
`Mathlib.Tactic.Positivity` (no positivity),
`Mathlib.Tactic.LinearCombination` (no linear_combination),
`Mathlib.Data.Nat.GCD.Basic`, `Mathlib.Data.Int.GCD` (no gcd lemma
named), `Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol` (no
Jacobi symbol in R3; that was R1 material),
`Mathlib.Data.Nat.ModEq` (all congruences are `%` equalities fed
to omega).

Kept, load-bearing: NormNum (norm_num), Ring (ring),
IntervalCases (interval_cases on p % 3),
BigOperators.Group.Finset.Basic (sum_range_succ/add, sum_congr),
BigOperators.Ring.Finset (Finset.mul_sum), Data.Nat.Prime.Basic
(Nat.Prime, prime_dvd_prime_iff_eq, recOnMul — verify recOnMul's
home at check time), Data.ZMod.Basic (all ZMod lemmas, decide on
ZMod 9 / ZMod 2). push_cast and simp are expected transitively
via NormNum/Ring; if push_cast is missing, add
`Mathlib.Tactic.PushCast` as the single fallback line rather than
restoring the whole R1 block.

Protocol (main agent, serialized, one check): apply candidate
imports + §3 header in one edit, rebuild the parent stub exactly
as in the 2026-12-19 glue check (repunit + R1.H2 from
lab/tree/R1.lean), run the single-file check, record EXIT/time/log
in STATUS.md same turn. If it fails, restore dropped imports one
at a time in this order — NormNum.Prime, PushCast (new),
Nat.ModEq, Linarith — rechecking after each single restoration;
never restore wholesale. Success criterion: EXIT:0 with ≤ 10
import lines total (STATUS target), axioms unchanged (scratch
`#print axioms` file, never in the submission file).

## 3. Header replacement (exact text, lint-safe)

Replace lines 18-53 (the stale UNCHECKED block through the
adapted-lemmas note) with:

```lean
-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H2.
-- Credit: @JasonSandoz. Theorem guidance: Gemini (Google) Neon
-- High. Spectral-tail material additionally credits OpenAI
-- (openai/math d8a83e95f278) and Tariolle (arXiv:2612.26449).
--
-- Desk letters: x^2 + x + 1 = repunit y (2 * t), y the small base.
-- Every leaf concludes the multiplied equation is false:
--   (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1
-- The dispatch in main is exhaustive; no case is left to a leaf
-- outside its stated slice.
--
-- Leaves, in dispatch order inside main:
--   H4 first: t ≤ 5, or y ≤ 2000, or y % 4 = 2. The guard 2 ≤ t
--     is essential: at t = 1 the multiplied equation has the
--     solution x = 2, y = 6.
--   Otherwise t ≥ 6 and y > 2000. Parity forces y even, so
--     4 ∣ y; also y % 3 ≠ 1, so y % 12 ∈ {0, 8}.
--   H1: spectral tail, t ≥ 23 on that slice.
--   H2: Branch A, y % 12 = 0, 6 ≤ t ≤ 22, y > 2000.
--   H3: Branch B, normalised to y % 36 = 20, t ∈ {7, 13, 19}.
--
-- Honesty notes. This file proves only the dispatch. Repo proofs
-- exist for parts of the leaves but are not embedded here and do
-- not close any leaf as stated: the spectral tail behind H1
-- (unconditional t ≤ 22 in the source repo, large closure), the
-- t = 20, 21, 22 slices of H2, and the y % 4 = 2 slice of H4.
-- The remaining mathematical content is Branch A t ∈ {6..19},
-- Branch B t ∈ {7, 13, 19}, and the small-base part of H4.
--
-- Adapted lemmas are copied from the R1.H2.R1 reduction file
-- (repunit algebra, parity, prime divisors of x ^ 2 + x + 1) and
-- its dispatch pattern.
```

Lint notes on this text: no double-quote characters, no forbidden
token words, no line-initial `#`. It deliberately does not name
the forbidden tokens. Keep it that way in any edit.

## 4. Finish checklist (in order, parent agent)

1. Jason decision recorded: spend R3 now vs after both walls;
   confirm R-number/lease scope against current LTS mechanics
   (per-step reading of max-3; `drafts/lts_lint_audit.md` flags
   this as unverified). No submission without that approval.
2. Apply §2 imports + §3 header as one edit to the R3 file.
   Nothing else in the file changes; leaves and main byte-identical
   below the header.
3. Serialized stubbed-parent check at repo pin v4.34.1 (protocol
   §2), then the same file at submission pin v4.33.1 — rename
   breakages at the old pin are fixed in the submission copy only
   (coeff_monomial precedent). Record both EXIT/time/log paths in
   STATUS.md; update plan.md/README.md/OBLIGATIONS.md rows for R3
   in the same turn (header no longer stale, imports ≤ 10).
4. Axiom scratch check (separate file, prints axioms of main,
   result subset of propext/Classical.choice/Quot.sound); scratch
   file never submitted, no `#` in the submission file.
5. Text lint on exact submission bytes: forbidden-token grep,
   line-initial `#` grep, double-quote count = 0, import allowlist
   (parent + specific Mathlib only, no wholesale Mathlib, no
   repo-local/OAI imports), 4 leaf defs, one theorem main,
   namespace matches id. Outline in `drafts/lts_lint_audit.md`.
6. Duplication diff: leaf statements vs R1 leaves (y % 6 = 0,
   y % 18 = 2) and R2 leaves (n = 4 proved, n ≥ 6) in lab/tree —
   R3 leaves are strictly finer slices; state that in the PR text
   so the slot spend is justified.
7. Only then submit, with credits as in §3 header. If H2 closes
   in-repo before step 1 is approved, stop: R3 is moot and the
   slot stays unspent.

## Friction footer

- Trouble: header said UNCHECKED after the glue had already passed
  EXIT:0 with standard axioms, and STATUS carried the stale-header
  note without the replacement text, so the finish work had to be
  re-derived from logs + lint audit in this sheet.
- Trouble: import block copied verbatim from R1 (16 lines) with a
  16->10 target recorded but no per-import usage analysis; the
  body uses 8 tactics and ~10 named lemmas, so the target was
  guessable only after grepping tactic/lemma usage.
- Trouble: t = 20/21 closure created pressure to shrink the H2
  leaf; without §1 written down, the next agent could spend the
  last slot on a re-labelled hypothesis.
- Rule: a checked reduction file gets its submission header and
  minimal-import candidate in the same turn as the check, with the
  deletion-test fallback order pre-registered; leaf statements of
  a last-slot reduction change only by explicit decision recorded
  with the rejected variant, never as a side effect of repo-side
  progress on a sub-slice.
