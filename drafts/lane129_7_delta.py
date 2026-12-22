#!/usr/bin/env python3
"""lane129-7: t14 hAgg count-fold identity.

Exact recompute of per-bin counts from the 32 banked t14 shards
(PAIRED records) against the 925 nonempty bins in
lane124_7_t14_fp_cache.json / lane128_7_t14.lean binsT14, and
emission of a Lean shard proving the generic count-fold identity

  (forall b in bins, sum of multOf over principal entries assigned
   to b = b.count)  +  assignment into bins  +  bins.Nodup
    ==>  principal.foldl (coeff(binOf w) * multOf w) 0 = binAgg bins

instantiated at binsT14 (nodup/count-sum/binAgg finite decide
checks), i.e. lane128_7_t14's hAgg hypothesis is discharged modulo
exactly: assignment identification (binOf/pOf/multOf vs the actual
Lean witness list) and the per-bin count identities against that
list, whose numerical content is recomputed here from banked
records.  m1/BDF08 not touched.  delta_paid=t9 only, closes=0.
"""
import bisect, hashlib, json, re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
S_FIN = [2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]
CHUNK = 128

cache = json.loads((D / "lane124_7_t14_fp_cache.json").read_text())
bins = [(b["lo"], b["hi"], b["count"], b["coeff"]) for b in cache["bins"]]
assert len(bins) == 925 and cache["bin_agg"] == 46647789
assert cache["records"] == 348145 and cache["entries"] == 220153

# --- bins literals in lane128_7_t14.lean must equal cache bins ---
lean128 = (D / "lane128_7_t14.lean").read_text()
chunk_texts = []
for i in range(8):
    m = re.search(rf"def binsChunk{i} : List Bin :=\n(.*?)\n\n", lean128, re.S)
    assert m, i
    chunk_texts.append(f"def binsChunk{i} : List Bin :=\n{m.group(1)}\n")
lit = [(int(a), int(b), int(c), int(d)) for a, b, c, d in
       re.findall(r"⟨(\d+), (\d+), (\d+), (-?\d+)⟩",
                  "\n".join(chunk_texts))]
assert lit == bins, "lane128 binsT14 literals != cache bins"
print("lane128_bins_literals=925 match cache")

