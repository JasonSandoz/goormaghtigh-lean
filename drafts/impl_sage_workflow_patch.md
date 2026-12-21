# Impl: Sage kind for heavy-slot workflow — exact patch

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Source design: `drafts/build_coleman_sage_gha.md`.
Target file (main applies, both branches — dispatch requires the
workflow on default branch R1.H1, production runs on R1.H2):
`.github/workflows/heavy-slot.yml` at head cabb6b7-era content
(lean/gp/python, per-target concurrency, env + inner-timeout).

## 1. Exact diff (apply verbatim)

```diff
       kind:
-        description: "lean | gp | python"
+        description: "lean | gp | python | sage"
         required: true
         default: "lean"
```

```diff
       - name: Install PARI/GP
-        if: inputs.kind != 'lean'
+        if: inputs.kind == 'gp' || inputs.kind == 'python'
         run: |
           sudo apt-get update -qq && sudo apt-get install -y -qq pari-gp
           gp --version | head -1
+      - name: Install Sage (micromamba, pinned)
+        if: inputs.kind == 'sage'
+        uses: mamba-org/setup-micromamba@v2
+        with:
+          environment-name: sage-env
+          create-args: >-
+            sage=10.10
+          cache-environment: true
+          cache-environment-key: sage-10.10-${{ runner.os }}
+      - name: Sage version report
+        if: inputs.kind == 'sage'
+        run: |
+          sage --version
+          gp --version | head -1
+          python3 --version
```

Note: setup-micromamba activates the env for subsequent steps only
if `init-shell` defaults hold; if `sage` is not on PATH in the Run
step, prefix with `micromamba run -n sage-env`. Smoke (§3) decides;
do not guess-fix before smoke evidence.

```diff
             python)
               /usr/bin/time -v $TO python3 -u "${{ inputs.target }}" ${{ inputs.args }} >>"$LOG" 2>&1
               ec=$?
               ;;
+            sage)
+              sage --version | tee -a "$LOG"
+              /usr/bin/time -v $TO sage -python "${{ inputs.target }}" ${{ inputs.args }} >>"$LOG" 2>&1
+              ec=$?
+              ;;
             *)
               echo "unknown kind" | tee -a "$LOG"; ec=2
               ;;
           esac
```

```diff
           cp drafts/*.log slot-out/ 2>/dev/null || true
           cp drafts/*DISCARD*.json slot-out/ 2>/dev/null || true
+          cp drafts/coleman_*_export*.json slot-out/ 2>/dev/null || true
+          cp drafts/*_export.json slot-out/ 2>/dev/null || true
           tail -50 "$LOG"
```

Also fix stale header comment in same edit (one-slot-at-a-time is
superseded by per-target parallel):

```diff
-# leaves ~1.8 GiB effective). Manual dispatch only; one slot at a time
-# via concurrency group. Pins: Lean v4.34.1, Mathlib d13f23b7.
+# leaves ~1.8 GiB effective). Manual dispatch only; parallel per
+# kind+target via concurrency group. Pins: Lean v4.34.1,
+# Mathlib d13f23b7, Sage 10.10 (conda-forge).
```

## 2. Invariants the patch must not break

- Caps: inner_timeout_seconds frozen per dispatch; timeout_minutes
  is job headroom for conda install/cache restore only, never an
  inner-cap extension.
- GP_BIN export stays: sage kind gets Sage-env gp on PATH, so
  GP_BIN resolves to it; log records which gp ran (provenance).
- Acceptance unchanged: RESULT line mandatory (missing RESULT =
  failure even on EXIT:0), export json in artifact, sha256 in log,
  verifier same slot, labels whole (GRH/Stage-1/not true-Ann,
  gate= alpha0-unit or c_e polygon, never j0).
- Same target serializes (concurrency group kind+target); different
  curves parallel. No dispatch of a second sage slot for the same
  curve while one is in flight.

## 3. Smoke before production (binding)

1. Apply patch, push both branches (Jason approval covers GHA
   setup; workflow-only on R1.H1).
2. Smoke dispatch: t8 Stage-1 re-export, known result
   (alpha0_hol_mod3=1, kernel_dim from landed export),
   inner_timeout_seconds=900, timeout_minutes=60 (install headroom).
3. Smoke PASS = RESULT + export in artifact + kernel_dim/gate
   reproduced + sage/gp versions in log. Any drift = STOP, re-pin,
   no new curve dispatched.
4. Only then queue t10 p3 / t5 p5 / t6 p5 (cap1800 each, parallel),
   then t12/t14/t11. C13/C19 promotions gated on labels, not reruns.

## 4. Failure routing

- `sage: command not found` in Run step → micromamba activation
  issue: switch Run case to `micromamba run -n sage-env sage -python`,
  re-smoke. One fix per smoke, evidence first.
- Cache miss / install > job timeout → raise timeout_minutes
  headroom only; inner cap untouched.
- Export json absent from artifact → copy-glob fix in same push as
  re-dispatch; slot counts as wasted, not as a result.
- Sage version ≠ 10.10 in log → STOP; rows not comparable to
  landed C7/C13/C19/t8 exports.

## Friction footer

Friction: design sheet existed but no apply-ready diff, so the
sage lane stayed unimplemented while Coleman exports queued behind
the local balloon. Rule: every design sheet for workflow/toolchain
changes ships the exact verbatim diff + smoke dispatch in the same
file; main applies without re-deriving. Venue/gate named in every
slot card (GHA sage kind, inner cap frozen, smoke-first).
