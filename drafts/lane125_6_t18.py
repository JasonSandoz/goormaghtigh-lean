#!/usr/bin/env python3
"""lane125_6 t18: emit merged all-chunk AS shard lane125_6_t18.lean.

Sources (all banked EXIT:0 in pieces):
  B eq_chunk{k}        lane114_t18_b0 / lane116_t18_b{1..7}
  C shape_chunk{k}     lane116_t18_c{k}_shape
  nodup_pi_chunk{k}    lane122_t18_c{k}_nodup_code (code segments)
  D boundD_chunk{k}_*  lane124_8_t18_d (bits 19/22/23, run 51183717631)
A3 conjuncts 1-4 already EXIT:0 (lane123_8, run 51182627109);
this shard covers the remaining shape conjuncts (pi/im row length,
length 2048, Nodup) for the tree-concat pi/im plus cond2 tree
equality, instantiating lane124_9 AS wiring.  Every decide is
<=256 rows/codes; no 2048-row decide.  Literals extracted verbatim
and cross-verified identical across B/C/nodup files; D segment
literals verified identical to lane122 segments.
"""
import hashlib, re, sys
from pathlib import Path

D = Path(__file__).parent

def read(p): return (D / p).read_text()
def block(text, start, end=None):
    i = text.index(start)
    j = text.index(end, i) if end else len(text)
    return text[i:j].rstrip() + "\n"
def rows_of(defblock):
    return [[b == "true" for b in m.split(", ")]
            for m in re.findall(r"\[((?:false|true)(?:, (?:false|true))*)\]", defblock)]
def code18(row):
    c = 1
    for b in reversed(row):
        c = (1 if b else 0) + 2 * c
    return c
def segtree(k):
    s = [f"codes18_{k}_{i}" for i in range(8)]
    return f"((({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) ++ (({s[4]} ++ {s[5]}) ++ ({s[6]} ++ {s[7]})))"

parts = ["""/- lane125_6 t18 ENLARGED BRIDGE, AS instantiation (merged chunks).
    A3 shape conjuncts 1-4 EXIT:0 (lane123_8_t18bridge, run
    51182627109); D cross-chunk disjointness EXIT:0 (lane124_8,
    run 51183717631); abstract AS wiring EXIT:0 (lane124_9, run
    51183946832).  This file removes the co-import blocker: all 8
    chunks merged under one namespace, pi/im literals once each,
    B eq + C shape + lane122 code-segment nodup + D bit bounds per
    chunk (verbatim extraction, cross-verified by
    drafts/lane125_6_t18.py), then list-algebra assembly of the
    remaining shape conjuncts and cond2 for the tree concatenations.
    Every decide is <=256 rows/codes; no 2048-row decide, no
    sorry/native_decide, core only.
    Canonical-def caveat: pi2Gamma18EnlargedTree/imSigma18Tree are
    tree concatenations of the chunk literals, NOT proved equal to
    the swarm111 monolith literals (2048-row decide, banned shape
    50969258636); these defs are canonical for S1c consumption.
    Monolith shape_t18_enlarged has 10 atomic conjuncts; 1-4 are
    A3, this file proves the remaining 6 (pi rowlen/len/nodup,
    im rowlen/len/nodup) + cond2 tree equality. -/
set_option maxRecDepth 10000

namespace Lane1256T18
"""]

# generic lemmas: code18 block from chunk0 nodup file (verified same all k)
nodup0 = read("lane122_t18_c0_nodup_code.lean")
common = block(nodup0, "/-- Injective Nat code", "/-- Nodup of an append")
for k in range(8):
    t = read(f"lane122_t18_c{k}_nodup_code.lean")
    assert block(t, "/-- Injective Nat code", "/-- Nodup of an append") == common, k
