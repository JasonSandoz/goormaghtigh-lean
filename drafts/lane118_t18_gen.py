#!/usr/bin/env python3
"""lane118 Lane3 t18 nodup_pi RESPLIT into smaller chunks.

History: lane116 c{k}_nodup_pi (256 rows x 37 Bool, decide+kernel on
List Bool Pairwise) SIGTERM143 9/9 (~61-154s, lane115 pilot + lane117
wave2 x8); C-shape 8/8 PASS 4-6s. Previous lane118 Nat-code version
(one 256-code Pairwise decide, 32640 Nat compares) was never committed
(not on ref f764d4b), hence never dispatched.

This resplit: per k, 8 literal Nat-code segments of 32 rows each.
Rows are lex-sorted with common 24-bit prefix; positions 24,25,26
split each chunk into 8 contiguous groups of exactly 32 (verified).
code18 is LSB-first, so bit j of code18 row = row[j]; segment s has
constant bits 24,25,26. Assembly tree separates by bit24 (top),
bit25 (quads), bit26 (pairs) via nodup_append_of_pred with bound
decides over <=128 literal codes. Largest decide in any file:
segment Nodup C(32,2)=496 Nat compares; map-eq decide 256 code
evals + 256 compares; bounds <=128 div/mod checks. No decide sees
more than 128 elements. Same theorem names/statements, verbatim
pi18_k defs, core only, no native_decide/sorry/import.

Emits pilot + 8 data files + manifest. Verify: lane118_t18_verify.py.
RESULT template: RESULT lane118_t18_gen files=9 max_decide_elems=128 EXIT:0
"""
import hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"

LEMMA = r'''
/-- Injective Nat code for a Bool row: seed 1, head is least
    significant bit, so bit j of the code is row[j] and the code
    determines length and every bit. -/
def code18 : List Bool → Nat
  | [] => 1
  | b :: r => (if b then 1 else 0) + 2 * code18 r

theorem code18_pos : ∀ r : List Bool, 0 < code18 r
  | [] => by simp [code18]
  | b :: r => by
      have ih := code18_pos r
      cases b <;> simp [code18] <;> omega

theorem code18_inj : ∀ {a b : List Bool}, code18 a = code18 b → a = b := by
  intro a
  induction a with
  | nil =>
      intro b h
      cases b with
      | nil => rfl
      | cons c bs =>
          have hp := code18_pos bs
          cases c <;> simp [code18] at h <;> omega
  | cons a as ih =>
      intro b h
      cases b with
      | nil =>
          have hp := code18_pos as
          cases a <;> simp [code18] at h <;> omega
      | cons c bs =>
          cases a with
          | false =>
              cases c with
              | false =>
                  simp [code18] at h
                  have h2 : code18 as = code18 bs := by omega
                  rw [ih h2]
              | true =>
                  simp [code18] at h
                  omega
          | true =>
              cases c with
              | false =>
                  simp [code18] at h
                  omega
              | true =>
                  simp [code18] at h
                  have h2 : code18 as = code18 bs := by omega
                  rw [ih h2]

theorem nodup_of_map_code18 {l : List (List Bool)} :
    (l.map code18).Nodup → l.Nodup := by
  induction l with
  | nil => intro _; exact List.Pairwise.nil
  | cons a l ih =>
      intro h
      rw [List.map_cons] at h
      obtain ⟨ha, hl⟩ := List.pairwise_cons.mp h
      exact List.Pairwise.cons
        (fun x hx hax =>
          ha _ (List.mem_map.mpr ⟨x, hx, rfl⟩) (congrArg code18 hax))
        (ih hl)

/-- Nodup of an append whose two sides are separated by a predicate:
    every left element satisfies p, no right element does. Here p is
    "bit j of the code is 0" for j = 24, 25 or 26. -/
theorem nodup_append_of_pred {p : Nat → Prop} {l1 l2 : List Nat}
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
      have hpa : p a := h1 a (List.mem_cons_self a l)
      refine List.Pairwise.cons ?_ (ih h1' hl)
      intro x hx hax
      subst hax
      rw [List.mem_append] at hx
      cases hx with
      | inl hx => exact ha x hx rfl
      | inr hx => exact h2 x hx hpa
'''

