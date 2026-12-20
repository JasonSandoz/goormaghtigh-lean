-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended final name:
-- h2_coleman_p5_bridge.lean. Main agent checks serially:
--   cp drafts/coleman_p5_bridge_draft.lean.txt h2_coleman_p5_bridge.lean
--   ./h2_check.sh h2_coleman_p5_bridge.lean drafts/check_20261219_h2_coleman_p5_bridge.log
-- Design: drafts/coleman_alt_prime_3divt.md section 4 consumed
-- forms, adapted from h2_coleman_p3_bridge.lean (checked
-- EXIT:0 2026-12-19; imports copied verbatim from it).
-- Nothing here closes any C_t, Branch A, or R1.H2: the three
-- labelled fields C1, C2, C3 in ColemanBridgeCert5 are the
-- remaining Jacobian / Coleman / reduction theory, stated
-- against concrete matrices, series coefficients, and a
-- supplied disk assignment. Layers A and B are finite data
-- and proved elementary lemmas. No Coleman data in this file.
--
-- Curve C_t : x^2 + x = y^(2t-1) + ... + y, genus g = t - 1,
-- differential basis omega_i = y^i dy / (2x + 1), i < g.
-- Scope: 3 | t, t in {6, 9, 12, 15, 18, 21}, Branch A slice
-- y % 12 = 0, y > 2000. p = 3 is bad reduction for these t
-- (deg gcd(g_t, g_t') mod 3 = 2t - 2); p = 5 is good
-- reduction for all six with #C_t(F_5) = 4,7,3,5,5,6.
-- Unlike Branch B at p = 3, y % 12 = 0 gives no mod-5
-- restriction: this is genuine multi-disk Chabauty, 2-6
-- affine disks per t (table in coleman_alt_prime_3divt.md
-- section 1, disksOf below). t = 12 is Exact-3-shaped.
--
-- Two gate types. Known-point disks (0,0) and (0,-1):
-- centre is a rational point, c0 = 0 exactly for rows
-- annihilating D0 resp. its conjugate, parameter u = y,
-- lead gate is some row with c1 = +-a0 not divisible by 5;
-- the only zero in the disk is then the centre, excluded
-- by y > 2000. Other disks: no known rational point
-- (ASSUMED, recheck per t on import: an extra known point
-- changes gate type), centre P* Hensel-lifted, lead gate
-- is some row with c0 = integral from (0,0) to P* not
-- divisible by 5. Ramified disk (1,2) at t = 6, 21 has
-- parameter u = x - 2 (f_t'(1) = 1 mod 5); every other
-- non-known disk has u = y - y0. Endgame points in their
-- disk have 5 | u. Infinity carries no data.
--
-- Honesty: integer rows are reductions mod 5^prec of true
-- 5-adic annihilators; C1 and C2 jointly assert existence
-- of true annihilators congruent to the rows with the
-- stated c0/c1 valuations. Tail factor is disk-type
-- dependent, and this is forced, not cosmetic: on other
-- disks the c0 approximation error is divisible by 5^prec
-- but not by u^2, so tail = 5 * K; on known disks c0 = 0
-- is exact and every remaining term carries a factor u
-- with coefficient error divisible by 5^prec, prec >= 1,
-- so tail = (u * 5) * K. A uniform u^2 tail would be
-- false as stated. Annihilator independence, log matrix,
-- orthogonality, and C3 are provenance for C1, not
-- consumed by assembly, and the header of any
-- instantiation must say so. Per-field OBLIGATIONS rows
-- for C1, C2, C3 are owed at creation.
--
-- Deviations from p = 3 bridge: Prime5Disk is the union of
-- the six per-t disk tables with disksOf t selecting the
-- valid disks (lead_spec quantified over disksOf t only,
-- so t = 12 is not asked for gates on disks it lacks);
-- CurveSol5 is the Branch A slice, no y % 36 congruence;
-- paramOf is disk-dependent (y / x - 2 / y - y0), not
-- x - 1; lead_spec is two gate types, known-disk c0 = 0
-- plus c1 unit, other-disk c0 unit; C2 tail factor
-- tailFactor d u; C3 is validity plus 5 | paramOf, no
-- single endgame congruence to shrink to a proved lemma
-- (preferred discharge: disk membership from the equation
-- mod 5 by finite enumeration per t, elementary);
-- Layer B adds series_ne_zero_known; assembly case-splits
-- on known vs other disk. Sage basis is half ours
-- (factor 2, a 5-adic unit; record in export provenance).
--
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GoormaghtighH2ColemanP5Bridge

/-- Local repunit, matching Goormaghtigh.repunit and h2_c7_certs. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- A putative Branch A endgame solution, 3 | t. Curve
closure at a given t closes both branches for that t; the
slice recorded here is the Branch A one. -/
structure CurveSol5 (t : ℕ) where
  x : ℕ
  y : ℕ
  ht : t = 6 ∨ t = 9 ∨ t = 12 ∨ t = 15 ∨ t = 18 ∨ t = 21
  hy : 2000 < y
  hmod : y % 12 = 0
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

/-- Union of the affine F_5 residue disks over the six
curves, in (y, x) order, plus infinity. Per-t validity is
disksOf below; constructors absent for a given t exist so
diskOf has one honest codomain for all six. -/
inductive Prime5Disk
  | infinity
  | zeroZero
  | zeroNegOne
  | d1_2
  | d1_1
  | d1_3
  | d2_1
  | d2_3
  | d1_0
  | d1_4
  deriving DecidableEq

/-- Valid disks per t, from the section 1 table of
coleman_alt_prime_3divt.md (sympy exact, 2026-12-19).
Infinity is never valid for an endgame solution. -/
def disksOf : ℕ → List Prime5Disk
  | 6 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne,
      Prime5Disk.d1_2]
  | 9 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne,
      Prime5Disk.d1_1, Prime5Disk.d1_3, Prime5Disk.d2_1,
      Prime5Disk.d2_3]
  | 12 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne]
  | 15 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne,
      Prime5Disk.d2_1, Prime5Disk.d2_3]
  | 18 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne,
      Prime5Disk.d1_0, Prime5Disk.d1_4]
  | 21 => [Prime5Disk.zeroZero, Prime5Disk.zeroNegOne,
      Prime5Disk.d1_2, Prime5Disk.d2_1, Prime5Disk.d2_3]
  | _ => []

