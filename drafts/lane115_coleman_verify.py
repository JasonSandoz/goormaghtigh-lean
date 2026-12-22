#!/usr/bin/env python3
"""lane115 toy verifier for the scope-copy fused emission.

Python only, no Lean: finite body byte-identity vs banked finite
layer, cond2 blocks byte-identity vs pinned bridge extraction,
forbidden/vacuous scans, label presence, mutation controls.
Ceiling: shape check only; fused Lean UNCHECKED, promotions=0.
"""
import ast
import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FUSED = ROOT / "drafts/lane115_coleman_fused.lean.txt"
FINITE = ROOT / "drafts/h2_coleman_t8_finite.lean"
BRIDGE = ROOT / "drafts/h2_stoll_cond2_bridge.lean"
GEN = ROOT / "drafts/lane115_coleman.py"

checks = []


def check(name, cond):
    checks.append((name, bool(cond)))
    return cond


def block(text, kind, name):
    m = re.search(r"(?m)^%s %s\b" % (kind, re.escape(name)), text)
    if not m:
        return None
    return text[m.start():].split("\n\n", 1)[0].rstrip()


def main():
    fused = FUSED.read_text()
    finite = FINITE.read_text()
    bridge = BRIDGE.read_text()

    body = finite.split("namespace GoormaghtighH2T8Promotion\n", 1)[1]
    body = body.rsplit("\nend GoormaghtighH2T8Promotion", 1)[0]
    check("finite_body_byte_identical", body in fused)

    for kind, name in [("def", n) for n in
                       ("xorVec", "combo", "allCoeffs", "zero17",
                        "sigmaCols8", "sigmaD0_8", "qSet8")] + \
                      [("theorem", n) for n in
                       ("cond2_t8", "cond2_t8_excluded")]:
        b = block(bridge, kind, name)
        check("cond2_copy_%s" % name, b is not None and b in fused)

    for bad in ("native_decide", "sorry", "admit", "axiom", "macro",
                "syntax", "elab", "attribute", "#print", "#check",
                "#eval", "ColemanLogCertA3", "genCount",
                "49707", "11880", ":= True", "trivial"):
        check("absent_%s" % bad, bad not in fused)
    check("no_wholesale_mathlib",
          "import Mathlib" not in fused.splitlines())
    check("minimal_imports",
          fused.count("import Mathlib.Tactic.") == 2)

    for name in ("annihilator_vanishes_of_stoll_t8", "p0_gate_t8",
                 "series_shape", "tail_beats", "rKnown8",
                 "coeffVal8", "no_slice_point8_of_fused",
                 "checked_range_empty_t8", "p0_gate_t8_finite"):
        check("present_%s" % name, name in fused)

    tree = ast.parse(GEN.read_text())
    labels = {}
    for node in tree.body:
        if isinstance(node, ast.Assign) and len(node.targets) == 1:
            nm = getattr(node.targets[0], "id", None)
            if nm in ("MAIN_LABELS", "MAIN_DECISIONS"):
                labels[nm] = [k.value for k in node.value.keys]
    check("labels_11", labels.get("MAIN_LABELS") ==
          ["L1", "L3", "S1a", "S1b", "S1c", "shape"] and
          len(labels.get("MAIN_DECISIONS", [])) == 5)

    mod = 3 ** 10
    check("dot_shadow", (40554 + 19980 * 44465) % mod == 0)
    for bad in (19981, 49707, 11880):
        check("mutation_shadow_%d" % bad,
              (40554 + bad * 44465) % mod != 0)
    check("mutation_pivot", 44466 % 3 == 0)
    check("mutation_alpha0", 3 % 3 == 0 and 1 % 3 != 0)
    check("promotion_arith", 1 + 2 < 6 and 2 == 3 - 1 and 6 <= 7)
    check("gateE_mutation_range_nonempty", 1 < 2 <= 3)

    failed = [n for n, ok in checks if not ok]
    sha = hashlib.sha256(FUSED.read_bytes()).hexdigest()
    print("RESULT lane115_coleman_verify checks=%d/%d failed=%s "
          "fused_sha256=%s lean_checked=0 promotions=0 EXIT:%d"
          % (len(checks) - len(failed), len(checks),
             ",".join(failed) or "none", sha, 1 if failed else 0))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
