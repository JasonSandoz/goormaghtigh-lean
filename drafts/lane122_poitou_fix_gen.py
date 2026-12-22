#!/usr/bin/env python3
"""Generate drafts/lane122_poitou_fix.lean from lane121_poitou.lean.

Fixes slot 51165860718 EXIT:1 (see lane122_poitou.md):
(a) mul_lt_mul_left MulRightStrictMono synth fail -> by_contra +
    mul_nonneg + nlinarith (lane122 c13 pattern, no new import).
(b) file-level set_option maxRecDepth/maxHeartbeats (no chained
    set_option after doc comment / profiler).
(c) decide stuck: checker restructured to kernel-reducible K
    variants (structural sumFin instead of Finset/Multiset/Quot
    sums, dyadic fuel 20 guarded by a p < 2^20 checker clause),
    each proved equal to the original definition; hC discharged
    by 16 chunk fold lemmas + ceiling lemma, each decide +kernel,
    combined by foldl_append. No native_decide anywhere.
Chunk/ceiling values computed here by exact Fraction replication
of the Lean definitions; scaled margin must equal 1049078.
"""
import math
import re
from fractions import Fraction as F

src = open('drafts/lane121_poitou.lean').read()

# ---- exact replication for chunk values ----
sec = src[src.index('def witnessesT10sub'):src.index('def certT10sub :')]
entries = re.findall(
    r'\{ p := \d+, m := \d+, alphaNorm := \d+, '
    r'kind := WitnessKind\.principal, mult := \d+ \}', sec)
ws = [(int(a), int(b), int(c), int(d)) for a, b, c, d in re.findall(
    r'\{ p := (\d+), m := (\d+), alphaNorm := (\d+), '
    r'kind := WitnessKind\.principal, mult := (\d+) \}', sec)]
assert len(ws) == len(entries) == 790, (len(ws), len(entries))
M = 131
g = [min(i + 1, min(131 - i, 55)) for i in range(M)]
R0 = sum(x * x for x in g)
sg = sum(g)


def autocorr(k):
    return sum(g[i] * g[i + k] for i in range(M) if i + k < M)


def fRat(k):
    return F(autocorr(k), R0)


def fStep(x):
    h = F(1, 2)
    if x < 0:
        return F(0)
    t = x / h
    k = math.floor(t)
    th = t - k
    return (1 - th) * fRat(k) + th * fRat(k + 1)


def atanhLower(u, terms):
    s, cur = F(0), u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u * u
    return s


def atanhUpper(u, terms):
    u2 = u * u
    return atanhLower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


def dyadic(p):
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a += 1
        pow2 *= 2
    return a, pow2


def logLower(p, terms):
    if p <= 1:
        return F(0)
    a, pow2 = dyadic(p)
    return a * atanhLower(F(1, 3), terms) + atanhLower(F(p - pow2, p + pow2), terms)


def logUpper(p, terms):
    if p <= 1:
        return F(0)
    a, pow2 = dyadic(p)
    return a * atanhUpper(F(1, 3), terms) + atanhUpper(F(p - pow2, p + pow2), terms)


def term(w):
    p, m, _an, mult = w
    lb, ub = logLower(p, 8), logUpper(p, 8)
    fmin = max(F(0), min(fStep(m * lb), fStep(m * ub)))
    return F(4 * mult) * lb / (p ** m + 1) * fmin


