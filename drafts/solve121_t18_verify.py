#!/usr/bin/env python3
"""solve121 t18 verifier (Python only, no Lean).
Chunks: recompute code18(pi18_k rows) from the literal Bool rows;
require 256 rows width37, codes == s0++..++s7 in order, nodup,
bit24/25/26 bound predicates true as stated, codes_eq RHS is the
full 8-segment tree, typed-have assembly present, diff vs lane122
source only sanctioned edits (header, codes_eq line, assembly
open/tail), theorem names preserved + no sorry/native_decide/import
in code, manifest sha/bytes match.
Pilot: lane122 pilot + nested toy appended; toy bound arithmetic
recomputed; diff sanctioned only.
Usage: [--pilot|--chunks|--all] (default existing files)."""
import hashlib, json, pathlib, re, sys

D = pathlib.Path(__file__).parent

def code18(row):
    v = 1
    for b in reversed(row):
        v = (1 if b else 0) + 2 * v
    return v

def full_tree(k):
    s = [f"codes18_{k}_{i}" for i in range(8)]
    return (f"((({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) ++ "
            f"(({s[4]} ++ {s[5]}) ++ ({s[6]} ++ {s[7]})))")

manifest = json.loads((D / "solve121_t18_manifest.json").read_text())
names = lambda t: re.findall(r"^(?:theorem|def) (\S+)", t, re.M)

def common(dst, out):
    code = re.sub(r"/-.*?-/", "", out, flags=re.S)
    code = re.sub(r"--[^\n]*", "", code)
    assert "sorry" not in code and "native_decide" not in code, dst
    assert not re.search(r"^import ", out, re.M), dst
    m = manifest[dst]
    assert m["sha256"] == hashlib.sha256(out.encode()).hexdigest(), dst
    assert m["bytes"] == len(out.encode()), dst
    assert m["decide_kernel"] == out.count("decide +kernel"), dst

def check_pilot():
    dst = "solve121_t18_pilot.lean"
    out = (D / dst).read_text()
    src = (D / "lane122_t18_code_pilot.lean").read_text()
    core = out.split("-- solve121: nested")[0]
    core = core.replace("solve121 t18 (lane122 + nested-assembly toy)",
                        "lane122 t18 (lane120, ha a/h2 a subst fix)", 1)
    assert core == src, "pilot diff beyond sanctioned"
    assert set(names(src)) <= set(names(out))
    assert "pilot_nested_assembly" in names(out)
    segs = [[0], [67108864], [33554432], [100663296]]
    assert all((a // 33554432) % 2 < 1 for s in segs[:2] for a in s)
    assert all(not (a // 33554432) % 2 < 1 for s in segs[2:] for a in s)
    for i in (0, 2):
        assert all((a // 67108864) % 2 < 1 for a in segs[i])
        assert all(not (a // 67108864) % 2 < 1 for a in segs[i + 1])
    common(dst, out)
    print(f"OK {dst} bytes={manifest[dst]['bytes']} "
          f"decide={manifest[dst]['decide_kernel']} nested_toy=1")

def check_chunk(k):
    dst = f"solve121_t18_c{k}_nodup_code.lean"
    out = (D / dst).read_text()
    src = (D / f"lane122_t18_c{k}_nodup_code.lean").read_text()
    pi = out.split("def code18")[0]
    rows = [[x.strip() == "true" for x in r.split(",")]
            for r in re.findall(
                r"\[((?:true|false)(?:, (?:true|false))*)\]", pi)]
    assert len(rows) == 256 and all(len(r) == 37 for r in rows), k
    codes = [code18(r) for r in rows]
    segs = []
    for i in range(8):
        m = re.search(rf"def codes18_{k}_{i} : List Nat :=\s*\[(.*?)\]",
                      out, re.S)
        segs.append([int(x) for x in
                     m.group(1).replace("\n", " ").split(",")])
    assert all(len(s) == 32 for s in segs), k
    flat = [a for s in segs for a in s]
    assert codes == flat, (k, "code18(pi) != s0++..++s7")
    assert len(set(codes)) == 256, (k, "codes not nodup")
    bit = lambda a, j: (a // (1 << j)) % 2 < 1
    assert all(bit(a, 24) for s in segs[:4] for a in s)
    assert all(not bit(a, 24) for s in segs[4:] for a in s)
    for lo, hi in ((0, 2), (4, 6)):
        assert all(bit(a, 25) for s in segs[lo:lo + 2] for a in s)
        assert all(not bit(a, 25) for s in segs[hi:hi + 2] for a in s)
    for i in (0, 2, 4, 6):
        assert all(bit(a, 26) for a in segs[i])
        assert all(not bit(a, 26) for a in segs[i + 1])
    assert f"pi18_{k}.map code18 = {full_tree(k)}" in out, k
    assert f"have h : {full_tree(k)}.Nodup :=" in out, k
    assert names(out) == names(src), (k, "names differ")
    # undo sanctioned edits -> byte equality with lane122 source
    s = [f"codes18_{k}_{i}" for i in range(8)]
    core = out.replace(
        f"    pi18_{k}.map code18 = {full_tree(k)} := by\n",
        f"    pi18_{k}.map code18 = "
        f"(({s[0]} ++ {s[1]}) ++ ({s[2]} ++ {s[3]})) := by\n")
    core = core.replace(
        f"  have h : {full_tree(k)}.Nodup :=\n"
        f"    (nodup_append_of_pred bound_chunk{k}_top_l "
        f"bound_chunk{k}_top_r\n",
        f"  exact (nodup_append_of_pred bound_chunk{k}_top_l "
        f"bound_chunk{k}_top_r\n")
    core = core.replace(f"      codes_nodup_chunk{k}_seg7)))\n"
                        f"  exact h\n",
                        f"      codes_nodup_chunk{k}_seg7)))\n")
    core = core.replace(
        "solve121 t18 (lane122, codes_eq full-256 RHS + typed "
        "assembly have)",
        "lane122 t18 (lane120/lane118 resplit, ha a/h2 a subst fix)", 1)
    assert core == src, (k, "diff beyond sanctioned edits")
    common(dst, out)
    print(f"OK {dst} pi=256 codes_eq_full256=1 nodup=256 "
          f"bounds24/25/26=1 decide={manifest[dst]['decide_kernel']}")

mode = sys.argv[1] if len(sys.argv) > 1 else "--all"
n = 0
if mode in ("--pilot", "--all") and (D / "solve121_t18_pilot.lean").exists():
    check_pilot(); n += 1
if mode in ("--chunks", "--all"):
    for k in range(8):
        if (D / f"solve121_t18_c{k}_nodup_code.lean").exists():
            check_chunk(k); n += 1
assert n, "nothing to verify"
print(f"RESULT solve121_t18_verify mode={mode} files={n} EXIT:0")
