#!/usr/bin/env python3
"""Apply ONLY BridgeInputs step 4 (closed_mod4), the last 6->7->4 step.

Step 4 of drafts/assembly_fields_6_7_4.patch.txt, via count-asserted
hunks in drafts/assembly_apply.py (single source of truth). Wrapper so
main dispatches step 4 alone, after step 7 Lean check; no path back to
steps 6/7 in the same invocation.

Pre-state: steps 6+7 applied (prime_factor_of_rawSol and
exists_prime_two_mod_three present), fields=8. Step 4:
  * imports h2_y_mod4_eq2_kill (precondition: its .olean built; checked
    GHA 50852376977; kill #print axioms rides the import, strip only in
    the LTS copy);
  * inlines closed_mod4_of_rawSol before the t=22 log-split comment
    (kill theorem in repunit form + repunit_sum_eq_of_rawSol defeq
    conversion; hy_even unused, kill derives Even from hmod4);
  * deletes the `closed_mod4` BridgeInputs field (fields 8 -> 7);
  * rewrites the sole use site H.closed_mod4 -> closed_mod4_of_rawSol.
Steps 6/7 surface must survive verbatim (asserted).

Dry-run default; --apply atomic tmp+replace in target directory.
Already-applied marker, missing step-6/7 precondition, anchor drift, or
field count != 8->7 aborts with no write. No Lean/git/heavy run here.
Usage:
  python3 drafts/assembly_step4_apply.py [--target PATH] [--apply]
  python3 drafts/assembly_step4_apply.py --self-test
Acceptance (main, after --apply): bridge Lean check OAI venue (kill
olean on LEAN_PATH) EXIT:0 + log sha, axioms subset of
{propext, Classical.choice, Quot.sound}, fields=7 recorded; remaining
7 fields are the real math debts (hg/closed_small/pronic/curve_A/B...).
Ceiling: wiring only, zero math debt paid; H2 open, nothing uploadable.
Credit: Gemini (Google) Neon High; spectral OpenAI openai/math
d8a83e95f278 + Tariolle arXiv:2612.26449.
"""
import argparse, hashlib, os, sys, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import assembly_apply as base  # noqa: E402  (hunks/field list, no side effects)

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TARGET = ROOT / "h2_spectral_bridge_full.lean"
STEP = "4"
PRESENT_ONCE = [
    "import h2_y_mod4_eq2_kill\n",
    "theorem closed_mod4_of_rawSol",
    "GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible",
    "  · exact closed_mod4_of_rawSol s hmod4\n",
]
ABSENT = ["H.closed_mod4", "\n  closed_mod4 :"]
UNTOUCHED = [  # steps 6/7 done surface survives verbatim
    "theorem prime_factor_of_rawSol",
    "rcases prime_factor_of_rawSol s p hp hpN with h | h <;> omega\n",
    "theorem exists_prime_two_mod_three (n : ℕ)",
    "theorem not_mod12_four (s : RawSol) :\n",
    "    exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)\n",
    "  have hne4 : s.y % 12 ≠ 4 := not_mod12_four s\n",
]
# Remaining 7 fields after step 4: the actual debts, must all survive.
REMAINING_FIELDS = ["hg", "closed_small_assembly", "pronic_large_t",
                    "closed_small_t", "curve_A", "curve_B", "curve_B_small"]


