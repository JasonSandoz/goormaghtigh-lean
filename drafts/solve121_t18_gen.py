#!/usr/bin/env python3
"""solve121 t18 bridge fix: chunk slots 51166919168.. (c0..c7, head
52d8f7a) all EXIT:1, 3 errors each, assembly lines 490-500:
application-type-mismatch on bound_chunk{k}_quad0_l / pair0_r /
quad1_l + unsolved goal, sorryAx in nodup_pi_chunk{k}.

Root cause (not SIGTERM/maxRecDepth/unknown-x; those were lane116
256-row decide / lane118 core names / lane120 subst-x, all fixed
and pilot 51166157456 EXIT:0): generator bug in codes_eq_chunk{k}.
RHS was only ((s0++s1)++(s2++s3)) = 128 codes, but pi18_{k} has
256 rows and segments s0..s7 hold 256 codes (Python-recomputed:
code18(pi rows) == s0++..++s7 exactly, all k, nodup 256).
After `rw [codes_eq]`, goal was the left half only, so elaborating
the full-tree nodup_append_of_pred assembly against that goal
mis-assigned implicit l1/l2 (l2:=[] etc.) -> bound mismatches.
Fix: codes_eq RHS = full tree
  (((s0++s1)++(s2++s3)) ++ ((s4++s5)++(s6++s7)))
matching bound_top_l/r shapes, and assembly given an explicit
typed `have h : (FULL).Nodup := ...; exact h` so implicit
l1/l2/p inference is guided by the ascription at every level.
Everything else byte-identical to lane122 sources (asserted by
solve121_t18_verify.py). Pilot gains a 4-segment nested toy
(bit25 quad / bit26 pair, same ascription shape) so the pilot
slot actually tests the chunk assembly shape -- the old pilot
only tested 1-level assembly, which is how this slipped through.

Staging: default --pilot only; --chunks only after pilot EXIT:0
clean axioms. Writes ONLY drafts/solve121_t18_*.
"""
import hashlib, json, pathlib, re, sys

D = pathlib.Path(__file__).parent

PILOT_TOY = '''
-- solve121: nested 2-level assembly toy (chunk shape): bit25
-- separates quads, bit26 separates pairs; typed have ascription.
def pilot_nseg0 : List Nat := [0]
def pilot_nseg1 : List Nat := [67108864]
def pilot_nseg2 : List Nat := [33554432]
def pilot_nseg3 : List Nat := [100663296]
theorem pilot_nbound_quad_l :
    ∀ a ∈ (pilot_nseg0 ++ pilot_nseg1), (a / 33554432) % 2 < 1 := by
  decide +kernel
theorem pilot_nbound_quad_r :
    ∀ a ∈ (pilot_nseg2 ++ pilot_nseg3), ¬ (a / 33554432) % 2 < 1 := by
  decide +kernel
theorem pilot_nbound_pair0_l :
    ∀ a ∈ pilot_nseg0, (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair0_r :
    ∀ a ∈ pilot_nseg1, ¬ (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair1_l :
    ∀ a ∈ pilot_nseg2, (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nbound_pair1_r :
    ∀ a ∈ pilot_nseg3, ¬ (a / 67108864) % 2 < 1 := by decide +kernel
theorem pilot_nseg0_nodup : pilot_nseg0.Nodup := by decide +kernel
theorem pilot_nseg1_nodup : pilot_nseg1.Nodup := by decide +kernel
theorem pilot_nseg2_nodup : pilot_nseg2.Nodup := by decide +kernel
theorem pilot_nseg3_nodup : pilot_nseg3.Nodup := by decide +kernel
theorem pilot_nested_assembly :
    ((pilot_nseg0 ++ pilot_nseg1) ++
      (pilot_nseg2 ++ pilot_nseg3)).Nodup := by
  have h : ((pilot_nseg0 ++ pilot_nseg1) ++
      (pilot_nseg2 ++ pilot_nseg3)).Nodup :=
    nodup_append_of_pred pilot_nbound_quad_l pilot_nbound_quad_r
      (nodup_append_of_pred pilot_nbound_pair0_l pilot_nbound_pair0_r
        pilot_nseg0_nodup pilot_nseg1_nodup)
      (nodup_append_of_pred pilot_nbound_pair1_l pilot_nbound_pair1_r
        pilot_nseg2_nodup pilot_nseg3_nodup)
  exact h
#print axioms pilot_nested_assembly
'''

