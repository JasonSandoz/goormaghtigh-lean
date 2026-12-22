/-!
  lane128_6_sat.lean -- EMITTED by drafts/lane128_6_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=8 (genus 7),
  Gamma=<D0,D3,D5> (D0: u=y, D3: u=1+y+y^2, D5: u=1+y+y^2+y^3+y^4,
  all v=1), ell=3 (Coleman prime at t8).  Shared maximal-order
  witness form: per prime p in {11,19,37}, N=#J(F_p)=3^k*m, 3∤m,
  W=3^(k-1)*m, banked b_i = W*Dbar_i (checkGen, one big smul per
  generator -- 9 total, split into per-generator decide+kernel
  theorems to bound kernel memory; cf. t5 lane127_6 single
  certCheck: EXIT:0 in 73s but maxRSS 12.5 GB, run 51192351753).
  checkLines: 3*b_i=0 (N-consistency) and sum e_i*b_i != 0 for
  each assigned line e; assigned lines over the three primes are
  all 13 lines of F_3^3 (coverageCheck).  Since
  W*(sum e_i Dbar_i) = sum e_i b_i, a covered line gives
  sum e_i D_i ∉ 3*J(Q) (else reduce and scale by W: N*Dbar=0);
  all lines covered gives Gamma ∩ 3*J(Q) = 3*Gamma, basis-only.

  Transfer (LABELLED, not proved here; fields of SaturationT8):
  Cantor add/mul on valid Mumford pairs is the Jacobian group law
  with ([1],[]) = identity and Mumford uniqueness; reduction
  J(Q)->J(F_p) is a homomorphism sending D0,D3,D5 to the named
  pairs at p in {11,19,37}; N annihilates J(F_p) (i.e. #J(F_p)=N).
  Quote only whole; never bare "saturation proved in Lean".

  Prelude-only (no imports), decide +kernel, never native_decide.
  Expected axioms: none/propext only.  Slot: kind=lean,
  target=drafts/lane128_6_sat.lean, inner_timeout_seconds=900,
  timeout_minutes=30; accept EXIT:0 + axioms subset standard,
  sorryAx = fail.  If OOM/timeout, the per-generator split already
  isolates which (p,gen) theorem dies; do not merge back into one
  certCheck.
-/

namespace Lane1286Sat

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

/-- f_8 = 1 + 4y + ... + 4y^15 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 7 then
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
  reduceLoop p 16 u v

def smulAux (p : Nat) : Nat → Nat → Pair → Pair → Pair
  | 0, _, _, acc => acc
  | fuel + 1, n, base, acc =>
      if n == 0 then acc
      else smulAux p fuel (n / 2) (cantorAdd p base base)
             (if n % 2 == 1 then cantorAdd p acc base else acc)

/-- Fuel 48: W at p=37 has bit length 35 (t5's 32 would exhaust). -/
def smul (p n : Nat) (D : Pair) : Pair := smulAux p 48 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 7
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []
    && (xgcd p 64 D.1 (deriv p D.1)).1 == [1]

structure PrimeRow where
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat

/-- Generators reduced mod p (coefficients < p for p ≥ 11). -/
def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1], [1])
def gen2 : Pair := ([1, 1, 1, 1, 1], [1])

def row11 : PrimeRow := ⟨11, 21561804, 2, 2395756, 7187268⟩
def row19 : PrimeRow := ⟨19, 1041527808, 4, 12858368, 347175936⟩
def row37 : PrimeRow := ⟨37, 100755096240, 1, 33585032080, 33585032080⟩

/-- Banked b_i = W * gen_i, per prime (Python own-Cantor + Sage
    verbatim agreement). -/
def b11_0 : Pair := ([10, 8, 10, 1, 1, 3, 0, 1], [4, 1, 9, 2, 7, 8, 1])
def b11_1 : Pair := ([10, 8, 10, 1, 1, 3, 0, 1], [4, 1, 9, 2, 7, 8, 1])
def b11_2 : Pair := ([1], [])
def b19_0 : Pair := ([2, 14, 6, 12, 3, 14, 18, 1], [11, 4, 10, 7, 1, 0, 1])
def b19_1 : Pair := ([2, 14, 6, 12, 3, 14, 18, 1], [11, 4, 10, 7, 1, 0, 1])
def b19_2 : Pair := ([2, 14, 6, 12, 3, 14, 18, 1], [8, 15, 9, 12, 18, 0, 18])
def b37_0 : Pair := ([1], [])
def b37_1 : Pair := ([6, 35, 7, 28, 1, 16, 30, 1], [36, 29, 24, 14, 24, 12, 17])
def b37_2 : Pair := ([6, 35, 7, 28, 1, 16, 30, 1], [36, 29, 24, 14, 24, 12, 17])
def banked11 : List Pair := [b11_0, b11_1, b11_2]
def banked19 : List Pair := [b19_0, b19_1, b19_2]
def banked37 : List Pair := [b37_0, b37_1, b37_2]

