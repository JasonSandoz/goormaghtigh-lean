import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# C_4 (`n = 8`, `t = 4`) — Module 1: Mod-5 Cantor Orbit Sieve & 5-adic Tail Bound

Curve (Jay, 2026-12-17): `x^2 + x = y^7 + y^6 + ... + y`, monic model
`v^2 = F8(u) = u^7 + 4u^6 + 16u^5 + 64u^4 + 256u^3 + 1024u^2 + 4096u + 4096`
with `u = 4y`, `v = 64 * (2x + 1)`, genus 3, `D0 = [(0, 64) - infinity]`.
Mod 5: `v^2 = u^7 + 4u^6 + u^5 + 4u^4 + u^3 + 4u^2 + u + 1`, `D0 = [(0,4)-inf]`.

Zero `sorry`, zero `nlinarith`.  The orbit theorems are `decide` on the
explicit Cantor arithmetic below (independently cross-checked in Python:
ord_5(D0) = 53, extra F5-points (4,2), (4,3) outside the orbit).

Proves:
  1. `c4_mod5_ord_53`: `D0` has exact order `53` in `J(C_4)(F5)`
     (note `#J(C_4)(F5) = 106 = 2 * 53`, see `h2_n8_chabauty.lean`).
  2. `c4_mod5_orbit_curve_pts`: the ONLY finite points of `C_4(F5)` whose
     divisor lies in `<D0 mod 5>` are `(0, 4)` (k = 1) and `(0, 1)`
     (k = 52), plus infinity at k = 0.  Hence, GIVEN the labelled
     Selmer/Chabauty hypotheses in `h2_n8_chabauty.lean` (rank 1, odd
     index, so the reduction image is exactly `<D0 mod 5>`), the other
     two residue disks at p = 5 contain no rational point.
  3. `padic5_tail_strict`: the valuation inequality replacing Strassmann
     on simple-zero disks at p = 5.
-/

namespace GoormaghtighC4Mod5

/-! ## 1. Explicit `ZMod 5` polynomial & Cantor arithmetic (100% decidable) -/

abbrev F5 := ZMod 5
abbrev Poly5 := List F5

def pTrim : Poly5 → Poly5 := fun a => (a.reverse.dropWhile (· == 0)).reverse

def pAdd : Poly5 → Poly5 → Poly5
  | [], b => pTrim b
  | a, [] => pTrim a
  | x :: xs, y :: ys => pTrim ((x + y) :: pAdd xs ys)

def pNeg (a : Poly5) : Poly5 := pTrim (a.map (-·))

def pSub (a b : Poly5) : Poly5 := pAdd a (pNeg b)

def pScale (c : F5) (a : Poly5) : Poly5 :=
  if c == 0 then [] else pTrim (a.map (c * ·))

def pMul : Poly5 → Poly5 → Poly5
  | [], _ => []
  | x :: xs, b => pAdd (pScale x b) (0 :: pMul xs b)

def pLC (a : Poly5) : F5 := (pTrim a).getLastD 0

