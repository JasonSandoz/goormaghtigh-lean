# swarm80 2/10 — δ t16 wrapper: apply-ready diff for swarm79's 4 hunks (NO apply)

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch;
**patch NOT applied by this agent** — generated and verified against a
scratch copy in /tmp; repo target untouched (sha re-checked after).
Source: `drafts/swarm79_delta_t16_fix.md` edits A (§1.1), B (§1.2),
C (§1.3), D (§3.1). Target: `drafts/delta_r2_t16_wrapper.py` only;
workflow, gate thresholds, cap, script/export pins untouched.
Blocker-2 waiver (swarm79 §2.2) and option (b) (§3.2) are NOT in this
diff. Nothing committed/pushed/submitted without Jason approval for
that push; main applies this in the same approved push as dispatch,
then probes `--check-only` first (swarm79 §2.1/§4).

## 0. Pins and verification (done on scratch, not repo)

- Pre-patch: 336 lines, sha256
  `dc03a03a04647d757078ee172987fec4988d61948ea7c3f6928593e72e6dcfbb`
  (matches swarm79 header; re-verified before and after generation).
- Post-patch (expected): 365 lines, sha256
  `7db27bcfe77ebd3ba5d122161ee0fc239e9be377ea39e2f77dab15fb39870025`.
  If main's applied file hashes differently, the applied text is not
  this diff — stop and reconcile before dispatch; record this sha in
  the dispatch card/fold-in (swarm79 §4.3).
- Verified: `patch -p1 --dry-run` clean on a scratch copy, applied
  scratch copy hashes to the post-patch sha above, and
  `compile(...)` succeeds (no wrapper/CAS run). Grep surface present:
  `GP_BIN`, `shutil.which`, `BEGIN-FROZEN-LOG`, `gp_path={GP}` in both
  CHECK-ONLY and START.
- Hunk map (4 `@@` hunks, 7 lines context so edit A's import and
  resolver land in one hunk; a 3-context rendering splits A in two —
  same text): hunk 1 = C docstring (after pre-patch line 17);
  hunk 2 = A import (after line 53) + `_resolve_gp()` replacing
  line 66; hunk 3 = B CHECK-ONLY `gp_path=` (lines 220-221);
  hunk 4 = D frozen-log stdout dump (inserted after line 322,
  before DEFECT checks).
- Fidelity note: `import shutil` sits after `import signal` exactly
  as swarm79 §1.1 spells it (its "alphabetical" aside is loose —
  strict order would put shutil before signal). Kept verbatim so the
  post-patch sha above is the swarm79 text; moving it is a cosmetic
  change that changes the sha and must be re-recorded if main does it.

## 1. The diff (apply from repo root: `patch -p1`, or save block and apply)

