#!/usr/bin/env python3
"""v1 scalar-c0 -> v2 dict-c0 adapter for t6 Coleman JSON.

Tuple: t=6, p=5, g=5, Branch A, gate disks known (0,+-1) +
ramified (1,0) mod 5. Input: drafts/coleman_t6_export.py shape
(schema coleman_branchA_t6_p5/v1, consumer coleman_t6_validator.py):
named_gate_row.c0 / c0_guard are scalar ints and
kernel_basis_c0_mod is a list, all for the ONE ramified disk.
Output: coleman_d0/v2 shape for drafts/coleman_validator_v2.py,
where c0 values are {disk_id: int} / {disk_id: [ints]} and the
ramified disk id is "ramified_y1" (v1 exporter writes
"ramified_y1_W0", which v2's int(disk_id[10:]) cannot parse).

Pure shape change, no mathematics: every number is copied
verbatim (never rescaled, reduced, or normalised -- v5(c0)=1
polygon rows stay v5(c0)=1), input is not mutated, absent/None
fields stay absent/None so v2 completeness still flags them,
and a None named_gate_row (empty intersection) is adapted
around, not invented. Already-v2 input is returned unchanged
(idempotent). Ambiguous input (j0 key anywhere, wrong t/p,
non-int c0, kernel c0 misaligned with the hol basis, unknown
or missing ramified gate disk) is rejected, never guessed.
Adapter pass certifies nothing: run coleman_validator_v2.py
(--strict for FULL_STAGE1) on the output; Stage-1 != true-Ann.

Usage:
  python3 drafts/swarm94_t6_adapter.py --self-test
  python3 drafts/swarm94_t6_adapter.py in_v1.json -o out_v2.json
  python3 drafts/swarm94_t6_adapter.py in_v1.json > out_v2.json
      (JSON on stdout, RESULT line on stderr in this mode)
Exit 0 iff adapted (or self-test passes); -o refuses overwrite.
Light exact Python only. No Lean/git/heavy CAS.

Friction (folded into header per swarm94 brief):
- Trouble: three Coleman shapes (t8 v2 no-c0, t6 v1 scalar-c0
  + ramified_y1_W0 id, t7/t13/t19 pre-contract) meant a real
  t6 export would fail v2 on schema/id/c0-shape alone, masking
  any genuine gate failure behind format noise.
- Rule: adapt shape in one tested place, copy numbers
  verbatim, reject ambiguity; never hand-patch export JSON,
  and never let an adapter fabricate missing rows/guards.
- Measure: toy v1 fixture fails v2 unadapted, passes adapted
  (incl. v5(c0)=1 polygon row); next real t6 export scored by
  adapter -> coleman_validator_v2 --strict with 0 manual edits.
"""
import copy
import json
import os
import sys

DISK = "ramified_y1"                      # v2 id for the c0 disk
DISK_MAP = {"ramified_y1_W0": DISK, DISK: DISK,
            "known_y0_W1": "known_y0_W1",
            "known_y0_W-1": "known_y0_W-1"}
V1_SCHEMA = "coleman_branchA_t6_p5/v1"
V2_SCHEMA = "coleman_d0/v2"


def _is_int(x):
    return isinstance(x, int) and not isinstance(x, bool)


def _has_j0(o):
    if isinstance(o, dict):
        return any("j0" in str(k).lower() or _has_j0(v)
                   for k, v in o.items())
    return isinstance(o, list) and any(_has_j0(v) for v in o)


def _scalar_c0(v, where):
    """v1 scalar (or already-correct v2 dict) -> {DISK: int}."""
    if _is_int(v):
        return {DISK: v}
    if isinstance(v, dict) and set(v) == {DISK} and _is_int(v[DISK]):
        return dict(v)
    raise ValueError(f"{where}={v!r}: need int scalar c0 for "
                     f"{DISK} (bool/str/other-disk dict rejected)")


