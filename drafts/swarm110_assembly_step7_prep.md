# swarm110 — Assembly step 7 PREP (do NOT apply yet)

Date: 2026-12-21. Scope ONLY this file. No git/Lean/heavy/GHA
run by author; applier dry-run + self-test + grep/sed only.
H2 OPEN (~84% unconditional / ~58% LTS judgement; wiring moves
neither). Nothing solved/uploadable. Step 7 = wire-only,
`exists_prime_two_mod_three`, BridgeInputs fields 9→8.

## Gate (hard)

Do NOT apply until step 6 is GHA-green: bridge slot.log folded
with target `EXIT:0` (+ 7× `OAI <m> EXIT:0`, sha256 `OK` ×7,
elapsed/RSS/head sha) against in-sha `a529416d…` per
`drafts/swarm110_assembly_step6_applied.md`. As of this prep no
such folded log is in drafts/ (only the applied-unchecked sheet
names that sha); step 6 applied ≠ discharged. Applying step 7
before that green would stack two unchecked deletions on one
log and destroy per-step attribution (audit default: separate
checks; 6+7 share one EXIT:0 only if both deletions recorded
against that single log — not the plan here).

## Applier dry-run (this slot, PASS)

Applier exists: `drafts/assembly_step7_apply.py` (wrapper over
count-asserted hunks in `drafts/assembly_apply.py`, single
source of truth; spec `drafts/assembly_fields_6_7_4.patch.txt`).
No path to step 4. Dry-run default; `--apply` atomic
tmp+replace; marker/anchor/field drift aborts, no write.

```
$ python3 drafts/assembly_step7_apply.py
RESULT assembly_step7_apply fields=9->8 apply=0 target=/home/hatch/workspace/goormaghtigh-lean/h2_spectral_bridge_full.lean in_sha256=a529416dc525960bad1faa07c5f237228697d3050dd9bdfea2ac4059051beaa4 out_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a lean_checked=0
EXIT:0
$ python3 drafts/assembly_step7_apply.py --self-test
RESULT assembly_step7_apply self_test=1 fields=9->8 mutations_refused=3 dry_run_clean=1
EXIT:0
```

- in_sha256 `a529416d…9051beaa4` = current on-disk
  `h2_spectral_bridge_full.lean` (re-verified `sha256sum`),
  i.e. exactly the step-6-applied state. Predicted out_sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`;
  apply must reproduce it or STOP (drift since prep).
- Self-test mutations refused (3): re-apply, anchor drift
  (`H.exists_prime_drift`), pre-step-6 state. Dry-run writes
  nothing (asserted in self-test, tmp only).

## Anchors (current file, post-step-6, all count-asserted =1)

Six hunks (`assembly_apply.py` step "7"):

| # | Anchor (pre) | Line | Change |
|---|---|---|---|
| 1 | `import Mathlib.Data.Nat.Factorization.Basic` | 3 | append `import Mathlib.Data.Nat.Factorization.Induction` after it (only new import; targeted, not wholesale) |
| 2 | `  prime_dvd_x2x1 s.x p hp h` (tail of `prime_factor_of_rawSol`, thm :3070) | 3072 | append inlined `EXISTS_BODY`: `theorem exists_prime_two_mod_three (n : ℕ) (hn : 1 < n) (h3 : n % 3 = 2) : ∃ p, p.Prime ∧ p ∣ n ∧ p % 3 = 2` via `Nat.recOnMul` (zero/one omega; prime refl; mul: residue product ≡2 forces a factor ≡2, recurse) — copied verbatim, never edit to fit; copied-body failure = STOP |
| 3 | field + doc `exists_prime_two_mod_three : ∀ n : ℕ, 1 < n → n % 3 = 2 → ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2` | 3113–3114 | delete (fields 9→8) |
| 4 | `theorem not_mod12_four (H : BridgeInputs) (s : RawSol) :` | 3189 | drop `H` binder → `theorem not_mod12_four (s : RawSol) :` |
| 5 | `    H.exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)` | 3193 | → `    exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)` |
| 6 | `  have hne4 : s.y % 12 ≠ 4 := not_mod12_four H s` | 3364 | → `not_mod12_four s` |

Postconditions asserted by applier (else abort, no write):
present-once = new import, inlined theorem head, new
`not_mod12_four` head, both rewired use sites; absent =
`H.exists_prime_two_mod_three`, field decl, `not_mod12_four H s`,
old `not_mod12_four` head. Untouched asserted verbatim:
step-6 `prime_factor_of_rawSol` + its use site (:3196), step-4
debt `closed_mod4 :` (:3104) + `H.closed_mod4 s hmod4` (:3357).
Preconditions asserted: step-6 marker present, step-7 marker
absent, fields=9 pre / 8 post.

Risk notes: proof body is elementary and self-contained
(omega/simp/dvd only, no repo imports); main failure mode is
`Nat.recOnMul` case names / `Induction` import path drift at
Mathlib `d13f23b7` — that surfaces as target EXIT≠0 in the
step-7 slot, attributable cleanly iff step 6 was green first.
`not_mod12_four` losing `H` is safe: its only `H` use was
hunk 5 (verified by absent-asserts + grep: no other
`H.` in :3189–3196 body).

## Exact apply + dispatch (main only, after step-6 green)

```bash
cd ~/workspace/goormaghtigh-lean
# 0. Re-verify gate + pins (STOP on any mismatch):
sha256sum h2_spectral_bridge_full.lean
#    expect a529416dc525960bad1faa07c5f237228697d3050dd9bdfea2ac4059051beaa4
python3 drafts/assembly_step7_apply.py
#    expect RESULT ... fields=9->8 apply=0 ... out_sha256=0b7fda05... lean_checked=0, EXIT:0
# 1. Apply (only file written: h2_spectral_bridge_full.lean):
python3 drafts/assembly_step7_apply.py --apply
#    expect RESULT ... fields=9->8 apply=1 ... out_sha256=0b7fda05... lean_checked=0, EXIT:0
sha256sum h2_spectral_bridge_full.lean
#    expect 0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a
# 2. Commit/push within Jason's standing H2 approval scope
#    (dispatch checks the ref, not the working tree), then:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive): slot.log + oai.log folded with
7× `OAI <m> EXIT:0`, sha256 `OK` ×7, target `EXIT:0`,
elapsed + peak RSS + head sha; fields=8 recorded against that
log; axioms scratch (byte copy + `#print axioms`, scratch
only) for `exists_prime_two_mod_three` / `not_mod12_four` ⊆
{propext, Classical.choice, Quot.sound}, sorryAx = FAIL.
Only then: step 4 (`closed_mod4` 8→7, conversion + kill-olean
venue question answered from step-6/7 slot.log) and docs
(STATUS/plan/README/OBLIGATIONS) same turn as EXIT:0, by main.
If target fails: edits stay applied-unchecked (not proof
failure of H2, not "discharged"); do not stack step 4.

## Friction footer

- Trouble: none in prep — applier existed, dry-run/self-test
  green first try, in-sha matched step-6 sheet exactly. The
  friction is sequencing visibility: step 6 is applied but its
  GHA green is not yet folded in drafts/, so step 7 sits
  dry-run-green behind an unverifiable-from-drafts gate.
- Rule: each assembly step sheet must name the folded slot.log
  (run id + target EXIT) of the previous step, not just its
  applied sha; prep sheets quote gate state as checked in
  drafts/ at prep time (done above).
- Measure: next assembly artefact is either the step-6
  slot.log fold or this apply with out-sha `0b7fda05…`; a
  further prep/audit sheet without one of those = lane
  unstaffed per swarm110 audit rule.