def pMonic (a : Poly5) : Poly5 :=
  let a' := pTrim a
  match a' with
  | [] => []
  | _ => pScale (pLC a')⁻¹ a'

def pShift (n : ℕ) (a : Poly5) : Poly5 :=
  match pTrim a with
  | [] => []
  | a' => List.replicate n 0 ++ a'

def pDivModAux : ℕ → Poly5 → Poly5 → Poly5 → Poly5 × Poly5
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

def pDivMod (a b : Poly5) : Poly5 × Poly5 :=
  let a' := pTrim a
  pDivModAux (a'.length + 1) (pTrim b) [] a'

def pDiv (a b : Poly5) : Poly5 := (pDivMod a b).1
def pMod (a b : Poly5) : Poly5 := (pDivMod a b).2

def pXGcdAux : ℕ → Poly5 → Poly5 → Poly5 → Poly5 → Poly5 → Poly5 →
    Poly5 × Poly5 × Poly5
  | 0, oldR, _, oldS, _, oldT, _ => (pMonic oldR, oldS, oldT)
  | fuel + 1, oldR, r, oldS, s, oldT, t =>
    let r' := pTrim r
    if r'.isEmpty then
      let inv := (pLC oldR)⁻¹
      (pScale inv oldR, pScale inv oldS, pScale inv oldT)
    else
      let (q, rem) := pDivMod oldR r'
      pXGcdAux fuel r' rem s (pSub oldS (pMul q s)) t (pSub oldT (pMul q t))

def pXGcd (a b : Poly5) : Poly5 × Poly5 × Poly5 :=
  pXGcdAux (a.length + b.length + 2) (pTrim a) (pTrim b) [1] [] [] [1]

/-- Curve polynomial `F8(u) = u^7 + 4u^6 + u^5 + 4u^4 + u^3 + 4u^2 + u + 1`
over `F5` (reduction of `u^7+4u^6+16u^5+64u^4+256u^3+1024u^2+4096u+4096`). -/
def curveF5 : Poly5 := [1, 1, 4, 1, 4, 1, 4, 1]

/-- Reduced Mumford divisor `(u, v)` on `J(C_4)(F5)`, `deg u <= 3`. -/
abbrev Div5 := Poly5 × Poly5

def divZero5 : Div5 := ([1], [])

/-- `D_0 = [(0, 64) - infinity]`, reduced mod 5 to `[(0, 4) - infinity]`. -/
def divD0_5 : Div5 := ([0, 1], [4])

def cantorReduceAux : ℕ → Poly5 → Poly5 → Div5
  | 0, u, v => (pMonic u, pMod v (pMonic u))
  | fuel + 1, u, v =>
    let u' := pMonic u
    let v' := pMod v u'
    if u'.length ≤ 4 then (u', v')
    else
      let uNew := pMonic (pDiv (pSub curveF5 (pMul v' v')) u')
      let vNew := pMod (pNeg v') uNew
      cantorReduceAux fuel uNew vNew

def cantorAdd5 (D1 D2 : Div5) : Div5 :=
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
  let t3 := pMul s3 (pAdd (pMul v1 v2) curveF5)
  let v := pMod (pDiv (pAdd (pAdd t1 t2) t3) d) u
  cantorReduceAux 8 u v

def cantorMul5 : ℕ → Div5 → Div5
  | 0, _ => divZero5
  | n + 1, D => cantorAdd5 (cantorMul5 n D) D

def ptDiv5 (u0 v0 : F5) : Div5 :=
  ([-u0, 1], if v0 == 0 then [] else [v0])

def onCurve5 (u0 v0 : F5) : Bool :=
  v0 * v0 == 1 + u0 * (1 + u0 * (4 + u0 * (1 + u0 * (4 + u0 * (1 + u0 * (4 + u0))))))


/-! ## 2. Verified Mod-5 Orbit Theorems -/

/-- `D0` has exact order `53` in `J(C_4)(F5)`. -/
theorem c4_mod5_ord_53 :
    cantorMul5 53 divD0_5 = divZero5 ∧
    ∀ k ∈ List.range 53, k ≠ 0 → cantorMul5 k divD0_5 ≠ divZero5 := by
  decide

/-- The ONLY finite points `(u0, v0) ∈ C_4(F5)` with `[(u0,v0)-inf] ∈ <D0>`
are `(0, 4)` (at `k = 1`) and `(0, 1)` (at `k = 52`). -/
theorem c4_mod5_orbit_curve_pts :
    ∀ u0 v0 : F5, onCurve5 u0 v0 = true →
      (∃ k ∈ List.range 53, cantorMul5 k divD0_5 = ptDiv5 u0 v0) →
      (u0 = 0 ∧ v0 = 4) ∨ (u0 = 0 ∧ v0 = 1) := by
  decide

/-! ## 3. 5-adic Simple-Zero Tail Inequality (Replaces Strassmann) -/

private theorem five_pow_ge : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 5 ^ e
  | 0, he => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := five_pow_ge (e + 1) (by omega)
    rw [pow_succ]; omega

/-- For `n ≥ 2`, `k ≥ 1`, if `5^e ∣ n` then `n * k ≥ k + e + 1`.
Thus in `F(t) = c1 t + ∑_{n≥2} (cn/n) t^n` with `c1` a 5-adic unit and
`v5(t) = k ≥ 1`, every `n ≥ 2` term has strictly higher valuation than
`c1 t`, forcing `F(t) ≠ 0` on a simple-zero disk. -/
theorem padic5_tail_strict {n k e : ℕ} (hn : 2 ≤ n) (hk : 1 ≤ k)
    (hdvd : 5 ^ e ∣ n) : k + e + 1 ≤ n * k := by
  have h1 : n - 1 ≤ (n - 1) * k := Nat.le_mul_of_pos_right (n - 1) (by omega)
  have h2 : n * k = (n - 1) * k + k := by
    calc n * k = ((n - 1) + 1) * k := by congr 1; omega
      _ = (n - 1) * k + k := by ring
  rcases Nat.eq_zero_or_pos e with rfl | he1
  · omega
  · have hle : 5 ^ e ≤ n := Nat.le_of_dvd (by omega) hdvd
    have h5 := five_pow_ge e he1
    omega

#print axioms c4_mod5_ord_53
#print axioms c4_mod5_orbit_curve_pts
#print axioms padic5_tail_strict

end GoormaghtighC4Mod5
