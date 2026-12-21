# swarm83 5/10 — delta C+B+D diff on landed variant f03a7946 (specify, do NOT apply)

2026-12-21 ~08:59 PST. Scope ONLY this file. NO Lean/git/heavy/dispatch;
**patch NOT applied by this agent** — generated and verified against a
scratch copy in /tmp; repo target re-sha'd untouched after (below).
Per `swarm82_delta_decision.md` recommendation (ii): swarm80 hunks
C (docstring, +5), B (CHECK-ONLY `gp_path=`, +1 net), D (BEGIN/END-
FROZEN-LOG dump, +8) on top of the landed variant, keeping the
variant's one-line resolver — swarm80 hunk A / `_resolve_gp()` is NOT
in this diff (deviation from swarm79/80 text recorded in swarm82;
duplicate `import os` at :50/:66 and mid-file import stay, cosmetic).
Target: `drafts/delta_r2_t16_wrapper.py` only; no pin/gate/cap/
workflow change. Nothing committed/pushed/submitted without Jason
approval for that push; bundle with the variant in the same approved
push if unpushed, else slot waits for this push + re-probe (swarm82).

## 0. Pins, expected post-sha, and how it was obtained (method)

- Pre-patch (verified at writing, before and after generation):
  337 lines, sha256
  `f03a79460103f439fcd4d9aa29ad9040cf3853a4e187dff0554ca9434def15ea`.
  If the target no longer hashes to this at apply minute: STOP,
  regenerate — never force (swarm82 sha gate).
- **Expected post-patch: 351 lines (+14 = C5+B1+D8), sha256
  `6e819ef8e5cca19a588f29fb714e5dfeb617e27a48bb8c19a1134160edb0a382`.**
  If main's applied file hashes differently, the applied text is not
  this diff — stop and reconcile before dispatch; quote this sha in
  the dispatch card/fold-in.
- Method (mechanical, reproducible, no hand-typing of hunks): a
  throwaway generator asserted the pre-sha and 337 lines, then made
  exactly three anchored replacements, each asserted to occur exactly
  once in the pre-text — C: insert the 5 swarm80 docstring lines after
  the docstring RESULT line; B: replace the 2-line CHECK-ONLY print
  with swarm80's 3-line form; D: insert swarm80's 8 dump lines after
  the START/RESULT summary loop, before the first DEFECT check — and
  rendered the result with `difflib.unified_diff(n=7)`,
  `a/`/`b/drafts/delta_r2_t16_wrapper.py`. Hunk text C/B/D is verbatim
  swarm80 §1 hunks 1/3/4 (only line numbers/context shifted: C
  `@@ -11,14 +11,19 @@`, B `@@ -215,15 +220,16 @@`,
  D `@@ -317,14 +323,22 @@`).
- Verified on scratch only (`/tmp/cbd_check/`): `patch -p1 --dry-run`
  clean, applied scratch copy = 351 lines hashing to the post-sha
  above, `compile(...)` ok (no wrapper/CAS run). Grep surface on
  post-text: `gp_path={GP}` ×2 (CHECK-ONLY :227 post, START :245
  post), `BEGIN-FROZEN-LOG` ×2 in source (C docstring + D print;
  only the D print reaches stdout, so slot.log extraction sees one
  BEGIN/END pair), `_resolve_gp` ×0, variant resolver line and
  `import os, shutil` intact, script pin `ac991143…`, export pin
  `dc65c5c4…`, `CAP_S = 300` unchanged. Frozen log
  `drafts/pari_20261220_t16_sgen_valuations.log` absent locally.
- C-text truth check against the variant resolver: "$GP_BIN, else
  Sage-env gp, else PATH gp" matches the one-liner's order
  (`$GP_BIN` > Sage-env if `.exists()` > `shutil.which` > `"gp"`);
  the `.exists()`-vs-executable nuance is preflight's
  `gp-not-executable` REFUSE, as swarm82 analysed. C is only true
  once B+D land — apply all three in the one touch, never C alone.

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
@@ -215,15 +220,16 @@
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
@@ -317,14 +323,22 @@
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

## 2. Apply checklist for main (swarm82 + swarm80 §2.4–5, condensed)

1. Confirm target still hashes to pre-sha `f03a7946…` (337 lines);
   apply this diff (never retype hunks); confirm post-sha
   `6e819ef8…` (full §0) and 351 lines. Mismatch either side = STOP.
2. Static compile check (no run): `PYTHONDONTWRITEBYTECODE=1 python3 -c
   "compile(open('drafts/delta_r2_t16_wrapper.py').read(),'wrapper','exec')"`.
3. Confirm pins `ac991143…`/`dc65c5c4…`, cap300, frozen log absent
   locally and from pushed tree; no workflow/gate edit in this touch
   (workflow sha re-quoted separately at push — it drifted twice,
   swarm82; this diff neither needs nor fixes it, D makes scored
   evidence independent of its `cp drafts/*.log … || true` line).
4. Push only under Jason approval; dispatch `--check-only
   --variant-b-jason-approved-20261221` probe first. Acceptance:
   `CHECK-ONLY pass` with `gp_path=` = system PATH gp (quote actual,
   never a miniforge3 path on runner — now provable pre-burn, which
   is B's whole point), memGate pass with actual avail/swapFree
   quoted. Swap REFUSE ⇒ stop; swarm79 §2.2 waiver is a separate
   explicit decision + approved push + re-probe.
5. Slot acceptance scored from the `BEGIN-FROZEN-LOG`..`END-FROZEN-LOG`
   extraction in slot.log (swarm80 §2.5), never wrapper rc/summary
   prints and never the workflow-cp'd log file (cross-check sha only).
   D is unconditional and after DONE/before DEFECT returns, so
   defect/timeout logs are evidence too; a preflight REFUSE emits no
   BEGIN block. Expected s=0 RESULT = landed identification, pays
   nothing toward δ_class (quote paired with that ceiling).

FOLD: delta C+B+D diff specified mechanically on variant f03a7946 (337 lines) → expected 351 lines, post-sha256 6e819ef8e5cca19a588f29fb714e5dfeb617e27a48bb8c19a1134160edb0a382, method = 3 once-asserted anchored replacements (C +5 docstring, B +1 CHECK-ONLY gp_path=, D +8 BEGIN/END-FROZEN-LOG dump, verbatim swarm80 hunks 1/3/4) + difflib n=7, scratch patch dry-run/apply reproduced post-sha and compile ok, repo untouched; variant one-line resolver kept (no _resolve_gp), pins/cap/workflow untouched; main applies only if pre-sha still f03a7946, confirms post-sha, Jason-approved push, --check-only probe quoting gp_path= before slot, scored from BEGIN/END extraction.
Friction: swarm82 left the post-sha to "the generator" without naming the generation method, so a hand-applied C+B+D could claim compliance while drifting from swarm80 text (the exact failure swarm80's friction rule was written against, now one variant later). Rule: every on-top-of-variant diff sheet states its generation method (anchored replacements, uniqueness asserts, diff renderer/context) alongside pre/post sha+lines, and verifies by scratch patch-apply reproducing the post-sha — a post-sha with no method is not checkable. Measure: main's applied wrapper hashes to 6e819ef8… or the deviation is named before dispatch; any retyped hunk is a violation.
