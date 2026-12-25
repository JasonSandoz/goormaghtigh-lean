/- Unified finite Bruin-Stoll fake-Selmer `{0, d0}` certificates (core Lean 4, zero imports).

   GENERATED from `drafts/fake_selmer_ext3000.json` (run `drafts/fake_selmer_ext3000.py`,
   pure-Python Cantor-Zassenhaus matching `drafts/lane132_3_census.py` and reproducing
   `drafts/lane132_4_fake.lean`'s exact C19 cover `[17, 109, 7, 19, 41]`).

   NEW RESULTS:
   - `t = 18` (`s = 11`, 2048 kernel coords, no delta rescue) dropped `4 -> 2`
     at `p = 839` (`[31, 29, 79, 157, 47, 11, 53, 41, 839, 23]`).
   - `t = 14` (`s = 6`, 64 kernel coords) dropped `3 -> 2` via unramified
     good-reduction prime `p = 3` (even with bit 0 unconstrained:
     `mu = [0, 1, 22, 23]`, Weierstrass-safe!), giving a 7-prime cover
     `[3, 5, 281, 11, 47, 17, 71]` (`max_p = 281`).
   Together this makes **all 12 slices `{6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19}`**
   exact `{0, d0}` — covering **all 3 `curve_B` slices (`C7, C13, C19`)** and **12/14
   `curve_A` slices** (only `t = 8, 12` remain in `curve_A`, and `t = 5` in `closed_small_t`).

   WHAT IS PROVED HERE (finite core, zero imports, standard axioms only):
   For each slice `t ∈ {6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19}`, a kernel coordinate
   mask `c < 2^s` survives every certificate in `certs_t` iff `c = 0 ∨ c = d0Mask_t`.

   WHAT IS NOT PROVED (owed beyond this file):
   Tying each `(p, lamCols, mu)` table to the exported `beta_j` and local `C_t(Q_p)`
   images, GRH-free kernel identification where `certifyResult = 0`, and Coleman/MW
   consumption. `closes = 0`, no `BridgeInputs3` field discharged yet. -/

namespace FakeSelmerExactCerts

structure PrimeCert where
  p : Nat
  lamCols : List Nat
  mu : List Nat
  deriving DecidableEq, Repr

def lamMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ lamMaskAux rest (c / 2)

def lamMask (cols : List Nat) (c : Nat) : Nat :=
  lamMaskAux cols c

def survivesCert (cert : PrimeCert) (c : Nat) : Bool :=
  decide (lamMask cert.lamCols c ∈ cert.mu)

def survivesAll (certs : List PrimeCert) (c : Nat) : Bool :=
  certs.all (fun cert => survivesCert cert c)

/-- Checks `∀ c < bound, survivesAll certs c = true → c = 0 ∨ c = d0`. -/
def checkRange (certs : List PrimeCert) (d0 : Nat) : Nat → Bool
  | 0 => true
  | c + 1 =>
    (!survivesAll certs c || c == 0 || c == d0) && checkRange certs d0 c

theorem checkRange_sound (certs : List PrimeCert) (d0 : Nat) :
    ∀ n, checkRange certs d0 n = true →
      ∀ c, c < n → survivesAll certs c = true → c = 0 ∨ c = d0
  | 0, _, _, hc, _ => absurd hc (Nat.not_lt_zero _)
  | n + 1, h, c, hc, hs => by
    simp only [checkRange, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
      beq_iff_eq] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hc with hlt | rfl
    · exact checkRange_sound certs d0 n h.2 c hlt hs
    · rcases h.1 with (hf | h0) | hd
      · rw [hs] at hf; cases hf
      · exact Or.inl h0
      · exact Or.inr hd


/-! ### Slice `t = 6` (`s = 3`, `2^s = 8`, `d0Mask = 3`, primes `[5, 11]`) -/
def d0_t6 : Nat := 3
def certs_t6 : List PrimeCert := [
  ⟨5, [0, 6, 5], [0, 1, 6]⟩,
  ⟨11, [3, 3, 3], [0, 1]⟩
]

theorem d0_survives_t6 :
    survivesAll certs_t6 0 = true ∧ survivesAll certs_t6 d0_t6 = true := by
  decide

theorem check_t6 : checkRange certs_t6 d0_t6 8 = true := by
  decide

theorem exact_t6 (c : Nat) (hc : c < 8) :
    survivesAll certs_t6 c = true ↔ c = 0 ∨ c = d0_t6 := by
  constructor
  · exact checkRange_sound certs_t6 d0_t6 8 check_t6 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t6.1
    · exact d0_survives_t6.2


/-! ### Slice `t = 7` (`s = 1`, `2^s = 2`, `d0Mask = 1`, primes `[]`) -/
def d0_t7 : Nat := 1
def certs_t7 : List PrimeCert := [
  
]

theorem d0_survives_t7 :
    survivesAll certs_t7 0 = true ∧ survivesAll certs_t7 d0_t7 = true := by
  decide

theorem check_t7 : checkRange certs_t7 d0_t7 2 = true := by
  decide

theorem exact_t7 (c : Nat) (hc : c < 2) :
    survivesAll certs_t7 c = true ↔ c = 0 ∨ c = d0_t7 := by
  constructor
  · exact checkRange_sound certs_t7 d0_t7 2 check_t7 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t7.1
    · exact d0_survives_t7.2


/-! ### Slice `t = 9` (`s = 4`, `2^s = 16`, `d0Mask = 9`, primes `[17, 11, 29, 23, 61]`) -/
def d0_t9 : Nat := 9
def certs_t9 : List PrimeCert := [
  ⟨17, [24, 30, 18, 24], [0, 1, 9, 10, 12, 23, 24]⟩,
  ⟨11, [15, 9, 10, 0], [0, 6, 9, 10, 12, 13, 15]⟩,
  ⟨29, [3, 0, 10, 9], [0, 1, 5, 6, 9, 10, 12, 15]⟩,
  ⟨23, [27, 0, 17, 20], [0, 5, 6, 7, 10, 12, 15, 20, 24, 27, 29]⟩,
  ⟨61, [18, 5, 12, 20], [0, 3, 5, 6, 9, 10, 12, 14, 15, 17, 18, 23, 24, 30]⟩
]

theorem d0_survives_t9 :
    survivesAll certs_t9 0 = true ∧ survivesAll certs_t9 d0_t9 = true := by
  decide

theorem check_t9 : checkRange certs_t9 d0_t9 16 = true := by
  decide

theorem exact_t9 (c : Nat) (hc : c < 16) :
    survivesAll certs_t9 c = true ↔ c = 0 ∨ c = d0_t9 := by
  constructor
  · exact checkRange_sound certs_t9 d0_t9 16 check_t9 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t9.1
    · exact d0_survives_t9.2


/-! ### Slice `t = 10` (`s = 2`, `2^s = 4`, `d0Mask = 3`, primes `[17]`) -/
def d0_t10 : Nat := 3
def certs_t10 : List PrimeCert := [
  ⟨17, [6, 6], [0, 3, 4, 9, 10, 12, 15]⟩
]

theorem d0_survives_t10 :
    survivesAll certs_t10 0 = true ∧ survivesAll certs_t10 d0_t10 = true := by
  decide

theorem check_t10 : checkRange certs_t10 d0_t10 4 = true := by
  decide

theorem exact_t10 (c : Nat) (hc : c < 4) :
    survivesAll certs_t10 c = true ↔ c = 0 ∨ c = d0_t10 := by
  constructor
  · exact checkRange_sound certs_t10 d0_t10 4 check_t10 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t10.1
    · exact d0_survives_t10.2


/-! ### Slice `t = 11` (`s = 4`, `2^s = 16`, `d0Mask = 5`, primes `[5, 13]`) -/
def d0_t11 : Nat := 5
def certs_t11 : List PrimeCert := [
  ⟨5, [9, 20, 27, 12], [0, 18, 21, 30]⟩,
  ⟨13, [0, 3, 0, 3], [0, 2]⟩
]

theorem d0_survives_t11 :
    survivesAll certs_t11 0 = true ∧ survivesAll certs_t11 d0_t11 = true := by
  decide

theorem check_t11 : checkRange certs_t11 d0_t11 16 = true := by
  decide

theorem exact_t11 (c : Nat) (hc : c < 16) :
    survivesAll certs_t11 c = true ↔ c = 0 ∨ c = d0_t11 := by
  constructor
  · exact checkRange_sound certs_t11 d0_t11 16 check_t11 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t11.1
    · exact d0_survives_t11.2


/-! ### Slice `t = 13` (`s = 2`, `2^s = 4`, `d0Mask = 3`, primes `[13]`) -/
def d0_t13 : Nat := 3
def certs_t13 : List PrimeCert := [
  ⟨13, [30, 24], [0, 1, 5, 6, 10, 15]⟩
]

theorem d0_survives_t13 :
    survivesAll certs_t13 0 = true ∧ survivesAll certs_t13 d0_t13 = true := by
  decide

theorem check_t13 : checkRange certs_t13 d0_t13 4 = true := by
  decide

theorem exact_t13 (c : Nat) (hc : c < 4) :
    survivesAll certs_t13 c = true ↔ c = 0 ∨ c = d0_t13 := by
  constructor
  · exact checkRange_sound certs_t13 d0_t13 4 check_t13 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t13.1
    · exact d0_survives_t13.2


/-! ### Slice `t = 14` (`s = 6`, `2^s = 64`, `d0Mask = 6`, primes `[3, 5, 281, 11, 47, 17, 71]`;
    at `p = 3`, `g_28` is squarefree (`degs = [1, 2, 6, 6, 6, 6]`), all `beta_j` are 3-adic units,
    and bit 0 is left unconstrained (`mu = [0, 1, 22, 23]`) for Weierstrass safety) -/
