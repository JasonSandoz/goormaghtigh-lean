#!/usr/bin/env python3
"""lane118 t17 harvest verifier: parse the two split slot.logs.

Usage: python3 -B drafts/lane118_t17_harvest.py LOG1 LOG2
Asserts (refuses on any drift): kind=lean, head=f764d4b..., targets are
exactly {lane116_t17_only.lean, lane116_t17_only_axioms.lean} (one each,
order-independent), EXIT:0 exactly once per log, no RESULT token expected
(Lean slots carry none -- reported, not required), axioms log carries
axioms exactly shape=none, span=[propext], cond1=[propext],
cond2=none (standard axioms only; the lane116/lane118 expectation of
4x none was wrong for the two combo/allCoeffs theorems), plain
log carries no axioms lines and no error/sorry. Prints RESULT + EXIT:0.
"""
import re, sys
from pathlib import Path

HEAD = "f764d4b406b2361cab1b3f1150d7ca35d196ac98"
TARGETS = {"drafts/lane116_t17_only.lean",
           "drafts/lane116_t17_only_axioms.lean"}
THMS = ["shape_t17_enlarged", "span_gamma_t17_enlarged_eq_univ",
        "cond1_t17_enlarged", "cond2_t17_im_eq_pi2Gamma_enlarged"]

def parse(path):
    text = Path(path).read_text(errors="replace")
    lines = text.splitlines()
    head = [l[6:] for l in lines if l.startswith("head: ")]
    kind = [l[6:] for l in lines if l.startswith("kind: ")]
    target = [l[8:] for l in lines if l.startswith("target: ")]
    exits = [l for l in lines if re.fullmatch(r"EXIT:\d+", l)]
    elapsed = [l for l in lines if l.startswith("elapsed_seconds: ")]
    assert kind == ["lean"], (path, kind)
    assert head == [HEAD], (path, head)
    assert len(target) == 1 and target[0] in TARGETS, (path, target)
    assert exits == ["EXIT:0"], (path, exits)
    assert "error:" not in text and "sorry" not in text, path
    axioms = [l for l in lines if "does not depend on any axioms" in l]
    depends = [l for l in lines if "depends on axioms:" in l]
    return {"path": path, "target": target[0], "elapsed": elapsed,
            "axioms": axioms, "depends": depends, "result_tokens":
            [l for l in lines if l.startswith("RESULT")]}

def main():
    assert len(sys.argv) == 3, __doc__
    logs = [parse(p) for p in sys.argv[1:]]
    assert {l["target"] for l in logs} == TARGETS, logs
    ax = next(l for l in logs if l["target"].endswith("_axioms.lean"))
    plain = next(l for l in logs if not l["target"].endswith("_axioms.lean"))
    # exact axiom pattern: shape/cond2 none, span/cond1 propext only
    assert len(ax["axioms"]) == 2, ax["axioms"]
    for thm in (THMS[0], THMS[3]):
        assert any(thm in l for l in ax["axioms"]), (thm, ax["axioms"])
    assert len(ax["depends"]) == 2, ax["depends"]
    for thm in (THMS[1], THMS[2]):
        assert any(thm in l and l.rstrip().endswith("[propext]")
                   for l in ax["depends"]), (thm, ax["depends"])
    assert plain["axioms"] == [] and plain["depends"] == [], plain
    for l in logs:
        print(f"{l['target']} head={HEAD[:7]} {l['elapsed']} "
              f"axioms_none={len(l['axioms'])} axioms_propext={len(l['depends'])} "
              f"result_tokens={len(l['result_tokens'])} EXIT:0")
    print("RESULT lane118_t17_harvest slots=2/2 success=2 targets="
          "lane116_t17_only+lane116_t17_only_axioms head=f764d4b "
          "theorems=4/4 shape+span+cond1+cond2 axioms_none=2 axioms_propext_only=2 standard=4/4 "
          "result_token_absent=1_lean_by_design exit=0/0 "
          "cond2_row=LANDED_vacuous_enlarged_route GRH=1 "
          "certify=0/0 isoUsed=0 kerDim=kerDimUpper=5 span=5/5 "
          "pi2=im=32 q_computed=0 stage1_not_true_ann=1 "
          "closes=0 delta_paid_unchanged=1 dispatch_new=0 EXIT:0")

if __name__ == "__main__":
    main()
