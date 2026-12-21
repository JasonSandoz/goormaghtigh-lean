# swarm92 7/10 — Coleman Tier C JSON landing state (t5/t6/t11/t12/t14)

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Sources: `drafts/swarm90_coleman10.md` (Tier C definition +
5 rows), `drafts/swarm89_coleman_count.md`, banked slot logs
`drafts/banked_20261221_coleman_*.log`, in-tree JSON listing
(re-checked this sheet), swarm92 sheets to date (no Coleman
landing mentioned). Run/head/RESULT quoted as triples; tier
quoted with every PASS.

## Landing state: 0 of 5 landed; unchanged since swarm90

In-tree Coleman JSONs remain exactly the original four —
`drafts/coleman_t{7,13,19}_p3_logD0_export.json` +
`coleman_t8_p3_logD0_export_v2.json` (re-listed this sheet).
**No Tier C JSON (t5/t6/t11/t12/t14) is in-tree, and no
validator or mutation result for any of the five is banked
in drafts/logs.** All five remain Tier C: exporter-only
PASS, validator + mutation + JSON landing all owed. (Plus
t10 Tier A, also artefact-only: 6/10 Stage-1 JSONs not
in-tree; this sheet scopes the Tier C five.)

| curve | run / head | RESULT (exporter) | sha quoted? | owed |
|---|---|---|---|---|
| t12 | 50855166975 @`10b5dbc` | p5 prec10 kernel_dim=21 stable=1 ortho=1 GRH=1 | yes `6c05ad93…0067d` | land JSON, sha-verify, validator --strict, mutation |
| t5 poly | 50856229496 @`983bfd9` | p5 prec10 kernel_dim=7 `PASS_ALPHA0_C0_POLYGON_V1` c0_v5=1,1 GRH=0 stable=1 ortho=1 | yes `1f2e9941…58147` | same |
| t6 poly | 50856235692 @`983bfd9` | p5 prec10 kernel_dim=9 `PASS_ALPHA0_C0_POLYGON_V1` stable=1 ortho=1, no GRH/schema field (ambient GRH=0, zero-slack kerDim=3=thr) | yes `ebcc3e0b…cf85` | same **+ v1 scalar-c0 → v2 dict-c0 adapter or validator-v1 path first** |
| t11 prec12 | 50856548133 @`6f1106b` | p3 prec12/guard20 kernel_dim=19 alpha0_hol_mod3=1 GRH=1 stable=1 ortho=1 EXIT:0 (banked log RESULT re-read this sheet) | **no** — take from artefact | same + prec12/K=12 consumer check |
| t14 prec12 | 50856555637 @`6f1106bd` | p3 prec12/guard20 kernel_dim=25 alpha0_hol_mod3=1 alpha0_pass_rows=1 A_full_pass_rows=25 gate_row=0 GRH=1 stable=1 ortho=1 EXIT:0 (banked log RESULT re-read this sheet) | **no** — take from artefact | same + prec12/K=12 consumer check |

Validator exists in-tree (`drafts/coleman_validator_v2.py`,
accepts any guard>prec per swarm89/90) — the owed step is
not tooling, it is artefact retrieval + running it. t10 is
the bundle template (validator `PASS_ALL_DISKS` + mutation
rejected; quote verdict, not its anomalous `pass=0` field).

## Bottleneck: landing, not validation; and it gates promotion entry

- **The binding constraint is artefact access/landing, not
  compute.** Three rows (t12/t5/t6) already carry shas, so
  landing is copy + sha-verify + validator + mutation —
  minutes of work once someone with artefact access runs
  it. t11/t14 additionally need sha taken from artefact
  (slot logs quote none — verified in banked logs this
  sheet) before the same steps. Nothing here needs a new
  exporter run, a prec change, or heavy CAS.
- **Why it matters:** Stage-1 = 10/16, promotions /
  true-Ann / closed = 0. Tier C rows cannot enter
  true-annihilator intersection recomputation (promotion
  gate step 2, behind t8 Gate1) until JSONs land and
  Tier C→A validates. Every new exporter dispatch before
  landing grows the backlog (swarm90 rule: no new Coleman
  dispatch while Tier-C backlog >0 unless bundle-shaped,
  t10 shape — validator+mutation+sha in-slot).
- **Per-row extra gates, in landing order:** t12/t5 are
  cleanest (sha in hand, no schema/prec caveat) — land
  first as the pipeline proof. t6 is blocked on the
  v1→v2 c0 adapter decision (or explicit validator-v1
  path); do not land-and-validate t6 against v2 blind —
  a schema FAIL there would be uninterpretable. t11/t14
  need the K=12 consumer check (any promotion consumer
  assuming frozen K=10) plus guard-span-stability caveat
  travelling into promotion; validator v2 itself accepts
  prec12.
- **Failure semantics (pre-registered):** a validator FAIL
  on landing demotes that row's tier; it does not un-bank
  the exporter run or move Stage-1 count 10. A sha
  mismatch on t12/t5/t6 means artefact ≠ banked run —
  stop, do not validate a substitute JSON under the
  banked run id.
- **Not in scope / unchanged:** C19 conforming re-export
  still owed (50855187022 EXIT:1, precision 11<12, raise
  internal_guard); t15–t18/t4 no export; t9 rescue-blocked,
  do not queue; t8 Gate1 (main) remains sole
  promotion-critical item, unaffected by landing.

Next, in order: (1) land t12 + t5 (sha-verify → validator
--strict → mutation, t10 bundle shape); (2) land t11 + t14
(sha from artefact first, K=12 check); (3) t6 adapter
decision, then land; (4) only then new Coleman dispatches,
bundle-shaped. Measure: next Coleman sheet Tier C ≤2 and
falling, 0 rows without sha.

FOLD: Tier C landing state unchanged since swarm90 — 0/5
landed. In-tree Coleman JSONs still exactly C7/C13/C19/t8;
t12 (50855166975, sha 6c05ad93…0067d), t5-poly (50856229496,
sha 1f2e9941…58147), t6-poly (50856235692, sha
ebcc3e0b…cf85, v1-c0 adapter owed), t11-prec12 (50856548133,
no sha), t14-prec12 (50856555637, no sha) all exporter-only,
validator+mutation+landing owed; validator v2 already
in-tree. Bottleneck is artefact landing, not compute:
t12/t5 cleanest, land first; t11/t14 sha-from-artefact +
K=12 check; t6 adapter decision before validating.
Stage-1=10/16, promotions=0; Tier C rows cannot enter
true-ann recomputation until landed Tier C→A. Validator
FAIL demotes tier only, count unmoved; sha mismatch =
stop, no substitute JSON.
Friction: (1) landing backlog sat at 5 across swarm90→92
while other swarms ran — artefact landing has no owner
slot in the swarm pattern (everyone scopes a sheet, nobody
scopes the copy); rule: each swarm assigns one landing
slot until Tier C = 0, measure next sheet Tier C <5.
(2) t11/t14 slot logs still quote no sha, so landing
cannot even be sha-verified from drafts alone — exporter
RESULT must print sha256 of written JSON in-slot (t10
bundle shape mandatory, swarm90 rule, still unapplied to
the two newest rows). (3) This sheet re-derived state from
swarm90 + re-listing because no landing ledger exists;
one-line-per-row ledger updated at landing would make
Tier C state O(1) to fold.