/-- Known-point disks: centre is the rational point (0,0)
resp. (0,-1), c0 = 0 gate type. All other affine disks
are c0-unit gate type, under the flagged assumption that
no extra known rational point lies in them. -/
def isKnown : Prime5Disk → Bool
  | Prime5Disk.zeroZero => true
  | Prime5Disk.zeroNegOne => true
  | _ => false

/-- y-coordinate of the disk centre mod 5. -/
def centreY : Prime5Disk → ℤ
  | Prime5Disk.d1_2 => 1
  | Prime5Disk.d1_1 => 1
  | Prime5Disk.d1_3 => 1
  | Prime5Disk.d1_0 => 1
  | Prime5Disk.d1_4 => 1
  | Prime5Disk.d2_1 => 2
  | Prime5Disk.d2_3 => 2
  | _ => 0

/-- Local parameter at a putative solution, by disk type:
u = y on known disks (2x + 1 = +-1 there, a unit),
u = x - 2 on the ramified disk (1,2), u = y - y0 else.
C3 asserts 5 | paramOf on the assigned disk. -/
def paramOf {t : ℕ} (d : Prime5Disk) (s : CurveSol5 t) : ℤ :=
  if isKnown d = true then (s.y : ℤ)
  else if d = Prime5Disk.d1_2 then (s.x : ℤ) - 2
  else (s.y : ℤ) - centreY d

theorem paramOf_known {t : ℕ} {d : Prime5Disk}
    (s : CurveSol5 t) (hk : isKnown d = true) :
    paramOf d s = (s.y : ℤ) := by
  simp [paramOf, hk]

/-! ## Layer A: finite scaled-integer data

