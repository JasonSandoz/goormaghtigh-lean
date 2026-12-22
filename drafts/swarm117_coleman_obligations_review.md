# swarm117 lane25 — review: Coleman obligations rows 87–97 vs OBLIGATIONS.md

Scope: `drafts/swarm117_coleman_obligations.md` paste-ready §12
(rows 87–97) audited against `OBLIGATIONS.md` format, numbering,
status/type vocabulary, and claim ceilings only. Label mathematics
not re-audited (main's adoption gate). This file is the only write.

## Verdict

**Not apply-ready as-is; apply-ready after the 6 exact fixes below**
(all mechanical, no row renumbering, no ceiling change). Until main
adopts the labels, rows must not be pasted with OPEN status — the
proposal itself states this correctly (DRAFT-proposal until adoption).

## What checks out (measured)

- **Numbering:** OBLIGATIONS.md numbered rows are exactly 1–86,
  contiguous, no duplicates/gaps (grep `^\| [0-9]+ \|`, §§1–8);
  87–97 continues correctly. §9 excluded, §10 headline, §11 P-id
  annex, then friction footers from line 3449 — proposed §12 slot
  (after §11, before footers) is real and unambiguous.
- **No collisions:** grep count 0 in OBLIGATIONS.md for
  `annihilator_vanishes_of_stoll_t8`, `p0_gate_t8`, `rKnown`,
  `b1_b2_disposition`, `build_mechanism`, `lead_spec_source`.
- **Table format:** header + separator byte-match §§1–8
  (`# | Obligation | Type | Discharge route | Owner | Status`);
  every proposed row has exactly 7 unescaped pipes = 6 columns;
  `3\|c_1` escapes are correct (rows 92/95/97). Owners
  `finite-curves` and `main` are existing ledger owners.
- **Ceilings:** §12 intro ceiling (C1-slice vanishing at t8,
  y=0 mod 12, modulo cited labels; never "t8 closed"/"alpha in
  Ann"/"true-Ann done") is correct and every row's Status repeats
  its non-discharge guard (finite shadow / verifier ok=1 / cond1 /
  cond2 PASS discharge nothing). No row claims DISCHARGED or
  DISCHARGED-ELSEWHERE. Row 94 correctly asserts c ∈ Q₃ as labelled,
  not constructed from the mod-3¹⁰ shadow, and bans vacuous
  Prop/sorry/axiom. Edit-both-or-neither pairs are symmetric:
  89↔93, 91↔94, 92↔95/97.

## Exact fixes required before applying

1. **Row 91 status vocabulary:** Stoll Thm 2.1 is published theory;
   ledger precedent (rows 73, 76: `hypothesis (published…)` →
   `OPEN-PUBLISHED`) requires Status lead `OPEN-PUBLISHED —`, not
   `OPEN —`. Header vocabulary (DISCHARGED / DISCHARGED-ELSEWHERE /
   OPEN / OPEN-PUBLISHED / VACUOUS / DRAFT / SUPERSEDED) otherwise
   respected; `OPEN as record` (rows 93/96/97) is a novel lead —
   acceptable only if fix 2 is taken, else use plain `OPEN — record:`.
2. **Header scope conflict:** ledger header says "One row per
   labelled hypothesis in Lean" and §9 excludes non-hypotheses;
   rows 93 (`disposition record`), 96/97 (`decision record`) are
   not hypotheses and their Types appear nowhere in rows 1–86
   (existing Types are `hypothesis (…)`, `formalization (…)`,
   `computation (…)`). Either (a) amend the header line in the same
   edit to admit disposition/decision records, or (b) drop 96–97 to
   decisions-only (proposal already allows; they are last, no
   renumbering) and retype 93. Recommendation: (a) — constraints in
   96/97 need ledger visibility, per proposal — but it must be an
   explicit header amendment, not silent scope creep.
3. **Cite-by-key mismatch rows 94/95:** proposal claims each row
   cites the adopted gen-file entry by key, but gen keys are
   `fused_field_name_statement` / `p0_gate_field_name`
   (`drafts/gen_t8_promotion.py:158-164`), while rows are keyed
   `annihilator_vanishes_of_stoll_t8` / `p0_gate_t8`. At adoption,
   either rename gen keys to the row names or add the gen key in
   each row's Obligation cell. Also add the `:150-164` line anchor
   to the §12 intro (existing rows carry file:line anchors; intro
   currently cites the file with no lines).
4. **§10 headline + dated delta owed in same edit:** §10 enumerates
   open rows by range and the file head carries dated deltas;
   pasting §12 alone leaves both stale (rows 87–97 absent from
   §10's "genuinely open" list). Adoption edit must add rows 87–97
   to §10 and a dated delta line, or explicitly note §12 as
   headline-exempt. Proposal does not mention either.
5. **"discharged" wording inside Obligation cells (rows 93/95):**
   row 95 "discharged on the alpha_0-unit disjunct" and row 93
   "B1-strong discharged unconditional at t8" sit in rows whose
   Status is OPEN — quotable out of context as row discharge.
   Reword to "finite side satisfied on … disjunct; row remains
   OPEN" / "B1-strong finite gate discharged; disposition OPEN".
   Ceiling itself is right; only the verb placement is unsafe.
6. **Fill `<date>` and decide rKnown:** `<date>` placeholder must be
   the adoption date in the paste edit (proposal says so — keep as
   a hard checklist item). Rows 87–97 do not cover the
   rKnown/coeffVal citation; main must either add row 98 (DRAFT,
   anchor TBD) in the same edit or record deferral-to-emission in
   §12 intro — silent absence would read as covered.

Minor, non-blocking: row 94 Obligation cites "rows 87–93, 95" but
its Discharge route says "rows 87–92 (and 95 finite side)" —
align (93 is a disposition, presumably intentionally excluded from
discharge; say so). Type strings `hypothesis (Coleman theory)` /
`hypothesis (gate) + finite check` are new spellings vs existing
`hypothesis (Coleman)` — harmless, but normalise to
`hypothesis (Coleman)` for grep-ability.

## Friction footer

- Trouble: verifying "no existing row" and numbering required
  re-deriving ledger structure (86 rows, §9–§11 unnumbered,
  footers) by grep; the proposal's own claims all held, but a
  reviewer cannot trust them without the same greps. Rule: row-
  proposal sheets should quote the two grep commands + counts
  (last row number, key-absence) so review is a re-run, not a
  re-derivation. Measure: next review lane re-runs quoted greps
  verbatim.
- Trouble: gen-file key names vs row key names (fix 3) is exactly
  the drift the cite-by-key design was meant to prevent, present
  already at draft stage. Rule: when a ledger row cites a code
  entry by key, the draft must grep the key in the code file and
  quote the hit line. Check = key string identical in both files.
- Guessed: recommendation (a) over (b) in fix 2, OPEN-PUBLISHED
  for row 91 (precedent-based, main may prefer uniform OPEN).
  Measured: row count/contiguity, pipe counts, key-absence greps,
  header/§10/footer line positions, gen keys at :150-164.
  Not verified: label mathematics, bnfcertify/cond2 finite claims
  quoted inside rows (taken as cited evidence, per proposal).
