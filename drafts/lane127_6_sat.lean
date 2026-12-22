/-!
  lane127_6_sat.lean -- EMITTED by drafts/lane127_6_sat.py, UNCHECKED
  (no local Lean this lane; serialized main/GHA slot only).
  CAS-only label: the Python mirror of these exact definitions
  (incl. fuel) passes; this file itself has NOT been Lean-checked.

  Finite saturation certificate, slice t=5, Gamma=<D0,D3>
  (D0: u=y, v=1; D3: u=1+y+y^2, v=1), ell in {3,5}.
  Maximal-order witness form (no Sylow/H enumeration): for each
  line e in F_ell^2 a row (ell,p,N,k,m,W,e) with N=ell^k*m,
  ell∤m, W=ell^(k-1)*m, and the finite check
    W*(e0*D0bar+e1*D3bar) != 0  in Mumford/Cantor arithmetic mod p,
    (ell*W)*(e0*D0bar+e1*D3bar) == 0   (N-consistency),
  plus f_5 separable mod p, generator pairs valid+separable, and
  the witness pair equal to the banked pair (binding).
  Lines covered: ell=3 all of (1,0),(0,1),(1,1),(1,2);
  ell=5 all of (1,0),(0,1),(1,1),(1,2),(1,3),(1,4).

  Transfer (LABELLED, not proved here; fields of
  Saturation244T5 below): Cantor add/mul on valid Mumford pairs
  is the Jacobian group law with ([1],[]) = identity and
  Mumford uniqueness; reduction J(Q)->J(F_p) is a homomorphism
  sending D0,D3 to the named pairs at p in {5,17,23};
  N annihilates J(F_p) for the row N (i.e. #J(F_p)=N).
  Given those, e0*D0+e1*D3 = ell*D would reduce and scale by W
  to N*Dbar=0, contradicting the witness; covering all lines
  gives Gamma ∩ ell*J(Q) = ell*Gamma, ell=3 and ell=5.
  Quote only whole; never bare "saturation proved in Lean".

  Prelude-only (no imports), decide +kernel, never native_decide.
  Expected axioms for certCheck_true: none/propext only.
-/

namespace Lane1276Sat

/-- Polynomial over F_p: coefficients low-to-high, trimmed. -/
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

/-- Polynomial division with fuel (64 in cert; Python mirror
    asserts fuel never exhausted on cert data). -/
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

/-- f_5 = 1 + 4y + ... + 4y^9 reduced mod p. -/
def fOf (p : Nat) : Poly :=
  trim ([1, 4, 4, 4, 4, 4, 4, 4, 4, 4].map (fun c => c % p))

abbrev Pair := Poly × Poly

def zeroPair : Pair := ([1], [])

def normPair (p : Nat) (D : Pair) : Pair :=
  let u := monic p D.1
  (u, if u.length > 1 then pmod p D.2 u else [])

def reduceLoop (p : Nat) : Nat → Poly → Poly → Pair
  | 0, u, v => normPair p (u, v)
  | fuel + 1, u, v =>
      if u.length - 1 > 4 then
        let u2 := monic p (pdivmod p 64 (psub p (fOf p) (pmul p v v)) u).1
        let v2 := if u2.length > 1
                  then pmod p (v.map (fun x => (p - x) % p)) u2 else []
        reduceLoop p fuel u2 v2
      else normPair p (u, v)

/-- Cantor addition on Mumford pairs for X^2 = f_5(y) over F_p. -/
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

def smul (p n : Nat) (D : Pair) : Pair := smulAux p 32 n D zeroPair

def validPair (p : Nat) (D : Pair) : Bool :=
  !(D.1 == []) && lead D.1 == 1 && D.1.length - 1 <= 4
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

/-- Generators reduced mod p (coefficients already < p for p ≥ 5). -/
def gen0 : Pair := ([0, 1], [1])
def gen1 : Pair := ([1, 1, 1], [1])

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
  [⟨3, 5, 603, 2, 67, 201, 1, 0⟩,
    ⟨3, 5, 603, 2, 67, 201, 1, 1⟩,
    ⟨3, 5, 603, 2, 67, 201, 1, 2⟩,
    ⟨3, 23, 268200, 2, 29800, 89400, 0, 1⟩,
    ⟨5, 17, 68450, 2, 2738, 13690, 1, 0⟩,
    ⟨5, 17, 68450, 2, 2738, 13690, 0, 1⟩,
    ⟨5, 17, 68450, 2, 2738, 13690, 1, 1⟩,
    ⟨5, 17, 68450, 2, 2738, 13690, 1, 2⟩,
    ⟨5, 17, 68450, 2, 2738, 13690, 1, 3⟩,
    ⟨5, 23, 268200, 2, 10728, 53640, 1, 4⟩]

/-- Banked witness Mumford pairs, same order as `rows`
    (Python own-Cantor + Sage verbatim agreement). -/
def bankedWitnesses : List Pair :=
  [([4, 1, 1, 1, 1], [1, 1, 2, 4]),
    ([4, 1, 1, 1, 1], [1, 1, 2, 4]),
    ([4, 1, 1, 1, 1], [1, 1, 2, 4]),
    ([8, 0, 9, 19, 1], [1, 22, 18]),
    ([8, 15, 1, 16, 1], [8, 4, 0, 6]),
    ([8, 15, 1, 16, 1], [8, 4, 0, 6]),
    ([5, 4, 14, 0, 1], [2, 4, 12, 8]),
    ([5, 4, 14, 0, 1], [15, 13, 5, 9]),
    ([8, 15, 1, 16, 1], [9, 13, 0, 11]),
    ([8, 14, 7, 20, 1], [3, 11, 11])]

def certCheck : Bool :=
  rows.length == bankedWitnesses.length
    && (rows.zip bankedWitnesses).all (fun rb => checkRow rb.1 rb.2)
    -- line coverage, ell = 3 and ell = 5
    && ([(1, 0), (0, 1), (1, 1), (1, 2)] : List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 3 && r.e0 == e.1 && r.e1 == e.2))
    && ([(1, 0), (0, 1), (1, 1), (1, 2), (1, 3), (1, 4)] :
         List (Nat × Nat)).all
         (fun e => rows.any (fun r => r.ell == 5 && r.e0 == e.1 && r.e1 == e.2))

