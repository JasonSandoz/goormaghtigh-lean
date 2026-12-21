# swarm78 8/10 — Coleman t8 promotion next steps

Scope ONLY this file. NO Lean/git/heavy CAS/dispatch, generator not run,
patch not applied. Sources: `drafts/coleman_t8_gen_labels_patch.md`
(swarm76 6/10, exact diff not applied), `drafts/swarm77_coleman_labels_audit.md`
(PASS with two textual fixes), cross-read `coleman_t8_labels_fill.md`
§1–§3 / `coleman_t8_promotion_exact.md` / `gen_t8_promotion.py`
MAIN_LABELS+MAIN_DECISIONS (read-only).

Ceiling unchanged: "both halves landed, promotion owed"; Stage-1
exports=4 (C7,C13,C19,t8), promotions/true-Ann=0, Coleman-closed=0,
H2 open. Gate=alpha0-unit/c_e discharged on alpha0-unit disjunct only
(alpha0_hol_mod3=1, alpha0_pass_rows=1; c_e not computed/not needed;
j0 unused/insufficient; P0 necessary-not-sufficient). Exact lift
c:=-L0/L13 asserted by fused field, not constructed; shadow 19980
mod 3^10 designed, not discharged. Finite layer
ba005bcd…23a78 EXIT:0 is finite-only, not promotion.

## 1. Ordered next steps (all main-owned; do not parallelise past gates)

