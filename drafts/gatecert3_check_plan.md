# GateCert3 check plan — serialized main-agent protocol

Date: 2026-12-19. H2 swarm 3/10. Disjoint scope: this file
only. No Lean check / git / heavy CAS by author; main agent
extracts and checks serially, one Lean check at a time.
Nothing committed, pushed, or submitted until both walls
finished and Jason approves.

Inputs (read, not re-derived here):
- `drafts/gatecert3_lean_ready.md` — complete
  `h2_coleman_gate_bridge.lean` code, unchecked; Stage-1
  gate rows `[1,0,…,0]`, `A(2)=1`, necessary-not-sufficient.
- `drafts/lts_gatecert_bridge.md` — embedding contract into
  R3 H3 leaf, lint audit, discharge checklist.
- `drafts/status_2150.md` — GateCert3 check listed under
  remaining Lean work; ~68% / ~38% judgement estimate.

State at plan time (verified by `ls`): neither
`h2_coleman_gate_bridge.lean` nor a check log for it exists
yet. This plan is the extraction + check + acceptance
protocol; it discharges no field by itself.

## 0. What a green check proves, and what it does not

A green check proves only the finite layer:

- `GateCert3` structure shape (row, row_length, genus_eq,
  finite gate `¬ 3 ∣ evalCoeffs row 2`);
- assembly `no_curve_sol_of_gate3` and per-t wrappers
  t=7/13/19, given `shape` and `vanishes` as hypotheses;
- root finite checks `gAtTwo t % 3 = 0`,
  `gDerivAtTwo t % 3 = 1` for t=7/13/19;
- margin finite part `margin_not_dvd`;
- Stage-1 row instantiations `gateCert7/13/19` accept
  `shape`/`vanishes` as arguments and fill the finite
  fields by `decide +kernel`.

A green check does **not** prove:

- `shape` — S-centred series expansion, exact valuation
  `v3(F_α(P)) = m` on the endgame disk (Wall 2 long pole,
  no Mathlib Coleman library);
- `vanishes` — α ∈ true annihilator Ann. Stage-1 D0-log
  rows are necessary-not-sufficient; true-Ann intersection
  (Stoll cond2 / generator route) is owed per t;
- H3, Branch B closure, or any curve closure. C7 ker1 is
  unconditional (bnfcertify=1); C13 ker2 / C19 ker6 remain
  GRH-conditional (C13 full+quotient certify EXIT:124), so
  C13/C19 `vanishes` provenance carries a GRH label until
  removed or bypassed;
- LTS submittability — submission pin is Lean v4.33.1,
  repo pin v4.34.1 / Mathlib d13f23b7; port check is a
  separate later step, Jason approval required regardless.

Do-not-write after EXIT:0: "H3 closed", "GateCert3 closes
C7/C13/C19", "gate rows verified" unqualified. Correct
wording: "GateCert3 finite gate + assembly checked EXIT:0;
shape/vanishes remain labelled theory fields."

## 1. Pre-flight (main, before extraction)

1. Quiesce: no other Lean check running, no heavy CAS in
   the slot; check free memory (machine ~7.8 GiB; serialized
   rule exists because parallel checks OOM/thrash).
2. Confirm pins from `h2_check.sh` header: Lean v4.34.1,
   Mathlib d13f23b7 at `~/workspace/mathlib4`, OAI closure
   at `~/workspace/oai-lean` (not needed by this file —
   imports are Mathlib-only — but the script's LEAN_PATH
   includes it; harmless).
3. Confirm target file absent (above) so extraction cannot
   silently overwrite a diverged copy. If it exists by
   check time, diff against the draft code block first;
   the draft is canonical until a check lands.

## 2. Extraction (verbatim, no improvements in transit)

1. Copy the fenced `lean` block from
   `drafts/gatecert3_lean_ready.md` verbatim to repo root
   `h2_coleman_gate_bridge.lean`. No import additions, no
   tactic "fixes", no header rewrite during extraction —
   first green is against the drafted bytes, so any failure
   localises to draft vs toolchain, not transcription drift.
2. Imports stay exactly two, minimal-imports rule:
   `Mathlib.Tactic.NormNum`,
   `Mathlib.Algebra.BigOperators.Group.Finset.Basic`.
   Ring/Linarith were deliberately dropped in the draft
   (omega is core); do not re-add pre-emptively. If a
   missing-import error appears, add the single named
   module, record it in the log sheet, and note the draft
   was wrong — that is a friction entry, not a silent fix.
3. Lint grep on extracted bytes before checking (LTS shape,
   cheap): forbidden tokens
   `sorry|admit|axiom|native_decide|macro|syntax|elab|attribute`,
   `#`-commands, double-quote character. Expected: zero
   hits (audited in `lts_gatecert_bridge.md` §2; re-grep
   because extraction is a new byte stream). Header credit
   line (Gemini Neon High) must survive extraction;
   spectral credits do not belong in this file.

## 3. Check command (serialized, main only)

```
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_coleman_gate_bridge.lean \
  drafts/check_20261219_coleman_gate_bridge.log
```

`h2_check.sh` already records file/date/head/lean version/
mathlib rev/LEAN_PATH/free memory, runs
`timeout 3600 lean -j1 -s65536`, and appends
`elapsed_seconds` + `EXIT:<code>`. Acceptance requires all
of:

- `EXIT:0` in the log (missing EXIT line = failure, same
  discipline as CAS RESULT lines; GP/Lean wrappers can
  mask errors, the log tail is the evidence);
