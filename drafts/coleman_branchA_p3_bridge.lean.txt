-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended final name:
-- h2_coleman_branchA_p3_bridge.lean. Main agent checks
-- serially. Two-disk Branch A variant of the checked
-- Branch B p = 3 bridge (h2_coleman_p3_bridge.lean,
-- EXIT:0), with the known-disk gate/tail shape of the
-- checked p = 5 bridge (h2_coleman_p5_bridge.lean,
-- EXIT:0). Design sources: drafts/branchA_t8_selmer_
-- pipeline.md section 6, drafts/branchA_t10_pipeline.md,
-- drafts/branchA_t11_pipeline.md, drafts/known_points_
-- table.md (known points (0,0), (0,-1), infinity at
-- every t; completeness is the closure target, not
-- claimed here).
-- Nothing here closes any Branch A curve or R1.H2: the
-- three labelled fields C1, C2, C3 in
-- ColemanBridgeCertA3 are the remaining Jacobian /
-- Coleman / reduction theory, stated against concrete
-- matrices, series coefficients, and a supplied disk
-- assignment. Layers A and B are finite data and proved
-- elementary lemmas. No external Coleman data is in
-- this file.
--
-- Curve C_t : x^2 + x = y^(2t-1) + ... + y, genus
-- g = t - 1, differential basis omega_i =
-- y^i dy / (2x + 1), i < g. Scope: Branch A slice
-- y % 12 = 0, y > 2000, 6 <= t <= 21, 3 not dividing t
-- (t in {7, 8, 10, 11, 13, 14, 16, 17, 19, 20}; the
-- 3 | t curves have bad reduction at 3 and use the
-- p = 5 bridge). Good reduction at 3 for 3 not | t.
-- Endgame: y % 12 = 0 gives 3 | y, and the equation
-- mod 3 then forces x % 3 in {0, 2}. So endgame points
-- lie in exactly two residue disks, (y, x) = (0, 0)
-- and (0, -1), both with KNOWN rational centres:
-- P = (0, 0) with class D0 = [P - infinity] and its
-- conjugate P- = (0, -1) with class -D0. This is the
-- structural difference from Branch B p = 3, whose
-- single endgame disk (2, 1) has no rational centre
-- and needs a c0 integral gate. Here c0 = 0 on both
-- disks for any true annihilator (it kills log D0,
-- hence log (-D0)), the local parameter is v = y on
-- both disks (2x + 1 = +-1 at the centres, a 3-adic
-- unit), and the series is F = c1 * y + c2 * y^2 + ...
-- with c1 = a0 / (2x0 + 1) = +-a0 for a row
-- sum_i a_i omega_i. Lead gate, per disk: some row
-- (row may depend on the disk; in truth one row with
-- 3 not | a0 serves both, but the export checks each
-- disk separately and this file does not assert the
-- sign relation) has c0 = 0 and 3 not | c1. Then
-- F / y = c1 mod 3 is a unit, so F(P) != 0 at any
-- endgame point, using y != 0 from y > 2000. No
-- Hensel centre, no c0 integral, no subdisk
-- refinement. Other F_3 disks exist depending on t
-- (e.g. #C_8(F_3) = 6, #C_10(F_3) = 4) but the
-- endgame congruence excludes them; the other
-- constructor below is their honest catch-all.
--
-- Honesty: integer rows are reductions mod 3^prec of
-- true 3-adic annihilators; C1 and C2 jointly assert
-- existence of true annihilators congruent to the rows
-- with the stated c0/c1 valuations. Integer
-- seriesValueA3 is packaging of labelled theory.
-- Annihilator independence, log matrix, orthogonality,
-- and C3 are provenance for C1, not consumed by
-- assembly, and the header of any instantiation must
-- say so. Per-field OBLIGATIONS rows for C1, C2, C3
-- are owed at creation. Critical gate, stated plainly
-- (t8 pipeline section 6): annihilator rows require
-- explicit Mordell-Weil generators spanning J(Q)
-- tensor Q up to the supplied rank (finite-index
-- subgroup with recorded 3-part index suffices), not
-- just a Selmer dimension bound; known points supply
-- only D0. That generator span, not the lead gate, is
-- the Coleman bottleneck on every Branch A curve.
--
-- Deviations from Branch B p = 3 bridge: CurveSolA3
-- (y % 12 = 0, 3 not | t) replaces CurveSol;
-- Prime3DiskA has two endgame disks zeroZero /
-- zeroNegOne plus infinity / other catch-alls;
-- lead_spec is per-disk c0 = 0 and 3 not | c1 (known-
-- disk gate), not endgame c0 form; seriesValueA3
-- evaluates at v = y, not x - 1; C2 tail factor is
-- y * 3, not 3 (uniform 3 * K would make the c1 gate
-- prove nothing, since the c1 approximation error is
-- only 3^prec-divisible and must ride on the factor
-- y; uniform y^2 * K would be false for the same
-- error term -- the p = 5 known-disk tailFactor
-- argument at p = 3); C3 pins diskOf to the two
-- endgame disks with matching x % 3; Layer B is
-- series_ne_zero_known3; assembly case-splits on the
-- two disks and consumes y > 2000 to exclude the
-- centres. Imports copied verbatim from the checked
-- p = 3 bridge.
--
-- Credit: Gemini (Google) Neon High, theorem guidance.
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GoormaghtighH2ColemanBranchAP3

/-- Local repunit, matching Goormaghtigh.repunit and
h2_c7_certs. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- A putative Branch A endgame solution, 3 not | t. -/
structure CurveSolA3 (t : ℕ) where
  x : ℕ
  y : ℕ
  ht6 : 6 ≤ t
  ht21 : t ≤ 21
  ht3 : t % 3 ≠ 0
  hy : 2000 < y
  hmod : y % 12 = 0
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

/-- Residue disks at p = 3 relevant to Branch A. Only
zeroZero and zeroNegOne carry series data; infinity
and other exist so diskOf has an honest codomain and
C3 has something to exclude. -/
inductive Prime3DiskA
  | infinity
  | zeroZero
  | zeroNegOne
  | other
  deriving DecidableEq

/-- Elementary endgame congruence: y % 12 = 0 gives
3 | y. This half of C3 is already a proved lemma; C3
keeps the disk assignment as a field only until
instantiation rewires the x % 3 half to the equation
mod 3. -/
theorem three_dvd_y_of_sol {t : ℕ} (s : CurveSolA3 t) :
    3 ∣ s.y := by
  have hmod := s.hmod
  omega

/-! ## Layer A: finite scaled-integer data

All entries are integers; precision is the explicit
prec field. Shape, minor, orthogonality, and lead
fields are finite checks on instantiation, in
decide +kernel style. -/

/-- Entry of a list-of-rows matrix, default 0 off the
end. Shape fields below pin every entry that is ever
used. -/
def entry (rows : List (List ℤ)) (r c : ℕ) : ℤ :=
  (rows.getD r []).getD c 0

/-- Determinant of the 2 by 2 minor in rows 0, 1 at
columns cols.1, cols.2. Hand-rolled so kernel
checking stays cheap. -/
def det2 (rows : List (List ℤ)) (cols : ℕ × ℕ) : ℤ :=
  entry rows 0 cols.1 * entry rows 1 cols.2
    - entry rows 0 cols.2 * entry rows 1 cols.1

/-- Dot product of scaled-integer rows, recursive so
that concrete instances reduce in the kernel. -/
def dot : List ℤ → List ℤ → ℤ
  | [], _ => 0
  | _, [] => 0
  | a :: as, b :: bs => a * b + dot as bs

/-- Evaluate a truncated coefficient list at an integer
local parameter: coeffs[n] is the coefficient of v^n.
Recursive form makes the c0 + c1 * v + v^2 * K
decomposition elementary. -/
def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, v => c + v * evalCoeffs cs v

/-- Layer A sanity: the finite definitions compute as
claimed. -/
theorem det2_example :
    det2 [[1, 2], [3, 5]] (0, 1) = -1 := by decide +kernel

theorem dot_example : dot [1, 2, 3] [4, 5, 6] = 32 := by
  decide +kernel

/-- Annihilating-differential rows, reductions
mod 3^prec of true 3-adic rows: row r represents
sum_i rows[r][i] * omega_i. Independence over the
3-adics is certified by one named minor with
determinant prime to 3, not by a rank computation. -/
structure AnnihilatorCertA3 (g rank : ℕ) where
  rows : List (List ℤ)
  rows_length : ∀ row ∈ rows, row.length = g
  /-- Chabauty needs two independent annihilators;
  rank + 2 ≤ g is the hypothesis that supplies them.
  Note the lead gate below needs only one row with
  3 not | a0; the second row is what the rank bound
  buys and what C1 provenance consumes. -/
  rows_card : rank + 2 ≤ g → 2 ≤ rows.length
  minorCols : ℕ × ℕ
  minorCols_lt : minorCols.1 < g ∧ minorCols.2 < g
    ∧ minorCols.1 ≠ minorCols.2
  minorDet_not_dvd_three : ¬ 3 ∣ det2 rows minorCols

/-- Coleman log matrix of supplied Mordell-Weil
generators, scaled by 3^prec, parametrised by the
annihilator rows. Consumed orthogonality form: every
dot is divisible by 3^prec. Orthogonality alone
proves nothing: C1 ties logMatrix to true Coleman
logs and carries the span claim. Sage basis is half
the omega_i basis above; the factor 2 is 3-adic unit
bookkeeping for the exporter, recorded in the
instantiation header, not here. -/
structure ColemanLogCertA3 (g : ℕ)
    (annihilatorRows : List (List ℤ)) where
  prec : ℕ
  prec_pos : 0 < prec
  genCount : ℕ
  logMatrix : List (List ℤ)
  logMatrix_length : logMatrix.length = genCount
  logMatrix_rows : ∀ row ∈ logMatrix, row.length = g
  ortho_mod : ∀ a ∈ annihilatorRows, ∀ gen ∈ logMatrix,
    (3 : ℤ) ^ prec ∣ dot a gen

/-- Per-disk truncated series coefficients for each
annihilator row. Only the two endgame disks are
meaningful: coeffs d r is [c0_r, c1_r] in local
parameter v = y. lead_spec is the consumed lead
condition, per endgame disk: some row (possibly
depending on the disk) has c0 = 0 exactly and
3 not | c1. c0 = 0 is exact, not mod 3^prec: the
centre is a known rational point whose class the row
annihilates. Finite checks on instantiation. -/
structure DiskSeriesCertA3 (rowCount : ℕ) where
  truncLen : ℕ
  truncLen_ge : 2 ≤ truncLen
  coeffs : Prime3DiskA → List (List ℤ)
  coeffs_length : ∀ d, (coeffs d).length = rowCount
  coeffs_rows : ∀ d r, r < rowCount →
    ((coeffs d).getD r []).length = truncLen
  lead_spec : ∀ d : Prime3DiskA,
    d = Prime3DiskA.zeroZero
      ∨ d = Prime3DiskA.zeroNegOne →
    ∃ r, r < rowCount ∧
      ((coeffs d).getD r []).getD 0 0 = 0 ∧
      ¬ 3 ∣ ((coeffs d).getD r []).getD 1 0

/-! ## Layer B: proved elementary lemmas

No labelled hypotheses here: explicit integer
congruences in, exact conclusions out. -/

/-- Series decomposition: a truncated series of length
at least 2 is c0 + c1 * v + v^2 * K for an explicit
integer K. -/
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

/-- Zero-count on a known-point disk, integer form:
with c0 = 0, c1 not divisible by 3, v divisible by 3
and nonzero, the value c1 * v + v^2 * K + (v * 3) * K'
is nonzero: factor v, the bracket is c1 mod 3. The
v ≠ 0 hypothesis is y > 2000 at assembly; without it
the centre itself is the genuine zero. Identical in
shape to series_ne_zero_known in the checked p = 5
bridge with 5 replaced by 3. -/
theorem series_ne_zero_known3 {c1 v K K' : ℤ}
    (hc1 : ¬ 3 ∣ c1) (hv : 3 ∣ v) (hv0 : v ≠ 0) :
    0 + c1 * v + v ^ 2 * K + (v * 3) * K' ≠ 0 := by
  intro hzero
  have hfact : v * (c1 + v * K + 3 * K') = 0 := by
    rw [← hzero]; ring
  rcases mul_eq_zero.mp hfact with hv' | hbracket
  · exact hv0 hv'
  obtain ⟨b, hb⟩ := hv
  apply hc1
  refine ⟨-(b * K + K'), ?_⟩
  have h1 : c1 = -(v * K + 3 * K') := by linarith [hbracket]
  rw [h1, hb]; ring

/-! ## Layer C: the three labelled bridge fields

diskOf and tail are supplied data, constrained by C3
and C2 respectively; neither is a bare proposition.
C1 is where Jacobian, Coleman integration, and
Mordell-Weil span live, stated as vanishing of the
concrete series value at a putative solution so
assembly needs no Jacobian type. -/

/-- Concrete series value: truncated evaluation at the
local parameter v = y plus the supplied tail term for
that disk, row, and solution. Same parameter on both
endgame disks, unlike Branch B where v = x - 1. -/
def seriesValueA3 {t : ℕ}
    (coeffs : Prime3DiskA → List (List ℤ))
    (tail : Prime3DiskA → ℕ → CurveSolA3 t → ℤ)
    (d : Prime3DiskA) (r : ℕ) (s : CurveSolA3 t) : ℤ :=
  evalCoeffs ((coeffs d).getD r []) (s.y : ℤ)
    + tail d r s

structure ColemanBridgeCertA3 (t g rank : ℕ) where
  genus_eq : g + 1 = t
  annihilators : AnnihilatorCertA3 g rank
  logs : ColemanLogCertA3 g annihilators.rows
  series : DiskSeriesCertA3 annihilators.rows.length
  /-- Supplied reduction assignment of solutions to
  disks. -/
  diskOf : CurveSolA3 t → Prime3DiskA
  /-- Supplied tail of each disk series beyond
  truncLen. -/
  tail : Prime3DiskA → ℕ → CurveSolA3 t → ℤ
  /-- C1, annihilator vanishing: every row series
  vanishes at every putative solution, on its assigned
  disk. Discharging this needs rows annihilating
  J(Q), true Coleman logs within 3^-prec of
  logs.logMatrix with ortho_mod forcing exact
  orthogonality, generators spanning J(Q) up to the
  supplied rank (finite-index subgroup with recorded
  3-part index suffices), and the series representing
  the Coleman integral with the exported c0 = 0 and
  c1 valuation on both endgame disks. All of that
  theory is this one labelled field. -/
  annihilator_vanishes : ∀ (s : CurveSolA3 t) (r : ℕ),
    r < annihilators.rows.length →
    seriesValueA3 series.coeffs tail (diskOf s) r s = 0
  /-- C2, series tail bound: the tail beyond truncLen
  is (y * 3) times an integer, on either endgame
  disk. True tail is O(y^2) from the series itself,
  plus c1 approximation error divisible by 3^prec
  times y with prec ≥ 1, plus c0 error zero because
  c0 = 0 exactly at a known centre; both pieces carry
  the factor y * 3 since 3 | y. Discharging this
  needs the Coleman series expansion on both disks
  with explicit coefficient bounds. Stated for all
  disks so assembly needs no validity case split;
  off the endgame disks it is vacuous packaging and
  the instantiation header must say so. -/
  series_tail_bounds : ∀ (d : Prime3DiskA) (r : ℕ)
    (s : CurveSolA3 t), r < annihilators.rows.length →
    ∃ K : ℤ, tail d r s = ((s.y : ℤ) * 3) * K
  /-- C3, reduction: the supplied diskOf assigns every
  endgame solution to one of the two known-centre
  disks, matching x % 3 (0 for zeroZero, 2 for
  zeroNegOne, since -1 = 2 mod 3). The y half is
  three_dvd_y_of_sol above; the x half follows from
  the equation mod 3 with 3 | y. Shrinkable to a
  proved lemma as repo lemmas absorb the reduction;
  per-field OBLIGATIONS row either way. -/
  diskOf_spec : ∀ s : CurveSolA3 t,
    (diskOf s = Prime3DiskA.zeroZero ∧ s.x % 3 = 0)
      ∨ (diskOf s = Prime3DiskA.zeroNegOne
        ∧ s.x % 3 = 2)

/-- Assembly: rank + 2 ≤ g plus a Branch A p = 3
two-disk Coleman bridge certificate excludes every
Branch A endgame solution at this t. Pure Layer B
arithmetic once C1, C2, C3 are given; annihilator
independence, the log matrix, and orthogonality are
provenance for C1, not consumed here, and the header
of any instantiation must say so. The only case split
is which of the two known-centre disks; both branches
consume y > 2000 to exclude the centre and 3 | y for
the bracket congruence. -/
theorem no_curve_sol_of_bridgeA3 {t g rank : ℕ}
    (_hrank : rank + 2 ≤ g)
    (cert : ColemanBridgeCertA3 t g rank)
    (s : CurveSolA3 t) : False := by
  obtain hdisk | hdisk := cert.diskOf_spec s
  · obtain ⟨hd, _hxmod⟩ := hdisk
    obtain ⟨r, hr, hc0, hc1⟩ :=
      cert.series.lead_spec Prime3DiskA.zeroZero
        (Or.inl rfl)
    have hvanish := cert.annihilator_vanishes s r hr
    rw [hd] at hvanish
    obtain ⟨Ktail, htail⟩ :=
      cert.series_tail_bounds Prime3DiskA.zeroZero r s hr
    have hrowlen :
        ((cert.series.coeffs Prime3DiskA.zeroZero).getD
          r []).length = cert.series.truncLen :=
      cert.series.coeffs_rows Prime3DiskA.zeroZero r hr
    obtain ⟨Keval, heval⟩ := evalCoeffs_eq
      (cs := (cert.series.coeffs
        Prime3DiskA.zeroZero).getD r [])
      (by rw [hrowlen]; exact cert.series.truncLen_ge)
      (s.y : ℤ)
    have hy3 : (3 : ℤ) ∣ (s.y : ℤ) := by
      obtain ⟨q, hq⟩ := three_dvd_y_of_sol s
      exact ⟨(q : ℤ), by rw [hq]; push_cast; ring⟩
    have hy0 : (s.y : ℤ) ≠ 0 := by
      have hy := s.hy
      exact_mod_cast (by omega : s.y ≠ 0)
    have htotal :
        ((cert.series.coeffs Prime3DiskA.zeroZero).getD
            r []).getD 0 0
          + ((cert.series.coeffs Prime3DiskA.zeroZero).getD
              r []).getD 1 0 * (s.y : ℤ)
          + (s.y : ℤ) ^ 2 * Keval
          + ((s.y : ℤ) * 3) * Ktail = 0 := by
      unfold seriesValueA3 at hvanish
      rw [heval, htail] at hvanish
      linarith [hvanish]
    rw [hc0] at htotal
    exact series_ne_zero_known3 hc1 hy3 hy0 htotal
  · obtain ⟨hd, _hxmod⟩ := hdisk
    obtain ⟨r, hr, hc0, hc1⟩ :=
      cert.series.lead_spec Prime3DiskA.zeroNegOne
        (Or.inr rfl)
    have hvanish := cert.annihilator_vanishes s r hr
    rw [hd] at hvanish
    obtain ⟨Ktail, htail⟩ :=
      cert.series_tail_bounds Prime3DiskA.zeroNegOne r s hr
    have hrowlen :
        ((cert.series.coeffs Prime3DiskA.zeroNegOne).getD
          r []).length = cert.series.truncLen :=
      cert.series.coeffs_rows Prime3DiskA.zeroNegOne r hr
    obtain ⟨Keval, heval⟩ := evalCoeffs_eq
      (cs := (cert.series.coeffs
        Prime3DiskA.zeroNegOne).getD r [])
      (by rw [hrowlen]; exact cert.series.truncLen_ge)
      (s.y : ℤ)
    have hy3 : (3 : ℤ) ∣ (s.y : ℤ) := by
      obtain ⟨q, hq⟩ := three_dvd_y_of_sol s
      exact ⟨(q : ℤ), by rw [hq]; push_cast; ring⟩
    have hy0 : (s.y : ℤ) ≠ 0 := by
      have hy := s.hy
      exact_mod_cast (by omega : s.y ≠ 0)
    have htotal :
        ((cert.series.coeffs Prime3DiskA.zeroNegOne).getD
            r []).getD 0 0
          + ((cert.series.coeffs Prime3DiskA.zeroNegOne).getD
              r []).getD 1 0 * (s.y : ℤ)
          + (s.y : ℤ) ^ 2 * Keval
          + ((s.y : ℤ) * 3) * Ktail = 0 := by
      unfold seriesValueA3 at hvanish
      rw [heval, htail] at hvanish
      linarith [hvanish]
    rw [hc0] at htotal
    exact series_ne_zero_known3 hc1 hy3 hy0 htotal

/-- Per-curve assembly shapes for the Branch A pilot
curves with pipelines drafted, genera 7, 9, 10, 13.
Same caveats as no_curve_sol_of_bridgeA3; no data
supplied. t = 8 is the pilot: Selmer matrix and Sage
lead-gate probe there gate the rest. The shared
curves t = 7, 13, 19 also carry this Branch A slice
shape, but their Branch B slice is the checked
single-disk bridge; do not conflate the two
certificates for one curve. -/
theorem no_curve_solA3_t8 {rank : ℕ}
    (hrank : rank + 2 ≤ 7)
    (cert : ColemanBridgeCertA3 8 7 rank)
    (s : CurveSolA3 8) : False :=
  no_curve_sol_of_bridgeA3 hrank cert s

theorem no_curve_solA3_t10 {rank : ℕ}
    (hrank : rank + 2 ≤ 9)
    (cert : ColemanBridgeCertA3 10 9 rank)
    (s : CurveSolA3 10) : False :=
  no_curve_sol_of_bridgeA3 hrank cert s

theorem no_curve_solA3_t11 {rank : ℕ}
    (hrank : rank + 2 ≤ 10)
    (cert : ColemanBridgeCertA3 11 10 rank)
    (s : CurveSolA3 11) : False :=
  no_curve_sol_of_bridgeA3 hrank cert s

theorem no_curve_solA3_t14 {rank : ℕ}
    (hrank : rank + 2 ≤ 13)
    (cert : ColemanBridgeCertA3 14 13 rank)
    (s : CurveSolA3 14) : False :=
  no_curve_sol_of_bridgeA3 hrank cert s

end GoormaghtighH2ColemanBranchAP3

-- Check (main agent, serialized, one Lean check at a
-- time; quiesce swarm and memory pre-flight first):
--   cp drafts/coleman_branchA_p3_bridge.lean.txt
--     h2_coleman_branchA_p3_bridge.lean
--   ./h2_check.sh h2_coleman_branchA_p3_bridge.lean
--     drafts/check_20261219_coleman_branchA_p3_bridge.log
-- Accept: EXIT:0 in log. Likely first-check failure
-- points, in order: (1) exact_mod_cast side goal in
-- hy0 (mirrors checked p = 5 assembly, should pass);
-- (2) linarith closing htotal from hvanish with the
-- (y * 3) * Ktail atom (mirrors p = 5 known branch);
-- (3) omega in three_dvd_y_of_sol from hmod
-- (y % 12 = 0 to 3 | y, omega handles dvd goals).
-- No new imports beyond the checked p = 3 bridge.
--
-- Friction footer: slowed by deciding whether the two
-- disk branches should share one assembly lemma via a
-- disk-parameterised helper; chose explicit duplication
-- mirroring the checked bridges so each branch diffs
-- cleanly against p = 5 known-disk assembly, at the
-- cost of ~50 duplicated lines. Guessed: lead row may
-- depend on disk (export checks per disk; c1 = +-a0
-- sign relation deliberately not asserted, so a sign
-- convention flip in the Sage export cannot silently
-- invalidate the certificate shape); C2 stated for all
-- disks including catch-alls (vacuous packaging,
-- flagged in field doc) rather than validity-gated,
-- to keep assembly split-free. Rule that would help:
-- Coleman bridge briefs state gate type per disk,
-- exact tail factor each gate consumes, and whether
-- per-disk lead rows may differ -- tail shape and row
-- sharing are where a false-as-stated field hides
-- (same rule as p = 5 draft friction, now confirmed
-- on a second variant).
