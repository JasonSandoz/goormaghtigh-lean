# Coleman t8 p3 D0 export — exact execution sheet

Date: 2026-12-20. H2 swarm12 7/10, this file only. No Lean, no git,
no heavy CAS run by author; nothing committed/pushed/submitted.
Tuple: t=8, p=3, genus g=7, Branch A slice `y≡0 mod 12`,
kerDim=3 vs threshold 5, **unconditional** (bnfcertify=1),
gate_disks = known pair only (`y=0, W=±1`; `#C8(F3)=5` affine,
slice kills y=1 pair + y=2 ramified), c0 disks = **none owed**.
Per `coleman_trueann_next.md` §3 this is the first row-half Sage
slot (before t6 p5); membership half (cond2 halving) is at the
EXIT:4 repricing stop and is **not** this slot. A PASS here is
`FULL_STAGE1_EXPORT` at best — Stage-1, necessary-not-sufficient,
closes nothing, no true-Ann claim.

## 0. Supersessions / traps (read before launching)

- Exporter is `drafts/coleman_t8_export_fix.py` (schema
  `coleman_d0/v2`, prec 10 / guard-prec 15 / internal-guard 8
  defaults). Do **not** use `sage_coleman_general_script.py`
  (old `--guard`=internal-digits shape, c0-per-row lead gate —
  wrong object for known-pair t8) or the Branch B
  `coleman_t{7,13,19}_p3_logD0_export.json` shape
  (guard 8 < prec 10, negative scaling, 2g+1 rows —
  non-conforming, export contract §7).
- Inputs are **not** `t8_selmer_fast_v3.json` (Selmer/σ export,
  feeds halving). This slot consumes no Selmer JSON; it only
  quotes its provenance: kerDim 3/5, unconditional,
  sha256 `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781`,
  verifier PASS (`t8_v3_verify.log`). v2 JSON is retired.
- Gate is α₀-unit on `alpha_hol` (normalised α₀≡1 mod 3) or
  corrected c_e Newton polygon — **never j0** (refuted;
  validator rejects any `j0` key at any depth). Exporter
  screens A_hol only; a tail-primitive row never qualifies.
- Known stale pointer, decide **before** consuming the slot:
  exporter hardcodes `selmer.log_pointer =
  drafts/pari_20261219_t8_selmer_fast1.log` (pre-v3). Validator
  only checks non-placeholder + "unconditional", so it will not
  catch this. Preferred: main patches that one line to
  `drafts/pari_20261220_t8_selmer_v3.log` in the launch turn
  (certify pointer `pari_20261219_t8_certify.log` is correct);
  otherwise record the correction verbatim in the run-log
  header and treat the JSON pointer as superseded. Do not
  hand-edit the exported JSON after the run.
- Validator's `--example` still prints schema
  `coleman_branchA_t8_p3/v1`; `validate_export` does not enforce
  the schema string. Export must say `coleman_d0/v2` — check by
  eye/grep in Step D, validator PASS alone does not prove it.

## 1. Pre-flight pins (same turn as launch, light)

All must hold, else STOP and report — do not launch into a
contended machine or overwrite anything:

1. One heavy CAS machine-wide: no concurrent Sage/PARI/Lean/
   certify/halving job; main agent owns the slot ordering vs
   C19 toy and t6/t8 halving diagnostic (`coleman_trueann_next.md`
   §3 — they compete for the same single slot).
2. Output absent (exporter refuses overwrite, no `--force`):
   `test ! -e drafts/coleman_t8_p3_logD0_export_v2.json`
   (verified absent at drafting, 2026-12-20).
3. Sage-env python present:
   `test -x ~/miniforge3/envs/sage/bin/python`
   (verified present at drafting). Bare `python3`/`sage` on
   PATH is not the pinned interpreter.
4. Free memory sane (`free -h`); no parisize-style 4 GB pin
   applies to Sage here, but do not launch into swap.

## 2. Commands (exact; run from repo root, in order)

Step A — light self-tests, cap 60s each, both must exit 0:

```sh
timeout 60 python3 drafts/coleman_t8_export_fix.py --self-test \
  > drafts/coleman_t8_p3_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log
timeout 60 python3 drafts/coleman_t8_p3_validator.py --self-test \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_selftest_<rundate>.log
```

Acceptance: `RESULT exit=0 self_test=1` (exporter) and
`SELF-TEST PASS: ...` (validator), EXIT:0 both. Any failure =
code fix slot, no Sage run.

Step B — the Sage export (the one heavy CAS job), outer cap
**1800s**, precisions explicit (never rely on defaults in the
log record):

```sh
timeout 1800 ~/miniforge3/envs/sage/bin/python \
    drafts/coleman_t8_export_fix.py \
    --prec 10 --guard-prec 15 --internal-guard 8 \
    --out drafts/coleman_t8_p3_logD0_export_v2.json \
  > drafts/coleman_t8_p3_export_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_export_<rundate>.log
```

`<rundate>` = actual run date (YYYYMMDD), never backdated.
One long-lived process does prec 10 then guard-prec 15 rerun
internally (working prec = prec+8 / 15+8); do not split into
two launches, do not add `--guard` (no such flag here).
Cap rationale: genus 7, two precisions, no timed precedent on
disk for this exporter — 1800s is a pre-registered ceiling,
not an estimate. Expiry (EXIT:124) = record + diagnose;
extending is a Jason machine-commitment decision, never
silent. Record `elapsed=` from the RESULT line either way to
price t6 p5.

