#!/usr/bin/env python3
"""LTS (Left to Solve) submission lint: pure text analysis, no Lean.

Rules (agents.md / drafts/lts_lint_audit.md, drafts/lts_import_lint.md):
single self-contained file; imports only parent OMAReductions.* (or
FormalConjectures.* statement module for a root file) plus specific
Mathlib.* modules; no wholesale `import Mathlib`, no repo-local or
external-repo (OAI.*) imports; forbidden textually, comments included:
sorry, admit, axiom, native_decide, macro, syntax, elab, attribute;
zero line-initial #-commands; zero double-quote characters; zero @[
attribute syntax until the lint definition is confirmed. Reduction
shape: 2-4 leaf defs H1..Hk : Prop and one theorem main mentioning
each leaf. Budget warnings: >1500 lines, >100 decide uses.

This linter does NOT check elaboration, axioms, or the submission pin;
those need a serialized Lean check plus a scratch #print axioms file.

Usage:
  python3 drafts/lts_lint.py FILE... [--id LTS_ID] [--parent MODULE]
      [--kind reduction|proof|any] [--strict] [--json]
  python3 drafts/lts_lint.py --self-test

Exit: 0 all PASS (warnings allowed unless --strict), 1 any FAIL,
2 usage/IO error. Final line is a RESULT summary; missing RESULT in a
slot log means the lint did not run, whatever the exit code says.
"""
import argparse
import json
import re
import sys
from pathlib import Path

FORBIDDEN = ["sorry", "admit", "axiom", "native_decide",
             "macro", "syntax", "elab", "attribute"]
TOKEN_RE = {t: re.compile(r"\b" + t + r"\b") for t in FORBIDDEN}
IMPORT_RE = re.compile(r"^(public\s+|private\s+)?import\s+([A-Za-z0-9_.]+)\s*$")
MODULE_RE = re.compile(r"^\s*module\s*$")
LEAF_RE = re.compile(r"^def\s+(H[0-9]+)\s*:\s*Prop\b")
MAIN_RE = re.compile(r"^theorem\s+(main|OMA\.solution)\b")
NAMESPACE_RE = re.compile(r"^namespace\s+(\S+)\s*$")
DECIDE_RE = re.compile(r"\bdecide\b")
DECIDE_KERNEL_RE = re.compile(r"\bdecide\s*\+kernel\b")

LINE_WARN = 1500
DECIDE_WARN = 100
LONG_LINE_WARN = 200


class Report:
    def __init__(self, path):
        self.path = str(path)
        self.fails = []   # (check, detail)
        self.warns = []
        self.stats = {}

    def fail(self, check, detail):
        self.fails.append((check, detail))

    def warn(self, check, detail):
        self.warns.append((check, detail))

    @property
    def ok(self):
        return not self.fails


