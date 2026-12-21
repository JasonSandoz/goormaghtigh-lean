# swarm80 6/10 — Coleman t8 Gate 1 exact source-text fixes (not applied)

Scope ONLY this file. NO Lean/git/heavy CAS/dispatch; generator not
run, patch not applied, neither source file edited. This sheet gives
main the exact old→new text for Gate 1 of
`drafts/swarm79_coleman_t8_ready.md` (fixes per
`drafts/swarm78_coleman_t8_next.md` §1.1a–c), re-verified read-only
2026-12-21 against both source files and the cited logs.

Ceiling unchanged: "both halves landed, promotion owed"; Stage-1
exports=4 (C7,C13,C19,t8), promotions/true-Ann=0, Coleman-closed=0,
H2 open. Gate=alpha0-unit/c_e discharged on alpha0-unit disjunct
only (c_e not computed/not needed; j0 unused/insufficient; P0
necessary-not-sufficient). No % bump for Gate 1.

## State re-verified (read-only)

- `drafts/gen_t8_promotion.py`: 668 lines, sha256
  `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`
  (matches swarm78/79 pin); `FACTUAL_LABEL_LINES` absent (patch not
  applied); all 11 main picks still `None` (L151–156, L159–163).
- Defect present in both sources: `kerSigmaDim=0 sigmaD0_nonzero=1`
  attributed to `stoll_q_t8_verify.log` at
  `coleman_t8_gen_labels_patch.md:39` (and diff L98–99) and
  `coleman_t8_labels_fill.md:36`.
- `drafts/stoll_q_t8_verify.log` contains ONLY: q-export sha line,
  `RESULT stoll_q_verifier t=8 s=3 rankSigma=3 cond2=1 claimed=1
  excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0`. No `kerSigmaDim`,
  no `sigmaD0_nonzero`.
- **Correction to swarm77/78 "no named source":** a named source for
  BOTH fields exists and is already cited for cond2:
  `drafts/halving_t8_prod_v6_n1280_20261220.log:6` (repeated L84)
  `stoll_q preflight t=8 s=3 kerDim=3 kerSigmaDim=0 rankSigma=3
  sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=1280 …`.
  (`kerSigmaDim=0` also in `pari_20261219_t8_selmer_fast1.log:121`,
  with `kerDim=3` at L116/L122.) Fix below therefore SPLITS the
  citation instead of dropping the fields: verifier fields →
  verify log; preflight fields → prod log. Nothing is emitted
  citing a log for fields it does not contain.

## Fix A — `drafts/coleman_t8_labels_fill.md` §1 (fix at source)

### A1. Gate bullet (L26–28): dimension qualifier + gate parenthetical

Replace exactly:

```text
- gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
  (exec §1; α₀-unit gate on the named row — never j0, never
  dimension counting)
```

with:

```text
- gate=alpha0-unit/c_e alpha0_hol_mod3=1 alpha0_pass_rows=1
  stage1_kernel_dim=13 (!= Selmer kerDim=3)
  (exec §1; alpha0-unit disjunct only; c_e not computed/not
  needed; j0 not used, insufficient alone; never dimension
  counting)
```

### A2. Exact-lift bullet (L29–30): swarm78 §1.1c, standalone quotability

Replace exactly:

```text
- exact lift: c := −L₀/L₁₃ (unit pivot), shadow c ≡ 19980 mod 3¹⁰;
  designed, discharged only when step 4's fused field carries it;
```

with:

```text
- exact lift: c := −L₀/L₁₃ (unit pivot, asserted by fused field),
  shadow c ≡ 19980 mod 3¹⁰; designed, discharged only when step
  4's fused field carries it;
```

(L31–32 "never quote the shadow…" unchanged.)

### A3. Cond2 bullet (L33–37): `s=3=kerDim` + split verifier citation

Replace exactly:

