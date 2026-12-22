#!/usr/bin/env python3
"""lane124_8 t18 D cross-chunk disjointness emitter/verifier.

D (crack104d resplit, lane_next_t18 bit-tree): pi18 chunks 0..7
(256 Bool rows each, lane122 code form) are pairwise disjoint.
Segment literals codes18_{k}_{s} are extracted VERBATIM from the
banked lane122_t18_c{k}_nodup_code.lean files (codes_eq_chunk{k} /
nodup_pi_chunk{k} EXIT:0 there), so binding to pi18_{k} is inherited,
not re-asserted. Separating bits are constant per chunk and encode k:
bit19 = k>=4, bit22 = k in {2,3,6,7}, bit23 = k odd. Hence 24 bound
decides (3 bits x 8 chunks, each over 256 codes) + predicate logic
give all 28 pairwise disjointness theorems and the pair/quad/half
union bounds AS needs for nodup_append_of_pred. No decide >256 codes,
no native_decide, core only.
"""
import hashlib, itertools, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "drafts/lane124_8_t18_d.lean"
BITS = [(19, 524288), (22, 4194304), (23, 8388608)]  # bit, 2^bit

def expected(k, bit):
    return {19: int(k >= 4), 22: int(k in (2, 3, 6, 7)), 23: k % 2}[bit]

# --- extract verbatim segment defs + values, verify exactly ---
seg_text, chunks = {}, []
for k in range(8):
    src = (ROOT / f"drafts/lane122_t18_c{k}_nodup_code.lean").read_text()
    assert f"theorem codes_eq_chunk{k}" in src and f"theorem nodup_pi_chunk{k}" in src
    vals = []
    for s in range(8):
        m = re.search(rf"(def codes18_{k}_{s} : List Nat :=\n(?:.*\n)*?   [^\n]*\]\n)", src)
        assert m, (k, s)
        seg_text[(k, s)] = m.group(1)
        v = [int(x) for x in re.findall(r"\d+", m.group(1).split(":=", 1)[1])]
        assert len(v) == 32, (k, s, len(v))
        vals += v
    assert len(vals) == 256 and len(set(vals)) == 256, k
    for bit, _ in BITS:
        assert {(x >> bit) & 1 for x in vals} == {expected(k, bit)}, (k, bit)
    chunks.append(vals)
assert len({x for c in chunks for x in c}) == 2048
assert all(not set(chunks[a]) & set(chunks[b])
           for a, b in itertools.combinations(range(8), 2))

def tree(k):
    s = [f"codes18_{k}_{i}" for i in range(8)]
    return f"((({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) ++ (({s[4]} ++ {s[5]}) ++ ({s[6]} ++ {s[7]})))"

def pred(bit_pow, val):
    core = f"(a / {bit_pow}) % 2 < 1"
    return core if val == 0 else f"¬ {core}"

L = []
L.append("""/- lane124_8 t18 D cross-chunk disjointness (crack104d D row,
   lane_next_t18 bit-tree). pi18 chunk code lists (256 Nat codes
   each; segment literals verbatim from banked lane122 files, where
   codes_eq_chunk{k} : pi18_{k}.map code18 = segment tree and
   nodup_pi_chunk{k} are EXIT:0) are pairwise disjoint: bits
   19/22/23 of every code in chunk k are constant and encode k
   (bit19 = k>=4, bit22 = k in {2,3,6,7}, bit23 = k odd).
   24 bound decides, each over <=256 codes; 28 disjointness
   theorems by predicate logic; pair/quad/half union bounds for
   AS nodup_append_of_pred assembly. Core only, no native_decide.
   This alone does not close t18/H2: AS assembly + S1c remain. -/
set_option maxRecDepth 10000
""")
for k in range(8):
    for s in range(8):
        L.append(seg_text[(k, s)])
    L.append(f"def codes18_chunk{k} : List Nat := {tree(k)}\n")

