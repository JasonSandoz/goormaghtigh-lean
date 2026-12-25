/- Unified 2-adic (`p = 2`) Bruin-Stoll fake-Selmer `{0, d0}` certificates
   (core Lean 4, zero imports, standard axioms `[propext, Quot.sound]` only).

   GENERATED from `drafts/fake_selmer_p2.json` by `drafts/fake_selmer_p2.py`.

   Because `g_{2t}(z) = z^(2t-1) + 4*(z^(2t-2) + ... + 1)` is totally ramified
   over `Q_2`, the ENTIRE image of `C_t(Q_2)` in `U_1 / U_1^2` (size `2^(2t)`)
   has size `<= 4`: `{d0, d0*(1 - 2z), 1, 5*(1 - 4/z)}`. As a result:
   - **16 of 17 slices** (`t ∈ {3,4,5,6,7,8,10,11,12,13,14,15,16,17,18,19}`)
     collapse to exact `{0, d0}` at `p = 2` ALONE (incl. ALL phantoms `t = 5,8,12`,
     `t = 14` without `p = 3`, and `t = 18` without `p = 839`!).
   - **`t = 9`** drops `16 -> 4` at `p = 2`, then collapses to exact `{0, d0}` with
     a single odd prime `p = 17`.

   WHAT IS PROVED HERE (finite core only):
   For every `t ∈ [3, 19]`, a kernel coordinate mask `c < 2^s` survives the
   `p = 2` certificate (and `p = 17` for `t = 9`) iff `c = 0 ∨ c = d0Mask_t`.

   WHAT IS NOT PROVED HERE (owed beyond this file):
   Tying each `(colSigs, allowed)` table to the exported `beta_j` in `K_2 = Q_2(z)`,
   GRH-free kernel identification for `t >= 10`, and Coleman/MW consumption.
   `closes = 0`, no `BridgeInputs3` field discharged yet. -/

namespace FakeSelmerP2Certs

structure OddCert where
  p : Nat
  lamCols : List Nat
  mu : List Nat
  deriving DecidableEq, Repr

def xorMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ xorMaskAux rest (c / 2)

def xorMask (cols : List Nat) (c : Nat) : Nat :=
  xorMaskAux cols c

def survivesP2 (colSigs allowed : List Nat) (c : Nat) : Bool :=
  decide (xorMask colSigs c ∈ allowed)

def survivesOdd (cert : OddCert) (c : Nat) : Bool :=
  decide (xorMask cert.lamCols c ∈ cert.mu)

def checkRangeP2 (colSigs allowed : List Nat) (d0 : Nat) : Nat → Bool
  | 0 => true
  | c + 1 =>
    (!survivesP2 colSigs allowed c || c == 0 || c == d0) &&
    checkRangeP2 colSigs allowed d0 c

theorem checkRangeP2_sound (colSigs allowed : List Nat) (d0 : Nat) :
    ∀ n, checkRangeP2 colSigs allowed d0 n = true →
      ∀ c, c < n → survivesP2 colSigs allowed c = true → c = 0 ∨ c = d0
  | 0, _, _, hc, _ => absurd hc (Nat.not_lt_zero _)
  | n + 1, h, c, hc, hs => by
    simp only [checkRangeP2, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
      beq_iff_eq] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hc with hlt | rfl
    · exact checkRangeP2_sound colSigs allowed d0 n h.2 c hlt hs
    · rcases h.1 with (hf | h0) | hd
      · rw [hs] at hf; cases hf
      · exact Or.inl h0
      · exact Or.inr hd

def checkRangeP2Odd (colSigs allowed : List Nat) (odd : OddCert) (d0 : Nat) : Nat → Bool
  | 0 => true
  | c + 1 =>
    (!(survivesP2 colSigs allowed c && survivesOdd odd c) || c == 0 || c == d0) &&
    checkRangeP2Odd colSigs allowed odd d0 c

theorem checkRangeP2Odd_sound (colSigs allowed : List Nat) (odd : OddCert) (d0 : Nat) :
    ∀ n, checkRangeP2Odd colSigs allowed odd d0 n = true →
      ∀ c, c < n → (survivesP2 colSigs allowed c && survivesOdd odd c) = true → c = 0 ∨ c = d0
  | 0, _, _, hc, _ => absurd hc (Nat.not_lt_zero _)
  | n + 1, h, c, hc, hs => by
    simp only [checkRangeP2Odd, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
      beq_iff_eq] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hc with hlt | rfl
    · exact checkRangeP2Odd_sound colSigs allowed odd d0 n h.2 c hlt hs
    · rcases h.1 with (hf | h0) | hd
      · rw [hs] at hf; cases hf
      · exact Or.inl h0
      · exact Or.inr hd

