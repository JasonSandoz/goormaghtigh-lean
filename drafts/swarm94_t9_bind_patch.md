# swarm94 2/10 — t9 bind/registry label patch: GRH=1 -> cert=1 delta_class=0 grh_field=0 (2026-12-21)

Scope ONLY this file. No Lean/git/heavy/dispatch; no source edited
by author. Patch below is diff-ready for main to apply verbatim.

## Authority / canonical token

`drafts/delta_certify_verdict.md` (run 50854840015, EXIT:0):
`RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`;
monitor `verdict=CERTIFIED pct=99.98 delta_paid=1 grh=0 closes=none`;
bnfcertify=1, GRH removed for t9 class group/units,
delta_class(t9)=0 <= B=2. Closes no curve/leaf.

Canonical standing-label replacement in every *output* template:

```
GRH=1   ->  cert=1 delta_class=0 grh_field=0
grh=1   ->  cert=1 delta_class=0 grh_field=0
```

`grh_field=0` (not bare `grh=0` in new templates) scopes the claim
to the field/class-group/units; B2a/B2b theory labels, saturation
UNKNOWN, Stage-1/halving != true-Ann, cond1=0 under <D0>,
cond2 not run all still travel. Never emit standing `GRH=1` again.

## Grep list (bind + registry, exhaustive for grh/certify/delta)

Bind `drafts/t9_d1_bind.py`:
- PATCH (standing/output): 4-5 docstring, 239 self_test RESULT,
  270 pass=1 RESULT, 275 refuse RESULT, 280 fail RESULT.
- KEEP VERBATIM (provenance, historical): 95 regex parsing the
  survivor RESULT `GRH=1 status=EXHAUSTED`; 152
  `record.get("GRH") == 1`. Patching either breaks the binding
  chain / falsifies provenance. Same for `t9_survivors.md:15`
  survivor RESULT and `t9_t1_record.json:37` `"GRH": 1` — frozen
  artefacts, do not rewrite.

Registry `drafts/t9_all_ker_witnesses.py`:
- PATCH: 4 docstring label, 21-22 delta ceiling, 203-204 RESULT.
- Registry ceiling preserved: `delta_class_proved=0` becomes
  `delta_class_proved_by_registry=0` — delta is paid by certify,
  not by the registry; dropping the ceiling would overclaim.
- NOT in this label patch: registering T1 / flipping
  `targets_T1_T2_witnessed=0 cond1_repair_claimed=0` (separate
  registry-content step, swarm93 gate 2). Label patch alone must
  not flip those.

## Diff-ready patch (apply exactly; line numbers pre-patch)

