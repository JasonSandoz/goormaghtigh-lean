# swarm121 Poitou-next

Scope ONLY this file. No Lean/GHA/git run by author. Pays nothing:
`delta_paid=0 poitou_owed=1 grh=1` at every row below.

## State (as briefed / in tree)

- BDDF numeric gate closed at five rows: t10 (B=5, d=64,
  +9.544615 excl-S), t11 (B=4, d=32, +3.777349 excl-S),
  t12 (B=2, d=8, +2.183851 incl-S_lb), C13 (B=8, d=512,
  +8.647360 excl-S), t14 (B=5, incl-S W_S margin +2.1440,
  excl-S -0.8646 — S gain load-bearing at t14). Numeric
  closure only: no row is delta-paid, de-conditioned, or
  GRH-free; conclusion available is WEAK `delta_class <= B`
  (rank-bound leaf), never `= 0`, never cond2 de-conditioning.
- `drafts/PoitouBDDFCert.lean` (Lean-checked): rational
  checker `checkBDDFMargin`, `checkBDDFMargin_spec`, and
  conditional endgame `delta_class_le_of_bddf_cert` under the
  isolated Prop `PoitouBDDFHyp`. That Prop's body links
  neither K nor deltaClass to its docstring (swarm99 §0) —
  it is a placeholder boundary, not consumption.
- P1–P6 ratified 2026-12-21 (swarm117 corrected line):
  separate `PoitouLinkage`, `cert.B = B`, `cert.d = 2^(B+1)`
  chosen subextension, S_fin rational primes / ClS quotient /
  H_known S-prime-only / cComp=0 / ordinary class group,
  witness semantics w.p = absNorm, route (b) plateau
  autocorrelation with fStep lower-bound only.
- Jason decision owed, NOT taken here: BDF08 journal
  waiver-vs-fetch — visual read of Math. Comp. 77 (2008)
  pp.1188–1197 (eq.(3) F-regularity C1/C2/BV, eqs.(16)/(18)–(21),
  Thm 5.1 label) vs explicit waiver citing the 2005-12-05
  author preprint + pp.1185–1187 spot-check only
  (swarm110_poitou_tier0, swarm112_delta_journal,
  swarm119_poitou_journal_checklist).

## Exact next formalisation step (does not need that decision)

**Emit `drafts/PoitouLinkage.lean`, statement-only Tier 1**
(swarm110 consumption steps 4+5; design already fixed in
`drafts/swarm112_poitou_linkage_draft.md` §§1–6, ~200–280
lines). The journal decision does not block this file
(swarm112_delta_journal, downstream impact): every
journal-dependent item enters as a named, owed field, and
nothing in the file quotes a journal equation form.

Contents, exactly:

1. Header: tier = Tier 1 (named theory fields, NOT
   LTS-submittable), WEAK ceiling, P1–P6 ratification
   citation, journal provenance line verbatim in substance:
   BDF08 author preprint 2005-12-05, journal spot-checked
   pp.1185–1187 only, waiver-vs-fetch pending Jason.
2. `PoitouLinkage K B cert deltaClass ClS Sfin classOf
   Hknown fAnalytic` structure: LNK-K1..K3 (cert.n = finrank,
   cert.r1 = nrRealPlaces = 1, K = K_t), D1..D5 (cert.B = B,
   cert.d = 2^(B+1), chosen unramified/S-split/real-split L),
   R1..R2, W1..W6 (single bundled witness existential, same
   witnesses across W1..W6; W2 splitting owed Tier-2),
   F1..F4 — all named fields, no opaque Prop unfolding to
   the conclusion (swarm95 §6.3 non-circularity).
3. Named companion obligations as fields/specs, stated not
   discharged: M1 explicit-formula bound `P <= A`
   (c0 = r1 = 1, pole `4∫f/d`, H = n/sinh x + r1/(1+cosh x),
   per swarm118 — hypothesis only; its discharge is what
   the journal decision gates), M2, F-dom (fStep endpoint-min
   <= f_analytic), F-pole (`4∫f/d = 2h(Σg)^2/(d·R0)`),
   L5 (foldl = sum, no double count), R4 (analytic ceiling
   <= `poitouCeilingUpper cert`).