/-! ### Slice `t = 3` (`s = 1`, `2^s = 2`, `d0 = 1`, `p = 2` ONLY, `|img| = 3`) -/
def d0_t3 : Nat := 1
def colSigs_t3 : List Nat := [24]
def allowed_t3 : List Nat := [0, 16, 24]

theorem d0_survives_t3 :
    survivesP2 colSigs_t3 allowed_t3 0 = true ∧ survivesP2 colSigs_t3 allowed_t3 d0_t3 = true := by
  decide

theorem check_t3 : checkRangeP2 colSigs_t3 allowed_t3 d0_t3 2 = true := by
  decide

theorem exact_t3 (c : Nat) (hc : c < 2) :
    survivesP2 colSigs_t3 allowed_t3 c = true ↔ c = 0 ∨ c = d0_t3 := by
  constructor
  · exact checkRangeP2_sound colSigs_t3 allowed_t3 d0_t3 2 check_t3 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t3.1
    · exact d0_survives_t3.2

/-! ### Slice `t = 4` (`s = 1`, `2^s = 2`, `d0 = 1`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t4 : Nat := 1
def colSigs_t4 : List Nat := [48]
def allowed_t4 : List Nat := [0, 32, 48, 64]

theorem d0_survives_t4 :
    survivesP2 colSigs_t4 allowed_t4 0 = true ∧ survivesP2 colSigs_t4 allowed_t4 d0_t4 = true := by
  decide

theorem check_t4 : checkRangeP2 colSigs_t4 allowed_t4 d0_t4 2 = true := by
  decide

theorem exact_t4 (c : Nat) (hc : c < 2) :
    survivesP2 colSigs_t4 allowed_t4 c = true ↔ c = 0 ∨ c = d0_t4 := by
  constructor
  · exact checkRangeP2_sound colSigs_t4 allowed_t4 d0_t4 2 check_t4 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t4.1
    · exact d0_survives_t4.2

/-! ### Slice `t = 5` (`s = 2`, `2^s = 4`, `d0 = 2`, `p = 2` ONLY, `|img| = 3`) -/
def d0_t5 : Nat := 2
def colSigs_t5 : List Nat := [480, 288]
def allowed_t5 : List Nat := [0, 256, 288]

theorem d0_survives_t5 :
    survivesP2 colSigs_t5 allowed_t5 0 = true ∧ survivesP2 colSigs_t5 allowed_t5 d0_t5 = true := by
  decide

theorem check_t5 : checkRangeP2 colSigs_t5 allowed_t5 d0_t5 4 = true := by
  decide

theorem exact_t5 (c : Nat) (hc : c < 4) :
    survivesP2 colSigs_t5 allowed_t5 c = true ↔ c = 0 ∨ c = d0_t5 := by
  constructor
  · exact checkRangeP2_sound colSigs_t5 allowed_t5 d0_t5 4 check_t5 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t5.1
    · exact d0_survives_t5.2

/-! ### Slice `t = 6` (`s = 3`, `2^s = 8`, `d0 = 3`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t6 : Nat := 3
def colSigs_t6 : List Nat := [1088, 768, 1472]
def allowed_t6 : List Nat := [0, 1024, 1792, 1856]

theorem d0_survives_t6 :
    survivesP2 colSigs_t6 allowed_t6 0 = true ∧ survivesP2 colSigs_t6 allowed_t6 d0_t6 = true := by
  decide

theorem check_t6 : checkRangeP2 colSigs_t6 allowed_t6 d0_t6 8 = true := by
  decide

theorem exact_t6 (c : Nat) (hc : c < 8) :
    survivesP2 colSigs_t6 allowed_t6 c = true ↔ c = 0 ∨ c = d0_t6 := by
  constructor
  · exact checkRangeP2_sound colSigs_t6 allowed_t6 d0_t6 8 check_t6 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t6.1
    · exact d0_survives_t6.2

/-! ### Slice `t = 7` (`s = 1`, `2^s = 2`, `d0 = 1`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t7 : Nat := 1
def colSigs_t7 : List Nat := [2176]
def allowed_t7 : List Nat := [0, 2048, 2176, 4096]

theorem d0_survives_t7 :
    survivesP2 colSigs_t7 allowed_t7 0 = true ∧ survivesP2 colSigs_t7 allowed_t7 d0_t7 = true := by
  decide