```diff
--- a/drafts/t9_d1_bind.py
+++ b/drafts/t9_d1_bind.py
@@ -1,8 +1,9 @@
 #!/usr/bin/env python3
 """Bind t9 D1 record to its slot artefact + driver toy/calib light.
 
-H2 Branch A, t=9. Standing labels whole: GRH-conditional (GRH=1,
-certifyMode=0, clgp order 2), s=kerDim=4, threshold 6, slack B=2,
+H2 Branch A, t=9. Standing labels whole: field certified (cert=1
+delta_class=0 grh_field=0, clgp=2 fu=8; GRH removed for class
+group/units only), s=kerDim=4, threshold 6, slack B=2,
 kerSigmaDim=1, cond1=0 under <D0>, cond1 repaired ONLY under
 enlarged Gamma=<D0,D1>, saturation UNKNOWN, cond2 NOT run,
 Stage-1/halving not true-Ann. Closes no curve/leaf, nothing
@@ -236,7 +237,7 @@
         lambda t, r, c, vb: (t, r, dict(c, pricing={"prod_N": 1800}), vb))
     print(f"RESULT t9_d1_bind self_test={1 if ok else 0} "
           f"run={RUN_ID} records=2 distinct=1 label=T1 "
-          f"coords=1,0,1,1 GRH=1 s=4 slack=2 saturation=UNKNOWN "
+          f"coords=1,0,1,1 cert=1 delta_class=0 grh_field=0 s=4 slack=2 saturation=UNKNOWN "
           f"cond2=not_run closes=none")
     return 0 if ok else 1
 
@@ -267,17 +268,17 @@
               f"driver_self_test={int(bool(drv['--self-test']))} "
               f"driver_check={int(bool(drv['--check']))} "
               f"cond1_enlarged=1 "
-              f"cond2=not_run GRH=1 s=4 slack=2 "
+              f"cond2=not_run cert=1 delta_class=0 grh_field=0 s=4 slack=2 "
               f"saturation=UNKNOWN closes=none")
         return 0
     except Refuse as exc:
         print(f"RESULT t9_d1_bind pass=0 refuse={exc} run={RUN_ID} "
-              f"GRH=1 s=4 slack=2 saturation=UNKNOWN cond2=not_run "
+              f"cert=1 delta_class=0 grh_field=0 s=4 slack=2 saturation=UNKNOWN cond2=not_run "
               f"closes=none")
         return 2
     except Exception as exc:
         print(f"RESULT t9_d1_bind pass=0 fail={type(exc).__name__}:{exc} "
-              f"run={RUN_ID} GRH=1 cond2=not_run closes=none")
+              f"run={RUN_ID} cert=1 delta_class=0 grh_field=0 cond2=not_run closes=none")
         return 1
 
 
--- a/drafts/t9_all_ker_witnesses.py
+++ b/drafts/t9_all_ker_witnesses.py
@@ -1,7 +1,8 @@
 #!/usr/bin/env python3
 """t9 all 16 ker combos: witness registry. NO heavy CAS.
 
-Labels whole: t9 Branch A GRH-conditional (bnfinit uncertified),
+Labels whole: t9 Branch A field certified (cert=1 delta_class=0
+grh_field=0, clgp=2 fu=8; GRH removed for class group/units only),
 kerDim=s=4, threshold 6, slack B9=2, cond1=0, kerSigmaDim=1,
 isoUsed=0, clgp order 2, export sha256 pinned below.
 Enumerates all 2^4=16 combos c in F2^4 of kernelBasis columns,
@@ -18,8 +19,8 @@
 Resolved span dim 2, unresolved dim 4-2=2 <= B9=2 counting.
 Remaining 12 combos: NO witness claimed, incl. enlarged-Gamma
 targets T1=(1,0,1,1), T2=(0,0,1,0); cond1 repair NOT claimed
-(registered witnesses are off-target), delta_class<=2 NOT
-proved by this alone (Route2a identification + theory fields
+(registered witnesses are off-target); delta_class=0 is paid by
+bnfcertify cert=1, NOT proved by this registry alone (theory fields
 owed). --table prints all 16 rows.
 """
 import copy, hashlib, itertools, json, sys
@@ -200,8 +201,8 @@
     print("RESULT t9_all_ker_witnesses t=9 combos=16 in_ker=16 "
           f"witnessed={len(WITNESSES)} resolved_dim={resolved_dim} "
           f"unresolved_dim={unresolved_dim} B9=2 pays_counting=1 "
-          "targets_T1_T2_witnessed=0 cond1_repair_claimed=0 grh=1 "
-          f"delta_class_proved=0 sha256={SHA256[:12]}")
+          "targets_T1_T2_witnessed=0 cond1_repair_claimed=0 "
+          f"cert=1 delta_class=0 grh_field=0 delta_class_proved_by_registry=0 sha256={SHA256[:12]}")
     return 0
 
 
```

Note: two patched RESULT lines exceed prior width (bind self_test,
registry) — cosmetic only; do not rewrap mid-token, parsers key on
`key=value` tokens. If main prefers <=79 cols, split the f-string
at a token boundary, token sequence unchanged.

## Acceptance strings after patch (supersede swarm90/92)

