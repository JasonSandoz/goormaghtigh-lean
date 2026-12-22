#!/usr/bin/env python3
"""lane122-2 t18 regen: fix unknown-identifier `x` that killed pilot
GHA 51161778531 (lane120_t18_code_pilot.lean:93:27 and :94:27, EXIT:1).

Root cause (shared nodup_append_of_pred, byte-identical pilot+c0..c7):
  intro x hx hax      -- hax : a = x  (goal a != x unfolded)
  subst hax           -- eliminates x, replacing it by a everywhere
  ...
  | inl hx => exact ha x hx rfl    -- x no longer in scope: unknown
  | inr hx => exact h2 x hx hpa    -- same
Fix: ha a / h2 a (after subst, hx : a in l resp. a in l2;
ha : forall a' in l, a != a', so ha a hx rfl : False;
h2 : forall b in l2, ~ p b, so h2 a hx hpa : False).

Second inherited bug, found only after pilot EXIT:0 (51166157456,
axioms propext / propext+Quot.sound) when c0..c7 all EXIT:1
(51166919168..51166975237, ~5s each): codes_eq_chunk{k} stated
  pi18_k.map code18 = ((s0 ++ s1) ++ (s2 ++ s3))
i.e. only the LEFT 128 of 256 codes; decide proved it false
(:442:2), assembly mismatches cascaded, sorryAx in axioms.
Python check: map code18 over the 256 pi rows equals all 8 segments
concatenated, nodup, every k. Fix (chunks only): RHS :=
  (((s0 ++ s1) ++ (s2 ++ s3)) ++ ((s4 ++ s5) ++ (s6 ++ s7)))
matching the nodup_append_of_pred assembly tree exactly.

Also appends `#print axioms <main theorem(s)>` so the lean slot log
carries axiom evidence (lean kind emits EXIT+axioms, no RESULT token).

Staging (lane122 brief): default generates PILOT ONLY. `--chunks`
generates c0..c7 and must only be run after pilot slot EXIT:0 with
clean axioms. Sources are the committed lane120 files; everything
else byte-identical apart from the 2 fixed lines, the header
provenance token, and the trailing #print axioms lines (asserted by
lane122_t18_verify.py). Writes ONLY drafts/lane122_t18_*.
"""
import hashlib, json, pathlib, sys

D = pathlib.Path(__file__).parent
OLD = ("      | inl hx => exact ha x hx rfl\n"
       "      | inr hx => exact h2 x hx hpa\n")
NEW = ("      | inl hx => exact ha a hx rfl\n"
       "      | inr hx => exact h2 a hx hpa\n")

PILOT = ("lane120_t18_code_pilot.lean", "lane122_t18_code_pilot.lean",
         ["nodup_append_of_pred", "pilot_assembly",
          "lane118_pilot_example"], None)
CHUNKS = [(f"lane120_t18_c{k}_nodup_code.lean",
           f"lane122_t18_c{k}_nodup_code.lean",
           [f"nodup_pi_chunk{k}"], k) for k in range(8)]


def codes_eq_fix(k):
    s = [f"codes18_{k}_{i}" for i in range(8)]
    old = (f"pi18_{k}.map code18 = "
           f"(({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]}))")
    new = (f"pi18_{k}.map code18 = "
           f"((({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) ++ "
           f"(({s[4]} ++ {s[5]}) ++ ({s[6]} ++ {s[7]})))")
    return old, new

mode = sys.argv[1] if len(sys.argv) > 1 else "--pilot"
assert mode in ("--pilot", "--chunks"), mode
sources = [PILOT] if mode == "--pilot" else CHUNKS

manifest_path = D / "lane122_t18_manifest.json"
manifest = (json.loads(manifest_path.read_text())
            if manifest_path.exists() else {})
for src, dst, thms, k in sources:
    text = (D / src).read_text()
    assert text.count(OLD) == 1, (src, text.count(OLD))
    out = text.replace(OLD, NEW)
    if k is not None:
        old_eq, new_eq = codes_eq_fix(k)
        assert out.count(old_eq) == 1, (src, "codes_eq", out.count(old_eq))
        out = out.replace(old_eq, new_eq)
    # header provenance token only (first occurrence)
    if "lane120 t18" in out:
        out = out.replace("lane120 t18",
                          "lane122 t18 (lane120, ha a/h2 a subst fix)", 1)
    elif "lane118 Lane3 t18" in out:
        out = out.replace("lane118 Lane3 t18",
                          "lane122 t18 (lane120/lane118 resplit, "
                          "ha a/h2 a subst fix) Lane3 t18", 1)
    else:
        raise AssertionError((src, "no header token"))
    assert "exact ha x hx" not in out and "exact h2 x hx" not in out
    assert out.count("exact ha a hx rfl") == 1
    assert out.count("exact h2 a hx hpa") == 1
    if not out.endswith("\n"):
        out += "\n"
    out += "".join(f"#print axioms {t}\n" for t in thms)
    (D / dst).write_text(out)
    manifest[dst] = {"src": src, "bytes": len(out.encode()),
                     "sha256": hashlib.sha256(out.encode()).hexdigest(),
                     "decide_kernel": out.count("decide +kernel"),
                     "print_axioms": thms}
manifest_path.write_text(json.dumps(manifest, indent=1, sort_keys=True) + "\n")
print(f"RESULT lane122_t18_gen mode={mode} files={len(sources)} "
      f"fix=ha_a_h2_a manifest_entries={len(manifest)} EXIT:0")
