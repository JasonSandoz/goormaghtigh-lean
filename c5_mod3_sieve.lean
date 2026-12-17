import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# C_5 (`n = 10`, `t = 5`, genus 4) — Mod-3 Cantor Orbit Sieve & 3-adic Tail Bound

Curve: `v^2 = F_10(u) = u^9 + 4u^8 + ... + 4^8 u + 4^8` Mod 3: `v^2 = 1 + u + u^2 + u^3 + u^4 + u^5 + u^6 + u^7 + u^8 + u^9`.

Generators mod 3:
  * `D_0 = [(0, 1) - ∞]` (order `9`)
  * `D_3 = [(u^2 + u + 1, 1) - 2∞]` (order `36`, with `32 * D_3 = D_0`) Thus `⟨D_0, D_3 mod 3⟩ = ⟨D_3 mod 3⟩` is cyclic of order `36` inside `#J(C_5)(𝔽_3) = 144`.

Zero `sorry`, zero `nlinarith`, standard axioms only. -/

namespace GoormaghtighC5Mod3

abbrev F3 := ZMod 3
abbrev Poly3 := List F3

def pTrim (a : Poly3) : Poly3 := (a.reverse.dropWhile (· == 0)).reverse

def pAdd : Poly3 → Poly3 → Poly3
  | [], b => pTrim b
  | a, [] => pTrim a
  | x :: xs, y :: ys => pTrim ((x + y) :: pAdd xs ys)

def pNeg (a : Poly3) : Poly3 := pTrim (a.map (-·))
def pSub (a b : Poly3) : Poly3 := pAdd a (pNeg b)

def pScale (c : F3) (a : Poly3) : Poly3 :=
  if c == 0 then [] else pTrim (a.map (c * ·))

def pMul : Poly3 → Poly3 → Poly3
  | [], _ => []
  | x :: xs, b => pAdd (pScale x b) (0 :: pMul xs b)

def pLC (a : Poly3) : F3 := (pTrim a).getLastD 0