def d0_t14 : Nat := 6
def certs_t14 : List PrimeCert := [
  ⟨3, [0, 0, 0, 0, 20, 0], [0, 1, 22, 23]⟩,
  ⟨5, [3, 3, 3, 0, 3, 3], [0, 1]⟩,
  ⟨281, [77, 114, 85, 75, 90, 46], [0, 3, 5, 6, 9, 10, 12, 15, 17, 18, 20, 24, 27, 29, 30, 33, 34, 36, 39, 40, 43, 45, 46, 48, 51, 53, 54, 57, 58, 65, 66, 68, 71, 72, 75, 77, 78, 80, 81, 85, 86, 89, 90, 92, 95, 96, 99, 101, 102, 105, 106, 111, 113, 114, 119, 120, 125, 126]⟩,
  ⟨11, [6, 15, 0, 6, 15, 10], [0, 5, 6, 9, 10, 13, 15]⟩,
  ⟨47, [15, 0, 0, 18, 3, 9], [0, 3, 5, 6, 10, 15, 18, 21, 23, 24, 27, 29, 30]⟩,
  ⟨17, [5, 0, 5, 6, 0, 0], [0, 1, 3, 5]⟩,
  ⟨71, [30, 29, 15, 27, 3, 3], [0, 3, 5, 6, 10, 12, 15, 18, 20, 23, 24, 25, 27, 29]⟩
]

