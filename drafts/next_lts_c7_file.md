# Next LTS C7 file — exact next artefact

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS.
Sequencing: Jason one-reduction-at-a-time, R1.H2.R1.H1 (Branch A)
first; C7 is Branch B, so this is prep only, not critical path,
until Branch A leaf closes. Nothing submitted; R3 held.

## State (from drafts/lts_c7_calibration.md, finish_lts.md)

C7 calibration curve: unconditional (bnfcertify=1), kerDim=1,
ambient 18, sigma 15/15, cond1=1, isoUsed=0, cond2 vacuous
(s=1, sigmaD0≠0), Stage-1 GateCert3 row. Finite layers checked:
Selmer kernel cert, cond2 bridge row (69-thm bridge, axioms
51 none/18 propext), GateCert3 finite layer. Promotions /
true-Ann / Coleman-closed = 0. Theory fields B1/B2a/B2b/B3 and
GateCert3 shape/vanishes undischarged — labelled, never
transcription-filled.

## Next file to write

`drafts/lts_c7_calibration.lean` — single self-contained
calibration artefact measuring lines/decides/check-time/memory
for LTS sizing. Contents in order:

1. Header: credits (Gemini Neon High), provenance labels whole
   (unconditional, Stage-1, cond2 vacuous), no forbidden tokens
   in submission copy (sorry/admit/axiom/native_decide/macro/
   syntax/elab/attribute/#-commands/double-quote).
2. Minimal Mathlib imports only, copied verbatim to first green
   then minimized; never wholesale.
3. F2 Selmer finite layer: 3 decide+kernel matrix identities
   (rank 17, kerDim 1) from c7_selmer_export.json, generated,
   never hand-copied; generator --check byte-identical.
4. Cond2 vacuity row + GateCert3 finite gate/root/margin.
5. Concluding theorem with B1/B2/B3 + shape/vanishes as explicit
   hypotheses — visibly conditional, no closed claim.
6. Acceptance: GHA heavy-slot lean check EXIT:0 + peak RSS,
   axioms scratch ⊆ {propext, Classical.choice, Quot.sound},
   LTS byte lint, mutations binding, docs fold same turn.
   Submission-pin (v4.33.1) check separate, Jason approval
   before any upload to Left to Solve.

## Do not

- Claim C7/H3/H2 closed from finite layers.
- Spend R3 or submit calibration file alone.
- Staff before Branch A leaf closes, except prep sheets.

## Friction footer

Friction: calibration spec (2026-12-19) sat while finite layers
landed around it; bare "C7 next" briefs re-derive state.
Rule: next-file sheets name exact filename, contents order,
acceptance bundle, and phase label (prep vs critical path)
in the first screen; next artefact must be the .lean file or a
dated blocker, not another spec.