scale = 1048576
vals = [math.floor(scale * term(w)) for w in ws]
pole = F(2) * F(1, 2) * sg ** 2 / (64 * R0)
M1 = 19 * F(24675, 10000) + F(13863, 10000)
M2 = 19 * F(42072, 10000) + F(32899, 10000)
arch = (1 - fRat(1)) * (M1 / F(1, 2) + M2 / F(1, 4))
ceiling = F(81705625, 1000000) - 19 * F(3108, 1000) - 1 + pole + arch
ceil_fp = math.ceil(scale * ceiling)
weight_fp = sum(vals)
assert weight_fp - ceil_fp == 1049078, (weight_fp, ceil_fp)
NCH = 16
size = (len(ws) + NCH - 1) // NCH
chunks = [entries[i:i + size] for i in range(0, len(entries), size)]
chunk_vals = [sum(vals[i:i + size]) for i in range(0, len(vals), size)]
assert len(chunks) == NCH and sum(chunk_vals) == weight_fp
print('chunks', [len(c) for c in chunks])
print('chunk_vals', chunk_vals)
print('ceil_fp', ceil_fp, 'weight_fp', weight_fp)

out = src


def rep(old, new, cnt=1):
    global out
    assert out.count(old) == cnt, (old[:80], out.count(old))
    out = out.replace(old, new, cnt)


# ---- header ----
head_end = out.index('import Mathlib')
header = '''-- lane122_poitou_fix.lean -- full fix of lane121_poitou.lean
-- (slot 51165860718 EXIT:1; see drafts/lane122_poitou.md).
-- Fixes: (1) checkBDDFMargin_spec mul_lt_mul_left needed a
-- MulRightStrictMono Rat instance absent from the trimmed
-- imports; replaced by by_contra + mul_nonneg + nlinarith
-- (lane122 c13 pattern, mul_nonneg at Rat already in-file,
-- no new import). (2) File-level set_option maxRecDepth and
-- maxHeartbeats below; no chained set_option after a doc
-- comment or profiler line (parse error at old :2056).
-- (3) decide was stuck on checkBDDFMargin: elaborator whnf
-- cannot reduce the Finset/Multiset/Quot sums inside
-- autocorr/R0/poleTerm/archUpper, and dyadicDecomp uses
-- fuel = p (about 10000-deep structural recursion per
-- witness in the kernel). The checker now uses K variants:
-- structural sumFin in place of Finset sums and dyadic fuel
-- 20, guarded by an explicit p < 2^20 checker clause; every
-- K variant is proved equal to the original definition, so
-- checkBDDFMargin_spec and all downstream statements are
-- unchanged. hC at certT10sub is discharged by 16 chunk
-- fold lemmas plus a ceiling lemma, each by decide +kernel
-- (kernel reduction, standard axioms only), combined via
-- List.foldl_append; the old take-100/200/400 probes are
-- superseded by the chunk lemmas. Even on PASS delta_paid
-- stays 0: gamma/arch/m1/linkage ingredients remain owed.
-- Generated by drafts/lane122_poitou_fix_gen.py from
-- lane121_poitou.lean; witness entries byte-verbatim.
'''
out = header + out[head_end:]

# ---- file-level set_option after imports ----
rep('import Mathlib.Algebra.BigOperators.Group.Finset.Basic\n',
    'import Mathlib.Algebra.BigOperators.Fin\n'
    'import Mathlib.Algebra.BigOperators.Group.Finset.Basic\n')
rep('import Mathlib.RingTheory.Ideal.Basic\n',
    'import Mathlib.RingTheory.Ideal.Basic\n\n'
    'set_option maxRecDepth 100000\n'
    'set_option maxHeartbeats 0\n')

# ---- sumFin block ----
sumfin = '''
/-- Kernel-friendly finite sum over `Fin M`: structural recursion
    on the count, with no Finset/Multiset/Quot layer for kernel
    or elaborator reduction to get stuck on. -/
def sumFinAux {M : ℕ} (f : Fin M → ℕ) : ℕ → ℕ
  | 0 => 0
  | k + 1 => sumFinAux f k + (if h : k < M then f ⟨k, h⟩ else 0)

def sumFin {M : ℕ} (f : Fin M → ℕ) : ℕ := sumFinAux f M

theorem sumFinAux_eq_sum_range {M : ℕ} (f : Fin M → ℕ) :
    ∀ k : ℕ, sumFinAux f k =
      ∑ i ∈ Finset.range k, (if h : i < M then f ⟨i, h⟩ else 0) := by
  intro k
  induction k with
  | zero => simp [sumFinAux]
  | succ k ih =>\n    unfold sumFinAux\n    rw [ih, Finset.sum_range_succ]

theorem sumFin_eq {M : ℕ} (f : Fin M → ℕ) :
    sumFin f = ∑ i : Fin M, f i := by
  unfold sumFin
  rw [sumFinAux_eq_sum_range, Finset.sum_fin_eq_sum_range]
'''
rep('open Finset BigOperators\n', 'open Finset BigOperators\n' + sumfin)