All entries are integers; precision is the explicit prec
field. Shape, minor, orthogonality, and lead fields are
finite checks on instantiation, in decide +kernel style. -/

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

/-- Evaluate a truncated coefficient list at an integer
local parameter: coeffs[n] is the coefficient of u^n.
Recursive form makes the c0 + c1 * u + u^2 * K
decomposition elementary. -/
def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, u => c + u * evalCoeffs cs u

/-- Layer A sanity: the finite definitions compute as claimed. -/
theorem det2_example :
    det2 [[1, 2], [3, 5]] (0, 1) = -1 := by decide +kernel

theorem dot_example : dot [1, 2, 3] [4, 5, 6] = 32 := by
  decide +kernel

/-- Annihilating-differential rows, reductions mod 5^prec
of true 5-adic rows: row r represents sum_i rows[r][i] *
omega_i. Independence over the 5-adics is certified by
one named minor with determinant prime to 5, not by a
rank computation. -/
structure AnnihilatorCert5 (g rank : ℕ) where
  rows : List (List ℤ)
  rows_length : ∀ row ∈ rows, row.length = g
  /-- Chabauty needs two independent annihilators;
  rank + 2 ≤ g is the hypothesis that supplies them.
  Exact-3 threshold rank ≤ t - 3 gives this with slack. -/
  rows_card : rank + 2 ≤ g → 2 ≤ rows.length
  minorCols : ℕ × ℕ
  minorCols_lt : minorCols.1 < g ∧ minorCols.2 < g
    ∧ minorCols.1 ≠ minorCols.2
  minorDet_not_dvd_five : ¬ 5 ∣ det2 rows minorCols

/-- Coleman log matrix of supplied Mordell-Weil generators,
scaled by 5^prec, parametrised by the annihilator rows.
Consumed orthogonality form: every dot is divisible by
5^prec. Orthogonality alone proves nothing: C1 ties
logMatrix to true Coleman logs and carries the span claim.
Finite-index subgroup generators suffice for C1 if the
p-part of the index is recorded (see
drafts/mw_generators_rank_gt1.md); that is provenance. -/
structure ColemanLogCert5 (g : ℕ)
    (annihilatorRows : List (List ℤ)) where
  prec : ℕ
  prec_pos : 0 < prec
  genCount : ℕ
  logMatrix : List (List ℤ)
  logMatrix_length : logMatrix.length = genCount
  logMatrix_rows : ∀ row ∈ logMatrix, row.length = g
  ortho_mod : ∀ a ∈ annihilatorRows, ∀ gen ∈ logMatrix,
    (5 : ℤ) ^ prec ∣ dot a gen

/-- Per-disk truncated series coefficients for each
annihilator row: coeffs d r is [c0, c1] in the disk
parameter paramOf. lead_spec is the consumed lead
condition, per valid disk of this t only: known disks
need a row with c0 = 0 and c1 not divisible by 5 (c1 is
+-a0 of that row, so this is the a0-unit gate); other
disks need a row with c0 not divisible by 5 (genuine
Coleman integral to the Hensel centre). The row may
depend on the disk. Finite congruences on instantiation.
Gate failure continuation (more rows, subdisk refinement
mod 25/125, MW sieve) changes this shape; it is not
silently absorbed here. -/
structure DiskSeriesCert5 (t rowCount : ℕ) where
  truncLen : ℕ
  truncLen_ge : 2 ≤ truncLen
  coeffs : Prime5Disk → List (List ℤ)
  coeffs_length : ∀ d, (coeffs d).length = rowCount
  coeffs_rows : ∀ d r, r < rowCount →
    ((coeffs d).getD r []).length = truncLen
  lead_spec : ∀ d ∈ disksOf t, ∃ r, r < rowCount
    ∧ (isKnown d = true →
        ((coeffs d).getD r []).getD 0 0 = 0
        ∧ ¬ 5 ∣ ((coeffs d).getD r []).getD 1 0)
    ∧ (isKnown d = false →
        ¬ 5 ∣ ((coeffs d).getD r []).getD 0 0)

