# swarm117 lane22 — Poitou P1–P6 ratification line: exact options for main

Date: 2026-12-21. Source: `drafts/swarm117_poitou_fetch_list.md`
only. No web/Lean/GHA/git/CAS. This file only; main pastes ONE
chosen line verbatim (STATUS + lane-2 brief header) — a draft
here ratifies nothing. Pays nothing: `delta_paid=0
poitou_owed=1 grh=1`; paid STRONG t9 only (1/11); M1 + linkage
pays at most WEAK `deltaClass ≤ B` at t10/t11/t12/C13, never
`=0`, never GRH removal. Jason owes nothing on P1–P6/journal/
shape; Tier-1-as-LTS-basis, step 10i-vs-10ii, cap raises, R3
stay downstream and must not be smuggled into the line.

## Recommended line (copy verbatim)

```text
P1-P6 ratified 2026-12-21 per swarm110_poitou_tier0: P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown_Tier2_kernel_alpha_identities_statement P6=route_b_plateau_fStep_lower_only_conditional_eq3_regularity; overrides: none; journal: A_visual_read_pp1188-1197_pending; shape: Prop_witnessData_existential
```

Effect of pasting it: lane 2 (`PoitouLinkage.lean`,
statement-only) unblocks immediately; journal fetch A runs in
parallel and gates only journal-verified citation of
eq.(3)/(16)/(18)–(21) and final P6 confirmation — not lane-2
statement work. Until A lands, eq. numbers/forms are
preprint-provenance (author preprint 2005-12-05, journal
spot-checked pp.1185–1187 only) and must be worded so.

## Per-item recommendation, alternative token, consequence

Overrides are made by replacing the token in the line AND
listing it after `overrides:` (never list-only: grep must see
one value per P-item).

- **P1 target shape — RECOMMEND**
  `P1=separate_PoitouLinkage` (new structure, fields
  LNK-K1..K3, D1..D5, R1..R2, W1..W6, F1..F4, bridge lemma
  consuming it + `checkBDDFMargin cert = true`; frozen
  `PoitouBDDFHyp`/`PoitouBDDFCert.lean` untouched; no opaque
  Prop field unfolding to the conclusion).
  Alt: `P1=extend_PoitouBDDFHyp` or `P1=opaque_Prop_field`.
  Consequence: whole-shape redesign; touching the frozen cert
  re-opens its checked state, and an opaque conclusion-shaped
  field makes the bridge circular/vacuous for LTS purposes.
  No upside identified — override only with a named reason.
- **P2 cert bound tie — RECOMMEND** `P2=cert.B=B` (required
  field; B from table t10=5, t11=4, t12=2, C13=8, never kerDim
  slack; concrete certs must emit `cert.B`).
  Alt: `P2=cert.B_le_B` / `P2=no_cert_B_tie`.
  Consequence: bridge then owes a monotonicity step
  (margin at `cert.B` ⇒ margin at `B`) and every cert/scorer
  consumer must be re-audited for which B it used; no-tie
  risks proving WEAK at the wrong B silently. Equality costs
  one field per cert; take it.
- **P3 degree — RECOMMEND**
  `P3=d=2^(B+1)_chosen_subextension` (exactly: t12 d=8,
  t11 d=32, t10 d=64, C13 d=512; `L/K` a chosen elementary
  abelian 2-extension of degree exactly `d` from
  `B < deltaClass`, one `L` splitting S, the real place, and
  every witness prime).
  Alt: `P3=d_le_2^(B+1)` / `P3=maximal_subextension`.
  Consequence: reprices D3/D4, the pole `1/d`, and all
  margins (scored margins assume exact `d`); maximal `L`
  additionally changes which primes split. Decide now, never
  during lane 2 — an override after statements are written
  invalidates them.
- **P4 S / delta_class definitions — RECOMMEND**
  `P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat`
  (`S_fin` explicit `Finset Nat` rational bad primes per
  curve, always ∋ 2,3, t12 ∋ 1677323 counted once, shard
  exclusion {2,3,131,1093} is not `S_fin`;
  `ClS = ClK/<S-prime classes>`, quotient map as data;
  `H_known` S-prime classes only, `cComp=0` by definition;
  `delta_class` Nat form
  `finrank (ZMod 2) (twoTorsion ClS) ≤ cComp + B`; ordinary,
  not narrow, class group; real place is a splitting
  condition on `L` only).
  Alt: `P4=narrow_class_group` / `P4=cComp_nonzero` /
  `P4=S_fin_ideal_primes`.
  Consequence: each changes the quantity being bounded, so
  scorer outputs and the B table no longer refer to the
  stated `deltaClass` without a translation lemma; narrow
  also double-counts the real place already handled via `L`.
