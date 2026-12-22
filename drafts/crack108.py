#!/usr/bin/env python3
"""crack108 (H2 lane5): verify Coleman t8 labels adoption, text-only.

Adoption under test (2026-12-22, presence only): the 11 default-combo
texts in drafts/gen_t8_promotion.py MAIN_LABELS (6) + MAIN_DECISIONS
(5), OBLIGATIONS.md section 12 rows 87-97. This verifier imports
nothing from the repo: it AST-parses the two dict literals and the
swarm117 paste block and compares them as data, then checks the
cross-constraints of t8_promotion_label_options.md section 8 at
token level and the OBLIGATIONS rows. It proves presence/verbatim/
consistency of the adopted texts; it does NOT prove any label true,
emit the fused field, or close t8. Ceiling whole: labels_missing
11 -> 0 is presence only; emit_fused() still refuses; promotions /
true-Ann / Coleman-closed = 0; C1-slice vanishing at t8 modulo the
cited labels; H2 open; nothing uploadable.

Known defects are reported, not hidden: DEFECT lines + defects=N in
RESULT (exit 0; --strict exits 1 while defects remain). No git, no
Lean, no CAS, no writes.
"""
import ast
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GEN = os.path.join(ROOT, "drafts", "gen_t8_promotion.py")
SHEET = os.path.join(ROOT, "drafts", "swarm117_coleman_labels.md")
OBL = os.path.join(ROOT, "OBLIGATIONS.md")

KEYS = ["L1", "L3", "S1a", "S1b", "S1c", "shape",
        "b1_b2_disposition", "fused_field_name_statement",
        "p0_gate_field_name", "build_mechanism", "lead_spec_source"]

fails, defects = [], []


def check(name, cond, detail=""):
    print(("PASS " if cond else "FAIL ") + name +
          ((" " + detail) if detail else ""))
    if not cond:
        fails.append(name)


def defect(name, detail):
    print("DEFECT %s %s" % (name, detail))
    defects.append(name)


def dict_literals(src):
    """MAIN_LABELS / MAIN_DECISIONS as data + their line spans."""
    out = {}
    for node in ast.parse(src).body:
        if (isinstance(node, ast.Assign) and len(node.targets) == 1
                and isinstance(node.targets[0], ast.Name)
                and node.targets[0].id in ("MAIN_LABELS", "MAIN_DECISIONS")):
            out[node.targets[0].id] = (ast.literal_eval(node.value),
                                       node.lineno, node.end_lineno)
    return out