/-! ## Layer B: proved elementary lemmas

No labelled hypotheses here: explicit integer congruences
in, exact conclusions out. -/

/-- Series decomposition: a truncated series of length at
least 2 is c0 + c1 * u + u^2 * K for an explicit K. -/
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

/-- Zero-count on a non-known disk, integer form: if c0
is not divisible by 5 and the local parameter u is
divisible by 5, then c0 + c1 * u + 5 * K is nonzero for
any c1 and K. One mod-5 argument; no Strassman. -/
theorem series_ne_zero_mod5 {c0 c1 u K : ℤ}
    (hc0 : ¬ 5 ∣ c0) (hu : 5 ∣ u) :
    c0 + c1 * u + 5 * K ≠ 0 := by
  obtain ⟨b, hb⟩ := hu
  intro hzero
  apply hc0
  refine ⟨-(c1 * b + K), ?_⟩
  rw [hb] at hzero
  linarith

/-- Zero-count on a known-point disk, integer form: with
c0 = 0, c1 not divisible by 5, u divisible by 5 and
nonzero, the value c1 * u + u^2 * K + (u * 5) * K' is
nonzero: factor u, the bracket is c1 mod 5. The u ≠ 0
hypothesis is y > 2000 at assembly; without it the centre
itself is the genuine zero. -/
theorem series_ne_zero_known {c1 u K K' : ℤ}
    (hc1 : ¬ 5 ∣ c1) (hu : 5 ∣ u) (hu0 : u ≠ 0) :
    0 + c1 * u + u ^ 2 * K + (u * 5) * K' ≠ 0 := by
  intro hzero
  have hfact : u * (c1 + u * K + 5 * K') = 0 := by
    rw [← hzero]; ring
  rcases mul_eq_zero.mp hfact with hu' | hbracket
  · exact hu0 hu'
  obtain ⟨b, hb⟩ := hu
  apply hc1
  refine ⟨-(b * K + K'), ?_⟩
  have h1 : c1 = -(u * K + 5 * K') := by linarith [hbracket]
  rw [h1, hb]; ring

/-! ## Layer C: the three labelled bridge fields

diskOf and tail are supplied data, constrained by C3 and
C2 respectively; neither is a bare proposition. C1 is
where Jacobian, Coleman integration, and Mordell-Weil
span live, stated as vanishing of the concrete series
value at a putative solution so assembly needs no
Jacobian type. -/

/-- Concrete series value: truncated evaluation at the
disk parameter plus the supplied tail term for that disk,
row, and solution. -/
def seriesValue5 {t : ℕ} (coeffs : Prime5Disk → List (List ℤ))
    (tail : Prime5Disk → ℕ → CurveSol5 t → ℤ)
    (d : Prime5Disk) (r : ℕ) (s : CurveSol5 t) : ℤ :=
  evalCoeffs ((coeffs d).getD r []) (paramOf d s)
    + tail d r s

/-- Tail factor by disk type; see header for why a uniform
factor would be false. Known: (u * 5), other: 5. -/
def tailFactor (d : Prime5Disk) (u : ℤ) : ℤ :=
  if isKnown d = true then u * 5 else 5

structure ColemanBridgeCert5 (t g rank : ℕ) where
  genus_eq : g + 1 = t
  annihilators : AnnihilatorCert5 g rank
  logs : ColemanLogCert5 g annihilators.rows
  series : DiskSeriesCert5 t annihilators.rows.length
  /-- Supplied reduction assignment of solutions to disks. -/
  diskOf : CurveSol5 t → Prime5Disk
  /-- Supplied tail of each disk series beyond truncLen. -/
  tail : Prime5Disk → ℕ → CurveSol5 t → ℤ
  /-- C1, annihilator vanishing: every row series vanishes
  at every putative solution, on its assigned disk.
  Discharging this needs rows annihilating J(Q), true
  Coleman logs within 5^-prec of logs.logMatrix with
  ortho_mod forcing exact orthogonality, generators
  spanning J(Q) up to the supplied rank (finite-index
  subgroup with recorded 5-part index suffices), and the
  series representing the Coleman integral with the
  exported c0/c1 valuations on every valid disk. All of
  that theory is this one labelled field. -/
  annihilator_vanishes : ∀ (s : CurveSol5 t) (r : ℕ),
    r < annihilators.rows.length →
    seriesValue5 series.coeffs tail (diskOf s) r s = 0
  /-- C2, series tail bound: tail is tailFactor times an
  integer. Other disks: c0/c1 approximation error
  divisible by 5^prec, prec ≥ 1, plus O(u^2) with 5 | u.
  Known disks: c0 = 0 exact, c1 error divisible by 5^prec
  times u, plus O(u^2), giving the (u * 5) factor.
  Discharging this needs the Coleman series expansion on
  each valid disk with explicit coefficient bounds. -/
  series_tail_bounds : ∀ (d : Prime5Disk) (r : ℕ)
    (s : CurveSol5 t), r < annihilators.rows.length →
    ∃ K : ℤ, tail d r s = tailFactor d (paramOf d s) * K
  /-- C3, reduction: the supplied diskOf assigns every
  endgame solution to a valid disk for this t, with the
  disk parameter divisible by 5. No single congruence
  shrinks this to a lemma as at Branch B p = 3; preferred
  discharge is finite enumeration of the equation mod 5
  per t plus the parameter congruences, all elementary.
  Per-field OBLIGATIONS row either way. -/
  diskOf_spec : ∀ s : CurveSol5 t,
    diskOf s ∈ disksOf t ∧ (5 : ℤ) ∣ paramOf (diskOf s) s

/-- Assembly: rank + 2 ≤ g plus a p = 5 multi-disk
Coleman bridge certificate excludes every Branch A
endgame solution at this t. Pure Layer B arithmetic once
C1, C2, C3 are given; annihilator independence, the log
matrix, and orthogonality are provenance for C1, not
consumed here, and the header of any instantiation must
say so. The only case split is known vs other disk; the
known-disk branch consumes y > 2000 to exclude the centre. -/
theorem no_curve_sol_of_bridge5 {t g rank : ℕ}
    (_hrank : rank + 2 ≤ g)
    (cert : ColemanBridgeCert5 t g rank)
    (s : CurveSol5 t) : False := by
  obtain ⟨hvalid, hu⟩ := cert.diskOf_spec s
  obtain ⟨r, hr, hleadKnown, hleadOther⟩ :=
    cert.series.lead_spec (cert.diskOf s) hvalid
  have hvanish := cert.annihilator_vanishes s r hr
  obtain ⟨Ktail, htail⟩ :=
    cert.series_tail_bounds (cert.diskOf s) r s hr
  have hrowlen :
      ((cert.series.coeffs (cert.diskOf s)).getD r []).length
        = cert.series.truncLen :=
    cert.series.coeffs_rows (cert.diskOf s) r hr
  obtain ⟨Keval, heval⟩ := evalCoeffs_eq
    (cs := (cert.series.coeffs (cert.diskOf s)).getD r [])
    (by rw [hrowlen]; exact cert.series.truncLen_ge)
    (paramOf (cert.diskOf s) s)
  by_cases hk : isKnown (cert.diskOf s) = true
  · obtain ⟨hc0, hc1⟩ := hleadKnown hk
    have hy := s.hy
    have hu0 : paramOf (cert.diskOf s) s ≠ 0 := by
      rw [paramOf_known s hk]
      exact_mod_cast (by omega : s.y ≠ 0)
    have htotal :
        ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 0 0
          + ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 1 0
            * paramOf (cert.diskOf s) s
          + paramOf (cert.diskOf s) s ^ 2 * Keval
          + (paramOf (cert.diskOf s) s * 5) * Ktail = 0 := by
      unfold seriesValue5 at hvanish
      rw [heval, htail] at hvanish
      unfold tailFactor at hvanish
      rw [if_pos hk] at hvanish
      linarith [hvanish]
    rw [hc0] at htotal
    exact series_ne_zero_known hc1 hu hu0 htotal
  · have hkf : isKnown (cert.diskOf s) = false := by
      cases h : isKnown (cert.diskOf s) with
      | false => rfl
      | true => exact absurd h hk
    have hc0 := hleadOther hkf
    have hu2 := hu
    obtain ⟨q, hq⟩ := hu2
    have htotal :
        ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 0 0
          + ((cert.series.coeffs (cert.diskOf s)).getD r []).getD 1 0
            * paramOf (cert.diskOf s) s
          + 5 * (5 * q ^ 2 * Keval + Ktail) = 0 := by
      unfold seriesValue5 at hvanish
      rw [heval, htail] at hvanish
      unfold tailFactor at hvanish
      rw [if_neg hk] at hvanish
      have hvsq : paramOf (cert.diskOf s) s ^ 2 * Keval
          = 5 * (5 * q ^ 2 * Keval) := by
        rw [hq]; ring
      linarith [hvanish]
    exact series_ne_zero_mod5 hc0 hu htotal

/-- Per-curve assembly shapes for 3 | t, genera
5, 8, 11, 14, 17, 20. Same caveats as
no_curve_sol_of_bridge5; no data supplied. Probe order
for Sage data is t6, then t9/t12 by scaling, per
coleman_alt_prime_3divt.md section 5. -/
theorem no_curve_sol5_t6 {rank : ℕ} (hrank : rank + 2 ≤ 5)
    (cert : ColemanBridgeCert5 6 5 rank) (s : CurveSol5 6) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

theorem no_curve_sol5_t9 {rank : ℕ} (hrank : rank + 2 ≤ 8)
    (cert : ColemanBridgeCert5 9 8 rank) (s : CurveSol5 9) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

theorem no_curve_sol5_t12 {rank : ℕ} (hrank : rank + 2 ≤ 11)
    (cert : ColemanBridgeCert5 12 11 rank) (s : CurveSol5 12) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

theorem no_curve_sol5_t15 {rank : ℕ} (hrank : rank + 2 ≤ 14)
    (cert : ColemanBridgeCert5 15 14 rank) (s : CurveSol5 15) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

theorem no_curve_sol5_t18 {rank : ℕ} (hrank : rank + 2 ≤ 17)
    (cert : ColemanBridgeCert5 18 17 rank) (s : CurveSol5 18) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

theorem no_curve_sol5_t21 {rank : ℕ} (hrank : rank + 2 ≤ 20)
    (cert : ColemanBridgeCert5 21 20 rank) (s : CurveSol5 21) :
    False :=
  no_curve_sol_of_bridge5 hrank cert s

end GoormaghtighH2ColemanP5Bridge

-- Friction footer:
-- Slowed by: tail factor uniformity trap. The p3 shape
-- tail = prime * K does not transfer verbatim: known
-- disks need (u * 5) * K or the c1 gate proves nothing
-- (value could cancel at u ≠ 0), and a uniform u^2 tail
-- is false on other disks because c0 approximation error
-- is only 5^prec-divisible. Resolved by tailFactor, but
-- C2 discharge must now argue both factors separately.
-- Guessed: known rational points are only (0,0), (0,-1),
-- infinity on all six curves (no repo table; flagged in
-- header and isKnown doc); rank ≤ t - 3 input imports for
-- Branch A (Wall 1 data not computed); gate success per
-- disk is a Sage computation, not claimed; disksOf table
-- transcribed from coleman_alt_prime_3divt.md section 1
-- without recomputation (scope: no CAS).
-- Unchecked risks for main-agent serialized check:
-- disksOf pattern-match equations, cases h : isKnown ...
-- Bool split, exact_mod_cast with omega side goal,
-- linarith over nonlinear atoms in htotal (mirrors the
-- checked p3 assembly, but atoms differ). Imports copied
-- verbatim from checked p3 bridge; no new import guessed.
-- Rule that would help: Coleman bridge briefs state gate
-- type per disk (known-point c1 gate vs c0 gate) and the
-- exact tail factor each gate consumes, since the tail
-- shape is where a false-as-stated field hides.