4. Bridge lemma statement `delta_class_le_of_linkage`:
   `PoitouLinkage … -> checkBDDFMargin cert = true ->
   deltaClass <= B`, projecting through the frozen
   `delta_class_le_of_bddf_cert`; no stronger conclusion in
   the same theorem.
5. Per-field literal rows for the five numeric-closed rows
   (t10/t11/t12/C13/t14): S_fin `Finset Nat` literal (t12
   contains 1677323, counted once via W_S; t14 row carries
   incl-S accounting labelled load-bearing), H_known =
   S-prime classes only, cComp = 0, B/d per above. Abstract
   `ClS` parameter — no `SClassGroup` definition invented
   in this file.
6. Same pass, header-only fix to `drafts/bddf_poitou_lemma.lean`
   (stale BDF08 GRH/c0 labels; per-theorem GRH labelling,
   eq.(18)-not-(19) zero-discard citation).

Explicitly NOT in this step: M1 proof or citation as
journal-verified, concrete certs / `checkBDDFMargin = true`
instances (step 12), witness instantiation at record scale
(step 11), quotient/class-field proofs (steps 6–7), any
label flip. If journal eq.(3) later demands C², P6 reopens
and F-fields reprice — the statement file survives that;
only M1 discharge and label flips wait on Jason.

## Files involved

- New: `drafts/PoitouLinkage.lean` (the deliverable).
- Read-only inputs: `drafts/PoitouBDDFCert.lean` (frozen,
  untouched), `drafts/swarm112_poitou_linkage_draft.md`
  (design), `drafts/swarm95_poitou_lemma_spec.md` (§§1–2, §6
  acceptance), `drafts/swarm110_poitou_tier0.md` (P1–P6),
  `drafts/swarm117_poitou_corrected_check.md` (ratification
  line), `drafts/swarm118_poitou_lemma.md` (M1 statement),
  `drafts/swarm110_poitou_lean_consumption.md` (step queue).
- Header-only edit: `drafts/bddf_poitou_lemma.lean`.

## Acceptance (main-owned check, not this lane)

One serialized local or GHA Lean check dispatched by main
(`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT +
EXIT in slot.log): EXIT:0, `#print axioms` standard only,
zero sorry/native_decide/double-quote hits, minimal imports
(never wholesale Mathlib), field count matches swarm112
design, labels unchanged (`delta_paid=0 poitou_owed=1 grh=1`
quoted whole in the landing note). After it banks, the next
journal-independent proof work is step 8 R3 moment constants
+ step 9 L3 log-bound soundness (pure, field-independent);
M1 discharge remains gated on Jason's waiver-vs-fetch call.

RESULT swarm121_poitou_next numeric_closed=t10,t11,t12,C13,t14 delta_paid=0 poitou_owed=1 grh=1 next=emit_drafts/PoitouLinkage.lean_statement_only_Tier1_steps4+5 journal_decision_required=0_for_this_step gates=M1_discharge,label_flips,P6_final_if_C2 jason_decision_owed=BDF08_journal_waiver_vs_fetch_pp1188-1197
EXIT:0

## Friction footer

- Trouble: five numeric closures + a checked cert file read
  as "Poitou nearly paid", while the actual consumption
  debt (linkage fields, M1) is untouched and the journal
  decision gets treated as blocking everything. Rule: quote
  the split every time — numeric closed / linkage owed /
  M1 gated on Jason — and staff the statement file now
  instead of re-auditing the journal absence.
- Smallest fixing rule: briefs cite swarm110 step numbers
  (next = steps 4+5) and name which steps the journal
  decision gates (M1 discharge, label flips) vs does not
  (linkage statement, R3/L3 pure lemmas).
- Measure: next Poitou artefact is `drafts/PoitouLinkage.lean`
  with banked RESULT/EXIT; 0 further Poitou spec/journal
  sheets before it or Jason's waiver-vs-fetch decision.
