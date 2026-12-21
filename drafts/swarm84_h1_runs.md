# swarm84 3/10 — R1.H1 runs identification

Checked 2026-12-21 ~09:05 PST via light `gh run view`/`gh api` only (no Lean/git/heavy/dispatch).
All six: workflow `heavy-slot`, event `workflow_dispatch`, created 2026-12-21T17:02:49–17:03:10Z
(09:02–09:03 PST), all completed within ~1.5 min. Kind/target from the `Run slot` log header
(`kind:`/`target:`/`args:` lines; args empty in all five that reached Run slot).

| run id | branch @ head | kind | target (inner timeout) | result |
|---|---|---|---|---|
| 50853097135 | R1.H1 @ 9ac88bc | gp | drafts/t12_sgen_valuations.gp (300s) | conclusion=success, EXIT:0, elapsed 0s — VACUOUS: `*** error opening input file` / `... skipping file` |
| 50853104014 | R1.H1 @ 9ac88bc | gp | drafts/t14_sgen_valuations.gp (300s) | conclusion=success, EXIT:0, elapsed 0s — VACUOUS: same missing-file error |
| 50853111127 | R1.H1 @ 9ac88bc | python | drafts/t18_b_gha_wrapper.py (1800s) | conclusion=failure, EXIT:2, elapsed 0s — `can't open file ... No such file or directory` |
| 50853120304 | R1.H1 @ 9ac88bc | gp | drafts/t3_selmer_fast_v3.gp (900s) | conclusion=success, EXIT:0, elapsed 0s — VACUOUS: same missing-file error |
| 50853150356 | R1.H1 @ 9ac88bc | gp | drafts/t11_sgen_valuations.gp (300s) | conclusion=success, EXIT:0, elapsed 0s — VACUOUS: same missing-file error |
| 50853164265 | **R1.H2** @ 625ad80 | sage | UNKNOWN (never reached Run slot; inputs not exposed by API/log) | conclusion=failure — died in `Sage version report`: `sage: command not found`, exit 127; Run slot skipped, no artifact |

URLs: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/<id> for each id above.
Artifacts: first five each uploaded `heavy-slot-log` (~700 B); 50853164265 none.

## Interpretation

- The first five are H2 targets (t3/t11/t12/t14/t18 drafts) dispatched on the **R1.H1 branch**
  (head 9ac88bcaf0f58d67cc9c12cf48bbe9701c072dc0), where those files do not exist. All five
  target files DO exist in the local working tree — they are simply not on that branch/head.
  So none of the five computed anything; the four gp "successes" are false greens because
  `gp -q <missing>` prints an error but exits 0, while python correctly exits 2.
- 50853164265 is not an H1 run at all: R1.H2 @ 625ad8025855221723a46b43a958f0ca1a302d23,
  kind=sage (inferred from steps: Lean/PARI skipped, micromamba Sage install ran). It failed
  before Run slot because `sage` is not on PATH in the `Sage version report` step (micromamba
  env not activated for later steps) — a heavy-slot.yml sage-path bug, independent of target.
  Its target cannot be recovered from gh API/log; only the dispatcher knows it.
- Fix direction (for main agent, not done here — out of scope): re-dispatch the five on R1.H2
  after the target files are on that branch head; make gp mode fail on missing target
  (e.g. `test -f "$target"` guard in Run slot) so vacuous EXIT:0 cannot recur; fix sage PATH/
  activation in heavy-slot.yml before any further sage dispatch.

FOLD: 5 runs (50853097135/50853104014/50853120304/50853150356 gp + 50853111127 python) = H2 t12/t14/t3/t11/t18 targets wrongly dispatched on R1.H1@9ac88bc, all missing-file, 4 vacuous EXIT:0 "success" + 1 EXIT:2 failure, zero computation; 50853164265 = R1.H2@625ad80 sage, target unrecoverable, failed pre-slot `sage: command not found` (127). Do not count any as results; re-dispatch on H2 + add missing-file guard + fix sage PATH.
Friction: `gh run view --json` exposes no workflow_dispatch inputs, so kind/target required streaming full `--log` and grepping the Run-slot header (and is unrecoverable when a run dies before Run slot, cf. sage run); gp's exit-0-on-missing-file makes conclusion=success untrustworthy without log inspection — smallest rule: never report a heavy-slot gp success without checking elapsed>0 / no `error opening input file` in log.
