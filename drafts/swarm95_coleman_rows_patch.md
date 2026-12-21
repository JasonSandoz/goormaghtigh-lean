# swarm95 replacement — Coleman ROWS patch for swarm94_coleman_land_prep.py

Scope ONLY this file. Light read-only authoring: NO Lean/git/heavy/
GHA dispatch/download, script NOT edited or run here. Source:
`drafts/swarm95_coleman_landing_audit.md` (0/5 TierC landed,
Stage-1 10/16 artefact-counted / 4/16 in-tree, promotions/
true-Ann/closed=0), `drafts/swarm94_coleman_land_prep.py` (468
lines, full read), `drafts/swarm94_t6_adapter.py` (CLI/RESULT/
`adapted_from`), `drafts/coleman_results_0920.md` (t10/t6 names).
This sheet is the diff main applies in three staged patches.
Ceiling whole throughout: landing + validator `--strict` PASS =
TierC→A Stage-1 only, `stage1=1 true_ann=0`, closes/promotes
nothing; GRH labels travel unchanged; sha mismatch = STOP, never
validate/land a substitute under a banked run id; missing RESULT
= failure; validator FAIL demotes that row's tier only.

## Two traps in the current script (patch with any new row)

1. `self_test()` asserts `canonical_name.startswith(
   f"coleman_{key}_p5_")` — hard-coded p5. t10/t11/t14 are p3;
   adding them without this fix fails self-test on a correct row.
2. CLI is hard-coded to the pipeline-proof pair: `--only`
   choices `["t12","t5"]`, default keys `["t12","t5"]`, explicit
   `--t12-src/--t5-src` only. Keep the default pair unchanged
   (adding rows to `ROWS` must not silently make the t12+t5 run
   require four more artefacts); make `--only` repeatable.

## Common hunk (apply once, with Patch 1)

```diff
     for key, row in ROWS.items():
         assert len(row["sha256"]) == 64, key
-        assert row["canonical_name"].startswith(f"coleman_{key}_p5_")
+        assert all(c in "0123456789abcdef" for c in row["sha256"]), key
+        assert row["canonical_name"].startswith(
+            f"coleman_{key}_p{row['p']}_")
```

The hex assert is load-bearing: a `<FILL_...>` placeholder row
(Patches 2–3 templates below) must fail self-test, never land.
Placeholder rows are NEVER committed/applied as-is.

```diff
     ap.add_argument("--t12-src", help="explicit t12 JSON path")
     ap.add_argument("--t5-src", help="explicit t5 JSON path")
-    ap.add_argument("--only", choices=["t12", "t5"])
+    ap.add_argument("--t10-src", help="explicit t10 JSON path")
+    ap.add_argument("--t11-src", help="explicit t11 JSON path")
+    ap.add_argument("--t14-src", help="explicit t14 JSON path")
+    ap.add_argument("--t6-src", help="explicit ADAPTED t6 JSON path")
+    ap.add_argument("--only", action="append",
+                    choices=sorted(ROWS),
+                    help="row key (repeatable); default t12,t5")
     args = ap.parse_args(argv)
     if args.self_test:
         return self_test()
-    keys = [args.only] if args.only else ["t12", "t5"]
-    explicit = {"t12": args.t12_src, "t5": args.t5_src}
+    keys = list(dict.fromkeys(args.only)) if args.only \\
+        else ["t12", "t5"]
+    explicit = {"t12": args.t12_src, "t5": args.t5_src,
+                "t10": args.t10_src, "t11": args.t11_src,
+                "t14": args.t14_src, "t6": args.t6_src}
```

