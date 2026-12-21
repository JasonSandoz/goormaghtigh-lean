# swarm93 latest run — GHA 50860145612: bddf_t9_pairing, EXIT:0, already banked

Scored from artefact `slot.log` only (bundle sibling logs ignored).

## Identity / RESULT / EXIT

- Run 50860145612, heavy-slot, workflow_dispatch, completed/success,
  created 2026-12-21T17:38:58Z, updated 17:40:12Z,
  head `2164995deb7cc2593a64caf059a6d7bb2c34536e`,
  branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- kind: gp, target: `drafts/bddf_t9_pairing.gp`, args: (none),
  command `timeout 1800 gp -q drafts/bddf_t9_pairing.gp`
- slot.log sha256 `a6efe19dcab2bbcf9d6d89b580c5ad30056030966936658f4e01cad828aff92d`,
  1,830,873 bytes, 5198 lines, elapsed_seconds: 9, peak RSS 25996 kB, **EXIT:0**
- Verbatim:
  - `START bddf_t9_pairing_gp gp=[2, 17, 3] candidates=5144 B0=50000`
  - `stage bnfinit_done clgp=2 cyc=[2] fu=8 elapsed_ms=148`
  - `RESULT bddf_t9_pairing_gp candidates=5144 paired0=2572 paired1=2572 skipped=0 B0=50000 delta_paid=0 grh=1`

## Bank-or-report: REPORT (already banked, byte-identical)

`drafts/banked_20261221_t9pairing_50860145612.log` already exists in-tree
(concurrent sibling banked it during this check) with the identical sha256
`a6efe19d...aff92d` and size as the artefact slot.log. No duplicate banked;
this file is the report of record for swarm93 1/10.

## Meaning

- BDDF t9 pairing reduction batch B0=50000 is complete: all 5144 candidates
  paired, 2572 principal (e=0) + 2572 paired against q=(3,z-1) (e=1),
  skipped=0, each with an explicit alpha witness in the log
  (power-basis Mod form; verifier in `drafts/bddf_t9_pairing.py`, not run here).
- The run's own labels `delta_paid=0 grh=1` are stale on arrival: t9
  cert=1 / delta_class(t9)=0 just landed separately (run 50854840015,
  `drafts/delta_certify_verdict.md`), so the t9 field data under this pairing
  (clgp=2 cyc=[2] fu=8) is now GRH-free. This run alone closes no leaf;
  next step is verifier/scorer integration of the 5144 witnesses, not a re-run.

FOLD: artefact bundle is 22MB of mostly sibling banked logs — download to
workspace scratch only (/tmp 99% full), score slot.log by sha, check for an
existing identical banked file before banking (sibling race), delete scratch
same turn. Done here.