Bind accept only EXIT:0 + (token order as emitted):
`RESULT t9_d1_bind pass=1 run=50855564578 slot_log_sha256=6d0ee8813cc14183cc80c2fdd7fdd48977a9adc0bb4a457b388f19f2621ec8b7 records=2 distinct=1 label=T1 coords=1,0,1,1 gate_accept=1 driver_self_test=1 driver_check=1 cond1_enlarged=1 cond2=not_run cert=1 delta_class=0 grh_field=0 s=4 slack=2 saturation=UNKNOWN closes=none`
Any standing `GRH=1`/`grh=1` in the new bind/registry RESULT =
label-patch not applied = reject the log as quotable (provenance
`GRH=1` inside quoted survivor/record lines excepted).
Registry (label-only rerun) must end:
`targets_T1_T2_witnessed=0 cond1_repair_claimed=0 cert=1 delta_class=0 grh_field=0 delta_class_proved_by_registry=0 sha256=7158fdeed7a26`

## BLOCKER adjacent templates (outside bind/registry, same run)

Bind `driver_light()` (t9_d1_bind.py:183-199) echoes driver RESULT
lines into the bind log, so patching bind alone still lands
standing `GRH=1` in the quotable log. Same canonical substitution
required before the bind run, exact grep list:
- `drafts/t9_cond2_4coset_driver.py`: 4 docstring
  (GRH-conditional certifyMode=0), 469, 478, 541 labels string,
  564, 592, 596 RESULT templates (`GRH=1` -> canonical triple;
  541 `GRH-conditional` -> `cert=1 delta_class=0 grh_field=0`).
- `drafts/t9_enlarged_cond2.py` (gate, imported by bind): 5-6
  docstring, 296 labels string, 374, 402, 407 RESULT templates.
  Line 46 `discharge GRH/B2a/B2b` is a ceiling statement — keep,
  optionally scope to `discharge grh_field/B2a/B2b`.
- `drafts/t9_t1_enlarged_config.json:9` labels string
  `GRH-conditional ...` -> `cert=1 delta_class=0 grh_field=0 ...`
  (bind checks do not parse this string; safe, but config is
  quoted alongside bind — stale label there re-creates the hazard).
Verification after all patches:
`grep -n -i 'GRH=1\|grh=1\|GRH-conditional\|certifyMode=0' drafts/t9_d1_bind.py drafts/t9_all_ker_witnesses.py drafts/t9_cond2_4coset_driver.py drafts/t9_enlarged_cond2.py drafts/t9_t1_enlarged_config.json`
must return ONLY t9_d1_bind.py:95 provenance regex (line shifts
+1 after docstring hunk). Any other hit = do not run bind.

## Labels whole

t9 Branch A, field certified (cert=1 clgp=2 fu=8, delta_class=0
<=B=2, delta_unit=0, grh_field=0), s=4=kerDim, threshold 6,
slack 2, kerSigmaDim=1, ker sigma=<v>, v=T1=(1,0,1,1),
d0Coords=(1,0,0,1), sigma(d0)!=0, cond1=0 under <D0>, repaired
only under enlarged Gamma=<D0,D1> pending bind RESULT, cond2 not
run, saturation UNKNOWN, Stage-1/halving not true-Ann, isoUsed=0,
B2a/B2b travel, H2 OPEN, closes no curve/leaf, nothing uploadable.

FOLD: Trouble: cert=1 landed while 5 bind/registry output
templates (+13 adjacent driver/gate/config templates echoed into
the same bind log) still emitted standing GRH=1/grh=1, and the
swarm90/92 acceptance strings themselves required GRH=1 — running
the light bind unpatched would have minted a quotable falsehood,
while a naive sed would have broken provenance checks at
t9_d1_bind.py:95,152. Rule: on any certify/delta verdict, grep
the curve's pending RESULT templates, split hits into
standing/output (patch to canonical triple) vs provenance/frozen
(keep verbatim), and patch every template whose output is echoed
into the quotable log before dispatch. Measure: next bind log
contains `cert=1 delta_class=0 grh_field=0`, zero standing GRH=1
outside the quoted survivor line; grep gate above returns 1 hit.