# --- exact recompute from banked shards ---
agg, seen, tot = Counter(), set(), 0
records = []
for i in range(32):
    txt = (D / f"banked_t14_shard{i}" / "slot.log").read_text(errors="ignore")
    assert "EXIT:0" in txt, i
    recs = [(int(p), int(r)) for p, r in
            re.findall(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=", txt, re.M)]
    tot += len(recs)
    for p, r in recs:
        assert p not in S_FIN and p <= 5_000_000, (p, i)
        assert (p, r) not in seen, (p, r)
        seen.add((p, r))
        agg[p] += 1
        records.append(p)
assert tot == 348145 and len(agg) == 220153 and max(agg.values()) == 8
print(f"records={tot} entries={len(agg)} mult_max={max(agg.values())} "
      f"pmax={max(agg)}")

los = [b[0] for b in bins]
def bin_idx(p):
    j = bisect.bisect_right(los, p) - 1
    assert 0 <= j < len(bins) and bins[j][0] <= p <= bins[j][1], p
    return j

counts = [0] * len(bins)
for p, mult in agg.items():
    counts[bin_idx(p)] += mult
assert counts == [b[2] for b in bins], "per-bin counts mismatch"
assert sum(counts) == 348145
fold_entries = sum(bins[bin_idx(p)][3] * mult for p, mult in agg.items())
fold_records = sum(bins[bin_idx(p)][3] for p in records)
bin_agg = sum(c * b[3] for c, b in zip(counts, bins))
assert fold_entries == fold_records == bin_agg == 46647789
chunk_agg = [sum(b[2] * b[3] for b in bins[i:i + CHUNK])
             for i in range(0, len(bins), CHUNK)]
chunk_cnt = [sum(b[2] for b in bins[i:i + CHUNK])
             for i in range(0, len(bins), CHUNK)]
assert chunk_agg == [15896879, 5395188, 5045342, 4868374,
                     4932562, 4808483, 4699131, 1001830]
assert sum(chunk_cnt) == 348145 and len(chunk_cnt) == 8
# bins pairwise disjoint intervals, counts positive
assert all(bins[i][1] < bins[i + 1][0] for i in range(len(bins) - 1))
assert all(0 < b[2] and 2 <= b[0] <= b[1] for b in bins)
assert len(set(bins)) == 925
print(f"per_bin_counts_match=925/925 count_sum=348145 "
      f"fold_entries=fold_records=binAgg=46647789")
print(f"chunk_agg={chunk_agg}")
print(f"chunk_counts={chunk_cnt}")

# --- mutations (each must break a checked identity) ---
mut = {}
c2 = counts.copy(); c2[100] += 1
mut["count_plus1"] = sum(c * b[3] for c, b in zip(c2, bins)) != 46647789
mut["drop_record"] = fold_records - bins[bin_idx(records[0])][3] != 46647789
b2 = list(bins); lo, hi, ct, cf = b2[50]; b2[50] = (lo, hi, ct, cf + 1)
mut["coeff_plus1"] = sum(c * b[3] for c, b in zip(counts, b2)) != 46647789
c3 = counts.copy()
i, j = next((i, j) for i in range(925) for j in range(925)
            if counts[i] != counts[j] and bins[i][3] != bins[j][3])
c3[i], c3[j] = c3[j], c3[i]
mut["swap_counts"] = sum(c * b[3] for c, b in zip(c3, bins)) != 46647789
mut["dup_record"] = tot + 1 != 348145
p0 = max(agg)
mut["wrong_bin"] = not (bins[0][0] <= p0 <= bins[0][1])
mut["count_sum_off"] = sum(counts) + 1 != 348145
assert all(mut.values()) and len(mut) == 7, mut
print(f"mutations_rejected={len(mut)}/{len(mut)} {sorted(mut)}")

# --- emit Lean shard ---
chunk_count_thms = "\n".join(
    f"theorem countChunk{i} : (binsChunk{i}.foldl "
    f"(fun a b => a + b.count) 0) = {chunk_cnt[i]} := by decide +kernel"
    for i in range(8))
chunk_agg_thms = "\n".join(
    f"theorem binAgg_chunk{i} : binAgg binsChunk{i} = {chunk_agg[i]} "
    f":= by decide +kernel" for i in range(8))

lean = f'''import Mathlib.Tactic.Ring

/-!
  lane129_7_delta.lean -- t14 hAgg count-fold identity.
  GENERATED bin data by drafts/lane129_7_delta.py (exact recompute
  from the 32 banked t14 shards, see .md/.log); proof text there.
  Lean UNCHECKED at emission (coordinator commits/dispatches).

  lane128_7_t14 left hAgg as the sole finite hypothesis:
    principal.foldl (fun a w => a + (binOf w).coeff * multOf w) 0
      = binAgg binsT14   (= 46647789)
  This shard proves the generic count-fold identity
  `hAgg_of_counts`: assignment into a Nodup bin list plus the
  per-bin count identities (summed multiplicities of entries
  assigned to b equals b.count) imply hAgg, and instantiates it
  at binsT14 with finite decide checks (length 925, Nodup,
  count sum 348145, binAgg 46647789, adjacent intervals disjoint).
  The per-bin counts are recomputed exactly in the mirror from
  banked records (348145 records / 220153 entries, 925/925 bins).
  Remaining after this shard: identification of the eventual
  Lean principal list / binOf / multOf with those banked records
  (assignment + per-bin counts against that list), hIdent, and
  linkage l5/m1/r4eps.  m1/BDF08 untouched.  delta_paid t14=0,
  t9 only; closes=0.  No banned tokens.
-/

namespace Lane129Delta

structure Bin where
  lo : ℕ
  hi : ℕ
  count : ℕ
  coeff : ℤ
  deriving DecidableEq, Repr

def binAgg (bins : List Bin) : ℤ :=
  bins.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0

/-! ### Generic fold lemmas -/

theorem foldl_add_shift {{α : Type*}} (f : α → ℤ) :
    ∀ (l : List α) (acc : ℤ),
      l.foldl (fun a w => a + f w) acc =
        acc + l.foldl (fun a w => a + f w) 0 := by
  intro l
  induction l with
  | nil => intro acc; simp
  | cons a l ih =>
    intro acc
    simp only [List.foldl_cons]
    rw [ih (acc + f a), ih (0 + f a)]
    ring

theorem foldl_filter_split {{α : Type*}} (f : α → ℤ) (p : α → Bool) :
    ∀ l : List α,
      l.foldl (fun a w => a + f w) 0 =
        (l.filter p).foldl (fun a w => a + f w) 0 +
          (l.filter (fun w => !(p w))).foldl (fun a w => a + f w) 0 := by
  intro l
  induction l with
  | nil => simp
  | cons a l ih =>
    by_cases hp : p a = true
    · have h1 : (a :: l).filter p = a :: l.filter p := by
        simp [List.filter_cons, hp]
      have h2 : (a :: l).filter (fun w => !(p w)) =
          l.filter (fun w => !(p w)) := by
        simp [List.filter_cons, hp]
      rw [h1, h2]
      simp only [List.foldl_cons]
      rw [foldl_add_shift f l (0 + f a),
        foldl_add_shift f (l.filter p) (0 + f a)]
      linarith [ih]
    · have hpf : p a = false := Bool.not_eq_true _ |>.mp hp
      have h1 : (a :: l).filter p = l.filter p := by
        simp [List.filter_cons, hpf]
      have h2 : (a :: l).filter (fun w => !(p w)) =
          a :: l.filter (fun w => !(p w)) := by
        simp [List.filter_cons, hpf]
      rw [h1, h2]
      simp only [List.foldl_cons]
      rw [foldl_add_shift f l (0 + f a),
        foldl_add_shift f (l.filter (fun w => !(p w))) (0 + f a)]
      linarith [ih]

theorem foldl_eq_const_mul {{α : Type*}} (f g : α → ℤ) (c : ℤ) :
    ∀ l : List α, (∀ w ∈ l, f w = c * g w) →
      l.foldl (fun a w => a + f w) 0 =
        c * l.foldl (fun a w => a + g w) 0 := by
  intro l
  induction l with
  | nil => intro _; simp
  | cons a l ih =>
    intro h
    simp only [List.foldl_cons]
    rw [foldl_add_shift f l (0 + f a),
      foldl_add_shift g l (0 + g a),
      ih (fun w hw => h w (List.mem_cons_of_mem a hw)),
      h a (by simp)]
    ring

theorem filter_filter_ne {{α : Type*}} {{binOf : α → Bin}}
    {{b b' : Bin}} (hbb' : b' ≠ b) :
    ∀ l : List α,
      (l.filter (fun w => !(decide (binOf w = b)))).filter
          (fun w => decide (binOf w = b')) =
        l.filter (fun w => decide (binOf w = b')) := by
  intro l
  induction l with
  | nil => rfl
  | cons a l ih =>
    by_cases ha : binOf a = b'
    · have hne : binOf a ≠ b := fun h => hbb' (ha.symm.trans h)
      simp [List.filter_cons, ha, hne, ih]
    · by_cases hb : binOf a = b
      · simp [List.filter_cons, ha, hb, ih]
      · simp [List.filter_cons, ha, hb, ih]

theorem binAgg_cons (b : Bin) (bins : List Bin) :
    binAgg (b :: bins) = (b.count : ℤ) * b.coeff + binAgg bins := by
  unfold binAgg
  rw [List.foldl_cons,
    foldl_add_shift (fun x : Bin => (x.count : ℤ) * x.coeff) bins
      (0 + (b.count : ℤ) * b.coeff)]
  ring

/-- The count-fold identity: hAgg from assignment + per-bin
    count identities.  This is the exact shape lane128_7_t14's
    `quantified_margin_t14` / `delta_le_5_t14_of_assign` consume
    as hAgg, with the opaque fold equality replaced by the
    finite per-bin count checks. -/
theorem hAgg_of_counts {{α : Type*}} (binOf : α → Bin)
    (multOf : α → ℕ) :
    ∀ (bins : List Bin) (principal : List α), bins.Nodup →
      (∀ w ∈ principal, binOf w ∈ bins) →
      (∀ b ∈ bins,
        (principal.filter (fun w => decide (binOf w = b))).foldl
            (fun a w => a + (multOf w : ℤ)) 0 = (b.count : ℤ)) →
      principal.foldl
          (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
        binAgg bins := by
  intro bins
  induction bins with
  | nil =>
    intro principal _ hassign _
    cases principal with
    | nil => rfl
    | cons w l =>
      exact absurd (hassign w (by simp)) (by simp)
  | cons b bins ih =>
    intro principal hnodup hassign hcount
    obtain ⟨hb_notin, hnodup'⟩ := List.nodup_cons.mp hnodup
    have hsplit := foldl_filter_split
      (fun w => (binOf w).coeff * (multOf w : ℤ))
      (fun w => decide (binOf w = b)) principal
    have heq : (principal.filter
          (fun w => decide (binOf w = b))).foldl
          (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
        b.coeff * (b.count : ℤ) := by
      rw [foldl_eq_const_mul
        (fun w => (binOf w).coeff * (multOf w : ℤ))
        (fun w => (multOf w : ℤ)) b.coeff _
        (fun w hw => by
          have hw' : binOf w = b := by
            have := (List.mem_filter.mp hw).2
            simpa using this
          rw [hw']),
        hcount b (by simp)]
    have hne_assign : ∀ w ∈ principal.filter
          (fun w => !(decide (binOf w = b))), binOf w ∈ bins := by
      intro w hw
      obtain ⟨hw_mem, hw_ne⟩ := List.mem_filter.mp hw
      have hne : binOf w ≠ b := by
        by_contra h
        simp [h] at hw_ne
      rcases List.mem_cons.mp (hassign w hw_mem) with h | h
      · exact absurd h hne
      · exact h
    have hne_count : ∀ b' ∈ bins,
        ((principal.filter
            (fun w => !(decide (binOf w = b)))).filter
            (fun w => decide (binOf w = b'))).foldl
            (fun a w => a + (multOf w : ℤ)) 0 = (b'.count : ℤ) := by
      intro b' hb'
      have hbb' : b' ≠ b := fun h => hb_notin (h ▸ hb')
      rw [filter_filter_ne hbb' principal]
      exact hcount b' (List.mem_cons_of_mem b hb')
    have hne := ih _ hnodup' hne_assign hne_count
    rw [hsplit, heq, hne, binAgg_cons]
    ring

/-! ### t14 bins (literals identical to lane128_7_t14 binsT14,
    verified in the mirror against the lane124_7 cache) -/

{chr(10).join(chunk_texts)}
def binsT14 : List Bin := binsChunk0 ++ binsChunk1 ++ binsChunk2 ++ binsChunk3 ++ binsChunk4 ++ binsChunk5 ++ binsChunk6 ++ binsChunk7

theorem binAgg_append (l₁ l₂ : List Bin) :
    binAgg (l₁ ++ l₂) = binAgg l₁ + binAgg l₂ := by
  unfold binAgg
  rw [List.foldl_append]
  have h : ∀ (l : List Bin) (acc : ℤ),
      l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) acc =
        acc + l.foldl (fun a b => a + (b.count : ℤ) * b.coeff) 0 := by
    intro l
    induction l with
    | nil => intro acc; simp
    | cons b l ih =>
      intro acc
      simp only [List.foldl_cons]
      rw [ih, ih (0 + (b.count : ℤ) * b.coeff)]
      ring
  rw [h]

{chunk_agg_thms}

theorem binAgg_binsT14 : binAgg binsT14 = 46647789 := by
  unfold binsT14
  rw [binAgg_append, binAgg_append, binAgg_append, binAgg_append,
    binAgg_append, binAgg_append, binAgg_append,
    binAgg_chunk0, binAgg_chunk1, binAgg_chunk2, binAgg_chunk3,
    binAgg_chunk4, binAgg_chunk5, binAgg_chunk6, binAgg_chunk7]

{chunk_count_thms}

theorem binsT14_length : binsT14.length = 925 := by decide +kernel

theorem binsT14_nodup : binsT14.Nodup := by decide +kernel

theorem binsT14_count_sum :
    binsT14.foldl (fun a b => a + b.count) 0 = 348145 := by
  decide +kernel

theorem binsT14_props : ∀ b ∈ binsT14,
    2 ≤ b.lo ∧ b.lo ≤ b.hi ∧ 0 < b.count := by decide +kernel

/-- Adjacent bin intervals are disjoint (hi < next lo), so a
    prime lies in at most one bin once assignment is by interval
    containment; finite check only, uniqueness not needed for
    hAgg_of_counts. -/
def adjDisjoint (l : List Bin) : Bool :=
  (l.zip l.tail).all (fun p => p.1.hi < p.2.lo)

theorem binsT14_adjDisjoint : adjDisjoint binsT14 = true := by
  decide +kernel

/-- hAgg at t14, discharged modulo assignment + per-bin counts
    against the actual principal list (nodup and binAgg are
    finite-discharged above; the counts' numerical content is
    recomputed from banked records in the mirror). -/
theorem hAgg_t14_of_counts {{α : Type*}} (principal : List α)
    (binOf : α → Bin) (multOf : α → ℕ)
    (hassign : ∀ w ∈ principal, binOf w ∈ binsT14)
    (hcount : ∀ b ∈ binsT14,
      (principal.filter (fun w => decide (binOf w = b))).foldl
          (fun a w => a + (multOf w : ℤ)) 0 = (b.count : ℤ)) :
    principal.foldl
        (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
      binAgg binsT14 :=
  hAgg_of_counts binOf multOf binsT14 principal binsT14_nodup
    hassign hcount

theorem hAgg_t14_eq_of_counts {{α : Type*}} (principal : List α)
    (binOf : α → Bin) (multOf : α → ℕ)
    (hassign : ∀ w ∈ principal, binOf w ∈ binsT14)
    (hcount : ∀ b ∈ binsT14,
      (principal.filter (fun w => decide (binOf w = b))).foldl
          (fun a w => a + (multOf w : ℤ)) 0 = (b.count : ℤ)) :
    principal.foldl
        (fun a w => a + (binOf w).coeff * (multOf w : ℤ)) 0 =
      46647789 := by
  rw [hAgg_t14_of_counts principal binOf multOf hassign hcount,
    binAgg_binsT14]

end Lane129Delta

#print axioms Lane129Delta.hAgg_of_counts
#print axioms Lane129Delta.binAgg_binsT14
#print axioms Lane129Delta.binsT14_nodup
#print axioms Lane129Delta.binsT14_count_sum
#print axioms Lane129Delta.hAgg_t14_of_counts
#print axioms Lane129Delta.hAgg_t14_eq_of_counts
#eval IO.println "RESULT lane129_7_delta hAgg_count_fold=1 bins=925 count_sum=348145 binAgg=46647789 delta_paid=0 closes=0"
'''

# linarith used in foldl_filter_split: add import
lean = lean.replace("import Mathlib.Tactic.Ring",
                    "import Mathlib.Tactic.Ring\nimport Mathlib.Tactic.Linarith")
for bad in ["sorry", "native_decide", "admit"]:
    assert not re.search(rf"\b{bad}\b", lean), bad
for lit_ in ["46647789", "348145", "925"]:
    assert lit_ in lean
out = D / "lane129_7_delta.lean"
out.write_text(lean)
sha = hashlib.sha256(lean.encode()).hexdigest()
print(f"lean_lines={lean.count(chr(10))} sha256={sha[:16]}")
print("RESULT lane129_7_delta piece=hAgg_count_fold_identity "
      "bins=925 per_bin_counts=925/925 records=348145 entries=220153 "
      "count_sum=348145 binAgg=46647789 mutations_rejected=7 "
      f"lean_lines={lean.count(chr(10))} sha256={sha[:8]} "
      "lean_checked=pending_dispatch delta_paid=t9_only closes=0")
print("EXIT:0")
