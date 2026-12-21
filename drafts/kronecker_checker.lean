/-
  Kronecker-packed BDDF witness checker -- PROTOTYPE, UNCHECKED.

  Delta-class lane only.  Purpose: price the Lean-side certificate
  check for certified-split prime ideals in K_t = Q[z]/(g_{2t}),
  g_{2t}(z) = z^n + 4 z^(n-1) + ... + 4 z + 4,  n = 2t - 1,
  with standard axioms only.

  Witness shape (degree-1 principal case): alpha, alpha' in Z[z]
  (coefficient lists, low degree first, length n) with

      alpha * alpha' = sign * p   in Z[z]/(g_{2t}),   sign = +/-1,
      g_{2t}(r) = 0 (mod p),      alpha(r) = 0 (mod p).

  The norm equation is checked by Kronecker substitution: pack
  coefficients at B = 2^128 (one big-integer multiplication in the
  kernel instead of an O(n^3) determinant or O(n^2) schoolbook
  convolution), then unpack signed digits.  Unpacking is sound
  only under the digit bound

      len * maxAbs(alpha) * maxAbs(alpha') < B / 2,

  which is checked computationally per witness; if it fails the
  checker falls back to naive convolution, never to an unchecked
  unpack.  Reduction mod g uses z^n = -4 (z^(n-1) + ... + 1),
  cheap because every non-leading coefficient of g is 4.

  Ceiling, whole: this checks the norm equation and the two
  congruences only.  It does NOT check primality of p (external
  bitset sieve / Pratt certificate owed), does NOT prove
  (alpha) is the prime ideal (p, z - r) (that step is the
  norm-plus-inclusion argument, to be formalised once, generically),
  does NOT contain Poitou's explicit formula, and pays no delta.
  Paired witnesses (beta * q = p-ideal, q above S) need the extra
  integrality check beta * q subset O_K and are not in this file.
  Chunking: checkChunk is the unit intended for one `decide`
  lemma per ~512 witnesses so kernel memory resets between chunks;
  throughput / peak-RSS at 150k-350k witnesses is unmeasured until
  a serialized Lean check of a generated chunk file runs.

  No imports: core Lean only, so nothing to minimise later.
-/

namespace KroneckerChecker

/-- Coefficients, low degree first. -/
abbrev Coeffs := List Int

/-- Kronecker base.  Digit bound is checked per witness. -/
def kronBase : Int := 2 ^ 128

def addC : Coeffs → Coeffs → Coeffs
  | [], bs => bs
  | as, [] => as
  | a :: as, b :: bs => (a + b) :: addC as bs

def scaleC (c : Int) (as : Coeffs) : Coeffs :=
  as.map (c * ·)

/-- Naive convolution; fallback and specification for `kronMul`. -/
def naiveMul : Coeffs → Coeffs → Coeffs
  | [], _ => []
  | c :: cs, bs => addC (scaleC c bs) (0 :: naiveMul cs bs)

/-- Evaluate a coefficient list at `x`: sum c_i x^i.  Packing is
    evaluation at `kronBase`. -/
def evalC (x : Int) (cs : Coeffs) : Int :=
  cs.reverse.foldl (fun acc c => acc * x + c) 0

/-- Unpack `k` signed base-`B` digits, centred in (-B/2, B/2]. -/
def unpackSigned (B : Int) : Nat → Int → Coeffs
  | 0, _ => []
  | k + 1, x =>
      let d0 := x % B
      let d := if d0 > B / 2 then d0 - B else d0
      d :: unpackSigned B k ((x - d) / B)

def maxAbs (cs : Coeffs) : Int :=
  cs.foldl (fun acc c => max acc (if c < 0 then -c else c)) 0

/-- Digit-bound guard for sound signed unpacking: every product
    coefficient is at most `len * maxAbs a * maxAbs b` in absolute
    value, and must lie strictly inside (-B/2, B/2). -/
def kronBoundOk (as bs : Coeffs) : Bool :=
  decide ((as.length : Int) * maxAbs as * maxAbs bs < kronBase / 2)

/-- Kronecker multiplication with naive fallback.  One packed
    big-integer multiplication when the bound guard passes. -/
def kronMul (as bs : Coeffs) : Coeffs :=
  if kronBoundOk as bs then
    unpackSigned kronBase (as.length + bs.length - 1)
      (evalC kronBase as * evalC kronBase bs)
  else
    naiveMul as bs

/-- Multiply by `z` in Z[z]/(g), `g = z^n + 4 z^(n-1) + ... + 4`,
    for a length-`n` coefficient list. -/
def mulZ (n : Nat) (as : Coeffs) : Coeffs :=
  let overflow := as.getLast?.getD 0
  let base := (0 :: as).take n
  addC base (List.replicate n (-4 * overflow))

/-- Reduce a coefficient list modulo `g` (degree `n`) by Horner
    evaluation in the quotient ring.  Result has length `n`
    (for `n ≥ 1`). -/
def reduceModG (n : Nat) (cs : Coeffs) : Coeffs :=
  cs.reverse.foldl
    (fun acc c => addC (mulZ n acc) (c :: List.replicate (n - 1) 0))
    (List.replicate n 0)

/-- Coefficients of `g` itself: `[4, 4, ..., 4, 1]`. -/
def gCoeffs (n : Nat) : Coeffs :=
  List.replicate n 4 ++ [1]

structure Witness where
  p : Int
  r : Int
  sign : Int
  alpha : Coeffs
  alpha' : Coeffs

/-- Per-witness check: lengths, sign, the two congruences, and
    the Kronecker-checked norm equation `alpha * alpha' = sign * p`
    in Z[z]/(g).  Primality of `p` is NOT checked here. -/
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

/-- Strictly increasing `(p, r)` order: deduplication by sorting,
    so no prime ideal is counted twice (e.g. as both principal
    and paired) inside a chunk. -/
def sortedPR : List Witness → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest =>
      (decide (a.p < b.p) || (decide (a.p = b.p) && decide (a.r < b.r)))
        && sortedPR (b :: rest)

/-- One chunk = one intended `decide` lemma (~512 witnesses). -/
def checkChunk (n : Nat) (ws : List Witness) : Bool :=
  sortedPR ws && ws.all (checkWitness n)

/-- Soundness, coefficient form: a passing witness really does
    satisfy the norm equation and both congruences.  The step
    from these to `(alpha) = (p, z - r)` as ideals is generic
    algebra owed elsewhere; it is not asserted here. -/
theorem checkWitness_spec {n : Nat} {w : Witness}
    (h : checkWitness n w = true) :
    evalC w.r (gCoeffs n) % w.p = 0 ∧
    evalC w.r w.alpha % w.p = 0 ∧
    reduceModG n (kronMul w.alpha w.alpha')
      = (w.sign * w.p) :: List.replicate (n - 1) 0 := by
  simp only [checkWitness, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.2.2.2.2.2.1, h.2.2.2.2.2.2.1, h.2.2.2.2.2.2.2⟩

/-! ## Concrete witness: t = 12, n = 23, p = 3, r = 2

    alpha = z + 1,  N(alpha) = 3,  alpha' = -(1 + 3z + z^2 + 3z^3
    + ... ) alternating -1, -3 (length 23), alpha * alpha' = 3
    in Z[z]/(g_24).  Exact-verified outside Lean; the `decide`
    examples below are the prototype's acceptance tests and are
    UNCHECKED until a serialized Lean run. -/

def witnessT12P3 : Witness where
  p := 3
  r := 2
  sign := 1
  alpha := [1, 1] ++ List.replicate 21 0
  alpha' := [-1, -3, -1, -3, -1, -3, -1, -3, -1, -3, -1, -3,
             -1, -3, -1, -3, -1, -3, -1, -3, -1, -3, -1]

example : checkWitness 23 witnessT12P3 = true := by decide

example : checkChunk 23 [witnessT12P3] = true := by decide

/-- Mutation: duplicated witness must fail the sorting check. -/
example : checkChunk 23 [witnessT12P3, witnessT12P3] = false := by decide

/-- Mutation: wrong sign must fail the norm equation. -/
example :
    checkWitness 23 { witnessT12P3 with sign := -1 } = false := by decide

/-- Mutation: wrong root `r` must fail the congruences. -/
example :
    checkWitness 23 { witnessT12P3 with r := 1 } = false := by decide

/-- Mutation: scaled `alpha'` must fail the norm equation. -/
example :
    checkWitness 23
      { witnessT12P3 with alpha' := scaleC 2 witnessT12P3.alpha' }
      = false := by decide

end KroneckerChecker
