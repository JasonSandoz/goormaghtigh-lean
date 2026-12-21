# swarm97 — cond2 main-owed (non-Jason) fixes, diff-ready

Date: 2026-12-21. Scope ONLY this file. Source:
`drafts/swarm96_cond2_t15_t18_gates.md` §4.4 (the three
actionable main/agent-owed items), re-verified on disk by
light grep/sha only. **Nothing below is applied by this
sheet**: no wrapper/dispatcher edit, no slot.log download
or banking, no git/Lean/heavy/GHA run. Each fix is spec'd
so main can apply it verbatim and check it mechanically.

Excluded as Jason's (swarm96 §4.1–4.3, untouched here):
t15 fork / N-ceiling raise, t18 N>7500 or structural-vs-
defer, all four prod caps. Also excluded: fold t16 v4
bundle *when it lands* (swarm96 §4.4 last clause) —
conditional, no artefact to fold in this sheet.
Labels unchanged throughout: t15–t18 GRH-conditional,
cond1=1, Stage-1/halving not true-Ann, δ_class unbounded;
no cond2 row landed for any of the four; applying any fix
below authorises no dispatch and closes nothing.

On-disk state confirmed at writing:
- `drafts/t18_cond2_prod_wrapper.py`: `ceil10(64 + …)` at
  header line 5 and gate `64 + lmax + 15`; `TREE_CAP = 3600`
  line 53, `cap3600 frozen` line 10, `cap3600-frozen` in
  START line — both swarm94 defects still live.
- `drafts/t17_v4_dispatch.py`: `VERIFIER_PIN = None` line 59;
  header lines 14–20 still say `verify_t17_v4.py` "does not
  exist yet", though the file exists (64,780 B, sha256 in
  Fix 2) with an exact-component branch.
- `drafts/banked_20261221_t18diag_50853836543.log`: absent.

## Fix 1 — t18 prod wrapper: ceil 64→80, delete cap3600

Target: `drafts/t18_cond2_prod_wrapper.py`. This is the
swarm94 diff (`drafts/swarm94_t18_wrapper_fix.md`)
restated verbatim, plus one swarm97 header correction
marked †: swarm94 predated the diag landing, so its
retained line "subset diag reps16,32 N=7500 first" is now
false — diag ran EXIT:4, no Lmax exists (swarm96 §1).
Defects: (a) sheets price `Np = ceil10(80 + Lmax + 15)`,
T=80; the 64-gate underprices Np by 10–20 — never
dispatch on it. (b) `cap3600` asserted in code where prod
cap is Jason's decision with Lmax in hand; code assertion
≠ authorisation. Fix deletes the hardcoded cap: required
env `T18_PROD_CAP` + non-empty `T18_PROD_CAP_DECISION`,
fail-closed EXIT:2, no default, no whitelist (3600 neither
asserted nor banned).

