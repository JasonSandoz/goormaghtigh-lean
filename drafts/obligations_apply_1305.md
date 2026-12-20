# Obligations apply sheet — 2026-12-19 13:05 PST

Apply-ready sheet only. This file does **not** edit `OBLIGATIONS.md`
(main agent, serialized, one edit session). No Lean/git/heavy CAS
run for this sheet; statuses grounded in log tails named below,
re-verify from the log, not from this sheet. Everything
uncommitted until both walls finished (Jason, 2026-12-19).

## 0. Preconditions / numbering

1. `OBLIGATIONS.md` still contains only rows 1–86. Rows 87–160
   (`drafts/obligations_wall_rows.md`), 161–171
   (`drafts/obligations_merge_plan.md` §4.3), and 172–191
   (`drafts/obligations_sweep_rows.md`) are all unmerged.
2. Apply in that order, in one session, per merge-plan §6
   (never renumber 1–86; 134–139 stay reserved; headline last).
   This sheet then applies as: status updates §1 (rows already
   in ledger), status updates §2 (rows 172–191 as merged, with
   the new evidence below — do **not** merge sweep-rows'
   now-stale OPEN statuses verbatim), new rows §3 (192+).
3. STATUS.md currently ends at the 11:52 update; the 12:13/12:50
   append sheets are unapplied. Land STATUS and ledger same turn
   or explicitly sequence them; they must not contradict.

## 1. Status updates to rows 1–86 (in place)

| Row | New status text (replace/append) | Evidence |
|---|---|---|
| 12 `hg` | unchanged DISCHARGED in hg copy; append: constA corollaries below still take `hg` as argument in bridge copy — wiring owed is row 182/192, not a new hg debt | `drafts/check_20261219_bridge_full_const202_v3.log` EXIT:0 |
| 19 `curve_A` | OPEN for `t ∈ {6..19}` (was `{6..21}`); `t = 20, 21` slices DISCHARGED-ELSEWHERE (height + finite cert, rows 174/175/179–181 as updated in §2), wiring into `BridgeInputs.curve_A` RawSol form still owed (row 182); `t = 22` slice as before. C70 ECM (t=20) and degree-41 bnfinit (t=21) off critical path; do not delete their pipeline drafts, mark parked | bridge_full const202 log EXIT:0 (89s, standard axioms incl. `y_lt_1800000_of_t_eq_20_branchA`, `y_lt_12800_of_t_eq_21_branchA`); `drafts/check_20261219_t20_t21_finite_v5.log` EXIT:0 (101s) |
| 24 BHV | as merge-plan §3.1 (FALSE AS QUANTIFIED, repair owed, pronic19 dependence removed) — unchanged by today's sweep/Coleman work | merge plan |
| 48 `selmer_dim_le` | append: C7 exporter run three times, no matrix yet (§3 row 193); Branch A t=20/21 no longer consume this row (row 19); zero-slack warning unchanged for remaining t | `drafts/pari_20261219_c7_selmer{,_v2,_v3}.log` |
| 50 `chabauty` | append: Branch B p=3 route re-pinned to S-centred exact valuation (rows 184–188 updated §2); t=20/21 Branch A no longer consume this row | `drafts/coleman_probe_reconcile.md` |

No other row 1–86 status changes. In particular rows 14, 16,
20–23, 30–42, 44, 62, 71 unchanged (14/21/83–86 per merge plan).

## 2. Rows 172–191: merge with these statuses (supersede sweep-rows text)

