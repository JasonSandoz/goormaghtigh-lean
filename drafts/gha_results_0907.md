# GHA RESULT artefacts — extracted 2026-12-21 ~09:07 PST

Acceptance: artefact `slot.log` RESULT + EXIT, missing RESULT = failure
(GP exits 0 on user error; workflow `success` alone is not a pass).
All runs kind=gp, gp_version=[2,17,3] on runner.

| Run | Target | Head | RESULT (verbatim) | EXIT | Elapsed | Peak RSS kB | Verdict |
|---|---|---|---|---|---|---|---|
| 50853710976 | drafts/delta_class_t12_probe.gp | e2516a15 | — none — `FAIL gram diag`, GP user error, file skipped | 0 (masked) | 0s | 18692 | **FAILURE** missing RESULT |
| 50853704748 | drafts/t18_sgen_valuations.gp | e2516a15 | `RESULT t18_valuations rankV=30 kerVdim=18 permBlock=1 unitValsZero=1 decPinned=1` | 0 | 0s | 28172 | PASS, = pre-registered |
| 50853698146 | drafts/t17_sgen_valuations.gp | e2516a15 | `RESULT t17_valuations rankV=14 kerVdim=17 permBlock=1 unitValsZero=1 decPinned=1` | 0 | 4s | 31732 | PASS, = pre-registered |
| 50853874604 | drafts/t11_sgen_valuations.gp | b7c0f00c | `RESULT t11_valuations rankV=15 kerVdim=11 permBlock=1 unitValsZero=1 decPinned=1` | 0 | 0s | 20020 | PASS, = pre-registered |
| 50853882643 | drafts/t12_sgen_valuations.gp | b7c0f00c | `RESULT t12_valuations rankV=27 kerVdim=12 permBlock=1 unitValsZero=1 decPinned=1` | 0 | 0s | 22372 | PASS, = pre-registered |
| 50853889662 | drafts/t14_sgen_valuations.gp | b7c0f00c | `RESULT t14_valuations rankV=33 kerVdim=14 permBlock=1 unitValsZero=1 decPinned=1` | 0 | 0s | 24020 | PASS, = pre-registered |
| 50853898897 | drafts/t3_selmer_fast_v3.gp | b7c0f00c | `RESULT t3_selmer schemaVersion=2 rank=7 kerDim=1 threshold=0 slack=-1 kerDimUpper=1 gate=FAIL_ker_above_threshold Md0ok=1 kerEqD0=1 certOk=1 certifyMode=2 certifyResult=1 sigma_rank=7/7 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t3_selmer_fast_v3.json` | 0 | 2s | 23852 | PASS shape (kerDim=1, FAIL gate expected at threshold 0) |

URLs: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/<id>

## Readings / ceilings

- δ Slot V t11/t12/t14/t17/t18 all land exactly on pre-registration
  (rankV = |S_K|, kerVdim = t, permBlock/unitValsZero/decPinned = 1):
  s=0 S-unit identification only. Pays **nothing** toward δ_class ≤ slack
  (tightest t9/t12 B=2); δ_class remains unbounded. Slot V set now
  C7/C13/C19/t10/t11/t12/t14/t15/t16/t17/t18 complete.
- t3 Selmer: kerDim=1 = expected PASS shape, cond1=1, isoUsed=0,
  certifyMode=2/certifyResult=1 (unconditional), clgp trivial.
  Artefact JSON sha256
  `f963fb6994fd491628cef43fd63dbe86386832db59f1c1673537f4dd305b0bb6`;
  `drafts/t3_selmer_fast_v3.json` is **not in the repo tree** — main must
  land it from the artefact before downstream briefs cite it. Threshold 0
  fails by design; genus-2 route is Coleman p=13, closes no leaf.
- delta_class_t12_probe: `FAIL gram diag` at assert Gram[i,i]==0 —
  embedded gram2 diagonal is not zero (either export gram includes
  self-pairing convention or transcription/shape error). Probe paid
  nothing; fix = re-derive gram convention from t12 export, do not just
  drop the assert. Workflow reported success/EXIT:0 — GP error masking,
  caught only by missing RESULT.

## Friction footer

- Trouble: artefact bundle copies all `drafts/*.log`+`*.json` (~100 files
  per run), so extraction downloads mostly stale siblings; slot.log is
  the only authoritative file. Rule: extractors read slot.log first,
  RESULT-required; consider narrowing workflow copy glob to slot.log +
  target-named outputs.
- Trouble: GP user error → EXIT:0 → workflow success (t12 probe).
  Rule stands: missing RESULT = failure, never quote workflow conclusion.
- Measure: next extraction, count runs with RESULT in slot.log / total;
  target 7/7 after gram fix.
