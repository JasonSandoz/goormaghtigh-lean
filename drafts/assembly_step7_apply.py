#!/usr/bin/env python3
"""Apply ONLY BridgeInputs step 7 (exists_prime_two_mod_three).

Step 7 of drafts/assembly_fields_6_7_4.patch.txt, via count-asserted
hunks in drafts/assembly_apply.py (single source of truth). Wrapper so
main dispatches step 7 alone, after step 6 Lean check, no path to step 4.

Pre-state: step 6 applied (prime_factor_of_rawSol present), fields=9.
Step 7: import Mathlib.Data.Nat.Factorization.Induction; inline
exists_prime_two_mod_three after prime_factor_of_rawSol (Nat.recOnMul);
delete BridgeInputs field (9->8); drop H binder from not_mod12_four and
rewrite both use sites. Step 4 closed_mod4 untouched (asserted).

Dry-run default; --apply atomic tmp+replace. Marker/anchor/field drift
aborts no write. No Lean/git/heavy run here.
Usage:
  python3 drafts/assembly_step7_apply.py [--target PATH] [--apply]
  python3 drafts/assembly_step7_apply.py --self-test
Acceptance (main): bridge Lean check OAI venue EXIT:0+sha, axioms subset
{propext,Classical.choice,Quot.sound}, fields=8, then step 4.
Ceiling: wiring only, zero math debt; H2 open, nothing uploadable.
Credit: Gemini (Google) Neon High; spectral OpenAI openai/math
d8a83e95f278 + Tariolle arXiv:2612.26449.
"""
import argparse, hashlib, os, sys, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import assembly_apply as base

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TARGET = ROOT / "h2_spectral_bridge_full.lean"
STEP = "7"
PRESENT_ONCE = [
    "import Mathlib.Data.Nat.Factorization.Induction\n",
    "theorem exists_prime_two_mod_three (n : ℕ)",
    "theorem not_mod12_four (s : RawSol) :\n",
    "    exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)\n",
    "  have hne4 : s.y % 12 ≠ 4 := not_mod12_four s\n",
]
ABSENT = ["H.exists_prime_two_mod_three", "\n  exists_prime_two_mod_three :",
          "not_mod12_four H s", "theorem not_mod12_four (H : BridgeInputs)"]
UNTOUCHED = [  # step 6 done + step 4 debt survive verbatim
    "theorem prime_factor_of_rawSol",
    "rcases prime_factor_of_rawSol s p hp hpN with h | h <;> omega\n",
    "\n  closed_mod4 :",
    "H.closed_mod4 s hmod4",
]

def transform(text):
    if base.APPLIED[STEP] in text:
        raise SystemExit(f"STOP step {STEP} already applied; no write")
    if base.APPLIED["6"] not in text:
        raise SystemExit("STOP step 6 not applied (precondition); no write")
    before = base.field_count(text)
    if before != 9:
        raise SystemExit(f"STOP pre-state fields={before}, want 9; no write")
    out = base.apply_step(text, STEP)
    after = base.field_count(out)
    if after != 8:
        raise SystemExit(f"STOP field count {before}->{after}, want 9->8; no write")
    for s in PRESENT_ONCE:
        if out.count(s) != 1:
            raise SystemExit(f"STOP postcondition count {out.count(s)} != 1: {s!r}; no write")
    for s in ABSENT:
        if s in out:
            raise SystemExit(f"STOP postcondition still present: {s!r}; no write")
    for s in UNTOUCHED:
        if out.count(s) != text.count(s) or s not in out:
            raise SystemExit(f"STOP step-6/4 surface altered: {s!r}; no write")
    return out

def run(target, do_apply):
    text = target.read_text()
    in_sha = hashlib.sha256(text.encode()).hexdigest()
    out = transform(text)
    out_sha = hashlib.sha256(out.encode()).hexdigest()
    if do_apply:
        fd, tmp = tempfile.mkstemp(dir=target.parent, prefix=".step7-", suffix=".tmp")
        try:
            with os.fdopen(fd, "w") as fh:
                fh.write(out)
            os.replace(tmp, target)
        except BaseException:
            if os.path.exists(tmp):
                os.unlink(tmp)
            raise
    print(f"RESULT assembly_step7_apply fields=9->8 apply={int(do_apply)} "
          f"target={target} in_sha256={in_sha} out_sha256={out_sha} lean_checked=0")
    return out

def self_test():
    src = DEFAULT_TARGET.read_text()
    # Synthesize step-6-applied pre-state in memory/tmp only; bridge untouched.
    pre = base.apply_step(src, "6") if base.APPLIED["6"] not in src else src
    assert base.field_count(pre) == 9
    with tempfile.TemporaryDirectory() as d:
        t = Path(d) / "bridge.lean"; t.write_text(pre)
        dry = run(t, False); assert t.read_text() == pre, "dry-run wrote"
        applied = run(t, True)
        assert applied == dry and t.read_text() == applied
        assert applied == base.apply_step(pre, STEP)
        try:
            run(t, True); raise AssertionError("re-apply not refused")
        except SystemExit as e:
            assert "already applied" in str(e), e
        assert t.read_text() == applied
        drift = pre.replace("H.exists_prime_two_mod_three", "H.exists_prime_drift", 1)
        assert drift != pre; t.write_text(drift)
        try:
            run(t, True); raise AssertionError("drift not refused")
        except SystemExit as e:
            assert "anchor count 0" in str(e), e
        assert t.read_text() == drift
        # Wrong pre-state: step 6 not applied (original 10-field bridge).
        if base.APPLIED["6"] not in src:
            t.write_text(src)
            try:
                transform(src); raise AssertionError("pre-step6 not refused")
            except SystemExit as e:
                assert "step 6 not applied" in str(e), e
            assert t.read_text() == src
    print("RESULT assembly_step7_apply self_test=1 fields=9->8 "
          "mutations_refused=3 dry_run_clean=1")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", type=Path, default=DEFAULT_TARGET)
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        self_test(); return
    run(a.target, a.apply)

if __name__ == "__main__":
    main()
