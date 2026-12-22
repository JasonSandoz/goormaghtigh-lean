#!/usr/bin/env python3
"""lane122-2 t18 verifier (Python only, no Lean): each generated
lane122 file must equal its lane120 source modulo exactly
 (1) ha x -> ha a and h2 x -> h2 a in nodup_append_of_pred,
 (2) chunks: codes_eq_chunk{k} RHS extended from left 4 segments
     (128 codes, false) to all 8 segments (256 codes),
 (3) first header provenance token,
 (4) trailing #print axioms lines.
Chunk data rechecked in Python: 256 pi rows, map code18 equals the
8 code segments concatenated, all codes distinct.
Also: theorem/def name sets identical, decide+kernel count identical,
no sorry/native_decide code (comment mentions excluded), no import,
manifest sha256/bytes match. Usage: [--pilot|--chunks|--all]
(default: whichever lane122 files exist)."""
import hashlib, json, pathlib, re, sys

D = pathlib.Path(__file__).parent
OLD = ("      | inl hx => exact ha x hx rfl\n"
       "      | inr hx => exact h2 x hx hpa\n")
NEW = ("      | inl hx => exact ha a hx rfl\n"
       "      | inr hx => exact h2 a hx hpa\n")
PAIRS = [("lane120_t18_code_pilot.lean", "lane122_t18_code_pilot.lean")] + [
    (f"lane120_t18_c{k}_nodup_code.lean",
     f"lane122_t18_c{k}_nodup_code.lean") for k in range(8)]

mode = sys.argv[1] if len(sys.argv) > 1 else "--all"
if mode == "--pilot":
    PAIRS = PAIRS[:1]
elif mode == "--chunks":
    PAIRS = PAIRS[1:]
else:
    PAIRS = [(s, d) for s, d in PAIRS if (D / d).exists()]
assert PAIRS, "no lane122 files to verify"

manifest = json.loads((D / "lane122_t18_manifest.json").read_text())
names = lambda t: re.findall(r"^(?:theorem|def) (\S+)", t, re.M)
for src, dst in PAIRS:
    s, d = (D / src).read_text(), (D / dst).read_text()
    # strip trailing #print axioms lines from generated file
    lines = d.splitlines(keepends=True)
    axioms = []
    while lines and lines[-1].startswith("#print axioms "):
        axioms.append(lines.pop().strip())
    assert axioms, (dst, "no #print axioms")
    core = "".join(lines)
    # undo the two sanctioned edits, then require byte equality
    assert core.count(NEW) == 1, dst
    core = core.replace(NEW, OLD)
    km = re.fullmatch(r"lane122_t18_c(\d)_nodup_code\.lean", dst)
    if km:
        k = int(km.group(1))
        sg = [f"codes18_{k}_{i}" for i in range(8)]
        new_eq = (f"pi18_{k}.map code18 = "
                  f"((({sg[0]} ++ {sg[1]}) ++ ({sg[2]} ++ {sg[3]})) ++ "
                  f"(({sg[4]} ++ {sg[5]}) ++ ({sg[6]} ++ {sg[7]})))")
        old_eq = (f"pi18_{k}.map code18 = "
                  f"(({sg[0]} ++ {sg[1]}) ++ ({sg[2]} ++ {sg[3]}))")
        assert core.count(new_eq) == 1, (dst, "codes_eq full RHS")
        core = core.replace(new_eq, old_eq)
        # data check: map code18 pi rows == 8 segments, nodup
        pi = re.search(rf"def pi18_{k} : List \(List Bool\) :=\n"
                       rf"  \[(.*?)\n  \]", d, re.S)
        rows = [[x == "true" for x in row.split(", ")]
                for row in re.findall(
                    r"\[((?:true|false)(?:, (?:true|false))*)\]",
                    pi.group(1))]
        def code18(r):
            c = 1
            for b in reversed(r):
                c = (1 if b else 0) + 2 * c
            return c
        flat = []
        for i in range(8):
            seg = re.search(rf"def codes18_{k}_{i} : List Nat :=\n"
                            rf"  \[(.*?)\]", d, re.S)
            flat += [int(x) for x in re.findall(r"\d+", seg.group(1))]
        mapped = [code18(r) for r in rows]
        assert len(rows) == 256 and mapped == flat, (dst, "map!=segs")
        assert len(set(mapped)) == 256, (dst, "codes not nodup")
    core = core.replace("lane122 t18 (lane120, ha a/h2 a subst fix)",
                        "lane120 t18", 1)
    core = core.replace("lane122 t18 (lane120/lane118 resplit, "
                        "ha a/h2 a subst fix) Lane3 t18",
                        "lane118 Lane3 t18", 1)
    if not s.endswith("\n"):
        s += "\n"
    assert core == s, (dst, "diff beyond sanctioned edits")
    assert names(d) == names(s), (dst, "theorem/def names differ")
    assert d.count("decide +kernel") == s.count("decide +kernel"), dst
    code = re.sub(r"/-.*?-/", "", d, flags=re.S)
    code = re.sub(r"--[^\n]*", "", code)
    assert "sorry" not in code and "native_decide" not in code, dst
    assert not re.search(r"^import ", d, re.M), dst
    m = manifest[dst]
    assert m["sha256"] == hashlib.sha256(d.encode()).hexdigest(), dst
    assert m["bytes"] == len(d.encode()), dst
    print(f"OK {dst} bytes={m['bytes']} decide={m['decide_kernel']} "
          f"axioms={len(axioms)} sha256={m['sha256'][:12]}")
print(f"RESULT lane122_t18_verify mode={mode} files={len(PAIRS)} "
      f"diff=sanctioned_only EXIT:0")
