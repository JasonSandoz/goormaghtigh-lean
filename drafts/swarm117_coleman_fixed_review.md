# swarm117 lane40 — review: Coleman obligations fixed block vs lane25's 6 fixes

Scope: `drafts/swarm117_coleman_obligations_fixed.md` (lane33)
audited fix-by-fix against
`drafts/swarm117_coleman_obligations_review.md` (lane25), plus
row-level diff vs the original proposal
`drafts/swarm117_coleman_obligations.md`. Label mathematics not
re-audited. This file is the only write; nothing applied.

## Verdict

**Apply-ready at adoption** — all 6 fixes + both minors are
correctly implemented, no unintended row drift, ceilings
unchanged. "At adoption" is load-bearing: paste only when main
adopts the labels, landing companion edits A+B+C and filling
`<date>`/`<head>` in the same edit (lane33's hard-gate checklist
is correct and complete). Two paste-time nits below; neither
blocks, both fixable inside the adoption edit itself.

## Fix-by-fix (measured)

1. **Status vocabulary — PASS.** Row 91 Status lead is
   `OPEN-PUBLISHED —`; rows 93/96/97 normalised to
   `OPEN — record:` (no `OPEN as record` survives).
2. **Header scope — PASS.** Companion edit A replaces the exact
   current first sentence (`OBLIGATIONS.md:3`, verified verbatim:
   "One row per labelled hypothesis in Lean.") with text admitting
   disposition/decision records for §12, discharging nothing.
   Option (a) as recommended; explicitly same-edit, not silent.
3. **Cite-by-key — PASS.** Rows 94/95 Obligation cells carry gen
   keys `fused_field_name_statement` / `p0_gate_field_name`;
   verified identical strings in `drafts/gen_t8_promotion.py`
   (:160/:161, inside cited :158-164; `MAIN_LABELS` :150,
   `MAIN_DECISIONS` :158, so intro anchor `:150-164` is exact).
   Rename-alternative correctly conditioned on deleting the
   parentheticals in the same edit.
4. **§10 + dated delta — PASS.** Companion B appends rows
   87-92, 94, 95 to the "Genuinely open" bullet (verified live
   text at `OBLIGATIONS.md:2359-2361`, ends "82, 84, 86." —
   append instruction is executable as written) and adds a
   records bullet for 93/96/97. Companion C is a dated-delta
   draft in head style. One nit in C, below.
5. **"discharged" wording — PASS.** Row 95 now "finite side
   satisfied on the alpha_0-unit disjunct at t8; row remains
   OPEN"; row 93 now "B1-strong finite gate discharged
   unconditional at t8; disposition OPEN". Remaining
   "discharged" hits in rows are negated Status guards
   (87/88/89) plus row 93's qualified finite gate — none
   quotable as row discharge.
6. **`<date>` + rKnown — PASS.** Placeholders retained only as
   checklist-gated tokens (block head, delta C); rKnown/coeffVal
   deferral-to-emission is written into the §12 intro itself
   ("absence here is deferral, not coverage", row 98 owed at
   emission), and checklist forces main to re-confirm or add
   row 98 with intro/§10/C amendments.
- **Minors — PASS.** Row 94 discharge route now "rows 87-92 and
  95 finite side (row 93 is a cited disposition, intentionally
  excluded from discharge)"; Types normalised to
  `hypothesis (Coleman)` (87/88/92) and
  `hypothesis (Coleman) + finite check` (95).

## No-drift check

Word-level diff of rows 87–97, fixed vs original proposal: rows
89/90 byte-identical; every other row's diff is exactly the
fix/minor edits above (type spelling, status lead, gen-key
parenthetical, reworded discharged, row-94 route alignment).
All 11 rows present, each 7 unescaped pipes = 6 columns.
Ledger still ends at row 86 (86 numbered rows, verified), so
87–97 numbering and §12 slot remain valid. No row claims
DISCHARGED; §12 ceiling text unchanged apart from the added
gen-key/rKnown sentences.

## Paste-time nits (non-blocking, fix inside adoption edit)

- Companion C says "87-92, 94, 95 OPEN, 91 OPEN-PUBLISHED" —
  91 is double-listed. Change to "87-90, 92, 94, 95 OPEN,
  91 OPEN-PUBLISHED". (Companion B's range + parenthetical
  exception reads fine as-is.)
- Row 93: "disposition OPEN via full bnfcertify=1" — the "via"
  originally attached to "discharged"; after rewording it
  grammatically attaches to "OPEN". Reorder to "B1-strong
  finite gate discharged unconditional at t8 via full
  bnfcertify=1; disposition OPEN" for clean quotation.

## Friction footer

- Trouble: lane33's fix map asserted each fix in prose; verifying
  still required re-grepping gen keys, header sentence, §10
  bullet, and a row diff — but the quoted anchors (:158-164,
  exact header sentence, §10 bullet name) made each check a
  single grep. Rule: corrected-block lanes should quote the
  anchor line for every companion edit (as lane33 did for A/B);
  delta C was the only unanchored text and the only place a nit
  survived. Measure: next fixed-block review finds nits only
  outside anchored text, or none.
- Guessed: nits classified non-blocking (main may prefer a
  re-issue lane; exact replacement strings given either way).
  Measured: row diff, pipe counts, status leads, gen-key/header/
  §10 anchors, row-86 terminus. Not verified: label mathematics,
  finite claims inside rows (main adoption gate, as before).
