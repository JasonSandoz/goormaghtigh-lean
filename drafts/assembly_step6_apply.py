#!/usr/bin/env python3
"""Apply ONLY BridgeInputs step 6 (prime_factor) to the spectral bridge.

Step 6 of drafts/assembly_fields_6_7_4.patch.txt, via the count-asserted
hunks in drafts/assembly_apply.py (single source of truth for patch text;
this wrapper exists so main can dispatch step 6 with no path to steps
7/4 in the same invocation -- per-step Lean-check discipline).

What step 6 does to h2_spectral_bridge_full.lean:
  * imports Mathlib.Data.ZMod.Basic, Mathlib.FieldTheory.Finite.Basic,
    Mathlib.Tactic.NormNum.Prime (the last up front: the inlined body
    uses `(by norm_num)` for Nat.Prime 3, the exact gap that failed
    kill check GHA 50851678582);
  * inlines prime_dvd_x2x1 + prime_factor_of_rawSol after pronic19
    (Route I inline copy: glue RawSol is a distinct type, defeq will
    not save an import);
  * deletes the `prime_factor` BridgeInputs field (fields 10 -> 9);
  * rewrites the sole use site H.prime_factor -> prime_factor_of_rawSol.
Steps 7 (exists_prime_two_mod_three) and 4 (closed_mod4) are untouched:
their fields and use sites must survive verbatim (asserted).

Safety: dry-run by default; --apply writes atomically (tmp + replace in
the target directory). Every hunk anchor must occur exactly once in the
pre-state; already-applied marker, anchor drift, or field count != 10->9
aborts with no write. This script runs no Lean and no git.

Usage:
  python3 drafts/assembly_step6_apply.py [--target PATH] [--apply]
  python3 drafts/assembly_step6_apply.py --self-test

Acceptance (main, after --apply): serialized/GHA Lean check of the
bridge (OAI venue) EXIT:0 + log sha, axioms subset of
{propext, Classical.choice, Quot.sound}, fields=9 recorded, then step 7.
Ceiling: wiring only, zero math debt paid; H2 open, nothing uploadable.
Credit: Gemini (Google) Neon High; spectral OpenAI openai/math
d8a83e95f278 + Tariolle arXiv:2612.26449.
"""
import argparse
import hashlib
import os
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import assembly_apply as base  # noqa: E402  (hunks/field list, no side effects)

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TARGET = ROOT / "h2_spectral_bridge_full.lean"
STEP = "6"

# Step-6 postconditions: present exactly once / absent / untouched.
PRESENT_ONCE = [
    "import Mathlib.Data.ZMod.Basic\n",
    "import Mathlib.FieldTheory.Finite.Basic\n",
    "import Mathlib.Tactic.NormNum.Prime\n",
    "private lemma prime_dvd_x2x1",
    "theorem prime_factor_of_rawSol",
    "rcases prime_factor_of_rawSol s p hp hpN with h | h <;> omega\n",
]
ABSENT = ["H.prime_factor", "\n  prime_factor :"]
UNTOUCHED = [  # steps 7/4 debts must survive step 6 verbatim
    "\n  exists_prime_two_mod_three :",
    "H.exists_prime_two_mod_three (s.y + 1)",
    "\n  closed_mod4 :",
    "H.closed_mod4 s hmod4",
    "theorem not_mod12_four (H : BridgeInputs) (s : RawSol) :",
]


def transform(text):
    """Pure step-6 transform; raises SystemExit (no write) on any drift."""
    if base.APPLIED[STEP] in text:
        raise SystemExit(f"STOP step {STEP} already applied; no write")
    before = base.field_count(text)
    if before != 10:
        raise SystemExit(f"STOP pre-state fields={before}, want 10; no write")
    out = base.apply_step(text, STEP)  # marker + per-hunk count asserts
    after = base.field_count(out)
    if after != 9:
        raise SystemExit(f"STOP field count {before}->{after}, want 10->9; no write")
    for s in PRESENT_ONCE:
        if out.count(s) != 1:
            raise SystemExit(f"STOP postcondition count {out.count(s)} != 1: {s!r}; no write")
    for s in ABSENT:
        if s in out:
            raise SystemExit(f"STOP postcondition still present: {s!r}; no write")
    for s in UNTOUCHED:
        if out.count(s) != text.count(s) or s not in out:
            raise SystemExit(f"STOP step-7/4 surface altered: {s!r}; no write")
    return out


def run(target, do_apply):
    text = target.read_text()
    in_sha = hashlib.sha256(text.encode()).hexdigest()
    out = transform(text)
    out_sha = hashlib.sha256(out.encode()).hexdigest()
    if do_apply:
        fd, tmp = tempfile.mkstemp(dir=target.parent, prefix=".step6-", suffix=".tmp")
        try:
            with os.fdopen(fd, "w") as fh:
                fh.write(out)
            os.replace(tmp, target)
        except BaseException:
            if os.path.exists(tmp):
                os.unlink(tmp)
            raise
    print(f"RESULT assembly_step6_apply fields=10->9 apply={int(do_apply)} "
          f"target={target} in_sha256={in_sha} out_sha256={out_sha} lean_checked=0")
    return out


def self_test():
    src = DEFAULT_TARGET.read_text()
    with tempfile.TemporaryDirectory() as d:
        t = Path(d) / "bridge.lean"
        t.write_text(src)
        dry = run(t, False)
        assert t.read_text() == src, "dry-run wrote"
        applied = run(t, True)
        assert applied == dry and t.read_text() == applied
        # Cross-check against the general generator's step 6 (same hunks).
        assert applied == base.apply_step(src, STEP)
        # Mutation 1: re-apply refused, file unchanged.
        try:
            run(t, True)
            raise AssertionError("re-apply not refused")
        except SystemExit as e:
            assert "already applied" in str(e), e
        assert t.read_text() == applied
        # Mutation 2: anchor drift refused, no write.
        drift = src.replace("rcases H.prime_factor", "rcases H.prime_factor_drift", 1)
        assert drift != src
        t.write_text(drift)
        try:
            run(t, True)
            raise AssertionError("drift not refused")
        except SystemExit as e:
            assert "anchor count 0" in str(e), e
        assert t.read_text() == drift
        # Mutation 3: wrong pre-state field count refused.
        nine = src.replace("\n  curve_A :", "\n  curve_A_drift :", 1)
        assert base.field_count(nine) == 9
        t.write_text(nine)
        try:
            transform(nine)
            raise AssertionError("9-field pre-state not refused")
        except SystemExit as e:
            assert "want 10" in str(e), e
    print("RESULT assembly_step6_apply self_test=1 fields=10->9 "
          "mutations_refused=3 dry_run_clean=1")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", type=Path, default=DEFAULT_TARGET)
    ap.add_argument("--apply", action="store_true",
                    help="write atomically (default: dry-run)")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        self_test()
        return
    run(a.target, a.apply)


if __name__ == "__main__":
    main()
