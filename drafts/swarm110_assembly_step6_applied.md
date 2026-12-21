# swarm110 — Assembly step 6 APPLIED (unchecked)

Date: 2026-12-21. Per `drafts/swarm110_assembly_wire_audit.md`.
Scope: bridge file + this file only. No git/Lean/heavy/GHA
dispatch by author. H2 OPEN (~84% unconditional / ~58% LTS
judgement; wiring moves neither). Nothing solved/uploadable.
Applied ≠ discharged: no EXIT:0 bridge check yet.

## Apply result

Command: `python3 drafts/assembly_step6_apply.py --apply`

```
RESULT assembly_step6_apply fields=10->9 apply=1 target=/home/hatch/workspace/goormaghtigh-lean/h2_spectral_bridge_full.lean in_sha256=72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c out_sha256=a529416dc525960bad1faa07c5f237228697d3050dd9bdfea2ac4059051beaa4 lean_checked=0
EXIT:0
```

- Target: `h2_spectral_bridge_full.lean` (only file written
  by applier, atomic tmp+replace). Diff stat: 45 insertions,
  7 deletions.
- in sha256 `72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`
  (matches audit pin); out sha256
  `a529416dc525960bad1faa07c5f237228697d3050dd9bdfea2ac4059051beaa4`
  (matches audit dry-run prediction `a529416d…`; re-verified
  on disk via `sha256sum` post-apply).

## Verification (post-apply, script/grep only, EXIT:0)

- `assembly_apply.field_count` = **9** (was 10).
- Present exactly once each: imports
  `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
  `Mathlib.Tactic.NormNum.Prime`; `private lemma prime_dvd_x2x1`;
  `theorem prime_factor_of_rawSol`; use site
  `rcases prime_factor_of_rawSol s p hp hpN`.
- Absent: `H.prime_factor`, `prime_factor :` field.
- Steps 7/4 untouched: `exists_prime_two_mod_three :` +
  `H.exists_prime_two_mod_three` (1 each), `closed_mod4 :` +
  `H.closed_mod4` (1 each) survive verbatim.

## Exact GHA dispatch for main (NOT dispatched here)

Prereq: bridge change committed/pushed on R1.H2 ref first
(dispatch checks the ref, not the working tree); workflow
file must exist on default branch per prior procedure.

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive, per audit + apply_oai_workflow.md):
slot.log + oai.log folded with 7× `OAI <m> EXIT:0`, sha256
`OK` ×7, target `EXIT:0`, elapsed + peak RSS + head sha;
fields=9 recorded against that log. This slot doubles as the
missing OAI smoke. If OAI/repo-import build fails = venue
gap, edits stay applied-unchecked (not proof failure).
Step 7 (`exists_prime_two_mod_three` 9→8) only on step-6
green; step 4 (`closed_mod4` 8→7) after kill-olean venue
question answered from this slot.log. Docs (STATUS/plan/
README/OBLIGATIONS) update same turn as final EXIT:0, by main.

## Friction footer

- Trouble: none in apply itself — applier anchors, field
  count, and out-sha all matched the audit's dry-run exactly;
  the only friction is the standing one the audit named
  (≥7 assembly audit sheets while appliers sat dry-run-green).
- Rule: assembly lane staffs only on gate artefacts (applied
  diff, slot.log fold, axioms scratch); this file is the
  applied-diff artefact — next assembly slot must be the
  slot.log fold or lane returns unstaffed.
- Measure: main dispatch + slot.log fold vs another audit
  sheet; applied-unchecked must not be quoted as discharged
  in any status before target EXIT:0 lands.
