#!/usr/bin/env python3
"""Fail-closed patch generator: add a `test -f` target guard to heavy-slot.

Problem: .github/workflows/heavy-slot.yml dispatches kind/target, then spends
minutes installing Lean/Sage/GP before discovering the target file does not
exist (typo, wrong branch, unpushed artefact).  Worse, some runners then fail
with tool-specific errors that read like math/CAS failures.

Patch: insert, immediately after actions/checkout and before every install
step, a guard step that
  * rejects empty / absolute / parent-escaping targets, and
  * requires `test -f "$TARGET"` (regular file, repo-relative),
exiting 2 with a named message otherwise.  The target reaches the shell via
env:, never by direct ${{ }} interpolation into the script body.

Generator discipline (fail-closed, no partial writes):
  * default mode is dry-run: print unified diff, write nothing;
  * --apply writes atomically (tempfile in same dir + os.replace) only after
    every anchor assertion passes;
  * anchor must occur exactly once; guard marker must be absent (already
    applied => refuse, exit 2); missing workflow => refuse, exit 2;
  * post-patch text is re-asserted (marker once, anchor order, YAML-ish
    indentation of inserted block) before any write;
  * --check reports APPLICABLE / ALREADY_APPLIED / DRIFT without writing.
Acceptance: RESULT line on stdout; missing RESULT = failure.
Ceiling: venue hygiene only.  This pays no math debt, closes no curve/leaf,
and does not make a missing RESULT in a slot log any less a failure.
"""

from __future__ import annotations

import argparse
import difflib
import os
import sys
import tempfile
from pathlib import Path

DEFAULT_WORKFLOW = ".github/workflows/heavy-slot.yml"
MARKER = "Guard target exists (test -f)"
ANCHOR = "      - uses: actions/checkout@v4\n      - name: Machine report\n"
GUARD = """      - uses: actions/checkout@v4
      - name: Guard target exists (test -f)
        env:
          TARGET: ${{ inputs.target }}
        run: |
          case "$TARGET" in
            ""|/*|../*|*/../*|*/..)
              echo "REFUSE target must be a non-empty repo-relative path: '$TARGET'"
              exit 2
              ;;
          esac
          if ! test -f "$TARGET"; then
            echo "REFUSE target file not found on this ref: '$TARGET'"
            echo "head: $(git rev-parse HEAD)"
            exit 2
          fi
          echo "target ok: $TARGET"
      - name: Machine report
"""


class Refuse(Exception):
    pass


def patched_text(text: str) -> str:
    if MARKER in text:
        raise Refuse("guard already present; refusing to patch twice")
    n = text.count(ANCHOR)
    if n != 1:
        raise Refuse(f"anchor count {n} != 1; workflow drifted, refusing")
    if "inputs.target" not in text:
        raise Refuse("workflow has no inputs.target; refusing")
    out = text.replace(ANCHOR, GUARD, 1)
    # Post-assertions before anything is written or emitted as a patch.
    if out.count(MARKER) != 1:
        raise Refuse("post-patch marker count != 1")
    if out.count('test -f "$TARGET"') != 1:
        raise Refuse("post-patch test -f count != 1")
    if not (out.index("actions/checkout") < out.index(MARKER)
            < out.index("Machine report") < out.index("Install Lean")):
        raise Refuse("post-patch step order wrong (guard must precede installs)")
    for line in GUARD.splitlines():
        if line and not line.startswith("      "):
            raise Refuse(f"inserted line mis-indented: {line!r}")
    return out


def load(path: Path) -> str:
    if not path.is_file():
        raise Refuse(f"workflow not found: {path}")
    return path.read_text(encoding="utf-8")


def atomic_write(path: Path, text: str) -> None:
    fd, tmp = tempfile.mkstemp(dir=str(path.parent), prefix=".heavy-slot.", suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(text)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


def self_test() -> int:
    base = (
        "name: heavy-slot\njobs:\n  slot:\n    steps:\n"
        + ANCHOR
        + "        run: date\n"
        + "      - name: Install Lean + Mathlib cache\n"
        + "        run: echo target=${{ inputs.target }}\n"
    )
    cases = []
    out = patched_text(base)
    cases.append(("patch_applies", MARKER in out and 'test -f "$TARGET"' in out))
    for name, bad in [
        ("already_applied_refused", out),
        ("anchor_missing_refused", base.replace("Machine report", "Report")),
        ("anchor_twice_refused", base + ANCHOR),
        ("no_target_input_refused", base.replace("inputs.target", "inputs.kind")),
    ]:
        try:
            patched_text(bad)
            cases.append((name, False))
        except Refuse:
            cases.append((name, True))
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "heavy-slot.yml"
        p.write_text(base, encoding="utf-8")
        atomic_write(p, patched_text(load(p)))
        cases.append(("atomic_apply_roundtrip", MARKER in p.read_text(encoding="utf-8")))
        try:
            load(Path(td) / "absent.yml")
            cases.append(("missing_workflow_refused", False))
        except Refuse:
            cases.append(("missing_workflow_refused", True))
    failed = [name for name, ok in cases if not ok]
    for name, ok in cases:
        print(f"{'PASS' if ok else 'FAIL'} {name}")
    print(f"RESULT workflow_test_f_guard self_test={'pass' if not failed else 'fail'} "
          f"tests={len(cases)} failed={len(failed)}")
    return 0 if not failed else 1


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--workflow", default=DEFAULT_WORKFLOW)
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true", help="write patch atomically")
    mode.add_argument("--check", action="store_true", help="report state, write nothing")
    mode.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)
    if args.self_test:
        return self_test()
    path = Path(args.workflow)
    try:
        text = load(path)
        if args.check:
            state = "ALREADY_APPLIED" if MARKER in text else "APPLICABLE"
            if state == "APPLICABLE":
                patched_text(text)  # raises on drift
            print(f"RESULT workflow_test_f_guard check={state} workflow={path}")
            return 0
        out = patched_text(text)
    except Refuse as exc:
        print(f"REFUSE {exc}", file=sys.stderr)
        print(f"RESULT workflow_test_f_guard refused=1 workflow={path}")
        return 2
    if args.apply:
        atomic_write(path, out)
        print(f"RESULT workflow_test_f_guard applied=1 workflow={path}")
    else:
        sys.stdout.writelines(difflib.unified_diff(
            text.splitlines(keepends=True), out.splitlines(keepends=True),
            fromfile=str(path), tofile=str(path) + " (patched)"))
        print(f"RESULT workflow_test_f_guard dry_run=1 applied=0 workflow={path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
