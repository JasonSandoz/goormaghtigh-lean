# C19 `ortho_mod_ok=false` — adjudication

Date: 2026-12-20 (H2 swarm56 7/10). Scope: this file only.
No Lean, no git, no CAS run; nothing committed/pushed/submitted.
Read-only Python recomputation from the pinned export and producer
script; no export bytes were modified.

## 0. Verdict

`ortho_mod_ok=false` in `drafts/coleman_t19_p3_logD0_export.json`
(sha256 `3b246734a49bcd7c03a8add400297ab85662c97d48aacc4888a7bb599ca587c3`)
is a **one-digit precision shortfall in the last kernel row**, not
a gate-row failure, not a basis-convention error, and not evidence
against the Stage-1 screen. Precisely:

- The flag tests **all 35** annihilator rows against the single
  scaled log-D0 row, plain dot, mod `3^10` (producer
  `drafts/sage_logD0_t13.py`, `ortho_mod_ok` comprehension).
- Recomputed from the export: **34 of 35 dots are 0 mod 3^10**;
  the sole exception is row 34, dot `= 19683 = 3^9` exactly.
- Hence **all 35 dots are 0 mod 3^9**: orthogonality holds at
  precision 9 and fails only in the top exported digit of one row.
- The gate row (row 0, `[1,0,…,0,28917]`, A_full(2) ≡ A_hol(2) ≡ 1
  mod 3) has dot exactly 0 mod 3^10. The A(2) screen, minor
  (rows [0,1], cols [0,1], det ≡ 1), and `row_span_rank_mod3=35`
  are all mod-3 facts and are untouched by a `3^9`-digit defect.

## 1. What the rows actually are

Every exported row is echelon-sparse: row `i` is `e_i + c_i·e_35`
with pivot entry exactly 1 (verified for all 35 rows; no other
nonzero entries mod 3^10, no `None` entries anywhere in rows or
log row). So row `i`'s dot is `log_i + c_i·log_35`, i.e. the
export asserts `c_i ≡ −log_i/log_35`. For row 34:
`c_34 = 4259`, `log_34 = 13493`, `log_35 = 10691` (both units
after the `3^4` rescaling, `log_scaling_exponents=[-4]`), and
`13493 + 4259·10691 ≡ 3^9 (mod 3^10)`.

Logical consequence, no CAS needed: if every exported entry in
that dot were correct mod 3^10, the dot would be 0 mod 3^10,
because the exact kernel vector is orthogonal to the exact log
row by construction (`right_kernel` of the 1×36 log matrix).
The nonzero `3^9` therefore proves at least one of
{`c_34`, `log_34`, `log_35`} carries an unreliable digit in the
`3^9` place — the export's `padic_to_int_mod` lifts mod `3^10`
regardless of the entry's actual p-adic precision, so a
precision-9 entry exports a garbage top digit silently. This is
consistent with the run parameters: `prec=10, guard=8`
(internal `prec_int=18`), raw log valuations down to −4 at the
tail columns 31–35, i.e. the tail is exactly where Coleman
precision is thinnest after rescaling. Rows 31–33 (also unit
log entries) happen to land their top digit correctly; row 34
does not. A convention error (basis factor, pairing, sign) would
break dots at low valuation across many rows — the observed
pattern (34 exact zeros + one `3^9`) excludes that shape.

Comparison exports from the same producer family:
C13 (`coleman_t13_p3_logD0_export.json`, scaling −2) and C7
(scaling −1) both recompute `ortho_mod_ok=true`, 0 bad rows.
C19's scaling exponent −4 is the deepest of the three, matching
the precision-loss reading.

## 2. Consequences, by consumer

- **Stage-1 screen / gate row:** unaffected. Quote form:
  "C19 Stage-1 gate row landed, A(2) ≡ 1 mod 3, dot 0 mod 3^10;
  full-basis orthogonality verified mod 3^9, one row's top digit
  unreliable at prec 10." Never quote bare "`ortho_mod_ok=false`"
  (reads as screen failure) and never bare "ortho ok" (false at
  the exported precision).
- **Promotion transcription** (`coleman_promotion_template.md`
  §5.3): this sheet is the written derivation that template
  demanded — the flag tested all rows, the gate row's raw dot
  recomputes to 0, and the failure is isolated and explained.
  Transcribing **only the gate row** is therefore not blocked by
  this flag. Transcribing the **full 35-row kernel basis at
  prec 10** would embed the bad digit and remains forbidden.
- **Conforming re-export:** still owed, but not because of this
  flag alone — the export already carries the contract
  non-conformances (`guard=8 < prec=10`, negative scaling
  exponent, legacy field shape; `coleman_export_contract.md` §7).
  The ortho fix rides that re-export; no separate CAS slot is
  justified by a `3^9` digit. Original run cost on record:
  409.04s (`drafts/sage_20261219_t19_logD0_prec10.log`,
  RESULT exit=0, kernel_dim=35, A_full_pass_rows=34,
  A_hol_pass_rows=18, gate_row=0).

## 3. Re-export requirements (when that slot is staffed)

1. `guard > prec` per contract (the current 8 < 10 is the root
   cause shape: guard must absorb the −4 tail valuations plus
   kernel-division loss; sizing is the slot designer's, but
   prec 10 with guard ≤ 10 should be refused at review).
2. Export per-entry precision (or at minimum assert every
   exported entry's precision ≥ prec before lifting); a lift
   past known precision must be a refuse-to-emit, never a
   silent garbage digit.
3. Producer asserts `ortho_mod_ok` before writing and exits
   nonzero with no RESULT-pass shape if false — the current
   script writes the export and prints `RESULT exit=0` with the
   false flag inside, which is how this sat unexplained.
4. Validator recomputes all dots from exported bytes (never
   trusts the flag) and reports the worst dot valuation, so a
   future `3^9`-style shortfall is named in the log, not buried
   in a boolean.
5. Acceptance for closing this item: re-exported file with
   recomputed ortho true at its stated prec, gate row
   `[1,0,…,0,c]` with `c ≡ 28917 (mod 3^5)` (the v3=5 digit
   string is precision-safe) and A(2) ≡ 1 mod 3 unchanged;
   any drift in those is a new adjudication, not a silent swap.

Ceilings unchanged throughout: C19 is GRH-conditional,
isoUsed=1 (quote kerDimUpper=7, never bare kerDim=6),
Stage-1 necessary-not-sufficient, promotion owed, no curve
closed, H2 open. This adjudication moves no label.

## Friction footer

- Trouble: a single boolean buried the only precision signal in
  the export; "false" read as mathematics failure for a day,
  while the producer printed `RESULT exit=0` over it. The
  echelon-sparse row shape (pivot + one free column) that makes
  the defect isolable by pure Python was nowhere recorded.
- Rule: orthogonality/precision flags export the worst-case
  valuation alongside the boolean, producers refuse to emit on
  a false self-check, and adjudication of a false flag starts
  by recomputing per-row dots from bytes before any re-export
  is staffed.
- Expected effect: precision shortfalls are priced as digits,
  not as curve-level doubts; re-exports get staffed for
  contract conformance with the fix bundled, not as emergency
  reruns; gate-row transcription is unblocked in writing while
  full-basis transcription at prec 10 stays forbidden.