Step C — strict validation, light, cap 60s:

```sh
timeout 60 python3 drafts/coleman_t8_p3_validator.py --strict \
    drafts/coleman_t8_p3_logD0_export_v2.json \
  > drafts/coleman_t8_p3_validate_<rundate>.log 2>&1; echo "EXIT:$?" \
  >> drafts/coleman_t8_p3_validate_<rundate>.log
sha256sum drafts/coleman_t8_p3_logD0_export_v2.json
```

Step D — eyeball pins the validator does not enforce:
`schema == "coleman_d0/v2"`, `branch "A"`, `slice "y = 0 mod 12"`,
`gate_disks == ["known_y0_W1","known_y0_W-1"]`,
`kernel_basis_c0_mod == {}`, `named_gate_row.c0 == {}`,
`membership` contains `Stage-1`, selmer pointer per §0.

## 3. Acceptance gates (all required for "t8 row half done")

- Exporter RESULT line present (missing RESULT = failure
  regardless of exit code) and exactly of the form:
  `RESULT exit=0 schema=coleman_d0/v2 t=8 p=3
  gate=alpha0_hol_mod3=1 kernel_dim=<n> alpha0_pass_rows=<k≥1>
  prec=10 guard_prec=15 stable=1 ortho=1 elapsed=<s>`, EXIT:0.
  `kernel_dim` is reported as-is (expected 13 = 2g−1 for a
  rank-1 D0 row; **not** asserted = Selmer kerDim 3 — a
  different value is a STOP-and-explain, not a relabel).
- Validator `--strict` EXIT:0 printing
  `PASS: gate certified on named row; FULL_STAGE1_EXPORT shape
  (Stage-1 until membership promotion)` — gate recomputed
  from the exported row (α₀-unit / c_e polygon), D0-orthogonality
  mod 3^10, hol = full[:7], combo reproduces row, guard row
  unchanged mod 3^10, basis factors 3-adic units, disks =
  recomputed #C8(F3)=5 table. Bare `GATE_ONLY` under `--strict`
  is a FAIL of this slot, not a partial pass to quote.
- Export sha256 recorded in the validation log / status sheet;
  docs (STATUS/plan/README/OBLIGATIONS/agents.md) updated same
  turn by main; nothing committed/pushed without Jason approval.
- Quoting rule: "t8 Stage-1 D0 row, α₀-unit gate PASS,
  unconditional Selmer ambient" — never "t8 closed", never
  true-Ann, until cond2 membership lands (repricing stop,
  `coleman_trueann_next.md` §2) + Lean instantiation EXIT:0.

## 4. Failure routing (pre-registered; log evidence, don't stall)

- `exit=2 bad_prec / out_exists / sage=missing`: launch error,
  fix pins, rerun Step B once — not a mathematical result.
- `exit=1 gate=coleman` (incl. D0 log row 0 to precision,
  basis length ≠14): model/API drift; capture exception line,
  stop, code-diagnosis slot. Do not switch exporter/script
  mid-slot or drop precisions to make it pass.
- `NOT_CERTIFIED_FUNCTIONAL_ZERO` (α₀ functional = 0 on kernel
  mod 3, `alpha0_pass_rows=0`, named row null, exit 1, JSON
  still written as evidence): no α₀-unit combination exists.
  Route per `coleman_branchA_next.md` §3 in order: polygon rows
  on kernel combinations (validator `gate_check` on exported
  basis, light) → more rows via Stoll/parity → subdisk mod 9/27
  → backup prime / Route B for t8 only. Log kernel_dim +
  functional values; do not rerun Sage hoping for a new basis.
- `UNCERTIFIED_GUARD_DRIFT` (`stable=0`, exit 1): no guard-prec
  row congruent mod 3^10. STOP — never rename a different row,
  never relax to mod 3. Diagnosis: basis drift vs precision;
  a repriced rerun must state in its log header what changed.
- `ortho=0`: export invalid even if gate passes; basis/pairing
  convention collision — stop, do not patch JSON by hand.
- Validator REJECT on a exporter-exit-0 JSON: contract breach,
  quote the validator's error lines verbatim; fix exporter,
  rerun whole slot (fresh output name or remove JSON only on
  main's explicit say-so — exporter has no `--force` by design).

## Friction footer

- Friction: three Coleman scripts on disk look interchangeable
  (`sage_coleman_general_script.py`, Branch B logD0 shape,
  `coleman_t8_export_fix.py`) but only the last emits
  `coleman_d0/v2` with guard-prec-as-rerun and A_hol screening;
  the general script's `--guard 8` + c0 lead gate would produce
  a plausible JSON answering the wrong question for known-pair
  t8, and the validator would not catch the stale Selmer
  log_pointer or a v1 schema string.
  Rule: every Coleman exec sheet names the exact exporter file
  + interpreter + all three precision flags in the command
  itself, lists the look-alike scripts as forbidden, and adds
  an eyeball-pins step for fields the validator does not
  enforce. Expected effect: the single CAS slot is spent on
  the conforming object, and provenance pointers are current
  before, not patched after, the run.
- Friction: no timed precedent exists for this exporter, so any
  cap is invented at launch time unless pre-registered; past
  slots show cap expiry is where silent extensions creep in.
  Rule: exec sheet pre-registers the outer cap + expiry
  semantics (record, diagnose, Jason decides extension) and
  requires `elapsed=` capture to price the next curve (t6 p5).
  Expected effect: caps are decisions made before the run,
  not negotiations during it.
