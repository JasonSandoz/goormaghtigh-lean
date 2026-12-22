/-
t10 phi finite layer, generator emitted.  Do not hand edit.
Sole writer: drafts/gen_phi_bridge.py, curve selector t10.
Row order is the log order, the greedy rank increasing
provenance order, never sorted.  Every number below derives
from the two pinned inputs through the generator.

Pinned inputs, sha256:
  phi log drafts/delta_unit_legendre_t10_20261220.log
    6f83fec2cd53e9f8c68ea3583a1e4b85b6c4d972b75f4d4d5180dffeb547918c
  selmer export drafts/t10_selmer_fast_v3.json
    339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf
RESULT fields quoted with quote characters removed, not
verbatim:
  RESULT delta_unit t10 rank=10 t=10 dunit_hi=0 rows=10 pmax_used=19 GRH_class=open slack=5

Ceiling, whole: this file is the t10 phi finite layer
only.  The delta_unit upper bound zero conclusion is
conditional on labelled inputs that are absent from this
file.  delta_class is open at t10 with honest slack value
five, and a shave of three is owed conditional on
unproved two-tower finiteness if that route is taken.
Rank bound use is provisional on the unit-identification
field and on the true-generator field, both spelled out
here and neither discharged here.  The sigma and
condition-two route at t10 is not de-conditioned by this
file, and the GRH label is unmoved.  Nothing in this file
claims a total delta conclusion, a removed GRH label, or
a closed t10.  Phi contributes zero submittable bytes
until the full acceptance gate for this prototype passes.

Packaging decision recorded: the scaled unit coefficients
below enter as unidentified transcribed data.  Their
identification with the true unit generators of the field
is an explicit labelled field owed by a future labelled
layer, and no corollary may be quoted from this file
without that identification field discharged or carried.

Finite layer only: no labelled structure and no corollary
are stated here.  The owed labelled fields are the unit
identification field, the Dedekind rows field, the
symbol-is-Legendre field including the inverse-of-two
scaling, and the delta_unit bound field with its rank and
torsion accounting.  Their types are to be written and
reviewed before any of them is stated.

Generator-asserted items that rowOk does not check: each
row prime p is prime, and p divides no coefficient
denominator.  At t10 the denominators lie in the set
containing one and two, so p odd covers the denominator
item; both items are owed to the future Dedekind rows
field type.  The conditions rowOk checks are not claimed
to be the whole of the Dedekind hypotheses.

Inverse witness orientation: invMasks entry i is row i
of the inverse of the mask matrix, bit r of that entry
is the inverse matrix entry in row i and column r, and
it selects cert row r.  inv_ok states the combo form of
inverse times mask matrix equals identity over the field
of two elements: the xor of the cert masks selected by
invMasks entry i equals the unit mask two to the i.
ker_trivial derives triviality of the kernel of the ten
cert masks from inv_ok by the fuel induction lemma stack
below, with no core bitwise operations named and no case
enumeration decide.  It is a statement about the ten
transcribed masks only; the ceiling above is unchanged.
-/

namespace GoormaghtighH2PhiT10

def t10t : Nat := 10

def t10deg : Nat := 19

def t10index : Nat := 512

def t10Sfin : List Nat := [2, 3, 3253, 346501, 17594986063, 58665747109]

def t10slackB : Nat := 5

/-- Twice the transcribed unit coefficients, ascending,
ten rows of length nineteen.  Unidentified data: see the
header packaging decision. -/
def unitCoeffs2 : List (List Int) :=
  [
    [-2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0],
    [-6, -18, 4, -24, -24, -8, -34, -14, -4, -22, 2, -6, -21, -6, -24, -23, -11, -23, -7],
    [-142, -140, -8, -26, -146, -120, -4, -44, -152, -102, -1, -60, -157, -81, 3, -85, -153, -59, -6],
    [22, 0, 26, -4, 22, 6, 14, 8, 16, 8, 13, 10, 11, 18, 2, 17, 9, 16, 5],
    [10, 10, 26, 26, 36, 46, 42, 52, 44, 46, 39, 30, 28, 13, 14, 4, 0, 3, 1],
    [-34, 78, 12, 48, -60, 40, 10, 80, -32, 4, -7, 67, 24, 0, -18, 18, 59, 17, 0],
    [-50, -26, -64, -12, -42, -48, -8, -44, -30, -50, -9, -82, -10, -54, -20, -57, 5, -58, -22],
    [-70, 4, -24, -100, -2, 30, -74, -42, 10, -70, -55, 20, -41, -56, 17, -38, -88, 0, 8],
    [10, 16, 12, 0, -4, 10, 28, 32, 26, 24, 21, 2, -28, -48, -49, -39, -27, -15, -3]
  ]