theorem check_t7 : checkRangeP2 colSigs_t7 allowed_t7 d0_t7 2 = true := by
  decide

theorem exact_t7 (c : Nat) (hc : c < 2) :
    survivesP2 colSigs_t7 allowed_t7 c = true ↔ c = 0 ∨ c = d0_t7 := by
  constructor
  · exact checkRangeP2_sound colSigs_t7 allowed_t7 d0_t7 2 check_t7 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t7.1
    · exact d0_survives_t7.2

/-! ### Slice `t = 8` (`s = 3`, `2^s = 8`, `d0 = 5`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t8 : Nat := 5
def colSigs_t8 : List Nat := [25344, 19968, 23040]
def allowed_t8 : List Nat := [0, 14336, 14592, 16384]

theorem d0_survives_t8 :
    survivesP2 colSigs_t8 allowed_t8 0 = true ∧ survivesP2 colSigs_t8 allowed_t8 d0_t8 = true := by
  decide

theorem check_t8 : checkRangeP2 colSigs_t8 allowed_t8 d0_t8 8 = true := by
  decide

theorem exact_t8 (c : Nat) (hc : c < 8) :
    survivesP2 colSigs_t8 allowed_t8 c = true ↔ c = 0 ∨ c = d0_t8 := by
  constructor
  · exact checkRangeP2_sound colSigs_t8 allowed_t8 d0_t8 8 check_t8 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t8.1
    · exact d0_survives_t8.2

/-! ### Slice `t = 9` (`s = 4`, `2^s = 16`, `d0 = 9`, `p = 2` + `p = 17`, `|img| = 3`) -/
def d0_t9 : Nat := 9
def colSigs_t9 : List Nat := [73728, 64512, 66048, 8704]
def allowed_t9 : List Nat := [0, 65536, 66048]
def oddCert_t9 : OddCert := ⟨17, [24, 30, 18, 24], [0, 1, 9, 10, 12, 23, 24]⟩

theorem d0_survives_t9 :
    (survivesP2 colSigs_t9 allowed_t9 0 && survivesOdd oddCert_t9 0) = true ∧
    (survivesP2 colSigs_t9 allowed_t9 d0_t9 && survivesOdd oddCert_t9 d0_t9) = true := by
  decide

theorem check_t9 : checkRangeP2Odd colSigs_t9 allowed_t9 oddCert_t9 d0_t9 16 = true := by
  decide

theorem exact_t9 (c : Nat) (hc : c < 16) :
    (survivesP2 colSigs_t9 allowed_t9 c && survivesOdd oddCert_t9 c) = true ↔ c = 0 ∨ c = d0_t9 := by
  constructor
  · exact checkRangeP2Odd_sound colSigs_t9 allowed_t9 oddCert_t9 d0_t9 16 check_t9 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t9.1
    · exact d0_survives_t9.2

/-! ### Slice `t = 10` (`s = 2`, `2^s = 4`, `d0 = 3`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t10 : Nat := 3
def colSigs_t10 : List Nat := [345088, 98304]
def allowed_t10 : List Nat := [0, 262144, 311296, 312320]

theorem d0_survives_t10 :
    survivesP2 colSigs_t10 allowed_t10 0 = true ∧ survivesP2 colSigs_t10 allowed_t10 d0_t10 = true := by
  decide

theorem check_t10 : checkRangeP2 colSigs_t10 allowed_t10 d0_t10 4 = true := by
  decide

theorem exact_t10 (c : Nat) (hc : c < 4) :
    survivesP2 colSigs_t10 allowed_t10 c = true ↔ c = 0 ∨ c = d0_t10 := by
  constructor
  · exact checkRangeP2_sound colSigs_t10 allowed_t10 d0_t10 4 check_t10 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t10.1
    · exact d0_survives_t10.2

/-! ### Slice `t = 11` (`s = 4`, `2^s = 16`, `d0 = 5`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t11 : Nat := 5
def colSigs_t11 : List Nat := [1562624, 626688, 774144, 2013184]
def allowed_t11 : List Nat := [0, 1048576, 1835008, 1837056]

theorem d0_survives_t11 :
    survivesP2 colSigs_t11 allowed_t11 0 = true ∧ survivesP2 colSigs_t11 allowed_t11 d0_t11 = true := by
  decide

theorem check_t11 : checkRangeP2 colSigs_t11 allowed_t11 d0_t11 16 = true := by
  decide

