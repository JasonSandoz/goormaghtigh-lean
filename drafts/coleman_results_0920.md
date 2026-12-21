# Coleman + theory results extraction — 2026-12-21 09:20 PST

All six runs completed/success. Scored from artefact `slot.log` only
(bundle carries ~377 stale sibling files; only slot.log + scoped JSON authoritative).
No git/Lean run by extractor.

## Coleman Stage-1 exports (Sage 10.10, prec10/guard15, stable=1, ortho=1)

### t10 — run 50855146595, head 10b5dbc, EXIT:0, elapsed 42s, peak RSS 326,864 kB
```
RESULT exit=0 schema=coleman_d0/v2 t=10 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=17 alpha0_pass_rows=1 A_full_pass_rows=17 A_hol_pass_rows=1 gate_row=0 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=38.46
RESULT coleman_validator_v2 pass=1 t=10 p=3 verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0
RESULT coleman_t10_dispatch mode=run_slot ok=1 fail=none json_sha256=013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0 validator=pass mutation=rejected GRH=1 stage1=1 true_ann=0 elapsed=38.8
```
JSON `coleman_t10_p3_logD0_export.json` sha256 013e34e5…b5e0 (matches dispatch RESULT).
Full bundle in-slot: exporter + validator PASS + mutation rejected. GRH-conditional, Stage-1, true_ann=0.

### t12 — run 50855166975, head 10b5dbc, EXIT:0, elapsed 184s, peak RSS 527,072 kB
```
RESULT exit=0 schema=coleman_d0/v2 t=12 p=5 gate=alpha0-unit alpha0_hol_mod5=1 GRH=1 kernel_dim=21 alpha0_pass_rows=1 A_full_pass_rows=21 A_hol_pass_rows=1 gate_row=0 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=180.53
```
JSON `coleman_t12_p5_logD0_export.json` sha256 6c05ad93fa1d4806ce420f09a0aa14b55a052ead4c6906195082a252a6d0067d.
Exporter-only slot: validator/mutation NOT in slot — owed before promotion claim. GRH-conditional, Stage-1.

### t5 — run 50856229496, head 983bfd9, EXIT:0, elapsed 8s, peak RSS 279,340 kB
```
RESULT exit=0 schema=coleman_d0/v2 t=5 p=5 gate=alpha0-unit+c0-unit-or-polygon status=PASS_ALPHA0_C0_POLYGON_V1 alpha0_mod5=1 c0_v5=1,1 GRH=0 kernel_dim=7 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=5.06
```
JSON `coleman_t5_p5_logD0_export_gha2.json` sha256 1f2e994122e088debcc29cc164b4a1f70061a8b3f6c2eb18ef0ccdc455358147.
Polygon gate (c0-unit impossible, v5(c0)=1 both disks), GRH=0 certify-backed ambient.
Exporter-only slot: validator owed (branch label caveat known). Stage-1, true-Ann not claimed.

### t6 — run 50856235692, head 983bfd9, EXIT:0, elapsed 12s, peak RSS 284,256 kB
```
RESULT exit=0 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=9 prec=10 guard_prec=15 stable=1 ortho=1 status=PASS_ALPHA0_C0_POLYGON_V1 elapsed=9.64
```
JSON `coleman_t6_p5_logD0_export.json` sha256 ebcc3e0bd376fb00c7504bc60128fcff75ea75e9b19ca9784cd2cc4553c4cf85.
Polygon gate v5(c0)=1, zero-slack kerDim=3=thr, certify-backed ambient.
Exporter-only slot: validator owed (schema v1 scalar-c0 caveat known). Stage-1.

None of t10/t12/t5/t6 JSONs are in-tree yet — landing owed (copy scoped file, verify sha/cmp).
Ceiling whole: Stage-1 logD0 only, true_ann=0, closes no curve/leaf; promotions require
true-ann intersection recomputation + validator/mutation where owed + theory fields.

## Theory statement Lean checks (no RESULT line by design; EXIT is the verdict)

### B2 — run 50855103096, head b78f8ee, kind=lean target=drafts/theory_b2_descent.lean
EXIT:0, elapsed 2s, peak RSS 1,954,312 kB, no error lines. Statement-only, closes nothing.

### C2 — run 50855108386, head b78f8ee, kind=lean target=drafts/theory_c2_disk.lean
EXIT:0, elapsed 1s, peak RSS 1,702,348 kB, no error lines. Statement-only, closes nothing.

## Friction footer
- Trouble: parallel `gh run download` of 6 artefacts silently truncated 5/6 (empty/partial dirs, rc swallowed);
  individual `-n heavy-slot-log` downloads all succeeded. Rule: download artefacts serially, assert slot.log
  exists per run before scoring; missing slot.log = extraction failure, never workflow-conclusion scoring.
- Trouble: exporter-only slots (t12/t5/t6) lack validator/mutation half vs t10 full bundle — acceptance tiers
  differ per curve and must be quoted as such. Rule: dispatch Coleman via bundle dispatcher (t10 shape) for all.
- Measure: next artefact = landed JSONs (sha-verified) + validator PASS for t12/t5/t6 + true_ann_all table rerun.
