#!/usr/bin/env bash
# Serialized Lean check for one repo file. Main agent only, one at a
# time (agents.md). Usage: ./h2_check.sh <file.lean> [logfile]
# Pins: Lean v4.34.1, Mathlib d13f23b7 in ~/workspace/mathlib4,
# OAI 7-module closure in ~/workspace/oai-lean (adapter/v2/bridge).
# hg_full needs the 798-module closure and is not checked here.
set -u
FILE="${1:?usage: h2_check.sh file.lean [logfile]}"
LOG="${2:-drafts/check_logs_$(date +%Y%m%d)_$(basename "$FILE" .lean).log}"
export PATH="$HOME/.elan/bin:$PATH"
REPO="$HOME/workspace/goormaghtigh-lean"
MATHLIB_LEAN="$HOME/workspace/mathlib4/.lake/build/lib/lean"
DEPS=$(ls -d "$HOME"/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
export LEAN_PATH="$REPO:$HOME/workspace/oai-lean:$MATHLIB_LEAN${DEPS:+:$DEPS}"
cd "$REPO" || exit 2
{
  echo "file: $FILE"
  echo "date: $(date -Is)"
  echo "head: $(git rev-parse HEAD)"
  git status --short -- "$FILE"
  lean --version
  echo "mathlib: $(git -C "$HOME/workspace/mathlib4" rev-parse HEAD)"
  echo "LEAN_PATH: $LEAN_PATH"
  free -h | head -2
} | tee "$LOG"
# OAI modules first, dependencies in order, only if oleans missing.
for m in Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation Jets/Algebra Jets/Cast; do
  src="$HOME/workspace/oai-lean/OAI/NumberTheory/Beal/$m.lean"
  olean="${src%.lean}.olean"
  if [ ! -f "$olean" ]; then
    echo "building OAI $m" | tee -a "$LOG"
    (cd "$HOME/workspace/oai-lean" && timeout 1800 lean -j1 -s65536 -DautoImplicit=false -R . -o "$olean" "$src") >>"$LOG" 2>&1
    ec=$?
    echo "OAI $m EXIT:$ec" | tee -a "$LOG"
    [ "$ec" -eq 0 ] || exit "$ec"
  fi
done
start=$(date +%s)
timeout 3600 lean -j1 -s65536 "$FILE" >>"$LOG" 2>&1
ec=$?
echo "elapsed_seconds: $(( $(date +%s) - start ))" | tee -a "$LOG"
echo "EXIT:$ec" | tee -a "$LOG"
exit "$ec"