```diff
--- a/drafts/delta_r2_t16_wrapper.py
+++ b/drafts/delta_r2_t16_wrapper.py
@@ -11,14 +11,19 @@
 ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30;
 export drafts/t16_selmer_fast_v3.json sha256
 dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a;
 log drafts/pari_20261220_t16_sgen_valuations.log (frozen name, no-overwrite);
 cap 300 s frozen; parisize 2000000000 pinned in script, never shrunk.
 Expected RESULT (pre-registered, s=0 is landed identification, not failure):
   RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1
+GP resolution: $GP_BIN, else Sage-env gp, else PATH gp (GHA apt
+pari-gp); resolved gp_path logged in START and CHECK-ONLY. After
+DONE the full frozen log is printed to stdout between
+BEGIN-FROZEN-LOG / END-FROZEN-LOG so the GHA artifact (slot-out/
+only) contains the evidence acceptance is scored from.
 
 Memory gate, computed + logged at launch minute from /proc/meminfo
 (MemAvailable, never MemFree):
   Gate B+D (Jason defaults 2026-12-21): MemAvailable >= 1024 MiB AND
   SwapFree >= 512 MiB. (D = platform RAM/balloon ask in parallel; the
   numeric gate is B.)
   Stricter card gate, verbatim (r2_slotv_t16_run_card.md sec.1.3):
@@ -47,27 +52,42 @@
 """
 import argparse
 import hashlib
 import os
 import re
 import resource
 import signal
+import shutil
 import subprocess
 import sys
 import time
 from datetime import datetime, timezone
 from pathlib import Path
 
 REPO = Path(__file__).resolve().parent.parent
 LOG = REPO / "drafts/pari_20261220_t16_sgen_valuations.log"
 SCRIPT = REPO / "drafts/t16_sgen_valuations.gp"
 SCRIPT_SHA = "ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30"
 EXPORT = REPO / "drafts/t16_selmer_fast_v3.json"
 EXPORT_SHA = "dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a"
-GP = Path.home() / "miniforge3/envs/sage/bin/gp"
+def _resolve_gp() -> Path:
+    # $GP_BIN (explicit, no silent fallback past it) > local Sage-env gp
+    # > PATH gp (GHA runner: apt pari-gp). Resolved path is logged in
+    # START / CHECK-ONLY; preflight still REFUSEs if not executable.
+    env = os.environ.get("GP_BIN")
+    if env:
+        return Path(env)
+    sage = Path.home() / "miniforge3/envs/sage/bin/gp"
+    if sage.is_file() and os.access(sage, os.X_OK):
+        return sage
+    on_path = shutil.which("gp")
+    return Path(on_path) if on_path else sage
+
+
+GP = _resolve_gp()
 CAP_S = 300
 EXPECTED_RESULT = ("RESULT t16_valuations rankV=40 kerVdim=16 "
                    "permBlock=1 unitValsZero=1 decPinned=1")
 HEARTBEAT_S = 30
 # Gate B+D numeric part; stricter card Variant A avail floor.
 BD_AVAIL_MI, BD_SWAP_MI = 1024, 512
 CARD_A_AVAIL_MI = 2560
@@ -214,15 +234,16 @@
                          "2026-12-21 defaults approval; default is stricter card gate")
     args = ap.parse_args()
     variant_b = args.variant_b_jason_approved_20261221
 
     label, detail = preflight(variant_b)
     if args.check_only:
         print(f"CHECK-ONLY pass {detail} memGate=pass({label}) cap{CAP_S} "
-              f"script_sha256={SCRIPT_SHA} log={LOG.relative_to(REPO)} (absent, unburned)")
+              f"gp_path={GP} script_sha256={SCRIPT_SHA} "
+              f"log={LOG.relative_to(REPO)} (absent, unburned)")
         return 0
     if not args.main_agent_held:
         print("REFUSE main-only: pass --main-agent-held (held foreground, "
               "serialised); log-not-created", flush=True)
         return 99
 
     # No-overwrite: O_EXCL create is the guard (preflight checked, race-safe here).
@@ -316,14 +337,22 @@
               [("SK", r"^SK\["), ("Vrow", r"^Vrow "), ("gp_err", r"^\*\*\*"),
                ("stage_FAIL", r"^stage FAIL")]}
     print(f"DONE rc={exit_rc} stage={last_stage()} wall_s={wall:.1f} "
           f"peak_rss_mib={peak_rss:.0f} counts={counts} log={LOG.relative_to(REPO)}")
     for line in text.splitlines():
         if re.match(r"^(START|RESULT|stage FAIL|EXIT)", line):
             print(line)
+    # GHA artifact is slot-out/ only: emit the full frozen log on stdout
+    # (delimited) or the evidence dies with the runner. Unconditional:
+    # defect/timeout logs are evidence too. See swarm79_delta_t16_fix.md.
+    print(f"BEGIN-FROZEN-LOG {LOG.relative_to(REPO)}", flush=True)
+    sys.stdout.write(text)
+    if not text.endswith("\n"):
+        print()
+    print("END-FROZEN-LOG", flush=True)
     if exit_rc == 0 and results != [EXPECTED_RESULT]:
         print("DEFECT EXIT:0 without exact expected RESULT (missing/off-shape "
               "RESULT is failure, card sec.3/4); do not quote as pass")
         return 3
     if exit_rc == 0 and (counts["SK"] != 40 or counts["Vrow"] != 40
                          or counts["gp_err"] or counts["stage_FAIL"]):
         print("DEFECT exact RESULT but shape counts off (expect SK=40 Vrow=40 "
```

## 2. Apply checklist for main (swarm79 §4, condensed)

1. Confirm target still hashes to the pre-patch sha; apply; confirm
   post-patch sha `7db27bcf...` (full above) and 365 lines.
2. Static compile check (no run): `PYTHONDONTWRITEBYTECODE=1 python3 -c
   "compile(open('drafts/delta_r2_t16_wrapper.py').read(),'wrapper','exec')"`.
3. Confirm script pin `ac991143...`, export pin `dc65c5c4...`, frozen
   log absent locally and from pushed tree; no workflow/gate edit.
4. Push only under Jason approval; dispatch `--check-only
   --variant-b-jason-approved-20261221` probe first. Acceptance:
   `CHECK-ONLY pass`, `gp_path=` = system PATH gp (quote actual, never
   a miniforge3 path on runner), `memGate=pass(>=1024Mi+swapFree>=512Mi)`
   with actual avail/swapFree quoted. Swap REFUSE ⇒ stop, §2.2 waiver
   is a separate explicit decision + second approved push + re-probe.
5. Slot acceptance scored from the `BEGIN-FROZEN-LOG`..`END-FROZEN-LOG`
   extraction (swarm79 §3.1 recipe), never wrapper rc/summary prints.

## Friction footer

- Trouble: swarm79 gave exact edit text but as four prose-embedded
  snippets at pre-patch line numbers; hand-applying invites drift
  (line numbers shift after edit C, import placement aside was
  imprecise, edit A is two sites). A wrong-but-plausible apply would
  only surface as a probe REFUSE or, worse, an unrecorded wrapper sha
  in the fold-in.
- Rule: every fix-plan card's edits get a follow-up apply-ready diff
  generated mechanically from the pinned pre-patch sha, verified by
  dry-run + compile on a scratch copy, with the expected post-patch
  sha256/line count stated up front; main applies the diff, never
  retypes snippets, and a post-apply sha mismatch stops dispatch.
  Swarm generates/verifies on scratch only — apply stays main's, in
  the approved push.
- Expected effect: t16 wrapper patch applies in one step with a
  checkable fingerprint; probe then proves gp path/pins/swap in one
  artefact. Measure: applied wrapper sha quoted in fold-in equals
  `7db27bcf...` (or a re-recorded sha with the deviation named);
  any hand-edited apply or unquoted wrapper sha is a rule violation.
