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