def adapt(exp):
    """Return a new coleman_d0/v2 dict; raise ValueError if the
    input is not an unambiguous t6 v1 (or already-v2) export."""
    if not isinstance(exp, dict):
        raise ValueError("export is not a JSON object")
    if _has_j0(exp):
        raise ValueError("j0 key present: refuted criterion, "
                         "adapter will not launder it into v2")
    if exp.get("schema") == V2_SCHEMA:
        return copy.deepcopy(exp)        # idempotent, untouched
    if exp.get("schema") != V1_SCHEMA:
        raise ValueError(f"schema={exp.get('schema')!r} != "
                         f"{V1_SCHEMA!r} (t6 adapter only)")
    if (exp.get("t"), exp.get("p"), exp.get("genus")) != (6, 5, 5):
        raise ValueError(f"t/p/genus={exp.get('t')}/{exp.get('p')}/"
                         f"{exp.get('genus')} != 6/5/5")
    out = copy.deepcopy(exp)

    # Gate disks: rename ids (str or {id: ...} entries), require
    # the ramified disk the scalar c0 belongs to, reject unknowns.
    disks = out.get("gate_disks")
    if not isinstance(disks, list) or not disks:
        raise ValueError("gate_disks missing/empty: cannot place c0")
    mapped = []
    for d in disks:
        did = d if isinstance(d, str) else \
            d.get("id") if isinstance(d, dict) else None
        if did not in DISK_MAP:
            raise ValueError(f"unknown gate_disk {did!r}: t6 v1 ids "
                             f"are {sorted(DISK_MAP)}")
        if isinstance(d, dict):
            d = dict(d, id=DISK_MAP[did])
        else:
            d = DISK_MAP[did]
        mapped.append(d)
    ids = [d if isinstance(d, str) else d["id"] for d in mapped]
    if DISK not in ids:
        raise ValueError(f"gate_disks {ids} lacks {DISK}: scalar "
                         "c0 would have no disk")
    if len(set(ids)) != len(ids):
        raise ValueError(f"duplicate gate_disks after mapping: {ids}")
    out["gate_disks"] = mapped

    # Per-basis c0: list aligned with hol basis -> {DISK: list}.
    kc0 = out.get("kernel_basis_c0_mod")
    if isinstance(kc0, list):
        if not all(_is_int(v) for v in kc0):
            raise ValueError("kernel_basis_c0_mod list has non-ints")
        basis = out.get("kernel_basis_hol_mod")
        if isinstance(basis, list) and len(kc0) != len(basis):
            raise ValueError(f"kernel_basis_c0_mod len {len(kc0)} "
                             f"!= hol basis rows {len(basis)}")
        out["kernel_basis_c0_mod"] = {DISK: kc0}
    elif isinstance(kc0, dict):
        if set(kc0) != {DISK} or not (isinstance(kc0[DISK], list)
                                      and all(_is_int(v)
                                              for v in kc0[DISK])):
            raise ValueError("kernel_basis_c0_mod dict must be "
                             f"{{{DISK}: [ints]}}")
    elif kc0 is not None:
        raise ValueError(f"kernel_basis_c0_mod={kc0!r}: list/dict/None")
    # kc0 None/absent: left as-is for v2 completeness to flag.

    # Named row c0 / c0_guard scalars -> dicts. None row (empty
    # intersection) and None guard (drift) preserved verbatim.
    row = out.get("named_gate_row")
    if row is not None:
        if not isinstance(row, dict):
            raise ValueError("named_gate_row is not an object/None")
        if "c0" in row and row["c0"] is not None:
            row["c0"] = _scalar_c0(row["c0"], "named_gate_row.c0")
        if "c0_guard" in row and row["c0_guard"] is not None:
            row["c0_guard"] = _scalar_c0(row["c0_guard"],
                                         "named_gate_row.c0_guard")
        # v2 reads combo_coeffs_modp, v1 writes combo_coeffs_mod5.
        if "combo_coeffs_mod5" in row and \
                "combo_coeffs_modp" not in row:
            row["combo_coeffs_modp"] = copy.deepcopy(
                row["combo_coeffs_mod5"])
    # v2 alpha0 screen reads alpha0_hol_mod5_per_basis_row.
    if "alpha0_mod5_per_basis_row" in out and \
            "alpha0_hol_mod5_per_basis_row" not in out:
        out["alpha0_hol_mod5_per_basis_row"] = copy.deepcopy(
            out["alpha0_mod5_per_basis_row"])

    out["schema"] = V2_SCHEMA
    out["adapted_from"] = {"schema": V1_SCHEMA,
                           "adapter": "drafts/swarm94_t6_adapter.py",
                           "c0_disk": DISK}
    note = str(out.get("schema_note") or "")
    out["schema_note"] = (note + " | " if note else "") + \
        "adapted v1 scalar-c0 -> v2 dict-c0 (numbers verbatim)"
    return out


