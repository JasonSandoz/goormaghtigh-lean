# Delta FB probe t9 — GHA 50856883906 extraction

DELTA ONLY. No git/Lean run for this extraction.

- Run: `50856883906`, workflow `heavy-slot`, completed/success
- Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- Head: `2501fa6345e08d2d330754d507eb4c289dbea3bd`
- Created: `2026-12-21T17:21:49Z`, updated: `2026-12-21T17:22:41Z`
- Artefact: `heavy-slot-log` (id `17459894989`, 5764643 bytes, not expired)
- Authoritative file: artefact `slot.log`, sha256
  `416c2359fed4f9a73a262b83f68bac7d6eec1a8908cc7e32ae42c4863335bf51`, 45 lines
- Slot: `kind: python`, `target: drafts/delta_factorbase_double.py`,
  `args: --run-slot --t 9`, `env: DELTA_FB_AUTHORIZED=1`
- Runner: 15Gi total / 14Gi available; peak RSS 415828 kB;
  elapsed_seconds 7; `EXIT:0`

## RESULT verbatim (slot.log)

```text
START delta_fb t=9 c=0.0 gp=[2, 17, 3]
RESULT delta_fb_rung t=9 c=0.0 clgp=2 cyc=[2] fu=8 reg=436575628.83670325818572052815981599471 hR=873151257.67340651637144105631963198942 ms=178
START delta_fb t=9 c=0.6 gp=[2, 17, 3]
RESULT delta_fb_rung t=9 c=0.6 clgp=2 cyc=[2] fu=8 reg=436575628.83670325818572052815981599471 hR=873151257.67340651637144105631963198942 ms=710
START delta_fb t=9 c=1.2 gp=[2, 17, 3]
RESULT delta_fb_rung t=9 c=1.2 clgp=2 cyc=[2] fu=8 reg=436575628.83670325818572052815981599471 hR=873151257.67340651637144105631963198942 ms=1714
START delta_fb t=9 c=2.4 gp=[2, 17, 3]
RESULT delta_fb_rung t=9 c=2.4 clgp=2 cyc=[2] fu=8 reg=436575628.83670325818572052815981599471 hR=873151257.67340651637144105631963198942 ms=4155
RESULT delta_factorbase_double t=9 B=2 verdict=STABLE clgp_seq=2,2,2,2 hR_ratio_max=0 rungs=4 delta_paid=0 grh=1 evidence_only=1
EXIT:0
```

## Reading

- Acceptance shape PASS for the probe slot: `EXIT:0` + production RESULT
  lines in artefact `slot.log` (not workflow conclusion alone).
- Factor-base doubling probe at t=9: rungs c = 0.0, 0.6, 1.2, 2.4 all give
  `clgp=2 cyc=[2] fu=8`, identical regulator and hR
  (`hR_ratio_max=0`), verdict `STABLE`, `clgp_seq=2,2,2,2`, rungs=4.
  No jump in computed class number and no regulator drop when the
  factor base is enlarged — no missing 2-class of moderate norm surfaced
  by this probe.
- GP version logged as `gp=[2, 17, 3]` on every rung.
- Per-rung wall (script ms): 178 / 710 / 1714 / 4155; slot elapsed 7s.

## Ceiling whole

Evidence only: `delta_paid=0 grh=1 evidence_only=1`. STABLE is never
quoted as a `delta_class<=B` proof (script header, line 45); t=9 remains
GRH-conditional, B=2, `delta_class<=2` still open. This probe pays
nothing toward delta; it only fails to detect a missing class at these
factor-base sizes. Closes no curve/leaf, nothing uploadable.

## Friction footer

- Trouble: artefact bundle carries hundreds of stale sibling logs/json
  (workflow glob); only `slot.log` is authoritative — scored that file
  alone, sha256 recorded above.
- Trouble: none in the slot itself; RESULT present at EXIT:0, head sha
  in slot.log matches run headSha.
- Rule: FB-probe STABLE quoted only with `delta_paid=0 evidence_only=1`
  in the same sentence.
- Measure: next delta artefact is a gate log (certify/BDDF constants),
  0 new FB-probe sheets.
