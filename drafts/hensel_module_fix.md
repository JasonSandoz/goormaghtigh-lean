# hensel_split missing module — exact fix + h2_check.sh extension design

Date: 2026-12-19. Read-only inspection, no Lean run, no patch applied.
Source audit: `drafts/closed_small_assembly_audit.md` §0.3, §5 step 0, §6.

## 1. What is actually broken (verified by grep/Python import scan)

Repo scan: 105 `.lean` files. Non-Mathlib/OAI imports that resolve to
no file: exactly two modules.

- `hensel_split` — imported by 7 files:
  `composite_certs.lean:4`, `composite_helpers.lean:7`,
  `h2_trackB_closed.lean:7`, `h2_trackB_engine.lean:8`,
  `h2_trackB_helpers.lean:10`, `h2_trackB_ruleB.lean:9`,
  `qadic_aligned_jay.lean:13`. No `hensel_split.lean` exists.
  The content exists as `hensel_split_full.lean` (2050 lines,
  `namespace GoormaghtighHensel` :35, `open GoormaghtighQuadBridge`
  :37), but its dependency import is commented out:
  `-- import quad_ideal_bridge (concatenated in check assemblies)`
  (:12). So `hensel_split_full.lean` alone does not check either:
  `QuadElt`/`IdealCert` etc. come from `quad_ideal_bridge.lean`
  (572 lines, `namespace GoormaghtighQuadBridge` :26).
  All 7 importers also import `quad_ideal_bridge` directly, and
  Track B was historically checked only as concatenation
  (`h2_trackB_closed_check.lean`, quad at :16, hensel_full at :580,
  imports stripped). No `.olean` anywhere in repo.
- `bgk3` — imported by `bgk4_jay.lean:4` only; only `bgk3_jay.lean`
  exists. Same disease, outside Track B; lint must report it, fix
  is separate (rename or import-line edit, Jason/main decision).
- False positive to design around: `h2_trackB_check.lean:2620`
  contains the text `import if preferred)` inside a comment.
  A naive `^import` grep flags module `if`. Lint must strip
  comments before parsing imports.

Second trap found in this inspection (not in audit): **`qadic_aligned`
is the wrong module too.** `qadic_aligned.lean` (174 lines) is a
self-declared unchecked SKELETON (:6-11) with
`namespace GoormaghtighQadic` (:44, lowercase d). But its 3 importers
(`composite_certs.lean:5`, `composite_helpers.lean:8`,
`h2_trackB_ruleB.lean:10`) all `open GoormaghtighQAdic` (capital A)
— that namespace is defined in `qadic_aligned_jay.lean:33`
(577 lines, imports small_bases/quad/hensel_split :11-13).
So even after hensel is fixed, those 3 files fail on
`open GoormaghtighQAdic` / missing symbols unless the qadic import
is also fixed. Concatenated check files embed the jay content
(e.g. `h2_trackB_closed_check.lean:3403` opens QAdic), confirming
jay is the real layer and the skeleton is vestigial.

Local dependency closure of `h2_trackB_closed` (topo order, from
import graph; audit §6 list additionally includes frontier/mod4/
closed52/t22 files for the future assembly, not this closure):

```
quad_ideal_bridge, hensel_split(MISSING), h2_free_kills,
h2_trackB_engine, qadic_aligned(WRONG: skeleton),
h2_trackB_ruleB, h2_trackB_helpers, h2_trackB_closed
```

With qadic fixed to jay, closure becomes:
`small_bases_3_4_7, quad_ideal_bridge, hensel_split, h2_free_kills,
h2_trackB_engine, qadic_aligned_jay, h2_trackB_ruleB,
h2_trackB_helpers, h2_trackB_closed` (jay pulls small_bases).
No cycles in local graph.

## 2. Fix options for hensel (exact)

### Option A (recommended): rename to canonical module name
`git mv hensel_split_full.lean hensel_split.lean`, uncomment
`import quad_ideal_bridge` at :12. All 7 import lines already say
`import hensel_split` — zero importer edits. Update text references:
`README.md:157`, `h2_free_aligned.lean:14` comment, OBLIGATIONS rows
citing `hensel_split_full.lean:950` etc. (line numbers unchanged by
rename). Concatenated `*_check.lean` files keep working (they embed
content, banner comments just become stale; update banners only if
regenerated). Cost: one rename in uncommitted tree — but note Jason
rule leave-uncommitted: rename is a working-tree change like any
other, no commit implied. Risk: any external script expecting
`hensel_split_full.lean` path breaks; grep shows only docs/comments.

### Option B (smallest diff): shim module
Keep `hensel_split_full.lean`, uncomment its quad import, add new
2-line `hensel_split.lean`:
```lean
import quad_ideal_bridge
import hensel_split_full
```
Lean re-exports transitively: importers get `GoormaghtighHensel`
namespace. Zero renames, zero reference updates. Cost: permanent
alias module, two names for one layer, future agents must learn
which is canonical; minimal-imports rule mildly offended (shim
imports quad redundantly — needed only if full's own import stays
commented; if full imports quad itself, shim is 1 line).
Use B only if rename churn is judged worse than alias debt.