| Row | Status at merge | Evidence / closing remainder |
|---|---|---|
| 172 constA 202/100 | **DISCHARGED** (bridge_full copy) | `constA`, `primeSum_lower_branchA`, `spectral_ineq_branchA` checked; log EXIT:0, standard axioms. Remainder: mirror to adapter/v2 copies or record drift explicitly — keep as a clause, not a new row |
| 173 exact ≈1.79 | SUPERSEDED (sweep closed t=20/21 at 2.02; audit's own condition) | finite cert EXIT:0 |
| 174 t=20 bound | **DISCHARGED**: `y < 1800000` exact integer, rounding up verified | `y_lt_1800000_of_t_eq_20_branchA`, standard axioms |
| 175 t=21 bound | **DISCHARGED**: `y < 12800` | `y_lt_12800_of_t_eq_21_branchA`, standard axioms |
| 176 t=19 log≤30.6 | OPEN, optional (unchanged) | — |
| 177 non-obligation t=17/18 | SUPERSEDED/closed-by-audit (unchanged) | — |
| 178 q-sieve lemma | **DISCHARGED-ELSEWHERE**: consumed form is per-prime residue lemmas inside generated cert (t20 forcing q=5,41 ⇒ 2460∣y; sieve 11/17/23; t21 29/17/59/47), not a standalone q≡2 mod 3 lemma; row 18 remains OPEN elementary unwired — state distinctness in row text | `h2_t20_t21_finite.lean` (741 lines, generated `drafts/gen_t20_t21_finite.py`), check v5 EXIT:0 |
| 179 t=20 enumeration | **DISCHARGED**: 19 survivors, k≤731, Bool filter decide (`set_option maxRecDepth 8192`, k=0 excluded by `0<k` in check) | same log; generator dry-run RESULT lines |
| 180 t=20 certificate | **DISCHARGED**: `no_t20_branchA` (12≤y, y<1800000, y%12=0 ⇒ False), witness-prime kills p≤43, no native_decide | same log |
| 181 t=21 enum+cert | **DISCHARGED**: 24 survivors, k≤1066, `no_t21_branchA` (y<12800) | same log |
| 182 wiring curve_A t=20/21 | OPEN — now the *only* remainder for t=20/21: RawSol statement-match + `hg` supply + y≥12/y≤2000 overlap dispatch, checked wiring EXIT:0, docs same turn. Until then say "closed modulo assembly wiring", never "t=20/21 closed" unqualified in STATUS headline | blocked on nothing computational |
| 183 sweep script provenance | OPEN (annotation owed; script now superseded by generator+cert — annotate as exploratory, bounds rounded) | — |
| 184 local parameter | **DISCHARGED** (audit): x−x(S)=W/2, unit multiple of w=W; same gate | `drafts/coleman_probe_reconcile.md` |
| 185 row normalisation | **DISCHARGED** (audit): same primitive rows, index shift only | same |
| 186 unit-b0 datum C7 | OPEN: gate is named primitive row, A(2) mod 3 ≠ 0, export-grade with prec-stability; probe rows heuristic until exported. Closing unchanged | reconcile draft §gate |
| 187 subdisk survivor | **DISCHARGED** (audit verdict): centres x₀=(3^k−1)/2 → S 3-adically, min v₃(c₀)=m exact valuation, no genuine zero; MW-sieve/second-prime against (364,812) do not staff | reconcile draft |
| 188 Lean p=3 bridge re-pin | OPEN: S-centred w-series dominance field replaces uninstantiable P*-centred `lead_spec`; shape choice now decided (S-centred), blocked only on writing/checking | — |
| 189 rank-1 provenance | OPEN: alpha conditional on Selmer/Stoll s=1; C7 export has not produced s (§3) | C7 logs |
| 190 t=13/19 transfer | OPEN: Hensel roots verified (448697/467336 mod 3¹²; notation pin: user's f_t = repo g_t=4R₂ₜ−3, f′(y(S)) mod 9 = 4/1 resp.); per-t unit row is empirical — dim Ann ≥9/12 does **not** imply row outside ker(A(2) mod 3); Sage log D₀ + α export owed, t=13 first | `drafts/coleman_gate_general_t.md`, `drafts/sage_logD0_t13_t19_plan.md` |
| 191 merge bookkeeping | closes when this sheet + merge plan land; grep verification recorded | — |

## 3. New rows 192+ (per-field, closing criterion in Status)

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 192 | Assembly wiring t=20/21 into bridge dispatch (split of row 182 if merger prefers per-slice rows; else fold into 182 and start at 193 — pick one, do not row both) | formalization | RawSol match, hg supply, overlap with y≤2000 assembly | bridge | OPEN. Closing: checked wiring EXIT:0 + STATUS/plan/README same turn |
| 193 | C7 Selmer export completion (matrix M rank 17, ker=⟨d0⟩, σ rank 15/15, cond1, g0ok, JSON + verifier) | computation | fast local rows (row 194), then rerun serialized timeout 1800 + verifier same slot | wall1 | OPEN — three runs, no RESULT/matrix: v1 beta span 2/6 (valuation filter killed infinity disk), v2 killed by runtime restart mid-beta, v3 EXIT:124 timeout 1800 still span 2/6 (nfhilbert bottleneck). s=1 **not** computed; fragments not quotable. Closing: RESULT PASS log + verifier PASS |
| 194 | Fast local-row computation: idealstar/ideallog coordinates + Gram matrix H_v once per prime, beta/σ rows by F₂ dot product, replacing per-candidate nfhilbert | computation | design `drafts/selmer_local_rows_fast.md`, `drafts/nfhilbert_speed.md`; toy t=3 three-mode identical matrix → C7 calibration with legacy spot-check rows → C13/C19 | wall1 | OPEN — design only. Closing: toy gate + C7 export via fast path with spot-check agreement; any mismatch reverts that curve to legacy |
| 195 | C13 class-group certification after export: quotient `bnfcertify(bnf,1)` one attempt capped 3600s (full certify EXIT:124 >1h deg25, GRH label stands; no extension, no silent upgrade) | computation | CAS queue Q4b after C13 export | wall1 | OPEN. Closing: quotient =1 upgrades class label only (units uncertified, rerun bnfinit(P,1) before importing units); expiry ⇒ Jason-level machine commitment decision with both expiries in hand |
| 196 | C13/C19 Selmer exports under fast rows (269 audit stage C13; σ gates 27/27, 39/39; cond1 real gate C13) | computation | exporters exist, σ-patched, not run; blocked on 194 | wall1 | OPEN. Closing: per-t RESULT + verifier; GRH labels carried verbatim |
| 197 | Sage log D₀ t=13 then t=19 + named gate row α, A(2) mod 3 ≠ 0 (prec10 first, prec15 confirm; saturation guards before any fail verdict) | computation (Sage) | `drafts/sage_logD0_t13_t19_plan.md` log-only mode | coleman | OPEN. Closing: exported row + guards green; all-rows-zero with guards green = definitive gate fail at that t, fallback pre-registered, no silent prime switch |

## 4. Validation before declaring merged

- Row numbers unique: 1–86, 87–133, 140–197 present; gaps only
  134–139 (reserved, labelled).
- Every DISCHARGED row above cites a log that exists and ends
  EXIT:0 (const202 v3, finite v5 — v1–v4 logs are failures,
  never cite them as evidence).
- No GRH-conditional result marked DISCHARGED (C13/C19 class,
  rows 146/150/195/196 grep).
- "t=20/21 closed" appears only qualified "modulo assembly
  wiring (row 182/192)" until wiring check lands.
- C7 s=1, σ-rank, cond1 nowhere stated as computed.
- STATUS/plan/README obligations wording matches merged ledger;
  headline regenerated last.

## Friction footer

- Trouble: sweep-rows 172–191 were drafted OPEN in the morning
  and most discharged by afternoon (const202 + finite cert
  EXIT:0, Coleman reconcile), so merging them verbatim would
  regress the ledger. Rule: draft row files carry an expiry/
  evidence line; merger re-grounds every status in a log tail
  (merge-plan rule, repeat-of-logged — applied here, §2).
  Expected effect: no stale-OPEN rows land.
- Trouble: three C7 export logs, only v1 has a RESULT line;
  v2/v3 are orphan fragments (restart kill, timeout) that look
  like progress. Rule: CAS logs self-describe RESULT/EXIT;
  orphan log = failed run, quoted as such with stage reached
  (row 193). Expected effect: s=1 never inferred from fragments.
- Trouble: finite-cert check burned four serialized slots
  (recursion depth, missing ring import via literal `\n` in
  generator header, k=0 survivor, rcases pattern) before v5
  EXIT:0. Rule: generator lint scan rejects literal `\n` in
  emitted Lean; check-shape (filter decide + fin_cases) and
  k=0/endpoint inclusion stated in generator spec before first
  check. Expected effect: first-check pass for generated certs.
