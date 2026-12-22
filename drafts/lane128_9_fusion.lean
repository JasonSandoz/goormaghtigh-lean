/-!
  lane128_9_fusion.lean -- EMITTED by drafts/lane128_9_fusion.py,
  UNCHECKED (no local Lean this lane; serialized main/GHA slot
  only).  CAS-only label: the Python mirror of these exact
  definitions (incl. fuel) passes; this file itself has NOT been
  Lean-checked.  promotions=0, true_ann=0 regardless of any
  future EXIT:0 here: this certifies finite shadows only.

  (A) C13 saturation, maximal-order witness form, ell=3,
  Gamma=<D0,D5> basis-only (D0: u=y, v=1; D5: u=1+y+y^2+y^3+y^4,
  v=1), genus 12.  For each line e in F_3^2 a row (ell,p,N,k,m,W,e)
  with N=ell^k*m, ell∤m, W=ell^(k-1)*m, and the finite check
    W*(e0*D0bar+e1*D5bar) != 0  in Mumford/Cantor arithmetic mod p,
    (ell*W)*(e0*D0bar+e1*D5bar) == 0   (N-consistency),
  plus f_13 separable mod p, generator pairs valid+separable, and
  the witness pair equal to the banked pair (binding).
  Rows: p=3 lines (0,1),(1,1),(1,2) W=176384; p=7 line (1,0)
  W=4440680234.  p=ell is legitimate: only good reduction,
  reduction hom, and N annihilating J(F_p) are consumed.
  Transfer LABELLED (fields of SaturationC13 below, no instance
  claimed): Cantor = Jacobian group law + Mumford uniqueness;
  reduction hom sending D0,D5 to the named pairs at p in {3,7};
  row N annihilates J(F_p).  Given those, covering all four lines
  gives Gamma ∩ 3*J(Q) = 3*Gamma for basis-only Gamma.  This is
  the saturation input S1c/Route B consumes; it discharges no
  Coleman label and is not a promotion.

  (B) C13 Coleman finite shadows bound to the pinned export:
  gate dot = 760*3^10 exactly on reps, shadow 6354 unique mod 3^8
  (never quote mod 3^10), L2 double/inverse shadows 3141/1386
  distinct mod 3^8 with nonzero plain dots.  Presence of these
  finite facts is not label discharge (L1/L2/L3/S1/shape whole).

  Prelude-only (no imports), decide +kernel only.
  Expected axioms: none/propext only.
-/

namespace Lane1289Fusion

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

/-- f_13 = 1 + 4y + ... + 4y^25 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
         4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 12 then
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

def smul (p n : Nat) (D : Pair) : Pair := smulAux p 40 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 12
    && D.2.length < D.1.length
    && pmod p (psub p (pmul p D.2 D.2) (fOf p)) D.1 == []
    && (xgcd p 64 D.1 (deriv p D.1)).1 == [1]

structure Row where
  ell : Nat
  p : Nat
  N : Nat
  k : Nat
  m : Nat
  W : Nat
  e0 : Nat
  e1 : Nat

def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1, 1, 1], [1])

def witness (r : Row) : Pair :=
  smul r.p r.W (cantorAdd r.p (smul r.p r.e0 gen0) (smul r.p r.e1 gen1))

def checkRow (r : Row) (banked : Pair) : Bool :=
  r.N == r.ell ^ r.k * r.m && r.W == r.ell ^ (r.k - 1) * r.m
    && !(r.m % r.ell == 0)
    && (xgcd r.p 64 (fOf r.p) (deriv r.p (fOf r.p))).1 == [1]
    && validPair r.p gen0 && validPair r.p gen1
    && !(witness r == zeroPair)
    && witness r == banked
    && smul r.p (r.ell * r.W)
         (cantorAdd r.p (smul r.p r.e0 gen0) (smul r.p r.e1 gen1))
       == zeroPair

def rows : List Row :=
  [⟨3, 3, 529152, 1, 176384, 176384, 0, 1⟩,
    ⟨3, 3, 529152, 1, 176384, 176384, 1, 1⟩,
    ⟨3, 3, 529152, 1, 176384, 176384, 1, 2⟩,
    ⟨3, 7, 13322040702, 1, 4440680234, 4440680234, 1, 0⟩]

def bankedWitnesses : List Pair :=
  [([1, 0, 2, 0, 0, 0, 1, 0, 1, 2, 1, 1, 1], [0, 2, 0, 1, 2, 0, 0, 2, 0, 2, 0, 2]),
    ([1, 0, 2, 0, 0, 0, 1, 0, 1, 2, 1, 1, 1], [0, 2, 0, 1, 2, 0, 0, 2, 0, 2, 0, 2]),
    ([1, 0, 2, 0, 0, 0, 1, 0, 1, 2, 1, 1, 1], [0, 1, 0, 2, 1, 0, 0, 1, 0, 1, 0, 1]),
    ([1, 1, 4, 3, 1, 4, 0, 2, 1, 4, 0, 0, 1], [0, 0, 3, 5, 4, 4, 5, 6, 3, 5, 0, 5])]

def certCheck : Bool :=
  rows.length == bankedWitnesses.length
    && (rows.zip bankedWitnesses).all (fun rb => checkRow rb.1 rb.2)
    && ([(1, 0), (0, 1), (1, 1), (1, 2)] : List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 3 && r.e0 == e.1 && r.e1 == e.2))

theorem certCheck_true : certCheck = true := by decide +kernel

/-- C13 Coleman log reps (pinned export, scaling exponent -2):
    shadow certified mod 3^8 only. -/
def logRowC13 : List Nat := [4536, 24381, 17091, 25218, 53352, 5670, 18927, 37692, 42282, 52569, 12474, 8397, 36036, 13515, 43458, 27681, 18704, 11321, 3944, 8071, 12736, 6748, 8712, 2304]

theorem gate_dot_c13 :
    logRowC13[0]! + 19476 * logRowC13[23]! = 760 * 3 ^ 10 := by
  decide +kernel

theorem shadow_mod3pow8_c13 :
    (logRowC13[0]! + 6354 * logRowC13[23]!) % 3 ^ 10 = 0
    ∧ 19476 % 3 ^ 8 = 6354 := by decide +kernel

theorem l2_shadows_distinct_c13 :
    (6354 : Nat) ≠ 3141 ∧ (6354 : Nat) ≠ 1386 ∧ (3141 : Nat) ≠ 1386
    ∧ (logRowC13[0]! + 29385 * logRowC13[23]!) % 3 ^ 10 = 37422
    ∧ (logRowC13[0]! + 27630 * logRowC13[23]!) % 3 ^ 10 = 9234 := by
  decide +kernel

/-- Labelled transfer fields; NO instance claimed. -/
structure SaturationC13 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  cantorCorrect : Prop
  reductionHom : Prop
  annihilator : Prop
  saturation : ∀ n0 n1 : Nat,
    (∃ D : JQ, addJ (smulJ n0 gamma0) (smulJ n1 gamma1) = smulJ 3 D) →
    3 ∣ n0 ∧ 3 ∣ n1

#print axioms certCheck_true
#print axioms gate_dot_c13
#print axioms shadow_mod3pow8_c13
#print axioms l2_shadows_distinct_c13

end Lane1289Fusion
