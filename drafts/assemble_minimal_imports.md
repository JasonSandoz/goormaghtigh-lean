# assemble_check.py — minimal-imports redesign (PROPOSAL, not applied)

## Current behaviour (read 2026-12-18)

`assemble_check.py out target dep...` (11 lines):

1. Emits `import Mathlib` as the sole header.
2. For each dep, strips lines starting `import ` and `#print axioms`,
   concatenates body under a `-- === DEP ===` banner.
3. For target, strips `import ` lines only (keeps `#print axioms`),
   concatenates under `-- === TARGET ===`.

Problems under the minimal-imports rule:

- Wholesale `import Mathlib` makes every assembled check pay full
  Mathlib load (~minutes / GBs of oleans) even when the union of the
  files' real needs is a dozen modules. This negates the per-file
  import minimization for exactly the files checked via assembly.
- Stripping dep imports silently discards the now-curated per-file
  minimal import lists; nothing records what the assembly actually
  needed, so regressions (a dep gaining a new symbol) surface as
  mysterious unknown-identifier errors only fixed by Mathlib-all.
- Repo-internal imports (`import bgk2`, `import «bgk1-jay»`,
  `import h2_trackB_engine`, …) are stripped too, which is correct
  for concatenation *only if* those files are passed as deps; if a
  repo import is not in the dep list the script currently succeeds
  silently and the check fails downstream with unknown identifiers.

## Proposed design: union of per-file minimal imports

Keep the CLI and concatenation semantics identical; change only the
header construction and add validation:

1. **Parse imports** from target + each dep: lines matching
   `^(public |private )?import (.+)$` before the first non-import,
   non-comment line. (Current files: plain `import` at top; adapter
   excluded from assembly. Handle `«quoted»` module names.)
2. **Classify** each imported module:
   - `Mathlib.*` / `Batteries.*` / `Lean.*` / `Std.*` → external:
     collect into the header union.
   - Anything else → repo-internal: it must correspond to a dep file
     passed on the command line (module name = file stem, with
     `«bgk1-jay»` ↔ `bgk1-jay.lean`). If missing, **fail fast** with
     the list of missing deps instead of emitting a broken assembly.
     If present, strip as today (body is concatenated).
   - Known external non-Mathlib roots (e.g. `OMAReductions.*`,
     `OAI.*`, `FormalConjectures.*`) → external, keep in header;
     maintain an explicit allowlist constant at top of script so new
     roots are a deliberate decision, not silent.
3. **Header** = sorted, deduplicated union of external imports, one
   `import X` per line. No `import Mathlib`, no `Mathlib.Tactic`
   wholesale (per rule). If the union is empty, emit no header.
   Optional `--mathlib-all` flag reproducing legacy behaviour for
   debugging unknown-identifier failures (bisect: if legacy passes
   and union fails, a per-file import list is incomplete — fix the
   file, not the script).
4. **Body handling unchanged**: strip import lines and dep
   `#print axioms`; keep target `#print axioms`. Also strip a
   leading `module` line if present (module-system files cannot be
   concatenated verbatim; warn loudly if seen — currently none in
   the assembled set).
5. **Provenance comment** in output header: list source files and
   the import union count, e.g.
   `-- assembled by assemble_check.py: target + N deps, M imports`.
   Makes check logs self-describing and import regressions visible
   in diffs of generated files.
6. **Determinism**: sort imports; preserve dep order as given
   (concatenation order is semantic). No timestamps in output.

## Draft implementation (for review; do not apply yet)

```python
import re, sys
from pathlib import Path

EXTERNAL_ROOTS = {"Mathlib", "Batteries", "Lean", "Std",
                  "OMAReductions", "OAI", "FormalConjectures"}
IMPORT_RE = re.compile(r'^(?:public |private )?import\s+(\S+)\s*$')

def split_imports(path):
    imports, body = [], []
    for line in open(path):
        m = IMPORT_RE.match(line.rstrip("\n"))
        if m:
            imports.append(m.group(1).strip("«»"))
        elif line.startswith("module") and not body:
            print(f"warning: {path} uses module system; "
                  "concatenation may not be valid", file=sys.stderr)
        else:
            body.append(line)
    return imports, body

def main(argv):
    mathlib_all = "--mathlib-all" in argv
    argv = [a for a in argv if a != "--mathlib-all"]
    out, target, *deps = argv[1:]
    files = deps + [target]
    dep_stems = {Path(d).stem for d in deps}
    external, missing = set(), set()
    bodies = []
    for i, p in enumerate(files):
        imports, body = split_imports(p)
        for mod in imports:
            root = mod.split(".")[0]
            if root in EXTERNAL_ROOTS:
                external.add(mod)
            elif mod not in dep_stems and Path(p).stem != mod:
                missing.add(f"{mod} (imported by {p})")
        if i < len(deps):  # dep: drop #print axioms
            body = [l for l in body if not l.startswith("#print axioms")]
        banner = "DEP" if i < len(deps) else "TARGET"
        bodies.append(f"-- === {banner}: {p} ===\n" + "".join(body) + "\n")
    if missing:
        sys.exit("missing repo deps:\n  " + "\n  ".join(sorted(missing)))
    if mathlib_all:
        header = "import Mathlib\n"
    else:
        header = "".join(f"import {m}\n" for m in sorted(external))
    prov = (f"-- assembled: {target} + {len(deps)} deps, "
            f"{len(external)} external imports\n")
    open(out, "w").write(prov + header + "\n" + "".join(bodies))

if __name__ == "__main__":
    main(sys.argv)
```

## Risks / open questions for orchestrator

- **Transitive-only symbols**: a file may use a symbol available only
  transitively through another dep's imports; union-of-imports still
  covers it (the other dep's imports are in the union), so assembly
  can pass while the file alone fails. Per-file standalone checks
  remain the real minimality test; assembly union is a speed fix,
  not a correctness proof for individual lists.
- **`open` / notation / attributes** in deps leak into target under
  concatenation (pre-existing behaviour, unchanged).
- **Duplicate declarations** across deps: unchanged, still an error.
- Quoted module names with dots/dashes (`«bgk1-jay»`): stem matching
  above handles current cases; nested paths (`lab/tree/R1.H2.R2`)
  are not assembled this way today.
- Expected saving: header load drops from full Mathlib to the union
  (typically 5–25 modules); assembled checks should approach
  standalone-file check times. Verify on one known assembly
  (serialized) before rolling out; keep `--mathlib-all` fallback
  for one transition period, then delete.
