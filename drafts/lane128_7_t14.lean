import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Data.Rat.Floor

/-!
  lane128_7_t14.lean -- t14 hTerm/hAgg/hS/hCeil discharge/shrink.
  GENERATED bin/table data by drafts/lane128_7_t14.py (exact
  Fraction mirror, see .md/.log); proof text hand-written there.
  Lean UNCHECKED at emission (coordinator commits/dispatches).

  State: t14 FP bin cert EXIT:0 51186168777 (lane124_7/125_7),
  binAgg=46647789, scaled margin 726401; margin_of_binAgg took
  hTerm/hAgg/hS/hCeil as hypotheses; lane127_7 built the
  quantified hMargin consumption variant, also unchecked.
  delta_paid t14=0, t9 only; closes=0.  This shard:
  (1) DISCHARGES hS and hCeil outright for the pinned t14
      constants (exact rational decide +kernel, tight:
      48244127 < 2^20*ceilingT14 <= 48244128);
  (2) DISCHARGES the per-bin coefficient floor inequality for
      all 925 nonempty bins (chunked decide +kernel) and proves
      logLB23/logUB23 monotone and fMin23 antitone on
      2 <= q <= p < 2^23, hence hTerm for every witness assigned
      to a bin containing its p (hTerm_of_bin /
      hTerm_t14_of_assign) -- no monotonicity hypothesis left;
  (3) wires the quantified margin
      ceilingT14 + 726401/1048576 <= principalWeight + sSum23
      and the lane127_7 quantified consumption corollary at
      B=5 (delta_le_5_t14_of_assign).
  Remaining named hypotheses (minimal list, see .md):
  hAgg (principal fold of coeff(bin p)*mult = binAgg binsT14,
  i.e. bin counts = witness multiplicities -- the principal
  list itself is not in Lean), the assignment identification
  (binOf/pOf/multOf against the actual witness list), hIdent
  (term23/ceilingT14/sSum23 = witnessTermLower /
  poitouCeilingUpper / S-part of certWeightLower at
  certT14WithS, m=1; definitions below are the pinned
  lane123_9 forms with dyadic fuel 23 in place of fuel p and
  fRatTab in place of fRatK, both proved equal where used:
  fRatTab_eq, dyad_spec), and linkage l5/m1/r4eps.
  No sorry/native_decide/admit.
-/

namespace Lane128T14

/-! ### Pinned t14 definitions (lane123_9 forms, kernel variants) -/

structure Bin where
  lo : ℕ
  hi : ℕ
  count : ℕ
  coeff : ℤ
  deriving DecidableEq, Repr

def binAgg (bins : List Bin) : ℤ :=
  bins.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0

theorem binAgg_append (l₁ l₂ : List Bin) :
    binAgg (l₁ ++ l₂) = binAgg l₁ + binAgg l₂ := by
  unfold binAgg
  rw [List.foldl_append]
  have h : ∀ (l : List Bin) (acc : ℤ),
      l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) acc =
        acc + l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0 := by
    intro l
    induction l with
    | nil => intro acc; simp
    | cons b l ih =>
      intro acc
      simp only [List.foldl_cons]
      rw [ih, ih (0 + (b.count : ℤ) * b.coeff)]
      ring
  rw [h]

/-- Kernel-friendly finite sum over `Fin M` (lane122/123_9). -/
def sumFinAux {M : ℕ} (f : Fin M → ℕ) : ℕ → ℕ
  | 0 => 0
  | k + 1 => sumFinAux f k + (if h : k < M then f ⟨k, h⟩ else 0)

def sumFin {M : ℕ} (f : Fin M → ℕ) : ℕ := sumFinAux f M

/-- t14 plateau test function: M=195, H=65 (certT14WithS). -/
def gT14 : Fin 195 → ℕ :=
  fun i => min (i.val + 1) (min (195 - i.val) 65)

def autocorrK (k : ℕ) : ℕ :=
  sumFin (fun i => if h : i.val + k < 195 then
    gT14 i * gT14 ⟨i.val + k, h⟩ else 0)

def r0K : ℕ := sumFin (fun i => gT14 i * gT14 i)

def fRatK (k : ℕ) : ℚ := (autocorrK k : ℚ) / (r0K : ℚ)

theorem r0K_eq : r0K = 461955 := by decide +kernel

theorem sumFin_gT14 : sumFin gT14 = 8515 := by decide +kernel

/-- fRatK table, k = 0..40: autocorrK k / 461955 (generated). -/
def fRatTabList : List ℚ :=
  [461955/461955, 461890/461955, 461697/461955, 461378/461955, 460935/461955, 460370/461955, 459685/461955, 458882/461955, 457963/461955, 456930/461955, 455785/461955, 454530/461955, 453167/461955, 451698/461955, 450125/461955, 448450/461955, 446675/461955, 444802/461955, 442833/461955, 440770/461955, 438615/461955, 436370/461955, 434037/461955, 431618/461955, 429115/461955, 426530/461955, 423865/461955, 421122/461955, 418303/461955, 415410/461955, 412445/461955, 409410/461955, 406307/461955, 403138/461955, 399905/461955, 396610/461955, 393255/461955, 389842/461955, 386373/461955, 382850/461955, 379275/461955]

def fRatTab (k : ℕ) : ℚ := fRatTabList.getD k 0

theorem fRatTab_eq : ∀ k ∈ List.range 41, fRatTab k = fRatK k := by
  decide +kernel

theorem fRatTab_anti_step :
    ∀ k ∈ List.range 40, fRatTab (k + 1) ≤ fRatTab k := by
  decide +kernel

theorem fRatTab_anti : ∀ (b a : ℕ), a ≤ b → b ≤ 40 →
    fRatTab b ≤ fRatTab a := by
  intro b
  induction b with
  | zero =>
    intro a hab _
    have : a = 0 := by omega
    subst this
    exact le_refl _
  | succ b ih =>
    intro a hab hb
    rcases eq_or_lt_of_le hab with h | h
    · subst h
      exact le_refl _
    · exact le_trans
        (fRatTab_anti_step b (List.mem_range.mpr (by omega)))
        (ih a (by omega) (by omega))

/-! ### Rational log bounds (lane123_9 atanh forms, fuel 23) -/

def atanhLowerAux (u u2 cur : ℚ) : ℕ → ℕ → ℚ
  | 0, _ => 0
  | n + 1, k => (2 * cur / ((2 * k + 1 : ℕ) : ℚ)) +
      atanhLowerAux u u2 (cur * u2) n (k + 1)

def atanhLower (u : ℚ) (terms : ℕ) : ℚ :=
  atanhLowerAux u (u * u) u terms 0

def atanhUpper (u : ℚ) (terms : ℕ) : ℚ :=
  let u2 := u * u
  let tailNum := 2 * u * u2 ^ terms
  let tailDen := ((2 * terms + 1 : ℕ) : ℚ) * (1 - u2)
  atanhLower u terms + tailNum / tailDen

theorem atanhLowerAux_nonneg (u u2 cur : ℚ) (hu2 : 0 ≤ u2)
    (hcur : 0 ≤ cur) (n k : ℕ) :
    0 ≤ atanhLowerAux u u2 cur n k := by
  induction n generalizing cur k with
  | zero => simp [atanhLowerAux]
  | succ m ih =>
    unfold atanhLowerAux
    apply add_nonneg
    · positivity
    · exact ih (cur * u2) (mul_nonneg hcur hu2) (k + 1)

theorem atanhLower_nonneg (u : ℚ) (hu : 0 ≤ u) (terms : ℕ) :
    0 ≤ atanhLower u terms :=
  atanhLowerAux_nonneg u (u * u) u (mul_self_nonneg u) hu terms 0

theorem atanhLowerAux_mono : ∀ (n k : ℕ) (u v u2 v2 cu cv : ℚ),
    0 ≤ u2 → u2 ≤ v2 → 0 ≤ cu → cu ≤ cv →
    atanhLowerAux u u2 cu n k ≤ atanhLowerAux v v2 cv n k := by
  intro n
  induction n with
  | zero => intro k u v u2 v2 cu cv _ _ _ _; simp [atanhLowerAux]
  | succ m ih =>
    intro k u v u2 v2 cu cv hu2 h2 hcu hcv
    unfold atanhLowerAux
    apply add_le_add
    · have hd : (0 : ℚ) < ((2 * k + 1 : ℕ) : ℚ) := by positivity
      rw [div_le_div_iff hd hd]
      exact mul_le_mul_of_nonneg_right (by linarith) (le_of_lt hd)
    · exact ih (k + 1) u v u2 v2 (cu * u2) (cv * v2) hu2 h2
        (mul_nonneg hcu hu2)
        (mul_le_mul hcv h2 hu2 (le_trans hcu hcv))

theorem atanhLower_mono {u v : ℚ} (hu : 0 ≤ u) (huv : u ≤ v) :
    atanhLower u 8 ≤ atanhLower v 8 :=
  atanhLowerAux_mono 8 0 u v (u * u) (v * v) u v
    (mul_self_nonneg u)
    (mul_le_mul huv huv hu (le_trans hu huv)) hu huv

theorem atanhLower_le_upper {u : ℚ} (hu : 0 ≤ u) (hu3 : u ≤ 1 / 3) :
    atanhLower u 8 ≤ atanhUpper u 8 := by
  unfold atanhUpper
  dsimp only
  have htail : 0 ≤ (2 * u * (u * u) ^ 8) /
      (((2 * 8 + 1 : ℕ) : ℚ) * (1 - u * u)) := by
    apply div_nonneg
    · positivity
    · have h1 : u * u ≤ 1 / 9 := by nlinarith
      exact mul_nonneg (by norm_num) (by nlinarith)
  linarith

theorem atanhUpper_mono {u v : ℚ} (hu : 0 ≤ u) (huv : u ≤ v)
    (hv : v ≤ 1 / 3) :
    atanhUpper u 8 ≤ atanhUpper v 8 := by
  unfold atanhUpper
  dsimp only
  apply add_le_add (atanhLower_mono hu huv)
  have hu3 : u ≤ 1 / 3 := le_trans huv hv
  have hdu : (0 : ℚ) < ((2 * 8 + 1 : ℕ) : ℚ) * (1 - u * u) := by
    have h1 : u * u ≤ 1 / 9 := by nlinarith
    exact mul_pos (by norm_num) (by nlinarith)
  have hdv : (0 : ℚ) < ((2 * 8 + 1 : ℕ) : ℚ) * (1 - v * v) := by
    have h1 : v * v ≤ 1 / 9 := by nlinarith
    exact mul_pos (by norm_num) (by nlinarith)
  rw [div_le_div_iff hdu hdv]
  have h17 : u ^ 17 ≤ v ^ 17 :=
    pow_le_pow_left₀ hu huv 17
  have h2 : u * u ≤ v * v :=
    mul_le_mul huv huv hu (le_trans hu huv)
  have key : u ^ 17 * (1 - v * v) ≤ v ^ 17 * (1 - u * u) :=
    le_trans
      (mul_le_mul_of_nonneg_right h17 (by nlinarith))
      (mul_le_mul_of_nonneg_left (by linarith)
        (pow_nonneg (le_trans hu huv) 17))
  have hcast : (((2 * 8 + 1 : ℕ) : ℚ)) = 17 := by norm_num
  rw [hcast]
  nlinarith [key]

theorem atanhUpper_third_le : atanhUpper (1 / 3) 8 ≤ 7 / 10 := by
  decide +kernel

/-- Dyadic decomposition, fuel 23 (p < 2^23 covers bins/S). -/
def dyadicDecompAux (p : ℕ) : ℕ → ℕ → ℕ → ℕ × ℕ
  | 0, a, pow2 => (a, pow2)
  | fuel + 1, a, pow2 =>
    if 2 * pow2 ≤ p then dyadicDecompAux p fuel (a + 1) (2 * pow2)
    else (a, pow2)

def dyad (p : ℕ) : ℕ × ℕ := dyadicDecompAux p 23 0 1

