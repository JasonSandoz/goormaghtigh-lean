# swarm117 lane31 — audit: Poitou P1–P6 ratify draft vs fetch list + lemma sheet

Date: 2026-12-21. Inputs only:
`drafts/swarm117_poitou_ratify_draft.md`,
`drafts/swarm117_poitou_fetch_list.md`,
`drafts/swarm117_poitou_lemma.md`. No web/Lean/GHA/git/CAS.
Pays nothing: `delta_paid=0 poitou_owed=1 grh=1`; paid STRONG
t9 only (1/11); M1 + linkage pays at most WEAK
`deltaClass ≤ B` at t10/t11/t12/C13, never `=0`, never GRH
removal. Jason owes nothing on P1–P6/journal/shape.

## Verdict: NOT ratify-ready verbatim — recommendations right, paste line needs exact fixes

The draft's *choices* faithfully match the fetch list's
recommended defaults and the lemma sheet's M1 framing (P1
separate structure, P2 `cert.B=B` with B t10=5/t11=4/t12=2/
C13=8, P3 exact `d` 64/32/8/512, P4 rational `S_fin` ∋2,3,
t12 ∋1677323 once, shard set ≠ `S_fin`, ordinary `ClS`,
`cComp=0`, P5 absNorm/ideal identities, 148,992 t12 records,
P6 route (b) plateau + `fStepRat` lower-only, t12 margin
+2.183851, journal A items 1–4 incl. eq.(21) visual-mandatory
and eq.(18)-not-(19), Miller/Hughes closed not re-fetched,
B-waiver owned by main not Jason, Prop shape, downstream
Tier-1-LTS/10i-vs-10ii/caps/R3 not smuggled in). No choice
needs reversing. But the line is meant to be pasted alone
into STATUS + lane-2 header and grep-read later; as written
it drops or garbles four load-bearing items, so pasting it
verbatim would ratify ambiguities lane 2 then has to guess.
Fixes F1–F7 below are token-level; after them, ratify-ready.

## Exact fixes required

- **F1 (P1 field inventory incomplete vs lemma sheet).**
  Draft P1 lists LNK-K1..K3, D1..D5, R1..R2, W1..W6, F1..F4
  (= fetch list P1), but lemma sheet counts **26** bridge
  obligations: those plus **F-dom, F-pole, M1/M2, L5, R4**,
  and stresses M1 (`P ≤ A`) ≠ bridge. The ratify line/prose
  never says where M1/M2/F-dom/F-pole/L5/R4 live. Fix: P1
  token/prose must state they are fields of (or named
  companions to) `PoitouLinkage`, M1 pinned `P ≤ A`
  (`c0=r1`, pole `4∫f/d`, `H=n/sinh x + r1/(1+cosh x)`),
  not free/unfolding to `deltaClass ≤ B`. Without this,
  lane 2 can build the 20-field structure and silently omit
  the analytic debt.
- **F2 (P3 drops `cert.d` tie and unramified).** Fetch P3 is
  `cert.d = 2^(B+1)`; lemma M1 requires `L/K` **unramified
  at all finite and infinite places**, splitting `Sfin`,
  real place, witness primes. Draft token
  `d=2^(B+1)_chosen_subextension` and its prose omit both
  the `cert.d` tie and unramified. Fix token to
  `P3=cert.d_eq_2pow(B+1)_chosen_unramified_subextension`
  and add unramified to prose. (Same `=`-inside-token issue
  in P2/P3/P5 breaks naive `key=value` grep; use `_eq_`.)
- **F3 (P5 token conflates 𝔭 with p; missing W-conditions).**
  `w.p=absNorm_(alpha)=p_(beta)q=p` reads `(α)=p`, but the
  identity is `(α)=𝔭` (ideal) with `w.p=absNorm 𝔭` — the
  exact conflation P5 exists to prevent (`alphaNorm=p` alone
  never certifies). Token also omits `mult` distinct/disjoint,
  `w.m` shape, and splitting-in-`L` = LNK-W2 owed. Fix token
  e.g. `P5=w.p_eq_absNorm_pideal_alphaIdeal_eq_pideal_beta_q_eq_pideal_q_in_Hknown_mult_disjoint_W2_owed_Tier2Witness_statement_only`.
  Also disambiguate **Tier-2-witness** (P5 statement shape)
  from downstream **Tier-1-theory-as-LTS-basis** — same
  "Tier" word, different axes; draft header invites mixing.
  And the Tier-1 alt token is given as `P5=..._Tier1_...`
  with literal ellipsis — not paste-ready; spell it out.
