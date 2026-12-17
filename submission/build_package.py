#!/usr/bin/env python3
"""Assemble reduction submission files from checked scratch pieces.
Mechanical transform only: strip import/#print, def -> private def,
keep scratch namespaces nested inside the OMA reduction namespace.
Glue (H defs, main, normalization) is written out below."""
import re, pathlib
ROOT = pathlib.Path.home() / "workspace/goormaghtigh"
OUT = ROOT / "submission"
CHK = OUT / "check"
CHK.mkdir(exist_ok=True)

def scratch(name):
    lines = (ROOT / f"{name}.lean").read_text().splitlines()
    out = []
    for l in lines:
        if l.startswith("import Mathlib"):
            continue
        if l.startswith("#print axioms"):
            continue
        l = re.sub(r"^noncomputable def ", "private noncomputable def ", l)
        l = re.sub(r"^def ", "private def ", l)
        out.append(l)
    # drop leading blank lines
    while out and not out[0].strip():
        out.pop(0)
    return "\n".join(out).rstrip() + "\n"

def tree_block(fname, start, end, prefix_repunit=True):
    lines = (ROOT / "lab/tree" / fname).read_text().splitlines()
    block = "\n".join(lines[start-1:end])
    if prefix_repunit:
        block = re.sub(r"(?<![\w.])repunit(?![\w])", "Goormaghtigh.repunit", block)
        block = block.replace("unfold Goormaghtigh.repunit", "unfold Goormaghtigh.repunit")
        block = block.replace("simp [Goormaghtigh.repunit]", "simp [Goormaghtigh.repunit]")
    return block + "\n"