# ---------------------------------------------------------------- toy
def _toy_v1(c0=1, alpha=(1, 0, 0, 0, 0)):
    """Synthetic FULL_STAGE1-shaped v1 fixture (shape only, NOT
    Coleman data): kernel row = named row, D0 row e_2."""
    alpha = list(alpha)
    return {
        "schema": V1_SCHEMA, "t": 6, "p": 5, "genus": 5,
        "branch": "A", "slice": "y = 0 mod 12",
        "model": "W^2 = g_6(y) = 4*R_12(y)-3, W=2x+1",
        "basis": "omega_j = y^j dy/W, j=0..9 full, hol first 5",
        "basis_factor": [[2, 1]] * 10,
        "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": [{"y_mod_p": 0, "W_mod_p": 1, "ramified": False,
                   "known": True},
                  {"y_mod_p": 0, "W_mod_p": 4, "ramified": False,
                   "known": True},
                  {"y_mod_p": 1, "W_mod_p": 0, "ramified": True,
                   "known": False}],
        "gate_disks": ["known_y0_W1", "known_y0_W-1",
                       "ramified_y1_W0"],
        "prec": 2, "guard_prec": 3, "sage_version": "synthetic",
        "selmer": {"kerDim": 3, "threshold": 3,
                   "provenance": "unconditional (bnfcertify=1)",
                   "log_pointer": "synthetic"},
        "D0_log_row_mod": [0, 0, 1] + [0] * 7,
        "D0_log_scaling_exponent": 0,
        "kernel_basis_full_mod": [alpha + [0] * 5],
        "kernel_basis_hol_mod": [alpha],
        "kernel_basis_c0_mod": [c0], "kernel_dim": 1,
        "alpha0_mod5_per_basis_row": [alpha[0] % 5],
        "ortho_mod_ok": True,
        "named_gate_row": {"alpha_hol": alpha,
                           "alpha_full": alpha + [0] * 5,
                           "alpha_hol_guard": alpha,
                           "c0": c0, "c0_guard": c0,
                           "mode": "mod", "K": 2,
                           "combo_coeffs_mod5": [1]},
        "membership": "Stage-1 D0-only until cond2 promotion",
    }