# ---- K block before foldl_floor_le ----
kblock = '''
/-! === Kernel-reducible K variants (lane122 fix) ===

  Each K definition is the original with Finset sums replaced
  by sumFin (and, for the log bounds, dyadic fuel 20 in place
  of fuel p), and is proved equal to the original. The checker
  below uses only K variants, so kernel decide never has to
  reduce a Finset/Multiset/Quot sum or a fuel-p recursion. -/

def autocorrK (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  sumFin (fun i => if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0)

theorem autocorrK_eq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    autocorrK M g k = autocorr M g k := sumFin_eq _

def R0K (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  sumFin (fun i => g i * g i)

theorem R0K_eq (M : ℕ) (g : Fin M → ℕ) :
    R0K M g = R0 M g := sumFin_eq _

def fRatK (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorrK M g k : ℚ) / (R0K M g : ℚ)

theorem fRatK_eq (M : ℕ) (g : Fin M → ℕ) (k : ℕ) :
    fRatK M g k = fRat M g k := by
  unfold fRatK fRat
  rw [autocorrK_eq, R0K_eq]

def fStepRatK (M : ℕ) (g : Fin M → ℕ) (h x : ℚ) : ℚ :=
  if h ≤ 0 ∨ x < 0 then 0
  else
    let t := x / h
    let k := t.floor.toNat
    let theta := t - (k : ℚ)
    (1 - theta) * fRatK M g k + theta * fRatK M g (k + 1)

theorem fStepRatK_eq (M : ℕ) (g : Fin M → ℕ) (h x : ℚ) :
    fStepRatK M g h x = fStepRat M g h x := by
  unfold fStepRatK fStepRat
  simp only [fRatK_eq]

theorem lt_two_pow_self' : ∀ p : ℕ, p < 2 ^ p := by
  intro p
  induction p with
  | zero => simp
  | succ n ih =>
    have hpos : 0 < 2 ^ n := pow_pos (by norm_num) n
    have he : 2 ^ (n + 1) = 2 * 2 ^ n := by ring
    omega

/-- Dyadic decomposition is fuel-independent once the fuel is
    large enough that `p < pow2 * 2 ^ fuel`. -/
theorem dyadicDecompAux_fuel_indep (p : ℕ) :
    ∀ (f1 f2 a pow2 : ℕ), pow2 = 2 ^ a →
      p < pow2 * 2 ^ f1 → p < pow2 * 2 ^ f2 →
      dyadicDecompAux p f1 a pow2 = dyadicDecompAux p f2 a pow2 := by
  intro f1
  induction f1 with
  | zero =>
    intro f2 a pow2 hpow h1 _h2
    have hpowpos : 0 < pow2 := by
      rw [hpow]
      positivity
    simp only [pow_zero, mul_one] at h1
    have hnot : ¬ 2 * pow2 ≤ p := by omega
    cases f2 with
    | zero => rfl
    | succ f2 => simp [dyadicDecompAux, hnot]
  | succ f1 ih =>
    intro f2 a pow2 hpow h1 h2
    cases f2 with
    | zero =>
      have hpowpos : 0 < pow2 := by
        rw [hpow]
        positivity
      simp only [pow_zero, mul_one] at h2
      have hnot : ¬ 2 * pow2 ≤ p := by omega
      simp [dyadicDecompAux, hnot]
    | succ f2 =>
      simp only [dyadicDecompAux]
      split_ifs with _hle
      · apply ih f2 (a + 1) (2 * pow2)
        · rw [hpow, pow_succ]
          ring
        · have he : (2 * pow2) * 2 ^ f1 = pow2 * 2 ^ (f1 + 1) := by ring
          rw [he]
          exact h1
        · have he : (2 * pow2) * 2 ^ f2 = pow2 * 2 ^ (f2 + 1) := by ring
          rw [he]
          exact h2
      · rfl

/-- Fuel 20 suffices below `2 ^ 20`, and keeps kernel recursion
    depth at 20 instead of about `p`. -/
theorem dyadicDecompAux20_eq {p : ℕ} (hp : p < 1048576) :
    dyadicDecompAux p 20 0 1 = dyadicDecomp p := by
  unfold dyadicDecomp
  apply dyadicDecompAux_fuel_indep p 20 p 0 1 rfl
  · simpa using hp
  · simpa using lt_two_pow_self' p

def logNatLowerK (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecompAux p 20 0 1
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2lb := atanhLower (1 / 3) terms
    (a : ℚ) * log2lb + atanhLower u terms

theorem logNatLowerK_eq {p : ℕ} (hp : p < 1048576) (terms : ℕ) :
    logNatLowerK p terms = logNatLower p terms := by
  unfold logNatLowerK logNatLower
  rw [dyadicDecompAux20_eq hp]

def logNatUpperK (p terms : ℕ) : ℚ :=
  if p ≤ 1 then 0
  else
    let (a, pow2) := dyadicDecompAux p 20 0 1
    let u := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ)
    let log2ub := atanhUpper (1 / 3) terms
    (a : ℚ) * log2ub + atanhUpper u terms

theorem logNatUpperK_eq {p : ℕ} (hp : p < 1048576) (terms : ℕ) :
    logNatUpperK p terms = logNatUpper p terms := by
  unfold logNatUpperK logNatUpper
  rw [dyadicDecompAux20_eq hp]

def witnessTermLowerK (cert : BDDFCertData) (w : BDDFWitness) : ℚ :=
  let logLB := logNatLowerK w.p cert.logTerms
  let logUB := logNatUpperK w.p cert.logTerms
  let fLo := fStepRatK cert.M cert.g cert.stepH ((w.m : ℚ) * logLB)
  let fHi := fStepRatK cert.M cert.g cert.stepH ((w.m : ℚ) * logUB)
  let fMin := max 0 (min fLo fHi)
  let coeff := (4 * (w.mult : ℚ) * logLB) / ((w.p ^ w.m + 1 : ℕ) : ℚ)
  coeff * fMin

theorem witnessTermLowerK_eq (cert : BDDFCertData) (w : BDDFWitness)
    (hp : w.p < 1048576) :
    witnessTermLowerK cert w = witnessTermLower cert w := by
  unfold witnessTermLowerK witnessTermLower
  rw [logNatLowerK_eq hp, logNatUpperK_eq hp]
  simp only [fStepRatK_eq]

def poleTermK (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((sumFin g : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0K M g : ℚ))

theorem poleTermK_eq (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) :
    poleTermK M g h d = poleTerm M g h d := by
  unfold poleTermK poleTerm
  rw [sumFin_eq, R0K_eq]

def archUpperK (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ) : ℚ :=
  (1 - fRatK M g 1) * (M1_upper n r1 / h + M2_upper n r1 / (h ^ 2))

theorem archUpperK_eq (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (n r1 : ℕ) :
    archUpperK M g h n r1 = archUpper M g h n r1 := by
  unfold archUpperK archUpper
  rw [fRatK_eq]

def poitouCeilingUpperK (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    - (cert.n : ℚ) * gammaLog4piLower
    - (cert.r1 : ℚ)
    + poleTermK cert.M cert.g cert.stepH cert.d
    + archUpperK cert.M cert.g cert.stepH cert.n cert.r1

theorem poitouCeilingUpperK_eq (cert : BDDFCertData) :
    poitouCeilingUpperK cert = poitouCeilingUpper cert := by
  unfold poitouCeilingUpperK poitouCeilingUpper
  rw [poleTermK_eq, archUpperK_eq]

def certWeightLowerFPK (cert : BDDFCertData) : ℤ :=
  cert.witnesses.foldl
    (fun acc w => acc + ⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋) 0

def poitouCeilingUpperFPK (cert : BDDFCertData) : ℤ :=
  ⌈(marginScale : ℚ) * poitouCeilingUpperK cert⌉

/-- Fold with an additive step: initial accumulator splits off.
    Used to combine chunk fold lemmas. -/
theorem foldl_add_init (t : BDDFWitness → ℤ) :
    ∀ (l : List BDDFWitness) (acc : ℤ),
      l.foldl (fun a w => a + t w) acc =
        acc + l.foldl (fun a w => a + t w) 0 := by
  intro l
  induction l with
  | nil => intro acc; simp
  | cons w l ih =>
    intro acc
    simp only [List.foldl_cons]
    rw [ih, ih (0 + t w)]
    ring

/-- K analogue of foldl_floor_le, under the `p < 2 ^ 20` guard
    that makes the fuel-20 log bounds equal to the originals. -/
theorem foldl_floor_le_K (cert : BDDFCertData) :
    ∀ (l : List BDDFWitness) (accI : ℤ) (accQ : ℚ),
      (∀ w ∈ l, w.p < 1048576) →
      (accI : ℚ) ≤ (marginScale : ℚ) * accQ →
      ((l.foldl
          (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋)
          accI : ℤ) : ℚ) ≤
        (marginScale : ℚ) *
          l.foldl (fun a w => a + witnessTermLower cert w) accQ := by
  intro l
  induction l with
  | nil => intro accI accQ _hmem h; simpa using h
  | cons w l ih =>
    intro accI accQ hmem h
    simp only [List.foldl_cons]
    apply ih
    · intro x hx
      exact hmem x (List.mem_cons_of_mem w hx)
    · have hf : ((⌊(marginScale : ℚ) * witnessTermLowerK cert w⌋ : ℤ) : ℚ) ≤
          (marginScale : ℚ) * witnessTermLower cert w := by
        rw [witnessTermLowerK_eq cert w (hmem w (by simp))]
        exact Int.floor_le _
      have hexp : (marginScale : ℚ) * (accQ + witnessTermLower cert w) =
          (marginScale : ℚ) * accQ +
            (marginScale : ℚ) * witnessTermLower cert w := by ring
      rw [hexp]
      push_cast
      linarith

'''
rep('theorem foldl_floor_le (cert : BDDFCertData) :',
    kblock + 'theorem foldl_floor_le (cert : BDDFCertData) :')

