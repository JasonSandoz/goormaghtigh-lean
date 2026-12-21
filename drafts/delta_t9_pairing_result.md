# Delta t9 pairing result — GHA 50860145612

DELTA ONLY. Scored 2026-12-21 from artefact `slot.log` alone
(438-entry bundle; stale siblings ignored), banked as
`drafts/banked_20261221_t9pairing_50860145612.log`,
sha256 `a6efe19dcab2bbcf9d6d89b580c5ad30056030966936658f4e01cad828aff92d`,
5198 lines / 1830873 bytes. No git/Lean run by scorer.

## Slot

- Run 50860145612, heavy-slot, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  head `2164995deb7cc2593a64caf059a6d7bb2c34536e` (slot.log `head:`
  matches run headSha), conclusion success.
- `kind: gp`, `target: drafts/bddf_t9_pairing.gp`, GP `[2, 17, 3]`,
  inner timeout 1800, elapsed_seconds 9, peak RSS 25996 kB, `EXIT:0`.
- Producer RESULT (not trusted for scoring):
  `RESULT bddf_t9_pairing_gp candidates=5144 paired0=2572 paired1=2572 skipped=0 B0=50000 delta_paid=0 grh=1`
- `stage bnfinit_done clgp=2 cyc=[2] fu=8` — computed (GRH) class
  group shape as expected; coverage in Cl_comp proves no true
  coverage, the exact ratio witnesses below are the certificate.
- Record counts in slot.log: 5144 `PAIRED`, 0 `SKIP`;
  e=0: 2572, e=1: 2572.

## Exact verification (independent, no bnf trust)

`python3 drafts/bddf_t9_pairing.py --verify-log <slot.log>` rc=0
(~18s). Per record: p prime, p<=50000, p not in S_fin, g(r)=0 mod p,
beta=alpha (e=0) resp. alpha/a10 (e=1, a10 pinned from export,
N(a10)=-3/23 asserted) with exact |N(beta)|=p resp. p/3 and ideal
inclusion beta in p resp. 3*beta,(z-1)*beta in p against the
in-code-proved integral basis ZK, forcing (beta)=p resp.
(beta)q=p for q=(3,z-1), i.e. [p]=0 resp. [p]=[q] in Cl_true.

```
RESULT bddf_t9_pairing_verify records=5144 dupes_dropped=0 verified=5144 verified_e0=2572 verified_e1=2572 rejected=0 unverified=0 W_paired_plateau=25.4619 A=6.125 B_taper=13.375 B0=50000 pass=1 scorer_paired_extension_owed=1 delta_paid=0 grh=1
```

Every candidate certified; pairing recovered the e=1 half that
principal-only reduction skipped (e=1 weight 14.6520 of the
25.4619 at density-opt plateau; e=0 weight 10.8099).

## Margin arithmetic (scorer functions, PAIRED extension still owed)

`drafts/bddf_certified_scorer.py` does not yet parse PAIRED, so the
margin below is arithmetic with its own `s_ideals`/`ceiling`/`W`
functions over the verified record list (W_S exact at t9: 23 S
ideals, omitted=[]; ceiling exact, -r1=-1), not a scorer RESULT.
Scorer PAIRED extension remains owed before this is a gate artefact.

```
density_opt   A=6.125 B_taper=13.375 W_S=6.070903 W_paired=25.461925 W_cert=31.532828 ceil=23.386508 margin=+8.146320 margin_excl_S=+2.075417 frac_needed=1.470461
certified_opt A=8.0   B_taper=17.25  W_S=6.131404 W_paired=27.853720 W_cert=33.985124 ceil=25.105483 margin=+8.879641
```

Numeric BDDF gate closes at t9 with large slack: margin +8.15 at
density-opt f, and +2.08 even excluding all free S weight, so the
result does not hinge on the G_S-contains-S accounting. Choosing f
after seeing the prime data (certified_opt) is legitimate; a
certificate fixes that f.

## Ceiling whole

`delta_paid=0 grh=1`. This closes the numeric gate only:
delta_class(t9)<=2 is NOT yet paid. Still owed before any delta
claim: Poitou/BDDF explicit formula in Lean (absent from Mathlib),
quotient/H_known accounting tying [p]=0/[p]=[q] records to
splitting in the putative degree-8 unramified Cl_S quotient, and
the certified-scorer PAIRED extension as the gate artefact.
GRH label retained whole; closes no curve/leaf, nothing uploadable.
Next artefact: scorer PAIRED extension re-scoring the banked log
to a RESULT line, then Poitou formalisation pricing.

## Friction footer

- Trouble: /tmp was 100% full (512M, stale artefact bundles from
  earlier extractions), `gh run download` died mid-extract. Worked
  around by downloading the artefact zip to workspace scratch and
  extracting only `slot.log` via zipfile; scratch deleted after
  banking. Rule: extract slot.log only from the zip, never expand
  the 438-entry bundle; banked log + sha256 is the evidence.
- Trouble: scorer cannot parse PAIRED, so margin here is manual
  arithmetic over verified records, labelled as such — not quoted
  as a scorer RESULT. Measure: next artefact is the scorer
  extension RESULT on the banked log, 0 new pairing sheets.