def self_test():
    v1 = _toy_v1()
    before = copy.deepcopy(v1)
    v2 = adapt(v1)
    assert v1 == before, "input mutated"
    assert v2["schema"] == V2_SCHEMA
    assert v2["gate_disks"] == ["known_y0_W1", "known_y0_W-1", DISK]
    assert v2["named_gate_row"]["c0"] == {DISK: 1}
    assert v2["named_gate_row"]["c0_guard"] == {DISK: 1}
    assert v2["kernel_basis_c0_mod"] == {DISK: [1]}
    assert v2["named_gate_row"]["combo_coeffs_modp"] == [1]
    assert v2["alpha0_hol_mod5_per_basis_row"] == [1]
    assert adapt(v2) == v2, "not idempotent"
    # Numbers verbatim: v5(c0)=1 polygon row (alpha0 unit,
    # A(1)=5=0 mod 5) is not normalised to a c0 unit.
    poly = adapt(_toy_v1(c0=5, alpha=(1, 4, 0, 0, 0)))
    assert poly["named_gate_row"]["c0"] == {DISK: 5}
    # None row / None guard preserved, not fabricated.
    empty = _toy_v1(); empty["named_gate_row"] = None
    assert adapt(empty)["named_gate_row"] is None
    drift = _toy_v1(); drift["named_gate_row"]["c0_guard"] = None
    assert adapt(drift)["named_gate_row"]["c0_guard"] is None
    # Dict-form gate disk entry renamed in place.
    dd = _toy_v1(); dd["gate_disks"][2] = {"id": "ramified_y1_W0"}
    assert adapt(dd)["gate_disks"][2] == {"id": DISK}
    # Rejections: ambiguity is an error, never a guess.
    def bad(mutate):
        x = _toy_v1(); mutate(x)
        try:
            adapt(x)
        except ValueError:
            return
        raise AssertionError("bad input adapted")
    bad(lambda x: x["named_gate_row"].update(nested={"j0": 1}))
    bad(lambda x: x.update(t=8))
    bad(lambda x: x.update(schema="coleman_d0/v3"))
    bad(lambda x: x["named_gate_row"].update(c0=True))
    bad(lambda x: x["named_gate_row"].update(c0="1"))
    bad(lambda x: x["named_gate_row"].update(
        c0={"ramified_y2": 1}))
    bad(lambda x: x.update(kernel_basis_c0_mod=[1, 2]))
    bad(lambda x: x.update(kernel_basis_c0_mod=["x"]))
    bad(lambda x: x.update(gate_disks=["known_y0_W1",
                                       "unknown_y2_W1"]))
    bad(lambda x: x.update(gate_disks=["known_y0_W1",
                                       "known_y0_W-1"]))
    # End-to-end: unadapted v1 fails v2, adapted passes v2
    # (both c0-unit and polygon toys), if validator importable.
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import coleman_validator_v2 as val
    try:
        errs, _, _ = val.validate(v1)
    except ValueError:
        errs = ["v2 crashes on ramified_y1_W0 id"]  # observed
    assert errs, "v1 unexpectedly passes v2 unadapted"
    for toy in (v2, poly):
        errs, _, gate = val.validate(toy)
        assert not errs and gate["verdict"] == "PASS_ALL_DISKS", \
            (errs, gate)
        assert not val.completeness_missing(toy), toy
    print("SELF-TEST PASS scalar->dict c0/c0_guard/kernel, "
          "ramified_y1_W0->ramified_y1, mod5->modp + alpha0 "
          "aliases, verbatim v5(c0)=1, None row/guard kept, "
          "idempotent, input unmutated, 10 rejections, "
          "v1 fails v2 / adapted PASS_ALL_DISKS FULL_STAGE1")
    print("RESULT swarm94_t6_adapter self_test=1 pass=1")


def main(argv):
    if argv == ["--self-test"]:
        self_test()
        return 0
    out_path = None
    if len(argv) == 3 and argv[1] == "-o":
        argv, out_path = argv[:1], argv[2]
    if len(argv) != 1:
        print(__doc__)
        print("RESULT swarm94_t6_adapter pass=0 verdict=USAGE")
        return 2
    try:
        with open(argv[0]) as f:
            exp = json.load(f)
        adapted = adapt(exp)
    except Exception as ex:
        print(f"REJECT {type(ex).__name__}: {ex}", file=sys.stderr)
        print("RESULT swarm94_t6_adapter pass=0 verdict=REJECT",
              file=sys.stderr)
        return 1
    if out_path is not None:
        if os.path.exists(out_path):
            print(f"REJECT out_exists={out_path}", file=sys.stderr)
            print("RESULT swarm94_t6_adapter pass=0 verdict=REJECT")
            return 1
        with open(out_path, "w") as f:
            json.dump(adapted, f, indent=2)
            f.write("\n")
        print(f"RESULT swarm94_t6_adapter pass=1 out={out_path} "
              f"schema={V2_SCHEMA} c0_disk={DISK} "
              "next=coleman_validator_v2.py --strict")
    else:
        json.dump(adapted, sys.stdout, indent=2)
        print()
        print(f"RESULT swarm94_t6_adapter pass=1 schema={V2_SCHEMA} "
              f"c0_disk={DISK}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