/-- Certificate rows as (p, h, mask), mask the sum over i
of bits i times two to the i, in log order. -/
def certRows : List (Nat × List Nat × Nat) :=
  [
    (5, [3, 3, 1], 620),
    (5, [4, 3, 1], 292),
    (7, [4, 1], 463),
    (7, [6, 1], 963),
    (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637),
    (11, [6, 6, 3, 1], 829),
    (13, [4, 1], 588),
    (13, [8, 2, 1], 40),
    (17, [9, 3, 1], 170),
    (19, [4, 1], 993)
  ]

/-- Inverse rows: entry i is row i of the inverse of the
mask matrix, bit r selecting cert row r.  See header. -/
def invMasks : List Nat := [330, 585, 63, 193, 347, 65, 76, 969, 124, 242]

def certMasks : List Nat := certRows.map fun row => row.2.2

/-- Trim trailing zeros; the zero polynomial is []. -/
def trim : List Nat -> List Nat
  | [] => []
  | [x] => if x == 0 then [] else [x]
  | x :: y :: ys =>
      match trim (y :: ys) with
      | [] => if x == 0 then [] else [x]
      | z :: zs => x :: z :: zs

def addMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], b => trim (b.map fun c => c % p)
  | a, [] => trim (a.map fun c => c % p)
  | x :: xs, y :: ys => trim ((x + y) % p :: addMod p xs ys)

def subMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], b => trim (b.map fun c => (p - c % p) % p)
  | a, [] => trim (a.map fun c => c % p)
  | x :: xs, y :: ys =>
      trim (((x % p) + p - (y % p)) % p :: subMod p xs ys)

def scaleMod (p c : Nat) (a : List Nat) : List Nat :=
  trim (a.map fun x => (x * c) % p)

/-- Schoolbook product, coefficients reduced mod p at
each step.  Structural recursion on the first factor. -/
def mulMod (p : Nat) : List Nat -> List Nat -> List Nat
  | [], _ => []
  | x :: xs, b => addMod p (scaleMod p x b) (0 :: mulMod p xs b)

def lastOrZero : List Nat -> Nat
  | [] => 0
  | [x] => x
  | _ :: xs => lastOrZero xs

def shiftPoly : Nat -> List Nat -> List Nat
  | 0, a => a
  | k + 1, a => 0 :: shiftPoly k a

