# t4/t5 generic Selmer verifier report (2026-12-19, swarm4 4/10)

Scope: light Python only. No Lean, no git, no heavy CAS, nothing committed.
Only this file created; the t5 JSON was extracted to `/tmp` only.

## Inputs

- t4: `drafts/t4_selmer_fast.json` (present in repo).
  Export self-description: `schema="t4-fast-v1"`, `t=4`, `genus=3`,
  `degree=7`, `ambientDim=14`, `descentPrimes=[2,3,23,282809]`,
  `rank=13`, `kerDim=1`, `threshold=1`, `slack=0`, `kerDimUpper=1`,
  `isoUsed=0`, `depUsed=0`, `clgpOrder=1`,
  `gate="PASS_threshold1_ker_eq_d0"`.
  Its own `provenance.flags` say, verbatim in substance:
  `GRH-CONDITIONAL (bnfinit uncertified in-script; separate capped
  bnfcertify owed, merge before unconditional claim); ... generic
  verifier schema-v2 adapter owed`.
- t5: no `drafts/t5_selmer_fast.json` in repo. The single `JSON {...}`
  line of `drafts/pari_20261219_t5_selmer_fast1.log` was extracted to
  `/tmp/t5_selmer_fast.json` (not written into the repo).
  Export self-description: `schema="t5-selmer-fast-v1"`, `t=5`,
  `deg=9`, `amb=15`, `Sfin=[2,3,16739804569]`, `rank=13`, `kerDim=2`,
  `threshold=2`, `slack=0`, `kerDimUpper=2`, `isoUsed=0`, `depUsed=0`,
  `clgpOrder=1`, `fuCount=4`, `gate="PASS"`, `GRH=1`,
  `certify="skipped-separate-capped-step"`, flags include
  `not schema-v2, verifier owed` (and: second kernel vector
  UNIDENTIFIED, never label d3 without D3 descent coords).

## Exact verifier verdicts

Command: `python3 drafts/generic_selmer_verifier.py <export>`
(and repeated with `--canonical`; identical outcome).

- t4 (`drafts/t4_selmer_fast.json`): **FAIL, exit 1**
  ```
  ERROR: schemaVersion: expected 2, got None (per-t v1 exports are not accepted; re-export schema v2)
  drafts/t4_selmer_fast.json: FAIL (1 errors, 0 warnings)
  ```
- t5 (`/tmp/t5_selmer_fast.json`, extracted from log): **FAIL, exit 1**
  ```
  ERROR: schemaVersion: expected 2, got None (per-t v1 exports are not accepted; re-export schema v2)
  /tmp/t5_selmer_fast.json: FAIL (1 errors, 0 warnings)
  ```
- `--canonical` on both: same single schemaVersion error, FAIL, exit 1.

This is a schema gate, not a mathematical failure: the verifier
(`drafts/generic_selmer_verifier.py`, schema-v2 only by design, fails
loudly on v1 shapes rather than guessing) rejects both per-t v1
exports before any finite check runs. So **none** of the exported
finite data — matrix/kernel identities, rank/kerDim/threshold
arithmetic, d0, local witnesses, cond1/sigma, certify-flag consistency
— is verifier-checked for t4 or t5 by this run. The kerDim/threshold/
gate numbers above are exporter-asserted only.

## Is the t4/t5 "unconditional" claim verifier-backed?

**No.** Two separate gaps, either of which suffices:

1. **Verifier gap.** As above, the generic verifier does not accept
   either export at all (schema v1 vs required schemaVersion 2), so it
   backs neither the finite Selmer data nor any certify-flag
   consistency. A schema-v2 re-export (general exporter) or a v1
   adapter is owed — exactly what both exports' own flags already say.
   Note also the verifier's stated limit: even a schema-v2 PASS never
   upgrades a GRH-CONDITIONAL export to unconditional; class-group
   certification stays a provenance flag, not a checked item.

2. **Certify not merged into the exports.** The separate certify logs
   do show success:
   - `drafts/pari_20261219_t4_certify2.log`:
     `RESULT t4_certify mode=full cert=1 clgp=1 fu=3 total_ms=41`
     (the earlier `pari_20261219_t4_certify.log` contains only a stack
     warning and `EXIT:0`, no RESULT line — do not cite it alone).
   - `drafts/pari_20261219_t5_certify.log`:
     `RESULT t5_certify mode=full cert=1 clgp=1 fu=4 total_ms=151`
   These are consistent with the exports' asserted `clgpOrder=1` (and
   t5 `fuCount=4`; t4 log fu=3), but neither export records them:
   t4's flags still say GRH-CONDITIONAL with merge owed, and t5's JSON
   still carries `GRH=1`, `certify="skipped-separate-capped-step"`.
   Until a schema-v2 export is produced with certify mode/result
   recorded in-export (so the verifier's certify-flag consistency
   check can run), "t4/t5 unconditional" rests on manually pairing a
   GRH-conditional v1 export with a separate certify log — plausible,
   but **not verifier-backed**, and it should not be quoted as
   verifier-checked/unconditional in status or Lean-facing material.

## Next step (for the queue, not done here)

Re-export t4 and t5 via the general schema-v2 exporter with certify
recorded in-export (mode 2 / result 1 if that is what the certify logs
represent), then run
`python3 drafts/generic_selmer_verifier.py --canonical <export>`
and require exit 0 before any unconditional wording. That is a CAS
rerun, outside this light task.

## Friction footer

- Slowed: t5 has no JSON file in `drafts/` — only a `JSON {...}` line
  inside its PARI log; had to extract to `/tmp` (per brief) before the
  verifier could be run at all. A `t5_selmer_fast.json` sibling to
  `t4_selmer_fast.json` would remove this step.
- Slowed: two t4 certify logs, only `..._certify2.log` has the RESULT
  line; `..._certify.log` is stack-warning + `EXIT:0` only and is easy
  to miscite as the certify evidence.
- Guessed: nothing mathematical; verdicts are the verifier's exact
  stdout/exit codes. Whether the separate `cert=1` logs certify the
  identical bnf data used inside the Selmer runs is asserted by
  matching clgp/fu only — the logs carry no disc/index to cross-check
  against the exports, which is part of why the merge must happen
  in-export.
- Rule candidate for agents.md: an export whose flags say
  "adapter/verifier owed" or "merge before unconditional claim" must
  not be summarised elsewhere as unconditional/verifier-backed until
  a schema-v2 export + `--canonical` PASS (exit 0) is on disk; cite
  the certify log with a RESULT line, never a bare `EXIT:0` log.