# ---- checker def + spec ----
old_check = '''def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0 cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (poitouCeilingUpperFP cert < certWeightLowerFP cert)'''
new_check = '''def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0K cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (∀ w ∈ cert.witnesses, w.p < 1048576)
    && decide (poitouCeilingUpperFPK cert < certWeightLowerFPK cert)'''
rep(old_check, new_check)

old_spec_tail = '''  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  have hlt : poitouCeilingUpperFP cert < certWeightLowerFP cert := hC.2
  have hscale : (0 : ℚ) < (marginScale : ℚ) := by
    norm_num [marginScale]
  have hceil : (marginScale : ℚ) * poitouCeilingUpper cert ≤
      (poitouCeilingUpperFP cert : ℚ) := by
    unfold poitouCeilingUpperFP
    exact Int.le_ceil _
  have hweight : (certWeightLowerFP cert : ℚ) ≤
      (marginScale : ℚ) * certWeightLower cert := by
    unfold certWeightLowerFP certWeightLower
    exact foldl_floor_le cert cert.witnesses 0 0 (by simp)
  have hmul : (marginScale : ℚ) * poitouCeilingUpper cert <
      (marginScale : ℚ) * certWeightLower cert :=
    lt_of_le_of_lt hceil
      (lt_of_lt_of_le (by exact_mod_cast hlt) hweight)
  exact (mul_lt_mul_left hscale).mp hmul'''