- **P5 witness semantics — RECOMMEND**
  `P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown_Tier2_kernel_alpha_identities_statement`
  (`w.p = Ideal.absNorm 𝔭`; principal = `α ∈ 𝒪_K`,
  `(α) = 𝔭` as ideal identity, `alphaNorm = p` alone never
  "certified split", splitting in `L` is LNK-W2 owed;
  sPaired `qN`: `β ∈ 𝒪_K`, integral `q`, `absNorm q = qN`,
  `(β)·q = 𝔭`, `[q] ∈ H_known` named field; `mult` =
  distinct prime ideals, disjoint, no double count; `w.m`
  matches `4·mult·log p/(p^m+1)`).
  Tier declaration (forced choice): Tier-2 as the *statement*
  shape — fields assert the α/β ideal identities as Props;
  supplying the per-record data (148,992 records at t12) is
  a later, separately priced step, not lane 2.
  Alt: `P5=..._Tier1_labelled_scorer_field` or
  `P5=alphaNorm_eq_p_only`.
  Consequence: Tier-1 makes step-11 linkage trust the scorer
  label — acceptable only as an explicitly interim placeholder
  that closes nothing unconditional; `alphaNorm=p` alone does
  not certify `(α)=𝔭`/splitting and would leave LNK-W2
  unstatable as scored. If main picks Tier-1, the line must
  say so; silence = ambiguity downstream.
- **P6 f-route — RECOMMEND**
  `P6=route_b_plateau_fStep_lower_only_conditional_eq3_regularity`
  (`f_analytic` = plateau autocorrelation from cert `(M,g,h)`:
  `f(0)=1`, `f≥0`, `f̂≥0`, C¹ piecewise-quadratic; `fStepRat`
  cert-side lower bound only, owing domination L4, pole
  identity R2, Hughes bound R3(ii)).
  Alt: `P6=route_a_fStep` / `P6=route_c_independent_f`.
  Consequence: (a) was rejected (step f does not meet the
  analytic hypotheses as-is); (c) reprices/re-scores every
  margin before writing. Even route (b) is conditional:
  journal eq.(3) demanding C² (fetch item 1) kills C¹ plateau
  f as-is → mollification + re-score, t12 margin +2.183851 at
  risk; BV/C¹ regularity → scored f passes. The
  `_conditional_eq3_regularity` suffix keeps that re-opening
  explicit so lane 2 is not built on a silent assumption.

## Journal closure: A vs B (same pass, main-held)

- **RECOMMEND A** — `journal: A_visual_read_pp1188-1197_pending`:
  visual read of BDF08 journal pp.1188–1197 from a legitimate
  copy, recording per item journal page + verbatim form or
  "differs: …" + checker + date, for: (1) eq.(3) +
  F-hypotheses (+ eq.(4) Φ if same spread) — regularity
  C¹/C²/BV is the highest-value item, it reprices P6;
  (2) §5 heading + Thm 5.1 + eq.(16) unconditional label and
  constants, no pole/`d` in print; (3) eqs.(18)–(21), eq.(21)
  visual mandatory (OCR alone does not close it), eq.(18) not
  (19) is the zero-discard licence; (4) Poitou bibliography
  entry as cited by BDF08, verbatim, not guessed.
  Ruled out, do not retry: AMS publisher PDF (403, not
  bypassed), document-host OCR (ceiling p.1187).
  Consequence: needs a legitimate-copy source (library/
  interlibrary/author copy) — staffing/source access is the
  only blocker; lane 2 proceeds meanwhile, citation stays
  preprint-worded until A lands. Miller (closed, swarm110,
  totally-real-only method precedent) and Hughes (closed,
  swarm109, residual PDF numbering cosmetic) are NOT re-fetched.
