#!/usr/bin/env python3
"""R6 fallback statement generator (delta_class only).

R6 is NOT a delta proof. It is the priced, labelled conditional
surface to use only at delta-exhaustion / pre-R3, on a Jason decision
(deferred by standing defaults). This script emits the minimal
per-field hypothesis surface so a conditional leaf cannot launder
conditionality:

  WEAK   delta_class(t) <= B_t   -- rank bound only; never
                                    de-conditions Stoll sigma/cond2.
  STRONG delta_class(t) = 0      -- sigma ambient also; with
                                    delta_unit=0 gives delta=0 total.

Minimal hypothesis is the per-field delta statement itself, never
bare "assume GRH" in a theorem name. GRH (for the relevant class-group
L-functions) would imply STRONG, but quoting GRH when WEAK suffices
overstates the debt; quoting WEAK for a sigma row understates it.
Both errors are mutation-tested below.

Honest B from kerDimUpper (threshold t-3 minus kerDimUpper):
t16 B=8, t17 B=7, C19 B=9 -- kerDim-based 10/9/10 are overquotes.
Unconditional already (bnfcertify=1): t4,t5,t6,C7,t8 -- excluded.
delta_unit=0 proved for all fields below; debt is delta_class alone.

No git/Lean/heavy CAS. Authorises nothing; delta_paid=0 always.
"""
import argparse
import json
import sys

# name, t, branch, kerDimUpper, B honest. threshold = t-3 asserted.
FIELDS = [
    ("t9", 9, "A", 4, 2), ("t10", 10, "A", 2, 5),
    ("t11", 11, "A", 4, 4), ("t12", 12, "A", 7, 2),
    ("C13", 13, "B", 2, 8), ("t14", 14, "A", 6, 5),
    ("t15", 15, "A", 5, 7), ("t16", 16, "A", 5, 8),
    ("t17", 17, "A", 7, 7), ("t18", 18, "A", 11, 4),
    ("C19", 19, "B", 7, 9),
]
UNCONDITIONAL = ["t4", "t5", "t6", "C7", "t8"]
TRIGGER = "delta-exhaustion_or_pre-R3"
DECISION = "Jason_D3_deferred_default"


def statement(name, t, branch, ker_upper, B, strength):
    """One field's R6 hypothesis + ceiling sentence, labels whole."""
    assert (t - 3) - ker_upper == B, (name, t, ker_upper, B)
    if strength == "weak":
        hyp = f"delta_class_le_{name} : deltaClass {t} <= {B}"
        ceiling = (f"{name} rank bound only (kerDimUpper={ker_upper} "
                   f"+ delta_class<={B} <= threshold {t-3}); sigma/cond2 "
                   f"rows remain GRH-conditional until delta_class=0")
    elif strength == "strong":
        hyp = f"delta_class_eq_zero_{name} : deltaClass {t} = 0"
        ceiling = (f"{name} delta=0 total with delta_unit=0; rank bound "
                   f"and sigma ambient de-conditioned at {name} only")
    else:
        raise ValueError(strength)
    return {
        "field": name, "t": t, "branch": branch, "deg": 2 * t - 1,
        "threshold": t - 3, "kerDimUpper": ker_upper, "B": B,
        "strength": strength, "hypothesis": hyp, "ceiling": ceiling,
        "grh_label": "conditional_R6", "delta_paid": 0,
        "trigger": TRIGGER, "decision": DECISION,
    }


def surface(strength="weak"):
    return [statement(*f, strength) for f in FIELDS]


def validate(rows):
    """Reject laundered surfaces. Returns list of errors."""
    errs = []
    names = [r["field"] for r in rows]
    if sorted(names) != sorted(f[0] for f in FIELDS):
        errs.append("field_set_mismatch")
    for r in rows:
        if r["field"] in UNCONDITIONAL:
            errs.append(f"unconditional_field_included:{r['field']}")
        if (r["t"] - 3) - r["kerDimUpper"] != r["B"]:
            errs.append(f"B_mismatch:{r['field']}")
        if "GRH" in r["hypothesis"] or "grh" in r["hypothesis"]:
            errs.append(f"bare_GRH_hypothesis:{r['field']}")
        if r["grh_label"] != "conditional_R6":
            errs.append(f"label_missing:{r['field']}")
        if r["delta_paid"] != 0:
            errs.append(f"delta_paid_claimed:{r['field']}")
        if r["strength"] == "weak" and "sigma" not in r["ceiling"]:
            errs.append(f"weak_sigma_ceiling_missing:{r['field']}")
        if r["strength"] == "weak" and "de-conditioned" in r["ceiling"]:
            errs.append(f"weak_sigma_overclaim:{r['field']}")
        if r["strength"] == "strong" and "deltaClass" in r["hypothesis"] \
                and "= 0" not in r["hypothesis"]:
            errs.append(f"strong_not_zero:{r['field']}")
    return errs


def self_test():
    weak, strong = surface("weak"), surface("strong")
    assert validate(weak) == [] and validate(strong) == []
    assert len(weak) == 11 and min(r["B"] for r in weak) == 2
    assert [r["field"] for r in weak if r["B"] == 2] == ["t9", "t12"]
    # mutations must be rejected
    muts = []
    m = [dict(r) for r in weak]; m[0]["hypothesis"] = "hGRH : GRH"
    muts.append(m)
    m = [dict(r) for r in weak]; m[7]["B"] = 10  # t16 kerDim overquote
    muts.append(m)
    m = [dict(r) for r in weak]
    m[0]["ceiling"] = "t9 de-conditioned"  # weak sigma overclaim
    muts.append(m)
    m = [dict(r) for r in weak]; m[0]["delta_paid"] = 1
    muts.append(m)
    m = [dict(r) for r in weak]; m[0]["grh_label"] = "unconditional"
    muts.append(m)
    rejected = sum(1 for m in muts if validate(m))
    assert rejected == len(muts), (rejected, len(muts))
    print(f"RESULT delta_r6_statement self_test=1 fields={len(weak)} "
          f"mutations_rejected={rejected}/{len(muts)} authorised=0 "
          f"delta_paid=0")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--strength", choices=["weak", "strong"],
                    default="weak")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    rows = surface(args.strength)
    errs = validate(rows)
    if errs:
        print(f"RESULT delta_r6_statement pass=0 errors={','.join(errs)}")
        return 1
    if args.json:
        print(json.dumps({"r6_surface": rows,
                          "unconditional_excluded": UNCONDITIONAL,
                          "trigger": TRIGGER, "decision": DECISION},
                         indent=2))
    else:
        print("R6 conditional surface (NOT a delta proof; Jason D3, "
              f"trigger {TRIGGER}; unconditional excluded "
              f"{','.join(UNCONDITIONAL)}):")
        for r in rows:
            print(f"  {r['field']:4} branch={r['branch']} deg={r['deg']} "
                  f"B={r['B']} {r['hypothesis']}")
            print(f"       ceiling: {r['ceiling']}")
    tight = ",".join(r["field"] for r in rows if r["B"] == 2)
    print(f"RESULT delta_r6_statement strength={args.strength} "
          f"fields={len(rows)} tightest_B=2 tightest={tight} "
          f"machine_cost=0 authorised=0 delta_paid=0 "
          f"trigger={TRIGGER}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
