# GHA results 2026-12-21 09:05 PST — ALL FOUR VOID (wrong branch)

Artefacts downloaded and inspected. Every run: conclusion `success`,
`EXIT:0`, elapsed 0s, **no RESULT line** — missing RESULT = failure.
Cause identical in all four slot.logs: dispatched without
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, so checkout was
default branch head `9ac88bcaf0f58d67cc9c12cf48bbe9701c072dc0`, where
the target files do not exist. GP prints error, skips file, exits 0.

| lane | run | target | RESULT | verdict |
|---|---|---|---|---|
| δ t11 Slot V | 50853150356 | drafts/t11_sgen_valuations.gp | none — `error opening input file` | VOID, redispatch --ref R1.H2 cap300 |
| δ t12 Slot V | 50853097135 | drafts/t12_sgen_valuations.gp | none — `error opening input file` | VOID, redispatch --ref R1.H2 cap300 |
| δ t14 Slot V | 50853104014 | drafts/t14_sgen_valuations.gp | none — `error opening input file` | VOID, redispatch --ref R1.H2 cap300 |
| t3 Selmer | 50853120304 | drafts/t3_selmer_fast_v3.gp | none — `error opening input file` | VOID, redispatch --ref R1.H2 cap900 |

Ceiling: zero math paid. δ_class still unbounded (tightest B=2),
t3 kerDim unmeasured, H2 open ~81%/55% judgement, nothing uploadable.
Expected on redispatch (pre-registered, not results): t11 rankV=15
kerVdim=11, t12 rankV=27 kerVdim=12, t14 rankV=33 kerVdim=14,
t3 kerDim=1 with FAIL_ker_above_threshold.

## Friction footer
- Trouble: dispatch cards omitted `--ref`; `gh workflow run` defaults
  to default branch, GP missing-file exits 0, run shows success.
  Same false-green class as paircheck syntax EXIT:0/no RESULT.
- Rule: every dispatch names `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
  explicitly; acceptance = RESULT in artefact slot.log + head sha
  equals dispatched head, never run conclusion/EXIT alone. Workflow
  should fail closed if target file absent (`test -f "$target"`).
- Measure: next dispatch batch artefact heads + RESULT presence 4/4.