### Option C (rejected): edit 7 importers to `import hensel_split_full`
Plus uncomment quad import in full. Works, but canonizes the
`_full` suffix (which only meant "concatenation-complete"), touches
7 files instead of 1, and leaves qadic-style naming debt. Reject.

### Qadic fix (required under any option)
Edit 3 import lines `import qadic_aligned` → `import qadic_aligned_jay`
(composite_certs:5, composite_helpers:8, h2_trackB_ruleB:10).
Alternative rename jay→qadic_aligned overwrites the skeleton —
destroying a labelled design doc to save 3 one-line edits; reject
unless skeleton is formally retired in STATUS/OBLIGATIONS first.
Keep skeleton file, but lint should warn: module imported whose
header declares SKELETON/unchecked (see §3).

## 3. h2_check.sh extension design

Current script: builds 7 OAI oleans if missing, then
`lean -j1 -s65536 "$FILE"` with LEAN_PATH including repo root.
Gaps: (i) no import lint — missing module discovered only as Lean
error minutes in; (ii) local deps never built to olean, so any file
importing a local module cannot check at all; (iii) no staleness
notion; (iv) target olean not emitted, so downstream assembly
imports fail (audit §6 caveat).

Extension, preserving contract (main agent only, serialized,
one Lean at a time, same CLI `./h2_check.sh file.lean [log]`):

1. **Import-closure lint (pre-Lean, fail fast).** Embedded Python3
   (already a repo dependency) parses the target and recursively
   local imports: strip `/- -/` block comments (nested), `--` line
   comments, and strings, then match `^import ([A-Za-z0-9_.]+)`.
   Resolve each module: `Mathlib.*` → file under
   `~/workspace/mathlib4/Mathlib/...` (or olean in build lib);
   `OAI.*` → `~/workspace/oai-lean/...`; `OMAReductions.*` /
   `FormalConjectures.*` → known-external allowlist, reported as
   EXTERNAL-UNRESOLVED (R3 stub case) not silently passed;
   otherwise local: `<module with . → />.lean` under repo root
   (flat modules today; path form covers future subdirs).
   Missing → print `MISSING MODULE hensel_split imported by ...`,
   exit 3 before Lean starts. Cycle → exit 3 with cycle path.
   Warnings (non-fatal, logged): imported local file whose header
   matches SKELETON/unchecked; wholesale `import Mathlib`
   (minimal-imports rule); duplicate import lines.
2. **Local dep olean build (serialized, topo order).** Build dir
   `$REPO/.h2build/` (add to `.gitignore`; oleans must not pollute
   repo root or git status). For each local dep in topo order
   (deps before dependents, target last): if olean missing or
   source sha256 differs from `.h2build/manifest.tsv` entry, or
   any dep-of-dep rebuilt this run, rebuild:
   `timeout 3600 lean -j1 -s65536 -R "$REPO" -o ".h2build/<mod>.olean" <src>`
   one at a time, log each EXIT, stop on first failure (exit that
   code). LEAN_PATH becomes
   `$REPO/.h2build:$REPO:$OAI:$MATHLIB:$DEPS` (build dir first so
   fresh oleans win). Manifest updated only on EXIT:0.
   Do NOT add `-DautoImplicit=false` silently: OAI build uses it,
   repo target check historically does not; changing it can turn
   green files red for unrelated reasons. Offer `H2_AUTOIMPLICIT=1`
   env opt-in, logged in header.
3. **Target check emits olean** to `.h2build/<target>.olean`
   (same `-o`), so assembly files importing it check next run
   without rebuild. Log header gains: lint result, topo list,
   rebuilt-vs-cached per dep, manifest hashes. Elapsed/EXIT as now.
4. **Guards kept:** hg_full 798-module closure still refused by
   lint allowlist note (OAI SpectralBound modules unresolved →
   clear message, not a 798-module accidental build); memory
   pre-flight line stays; timeout stays.

Expected first run after Option A + qadic fix, target
`h2_trackB_closed.lean`: lint OK (9 local modules), builds
small_bases → quad → hensel → free_kills → engine → qadic_jay →
ruleB → helpers → closed, each EXIT logged; that is the first
non-concatenated Track B check and the assembly prerequisite.
Failure points to expect: qadic_jay symbols vs skeleton-era
callers, autoImplicit differences, `decide` cost in certs —
all surfaced per-module instead of inside a 5892-line concat.

## 4. Proposed patch text (NOT applied)

```diff
# Option A: rename + one-line uncomment
git mv hensel_split_full.lean hensel_split.lean
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@ import Mathlib.Tactic.LinearCombination
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge

# Qadic import fix (3 files, same one-line change)
--- a/composite_certs.lean / composite_helpers.lean / h2_trackB_ruleB.lean
-import qadic_aligned
+import qadic_aligned_jay

# .gitignore (new or append)
+.h2build/
```