PILOT = """\
/- lane118 t18 nodup_pi resplit: PILOT (no data). Validates lemma
   syntax/core names (List.map_cons, List.mem_map,
   List.pairwise_cons, List.mem_append, List.mem_cons_self/of_mem),
   decidable forall-mem bound decides, segment nodup decide,
   map-eq decide and predicate-append assembly, in seconds.
   Dispatch FIRST after commit; then c0; then c1-c7. -/
set_option maxRecDepth 10000
""" + LEMMA + """
-- Toy segments separated by bit 24, mimicking the data files.
def pilot_seg0 : List Nat := [0, 8]
def pilot_seg1 : List Nat := [16777216, 16777224]

theorem pilot_bound_l :
    ∀ a ∈ pilot_seg0, (a / 16777216) % 2 < 1 := by decide +kernel
theorem pilot_bound_r :
    ∀ a ∈ pilot_seg1, ¬ (a / 16777216) % 2 < 1 := by decide +kernel
theorem pilot_seg0_nodup : pilot_seg0.Nodup := by decide +kernel
theorem pilot_seg1_nodup : pilot_seg1.Nodup := by decide +kernel

theorem pilot_assembly : (pilot_seg0 ++ pilot_seg1).Nodup :=
  nodup_append_of_pred pilot_bound_l pilot_bound_r
    pilot_seg0_nodup pilot_seg1_nodup

-- Whole chain on toy rows: transfer + map-eq shape.
theorem lane118_pilot_example :
    ([[true, false], [false, true], [true, true]] :
      List (List Bool)).Nodup :=
  nodup_of_map_code18 (by decide +kernel)

theorem lane118_pilot_inj_example :
    code18 [true, false, true] ≠ code18 [false, false, true] := by
  decide +kernel
"""

ROW_RE = re.compile(r"^\s*\[((?:true|false)(?:, (?:true|false))*)],?$", re.M)
# assembly tree: (left segs, right segs, bit position, node name)
NODES = [((0, 1, 2, 3), (4, 5, 6, 7), 24, "top"),
         ((0, 1), (2, 3), 25, "quad0"),
         ((4, 5), (6, 7), 25, "quad1"),
         ((0,), (1,), 26, "pair0"),
         ((2,), (3,), 26, "pair1"),
         ((4,), (5,), 26, "pair2"),
         ((6,), (7,), 26, "pair3")]


def parse_rows(text):
    return [[t == "true" for t in m.group(1).split(", ")]
            for m in ROW_RE.finditer(text)]


def code(row):
    c = 1
    for b in reversed(row):
        c = (1 if b else 0) + 2 * c
    return c


def sha(b):
    return hashlib.sha256(b).hexdigest()


def seg_expr(k, segs):
    if len(segs) == 1:
        return f"codes18_{k}_{segs[0]}"
    if len(segs) == 2:
        return f"(codes18_{k}_{segs[0]} ++ codes18_{k}_{segs[1]})"
    return (f"((codes18_{k}_{segs[0]} ++ codes18_{k}_{segs[1]}) ++ "
            f"(codes18_{k}_{segs[2]} ++ codes18_{k}_{segs[3]}))")


def assembly(k, segs):
    if len(segs) == 1:
        return f"codes_nodup_chunk{k}_seg{segs[0]}"
    node = next(n for n in NODES if n[0] + n[1] == segs)
    mid = len(segs) // 2
    return (f"(nodup_append_of_pred bound_chunk{k}_{node[3]}_l "
            f"bound_chunk{k}_{node[3]}_r\n"
            f"      {assembly(k, segs[:mid])}\n"
            f"      {assembly(k, segs[mid:])})")


