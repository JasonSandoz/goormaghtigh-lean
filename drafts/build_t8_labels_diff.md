# Build: t8 labels diff (R1.H2.R1.H1 Branch A)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS,
generator not run, diff not applied to the repo copy.
H2 OPEN. Ceiling whole: **both halves landed, promotion owed**;
Stage-1 exports=4 (C7,C13,C19,t8), promotions/true-Ann=0,
Coleman-closed=0. Gate=alpha0-unit/c_e, discharged on the
alpha0-unit disjunct (`alpha0_hol_mod3=1`, kernel_dim=13);
c_e not needed, j0 unused/insufficient.

## Verified build inputs (recomputed this slot)

- `drafts/gen_t8_promotion.py` sha256
  `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`
  (668 lines); MAIN_LABELS L1/L3/S1a/S1b/S1c/shape and
  MAIN_DECISIONS b1_b2/fused_field/p0_gate/build/lead_spec
  all `None` (11 total) — fused emit refuses by design.
- Finite layer `drafts/h2_coleman_t8_finite.lean` sha256
  `ba005bcd598581aa12cfbada8dbb5d255eb80e398e8753b0d4661e574ce23a78`,
  Check A EXIT:0 (`check_20261220_t8_finite.log`).
- cond2 tag=q_computed prod N=1280/1290 verifier ok=1;
  provenance whole: t8 bnfcertify=1 unconditional, cond2
  driver GRH=unknown (driver label only, neither moves other).

## Build step 1 — factual labels diff (ready to apply, main)

Extracted verbatim from `coleman_t8_gen_labels_patch.md` and
re-verified this slot on a /tmp copy: `patch -p1 --dry-run`
EXIT:0, apply EXIT:0, AST parse OK, 707 lines, `None` count
still 11 (no main pick filled, refusal intact), patched-copy
sha256 `c6f0def269bfaa921fe18bb5bce1ccce22a3439327f7e97812da2d73ea0703b1`.
Applying changes emitted header bytes: finite sha above stops
being current, Check A re-owed at new sha (serialized/GHA),
old sha quoted only as prior. No % bump.

```diff
--- a/drafts/gen_t8_promotion.py
+++ b/drafts/gen_t8_promotion.py
@@ -163,6 +163,43 @@
     "lead_spec_source": None,    # where lead_spec lives, if consumed
 }
 
+# Factual label fields (coleman_t8_labels_fill.md section 1 +
+# coleman_t8_promotion_exact.md "labels that travel whole").
+# Factual only: these fill NO main pick -- MAIN_LABELS /
+# MAIN_DECISIONS above stay None until main supplies exact text
+# (labels_fill section 2), and emit_fused() still refuses.
+# Gate is alpha0-unit/c_e, discharged on the alpha0-unit
+# disjunct; no promotion / true-Ann / curve-closed claim.
+# Prior finite layer ba005bcd598581aa12cfbada8dbb5d255eb80e398
+# e8753b0d4661e574ce23a78 (check_20261220_t8_finite.log,
+# EXIT:0) is deliberately NOT an emitted line: applying this
+# block changes emitted bytes, so that sha stops being current
+# and Check A is re-owed at the new sha before any quote.
+FACTUAL_LABEL_LINES = (
+    "  Factual labels (labels_fill section 1; travel whole):",
+    "  curve=t8 branch=A (y=0 mod 12) prime p=3 prec10/guard15",
+    "  gate=alpha0-unit/c_e alpha0_hol_mod3=1 kernel_dim=13",
+    "    alpha0_pass_rows=1 (alpha0-unit disjunct; c_e polygon",
+    "    not computed/not needed; j0 not used, insufficient alone)",
+    "  exact lift c := -L0/L13 (unit pivot); shadow c=19980",
+    "    mod 3^10 shadow only, designed, not discharged here",
+    "  cond2: RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed",
+    "    depth=4 |Y|=4 N=1280/1290 stable=1 constancy=mod4",
+    "    calib=1 isoUsed=0",
+    "    (drafts/halving_t8_prod_v6_n1280_20261220.log);",
+    "    verifier ok=1 s=3 rankSigma=3 kerSigmaDim=0",
+    "    sigmaD0_nonzero=1 (drafts/stoll_q_t8_verify.log)",
+    "  provenance: t8 bnfcertify=1, unconditional",
+    "    (drafts/pari_20261219_t8_certify.log); cond2 driver",
+    "    GRH=unknown is driver provenance only; neither label",
+    "    upgrades or downgrades the other; labels travel whole",
+    "  counts: Stage-1 exports=4 (C7, C13, C19, t8);",
+    "    promotions/true-Ann=0; Coleman-closed curves=0; H2 open",
+    "  Stage-1 until the fused step closes; the fused field,",
+    "    when staffed, is a labelled hypothesis, not proved",
+    "    in Lean. Finite layer only -- not promotion.",
+)
+
 
 def sha256_file(path):
     h = hashlib.sha256()
@@ -446,6 +483,8 @@
         "  none indicated. Exact c := -L0/L13 is asserted by the",
         "  fused field, not constructed in Lean from the shadow.",
         "",
+        *FACTUAL_LABEL_LINES,
+        "",
         "  Input pins (sha256, audit_prep section 1):",
     ]
     for rel in (COLEMAN, SELMER, QEXPORT,
```

