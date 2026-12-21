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

/-- Kernel triviality routine.  Own fuel-recursive bit
operations using only remainder and division by two,
Bool.xor, and lists; no core bitwise operation is named,
so no pin-drifting bitwise lemma names are relied on.
Fuel is the dimension throughout. -/
def pow2 : Nat -> Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

/-- Parity of the bitwise and of the low n bits: the
field-of-two-elements dot product of two masks.  Reads
only the low n bits of each argument. -/
def dotF : Nat -> Nat -> Nat -> Bool
  | 0, _, _ => false
  | n + 1, a, b =>
      Bool.xor ((a % 2 == 1) && (b % 2 == 1))
        (dotF n (a / 2) (b / 2))

/-- Xor of the low n bits, as a natural below pow2 n. -/
def xorF : Nat -> Nat -> Nat -> Nat
  | 0, _, _ => 0
  | n + 1, a, b =>
      (if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
        then 1 else 0) + 2 * xorF n (a / 2) (b / 2)

/-- Xor of the masks in ms selected by the bits of s:
bit j of the result is the sum over r of bit r of s
times bit j of the r-th mask, over the field of two
elements.  Bits of s beyond the list are ignored. -/
def comboF (n : Nat) : Nat -> List Nat -> Nat
  | _, [] => 0
  | s, m :: ms =>
      if s % 2 = 1
        then xorF n m (comboF n (s / 2) ms)
        else comboF n (s / 2) ms

/-- Unit masks one, two, four, and so on, built
recursively to match the vanishing induction below. -/
def unitMasks : Nat -> List Nat
  | 0 => []
  | n + 1 => 1 :: (unitMasks n).map (fun u => 2 * u)

/-- Inverse witness in combo form: inverse times mask
matrix equals identity, row by row as mask equalities.
This is the side kernel triviality consumes. -/
theorem inv_ok :
    invMasks.map (fun s => comboF 10 s certMasks)
      = unitMasks 10 := by
  decide +kernel

/-- L1: own list-map membership lemmas, so no core
lemma names are relied on. -/
theorem exists_of_mem_map {α β : Type} {f : α -> β}
    {l : List α} {y : β} (h : y ∈ l.map f) :
    ∃ x ∈ l, f x = y := by
  revert h
  induction l with
  | nil => intro h; cases h
  | cons x xs ih =>
    intro h
    simp only [List.map_cons, List.mem_cons] at h
    cases h with
    | inl h => exact ⟨x, by simp, h.symm⟩
    | inr h =>
      cases ih h with
      | intro x' hx' =>
        cases hx' with
        | intro hxmem hxeq =>
          exact ⟨x', by
            simp only [List.mem_cons]
            exact Or.inr hxmem, hxeq⟩

theorem mem_map_of_mem {α β : Type} {f : α -> β}
    {x : α} {l : List α} (h : x ∈ l) :
    f x ∈ l.map f := by
  revert h
  induction l with
  | nil => intro h; cases h
  | cons y ys ih =>
    intro h
    simp only [List.mem_cons] at h
    simp only [List.map_cons, List.mem_cons]
    cases h with
    | inl h => exact Or.inl (by rw [h])
    | inr h => exact Or.inr (ih h)

/-- L2: dot against the zero mask vanishes. -/
theorem dotF_zero_left :
    ∀ (n : Nat) (b : Nat), dotF n 0 b = false := by
  intro n
  induction n with
  | zero => intro b; rfl
  | succ n ih => intro b; simp [dotF, ih]

/-- L3: parity is linear in the first argument over
xorF.  Fuel induction; the step is a Bool identity in
the three low bits and the two tail dots, closed by
cases on all five Bools.  No bounds are needed. -/
theorem dotF_xorF :
    ∀ (n a b e : Nat),
      dotF n (xorF n a b) e
        = Bool.xor (dotF n a e) (dotF n b e) := by
  intro n
  induction n with
  | zero => intro a b e; rfl
  | succ n ih =>
    intro a b e
    have hx : xorF (n + 1) a b
        = (if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
            then 1 else 0)
          + 2 * xorF n (a / 2) (b / 2) := rfl
    have hmod : (xorF (n + 1) a b) % 2
        = if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
            then 1 else 0 := by
      rw [hx]
      by_cases hc :
          Bool.xor (a % 2 == 1) (b % 2 == 1) = true <;>
        simp [hc] <;> omega
    have hdiv : (xorF (n + 1) a b) / 2
        = xorF n (a / 2) (b / 2) := by
      rw [hx]
      by_cases hc :
          Bool.xor (a % 2 == 1) (b % 2 == 1) = true <;>
        simp [hc] <;> omega
    have hd : ∀ x y : Nat, dotF (n + 1) x y
        = Bool.xor ((x % 2 == 1) && (y % 2 == 1))
            (dotF n (x / 2) (y / 2)) :=
      fun x y => rfl
    rw [hd, hd, hd, hmod, hdiv, ih]
    cases ha : (a % 2 == 1) <;>
      cases hb : (b % 2 == 1) <;>
      cases he : (e % 2 == 1) <;>
      cases hx2 : dotF n (a / 2) (e / 2) <;>
      cases hy2 : dotF n (b / 2) (e / 2) <;> rfl

