import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# C_3 (`n = 6`, `t = 3`) — Module 1: Mod-13 Cantor Orbit Sieve & 13-adic Tail Bound

Curve: `v^2 = F(u) = u^5 + 4u^4 + 16u^3 + 64u^2 + 256u + 256`
Mod 13: `v^2 = u^5 + 4u^4 + 3u^3 + 12u^2 + 9u + 9`.

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves:
  1. `c3_mod13_ord_26`: `D_0 = [(0, 3) - ∞]` has exact order `26` in `J(C_3)(𝔽_13)`.
  2. `c3_mod13_orbit_curve_pts`: The ONLY points `(u, v) ∈ C_3(𝔽_13)` whose divisor
     `[(u, v) - ∞]` lies in `⟨D_0 mod 13⟩` are `(0, 3)` and `(0, 10)` (plus `∞`).
  3. `padic13_tail_strict`: For `n ≥ 2` and `k ≥ 1`, `13^e ∣ n → n * k ≥ k + e + 1`
     (the exact valuation inequality replacing Strassmann's theorem on the 3 simple-zero disks).
-/

namespace GoormaghtighC3Mod13

/-! ## 1. Explicit `ZMod 13` polynomial & Cantor arithmetic (100% decidable) -/

abbrev F13 := ZMod 13
abbrev Poly13 := List F13

def pTrim : Poly13 → Poly13 := fun a => (a.reverse.dropWhile (· == 0)).reverse

def pAdd : Poly13 → Poly13 → Poly13
  | [], b => pTrim b
  | a, [] => pTrim a
  | x :: xs, y :: ys => pTrim ((x + y) :: pAdd xs ys)

def pNeg (a : Poly13) : Poly13 := pTrim (a.map (-·))

def pSub (a b : Poly13) : Poly13 := pAdd a (pNeg b)

def pScale (c : F13) (a : Poly13) : Poly13 :=
  if c == 0 then [] else pTrim (a.map (c * ·))

def pMul : Poly13 → Poly13 → Poly13
  | [], _ => []
  | x :: xs, b => pAdd (pScale x b) (0 :: pMul xs b)

def pLC (a : Poly13) : F13 := (pTrim a).getLastD 0

def pMonic (a : Poly13) : Poly13 :=
  let a' := pTrim a
  match a' with
  | [] => []
  | _ => pScale (pLC a')⁻¹ a'

def pShift (n : ℕ) (a : Poly13) : Poly13 :=
  match pTrim a with
  | [] => []
  | a' => List.replicate n 0 ++ a'

def pDivModAux : ℕ → Poly13 → Poly13 → Poly13 → Poly13 × Poly13
  | 0, _, q, r => (pTrim q, pTrim r)
  | fuel + 1, b, q, r =>
    let r' := pTrim r
    let b' := pTrim b
    if r'.length < b'.length || b'.isEmpty then
      (pTrim q, r')
    else
      let dd := r'.length - b'.length
      let c := pLC r' * (pLC b')⁻¹
      let term := pShift dd [c]
      pDivModAux fuel b' (pAdd q term) (pSub r' (pMul term b'))

def pDivMod (a b : Poly13) : Poly13 × Poly13 :=
  let a' := pTrim a
  pDivModAux (a'.length + 1) (pTrim b) [] a'

def pDiv (a b : Poly13) : Poly13 := (pDivMod a b).1
def pMod (a b : Poly13) : Poly13 := (pDivMod a b).2

def pXGcdAux : ℕ → Poly13 → Poly13 → Poly13 → Poly13 → Poly13 → Poly13 →
    Poly13 × Poly13 × Poly13
  | 0, oldR, _, oldS, _, oldT, _ => (pMonic oldR, oldS, oldT)
  | fuel + 1, oldR, r, oldS, s, oldT, t =>
    let r' := pTrim r
    if r'.isEmpty then
      let inv := (pLC oldR)⁻¹
      (pScale inv oldR, pScale inv oldS, pScale inv oldT)
    else
      let (q, rem) := pDivMod oldR r'
      pXGcdAux fuel r' rem s (pSub oldS (pMul q s)) t (pSub oldT (pMul q t))

def pXGcd (a b : Poly13) : Poly13 × Poly13 × Poly13 :=
  pXGcdAux (a.length + b.length + 2) (pTrim a) (pTrim b) [1] [] [] [1]

/-- Curve polynomial `F(u) = u^5 + 4u^4 + 3u^3 + 12u^2 + 9u + 9` over `𝔽_13`. -/
def curveF13 : Poly13 := [9, 9, 12, 3, 4, 1]

/-- Reduced Mumford divisor `(u, v)` on `J(C_3)(𝔽_13)`. -/
abbrev Div13 := Poly13 × Poly13

def divZero13 : Div13 := ([1], [])

/-- `D_0 = [(0, 3) - ∞]` in `J(C_3)(𝔽_13)`. -/
def divD0_13 : Div13 := ([0, 1], [3])

def cantorReduceAux : ℕ → Poly13 → Poly13 → Div13
  | 0, u, v => (pMonic u, pMod v (pMonic u))
  | fuel + 1, u, v =>
    let u' := pMonic u
    let v' := pMod v u'
    if u'.length ≤ 3 then (u', v')
    else
      let uNew := pMonic (pDiv (pSub curveF13 (pMul v' v')) u')
      let vNew := pMod (pNeg v') uNew
      cantorReduceAux fuel uNew vNew

def cantorAdd13 (D1 D2 : Div13) : Div13 :=
  let (u1, v1) := D1
  let (u2, v2) := D2
  let (d1, e1, e2) := pXGcd u1 u2
  let (d, c1, c2) := pXGcd d1 (pAdd v1 v2)
  let s1 := pMul c1 e1
  let s2 := pMul c1 e2
  let s3 := c2
  let u := pDiv (pMul u1 u2) (pMul d d)
  let t1 := pMul (pMul s1 u1) v2
  let t2 := pMul (pMul s2 u2) v1
  let t3 := pMul s3 (pAdd (pMul v1 v2) curveF13)
  let v := pMod (pDiv (pAdd (pAdd t1 t2) t3) d) u
  cantorReduceAux 6 u v

def cantorMul13 : ℕ → Div13 → Div13
  | 0, _ => divZero13
  | n + 1, D => cantorAdd13 (cantorMul13 n D) D

def ptDiv13 (u0 v0 : F13) : Div13 :=
  ([-u0, 1], if v0 == 0 then [] else [v0])

def onCurve13 (u0 v0 : F13) : Bool :=
  v0 * v0 == 9 + u0 * (9 + u0 * (12 + u0 * (3 + u0 * (4 + u0))))

/-! ## 2. Verified Mod-13 Orbit Theorems -/

/-- `D_0` has exact order `26` in `J(C_3)(𝔽_13)`. -/
theorem c3_mod13_ord_26 :
    cantorMul13 26 divD0_13 = divZero13 ∧
    ∀ k ∈ List.range 26, k ≠ 0 → cantorMul13 k divD0_13 ≠ divZero13 := by
  decide +kernel

/-- The ONLY finite points `(u0, v0) ∈ C_3(𝔽_13)` with `[(u0, v0) - ∞] ∈ ⟨D_0 mod 13⟩`
    are `(0, 3)` (at `k = 1`) and `(0, 10)` (at `k = 25`). -/
theorem c3_mod13_orbit_curve_pts :
    ∀ u0 v0 : F13, onCurve13 u0 v0 = true →
      (∃ k ∈ List.range 26, cantorMul13 k divD0_13 = ptDiv13 u0 v0) →
      (u0 = 0 ∧ v0 = 3) ∨ (u0 = 0 ∧ v0 = 10) := by
  decide +kernel

/-! ## 3. 13-adic Simple-Zero Tail Inequality (Replaces Strassmann's Theorem) -/

private theorem thirteen_pow_ge : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 13 ^ e
  | 0, he => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := thirteen_pow_ge (e + 1) (by omega)
    rw [pow_succ]; omega

/-- Core ultrametric valuation inequality at `p = 13`:
    for every `n ≥ 2` and `k ≥ 1`, if `13^e ∣ n` then `n * k ≥ k + e + 1`.
    Thus in `F(t) = c_1 t + ∑_{n ≥ 2} (c_n / n) t^n` with `c_1 ∈ ℤ_13ˣ` and `v_13(t) = k ≥ 1`,
    every `n ≥ 2` term has strictly higher `13`-adic valuation than `c_1 t`, forcing `F(t) ≠ 0`. -/
theorem padic13_tail_strict {n k e : ℕ} (hn : 2 ≤ n) (hk : 1 ≤ k) (hdvd : 13 ^ e ∣ n) :
    k + e + 1 ≤ n * k := by
  have h1 : n - 1 ≤ (n - 1) * k := Nat.le_mul_of_pos_right (n - 1) (by omega)
  have h2 : n * k = (n - 1) * k + k := by
    calc n * k = ((n - 1) + 1) * k := by congr 1; omega
      _ = (n - 1) * k + k := by ring
  rcases Nat.eq_zero_or_pos e with rfl | he1
  · omega
  · have hle : 13 ^ e ≤ n := Nat.le_of_dvd (by omega) hdvd
    have h13 := thirteen_pow_ge e he1
    omega

#print axioms c3_mod13_ord_26
#print axioms c3_mod13_orbit_curve_pts
#print axioms padic13_tail_strict

end GoormaghtighC3Mod13
