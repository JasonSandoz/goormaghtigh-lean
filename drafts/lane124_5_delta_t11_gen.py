#!/usr/bin/env python3
"""Generate drafts/lane124_5_delta_t11.lean: chunked kernel hC at t11.

Prefix: drafts/lane122_poitou_fix.lean through `end Lane116Poitou`
(K checker + linkage + budget; slot 51171411826 EXIT:0, 11/11
standard axioms at t10sub). Suffix: first N=2700 t11 witnesses
verbatim from drafts/lane122_delta2_t11.lean (slot 51170624170
EXIT:0, margin hC there #eval-only), split into 54 chunks of 50
(lane122 t10 pattern), each chunk fold + ceiling by decide +kernel,
combined via List.foldl_append / foldl_add_init.

N choice: hC needs only FP margin > 0, not > 1. Exact replication
below: earliest FP-positive prefix is 2593 (scaled margin 1121);
2700 gives scaled margin 163114 with 675 fewer entries than the
priced margin>1 prefix 3375 (scaled margin 1048633), hence less
kernel work and a smaller witnessData obligation later.
Chunk/ceiling values from exact Fraction replication; asserts pin
them to the banked t11 values (C_fp=31427312, W_fp(3375)=32475945,
W_fp(full)=34626715) before emitting. No native_decide.
"""
import math
import re
from fractions import Fraction as F

N = 2700
CH = 50

fix = open('drafts/lane122_poitou_fix.lean').read()
t11 = open('drafts/lane122_delta2_t11.lean').read()

# ---- exact replication ----
sec = t11[t11.index('def witnessesT11'):t11.index('def certT11 :')]
entries = re.findall(
    r'\{ p := \d+, m := \d+, alphaNorm := \d+, '
    r'kind := WitnessKind\.principal, mult := \d+ \}', sec)
ws = [tuple(map(int, x)) for x in re.findall(
    r'\{ p := (\d+), m := (\d+), alphaNorm := (\d+), '
    r'kind := WitnessKind\.principal, mult := (\d+) \}', sec)]
assert len(ws) == len(entries) == 5864
assert all(m == 1 and an == p for p, m, an, _ in ws)
assert all(ws[i][0] < ws[i + 1][0] for i in range(len(ws) - 1))

M = 251
g = [min(i + 1, min(251 - i, 105)) for i in range(M)]
R0 = sum(x * x for x in g)
sg = sum(g)
assert (R0, sg) == (1234835, 15435), (R0, sg)


def autocorr(k):
    return sum(g[i] * g[i + k] for i in range(M) if i + k < M)


fr = [F(autocorr(k), R0) for k in range(300)]


def fStep(x):
    h = F(1, 4)
    if x < 0:
        return F(0)
    t = x / h
    k = math.floor(t)
    th = t - k
    return (1 - th) * fr[k] + th * fr[k + 1]


def atanhL(u, terms=8):
    s, cur = F(0), u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u * u
    return s