# ---------- File 1: H3 fencepost + gap-two, parent R1.H3, file R2 ----------
norm = tree_block("R1.H3.R1.lean", 33, 131)
file1_glue = r'''
/-- Even-repunit branch, strengthened: the fencepost lengths `m = 2*n - 1`
    and the gap-two bases `y = x + 2` are discharged in `main`. -/
def H1 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → Odd x → Odd y →
    4 ≤ n → n < m → 6 ≤ m → Even m → Even n →
    (x + 1) ∣ Goormaghtigh.repunit x m → (y + 1) ∣ Goormaghtigh.repunit y n →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    m ≠ 2 * n - 1 → y ≠ x + 2 →
    False

/-- Odd-repunit Mersenne branch, strengthened by `m ≠ 2*n - 1`. -/
def H2 : Prop :=
  ∀ y m n : ℕ, 3 ≤ y → 4 ≤ n → n < m →
    (Odd y → Odd n) →
    (y - 1) * (2 ^ m - 1) = y ^ n - 1 →
    2 ^ m - 1 = Goormaghtigh.repunit y n →
    m ≠ 2 * n - 1 →
    False

/-- General odd-repunit branch, strengthened: fencepost lengths and the
    gap-two even-even pattern are discharged in `main`. -/
def H3 : Prop :=
  ∀ x y m n : ℕ, 3 ≤ x → x < y → 4 ≤ n → n < m →
    (Odd x → Odd m) → (Odd y → Odd n) →
    (Goormaghtigh.repunit x m).Coprime (x * y) →
    x ^ (m - 1) < y ^ n → y ^ (n - 1) < x ^ m →
    (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    m ≠ 2 * n - 1 →
    ¬ (y = x + 2 ∧ Even m ∧ Even n ∧ Odd x) →
    False

theorem gap_two_dispatch {x y m n : ℕ} (hx3 : 3 ≤ x) (hyx : y = x + 2)
    (hm : Even m) (hn : Even n) (hxodd : Odd x) (hm4 : 4 ≤ m) (hn4 : 4 ≤ n)
    (heq : Goormaghtigh.repunit x m = Goormaghtigh.repunit y n) : False := by
  obtain ⟨t, ht⟩ := hxodd
  obtain ⟨a, ha⟩ := hm
  obtain ⟨b, hb⟩ := hn
  have ht1 : 1 ≤ t := by omega
  have ha1 : 1 ≤ a := by omega
  have hb1 : 1 ≤ b := by omega
  have hne := GoormaghtighGapTwo.gap_two_even_even (t := t) (a := b) (b := a)
    ht1 hb1 ha1
  apply hne
  have e1 : GoormaghtighGapTwo.repunit (2 * t + 3) (2 * b)
      = Goormaghtigh.repunit y n := by
    congr 1 <;> omega
  have e2 : GoormaghtighGapTwo.repunit (2 * t + 1) (2 * a)
      = Goormaghtigh.repunit x m := by
    congr 1 <;> omega
  rw [e1, e2]
  exact heq.symm

theorem main_ordered (hEven : H1) (hBase2 : H2) (hOddGen : H3)
    {x y m n : ℕ} (hx : 2 ≤ x) (hxy : x < y) (hm : 4 ≤ m) (hn : 4 ≤ n)
    (heq : Goormaghtigh.repunit x m = Goormaghtigh.repunit y n) : False := by
  have hy : 3 ≤ y := by omega
  have hnm : n < m := by
    by_contra hge
    have hmn : m ≤ n := by omega
    have h1 : Goormaghtigh.repunit x m < Goormaghtigh.repunit y m :=
      repunit_strictMono_base (by omega) hxy
    have h2 : Goormaghtigh.repunit y m ≤ Goormaghtigh.repunit y n :=
      repunit_mono_digits hmn
    omega
  have hfence : m ≠ 2 * n - 1 := by
    intro hfm
    have hne := GoormaghtighFencepost.fencepost_n (n := n) (x := x) (y := y)
      hn hx (by omega)
    apply hne
    have e1 : GoormaghtighFencepost.repunit y n = Goormaghtigh.repunit y n := rfl
    have e2 : GoormaghtighFencepost.repunit x (2 * n - 1)
        = Goormaghtigh.repunit x m := by subst hfm; rfl
    rw [e1, e2, heq]
  have hgx := repunit_geom (n := m) hx
  have hgy := repunit_geom (n := n) (by omega : 2 ≤ y)
  have hgeom : (y - 1) * (x ^ m - 1) = (x - 1) * (y ^ n - 1) := by
    have hxm : 1 ≤ x ^ m := one_le_pow₀ (by omega)
    have hyn : 1 ≤ y ^ n := one_le_pow₀ (by omega)
    have h1 : (y - 1) * ((x - 1) * Goormaghtigh.repunit x m)
        = (x - 1) * ((y - 1) * Goormaghtigh.repunit y n) := by
      rw [heq]; ring
    have h2 : (x - 1) * Goormaghtigh.repunit x m = x ^ m - 1 := by omega
    have h3 : (y - 1) * Goormaghtigh.repunit y n = y ^ n - 1 := by omega
    rwa [h2, h3] at h1
  have hcop : (Goormaghtigh.repunit x m).Coprime (x * y) :=
    (repunit_coprime_base (by omega : 1 ≤ m)).mul_right
      (heq ▸ repunit_coprime_base (by omega : 1 ≤ n))
  have hxm_lt : x ^ (m - 1) < y ^ n :=
    lt_trans (repunit_gt_pow_pred (by omega)) (heq ▸ repunit_lt_pow (by omega))
  have hyn_lt : y ^ (n - 1) < x ^ m :=
    lt_trans (repunit_gt_pow_pred (by omega)) (heq.symm ▸ repunit_lt_pow hx)
  by_cases hpar : Goormaghtigh.repunit x m % 2 = 0
  · have hx_odd : Odd x := by
      rcases Nat.even_or_odd x with hex | hox
      · exfalso; have := repunit_mod_two_of_even_base hex (by omega : 1 ≤ m); omega
      · exact hox
    have hy_odd : Odd y := by
      rcases Nat.even_or_odd y with hey | hoy
      · exfalso; have := repunit_mod_two_of_even_base hey (by omega : 1 ≤ n); omega
      · exact hoy
    have hm_even : Even m := by
      have := repunit_mod_two_of_odd_base (n := m) hx_odd
      exact Nat.even_iff.mpr (by omega)
    have hn_even : Even n := by
      have := repunit_mod_two_of_odd_base (n := n) hy_odd
      exact Nat.even_iff.mpr (by omega)
    have hx3 : 3 ≤ x := by obtain ⟨k, rfl⟩ := hx_odd; omega
    have hm6 : 6 ≤ m := by
      obtain ⟨k, rfl⟩ := hm_even; obtain ⟨j, rfl⟩ := hn_even; omega
    have hdx : (x + 1) ∣ Goormaghtigh.repunit x m := by
      obtain ⟨k, rfl⟩ := hm_even; rw [← two_mul]; exact add_one_dvd_repunit_even
    have hdy : (y + 1) ∣ Goormaghtigh.repunit y n := by
      obtain ⟨k, rfl⟩ := hn_even; rw [← two_mul]; exact add_one_dvd_repunit_even
    by_cases hgap : y = x + 2
    · exact gap_two_dispatch hx3 hgap hm_even hn_even hx_odd hm hn heq
    · exact hEven x y m n hx3 hxy hx_odd hy_odd hn hnm hm6 hm_even hn_even
        hdx hdy hgeom heq hfence hgap
  · have hpar1 : Goormaghtigh.repunit x m % 2 = 1 := by omega
    have hox_imp : Odd x → Odd m := fun hox => by
      have := repunit_mod_two_of_odd_base (n := m) hox
      exact Nat.odd_iff.mpr (by omega)
    have hoy_imp : Odd y → Odd n := fun hoy => by
      have := repunit_mod_two_of_odd_base (n := n) hoy
      exact Nat.odd_iff.mpr (by omega)
    by_cases hx2 : x = 2
    · subst hx2
      have h2m : Goormaghtigh.repunit 2 m = 2 ^ m - 1 := by omega
      have hgeom2 : (y - 1) * (2 ^ m - 1) = y ^ n - 1 := by simpa using hgeom
      exact hBase2 y m n hy hn hnm hoy_imp hgeom2 (h2m ▸ heq) hfence
    · by_cases hpat : y = x + 2 ∧ Even m ∧ Even n ∧ Odd x
      · exact gap_two_dispatch (by omega) hpat.1 hpat.2.1 hpat.2.2.1
          hpat.2.2.2 hm hn heq
      · exact hOddGen x y m n (by omega) hxy hn hnm hox_imp hoy_imp hcop
          hxm_lt hyn_lt hgeom heq hfence hpat

theorem main : H1 → H2 → H3 → OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H3 := by
  intro hEven hBase2 hOddGen x y m n hx hy hxy hm hn heq
  exfalso
  rcases lt_or_gt_of_ne hxy with hlt | hgt
  · exact main_ordered hEven hBase2 hOddGen hx hlt hm hn heq
  · exact main_ordered hEven hBase2 hOddGen hy hgt hn hm heq.symm

'''