theorem dyadicDecompAux_spec (p : ℕ) : ∀ (fuel a pow2 : ℕ),
    pow2 = 2 ^ a → pow2 ≤ p → p < pow2 * 2 ^ fuel →
    (dyadicDecompAux p fuel a pow2).2 =
        2 ^ (dyadicDecompAux p fuel a pow2).1 ∧
      (dyadicDecompAux p fuel a pow2).2 ≤ p ∧
      p < 2 * (dyadicDecompAux p fuel a pow2).2 := by
  intro fuel
  induction fuel with
  | zero =>
    intro a pow2 _ hle hlt
    simp only [pow_zero, mul_one] at hlt
    omega
  | succ fuel ih =>
    intro a pow2 hpow hle hlt
    simp only [dyadicDecompAux]
    split_ifs with h
    · apply ih (a + 1) (2 * pow2) _ h
      · rw [hpow, pow_succ]
        ring
      · have he : pow2 * 2 ^ (fuel + 1) = (2 * pow2) * 2 ^ fuel := by
          ring
        rw [he] at hlt
        exact hlt
    · exact ⟨hpow, hle, by omega⟩

theorem dyad_spec {p : ℕ} (hp2 : 2 ≤ p) (hp : p < 8388608) :
    (dyad p).2 = 2 ^ (dyad p).1 ∧ (dyad p).2 ≤ p ∧
      p < 2 * (dyad p).2 := by
  unfold dyad
  apply dyadicDecompAux_spec p 23 0 1 rfl (by omega)
  norm_num
  exact hp