theorem d0_survives_t14 :
    survivesAll certs_t14 0 = true ∧ survivesAll certs_t14 d0_t14 = true := by
  decide

theorem check_t14 : checkRange certs_t14 d0_t14 64 = true := by
  decide

theorem exact_t14 (c : Nat) (hc : c < 64) :
    survivesAll certs_t14 c = true ↔ c = 0 ∨ c = d0_t14 := by
  constructor
  · exact checkRange_sound certs_t14 d0_t14 64 check_t14 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t14.1
    · exact d0_survives_t14.2


/-! ### Slice `t = 15` (`s = 5`, `2^s = 32`, `d0Mask = 30`, primes `[29, 11]`) -/
def d0_t15 : Nat := 30
def certs_t15 : List PrimeCert := [
  ⟨29, [17, 18, 27, 23, 30], [0, 6, 30, 31]⟩,
  ⟨11, [6, 0, 3, 0, 6], [0, 2, 5]⟩
]

theorem d0_survives_t15 :
    survivesAll certs_t15 0 = true ∧ survivesAll certs_t15 d0_t15 = true := by
  decide

theorem check_t15 : checkRange certs_t15 d0_t15 32 = true := by
  decide

theorem exact_t15 (c : Nat) (hc : c < 32) :
    survivesAll certs_t15 c = true ↔ c = 0 ∨ c = d0_t15 := by
  constructor
  · exact checkRange_sound certs_t15 d0_t15 32 check_t15 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t15.1
    · exact d0_survives_t15.2


/-! ### Slice `t = 16` (`s = 3`, `2^s = 8`, `d0Mask = 1`, primes `[13]`) -/
def d0_t16 : Nat := 1
def certs_t16 : List PrimeCert := [
  ⟨13, [48, 27, 20], [0, 18, 33, 35, 45, 48, 51, 60]⟩
]

theorem d0_survives_t16 :
    survivesAll certs_t16 0 = true ∧ survivesAll certs_t16 d0_t16 = true := by
  decide

