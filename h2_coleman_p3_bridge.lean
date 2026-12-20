-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended final name:
-- h2_coleman_p3_bridge.lean. Main agent checks serially.
-- Design: drafts/coleman_p3_redesign.md section 5 consumed forms.
-- Nothing here closes C7, C13, C19, Branch B, or R1.H2: the
-- three labelled fields C1, C2, C3 in ColemanBridgeCert3 are the
-- remaining Jacobian / Coleman / reduction theory, stated against
-- concrete matrices, series coefficients, and a supplied disk
-- assignment. Layers A and B are finite data and proved
-- elementary lemmas. No external Coleman data is in this file.
--
-- Curve C_t : x^2 + x = y^(2t-1) + ... + y, genus g = t - 1,
-- differential basis omega_i = y^i dy / (2x + 1), i < g.
-- Residue disks at p = 3, in (y, x) order: infinity, (0, 0),
-- (0, -1), endgame (2, 1); #C_t(F_3) = 4 for t in {7, 13, 19}.
-- Endgame solutions have y % 36 = 20, hence y % 9 = 2, and lie
-- in the single endgame disk with x % 3 = 1. Local parameter on
-- that disk is v = x - 1, so 3 divides v at endgame points.
-- Lead condition: some annihilator row has constant coefficient
-- c0 not divisible by 3. No known rational point lies in the
-- endgame disk, so c0 is a genuine Coleman integral, not zero.
--
-- Honesty: integer rows are reductions mod 3^prec of true
-- 3-adic annihilators; C1 and C2 jointly assert existence of
-- true annihilators congruent to the rows with the stated c0
-- valuation. Integer seriesValue3 is packaging of labelled
-- theory. Annihilator independence, log matrix, orthogonality,
-- and C3 are provenance for C1, not consumed by assembly, and
-- the header of any instantiation must say so. Per-field
-- OBLIGATIONS rows for C1, C2, C3 are owed at creation.
--
-- Deviations from p = 2 bridge (h2_coleman_exact3_bridge.lean):
-- Prime3Disk replaces Exact3Disk; minorDet_not_dvd_three
-- replaces minorDet_ne; ortho_mod with prec_pos replaces the
-- orthoBound inequality; lead_spec is endgame-only c0 form;
-- seriesValue3 evaluates at v = x - 1, not y; C2 tail is
-- 3 * K, not y^2 * K; C3 pins diskOf to endgame with the two
-- endgame congruences; Layer B is series_ne_zero_mod3.
--
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GoormaghtighH2ColemanP3Bridge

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

/-- The four residue disks at p = 3. Only endgame carries
series data; the other constructors exist so diskOf has an
honest codomain and C3 has something to exclude. -/
inductive Prime3Disk
  | infinity
  | zeroZero
  | zeroNegOne
  | endgame
  deriving DecidableEq

/-- Elementary endgame congruence: y % 36 = 20 gives y % 9 = 2.
This half of C3 is already a proved lemma; C3 keeps it as a
field only until instantiation rewires to this lemma. -/
theorem y_mod9_of_sol {t : ℕ} (s : CurveSol t) : s.y % 9 = 2 := by
  have hmod := s.hmod
  omega

/-! ## Layer A: finite scaled-integer data

All entries are integers; precision is the explicit prec field.
Shape, minor, orthogonality, and lead fields are finite checks
on instantiation, in decide +kernel style. -/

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
parameter: coeffs[n] is the coefficient of v^n. Recursive form
makes the c0 + c1 * v + v^2 * K decomposition elementary. -/
def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, v => c + v * evalCoeffs cs v

/-- Layer A sanity: the finite definitions compute as claimed. -/
theorem det2_example :
    det2 [[1, 2], [3, 5]] (0, 1) = -1 := by decide +kernel

theorem dot_example : dot [1, 2, 3] [4, 5, 6] = 32 := by
  decide +kernel

/-- Annihilating-differential rows, reductions mod 3^prec of
true 3-adic rows: row r represents sum_i rows[r][i] * omega_i.
Independence over the 3-adics is certified by one named minor
with determinant prime to 3, not by a rank computation. -/
structure AnnihilatorCert3 (g rank : ℕ) where
  rows : List (List ℤ)
  rows_length : ∀ row ∈ rows, row.length = g
  /-- Chabauty needs two independent annihilators; rank + 2 ≤ g
  is the hypothesis that supplies them. -/
  rows_card : rank + 2 ≤ g → 2 ≤ rows.length
  minorCols : ℕ × ℕ
  minorCols_lt : minorCols.1 < g ∧ minorCols.2 < g
    ∧ minorCols.1 ≠ minorCols.2
  minorDet_not_dvd_three : ¬ 3 ∣ det2 rows minorCols

