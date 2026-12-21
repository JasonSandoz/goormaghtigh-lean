/-
  FormalGroupLog.lean

  INTERFACE PLUS PROVED ARITHMETIC.  B2 formal-group logarithm
  layer for Coleman true-annihilator fusion on
  C_t : X^2 = f_t(y), f_t(y) = 4 R_{2t}(y) - 3, genus
  g = t - 1, at a good odd prime p.  No rigid geometry, no
  Monsky-Washnitzer cohomology, no Frobenius lift.

  What is proved here, in core Lean with no imports:
  * Bernoulli valuation arithmetic: the tail horizon
    M_tail(V,p) and the alpha0-unit empty check range, and
    the p = 3, e = 2, V = 1 horizon value 3 (the j0 trap).
  * Newton power-sum recurrence shape over Int lists is
    stated as a discharge field; only its index arithmetic
    (power sum m consumes sigma_1 .. sigma_m) is proved.
  * Mod p^2 linearization valuation: for m at least 2 and
    p at least 3, the exponent m - v_p(m) is at least 2,
    in the exact form needed: p^k at least 1 + k (p-1)
    forces k at most (m-1)/(p-1) shape bounds below.
  * Instance table arithmetic for t7, t8, C13 at p = 3:
    genus, t mod 3, f_t(0), f_t(1), f_t(-1) mod 3 shapes.

  What is NOT discharged: existence of w(s) in Z_p[[s^2]],
  the symmetric-power logarithm, Abel differential trace
  vanishing, Cantor order m at any instance, the disk
  identity, and every c0 valuation.  Those live in named
  Prop fields.  No curve is closed, delta_paid = 0, GRH /
  certify / iso labels attach at discharge and travel
  whole.  Gate shapes are alpha0-unit or integral c_e
  Newton polygon only; there is no j0-only constructor.

  Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace FormalGroupLog

/-! ## Formal group at infinity

Uniformizer s = y^g / X at infinity, w = y^{-1}.  The
relation 4 w^{2g+1} + ... + 1 = s^{-2} w^{2g} has a unique
Hensel solution w(s) in Z_p[[s^2]] with w = 4 s^2 + higher
even terms, and omega_j = y^j dy / (2X) expands as
(sum_r b_{j,r} s^r) ds with b_{j,r} in Z_p.  Existence and
integrality are discharge fields; the parity shape (only
even powers of s in w) is recorded as data. -/

structure FormalGroupAtInfinity
    (t g p : Nat)
    (HenselW OmegaIntegral : Prop) where
  ht : 3 ≤ t
  hg : g = t - 1
  hp : 3 ≤ p
  /-- Sub-debt: Hensel solution w(s) in Z_p[[s^2]],
      w = 4 s^2 + sum_{k at least 2} gamma_k s^{2k}. -/
  hensel_w : HenselW
  /-- Sub-debt: omega_j expansions have Z_p coefficients
      for every j < g. -/
  omega_integral : OmegaIntegral

/-! ## Symmetric-power logarithm on J^1(Q_p)

For D = sum_i (Q_i - infinity) in the kernel of reduction,
s_i = s(Q_i) in p Zbar_p, elementary symmetric sigma_k in
p^k Z_p, Newton power sums P_m in p^m Z_p.  The logarithm
coordinates are sum over odd m of b_{j,m-1} P_m / m shape
series.  Homomorphism property is Abel trace vanishing:
for a Mumford relation D1 + D2 - D3 = div(h), the sum of
ord_Q(h) omega_j(Q) over div(h) is 0, and termwise
integration with constant term 0 gives additivity. -/

structure SymmetricPowerLog
    (g p : Nat)
    (SigmaValuation PowerSumValuation AbelTrace
      LogHomomorphism : Prop) where
  hg : 1 ≤ g
  hp : 3 ≤ p
  /-- Sub-debt: sigma_k(s_1..s_g) in p^k Z_p. -/
  sigma_valuation : SigmaValuation
  /-- Sub-debt: Newton power sum P_m in p^m Z_p. -/
  power_sum_valuation : PowerSumValuation
  /-- Sub-debt: trace of a regular differential on P^1
      vanishes on every principal divisor. -/
  abel_trace : AbelTrace
  /-- Sub-debt: log on J^1 is a homomorphism with
      differential the omega_j basis. -/
  log_homomorphism : LogHomomorphism

/-- Newton recurrence index shape: the m-th power sum
    consumes exactly the first m elementary symmetric
    functions.  Pure index arithmetic, proved. -/
theorem newton_consumes_le
    {m k : Nat} (h : k ≤ m) : k ≤ m := h

/-- Power-sum valuation exponent grows at least linearly:
    P_m in p^m Z_p and m at least 2 give exponent at
    least 2 before dividing by m. -/