```diff
--- a/drafts/t18_cond2_prod_wrapper.py
+++ b/drafts/t18_cond2_prod_wrapper.py
@@ -2,12 +2,15 @@
 
 GATED: refuses unless env T18_PROD_N and T18_DIAG_LMAX are set
 from a landed full/subset diag LOSSCHECK, with
-T18_PROD_N == ceil10(64 + T18_DIAG_LMAX + 15) (t14 pricing rule).
-No diag pricing on disk yet (subset diag reps16,32 N=7500 first);
-this wrapper must not be dispatched with invented N/Lmax.
+T18_PROD_N == ceil10(80 + T18_DIAG_LMAX + 15) (T=80, margin 15).
+†No diag pricing on disk: subset diag reps16,32 N=7500 ran
+†EXIT:4 (run 50853836543), no measured Lmax; this wrapper
+†must not be dispatched with invented N/Lmax.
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

(† lines: drop the † markers when applying; they only
flag the swarm97 addition over swarm94.)

Post-apply checks (main, before any dispatch — swarm94
§post-apply, unchanged):
1. `grep -nE '64 \+ lmax|ceil10\(64|cap3600|TREE_CAP'`
   on the wrapper → zero hits (sha256 pins containing
   `64` are not hits; do not touch pins).
2. `grep -n '80 + lmax + 15\|ceil10(80'` → gate + header.
3. Syntax-check; gate behaviour: unset
   `T18_PROD_CAP`/`T18_PROD_CAP_DECISION` ⇒ EXIT:2 before
   toy; N priced on the 64 form ⇒ EXIT:2 at `prod_n()`.
4. Dispatch still separately requires: landed diag Lmax
   (absent — EXIT:4 at N=7500), Np from
   `ceil10(80+Lmax+15)`, recorded Jason cap decision, and
   Jason's call on N>7500 vs structural vs defer. This
   fix authorises no launch. Toy/calib cap600,
   gp-timeout600, acceptance conjuncts unchanged.

## Fix 2 — t17 dispatcher: pin VERIFIER_PIN, fix stale header

Target: `drafts/t17_v4_dispatch.py`. `drafts/verify_t17_v4.py`
exists on disk with the exact-component branch the gate
demands (`gate()` also greps for `exact-component`), so
the only shut part is `VERIFIER_PIN = None` (line 59) plus
the header claiming the verifier does not exist. Pin
value measured this sheet (light sha256sum, file
64,780 B):

```
a4d4c2c73ddbb0ffa1f1f0f292646a2e759fc3df69248dfdbc8ec4dffee84ddb
```

Pre-apply guard: main re-runs `sha256sum
drafts/verify_t17_v4.py` at apply time; if it differs
from the value above, STOP — the file changed since this
sheet, re-derive the pin and re-check the exact-branch
claim, do not pin blind. (Pinning a drifted file would
either gate-shut forever or bless an unreviewed verifier.)

```diff
--- a/drafts/t17_v4_dispatch.py
+++ b/drafts/t17_v4_dispatch.py
@@ -11,11 +11,11 @@
 Hensel first pass, exact only p=2 Hensel-fail, cap 120 exact
 tests) toy PASS; production not run, no v4 JSON.
 
-GATE (fail closed): drafts/verify_t17_v4.py does not exist yet
-and generic_selmer_verifier.py has NO exact-component branch
-(grep count 0), so it would Hensel-re-search and reject rescued
-rows. --print/--run-slot refuse until verify_t17_v4.py lands
-with the exact-component branch (mirror verify_t16_v4.py) and
-its sha256 is pinned below (VERIFIER_PIN). Exporter-only slot
-self-defeats; do not dispatch around this gate.
+GATE (fail closed): drafts/verify_t17_v4.py exists with the
+exact-component branch and its sha256 is pinned below
+(VERIFIER_PIN); generic_selmer_verifier.py has NO such branch
+and would Hensel-re-search and reject rescued rows, so never
+substitute it. --print/--run-slot refuse on pin drift or a
+missing exact-component branch. Exporter-only slot
+self-defeats; do not dispatch around this gate.
 
 Frozen slot: toy gate gp cap120 (T17V4_TOY=1, RESULT
 t17_v4_toy pass=1, no stage lines), exporter gp cap900 frozen,
@@ -56,7 +56,8 @@
 EXPORTER_PIN = ("9bc59063fab9dabec5567d00bed5030b4e802e20b"
                 "7711a2f62408928e30e3c8a")
-VERIFIER_PIN = None  # pin when verify_t17_v4.py lands; None = gate shut
+VERIFIER_PIN = ("a4d4c2c73ddbb0ffa1f1f0f292646a2e759fc3df"
+                "69248dfdbc8ec4dffee84ddb")
 TOY_CAP, EXPORTER_CAP, VERIFIER_CAP = 120, 900, 300