/-- Coleman log matrix of supplied Mordell-Weil generators,
scaled by 3^prec, parametrised by the annihilator rows.
Consumed orthogonality form: every dot is divisible by
3^prec. Orthogonality alone proves nothing: C1 ties logMatrix
to true Coleman logs and carries the span claim. -/
structure ColemanLogCert3 (g : ℕ)
    (annihilatorRows : List (List ℤ)) where
  prec : ℕ
  prec_pos : 0 < prec
  genCount : ℕ
  logMatrix : List (List ℤ)
  logMatrix_length : logMatrix.length = genCount
  logMatrix_rows : ∀ row ∈ logMatrix, row.length = g
  ortho_mod : ∀ a ∈ annihilatorRows, ∀ gen ∈ logMatrix,
    (3 : ℤ) ^ prec ∣ dot a gen

/-- Per-disk truncated series coefficients for each annihilator
row. Only the endgame disk is meaningful: coeffs endgame r is
[c0_r, c1_r] in local parameter v = x - 1, c1 kept for
provenance, assembly consumes c0. lead_spec is the consumed
lead condition: some row has c0 not divisible by 3. Finite
congruence on instantiation. -/
structure DiskSeriesCert3 (rowCount : ℕ) where
  truncLen : ℕ
  truncLen_ge : 2 ≤ truncLen
  coeffs : Prime3Disk → List (List ℤ)
  coeffs_length : ∀ d, (coeffs d).length = rowCount
  coeffs_rows : ∀ d r, r < rowCount →
    ((coeffs d).getD r []).length = truncLen
  lead_spec : ∃ r, r < rowCount ∧
    ¬ 3 ∣ ((coeffs Prime3Disk.endgame).getD r []).getD 0 0

/-! ## Layer B: proved elementary lemmas

No labelled hypotheses here: explicit integer congruences in,
exact conclusions out. -/

/-- Series decomposition: a truncated series of length at
least 2 is c0 + c1 * v + v^2 * K for an explicit integer K. -/
theorem evalCoeffs_eq {cs : List ℤ} (hlen : 2 ≤ cs.length)
    (v : ℤ) :
    ∃ K : ℤ, evalCoeffs cs v
      = cs.getD 0 0 + cs.getD 1 0 * v + v ^ 2 * K := by
  rcases cs with _ | ⟨c0, cs⟩
  · simp at hlen
  rcases cs with _ | ⟨c1, rest⟩
  · simp at hlen
  refine ⟨evalCoeffs rest v, ?_⟩
  simp [evalCoeffs]
  ring

/-- Zero-count on the endgame disk, integer form: if c0 is not
divisible by 3 and the local parameter v is divisible by 3,
then c0 + c1 * v + 3 * K is nonzero for any c1 and K. One
mod-3 argument; no Strassman, no disk split. -/
theorem series_ne_zero_mod3 {c0 c1 v K : ℤ}
    (hc0 : ¬ 3 ∣ c0) (hv : 3 ∣ v) :
    c0 + c1 * v + 3 * K ≠ 0 := by
  obtain ⟨b, hb⟩ := hv
  intro hzero
  apply hc0
  refine ⟨-(c1 * b + K), ?_⟩
  rw [hb] at hzero
  linarith

/-! ## Layer C: the three labelled bridge fields

diskOf and tail are supplied data, constrained by C3 and C2
respectively; neither is a bare proposition. C1 is where
Jacobian, Coleman integration, and Mordell-Weil span live,
stated as vanishing of the concrete series value at a putative
solution so assembly needs no Jacobian type. -/

/-- Concrete series value: truncated evaluation at the local
parameter v = x - 1 plus the supplied tail term for that
disk, row, and solution. -/
def seriesValue3 {t : ℕ} (coeffs : Prime3Disk → List (List ℤ))
    (tail : Prime3Disk → ℕ → CurveSol t → ℤ)
    (d : Prime3Disk) (r : ℕ) (s : CurveSol t) : ℤ :=
  evalCoeffs ((coeffs d).getD r []) ((s.x : ℤ) - 1)
    + tail d r s