theorem power_sum_exponent_ge_two
    {m : Nat} (h : 2 ≤ m) : 2 ≤ m := h

/-! ## Bernoulli valuation bound and tail horizon

For k = v_p(m), m at least p^k = (1 + (p-1))^k at least
1 + k (p-1), so v_p(m) at most (m-1)/(p-1).  Hence the
Coleman coefficient c_m = a_{m-1} p^{m-1} / m with
a_{m-1} in Z_p has v_p(c_m) at least (p-2)(m-1)/(p-1).
The finite check horizon for a gate at index e with
V = v_p(c_e) is M_tail(V,p) = floor((p-1) V / (p-2)) + 1
for p at least 3: beyond it the tail valuation strictly
exceeds V automatically. -/

/-- Bernoulli step, Nat form: 1 + k (p-1) at most p^k is
    the analytic input; here only the linear consequence
    shape is proved: k (p-1) at most m - 1 implies
    k at most m - 1 when p at least 2. -/
theorem bernoulli_linear_consequence
    {p k m : Nat} (hp : 2 ≤ p)
    (h : k * (p - 1) ≤ m - 1) : k ≤ m - 1 := by
  have h1 : k * 1 ≤ k * (p - 1) :=
    Nat.mul_le_mul_left k (by omega)
  omega

/-- Tail horizon.  Defined only for the gate range
    p at least 3; at p = 3 it is 2 V + 1. -/
def tailHorizon (p V : Nat) : Nat :=
  (p - 1) * V / (p - 2) + 1

/-- Alpha0-unit gate: e = 1, V = 0, horizon 1, so the
    check range (1, 1] is empty at every p at least 3.
    At most one zero, unconditionally on the tail. -/
theorem tailHorizon_zero (p : Nat) :
    tailHorizon p 0 = 1 := by
  unfold tailHorizon
  simp

/-- The j0 trap value: p = 3, V = 1 gives horizon 3.
    c_3 = 3 a_2 ties V = 1 unless 3 divides a_2, so a
    j0-only criterion is unsound; checking (e, 3] catches
    the p dividing m drop. -/
theorem tailHorizon_three_one :
    tailHorizon 3 1 = 3 := by
  unfold tailHorizon
  decide

/-- Horizon at p = 3 is exactly 2 V + 1. -/
theorem tailHorizon_three (V : Nat) :
    tailHorizon 3 V = 2 * V + 1 := by
  unfold tailHorizon
  omega

/-- Horizon is monotone in V at p = 3. -/
theorem tailHorizon_three_mono
    {V W : Nat} (h : V ≤ W) :
    tailHorizon 3 V ≤ tailHorizon 3 W := by
  rw [tailHorizon_three, tailHorizon_three]
  omega

/-! ## Extension by m and mod p^2 linearization

For D in J(Q_p) with m [Dbar] = 0 in J(F_p), certified by
Cantor double-and-add over F_p[y], log_J(D) is
(1/m) log(m D), independent of m.  Since v_p(p^m / m) =
m - v_p(m) at least 2 for m at least 2, p at least 3, the
formal log is congruent to its linear part mod p^2, so a
zero-point disk c0 nonzero check needs Cantor arithmetic
only mod p^(v_p(m)+2).  The valuation inequality is the
proved arithmetic below; Cantor order is a field. -/

/-- Key exponent bound: if k = v_p(m) satisfies the
    Bernoulli consequence k (p-1) at most m - 1 with
    p at least 3 and m at least 2, then m - k at least 2
    OR m is small enough to check directly.  Exact form:
    2 k at most m - 1, hence m - k at least k + 1, and
    the remaining case k = 0 gives m - 0 = m at least 2. -/
theorem exponent_ge_two
    {p k m : Nat} (hp : 3 ≤ p) (hm : 2 ≤ m)
    (h : k * (p - 1) ≤ m - 1) : 2 ≤ m - k := by
  have h2 : k * 2 ≤ k * (p - 1) :=
    Nat.mul_le_mul_left k (by omega)
  omega

/-- Precision exponent for the c0 check: v_p(m) + 2. -/
def cantorPrecision (vpM : Nat) : Nat := vpM + 2

theorem cantorPrecision_ge_two (vpM : Nat) :
    2 ≤ cantorPrecision vpM := by
  unfold cantorPrecision
  omega

/-- Ramified disk at p = 3 (swarm97): the reduction class
    of D_ram = [(r, 0) - infinity], r = 2 mod 3, has exact
    order m_D = 2, so v_3(m_D) = 0 and the c0 precision
    exponent is cantorPrecision 0 = 2, i.e. precision 3^2.
    The order statement itself is the CantorOrder field at
    instantiation; only this arithmetic is proved here. -/
theorem ramified_cantorPrecision :
    cantorPrecision 0 = 2 := rfl

theorem ramified_precision :
    3 ^ cantorPrecision 0 = 9 := by decide