new_spec_tail = '''  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  have hlt : poitouCeilingUpperFPK cert < certWeightLowerFPK cert := hC.2
  have hsmall : ∀ w ∈ cert.witnesses, w.p < 1048576 := hC.1.2
  have hscale : (0 : ℚ) < (marginScale : ℚ) := by
    norm_num [marginScale]
  have hceil : (marginScale : ℚ) * poitouCeilingUpper cert ≤
      (poitouCeilingUpperFPK cert : ℚ) := by
    unfold poitouCeilingUpperFPK
    rw [poitouCeilingUpperK_eq]
    exact Int.le_ceil _
  have hweight : (certWeightLowerFPK cert : ℚ) ≤
      (marginScale : ℚ) * certWeightLower cert := by
    unfold certWeightLowerFPK certWeightLower
    exact foldl_floor_le_K cert cert.witnesses 0 0 hsmall (by simp)
  have hmul : (marginScale : ℚ) * poitouCeilingUpper cert <
      (marginScale : ℚ) * certWeightLower cert :=
    lt_of_le_of_lt hceil
      (lt_of_lt_of_le (by exact_mod_cast hlt) hweight)
  by_contra hnot
  push_neg at hnot
  -- hnot : certWeightLower cert ≤ poitouCeilingUpper cert, so
  -- the ceiling-minus-weight difference is nonnegative. (The
  -- lane122 c13 copy has this difference reversed; it was
  -- never dispatched, and as written it does not typecheck.)
  have hprod : (0 : ℚ) ≤
      (poitouCeilingUpper cert - certWeightLower cert) *
        (marginScale : ℚ) :=
    mul_nonneg (sub_nonneg.mpr hnot) (le_of_lt hscale)
  nlinarith [hprod, hmul]'''