def full_tree(k):
    s = [f"codes18_{k}_{i}" for i in range(8)]
    return (f"((({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) ++ "
            f"(({s[4]} ++ {s[5]}) ++ ({s[6]} ++ {s[7]})))")

def gen_pilot():
    src, dst = "lane122_t18_code_pilot.lean", "solve121_t18_pilot.lean"
    text = (D / src).read_text()
    assert "pilot_nested_assembly" not in text
    out = text.replace("lane122 t18 (lane120, ha a/h2 a subst fix)",
                       "solve121 t18 (lane122 + nested-assembly toy)", 1)
    assert out != text
    if not out.endswith("\n"):
        out += "\n"
    out += PILOT_TOY.lstrip("\n")
    return src, dst, out, ["nodup_append_of_pred", "pilot_assembly",
                            "lane118_pilot_example",
                            "pilot_nested_assembly"]

def gen_chunk(k):
    src = f"lane122_t18_c{k}_nodup_code.lean"
    dst = f"solve121_t18_c{k}_nodup_code.lean"
    text = (D / src).read_text()
    s = [f"codes18_{k}_{i}" for i in range(8)]
    old_eq = (f"    pi18_{k}.map code18 = "
              f"(({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) := by\n")
    new_eq = f"    pi18_{k}.map code18 = {full_tree(k)} := by\n"
    assert text.count(old_eq) == 1, (k, "codes_eq", text.count(old_eq))
    out = text.replace(old_eq, new_eq)
    # assembly: `exact (nodup_append_of_pred bound_chunk{k}_top_l ...`
    # -> typed have + exact h; closing paren count unchanged because
    # `exact (` -> `have h : T := (` and trailing `exact h` added
    # after the assembly term's final line.
    old_open = (f"  exact (nodup_append_of_pred bound_chunk{k}_top_l "
                f"bound_chunk{k}_top_r\n")
    new_open = (f"  have h : {full_tree(k)}.Nodup :=\n"
                f"    (nodup_append_of_pred bound_chunk{k}_top_l "
                f"bound_chunk{k}_top_r\n")
    assert out.count(old_open) == 1, (k, "assembly open")
    out = out.replace(old_open, new_open)
    tail = f"      codes_nodup_chunk{k}_seg7)))\n"
    assert out.count(tail) == 1, (k, "assembly tail")
    out = out.replace(tail, tail + "  exact h\n")
    out = out.replace(
        "lane122 t18 (lane120/lane118 resplit, ha a/h2 a subst fix)",
        "solve121 t18 (lane122, codes_eq full-256 RHS + typed "
        "assembly have)", 1)
    assert "solve121 t18" in out
    return src, dst, out, [f"nodup_pi_chunk{k}"]

mode = sys.argv[1] if len(sys.argv) > 1 else "--pilot"
assert mode in ("--pilot", "--chunks"), mode
jobs = [gen_pilot()] if mode == "--pilot" else [gen_chunk(k)
                                                 for k in range(8)]
mpath = D / "solve121_t18_manifest.json"
manifest = json.loads(mpath.read_text()) if mpath.exists() else {}
for src, dst, out, thms in jobs:
    (D / dst).write_text(out)
    manifest[dst] = {"src": src, "bytes": len(out.encode()),
                     "sha256": hashlib.sha256(out.encode()).hexdigest(),
                     "decide_kernel": out.count("decide +kernel"),
                     "print_axioms": thms}
mpath.write_text(json.dumps(manifest, indent=1, sort_keys=True) + "\n")
print(f"RESULT solve121_t18_gen mode={mode} files={len(jobs)} "
      f"fix=codes_eq_full256+typed_have manifest={len(manifest)} EXIT:0")