header1 = """import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1
import Mathlib

-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H3
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- Competing reduction of H3 (both representations at least four digits).
-- The three leaves are the branch leaves of R1.H3.R1 (normalization adapted
-- from that file, credit @galkatz373), strengthened by two proved infinite
-- exclusions discharged in main:
--   * Fencepost family: repunit y n = repunit x (2*n - 1) has no solutions
--     for n at least 4, x, y at least 2. This removes the length pairs
--     (4,7), (5,9), (6,11), ... from every branch.
--   * Gap-two even-even: odd bases differing by 2 with even lengths have
--     no equal repunits. This removes y = x + 2 from the even branch and
--     the corresponding pattern from the general branch.
-- The leaves remain wide open. No existing leaf is closed by this file;
-- odd-odd gap-two is not proved here.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2

open Finset

"""
file1 = header1 + scratch("fencepost") + "\n" + scratch("gap2") + "\n" + norm + file1_glue \
    + "end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2\n"

# ---------- File 2: Le-split, parent R1.H1.R2.H2, file R1 ----------
header2 = """import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2
import Mathlib

-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R1
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- The parent step is the general odd-exponent case 3 at most y, y < x,
-- 5 at most n odd, x^2 + x + 1 = repunit y n. This reduction isolates the
-- exact missing ingredient of the Yuan (2005) / He (2009) route: Le's
-- lemma (Le, J. Reine Angew. Math. 543 (2002), 187-192, as quoted in
-- He 2009, Lemma 4), split into its two conclusions as leaves H1 and H2.
-- Both leaves are known mathematics in the literature; their proof text
-- was not obtained and they are NOT proved here. Everything else is
-- proved in this file: the Pell congruence descent giving y divides x
-- or y divides x + 1 elementarily, which with H1 and H2 leaves no
-- solutions. No leaf is closed unconditionally by this file.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1

"""
file2_glue = r'''
/-- Le's lemma, first conclusion: an exceptional solution has
    `1 < Nat.gcd x y`. Literature-proved (Le 2002 via Yuan 2005);
    not proved in this file. -/
def H1 : Prop :=
  ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y (2 * k + 1) →
    1 < Nat.gcd x y

/-- Le's lemma, second conclusion: an exceptional solution has
    `¬ y ∣ x`. Literature-proved (Le 2002 via Yuan 2005);
    not proved in this file. -/
def H2 : Prop :=
  ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y (2 * k + 1) →
    ¬ y ∣ x

theorem main : H1 → H2 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2 := by
  intro h1 h2 x y n hy hyx hn hodd _hdvd heq
  exfalso
  obtain ⟨k, hk⟩ := hodd
  have hk2 : 2 ≤ k := by omega
  have hn_eq : n = 2 * k + 1 := by omega
  have heq' : GoormaghtighPell.repunit x 3
      = GoormaghtighPell.repunit y (2 * k + 1) := by
    have e1 : GoormaghtighPell.repunit x 3 = x ^ 2 + x + 1 := by
      simp [GoormaghtighPell.repunit, Finset.sum_range_succ]
      ring
    have e2 : GoormaghtighPell.repunit y (2 * k + 1)
        = Goormaghtigh.repunit y (2 * k + 1) := rfl
    rw [e1, e2, ← hn_eq]
    exact heq
  have hle : ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
      GoormaghtighPell.repunit x 3 = GoormaghtighPell.repunit y (2 * k + 1) →
      1 < Nat.gcd x y ∧ ¬ y ∣ x := by
    intro x' y' k' hy' hyx' hk' heq''
    have e1 : GoormaghtighPell.repunit x' 3 = x' ^ 2 + x' + 1 := by
      simp [GoormaghtighPell.repunit, Finset.sum_range_succ]
      ring
    have e2 : GoormaghtighPell.repunit y' (2 * k' + 1)
        = Goormaghtigh.repunit y' (2 * k' + 1) := rfl
    rw [e1, e2] at heq''
    exact ⟨h1 x' y' k' hy' hyx' hk' heq'', h2 x' y' k' hy' hyx' hk' heq''⟩
  exact GoormaghtighPell.no_solution_of_le hle hy hyx hk2 heq'

'''
file2 = header2 + scratch("pell1") + file2_glue \
    + "end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1\n"