- **F4 (P4 definition vs bound; `H_known` missing in token).**
  Lemma sheet: `deltaClass = finrank (ZMod 2) (twoTorsion
  ClS)` (equality, definition); `≤ cComp + B` is the target
  bound. Draft prose writes the Nat form as the inequality,
  and token omits `H_known` = S-prime classes only (fetch P4)
  and quotient-map-as-data. Fix prose to definition-equality
  + bound separately; token add
  `Hknown_Sprime_only_deltaClass_eq_finrank`.
- **F5 (shape: single bundled existential unspecified).**
  `Prop_witnessData_existential` does not say whether
  witnesses are **one** bundled existential (same α/β/q/mult
  across W1..W6) or per-field existentials (different
  witnesses per field — unsound for linkage). Fix token to
  `shape: Prop_single_bundled_witness_existential` and state
  same-witnesses-across-W-fields in prose. Prop-elimination
  into `deltaClass ≤ B` argument is otherwise correct.
- **F6 (P6 conditional needs its trigger in the line).**
  `_conditional_eq3_regularity` + journal A pending means P6
  is ratified-but-reopenable; line must say what reopens it:
  journal eq.(3) demanding C² ⇒ mollification + re-score,
  lane-2 F-fields restated. Fix token suffix
  `_reopen_if_journal_eq3_C2`. Draft prose says this; the
  pasted line alone does not. Likewise state journal A gates
  final P6 confirmation (draft effect paragraph does; keep).
- **F7 (overrides scope contradiction).** Draft rule:
  override = replace token AND list under `overrides:`.
  But waiver and data variants change journal/shape while
  keeping `overrides: none`. Fix: declare `overrides:` is
  P1–P6-only, journal/shape are separate axes — one sentence.
  Minor, same class: RESULT line abbreviates P3/P4 tokens
  differently from the ratify line (`P3=d=2^(B+1)_chosen`,
  `P4=S_fin_rational_ClS_cComp0_ordinary_Nat`); label RESULT
  tokens as summary-only so grep never picks them up as the
  ratification. Journal item 3 also drops fetch's eq.(17)
  context line (minor; add "eq.(17) context if needed").

## Corrected recommended line (after F1–F7)

```text
P1-P6 ratified 2026-12-21 per swarm110_poitou_tier0: P1=separate_PoitouLinkage_plus_M1M2_Fdom_Fpole_L5_R4_frozen_cert_untouched P2=cert.B_eq_B P3=cert.d_eq_2pow(B+1)_chosen_unramified_subextension P4=S_fin_rational_ClS_quotient_Hknown_Sprime_only_cComp0_ordinary_deltaClass_eq_finrank_Nat P5=w.p_eq_absNorm_pideal_alphaIdeal_eq_pideal_beta_q_eq_pideal_q_in_Hknown_mult_disjoint_W2_owed_Tier2Witness_statement_only P6=route_b_plateau_fStep_lower_only_reopen_if_journal_eq3_C2; overrides: none; journal: A_visual_read_pp1188-1197_pending; shape: Prop_single_bundled_witness_existential
```

With F1–F7 applied (line + the prose sentences named), main
can paste once, lane 2 unblocks statement-only, journal A
runs parallel gating citation + final P6, B-waiver/data
variants remain as drafted (with F5/F7 wording). No other
discrepancy found: numbers, B/d tables, margins, record
count, fetch items, ruled-out sources, and pay-nothing
labelling all check against both inputs.

RESULT swarm117_poitou_ratify_review verdict=NOT_ratify_ready_verbatim_choices_correct fixes=F1_P1_missing_M1M2_Fdom_Fpole_L5_R4,F2_P3_cert.d_tie_plus_unramified,F3_P5_pideal_vs_p_plus_W2_mult_Tier_disambiguation,F4_P4_definition_eq_vs_bound_Hknown,F5_single_bundled_existential,F6_P6_reopen_trigger_in_line,F7_overrides_P_only_scope corrected_line=given delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: ratify draft inherited fetch-template tokens
  (`(alpha)=p`, `d=2^(B+1)`) whose shorthand is fine in a
  prep sheet but garbles the math when pasted as the
  standalone ratification. Rule: paste-verbatim lines get
  audited as standalone artefacts — every token must survive
  grep + cold reading without its parent sheet.
- Trouble: fetch list P1 (20 fields) and lemma sheet (26
  obligations) disagree in inventory, and the draft copied
  the smaller one without noticing. Rule: when two input
  sheets count the same structure differently, the ratify
  sheet must reconcile the count explicitly, not pick one.
- Measure: corrected line pasted once into STATUS + lane-2
  header, lane 2 + journal A staffed; 0 further Poitou
  ratify/audit sheets before that paste.