```text
- cond2: RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4
  |Y|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0
  (`drafts/halving_t8_prod_v6_n1280_20261220.log`); verifier
  ok=1, s=3 rankSigma=3 kerSigmaDim=0 sigmaD0_nonzero=1
  (`drafts/stoll_q_t8_verify.log`)
```

with:

```text
- cond2: RESULT stoll_q t=8 s=3=kerDim cond2=1 tag=q_computed
  depth=4 |Y|=4 N=1280/1290 stable=1 constancy=mod4 calib=1
  isoUsed=0 (`drafts/halving_t8_prod_v6_n1280_20261220.log`);
  verifier ok=1 s=3 rankSigma=3 cond2=1 claimed=1 excluded=0
  consistent=1 (`drafts/stoll_q_t8_verify.log`, VERIFY_EXIT:0);
  preflight kerSigmaDim=0 sigmaD0_nonzero=1 (prod log above, L6)
```

## Fix B — `drafts/coleman_t8_gen_labels_patch.md` (table + diff)

### B1. Summary table rows L37–39

Replace exactly:

```text
| gate=alpha0-unit/c_e, alpha0_hol_mod3=1, kernel_dim=13, alpha0_pass_rows=1; c_e not computed/not needed; j0 unused/insufficient | emitted lines 3–5 |
| exact lift c := -L0/L13 (unit pivot); shadow 19980 mod 3^10 only, designed not discharged | emitted lines 6–7 |
| cond2 RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4 \|Y\|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0 + prod log; verifier ok=1 s=3 rankSigma=3 kerSigmaDim=0 sigmaD0_nonzero=1 + verify log | emitted lines 8–13 |
```

with:

```text
| gate=alpha0-unit/c_e, alpha0_hol_mod3=1, alpha0_pass_rows=1, stage1_kernel_dim=13 (!= Selmer kerDim=3); alpha0-unit disjunct, c_e not computed/not needed; j0 unused/insufficient | emitted lines 3–6 |
| exact lift c := -L0/L13 (unit pivot, asserted by fused field); shadow 19980 mod 3^10 only, designed not discharged | emitted lines 7–8 |
| cond2 RESULT stoll_q t=8 s=3=kerDim cond2=1 tag=q_computed depth=4 \|Y\|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0 + prod log; verifier ok=1 s=3 rankSigma=3 + verify log; preflight kerSigmaDim=0 sigmaD0_nonzero=1 + prod log | emitted lines 9–14 |
```

Consequential line-number updates in the same table (emitted block
grows 22→23 lines, see B3): L40 `emitted lines 14–17` →
`emitted lines 15–18`; L41 `emitted lines 18–22` →
`emitted lines 19–23`. No other table text changes.

### B2. Diff hunk headers (consequence of +1 emitted line)

- L70: `@@ -163,6 +163,43 @@` → `@@ -163,6 +163,44 @@`
- L114: `@@ -446,6 +483,8 @@` → `@@ -446,6 +484,8 @@`

### B3. Diff emitted lines L89–99 (the substantive fix)

Replace exactly these 11 diff lines:

```diff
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
```

with these 12 diff lines (gate parenthetical stays adjacent to
`gate=alpha0-unit/c_e`, lines 3–6 of the emitted block):

```diff
+    "  gate=alpha0-unit/c_e alpha0_hol_mod3=1 alpha0_pass_rows=1",
+    "    stage1_kernel_dim=13 (!= Selmer kerDim=3)",
+    "    (alpha0-unit disjunct; c_e not computed/not needed;",
+    "    j0 not used, insufficient alone)",
+    "  exact lift c := -L0/L13 (unit pivot, asserted by fused field);",
+    "    shadow c=19980 mod 3^10 only, designed, not discharged here",
+    "  cond2: RESULT stoll_q t=8 s=3=kerDim cond2=1 tag=q_computed",
+    "    depth=4 |Y|=4 N=1280/1290 stable=1 constancy=mod4",
+    "    calib=1 isoUsed=0",
+    "    (drafts/halving_t8_prod_v6_n1280_20261220.log);",
+    "    verifier ok=1 s=3 rankSigma=3 (drafts/stoll_q_t8_verify.log);",
+    "    preflight kerSigmaDim=0 sigmaD0_nonzero=1 (prod log above)",
```