rep(old_spec_tail, new_spec_tail)

# ---- witnesses split into chunks ----
wstart = out.index('/-- t10 subset witnesses')
wend = out.index('/-- Priced subset certificate')
chunk_defs = []
for i, ch in enumerate(chunks):
    body = ',\n'.join('  ' + e for e in ch)
    chunk_defs.append(
        f'def witnessesChunk{i} : List BDDFWitness :=\n[\n{body}\n]\n')
witness_block = (
    '/-- t10 subset witnesses: first 790 entries of lane117\n'
    '    witnessesT10, byte-verbatim, p <= 10091, mult sum 1222.\n'
    '    Split into 16 chunks (lane122 fix) so each chunk fold\n'
    '    lemma is a bounded kernel decide; witnessesT10sub is\n'
    '    their append, the same list in the same order. -/\n'
    + '\n'.join(chunk_defs)
    + '\ndef witnessesT10sub : List BDDFWitness :=\n  '
    + ' ++ '.join(f'witnessesChunk{i}' for i in range(NCH))
    + '\n\n')
out = out[:wstart] + witness_block + out[wend:]

rep('''/-- Prefix truncations of the subset cert, kernel-cost probes:
    exact margins are negative at 100/200/400 (margin > 0 first
    at 614 entries), so each probe decide proves `= false` while
    evaluating the full fixed-point fold at that size. -/''',
    '''/-- Prefix truncations of the subset cert (kept for reference;
    the lane122 chunk lemmas below supersede the old prefix
    probes). -/''')

