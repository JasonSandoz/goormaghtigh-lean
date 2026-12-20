-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended final name:
-- h2_coleman_exact3_bridge.lean. Main agent checks serially.
-- Design: drafts/wall2_coleman_bridge_design.md, layers A/B/C.
-- Nothing here closes C7, C13, C19, Branch B, or R1.H2: the
-- three labelled fields C1, C2, C3 in ColemanBridgeCert are the
-- remaining Jacobian / Coleman / reduction theory, stated against
-- concrete matrices, series coefficients, and a supplied disk
-- assignment. Layers A and B are finite data and proved
-- elementary lemmas. No external Coleman data is in this file.
--
-- Curve C_t : x^2 + x = y^(2t-1) + ... + y, genus g = t - 1,
-- differential basis omega_i = y^i dy / (2x + 1), i < g.
-- Exact-3 disks at p = 2, in (y, x) order: infinity, (0, 0),
-- (0, -1), matching ct_padic2_chabauty_exact3.lean
-- ct_mod2_exact_three. Endgame solutions have y % 36 = 20, so
-- y is even and nonzero and only the two affine disks occur;
-- C3 records that reduction identification for the supplied
-- diskOf assignment rather than pretending it is proved here.
--
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity

namespace GoormaghtighH2ColemanBridge

/-- Local repunit, matching Goormaghtigh.repunit and h2_c7_certs. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- A putative Branch B endgame solution, t in {7, 13, 19}. -/
structure CurveSol (t : ℕ) where
  x : ℕ
  y : ℕ
  ht : t = 7 ∨ t = 13 ∨ t = 19
  hy : 2000 < y
  hmod : y % 36 = 20
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

/-- The three Exact-3 residue disks at p = 2. -/
inductive Exact3Disk
  | infinity
  | zeroZero
  | zeroNegOne
  deriving DecidableEq

/-! ## Layer A: finite scaled-integer data

All entries are integers; denominators are the explicit scale
and precision fields. Shape, determinant, orthogonality, and
leading-coefficient fields are finite checks on instantiation,
in the decide +kernel style of the t = 3 and t = 4 files. -/

/-- Entry of a list-of-rows matrix, default 0 off the end.
Shape fields below pin every entry that is ever used. -/
def entry (rows : List (List ℤ)) (r c : ℕ) : ℤ :=
  (rows.getD r []).getD c 0

/-- Determinant of the 2 by 2 minor in rows 0, 1 at columns
cols.1, cols.2. Hand-rolled so kernel checking stays cheap. -/
def det2 (rows : List (List ℤ)) (cols : ℕ × ℕ) : ℤ :=
  entry rows 0 cols.1 * entry rows 1 cols.2
    - entry rows 0 cols.2 * entry rows 1 cols.1

/-- Dot product of scaled-integer rows, recursive so that
concrete instances reduce in the kernel. -/
def dot : List ℤ → List ℤ → ℤ
  | [], _ => 0
  | _, [] => 0
  | a :: as, b :: bs => a * b + dot as bs

/-- Evaluate a truncated coefficient list at an integer local
parameter: coeffs[n] is the coefficient of u^n. Recursive form
makes the c0 + c1 * u + u^2 * K decomposition elementary. -/
def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, u => c + u * evalCoeffs cs u

/-- Layer A sanity: the finite definitions compute as claimed. -/
theorem det2_example :
    det2 [[1, 2], [3, 5]] (0, 1) = -1 := by decide +kernel

theorem dot_example : dot [1, 2, 3] [4, 5, 6] = 32 := by
  decide +kernel

