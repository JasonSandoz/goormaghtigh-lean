/-!
  lane129_5_sat.lean -- EMITTED by drafts/lane129_5_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=15 (genus 14),
  Gamma=<D0,D3,D6,D9,D15> basis-only (D0: u=y, v=1;
  D3: u=1+y+y^2, v=2y+1; D6: u=1-y+y^2, v=2y^2+1;
  D9: u=1+y^3+y^6, v=2y+1; D15: u=1-y+y^3-y^4+y^5-y^7+y^8,
  v=2y^5+1), ell=5 (Coleman prime at t15).  Shared maximal-order
  witness form (lane128_6 design): per prime p in
  {19,29,37,47,71}, N=#J(F_p)=5^k*m with k=1, 5∤m, W=m,
  banked b_i = W*Dbar_i (checkGen, one big smul per generator --
  25 total, W bitlen 58..84, split into per-generator
  decide+kernel theorems to bound kernel memory; cf. t5
  lane127_6 single certCheck maxRSS 12.5 GB, run 51192351753).
  checkCoeffs: h_p := b_0 is nonzero, 5*h_p=0, and
  b_i = c_{p,i}*h_p for the banked coefficient row c_p in F_5^5.
  checkMatrix: the 5x5 coefficient matrix C=(c_{p,i}) times its
  banked inverse is the identity mod 5, both ways.  Hence every
  nonzero e in F_5^5 has a prime with dot(c_p,e) != 0 (else
  C*e=0 forces e=0), and at that prime
  sum e_i*b_i = dot(c_p,e)*h_p != 0 since h_p has order 5:
  all 781 lines of F_5^5 are covered, with no line enumeration
  in Lean (Python enumerates lines/dots and spot-checks direct
  combos).  Since W*(sum e_i Dbar_i) = sum e_i b_i and
  5*W = N annihilates J(F_p), covered lines give
  Gamma ∩ 5*J(Q) = 5*Gamma, basis-only.

  Transfer (LABELLED, not proved here; fields of SaturationT15):
  Cantor add/mul on valid Mumford pairs is the Jacobian group law
  with ([1],[]) = identity and Mumford uniqueness; reduction
  J(Q)->J(F_p) is a homomorphism sending D0,D3,D6,D9,D15 to the
  named pairs at p in {19,29,37,47,71}; N annihilates J(F_p)
  (i.e. #J(F_p)=N).  Quote only whole; never bare
  "saturation proved in Lean".  This discharges no Coleman
  label, no basis log, and is not a promotion (promotions=0).

  Prelude-only (no imports), decide +kernel only.
  Expected axioms: none/propext only.  Slot: kind=lean,
  target=drafts/lane129_5_sat.lean, inner_timeout_seconds=1800,
  timeout_minutes=60; accept EXIT:0 + axioms subset standard.
  If a theorem OOMs/times out, the per-generator split isolates
  which (p,gen) dies (largest first risk: p=71, W bitlen 84,
  genus 14); do not merge back into one certCheck.
-/

namespace Lane1295Sat

abbrev Poly := List Nat

def trim : Poly → Poly
  | [] => []
  | [x] => if x == 0 then [] else [x]
  | x :: y :: ys =>
      match trim (y :: ys) with
      | [] => if x == 0 then [] else [x]
      | z :: zs => x :: z :: zs

def padd (p : Nat) : Poly → Poly → Poly
  | [], b => trim b
  | a, [] => trim a
  | x :: xs, y :: ys => trim (((x + y) % p) :: padd p xs ys)

def psub (p : Nat) : Poly → Poly → Poly
  | a, [] => trim a
  | [], b => trim (b.map (fun y => (p - y) % p))
  | x :: xs, y :: ys => trim (((x + p - y) % p) :: psub p xs ys)

def pmul (p : Nat) : Poly → Poly → Poly
  | [], _ => []
  | x :: xs, b => padd p (b.map (fun y => (x * y) % p)) (0 :: pmul p xs b)

def lead : Poly → Nat
  | [] => 0
  | [x] => x
  | _ :: y :: ys => lead (y :: ys)

def powmod (p x : Nat) : Nat → Nat
  | 0 => 1 % p
  | e + 1 => (powmod p x e * x) % p

def invmod (p x : Nat) : Nat := powmod p (x % p) (p - 2)

def pdivmod (p : Nat) : Nat → Poly → Poly → Poly × Poly
  | 0, a, _ => ([], a)
  | fuel + 1, a, b =>
      if b == [] || a.length < b.length then ([], trim a)
      else
        let c := lead a * invmod p (lead b) % p
        let d := a.length - b.length
        let a2 := psub p a (List.replicate d 0 ++ b.map (fun y => (c * y) % p))
        let qr := pdivmod p fuel a2 b
        (trim (padd p (List.replicate d 0 ++ [c]) qr.1), qr.2)

def pmod (p : Nat) (a b : Poly) : Poly := (pdivmod p 64 a b).2

def monic (p : Nat) : Poly → Poly
  | [] => []
  | a => trim (a.map (fun x => (invmod p (lead a) * x) % p))

def xgcd (p : Nat) : Nat → Poly → Poly → Poly × Poly × Poly
  | 0, a, _ => (a, [1], [])
  | fuel + 1, a, b =>
      if b == [] then (monic p a, [invmod p (lead a)], [])
      else
        let qr := pdivmod p 64 a b
        let dst := xgcd p fuel b qr.2
        (dst.1, dst.2.2, psub p dst.2.1 (pmul p qr.1 dst.2.2))

def derivAux (p : Nat) : Nat → Poly → Poly
  | _, [] => []
  | i, x :: xs => trim (((i * x) % p) :: derivAux p (i + 1) xs)

def deriv (p : Nat) (a : Poly) : Poly :=
  match derivAux p 0 a with
  | [] => []
  | _ :: xs => trim xs

/-- f_15 = 1 + 4y + ... + 4y^29 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim (([1] ++ List.replicate 29 4).map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 14 then
        let u2 := monic p (pdivmod p 64 (psub p (fOf p) (pmul p v v)) u).1
        let v2 := if u2.length > 1
                  then pmod p (v.map (fun x => (p - x) % p)) u2 else []
        reduceLoop p fuel u2 v2
      else normPair p (u, v)

def cantorAdd (p : Nat) (D1 D2 : Pair) : Pair :=
  let d1e := xgcd p 64 D1.1 D2.1
  let dce := xgcd p 64 d1e.1 (padd p D1.2 D2.2)
  let s1 := pmul p dce.2.1 d1e.2.1
  let s2 := pmul p dce.2.1 d1e.2.2
  let s3 := dce.2.2
  let u := (pdivmod p 64 (pmul p D1.1 D2.1) (pmul p dce.1 dce.1)).1
  let num := padd p (padd p (pmul p (pmul p s1 D1.1) D2.2)
                            (pmul p (pmul p s2 D2.1) D1.2))
                    (pmul p s3 (padd p (pmul p D1.2 D2.2) (fOf p)))
  let v := pmod p (pdivmod p 64 num dce.1).1 u
  reduceLoop p 32 u v

def smulAux (p : Nat) : Nat → Nat → Pair → Pair → Pair
  | 0, _, _, acc => acc
  | fuel + 1, n, base, acc =>
      if n == 0 then acc
      else smulAux p fuel (n / 2) (cantorAdd p base base)
             (if n % 2 == 1 then cantorAdd p acc base else acc)

-- Fuel 96: W at p=71 has bit length 84.
def smul (p n : Nat) (D : Pair) : Pair := smulAux p 96 n D zeroPair

-- Mumford validity only; u separability is not required for banked
-- witnesses (b at p=71 has non-separable u).  Generator separability
-- is checked in checkGen, where reduction identification needs it.
def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 14
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []

structure PrimeRow where
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat

/-- Generators reduced mod p (negative coefficients as p-1). -/
def gen0 (_p : Nat) : Pair := ([0, 1], [1])
def gen1 (_p : Nat) : Pair := ([1, 1, 1], [1, 2])
def gen2 (p : Nat) : Pair := ([1, p - 1, 1], [1, 0, 2])
def gen3 (_p : Nat) : Pair := ([1, 0, 0, 1, 0, 0, 1], [1, 2])
def gen4 (p : Nat) : Pair :=
  ([1, p - 1, 0, 1, p - 1, 1, 0, p - 1, 1], [1, 0, 0, 0, 0, 2])

def row19 : PrimeRow := ⟨19, 1353189024076392720, 1, 270637804815278544, 270637804815278544⟩
def row29 : PrimeRow := ⟨29, 304049189447949450160, 1, 60809837889589890032, 60809837889589890032⟩
def row37 : PrimeRow := ⟨37, 10218079373954278245120, 1, 2043615874790855649024, 2043615874790855649024⟩
def row47 : PrimeRow := ⟨47, 195485623749740754906330, 1, 39097124749948150981266, 39097124749948150981266⟩
def row71 : PrimeRow := ⟨71, 70306263598920329232991680, 1, 14061252719784065846598336, 14061252719784065846598336⟩

/-- Banked b_i = W * gen_i, per prime (Python own-Cantor + Sage
    verbatim agreement).  h_p = b_{p,0}. -/
def b19_0 : Pair := ([1, 7, 3, 1, 2, 17, 13, 8, 18, 5, 4, 18, 16, 9, 1], [18, 10, 2, 7, 3, 10, 18, 8, 5, 2, 15, 3, 3, 17])
def b19_1 : Pair := ([1, 7, 3, 1, 2, 17, 13, 8, 18, 5, 4, 18, 16, 9, 1], [1, 9, 17, 12, 16, 9, 1, 11, 14, 17, 4, 16, 16, 2])
def b19_2 : Pair := ([8, 1, 0, 8, 5, 8, 12, 9, 11, 4, 13, 17, 8, 13, 1], [0, 11, 3, 2, 9, 1, 14, 17, 0, 17, 16, 1, 14, 16])
def b19_3 : Pair := ([1, 7, 3, 1, 2, 17, 13, 8, 18, 5, 4, 18, 16, 9, 1], [18, 10, 2, 7, 3, 10, 18, 8, 5, 2, 15, 3, 3, 17])
def b19_4 : Pair := ([1, 7, 3, 1, 2, 17, 13, 8, 18, 5, 4, 18, 16, 9, 1], [1, 9, 17, 12, 16, 9, 1, 11, 14, 17, 4, 16, 16, 2])
def b29_0 : Pair := ([14, 0, 4, 14, 8, 6, 28, 7, 19, 1, 6, 0, 16, 6, 1], [0, 14, 3, 20, 27, 22, 11, 0, 8, 10, 7, 2, 13, 5])
def b29_1 : Pair := ([14, 0, 4, 14, 8, 6, 28, 7, 19, 1, 6, 0, 16, 6, 1], [0, 15, 26, 9, 2, 7, 18, 0, 21, 19, 22, 27, 16, 24])
def b29_2 : Pair := ([14, 0, 4, 14, 8, 6, 28, 7, 19, 1, 6, 0, 16, 6, 1], [0, 14, 3, 20, 27, 22, 11, 0, 8, 10, 7, 2, 13, 5])
def b29_3 : Pair := ([14, 0, 4, 14, 8, 6, 28, 7, 19, 1, 6, 0, 16, 6, 1], [0, 14, 3, 20, 27, 22, 11, 0, 8, 10, 7, 2, 13, 5])
def b29_4 : Pair := ([22, 21, 15, 4, 9, 4, 27, 26, 2, 20, 13, 10, 8, 19, 1], [13, 26, 22, 15, 13, 11, 7, 25, 6, 24, 14, 6, 1, 1])
def b37_0 : Pair := ([28, 11, 34, 26, 29, 21, 33, 33, 12, 14, 31, 20, 19, 19, 1], [6, 22, 30, 36, 23, 36, 33, 32, 15, 35, 4, 14, 29, 16])
def b37_1 : Pair := ([28, 11, 34, 26, 29, 21, 33, 33, 12, 14, 31, 20, 19, 19, 1], [6, 22, 30, 36, 23, 36, 33, 32, 15, 35, 4, 14, 29, 16])
def b37_2 : Pair := ([28, 11, 34, 26, 29, 21, 33, 33, 12, 14, 31, 20, 19, 19, 1], [31, 15, 7, 1, 14, 1, 4, 5, 22, 2, 33, 23, 8, 21])
def b37_3 : Pair := ([28, 11, 34, 26, 29, 21, 33, 33, 12, 14, 31, 20, 19, 19, 1], [6, 22, 30, 36, 23, 36, 33, 32, 15, 35, 4, 14, 29, 16])
def b37_4 : Pair := ([28, 11, 34, 26, 29, 21, 33, 33, 12, 14, 31, 20, 19, 19, 1], [31, 15, 7, 1, 14, 1, 4, 5, 22, 2, 33, 23, 8, 21])
def b47_0 : Pair := ([3, 35, 16, 36, 25, 15, 4, 38, 26, 42, 32, 33, 36, 28, 1], [17, 13, 15, 40, 22, 28, 8, 26, 4, 31, 25, 40, 19, 45])
def b47_1 : Pair := ([43, 32, 12, 12, 36, 22, 1, 12, 17, 16, 8, 23, 41, 31, 1], [30, 34, 43, 32, 24, 46, 30, 39, 30, 32, 23, 28, 17, 36])
def b47_2 : Pair := ([43, 32, 12, 12, 36, 22, 1, 12, 17, 16, 8, 23, 41, 31, 1], [17, 13, 4, 15, 23, 1, 17, 8, 17, 15, 24, 19, 30, 11])
def b47_3 : Pair := ([3, 35, 16, 36, 25, 15, 4, 38, 26, 42, 32, 33, 36, 28, 1], [17, 13, 15, 40, 22, 28, 8, 26, 4, 31, 25, 40, 19, 45])
def b47_4 : Pair := ([1], [])
def b71_0 : Pair := ([29, 41, 2, 43, 9, 38, 12, 5, 50, 64, 42, 49, 26, 42, 1], [1, 51, 15, 65, 24, 59, 31, 30, 51, 22, 27, 26, 69, 70])
def b71_1 : Pair := ([29, 41, 2, 43, 9, 38, 12, 5, 50, 64, 42, 49, 26, 42, 1], [1, 51, 15, 65, 24, 59, 31, 30, 51, 22, 27, 26, 69, 70])
def b71_2 : Pair := ([1], [])
def b71_3 : Pair := ([29, 41, 2, 43, 9, 38, 12, 5, 50, 64, 42, 49, 26, 42, 1], [70, 20, 56, 6, 47, 12, 40, 41, 20, 49, 44, 45, 2, 1])
def b71_4 : Pair := ([12, 14, 70, 19, 61, 19, 32, 4, 57, 34, 70, 9, 52, 55, 1], [63, 17, 2, 34, 53, 25, 65, 43, 9, 68, 25, 28, 31, 18])
def banked19 : List Pair := [b19_0, b19_1, b19_2, b19_3, b19_4]
def banked29 : List Pair := [b29_0, b29_1, b29_2, b29_3, b29_4]
def banked37 : List Pair := [b37_0, b37_1, b37_2, b37_3, b37_4]
def banked47 : List Pair := [b47_0, b47_1, b47_2, b47_3, b47_4]
def banked71 : List Pair := [b71_0, b71_1, b71_2, b71_3, b71_4]

/-- Coefficient matrix C, rows per prime: b_i = C[p][i] * b_{p,0}. -/
def coeffMat : List (List Nat) := [[1, 4, 3, 1, 4], [1, 4, 1, 1, 3], [1, 1, 4, 1, 4], [1, 2, 3, 1, 0], [1, 1, 0, 4, 2]]
/-- Inverse of C mod 5. -/
def invMat : List (List Nat) := [[1, 1, 3, 3, 3], [3, 3, 1, 3, 0], [3, 4, 4, 4, 0], [4, 1, 3, 0, 2], [0, 1, 2, 2, 0]]

def checkGen (r : PrimeRow) (gen b : Pair) : Bool :=
  r.N == 5 ^ r.k * r.m && r.W == 5 ^ (r.k - 1) * r.m
    && !(r.m % 5 == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen && validPair r.p b
    && (xgcd r.p 64 gen.1 (deriv r.p gen.1)).1 == [1]
    && smul r.p r.W gen == b

def checkCoeffs (r : PrimeRow) (bs : List Pair)
    (coeffs : List Nat) : Bool :=
  match bs, coeffs with
  | [b0, b1, b2, b3, b4], [c0, c1, c2, c3, c4] =>
      validPair r.p b0 && validPair r.p b1 && validPair r.p b2
        && validPair r.p b3 && validPair r.p b4
        && !(b0 == zeroPair) && smul r.p 5 b0 == zeroPair
        && b0 == smul r.p c0 b0 && b1 == smul r.p c1 b0
        && b2 == smul r.p c2 b0 && b3 == smul r.p c3 b0
        && b4 == smul r.p c4 b0
  | _, _ => false

def nthNat : List Nat → Nat → Nat
  | [], _ => 0
  | x :: _, 0 => x
  | _ :: xs, n + 1 => nthNat xs n

def nthRow : List (List Nat) → Nat → List Nat
  | [], _ => []
  | x :: _, 0 => x
  | _ :: xs, n + 1 => nthRow xs n

def matEntry (A B : List (List Nat)) (i j : Nat) : Nat :=
  (List.range 5).foldl
    (fun acc kk => (acc + nthNat (nthRow A i) kk
                          * nthNat (nthRow B kk) j) % 5) 0

def checkMatrix : Bool :=
  (List.range 5).all (fun i => (List.range 5).all (fun j =>
    matEntry coeffMat invMat i j == (if i == j then 1 else 0)
      && matEntry invMat coeffMat i j == (if i == j then 1 else 0)))

-- Per-generator theorems: one big smul each (memory bound).
theorem checkGen19_0 : checkGen row19 (gen0 19) b19_0 = true := by decide +kernel
theorem checkGen19_1 : checkGen row19 (gen1 19) b19_1 = true := by decide +kernel
theorem checkGen19_2 : checkGen row19 (gen2 19) b19_2 = true := by decide +kernel
theorem checkGen19_3 : checkGen row19 (gen3 19) b19_3 = true := by decide +kernel
theorem checkGen19_4 : checkGen row19 (gen4 19) b19_4 = true := by decide +kernel
theorem checkGen29_0 : checkGen row29 (gen0 29) b29_0 = true := by decide +kernel
theorem checkGen29_1 : checkGen row29 (gen1 29) b29_1 = true := by decide +kernel
theorem checkGen29_2 : checkGen row29 (gen2 29) b29_2 = true := by decide +kernel
theorem checkGen29_3 : checkGen row29 (gen3 29) b29_3 = true := by decide +kernel
theorem checkGen29_4 : checkGen row29 (gen4 29) b29_4 = true := by decide +kernel
theorem checkGen37_0 : checkGen row37 (gen0 37) b37_0 = true := by decide +kernel
theorem checkGen37_1 : checkGen row37 (gen1 37) b37_1 = true := by decide +kernel
theorem checkGen37_2 : checkGen row37 (gen2 37) b37_2 = true := by decide +kernel
theorem checkGen37_3 : checkGen row37 (gen3 37) b37_3 = true := by decide +kernel
theorem checkGen37_4 : checkGen row37 (gen4 37) b37_4 = true := by decide +kernel
theorem checkGen47_0 : checkGen row47 (gen0 47) b47_0 = true := by decide +kernel
theorem checkGen47_1 : checkGen row47 (gen1 47) b47_1 = true := by decide +kernel
theorem checkGen47_2 : checkGen row47 (gen2 47) b47_2 = true := by decide +kernel
theorem checkGen47_3 : checkGen row47 (gen3 47) b47_3 = true := by decide +kernel
theorem checkGen47_4 : checkGen row47 (gen4 47) b47_4 = true := by decide +kernel
theorem checkGen71_0 : checkGen row71 (gen0 71) b71_0 = true := by decide +kernel
theorem checkGen71_1 : checkGen row71 (gen1 71) b71_1 = true := by decide +kernel
theorem checkGen71_2 : checkGen row71 (gen2 71) b71_2 = true := by decide +kernel
theorem checkGen71_3 : checkGen row71 (gen3 71) b71_3 = true := by decide +kernel
theorem checkGen71_4 : checkGen row71 (gen4 71) b71_4 = true := by decide +kernel
theorem checkCoeffs19 : checkCoeffs row19 banked19 (nthRow coeffMat 0) = true := by decide +kernel
theorem checkCoeffs29 : checkCoeffs row29 banked29 (nthRow coeffMat 1) = true := by decide +kernel
theorem checkCoeffs37 : checkCoeffs row37 banked37 (nthRow coeffMat 2) = true := by decide +kernel
theorem checkCoeffs47 : checkCoeffs row47 banked47 (nthRow coeffMat 3) = true := by decide +kernel
theorem checkCoeffs71 : checkCoeffs row71 banked71 (nthRow coeffMat 4) = true := by decide +kernel
theorem checkMatrix_true : checkMatrix = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed. -/
structure SaturationT15 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p)
    (gamma0 gamma1 gamma2 gamma3 gamma4 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 n2 n3 n4 : Nat,
    (∃ D : JQ, addJ (addJ (addJ (addJ (smulJ n0 gamma0)
                                      (smulJ n1 gamma1))
                                 (smulJ n2 gamma2))
                            (smulJ n3 gamma3))
                       (smulJ n4 gamma4) = smulJ 5 D) →
    5 ∣ n0 ∧ 5 ∣ n1 ∧ 5 ∣ n2 ∧ 5 ∣ n3 ∧ 5 ∣ n4

#print axioms checkGen19_0
#print axioms checkGen71_4
#print axioms checkCoeffs71
#print axioms checkMatrix_true

end Lane1295Sat