Also update the module docstring title/usage (currently "t12 + t5
only") in the same patch; extra keys in a row dict are ignored by
`check_row`/`land_row`/`process`, so provenance fields below are
safe. After every patch: `python3 drafts/swarm94_coleman_land_prep.py
--self-test`, bank verbatim:

```
RESULT swarm94_coleman_land self_test=1 pass=1 toy=1 downloads=0 landed_real=0
```

Anything else (or no RESULT) = patch not applied; do not proceed
to artefact runs.

## Patch 1 — t10 (landable as soon as artefact dir exists)

Already TierA in-slot (validator PASS + mutation rejected,
50855146595); landing re-runs both on the landed copy anyway.
Insert into `ROWS` after `"t5"`:

```python
    "t10": {
        "t": 10, "p": 3, "run": "50855146595", "head": "10b5dbc",
        "artefact_name": "coleman_t10_p3_logD0_export.json",
        "canonical_name": "coleman_t10_p3_logD0_export.json",
        "sha256": ("013e34e539c1863f22e1e33032914ab81ff085faca7"
                   "55a5f94d0daf4ff55b5e0"),
        "prec": 10, "guard_prec": 15, "kernel_dim": 17, "grh": 1,
        "sha_source": "exporter RESULT json_sha256 in-slot "
                      "(coleman_results_0920.md)",
    },
```

Plus self-test assert:
`assert ROWS["t10"]["kernel_dim"] == 17 and ROWS["t10"]["grh"] == 1`
(guard with `if "t10" in ROWS` only if main wants patches
independently revertible; otherwise unconditional).

Main sequence (serial download first, assert slot.log present;
script never downloads):
check-only `--only t10 --src-dir <t10-artefact-dir>`, then same
with `--land`. Acceptance RESULT lines main must bank verbatim
(check-only first: `landed=check-only`, summary `land=0`; then
land run):

```
RESULT swarm94_coleman_land row=t10 t=10 p=3 run=50855146595 head=10b5dbc ok=1 GRH=1 stage1=1 true_ann=0 sha256=013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0 validator='RESULT coleman_validator_v2 pass=1 ... verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0' mutations_rejected=N/N landed=landed src=<path>
RESULT swarm94_coleman_land summary ok=1 rows=t10 land=1 tierC_to_A=pending-until-ok stage1=1 true_ann=0
```

(`...` = validator's own middle fields, banked unedited;
`mutations_rejected=N/N` with N≥4 — ≥2 binding + j0/membership
label controls, numerator must equal denominator;
`tierC_to_A=pending-until-ok` is the script's literal even on
success — quote verbatim, do not "fix". `landed=already-landed-
identical` acceptable only on a rerun after a banked `landed`.)

## Patch 2 — t11 + t14 (sha-from-artefact first-recording protocol)

No sha is quoted anywhere in drafts for either row, so there is
nothing to verify against: first recording IS the banked sha,
and it is only trustworthy if identity is pinned BEFORE the sha
is written into `ROWS`. Protocol per row, in order, no step
skipped or merged:

1. Serial-download the run artefact (50856548133 t11 /
   50856555637 t14); assert slot.log present and its exporter
   RESULT matches the banked triple (t11: `t=11 p=3
   alpha0_hol_mod3=1 GRH=1 kernel_dim=19 prec=12 guard_prec=20
   stable=1 ortho=1 EXIT:0`; t14: same shape `t=14
   kernel_dim=25 alpha0_pass_rows=1 A_full_pass_rows=25
   gate_row=0`). Mismatch = STOP, record nothing.
2. Scoped find `coleman_t11_p3_logD0_export.json` /
   `coleman_t14_p3_logD0_export.json` under that run's artefact
   dir only (never a glob over merged dirs; ~377 stale siblings
   per bundle). Multiple hits: OK iff byte-identical; differing
   hits = ambiguous STOP, pick none.
3. Identity-check the JSON itself before hashing is trusted:
   `schema=coleman_d0/v2`, t/p/prec/guard_prec/kernel_dim =
   11/3/12/20/19 (t11) resp. 14/3/12/20/25 (t14). (GRH is a
   RESULT/validator-SELMER label, not a required JSON field; if
   a `GRH`/`grh` field is present it must be 1, absence is not
   a failure.) Any mismatch = STOP; the file is not the banked
   run's export whatever its name.
4. Only now `sha256sum` the file. That value, with provenance
   `sha_source="artefact-first-recording run <id> <date> by
   main; no exporter-quoted sha exists"`, is filled into the
   template below. Bank the recording line (below) in drafts
   BEFORE landing, so the sha's origin is never later mistaken
   for an exporter-quoted sha.
5. Apply filled rows + self-test (hex assert must pass; grep
   the script for `FILL_FROM_ARTEFACT` = 0 hits), then
   check-only → `--land` through the script, which re-verifies
   sha + identity + validator `--strict` + mutations. Recording
   and landing are separate steps: never `--land` in the same
   motion as first recording without the script re-check.
6. K=12 consumer check recorded with the RESULT: validator v2
   accepts any `guard_prec > prec`, prec12 needs no validator
   change; the risk is downstream promotion consumers assuming
   frozen K=10. Main greps promotion/intersection consumers for
   hard-coded K/prec=10 assumptions and banks command + hits
   (or explicit no-hits) alongside the landing RESULT. Guard-
   span stability caveat travels into promotion.

Templates (fill sha only via steps 1–4; never apply with
placeholder):

```python
    "t11": {
        "t": 11, "p": 3, "run": "50856548133", "head": "6f1106b",
        "artefact_name": "coleman_t11_p3_logD0_export.json",
        "canonical_name": "coleman_t11_p3_logD0_export.json",
        "sha256": "<FILL_FROM_ARTEFACT_64HEX>",
        "prec": 12, "guard_prec": 20, "kernel_dim": 19, "grh": 1,
        "sha_source": "artefact-first-recording (no quoted sha)",
    },
    "t14": {
        "t": 14, "p": 3, "run": "50856555637", "head": "6f1106bd",
        "artefact_name": "coleman_t14_p3_logD0_export.json",
        "canonical_name": "coleman_t14_p3_logD0_export.json",
        "sha256": "<FILL_FROM_ARTEFACT_64HEX>",
        "prec": 12, "guard_prec": 20, "kernel_dim": 25, "grh": 1,
        "sha_source": "artefact-first-recording (no quoted sha)",
    },
```

Acceptance lines main must bank, per row (recording first, then
script lines; `<sha>` = the recorded 64-hex, identical in all
three places or the row is not landed):

```
RESULT coleman_sha_first_recording row=t11 run=50856548133 head=6f1106b sha256=<sha> identity=t11/p3/prec12/guard20/kernel_dim19/schema_v2 slot_log=match hits=identical-or-single source=artefact-no-quoted-sha stage1=1 true_ann=0
RESULT swarm94_coleman_land row=t11 t=11 p=3 run=50856548133 head=6f1106b ok=1 GRH=1 stage1=1 true_ann=0 sha256=<sha> validator='RESULT coleman_validator_v2 pass=1 ... verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0' mutations_rejected=N/N landed=landed src=<path>
RESULT coleman_sha_first_recording row=t14 run=50856555637 head=6f1106bd sha256=<sha> identity=t14/p3/prec12/guard20/kernel_dim25/schema_v2 slot_log=match hits=identical-or-single source=artefact-no-quoted-sha stage1=1 true_ann=0
RESULT swarm94_coleman_land row=t14 t=14 p=3 run=50856555637 head=6f1106bd ok=1 GRH=1 stage1=1 true_ann=0 sha256=<sha> validator='RESULT coleman_validator_v2 pass=1 ... verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0' mutations_rejected=N/N landed=landed src=<path>
RESULT swarm94_coleman_land summary ok=1 rows=t11,t14 land=1 tierC_to_A=pending-until-ok stage1=1 true_ann=0
```

Plus the K=12 grep record. Check-only precedes `--land` as in
Patch 1 (`landed=check-only`, summary `land=0` banked or at
least seen before landing).

## Patch 3 — t6 (adapter sha-pair provenance; two shas, never one)

A plain `ROWS` entry cannot work for t6: raw v1 bytes match the
banked sha `ebcc3e0b…cf85` but fail `field_errors`
(`schema != coleman_d0/v2`, scalar c0); adapted v2 bytes pass
identity/validator but necessarily have a different sha. So the
row's `sha256` is the ADAPTED sha (first-recorded like Patch 2),
and the banked v1 sha travels as `source_sha256`. Never replace
the banked v1 sha with the adapted sha, never land raw v1 under
the canonical name. Raw artefact name and canonical name are
the SAME (`coleman_t6_p5_logD0_export.json`), so raw and adapted
must live in separate staging dirs and only the adapted file is
ever passed to land_prep (explicit `--t6-src` preferred; mixing
dirs gives differing-sha AMBIGUOUS stop, which is the fail-safe
working, not a bug to route around).

Protocol: (1) bank adapter self-test; (2) serial-download
50856235692, assert slot.log, sha-verify raw v1 =
`ebcc3e0bd376fb00c7504bc60128fcff75ea75e9b19ca9784cd2cc4553c4cf85`
BEFORE adapting — mismatch = STOP, adapt nothing; (3) adapt
with `-o` into a staging dir (refuses overwrite) under the
canonical basename; (4) record adapted sha + sha256 of
`drafts/swarm94_t6_adapter.py` itself at adapt time (adapter has
no version constant; its file sha is the version), fill row,
bank pair line; (5) self-test, check-only → `--land` via
`--t6-src <staging>/coleman_t6_p5_logD0_export.json`.
Provenance note: adapted JSON carries `adapted_from`
{schema v1, adapter path, c0_disk} but NOT source sha/run — the
pair lives in `ROWS` + banked RESULT. Do not hand-edit adapted
JSON to inject the source sha (changes adapted sha, circular);
in-JSON provenance would need an adapter change + re-adapt +
new adapted sha, a separate decision not in this patch.
Adapted sha is reproducible from same v1 bytes + same adapter
bytes (verbatim numbers, `json.dump(indent=2)`); a later
re-adapt producing a different sha means adapter or input
changed — STOP and re-record, do not overwrite the row silently.

```python
    "t6": {
        "t": 6, "p": 5, "run": "50856235692", "head": "983bfd9",
        "artefact_name": "coleman_t6_p5_logD0_export.json",
        "canonical_name": "coleman_t6_p5_logD0_export.json",
        "sha256": "<FILL_ADAPTED_SHA_64HEX>",
        "source_sha256": ("ebcc3e0bd376fb00c7504bc60128fcff75ea75"
                          "e9b19ca9784cd2cc4553c4cf85"),
        "adapter": "drafts/swarm94_t6_adapter.py",
        "prec": 10, "guard_prec": 15, "kernel_dim": 9, "grh": 0,
        "sha_source": "adapted-bytes first-recording; "
                      "source_sha256 is the banked v1 sha",
    },
```

Self-test additions:
`assert len(ROWS["t6"]["source_sha256"]) == 64` and
`assert ROWS["t6"]["sha256"] != ROWS["t6"]["source_sha256"]`
(adapted ≠ v1 is a theorem of the shape change; equality means
the row was filled with the wrong sha).

Acceptance lines main must bank, in order:

```
RESULT swarm94_t6_adapter self_test=1 pass=1
RESULT swarm94_t6_adapter pass=1 out=<staging>/coleman_t6_p5_logD0_export.json schema=coleman_d0/v2 c0_disk=ramified_y1 next=coleman_validator_v2.py --strict
RESULT coleman_t6_sha_pair row=t6 run=50856235692 head=983bfd9 v1_sha256=ebcc3e0bd376fb00c7504bc60128fcff75ea75e9b19ca9784cd2cc4553c4cf85 adapted_sha256=<sha> adapter=drafts/swarm94_t6_adapter.py adapter_sha256=<sha> GRH=0 stage1=1 true_ann=0
RESULT swarm94_coleman_land row=t6 t=6 p=5 run=50856235692 head=983bfd9 ok=1 GRH=0 stage1=1 true_ann=0 sha256=<adapted sha, same as pair line> validator='RESULT coleman_validator_v2 pass=1 ... verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0' mutations_rejected=N/N landed=landed src=<staging path>
RESULT swarm94_coleman_land summary ok=1 rows=t6 land=1 tierC_to_A=pending-until-ok stage1=1 true_ann=0
```

Adapter `pass=1` certifies nothing by itself; only the
land_prep row line (validator `--strict` + mutations on adapted
bytes) is TierC→A. Never run validator v2 blind on raw v1.

## Order + measure

Patch 1 (t10, with t12+t5 pipeline proof) → Patch 2 (t11/t14
recording then landing) → Patch 3 (t6 adapt then landing);
each patch self-tests and banks its RESULT before the next.
Done-state: in-tree Coleman JSONs C7/C13/C19/t8 + t12/t5/t10/
t11/t14/t6 = 10, TierC backlog 0, every row with a sha whose
source (exporter-quoted / artefact-first-recording / adapted-
pair) is named. Landing still promotes nothing: t8 Gate1
(main) + true-ann intersection recomputation + B1/B2/C1/C2
gate promotion, unchanged.

FOLD: swarm95 ROWS patch for swarm94_coleman_land_prep.py:
common hunk fixes p5-hardcoded self-test canonical assert
(t10/t11/t14 are p3) + hex-sha assert (placeholder rows must
fail self-test) + repeatable --only/--t{10,11,14,6}-src, default
t12,t5 unchanged. Patch1 t10 row ready verbatim (50855146595
@10b5dbc p3 prec10/guard15 kernel_dim17 GRH1 sha
013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0
exporter-quoted). Patch2 t11 (50856548133@6f1106b kernel19) +
t14 (50856555637@6f1106bd kernel25) prec12/guard20 GRH1:
sha-from-artefact first-recording protocol — slot.log triple +
scoped single/identical hit + JSON identity (schema v2,
t/p/12/20/kernel) pinned BEFORE sha256 is trusted, recording
RESULT banked before landing, script re-verifies, K=12 consumer
grep banked with RESULT. Patch3 t6 (50856235692@983bfd9 p5
prec10/guard15 kernel9 GRH0): row sha256 = adapted bytes
(first-recorded), banked v1 sha ebcc3e0b…cf85 as source_sha256,
adapter file sha as version, raw/adapted same basename so
separate staging + --t6-src only, never land raw v1, never
overwrite banked sha. Exact acceptance RESULT lines given per
row (self-test, recording/pair, per-row ok=1 validator
PASS_ALL_DISKS/FULL_STAGE1 stage1=1 true_ann=0 mutations N/N
landed=landed, summary ok=1). Ceiling: Stage-1 only, promotes/
closes nothing.
Friction: (1) script hard-codes p5 in self-test and t12/t5 in
CLI, so "just add ROWS entries" fails twice before any artefact
is touched — rule: row-extension patches must grep the script
for the old row keys/p-values, not only append data. (2) t11/
t14 sha-less + t6 adapted-sha≠banked-sha means three of four
new rows need first-recording provenance discipline; placeholder
shas that pass a length-only assert would be landable-looking
fiction — rule: hex assert + FILL grep + recording RESULT
banked before --land, every time. (3) t6 raw and canonical
names collide, so a merged src-dir is an ambiguity trap by
construction — rule: adapted rows always land via explicit
--<row>-src from isolated staging, never src-dir search.
