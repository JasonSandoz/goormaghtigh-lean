# GateCert3 Lean — checked-ready extraction

Date: 2026-12-19. Disjoint scope: this file only. No Lean
check / git / heavy CAS by author; main agent checks
serially. Uncommitted until both walls finished (Jason).

Source: `drafts/coleman_gate_lean_draft.md`, updated with
Stage-1 D0-log exports `drafts/coleman_t{7,13,19}_p3_logD0_export.json`
(Sage 10.10, prec 10 guard 8; gate rows pass A_hol(2)≠0 mod 3;
necessary-not-sufficient, true-Ann intersection owed).

## Notation pins

- `g_t(y)=4R_{2t}(y)-3=W²`, `W=2x+1`; centre
  `S=(r,-1/2)`, `r∈Z₃`, `r≡2 mod 3`, uniformizer `w=W`.
- Row basis `ω_j=y^j dy/W`, `j<g=t-1`; `A(2)=evalCoeffs row 2`.
- Exported gate row index 0 at each t is holomorphic
  truncation `[1,0,…,0]` (length g), `A(2)=1`. This is a
  Stage-1 D0-kernel row only: `shape`/`vanishes` remain
  labelled theory; instantiation below does **not** close
  any curve until true-Ann provenance discharges them.
- Sage basis factor `2·4^(i+1-t)` is a 3-adic unit, gate
  invariant; row stated in `ω_j` basis.

## Complete file: `h2_coleman_gate_bridge.lean`

Imports minimal: NormNum (norm_num/decide), BigOperators
(repunit/gDeriv sums). Ring/Linarith dropped — no tactic
below needs them (`omega` is core). Copy verbatim:

```lean
-- GateCert3: S-centred Coleman p=3 gate, Branch B t in {7,13,19}.
-- shape/vanishes are labelled theory (series + Wall 1 annihilator);
-- finite gate/margin/root checks and assembly are proved here.
-- Nothing closes C7/C13/C19 until shape+vanishes are discharged
-- with true-Ann provenance. Credit: Gemini (Google) Neon High.
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GoormaghtighH2ColemanGate

def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

structure CurveSol (t : ℕ) where
  x : ℕ
  y : ℕ
  ht : t = 7 ∨ t = 13 ∨ t = 19
  hy : 2000 < y
  hmod : y % 36 = 20
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, v => c + v * evalCoeffs cs v

structure GateCert3 (t g : ℕ) (gateValue : CurveSol t → ℤ) where
  row : List ℤ
  row_length : row.length = g
  genus_eq : g + 1 = t
  gate : ¬ 3 ∣ evalCoeffs row 2
  shape : ∀ s : CurveSol t, ∃ K : ℤ,
    gateValue s = (2 * (s.x : ℤ) + 1)
      * (2 * evalCoeffs row 2 + 3 * K)
  vanishes : ∀ s : CurveSol t, gateValue s = 0

theorem gate_factor_ne_zero {A K : ℤ} (hA : ¬ 3 ∣ A) :
    2 * A + 3 * K ≠ 0 := by
  intro hzero
  apply hA
  omega

theorem no_curve_sol_of_gate3 {t g : ℕ}
    {gateValue : CurveSol t → ℤ}
    (cert : GateCert3 t g gateValue) (s : CurveSol t) :
    False := by
  obtain ⟨K, hshape⟩ := cert.shape s
  have hvanish := cert.vanishes s
  rw [hshape] at hvanish
  rcases mul_eq_zero.mp hvanish with hW | hfactor
  · have hx : (0 : ℤ) ≤ (s.x : ℤ) := Int.natCast_nonneg s.x
    omega
  · exact gate_factor_ne_zero cert.gate hfactor

theorem no_curve_sol_gate_t7 {gateValue : CurveSol 7 → ℤ}
    (cert : GateCert3 7 6 gateValue) (s : CurveSol 7) :
    False := no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t13 {gateValue : CurveSol 13 → ℤ}
    (cert : GateCert3 13 12 gateValue) (s : CurveSol 13) :
    False := no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t19 {gateValue : CurveSol 19 → ℤ}
    (cert : GateCert3 19 18 gateValue) (s : CurveSol 19) :
    False := no_curve_sol_of_gate3 cert s

def gAtTwo (t : ℕ) : ℤ := 4 * (repunit 2 (2 * t) : ℤ) - 3

def gDerivAtTwo (t : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (2 * t), 4 * i * 2 ^ (i - 1)

theorem gate_root_t7 :
    gAtTwo 7 % 3 = 0 ∧ gDerivAtTwo 7 % 3 = 1 := by
  decide +kernel

theorem gate_root_t13 :
    gAtTwo 13 % 3 = 0 ∧ gDerivAtTwo 13 % 3 = 1 := by
  decide +kernel

theorem gate_root_t19 :
    gAtTwo 19 % 3 = 0 ∧ gDerivAtTwo 19 % 3 = 1 := by
  decide +kernel

theorem two_mul_add_one_lt_three_pow {k : ℕ} (hk : 1 ≤ k) :
    2 * k + 1 < 3 ^ (2 * k) := by
  induction k with
  | zero => omega
  | succ k ih =>
    by_cases hk0 : k = 0
    · subst hk0; norm_num
    · have ih' := ih (by omega)
      have hpow : 3 ^ (2 * (k + 1)) = 9 * 3 ^ (2 * k) := by
        rw [show 2 * (k + 1) = 2 * k + 2 by omega, pow_add]
        norm_num
      omega

theorem margin_not_dvd {k : ℕ} (hk : 1 ≤ k) :
    ¬ 3 ^ (2 * k) ∣ 2 * k + 1 := by
  intro hdvd
  have hle : 3 ^ (2 * k) ≤ 2 * k + 1 :=
    Nat.le_of_dvd (by omega) hdvd
  have hlt := two_mul_add_one_lt_three_pow hk
  omega

/-- Stage-1 gate rows (holomorphic truncation of exported
index-0 row, A(2)=1). shape/vanishes supplied by discharge;
these defs alone close nothing. -/
def gateCert7 (gateValue : CurveSol 7 → ℤ)
    (shape : ∀ s : CurveSol 7, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs [1, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 7, gateValue s = 0) :
    GateCert3 7 6 gateValue where
  row := [1, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

def gateCert13 (gateValue : CurveSol 13 → ℤ)
    (shape : ∀ s : CurveSol 13, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs
            [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 13, gateValue s = 0) :
    GateCert3 13 12 gateValue where
  row := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

def gateCert19 (gateValue : CurveSol 19 → ℤ)
    (shape : ∀ s : CurveSol 19, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs
            [1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
             0, 0, 0, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 19, gateValue s = 0) :
    GateCert3 19 18 gateValue where
  row := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

end GoormaghtighH2ColemanGate
```

## Check protocol (main, serialized)

```
./h2_check.sh h2_coleman_gate_bridge.lean \
  drafts/check_20261219_coleman_gate_bridge.log
```

Accept EXIT:0, standard axioms in scratch (no `#` in file).
Pre-registered risks: omega dvd goal; induction motive
(hk before induction — fallback `revert hk`); hpow omega
atom; decide+kernel gDerivAtTwo 19 (38 terms).
Fallbacks in source draft §6.

## Obligations owed

shape (series discharge), vanishes (true-Ann/Wall 1 per t),
row provenance upgrade Stage-1→true Ann. Finite gate/root/
margin/assembly close on EXIT:0.

## Friction footer

- Trouble: draft predated Stage-1 exports; placeholder row
  and "C13/C19 rows open" stale. Fixed by extracting
  index-0 holomorphic rows, labelled Stage-1 only.
- Rule: extraction sheets re-read export JSONs same turn;
  never ship placeholder when named row exists, never
  upgrade provenance in transcription.