Resulting emitted block: 23 factual lines (was 22), max emitted
line length 65 (was 61; longest = verifier line). All other
emitted lines (title, curve, provenance, counts, Stage-1) byte-
unchanged. No `FORBIDDEN` substring introduced (checked textually
against the swarm77 literal list: no native_decide/sorry/admit/
axiom/macro/syntax/elab/attribute/#-command/import Mathlib/
ColemanLogCertA3/genCount/49707/11880 in any new line; `!=` and
`asserted by fused field` are inert).

### B4. Verification section consequential updates (L132–133)

Replace exactly:

```text
- Patched copy parses (`ast.parse` OK — syntax only, script
  not executed). 22 factual lines, max length 61.
```

with (main re-runs the /tmp-copy check when applying Gate 1; this
sheet did not):

```text
- Patched copy parses (`ast.parse` OK — syntax only, script
  not executed). 23 factual lines, max length 65 (Gate 1 text
  fixes, swarm80; re-verified on /tmp copy at apply time).
```

## Gate 1 exit checklist for main (swarm79 wording, made checkable)

- [ ] A1–A3 applied to `coleman_t8_labels_fill.md`; B1–B4 applied
      to `coleman_t8_gen_labels_patch.md`; no other source text
      touched; generator still unedited, sha pin above intact.
- [ ] `grep -rn "kerSigmaDim=0 sigmaD0_nonzero=1" drafts/coleman_t8_*.md`
      returns nothing (split form only); every emitted field's
      cited log actually contains it (verify log: ok/s/rankSigma;
      prod log L6: kerSigmaDim/sigmaD0_nonzero/kerDim).
- [ ] Emitted block carries `stage1_kernel_dim=13 (!= Selmer
      kerDim=3)`, `s=3=kerDim`, gate parenthetical adjacent to
      `gate=alpha0-unit/c_e`; 23 lines, max 65.
- [ ] Then Gate 2 (swarm79) with its exit text updated 22→23
      factual lines; sha re-verified same slot, drift=STOP.
      Gates 3–7 unchanged; slot does NOT open on Gate 1/2.

Stop conditions unchanged (swarm79): target/pin drift, unstatable
label, mutation non-binding, axiom red flag, build-mechanism
block. Counts stay 4/0/0, H2 open, until Gate 7.

## Friction footer

- Trouble: swarm77/78 recorded `sigmaD0_nonzero=1` as having no
  named t8 source, which would have forced dropping a true,
  vacuity-screen-relevant field at Gate 1. Rule applied: before
  issuing a drop, grep the already-cited prod log for the exact
  field — it was in its preflight line (L6) all along. Measure:
  1 field saved with correct citation, 0 fields dropped, audit
  correction stated explicitly so it does not re-propagate.
  Expected: Gate 1 splits citations instead of losing data.
- Trouble: exact-text fixes that change emitted line count
  silently invalidate hunk headers, table line ranges, the
  verification line, and swarm79 Gate 2's "22 lines" exit text.
  Rule: every count/length consequence is listed as its own
  numbered replacement (B1 ranges, B2 hunks, B4, checklist), not
  left for main to rediscover at apply time. Measure: 22→23 and
  61→65 propagated to 5 places. Expected: `patch --dry-run`
  succeeds first try in Gate 2; no stale count quoted later.
- Guessed: line wrapping only (gate block 3→4 lines to keep the
  parenthetical adjacent and lengths ≤65; "prod log above"
  instead of repeating the 51-char path). Measured: source/log
  contents, sha/line counts, 11/11 `None`, emitted lengths.
  Nothing applied, no main pick filled.