- **Alt B (waiver)** — exact token:
  `journal: B_waiver_by_main` (never `B_waiver_by_Jason`:
  Jason owes nothing here; if main waives, main owns the risk
  and the line must name main).
  Consequence: unblocks journal-style citation immediately at
  preprint provenance, but every quote of `c0`/pole/`H`/
  Thm 5.1 must carry "BDF08 author preprint 2005-12-05,
  journal version spot-checked pp.1185–1187 only", numbering
  identity 2005→2008 stays assumed-not-checked, and the
  C²-repricing risk to P6/t12 margin is accepted sight-unseen.
  B is a citation-risk decision, not a math shortcut: it pays
  nothing and does not discharge eq.(3) regularity.

## Structure shape: Prop vs data (pick one, do not mix)

- **RECOMMEND** `shape: Prop_witnessData_existential`:
  `PoitouLinkage ... : Prop`, witness records bundled as
  existential/Prop fields. Consequence: lane-2 statement-only
  work stays light, no 148,992-record data term is elaborated
  or kernel-checked now, and Prop-existentials eliminate fine
  into the bridge's Prop conclusion (`deltaClass ≤ B`).
  Cost accepted: witnesses cannot later be *computed with* or
  extracted for a checker without restating as data — if a
  future lane needs extraction, that is a new ratification,
  not a silent refactor.
- **Alt** `shape: data_witnessData_bundled`: data-carrying
  structure. Consequence: certs/witnesses are reusable and
  checkable as terms, but concrete instances risk elaboration/
  kernel blow-up at t12 record counts and invite mixing
  data fields with Prop fields (the exact ambiguity to avoid).
  Choose only if main already knows a consumer needs the data.

## Full alternative lines (only if main overrides)

Waiver variant (P1–P6 as recommended, journal B, Prop):

```text
P1-P6 ratified 2026-12-21 per swarm110_poitou_tier0: P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown_Tier2_kernel_alpha_identities_statement P6=route_b_plateau_fStep_lower_only_conditional_eq3_regularity; overrides: none; journal: B_waiver_by_main; shape: Prop_witnessData_existential
```

Data-shape variant (P1–P6 as recommended, journal A, data):

```text
P1-P6 ratified 2026-12-21 per swarm110_poitou_tier0: P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen_subextension P4=S_fin_rational_ClS_quotient_cComp0_ordinary_Nat P5=w.p=absNorm_(alpha)=p_(beta)q=p_q_in_Hknown_Tier2_kernel_alpha_identities_statement P6=route_b_plateau_fStep_lower_only_conditional_eq3_regularity; overrides: none; journal: A_visual_read_pp1188-1197_pending; shape: data_witnessData_bundled
```

Any other override: take the recommended line, replace the
single P-token with its alt token above, and replace
`overrides: none` with e.g. `overrides: P3=d_le_2^(B+1)`.
After pasting one line, next steps in order: (iii) staff
lane 2 + header-only fix to `bddf_poitou_lemma.lean`
(per-theorem GRH label, `c0=r1`, eq.(18)-not-(19)); staff
journal fetch A if chosen and a legitimate source exists.

RESULT swarm117_poitou_ratify_draft recommended_line=given_verbatim P1=separate_PoitouLinkage P2=cert.B=B P3=d=2^(B+1)_chosen P4=S_fin_rational_ClS_cComp0_ordinary_Nat P5=absNorm_ideal_identity_Tier2_statement P6=route_b_conditional_eq3 journal=A_visual_pp1188-1197_pending_recommended_B_waiver_by_main_alt shape=Prop_existential_recommended_data_alt overrides=token_replace_plus_list lane2_unblocks_on_paste delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: ratification has been "absent, main must decide"
  across swarm110/116/117 while prep sheets accumulated,
  because each sheet restated the decision instead of handing
  main a paste-ready line. Rule: any sheet ending in a
  main-held decision ships the exact copy-verbatim line(s)
  plus per-token override syntax, so ratifying is one paste.
- Trouble: template token `B_waiver_by_<main|Jason>` invited
  assigning waiver risk to Jason although the fetch list says
  Jason owes nothing here. Rule: decision templates pre-fill
  the owner from who actually holds the decision; placeholders
  only where ownership is genuinely open.
- Measure: one ratification line pasted into STATUS/lane-2
  brief, then lane 2 staffed and journal A staffed-or-waived;
  0 further Poitou ratify/prep sheets before that paste.
