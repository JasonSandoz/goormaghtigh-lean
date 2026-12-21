# Coleman t8 generator labels patch (exact, not applied)

Date: 2026-12-21 (swarm76 6/10). Scope: ONLY this file. Exact
unified-diff text below, **not applied**; `drafts/gen_t8_promotion.py`
not edited, generator not run, no Lean/git/heavy CAS/commit.
Gate = alpha0-unit/c_e (discharged on the alpha0-unit disjunct).
**No promotion claim**: ceiling stays "both halves landed,
promotion owed"; Stage-1 exports = 4 (C7, C13, C19, t8),
promotions/true-Ann = 0, Coleman-closed curves = 0, H2 open.

Sources: `drafts/coleman_t8_labels_fill.md` (factual fields §1,
main picks §2 blank, acceptance §3),
`drafts/coleman_t8_promotion_exact.md` (gate disjunct, landed
halves, labels-that-travel-whole), target as read:
`drafts/gen_t8_promotion.py` 668 lines, sha256
`5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`
(unchanged by this sheet; re-verify before applying — drift = STOP,
re-issue hunks, never force).

## What the patch fills, and what it deliberately does not

Current `emit_header()` (L409–460) already carries ceiling,
P0/alpha0-unit prose, gate disks, lead signs, shadow c=19980
mod 3^10 + residual Sage-basis pin, and 5 input pins — but no
literal `gate=` line, no cond2 line, no provenance line, no
curve/branch/p/prec-guard line, no counts. labels_fill §3
acceptance requires the generator header to carry exactly
`gate=`, cond2 tag `q_computed` (prod N=1280/1290, verifier
ok=1), and provenance whole. The patch adds one
`FACTUAL_LABEL_LINES` tuple after `MAIN_DECISIONS` (L164) and
unpacks it into `emit_header()` before "Input pins" (L449) —
single source, deterministic, no timestamps.

| factual field (labels_fill §1 / promotion_exact) | in patch |
|---|---|
| curve=t8, branch=A (y=0 mod 12), p=3, prec10/guard15 | emitted line 2 |
| gate=alpha0-unit/c_e, alpha0_hol_mod3=1, kernel_dim=13, alpha0_pass_rows=1; c_e not computed/not needed; j0 unused/insufficient | emitted lines 3–5 |
| exact lift c := -L0/L13 (unit pivot); shadow 19980 mod 3^10 only, designed not discharged | emitted lines 6–7 |
| cond2 RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4 \|Y\|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0 + prod log; verifier ok=1 s=3 rankSigma=3 kerSigmaDim=0 sigmaD0_nonzero=1 + verify log | emitted lines 8–13 |
| provenance bnfcertify=1 unconditional + certify log; cond2 driver GRH=unknown is driver provenance only, neither label moves the other | emitted lines 14–17 |
| counts 4 / 0 / 0, H2 open; Stage-1 until fused step; fused field = labelled hypothesis, not proved in Lean | emitted lines 18–22 |
| finite layer sha ba005bcd…23a78, EXIT:0 | **comment only, not emitted** (see caveat) |
| pins re-verified at consumption; superseded bridge shas not quoted | unchanged: existing `PINS`/`verify_pins()` already do this; patch adds no pin and quotes no superseded sha |

NOT filled (labels_fill §2, main-owned, stay `None`):
L1, L3, S1a, S1b, S1c, shape, B1/B2 disposition, fused-field
name/statement, p0_gate field name, build mechanism,
lead_spec source — all 11 `None` entries untouched, so
`emit_fused()` still refuses and the promotion slot does
**not** open on this patch. L2 remains cited, not re-derived.

Caveat — finite-layer sha: applying the patch changes emitted
header bytes, so the landed finite file
(`ba005bcd598581aa12cfbada8dbb5d255eb80e398e8753b0d4661e574ce23a78`,
`check_20261220_t8_finite.log` EXIT:0) is no longer the current
emission. That sha is therefore recorded only in a generator
comment, never as an emitted line (emitting it would be
self-staling). After main applies + regenerates: `--check`
byte-identical, Check A re-owed at the new sha (serialized,
main-only), old sha quoted only as prior. No % bump for this.

## Exact unified diff (not applied)

Apply from repo root with `patch -p1` (or `git apply`) only
after re-verifying the target sha above.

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

## Verification (textual / /tmp copy only; generator not run)

- Patch generated by diffing the read target against a /tmp
  copy with exactly the two insertions above; `patch -p1
  --dry-run` + apply on a fresh /tmp copy reproduced that
  copy byte-identically (`cmp` clean). Real .py untouched,
  sha256 above re-checked after.
- Patched copy parses (`ast.parse` OK — syntax only, script
  not executed). 22 factual lines, max length 61.
- No `FORBIDDEN` substring (generator's own list: native_decide,
  sorry, admit, axiom, macro, syntax, elab, attribute, #-commands,
  wholesale Mathlib, ColemanLogCertA3, genCount, weighted
  shadows) occurs in any emitted factual line, so
  `emit_finite()`'s forbidden-shape gate is not tripped by
  construction. (Still main's `--check`/Check A to confirm.)
- `None` count 11 before and after: no main pick filled,
  refusal path intact, no promotion/true-Ann/curve-closed
  wording added — added text says the opposite three times.

## Friction footer

- Trouble: "fill the label fields" invites filling
  MAIN_LABELS, which labels_fill §2 reserves to main — a
  swarm-filled L1/S1c would look staffed and open the slot
  on paraphrase. Rule applied: patch adds a separate
  FACTUAL_LABEL_LINES tuple, leaves every main pick `None`,
  and states the refusal still fires; measure = `None`
  count unchanged (11) in verification. Expected effect:
  header acceptance (§3) becomes satisfiable without
  touching theory-label ownership.
- Trouble: the factual finite-layer sha cannot be emitted
  by the very patch that changes the emission — copying
  §1 wholesale into the header would ship a stale sha in
  the new bytes. Rule applied: self-referential factual
  fields go in generator comments with a re-check caveat,
  never in emitted lines. Expected effect: no header ever
  quotes its own predecessor as current.
- Guessed: placement (after shadow paragraph, before input
  pins) and line wrapping only. Measured: target sha/line
  count, patch apply-on-copy, AST parse, forbidden scan.