/-- L4: a combo of masks each orthogonal to e is
orthogonal to e.  No bound on s or on the list length
is needed for the proof. -/
theorem dotF_comboF {n : Nat} {e : Nat} :
    ∀ (ms : List Nat) (s : Nat),
      (∀ m ∈ ms, dotF n m e = false) ->
      dotF n (comboF n s ms) e = false := by
  intro ms
  induction ms with
  | nil => intro s _; exact dotF_zero_left n e
  | cons m ms ih =>
    intro s h
    have hm : dotF n m e = false := h m (by simp)
    have htail : ∀ x ∈ ms, dotF n x e = false :=
      fun x hx => h x (by
        simp only [List.mem_cons]
        exact Or.inr hx)
    by_cases hs : s % 2 = 1
    · have hcombo : comboF n s (m :: ms)
          = xorF n m (comboF n (s / 2) ms) := by
        simp [comboF, hs]
      rw [hcombo, dotF_xorF, hm, ih (s / 2) htail]
      rfl
    · have hcombo : comboF n s (m :: ms)
          = comboF n (s / 2) ms := by
        simp [comboF, hs]
      rw [hcombo]
      exact ih (s / 2) htail

/-- L5: unit-mask steps for the vanishing induction. -/
theorem dotF_succ_one (n e : Nat) :
    dotF (n + 1) 1 e = (e % 2 == 1) := by
  show Bool.xor (e % 2 == 1) (dotF n 0 (e / 2))
      = (e % 2 == 1)
  rw [dotF_zero_left]
  cases h : (e % 2 == 1) <;> rfl

theorem dotF_succ_double (n u e : Nat) :
    dotF (n + 1) (2 * u) e = dotF n u (e / 2) := by
  show Bool.xor (((2 * u) % 2 == 1) && (e % 2 == 1))
      (dotF n ((2 * u) / 2) (e / 2)) = dotF n u (e / 2)
  have h1 : (2 * u) % 2 = 0 := by omega
  have h2 : (2 * u) / 2 = u := by omega
  rw [h1, h2]

/-- L6: vanishing against all unit masks, below the
bound, forces zero.  The bound is sharp: dotF reads
only low bits, so without it pow2 n is a
counterexample. -/
theorem eq_zero_of_dotF_units :
    ∀ {n e : Nat}, e < pow2 n ->
      (∀ u ∈ unitMasks n, dotF n u e = false) -> e = 0 := by
  intro n
  induction n with
  | zero =>
    intro e he _
    have hpow : pow2 0 = 1 := rfl
    omega
  | succ n ih =>
    intro e he h
    have h1 : dotF (n + 1) 1 e = false :=
      h 1 (by simp [unitMasks])
    rw [dotF_succ_one] at h1
    have heven : e % 2 = 0 := by
      by_cases hmod : e % 2 = 1
      · rw [hmod] at h1
        cases h1
      · omega
    have htail : ∀ u ∈ unitMasks n,
        dotF n u (e / 2) = false := by
      intro u hu
      have hmem : 2 * u ∈ unitMasks (n + 1) := by
        show 2 * u
            ∈ 1 :: (unitMasks n).map (fun u => 2 * u)
        simp only [List.mem_cons]
        exact Or.inr (mem_map_of_mem hu)
      have hdu := h (2 * u) hmem
      rwa [dotF_succ_double] at hdu
    have hbound : e / 2 < pow2 n := by
      have hpow : pow2 (n + 1) = 2 * pow2 n := rfl
      omega
    have hhalf : e / 2 = 0 := ih hbound htail
    omega