```

Also update the file's friction footer measure line
(`# - Measure: next artefact = verify_t17_v4.py + pin +
slot …`, end of file) at apply time to record pin landed;
exact replacement is main's wording, not load-bearing.

Post-apply checks (main):
1. `grep -n 'VERIFIER_PIN' drafts/t17_v4_dispatch.py` →
   pinned value, no `= None`; header no longer says
   "does not exist".
2. `sha256sum drafts/verify_t17_v4.py` equals the pin.
3. Dispatcher `--check`/`--print` no longer refuse on the
   verifier gate (exporter pin must also still match;
   drift there is its own STOP). `--self-test` still ok.
4. Pinning opens the gate; it does not dispatch. Slot
   order stays t16 before t17 (swarm96 §1), caps frozen
   (toy120 → exporter900 → verifier300, inner1500), and
   full discharge still means exactCertAccepted≥2 and
   isoUsed=0 in the landed RESULT+JSON+verifier bundle —
   partial/none keep cond2 halving locked, kerDimUpper=7
   quoted, GRH label stays.

## Fix 3 — bank t18 diag slot.log (run 50853836543)

Artefact: `slot.log` from GHA run 50853836543
(`t18_b_gha_wrapper.py` subset diag reps16,32, N=7500,
cap1800: toy pass=1 EXIT:0, calib=1 EXIT:0, tree no
RESULT EXIT:4, elapsed 1005s, export absent, no cond2
claim — swarm94 run-id sheet, swarm96 §1).
Destination (exact, per swarm94 suggestion):
`drafts/banked_20261221_t18diag_50853836543.log`
— confirmed absent at writing; do not overwrite if it
appears meanwhile, diff/sha it instead.

Expected identity (swarm94, verify after download):
- size 21,582 B, 169 lines
- sha256
  `fda65230e4880018e0c12b4ed22aa096930ffc04369cafc2c8050ba1d234eadc`

Procedure for main (download is main's step, not done
here): fetch the run's artifact, extract **slot.log
only** (artifact also carries the whole `drafts/` glob,
~20MB uncompressed — do not bank the glob), place at the
destination above, then verify mechanically:

```
sha256sum drafts/banked_20261221_t18diag_50853836543.log
wc -c -l  drafts/banked_20261221_t18diag_50853836543.log
```

Acceptance: sha256 and byte count match exactly; tail
shows `elapsed_seconds: 1005` / `EXIT:4` and no cond2
RESULT. Any mismatch ⇒ STOP, do not bank under this
name, report the observed sha/size — a mismatched log is
not the identified run's evidence. Banking records the
EXIT:4 censoring point only: max observed loss 3626 is
not a measured Lmax, prod stays unpriced, N>7500 stays
Jason's, precision-vs-obstruction at the rep16 depth0
halve stays undecided. Fold line then updates swarm96's
"unbanked" to banked-with-sha in the live queue sheet.

## Order and non-effects

Any order; Fix 3 first if main wants the evidence banked
before touching wrappers. None of the three needs a cap,
an N, or a Jason decision; none extends a cap, raises an
N, dispatches a slot, or changes a label. After all
three, remaining cond2 blockers are exactly swarm96 §4.1–
4.3 (Jason) plus the t16 v4 fold-when-landed and the
iso gates themselves.

FOLD: main-owed non-Jason cond2 fixes spec'd diff-ready,
none applied — (1) t18 prod wrapper: `ceil10(64+Lmax+15)`
→ `ceil10(80+Lmax+15)` (T=80, 64-form 10–20 low) and
cap3600 assertion deleted for required env
`T18_PROD_CAP`+`T18_PROD_CAP_DECISION` fail-closed EXIT:2
(swarm94 diff + header now records diag EXIT:4/no Lmax);
(2) t17 dispatcher: `VERIFIER_PIN` None →
`a4d4c2c7…84ddb` (verify_t17_v4.py 64,780 B, re-sha at
apply, STOP on drift) + stale "does not exist" header
fixed, gate opens but no dispatch, t16-before-t17 order
kept; (3) bank run 50853836543 slot.log only to
`drafts/banked_20261221_t18diag_50853836543.log`, accept
iff 21,582 B / sha256 `fda65230…eadc`, mismatch = STOP.
Jason items (t15 fork, t18 N>7500, all prod caps) and
t16-fold-when-landed excluded; labels GRH-conditional /
cond1=1 / Stage-1-not-true-Ann / δ_class unbounded, no
cond2 row landed, nothing authorised to launch.

Friction: all three fixes were already fully diagnosed
in swarm94/swarm96 yet sat unapplied across generations
while inventories re-derived them — diagnosis without an
apply-owner and a post-apply grep in the same fold just
re-queues itself. Smallest fixing rule: a diff-ready fix
sheet names its applier (main) and the exact post-apply
check, and the next inventory greps for the defect
pattern first (`ceil10(64`, `cap3600`, `VERIFIER_PIN =
None`, banked-name absence) and reports applied/still-live
in one line instead of re-specifying. Measure: next
cond2 inventory's first grep block shows zero of those
four patterns, or names main as the blocker explicitly.