def transform(text):
    """Pure step-4 transform; raises SystemExit (no write) on any drift.

    Guard order: already-applied marker first (exact refusal reason),
    then step-6/7 preconditions, then field count -- a re-apply on the
    7-field bridge must report 'already applied', not a count error.
    """
    if base.APPLIED[STEP] in text:
        raise SystemExit(f"STOP step {STEP} already applied; no write")
    for prev in ("6", "7"):
        if base.APPLIED[prev] not in text:
            raise SystemExit(f"STOP step {prev} not applied (precondition); no write")
    before = base.field_count(text)
    if before != 8:
        raise SystemExit(f"STOP pre-state fields={before}, want 8; no write")
    out = base.apply_step(text, STEP)  # marker + per-hunk count asserts
    after = base.field_count(out)
    if after != 7:
        raise SystemExit(f"STOP field count {before}->{after}, want 8->7; no write")
    for s in PRESENT_ONCE:
        if out.count(s) != 1:
            raise SystemExit(f"STOP postcondition count {out.count(s)} != 1: {s!r}; no write")
    for s in ABSENT:
        if s in out:
            raise SystemExit(f"STOP postcondition still present: {s!r}; no write")
    for s in UNTOUCHED:
        if out.count(s) != text.count(s) or s not in out:
            raise SystemExit(f"STOP step-6/7 surface altered: {s!r}; no write")
    for f in REMAINING_FIELDS:
        if out.count(f"\n  {f} :") != 1:
            raise SystemExit(f"STOP remaining field {f} count != 1; no write")
    return out


def run(target, do_apply):
    text = target.read_text()
    in_sha = hashlib.sha256(text.encode()).hexdigest()
    out = transform(text)
    out_sha = hashlib.sha256(out.encode()).hexdigest()
    if do_apply:
        fd, tmp = tempfile.mkstemp(dir=target.parent, prefix=".step4-", suffix=".tmp")
        try:
            with os.fdopen(fd, "w") as fh:
                fh.write(out)
            os.replace(tmp, target)
        except BaseException:
            if os.path.exists(tmp):
                os.unlink(tmp)
            raise
    print(f"RESULT assembly_step4_apply fields=8->7 apply={int(do_apply)} "
          f"target={target} in_sha256={in_sha} out_sha256={out_sha} lean_checked=0")
    return out


def self_test():
    src = DEFAULT_TARGET.read_text()
    # Synthesize 6+7-applied pre-state in memory/tmp only; bridge untouched.
    pre = src
    for s in ("6", "7"):
        if base.APPLIED[s] not in pre:
            pre = base.apply_step(pre, s)
    assert base.field_count(pre) == 8, base.field_count(pre)
    with tempfile.TemporaryDirectory() as d:
        t = Path(d) / "bridge.lean"; t.write_text(pre)
        dry = run(t, False); assert t.read_text() == pre, "dry-run wrote"
        applied = run(t, True)
        assert applied == dry and t.read_text() == applied
        # Cross-check against the general generator's step 4 (same hunks).
        assert applied == base.apply_step(pre, STEP)
        assert base.field_count(applied) == 7
        # Mutation 1: re-apply refused with exact reason, file unchanged.
        try:
            run(t, True); raise AssertionError("re-apply not refused")
        except SystemExit as e:
            assert "already applied" in str(e), e
        assert t.read_text() == applied
        # Mutation 2: anchor drift refused, no write.
        drift = pre.replace("H.closed_mod4", "H.closed_mod4_drift", 1)
        assert drift != pre; t.write_text(drift)
        try:
            run(t, True); raise AssertionError("drift not refused")
        except SystemExit as e:
            assert "anchor count 0" in str(e), e
        assert t.read_text() == drift
        # Mutation 3: steps 6/7 not applied (original 10-field bridge).
        if base.APPLIED["6"] not in src:
            t.write_text(src)
            try:
                transform(src); raise AssertionError("pre-step6/7 not refused")
            except SystemExit as e:
                assert "step 6 not applied" in str(e), e
            assert t.read_text() == src
        # Mutation 4: 8-field count but step-7 marker stripped.
        stripped = pre.replace(base.APPLIED["7"], "theorem exists_prime_drift", 1)
        assert stripped != pre and base.field_count(stripped) == 8
        try:
            transform(stripped); raise AssertionError("pre-step7 not refused")
        except SystemExit as e:
            assert "step 7 not applied" in str(e), e
    print("RESULT assembly_step4_apply self_test=1 fields=8->7 "
          "mutations_refused=4 dry_run_clean=1")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", type=Path, default=DEFAULT_TARGET)
    ap.add_argument("--apply", action="store_true",
                    help="write atomically (default: dry-run)")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        self_test(); return
    run(a.target, a.apply)


if __name__ == "__main__":
    main()