## Build step 2 — main picks diff (STOP until main supplies text)

Swarm fills none of these; paraphrase would open the slot on
unowned theory text. Main replaces each `None` verbatim, or
records a dated STOP naming the unstatable label:

```diff
 MAIN_LABELS = {
-    "L1": None,        # row = log D0, sign/basepoint, Gamma = <D0>
-    "L3": None,        # pairing form = plain dot in omega-coordinates
-    "S1a": None,       # sigma identification, unconditional, isoUsed=0
-    "S1b": None,       # halving completeness, depth 4<40, N=1280/1290
-    "S1c": None,       # Stoll Thm 2.1 + saturation => vanishing
-    "shape": None,     # C2/C3 shape pins, disk/sign/c0 pins
+    "L1": "<main verbatim>", "L3": "<main verbatim>",
+    "S1a": "<main verbatim>", "S1b": "<main verbatim>",
+    "S1c": "<main verbatim>", "shape": "<main verbatim>",
 }
 MAIN_DECISIONS = {
-    "b1_b2_disposition": None,
-    "fused_field_name_statement": None,
-    "p0_gate_field_name": None,
-    "build_mechanism": None,
-    "lead_spec_source": None,
+    "b1_b2_disposition": "<main verbatim or n/a+reason>",
+    "fused_field_name_statement": "<main verbatim>",
+    "p0_gate_field_name": "<main verbatim>",
+    "build_mechanism": "<importable|standalone>",
+    "lead_spec_source": "<path or n/a+reason>",
 }
```

OBLIGATIONS row per label at structure creation. Forbidden:
vacuous Prop/log fill, bare mod-3^10 field, c_e/j0 claim,
second normalisation, sorry/admit/axiom/native_decide,
#-commands, wholesale Mathlib import, hand-copied tables.

## Build order + acceptance

1. Re-verify generator sha; drift = STOP, re-issue hunks.
2. Apply step 1, regenerate finite, `--check` byte-identical,
   Check A at new sha + log/EXIT/sha recorded.
3. Main fills step 2 verbatim; fused emit (refuse asserts
   before write), `--check` PASS.
4. Check B serialized (GHA heavy-slot parallel per-target or
   local under gate), axioms scratch subset
   propext/Classical.choice/Quot.sound, mutations binding.
5. Docs same turn (STATUS/plan/README/OBLIGATIONS/status);
   promotions 0->1 only on full bundle PASS, labels whole.

## Friction footer

- Trouble: t8 label sheets stack while the build waits on
  main picks, and each new sheet risks re-stating factual
  fields with drift. Rule: this sheet is the build artefact;
  factual diff is machine-extracted + apply-verified on /tmp
  (dry-run/apply/AST/None-count recorded), main-pick diff is
  a STOP skeleton with no invented text. Next artefact must
  be the applied step-1 regeneration log or main's verbatim
  picks — not another design sheet.
- Trouble: self-staling finite sha in emitted header.
  Rule: prior sha in generator comment only, Check A re-owed
  at new sha before any quote (carried from labels patch).
- Guessed: nothing factual. Measured: both shas, diff
  dry-run/apply, AST, line/None counts, patched sha.
