/-
  PoitouGateAndChecker -- DELTA ONLY, benchmark prototype, UNCHECKED.

  Purpose: benchmark the Lean kernel cost of consuming the t12 BDDF
  certificate (148992 verified degree-1 witnesses, 148991 scored
  after dropping the S record p = 1677323, margin +2.183851) before
  investing in the Poitou analytic core.  This file is the M6 + M5
  gate/checker layer only:

  1. Kronecker-packed norm check alpha * alpha' = sign * p in
     Z[z]/(g24), g24 = z^23 + 4 z^22 + ... + 4, with per-witness
     digit-bound guard and naive-convolution fallback.
  2. Packed-Nat witness encoding: one Nat literal per witness
     (fields and signed coefficients packed base 2^64), so a chunk
     of 512 witnesses is 512 Nat literals, not ~5e6 Int AST nodes.
  3. t12 gate constants as scaled integers (x 10^6): certified
     weight lower bound, ceiling, margin, chunk arithmetic.
  4. A 512-witness benchmark chunk (replicated concrete t12
     witness) whose decide lemma is the throughput measurement.
     Replicated witnesses deliberately bypass the sorting check;
     sortedness/dedupe is checked separately on real chunks.

  Ceiling, whole: no Poitou explicit formula, no primality check,
  no ideal identification (alpha) = (p, z - r), no real witness
  records in tree yet.  delta_paid = 0, GRH label retained.
  Acceptance for the parent dispatch: EXIT:0 plus wall time and
  peak RSS of the benchmark decide lemma, extrapolated to
  291 chunks of 512 against the 30 min / 7 GB LTS budget.

  No imports: core Lean only.  No double-quote characters.
-/

namespace PoitouGate

abbrev Coeffs := List Int

def kronBase : Int := 2 ^ 128

def addC : Coeffs -> Coeffs -> Coeffs
  | [], bs => bs
  | as, [] => as
  | a :: as, b :: bs => (a + b) :: addC as bs

def scaleC (c : Int) (as : Coeffs) : Coeffs :=
  as.map (c * ·)

def naiveMul : Coeffs -> Coeffs -> Coeffs
  | [], _ => []
  | c :: cs, bs => addC (scaleC c bs) (0 :: naiveMul cs bs)

def evalC (x : Int) (cs : Coeffs) : Int :=
  cs.reverse.foldl (fun acc c => acc * x + c) 0

def unpackSigned (B : Int) : Nat -> Int -> Coeffs
  | 0, _ => []
  | k + 1, x =>
      let d0 := x % B
      let d := if d0 > B / 2 then d0 - B else d0
      d :: unpackSigned B k ((x - d) / B)

def maxAbs (cs : Coeffs) : Int :=
  cs.foldl (fun acc c => max acc (if c < 0 then -c else c)) 0

def kronBoundOk (as bs : Coeffs) : Bool :=
  decide ((as.length : Int) * maxAbs as * maxAbs bs < kronBase / 2)

def kronMul (as bs : Coeffs) : Coeffs :=
  if kronBoundOk as bs then
    unpackSigned kronBase (as.length + bs.length - 1)
      (evalC kronBase as * evalC kronBase bs)
  else
    naiveMul as bs

def lastCoeff : Coeffs -> Int
  | [] => 0
  | [a] => a
  | _ :: as => lastCoeff as

def mulZ (n : Nat) (as : Coeffs) : Coeffs :=
  let overflow := lastCoeff as
  let base := (0 :: as).take n
  addC base (List.replicate n (-4 * overflow))

def reduceModG (n : Nat) (cs : Coeffs) : Coeffs :=
  cs.reverse.foldl
    (fun acc c => addC (mulZ n acc) (c :: List.replicate (n - 1) 0))
    (List.replicate n 0)

def gCoeffs (n : Nat) : Coeffs :=
  List.replicate n 4 ++ [1]

structure Witness where
  p : Int
  r : Int
  sign : Int
  alpha : Coeffs
  alpha' : Coeffs