/-- Kernel triviality of the ten transcribed cert
masks, from inv_ok via L1, L4, and L6.  A statement
about these masks only; see the header ceiling. -/
theorem ker_trivial (e : Nat) (he : e < 1024)
    (h : ∀ m ∈ certMasks, dotF 10 m e = false) :
    e = 0 := by
  apply eq_zero_of_dotF_units (n := 10) he
  intro u hu
  have hu' : u ∈ invMasks.map
      (fun s => comboF 10 s certMasks) := by
    rw [inv_ok]; exact hu
  cases exists_of_mem_map hu' with
  | intro s hs =>
    cases hs with
    | intro _ hs_eq =>
      rw [← hs_eq]
      exact dotF_comboF certMasks s h

/-- Row form of ker_trivial, for consumers that talk
about cert rows rather than masks. -/
theorem ker_trivial_rows (e : Nat) (he : e < 1024)
    (h : ∀ r ∈ certRows, dotF 10 r.2.2 e = false) :
    e = 0 := by
  apply ker_trivial e he
  intro m hm
  have hm' : m ∈ certRows.map (fun row => row.2.2) := hm
  cases exists_of_mem_map hm' with
  | intro r hr =>
    cases hr with
    | intro hrmem hreq =>
      rw [← hreq]
      exact h r hrmem

/-- Per-row rowOk checks, cheap-first by h degree with
the degree seventeen row last; each decide +kernel
carries one row only.  rows_ok below is assembled by
rewriting with these, with no decide over certRows.all. -/
theorem row_ok_2 : rowOk (7, [4, 1], 463) = true := by
  decide +kernel

theorem row_ok_3 : rowOk (7, [6, 1], 963) = true := by
  decide +kernel

theorem row_ok_6 : rowOk (13, [4, 1], 588) = true := by
  decide +kernel

theorem row_ok_9 : rowOk (19, [4, 1], 993) = true := by
  decide +kernel

theorem row_ok_0 : rowOk (5, [3, 3, 1], 620) = true := by
  decide +kernel

theorem row_ok_1 : rowOk (5, [4, 3, 1], 292) = true := by
  decide +kernel

theorem row_ok_7 : rowOk (13, [8, 2, 1], 40) = true := by
  decide +kernel

theorem row_ok_8 : rowOk (17, [9, 3, 1], 170) = true := by
  decide +kernel

theorem row_ok_5 : rowOk (11, [6, 6, 3, 1], 829) = true := by
  decide +kernel

theorem row_ok_4 : rowOk (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637) = true := by
  decide +kernel

theorem rows_ok : certRows.all rowOk = true := by
  show (rowOk (5, [3, 3, 1], 620) &&
      rowOk (5, [4, 3, 1], 292) &&
      rowOk (7, [4, 1], 463) &&
      rowOk (7, [6, 1], 963) &&
      rowOk (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637) &&
      rowOk (11, [6, 6, 3, 1], 829) &&
      rowOk (13, [4, 1], 588) &&
      rowOk (13, [8, 2, 1], 40) &&
      rowOk (17, [9, 3, 1], 170) &&
      rowOk (19, [4, 1], 993) && true) = true
  simp only [row_ok_0, row_ok_1, row_ok_2, row_ok_3, row_ok_4, row_ok_5, row_ok_6, row_ok_7, row_ok_8, row_ok_9, Bool.true_and]

theorem shape_ok :
    certRows.length = 10
      ∧ unitCoeffs2.length = 10
      ∧ (unitCoeffs2.all fun r => r.length == 19) = true
      ∧ certMasks.length = 10
      ∧ invMasks.length = 10
      ∧ (certMasks.all fun m => decide (m < 1024)) = true
      ∧ (invMasks.all fun s => decide (s < 1024)) = true
      ∧ (certMasks.all fun m => !(m == 0)) = true
      ∧ (invMasks.all fun s => !(s == 0)) = true := by
  decide +kernel

theorem a0_row_ok :
    unitCoeffs2.head? = some [-2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] := by
  decide +kernel

theorem constants_ok :
    t10t = 10 ∧ t10deg = 19
      ∧ t10index = 512
      ∧ t10slackB = 5 := by
  decide +kernel

end GoormaghtighH2PhiT10

#print axioms GoormaghtighH2PhiT10.inv_ok
#print axioms GoormaghtighH2PhiT10.ker_trivial
#print axioms GoormaghtighH2PhiT10.ker_trivial_rows
#print axioms GoormaghtighH2PhiT10.rows_ok
#print axioms GoormaghtighH2PhiT10.shape_ok
#print axioms GoormaghtighH2PhiT10.a0_row_ok
#print axioms GoormaghtighH2PhiT10.constants_ok