# ---- replace probes + check theorem ----
pstart = out.index('example : certT10sub.witnesses.length')
pend = out.index('/-- Exact rational margin')
fold_fn = ('(fun a w => a + ⌊(marginScale : ℚ) * '
           'witnessTermLowerK certT10sub w⌋)')
lines = []
lines.append('example : certT10sub.witnesses.length = 790 := by decide +kernel')
lines.append('example : certT10sub.witnesses.all checkWitnessValid = true := by')
lines.append('  decide +kernel')
lines.append('example : 2 + certT10sub.B ≤ 10 - 3 := by decide')
lines.append('example : certT10sub.d = 2 ^ (certT10sub.B + 1) := by decide')
lines.append('')
lines.append('/-- Fixed-point ceiling at the subset cert, kernel decide. -/')
lines.append(f'theorem ceilFP_certT10sub :')
lines.append(f'    poitouCeilingUpperFPK certT10sub = {ceil_fp} := by')
lines.append('  decide +kernel')
lines.append('')
for i, v in enumerate(chunk_vals):
    lines.append(f'theorem chunkFP{i} :')
    lines.append(f'    witnessesChunk{i}.foldl {fold_fn} 0 = {v} := by')
    lines.append('  decide +kernel')
    lines.append('')
    lines.append(f'theorem chunkFP{i}\' (acc : ℤ) :')
    lines.append(f'    witnessesChunk{i}.foldl {fold_fn} acc = acc + {v} := by')
    lines.append(f'  rw [foldl_add_init, chunkFP{i}]')
    lines.append('')
lines.append('/-- Fixed-point weight at the subset cert: chunk folds')
lines.append('    combined by foldl_append, no whole-list decide. -/')
lines.append('theorem weightFP_certT10sub :')
lines.append(f'    certWeightLowerFPK certT10sub = {weight_fp} := by')
lines.append('  unfold certWeightLowerFPK')
lines.append(f'  show witnessesT10sub.foldl {fold_fn} 0 = {weight_fp}')
lines.append('  unfold witnessesT10sub')
simp_lemmas = ', '.join(['List.foldl_append'] +
                        [f"chunkFP{i}'" for i in range(NCH)])
lines.append(f'  simp only [{simp_lemmas}]')
lines.append('  norm_num')
lines.append('')
lines.append('/-- The checker hypothesis hC at the priced subset, by')
lines.append('    chunked kernel decide on the K checker. Scaled')
lines.append('    margin 1049078 at scale 2^20 (weight minus ceiling')
lines.append('    fixed-point values above). -/')
lines.append('theorem check_certT10sub : checkBDDFMargin certT10sub = true := by')
lines.append('  unfold checkBDDFMargin')
lines.append('  simp only [Bool.and_eq_true, decide_eq_true_eq]')
lines.append('  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩')
lines.append('  · decide +kernel')
lines.append('  · decide +kernel')
lines.append('  · decide +kernel')
lines.append('  · rw [ceilFP_certT10sub, weightFP_certT10sub]')
lines.append('    norm_num')
lines.append('')
out = out[:pstart] + '\n'.join(lines) + '\n' + out[pend:]

# ---- extra axiom prints ----
out = out.rstrip('\n') + '''
#print axioms PoitouBDDF.checkBDDFMargin_spec
#print axioms Lane118PoitouSubset.margin_certT10sub
#print axioms Lane118PoitouSubset.delta_le_5_of_linkage_t10sub
#print axioms Lane118PoitouSubset.budget_t10sub
'''

assert 'sorry' not in out
assert 'native_decide' not in out
assert 'set_option profiler' not in out
assert sum(1 for ln in out.splitlines()
           if ln.startswith('set_option')) == 2
open('drafts/lane122_poitou_fix.lean', 'w').write(out)
print('wrote drafts/lane122_poitou_fix.lean', len(out.splitlines()), 'lines')
