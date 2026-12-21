# Impl: OAI modules in heavy-slot workflow — exact patch

Scope: this file only. No Lean/git/heavy CAS run by author; patch
below is unapplied, for main to apply + push (both branches:
R1.H2 and default R1.H1 workflow copy) under Jason's GHA approval.
Design source: `drafts/build_oai_workflow.md` (option 1, clone at
pin; vendor only on clone failure + licence check + Jason approval).

## Why

`heavy-slot.yml` lean mode has no OAI modules, so targets importing
`OAI.*` fail on the runner and spectral checks stay local-balloon
gated: `h2_spectral_adapter.lean`, `h2_spectral_adapter_v2.lean`,
`h2_spectral_bridge_full.lean` (hg_full 798-module closure stays
out of scope, same as `h2_check.sh`). Local closure = 7 modules,
build order from `h2_check.sh:26`:
`Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation
Jets/Algebra Jets/Cast` under `OAI/NumberTheory/Beal/`.

## Provenance pin (hash-verified, source-agnostic)

Recorded rev: OpenAI `openai/math`
`d8a83e95f2784780115951f4e26343f0de305676` (local
`~/workspace/oai-lean` is not a git repo, so rev cannot be
re-derived locally — verify clone URL/rev fetchability at apply
time; do not substitute HEAD or another rev silently).

Belt-and-braces: after clone, the 7 source files must hash-match
the local bytes measured 2026-12-21, else the step refuses
(pin-or-refuse, no partial-olean slot):

```
7a3d0a46c0c7d3a8402868dbeba7ad1b02c6d2ae244a6f21263ce026ecc01020  OAI/NumberTheory/Beal/Cyclic/Cover.lean
ce46f676335b66537c4f83f64feed6fdfa09cf5260a924aa48369f70df6c53a3  OAI/NumberTheory/Beal/Cyclic/Global.lean
001fa74527532d9ce47412594d3c0bb537d4ecef4820ee58e16ec1f1275ab656  OAI/NumberTheory/Beal/Cyclic/Local.lean
75af588feef213de2d06bacc78b1280598e0db8e388920cc1243d74e7fa46111  OAI/NumberTheory/Beal/Jets.lean
87dc03ed000273cd0b98ee63f89e8f1382dfd56927c5a2aec058ad0743e2532f  OAI/NumberTheory/Beal/Jets/Algebra.lean
c2673061a6b7f4d0a425c3e41a884663c55f51f4d62f3ae3fc65986477d2e925  OAI/NumberTheory/Beal/Jets/Cast.lean
de840a830d066b0d44fffb408ddcfcfa147bfadcfd911693f4049e487d205a30  OAI/NumberTheory/Beal/Jets/Valuation.lean
```

## Patch (`.github/workflows/heavy-slot.yml`, apply to both copies)

1. New input after `timeout_minutes`:

```yaml
      oai:
        description: "Build OAI 7-module closure (lean only)"
        required: false
        default: "false"
```

2. New step after `Install Lean + Mathlib cache`, before
   `Install PARI/GP`. Note LEAN_PATH must be set for the OAI build
   itself (modules import Mathlib), and exported via `$GITHUB_ENV`
   so the slot step inherits it:

```yaml
      - name: Install OAI modules
        if: inputs.kind == 'lean' && inputs.oai == 'true'
        run: |
          set -e
          git clone --filter=blob:none https://github.com/openai/math "$HOME/oai-lean"
          git -C "$HOME/oai-lean" checkout d8a83e95f2784780115951f4e26343f0de305676
          cd "$HOME/oai-lean"
          cat > /tmp/oai.sha256 <<'EOF'
          7a3d0a46c0c7d3a8402868dbeba7ad1b02c6d2ae244a6f21263ce026ecc01020  OAI/NumberTheory/Beal/Cyclic/Cover.lean
          ce46f676335b66537c4f83f64feed6fdfa09cf5260a924aa48369f70df6c53a3  OAI/NumberTheory/Beal/Cyclic/Global.lean
          001fa74527532d9ce47412594d3c0bb537d4ecef4820ee58e16ec1f1275ab656  OAI/NumberTheory/Beal/Cyclic/Local.lean
          75af588feef213de2d06bacc78b1280598e0db8e388920cc1243d74e7fa46111  OAI/NumberTheory/Beal/Jets.lean
          87dc03ed000273cd0b98ee63f89e8f1382dfd56927c5a2aec058ad0743e2532f  OAI/NumberTheory/Beal/Jets/Algebra.lean
          c2673061a6b7f4d0a425c3e41a884663c55f51f4d62f3ae3fc65986477d2e925  OAI/NumberTheory/Beal/Jets/Cast.lean
          de840a830d066b0d44fffb408ddcfcfa147bfadcfd911693f4049e487d205a30  OAI/NumberTheory/Beal/Jets/Valuation.lean
          EOF
          sha256sum -c /tmp/oai.sha256
          DEPS=$(ls -d "$HOME"/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
          export LEAN_PATH="$HOME/oai-lean:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
          for m in Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation Jets/Algebra Jets/Cast; do
            src="$HOME/oai-lean/OAI/NumberTheory/Beal/$m.lean"
            echo "building OAI $m"
            timeout 1800 lean -j1 -s65536 -DautoImplicit=false -R . -o "${src%.lean}.olean" "$src"
            echo "OAI $m EXIT:0"
          done
          echo "OAI_LEAN_PATH=$HOME/oai-lean" >> "$GITHUB_ENV"
          echo "oai_rev: d8a83e95f2784780115951f4e26343f0de305676"
```

   `set -e` + per-module echo: any clone/hash/build failure fails
   the step, slot never runs on partial oleans (slot step's
   `set +e` must not mask it — separate step, so it cannot).

3. Slot step lean branch LEAN_PATH line becomes:

```bash
              export LEAN_PATH="$GITHUB_WORKSPACE${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
```

   Same relative order as `h2_check.sh:14`
   (repo : oai-lean : mathlib : deps). Default `oai=false` ⇒
   `OAI_LEAN_PATH` unset ⇒ byte-identical LEAN_PATH to today;
   existing slots unchanged.

4. Header comment: append `OAI d8a83e95 (oai=true only).` to the
   pins line; fix stale "one slot at a time" wording to
   per-target parallel (already true in concurrency group).

## Apply + dispatch (main only)

```bash
# apply patch, yaml-validate, commit workflow only, push R1.H2;
# copy same file to R1.H1 worktree, commit, push (dispatch needs
# default branch) — same procedure as 832c958/a73db07.
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Parallel-safe: distinct target ⇒ distinct concurrency group;
may run alongside φ/CAS slots. Job timeout must cover Mathlib
cache + 7 OAI builds (≤1800s each worst case, expected far less)
+ slot; 180m is headroom, inner cap stays 3600 as local.

## Acceptance

1. Slot log: `OAI <m> EXIT:0` ×7, sha256 `OK` ×7, target
   `EXIT:0`, elapsed + peak RSS + head sha recorded. Download
   artifact, fold log into `drafts/` + STATUS/plan same turn.
2. Negative control (optional, cheap): same target `oai=false`
   fails on `OAI.*` import — proves step did the work.
3. Regression: one known-green non-OAI lean slot at default
   `oai=false` still EXIT:0.
4. Clone/hash failure ⇒ stop, record exact error; fallback is
   vendoring (licence check + Jason approval), never a different
   rev/HEAD silently.

## Do-not list

- No unpinned clone, no olean cache without (Lean, Mathlib rev,
  OAI rev, source-hash) keying, no vendoring without approval.
- Bridge EXIT:0 ≠ spectral/H1-tail closure: `hg` hypothesis and
  LTS packaging (OAI imports not LTS-legal in a submission file)
  remain labelled debts; credits unchanged (OpenAI openai/math +
  Tariolle arXiv:2612.26449; Gemini Neon High).

## Friction footer

Friction: design sheet (`build_oai_workflow.md`) named clone-at-pin
but carried no byte-level pin, and local tree has no `.git` to
re-derive the rev — a wrong-but-fetchable rev would have checked
against different sources silently. Rule: every external-source
workflow step ships source sha256 pins measured from the local
bytes it replaces, verified on the runner before build;
rev strings are provenance, hashes are the gate.