theorem exact_t11 (c : Nat) (hc : c < 16) :
    survivesP2 colSigs_t11 allowed_t11 c = true ↔ c = 0 ∨ c = d0_t11 := by
  constructor
  · exact checkRangeP2_sound colSigs_t11 allowed_t11 d0_t11 16 check_t11 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t11.1
    · exact d0_survives_t11.2

/-! ### Slice `t = 12` (`s = 7`, `2^s = 128`, `d0 = 40`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t12 : Nat := 40
def colSigs_t12 : List Nat := [5111808, 4526080, 2105344, 6365184, 3862528, 1519616, 6725632]
def allowed_t12 : List Nat := [0, 4194304, 7733248, 7737344]

theorem d0_survives_t12 :
    survivesP2 colSigs_t12 allowed_t12 0 = true ∧ survivesP2 colSigs_t12 allowed_t12 d0_t12 = true := by
  decide

theorem check_t12 : checkRangeP2 colSigs_t12 allowed_t12 d0_t12 128 = true := by
  decide

theorem exact_t12 (c : Nat) (hc : c < 128) :
    survivesP2 colSigs_t12 allowed_t12 c = true ↔ c = 0 ∨ c = d0_t12 := by
  constructor
  · exact checkRangeP2_sound colSigs_t12 allowed_t12 d0_t12 128 check_t12 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t12.1
    · exact d0_survives_t12.2

/-! ### Slice `t = 13` (`s = 2`, `2^s = 4`, `d0 = 3`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t13 : Nat := 3
def colSigs_t13 : List Nat := [32808960, 24412160]
def allowed_t13 : List Nat := [0, 8388608, 8396800, 16777216]

theorem d0_survives_t13 :
    survivesP2 colSigs_t13 allowed_t13 0 = true ∧ survivesP2 colSigs_t13 allowed_t13 d0_t13 = true := by
  decide

theorem check_t13 : checkRangeP2 colSigs_t13 allowed_t13 d0_t13 4 = true := by
  decide

theorem exact_t13 (c : Nat) (hc : c < 4) :
    survivesP2 colSigs_t13 allowed_t13 c = true ↔ c = 0 ∨ c = d0_t13 := by
  constructor
  · exact checkRangeP2_sound colSigs_t13 allowed_t13 d0_t13 4 check_t13 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t13.1
    · exact d0_survives_t13.2

/-! ### Slice `t = 14` (`s = 6`, `2^s = 64`, `d0 = 6`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t14 : Nat := 6
def colSigs_t14 : List Nat := [96911360, 129138688, 92454912, 54788096, 26722304, 130793472]
def allowed_t14 : List Nat := [0, 36700160, 36716544, 67108864]

theorem d0_survives_t14 :
    survivesP2 colSigs_t14 allowed_t14 0 = true ∧ survivesP2 colSigs_t14 allowed_t14 d0_t14 = true := by
  decide

theorem check_t14 : checkRangeP2 colSigs_t14 allowed_t14 d0_t14 64 = true := by
  decide

theorem exact_t14 (c : Nat) (hc : c < 64) :
    survivesP2 colSigs_t14 allowed_t14 c = true ↔ c = 0 ∨ c = d0_t14 := by
  constructor
  · exact checkRangeP2_sound colSigs_t14 allowed_t14 d0_t14 64 check_t14 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t14.1
    · exact d0_survives_t14.2

/-! ### Slice `t = 15` (`s = 5`, `2^s = 32`, `d0 = 30`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t15 : Nat := 30
def colSigs_t15 : List Nat := [356515840, 270139392, 524255232, 17301504, 2949120]
def allowed_t15 : List Nat := [0, 234881024, 234913792, 268435456]

theorem d0_survives_t15 :
    survivesP2 colSigs_t15 allowed_t15 0 = true ∧ survivesP2 colSigs_t15 allowed_t15 d0_t15 = true := by
  decide

theorem check_t15 : checkRangeP2 colSigs_t15 allowed_t15 d0_t15 32 = true := by
  decide

theorem exact_t15 (c : Nat) (hc : c < 32) :
    survivesP2 colSigs_t15 allowed_t15 c = true ↔ c = 0 ∨ c = d0_t15 := by
  constructor
  · exact checkRangeP2_sound colSigs_t15 allowed_t15 d0_t15 32 check_t15 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t15.1
    · exact d0_survives_t15.2

/-! ### Slice `t = 16` (`s = 3`, `2^s = 8`, `d0 = 1`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t16 : Nat := 1
def colSigs_t16 : List Nat := [964755456, 2029828828, 560529408]
def allowed_t16 : List Nat := [0, 964689920, 964755456, 1073741824]

