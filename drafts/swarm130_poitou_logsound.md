# swarm130 PoitouLogSound — L3.0–L3.5 emit checklist

Scope ONLY: `drafts/PoitouLogSound.lean` (new) + this file.
Input: swarm128_poitou_r3 §1 (L3 chain). Author did NOT run
Lean/GHA/git (serialized-check rule); everything below is
UNCHECKED until main banks RESULT/EXIT. Labels unchanged:
`delta_paid=0 poitou_owed=1 grh=1` at t10/t11/t12/C13/t14.
L3 alone flips nothing; F-dom/hHughes/F-pole/R1/M1/L5/W owed.

## What was emitted

`drafts/PoitouLogSound.lean`, namespace `PoitouBDDF`, imports
`drafts.PoitouBDDFCert` + Log.Basic/Log.Deriv +
InfiniteSum.NatInt/Order + Tactic.FieldSimp. Zero
sorry/native_decide (grep-verified by author, see below).

| spec | emitted name | route |
|---|---|---|
| L3.0 | `atanhLowerAux_cast_eq_sum` | induction on terms generalizing k; `Finset.sum_range_succ'` reindex |
| L3.1 | `atanhLower_le_log` | `.1` of private `atanh_bounds` |
| L3.2 | `log_le_atanhUpper` | `.2` of private `atanh_bounds` |
| L3.3 | `dyadicDecomp_spec` | private `dyadicDecompAux_spec`, fuel invariant `p ≤ a + fuel`, local `nat_lt_two_pow` |
| L3.4 | `logNatLower_le_log` | `.1` of private `logNat_bounds` |
| L3.5 | `log_le_logNatUpper` | `.2` of private `logNat_bounds` |
| corollary | `witness_log_interval` | `mul_le_mul_of_nonneg_left` on L3.4/L3.5; interval containment ONLY |

Key route choice (swarm128 said search Mathlib first):
`Real.hasSum_log_sub_log_of_abs_lt_one` — series
`log(1+x) - log(1-x) = ∑ 2x^(2j+1)/(2j+1)` for `|x| < 1`
(name/usage seen in public Zulip log-tables thread, Feb 2026;
NOT verified against pinned Mathlib d13f23b7). Then
`Summable.sum_add_tsum_nat_add` splits partial + tail;
lower = tail ≥ 0 (`tsum_nonneg`); upper = termwise geometric
bound ratio `x*x`, first-term constant
`C = 2x(x*x)^terms/(2*terms+1)`, `tsum_geometric_of_lt_one`,
and `C*(1-x*x)⁻¹` is syntactically the `atanhUpper` tail
after cast simp + `← div_div, div_eq_mul_inv`. This replaces
swarm128's integral route; if the series lemma is absent in
the pin, fall back to that integral route (spec §1) — do not
rename-guess a second series lemma.

Deviations from spec text (cosmetic, flagged in file header):
L3.0 for `u : ℚ` not `u : ℝ` cast into ℚ; L3.3 in
`(dyadicDecomp p).1/.2` projection form not let-pair.
Hypotheses exactly as spec: `0 ≤ u`, `u < 1`, any `terms`
(sound at 0); `1 ≤ p` (never quote at p = 0). p = 1 branch
of logNat_bounds is the `p ≤ 1` if-branch, `simp` closing
`0 ≤ log 1 ≤ 0`.

## First-check checklist (main, serialized)

1. Pre-build `drafts/PoitouBDDFCert.olean` on LEAN_PATH
   (workspace root) in the same slot, as PoitouLinkage needs;
   then check PoitouLogSound.lean alone. GHA dispatch
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
   require RESULT+EXIT in slot.log.
2. Acceptance: EXIT:0, `#print axioms` on
   `logNatLower_le_log`, `log_le_logNatUpper`,
   `witness_log_interval` standard only, zero
   sorry/native_decide, then trim imports (Log.Deriv and
   FieldSimp are the likely-deletable ones; NatInt/Order
   carry sum_add_tsum_nat_add / tsum_nonneg / tsum_le_tsum).
3. Only after EXIT:0 quote L3 as proved; update STATUS/plan
   Poitou line from "log soundness owed" to banked, labels
   still `delta_paid=0 poitou_owed=1 grh=1` (no label flip:
   F-dom endpoint-min counterexample, swarm128 §4, stands).

## Unverified names / likely first-check failures, in order

1. `Real.hasSum_log_sub_log_of_abs_lt_one` existence, module
   (Log.Deriv import is a guess), and statement shape.
   Mitigation already in code: `convert hs0 using 1` +
   `ext j; push_cast; ring` absorbs term association;
   `Real.log_div` rw absorbs log-of-ratio vs difference of
   logs. If convert leaves goals in other order (value eq
   before function eq), swap the two bullets. If lemma is
   absent: integral fallback, swarm128 §1.