/-- Annihilating-differential rows, scaled by scale: row r
represents sum_i rows[r][i] * omega_i / scale. Independence is
certified by one named minor, not by a rank computation. -/
structure AnnihilatorCert (g rank : ℕ) where
  scale : ℕ
  scale_pos : 0 < scale
  rows : List (List ℤ)
  rows_length : ∀ row ∈ rows, row.length = g
  /-- Exact-3 needs two independent annihilators; rank + 2 ≤ g
  is the hypothesis that supplies them. -/
  rows_card : rank + 2 ≤ g → 2 ≤ rows.length
  minorCols : ℕ × ℕ
  minorCols_lt : minorCols.1 < g ∧ minorCols.2 < g
    ∧ minorCols.1 ≠ minorCols.2
  minorDet_ne : det2 rows minorCols ≠ 0

/-- Coleman log matrix of supplied Mordell-Weil generators,
scaled by 2^prec, with the orthogonality check against the
annihilator rows it is parametrised by. Orthogonality alone
proves nothing: C1 ties logMatrix to true Coleman logs, and
error_budget_forces_zero below is the forcing arithmetic. -/
structure ColemanLogCert (g : ℕ) (annihilatorRows : List (List ℤ))
    where
  prec : ℕ
  genCount : ℕ
  logMatrix : List (List ℤ)
  logMatrix_length : logMatrix.length = genCount
  logMatrix_rows : ∀ row ∈ logMatrix, row.length = g
  orthoBound : ℕ
  ortho_check : ∀ a ∈ annihilatorRows, ∀ gen ∈ logMatrix,
    (dot a gen).natAbs ≤ orthoBound

/-- Per-disk truncated series coefficients for each annihilator
row, in the disk local parameter (y on the affine disks).
lead_spec is the m ≤ 1 zero-count input: on every disk some
row has odd constant coefficient, or zero constant coefficient
(the known point is a zero at the centre) and odd linear
coefficient. Both are finite congruences on instantiation. -/
structure DiskSeriesCert (rowCount : ℕ) where
  truncLen : ℕ
  truncLen_ge : 2 ≤ truncLen
  coeffs : Exact3Disk → List (List ℤ)
  coeffs_length : ∀ d, (coeffs d).length = rowCount
  coeffs_rows : ∀ d r, r < rowCount →
    ((coeffs d).getD r []).length = truncLen
  lead_spec : ∀ d, ∃ r, r < rowCount ∧
    (Odd (((coeffs d).getD r []).getD 0 0)
      ∨ (((coeffs d).getD r []).getD 0 0 = 0
        ∧ Odd (((coeffs d).getD r []).getD 1 0)))

/-! ## Layer B: proved elementary lemmas

No labelled hypotheses here: explicit integer inequalities in,
exact conclusions out. -/

/-- Error-budget forcing: an integer pairing b divisible by
scale, approximated by dot within err, with |dot| ≤ bound and
bound + err < scale, is exactly zero. This is how approximate
Coleman orthogonality becomes exact vanishing once C1 supplies
the approximation and divisibility inputs. -/
theorem error_budget_forces_zero {b dotValue bound err scale : ℤ}
    (hscale : 0 < scale)
    (hdot : |dotValue| ≤ bound)
    (herr : |b - dotValue| ≤ err)
    (hbudget : bound + err < scale)
    (hdvd : scale ∣ b) : b = 0 := by
  have hb : |b| ≤ bound + err := by
    have h := abs_add_le (b - dotValue) dotValue
    have heq : b - dotValue + dotValue = b := by ring
    rw [heq] at h
    linarith
  obtain ⟨k, hk⟩ := hdvd
  by_contra hb0
  have hk0 : k ≠ 0 := by
    intro hkk
    apply hb0
    rw [hk, hkk, mul_zero]
  have hk1 : 1 ≤ |k| := Int.one_le_abs hk0
  have hge : scale ≤ |b| := by
    calc scale = scale * 1 := by ring
      _ ≤ scale * |k| :=
        mul_le_mul_of_nonneg_left hk1 (le_of_lt hscale)
      _ = |b| := by
        rw [hk, abs_mul, abs_of_pos hscale]
  linarith