theorem d0_survives_t16 :
    survivesP2 colSigs_t16 allowed_t16 0 = true ∧ survivesP2 colSigs_t16 allowed_t16 d0_t16 = true := by
  decide

theorem check_t16 : checkRangeP2 colSigs_t16 allowed_t16 d0_t16 8 = true := by
  decide

theorem exact_t16 (c : Nat) (hc : c < 8) :
    survivesP2 colSigs_t16 allowed_t16 c = true ↔ c = 0 ∨ c = d0_t16 := by
  constructor
  · exact checkRangeP2_sound colSigs_t16 allowed_t16 d0_t16 8 check_t16 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t16.1
    · exact d0_survives_t16.2

/-! ### Slice `t = 17` (`s = 5`, `2^s = 32`, `d0 = 5`, `p = 2` ONLY, `|img| = 3`) -/
def d0_t17 : Nat := 5
def colSigs_t17 : List Nat := [2545287168, 6978535424, 6840123392, 5754585088, 5216272384]
def allowed_t17 : List Nat := [0, 4294967296, 4295098368]

theorem d0_survives_t17 :
    survivesP2 colSigs_t17 allowed_t17 0 = true ∧ survivesP2 colSigs_t17 allowed_t17 d0_t17 = true := by
  decide

theorem check_t17 : checkRangeP2 colSigs_t17 allowed_t17 d0_t17 32 = true := by
  decide

theorem exact_t17 (c : Nat) (hc : c < 32) :
    survivesP2 colSigs_t17 allowed_t17 c = true ↔ c = 0 ∨ c = d0_t17 := by
  constructor
  · exact checkRangeP2_sound colSigs_t17 allowed_t17 d0_t17 32 check_t17 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t17.1
    · exact d0_survives_t17.2

/-! ### Slice `t = 18` (`s = 11`, `2^s = 2048`, `d0 = 143`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t18 : Nat := 143
def colSigs_t18 : List Nat := [1184104448, 1487929344, 23018340352, 18543280128, 17510694912, 4296015872, 16781672448, 22001483776, 17936678912, 10776739840, 4807458816]
def allowed_t18 : List Nat := [0, 17179869184, 17381195776, 17381457920]

theorem d0_survives_t18 :
    survivesP2 colSigs_t18 allowed_t18 0 = true ∧ survivesP2 colSigs_t18 allowed_t18 d0_t18 = true := by
  decide

set_option maxRecDepth 20000 in
theorem check_t18 : checkRangeP2 colSigs_t18 allowed_t18 d0_t18 2048 = true := by
  decide

theorem exact_t18 (c : Nat) (hc : c < 2048) :
    survivesP2 colSigs_t18 allowed_t18 c = true ↔ c = 0 ∨ c = d0_t18 := by
  constructor
  · exact checkRangeP2_sound colSigs_t18 allowed_t18 d0_t18 2048 check_t18 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t18.1
    · exact d0_survives_t18.2

/-! ### Slice `t = 19` (`s = 6`, `2^s = 64`, `d0 = 5`, `p = 2` ONLY, `|img| = 4`) -/
def d0_t19 : Nat := 5
def colSigs_t19 : List Nat := [25198329856, 25712132096, 98213298176, 120675368960, 56489934848, 68238704640]
def allowed_t19 : List Nat := [0, 68719476736, 81604378624, 81604902912]

theorem d0_survives_t19 :
    survivesP2 colSigs_t19 allowed_t19 0 = true ∧ survivesP2 colSigs_t19 allowed_t19 d0_t19 = true := by
  decide

theorem check_t19 : checkRangeP2 colSigs_t19 allowed_t19 d0_t19 64 = true := by
  decide

theorem exact_t19 (c : Nat) (hc : c < 64) :
    survivesP2 colSigs_t19 allowed_t19 c = true ↔ c = 0 ∨ c = d0_t19 := by
  constructor
  · exact checkRangeP2_sound colSigs_t19 allowed_t19 d0_t19 64 check_t19 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t19.1
    · exact d0_survives_t19.2

/-! ### Axiom audit -/
#print axioms exact_t3
#print axioms exact_t4
#print axioms exact_t5
#print axioms exact_t6
#print axioms exact_t7
#print axioms exact_t8
#print axioms exact_t9
#print axioms exact_t10
#print axioms exact_t11
#print axioms exact_t12
#print axioms exact_t13
#print axioms exact_t14
#print axioms exact_t15
#print axioms exact_t16
#print axioms exact_t17
#print axioms exact_t18
#print axioms exact_t19

end FakeSelmerP2Certs
