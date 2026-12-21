/-
  C19QRSieveBench -- DELTA ONLY, benchmark prototype, UNCHECKED.
  Parent dispatch decides: acceptance is EXIT:0 plus wall time and
  peak RSS of this file, from which ms per block is derived.

  Purpose: measure the one unmeasured constant in the C19 QR sieve
  proposal (drafts/theories/t06.md, drafts/c19_sieve_bench.py):
  Lean kernel throughput per 2^20-bit block for the 7-mask
  shared-master Nat.land sieve at spectral height M19 = 35.45.
  Gate from t06: at most 0.1 ms per block keeps the single-file
  LTS route live at M19 = 35.45 (5696250 blocks, about 9.5 min of
  mask phase); at least 0.5 ms per block makes the sieve
  shard-only and R6(19) stays the LTS route. Python proxy measured
  1643.7 us per block (30-bit digits, not a Lean measurement);
  external claim was 40 to 150 us per block. This file is the
  measurement that decides between them.

  Shape, exactly as audited in c19_sieve_bench.py:
  - C19 is Branch B, y = 20 mod 36, not Branch A. Wheel
    W = 36*5*7*11*13*17 = 3063060, surviving residues R = 7350,
    density 7350/W. Benchmark residue r = 20, which survives the
    wheel primes 5, 7, 11, 13, 17 (exact survival counts
    3, 5, 7, 7, 10, product 7350; asserted below).
  - Seven mask groups over primes 149, 191, 19..101 (149 is the
    Jacobi condition Legendre(y-1, 149) != -1 by reciprocity,
    149 = 1 mod 4 and y-1 odd on Branch B; other primes are the
    QR obstruction Legendre(4*R38(y)-3, p) != -1). Exact survival
    counts per prime are asserted below; never 2^-K pricing.
  - Masks are generated in-kernel from the prime lists: pattern
    bit k is the survival condition at y = W*k, tiled by repeated
    doubling (Nat.lor / Nat.shiftLeft) to period + L bits, ANDed
    per group. No giant literals. Shared-master shift invariance:
    bit m of block b for residue r is master bit
    base + b*L + m, where W*base = r (mod period), asserted below
    for all seven groups; offsets use step = L mod period.
  - Per block: seven Nat.shiftRight window extractions, seven
    Nat.land against the 2^20-bit mask, six Nat.land to combine,
    one mod 1000000007 checksum so the decide equality forces
    full evaluation of every block. Blocks are summed over a
    binary splitting tree (depth at most 14 for 10000 blocks),
    never unary recursion.
  - Expected checksums were computed by an exact Python mirror
    of the definitions below (same pattern, tile, window, offset
    and checksum arithmetic), cross-checked against the audited
    c19_sieve_bench.py masks: bench1000 = 427428084339,
    bench10000 = 4427790913523, mean surviving bits per block
    about 2.09, so the scalar tail is not part of this bench.

  Correctness gates before the bench examples: small-window
  equality of mask windows against a naive per-prime Legendre
  scan for the first two mask groups (4096 bits, 849 and 488
  surviving bits, non-vacuous), plus three mutations that must
  fail: flipped mask bit, dropped prime 191, wrong branch class
  residue 12 in place of 20.

  Ceiling, whole: benchmark only. Height bound M19 = 35.45 is
  assumed from the spectral audit, not proved here; no soundness
  lemma tying mask bits to solutions, no scalar tail, no sweep
  of the full interval. closes = 0, delta_paid = 0, GRH labels
  unchanged. One residue only: per-block cost is residue
  independent up to offset, but mask generation is included once
  in the wall time and must be subtracted by the parent if a
  pure per-block figure is quoted (generation is seven tilings
  to at most period + L bits, negligible against 10000 blocks).

  No imports: core Lean only. No double-quote characters.
-/

namespace C19QRSieveBench

def wheelW : Nat := 3063060

def blockL : Nat := 1048576

def maskL : Nat := Nat.shiftLeft 1 blockL - 1

def residueR : Nat := 20

def checksumMod : Nat := 1000000007

/-- Modular power by repeated multiplication; exponent at most 95
    for the primes used here. -/
def powMod : Nat -> Nat -> Nat -> Nat
  | _, 0, _ => 1
  | b, e + 1, m => (b * powMod b e m) % m

/-- Repunit R38(y) mod p, fuel is the number of terms. -/
def repunitMod : Nat -> Nat -> Nat -> Nat -> Nat
  | 0, acc, _, _ => acc
  | fuel + 1, acc, y, p => repunitMod fuel ((acc * y + 1) % p) y p

/-- Legendre(a, p) != -1 for odd prime p, via Euler criterion.
    a = 0 mod p gives 0, a quadratic residue gives 1, both pass. -/
def legendreNonneg (a p : Nat) : Bool :=
  !(powMod (a % p) ((p - 1) / 2) p == p - 1)

