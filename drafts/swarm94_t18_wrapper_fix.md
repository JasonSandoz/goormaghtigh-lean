# swarm94 9/10 — t18 prod wrapper: exact fixes, diff-ready

Scope: this sheet only. Target of the diff (not edited here):
`drafts/t18_cond2_prod_wrapper.py`. No Lean/git/heavy/dispatch.
Defects per `drafts/swarm93_cond2_t15_t18.md` §2 (t18 prod row).

## Fix 1 — prod-N formula: 64 → 80

Sheets price t18 prod at `Np = ceil10(80 + Lmax_own + 15)` with
T=80 (`now_t18.md:103`, `build_t18_diag_card.md:59`,
`finish_t15_t18.md:38`; wrapper header itself states T=80,
e=35). Code gates `ceil10(64 + Lmax + 15)` ("t14 pricing rule",
t14's T, not t18's): argument under by 16, so gated Np is
10 or 20 low depending on Lmax mod 10. Fix both the gate
arithmetic and its printed label, and the header statement.
Never dispatch on the 64 form.

## Fix 2 — remove the cap3600 assertion

Code asserts `TREE_CAP = 3600` / `cap3600 frozen` /
`cap3600-frozen`. Sheets say prod cap (1800 vs longer) is a
Jason decision with Lmax in hand (`now_t18.md:103-104`,
`build_t18_diag_card.md:59-60`); no such decision is recorded.
Code assertion ≠ authorisation. Fix: delete the hardcoded
3600 everywhere; tree cap becomes a required env input
`T18_PROD_CAP` plus a non-empty `T18_PROD_CAP_DECISION`
recording the Jason decision it came from, fail-closed
(EXIT:2 via existing `fail`) if either is absent/invalid.
No default, no whitelist (3600 is neither asserted nor
banned — it is Jason's to pick or not), and the START line
prints the actual cap + decision ref instead of
`cap3600-frozen`. Toy/calib cap600 and gp-timeout600 are
unchanged; acceptance conjuncts unchanged.

## Diff (apply to `drafts/t18_cond2_prod_wrapper.py`)

```diff
--- a/drafts/t18_cond2_prod_wrapper.py
+++ b/drafts/t18_cond2_prod_wrapper.py
@@ -2,12 +2,15 @@
 
 GATED: refuses unless env T18_PROD_N and T18_DIAG_LMAX are set
 from a landed full/subset diag LOSSCHECK, with
-T18_PROD_N == ceil10(64 + T18_DIAG_LMAX + 15) (t14 pricing rule).
+T18_PROD_N == ceil10(80 + T18_DIAG_LMAX + 15) (T=80, margin 15).
 No diag pricing on disk yet (subset diag reps16,32 N=7500 first);
 this wrapper must not be dispatched with invented N/Lmax.
+Prod tree cap is NOT asserted here: env T18_PROD_CAP and
+T18_PROD_CAP_DECISION (recorded Jason decision, with Lmax in
+hand) are required; absent either, fail closed. No default cap.
 
 Chain: toy cap600 -> calib full reps cap600 -> prod full reps
-4,8,12,16,20,24,28,32 cap3600 frozen -> Q-verifier same slot.
+4,8,12,16,20,24,28,32 cap=T18_PROD_CAP -> Q-verifier same slot.
 Acceptance conjunctive: prod RESULT cond2=1 stable=1 calib=1
 GRH=1 AND verifier RESULT ok=1 AND export JSON in slot-out/.
 Missing RESULT = failure. Labels: GRH-conditional, cond1=1,
@@ -18,7 +21,8 @@
 
 GHA-ONLY (apt gp symlink, fails closed locally), dispatch
 --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2, env via
-heavy-slot env input: T18_PROD_N=<n> T18_DIAG_LMAX=<lmax>.
+heavy-slot env input: T18_PROD_N=<n> T18_DIAG_LMAX=<lmax>
+T18_PROD_CAP=<seconds> T18_PROD_CAP_DECISION=<jason-decision-ref>.
 """
 
 import hashlib
@@ -50,7 +54,6 @@
 VERIFIER = "drafts/stoll_q_verifier.py"
 TOY_CAP = 600
 CAL_CAP = 600
-TREE_CAP = 3600
 FULL_REPS = "4,8,12,16,20,24,28,32"
 TOY_N = 220
 
@@ -172,13 +175,24 @@
     if not n_raw.isdigit() or not l_raw.isdigit():
         fail(2, "T18_PROD_N/T18_DIAG_LMAX unset: diag pricing required, no invented N")
     n, lmax = int(n_raw), int(l_raw)
-    expect = -(-(64 + lmax + 15) // 10) * 10
-    print(f"prod_N={n} diag_Lmax={lmax} expect_ceil10_64_Lmax_15={expect}", flush=True)
+    expect = -(-(80 + lmax + 15) // 10) * 10
+    print(f"prod_N={n} diag_Lmax={lmax} expect_ceil10_80_Lmax_15={expect}", flush=True)
     if n != expect:
         fail(2, f"prod N {n} != priced {expect}; stop + reprice")
     return n
 
 
+def prod_cap():
+    cap_raw = os.environ.get("T18_PROD_CAP", "")
+    decision = os.environ.get("T18_PROD_CAP_DECISION", "").strip()
+    if not cap_raw.isdigit() or int(cap_raw) <= 0 or not decision:
+        fail(2, "T18_PROD_CAP/T18_PROD_CAP_DECISION unset: prod cap "
+                "is a Jason decision with Lmax in hand, no default")
+    cap = int(cap_raw)
+    print(f"prod_cap={cap} cap_decision={decision}", flush=True)
+    return cap, decision
+
+
 def run_step(name, cap, args, log_path, start_lines, heartbeat=False):
     argv = ["timeout", str(cap), "python3", "-u", DRIVER, *args]
     stop_hb = threading.Event()
@@ -286,6 +300,7 @@
         return 2
 
     n_prod = prod_n()
+    tree_cap, cap_decision = prod_cap()
     common_start = (
         "memGateB-substituted-GHA gp=apt "
         "queue=drafts/now_t18.md GRH-conditional "
@@ -331,7 +346,7 @@
 
     memgate()  # re-checked before tree (card:154); fail -> exit 2
     tree_rc = run_step(
-        "tree", TREE_CAP,
+        "tree", tree_cap,
         ["--t", "18", "--selmer-json", SELMER,
          "--disk-mod", "4", "--disk-residue", "0",
          "--disk-reps", FULL_REPS, "--N", str(n_prod), "--guard", "10",
@@ -341,7 +356,7 @@
          "--output", OUT_JSON],
         TREE_LOG,
         [f"START t18 COND2-PROD full-reps v7 N{n_prod} "
-         f"cap3600-frozen gp-timeout600 {utc()} IN-RUN "
+         f"cap{tree_cap} cap_decision={cap_decision} gp-timeout600 {utc()} IN-RUN "
          f"{common_start} priced-from-diag-Lmax "
          f"export_prod={OUT_JSON} verifier-same-slot "
          "kerDimUpper=11 slack=4 Stage1-not-trueAnn GRH-conditional",
```

## Post-apply checks (main, before any dispatch)

1. `grep -nE '64 \+ lmax|ceil10\(64|cap3600|TREE_CAP'`
   on the wrapper → zero hits (the sha256 pin containing
   `64` is not a hit for these patterns; do not touch pins).
2. `grep -n '80 + lmax + 15\|ceil10(80'` → gate + header.
3. Syntax-check the patched file; gate behaviour: unset
   `T18_PROD_CAP`/`T18_PROD_CAP_DECISION` ⇒ EXIT:2 before
   toy; N priced on the 64 form ⇒ EXIT:2 at `prod_n()`.
4. Dispatch still requires, separately: landed t18 diag
   Lmax, Np from `ceil10(80+Lmax+15)`, and the recorded
   Jason cap decision. This diff authorises no launch.

FOLD: t18 prod wrapper two defects fixed diff-ready —
formula `ceil10(64+Lmax+15)`→`ceil10(80+Lmax+15)` (T=80;
64-form Np 10–20 low, never dispatch on it) and cap3600
assertion removed (no hardcoded/default tree cap; required
env `T18_PROD_CAP` + `T18_PROD_CAP_DECISION`, fail-closed
EXIT:2, START line prints actual cap+decision). Wrapper
itself not edited in this scope; no launch authorised —
landed diag Lmax + recorded Jason cap decision still owed.

Friction: defect pair survived because header stated T=80
while gate used t14's 64 and sheets left cap to Jason while
code froze 3600 — grep wrappers for `ceil10(` constants and
`*_CAP =` against the live queue sheet at build time, not
at dispatch time.
