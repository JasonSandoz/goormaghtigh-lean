# Next LTS C7 calibration artifact

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.

## Purpose

First-closed-curve calibration for LTS packaging: C7 is the only curve
passing the cond2 vacuity screen (s=1), bnfcertify=1 unconditional,
kerDim=1, cond1=1, verifier PASS + mutations M1-M4 binding, bridge gate
discharged. It is the template every other curve's LTS instance copies.

## Calibration checklist

1. Freeze leaf shapes before spending R3 (held, Jason decision).
2. Single self-contained file, no external imports, minimal Mathlib
   imports only (never wholesale).
3. Forbidden tokens lint: sorry/admit/axiom/native_decide/macro/syntax/
   elab/attribute/#-commands/double-quote — byte-level check.
4. Axioms scratch check: subset of {propext, Classical.choice,
   Quot.sound}; no #print in submission file.
5. CI budget: 30 min / ~7 GB; decide counts batched, timing gate first.
6. Credits: Gemini (Google) Neon High in every derived submission;
   spectral additionally OpenAI openai/math + Tariolle arXiv:2612.26449.
7. Theory fields B1/B2/C1/C2: prove in-file or carry in reduction leaf,
   never transcription-filled.
8. Labels travel whole: unconditional only where bnfcertify=1 backs it;
   GRH/Stage-1 labels ride every other number.

## Acceptance

Calibration artifact checks EXIT:0 (GHA heavy-slot counts, log folded),
axioms clean, lint clean, docs folded same turn. Only then replicate
shape to C13/C19/Branch A instances.

## Friction footer

- Friction: LTS prep sheets stack while no calibration artifact exists.
  Rule: next LTS artefact must be the C7 calibration file + check log,
  not another design sheet.
- Friction: bare leaf names collide (R1.H1 vs R3.H1 vs R1.H2.R1.H1).
  Rule: fully-qualified leaf path in every brief/claim.