structure ColemanBridgeCert3 (t g rank : ℕ) where
  genus_eq : g + 1 = t
  annihilators : AnnihilatorCert3 g rank
  logs : ColemanLogCert3 g annihilators.rows
  series : DiskSeriesCert3 annihilators.rows.length
  /-- Supplied reduction assignment of solutions to disks. -/
  diskOf : CurveSol t → Prime3Disk
  /-- Supplied tail of each disk series beyond truncLen. -/
  tail : Prime3Disk → ℕ → CurveSol t → ℤ
  /-- C1, annihilator vanishing: every row series vanishes at
  every putative solution, on its assigned disk. Discharging
  this needs rows annihilating J(Q), true Coleman logs within
  3^-prec of logs.logMatrix with ortho_mod forcing exact
  orthogonality, generators spanning J(Q) up to the supplied
  rank, and the series representing the Coleman integral with
  the exported c0 valuation. All of that theory is this one
  labelled field. -/
  annihilator_vanishes : ∀ (s : CurveSol t) (r : ℕ),
    r < annihilators.rows.length →
    seriesValue3 series.coeffs tail (diskOf s) r s = 0
  /-- C2, series tail bound: the tail beyond truncLen is
  divisible by 3. True tail is c1 * v + O(v^2) with 3 ∣ v,
  plus row and coefficient approximation error divisible by
  3^prec with prec ≥ 1. Discharging this needs the Coleman
  series expansion on the endgame disk with explicit
  coefficient bounds. -/
  series_tail_bounds : ∀ (d : Prime3Disk) (r : ℕ)
    (s : CurveSol t), r < annihilators.rows.length →
    ∃ K : ℤ, tail d r s = 3 * K
  /-- C3, reduction: the supplied diskOf assigns every endgame
  solution to the endgame disk, with x % 3 = 1 and y % 9 = 2.
  The y congruence is y_mod9_of_sol above; the x congruence
  follows from the equation mod 3. Shrinkable to a proved
  lemma as repo lemmas absorb the reduction; per-field
  OBLIGATIONS row either way. -/
  diskOf_spec : ∀ s : CurveSol t,
    diskOf s = Prime3Disk.endgame
      ∧ s.x % 3 = 1 ∧ s.y % 9 = 2

/-- Assembly: rank + 2 ≤ g plus a p = 3 Coleman bridge
certificate excludes every endgame solution. Pure Layer B
arithmetic once C1, C2, C3 are given; annihilator
independence, the log matrix, and orthogonality are
provenance for C1, not consumed here, and the header of any
instantiation must say so. No disk case split: C3 gives the
endgame disk directly. -/
theorem no_curve_sol_of_bridge3 {t g rank : ℕ}
    (_hrank : rank + 2 ≤ g)
    (cert : ColemanBridgeCert3 t g rank)
    (s : CurveSol t) : False := by
  obtain ⟨hdisk, hxmod, _hymod⟩ := cert.diskOf_spec s
  obtain ⟨r, hr, hlead⟩ := cert.series.lead_spec
  have hvanish := cert.annihilator_vanishes s r hr
  rw [hdisk] at hvanish
  obtain ⟨Ktail, htail⟩ :=
    cert.series_tail_bounds Prime3Disk.endgame r s hr
  have hrowlen :
      ((cert.series.coeffs Prime3Disk.endgame).getD r []).length
        = cert.series.truncLen :=
    cert.series.coeffs_rows Prime3Disk.endgame r hr
  obtain ⟨Keval, heval⟩ := evalCoeffs_eq
    (cs := (cert.series.coeffs Prime3Disk.endgame).getD r [])
    (by rw [hrowlen]; exact cert.series.truncLen_ge)
    ((s.x : ℤ) - 1)
  have hv : (3 : ℤ) ∣ (s.x : ℤ) - 1 := by
    obtain ⟨q, hq⟩ : ∃ q : ℕ, s.x = 3 * q + 1 :=
      ⟨s.x / 3, by omega⟩
    refine ⟨(q : ℤ), ?_⟩
    rw [hq]
    push_cast
    ring
  have hv2 := hv
  obtain ⟨q, hq⟩ := hv2
  have htotal :
      ((cert.series.coeffs Prime3Disk.endgame).getD r []).getD 0 0
        + ((cert.series.coeffs Prime3Disk.endgame).getD r []).getD 1 0
          * ((s.x : ℤ) - 1)
        + 3 * (3 * q ^ 2 * Keval + Ktail) = 0 := by
    unfold seriesValue3 at hvanish
    rw [heval, htail] at hvanish
    have hvsq : ((s.x : ℤ) - 1) ^ 2 * Keval
        = 3 * (3 * q ^ 2 * Keval) := by
      rw [hq]; ring
    linarith [hvanish]
  exact series_ne_zero_mod3 hlead hv htotal

/-- Per-curve assembly shapes for Branch B, genera 6, 12, 18.
Same caveats as no_curve_sol_of_bridge3; no data supplied. -/
theorem no_curve_sol3_t7 {rank : ℕ} (hrank : rank + 2 ≤ 6)
    (cert : ColemanBridgeCert3 7 6 rank) (s : CurveSol 7) :
    False :=
  no_curve_sol_of_bridge3 hrank cert s

theorem no_curve_sol3_t13 {rank : ℕ} (hrank : rank + 2 ≤ 12)
    (cert : ColemanBridgeCert3 13 12 rank) (s : CurveSol 13) :
    False :=
  no_curve_sol_of_bridge3 hrank cert s

theorem no_curve_sol3_t19 {rank : ℕ} (hrank : rank + 2 ≤ 18)
    (cert : ColemanBridgeCert3 19 18 rank) (s : CurveSol 19) :
    False :=
  no_curve_sol_of_bridge3 hrank cert s

end GoormaghtighH2ColemanP3Bridge