1. **Fix patch sheet text first (before any apply).** In
   `coleman_t8_gen_labels_patch.md` diff + `coleman_t8_labels_fill.md`
   §1 (same defect, stop propagation):
   a. Verifier clause: drop `kerSigmaDim=0 sigmaD0_nonzero=1` from
      the `stoll_q_t8_verify.log` citation (log has only q-export sha,
      `RESULT stoll_q_verifier t=8 s=3 rankSigma=3 cond2=1 claimed=1
      excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0), or split:
      `kerSigmaDim=0`→`pari_20261219_t8_selmer_fast1.log`;
      `sigmaD0_nonzero=1` only with a named source (none found in audit).
   b. Dimension qualifiers: line 3 `kernel_dim=13` →
      `stage1_kernel_dim=13 (!= Selmer kerDim=3)`; cond2 line 8
      `s=3` → `s=3=kerDim`. Keep gate parenthetical adjacent to
      `gate=alpha0-unit/c_e` if rewrapping.
   c. Optional: append "asserted by fused field" to shadow line 7
      for standalone quotability.
2. **Re-verify target, then apply (main slot).** `gen_t8_promotion.py`
   must still be 668 lines, sha256
   `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`;
   drift=STOP, re-issue hunks, never force. Apply corrected diff
   (`FACTUAL_LABEL_LINES` 22 lines after MAIN_DECISIONS + unpack in
   `emit_header()` before Input pins). Confirm 11 `None` unchanged,
   `emit_fused()` refusal intact — slot does NOT open on this patch.
3. **Regenerate + re-check finite layer.** `--check` byte-identical;
   Check A re-owed serialized main-only at NEW sha (header bytes
   changed; ba005bcd…23a78 quoted only as prior, never emitted —
   self-staling). No % bump. Header acceptance then satisfied:
   literal `gate=`, cond2 `tag=q_computed` N=1280/1290 verifier ok=1,
   provenance whole (bnfcertify=1 unconditional vs cond2-driver
   GRH=unknown, neither moves the other). Do not quote factual block
   alone as whole label set (gate disks/lead signs/residual Sage-basis
   pin live in pre-existing header L425–447).
4. **Staff §2 main picks in exact text** (§2 below) + OBLIGATIONS row
   per label/field at structure creation. Any label unstatable
   exactly = STOP + defect-log, not paraphrase (labels_fill §3).
5. **Step 4 fused emission** only after 4: implement `emit_fused()`
   (exec 3.3 field + assembly corollary), drop `--finite-only`
   refusal; pins re-verified by hash same slot (18 pins incl. cond2
   bridge 0bc6d5d3… 69-thm; superseded dd0514a3/f2709ae3/f9bfe6b5
   never quoted).
6. **Step 5 checks** serialized main-only: EXIT:0 + axiom gate +
   pre-registered binding mutations (promotion_exact). Only then
   "true-Ann-on-the-slice" quotable with labels in same sentence
   (parts i–v); "curve closed" additionally needs bridge/LTS wiring.

## 2. Exact label fills owed

Factual (patch, after §1.1 fixes): curve=t8 branch=A (y=0 mod 12)
p=3 prec10/guard15; gate line above; exact-lift/shadow lines;
cond2 `RESULT stoll_q t=8 s=3=kerDim cond2=1 tag=q_computed depth=4
|Y|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0`
(halving_t8_prod_v6 log) + corrected verifier clause; provenance
lines; counts 4/0/0 + Stage-1/fused-hypothesis lines. Finite sha
comment-only. No FORBIDDEN substring in emitted lines (audit re-scan
passed literal generator list).

Main picks — all 11 still `None`, exact text owed by main, swarm
must not fill (labels_fill §2; gen L150–163):
- MAIN_LABELS: `L1` row=log D0 sign/basepoint Γ=⟨D0⟩ (Coleman D0 =
  Stoll Γ generator); `L3` pairing=plain dot in ω-coordinates;
  `S1a` σ identification δ₂/B2a coords, ambient exhaustive,
  unconditional isoUsed=0, no GRH/depUsed imported from t6/C13;
  `S1b` halving completeness qSet⊇q(i(X)+Γ), depth 4<40 N=1280/1290
  (Q-verifier does not prove it); `S1c` Stoll Thm 2.1 exact form +
  saturation ⇒ F_α(P)=0, Γ=⟨D0⟩; `shape` Stoll disk y≡0 mod 4,
  c₀=0 exactly both centres, C2 tail=(y·3)·K, C2/C3 disk/sign/c0 pins.
- MAIN_DECISIONS: `b1_b2_disposition` named field+OBLIGATIONS or
  n/a+reason (each of B1,B2); `fused_field_name_statement` exec 3.3
  (C1 realised as fused field; suggested annihilator_vanishes_of_stoll_t8);
  `p0_gate_field_name` (suggested p0_gate_t8); `build_mechanism`
  importable module vs standalone copy; `lead_spec_source` where
  lead_spec lives if consumed.
- Also confirm: L2 citation text (audited/cited raw dot;
  coleman_t8_export_fix.py L311–313/L322–328/L207–210, not re-derived);
  C2 `series_tail_bounds` shape; OBLIGATIONS rows.

## 3. Acceptance / stop conditions

Slot opens iff: §1.1 fixes in, target sha verified, patch applied +
regenerated + `--check` + Check A at new sha, every §2 pick exact,
pins re-verified same slot, step-5 EXIT:0/axiom/mutations pass.
Stop on: target/pin drift, unstatable label, mutation non-binding,
axiom red flag (incl. fused field in axiom list = wrong shape),
build-mechanism block. Until then counts stay 4/0/0, H2 open.

## Friction footer

- Trouble: next-steps sheet could read as authorising apply/run or
  filling main picks by listing them with glosses. Rule applied:
  every step labelled main-owned with gate order, §2 glosses are
  pointers to owed exact text (checkboxes stay blank), ceiling
  restated top and bottom. Measure: 11/11 picks listed as owed,
  0 filled. Expected: main can execute §1 in one pass, swarm
  cannot open slot on paraphrase.
- Trouble: audit's two fixes are in patch sheet + labels_fill §1;
  fixing only the diff leaves source defect to re-propagate next
  copy. Rule: fix-at-source listed as step 1a covering both files.
  Expected: verifier mis-citation dies once.
- Guessed: nothing substantive; ordering is patch→audit gaps→
  labels_fill §3 acceptance. Measured: read both source sheets +
  labels_fill/promotion_exact/gen None entries this slot.