def main():
    gen_src = open(GEN, encoding="utf-8").read()
    sheet = open(SHEET, encoding="utf-8").read()
    obl = open(OBL, encoding="utf-8").read()

    got = dict_literals(gen_src)
    check("dicts-present", set(got) == {"MAIN_LABELS", "MAIN_DECISIONS"})
    labels, l0, l1 = got["MAIN_LABELS"]
    decisions, d0, d1 = got["MAIN_DECISIONS"]
    merged = dict(labels, **decisions)
    check("keys-order", list(labels) + list(decisions) == KEYS,
          "labels=%s decisions=%s" % (list(labels), list(decisions)))
    missing = [k for k in KEYS if not merged.get(k)]
    check("labels_missing=0", not missing, "missing=%s" % missing)
    check("all-nonempty-strings",
          all(isinstance(v, str) and len(v) > 200 for v in merged.values()),
          "lengths=%s" % {k: len(v) for k, v in merged.items()})

    # Verbatim vs the swarm117 paste block (the adopted source; L1
    # carries the coordinate fix vs swarm110, everything else verbatim).
    block = re.search(r"```python\n(MAIN_LABELS = .*?)\n```", sheet, re.S)
    check("sheet-block-found", block is not None)
    want = dict_literals(block.group(1))
    want_merged = dict(want["MAIN_LABELS"][0], **want["MAIN_DECISIONS"][0])
    drift = [k for k in KEYS if merged.get(k) != want_merged.get(k)]
    check("verbatim-vs-swarm117", not drift, "drift=%s" % drift)

    # Cross-constraints (label_options section 8) at token level.
    check("L1-coordinate-fix",
          "[(0,0) - infinity]" in merged["L1"]
          and "desk (x,y)" in merged["L1"]
          and "must not be read as a desk (x,y) point" in merged["L1"]
          and "D0 = [(0,1)" not in merged["L1"])
    check("L1-single+L3-separate",
          merged["L1"].startswith("L1 (t8):")
          and merged["L3"].startswith("L3 (t8):")
          and "plain dot" in merged["L3"])
    check("S1a-consistent-with-B1a-B2a-absorbed",
          "B1-strong" in merged["S1a"] and "bnfcertify=1" in merged["S1a"]
          and "B1 not-owed" in merged["b1_b2_disposition"]
          and "fully absorbed" in merged["b1_b2_disposition"]
          and "isoUsed=0" in merged["S1a"] and "GRH" in merged["S1a"])
    check("bare-B2-only-as-banned",
          "Bare 'B2' is banned" in merged["b1_b2_disposition"]
          and "B2 = B2a + B2b + B3" in merged["b1_b2_disposition"])
    check("S1b-tag-pinned",
          "q_computed" in merged["S1b"] and "N=1280/1290" in merged["S1b"]
          and "does not imply vanishing" in merged["S1b"])
    check("S1c-A+F-stmt-1-pairing",
          "saturation" in merged["S1c"] and "C1-slice" in merged["S1c"]
          and "annihilator_vanishes_of_stoll_t8"
              in merged["fused_field_name_statement"]
          and "saturation=>vanishing per S1c"
              in merged["fused_field_name_statement"]
          and "never 't8 closed'" in merged["fused_field_name_statement"])
    check("shadow-and-gate-discipline",
          "shadow c = 19980 mod 3^10, shadow only"
              in merged["fused_field_name_statement"]
          and "alpha_0-unit" in merged["p0_gate_field_name"]
          and "j0 criterion not used" in merged["p0_gate_field_name"]
          and "Newton polygon not computed" in merged["p0_gate_field_name"])
    check("build+lead_spec-pins",
          "Standalone copy" in merged["build_mechanism"]
          and "length-7 truncation" in merged["build_mechanism"]
          and "h2_coleman_branchA_p3_bridge.lean"
              in merged["lead_spec_source"])

    # Presence only: fused emission still refuses, ceilings intact.
    check("emit_fused-still-refuses",
          'refuse("fused-emission-not-implemented"' in gen_src
          and "presence only" in gen_src)
    check("ceiling-promotions-0",
          "promotions / true-Ann assemblies = 0" in gen_src
          and "H2 open" in gen_src)

    # OBLIGATIONS section 12: rows 87-97, none discharged, 98 deferred.
    sec = obl.split("## 12. Coleman t8", 1)[1].split("## Friction", 1)[0]
    rows = re.findall(r"^\| (\d+) \|", sec, re.M)
    check("obligations-rows-87-97", rows == [str(n) for n in range(87, 98)],
          "rows=%s" % rows)
    check("obligations-none-discharged",
          sec.count("OPEN") >= 11 and "DISCHARGED" not in
          re.sub(r"not discharged|discharges nothing|no discharge", "", sec))
    check("row98-deferred-not-covered",
          "add row 98 then" in sec and "deferral, not coverage" in sec)

    # Defects found by this lane (fix in main's adoption fold, then
    # this script's defects=0; do not edit pins/texts to silence).
    header = gen_src.split("def emit_header():", 1)[1].split("def emit_finite", 1)[0]
    if "still owed" in header:
        defect("emit_header-stale",
               "finite-layer header still says label text / B1/B2 "
               "disposition 'still owed' post-adoption; regenerating "
               "the finite layer would emit a false header (and new "
               "bytes/sha, Check A re-owed) -- update header text in "
               "the same fold that regenerates, never hand-edit output")
    cited = set(re.findall(r"gen_t8_promotion\.py:(\d+)-(\d+)", sec))
    actual = {(str(l0), str(d1))}
    if cited and cited != actual:
        defect("obligations-line-citations-stale",
               "section 12 cites gen lines %s but MAIN_LABELS/"
               "MAIN_DECISIONS now span %d-%d (labels %d-%d, "
               "decisions %d-%d); pre-adoption None-dict span"
               % (sorted(cited), l0, d1, l0, l1, d0, d1))

    print("RESULT crack108 coleman_t8_labels_adopted=1 labels_present=%d/11 "
          "labels_missing=%d verbatim_swarm117=%d obligations_rows=87-97 "
          "emit_fused=refuses promotions=0 true_ann=0 t8_closed=0 "
          "defects=%d fails=%d"
          % (11 - len(missing), len(missing), 0 if drift else 1,
             len(defects), len(fails)))
    if fails:
        return 1
    return 1 if (defects and "--strict" in sys.argv) else 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer (crack108, lane5)
# - Trouble: adoption flipped presence (labels_missing 11 -> 0) but
#   two artefacts still describe the pre-adoption state -- the
#   finite-layer emitted header ("still owed") and OBLIGATIONS
#   section 12's gen-file line citations (the old None-dict span).
#   Either one, quoted alone, re-opens "are the labels adopted?"
#   or sends a reader to the wrong lines. Rule: an adoption fold
#   greps its own generator's emitted header and every line
#   citation of the adopted block in the same turn; a verifier
#   (this file) checks both mechanically, defects named, not
#   silently normalised. Expected effect: presence flip and its
#   descriptions land together; next label adoption at another
#   curve reuses this check shape.
# - Trouble: "labels adopted" is one copy-drop away from "t8
#   promoted/closed", especially with lean_fused_ready=1 in the
#   sibling verifier. Rule applied: RESULT carries
#   emit_fused=refuses promotions=0 true_ann=0 t8_closed=0 in the
#   same line as labels_present=11/11, and the docstring ceiling
#   travels whole. Measure: next t8 artefact is emit_fused()
#   implementation + serialized Lean EXIT:0/axioms/mutations
#   (row 98 then), not another labels sheet.
# - Guessed: nothing textual -- keys/order/texts read from
#   gen_t8_promotion.py and swarm117 block, rows from
#   OBLIGATIONS.md section 12, cross-constraints from
#   label_options section 8. Not verified: mathematical truth of
#   the 11 texts (main's review gate), STATUS/plan/README fold
#   state, finite-layer regeneration. No git/Lean/CAS run.
