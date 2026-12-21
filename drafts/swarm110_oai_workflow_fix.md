# swarm110 — OAI workflow fix (GHA 50895611650 FAILURE)

RESULT oai_workflow_fix run=50895611650 root_cause=missing_lean_prefix fix=sparse_materialize+lean_prefix yaml_ok=1 lean_checked=0 dispatched=0

## Diagnosis: not (only) blob:none — missing `lean/` prefix

Run 50895611650 died in `Install OAI modules` at
`sha256sum -c /tmp/oai.sha256`: `OAI/NumberTheory/Beal/*.lean:
No such file or directory`, after
`git clone --filter=blob:none …/openai/math` +
`checkout d8a83e95f2784780115951f4e26343f0de305676` +
`cd "$HOME/oai-lean"`.

Root cause is a path bug, not partial-clone blob materialization:
upstream `openai/math` layout at the pin is
`lean/OAI/NumberTheory/Beal/…`, while the workflow assumed
`OAI/NumberTheory/Beal/…` at repo root. That assumption came from
the local vendored copy, which strips the prefix
(`drafts/check_env_plan.md:22,52-58` records upstream
`lean/OAI/…` for all 7 modules; `:84-90` shows the local copy
being written to `~/workspace/oai-lean/OAI/…`).
Consequences, all in the one step:

1. `cd "$HOME/oai-lean"` → sha256 list paths don't exist (the
   observed failure; checkout itself had succeeded under
   `set -e`, so the tree was there — one level down).
2. `src="$HOME/oai-lean/OAI/…"` would have failed next.
3. `LEAN_PATH` / `OAI_LEAN_PATH="$HOME/oai-lean"` would have made
   `import OAI.NumberTheory.…` unresolvable even if 1–2 passed
   (module root is `lean/`, oleans land under `lean/OAI/…`).

A full clone alone would re-fail identically. Fix therefore =
correct `lean/` prefix everywhere in the step **plus** explicit
sparse materialization of just the Beal subtree at the pin
(removes the partial-clone full-tree checkout as a variable,
avoids cloning the whole manuscripts repo).

## Diff (`.github/workflows/heavy-slot.yml`, `Install OAI modules` only)

```diff
-          git clone --filter=blob:none https://github.com/openai/math "$HOME/oai-lean"
+          # Upstream layout is lean/OAI/... (local vendored copy strips
+          # the lean/ prefix); sparse-materialize only the Beal subtree
+          # at the pin instead of a full-tree partial checkout.
+          git clone --filter=blob:none --sparse --no-checkout https://github.com/openai/math "$HOME/oai-lean"
+          git -C "$HOME/oai-lean" sparse-checkout set lean/OAI/NumberTheory/Beal
           git -C "$HOME/oai-lean" checkout d8a83e95f2784780115951f4e26343f0de305676
-          cd "$HOME/oai-lean"
+          git -C "$HOME/oai-lean" rev-parse HEAD
+          cd "$HOME/oai-lean/lean"
+          ls OAI/NumberTheory/Beal/Jets.lean OAI/NumberTheory/Beal/Cyclic/Cover.lean
           cat > /tmp/oai.sha256 <<'EOF'
           … (7 sha256 lines unchanged) …
           sha256sum -c /tmp/oai.sha256
-          export LEAN_PATH="$HOME/oai-lean:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
+          export LEAN_PATH="$HOME/oai-lean/lean:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
           for m in Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation Jets/Algebra Jets/Cast; do
-            src="$HOME/oai-lean/OAI/NumberTheory/Beal/$m.lean"
+            src="$HOME/oai-lean/lean/OAI/NumberTheory/Beal/$m.lean"
             …
-          echo "OAI_LEAN_PATH=$HOME/oai-lean" >> "$GITHUB_ENV"
+          echo "OAI_LEAN_PATH=$HOME/oai-lean/lean" >> "$GITHUB_ENV"
```

Notes: cone-mode sparse pattern `lean/OAI/NumberTheory/Beal`
materializes that subtree incl. `Jets.lean` directly under it;
`cd …/lean` keeps sha256 list, `-R .`, and olean placement
correct unchanged. `rev-parse HEAD` + `ls` make any recurrence
self-describing in `oai.log`. YAML re-parsed OK
(`yaml.safe_load`, step list intact). No Lean/GHA run here.

## Exact redispatch (assembly bridge) — for main, NOT dispatched here

Prereqs (both, or the redispatch silently reruns the old step):
fixed `heavy-slot.yml` committed/pushed on the R1.H2 ref **and**
identical copy on the default branch (dispatch resolves the
workflow from the default branch; `drafts/apply_oai_workflow.md`
procedure), and `h2_spectral_bridge_full.lean` as intended on
R1.H2 (dispatch checks the ref, not the working tree).

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive): `oai.log` shows `rev-parse` =
`d8a83e95f2784780115951f4e26343f0de305676`, sha256 `OK` ×7,
`OAI <m> EXIT:0` ×7; `slot.log` LEAN_PATH contains
`…/oai-lean/lean`, target `EXIT:0`, elapsed + peak RSS + head
sha. Missing any line = failure even if run is green. A failure
in sparse-checkout/sha256 = venue bug again, not proof failure;
do not stack assembly step 7/4 on it.

## Friction footer

- Trouble: brief framed this as a `blob:none` materialization
  failure; actual root cause was the stripped `lean/` prefix
  inherited from the local vendored layout — a full-clone fix
  as literally briefed would have re-failed at the same line.
  The upstream-vs-vendored layout was already recorded in
  `check_env_plan.md` but never cross-checked against the
  workflow step before first `oai=true` dispatch.
- Rule (smallest fix): any workflow step consuming an external
  repo must `rev-parse HEAD` + `ls` one known file before
  hash/build gates (now in the step), and its paths must be
  checked against the upstream tree, not the local vendored
  copy. Apply to future external-dep slots; prune if it never
  fires.