/-- Series decomposition: a truncated series of length at
least 2 is c0 + c1 * u + u^2 * K for an explicit integer K. -/
theorem evalCoeffs_eq {cs : List ℤ} (hlen : 2 ≤ cs.length)
    (u : ℤ) :
    ∃ K : ℤ, evalCoeffs cs u
      = cs.getD 0 0 + cs.getD 1 0 * u + u ^ 2 * K := by
  rcases cs with _ | ⟨c0, cs⟩
  · simp at hlen
  rcases cs with _ | ⟨c1, rest⟩
  · simp at hlen
  refine ⟨evalCoeffs rest u, ?_⟩
  simp [evalCoeffs]
  ring

/-- Zero-count, m ≤ 1 case, integer form: at an even nonzero
local parameter u, a series with odd constant coefficient, or
zero constant and odd linear coefficient, plus any u^2 tail,
is nonzero. Parity is the whole argument: in the first case
the value is odd; in the second it is u times an odd number.
This is the only zero-count the three Exact-3 disks need. -/
theorem series_ne_zero {c0 c1 u K : ℤ}
    (hu_even : 2 ∣ u) (hu_ne : u ≠ 0)
    (hlead : Odd c0 ∨ (c0 = 0 ∧ Odd c1)) :
    c0 + c1 * u + u ^ 2 * K ≠ 0 := by
  obtain ⟨b, hb⟩ := hu_even
  rcases hlead with ⟨a, ha⟩ | ⟨hc0, a, ha⟩
  · have heq : c0 + c1 * u + u ^ 2 * K
        = 2 * (a + c1 * b + 2 * b ^ 2 * K) + 1 := by
      rw [ha, hb]; ring
    omega
  · have hfactor : c0 + c1 * u + u ^ 2 * K
        = u * (c1 + u * K) := by
      rw [hc0]; ring
    have hbracket : c1 + u * K ≠ 0 := by
      have heq : c1 + u * K = 2 * (a + b * K) + 1 := by
        rw [ha, hb]; ring
      omega
    rw [hfactor]
    exact mul_ne_zero hu_ne hbracket

/-! ## Layer C: the three labelled bridge fields

diskOf and tail are supplied data, constrained by C3 and C2
respectively; neither is a bare proposition. C1 is where
Jacobian, Coleman integration, and Mordell-Weil span live,
stated as vanishing of the concrete series value at a putative
solution so assembly needs no Jacobian type. -/

/-- Concrete series value: truncated evaluation at y plus the
supplied tail term for that disk, row, and solution. -/
def seriesValue {t : ℕ} (coeffs : Exact3Disk → List (List ℤ))
    (tail : Exact3Disk → ℕ → CurveSol t → ℤ)
    (d : Exact3Disk) (r : ℕ) (s : CurveSol t) : ℤ :=
  evalCoeffs ((coeffs d).getD r []) (s.y : ℤ) + tail d r s

structure ColemanBridgeCert (t g rank : ℕ) where
  genus_eq : g + 1 = t
  annihilators : AnnihilatorCert g rank
  logs : ColemanLogCert g annihilators.rows
  series : DiskSeriesCert annihilators.rows.length
  /-- Supplied reduction assignment of solutions to disks. -/
  diskOf : CurveSol t → Exact3Disk
  /-- Supplied tail of each disk series beyond truncLen. -/
  tail : Exact3Disk → ℕ → CurveSol t → ℤ
  /-- C1, annihilator vanishing: every row series vanishes at
  every putative solution, on its assigned disk. Discharging
  this needs rows annihilating J(Q), true Coleman logs within
  2^-prec of logs.logMatrix with the orthoBound error budget
  forcing exact orthogonality, generators spanning J(Q) up to
  the supplied rank, and the series representing the Coleman
  integral. All of that theory is this one labelled field. -/
  annihilator_vanishes : ∀ (s : CurveSol t) (r : ℕ),
    r < annihilators.rows.length →
    seriesValue series.coeffs tail (diskOf s) r s = 0
  /-- C2, series tail bound: the tail beyond truncLen is
  divisible by y^2, the valuation control Layer B consumes.
  Discharging this needs the Coleman series expansion on each
  disk with explicit coefficient bounds. -/
  series_tail_bounds : ∀ (d : Exact3Disk) (r : ℕ)
    (s : CurveSol t), r < annihilators.rows.length →
    ∃ K : ℤ, tail d r s = (s.y : ℤ) ^ 2 * K
  /-- C3, reduction: the supplied diskOf never assigns the
  infinity disk to an endgame solution, and its affine values
  match the parity of x, as ct_mod2_exact_three predicts.
  Shrinkable as repo lemmas absorb the reduction. -/
  diskOf_spec : ∀ s : CurveSol t,
    diskOf s ≠ Exact3Disk.infinity
      ∧ (diskOf s = Exact3Disk.zeroZero → s.x % 2 = 0)
      ∧ (diskOf s = Exact3Disk.zeroNegOne → s.x % 2 = 1)