/-- Survival condition at prime p for residue class y mod p.
    p = 149 is the Jacobi condition on y - 1; every other prime
    is the QR obstruction on 4*R38(y) - 3. Caller reduces y mod p. -/
def survivesPrime (p y : Nat) : Bool :=
  if p == 149 then
    legendreNonneg (y + p - 1) p
  else
    legendreNonneg (4 * repunitMod 38 0 y p + 3 * p - 3) p

/-- Pattern bits for prime p, built descending: bit k is set iff
    y = W*k survives at p. Fuel-count recursion, depth p. -/
def patternAux (p : Nat) : Nat -> Nat -> Nat
  | 0, acc => acc
  | n + 1, acc =>
      patternAux p n
        (2 * acc + if survivesPrime p ((wheelW * n) % p) then 1 else 0)

def pattern (p : Nat) : Nat :=
  patternAux p p 0

/-- Tile a period-bit pattern to size bits by repeated doubling.
    Fuel 32 is more than enough: smallest period here is 19 and
    19 * 2^17 exceeds the largest size, period + L = 1920509. -/
def tileFuel : Nat -> Nat -> Nat -> Nat -> Nat
  | 0, pat, _, size => Nat.land pat (Nat.shiftLeft 1 size - 1)
  | fuel + 1, pat, cur, size =>
      if cur >= size then
        Nat.land pat (Nat.shiftLeft 1 size - 1)
      else
        tileFuel fuel (Nat.lor pat (Nat.shiftLeft pat cur)) (2 * cur) size

/-- AND of the tiled prime patterns of one mask group, size bits.
    Each prime pattern is p-periodic, so the AND is periodic with
    period the product of the group primes. -/
def tiledMaskAux (size : Nat) : List Nat -> Nat -> Nat
  | [], acc => acc
  | p :: ps, acc =>
      tiledMaskAux size ps
        (Nat.land acc (tileFuel 32 (pattern p) p size))

def tiledMask (group : List Nat) (size : Nat) : Nat :=
  tiledMaskAux size group (Nat.shiftLeft 1 size - 1)

/-- The seven audited mask groups, periods in comments. -/
def group0 : List Nat := [149, 191]
def group1 : List Nat := [19, 23, 29, 31]
def group2 : List Nat := [37, 41, 43]
def group3 : List Nat := [47, 53, 59]
def group4 : List Nat := [61, 67, 71]
def group5 : List Nat := [73, 79, 83]
def group6 : List Nat := [89, 97, 101]

/-- Periods: 28459, 392863, 65231, 146969, 290177, 478661, 871933. -/
def period0 : Nat := 28459
def period1 : Nat := 392863
def period2 : Nat := 65231
def period3 : Nat := 146969
def period4 : Nat := 290177
def period5 : Nat := 478661
def period6 : Nat := 871933

/-- Base offsets for residue 20: W * base = 20 (mod period). -/
def base0 : Nat := 10775
def base1 : Nat := 15450
def base2 : Nat := 46387
def base3 : Nat := 78309
def base4 : Nat := 34021
def base5 : Nat := 76503
def base6 : Nat := 581932

/-- Block steps: L mod period. -/
def step0 : Nat := 24052
def step1 : Nat := 262850
def step2 : Nat := 4880
def step3 : Nat := 19793
def step4 : Nat := 178045
def step5 : Nat := 91254
def step6 : Nat := 176643

structure Masks where
  m0 : Nat
  m1 : Nat
  m2 : Nat
  m3 : Nat
  m4 : Nat
  m5 : Nat
  m6 : Nat

def benchMasks : Masks :=
  { m0 := tiledMask group0 (period0 + blockL)
    m1 := tiledMask group1 (period1 + blockL)
    m2 := tiledMask group2 (period2 + blockL)
    m3 := tiledMask group3 (period3 + blockL)
    m4 := tiledMask group4 (period4 + blockL)
    m5 := tiledMask group5 (period5 + blockL)
    m6 := tiledMask group6 (period6 + blockL) }

def window (tiled offset : Nat) : Nat :=
  Nat.land (Nat.shiftRight tiled offset) maskL