theorem check_t16 : checkRange certs_t16 d0_t16 8 = true := by
  decide

theorem exact_t16 (c : Nat) (hc : c < 8) :
    survivesAll certs_t16 c = true ↔ c = 0 ∨ c = d0_t16 := by
  constructor
  · exact checkRange_sound certs_t16 d0_t16 8 check_t16 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t16.1
    · exact d0_survives_t16.2


/-! ### Slice `t = 17` (`s = 5`, `2^s = 32`, `d0Mask = 5`, primes `[19, 43, 17]`) -/
def d0_t17 : Nat := 5
def certs_t17 : List PrimeCert := [
  ⟨19, [12, 12, 18, 10, 10], [0, 3, 5, 7, 9, 20, 23, 27, 29, 30]⟩,
  ⟨43, [66, 18, 23, 53, 57], [0, 3, 10, 18, 33, 39, 45, 46, 48, 51, 54, 57, 60, 66, 68, 85, 95, 101, 102, 105, 107, 111, 123]⟩,
  ⟨17, [24, 24, 6, 18, 18], [0, 18, 20, 21, 24, 30]⟩
]

theorem d0_survives_t17 :
    survivesAll certs_t17 0 = true ∧ survivesAll certs_t17 d0_t17 = true := by
  decide

theorem check_t17 : checkRange certs_t17 d0_t17 32 = true := by
  decide

theorem exact_t17 (c : Nat) (hc : c < 32) :
    survivesAll certs_t17 c = true ↔ c = 0 ∨ c = d0_t17 := by
  constructor
  · exact checkRange_sound certs_t17 d0_t17 32 check_t17 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t17.1
    · exact d0_survives_t17.2


/-! ### Slice `t = 18` (`s = 11`, `2^s = 2048`, `d0Mask = 143`, primes `[31, 29, 79, 157, 47, 11, 53, 41, 839, 23]`) -/
def d0_t18 : Nat := 143
def certs_t18 : List PrimeCert := [
  ⟨31, [0, 29, 54, 54, 48, 63, 29, 63, 24, 10, 6], [0, 3, 9, 30, 34, 40, 45, 51, 53, 58, 60, 62]⟩,
  ⟨29, [34, 48, 54, 34, 3, 45, 0, 12, 36, 33, 9], [0, 5, 9, 10, 15, 23, 30, 33, 34, 49, 53, 57, 58, 60]⟩,
  ⟨79, [119, 119, 60, 68, 111, 119, 95, 18, 85, 123, 39], [0, 6, 18, 20, 23, 27, 29, 30, 36, 39, 43, 60, 65, 66, 71, 75, 77, 80, 86, 90, 92, 96, 102, 106, 114, 116, 123, 127]⟩,
  ⟨157, [5, 189, 116, 6, 5, 255, 40, 160, 53, 99, 23], [0, 5, 6, 9, 15, 20, 24, 27, 34, 36, 40, 43, 46, 48, 53, 57, 60, 65, 68, 72, 75, 77, 80, 89, 92, 95, 106, 114, 119, 123, 125, 126, 129, 130, 132, 135, 136, 142, 153, 156, 159, 163, 165, 166, 169, 172, 175, 180, 183, 189, 190, 195, 201, 205, 215, 216, 219, 221, 226, 228, 231, 232, 237, 238, 240, 245, 249, 252]⟩,
  ⟨47, [27, 60, 36, 5, 39, 34, 18, 27, 5, 58, 46], [0, 5, 9, 12, 18, 27, 29, 30, 31, 33, 36, 39, 40, 43, 45, 57, 58, 60, 63]⟩,
  ⟨11, [3, 10, 10, 10, 3, 12, 5, 10, 9, 10, 6], [0, 3, 6, 10, 13, 15]⟩,
  ⟨53, [29, 15, 20, 17, 27, 20, 17, 10, 29, 29, 5], [0, 3, 5, 6, 9, 10, 17, 18, 24, 29, 30, 31]⟩,
  ⟨41, [60, 30, 29, 3, 36, 51, 48, 46, 51, 57, 39], [0, 3, 9, 11, 15, 18, 29, 30, 36, 40, 43, 45, 48, 51, 54, 57, 60, 63]⟩,
  ⟨839, [195, 225, 329, 125, 323, 486, 210, 6, 407, 24, 252], [0, 3, 5, 6, 9, 10, 12, 17, 18, 20, 23, 24, 27, 29, 30, 34, 39, 40, 43, 45, 46, 48, 53, 54, 57, 58, 60, 63, 65, 66, 68, 72, 75, 77, 80, 83, 85, 89, 90, 92, 96, 99, 101, 102, 105, 106, 108, 111, 113, 114, 116, 119, 123, 125, 129, 132, 135, 136, 139, 141, 142, 144, 147, 153, 154, 156, 159, 160, 165, 166, 170, 172, 175, 177, 178, 180, 184, 187, 189, 190, 192, 195, 198, 201, 202, 204, 207, 209, 210, 212, 216, 219, 221, 222, 225, 228, 231, 232, 235, 237, 238, 243, 245, 246, 249, 250, 252, 255, 257, 258, 260, 270, 272, 275, 277, 282, 284, 287, 288, 291, 293, 294, 297, 298, 300, 303, 306, 311, 315, 317, 318, 323, 325, 329, 330, 332, 335, 337, 338, 340, 343, 344, 347, 350, 351, 353, 354, 359, 360, 363, 365, 366, 368, 371, 373, 374, 377, 378, 380, 383, 384, 387, 389, 393, 394, 396, 399, 401, 404, 407, 408, 411, 413, 414, 417, 418, 420, 423, 424, 427, 429, 430, 435, 437, 438, 441, 442, 444, 447, 449, 450, 452, 455, 456, 461, 462, 469, 470, 474, 479, 480, 483, 485, 486, 489, 490, 492, 497, 500, 503, 504, 507, 510]⟩,
  ⟨23, [5, 5, 3, 10, 15, 5, 0, 10, 12, 9, 12], [0, 3, 5, 6, 8, 9, 10, 15]⟩
]