# ---------- File 3: Runge n-split, parent R1.H1.R2.H2, file R2 ----------
header3 = """import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2
import Mathlib

-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R2
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- Competing reduction of the general odd-exponent step. The lengths
-- n in {5, 7, 9, 11, 13} are discharged in main: (3,5) forces the
-- length-5 base to be 2, contradicting 3 at most y; (3,7), (3,9) and
-- (3,11) have no solutions; (3,13) forces the length-13 base to be 2,
-- again contradicting 3 at most y. The (3,9), (3,11), (3,13) cases use
-- a uniform Runge squeeze at length 3 (per-k ceiling x at most
-- 2^(2k-1) for length 2k+1; no bound uniform in k is asserted) plus
-- finite kernel checks. These fixed-length results are
-- literature-covered (Yuan 2005) and Lean-new here. The residue
-- n at least 15, where the difficulty lives, is split into the two
-- leaves by n mod 4. No leaf is closed by this file.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2

"""
file3_glue = r'''
/-- Residue `n ≥ 15`, `n % 4 = 1`, of the general odd-exponent case. -/
def H1 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 15 ≤ n → Odd n → n % 4 = 1 →
    y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

/-- Residue `n ≥ 15`, `n % 4 = 3`, of the general odd-exponent case. -/
def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 15 ≤ n → Odd n → n % 4 = 3 →
    y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

theorem main : H1 → H2 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2 := by
  intro h1 h2 x y n hy hyx hn hodd hdvd heq
  by_cases hn15 : 15 ≤ n
  · have hmod : n % 4 = 1 ∨ n % 4 = 3 := by
      obtain ⟨k, hk⟩ := hodd
      omega
    rcases hmod with h | h
    · exact h1 x y n hy hyx hn15 hodd h hdvd heq
    · exact h2 x y n hy hyx hn15 hodd h hdvd heq
  · exfalso
    have hx : 2 ≤ x := by omega
    have hy2 : 2 ≤ y := by omega
    have hcases : n = 5 ∨ n = 7 ∨ n = 9 ∨ n = 11 ∨ n = 13 := by
      obtain ⟨k, hk⟩ := hodd
      omega
    rcases hcases with rfl | rfl | rfl | rfl | rfl
    · have heq' : GoormaghtighChunk1.repunit y 5
          = GoormaghtighChunk1.repunit x 3 := by
        have e1 : GoormaghtighChunk1.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighChunk1.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighChunk1.repunit y 5
            = Goormaghtigh.repunit y 5 := rfl
        rw [e1, e2]
        exact heq.symm
      have h := GoormaghtighChunk1.case35 y x hy2 hx heq'
      omega
    · have heq' : GoormaghtighChunk1.repunit y 7
          = GoormaghtighChunk1.repunit x 3 := by
        have e1 : GoormaghtighChunk1.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighChunk1.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighChunk1.repunit y 7
            = Goormaghtigh.repunit y 7 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighChunk1.case37 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 9
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 9
            = Goormaghtigh.repunit y 9 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighRunge.case39 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 11
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 11
            = Goormaghtigh.repunit y 11 := rfl
        rw [e1, e2]
        exact heq.symm
      exact GoormaghtighRunge.case311 y x hy2 hx heq'
    · have heq' : GoormaghtighRunge.repunit y 13
          = GoormaghtighRunge.repunit x 3 := by
        have e1 : GoormaghtighRunge.repunit x 3 = x ^ 2 + x + 1 := by
          simp [GoormaghtighRunge.repunit, Finset.sum_range_succ]
          ring
        have e2 : GoormaghtighRunge.repunit y 13
            = Goormaghtigh.repunit y 13 := rfl
        rw [e1, e2]
        exact heq.symm
      have h := GoormaghtighRunge.case313 y x hy2 hx heq'
      omega

'''
file3 = header3 + scratch("chunk1") + "\n" + scratch("runge2").replace("coeff_monomial_apply", "coeff_monomial") + file3_glue \
    + "end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2\n"

files = {
 "Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean": file1,
 "Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R1.lean": file2,
 "Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R2.lean": file3,
}
for name, text in files.items():
    (OUT / name).write_text(text)
    print(name, len(text.splitlines()), "lines")

# ---------- check stubs (submission pin, parent H stubbed verbatim) ----------
stub_common = """import Mathlib

namespace Goormaghtigh

def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

end Goormaghtigh

"""
stub1 = stub_common + """namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1

def H3 : Prop :=
  ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 4 ≤ m → 4 ≤ n →
    Goormaghtigh.repunit x m = Goormaghtigh.repunit y n →
    Goormaghtigh.repunit x m = 31 ∨ Goormaghtigh.repunit x m = 8191

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1

"""
stub23 = stub_common + """namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2

def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2

"""
def check_version(text, stub, ns):
    body = "\n".join(l for l in text.splitlines()
                     if not l.startswith("import "))
    return stub + body + f"\n#print axioms {ns}.main\n"

(CHK / "check1.lean").write_text(check_version(
    file1, stub1, "OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H3_R2"))
(CHK / "check2.lean").write_text(check_version(
    file2, stub23, "OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1"))
(CHK / "check3.lean").write_text(check_version(
    file3, stub23, "OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R2"))
print("check stubs written")