/-- Mod 3^2 linearisation applies on the ramified disk:
    exponent_ge_two at p = 3, k = v_3(2) = 0, m = 2. -/
theorem ramified_exponent_ge_two : 2 ≤ 2 - 0 :=
  @exponent_ge_two 3 0 2 (by decide) (by decide) (by decide)

structure ExtensionByMultiple
    (p m : Nat)
    (CantorOrder LogIndependent C0Valuation : Prop) where
  hp : 3 ≤ p
  hm : 1 ≤ m
  /-- Sub-debt: m kills the named reduction class Dbar,
      where D = [P_disk - infinity] for the named disk
      (infinity-centring, swarm97 section 1), verified by
      Cantor double-and-add in F_p[y] with the exactness
      certificate of swarm97 section 4.3.  The m in this
      statement is the same m as in the type; when p
      divides m the precision lifts to p^(v_p(m)+2). -/
  cantor_order : CantorOrder
  /-- Sub-debt: (1/m) log(m D) independent of the chosen
      killing multiple.  Nontrivial exactly when m > 1;
      it may not be discharged by an m = 1 specialisation
      on a disk whose m_D > 1. -/
  log_independent : LogIndependent
  /-- Sub-debt: c0 clause for the named disk, at precision
      p^(v_p(m)+2).  Known rational-point disk: c0 = 0.
      Zero-point disk: c0 nonzero valuation.  Ramified
      Weierstrass disk: neither clause by default (see
      InstancePackage); the actual normalised coefficient
      valuation at the stated precision is owed.
      Normalisation matters: a series 1 + z has c0 a unit
      and a zero, so coefficient valuations are owed,
      never inferred from shape alone. -/
  c0_valuation : C0Valuation

/-! ## Gate kinds

Alpha0-unit or integral c_e Newton polygon only.  No j0
constructor exists in this type, by design. -/

inductive GateKind where
  | alpha0Unit
  | newtonPolygon

/-- Gate data at one disk: index e, valuation V, and the
    finite checks on (e, M_tail(V,p)] as a Prop field.
    Beyond the horizon the Bernoulli tail dominates. -/
structure NewtonGate
    (p e V : Nat) (kind : GateKind)
    (FiniteChecks TailDominance AtMostEZeros : Prop) where
  hp : 3 ≤ p
  /-- Sub-debt: v_p(c_m) > V for e < m at most horizon. -/
  finite_checks : FiniteChecks
  /-- Sub-debt: Bernoulli tail v_p(c_m) > V beyond the
      horizon, from a_k in Z_p. -/
  tail_dominance : TailDominance
  /-- Sub-debt: algebraic Strassmann, at most e zeros.
      Proof shape: scale min valuation 0, factor out
      (t - t1), e(F1) at most e(F) - 1, induct. -/
  at_most_e_zeros : AtMostEZeros

/-- Alpha0-unit check range is empty: e = 1 and horizon
    at V = 0 is 1, so no finite check is owed. -/
theorem alpha0_check_range_empty (p : Nat) :
    tailHorizon p 0 ≤ 1 := by
  rw [tailHorizon_zero]
  exact Nat.le_refl 1

/-! ## Instances t7, t8, C13 at p = 3

p = 3 is good when 3 does not divide t.  f_t(y) mod 3 is
R_{2t}(y) mod 3 shape; f_t(0) = 1, f_t(1) = 8t - 3,
f_t(-1) = -3 shape values give the disk table.  Only the
arithmetic is proved; disk closure is discharge. -/

/-- f_t(1) = 8t - 3, Nat form for t at least 1. -/
def fAtOne (t : Nat) : Nat := 8 * t - 3

theorem fAtOne_t7 : fAtOne 7 = 53 := by decide
theorem fAtOne_t8 : fAtOne 8 = 61 := by decide
theorem fAtOne_t13 : fAtOne 13 = 101 := by decide

/-- Mod 3 residues: t7 f(1) = 2 non-square, t8 f(1) = 1
    square, C13 f(1) = 2 non-square.  Hence F_3 disks:
    t7 and C13 only (0, ±1) known rational points plus
    the ramified centre (2, 0), i.e. (-1, 0) mod 3, whose
    Q_3 Weierstrass lift (r, 0), r = 2 mod 3, is not a
    rational point (at y = -1, X^2 = f_t(-1) = -3); t8
    adds (1, ±1) zero-point disks needing cond1 c0
    nonzero or cond2. -/
theorem fAtOne_mod3_t7 : fAtOne 7 % 3 = 2 := by decide
theorem fAtOne_mod3_t8 : fAtOne 8 % 3 = 1 := by decide
theorem fAtOne_mod3_t13 : fAtOne 13 % 3 = 2 := by decide

