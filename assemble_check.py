import sys
out, target, *deps = sys.argv[1:]
parts = ["import Mathlib\n"]
for p in deps:
    lines = [l for l in open(p) if not l.startswith("import ") and not l.startswith("#print axioms")]
    parts.append(f"-- === DEP: {p} ===\n" + "".join(lines) + "\n")
lines = [l for l in open(target) if not l.startswith("import ")]
parts.append(f"-- === TARGET: {target} ===\n" + "".join(lines))
open(out, "w").write("".join(parts))