def logLB23 (p : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else ((dyad p).1 : ℚ) * atanhLower (1 / 3) 8 +
    atanhLower (((p - (dyad p).2 : ℕ) : ℚ) /
      ((p + (dyad p).2 : ℕ) : ℚ)) 8

def logUB23 (p : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else ((dyad p).1 : ℚ) * atanhUpper (1 / 3) 8 +
    atanhUpper (((p - (dyad p).2 : ℕ) : ℚ) /
      ((p + (dyad p).2 : ℕ) : ℚ)) 8

theorem u23_nonneg (p : ℕ) :
    0 ≤ ((p - (dyad p).2 : ℕ) : ℚ) / ((p + (dyad p).2 : ℕ) : ℚ) :=
  div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)

theorem u23_le_third {p : ℕ} (hp2 : 2 ≤ p) (hp : p < 8388608) :
    ((p - (dyad p).2 : ℕ) : ℚ) / ((p + (dyad p).2 : ℕ) : ℚ) ≤ 1 / 3 := by
  obtain ⟨_, hle, hlt⟩ := dyad_spec hp2 hp
  have hpos : (0 : ℚ) < ((p + (dyad p).2 : ℕ) : ℚ) := by
    have : 0 < p + (dyad p).2 := by omega
    exact_mod_cast this
  rw [div_le_iff₀ hpos]
  have hsub : ((p - (dyad p).2 : ℕ) : ℚ) = (p : ℚ) - (dyad p).2 := by
    rw [Nat.cast_sub hle]
  have hadd : ((p + (dyad p).2 : ℕ) : ℚ) = (p : ℚ) + (dyad p).2 :=
    Nat.cast_add p (dyad p).2
  rw [hsub, hadd]
  have hltQ : (p : ℚ) < 2 * (dyad p).2 := by exact_mod_cast hlt
  linarith

/-- Generic log monotonicity: any atanh form monotone on
    [0, 1/3] and nonnegative there gives a monotone log bound.
    Same dyadic block: u monotone in p.  Later block:
    F(u_q) <= F(1/3) absorbs the block jump. -/
theorem logMono_gen (F : ℚ → ℚ)
    (hFmono : ∀ u v : ℚ, 0 ≤ u → u ≤ v → v ≤ 1 / 3 → F u ≤ F v)
    (hFnn : ∀ u : ℚ, 0 ≤ u → u ≤ 1 / 3 → 0 ≤ F u)
    {q p : ℕ} (hq : 2 ≤ q) (hqp : q ≤ p) (hp : p < 8388608) :
    ((dyad q).1 : ℚ) * F (1 / 3) +
        F (((q - (dyad q).2 : ℕ) : ℚ) / ((q + (dyad q).2 : ℕ) : ℚ)) ≤
      ((dyad p).1 : ℚ) * F (1 / 3) +
        F (((p - (dyad p).2 : ℕ) : ℚ) / ((p + (dyad p).2 : ℕ) : ℚ)) := by
  have hq' : q < 8388608 := lt_of_le_of_lt hqp hp
  obtain ⟨hqeq, hqle, hqlt⟩ := dyad_spec hq hq'
  obtain ⟨hpeq, hple, hplt⟩ := dyad_spec (le_trans hq hqp) hp
  have hF13 : 0 ≤ F (1 / 3) := hFnn (1 / 3) (by norm_num) (le_refl _)
  have haqap : (dyad q).1 ≤ (dyad p).1 := by
    by_contra h
    push_neg at h
    have h2cp : 2 * (dyad p).2 ≤ (dyad q).2 := by
      calc 2 * (dyad p).2 = 2 ^ ((dyad p).1 + 1) := by
            rw [hpeq, pow_succ]
            ring
        _ ≤ 2 ^ (dyad q).1 :=
            pow_le_pow_right₀ (by norm_num) h
        _ = (dyad q).2 := hqeq.symm
    omega
  rcases eq_or_lt_of_le haqap with hEq | hLt
  · -- same block: (dyad q).2 = (dyad p).2 and u_q <= u_p
    have hcc : (dyad q).2 = (dyad p).2 := by
      rw [hqeq, hpeq, hEq]
    have hu : ((q - (dyad q).2 : ℕ) : ℚ) / ((q + (dyad q).2 : ℕ) : ℚ) ≤
        ((p - (dyad p).2 : ℕ) : ℚ) / ((p + (dyad p).2 : ℕ) : ℚ) := by
      rw [← hcc]
      have hposq : (0 : ℚ) < ((q + (dyad q).2 : ℕ) : ℚ) := by
        have : 0 < q + (dyad q).2 := by omega
        exact_mod_cast this
      have hposp : (0 : ℚ) < ((p + (dyad q).2 : ℕ) : ℚ) := by
        have : 0 < p + (dyad q).2 := by omega
        exact_mod_cast this
      rw [div_le_div_iff hposq hposp]
      have hsubq : ((q - (dyad q).2 : ℕ) : ℚ) =
          (q : ℚ) - (dyad q).2 := by
        rw [Nat.cast_sub hqle]
      have hsubp : ((p - (dyad q).2 : ℕ) : ℚ) =
          (p : ℚ) - (dyad q).2 := by
        rw [Nat.cast_sub (le_trans hqle hqp)]
      have haddq : ((q + (dyad q).2 : ℕ) : ℚ) =
          (q : ℚ) + (dyad q).2 :=
        Nat.cast_add q (dyad q).2
      have haddp : ((p + (dyad q).2 : ℕ) : ℚ) =
          (p : ℚ) + (dyad q).2 :=
        Nat.cast_add p (dyad q).2
      rw [hsubq, hsubp, haddq, haddp]
      have hqpQ : (q : ℚ) ≤ (p : ℚ) := by exact_mod_cast hqp
      have hcQ : (0 : ℚ) ≤ ((dyad q).2 : ℚ) := Nat.cast_nonneg _
      nlinarith [mul_le_mul_of_nonneg_right hqpQ hcQ]
    have hF := hFmono _ _ (u23_nonneg q) hu (u23_le_third (le_trans hq hqp) hp)
    have hcast : ((dyad q).1 : ℚ) = ((dyad p).1 : ℚ) := by
      rw [hEq]
    linarith
  · -- later block
    have hFq : F (((q - (dyad q).2 : ℕ) : ℚ) /
        ((q + (dyad q).2 : ℕ) : ℚ)) ≤ F (1 / 3) :=
      hFmono _ _ (u23_nonneg q) (u23_le_third hq hq') (le_refl _)
    have hFp : 0 ≤ F (((p - (dyad p).2 : ℕ) : ℚ) /
        ((p + (dyad p).2 : ℕ) : ℚ)) :=
      hFnn _ (u23_nonneg p) (u23_le_third (le_trans hq hqp) hp)
    have hmul : (((dyad q).1 : ℚ) + 1) * F (1 / 3) ≤
        ((dyad p).1 : ℚ) * F (1 / 3) := by
      apply mul_le_mul_of_nonneg_right _ hF13
      have : (dyad q).1 + 1 ≤ (dyad p).1 := hLt
      have hcast : (((dyad q).1 + 1 : ℕ) : ℚ) ≤ ((dyad p).1 : ℚ) := by
        exact_mod_cast this
      push_cast at hcast
      linarith
    linarith

theorem logLB23_mono {q p : ℕ} (hq : 2 ≤ q) (hqp : q ≤ p)
    (hp : p < 8388608) :
    logLB23 q ≤ logLB23 p := by
  unfold logLB23
  rw [if_neg (by omega), if_neg (by omega)]
  exact logMono_gen (fun u => atanhLower u 8)
    (fun u v hu huv _ => atanhLower_mono hu huv)
    (fun u hu _ => atanhLower_nonneg u hu 8) hq hqp hp

theorem logUB23_mono {q p : ℕ} (hq : 2 ≤ q) (hqp : q ≤ p)
    (hp : p < 8388608) :
    logUB23 q ≤ logUB23 p := by
  unfold logUB23
  rw [if_neg (by omega), if_neg (by omega)]
  exact logMono_gen (fun u => atanhUpper u 8)
    (fun u v hu huv hv => atanhUpper_mono hu huv hv)
    (fun u hu hu3 => le_trans (atanhLower_nonneg u hu 8)
      (atanhLower_le_upper hu hu3)) hq hqp hp

theorem logLB23_nonneg (p : ℕ) : 0 ≤ logLB23 p := by
  unfold logLB23
  split_ifs
  · exact le_refl _
  · exact add_nonneg
      (mul_nonneg (Nat.cast_nonneg _)
        (atanhLower_nonneg (1 / 3) (by norm_num) 8))
      (atanhLower_nonneg _ (u23_nonneg p) 8)

theorem logLB23_le_logUB23 {p : ℕ} (hp2 : 2 ≤ p)
    (hp : p < 8388608) :
    logLB23 p ≤ logUB23 p := by
  unfold logLB23 logUB23
  rw [if_neg (by omega), if_neg (by omega)]
  exact add_le_add
    (mul_le_mul_of_nonneg_left
      (atanhLower_le_upper (by norm_num) (le_refl _))
      (Nat.cast_nonneg _))
    (atanhLower_le_upper (u23_nonneg p) (u23_le_third hp2 hp))

theorem logUB23_le_17 {p : ℕ} (hp2 : 2 ≤ p) (hp : p < 8388608) :
    logUB23 p ≤ 17 := by
  obtain ⟨hpeq, hple, _⟩ := dyad_spec hp2 hp
  have hap : (dyad p).1 ≤ 22 := by
    by_contra h
    push_neg at h
    have h23 : 2 ^ 23 ≤ 2 ^ (dyad p).1 :=
      pow_le_pow_right₀ (by norm_num) h
    rw [← hpeq] at h23
    omega
  unfold logUB23
  rw [if_neg (by omega)]
  have hF13 : atanhUpper (1 / 3) 8 ≤ 7 / 10 := atanhUpper_third_le
  have hF13nn : 0 ≤ atanhUpper (1 / 3) 8 :=
    le_trans (atanhLower_nonneg (1 / 3) (by norm_num) 8)
      (atanhLower_le_upper (by norm_num) (le_refl _))
  have hFu : atanhUpper (((p - (dyad p).2 : ℕ) : ℚ) /
      ((p + (dyad p).2 : ℕ) : ℚ)) 8 ≤ 7 / 10 :=
    le_trans (atanhUpper_mono (u23_nonneg p)
      (u23_le_third hp2 hp) (le_refl _)) hF13
  have hmul : ((dyad p).1 : ℚ) * atanhUpper (1 / 3) 8 ≤
      22 * (7 / 10) := by
    apply mul_le_mul _ hF13 hF13nn (by norm_num)
    exact_mod_cast hap
  linarith

/-! ### fStep (h = 1/2 absorbed) and fMin antitonicity -/

def fStep23 (x : ℚ) : ℚ :=
  if x < 0 then 0
  else
    let t := 2 * x
    let k := t.floor.toNat
    (1 - (t - k)) * fRatTab k + (t - k) * fRatTab (k + 1)

theorem fStep23_bounds {x : ℚ} (hx : 0 ≤ x) (hx17 : x ≤ 17) :
    fRatTab ((2 * x).floor.toNat + 1) ≤ fStep23 x ∧
      fStep23 x ≤ fRatTab (2 * x).floor.toNat := by
  unfold fStep23
  rw [if_neg (not_lt.mpr hx)]
  dsimp only
  set k := (2 * x).floor.toNat with hk_def
  have hfloor_nn : 0 ≤ (2 * x).floor :=
    Int.floor_nonneg.mpr (by linarith)
  have hk_cast : (k : ℚ) = ((2 * x).floor : ℚ) := by
    have h : ((k : ℕ) : ℤ) = (2 * x).floor :=
      Int.toNat_of_nonneg hfloor_nn
    exact_mod_cast h
  have hk_le : (k : ℚ) ≤ 2 * x := by
    rw [hk_cast]
    exact Int.floor_le _
  have hk_lt : 2 * x < (k : ℚ) + 1 := by
    rw [hk_cast]
    have h := Int.lt_floor_add_one (2 * x)
    push_cast at h
    linarith
  have hk34 : k ≤ 34 := by
    have : (k : ℚ) ≤ 34 := by linarith
    exact_mod_cast this
  have hanti : fRatTab (k + 1) ≤ fRatTab k :=
    fRatTab_anti (k + 1) k (by omega) (by omega)
  have hθ0 : (0 : ℚ) ≤ 2 * x - k := by linarith
  have hθ1 : 2 * x - k ≤ 1 := by linarith
  have hexp1 : (1 - (2 * x - k)) * fRatTab k +
        (2 * x - k) * fRatTab (k + 1) =
      fRatTab k - (2 * x - k) * (fRatTab k - fRatTab (k + 1)) := by
    ring
  have hexp2 : (1 - (2 * x - k)) * fRatTab k +
        (2 * x - k) * fRatTab (k + 1) =
      fRatTab (k + 1) +
        (1 - (2 * x - k)) * (fRatTab k - fRatTab (k + 1)) := by
    ring
  constructor
  · rw [hexp2]
    have h := mul_nonneg (by linarith : (0 : ℚ) ≤ 1 - (2 * x - k))
      (sub_nonneg.mpr hanti)
    linarith
  · rw [hexp1]
    have h := mul_nonneg hθ0 (sub_nonneg.mpr hanti)
    linarith

theorem fStep23_anti {x y : ℚ} (hx : 0 ≤ x) (hxy : x ≤ y)
    (hy : y ≤ 17) :
    fStep23 y ≤ fStep23 x := by
  have hy0 : 0 ≤ y := le_trans hx hxy
  have hx17 : x ≤ 17 := le_trans hxy hy
  set kx := (2 * x).floor.toNat with hkx_def
  set ky := (2 * y).floor.toNat with hky_def
  have hkxky : kx ≤ ky := by
    apply Int.toNat_le_toNat _ (Int.floor_nonneg.mpr (by linarith))
    exact Int.floor_mono (by linarith)
  have hky34 : ky ≤ 34 := by
    have h1 : (ky : ℚ) ≤ 2 * y := by
      have hcast : (ky : ℚ) = ((2 * y).floor : ℚ) := by
        have h : ((ky : ℕ) : ℤ) = (2 * y).floor :=
          Int.toNat_of_nonneg
            (Int.floor_nonneg.mpr (by linarith))
        exact_mod_cast h
      rw [hcast]
      exact Int.floor_le _
    have h2 : (ky : ℚ) ≤ 34 := by linarith
    exact_mod_cast h2
  rcases eq_or_lt_of_le hkxky with hEq | hLt
  · -- same segment: slope fRatTab (k+1) - fRatTab k <= 0
    have hanti : fRatTab (kx + 1) ≤ fRatTab kx :=
      fRatTab_anti (kx + 1) kx (by omega) (by omega)
    have hexp : ∀ z : ℚ, (1 - (2 * z - kx)) * fRatTab kx +
          (2 * z - kx) * fRatTab (kx + 1) =
        fRatTab kx - (2 * z - kx) * (fRatTab kx - fRatTab (kx + 1)) := by
      intro z
      ring
    have hfx : fStep23 x = fRatTab kx -
        (2 * x - kx) * (fRatTab kx - fRatTab (kx + 1)) := by
      unfold fStep23
      rw [if_neg (not_lt.mpr hx)]
      dsimp only
      exact hexp x
    have hfy : fStep23 y = fRatTab kx -
        (2 * y - kx) * (fRatTab kx - fRatTab (kx + 1)) := by
      have hky_eq : (2 * y).floor.toNat = kx := hEq.symm
      unfold fStep23
      rw [if_neg (not_lt.mpr hy0)]
      dsimp only
      rw [hky_eq]
      exact hexp y
    rw [hfx, hfy]
    have h := mul_le_mul_of_nonneg_right
      (show (2 * x - kx : ℚ) ≤ 2 * y - kx by linarith)
      (sub_nonneg.mpr hanti)
    linarith
  · -- later segment
    have h1 : fStep23 y ≤ fRatTab ky := (fStep23_bounds hy0 hy).2
    have h2 : fRatTab ky ≤ fRatTab (kx + 1) :=
      fRatTab_anti ky (kx + 1) hLt (by omega)
    have h3 : fRatTab (kx + 1) ≤ fStep23 x :=
      (fStep23_bounds hx hx17).1
    linarith

def fMin23 (p : ℕ) : ℚ :=
  max 0 (min (fStep23 (logLB23 p)) (fStep23 (logUB23 p)))

theorem fMin23_nonneg (p : ℕ) : 0 ≤ fMin23 p := le_max_left _ _

theorem fMin23_eq {p : ℕ} (hp2 : 2 ≤ p) (hp : p < 8388608) :
    fMin23 p = max 0 (fStep23 (logUB23 p)) := by
  unfold fMin23
  congr 1
  apply min_eq_right
  exact fStep23_anti (logLB23_nonneg p)
    (logLB23_le_logUB23 hp2 hp) (logUB23_le_17 hp2 hp)

theorem fMin23_anti {q p : ℕ} (hq : 2 ≤ q) (hqp : q ≤ p)
    (hp : p < 8388608) :
    fMin23 p ≤ fMin23 q := by
  rw [fMin23_eq (le_trans hq hqp) hp,
    fMin23_eq hq (lt_of_le_of_lt hqp hp)]
  apply max_le_max (le_refl _)
  exact fStep23_anti
    (le_trans (logLB23_nonneg q)
      (logLB23_le_logUB23 hq (lt_of_le_of_lt hqp hp)))
    (logUB23_mono hq hqp hp) (logUB23_le_17 (le_trans hq hqp) hp)

/-! ### Witness term, S sum, ceiling: hS and hCeil discharged -/

/-- m = 1 witness term: (4 * mult * logLB / (p+1)) * fMin. -/
def term23 (p mult : ℕ) : ℚ :=
  (4 * (mult : ℚ) * logLB23 p / ((p : ℚ) + 1)) * fMin23 p

/-- S witnesses (lane123_9): (3,1),(9,1),(729,4),(487,2),
    (237169,1) as (norm, mult). -/
def sSum23 : ℚ :=
  term23 3 1 + term23 9 1 + term23 729 4 + term23 487 2 +
    term23 237169 1

/-- hS DISCHARGED: S_fp = 2322740 <= 2^20 * sSum23. -/
theorem hS_t14 : (2322740 : ℚ) ≤ 1048576 * sSum23 := by
  decide +kernel

/-- Pinned t14 ceiling (lane123_9 poitouCeilingUpper at
    certT14WithS): logDKUpper - n*(3108/1000) - r1 + pole + arch,
    n=27, r1=1, d=64, h=1/2, logDKUpper=128387871/1000000. -/
def ceilingT14 : ℚ :=
  128387871 / 1000000 - 27 * (3108 / 1000) - 1 +
    (2 * (1 / 2) * ((sumFin gT14 : ℕ) : ℚ) ^ 2) /
      ((64 : ℚ) * (r0K : ℚ)) +
    (1 - fRatK 1) *
      ((27 * (24675 / 10000) + 13863 / 10000) / (1 / 2) +
        (27 * (42072 / 10000) + 32899 / 10000) / ((1 / 2) ^ 2))

/-- hCeil DISCHARGED, tight: 48244127 < 2^20*ceiling <= C_fp. -/
theorem hCeil_t14 :
    1048576 * ceilingT14 ≤ 48244128 ∧
      48244127 < 1048576 * ceilingT14 := by
  decide +kernel

/-! ### Bins (lane124_7 data, generated) and coefficient bound -/

def binsChunk0 : List Bin :=
  [⟨11, 11, 1, 835458⟩,
    ⟨17, 17, 1, 657269⟩,
    ⟨19, 19, 1, 614561⟩,
    ⟨23, 23, 1, 545016⟩,
    ⟨37, 37, 1, 395733⟩,
    ⟨47, 47, 1, 333724⟩,
    ⟨53, 53, 1, 305753⟩,
    ⟨59, 59, 2, 282478⟩,
    ⟨61, 61, 1, 275559⟩,
    ⟨71, 71, 1, 245881⟩,
    ⟨89, 89, 3, 206920⟩,
    ⟨97, 97, 2, 193590⟩,
    ⟨106, 107, 3, 178984⟩,
    ⟨108, 109, 2, 176418⟩,
    ⟨112, 113, 2, 171519⟩,
    ⟨126, 127, 2, 156481⟩,
    ⟨130, 131, 2, 152695⟩,
    ⟨148, 149, 1, 137862⟩,
    ⟨156, 157, 1, 132223⟩,
    ⟨162, 163, 1, 128311⟩,
    ⟨166, 167, 1, 125839⟩,
    ⟨178, 179, 1, 119008⟩,
    ⟨180, 181, 2, 117947⟩,
    ⟨190, 191, 1, 112934⟩,
    ⟨192, 193, 1, 111987⟩,
    ⟨196, 197, 1, 110142⟩,
    ⟨198, 199, 1, 109245⟩,
    ⟨209, 211, 2, 104081⟩,
    ⟨221, 223, 2, 99504⟩,
    ⟨233, 235, 1, 95342⟩,
    ⟨239, 241, 1, 93399⟩,
    ⟨251, 253, 1, 89757⟩,
    ⟨257, 259, 2, 88048⟩,
    ⟨269, 271, 1, 84833⟩,
    ⟨281, 283, 2, 81861⟩,
    ⟨293, 295, 2, 79105⟩,
    ⟨306, 309, 1, 76088⟩,
    ⟨310, 313, 2, 75284⟩,
    ⟨314, 317, 1, 74497⟩,
    ⟨346, 349, 3, 68789⟩,
    ⟨350, 353, 1, 68140⟩,
    ⟨358, 361, 1, 66883⟩,
    ⟨366, 369, 1, 65674⟩,
    ⟨378, 381, 1, 63946⟩,
    ⟨382, 385, 1, 63392⟩,
    ⟨394, 397, 1, 61789⟩,
    ⟨398, 401, 1, 61274⟩,
    ⟨407, 411, 1, 60000⟩,
    ⟨417, 421, 1, 58806⟩,
    ⟨437, 441, 1, 56564⟩,
    ⟨442, 446, 2, 56032⟩,
    ⟨457, 461, 1, 54498⟩,
    ⟨467, 471, 2, 53524⟩,
    ⟨477, 481, 1, 52587⟩,
    ⟨487, 491, 1, 51685⟩,
    ⟨520, 525, 1, 48835⟩,
    ⟨556, 561, 2, 46176⟩,
    ⟨562, 567, 1, 45763⟩,
    ⟨586, 591, 1, 44186⟩,
    ⟨592, 597, 1, 43809⟩,
    ⟨598, 603, 1, 43440⟩,
    ⟨604, 610, 1, 43006⟩,
    ⟨611, 617, 1, 42592⟩,
    ⟨618, 624, 3, 42187⟩,
    ⟨625, 631, 3, 41790⟩,
    ⟨639, 645, 4, 41019⟩,
    ⟨653, 659, 2, 40278⟩,
    ⟨660, 666, 2, 39918⟩,
    ⟨667, 673, 1, 39565⟩,
    ⟨674, 680, 2, 39218⟩,
    ⟨681, 687, 1, 38878⟩,
    ⟨688, 694, 1, 38544⟩,
    ⟨702, 709, 1, 37840⟩,
    ⟨726, 733, 1, 36782⟩,
    ⟨742, 749, 1, 36111⟩,
    ⟨750, 757, 2, 35785⟩,
    ⟨758, 765, 2, 35466⟩,
    ⟨782, 789, 2, 34542⟩,
    ⟨806, 814, 3, 33627⟩,
    ⟨815, 823, 1, 33313⟩,
    ⟨824, 832, 3, 33004⟩,
    ⟨851, 859, 1, 32115⟩,
    ⟨860, 868, 2, 31829⟩,
    ⟨869, 877, 1, 31549⟩,
    ⟨878, 886, 3, 31274⟩,
    ⟨887, 895, 2, 31005⟩,
    ⟨905, 914, 2, 30446⟩,
    ⟨915, 924, 2, 30163⟩,
    ⟨935, 944, 2, 29614⟩,
    ⟨945, 954, 1, 29347⟩,
    ⟨965, 974, 2, 28829⟩,
    ⟨975, 984, 2, 28577⟩,
    ⟨985, 994, 1, 28330⟩,
    ⟨995, 1004, 1, 28087⟩,
    ⟨1005, 1015, 1, 27821⟩,
    ⟨1016, 1026, 2, 27565⟩,
    ⟨1027, 1037, 5, 27313⟩,
    ⟨1049, 1059, 1, 26824⟩,
    ⟨1060, 1070, 5, 26586⟩,
    ⟨1082, 1092, 2, 26124⟩,
    ⟨1093, 1103, 7, 25899⟩,
    ⟨1104, 1115, 1, 25655⟩,
    ⟨1116, 1127, 1, 25420⟩,
    ⟨1140, 1151, 3, 24962⟩,
    ⟨1152, 1163, 1, 24739⟩,
    ⟨1164, 1175, 1, 24521⟩,
    ⟨1176, 1187, 1, 24307⟩,
    ⟨1200, 1212, 2, 23870⟩,
    ⟨1213, 1225, 3, 23651⟩,
    ⟨1239, 1251, 2, 23225⟩,
    ⟨1278, 1290, 1, 22616⟩,
    ⟨1291, 1303, 5, 22421⟩,
    ⟨1304, 1317, 1, 22212⟩,
    ⟨1318, 1331, 5, 22010⟩,
    ⟨1360, 1373, 1, 21425⟩,
    ⟨1374, 1387, 1, 21237⟩,
    ⟨1402, 1416, 1, 20858⟩,
    ⟨1417, 1431, 3, 20668⟩,
    ⟨1432, 1446, 1, 20482⟩,
    ⟨1447, 1461, 1, 20299⟩,
    ⟨1462, 1476, 2, 20120⟩,
    ⟨1477, 1491, 3, 19944⟩,
    ⟨1492, 1506, 6, 19771⟩,
    ⟨1507, 1522, 2, 19589⟩,
    ⟨1523, 1538, 1, 19412⟩,
    ⟨1539, 1554, 2, 19238⟩,
    ⟨1555, 1570, 1, 19067⟩,
    ⟨1571, 1586, 1, 18900⟩]

def binsChunk1 : List Bin :=
  [⟨1587, 1602, 1, 18736⟩,
    ⟨1603, 1619, 2, 18563⟩,
    ⟨1620, 1636, 4, 18395⟩,
    ⟨1637, 1653, 2, 18230⟩,
    ⟨1654, 1670, 3, 18068⟩,
    ⟨1688, 1704, 3, 17754⟩,
    ⟨1705, 1722, 3, 17591⟩,
    ⟨1777, 1794, 1, 16974⟩,
    ⟨1795, 1812, 1, 16827⟩,
    ⟨1813, 1831, 2, 16673⟩,
    ⟨1832, 1850, 2, 16523⟩,
    ⟨1851, 1869, 3, 16377⟩,
    ⟨1870, 1888, 6, 16233⟩,
    ⟨1889, 1907, 4, 16091⟩,
    ⟨1908, 1927, 1, 15944⟩,
    ⟨1928, 1947, 4, 15801⟩,
    ⟨1948, 1967, 1, 15660⟩,
    ⟨1968, 1987, 2, 15523⟩,
    ⟨1988, 2007, 2, 15387⟩,
    ⟨2008, 2028, 4, 15247⟩,
    ⟨2029, 2049, 1, 15110⟩,
    ⟨2050, 2070, 5, 14976⟩,
    ⟨2071, 2091, 3, 14844⟩,
    ⟨2092, 2112, 1, 14715⟩,
    ⟨2113, 2134, 1, 14581⟩,
    ⟨2135, 2156, 2, 14451⟩,
    ⟨2157, 2178, 1, 14323⟩,
    ⟨2179, 2200, 1, 14197⟩,
    ⟨2201, 2223, 3, 14067⟩,
    ⟨2224, 2246, 4, 13941⟩,
    ⟨2247, 2269, 3, 13817⟩,
    ⟨2270, 2292, 3, 13696⟩,
    ⟨2293, 2315, 8, 13576⟩,
    ⟨2340, 2363, 4, 13333⟩,
    ⟨2364, 2387, 5, 13215⟩,
    ⟨2388, 2411, 1, 13100⟩,
    ⟨2412, 2436, 1, 12981⟩,
    ⟨2437, 2461, 3, 12865⟩,
    ⟨2462, 2486, 2, 12752⟩,
    ⟨2512, 2537, 1, 12526⟩,
    ⟨2538, 2563, 4, 12414⟩,
    ⟨2564, 2589, 1, 12304⟩,
    ⟨2590, 2615, 3, 12197⟩,
    ⟨2616, 2642, 3, 12086⟩,
    ⟨2643, 2669, 4, 11979⟩,
    ⟨2670, 2696, 5, 11873⟩,
    ⟨2697, 2723, 3, 11770⟩,
    ⟨2724, 2751, 5, 11664⟩,
    ⟨2752, 2779, 1, 11560⟩,
    ⟨2780, 2807, 1, 11459⟩,
    ⟨2808, 2836, 2, 11355⟩,
    ⟨2837, 2865, 2, 11254⟩,
    ⟨2895, 2923, 6, 11057⟩,
    ⟨2924, 2953, 4, 10957⟩,
    ⟨2954, 2983, 4, 10860⟩,
    ⟨3014, 3044, 3, 10667⟩,
    ⟨3045, 3075, 2, 10572⟩,
    ⟨3076, 3106, 6, 10479⟩,
    ⟨3107, 3138, 5, 10384⟩,
    ⟨3139, 3170, 5, 10292⟩,
    ⟨3203, 3235, 9, 10109⟩,
    ⟨3236, 3268, 4, 10019⟩,
    ⟨3269, 3301, 2, 9930⟩,
    ⟨3302, 3335, 6, 9840⟩,
    ⟨3336, 3369, 5, 9752⟩,
    ⟨3370, 3403, 5, 9666⟩,
    ⟨3404, 3438, 2, 9579⟩,
    ⟨3439, 3473, 9, 9493⟩,
    ⟨3474, 3508, 1, 9410⟩,
    ⟨3509, 3544, 7, 9325⟩,
    ⟨3545, 3580, 4, 9242⟩,
    ⟨3581, 3616, 9, 9160⟩,
    ⟨3617, 3653, 9, 9078⟩,
    ⟨3654, 3690, 6, 8997⟩,
    ⟨3691, 3727, 4, 8918⟩,
    ⟨3728, 3765, 3, 8838⟩,
    ⟨3766, 3803, 8, 8760⟩,
    ⟨3843, 3881, 8, 8603⟩,
    ⟨3882, 3920, 6, 8528⟩,
    ⟨3921, 3960, 5, 8451⟩,
    ⟨3961, 4000, 1, 8376⟩,
    ⟨4001, 4041, 6, 8300⟩,
    ⟨4042, 4082, 4, 8226⟩,
    ⟨4083, 4123, 1, 8154⟩,
    ⟨4124, 4165, 9, 8081⟩,
    ⟨4166, 4207, 4, 8009⟩,
    ⟨4208, 4250, 11, 7937⟩,
    ⟨4251, 4293, 12, 7866⟩,
    ⟨4294, 4336, 1, 7797⟩,
    ⟨4337, 4380, 5, 7727⟩,
    ⟨4381, 4424, 12, 7659⟩,
    ⟨4425, 4469, 6, 7590⟩,
    ⟨4470, 4514, 9, 7523⟩,
    ⟨4515, 4560, 1, 7455⟩,
    ⟨4561, 4606, 9, 7389⟩,
    ⟨4607, 4653, 5, 7323⟩,
    ⟨4654, 4700, 8, 7258⟩,
    ⟨4701, 4748, 6, 7192⟩,
    ⟨4749, 4796, 8, 7128⟩,
    ⟨4797, 4844, 7, 7065⟩,
    ⟨4845, 4893, 6, 7002⟩,
    ⟨4894, 4942, 10, 6940⟩,
    ⟨4943, 4992, 8, 6878⟩,
    ⟨4993, 5042, 3, 6818⟩,
    ⟨5043, 5093, 2, 6757⟩,
    ⟨5094, 5144, 2, 6697⟩,
    ⟨5145, 5196, 2, 6637⟩,
    ⟨5197, 5248, 5, 6579⟩,
    ⟨5249, 5301, 5, 6520⟩,
    ⟨5302, 5355, 10, 6461⟩,
    ⟨5356, 5409, 3, 6403⟩,
    ⟨5410, 5464, 6, 6346⟩,
    ⟨5465, 5519, 3, 6289⟩,
    ⟨5520, 5575, 5, 6233⟩,
    ⟨5576, 5631, 2, 6178⟩,
    ⟨5632, 5688, 7, 6122⟩,
    ⟨5689, 5745, 9, 6068⟩,
    ⟨5746, 5803, 5, 6014⟩,
    ⟨5804, 5862, 13, 5960⟩,
    ⟨5863, 5921, 6, 5907⟩,
    ⟨5922, 5981, 3, 5854⟩,
    ⟨5982, 6041, 6, 5802⟩,
    ⟨6042, 6102, 9, 5750⟩,
    ⟨6103, 6164, 8, 5698⟩,
    ⟨6165, 6226, 6, 5647⟩,
    ⟨6227, 6289, 5, 5597⟩,
    ⟨6290, 6352, 12, 5547⟩,
    ⟨6353, 6416, 8, 5498⟩]

def binsChunk2 : List Bin :=
  [⟨6417, 6481, 3, 5448⟩,
    ⟨6482, 6546, 4, 5400⟩,
    ⟨6547, 6612, 10, 5351⟩,
    ⟨6613, 6679, 9, 5303⟩,
    ⟨6680, 6746, 6, 5256⟩,
    ⟨6747, 6814, 5, 5209⟩,
    ⟨6815, 6883, 5, 5162⟩,
    ⟨6884, 6952, 5, 5117⟩,
    ⟨6953, 7022, 11, 5071⟩,
    ⟨7023, 7093, 9, 5025⟩,
    ⟨7094, 7164, 4, 4981⟩,
    ⟨7165, 7236, 10, 4936⟩,
    ⟨7237, 7309, 2, 4892⟩,
    ⟨7310, 7383, 8, 4848⟩,
    ⟨7384, 7457, 7, 4805⟩,
    ⟨7458, 7532, 11, 4762⟩,
    ⟨7533, 7608, 15, 4719⟩,
    ⟨7609, 7685, 4, 4677⟩,
    ⟨7686, 7762, 15, 4635⟩,
    ⟨7763, 7840, 4, 4594⟩,
    ⟨7841, 7919, 11, 4553⟩,
    ⟨7920, 7999, 7, 4512⟩,
    ⟨8000, 8080, 12, 4471⟩,
    ⟨8081, 8161, 7, 4431⟩,
    ⟨8162, 8243, 14, 4392⟩,
    ⟨8244, 8326, 6, 4352⟩,
    ⟨8327, 8410, 6, 4313⟩,
    ⟨8411, 8495, 9, 4274⟩,
    ⟨8496, 8580, 9, 4236⟩,
    ⟨8581, 8666, 14, 4199⟩,
    ⟨8667, 8753, 22, 4161⟩,
    ⟨8754, 8841, 10, 4124⟩,
    ⟨8842, 8930, 10, 4087⟩,
    ⟨8931, 9020, 12, 4050⟩,
    ⟨9021, 9111, 7, 4014⟩,
    ⟨9112, 9203, 10, 3978⟩,
    ⟨9204, 9296, 13, 3942⟩,
    ⟨9297, 9389, 5, 3907⟩,
    ⟨9390, 9483, 13, 3872⟩,
    ⟨9484, 9578, 4, 3837⟩,
    ⟨9579, 9674, 4, 3803⟩,
    ⟨9675, 9771, 13, 3769⟩,
    ⟨9772, 9869, 22, 3735⟩,
    ⟨9870, 9968, 12, 3702⟩,
    ⟨9969, 10068, 12, 3669⟩,
    ⟨10069, 10169, 11, 3636⟩,
    ⟨10170, 10271, 15, 3603⟩,
    ⟨10272, 10374, 8, 3571⟩,
    ⟨10375, 10478, 12, 3539⟩,
    ⟨10479, 10583, 6, 3507⟩,
    ⟨10584, 10689, 12, 3476⟩,
    ⟨10690, 10796, 10, 3445⟩,
    ⟨10797, 10904, 13, 3414⟩,
    ⟨10905, 11014, 13, 3383⟩,
    ⟨11015, 11125, 9, 3353⟩,
    ⟨11126, 11237, 7, 3323⟩,
    ⟨11238, 11350, 6, 3293⟩,
    ⟨11351, 11464, 8, 3263⟩,
    ⟨11465, 11579, 10, 3234⟩,
    ⟨11580, 11695, 9, 3205⟩,
    ⟨11696, 11812, 7, 3176⟩,
    ⟨11813, 11931, 13, 3148⟩,
    ⟨11932, 12051, 17, 3120⟩,
    ⟨12052, 12172, 14, 3092⟩,
    ⟨12173, 12294, 13, 3064⟩,
    ⟨12295, 12417, 11, 3036⟩,
    ⟨12418, 12542, 21, 3009⟩,
    ⟨12543, 12668, 18, 2982⟩,
    ⟨12669, 12795, 10, 2955⟩,
    ⟨12796, 12923, 15, 2929⟩,
    ⟨12924, 13053, 20, 2902⟩,
    ⟨13054, 13184, 19, 2876⟩,
    ⟨13185, 13316, 13, 2851⟩,
    ⟨13317, 13450, 8, 2825⟩,
    ⟨13451, 13585, 13, 2799⟩,
    ⟨13586, 13721, 17, 2774⟩,
    ⟨13722, 13859, 20, 2749⟩,
    ⟨13860, 13998, 16, 2725⟩,
    ⟨13999, 14138, 15, 2700⟩,
    ⟨14139, 14280, 7, 2676⟩,
    ⟨14281, 14423, 17, 2652⟩,
    ⟨14424, 14568, 18, 2628⟩,
    ⟨14569, 14714, 15, 2604⟩,
    ⟨14715, 14862, 21, 2581⟩,
    ⟨14863, 15011, 15, 2558⟩,
    ⟨15012, 15162, 22, 2534⟩,
    ⟨15163, 15314, 19, 2512⟩,
    ⟨15315, 15468, 23, 2489⟩,
    ⟨15469, 15623, 18, 2467⟩,
    ⟨15624, 15780, 16, 2444⟩,
    ⟨15781, 15938, 19, 2422⟩,
    ⟨15939, 16098, 19, 2401⟩,
    ⟨16099, 16259, 11, 2379⟩,
    ⟨16260, 16422, 13, 2358⟩,
    ⟨16423, 16587, 14, 2336⟩,
    ⟨16588, 16753, 15, 2315⟩,
    ⟨16754, 16921, 12, 2294⟩,
    ⟨16922, 17091, 12, 2274⟩,
    ⟨17092, 17262, 18, 2253⟩,
    ⟨17263, 17435, 22, 2233⟩,
    ⟨17436, 17610, 30, 2213⟩,
    ⟨17611, 17787, 13, 2193⟩,
    ⟨17788, 17965, 16, 2173⟩,
    ⟨17966, 18145, 22, 2154⟩,
    ⟨18146, 18327, 18, 2134⟩,
    ⟨18328, 18511, 31, 2115⟩,
    ⟨18512, 18697, 13, 2096⟩,
    ⟨18698, 18884, 24, 2077⟩,
    ⟨18885, 19073, 16, 2058⟩,
    ⟨19074, 19264, 13, 2040⟩,
    ⟨19265, 19457, 24, 2021⟩,
    ⟨19458, 19652, 16, 2003⟩,
    ⟨19653, 19849, 17, 1985⟩,
    ⟨19850, 20048, 20, 1967⟩,
    ⟨20049, 20249, 12, 1949⟩,
    ⟨20250, 20452, 16, 1932⟩,
    ⟨20453, 20657, 15, 1914⟩,
    ⟨20658, 20864, 19, 1897⟩,
    ⟨20865, 21073, 20, 1880⟩,
    ⟨21074, 21284, 21, 1863⟩,
    ⟨21285, 21497, 19, 1846⟩,
    ⟨21498, 21712, 20, 1829⟩,
    ⟨21713, 21930, 15, 1813⟩,
    ⟨21931, 22150, 26, 1796⟩,
    ⟨22151, 22372, 22, 1780⟩,
    ⟨22373, 22596, 15, 1764⟩,
    ⟨22597, 22822, 30, 1748⟩,
    ⟨22823, 23051, 18, 1732⟩]

def binsChunk3 : List Bin :=
  [⟨23052, 23282, 24, 1717⟩,
    ⟨23283, 23515, 24, 1701⟩,
    ⟨23516, 23751, 28, 1686⟩,
    ⟨23752, 23989, 25, 1671⟩,
    ⟨23990, 24229, 27, 1655⟩,
    ⟨24230, 24472, 14, 1641⟩,
    ⟨24473, 24717, 21, 1626⟩,
    ⟨24718, 24965, 23, 1611⟩,
    ⟨24966, 25215, 24, 1596⟩,
    ⟨25216, 25468, 33, 1582⟩,
    ⟨25469, 25723, 34, 1568⟩,
    ⟨25724, 25981, 28, 1553⟩,
    ⟨25982, 26241, 19, 1539⟩,
    ⟨26242, 26504, 27, 1525⟩,
    ⟨26505, 26770, 31, 1512⟩,
    ⟨26771, 27038, 14, 1498⟩,
    ⟨27039, 27309, 28, 1484⟩,
    ⟨27310, 27583, 27, 1471⟩,
    ⟨27584, 27859, 27, 1458⟩,
    ⟨27860, 28138, 35, 1444⟩,
    ⟨28139, 28420, 20, 1431⟩,
    ⟨28421, 28705, 33, 1418⟩,
    ⟨28706, 28993, 20, 1405⟩,
    ⟨28994, 29283, 20, 1393⟩,
    ⟨29284, 29576, 35, 1380⟩,
    ⟨29577, 29872, 30, 1368⟩,
    ⟨29873, 30171, 25, 1355⟩,
    ⟨30172, 30473, 19, 1343⟩,
    ⟨30474, 30778, 34, 1331⟩,
    ⟨30779, 31086, 36, 1319⟩,
    ⟨31087, 31397, 33, 1307⟩,
    ⟨31398, 31711, 27, 1295⟩,
    ⟨31712, 32029, 28, 1283⟩,
    ⟨32030, 32350, 39, 1272⟩,
    ⟨32351, 32674, 33, 1260⟩,
    ⟨32675, 33001, 29, 1249⟩,
    ⟨33002, 33332, 24, 1237⟩,
    ⟨33333, 33666, 31, 1226⟩,
    ⟨33667, 34003, 47, 1215⟩,
    ⟨34004, 34344, 30, 1204⟩,
    ⟨34345, 34688, 36, 1193⟩,
    ⟨34689, 35035, 29, 1182⟩,
    ⟨35036, 35386, 29, 1171⟩,
    ⟨35387, 35740, 40, 1161⟩,
    ⟨35741, 36098, 31, 1150⟩,
    ⟨36099, 36459, 22, 1140⟩,
    ⟨36460, 36824, 46, 1129⟩,
    ⟨36825, 37193, 37, 1119⟩,
    ⟨37194, 37565, 33, 1109⟩,
    ⟨37566, 37941, 31, 1099⟩,
    ⟨37942, 38321, 41, 1089⟩,
    ⟨38322, 38705, 24, 1079⟩,
    ⟨38706, 39093, 43, 1069⟩,
    ⟨39094, 39484, 27, 1060⟩,
    ⟨39485, 39879, 42, 1050⟩,
    ⟨39880, 40278, 38, 1040⟩,
    ⟨40279, 40681, 26, 1031⟩,
    ⟨40682, 41088, 28, 1022⟩,
    ⟨41089, 41499, 23, 1012⟩,
    ⟨41500, 41915, 37, 1003⟩,
    ⟨41916, 42335, 43, 994⟩,
    ⟨42336, 42759, 33, 985⟩,
    ⟨42760, 43187, 37, 976⟩,
    ⟨43188, 43619, 43, 967⟩,
    ⟨43620, 44056, 46, 958⟩,
    ⟨44057, 44497, 34, 950⟩,
    ⟨44498, 44942, 42, 941⟩,
    ⟨44943, 45392, 29, 932⟩,
    ⟨45393, 45846, 44, 924⟩,
    ⟨45847, 46305, 32, 915⟩,
    ⟨46306, 46769, 53, 907⟩,
    ⟨46770, 47237, 50, 899⟩,
    ⟨47238, 47710, 42, 891⟩,
    ⟨47711, 48188, 37, 883⟩,
    ⟨48189, 48670, 32, 875⟩,
    ⟨48671, 49157, 42, 867⟩,
    ⟨49158, 49649, 39, 859⟩,
    ⟨49650, 50146, 51, 851⟩,
    ⟨50147, 50648, 39, 843⟩,
    ⟨50649, 51155, 36, 835⟩,
    ⟨51156, 51667, 51, 828⟩,
    ⟨51668, 52184, 56, 820⟩,
    ⟨52185, 52706, 38, 813⟩,
    ⟨52707, 53234, 45, 805⟩,
    ⟨53235, 53767, 38, 798⟩,
    ⟨53768, 54305, 44, 791⟩,
    ⟨54306, 54849, 46, 784⟩,
    ⟨54850, 55398, 54, 776⟩,
    ⟨55399, 55952, 47, 769⟩,
    ⟨55953, 56512, 62, 762⟩,
    ⟨56513, 57078, 54, 755⟩,
    ⟨57079, 57649, 43, 748⟩,
    ⟨57650, 58226, 59, 742⟩,
    ⟨58227, 58809, 60, 735⟩,
    ⟨58810, 59398, 54, 728⟩,
    ⟨59399, 59992, 53, 722⟩,
    ⟨59993, 60592, 49, 715⟩,
    ⟨60593, 61198, 51, 708⟩,
    ⟨61199, 61810, 61, 702⟩,
    ⟨61811, 62429, 41, 696⟩,
    ⟨62430, 63054, 58, 689⟩,
    ⟨63055, 63685, 49, 683⟩,
    ⟨63686, 64322, 54, 677⟩,
    ⟨64323, 64966, 50, 670⟩,
    ⟨64967, 65616, 60, 664⟩,
    ⟨65617, 66273, 51, 658⟩,
    ⟨66274, 66936, 50, 652⟩,
    ⟨66937, 67606, 63, 646⟩,
    ⟨67607, 68283, 53, 640⟩,
    ⟨68284, 68966, 62, 635⟩,
    ⟨68967, 69656, 54, 629⟩,
    ⟨69657, 70353, 68, 623⟩,
    ⟨70354, 71057, 75, 617⟩,
    ⟨71058, 71768, 65, 612⟩,
    ⟨71769, 72486, 67, 606⟩,
    ⟨72487, 73211, 56, 601⟩,
    ⟨73212, 73944, 62, 595⟩,
    ⟨73945, 74684, 67, 590⟩,
    ⟨74685, 75431, 67, 584⟩,
    ⟨75432, 76186, 66, 579⟩,
    ⟨76187, 76948, 75, 574⟩,
    ⟨76949, 77718, 75, 568⟩,
    ⟨77719, 78496, 54, 563⟩,
    ⟨78497, 79281, 71, 558⟩,
    ⟨79282, 80074, 63, 553⟩,
    ⟨80075, 80875, 68, 548⟩,
    ⟨80876, 81684, 84, 543⟩,
    ⟨81685, 82501, 68, 538⟩]

def binsChunk4 : List Bin :=
  [⟨82502, 83327, 88, 533⟩,
    ⟨83328, 84161, 65, 528⟩,
    ⟨84162, 85003, 80, 523⟩,
    ⟨85004, 85854, 77, 518⟩,
    ⟨85855, 86713, 65, 514⟩,
    ⟨86714, 87581, 82, 509⟩,
    ⟨87582, 88457, 75, 504⟩,
    ⟨88458, 89342, 76, 500⟩,
    ⟨89343, 90236, 117, 495⟩,
    ⟨90237, 91139, 84, 491⟩,
    ⟨91140, 92051, 86, 486⟩,
    ⟨92052, 92972, 78, 482⟩,
    ⟨92973, 93902, 79, 477⟩,
    ⟨93903, 94842, 99, 473⟩,
    ⟨94843, 95791, 86, 468⟩,
    ⟨95792, 96749, 74, 464⟩,
    ⟨96750, 97717, 90, 460⟩,
    ⟨97718, 98695, 60, 456⟩,
    ⟨98696, 99682, 81, 452⟩,
    ⟨99683, 100679, 87, 447⟩,
    ⟨100680, 101686, 92, 443⟩,
    ⟨101687, 102703, 113, 439⟩,
    ⟨102704, 103731, 83, 435⟩,
    ⟨103732, 104769, 77, 431⟩,
    ⟨104770, 105817, 74, 427⟩,
    ⟨105818, 106876, 94, 423⟩,
    ⟨106877, 107945, 82, 419⟩,
    ⟨107946, 109025, 96, 416⟩,
    ⟨109026, 110116, 100, 412⟩,
    ⟨110117, 111218, 84, 408⟩,
    ⟨111219, 112331, 100, 404⟩,
    ⟨112332, 113455, 88, 401⟩,
    ⟨113456, 114590, 67, 397⟩,
    ⟨114591, 115736, 103, 393⟩,
    ⟨115737, 116894, 102, 390⟩,
    ⟨116895, 118063, 108, 386⟩,
    ⟨118064, 119244, 83, 382⟩,
    ⟨119245, 120437, 99, 379⟩,
    ⟨120438, 121642, 106, 375⟩,
    ⟨121643, 122859, 98, 372⟩,
    ⟨122860, 124088, 114, 369⟩,
    ⟨124089, 125329, 100, 365⟩,
    ⟨125330, 126583, 115, 362⟩,
    ⟨126584, 127849, 102, 359⟩,
    ⟨127850, 129128, 106, 355⟩,
    ⟨129129, 130420, 102, 352⟩,
    ⟨130421, 131725, 112, 349⟩,
    ⟨131726, 133043, 103, 346⟩,
    ⟨133044, 134374, 123, 342⟩,
    ⟨134375, 135718, 116, 339⟩,
    ⟨135719, 137076, 113, 336⟩,
    ⟨137077, 138447, 136, 333⟩,
    ⟨138448, 139832, 112, 330⟩,
    ⟨139833, 141231, 123, 327⟩,
    ⟨141232, 142644, 118, 324⟩,
    ⟨142645, 144071, 113, 321⟩,
    ⟨144072, 145512, 115, 318⟩,
    ⟨145513, 146968, 106, 315⟩,
    ⟨146969, 148438, 118, 312⟩,
    ⟨148439, 149923, 158, 309⟩,
    ⟨149924, 151423, 135, 306⟩,
    ⟨151424, 152938, 140, 304⟩,
    ⟨152939, 154468, 112, 301⟩,
    ⟨154469, 156013, 118, 298⟩,
    ⟨156014, 157574, 131, 295⟩,
    ⟨157575, 159150, 118, 293⟩,
    ⟨159151, 160742, 140, 290⟩,
    ⟨160743, 162350, 136, 287⟩,
    ⟨162351, 163974, 162, 285⟩,
    ⟨163975, 165614, 140, 282⟩,
    ⟨165615, 167271, 143, 279⟩,
    ⟨167272, 168944, 123, 277⟩,
    ⟨168945, 170634, 130, 274⟩,
    ⟨170635, 172341, 140, 272⟩,
    ⟨172342, 174065, 135, 269⟩,
    ⟨174066, 175806, 132, 267⟩,
    ⟨175807, 177565, 130, 264⟩,
    ⟨177566, 179341, 142, 262⟩,
    ⟨179342, 181135, 169, 259⟩,
    ⟨181136, 182947, 175, 257⟩,
    ⟨182948, 184777, 173, 255⟩,
    ⟨184778, 186625, 167, 252⟩,
    ⟨186626, 188492, 142, 250⟩,
    ⟨188493, 190377, 179, 248⟩,
    ⟨190378, 192281, 162, 245⟩,
    ⟨192282, 194204, 172, 243⟩,
    ⟨194205, 196147, 149, 241⟩,
    ⟨196148, 198109, 154, 239⟩,
    ⟨198110, 200091, 153, 236⟩,
    ⟨200092, 202092, 143, 234⟩,
    ⟨202093, 204113, 158, 232⟩,
    ⟨204114, 206155, 176, 230⟩,
    ⟨206156, 208217, 175, 228⟩,
    ⟨208218, 210300, 171, 226⟩,
    ⟨210301, 212404, 156, 224⟩,
    ⟨212405, 214529, 178, 222⟩,
    ⟨214530, 216675, 173, 219⟩,
    ⟨216676, 218842, 188, 217⟩,
    ⟨218843, 221031, 186, 215⟩,
    ⟨221032, 223242, 197, 213⟩,
    ⟨223243, 225475, 183, 211⟩,
    ⟨225476, 227730, 163, 210⟩,
    ⟨227731, 230008, 181, 208⟩,
    ⟨230009, 232309, 175, 206⟩,
    ⟨232310, 234633, 191, 204⟩,
    ⟨234634, 236980, 163, 202⟩,
    ⟨236981, 239350, 179, 200⟩,
    ⟨239351, 241744, 204, 198⟩,
    ⟨241745, 244162, 204, 196⟩,
    ⟨244163, 246604, 191, 195⟩,
    ⟨246605, 249071, 220, 193⟩,
    ⟨249072, 251562, 211, 191⟩,
    ⟨251563, 254078, 200, 189⟩,
    ⟨254079, 256619, 226, 187⟩,
    ⟨256620, 259186, 223, 186⟩,
    ⟨259187, 261778, 217, 184⟩,
    ⟨261779, 264396, 192, 182⟩,
    ⟨264397, 267040, 222, 181⟩,
    ⟨267041, 269711, 210, 179⟩,
    ⟨269712, 272409, 247, 177⟩,
    ⟨272410, 275134, 183, 176⟩,
    ⟨275135, 277886, 217, 174⟩,
    ⟨277887, 280665, 205, 172⟩,
    ⟨280666, 283472, 188, 171⟩,
    ⟨283473, 286307, 189, 169⟩,
    ⟨286308, 289171, 230, 168⟩,
    ⟨289172, 292063, 233, 166⟩,
    ⟨292064, 294984, 235, 165⟩]

def binsChunk5 : List Bin :=
  [⟨294985, 297934, 230, 163⟩,
    ⟨297935, 300914, 259, 161⟩,
    ⟨300915, 303924, 242, 160⟩,
    ⟨303925, 306964, 222, 159⟩,
    ⟨306965, 310034, 223, 157⟩,
    ⟨310035, 313135, 232, 156⟩,
    ⟨313136, 316267, 233, 154⟩,
    ⟨316268, 319430, 271, 153⟩,
    ⟨319431, 322625, 253, 151⟩,
    ⟨322626, 325852, 283, 150⟩,
    ⟨325853, 329111, 261, 148⟩,
    ⟨329112, 332403, 237, 147⟩,
    ⟨332404, 335728, 267, 146⟩,
    ⟨335729, 339086, 268, 144⟩,
    ⟨339087, 342477, 261, 143⟩,
    ⟨342478, 345902, 245, 142⟩,
    ⟨345903, 349362, 275, 140⟩,
    ⟨349363, 352856, 271, 139⟩,
    ⟨352857, 356385, 300, 138⟩,
    ⟨356386, 359949, 272, 137⟩,
    ⟨359950, 363549, 246, 135⟩,
    ⟨363550, 367185, 263, 134⟩,
    ⟨367186, 370857, 267, 133⟩,
    ⟨370858, 374566, 305, 132⟩,
    ⟨374567, 378312, 297, 130⟩,
    ⟨378313, 382096, 312, 129⟩,
    ⟨382097, 385917, 292, 128⟩,
    ⟨385918, 389777, 290, 127⟩,
    ⟨389778, 393675, 340, 126⟩,
    ⟨393676, 397612, 264, 124⟩,
    ⟨397613, 401589, 298, 123⟩,
    ⟨401590, 405605, 300, 122⟩,
    ⟨405606, 409662, 322, 121⟩,
    ⟨409663, 413759, 307, 120⟩,
    ⟨413760, 417897, 309, 119⟩,
    ⟨417898, 422076, 319, 118⟩,
    ⟨422077, 426297, 320, 116⟩,
    ⟨426298, 430560, 354, 115⟩,
    ⟨430561, 434866, 355, 114⟩,
    ⟨434867, 439215, 348, 113⟩,
    ⟨439216, 443608, 339, 112⟩,
    ⟨443609, 448045, 341, 111⟩,
    ⟨448046, 452526, 366, 110⟩,
    ⟨452527, 457052, 355, 109⟩,
    ⟨457053, 461623, 373, 108⟩,
    ⟨461624, 466240, 342, 107⟩,
    ⟨466241, 470903, 371, 106⟩,
    ⟨470904, 475613, 358, 105⟩,
    ⟨475614, 480370, 349, 104⟩,
    ⟨480371, 485174, 332, 103⟩,
    ⟨485175, 490026, 354, 102⟩,
    ⟨490027, 494927, 356, 101⟩,
    ⟨494928, 499877, 360, 100⟩,
    ⟨499878, 504876, 362, 99⟩,
    ⟨504877, 509925, 418, 98⟩,
    ⟨509926, 515025, 350, 98⟩,
    ⟨515026, 520176, 391, 97⟩,
    ⟨520177, 525378, 380, 96⟩,
    ⟨525379, 530632, 414, 95⟩,
    ⟨530633, 535939, 386, 94⟩,
    ⟨535940, 541299, 375, 93⟩,
    ⟨541300, 546713, 384, 92⟩,
    ⟨546714, 552181, 425, 91⟩,
    ⟨552182, 557703, 377, 90⟩,
    ⟨557704, 563281, 434, 90⟩,
    ⟨563282, 568914, 384, 89⟩,
    ⟨568915, 574604, 438, 88⟩,
    ⟨574605, 580351, 436, 87⟩,
    ⟨580352, 586155, 448, 86⟩,
    ⟨586156, 592017, 425, 86⟩,
    ⟨592018, 597938, 491, 85⟩,
    ⟨597939, 603918, 471, 84⟩,
    ⟨603919, 609958, 466, 83⟩,
    ⟨609959, 616058, 480, 82⟩,
    ⟨616059, 622219, 499, 82⟩,
    ⟨622220, 628442, 414, 81⟩,
    ⟨628443, 634727, 437, 80⟩,
    ⟨634728, 641075, 446, 79⟩,
    ⟨641076, 647486, 462, 79⟩,
    ⟨647487, 653961, 490, 78⟩,
    ⟨653962, 660501, 478, 77⟩,
    ⟨660502, 667107, 511, 76⟩,
    ⟨667108, 673779, 480, 76⟩,
    ⟨673780, 680517, 543, 75⟩,
    ⟨680518, 687323, 512, 74⟩,
    ⟨687324, 694197, 493, 74⟩,
    ⟨694198, 701139, 519, 73⟩,
    ⟨701140, 708151, 546, 72⟩,
    ⟨708152, 715233, 545, 72⟩,
    ⟨715234, 722386, 510, 71⟩,
    ⟨722387, 729610, 553, 70⟩,
    ⟨729611, 736907, 513, 70⟩,
    ⟨736908, 744277, 560, 69⟩,
    ⟨744278, 751720, 525, 68⟩,
    ⟨751721, 759238, 545, 68⟩,
    ⟨759239, 766831, 555, 67⟩,
    ⟨766832, 774500, 569, 66⟩,
    ⟨774501, 782246, 617, 66⟩,
    ⟨782247, 790069, 564, 65⟩,
    ⟨790070, 797970, 587, 64⟩,
    ⟨797971, 805950, 608, 64⟩,
    ⟨805951, 814010, 600, 63⟩,
    ⟨814011, 822151, 594, 63⟩,
    ⟨822152, 830373, 608, 62⟩,
    ⟨830374, 838677, 616, 62⟩,
    ⟨838678, 847064, 582, 61⟩,
    ⟨847065, 855535, 592, 60⟩,
    ⟨855536, 864091, 611, 60⟩,
    ⟨864092, 872732, 677, 59⟩,
    ⟨872733, 881460, 623, 59⟩,
    ⟨881461, 890275, 638, 58⟩,
    ⟨890276, 899178, 625, 58⟩,
    ⟨899179, 908170, 678, 57⟩,
    ⟨908171, 917252, 644, 57⟩,
    ⟨917253, 926425, 673, 56⟩,
    ⟨926426, 935690, 664, 55⟩,
    ⟨935691, 945047, 633, 55⟩,
    ⟨945048, 954498, 699, 54⟩,
    ⟨954499, 964043, 735, 54⟩,
    ⟨964044, 973684, 691, 53⟩,
    ⟨973685, 983421, 679, 53⟩,
    ⟨983422, 993256, 716, 52⟩,
    ⟨993257, 1003189, 715, 52⟩,
    ⟨1003190, 1013221, 756, 51⟩,
    ⟨1013222, 1023354, 762, 51⟩,
    ⟨1023355, 1033588, 706, 50⟩,
    ⟨1033589, 1043924, 714, 50⟩,
    ⟨1043925, 1054364, 782, 50⟩]

def binsChunk6 : List Bin :=
  [⟨1054365, 1064908, 766, 49⟩,
    ⟨1064909, 1075558, 737, 49⟩,
    ⟨1075559, 1086314, 785, 48⟩,
    ⟨1086315, 1097178, 806, 48⟩,
    ⟨1097179, 1108150, 757, 47⟩,
    ⟨1108151, 1119232, 835, 47⟩,
    ⟨1119233, 1130425, 737, 46⟩,
    ⟨1130426, 1141730, 833, 46⟩,
    ⟨1141731, 1153148, 831, 45⟩,
    ⟨1153149, 1164680, 849, 45⟩,
    ⟨1164681, 1176327, 883, 45⟩,
    ⟨1176328, 1188091, 858, 44⟩,
    ⟨1188092, 1199972, 858, 44⟩,
    ⟨1199973, 1211972, 833, 43⟩,
    ⟨1211973, 1224092, 922, 43⟩,
    ⟨1224093, 1236333, 889, 43⟩,
    ⟨1236334, 1248697, 865, 42⟩,
    ⟨1248698, 1261184, 908, 42⟩,
    ⟨1261185, 1273796, 858, 41⟩,
    ⟨1273797, 1286534, 854, 41⟩,
    ⟨1286535, 1299400, 940, 41⟩,
    ⟨1299401, 1312395, 919, 40⟩,
    ⟨1312396, 1325519, 927, 40⟩,
    ⟨1325520, 1338775, 957, 39⟩,
    ⟨1338776, 1352163, 956, 39⟩,
    ⟨1352164, 1365685, 978, 39⟩,
    ⟨1365686, 1379342, 978, 38⟩,
    ⟨1379343, 1393136, 951, 38⟩,
    ⟨1393137, 1407068, 1019, 38⟩,
    ⟨1407069, 1421139, 954, 37⟩,
    ⟨1421140, 1435351, 1029, 37⟩,
    ⟨1435352, 1449705, 1029, 37⟩,
    ⟨1449706, 1464203, 1038, 36⟩,
    ⟨1464204, 1478846, 1055, 36⟩,
    ⟨1478847, 1493635, 1049, 36⟩,
    ⟨1493636, 1508572, 1076, 35⟩,
    ⟨1508573, 1523658, 1030, 35⟩,
    ⟨1523659, 1538895, 1087, 35⟩,
    ⟨1538896, 1554284, 1036, 34⟩,
    ⟨1554285, 1569827, 1125, 34⟩,
    ⟨1569828, 1585526, 1140, 34⟩,
    ⟨1585527, 1601382, 1067, 33⟩,
    ⟨1601383, 1617396, 1113, 33⟩,
    ⟨1617397, 1633570, 1089, 33⟩,
    ⟨1633571, 1649906, 1079, 32⟩,
    ⟨1649907, 1666406, 1184, 32⟩,
    ⟨1666407, 1683071, 1229, 32⟩,
    ⟨1683072, 1699902, 1203, 31⟩,
    ⟨1699903, 1716902, 1165, 31⟩,
    ⟨1716903, 1734072, 1164, 31⟩,
    ⟨1734073, 1751413, 1196, 30⟩,
    ⟨1751414, 1768928, 1204, 30⟩,
    ⟨1768929, 1786618, 1272, 30⟩,
    ⟨1786619, 1804485, 1251, 30⟩,
    ⟨1804486, 1822530, 1258, 29⟩,
    ⟨1822531, 1840756, 1273, 29⟩,
    ⟨1840757, 1859164, 1250, 29⟩,
    ⟨1859165, 1877756, 1296, 29⟩,
    ⟨1877757, 1896534, 1354, 28⟩,
    ⟨1896535, 1915500, 1441, 28⟩,
    ⟨1915501, 1934656, 1282, 28⟩,
    ⟨1934657, 1954003, 1392, 27⟩,
    ⟨1954004, 1973544, 1405, 27⟩,
    ⟨1973545, 1993280, 1302, 27⟩,
    ⟨1993281, 2013213, 1332, 27⟩,
    ⟨2013214, 2033346, 1435, 26⟩,
    ⟨2033347, 2053680, 1346, 26⟩,
    ⟨2053681, 2074217, 1458, 26⟩,
    ⟨2074218, 2094960, 1413, 26⟩,
    ⟨2094961, 2115910, 1404, 25⟩,
    ⟨2115911, 2137070, 1524, 25⟩,
    ⟨2137071, 2158441, 1520, 25⟩,
    ⟨2158442, 2180026, 1448, 25⟩,
    ⟨2180027, 2201827, 1425, 24⟩,
    ⟨2201828, 2223846, 1518, 24⟩,
    ⟨2223847, 2246085, 1492, 24⟩,
    ⟨2246086, 2268546, 1504, 24⟩,
    ⟨2268547, 2291232, 1512, 24⟩,
    ⟨2291233, 2314145, 1568, 23⟩,
    ⟨2314146, 2337287, 1573, 23⟩,
    ⟨2337288, 2360660, 1557, 23⟩,
    ⟨2360661, 2384267, 1618, 23⟩,
    ⟨2384268, 2408110, 1589, 22⟩,
    ⟨2408111, 2432192, 1648, 22⟩,
    ⟨2432193, 2456514, 1679, 22⟩,
    ⟨2456515, 2481080, 1637, 22⟩,
    ⟨2481081, 2505891, 1703, 22⟩,
    ⟨2505892, 2530950, 1746, 21⟩,
    ⟨2530951, 2556260, 1730, 21⟩,
    ⟨2556261, 2581823, 1727, 21⟩,
    ⟨2581824, 2607642, 1687, 21⟩,
    ⟨2607643, 2633719, 1787, 21⟩,
    ⟨2633720, 2660057, 1755, 20⟩,
    ⟨2660058, 2686658, 1782, 20⟩,
    ⟨2686659, 2713525, 1844, 20⟩,
    ⟨2713526, 2740661, 1762, 20⟩,
    ⟨2740662, 2768068, 1800, 20⟩,
    ⟨2768069, 2795749, 1977, 19⟩,
    ⟨2795750, 2823707, 1946, 19⟩,
    ⟨2823708, 2851945, 1907, 19⟩,
    ⟨2851946, 2880465, 1810, 19⟩,
    ⟨2880466, 2909270, 1887, 19⟩,
    ⟨2909271, 2938363, 1960, 18⟩,
    ⟨2938364, 2967747, 1954, 18⟩,
    ⟨2967748, 2997425, 1976, 18⟩,
    ⟨2997426, 3027400, 2000, 18⟩,
    ⟨3027401, 3057675, 2040, 18⟩,
    ⟨3057676, 3088252, 2091, 18⟩,
    ⟨3088253, 3119135, 2124, 17⟩,
    ⟨3119136, 3150327, 2135, 17⟩,
    ⟨3150328, 3181831, 2101, 17⟩,
    ⟨3181832, 3213650, 2176, 17⟩,
    ⟨3213651, 3245787, 2129, 17⟩,
    ⟨3245788, 3278245, 2188, 17⟩,
    ⟨3278246, 3311028, 2165, 16⟩,
    ⟨3311029, 3344139, 2166, 16⟩,
    ⟨3344140, 3377581, 2270, 16⟩,
    ⟨3377582, 3411357, 2307, 16⟩,
    ⟨3411358, 3445471, 2351, 16⟩,
    ⟨3445472, 3479926, 2275, 16⟩,
    ⟨3479927, 3514726, 2282, 16⟩,
    ⟨3514727, 3549874, 2297, 15⟩,
    ⟨3549875, 3585373, 2399, 15⟩,
    ⟨3585374, 3621227, 2403, 15⟩,
    ⟨3621228, 3657440, 2359, 15⟩,
    ⟨3657441, 3694015, 2399, 15⟩,
    ⟨3694016, 3730956, 2527, 15⟩,
    ⟨3730957, 3768266, 2433, 15⟩]

def binsChunk7 : List Bin :=
  [⟨3768267, 3805949, 2470, 14⟩,
    ⟨3805950, 3844009, 2509, 14⟩,
    ⟨3844010, 3882450, 2581, 14⟩,
    ⟨3882451, 3921275, 2566, 14⟩,
    ⟨3921276, 3960488, 2561, 14⟩,
    ⟨3960489, 4000093, 2568, 14⟩,
    ⟨4000094, 4040094, 2604, 14⟩,
    ⟨4040095, 4080495, 2725, 13⟩,
    ⟨4080496, 4121300, 2581, 13⟩,
    ⟨4121301, 4162514, 2685, 13⟩,
    ⟨4162515, 4204140, 2615, 13⟩,
    ⟨4204141, 4246182, 2654, 13⟩,
    ⟨4246183, 4288644, 2749, 13⟩,
    ⟨4288645, 4331531, 2807, 13⟩,
    ⟨4331532, 4374847, 2850, 13⟩,
    ⟨4374848, 4418596, 2913, 12⟩,
    ⟨4418597, 4462782, 2898, 12⟩,
    ⟨4462783, 4507410, 2934, 12⟩,
    ⟨4507411, 4552485, 2864, 12⟩,
    ⟨4552486, 4598010, 3048, 12⟩,
    ⟨4598011, 4643991, 2922, 12⟩,
    ⟨4643992, 4690431, 2986, 12⟩,
    ⟨4690432, 4737336, 3058, 12⟩,
    ⟨4737337, 4784710, 2986, 11⟩,
    ⟨4784711, 4832558, 3098, 11⟩,
    ⟨4832559, 4880884, 3118, 11⟩,
    ⟨4880885, 4929693, 3203, 11⟩,
    ⟨4929694, 4978990, 3210, 11⟩,
    ⟨4978991, 5028780, 1355, 11⟩]

def binsT14 : List Bin := binsChunk0 ++ binsChunk1 ++ binsChunk2 ++ binsChunk3 ++ binsChunk4 ++ binsChunk5 ++ binsChunk6 ++ binsChunk7


theorem binsT14_props : ∀ b ∈ binsT14,
    2 ≤ b.lo ∧ b.lo ≤ b.hi ∧ b.hi < 8388608 ∧ 0 ≤ b.coeff := by
  decide +kernel

theorem coeff_chunk0 : ∀ b ∈ binsChunk0,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk0 : binAgg binsChunk0 = 15896879 := by decide +kernel

theorem coeff_chunk1 : ∀ b ∈ binsChunk1,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk1 : binAgg binsChunk1 = 5395188 := by decide +kernel

theorem coeff_chunk2 : ∀ b ∈ binsChunk2,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk2 : binAgg binsChunk2 = 5045342 := by decide +kernel

theorem coeff_chunk3 : ∀ b ∈ binsChunk3,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk3 : binAgg binsChunk3 = 4868374 := by decide +kernel

theorem coeff_chunk4 : ∀ b ∈ binsChunk4,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk4 : binAgg binsChunk4 = 4932562 := by decide +kernel

theorem coeff_chunk5 : ∀ b ∈ binsChunk5,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk5 : binAgg binsChunk5 = 4808483 := by decide +kernel

theorem coeff_chunk6 : ∀ b ∈ binsChunk6,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk6 : binAgg binsChunk6 = 4699131 := by decide +kernel

theorem coeff_chunk7 : ∀ b ∈ binsChunk7,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) := by
  decide +kernel

theorem binAgg_chunk7 : binAgg binsChunk7 = 1001830 := by decide +kernel



theorem coeff_le_of_mem : ∀ b ∈ binsT14,
    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * fMin23 b.hi /
      ((b.hi : ℚ) + 1) := by
  intro b hb
  unfold binsT14 at hb
  simp only [List.mem_append] at hb
  rcases hb with (h | h | h | h | h | h | h | h)
  · exact coeff_chunk0 b h
  · exact coeff_chunk1 b h
  · exact coeff_chunk2 b h
  · exact coeff_chunk3 b h
  · exact coeff_chunk4 b h
  · exact coeff_chunk5 b h
  · exact coeff_chunk6 b h
  · exact coeff_chunk7 b h

theorem binAgg_binsT14 : binAgg binsT14 = 46647789 := by
  unfold binsT14
  rw [binAgg_append, binAgg_append, binAgg_append, binAgg_append,
    binAgg_append, binAgg_append, binAgg_append,
    binAgg_chunk0, binAgg_chunk1, binAgg_chunk2, binAgg_chunk3,
    binAgg_chunk4, binAgg_chunk5, binAgg_chunk6, binAgg_chunk7]
  norm_num

theorem numeric_margin_t14 :
    48244128 < binAgg binsT14 + 2322740 := by
  rw [binAgg_binsT14]
  norm_num

/-! ### hTerm discharged (given bin assignment) -/

/-- Pointwise hTerm for a witness of norm p, multiplicity mult,
    assigned to bin b with lo <= p <= hi: coeff * mult is below
    the scaled exact term.  Uses coeff_le_of_mem (finite check),
    logLB23_mono, fMin23_anti, 1/(hi+1) <= 1/(p+1). -/
theorem hTerm_of_bin {b : Bin} (hb : b ∈ binsT14) {p mult : ℕ}
    (hlo : b.lo ≤ p) (hhi : p ≤ b.hi) (hp2 : 2 ≤ p) :
    (b.coeff : ℚ) * (mult : ℚ) ≤ 1048576 * term23 p mult := by
  obtain ⟨hlo2, _, hhi23, hcoeff⟩ := binsT14_props b hb
  have hcoeffQ : (0 : ℚ) ≤ (b.coeff : ℚ) := by exact_mod_cast hcoeff
  have hlog : logLB23 b.lo ≤ logLB23 p :=
    logLB23_mono hlo2 hlo (by omega)
  have hfmin : fMin23 b.hi ≤ fMin23 p :=
    fMin23_anti hp2 hhi hhi23
  have hnum : 4 * logLB23 b.lo * fMin23 b.hi ≤
      4 * logLB23 p * fMin23 p := by
    apply mul_le_mul _ hfmin (fMin23_nonneg _)
    · exact mul_le_mul_of_nonneg_left hlog (by norm_num)
    · exact mul_nonneg (by norm_num) (logLB23_nonneg _)
  have hnum_nn : (0 : ℚ) ≤ 4 * logLB23 b.lo * fMin23 b.hi :=
    mul_nonneg (mul_nonneg (by norm_num) (logLB23_nonneg _))
      (fMin23_nonneg _)
  have hdiv : 4 * logLB23 b.lo * fMin23 b.hi / ((b.hi : ℚ) + 1) ≤
      4 * logLB23 p * fMin23 p / ((p : ℚ) + 1) := by
    apply le_trans (div_le_div_of_nonneg_left hnum_nn
      (by positivity : (0 : ℚ) < (p : ℚ) + 1) _)
    · exact (div_le_div_right (by positivity :
        (0 : ℚ) < (p : ℚ) + 1)).mpr hnum
    · have hhiQ : (p : ℚ) ≤ (b.hi : ℚ) := by exact_mod_cast hhi
      linarith
  have hcoeff_le := coeff_le_of_mem b hb
  have hstep : (b.coeff : ℚ) ≤
      1048576 * (4 * logLB23 p * fMin23 p / ((p : ℚ) + 1)) := by
    apply le_trans hcoeff_le
    have heq : 1048576 * 4 * logLB23 b.lo * fMin23 b.hi /
          ((b.hi : ℚ) + 1) =
        1048576 * (4 * logLB23 b.lo * fMin23 b.hi /
          ((b.hi : ℚ) + 1)) := by ring
    rw [heq]
    exact mul_le_mul_of_nonneg_left hdiv (by norm_num)
  have hmult : (b.coeff : ℚ) * (mult : ℚ) ≤
      (1048576 * (4 * logLB23 p * fMin23 p / ((p : ℚ) + 1))) *
        (mult : ℚ) :=
    mul_le_mul_of_nonneg_right hstep (Nat.cast_nonneg _)
  apply le_trans hmult
  unfold term23
  apply le_of_eq
  ring

/-- Generic FP soundness (lane124_7 coeff_sum_le, verbatim). -/
theorem coeff_sum_le {α : Type*} (l : List α) (term : α → ℚ)
    (c : α → ℤ) (h : ∀ w ∈ l, (c w : ℚ) ≤ 1048576 * term w) :
    ((l.foldl (fun a w => a + c w) 0 : ℤ) : ℚ) ≤
      1048576 * l.foldl (fun a w => a + term w) 0 := by
  have key : ∀ (l : List α) (accI : ℤ) (accQ : ℚ),
      (∀ w ∈ l, (c w : ℚ) ≤ 1048576 * term w) →
      (accI : ℚ) ≤ 1048576 * accQ →
      ((l.foldl (fun a w => a + c w) accI : ℤ) : ℚ) ≤
        1048576 * l.foldl (fun a w => a + term w) accQ := by
    intro l
    induction l with
    | nil => intro accI accQ _ hacc; simpa using hacc
    | cons w l ih =>
      intro accI accQ hmem hacc
      simp only [List.foldl_cons]
      apply ih
      · intro x hx
        exact hmem x (List.mem_cons_of_mem w hx)
      · have hw := hmem w (by simp)
        have hexp : 1048576 * (accQ + term w) =
            1048576 * accQ + 1048576 * term w := by ring
        rw [hexp]
        push_cast
        linarith
  exact key l 0 0 h (by simp)

/-- hTerm for an assigned principal list.  Remaining content is
    the assignment identification itself (binOf/pOf/multOf
    against the actual witness list), named in the .md. -/
theorem hTerm_t14_of_assign {α : Type*} (principal : List α)
    (binOf : α → Bin) (pOf multOf : α → ℕ)
    (hassign : ∀ w ∈ principal, binOf w ∈ binsT14 ∧
      (binOf w).lo ≤ pOf w ∧ pOf w ≤ (binOf w).hi ∧ 2 ≤ pOf w) :
    ∀ w ∈ principal,
      (((binOf w).coeff * (multOf w : ℤ) : ℤ) : ℚ) ≤
        1048576 * term23 (pOf w) (multOf w) := by
  intro w hw
  obtain ⟨hb, hlo, hhi, hp2⟩ := hassign w hw
  push_cast
  exact hTerm_of_bin hb hlo hhi hp2

/-! ### Quantified hMargin and consumption (lane127_7 shape) -/

/-- Quantified margin at t14 from assignment + hAgg alone:
    hTerm/hS/hCeil/binAgg are discharged above.  hAgg is the
    sole remaining finite hypothesis: bin counts equal the
    principal multiplicities, as a fold identity. -/
theorem quantified_margin_t14 {α : Type*} (principal : List α)
    (binOf : α → Bin) (pOf multOf : α → ℕ)
    (hassign : ∀ w ∈ principal, binOf w ∈ binsT14 ∧
      (binOf w).lo ≤ pOf w ∧ pOf w ≤ (binOf w).hi ∧ 2 ≤ pOf w)
    (hAgg : principal.foldl
        (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
      binAgg binsT14) :
    ceilingT14 + 726401 / 1048576 ≤
      principal.foldl (fun a w => a + term23 (pOf w) (multOf w)) 0 +
        sSum23 := by
  have hW := coeff_sum_le principal
    (fun w => term23 (pOf w) (multOf w))
    (fun w => (binOf w).coeff * (multOf w : ℤ))
    (hTerm_t14_of_assign principal binOf pOf multOf hassign)
  rw [hAgg, binAgg_binsT14] at hW
  have hS := hS_t14
  have hCeil := hCeil_t14.1
  by_contra hcon
  push_neg at hcon
  have hmul := mul_lt_mul_of_pos_left hcon
    (show (0 : ℚ) < 1048576 by norm_num)
  have hexp : 1048576 * (principal.foldl
        (fun a w => a + term23 (pOf w) (multOf w)) 0 + sSum23) =
      1048576 * principal.foldl
          (fun a w => a + term23 (pOf w) (multOf w)) 0 +
        1048576 * sSum23 := by ring
  rw [hexp] at hmul
  have hexp2 : 1048576 * (ceilingT14 + 726401 / 1048576) =
      1048576 * ceilingT14 + 726401 := by ring
  rw [hexp2] at hmul
  push_cast at hW
  linarith

/-- lane127_7 quantified consumption at B=5, over ℚ: margin
    726401/1048576 absorbs ceiling-side error eps below it.
    l5/m1/r4eps are the linkage fields (m1 = BDF08 journal
    gate, not decided here). -/
theorem delta_le_5_t14_of_assign {α : Type*} {deltaClass : ℕ}
    {P A eps : ℚ} (principal : List α)
    (binOf : α → Bin) (pOf multOf : α → ℕ)
    (hassign : ∀ w ∈ principal, binOf w ∈ binsT14 ∧
      (binOf w).lo ≤ pOf w ∧ pOf w ≤ (binOf w).hi ∧ 2 ≤ pOf w)
    (hAgg : principal.foldl
        (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
      binAgg binsT14)
    (l5 : 5 < deltaClass →
      principal.foldl (fun a w => a + term23 (pOf w) (multOf w)) 0 +
        sSum23 ≤ P)
    (m1 : 5 < deltaClass → P ≤ A)
    (r4eps : 5 < deltaClass → A ≤ ceilingT14 + eps)
    (heps : eps < 726401 / 1048576) :
    deltaClass ≤ 5 := by
  have hMargin := quantified_margin_t14 principal binOf pOf multOf
    hassign hAgg
  by_contra hgt
  push_neg at hgt
  have hle : principal.foldl
        (fun a w => a + term23 (pOf w) (multOf w)) 0 + sSum23 ≤
      ceilingT14 + eps :=
    le_trans (l5 hgt) (le_trans (m1 hgt) (r4eps hgt))
  linarith

end Lane128T14

#print axioms Lane128T14.hS_t14
#print axioms Lane128T14.hCeil_t14
#print axioms Lane128T14.coeff_le_of_mem
#print axioms Lane128T14.binAgg_binsT14
#print axioms Lane128T14.hTerm_of_bin
#print axioms Lane128T14.quantified_margin_t14
#print axioms Lane128T14.delta_le_5_t14_of_assign
#eval IO.println "RESULT lane128_7_t14 binAgg=46647789 S_fp=2322740 C_fp=48244128 bin_scaled_margin=726401 hS=1 hCeil=1 hTerm=assign hAgg=owed delta_paid=0 closes=0"