/-- One block: seven window extractions, ANDed, checksummed. -/
def blockChecksum (masks : Masks) (block : Nat) : Nat :=
  let acc :=
    Nat.land (window masks.m0 ((base0 + block * step0) % period0))
      (Nat.land (window masks.m1 ((base1 + block * step1) % period1))
        (Nat.land (window masks.m2 ((base2 + block * step2) % period2))
          (Nat.land (window masks.m3 ((base3 + block * step3) % period3))
            (Nat.land (window masks.m4 ((base4 + block * step4) % period4))
              (Nat.land (window masks.m5 ((base5 + block * step5) % period5))
                (window masks.m6 ((base6 + block * step6) % period6))))))
  acc % checksumMod

/-- Binary splitting tree over blocks. Fuel 32 covers depth 14
    for 10000 blocks with room to spare. -/
def benchFuel : Nat -> Masks -> Nat -> Nat -> Nat
  | 0, _, _, _ => 0
  | fuel + 1, masks, lo, count =>
      if count == 0 then
        0
      else if count == 1 then
        blockChecksum masks lo
      else
        benchFuel fuel masks lo (count / 2)
          + benchFuel fuel masks (lo + count / 2) (count - count / 2)

/-- Naive small window: bit m set iff y = r + W*m survives every
    prime in the group, by direct Legendre evaluation. -/
def naiveAux (group : List Nat) (r : Nat) : Nat -> Nat -> Nat
  | 0, acc => acc
  | n + 1, acc =>
      naiveAux group r n
        (2 * acc
          + if group.all (fun p => survivesPrime p ((r + wheelW * n) % p))
            then 1 else 0)

def naiveWindow (group : List Nat) (r small : Nat) : Nat :=
  naiveAux group r small 0

def smallWindow (group : List Nat) (base period small : Nat) : Nat :=
  Nat.land
    (Nat.shiftRight (tiledMask group (period + small)) base)
    (Nat.shiftLeft 1 small - 1)

/-- Exact survival count at prime p. -/
def countSurvAux (p : Nat) : Nat -> Nat -> Nat
  | 0, acc => acc
  | n + 1, acc =>
      countSurvAux p n (acc + if survivesPrime p n then 1 else 0)

def countSurv (p : Nat) : Nat :=
  countSurvAux p p 0

/-! ## Constant gates: branch, wheel, periods, offsets, survival -/

example : wheelW = 36 * 5 * 7 * 11 * 13 * 17 := by decide +kernel

example : residueR % 36 = 20 := by decide +kernel

example :
    [5, 7, 11, 13, 17].map countSurv = [3, 5, 7, 7, 10] := by
  decide +kernel

example :
    (group0 ++ group1 ++ group2 ++ group3 ++ group4 ++ group5
      ++ group6).map countSurv
      = [75, 76, 10, 12, 22, 18, 20, 22, 27, 22, 33, 30,
         32, 37, 52, 34, 45, 41, 35, 47, 58] := by
  decide +kernel

example :
    period0 = 149 * 191 ∧ period1 = 19 * 23 * 29 * 31
      ∧ period2 = 37 * 41 * 43 ∧ period3 = 47 * 53 * 59
      ∧ period4 = 61 * 67 * 71 ∧ period5 = 73 * 79 * 83
      ∧ period6 = 89 * 97 * 101 := by
  decide +kernel

example :
    (wheelW * base0) % period0 = residueR % period0
      ∧ (wheelW * base1) % period1 = residueR % period1
      ∧ (wheelW * base2) % period2 = residueR % period2
      ∧ (wheelW * base3) % period3 = residueR % period3
      ∧ (wheelW * base4) % period4 = residueR % period4
      ∧ (wheelW * base5) % period5 = residueR % period5
      ∧ (wheelW * base6) % period6 = residueR % period6 := by
  decide +kernel

example :
    step0 = blockL % period0 ∧ step1 = blockL % period1
      ∧ step2 = blockL % period2 ∧ step3 = blockL % period3
      ∧ step4 = blockL % period4 ∧ step5 = blockL % period5
      ∧ step6 = blockL % period6 := by
  decide +kernel

/-! ## Small-window correctness against the naive scan -/

example :
    smallWindow group0 base0 period0 4096
      = naiveWindow group0 residueR 4096 := by
  decide +kernel

example :
    smallWindow group1 base1 period1 4096
      = naiveWindow group1 residueR 4096 := by
  decide +kernel

/-! ## Mutations: each must fail to match the naive window -/

-- Flipped mask bit.
example :
    Nat.xor (smallWindow group0 base0 period0 4096)
        (Nat.shiftLeft 1 17)
      ≠ naiveWindow group0 residueR 4096 := by
  decide +kernel

-- Dropped prime 191; base 47 satisfies W * 47 = 20 (mod 149).
example :
    smallWindow [149] 47 149 4096
      ≠ naiveWindow group0 residueR 4096 := by
  decide +kernel

-- Wrong branch class: residue 12 in place of 20;
-- base 6465 satisfies W * 6465 = 12 (mod period0).
example :
    smallWindow group0 6465 period0 4096
      ≠ naiveWindow group0 residueR 4096 := by
  decide +kernel

/-! ## Benchmark examples: the throughput measurement -/

example : benchFuel 32 benchMasks 0 1000 = 427428084339 := by
  decide +kernel

example : benchFuel 32 benchMasks 0 10000 = 4427790913523 := by
  decide +kernel

end C19QRSieveBench