h2_check.sh: insert lint+dep-build between header block and OAI
loop; replace final lean invocation. Sketch (main agent to apply
and shellcheck; not applied here):

```bash
# --- import-closure lint + topo list (fail before Lean) ---
TOPO=$(python3 - "$FILE" <<'PY'
import pathlib, re, sys
repo = pathlib.Path.home()/"workspace/goormaghtigh-lean"
def strip(s):
    s = re.sub(r'/-.*?-/', '', s, flags=re.S)   # TODO nested comments
    return re.sub(r'--.*', '', s)
def imports(f):
    return re.findall(r'^import\s+([A-Za-z0-9_.]+)',
                      strip(pathlib.Path(f).read_text(errors='ignore')),
                      re.M)
seen, stack, order = set(), [], []
def visit(mod, by):
    if mod in seen: return
    if mod in stack:
        print(f"CYCLE {' -> '.join(stack+[mod])}", file=sys.stderr); sys.exit(3)
    src = repo/(mod.replace('.','/')+'.lean')
    if not src.exists():
        print(f"MISSING MODULE {mod} imported by {by}", file=sys.stderr); sys.exit(3)
    stack.append(mod)
    for d in imports(src):
        if not d.startswith(('Mathlib.','OAI.')):
            visit(d, mod)
    stack.pop(); seen.add(mod); order.append(mod)
target = pathlib.Path(sys.argv[1]).stem
visit(target, '<target>')
print(' '.join(order))
PY
) || { echo "LINT EXIT:$?" | tee -a "$LOG"; exit 3; }
echo "local topo: $TOPO" | tee -a "$LOG"
mkdir -p "$REPO/.h2build"
export LEAN_PATH="$REPO/.h2build:$LEAN_PATH"
# --- serialized local dep builds, staleness by sha256 manifest ---
for m in $TOPO; do
  src="$REPO/$m.lean"; olean="$REPO/.h2build/$m.olean"
  hash=$(sha256sum "$src" | cut -d' ' -f1)
  if [ -f "$olean" ] && grep -qx "$m $hash" "$REPO/.h2build/manifest.tsv" 2>/dev/null; then
    echo "cached $m" | tee -a "$LOG"; continue
  fi
  echo "building local $m" | tee -a "$LOG"
  start=$(date +%s)
  timeout 3600 lean -j1 -s65536 -R "$REPO" -o "$olean" "$src" >>"$LOG" 2>&1
  ec=$?
  echo "local $m elapsed_seconds: $(( $(date +%s)-start )) EXIT:$ec" | tee -a "$LOG"
  [ "$ec" -eq 0 ] || exit "$ec"
  grep -v "^$m " "$REPO/.h2build/manifest.tsv" > /tmp/manifest.$$ 2>/dev/null || true
  echo "$m $hash" >> /tmp/manifest.$$ && mv /tmp/manifest.$$ "$REPO/.h2build/manifest.tsv"
done
```

Caveats for applier: nested block-comment stripping needs a real
scanner (regex above is sketch-grade; `/-!` doc comments and
`import` inside strings are the traps — the `import if` false
positive proves comment stripping is mandatory); manifest must
also invalidate dependents when a dep rebuilds (hash of dep
oleans, or simply rebuild all downstream of any rebuilt module —
topo order makes this a one-flag propagation); Mathlib/OAI module
existence check omitted in sketch, add olean-existence test so
typos in Mathlib imports also fail fast; `grep -qx` manifest
format must match writer exactly.

## 5. Verification sequence for main agent (serialized)

1. Apply Option A + qadic fix. `./h2_check.sh hensel_split.lean`
   (lint: quad only; builds quad, hensel). EXIT:0 required.
2. `./h2_check.sh qadic_aligned_jay.lean`, then
   `h2_trackB_engine.lean`, `h2_trackB_ruleB.lean`,
   `h2_trackB_helpers.lean`, `h2_trackB_closed.lean` — deps cached
   after step 1, each step adds one module.
3. `composite_helpers.lean`, `composite_certs.lean`.
4. Negative test: `./h2_check.sh bgk4_jay.lean` must fail at lint
   with MISSING bgk3, exit 3, no Lean started.
5. Update STATUS/OBLIGATIONS/README references; per-field rows
   rule. Nothing committed (Jason leave-uncommitted).

## Friction footer
- Slowed: audit named hensel only; qadic skeleton/jay namespace
  mismatch (Qadic vs QAdic) found only by following imports one
  level deeper — import closure ≠ symbol closure.
- Guessed: nested-comment scanner complexity in lint sketch;
  whether concatenated check files are regenerated by a script
  (no generator found in scope) or hand-maintained.
- Rule candidate: lint checks not just module existence but
  `open <Namespace>` resolution against namespaces defined in the
  import closure; skeleton files must not be importable under the
  canonical module name.