def pMonic (a : Poly3) : Poly3 :=
  let a' := pTrim a
  match a' with
  | [] => []
  | _ => pScale (pLC a')⁻¹ a'

def pShift (n : ℕ) (a : Poly3) : Poly3 :=
  match pTrim a with
  | [] => []
  | a' => List.replicate n 0 ++ a'

def pDivModAux : ℕ → Poly3 → Poly3 → Poly3 → Poly3 × Poly3
  | 0, _, q, r => (pTrim q, pTrim r)
  | fuel + 1, b, q, r =>
    let r' := pTrim r
    let b' := pTrim b
    if r'.length < b'.length || b'.isEmpty then (pTrim q, r')
    else
       let dd := r'.length - b'.length
       let c := pLC r' * (pLC b')⁻¹
       let term := pShift dd [c]
       pDivModAux fuel b' (pAdd q term) (pSub r' (pMul term b'))

def pDivMod (a b : Poly3) : Poly3 × Poly3 :=
  let a' := pTrim a
  pDivModAux (a'.length + 1) (pTrim b) [] a'

def pDiv (a b : Poly3) : Poly3 := (pDivMod a b).1
def pMod (a b : Poly3) : Poly3 := (pDivMod a b).2

def pXGcdAux : ℕ → Poly3 → Poly3 → Poly3 → Poly3 → Poly3 → Poly3 → Poly3 × Poly3 × Poly3
  | 0, oldR, _, oldS, _, oldT, _ => (pMonic oldR, oldS, oldT)
  | fuel + 1, oldR, r, oldS, s, oldT, t =>
    let r' := pTrim r
    if r'.isEmpty then
       let inv := (pLC oldR)⁻¹
       (pScale inv oldR, pScale inv oldS, pScale inv oldT)
    else
       let (q, rem) := pDivMod oldR r'
       pXGcdAux fuel r' rem s (pSub oldS (pMul q s)) t (pSub oldT (pMul q t))

def pXGcd (a b : Poly3) : Poly3 × Poly3 × Poly3 :=
  pXGcdAux (a.length + b.length + 2) (pTrim a) (pTrim b) [1] [] [] [1]

/-- `F_10(u) mod 3 = 1 + u + ... + u^9`. -/
def curveF3 : Poly3 := [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]

abbrev Div3 := Poly3 × Poly3
def divZero3 : Div3 := ([1], [])
def divD0_3 : Div3 := ([0, 1], [1])
def divD3_3 : Div3 := ([1, 1, 1], [1])

/-- Genus-4 Cantor reduction (`deg u ≤ 4`, i.e., `u.length ≤ 5`). -/
def cantorReduceAux : ℕ → Poly3 → Poly3 → Div3
  | 0, u, v => (pMonic u, pMod v (pMonic u))
  | fuel + 1, u, v =>
    let u' := pMonic u
    let v' := pMod v u'
    if u'.length ≤ 5 then (u', v')
    else
       let uNew := pMonic (pDiv (pSub curveF3 (pMul v' v')) u')
       let vNew := pMod (pNeg v') uNew
       cantorReduceAux fuel uNew vNew

def cantorAdd3 (D1 D2 : Div3) : Div3 :=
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
  let t3 := pMul s3 (pAdd (pMul v1 v2) curveF3)
  let v := pMod (pDiv (pAdd (pAdd t1 t2) t3) d) u
  cantorReduceAux 10 u v

def cantorMul3 : ℕ → Div3 → Div3
  | 0, _ => divZero3
  | n + 1, D => cantorAdd3 (cantorMul3 n D) D

def ptDiv3 (u0 v0 : F3) : Div3 :=
  ([-u0, 1], if v0 == 0 then [] else [v0])

def onCurve3 (u0 v0 : F3) : Bool :=
  v0 * v0 == 1 + u0 * (1 + u0 * (1 + u0 * (1 + u0 * (1 + u0 * (1 + u0 * (1 + u0 * (1 + u0 * (1 + u0))))))))

theorem c5_mod3_ord_36_and_d0 :
    cantorMul3 36 divD3_3 = divZero3 ∧
    cantorMul3 32 divD3_3 = divD0_3 ∧
    ∀ k ∈ List.range 36, k ≠ 0 → cantorMul3 k divD3_3 ≠ divZero3 := by
  decide +kernel

theorem c5_mod3_orbit_curve_pts :
    ∀ u0 v0 : F3, onCurve3 u0 v0 = true →
       (∃ k ∈ List.range 36, cantorMul3 k divD3_3 = ptDiv3 u0 v0) →
       (u0 = 0 ∧ v0 = 1) ∨ (u0 = 0 ∧ v0 = 2) := by
  decide +kernel

private theorem three_pow_ge : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 3 ^ e
  | 0, he => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := three_pow_ge (e + 1) (by omega)
    rw [pow_succ]; omega

theorem padic3_tail_strict {n k e : ℕ} (hn : 2 ≤ n) (hk : 1 ≤ k) (hdvd : 3 ^ e ∣ n) :
    k + e + 1 ≤ n * k := by
  have h1 : n - 1 ≤ (n - 1) * k := Nat.le_mul_of_pos_right (n - 1) (by omega)
  have h2 : n * k = (n - 1) * k + k := by
    calc n * k = ((n - 1) + 1) * k := by congr 1; omega
       _ = (n - 1) * k + k := by ring
  rcases Nat.eq_zero_or_pos e with rfl | he1
  · omega
  · have hle : 3 ^ e ≤ n := Nat.le_of_dvd (by omega) hdvd
    have h3 := three_pow_ge e he1
    omega

#print axioms c5_mod3_ord_36_and_d0
#print axioms c5_mod3_orbit_curve_pts
#print axioms padic3_tail_strict

end GoormaghtighC5Mod3