theorem certCheck_true : certCheck = true := by decide +kernel

/-- Labelled transfer fields.  NO instance is claimed in this
    file; each field is the exact unformalised input a consumer
    must supply (statement-only pattern).  `J`/`red`/`gamma`
    are parameters, never existentials. -/
structure Saturation244T5 (J : Nat → Type) (JQ : Type)
    (red : (p : Nat) → JQ → J p) (gamma0 gamma1 : JQ)
    (smulJ : Nat → JQ → JQ) (addJ : JQ → JQ → JQ) where
  /-- Cantor arithmetic = Jacobian group law at p ∈ {5,17,23},
      zeroPair = identity, Mumford uniqueness (nonzero pair
      is a nonzero class), smul = scalar multiplication. -/
  cantorCorrect : Prop
  /-- Reduction is a homomorphism J(Q) → J(F_p) sending
      gamma0 ↦ gen0, gamma1 ↦ gen1 at each row prime. -/
  reductionHom : Prop
  /-- Row N annihilates J(F_p) (from #J(F_p) = N). -/
  annihilator : Prop
  /-- Conclusion shape: Gamma ∩ ell*J(Q) = ell*Gamma for
      ell ∈ {3,5}, Gamma = ⟨gamma0, gamma1⟩ basis-only. -/
  saturation : ∀ ell n0 n1 : Nat, (ell = 3 ∨ ell = 5) →
    (∃ D : JQ, addJ (smulJ n0 gamma0) (smulJ n1 gamma1) = smulJ ell D) →
    ell ∣ n0 ∧ ell ∣ n1

#print axioms certCheck_true

end Lane1276Sat