/-- Remainder modulo a monic polynomial, fuel bounded.
Each step cancels the leading coefficient, so the degree
drops; the fuel supplied by modPoly is the input length
plus two.  The divisor must be monic: rowOk checks this
for h, and gcdFuel normalises its divisor.  Fuel
exhaustion returns the trimmed input; in divisibility
position that fails the equality with [] unless the
input was already [], and symbol residues are
re-reduced by powMod before classification. -/
def modFuel : Nat -> Nat -> List Nat -> List Nat -> List Nat
  | 0, p, a, _ => trim (a.map fun c => c % p)
  | fuel + 1, p, a, h =>
      let a' := trim (a.map fun c => c % p)
      if decide (a'.length < h.length) then a'
      else if h == [] then a'
      else
        let k := a'.length - h.length
        let c := lastOrZero a'
        modFuel fuel p
          (subMod p a' (shiftPoly k (scaleMod p c h))) h

def modPoly (p : Nat) (a h : List Nat) : List Nat :=
  modFuel (a.length + 2) p a h

def powNat (p : Nat) : Nat -> Nat
  | 0 => 1
  | n + 1 => p * powNat p n

/-- Binary exponentiation mod h, recursing on exponent
bits by halving, never unary.  Fuel sixty-four covers
every exponent below two to the sixty-four; rowOk checks
that bound for the symbol exponent.  Fuel exhaustion on
a positive exponent returns the empty sentinel, which
fails the symbol classification. -/
def powModFuel :
    Nat -> Nat -> List Nat -> Nat -> List Nat -> List Nat
  | _, _, _, 0, _ => [1]
  | 0, _, _, _ + 1, _ => []
  | fuel + 1, p, base, e + 1, h =>
      let half :=
        powModFuel fuel p
          (modPoly p (mulMod p base base) h) ((e + 1) / 2) h
      if (e + 1) % 2 == 1 then
        modPoly p (mulMod p half base) h
      else
        half

def powMod (p : Nat) (base : List Nat) (e : Nat)
    (h : List Nat) : List Nat :=
  powModFuel 64 p (modPoly p base h) e h

/-- Binary exponentiation of a natural mod p, fuel
bounded, for the leading coefficient inverse in
monicPoly.  Fuel exhaustion returns zero. -/
def powModNatFuel : Nat -> Nat -> Nat -> Nat -> Nat
  | _, _, _, 0 => 1
  | 0, _, _, _ + 1 => 0
  | fuel + 1, p, c, e + 1 =>
      let half := powModNatFuel fuel p ((c * c) % p) ((e + 1) / 2)
      if (e + 1) % 2 == 1 then (half * c) % p else half

def monicPoly (p : Nat) (a : List Nat) : List Nat :=
  let a' := trim (a.map fun c => c % p)
  if a' == [] then []
  else
    scaleMod p (powModNatFuel 16 p (lastOrZero a') (p - 2)) a'

/-- Euclidean gcd mod p, fuel bounded.  The divisor is
normalised to monic before each reduction: modFuel
cancels the leading term assuming a monic divisor, and
successive remainders are generally non-monic, so
reducing modulo the raw remainder need not drop the
degree and would exhaust fuel into the sentinel.  The
monic normalisation uses the Fermat inverse of the
leading coefficient, valid for prime p and nonzero
leading coefficient, both holding for the emitted rows
with primality generator-asserted.  Fuel exhaustion
returns the empty sentinel, which is not [1] and so
fails the irreducibility check, never passes it. -/
def gcdFuel :
    Nat -> Nat -> List Nat -> List Nat -> List Nat
  | 0, _, _, _ => []
  | fuel + 1, p, a, b =>
      let b' := trim (b.map fun c => c % p)
      if b' == [] then monicPoly p a
      else gcdFuel fuel p b' (modPoly p a (monicPoly p b'))

/-- Gcd with fuel deg h plus two, written as h.length
plus one since deg h is h.length minus one. -/
def gcdPoly (p : Nat) (a h : List Nat) : List Nat :=
  gcdFuel (h.length + 1) p a h

/-- Irreducibility by the gcd of x to the p to the i
minus x with h equalling [1], for i from one to half
the degree of h.  The current power is carried along. -/
def irredFuel :
    Nat -> Nat -> List Nat -> List Nat -> Bool
  | 0, _, _, _ => true
  | n + 1, p, cur, h =>
      let cur' := powMod p cur p h
      (gcdPoly p (subMod p cur' [0, 1]) h == [1])
        && irredFuel n p cur' h

def irreducible (p : Nat) (h : List Nat) : Bool :=
  irredFuel ((h.length - 1) / 2) p (modPoly p [0, 1] h) h

def intCoeffMod (p : Nat) : Int -> Nat
  | Int.ofNat n => n % p
  | Int.negSucc n => (p - ((n + 1) % p)) % p

/-- One symbol bit from scaled coefficients: multiply by
the inverse of two mod p, namely (p + 1) / 2 for odd p,
reduce mod h, raise to (p to the deg h minus one) / 2.
Exactly [1] gives bit zero, exactly [p - 1] gives bit
one, anything else, including a zero residue, gives
none and so fails the row check. -/
def symbolBit (p : Nat) (h : List Nat)
    (coeffs : List Int) : Option Nat :=
  let scaled :=
    coeffs.map fun c => (intCoeffMod p c * ((p + 1) / 2)) % p
  let r := modPoly p scaled h
  if r == [] then none
  else
    let s := powMod p r ((powNat p (h.length - 1) - 1) / 2) h
    if s == [1] then some 0
    else if s == [p - 1] then some 1
    else none

def symbolMaskAux (p : Nat) (h : List Nat) :
    List (List Int) -> Nat -> Option Nat
  | [], _ => some 0
  | coeffs :: rest, bit =>
      match symbolBit p h coeffs,
          symbolMaskAux p h rest (bit * 2) with
      | some b, some m => some (b * bit + m)
      | _, _ => none

def symbolMask (p : Nat) (h : List Nat) : Option Nat :=
  symbolMaskAux p h unitCoeffs2 1

/-- Row validity.  Primality of p and the denominator
item are generator-asserted, not checked here; see the
header.  The polynomial g is z to the nineteen plus
four times the sum of z to the i for i below nineteen,
coefficients ascending, reduced mod p. -/
def rowOk (row : Nat × List Nat × Nat) : Bool :=
  let p := row.1
  let h := row.2.1
  let mask := row.2.2
  decide (p ≤ 2000)
    && (p % 2 == 1)
    && !(t10index % p == 0)
    && !(t10Sfin.contains p)
    && decide (2 ≤ h.length)
    && decide (h.length ≤ 19)
    && (lastOrZero h == 1)
    && (h.all fun c => decide (c < p))
    && (modPoly p
          (trim (List.replicate 19 (4 % p)
            ++ [1 % p])) h == [])
    && irreducible p h
    && decide (powNat p (h.length - 1)
          ≤ 18446744073709551616)
    && (symbolMask p h == some mask)

/-- Row4 re-split assembly piece: implication only,
no kernel computation.  The hypothesis types are
exactly the decide pieces' conclusions; row4 counts
as proved only when all 20 pieces pass and this
chain is cited (swarm119 section 5).  Generator
emitted; see drafts/swarm119_phi_row4_resplit.md. -/
def bitsValue : List Nat -> Nat -> Nat
  | [], _ => 0
  | b :: bs, bit => b * bit + bitsValue bs (bit * 2)

/-- Local nil/cons relation between coefficient rows
and symbol bits.  List.Forall₂ is not in the
import-free Init prelude, so it is not used here. -/
inductive SymbolBits (p : Nat) (h : List Nat) :
    List (List Int) -> List Nat -> Prop
  | nil : SymbolBits p h [] []
  | cons {c : List Int} {b : Nat}
      {rows : List (List Int)} {bits : List Nat} :
      symbolBit p h c = some b
        -> SymbolBits p h rows bits
        -> SymbolBits p h (c :: rows) (b :: bits)

theorem symbolMaskAux_of_symbolBits {p : Nat} {h : List Nat}
    {rows : List (List Int)} {bits : List Nat}
    (H : SymbolBits p h rows bits) (bit : Nat) :
    symbolMaskAux p h rows bit
      = some (bitsValue bits bit) := by
  induction H generalizing bit with
  | nil => rfl
  | cons hc _ ih => simp [symbolMaskAux, bitsValue, hc, ih]

theorem irredFuel_succ_eq (n p : Nat) (cur h : List Nat) :
    irredFuel (n + 1) p cur h =
      ((gcdPoly p (subMod p (powMod p cur p h) [0, 1]) h
          == [1])
        && irredFuel n p (powMod p cur p h) h) := rfl

theorem rowOk_of_parts {p : Nat} {h : List Nat} {mask : Nat}
    (hA : (decide (p ≤ 2000)
      && (p % 2 == 1)
      && !(t10index % p == 0)
      && !(t10Sfin.contains p)
      && decide (2 ≤ h.length)
      && decide (h.length ≤ 19)
      && (lastOrZero h == 1)
      && (h.all fun c => decide (c < p))
      && (modPoly p
            (trim (List.replicate 19 (4 % p)
              ++ [1 % p])) h == [])) = true)
    (hI : irreducible p h = true)
    (hP : decide (powNat p (h.length - 1)
            ≤ 18446744073709551616) = true)
    (hS : (symbolMask p h == some mask) = true) :
    rowOk (p, h, mask) = true := by
  show (decide (p ≤ 2000)
      && (p % 2 == 1)
      && !(t10index % p == 0)
      && !(t10Sfin.contains p)
      && decide (2 ≤ h.length)
      && decide (h.length ≤ 19)
      && (lastOrZero h == 1)
      && (h.all fun c => decide (c < p))
      && (modPoly p
            (trim (List.replicate 19 (4 % p)
              ++ [1 % p])) h == [])
      && irreducible p h
      && decide (powNat p (h.length - 1)
            ≤ 18446744073709551616)
      && (symbolMask p h == some mask)) = true
  simp only [hA, hI, hP, hS, Bool.true_and]

theorem row4_irreducible_of
    (row4_cur0 : modPoly 7 [0, 1] [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [0, 1])
    (row4_irred_step_1 : powMod 7 [0, 1] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [0, 0, 0, 0, 0, 0, 0, 1])
    (row4_irred_step_2 : powMod 7 [0, 0, 0, 0, 0, 0, 0, 1] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [2, 2, 6, 1, 3, 0, 3, 5, 6, 2, 6, 1, 1, 6, 3, 6, 5])
    (row4_irred_step_3 : powMod 7 [2, 2, 6, 1, 3, 0, 3, 5, 6, 2, 6, 1, 1, 6, 3, 6, 5] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [0, 6, 3, 0, 3, 4, 3, 2, 2, 5, 4, 0, 1, 0, 1, 3, 1])
    (row4_irred_step_4 : powMod 7 [0, 6, 3, 0, 3, 4, 3, 2, 2, 5, 4, 0, 1, 0, 1, 3, 1] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [5, 6, 4, 0, 6, 4, 0, 2, 6, 4, 3, 6, 2, 1, 5, 4, 5])
    (row4_irred_step_5 : powMod 7 [5, 6, 4, 0, 6, 4, 0, 2, 6, 4, 3, 6, 2, 1, 5, 4, 5] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [1, 2, 4, 5, 0, 3, 0, 1, 2, 2, 1, 6, 1, 6, 1, 4, 1])
    (row4_irred_step_6 : powMod 7 [1, 2, 4, 5, 0, 3, 0, 1, 2, 2, 1, 6, 1, 6, 1, 4, 1] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [0, 6, 3, 4, 1, 5, 6, 6, 0, 2, 0, 4, 2, 5, 1, 0, 2])
    (row4_irred_step_7 : powMod 7 [0, 6, 3, 4, 1, 5, 6, 6, 0, 2, 0, 4, 2, 5, 1, 0, 2] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [3, 6, 5, 4, 6, 1, 6, 1, 3, 2, 4, 1, 1, 2, 5, 4, 4])
    (row4_irred_step_8 : powMod 7 [3, 6, 5, 4, 6, 1, 6, 1, 3, 2, 4, 1, 1, 2, 5, 4, 4] 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = [6, 5, 2, 3, 2, 0, 0, 1, 1, 2, 0, 5, 6, 5, 5, 3])
    (row4_irred_gcd_1 :
      (gcdPoly 7 (subMod 7 [0, 0, 0, 0, 0, 0, 0, 1] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_2 :
      (gcdPoly 7 (subMod 7 [2, 2, 6, 1, 3, 0, 3, 5, 6, 2, 6, 1, 1, 6, 3, 6, 5] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_3 :
      (gcdPoly 7 (subMod 7 [0, 6, 3, 0, 3, 4, 3, 2, 2, 5, 4, 0, 1, 0, 1, 3, 1] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_4 :
      (gcdPoly 7 (subMod 7 [5, 6, 4, 0, 6, 4, 0, 2, 6, 4, 3, 6, 2, 1, 5, 4, 5] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_5 :
      (gcdPoly 7 (subMod 7 [1, 2, 4, 5, 0, 3, 0, 1, 2, 2, 1, 6, 1, 6, 1, 4, 1] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_6 :
      (gcdPoly 7 (subMod 7 [0, 6, 3, 4, 1, 5, 6, 6, 0, 2, 0, 4, 2, 5, 1, 0, 2] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_7 :
      (gcdPoly 7 (subMod 7 [3, 6, 5, 4, 6, 1, 6, 1, 3, 2, 4, 1, 1, 2, 5, 4, 4] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true)
    (row4_irred_gcd_8 :
      (gcdPoly 7 (subMod 7 [6, 5, 2, 3, 2, 0, 0, 1, 1, 2, 0, 5, 6, 5, 5, 3] [0, 1]) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [1]) = true) :
    irreducible 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = true := by
  unfold irreducible
  rw [show ([6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1].length - 1) / 2 = 8 from rfl, row4_cur0,
    irredFuel_succ_eq, row4_irred_step_1, row4_irred_gcd_1]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_2, row4_irred_gcd_2]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_3, row4_irred_gcd_3]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_4, row4_irred_gcd_4]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_5, row4_irred_gcd_5]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_6, row4_irred_gcd_6]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_7, row4_irred_gcd_7]
  simp only [Bool.true_and]
  rw [irredFuel_succ_eq, row4_irred_step_8, row4_irred_gcd_8]
  simp only [Bool.true_and]
  rfl

theorem row4_symbolMask_of
    (row4_symbol_bit_0 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] = some 1)
    (row4_symbol_bit_1 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0] = some 0)
    (row4_symbol_bit_2 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-6, -18, 4, -24, -24, -8, -34, -14, -4, -22, 2, -6, -21, -6, -24, -23, -11, -23, -7] = some 1)
    (row4_symbol_bit_3 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-142, -140, -8, -26, -146, -120, -4, -44, -152, -102, -1, -60, -157, -81, 3, -85, -153, -59, -6] = some 1)
    (row4_symbol_bit_4 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [22, 0, 26, -4, 22, 6, 14, 8, 16, 8, 13, 10, 11, 18, 2, 17, 9, 16, 5] = some 1)
    (row4_symbol_bit_5 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [10, 10, 26, 26, 36, 46, 42, 52, 44, 46, 39, 30, 28, 13, 14, 4, 0, 3, 1] = some 1)
    (row4_symbol_bit_6 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-34, 78, 12, 48, -60, 40, 10, 80, -32, 4, -7, 67, 24, 0, -18, 18, 59, 17, 0] = some 1)
    (row4_symbol_bit_7 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-50, -26, -64, -12, -42, -48, -8, -44, -30, -50, -9, -82, -10, -54, -20, -57, 5, -58, -22] = some 0)
    (row4_symbol_bit_8 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [-70, 4, -24, -100, -2, 30, -74, -42, 10, -70, -55, 20, -41, -56, 17, -38, -88, 0, 8] = some 0)
    (row4_symbol_bit_9 : symbolBit 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] [10, 16, 12, 0, -4, 10, 28, 32, 26, 24, 21, 2, -28, -48, -49, -39, -27, -15, -3] = some 1) :
    symbolMask 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = some 637 := by
  unfold symbolMask
  show symbolMaskAux 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1]
      [
        [-2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [-2, -2, 0, 0, 0, 0, 0, 0, 0, 0, -3, -1, 0, 0, 0, 0, 0, 0, 0],
        [-6, -18, 4, -24, -24, -8, -34, -14, -4, -22, 2, -6, -21, -6, -24, -23, -11, -23, -7],
        [-142, -140, -8, -26, -146, -120, -4, -44, -152, -102, -1, -60, -157, -81, 3, -85, -153, -59, -6],
        [22, 0, 26, -4, 22, 6, 14, 8, 16, 8, 13, 10, 11, 18, 2, 17, 9, 16, 5],
        [10, 10, 26, 26, 36, 46, 42, 52, 44, 46, 39, 30, 28, 13, 14, 4, 0, 3, 1],
        [-34, 78, 12, 48, -60, 40, 10, 80, -32, 4, -7, 67, 24, 0, -18, 18, 59, 17, 0],
        [-50, -26, -64, -12, -42, -48, -8, -44, -30, -50, -9, -82, -10, -54, -20, -57, 5, -58, -22],
        [-70, 4, -24, -100, -2, 30, -74, -42, 10, -70, -55, 20, -41, -56, 17, -38, -88, 0, 8],
        [10, 16, 12, 0, -4, 10, 28, 32, 26, 24, 21, 2, -28, -48, -49, -39, -27, -15, -3]] 1 = some 637
  exact symbolMaskAux_of_symbolBits
    (SymbolBits.cons row4_symbol_bit_0
      (SymbolBits.cons row4_symbol_bit_1
        (SymbolBits.cons row4_symbol_bit_2
          (SymbolBits.cons row4_symbol_bit_3
            (SymbolBits.cons row4_symbol_bit_4
              (SymbolBits.cons row4_symbol_bit_5
                (SymbolBits.cons row4_symbol_bit_6
                  (SymbolBits.cons row4_symbol_bit_7
                    (SymbolBits.cons row4_symbol_bit_8
                      (SymbolBits.cons row4_symbol_bit_9
                        SymbolBits.nil)))))))))) 1

theorem row_ok_4_of
    (row4_shape_div : (decide (7 ≤ 2000)
      && (7 % 2 == 1)
      && !(t10index % 7 == 0)
      && !(t10Sfin.contains 7)
      && decide (2 ≤ [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1].length)
      && decide ([6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1].length ≤ 19)
      && (lastOrZero [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == 1)
      && ([6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1].all fun c => decide (c < 7))
      && (modPoly 7
            (trim (List.replicate 19 (4 % 7)
              ++ [1 % 7])) [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] == [])) = true)
    (row4_pow_bound :
      decide (powNat 7 ([6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1].length - 1)
        ≤ 18446744073709551616) = true)
    (row4_irreducible : irreducible 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = true)
    (row4_symbolMask : symbolMask 7 [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1] = some 637) :
    rowOk (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637) = true := by
  exact rowOk_of_parts row4_shape_div row4_irreducible
    row4_pow_bound (by simp [row4_symbolMask])

end GoormaghtighH2PhiT10