parts.append(common)
parts.append("""/-- Nodup of an append separated by a predicate (generic form,
    lane124_9_t18_as EXIT:0; Nat-code instance used inside chunks,
    row-code instance used for the D tree). -/
theorem nodup_append_of_pred {α : Type} {p : α → Prop} {l1 l2 : List α}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ b ∈ l2, ¬ p b)
    (n1 : l1.Nodup) (n2 : l2.Nodup) : (l1 ++ l2).Nodup := by
  revert h1 n1
  induction l1 with
  | nil => intro _ _; simpa using n2
  | cons a l ih =>
      intro h1 n1
      obtain ⟨ha, hl⟩ := List.pairwise_cons.mp n1
      have h1' : ∀ x ∈ l, p x :=
        fun x hx => h1 x (List.mem_cons_of_mem a hx)
      have hpa : p a := h1 a List.mem_cons_self
      refine List.Pairwise.cons ?_ (ih h1' hl)
      intro x hx hax
      subst hax
      have hx' : a ∈ l ++ l2 := hx
      rw [List.mem_append] at hx'
      cases hx' with
      | inl hx => exact ha a hx rfl
      | inr hx => exact h2 a hx hpa

/-- ∀∈ over an append from ∀∈ over both sides (lane124_9). -/
theorem forall_append {α : Type} {p : α → Prop} {l1 l2 : List α}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ a ∈ l2, p a) :
    ∀ a ∈ l1 ++ l2, p a := by
  intro a ha
  rw [List.mem_append] at ha
  cases ha with
  | inl ha => exact h1 a ha
  | inr ha => exact h2 a ha

/-- Row form of a D code bound, via codes_eq_chunk{k}. -/
theorem bound_row_of_boundD {pi : List (List Bool)} {codes : List Nat}
    {d : Nat} (hcodes : pi.map code18 = codes)
    (hb : ∀ a ∈ codes, (a / d) % 2 < 1) :
    ∀ v ∈ pi, (code18 v / d) % 2 < 1 := by
  intro v hv
  apply hb
  rw [← hcodes]
  exact List.mem_map.mpr ⟨v, hv, rfl⟩

/-- Row form of a negated D code bound, via codes_eq_chunk{k}. -/
theorem bound_row_not_of_boundD {pi : List (List Bool)} {codes : List Nat}
    {d : Nat} (hcodes : pi.map code18 = codes)
    (hb : ∀ a ∈ codes, ¬ (a / d) % 2 < 1) :
    ∀ v ∈ pi, ¬ (code18 v / d) % 2 < 1 := by
  intro v hv hlt
  apply hb _ _ hlt
  rw [← hcodes]
  exact List.mem_map.mpr ⟨v, hv, rfl⟩
""")

