# h2_check.sh extension — exact patch text (NOT applied)

Date: 2026-12-19. Per `drafts/hensel_module_fix.md` §3–§5 and
agents.md trouble-log rules: import-closure lint before Lean,
check logs surface unused-import linter warnings, computation
logs end with explicit RESULT/EXIT line. No Lean run, no patch
applied by this agent; main agent applies and checks serially.

Changes vs current `h2_check.sh` (contract preserved: main agent
only, serialized, `./h2_check.sh file.lean [logfile]`, same pins):

1. **Import-closure lint, fail fast before Lean.** Embedded
   Python3 with a real scanner (nested `/- -/` block comments,
   `--` line comments, string literals stripped — kills the
   `import if preferred)` false positive at
   `h2_trackB_check.lean:2620`). Recursive local closure, topo
   order, cycle detection. Resolution: `Mathlib.*` must have an
   olean in the Mathlib build lib; `OAI.*` must exist under
   `~/workspace/oai-lean` (SpectralBound/hg_full modules resolve
   as missing here, by design — no accidental 798-module build);
   `OMAReductions.*`/`FormalConjectures.*`/`Init.*`/`Std.*`/
   `Lean.*`/`Batteries.*` reported `EXTERNAL-UNRESOLVED` warning,
   not silently passed; anything else must be a local `.lean`
   under repo root or lint exits 3 with
   `MISSING MODULE <m> imported by <f>` before Lean starts
   (the `hensel_split`/`bgk3` disease).
   Non-fatal warnings logged: wholesale `import Mathlib`
   (minimal-imports rule), duplicate import lines, imported
   local file whose first 40 lines declare SKELETON/unchecked
   (the `qadic_aligned` trap), `open <Ns>` where `<Ns>` is not
   declared as a namespace anywhere in the local closure
   (the Qadic/QAdic trap; warning only, Mathlib namespaces
   legitimately trigger it — read, don't auto-fail).
   `H2_LINT_ONLY=1` runs lint and stops (no Lean), for testing.
2. **Local dep olean build, serialized topo order** into
   `$REPO/.h2build/` (gitignored, see patch tail), LEAN_PATH
   build-dir-first. Staleness by sha256 manifest; if any dep
   rebuilds, all downstream modules rebuild (one-flag
   propagation in topo order). Target is last in topo order and
   is built with `-o` like the rest, so its olean exists for
   downstream assembly imports; no separate second Lean run.
   Stop on first failure. No silent `-DautoImplicit=false`
   (repo files historically checked without it; OAI build keeps
   it as today).
3. **Unused-import warnings surfaced.** Target+dep builds pass
   `-Dlinter.minImports=true -Dlinter.unusedVariables=true`
   (opt out `H2_MINIMPORTS=0`, logged in header). Caveat, stated
   in log header: the minImports linter
   (`Mathlib/Tactic/Linter/MinImports.lean`, olean present in
   pin) only fires if some import transitively loads it;
   `unused_import_warnings=0` in RESULT means none surfaced,
   not proof none exist. Minimization still measured by
   serialized recheck (agents.md), never grep alone.
4. **RESULT line, always last line of log and stdout**, on every
   exit path (lint fail, OAI fail, dep fail, success):
   `RESULT file=<f> exit=<n> elapsed_seconds=<s> lint=<ok|fail|only> local_modules=<n> rebuilt=<n> cached=<n> warnings=<n> unused_import_warnings=<n> log=<path>`
   `warnings` = count of `warning:` lines in log at RESULT time;
   `unused_import_warnings` = count matching
   minImports/minimal-import/unused-import text. EXIT line kept
   above RESULT for backward compatibility with existing logs.

## Exact patch: replace whole `h2_check.sh` with

```bash
#!/usr/bin/env bash
# Serialized Lean check for one repo file. Main agent only, one at a
# time (agents.md). Usage: ./h2_check.sh <file.lean> [logfile]
# Pins: Lean v4.34.1, Mathlib d13f23b7 in ~/workspace/mathlib4,
# OAI 7-module closure in ~/workspace/oai-lean (adapter/v2/bridge).
# hg_full needs the 798-module closure and is not checked here
# (lint reports its SpectralBound imports missing, by design).
# Env: H2_LINT_ONLY=1 lint only, no Lean. H2_MINIMPORTS=0 disables
# minImports/unusedVariables linter options (default on).
set -u
FILE="${1:?usage: h2_check.sh file.lean [logfile]}"
LOG="${2:-drafts/check_logs_$(date +%Y%m%d)_$(basename "$FILE" .lean).log}"
export PATH="$HOME/.elan/bin:$PATH"
REPO="$HOME/workspace/goormaghtigh-lean"
MATHLIB_LEAN="$HOME/workspace/mathlib4/.lake/build/lib/lean"
DEPS=$(ls -d "$HOME"/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
BUILD="$REPO/.h2build"
export LEAN_PATH="$BUILD:$REPO:$HOME/workspace/oai-lean:$MATHLIB_LEAN${DEPS:+:$DEPS}"
cd "$REPO" || exit 2
mkdir -p "$BUILD" "$(dirname "$LOG")"
START=$(date +%s)
LINT=ok; LOCAL_N=0; REBUILT=0; CACHED=0
result() { # result <exit-code>; always last line, then exit
  local ec="$1" warn unused
  warn=$(grep -c 'warning:' "$LOG" 2>/dev/null || true)
  unused=$(grep -ciE 'warning:.*(minImports|minimal import|unused import)' "$LOG" 2>/dev/null || true)
  echo "EXIT:$ec" | tee -a "$LOG"
  echo "RESULT file=$FILE exit=$ec elapsed_seconds=$(( $(date +%s) - START )) lint=$LINT local_modules=$LOCAL_N rebuilt=$REBUILT cached=$CACHED warnings=$warn unused_import_warnings=$unused log=$LOG" | tee -a "$LOG"
  exit "$ec"
}
{
  echo "file: $FILE"
  echo "date: $(date -Is)"
  echo "head: $(git rev-parse HEAD)"
  git status --short -- "$FILE"
  lean --version
  echo "mathlib: $(git -C "$HOME/workspace/mathlib4" rev-parse HEAD)"
  echo "LEAN_PATH: $LEAN_PATH"
  echo "minimports_linter: ${H2_MINIMPORTS:-1} (fires only if transitively imported; 0 warnings surfaced is not proof none exist)"
  free -h | head -2
} | tee "$LOG"
# --- import-closure lint + topo list (fail before Lean) ---
TOPO_FILE=$(mktemp); LINT_FILE=$(mktemp)
python3 - "$FILE" "$REPO" "$MATHLIB_LEAN" "$HOME/workspace/oai-lean" >"$TOPO_FILE" 2>"$LINT_FILE" <<'PY'
import pathlib, re, sys
target, repo, mathlib_lean, oai = sys.argv[1], pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3]), pathlib.Path(sys.argv[4])
EXTERNAL = ('OMAReductions.', 'FormalConjectures.', 'Init.', 'Std.', 'Lean.', 'Batteries.')
def strip(s):
    out, i, depth = [], 0, 0
    while i < len(s):
        two = s[i:i+2]
        if depth:
            if two == '/-': depth += 1; i += 2
            elif two == '-/': depth -= 1; i += 2
            else: i += 1
        elif two == '/-': depth = 1; i += 2
        elif two == '--':
            j = s.find('\n', i); i = len(s) if j < 0 else j
        elif s[i] == '"':
            i += 1
            while i < len(s) and s[i] != '"':
                i += 2 if s[i] == '\\' else 1
            i += 1
        else:
            out.append(s[i]); i += 1
    return ''.join(out)
def parse(f):
    raw = pathlib.Path(f).read_text(errors='ignore')
    clean = strip(raw)
    return raw, re.findall(r'^import\s+([A-Za-z0-9_.]+)', clean, re.M), \
        re.findall(r'^open\s+([A-Za-z0-9_.]+)', clean, re.M), \
        re.findall(r'^namespace\s+([A-Za-z0-9_.]+)', clean, re.M)
seen, stack, order, namespaces, opens = set(), [], [], set(), []
def visit(mod, by):
    if mod in seen: return
    if mod in stack:
        print(f"CYCLE {' -> '.join(stack + [mod])}", file=sys.stderr); sys.exit(3)
    src = repo / (mod.replace('.', '/') + '.lean')
    if not src.exists():
        print(f"MISSING MODULE {mod} imported by {by}", file=sys.stderr); sys.exit(3)
    raw, imps, op, ns = parse(src)
    namespaces.update(ns); opens.extend((o, mod) for o in op)
    if re.search(r'SKELETON|unchecked skeleton', '\n'.join(raw.splitlines()[:40]), re.I):
        print(f"WARNING SKELETON module {mod} imported by {by}", file=sys.stderr)
    if len(imps) != len(set(imps)):
        print(f"WARNING duplicate imports in {mod}", file=sys.stderr)
    stack.append(mod)
    for d in imps:
        if d == 'Mathlib':
            print(f"WARNING wholesale import Mathlib in {mod} (minimal-imports rule)", file=sys.stderr)
        elif d.startswith('Mathlib.'):
            if not (mathlib_lean / (d.replace('.', '/') + '.olean')).exists():
                print(f"MISSING MODULE {d} imported by {mod} (no olean in Mathlib pin)", file=sys.stderr); sys.exit(3)
        elif d.startswith('OAI.'):
            if not (oai / (d.replace('.', '/') + '.lean')).exists():
                print(f"MISSING MODULE {d} imported by {mod} (not in 7-module OAI closure)", file=sys.stderr); sys.exit(3)
        elif d.startswith(EXTERNAL):
            print(f"WARNING EXTERNAL-UNRESOLVED {d} imported by {mod}", file=sys.stderr)
        else:
            visit(d, mod)
    stack.pop(); seen.add(mod); order.append(mod)
tmod = target[:-5].replace('/', '.') if target.endswith('.lean') else target.replace('/', '.')
visit(tmod, '<target>')
for o, by in opens:
    if o not in namespaces and not any(n.startswith(o + '.') for n in namespaces):
        print(f"WARNING open {o} in {by}: namespace not declared in local closure (Mathlib namespace or Qadic-style trap)", file=sys.stderr)
print(' '.join(order))
PY
lint_ec=$?
cat "$LINT_FILE" | tee -a "$LOG"
if [ "$lint_ec" -ne 0 ]; then LINT=fail; echo "LINT EXIT:$lint_ec" | tee -a "$LOG"; result 3; fi
TOPO=$(cat "$TOPO_FILE"); rm -f "$TOPO_FILE" "$LINT_FILE"
# shellcheck disable=SC2086
set -- $TOPO; LOCAL_N=$#
echo "lint: ok" | tee -a "$LOG"
echo "local topo: $TOPO" | tee -a "$LOG"
if [ "${H2_LINT_ONLY:-0}" = 1 ]; then LINT=only; result 0; fi
# OAI modules first, dependencies in order, only if oleans missing.
for m in Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation Jets/Algebra Jets/Cast; do
  src="$HOME/workspace/oai-lean/OAI/NumberTheory/Beal/$m.lean"
  olean="${src%.lean}.olean"
  if [ ! -f "$olean" ]; then
    echo "building OAI $m" | tee -a "$LOG"
    (cd "$HOME/workspace/oai-lean" && timeout 1800 lean -j1 -s65536 -DautoImplicit=false -R . -o "$olean" "$src") >>"$LOG" 2>&1
    ec=$?
    echo "OAI $m EXIT:$ec" | tee -a "$LOG"
    [ "$ec" -eq 0 ] || result "$ec"
  fi
done
# --- serialized local builds in topo order, target last ---
LINT_OPTS=()
[ "${H2_MINIMPORTS:-1}" = 0 ] || LINT_OPTS=(-Dlinter.minImports=true -Dlinter.unusedVariables=true)
MANIFEST="$BUILD/manifest.tsv"; touch "$MANIFEST"
force=0
for m in $TOPO; do
  rel="${m//.//}"; src="$REPO/$rel.lean"; olean="$BUILD/$rel.olean"
  mkdir -p "$(dirname "$olean")"
  hash=$(sha256sum "$src" | cut -d' ' -f1)
  if [ "$force" -eq 0 ] && [ -f "$olean" ] && grep -qx "$m $hash" "$MANIFEST"; then
    echo "cached $m" | tee -a "$LOG"; CACHED=$((CACHED + 1)); continue
  fi
  echo "building local $m" | tee -a "$LOG"
  start=$(date +%s)
  timeout 3600 lean -j1 -s65536 "${LINT_OPTS[@]}" -R "$REPO" -o "$olean" "$src" >>"$LOG" 2>&1
  ec=$?
  echo "local $m elapsed_seconds: $(( $(date +%s) - start )) EXIT:$ec" | tee -a "$LOG"
  [ "$ec" -eq 0 ] || result "$ec"
  REBUILT=$((REBUILT + 1)); force=1
  grep -v "^$m " "$MANIFEST" > "$MANIFEST.tmp" || true
  echo "$m $hash" >> "$MANIFEST.tmp" && mv "$MANIFEST.tmp" "$MANIFEST"
done
result 0
```

Patch tail (`.gitignore`, append or create):

```diff
+.h2build/
```

## Known limits / applier notes

- `set -- $TOPO` clobbers positional params after FILE/LOG are
  captured — intended, but do not add `$1` uses below that line.
- Empty `LINT_OPTS` array under `set -u` needs bash ≥ 4.4 for
  `"${LINT_OPTS[@]}"`; verify `bash --version` on apply, or
  replace with a plain string variable.
- Concatenated `*_check.lean` files lint as single modules and
  may now fail on duplicate declarations that concatenation
  previously masked — that is signal, not script bug; check the
  modular target instead.
- Files importing local modules under subdirectories work
  (module = repo-relative path); flat modules unchanged.
- Manifest trusts sha256 of source only; Lean/Mathlib pin change
  must clear `.h2build/` manually (header logs both pins).

Pre-tested by this agent without Lean (extracted script to /tmp,
`bash -n` OK, bash 5.2.21; `H2_LINT_ONLY=1` runs): bgk4_jay →
MISSING bgk3 + SKELETON bgk2 warning, RESULT exit=3 lint=fail;
h2_trackB_closed → MISSING hensel_split, exit=3; h2_c7_certs →
lint ok, topo itself, RESULT exit=0 lint=only
unused_import_warnings=0. Full Lean path untested (swarm rule).

## Test plan (main agent, serialized, after applying)

1. `bash -n h2_check.sh && shellcheck h2_check.sh` (if present).
2. Lint-only negative: `H2_LINT_ONLY=1 ./h2_check.sh bgk4_jay.lean`
   → `MISSING MODULE bgk3`, `RESULT ... exit=3 lint=fail`, no
   Lean started, seconds not minutes.
3. Lint-only hensel (pre-fix): target `h2_trackB_closed.lean`
   → `MISSING MODULE hensel_split`; post Option A + qadic fix
   → lint ok, topo = 9 modules in hensel_module_fix §1 order,
   SKELETON/open warnings absent.
4. Lint-only known-good: `h2_c7_certs.lean` → topo itself only,
   RESULT exit=0 lint=only.
5. Full check small first: `./h2_check.sh h2_c7_certs.lean`
   → rebuilt=1, RESULT exit=0; immediate rerun → cached=1,
   elapsed ~lint only. Touch a dep, rerun downstream target →
   dep + all downstream rebuilt, upstream cached.
6. Unused-import surfacing: temporarily add a redundant Mathlib
   import to a scratch copy, check it, confirm warning text in
   log and `unused_import_warnings>=1` (or record linter-not-
   loaded caveat if 0 — then minimization stays recheck-based).
7. Failure RESULT: check a deliberately broken scratch file →
   nonzero exit, RESULT last line with correct counts; confirm
   `tail -1 log` parses as RESULT on success, lint-fail, and
   build-fail logs alike.
8. Track B sequence per hensel_module_fix §5 steps 1–3, one
   check at a time; update STATUS/OBLIGATIONS with RESULT lines.

## Friction footer
- Slowed: minImports linter existence/option name had to be
  verified in Mathlib pin (`linter.minImports`,
  Mathlib/Tactic/Linter/MinImports.lean:74) and its
  only-if-imported caveat is not documented at the option site.
- Guessed: RESULT field set (no prior format in repo; agents.md
  requires RESULT/EXIT line but names no fields) and bash
  empty-array behaviour on this machine (untested, flagged).
- Rule candidate: check-script changes ship with a lint-only /
  dry-run mode so swarm agents can test script logic without
  violating the no-Lean-by-swarm rule.