/-- Assembly: rank + 2 ≤ g plus a Coleman bridge certificate
excludes every endgame solution. Pure Layer B arithmetic once
C1 and C2 are given; annihilator independence, the log matrix,
and C3 are provenance for C1, not consumed here, and the
header of any instantiation must say so. -/
theorem no_curve_sol_of_bridge {t g rank : ℕ}
    (_hrank : rank + 2 ≤ g)
    (cert : ColemanBridgeCert t g rank)
    (s : CurveSol t) : False := by
  obtain ⟨r, hr, hlead⟩ := cert.series.lead_spec (cert.diskOf s)
  have hvanish := cert.annihilator_vanishes s r hr
  obtain ⟨Ktail, htail⟩ :=
    cert.series_tail_bounds (cert.diskOf s) r s hr
  have hrowlen :
      ((cert.series.coeffs (cert.diskOf s)).getD r []).length
        = cert.series.truncLen :=
    cert.series.coeffs_rows (cert.diskOf s) r hr
  obtain ⟨Keval, heval⟩ := evalCoeffs_eq
    (cs := (cert.series.coeffs (cert.diskOf s)).getD r [])
    (by rw [hrowlen]; exact cert.series.truncLen_ge) (s.y : ℤ)
  have hy_even : 2 ∣ (s.y : ℤ) := by
    have hmod := s.hmod
    have h : 2 ∣ s.y := by omega
    exact_mod_cast h
  have hy_ne : (s.y : ℤ) ≠ 0 := by
    have hy := s.hy
    have h : s.y ≠ 0 := by omega
    exact_mod_cast h
  have htotal :
      ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 0 0
        + ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 1 0
          * (s.y : ℤ)
        + (s.y : ℤ) ^ 2 * (Keval + Ktail) = 0 := by
    unfold seriesValue at hvanish
    rw [heval, htail] at hvanish
    linarith [hvanish]
  exact series_ne_zero hy_even hy_ne hlead htotal

/-- Per-curve assembly shapes for Branch B, genera 6, 12, 18.
Same caveats as no_curve_sol_of_bridge; no data supplied. -/
theorem no_curve_sol_t7 {rank : ℕ} (hrank : rank + 2 ≤ 6)
    (cert : ColemanBridgeCert 7 6 rank) (s : CurveSol 7) :
    False :=
  no_curve_sol_of_bridge hrank cert s

theorem no_curve_sol_t13 {rank : ℕ} (hrank : rank + 2 ≤ 12)
    (cert : ColemanBridgeCert 13 12 rank) (s : CurveSol 13) :
    False :=
  no_curve_sol_of_bridge hrank cert s

theorem no_curve_sol_t19 {rank : ℕ} (hrank : rank + 2 ≤ 18)
    (cert : ColemanBridgeCert 19 18 rank) (s : CurveSol 19) :
    False :=
  no_curve_sol_of_bridge hrank cert s

end GoormaghtighH2ColemanBridge
