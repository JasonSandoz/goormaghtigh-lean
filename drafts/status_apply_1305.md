# STATUS apply sheet 2026-12-19 13:05 PST

Apply to STATUS.md (currently 382 lines, ends at 11:52 update).
Sheets status_append_1213.md / status_append_1250.md were never
applied; this sheet SUPERSEDES both — do not apply them as well
(their "check running / not green" claims are now false).
STATUS.md itself untouched by this sheet.

## 1. Append verbatim after line 382

```markdown
## Update 2026-12-19 13:05 PST
- t=20/21 Branch A CLOSED modulo assembly wiring: finite
  certificate h2_t20_t21_finite.lean (741 lines, generator
  drafts/gen_t20_t21_finite.py; t20 step 2460 via forcing
  primes 5/41, 19 survivors; t21 step 12, 24 survivors;
  witness primes <=59) CHECKED EXIT:0 in 101s
  (drafts/check_20261219_t20_t21_finite_v5.log). Combined with
  checked constA=202/100 height bounds in bridge_full
  (t20 y<1800000, t21 y<12800, EXIT:0), both curves close once
  wired into curve_A assembly. C70 ECM and degree-41 bnfinit
  are OFF the critical path permanently (parked, not deleted;
  revive only if wiring exposes a bound/interface mismatch).
  Fixes en route: set_option maxRecDepth 8192 scoped to filter
  decides, check requires 0<k (k=0/y=0 was the extra survivor),
  fin_cases for membership rcases, Ring import/omega.
- C7 Selmer export still NOT computed; s=1 not landed. Three
  runs: v1 FAIL beta span v=2 2/6 (valuation filter discarded
  infinity-disk fractional candidates; diagnosis
  drafts/c7_beta_span_diagnosis.md); v2 killed by runtime
  restart mid-beta-stage; v3 Patch A (infinity-disk families,
  fixed square test) TIMEOUT EXIT:124 at 1800s, still span 2/6.
  Root cause now identified as nfhilbert throughput, not
  candidates: thousands of calls, each rebuilding wild-ramified
  local structure at e=13, no precomputed structure accepted
  (drafts/nfhilbert_speed.md). Fast design ready
  (drafts/selmer_local_rows_fast.md): idealstar/ideallog
  coordinates once per generator/candidate + Gram matrix once
  per place, local rows by F2 dot product; export shape
  unchanged, verifier recomputes from exported coords/G.
  Gates: toy t=3 three-mode identical matrix -> C7 calibration
  with legacy spot-checks -> C13 -> C19. Implement + C7 rerun
  is the next CAS job. No matrix/kerDim/sigma-rank/cond1 from
  any run is quotable.
- C13 full bnfcertify EXIT:124 (>1h deg25); C13/C19 remain
  GRH-CONDITIONAL. Quotient certify after C13 export; no
  extension, no silent flag upgrade.
- Coleman C7: S-centred exact valuation v3(F_alpha(P))=m
  resolves probe conflict (survivor centres (3^k-1)/2 converge
  to S=-1/2); closure conditional on Selmer s=1 + one named
  primitive row A(2) mod 3 != 0. Generalisation to C13/C19
  audited (drafts/coleman_gate_general_t.md): Hensel roots
  verified, but dim(Ann) does not imply a row outside
  ker(A(2) mod 3) — per-t row existence empirical until D0
  log/sigma export (plan drafts/sage_logD0_t13_t19_plan.md).
  p=7 Branch B audited and rejected as route (multi-disk,
  slice evaporates; drafts/coleman_p7_branchB_audit.md).
- Valuation-kill Lean EXIT:0. Everything uncommitted; nothing
  pushed/submitted (Jason: leave uncommitted until both walls
  finished). H2 OPEN: Branch A t in {6..18} (t<=18 F(t)<0, no
  spectral height bound; Selmer/Coleman only), Branch B
  t in {7,13,19}, small-t, pronic/assembly wiring.
```

## 2. In-place corrections (same edit)

- Line 344-351: "Lead gate BLOCKED on method... v3(c0)=0
  neither passed nor failed" -> append pointer:
  "(SUPERSEDED 13:05 update: lead gate failed at P*, S-centred
  exact valuation is the gate; see below.)"
- Line 353: "t=20 disc cofactor C70 composite unsplit (ECM
  gate..." -> append "(ECM gate retired 13:05: t20/21 closed
  by height+sweep; C70 parked.)"
- Line 379: "Q1 C7 Selmer export launched" -> append
  "(three runs failed/timed out; see 13:05 update.)"
- Line 380: "Sweep cert next" -> append "(done EXIT:0; see
  13:05 update.)"

## 3. Do-not-write

- Not "t=20/21 closed" without "modulo assembly wiring".
- Not "C7 Selmer s=1" / any kerDim, sigma rank, cond1 value.
- Not "C13/C19 Coleman done" (row existence empirical).
- Not "C13 h_K=1 unconditional" (GRH label stands).
- Do not apply 1213/1250 sheets after this one.

## Friction footer
- Trouble: three unapplied STATUS sheets stacked in one hour,
  each stale on arrival; STATUS body sentences (lead gate,
  ECM gate) contradicted appends below them.
- Rule: one apply sheet at a time — applying agent folds all
  pending sheets into the newest and marks superseded sheets
  in their header same turn; appends add SUPERSEDED pointers
  at stale body sentences in the same edit; CAS FAIL/TIMEOUT
  quoted with EXIT code + stage reached + not-computed list.
- Expected effect: STATUS never more than one sheet behind;
  no false "running/not green" claims surviving their outcome.