/-- Lines assigned to each prime (first covering prime). -/
def lines11 : List (Nat × Nat × Nat) := [(0, 1, 0), (0, 1, 1), (0, 1, 2), (1, 0, 0), (1, 0, 1), (1, 0, 2), (1, 1, 0), (1, 1, 1), (1, 1, 2)]
def lines19 : List (Nat × Nat × Nat) := [(0, 0, 1), (1, 2, 1), (1, 2, 2)]
def lines37 : List (Nat × Nat × Nat) := [(1, 2, 0)]

def checkGen (r : PrimeRow) (gen b : Pair) : Bool :=
  r.N == 3 ^ r.k * r.m && r.W == 3 ^ (r.k - 1) * r.m
    && !(r.m % 3 == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen && validPair r.p b
    && smul r.p r.W gen == b

def combo (p : Nat) (b0 b1 b2 : Pair) (e : Nat × Nat × Nat) : Pair :=
  cantorAdd p (cantorAdd p (smul p e.1 b0) (smul p e.2.1 b1))
              (smul p e.2.2 b2)

def checkLines (r : PrimeRow) (bs : List Pair)
    (lines : List (Nat × Nat × Nat)) : Bool :=
  match bs with
  | [b0, b1, b2] =>
      validPair r.p b0 && validPair r.p b1 && validPair r.p b2
        && smul r.p 3 b0 == zeroPair
        && smul r.p 3 b1 == zeroPair
        && smul r.p 3 b2 == zeroPair
        && lines.all (fun e => !(combo r.p b0 b1 b2 e == zeroPair))
  | _ => false

def coverageCheck : Bool :=
  ([(0, 0, 1), (0, 1, 0), (0, 1, 1), (0, 1, 2), (1, 0, 0),
    (1, 0, 1), (1, 0, 2), (1, 1, 0), (1, 1, 1), (1, 1, 2),
    (1, 2, 0), (1, 2, 1), (1, 2, 2)] : List (Nat × Nat × Nat)).all
    (fun e => lines11.any (fun x => x == e)
              || lines19.any (fun x => x == e)
              || lines37.any (fun x => x == e))

-- Per-generator theorems: one big smul each (memory bound).
theorem checkGen11_0 : checkGen row11 gen0 b11_0 = true := by decide +kernel
theorem checkGen11_1 : checkGen row11 gen1 b11_1 = true := by decide +kernel
theorem checkGen11_2 : checkGen row11 gen2 b11_2 = true := by decide +kernel
theorem checkGen19_0 : checkGen row19 gen0 b19_0 = true := by decide +kernel
theorem checkGen19_1 : checkGen row19 gen1 b19_1 = true := by decide +kernel
theorem checkGen19_2 : checkGen row19 gen2 b19_2 = true := by decide +kernel
theorem checkGen37_0 : checkGen row37 gen0 b37_0 = true := by decide +kernel
theorem checkGen37_1 : checkGen row37 gen1 b37_1 = true := by decide +kernel
theorem checkGen37_2 : checkGen row37 gen2 b37_2 = true := by decide +kernel
theorem checkLines11 : checkLines row11 banked11 lines11 = true := by decide +kernel
theorem checkLines19 : checkLines row19 banked19 lines19 = true := by decide +kernel
theorem checkLines37 : checkLines row37 banked37 lines37 = true := by decide +kernel
theorem coverage_true : coverageCheck = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed. -/
structure SaturationT8 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 gamma2 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 n2 : Nat,
    (∃ D : JQ, addJ (addJ (smulJ n0 gamma0) (smulJ n1 gamma1))
                     (smulJ n2 gamma2) = smulJ 3 D) →
    3 ∣ n0 ∧ 3 ∣ n1 ∧ 3 ∣ n2

#print axioms checkGen11_0
#print axioms checkGen37_2
#print axioms checkLines37
#print axioms coverage_true

end Lane1286Sat