def lint_text(text, path, lts_id=None, parent=None, kind="any"):
    rep = Report(path)
    lines = text.splitlines()
    rep.stats = {
        "lines": len(lines),
        "bytes": len(text.encode("utf-8")),
        "decide": len(DECIDE_RE.findall(text)),
        "decide_kernel": len(DECIDE_KERNEL_RE.findall(text)),
        "longest_line": max((len(l) for l in lines), default=0),
    }

    # a. filename / identity
    name = Path(path).name
    if not name.endswith(".lean"):
        rep.fail("filename", f"{name} is not a .lean file")
    if lts_id and name != lts_id + ".lean":
        rep.fail("filename", f"{name} != {lts_id}.lean")

    # b. imports
    imports = []
    for i, line in enumerate(lines, 1):
        if MODULE_RE.match(line):
            rep.fail("imports", f"line {i}: module header not confirmed LTS-legal")
        m = IMPORT_RE.match(line)
        if not m:
            continue
        mod = m.group(2)
        imports.append(mod)
        if m.group(1):
            rep.fail("imports", f"line {i}: {m.group(1).strip()} import not confirmed LTS-legal")
        if mod == "Mathlib":
            rep.fail("imports", f"line {i}: wholesale import Mathlib (budget + minimal-imports)")
        elif mod.startswith("Mathlib."):
            pass
        elif mod.startswith("OMAReductions."):
            if parent and mod != parent:
                rep.fail("imports", f"line {i}: OMAReductions import {mod} != parent {parent}")
        elif mod.startswith("FormalConjectures."):
            rep.warn("imports", f"line {i}: FormalConjectures import {mod} (root files only)")
        else:
            rep.fail("imports", f"line {i}: non-allowlisted import {mod} "
                                "(repo-local/external imports must be inlined or left as leaves)")
    rep.stats["imports"] = imports
    if parent and parent not in imports:
        rep.warn("imports", f"parent module {parent} not imported")

    # c. forbidden tokens, textual, comments included
    for tok in FORBIDDEN:
        hits = [i for i, l in enumerate(lines, 1) if TOKEN_RE[tok].search(l)]
        rep.stats[tok] = len(hits)
        if hits:
            rep.fail("tokens", f"{tok}: {len(hits)} hit(s), lines {hits[:10]}"
                               " (comments count; reword, do not name tokens)")
    hash_lines = [i for i, l in enumerate(lines, 1) if l.startswith("#")]
    rep.stats["hash_cmd"] = len(hash_lines)
    if hash_lines:
        rep.fail("tokens", f"line-initial #-commands at {hash_lines[:10]}"
                           " (axiom checks belong in a scratch file)")
    dquotes = text.count('"')
    rep.stats["dquote"] = dquotes
    if dquotes:
        dl = [i for i, l in enumerate(lines, 1) if '"' in l]
        rep.fail("tokens", f"double-quote chars: {dquotes}, lines {dl[:10]}")
    at_bracket = [i for i, l in enumerate(lines, 1) if "@[" in l]
    rep.stats["at_bracket"] = len(at_bracket)
    if at_bracket:
        rep.fail("tokens", f"@[ attribute syntax at {at_bracket[:10]}"
                           " (status unconfirmed; keep out of submission files)")

    # d. shape (reduction / proof); kind=any reports only
    leaves = [m.group(1) for l in lines if (m := LEAF_RE.match(l))]
    mains = [i for i, l in enumerate(lines, 1) if MAIN_RE.match(l)]
    namespaces = [m.group(1) for l in lines if (m := NAMESPACE_RE.match(l))]
    rep.stats["leaves"] = leaves
    rep.stats["mains"] = mains
    rep.stats["namespaces"] = namespaces
    if kind == "reduction":
        if not (2 <= len(leaves) <= 4):
            rep.fail("shape", f"leaf defs {leaves}: need 2-4 (H1..Hk : Prop)")
        if len(set(leaves)) != len(leaves):
            rep.fail("shape", f"duplicate leaf defs {leaves}")
        if len(mains) != 1:
            rep.fail("shape", f"theorem main count {len(mains)} != 1")
        else:
            stmt = "\n".join(lines[mains[0] - 1:mains[0] + 5])
            for leaf in leaves:
                if not re.search(r"\b" + leaf + r"\b", stmt):
                    rep.fail("shape", f"main statement does not mention {leaf}")
    elif kind == "proof":
        if len(mains) != 1:
            rep.fail("shape", f"theorem main/OMA.solution count {len(mains)} != 1")
    if lts_id and namespaces and lts_id not in namespaces:
        rep.warn("shape", f"namespaces {namespaces} do not include id {lts_id}")

    # e. budget warnings
    if rep.stats["lines"] > LINE_WARN:
        rep.warn("budget", f"{rep.stats['lines']} lines > {LINE_WARN}: "
                           "needs measured 30min/7GB argument at submission pin")
    if rep.stats["decide"] > DECIDE_WARN:
        rep.warn("budget", f"decide uses {rep.stats['decide']} > {DECIDE_WARN}: "
                           "kernel decide cost lands in CI envelope; time it as one file")
    if rep.stats["longest_line"] > LONG_LINE_WARN:
        rep.warn("budget", f"longest line {rep.stats['longest_line']} chars")

    # f. credits header
    if "Gemini" not in text:
        rep.warn("credits", "no Gemini (Google) Neon High credit in header")
    if "JasonSandoz" not in text:
        rep.warn("credits", "no JasonSandoz credit in header")
    return rep