def atanhU(u, terms=8):
    u2 = u * u
    return atanhL(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


def dy(p):
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a += 1
        pow2 *= 2
    return a, pow2


L2L, L2U = atanhL(F(1, 3)), atanhU(F(1, 3))


def logL(p):
    a, pow2 = dy(p)
    return a * L2L + atanhL(F(p - pow2, p + pow2))


def logU(p):
    a, pow2 = dy(p)
    return a * L2U + atanhU(F(p - pow2, p + pow2))


def term(w):
    p, m, _an, mult = w
    lb, ub = logL(p), logU(p)
    fmin = max(F(0), min(fStep(m * lb), fStep(m * ub)))
    return F(4 * mult) * lb / (p ** m + 1) * fmin


scale = 1048576
vals = [math.floor(scale * term(w)) for w in ws]
pole = F(2) * F(1, 4) * sg ** 2 / (32 * R0)
M1 = 21 * F(24675, 10000) + F(13863, 10000)
M2 = 21 * F(42072, 10000) + F(32899, 10000)
arch = (1 - fr[1]) * (M1 / F(1, 4) + M2 / F(1, 16))
ceiling = F(93082083, 1000000) - 21 * F(3108, 1000) - 1 + pole + arch
ceil_fp = math.ceil(scale * ceiling)
# pin to banked artefacts (lane122_delta2_t11 header / slot 51170624170)
assert ceil_fp == 31427312, ceil_fp
assert sum(vals[:3375]) == 32475945, sum(vals[:3375])
assert sum(vals) == 34626715, sum(vals)
cum, first_pos = 0, None
for i, v in enumerate(vals, 1):
    cum += v
    if first_pos is None and cum > ceil_fp:
        first_pos = (i, cum - ceil_fp)
assert first_pos == (2593, 1121), first_pos

sub = ws[:N]
weight_fp = sum(vals[:N])
margin = weight_fp - ceil_fp
assert margin == 163114, margin
assert N % CH == 0
nch = N // CH
chunk_vals = [sum(vals[i:i + CH]) for i in range(0, N, CH)]
assert len(chunk_vals) == nch and sum(chunk_vals) == weight_fp
pmax = sub[-1][0]
mult_sum = sum(w[3] for w in sub)
assert pmax < 1048576
print(f'N={N} chunks={nch}x{CH} pmax={pmax} mult_sum={mult_sum}')
print(f'ceil_fp={ceil_fp} weight_fp={weight_fp} scaled_margin={margin}')
print(f'first_fp_positive={first_pos} ceiling={float(ceiling):.6f}')
print('chunk_vals', chunk_vals)

# ---- prefix: poitou_fix through end Lane116Poitou, own header ----
end_marker = 'end Lane116Poitou\n'
prefix = fix[:fix.index(end_marker) + len(end_marker)]
assert 'checkBDDFMargin' in prefix and 'witnessTermLowerK' in prefix
assert 'def certT10sub' not in prefix and 'namespace Lane118' not in prefix
head_end = prefix.index('import Mathlib')
header = f'''-- lane124_5_delta_t11.lean -- chunked kernel hC discharge at t11.
-- Prefix verbatim from drafts/lane122_poitou_fix.lean through
-- end Lane116Poitou (K checker: structural sumFin + dyadic fuel
-- 20 guarded by p < 2^20, every K variant proved equal to the
-- original; slot 51171411826 EXIT:0 at t10sub, 11/11 standard
-- axioms). Suffix: first {N} t11 witnesses verbatim from
-- drafts/lane122_delta2_t11.lean (slot 51170624170 EXIT:0, where
-- margin hC was #eval only), split into {nch} chunks of {CH}; each
-- chunk fold and the ceiling by decide +kernel, combined via
-- List.foldl_append. hC needs only FP margin > 0: earliest
-- FP-positive prefix is 2593 (scaled margin 1121); {N} entries
-- give W_fp={weight_fp}, C_fp={ceil_fp}, scaled margin {margin}
-- at scale 2^20, vs the priced margin>1 prefix 3375 (1048633).
-- Generated by drafts/lane124_5_delta_t11_gen.py; chunk values
-- exact-Fraction replicated and pinned to banked C_fp/W_fp.
-- Even on PASS delta_paid stays t9 only: gamma/arch/m1/linkage
-- fields remain hypotheses/owed.
'''
out = header + prefix[head_end:]

# ---- suffix ----
s = []
s.append(f'''
/-! === lane124_5: t11 subset cert + chunked kernel hC ===

  Scalars verbatim from lane122_delta2_t11 certT11 (n=21, r1=1,
  d=32, B=4, logDKUpper=93082083/1000000, M=251 trapezoid
  g i = min (i+1) (min (251-i) 105), h=1/4, logTerms=8);
  witnesses = first {N} entries by p (p <= {pmax}, mult sum
  {mult_sum}), split into {nch} chunks of {CH} so each chunk fold
  lemma is a bounded kernel decide (lane122 t10 pattern). -/

namespace Lane124DeltaT11

open PoitouBDDF PoitouLinkageNs
''')
for ci in range(nch):
    s.append(f'\ndef witnessesChunk{ci} : List BDDFWitness :=\n[')
    chunk = entries[ci * CH:(ci + 1) * CH]
    for j, e in enumerate(chunk):
        comma = ',' if j < len(chunk) - 1 else ''
        s.append(f'  {e}{comma}')
    s.append(']')
append_expr = ' ++\n  '.join(f'witnessesChunk{ci}' for ci in range(nch))
s.append(f'''
def witnessesT11sub : List BDDFWitness :=
  {append_expr}

/-- Subset certificate at t11 (see header for prefix choice). -/
def certT11sub : BDDFCertData :=
  {{ n := 21
    r1 := 1
    d := 32
    B := 4
    logDK_num := 93082083
    logDK_den := 1000000
    M := 251
    g := fun i => min (i.val + 1) (min (251 - i.val) 105)
    h_num := 1
    h_den := 4
    logTerms := 8
    witnesses := witnessesT11sub }}

example : certT11sub.witnesses.length = {N} := by decide +kernel
example : certT11sub.witnesses.all checkWitnessValid = true := by
  decide +kernel
example : 4 + certT11sub.B ≤ 11 - 3 := by decide
example : certT11sub.d = 2 ^ (certT11sub.B + 1) := by decide

/-- Fixed-point ceiling at the subset cert, kernel decide. -/
theorem ceilFP_certT11sub :
    poitouCeilingUpperFPK certT11sub = {ceil_fp} := by
  decide +kernel
''')
for ci, cv in enumerate(chunk_vals):
    s.append(f'''
theorem chunkFP{ci} :
    witnessesChunk{ci}.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = {cv} := by
  decide +kernel

theorem chunkFP{ci}' (acc : ℤ) :
    witnessesChunk{ci}.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) acc = acc + {cv} := by
  rw [foldl_add_init, chunkFP{ci}]''')
chunk_lemmas = ', '.join(f"chunkFP{ci}'" for ci in range(nch))
s.append(f'''
/-- Fixed-point weight at the subset cert: chunk folds
    combined by foldl_append, no whole-list decide. -/
theorem weightFP_certT11sub :
    certWeightLowerFPK certT11sub = {weight_fp} := by
  unfold certWeightLowerFPK
  show witnessesT11sub.foldl (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLowerK certT11sub w⌋) 0 = {weight_fp}
  unfold witnessesT11sub
  simp only [List.foldl_append, {chunk_lemmas}]
  norm_num

/-- The checker hypothesis hC at the t11 subset, by chunked
    kernel decide on the K checker. Scaled margin {margin}
    at scale 2^20 (weight minus ceiling fixed-point values). -/
theorem check_certT11sub : checkBDDFMargin certT11sub = true := by
  unfold checkBDDFMargin
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rw [ceilFP_certT11sub, weightFP_certT11sub]
    norm_num

/-- Exact rational margin recovered from the fixed-point check:
    corrected ceiling < subset weight. -/
theorem margin_certT11sub :
    poitouCeilingUpper certT11sub < certWeightLower certT11sub :=
  checkBDDFMargin_spec certT11sub check_certT11sub

/-- Consumption: a PoitouLinkage term at certT11sub (all linkage
    fields still hypotheses) yields deltaClass <= B = 4, with hC
    discharged by check_certT11sub. WEAK bound only. -/
theorem delta_le_4_of_linkage_t11sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 4 certT11sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    deltaClass ≤ 4 :=
  delta_class_le_of_linkage K 4 certT11sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT11sub

/-- Budget shape at t11: kerDimUpper 4 + deltaClass <= 11 - 3,
    via the lane116 adapter, hC discharged as above. Which
    BridgeInputs field consumes this is assembly-side and is
    not asserted here. -/
theorem budget_t11sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 4 certT11sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    4 + deltaClass ≤ 11 - 3 :=
  Lane116Poitou.budget_of_linkage K 4 certT11sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT11sub 4 11
    (by decide)

end Lane124DeltaT11

#print axioms PoitouBDDF.checkBDDFMargin_spec
#print axioms Lane124DeltaT11.check_certT11sub
#print axioms Lane124DeltaT11.margin_certT11sub
#print axioms Lane124DeltaT11.delta_le_4_of_linkage_t11sub
#print axioms Lane124DeltaT11.budget_t11sub

/- Expected #eval values (exact verifier): check = true,
   W_fp = {weight_fp}, C_fp = {ceil_fp}, length {N},
   mult sum {mult_sum}. -/
#eval PoitouBDDF.checkBDDFMargin Lane124DeltaT11.certT11sub
#eval PoitouBDDF.certWeightLowerFPK Lane124DeltaT11.certT11sub
#eval PoitouBDDF.poitouCeilingUpperFPK Lane124DeltaT11.certT11sub
#eval Lane124DeltaT11.certT11sub.witnesses.length
#eval Lane124DeltaT11.certT11sub.witnesses.foldl (fun acc w => acc + w.mult) 0
''')
out += '\n'.join(s)
assert 'sorry' not in out and 'native_decide' not in out
# witness entries verbatim, in order, exactly the first N
found = re.findall(
    r'\{ p := \d+, m := \d+, alphaNorm := \d+, '
    r'kind := WitnessKind\.principal, mult := \d+ \}', out)
assert found == entries[:N], (len(found), N)
open('drafts/lane124_5_delta_t11.lean', 'w').write(out)
print('wrote drafts/lane124_5_delta_t11.lean lines', out.count('\n') + 1)
print('RESULT lane124_5_gen N=%d chunks=%d ceil_fp=%d weight_fp=%d '
      'scaled_margin=%d pmax=%d mult_sum=%d' %
      (N, nch, ceil_fp, weight_fp, margin, pmax, mult_sum))
print('EXIT:0')