theorem d0_survives_t18 :
    survivesAll certs_t18 0 = true ∧ survivesAll certs_t18 d0_t18 = true := by
  decide

set_option maxRecDepth 20000 in
theorem check_t18 : checkRange certs_t18 d0_t18 2048 = true := by
  decide

theorem exact_t18 (c : Nat) (hc : c < 2048) :
    survivesAll certs_t18 c = true ↔ c = 0 ∨ c = d0_t18 := by
  constructor
  · exact checkRange_sound certs_t18 d0_t18 2048 check_t18 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t18.1
    · exact d0_survives_t18.2


/-! ### Slice `t = 19` (`s = 6`, `2^s = 64`, `d0Mask = 5`, primes `[17, 109, 7, 19, 41]`) -/
def d0_t19 : Nat := 5
def certs_t19 : List PrimeCert := [
  ⟨17, [48, 48, 34, 6, 18, 40], [0, 12, 17, 18, 19, 23, 29, 30, 40, 53, 58]⟩,
  ⟨109, [126, 57, 116, 48, 119, 95], [0, 5, 7, 10, 15, 17, 20, 23, 24, 34, 36, 43, 46, 53, 54, 57, 60, 63, 66, 68, 75, 78, 80, 89, 90, 92, 99, 101, 106, 111, 113, 114, 116, 120, 123, 126]⟩,
  ⟨7, [0, 6, 6, 6, 12, 12], [0, 1, 3, 6]⟩,
  ⟨19, [3, 12, 3, 0, 5, 3], [0, 1, 3, 6, 10, 12]⟩,
  ⟨41, [3, 5, 6, 5, 0, 6], [0, 5, 6, 7]⟩
]

theorem d0_survives_t19 :
    survivesAll certs_t19 0 = true ∧ survivesAll certs_t19 d0_t19 = true := by
  decide

theorem check_t19 : checkRange certs_t19 d0_t19 64 = true := by
  decide

theorem exact_t19 (c : Nat) (hc : c < 64) :
    survivesAll certs_t19 c = true ↔ c = 0 ∨ c = d0_t19 := by
  constructor
  · exact checkRange_sound certs_t19 d0_t19 64 check_t19 c hc
  · rintro (rfl | rfl)
    · exact d0_survives_t19.1
    · exact d0_survives_t19.2


/-! ### Axiom checks -/
#print axioms exact_t6
#print axioms exact_t7
#print axioms exact_t9
#print axioms exact_t10
#print axioms exact_t11
#print axioms exact_t13
#print axioms exact_t14
#print axioms exact_t15
#print axioms exact_t16
#print axioms exact_t17
#print axioms exact_t18
#print axioms exact_t19

end FakeSelmerExactCerts