- elapsed time recorded — this calibrates the
  `decide +kernel` cost, especially `gDerivAtTwo 19`
  (38-term sum) and the three row gate decides; quote the
  number in STATUS, it feeds LTS CI budgeting
  (30 min / ~7 GB) and the per-curve data-table sizing;
- no warnings that change meaning (unused-variable lints
  are acceptable if listed; `sorry` warnings are not —
  there should be none, lint grep already passed).

## 4. Axioms scratch check (after EXIT:0, separate file)

No `#print axioms` in the submission-shaped file. In a
scratch file outside the repo deliverable set (e.g.
`/tmp/gatecert3_axioms.lean`, importing or including the
checked declarations per local convention), print axioms
for at least:

- `GoormaghtighH2ColemanGate.no_curve_sol_of_gate3`
- `GoormaghtighH2ColemanGate.margin_not_dvd`
- `GoormaghtighH2ColemanGate.gate_root_t19` (heaviest decide)

Expected: subset of `propext`, `Classical.choice`,
`Quot.sound` only. Any `sorryAx` or extra axiom = check
does not count as green for STATUS purposes; diagnose
before writing anything. Record scratch output path +
result in the status sheet same turn.

## 5. Pre-registered failure modes and fallbacks

From `gatecert3_lean_ready.md` check protocol; fix in the
smallest place, re-run the same command, keep both logs
(failed log is evidence, do not overwrite — suffix `_v2`):

| symptom | likely cause | fallback |
|---|---|---|
| omega fails on `gate_factor_ne_zero` dvd goal | omega dvd support shape | `omega` after `obtain ⟨k, hk⟩` destructuring, or explicit mod-3 arithmetic; keep statement identical |
| induction motive error in `two_mul_add_one_lt_three_pow` | `hk : 1 ≤ k` generalised wrongly | `revert hk` before induction / induction with `hk` in context per draft §6 fallback |
| omega treats `3 ^ (2*k)` inconsistently after `hpow` rewrite | atom mismatch `3^(2*(k+1))` vs `9 * 3^(2*k)` | `nlinarith`-free route: set `a := 3^(2*k)` via `generalize`, then omega; add Linarith import only if truly needed and record it |
| `decide +kernel` stalls / maxRecDepth on `gDerivAtTwo 19` or row gates | kernel reduction cost | first `set_option maxRecDepth` scoped `in` on that theorem only; else `by norm_num [gAtTwo, gDerivAtTwo, repunit]` per LTS bridge note; measure and record which |
| missing import (unknown identifier) | draft import minimisation overshot | add the one named Mathlib module, friction-log it, update draft sheet; never wholesale Mathlib |
| `CurveSol` anonymous-constructor / field-order mismatch | only if glue skeleton is added later | out of scope for this check; embedding is `lts_gatecert_bridge.md` §1, separate serialized check |

Stop rule: two failed fix attempts on the same error →
stop, write the error + attempts into the status sheet,
and re-brief; do not burn the serialized slot guessing.
The finite layer is small (~180 lines); a stubborn failure
is information about draft/toolchain drift, not a reason
to widen imports or restate theorems.

## 6. Same-turn bookkeeping on EXIT:0

Only after EXIT:0 + axioms scratch pass, same turn:

1. STATUS.md: GateCert3 finite gate/assembly checked,
   log path, elapsed, axioms result; `shape`/`vanishes`
   explicitly still open; no % bump from this alone
   (integration friction removed, no field discharged).
2. OBLIGATIONS.md: mark finite-gate/margin/root rows
   discharged with log citation; keep shape/vanishes/
   true-Ann rows open with provenance (Stage-1 rows,
   C13/C19 GRH label).
3. plan.md / README.md if they cite GateCert3 as unchecked.
4. `drafts/gatecert3_lean_ready.md` header: supersede
   "unchecked" with check log pointer (apply-sheet expiry
   rule — one live sheet, stale claims fixed in place).
5. agents.md friction entry if any §5 fallback fired.

On failure: status sheet records EXIT code, first error,
fallback attempted; STATUS unchanged (no partial credit
wording); next attempt reuses this plan with the failure
appended, not a fresh plan.

## 7. What this unblocks next (not part of this check)

- Embedding glue `h3_of_gateCerts` (one conversion lemma
  `eq_repunit_of_mul` from checked `h2_bridge_glue.lean`)
  as its own serialized check once certs are real.
- Row replacement when true-Ann rows land: swap
  `gateCert7/13/19` rows, re-run §3–§4, re-verify
  `A(2) ≢ 0 mod 3` per row (large dim Ann does not imply
  a row outside `ker(α ↦ A(2) mod 3)`).
- Submission-pin v4.33.1 port check, only with Jason
  approval and only when a submission is actually queued;
  R3 is the last reduction slot, GateCert fields get no
  new leaf.

## Friction footer

- Trouble: GateCert3 existed as complete code inside a
  draft sheet with a two-line check protocol, while the
  LTS bridge note held the lint table and the status sheet
  held the "unchecked" claim — three files, no single
  acceptance definition. That is exactly how a green check
  gets over-claimed ("H3 closed") or a failed check gets
  silently retried with widened imports.
- Rule: every checked-ready extraction ships, in one plan
  file, (a) what green proves / does not prove with
  do-not-write wording, (b) verbatim-extraction + lint
  grep on extracted bytes, (c) exact serialized command
  with log name and EXIT/elapsed acceptance, (d) axioms
  scratch list, (e) pre-registered failure fallbacks with
  a two-attempt stop rule, (f) same-turn bookkeeping list
  gated on EXIT:0.
- Expected effect: main agent runs one command, acceptance
  is mechanical, provenance labels survive the green check,
  and failures localise to draft vs toolchain instead of
  transcription drift.