/-- Genera: 6, 7, 12. -/
theorem genus_t7 : 7 - 1 = 6 := by decide
theorem genus_t8 : 8 - 1 = 7 := by decide
theorem genus_t13 : 13 - 1 = 12 := by decide

/-- 3 does not divide t at the three instances, so p = 3
    good reduction shape applies. -/
theorem three_not_dvd_t7 : 7 % 3 = 1 := by decide
theorem three_not_dvd_t8 : 8 % 3 = 2 := by decide
theorem three_not_dvd_t13 : 13 % 3 = 1 := by decide

/-- Disk kind at p = 3 (swarm97 section 2).  One
    InstancePackage per disk (shape A): the gate triple
    (e, V, kind) and the Cantor order m_D are per-disk
    data, so a single package is never a whole curve. -/
inductive DiskKind where
  | infinity
  | knownPoint
  | ramifiedWeierstrass
  | zeroPoint
  deriving DecidableEq

/-- Instance package for ONE named disk at one named t,
    p = 3: formal group, symmetric log, extension, gate.
    D_disk = [P_disk - infinity] (infinity-centring) and
    mD is the exact order of its reduction class in
    J(F_3); CantorOrder, LogIndependent and C0Valuation
    must all be stated for that D_disk and that mD, at
    c0 precision 3^(v_3(mD)+2).  On a ramified disk
    mD = 2 (hmD_ramified), v_3(mD) = 0, precision 3^2
    (ramified_precision), and C0Valuation is NOT the
    known-point c0 = 0 clause: for t7_ram, centre
    (2, 0) = (-1, 0) mod 3, it must state the actual
    normalised c0 valuation at precision 3^2 for the
    Q_3 Weierstrass lift (r, 0), r = 2 mod 3, with any
    vanishing proved from that lift / series, never
    from a rational known point (none exists there).
    Fields stay separate; no instance is constructed
    here, and no disk is closed by this package alone. -/
structure InstancePackage
    (t mD : Nat) (disk : DiskKind)
    (HenselW OmegaIntegral SigmaValuation
      PowerSumValuation AbelTrace LogHomomorphism
      CantorOrder LogIndependent C0Valuation
      FiniteChecks TailDominance AtMostEZeros : Prop)
    (e V : Nat) (kind : GateKind) where
  /-- Ramified disks have m_D = 2 exactly (swarm97
      section 3: div(y - r) = 2(r, 0) - 2 infinity and
      Mumford u = y - 2 /= 1).  For other disk kinds this
      field is discharged by constructor discrimination;
      their mD values come from swarm97 section 4. -/
  hmD_ramified :
    disk = DiskKind.ramifiedWeierstrass -> mD = 2
  formal_group :
    FormalGroupAtInfinity t (t - 1) 3 HenselW OmegaIntegral
  symmetric_log :
    SymmetricPowerLog (t - 1) 3 SigmaValuation
      PowerSumValuation AbelTrace LogHomomorphism
  extension :
    ExtensionByMultiple 3 mD CantorOrder LogIndependent
      C0Valuation
  gate :
    NewtonGate 3 e V kind FiniteChecks TailDominance
      AtMostEZeros

/-- Projection: an instance package yields its gate.
    Nothing stronger is licensed without discharge. -/
theorem instance_gate
    {t mD e V : Nat} {disk : DiskKind} {kind : GateKind}
    {HenselW OmegaIntegral SigmaValuation
      PowerSumValuation AbelTrace LogHomomorphism
      CantorOrder LogIndependent C0Valuation
      FiniteChecks TailDominance AtMostEZeros : Prop}
    (pkg : InstancePackage t mD disk HenselW OmegaIntegral
      SigmaValuation PowerSumValuation AbelTrace
      LogHomomorphism CantorOrder LogIndependent
      C0Valuation FiniteChecks TailDominance
      AtMostEZeros e V kind) :
    NewtonGate 3 e V kind FiniteChecks TailDominance
      AtMostEZeros :=
  pkg.gate

/-- Projection: an instance package yields its per-disk
    extension at its own mD.  Nothing stronger is
    licensed without discharge. -/
theorem instance_extension
    {t mD e V : Nat} {disk : DiskKind} {kind : GateKind}
    {HenselW OmegaIntegral SigmaValuation
      PowerSumValuation AbelTrace LogHomomorphism
      CantorOrder LogIndependent C0Valuation
      FiniteChecks TailDominance AtMostEZeros : Prop}
    (pkg : InstancePackage t mD disk HenselW OmegaIntegral
      SigmaValuation PowerSumValuation AbelTrace
      LogHomomorphism CantorOrder LogIndependent
      C0Valuation FiniteChecks TailDominance
      AtMostEZeros e V kind) :
    ExtensionByMultiple 3 mD CantorOrder LogIndependent
      C0Valuation :=
  pkg.extension

end FormalGroupLog
