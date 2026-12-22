# swarm117 lane38 — corrected Poitou ratify line: standalone check vs lemma sheet

Date: 2026-12-21. Inputs only:
`drafts/swarm117_poitou_ratify_review.md` (corrected line,
fixes F1–F7) and `drafts/swarm117_poitou_lemma.md`.
No web/Lean/GHA/git/CAS. Pays nothing: `delta_paid=0
poitou_owed=1 grh=1`; paid STRONG t9 only (1/11); M1 +
linkage pays at most WEAK `deltaClass ≤ B` at
t10/t11/t12/C13, never `=0`, never GRH removal.

Line under test (verbatim from the review):

```text
P1-P6 ratified 2026-12-21 per swarm110_poitou_tier0: P1=separate_PoitouLinkage_plus_M1M2_Fdom_Fpole_L5_R4_frozen_cert_untouched P2=cert.B_eq_B P3=cert.d_eq_2pow(B+1)_chosen_unramified_subextension P4=S_fin_rational_ClS_quotient_Hknown_Sprime_only_cComp0_ordinary_deltaClass_eq_finrank_Nat P5=w.p_eq_absNorm_pideal_alphaIdeal_eq_pideal_beta_q_eq_pideal_q_in_Hknown_mult_disjoint_W2_owed_Tier2Witness_statement_only P6=route_b_plateau_fStep_lower_only_reopen_if_journal_eq3_C2; overrides: none; journal: A_visual_read_pp1188-1197_pending; shape: Prop_single_bundled_witness_existential
```

## Verdict: paste-ready as a ratification line, NOT as a standalone spec — paste with the 3-sentence gloss below

Cold-read against the lemma sheet, the line contains no
contradiction and encodes F2–F6 fully and F7 structurally.
It does **not** by itself carry everything F1 demanded in
token-or-prose (M1 pinning), nor the same-witness clause
(F5 prose) nor the overrides-scope sentence (F7 prose) —
the review itself conditioned paste-readiness on "line +
the prose sentences named". So: paste the line **plus**
this gloss, once, into STATUS + lane-2 header; do not
paste the line alone and call F1/F5/F7 closed.

Gloss (paste immediately under the line):

```text
M1/M2, F-dom, F-pole, L5, R4 are fields of (or named companions to) PoitouLinkage; M1 is pinned P ≤ A (c0=r1=1, pole 4∫f/d, H=n/sinh x + r1/(1+cosh x)), never free and never unfolding to deltaClass ≤ B. The single bundled existential uses the same witnesses across W1..W6. overrides: is P1–P6-only; journal and shape are separate axes.
```

With that gloss: **paste-ready, no further token edits.**
Without it: F1/F5/F7 prose halves are still owed. No new
audit sheet after the paste; lane 2 (statement-only) +
journal A are the next artefacts.

## Token-by-token vs lemma sheet

- **Header** `per swarm110_poitou_tier0`: pointer, not
  spec. Note the lemma sheet's gate cites the swarm116
  ratify template; swarm110 is the tier-0 source the
  review ratifies against. No contradiction, but a cold
  reader following only this pointer will not reach the
  lemma sheet's M1 statement — the gloss above is what
  bridges that. Date and `ratified` are unambiguous.
- **P1** `separate_PoitouLinkage_plus_M1M2_Fdom_Fpole_L5_R4_frozen_cert_untouched`:
  F1 inventory half ✓ — the six obligations the draft
  dropped (M1/M2, F-dom, F-pole, L5, R4) are now named,
  so the 26-obligation count (20 base + these 6) is
  reconcilable against the lemma sheet. F1 pinning half
  ✗ in-line: nothing says M1 is `P ≤ A` pinned
  (`c0=r1`, pole `4∫f/d`, `H` as in lemma), not free,
  not unfolding to `deltaClass ≤ B`; `plus_` also does
  not say fields-vs-companions. Both are exactly what
  the gloss supplies. `frozen_cert_untouched` is
  lemma-silent (no contradiction; cert data is input
  to M1, not modified by it).
- **P2** `cert.B_eq_B`: ✓ lemma's `cert.B = B`; `_eq_`
  keeps one `=` per token for grep. B values per row
  (5/4/2/8) live in the lemma table/cert, correctly
  not duplicated in a ratification line.
- **P3** `cert.d_eq_2pow(B+1)_chosen_unramified_subextension`:
  F2 ✓ — `cert.d` tie and unramified both present,
  matching lemma `cert.d = d = 2^(B+1)`, chosen `L/K`
  unramified at all finite and infinite places. Degree
  exactly `d`, elementary-abelian-2, splitting
  `Sfin`/real/witness primes, and the `B < deltaClass`
  assumption are lemma-sheet content the token points
  at via P3, not restates — acceptable for a
  ratification line, and the reason it is not a spec.
  Minor grep note: `(B+1)` contains parentheses/`+`;
  quote the line in shell greps. Not a blocker.