2. `summable_geometric_of_lt_one` / `tsum_geometric_of_lt_one`
   module (may need an extra import, e.g. normed-field
   infinite-sum file) — names seen in the same Zulip thread.
3. `div_le_div_iff` (vs older `div_le_div_iff_of_pos`):
   one-line rename if it errors.
4. `field_simp; ring` in `hratio`: if field_simp closes the
   goal, delete `ring`; conversely `field_simp` alone in
   `hlogp.h1` (goal `p = pow2 * (p/pow2)`): if a goal
   remains, append `ring`. Ne-hypotheses `hppow2_ne`,
   `hpow2R_ne` are in context for field_simp to find.
5. `unfold atanhLowerAux / dyadicDecompAux / atanhUpper /
   logNatLower` equation-lemma behaviour (cert file already
   uses `unfold atanhLowerAux` in a succ induction, banked;
   dyadic/logNat unfolds are new). If `unfold` fails, try
   `simp only [dyadicDecompAux]` / `show` with the equation
   RHS. `dsimp only` after logNat unfolds must zeta-reduce
   the let-pair/let-u so `simp only [← ha, ← hpow2, ← hu]`
   can fold projections back to `a/pow2/u`.
6. `hsumm.comp_injective (fun a b h => Nat.add_right_cancel h)`
   higher-order unification of the shift function and
   defeq `f ∘ (· + terms)` vs the stated tail lambda.
7. `simpa [atanhLower, ← hx] using h` (L3.0 at k=0) and
   `simpa only [dyadicDecomp] using h` (L3.3): simp normal
   forms of cast/exponent arithmetic must match both sides.
8. `Finset.sum_range_succ'` name/form (sum over range (n+1)
   = sum of f(j+1) + f 0) — standard, but unused in repo.
9. Atom matching for `linarith [hdecomp, htail_nonneg]`
   after `dsimp only at hdecomp`: partial-sum and tail atoms
   must match `hlower_cast` RHS / `htail_*` statements
   syntactically; if linarith fails, `rw` hdecomp-shaped
   equalities instead of feeding it as a hypothesis.

Author-side static checks done (no Lean): grep zero
sorry/native_decide/admit in the new file; definitions
atanhLowerAux/atanhLower/atanhUpper/dyadicDecompAux/
dyadicDecomp/logNatLower/logNatUpper/BDDFWitness read
verbatim from PoitouBDDFCert.lean lines 438–493, 523–531
(namespace PoitouBDDF); tail algebra
`2x^(2(i+terms)+1) = (2x(x*x)^terms)(x*x)^i` via local
`pow_odd_eq`; dyadic fuel invariant checked at start
(a=0, fuel=p: p ≤ 0+p) and step (a+1, fuel-1).

## Next after banked L3

Per swarm128 emit order: §0 pinning restatement
(archIntegralOf/gamma/pi in PoitouLinkage), then §3 pricing
decision (frozen vs repriced c_*_upper) before
PoitouMoments R3.1–R3.5. L3.2 at u=1/3, terms=5 is the cheap
`2 log 2 ≤ 13863/10000`-shape input to R3.1 line 2 once the
moment is identified with 2 log 2 (swarm128 §3).

RESULT swarm130_poitou_logsound emitted=drafts/PoitouLogSound.lean L3.0-L3.5+witness_log_interval route=hasSum_log_sub_log_series_tail checked=0 sorry=0 native_decide=0 delta_paid=0 poitou_owed=1 grh=1 next=main_serialized_check_then_swarm128_pin_then_R3_pricing
EXIT:0

## Friction footer

- Trouble: the whole L3.1/L3.2 proof hinges on one Mathlib
  lemma name that could not be verified against the pin
  without running Lean, and its module is a guessed import;
  a wrong guess costs main a full serialized slot to learn
  one name. Rule: emit briefs that depend on a single
  external lemma should name the fallback route in the same
  file header (done here: integral route, swarm128 §1) so a
  failed first check is a route switch, not a re-spec.
- Smallest fixing rule: first-check failures on this file
  get fixed by renaming/import edits only, in the order
  listed above; any statement change (hypotheses, cast
  forms) goes back through a spec sheet, not silent edit.
- Measure: banked RESULT/EXIT for PoitouLogSound.lean, or a
  named failure from the list above with the fix applied;
  0 further Poitou spec sheets before that or Jason's
  journal decision.