def checkWitness (n : Nat) (w : Witness) : Bool :=
  decide (1 ≤ n) &&
  decide (w.alpha.length = n) &&
  decide (w.alpha'.length = n) &&
  decide (w.sign = 1 ∨ w.sign = -1) &&
  decide (0 < w.p) &&
  decide (evalC w.r (gCoeffs n) % w.p = 0) &&
  decide (evalC w.r w.alpha % w.p = 0) &&
  decide (reduceModG n (kronMul w.alpha w.alpha')
    = (w.sign * w.p) :: List.replicate (n - 1) 0)

def sortedPR : List Witness -> Bool
  | [] => true
  | [_] => true
  | a :: b :: rest =>
      (decide (a.p < b.p) || (decide (a.p = b.p) && decide (a.r < b.r)))
        && sortedPR (b :: rest)

def checkChunk (n : Nat) (ws : List Witness) : Bool :=
  sortedPR ws && ws.all (checkWitness n)

theorem checkWitness_spec {n : Nat} {w : Witness}
    (h : checkWitness n w = true) :
    evalC w.r (gCoeffs n) % w.p = 0 ∧
    evalC w.r w.alpha % w.p = 0 ∧
    reduceModG n (kronMul w.alpha w.alpha')
      = (w.sign * w.p) :: List.replicate (n - 1) 0 := by
  simp only [checkWitness, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.2.2.2.2.2.1, h.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2⟩

/- Packed-Nat encoding.  Signed coefficient c maps to the Nat
   2c if c >= 0 and -2c - 1 if c < 0.  Digits are packed base
   2^64, least significant first.  packOk guards digit size;
   unpacking a packed value whose digits were all < 2^64 is exact
   by construction of the fold. -/

def packBase : Nat := 2 ^ 64

def encodeSigned (c : Int) : Nat :=
  if c < 0 then (-2 * c - 1).toNat else (2 * c).toNat

def decodeSigned (d : Nat) : Int :=
  if d % 2 = 0 then (d / 2 : Int) else -(((d + 1) / 2 : Nat) : Int)

def packDigits : List Nat -> Nat
  | [] => 0
  | d :: ds => d + packBase * packDigits ds

def unpackDigits : Nat -> Nat -> List Nat
  | 0, _ => []
  | k + 1, x => (x % packBase) :: unpackDigits k (x / packBase)

def packCoeffs (cs : Coeffs) : Nat :=
  packDigits (cs.map encodeSigned)

def unpackCoeffs (k : Nat) (x : Nat) : Coeffs :=
  (unpackDigits k x).map decodeSigned

def packOk (cs : Coeffs) : Bool :=
  cs.all (fun c => decide (encodeSigned c < packBase))

/- A packed witness is one Nat: digits are
   p, r, signBit, alpha coefficients, alpha' coefficients,
   with p and r stored as encoded signed values and signBit
   0 for sign = 1, 1 for sign = -1.  Total digits = 3 + 2n. -/

def packWitness (w : Witness) : Nat :=
  packDigits
    (encodeSigned w.p :: encodeSigned w.r ::
      (if w.sign < 0 then 1 else 0) ::
      (w.alpha ++ w.alpha').map encodeSigned)

def unpackWitness (n : Nat) (x : Nat) : Witness :=
  let ds := unpackDigits (3 + 2 * n) x
  let coeffDs := ds.drop 3
  { p := decodeSigned (ds.getD 0 0)
    r := decodeSigned (ds.getD 1 0)
    sign := if ds.getD 2 0 = 0 then 1 else -1
    alpha := (coeffDs.take n).map decodeSigned
    alpha' := (coeffDs.drop n).map decodeSigned }

def checkPackedChunk (n : Nat) (xs : List Nat) : Bool :=
  checkChunk n (xs.map (unpackWitness n))

/- t12 gate constants, scaled by 10^6, from the certified scorer:
   W_S_lb = 8.923943, W_reduced = 35.681524,
   W_cert_lb = 44.605468, ceiling = 42.421617,
   margin = +2.183851.  Records scored 148991, chunk size 512,
   chunks 291, last chunk 511. -/

def t12n : Nat := 23
def t12B : Nat := 2
def t12d : Nat := 8
def t12WcertScaled : Nat := 44605468
def t12CeilScaled : Nat := 42421617
def t12MarginScaled : Nat := 2183851
def t12RecordsScored : Nat := 148991
def chunkSize : Nat := 512
def t12Chunks : Nat := (t12RecordsScored + chunkSize - 1) / chunkSize
def t12LastChunk : Nat := t12RecordsScored - (t12Chunks - 1) * chunkSize

example : t12CeilScaled < t12WcertScaled := by decide
example : t12WcertScaled - t12CeilScaled = t12MarginScaled := by decide
example : t12Chunks = 291 := by decide
example : t12LastChunk = 511 := by decide
example : t12d = 2 ^ (t12B + 1) := by decide

/- Concrete t12 witness: p = 3, r = 2, alpha = z + 1,
   alpha' alternating -1, -3, alpha * alpha' = 3 in Z[z]/(g24). -/

def witnessT12P3 : Witness where
  p := 3
  r := 2
  sign := 1
  alpha := [1, 1] ++ List.replicate 21 0
  alpha' := [-1, -3, -1, -3, -1, -3, -1, -3, -1, -3, -1, -3,
             -1, -3, -1, -3, -1, -3, -1, -3, -1, -3, -1]

example : checkWitness t12n witnessT12P3 = true := by decide
example : checkChunk t12n [witnessT12P3] = true := by decide
example : packOk witnessT12P3.alpha = true := by decide
example : packOk witnessT12P3.alpha' = true := by decide
example :
    unpackCoeffs 23 (packCoeffs witnessT12P3.alpha')
      = witnessT12P3.alpha' := by decide
example :
    checkWitness t12n (unpackWitness t12n (packWitness witnessT12P3))
      = true := by decide
example :
    checkPackedChunk t12n [packWitness witnessT12P3] = true := by decide

/- Mutations must fail. -/

example : checkChunk t12n [witnessT12P3, witnessT12P3] = false := by decide
example :
    checkWitness t12n { witnessT12P3 with sign := -1 } = false := by decide
example :
    checkWitness t12n { witnessT12P3 with r := 1 } = false := by decide
example :
    checkWitness t12n
      { witnessT12P3 with alpha' := scaleC 2 witnessT12P3.alpha' }
      = false := by decide
example :
    checkPackedChunk t12n
      [packWitness witnessT12P3, packWitness witnessT12P3]
      = false := by decide

/- Benchmark chunk: 512 replicated witnesses, sorting bypassed
   on purpose (replication would fail dedupe).  This decide
   lemma is the kernel throughput measurement; wall time divided
   by 512 is the per-witness price at t12 coefficient sizes for
   this concrete witness, and times 291 estimates the full
   148991-witness consumption.  Real witnesses have larger
   coefficients, so this is a floor, not a ceiling. -/

def benchChunk512 : List Witness :=
  List.replicate chunkSize witnessT12P3

example : benchChunk512.length = 512 := by decide

example : benchChunk512.all (checkWitness t12n) = true := by decide

def benchPacked512 : List Nat :=
  List.replicate chunkSize (packWitness witnessT12P3)

example :
    (benchPacked512.map (unpackWitness t12n)).all
      (checkWitness t12n) = true := by decide

end PoitouGate
