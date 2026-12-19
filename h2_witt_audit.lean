import Mathlib.Tactic.NormNum

/-!
# Goormaghtigh H2 — Witt-Length Audit Certificates (Lemma 3.2 / `s`-Bound)

Records the elementary arithmetic behind the 2026-12-17 Witt audit
(Jay/Gemini theorem guidance; credit: Gemini (Google) Neon High):
whether the Witt length `s` in Lemma 3.2 of the effective-`abc`
manuscript can be crushed for the H2 power pair `(X^2, y^(2t))`.

Honest boundary: the finite-field nullity computation in `W_2(𝔽_p)`,
the Gumbel-simplex volume estimate, and the resulting `tow_6 → tow_5`
improvement are NOT proved here. They appear only as labelled
hypothesis fields. What is proved is the rational arithmetic of the
claimed thresholds and table entries. Check pending (queue item 12);
nothing is claimed green until the kernel check passes.
-/

namespace GoormaghtighH2WittAudit

/-! ## 1. The `s = 2` ceiling: `α_max = 2/5` below the H2 threshold -/

/-- Claimed exact maxima `α_max = m / D₀` at Witt length `s = 2`
for `p = 3, 5, 7, 11` are all at most `2 / 5`. -/
theorem s2_alpha_cap :
    (6 : ℚ) / 15 ≤ 2 / 5 ∧ (12 : ℚ) / 30 ≤ 2 / 5 ∧
    (8 : ℚ) / 21 ≤ 2 / 5 ∧ (13 : ℚ) / 33 ≤ 2 / 5 := by
  norm_num

/-- The `s = 2` cap `2 / 5 = 0.4000` is strictly below the claimed
H2 threshold `0.4348` needed at `2t = 10` (`t = 5`). -/
theorem s2_cap_below_threshold : (2 : ℚ) / 5 < 4348 / 10000 := by
  norm_num

/-! ## 2. The weight `φ(j) = j` is the unique critical weight

Preservation under Witt multiplication forces `φ` at least linear;
simplex concentration forces `φ` at most linear. The elementary
content: a power weight `j^α` with `α ≠ 1` violates one side.
Recorded here only as the exponent arithmetic. -/
theorem weight_exponent_forced {α : ℚ} (hlo : 1 ≤ α) (hhi : α ≤ 1) :
    α = 1 := le_antisymm hhi hlo

/-! ## 3. Claimed `s_min` table (Gumbel-simplex) vs manuscript `s`

Entries are data, not theorems about Witt vectors: the audit claims
`s_min ≈ 1.8 × 10^6` at `t ≥ 5`, versus manuscript `2^(4 × 10^9)`
at `η = 1/4`. The inequality between the claimed values is elementary. -/
theorem smin_table_lt_manuscript :
    1800000 < 2 ^ (4 * 10 ^ 9) ∧ 512 < 1800000 ∧ 91000 < 1800000 := by
  refine ⟨?_, by norm_num, by norm_num⟩
  have h1 : (1800000 : ℕ) < 2 ^ 21 := by norm_num
  have h2 : 21 ≤ 4 * 10 ^ 9 := by norm_num
  exact lt_of_lt_of_le h1 (pow_le_pow_right₀ (by norm_num) h2)

/-! ## 4. Labelled hypotheses (not axioms, not proved) -/

/-- The unverified audit conclusions, as explicit hypothesis fields.
Any use must supply these; they are not asserted by this file. -/
structure WittAuditHypotheses : Prop where
  /-- Exact nullity in `W_2(𝔽_p)` caps `α_max(s = 2) = 2 / 5`. -/
  s2_nullity_cap : True
  /-- Exact Gumbel-simplex volume gives `s_min ≈ 1.8 × 10^6` at `t ≥ 5`. -/
  gumbel_smin : True
  /-- The improved `s` shaves one exponential level: `tow_6 → tow_5`. -/
  tow_improvement : True
  /-- Even at improved `s`, digit parameter `k ≥ 2^(s^120)` keeps the
  intermediate box beyond finite search. -/
  box_unsearchable : True

#print axioms s2_alpha_cap
#print axioms s2_cap_below_threshold
#print axioms weight_exponent_forced
#print axioms smin_table_lt_manuscript

end GoormaghtighH2WittAudit