L.append("""/-- Disjointness (explicit form) of two code lists separated by a
    predicate: every left element satisfies p, no right element does. -/
theorem disjoint_of_pred {p : Nat → Prop} {l1 l2 : List Nat}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ b ∈ l2, ¬ p b) :
    ∀ a, a ∈ l1 → a ∈ l2 → False :=
  fun a ha hb => h2 a hb (h1 a ha)

theorem forall_mem_append {p : Nat → Prop} {l1 l2 : List Nat}
    (h1 : ∀ a ∈ l1, p a) (h2 : ∀ a ∈ l2, p a) :
    ∀ a ∈ l1 ++ l2, p a := by
  intro a ha
  rw [List.mem_append] at ha
  cases ha with
  | inl h => exact h1 a h
  | inr h => exact h2 a h
""")

for k in range(8):
    for bit, pw in BITS:
        L.append(f"theorem boundD_chunk{k}_bit{bit} :\n"
                 f"    ∀ a ∈ codes18_chunk{k}, {pred(pw, expected(k, bit))} := by decide +kernel\n")

# 28 pairwise disjointness theorems, first separating bit in 19,22,23
for a, b in itertools.combinations(range(8), 2):
    bit, _ = next((bit, pw) for bit, pw in BITS if expected(a, bit) != expected(b, bit))
    if expected(a, bit) == 0:
        proof = f"disjoint_of_pred boundD_chunk{a}_bit{bit} boundD_chunk{b}_bit{bit}"
    else:
        proof = (f"fun x hx hy => disjoint_of_pred boundD_chunk{b}_bit{bit} "
                 f"boundD_chunk{a}_bit{bit} x hy hx")
    L.append(f"theorem disjointD_chunk{a}_chunk{b} :\n"
             f"    ∀ x, x ∈ codes18_chunk{a} → x ∈ codes18_chunk{b} → False :=\n  {proof}\n")

# Union bounds for AS tree: pairs separated by bit23 (chunk bounds),
# quads by bit22, halves by bit19.
for i, (a, b) in enumerate([(0, 1), (2, 3), (4, 5), (6, 7)]):
    for bit, pw in [(22, 4194304), (19, 524288)]:
        v = expected(a, bit); assert v == expected(b, bit)
        L.append(f"theorem boundD_pair{a}{b}_bit{bit} :\n"
                 f"    ∀ a ∈ codes18_chunk{a} ++ codes18_chunk{b}, {pred(pw, v)} :=\n"
                 f"  forall_mem_append boundD_chunk{a}_bit{bit} boundD_chunk{b}_bit{bit}\n")
for (a, b, c, d) in [(0, 1, 2, 3), (4, 5, 6, 7)]:
    v = expected(a, 19); assert all(expected(x, 19) == v for x in (a, b, c, d))
    L.append(f"theorem boundD_half{a}{b}{c}{d}_bit19 :\n"
             f"    ∀ a ∈ (codes18_chunk{a} ++ codes18_chunk{b}) ++ "
             f"(codes18_chunk{c} ++ codes18_chunk{d}), {pred(524288, v)} :=\n"
             f"  forall_mem_append boundD_pair{a}{b}_bit19 boundD_pair{c}{d}_bit19\n")

L.append("#print axioms disjointD_chunk0_chunk7\n")
L.append("#print axioms boundD_half4567_bit19\n")
text = "\n".join(L)
assert "sorry" not in text and "native_decide" not in text.replace("no native_decide", "")
assert text.count("decide +kernel") == 24, text.count("decide +kernel")
assert text.count("theorem disjointD_") == 28
OUT.write_text(text)
print(f"RESULT lane124_8_t18_d_gen chunks=8 codes=2048 bits=19,22,23 "
      f"bound_decides=24 disjoint_thms=28 union_bounds=10 "
      f"bytes={len(text)} sha256={hashlib.sha256(text.encode()).hexdigest()} EXIT:0")
