#!/usr/bin/env python3
"""crack104e: static lint of drafts/PoitouLinkage.lean + drafts/PoitouLogSound.lean.

No Lean run (serialized main only). Checks, per file:
  1. imports: no wholesale `import Mathlib`, no duplicates, every
     Mathlib.* / drafts.* import resolves to a .lean file in the pin
     (~/workspace/mathlib4) resp. this repo;
  2. only-needed heuristic: each Mathlib import has a curated symbol
     hint that must occur in the (comment-stripped) body, else WARN
     (may still be needed for instances/notation -- human judgement);
  3. banned: sorry / admit / axiom decl / native_decide / sorryAx,
     and #-commands, in comment-stripped code, with line refs;
  4. declaration counts: theorem/lemma (incl. private), def, structure;
  5. tactic-provider gaps: curated tactic -> provider module map;
     FAIL if provider absent from the transitive import closure over
     the pin, WARN if present only transitively (no direct import).
Exit 1 iff any FAIL. WARNs do not fail.
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
MATHLIB = Path.home() / "workspace" / "mathlib4"
TARGETS = [REPO / "drafts" / "PoitouLinkage.lean",
           REPO / "drafts" / "PoitouLogSound.lean"]

# import -> regexes for symbols that justify it (body, comments stripped)
SYMBOL_HINTS = {
    "Mathlib.Algebra.Group.Subgroup.Basic": [r"\bAddSubgroup\b"],
    "Mathlib.Analysis.SpecialFunctions.Log.Basic": [r"Real\.log\b"],
    "Mathlib.Analysis.SpecialFunctions.Log.Deriv":
        [r"hasSum_log_sub_log_of_abs_lt_one"],
    "Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic":
        [r"Real\.(sinh|cosh)\b"],
    "Mathlib.LinearAlgebra.Dimension.Finrank": [r"Module\.finrank\b"],
    "Mathlib.MeasureTheory.Integral.SetIntegral": [r"∫[^=\n]*\bin\b"],
    "Mathlib.MeasureTheory.Measure.Lebesgue.Basic": [r"\bvolume\b"],
    "Mathlib.NumberTheory.Harmonic.EulerMascheroni":
        [r"eulerMascheroniConstant"],
    "Mathlib.NumberTheory.NumberField.Embeddings": [r"nrRealPlaces"],
    "Mathlib.RingTheory.Ideal.Basic": [r"\bIdeal\b"],
    "Mathlib.Tactic.Linarith": [r"\b(linarith|nlinarith)\b"],
    "Mathlib.Tactic.FieldSimp": [r"\bfield_simp\b"],
    "Mathlib.Topology.Algebra.InfiniteSum.NatInt":
        [r"sum_add_tsum_nat_add"],
    "Mathlib.Topology.Algebra.InfiniteSum.Order":
        [r"\btsum_nonneg\b", r"tsum_le_tsum"],
}

# tactic -> provider module (None = Lean core / Batteries.Tactic.Init,
# available with any Mathlib import; not a gap)
TACTIC_PROVIDERS = {
    "linarith": "Mathlib.Tactic.Linarith",
    "nlinarith": "Mathlib.Tactic.Linarith",
    "norm_num": "Mathlib.Tactic.NormNum",
    "positivity": "Mathlib.Tactic.Positivity",
    "ring": "Mathlib.Tactic.Ring",
    "field_simp": "Mathlib.Tactic.FieldSimp",
    "split_ifs": "Mathlib.Tactic.SplitIfs",
    "convert": "Mathlib.Tactic.Convert",
    "push_neg": "Mathlib.Tactic.Push",
    "by_contra": None, "obtain": None, "exact_mod_cast": None,
    "push_cast": None, "omega": None, "simp": None, "rw": None,
    "intro": None, "unfold": None, "dsimp": None, "congr": None,
    "ext": None, "calc": None, "induction": None, "exfalso": None,
}

IMPORT_RE = re.compile(r"^(?:public\s+)?import\s+([\w.]+)\s*$", re.M)


def strip_comments(src: str) -> str:
    """Blank out /- -/ (nested, incl. /-- doc) and -- comments,
    preserving newlines so line numbers stay true."""
    out, i, n, depth = [], 0, len(src), 0
    while i < n:
        two = src[i:i + 2]
        if depth == 0 and two == "--":
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif two == "/-":
            depth += 1; out.append("  "); i += 2
        elif depth and two == "-/":
            depth -= 1; out.append("  "); i += 2
        else:
            out.append(src[i] if depth == 0 or src[i] == "\n" else " ")
            i += 1
    return "".join(out)


def resolve(mod: str):
    """Module name -> Path in pin/repo, or None if external/missing."""
    if mod == "Mathlib":
        p = MATHLIB / "Mathlib.lean"
    elif mod.startswith("Mathlib."):
        p = MATHLIB / (mod.replace(".", "/") + ".lean")
    elif mod.startswith("drafts."):
        p = REPO / (mod.replace(".", "/") + ".lean")
    else:
        return None  # Batteries/Lean/Qq/... external, not checked
    return p if p.is_file() else False  # False = claimed but missing


def closure(direct):
    """Transitive import closure over resolvable modules."""
    seen, stack = set(), list(direct)
    while stack:
        mod = stack.pop()
        if mod in seen:
            continue
        seen.add(mod)
        p = resolve(mod)
        if isinstance(p, Path):
            stack += IMPORT_RE.findall(
                p.read_text(errors="replace")[:20000])
    return seen


def lint(path: Path):
    fails = warns = 0
    src = path.read_text()
    code = strip_comments(src)
    lines = code.splitlines()
    print(f"\n== {path.relative_to(REPO)} ({len(lines)} lines) ==")

    def report(status, msg):
        nonlocal fails, warns
        if status == "FAIL":
            fails += 1
        elif status == "WARN":
            warns += 1
        print(f"[{status}] {msg}")

    imports = [(m.group(1), code[:m.start()].count("\n") + 1)
               for m in IMPORT_RE.finditer(code)]
    body = "\n".join(l for l in lines if not IMPORT_RE.match(l))

    # 1. imports resolve / wholesale / duplicates
    seen = set()
    for mod, ln in imports:
        if mod in seen:
            report("FAIL", f"L{ln} duplicate import {mod}")
        seen.add(mod)
        if mod == "Mathlib":
            report("FAIL", f"L{ln} wholesale `import Mathlib` "
                           "(only-needed rule)")
        r = resolve(mod)
        if r is False:
            report("FAIL", f"L{ln} import {mod}: NO such file in pin "
                           f"({MATHLIB}/{mod.replace('.', '/')}.lean)")
        elif r is None:
            report("WARN", f"L{ln} import {mod}: external, unresolved")
        else:
            report("PASS", f"L{ln} import {mod} exists")
    # 2. only-needed symbol hints
    for mod, ln in imports:
        if not mod.startswith("Mathlib."):
            continue
        hints = SYMBOL_HINTS.get(mod)
        if hints is None:
            report("WARN", f"L{ln} {mod}: no symbol hint curated, "
                           "only-needed unverified")
        elif any(re.search(h, body) for h in hints):
            report("PASS", f"L{ln} {mod}: hint symbol used in body")
        else:
            report("WARN", f"L{ln} {mod}: hint {hints} absent from body "
                           "(instance/notation-only or unused?)")
    # 3. banned tokens / #-commands (comment-stripped)
    for name, pat in [("sorry", r"\bsorry\b"), ("admit", r"\badmit\b"),
                      ("sorryAx", r"\bsorryAx\b"),
                      ("native_decide", r"\bnative_decide\b"),
                      ("axiom-decl", r"^\s*axiom\b")]:
        hits = [i + 1 for i, l in enumerate(lines) if re.search(pat, l)]
        report("FAIL" if hits else "PASS",
               f"banned {name}: " + (f"lines {hits}" if hits else "none"))
    hashcmds = [(i + 1, l.strip()[:60]) for i, l in enumerate(lines)
                if re.match(r"\s*#\w", l)]
    report("FAIL" if hashcmds else "PASS",
           "#-commands: " + (str(hashcmds) if hashcmds else "none"))
    # 4. declaration counts
    for kind, pat in [("theorem/lemma",
                       r"^(?:private\s+)?(?:theorem|lemma)\s+(\S+)"),
                      ("def", r"^(?:private\s+)?(?:noncomputable\s+)?"
                              r"def\s+(\S+)"),
                      ("structure", r"^structure\s+(\S+)")]:
        names = [(i + 1, m.group(1)) for i, l in enumerate(lines)
                 if (m := re.match(pat, l))]
        print(f"[INFO] {kind} count={len(names)}: "
              + ", ".join(f"{n}@L{ln}" for ln, n in names))
    true_fields = [i + 1 for i, l in enumerate(lines)
                   if re.search(r":\s*True\s*$", l)]
    if true_fields:
        print(f"[INFO] `: True` placeholder fields at lines {true_fields}")
    # 5. tactic providers vs transitive closure
    clos = closure([m for m, _ in imports])
    print(f"[INFO] transitive import closure: {len(clos)} modules")
    for tac, prov in sorted(TACTIC_PROVIDERS.items()):
        uses = [i + 1 for i, l in enumerate(lines)
                if re.search(rf"\b{re.escape(tac)}\b", l)]
        if not uses:
            continue
        if prov is None:
            report("PASS", f"tactic {tac} x{len(uses)} first L{uses[0]}: "
                           "core/Batteries, no provider import needed")
        elif prov in seen:
            report("PASS", f"tactic {tac} x{len(uses)} first L{uses[0]}: "
                           f"provider {prov} directly imported")
        elif prov in clos:
            report("WARN", f"tactic {tac} x{len(uses)} first L{uses[0]}: "
                           f"provider {prov} only TRANSITIVE "
                           "(no direct import; fragile)")
        else:
            report("FAIL", f"tactic {tac} x{len(uses)} first L{uses[0]}: "
                           f"provider {prov} NOT in import closure (gap)")
    print(f"-- {path.name}: FAIL={fails} WARN={warns}")
    return fails, warns


def main():
    tf = tw = 0
    for t in TARGETS:
        if not t.is_file():
            print(f"[FAIL] missing target {t}"); tf += 1; continue
        f, w = lint(t); tf += f; tw += w
    print(f"\nRESULT: {'FAIL' if tf else 'PASS'} "
          f"(fails={tf} warns={tw}, {len(TARGETS)} files, no Lean run)")
    return 1 if tf else 0


if __name__ == "__main__":
    sys.exit(main())