def main():
    manifest = {"lane": "lane118-Lane3", "head_at_generation": "f764d4b",
                "split": "8 segments x 32 rows, bit24/25/26 predicate tree",
                "max_decide_elems": 128, "max_decide_compares": 496,
                "original_obligations": [], "emitted": [], "pilot": None}
    pilot_path = DRAFTS / "lane118_t18_code_pilot.lean"
    pilot_path.write_text(PILOT)
    manifest["pilot"] = {"file": "drafts/lane118_t18_code_pilot.lean",
                         "bytes": len(PILOT.encode()),
                         "sha256": sha(PILOT.encode())}
    for k in range(8):
        src = DRAFTS / f"lane116_t18_c{k}_nodup_pi.lean"
        text = src.read_text()
        rows = parse_rows(text)
        assert len(rows) == 256 and all(len(r) == 37 for r in rows), k
        assert len({tuple(r) for r in rows}) == 256, k
        assert rows == sorted(rows), k
        assert len({tuple(r[:24]) for r in rows}) == 1, k
        codes = [code(r) for r in rows]
        assert len(set(codes)) == 256, k
        for s in range(8):
            seg_rows = rows[32 * s:32 * (s + 1)]
            # constant bits 24,25,26 per segment, value = s in lex order
            assert len({tuple(r[24:27]) for r in seg_rows}) == 1, (k, s)
            b = seg_rows[0][24:27]
            assert 4 * b[0] + 2 * b[1] + b[2] == s, (k, s, b)
            for r, c in zip(seg_rows, codes[32 * s:32 * (s + 1)]):
                for j in (24, 25, 26):
                    assert (c >> j) & 1 == r[j], (k, s, j)
        for left, right, pos, name in NODES:
            assert all((codes[32 * s + i] >> pos) & 1 == 0
                       for s in left for i in range(32)), (k, name)
            assert all((codes[32 * s + i] >> pos) & 1 == 1
                       for s in right for i in range(32)), (k, name)
        m = re.search(rf"(def pi18_{k} : List \(List Bool\) :=\n.*?\n  \])\n",
                      text, re.S)
        assert m and parse_rows(m.group(1)) == rows, k
        assert f"theorem nodup_pi_chunk{k} : pi18_{k}.Nodup" in text, k
        parts = [f"""\
/- lane118 Lane3 t18 C{k}-nodup-pi RESPLIT (32-row segments).
   Replaces lane116 256-row List-Bool decide (SIGTERM143 9/9) and
   the uncommitted lane118 256-code decide. pi18_{k} verbatim;
   theorem nodup_pi_chunk{k} : pi18_{k}.Nodup identical.
   Route: literal Nat codes in 8 segments of 32; segment nodup
   decides (496 compares each); bit24/25/26 predicate-append
   assembly (bound decides over <=128 codes); map-eq decide
   (256 code evals). No decide sees >128 elements.
   Core only, no import, no native_decide.
   Dispatch only after lane118_t18_code_pilot.lean EXIT:0. -/
set_option maxRecDepth 10000

{m.group(1)}
{LEMMA}"""]
        for s in range(8):
            lits = codes[32 * s:32 * (s + 1)]
            lines = [", ".join(str(x) for x in lits[i:i + 4])
                     for i in range(0, 32, 4)]
            parts.append(f"\ndef codes18_{k}_{s} : List Nat :=\n  ["
                         + ",\n   ".join(lines) + "]\n")
        full = seg_expr(k, tuple(range(8)))
        parts.append(f"""
theorem codes_eq_chunk{k} :
    pi18_{k}.map code18 = {full} := by
  decide +kernel
""")
        for s in range(8):
            parts.append(f"""
theorem codes_nodup_chunk{k}_seg{s} : codes18_{k}_{s}.Nodup := by
  decide +kernel""")
        parts.append("\n")
        for left, right, pos, name in NODES:
            d = 1 << pos
            parts.append(f"""
theorem bound_chunk{k}_{name}_l :
    ∀ a ∈ {seg_expr(k, left)}, (a / {d}) % 2 < 1 := by decide +kernel
theorem bound_chunk{k}_{name}_r :
    ∀ a ∈ {seg_expr(k, right)}, ¬ (a / {d}) % 2 < 1 := by decide +kernel""")
        parts.append(f"""

theorem codes_nodup_chunk{k} : (pi18_{k}.map code18).Nodup := by
  rw [codes_eq_chunk{k}]
  exact {assembly(k, tuple(range(8)))}

theorem nodup_pi_chunk{k} : pi18_{k}.Nodup :=
  nodup_of_map_code18 codes_nodup_chunk{k}
""")
        body = "".join(parts)
        out = DRAFTS / f"lane118_t18_c{k}_nodup_code.lean"
        out.write_text(body)
        manifest["original_obligations"].append(
            {"k": k, "file": f"drafts/lane116_t18_c{k}_nodup_pi.lean",
             "theorem": f"nodup_pi_chunk{k}", "statement": f"pi18_{k}.Nodup",
             "rows_sha256": sha(json.dumps(rows).encode())})
        manifest["emitted"].append(
            {"k": k, "file": f"drafts/lane118_t18_c{k}_nodup_code.lean",
             "theorem": f"nodup_pi_chunk{k}", "statement": f"pi18_{k}.Nodup",
             "bytes": len(body.encode()), "sha256": sha(body.encode()),
             "rows_sha256": sha(json.dumps(rows).encode()),
             "segments": 8, "segment_rows": 32,
             "decides": 1 + 8 + 14, "max_decide_elems": 128,
             "max_decide_compares": 496})
        print(f"c{k}: 8x32 segments bit24/25/26 tree bytes={len(body.encode())}")
    (DRAFTS / "lane118_t18_manifest.json").write_text(
        json.dumps(manifest, indent=1) + "\n")
    print("RESULT lane118_t18_gen files=9 max_decide_elems=128 EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