- **P4** `S_fin_rational_ClS_quotient_Hknown_Sprime_only_cComp0_ordinary_deltaClass_eq_finrank_Nat`:
  F4 ✓ — `Hknown` = S-prime classes only, quotient
  `ClS`, ordinary (not narrow), `cComp0`, and
  `deltaClass_eq_finrank` encodes definition-equality,
  not the `≤ cComp + B` bound, matching the lemma
  sheet's separation. RHS detail (`finrank (ZMod 2)
  (twoTorsion ClS)`) is truncated to `finrank_Nat`;
  unambiguous only via the lemma sheet. `S_fin_rational`
  does not restate ∋2,3 / t12 ∋1677323-once — again
  pointer-not-spec, no contradiction.
- **P5** `w.p_eq_absNorm_pideal_alphaIdeal_eq_pideal_beta_q_eq_pideal_q_in_Hknown_mult_disjoint_W2_owed_Tier2Witness_statement_only`:
  F3 ✓ — `pideal` vs `p` disambiguated exactly where
  the draft conflated them (`w.p = absNorm 𝔭`,
  `(α) = 𝔭`); `mult_disjoint` and `W2_owed`
  (splitting-in-`L` still owed, cf. lemma D5/W2) are
  in-line; `Tier2Witness` no longer collides with
  downstream Tier-1-theory-as-LTS-basis, which the
  lemma sheet keeps as a Jason/downstream item, not
  smuggled in here. `w.m` shape and α/β/q roles remain
  P5-definition content, lemma-silent, no contradiction.
- **P6** `route_b_plateau_fStep_lower_only_reopen_if_journal_eq3_C2`:
  F6 ✓ — reopen trigger is in the line. `plateau` +
  `fStep_lower_only` match the lemma sheet (`f` plateau
  autocorrelation, `fStepRat` only the cert-side lower
  bound). Consequence of reopening (mollification +
  re-score, t12 margin +2.183851 at risk, F-fields
  restated) is lemma/review prose, not in-line; the
  trigger token is what a grep-reader needs. `route_b`
  is lemma-silent (fetch-list vocabulary), no
  contradiction found against the lemma sheet.
- **`overrides: none; journal: A_visual_read_pp1188-1197_pending; shape: Prop_single_bundled_witness_existential`**:
  F5 ✓ in-line (`single_bundled`); same-witnesses-
  across-W1..W6 is the prose half, in the gloss.
  Journal A pp.1188–1197 visual-read pending matches
  the lemma sheet exactly (journal UNVERIFIED there,
  eq.(21) visual-mandatory, eq.(18)-not-(19) route);
  that journal A gates final P6 confirmation follows
  from `pending` + P6 reopen token together. F7:
  semicolon separation makes journal/shape visibly
  separate axes from `overrides:`; the explicit
  "P1–P6-only" scope sentence is in the gloss.
  `Prop_..._existential` matches the lemma gate's
  `: Prop` vs data-carrying choice (Prop side).

## What the line correctly does not claim

No pay-nothing violation: nothing in the line asserts
`deltaClass = 0`, cond2 de-conditioning, GRH removal,
journal closure, or discharge of any of the 26
obligations; `W2_owed` and journal `pending` keep the
debts visible. Downstream items the lemma sheet reserves
(Tier-1 LTS basis, 10i-vs-10ii, caps, R3 held, R6
deferred) are absent, as required. RESULT-line token
abbreviations flagged in F7 are a review-sheet matter;
the pasted line above is the only ratification text.

RESULT swarm117_poitou_corrected_check verdict=paste_ready_with_3sentence_gloss_not_line_alone F1_inventory_in_line_pinning_in_gloss F2_F3_F4_F5_F6_in_line F7_structural_plus_gloss contradictions_vs_lemma=0 delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: the review's corrected line silently relied
  on its own surrounding prose for F1/F5/F7, so "paste
  the corrected line" and "paste-ready" were one gloss
  apart — exactly the standalone-vs-context gap F6
  flagged for P6. Rule: a ratification artefact is the
  line plus any gloss it needs, pasted as one block;
  verdicts must say which of the two was checked.
- Trouble: header pointer (`swarm110_poitou_tier0`) and
  lemma-sheet gate pointer (swarm116 template) name
  different sheets, so a cold reader can land on a
  sheet without the M1 pinning. Rule: paste blocks
  carry the pinning sentence inline (gloss above)
  rather than relying on pointer-chasing.
- Measure: line + gloss pasted once into STATUS +
  lane-2 header, lane 2 + journal A staffed; 0 further
  Poitou ratify/audit/check sheets before that paste.