dtext = read("lane124_8_t18_d.lean")
all_pi = []
for k in range(8):
    b = read("lane114_t18_b0.lean" if k == 0 else f"lane116_t18_b{k}.lean")
    c = read(f"lane116_t18_c{k}_shape.lean")
    n = read(f"lane122_t18_c{k}_nodup_code.lean")
    pi_b = block(b, f"def pi18_{k}", f"def im18_{k}")
    im_b = block(b, f"def im18_{k}", f"theorem eq_chunk{k}")
    assert block(c, f"def pi18_{k}", f"def im18_{k}") == pi_b, (k, "C pi")
    assert block(c, f"def im18_{k}", f"theorem shape_chunk{k}_lengths") == im_b, (k, "C im")
    assert block(n, f"def pi18_{k}", "/-- Injective Nat code") == pi_b, (k, "N pi")
    pi_rows, im_rows = rows_of(pi_b), rows_of(im_b)
    assert len(pi_rows) == len(im_rows) == 256 and pi_rows == im_rows, k
    assert all(len(r) == 37 for r in pi_rows), k
    all_pi += pi_rows
    segs = block(n, f"def codes18_{k}_0", f"theorem codes_eq_chunk{k}")
    seg_codes = [int(x) for x in re.findall(r"\d{6,}", segs)]
    assert seg_codes == [code18(r) for r in pi_rows], (k, "codes")
    # D segment literals identical to lane122 segments
    for s in range(8):
        dseg = block(dtext, f"def codes18_{k}_{s}",
                     f"def codes18_{k}_{s+1}" if s < 7 else f"def codes18_chunk{k}")
        nseg = block(n, f"def codes18_{k}_{s}",
                     f"def codes18_{k}_{s+1}" if s < 7 else f"theorem codes_eq_chunk{k}")
        assert dseg == nseg, (k, s, "D seg")
    # D bit bounds, codes18_chunk{k} unfolded to segment tree
    bounds = []
    for bit, dval in [(19, 524288), (22, 4194304), (23, 8388608)]:
        m = re.search(rf"theorem boundD_chunk{k}_bit{bit} :\n.*?\n", dtext)
        assert m, (k, bit)
        stmt = m.group(0).replace(f"codes18_chunk{k}", segtree(k))
        bounds.append(stmt)
        want = [19, 22, 23]
        vals = {(code // dval) % 2 for code in seg_codes}
        expect = 1 if (bit == 19 and k >= 4) or (bit == 22 and k in (2, 3, 6, 7)) \
            or (bit == 23 and k % 2 == 1) else 0
        assert vals == {expect}, (k, bit, vals)
        assert ("¬" in stmt) == (expect == 1), (k, bit, stmt)
    nodup_tail = block(n, f"theorem codes_eq_chunk{k}")
    nodup_tail = "\n".join(l for l in nodup_tail.splitlines()
                           if not l.startswith("#print")) + "\n"
    parts.append(f"\n/- ===== merged chunk {k} (B + C shape + nodup + D bounds) ===== -/\n")
    parts.append(pi_b); parts.append(im_b)
    parts.append(block(b, f"theorem eq_chunk{k}"))
    parts.append(block(c, f"theorem shape_chunk{k}_lengths"))
    parts.append(segs)
    parts.append(nodup_tail)
    parts.extend(bounds)

assert len(all_pi) == 2048 and len({tuple(r) for r in all_pi}) == 2048

parts.append("""
def pi2Gamma18EnlargedTree : List (List Bool) :=
  ((pi18_0 ++ pi18_1) ++ (pi18_2 ++ pi18_3)) ++
    ((pi18_4 ++ pi18_5) ++ (pi18_6 ++ pi18_7))

def imSigma18Tree : List (List Bool) :=
  ((im18_0 ++ im18_1) ++ (im18_2 ++ im18_3)) ++
    ((im18_4 ++ im18_5) ++ (im18_6 ++ im18_7))

/-- cond2 headline, tree form: from B eq_chunk0..7 by congruence. -/
theorem cond2_t18_tree : imSigma18Tree = pi2Gamma18EnlargedTree := by
  show (((im18_0 ++ im18_1) ++ (im18_2 ++ im18_3)) ++
      ((im18_4 ++ im18_5) ++ (im18_6 ++ im18_7))) =
    (((pi18_0 ++ pi18_1) ++ (pi18_2 ++ pi18_3)) ++
      ((pi18_4 ++ pi18_5) ++ (pi18_6 ++ pi18_7)))
  rw [eq_chunk0, eq_chunk1, eq_chunk2, eq_chunk3,
    eq_chunk4, eq_chunk5, eq_chunk6, eq_chunk7]

/-- Global pi nodup: chunk nodups + D bit bounds (23 pairs,
    22 quads, 19 halves) in row-code form. -/
theorem nodup_piTree : pi2Gamma18EnlargedTree.Nodup := by
  have hb0 : (∀ v ∈ pi18_0, (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_0, (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_0, (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_of_boundD codes_eq_chunk0 boundD_chunk0_bit23,
     bound_row_of_boundD codes_eq_chunk0 boundD_chunk0_bit22,
     bound_row_of_boundD codes_eq_chunk0 boundD_chunk0_bit19⟩
  have hb1 : (∀ v ∈ pi18_1, ¬ (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_1, (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_1, (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_not_of_boundD codes_eq_chunk1 boundD_chunk1_bit23,
     bound_row_of_boundD codes_eq_chunk1 boundD_chunk1_bit22,
     bound_row_of_boundD codes_eq_chunk1 boundD_chunk1_bit19⟩
  have hb2 : (∀ v ∈ pi18_2, (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_2, ¬ (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_2, (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_of_boundD codes_eq_chunk2 boundD_chunk2_bit23,
     bound_row_not_of_boundD codes_eq_chunk2 boundD_chunk2_bit22,
     bound_row_of_boundD codes_eq_chunk2 boundD_chunk2_bit19⟩
  have hb3 : (∀ v ∈ pi18_3, ¬ (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_3, ¬ (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_3, (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_not_of_boundD codes_eq_chunk3 boundD_chunk3_bit23,
     bound_row_not_of_boundD codes_eq_chunk3 boundD_chunk3_bit22,
     bound_row_of_boundD codes_eq_chunk3 boundD_chunk3_bit19⟩
  have hb4 : (∀ v ∈ pi18_4, (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_4, (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_4, ¬ (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_of_boundD codes_eq_chunk4 boundD_chunk4_bit23,
     bound_row_of_boundD codes_eq_chunk4 boundD_chunk4_bit22,
     bound_row_not_of_boundD codes_eq_chunk4 boundD_chunk4_bit19⟩
  have hb5 : (∀ v ∈ pi18_5, ¬ (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_5, (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_5, ¬ (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_not_of_boundD codes_eq_chunk5 boundD_chunk5_bit23,
     bound_row_of_boundD codes_eq_chunk5 boundD_chunk5_bit22,
     bound_row_not_of_boundD codes_eq_chunk5 boundD_chunk5_bit19⟩
  have hb6 : (∀ v ∈ pi18_6, (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_6, ¬ (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_6, ¬ (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_of_boundD codes_eq_chunk6 boundD_chunk6_bit23,
     bound_row_not_of_boundD codes_eq_chunk6 boundD_chunk6_bit22,
     bound_row_not_of_boundD codes_eq_chunk6 boundD_chunk6_bit19⟩
  have hb7 : (∀ v ∈ pi18_7, ¬ (code18 v / 8388608) % 2 < 1) ∧
      (∀ v ∈ pi18_7, ¬ (code18 v / 4194304) % 2 < 1) ∧
      (∀ v ∈ pi18_7, ¬ (code18 v / 524288) % 2 < 1) :=
    ⟨bound_row_not_of_boundD codes_eq_chunk7 boundD_chunk7_bit23,
     bound_row_not_of_boundD codes_eq_chunk7 boundD_chunk7_bit22,
     bound_row_not_of_boundD codes_eq_chunk7 boundD_chunk7_bit19⟩
  have pair01 : (pi18_0 ++ pi18_1).Nodup :=
    nodup_append_of_pred hb0.1 hb1.1 nodup_pi_chunk0 nodup_pi_chunk1
  have pair23 : (pi18_2 ++ pi18_3).Nodup :=
    nodup_append_of_pred hb2.1 hb3.1 nodup_pi_chunk2 nodup_pi_chunk3
  have pair45 : (pi18_4 ++ pi18_5).Nodup :=
    nodup_append_of_pred hb4.1 hb5.1 nodup_pi_chunk4 nodup_pi_chunk5
  have pair67 : (pi18_6 ++ pi18_7).Nodup :=
    nodup_append_of_pred hb6.1 hb7.1 nodup_pi_chunk6 nodup_pi_chunk7
  have quad0123 : ((pi18_0 ++ pi18_1) ++ (pi18_2 ++ pi18_3)).Nodup :=
    nodup_append_of_pred
      (forall_append hb0.2.1 hb1.2.1)
      (forall_append hb2.2.1 hb3.2.1) pair01 pair23
  have quad4567 : ((pi18_4 ++ pi18_5) ++ (pi18_6 ++ pi18_7)).Nodup :=
    nodup_append_of_pred
      (forall_append hb4.2.1 hb5.2.1)
      (forall_append hb6.2.1 hb7.2.1) pair45 pair67
  exact nodup_append_of_pred
    (forall_append (forall_append hb0.2.2 hb1.2.2)
      (forall_append hb2.2.2 hb3.2.2))
    (forall_append (forall_append hb4.2.2 hb5.2.2)
      (forall_append hb6.2.2 hb7.2.2))
    quad0123 quad4567

/-- Remaining shape conjuncts (monolith 5-10) for tree pi/im,
    from C shape chunks + nodup_piTree + cond2_t18_tree. -/
theorem shape_t18_enlarged_tree_rest :
    (∀ v ∈ pi2Gamma18EnlargedTree, v.length = 37) ∧
    pi2Gamma18EnlargedTree.length = 2048 ∧
    pi2Gamma18EnlargedTree.Nodup ∧
    (∀ v ∈ imSigma18Tree, v.length = 37) ∧
    imSigma18Tree.length = 2048 ∧
    imSigma18Tree.Nodup := by
  obtain ⟨hc0, hl0, hd0, hm0⟩ := shape_chunk0_lengths
  obtain ⟨hc1, hl1, hd1, hm1⟩ := shape_chunk1_lengths
  obtain ⟨hc2, hl2, hd2, hm2⟩ := shape_chunk2_lengths
  obtain ⟨hc3, hl3, hd3, hm3⟩ := shape_chunk3_lengths
  obtain ⟨hc4, hl4, hd4, hm4⟩ := shape_chunk4_lengths
  obtain ⟨hc5, hl5, hd5, hm5⟩ := shape_chunk5_lengths
  obtain ⟨hc6, hl6, hd6, hm6⟩ := shape_chunk6_lengths
  obtain ⟨hc7, hl7, hd7, hm7⟩ := shape_chunk7_lengths
  have hnodupIm : imSigma18Tree.Nodup := by
    rw [cond2_t18_tree]; exact nodup_piTree
  refine ⟨?_, ?_, nodup_piTree, ?_, ?_, hnodupIm⟩
  · exact forall_append (forall_append (forall_append hc0 hc1)
      (forall_append hc2 hc3))
      (forall_append (forall_append hc4 hc5) (forall_append hc6 hc7))
  · simp [pi2Gamma18EnlargedTree, List.length_append,
      hl0, hl1, hl2, hl3, hl4, hl5, hl6, hl7]
  · exact forall_append (forall_append (forall_append hd0 hd1)
      (forall_append hd2 hd3))
      (forall_append (forall_append hd4 hd5) (forall_append hd6 hd7))
  · simp [imSigma18Tree, List.length_append,
      hm0, hm1, hm2, hm3, hm4, hm5, hm6, hm7]

#print axioms cond2_t18_tree
#print axioms nodup_piTree
#print axioms shape_t18_enlarged_tree_rest

end Lane1256T18
""")

out = "\n".join(p.rstrip() for p in parts) + "\n"
code_only = re.sub(r"/-.*?-/", "", out, flags=re.S)
for bad in ["sorry", "native_decide", "admit"]:
    assert not re.search(rf"\b{bad}\b", code_only), bad
counts = {name: len(re.findall(rf"theorem {name}", out)) for name in
          ["eq_chunk", "shape_chunk", "nodup_pi_chunk", "codes_eq_chunk",
           "boundD_chunk", "codes_nodup_chunk"]}
assert counts == {"eq_chunk": 8, "shape_chunk": 8, "nodup_pi_chunk": 8,
                  "codes_eq_chunk": 8, "boundD_chunk": 24,
                  "codes_nodup_chunk": 72}, counts  # 8 chunk + 64 seg
decides = len(re.findall(r"decide \+kernel", out))
(D / "lane125_6_t18.lean").write_text(out)
print(f"RESULT lane125_6_t18_gen bytes={len(out)} "
      f"sha256={hashlib.sha256(out.encode()).hexdigest()} "
      f"decides={decides} counts={counts} pi_rows=2048_unique "
      f"literals_cross_verified=B_C_nodup_D EXIT:0")
