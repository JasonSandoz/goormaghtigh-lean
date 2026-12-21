# Coleman t8 labels — fill sheet

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS/commit
run by author; `gen_t8_promotion.py` NOT run. This sheet authorises
no run and fills no theory label as fact: per
`drafts/coleman_promotion_template.md` part (iv), L1/L2/L3,
S1a/S1b/S1c and B1/B2/C1/C2 disposition are main-supplied text,
never swarm-filled. Factual fields below are copied from landed
logs/sheets; every main pick is left blank for main to complete
before any generator run or Lean statement uses it.

Protocol of record: `drafts/t8_promotion_exec.md` steps 3–5, as
re-pinned by `drafts/t8_promotion_next_exec.md` and audited in
`drafts/t8_promotion_audit_prep.md`. Companion candidate sheet:
`drafts/t8_promotion_label_options.md` (skeleton at writing).

**Counts: Coleman Stage-1 exports = 4 (C7, C13, C19, t8);
promotions / true-Ann assemblies = 0; curves closed by Coleman
= 0; H2 open.** Ceiling for t8 today: "both halves landed,
promotion owed" — Stage-1 row + cond2 on disk, exact lift
designed not discharged, fused field not generated/checked.

## 1. Factual fields (filled from landed artefacts)

- curve=t8, branch=A (y≡0 mod 12), prime p=3
- gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
  (exec §1; α₀-unit gate on the named row — never j0, never
  dimension counting)
- exact lift: c := −L₀/L₁₃ (unit pivot), shadow c ≡ 19980 mod 3¹⁰;
  designed, discharged only when step 4's fused field carries it;
  never quote the shadow as the exact coefficient without
  "mod 3¹⁰ shadow" attached
- cond2: RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4
  |Y|=4 N=1280/1290 stable=1 constancy=mod4 calib=1 isoUsed=0
  (`drafts/halving_t8_prod_v6_n1280_20261220.log`); verifier
  ok=1, s=3 rankSigma=3 kerSigmaDim=0 sigmaD0_nonzero=1
  (`drafts/stoll_q_t8_verify.log`)
- provenance: t8 bnfcertify=1, unconditional
  (`drafts/pari_20261219_t8_certify.log`); cond2 driver line
  GRH=unknown is driver provenance only — do not upgrade or
  downgrade either label from the other; labels travel whole
- finite layer: `drafts/h2_coleman_t8_finite.lean` sha256
  ba005bcd598581aa12cfbada8dbb5d255eb80e398e8753b0d4661e574ce23a78,
  Lean EXIT:0 (`drafts/check_20261220_t8_finite.log`) — finite
  layer only, not promotion, closes no curve
- pins: re-verify by hash at consumption against
  `t8_promotion_audit_prep.md` §1; drift = STOP, never edit a
  pin to fit; superseded bridge shas dd0514a3…/f2709ae3… must
  not be quoted (bridge since 69 thm, 0bc6d5d3…)

## 2. Main picks (blank — main fills, swarm does not)

- [ ] L1 (row = log D0): exact text ___ (exec §2, line ~151)
- [ ] L2 (basis convention): audited/cited, raw dot; pointers
  `coleman_t8_export_fix.py` L311–313 / L322–328 / L207–210;
  main confirms citation text ___
- [ ] L3 (pairing form = plain dot): exact text ___ (exec §2)
- [ ] S1a (σ identification, δ₂/B2a coordinates, ambient
  exhaustive): exact text ___; no GRH/depUsed label imported
  from t6/C13
- [ ] S1b (halving completeness, qSet ⊇ q(i(X)+Γ)): exact
  text ___
- [ ] S1c (Stoll Thm 2.1 + saturation ⇒ vanishing, Γ=⟨D0⟩):
  exact text ___
- [ ] Shape pins: Stoll disk X y≡0 mod 4; c₀=0 exactly at both
  centres; C2 tail=(y·3)·K form — main confirms ___
- [ ] B1 disposition: named field ___ or not-applicable with
  reason ___
- [ ] B2 disposition: named field ___ or not-applicable with
  reason ___
- [ ] C1: realised as fused field (exec §3.3); fused-field
  name ___ statement ___
- [ ] C2: `series_tail_bounds` shape; main confirms ___
- [ ] OBLIGATIONS row per label/field at structure creation:
  rows ___

## 3. Acceptance for the filled sheet

Promotion slot opens only when: every §2 pick is filled by main
in exact text; pins re-verified same slot; generator header
carries gate=, cond2 tag q_computed (prod N=1280/1290, verifier
ok=1), provenance whole; step-5 checks serialized main-only
EXIT:0 with axiom gate and pre-registered binding mutations.
Any label that cannot be stated exactly = STOP and defect-log,
not paraphrase-and-proceed (exec §5). "True-Ann-on-the-slice"
requires parts (i)–(v) with labels in the same sentence;
"curve closed" additionally needs bridge/LTS wiring.

## Friction footer

- Trouble: label material split across exec/template/audit-prep/
  options sheets, with the options sheet still skeleton — a
  fill sheet written from memory would invent main-owned text.
  Rule: fill sheets separate factual fields (copied from landed
  logs, cited) from main picks (blank checkboxes with source
  pointers); a swarm sheet that fills a theory label as fact
  is returned unstaffed. Expected effect: promotion slot cannot
  open on paraphrased labels; main's picks are one pass.
- Trouble: stale bridge pins (68-thm f9bfe6b5…, dd0514a3…,
  f2709ae3…) still quoted in t8 sheets after the 69-thm fold.
  Rule: every t8 sheet states current bridge sha + superseded
  shas-not-to-quote in its factual block, re-verified at
  consumption. Expected effect: no transcription against a
  stale bridge.
