# Sage smoke extraction — GHA run 50854685859

Date extracted: 2026-12-21 (America/Los_Angeles). No git/Lean run by this extraction.

## Run identity

- Workflow: `heavy-slot`, run **50854685859**, status `completed`, conclusion `success`
- URL: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50854685859
- Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- Head sha: `1e3aa30e100a49f049173d011447b3ff87ef48b6` (matches `head:` line in artefact `slot.log`)
- Created `2026-12-21T17:10:36Z`, updated `2026-12-21T17:11:50Z`; job `slot` 1m5s
- Artefact: `heavy-slot-log` (377 files — workflow glob copies all `drafts/*.log`/`drafts/*.json`; only `slot.log` is authoritative)
- `slot.log` sha256: `bf42e82e2ba90b9b9457f3550fc050dc403d3e7dfdb3df387676248f3ddc5a1a`

## Authoritative slot.log (verbatim core lines)

```text
kind: sage
target: drafts/coleman_t8_export_fix.py
args:
head: 1e3aa30e100a49f049173d011447b3ff87ef48b6
Mem:            15Gi       2.2Gi       6.4Gi        45Mi       7.5Gi        13Gi
10.10
sage_version: 10.10
prec=10 kernel_dim=13 mv=-1 s=1
guard_prec=15 kernel_dim=13
wrote drafts/coleman_t8_p3_logD0_export_v2_gha.json
RESULT exit=0 schema=coleman_d0/v2 t=8 p=3 gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=14.23
Command being timed: "timeout 900 micromamba run -n sage-env python3 -u drafts/coleman_t8_export_fix.py"
Elapsed (wall clock) time (h:mm:ss or m:ss): 0:15.60
Maximum resident set size (kbytes): 290672
Exit status: 0
elapsed_seconds: 18
EXIT:0
```

## Acceptance check

Pre-registered acceptance: EXIT:0 + RESULT in artefact `slot.log` + JSON artefact +
`kernel_dim=13` + alpha0 pass rows = 1 + Sage 10.10.

| Criterion | Observed | Verdict |
|---|---|---|
| EXIT:0 in slot.log | `EXIT:0`, timed exit status 0 | PASS |
| RESULT line present | `RESULT exit=0 schema=coleman_d0/v2 t=8 p=3 gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=14.23` | PASS |
| Sage version | `sage_version: 10.10` (micromamba `sage-env`, `python3 -u` launcher) | PASS |
| kernel_dim=13 | 13 at prec=10 and guard_prec=15 | PASS |
| alpha0 pass rows = 1 | `alpha0_pass_rows=1`, `gate=alpha0_hol_mod3=1` | PASS |
| JSON artefact | `coleman_t8_p3_logD0_export_v2_gha.json` in artefact bundle | PASS |
| Stability / ortho | `stable=1 ortho=1` | PASS |

**Verdict: PASS.** Sage venue on GitHub Actions is now proven end-to-end
(after the two diagnosed toolchain failures and the refuse-overwrite
false failure 50854319273): micromamba sage=10.10, launch via
`micromamba run -n sage-env python3 -u <target>`, inner timeout 900,
elapsed 18s, peak RSS 290,672 kB, runner 15Gi/13Gi available.

## JSON identity

- Artefact `coleman_t8_p3_logD0_export_v2_gha.json` sha256:
  `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`
- Byte-identical to the already-landed in-tree
  `drafts/coleman_t8_p3_logD0_export_v2.json` (same sha256) — the GHA
  Sage run reproduces the local export exactly. The `_gha.json` copy is
  **not** in tree; landing it is redundant (identical bytes), parent's call.
- JSON fields spot-checked: `schema=coleman_d0/v2`, `t=8`, `p=3`,
  `prec=10`, `guard_prec=15`, `kernel_dim=13`.

## Ceiling / labels whole

Stage-1 Coleman logD0 export only, t8, p=3, gate alpha0-unit
(`alpha0_hol_mod3=1`), kernel_dim=13. This is a venue smoke + exact
reproduction; it is **not** a true-annihilator promotion, closes no
curve and no leaf, H2 remains open, nothing uploadable on this alone.
t8 remains certify-backed unconditional on the Selmer side; δ_class
untouched by this run.

## Next (parent)

Sage PASS unblocks the queued Coleman dispatches, parallel per target,
`kind=sage --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, caps 900
(C19 re-export cap 1800 parent freeze): t10 p3, t5 p5, t6 p5, t12 p5,
t11 p3, t14 p3 exporters + C19 re-export, each acceptance
EXIT:0 + RESULT + JSON + validator/mutation in same slot. Smoke
targets must write `_gha`-suffixed outputs absent from tree
(refuse-overwrite + landed export = guaranteed false failure, as in
50854319273).

## Friction footer

- Trouble: artefact bundle carries 377 files (stale sibling logs/JSON
  from the workflow glob); only `slot.log` + the named `_gha.json` are
  evidence for this run. Rule (already standing, reconfirmed): score
  slots from `slot.log` EXIT+RESULT and the scoped JSON sha only.
- Trouble: acceptance field name drift — card said
  `alpha0_hol_pass_rows=1`, RESULT emits `alpha0_pass_rows=1` with
  `gate=alpha0_hol_mod3=1` (JSON key is `alpha0_hol_pass_rows`).
  Rule: acceptance greps measured against the script's actual RESULT
  format before dispatch, not paraphrased.
- Measure: next Sage artefacts must be Coleman exporter slot logs with
  RESULT+JSON+validator, 0 new smoke sheets; venue is proven, do not
  re-smoke.