def print_report(rep):
    print(f"== {rep.path}")
    s = rep.stats
    print(f"   lines={s['lines']} bytes={s['bytes']} imports={len(s['imports'])} "
          f"decide={s['decide']} decide+kernel={s['decide_kernel']} "
          f"leaves={s['leaves']} mains={s['mains']}")
    for check, detail in rep.fails:
        print(f"   FAIL {check}: {detail}")
    for check, detail in rep.warns:
        print(f"   WARN {check}: {detail}")
    print(f"   {'PASS' if rep.ok else 'FAIL'}"
          f" ({len(rep.fails)} fail, {len(rep.warns)} warn)")


CLEAN = """import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1
import Mathlib.Tactic.NormNum

/- Credits: JasonSandoz; Gemini (Google) Neon High theorem guidance. -/
namespace Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3

def H1 : Prop := True

def H2 : Prop := True

theorem main : H1 -> H2 -> True := fun _ _ => trivial

end Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3
"""

DIRTY = """import Mathlib
import OAI.NumberTheory.Beal.Cyclic.Global
import h2_free_kills

/- no sorry here, honest -/
#print axioms main
@[simp] theorem main : True := by native_decide
def s : String := "x"
"""


def self_test():
    checks = []
    clean = lint_text(CLEAN, "Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean",
                      lts_id="Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3",
                      parent="OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1",
                      kind="reduction")
    checks.append(("clean_passes", clean.ok and not clean.warns))
    dirty = lint_text(DIRTY, "dirty.lean", kind="any")
    fail_text = " ".join(d for _, d in dirty.fails)
    for needle in ["wholesale", "OAI", "h2_free_kills", "sorry",
                   "#-commands", "@[", "native_decide", "double-quote"]:
        checks.append((f"dirty_flags_{needle}", needle in fail_text))
    one_leaf = lint_text(CLEAN.replace("def H2 : Prop := True\n", ""),
                         "x.lean", kind="reduction")
    checks.append(("one_leaf_fails", not one_leaf.ok))
    wrong_name = lint_text(CLEAN, "other.lean",
                           lts_id="Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3")
    checks.append(("wrong_filename_fails", not wrong_name.ok))
    failed = [n for n, ok in checks if not ok]
    for n, ok in checks:
        print(f"self_test {n}={'pass' if ok else 'FAIL'}")
    print(f"RESULT lts_lint self_test={'pass' if not failed else 'FAIL'} "
          f"tests={len(checks)} failed={len(failed)}")
    return 0 if not failed else 1


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("files", nargs="*", help="candidate .lean files")
    ap.add_argument("--id", dest="lts_id", help="expected LTS id (filename stem)")
    ap.add_argument("--parent", help="expected parent OMAReductions module")
    ap.add_argument("--kind", choices=["reduction", "proof", "any"], default="any")
    ap.add_argument("--strict", action="store_true", help="warnings fail")
    ap.add_argument("--json", action="store_true", help="JSON report")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if not args.files:
        ap.error("no files given (or use --self-test)")

    reports = []
    for f in args.files:
        try:
            text = Path(f).read_text(encoding="utf-8")
        except OSError as e:
            print(f"RESULT lts_lint pass=0 io_error={f}: {e}")
            return 2
        reports.append(lint_text(text, f, args.lts_id, args.parent, args.kind))

    if args.json:
        print(json.dumps([{
            "path": r.path, "ok": r.ok, "stats": r.stats,
            "fails": r.fails, "warns": r.warns,
        } for r in reports], indent=2))
    else:
        for r in reports:
            print_report(r)
    n_fail = sum(len(r.fails) for r in reports)
    n_warn = sum(len(r.warns) for r in reports)
    passed = n_fail == 0 and not (args.strict and n_warn)
    print(f"RESULT lts_lint pass={1 if passed else 0} files={len(reports)} "
          f"fails={n_fail} warns={n_warn} strict={1 if args.strict else 0} "
          f"kind={args.kind} lean_checked=0")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
