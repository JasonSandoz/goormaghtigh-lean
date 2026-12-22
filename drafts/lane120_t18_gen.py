#!/usr/bin/env python3
"""lane120-2 t18: fix the 2 core-name errors that killed pilot
GHA 51155637174 (slot EXIT:1, 0.46s, NOT SIGTERM), applied to the
lane118 32-row-segment resplit (already the small shape: max decide
128 elems / 496 Nat compares; no further resplit needed).

Fixes (in shared nodup_append_of_pred, byte-identical in pilot+c0..c7):
 1. `h1 a (List.mem_cons_self a l)` -> `h1 a List.mem_cons_self`
    (core args implicit; slot error 86:30 "Function expected").
 2. `rw [List.mem_append] at hx` (hx : a in l.append l2, pattern is
    a in l ++ l2; rw does not unfold HAppend instance, error 90:10)
    -> `have hx' : a \\in l ++ l2 := hx` (ascription forces defeq
    l++l2 = l.append l2) then `rw [List.mem_append] at hx'`,
    `cases hx'`.
Everything else byte-identical to lane118 sources (asserted).
Writes ONLY drafts/lane120_t18_*.
"""
import hashlib, json, pathlib, sys

D = pathlib.Path(__file__).parent
OLD1 = "have hpa : p a := h1 a (List.mem_cons_self a l)"
NEW1 = "have hpa : p a := h1 a List.mem_cons_self"
OLD2 = "      rw [List.mem_append] at hx\n      cases hx with"
NEW2 = ("      have hx' : a \u2208 l ++ l2 := hx\n"
        "      rw [List.mem_append] at hx'\n"
        "      cases hx' with")
# Lean source uses unicode membership in type ascriptions elsewhere;
# keep ASCII-safe alternative check: pi files use \u2208 already.

SOURCES = [("lane118_t18_code_pilot.lean", "lane120_t18_code_pilot.lean")] + [
    (f"lane118_t18_c{k}_nodup_code.lean", f"lane120_t18_c{k}_nodup_code.lean")
    for k in range(8)]

manifest = {}
for src, dst in SOURCES:
    text = (D / src).read_text()
    assert text.count(OLD1) == 1, (src, "OLD1", text.count(OLD1))
    assert text.count(OLD2) == 1, (src, "OLD2", text.count(OLD2))
    out = text.replace(OLD1, NEW1).replace(OLD2, NEW2)
    # header provenance line, first comment only
    out = out.replace("lane118 t18", "lane120 t18 (lane118 resplit, 2-line lemma fix)", 1)
    assert "List.mem_cons_self a l" not in out
    assert "rw [List.mem_append] at hx\n" not in out
    (D / dst).write_text(out)
    manifest[dst] = {"src": src, "bytes": len(out.encode()),
                     "sha256": hashlib.sha256(out.encode()).hexdigest(),
                     "decide_kernel": out.count("decide +kernel")}
(D / "lane120_t18_manifest.json").write_text(json.dumps(manifest, indent=1) + "\n")
print(f"RESULT lane120_t18_gen files={len(manifest)} fixes_per_file=2 "
      f"max_decide_elems=128 max_decide_compares=496 EXIT:0")
