# swarm130 delta-summary — δ_class state t9–t18/C19, measured vs estimated

Date: 2026-12-22. Synthesis only; no CAS/GHA/Lean/git run.
Sources: `drafts/finish_delta.md`, `delta_t11_t13_certified.md`,
`delta_t12_certified.md`, `delta_certify_verdict.md`,
`banked_20261221_bddf_t14_verify_all32_result_lines.log`,
`swarm127_delta_ws_t15.md`, `swarm128_delta_ws_t16.md`,
`swarm128_delta_t15_envelope.md`, `swarm129_delta_t15_pairing.md`,
`swarm129_delta_t16_envelope.md`, `swarm129_delta_ws_t17.md`,
`swarm129_delta_ws_t18_c19.md`. Newer RESULT wins over older sheets.

## Headline

δ = δ_class + δ_unit. **δ_unit = 0 everywhere** (φ Legendre rank = t,
EXIT:0, t9–t18/C13/C19) — unit half done, do not re-staff.
**δ_class paid STRONG at t9 only (1/11 slices in scope).**
Everywhere else `delta_paid=0, poitou_owed=1, grh=1, closes=0`,
however good the numeric margin. A positive BDDF/Poitou margin is
WEAK (`δ_class ≤ B`, rank-bound only, provisional on B1/B2a bridge);
it never de-conditions a cond2 row and never removes GRH by itself.
Only STRONG (certify=1 / quotient certify + δ_unit=0 + Slot V,
δ_class=0) feeds σ/Stoll.

Slack B = (t−3) − kerDimUpper (headroom, not progress):
t9/t12 B=2, t11/t18 B=4, t10/t14 B=5, t15/t17 B=7, t16/C13 B=8,
C19 B=9. (d = 2^(B+1) in scorer rows: t12 B=2/d=8, t15 B=7/d=256, t16 B=8/d=512.)

## Measured vs estimated, per slice

"Measured" = banked RESULT with verified records or a run envelope.
"Est" = anchor/density extrapolation ±1.5, never quotable as measured.
Envelope W is an upper bound (every ideal norm ≤ B0 as if certified
split); pairing W is certified witnesses. They are not interchangeable.

| slice | B/d | state | margin (basis) | W_S in margin? |
|---|---|---|---|---|
| t9 | 2/8 | **PAID STRONG**: bnfcertify=1, δ_class=0, GRH removed at t9 only | n/a (certify, not margin) | n/a |
| t10 | 5/64 | measured pairing, numeric close | **+9.544615** excl-S (9442 PAIRED exact-verified bad=0, W=32.859971, ceil=23.315356, EXIT:0) | no — not needed, not computed |
| t11 | 4/32 | measured pairing, numeric close | **+3.777349** excl-S (9322 rec bad=0, W_paired=33.708115, ceil=29.930766, A=10.25/Bt=26.25) | no — not needed, not computed |
| t12 | 2/8 | measured certified scorer, numeric close | **+2.183851** incl-S-lb (148992 verified bad=0, W_cert_lb=44.605468, ceil=42.421617, A=10/Bt=21.125) | yes, lower bound (below) |
| C13 | 8/512 | measured pairing, numeric close | **+8.647360** excl-S (9778 rec bad=0, W=35.557513, ceil=26.910153, A=Bt=32.5) | no — not needed, not computed |
| t14 | 5/64 | measured pairing, numeric close | **+2.1440** incl-S-odd (348145 rec, 32/32 shards EXIT:0, W_paired=45.1027473259, ceil=45.9673, A=Bt=32.5); excl-S −0.8646, S load-bearing | yes, odd-lb (below); p=2 not folded |
| t15 | 7/256 | measured **envelope** pass; pairing priced, not run | est was −3.76±1.5 excl-S → measured **+0.1215 excl-S / +6.2100 incl-S** (density A=Bt=32.5, B0=3e6, W=47.9574, ceil=47.8360); actual-opt (58,60): **+1.1845 excl / +7.2845 incl**, rho_needed incl 0.8689 | yes, exact (below) |
| t16 | 8/512 | measured **envelope** pass incl-all-S; pairing not priced/run | est was −9.23±1.5 excl / −0.07±1.5 incl-all-S → measured density **−7.6809 excl / −0.6360 incl-odd / +1.4797 incl-all-S** (B0=6e6, W=48.0891, ceil=55.7699); actual-opt (65,60): **−6.1472 excl / +0.9222 incl-odd / +3.0407 incl-all-S**, rho_needed 0.9485. S and (at density params) p=2 load-bearing | yes, exact (below) |
| t17 | 7/256 | **est only**, envelope unmeasured | −22.15±1.5 excl / −20.38 incl-odd / **−18.27±1.5 incl-all-S** (A=Bt=32.5, B0=1e6, ceil=62.2534), rho_est 1.415, crossing est ~2.0e8. S does NOT rescue | exact W_S, est margin |
| t18 | 4/32 | **est only**, envelope unmeasured | −32.7 excl / −27.70 incl-odd / **−25.59±1.5 incl-all-S** (B0=1e6, ceil=72.8263), rho_est 1.542, crossing est ~2.2e9. No rescue | exact W_S, est margin |
| C19 | 9/1024 | **est only**, envelope unmeasured | −34.4 excl / −32.46 incl-odd / **−30.35±1.5 incl-all-S** (B0=1e6, ceil=74.5317), rho_est 1.687, crossing est ~9.4e9. No rescue | exact W_S, est margin |

Calibration lesson, measured twice: anchor intercept under-predicts
W (t15 +3.884, t16 +1.549 vs ±1.5 band; slopes ≈3.59/3.54 vs ~3.57
predicted). Est margins at t17–C19 could therefore be a few units
pessimistic — nowhere near the 18–30 needed. Do not reprice them
into optimism; only a measured envelope moves a slice.

t15 pairing lane (swarm129, priced not dispatched): rho 0.8689 needs
only p≤~5.3e5; dispatch p≤1e6, 16 shards, priced margin incl-S
+2.4861 (full 3e6 would be +6.7549, dispatch_full=0). No Jason
decision owed for that dispatch shape; caps frozen.

## W_S exact table

w(Q) = Σ_m 4·log Q/(Q^m+1)·f(m·log Q), truncated at norm ≤ B0 unless
"unrestr". W_S depends on (A, B_taper): density rows A=Bt=32.5 unless
stated. Fold W_S at measured params before quoting an incl-S margin —
blind-folding the density number at actual-opt params is an error
(t15: 6.0885→6.1000; t16: 9.1606→9.1879).

| slice | B0 | W_S(p=2) | W_S(odd S, trunc) | W_S(all S, trunc) | W_S(all, unrestr) | status |
|---|---|---|---|---|---|---|
| t10 | 1e5 pairing | — | — | — | — | not computed; excl-S margin already +9.54 |
| t11 | 1e5 pairing | — | — | — | — | not computed; excl-S +3.78 |
| t12 | scorer | — | — | **≥8.923943** (lb, A=10/Bt=21.125; 20 S ideals, huge S prime dropped, s_dropped=1) | — | lower bound only, not exact |
| C13 | 1e5 pairing | — | — | — | — | not computed; excl-S +8.65 |
| t14 | 5e6 pairing | not folded | **≥3.0085746244** (lb) | — | — | odd-lb only; p=2 fold owed if quoted incl-all-S |
| t15 | 3e6 | 2.1156800757 | 3.9727972565 (p=3: Q=3,3,81,81) | **6.0884773323** | 6.0884930098 | exact, density; actual-opt (58,60) all=6.1000125633 |
| t16 | 6e6 | 2.1156800757 | 7.0448717582 (p=3,7,101,107 trunc) | **9.1605518339** | 9.1605585525 | exact, density; actual-opt (65,60) odd=7.0694098004, w(2)=2.1185190109, all=9.1879288114 |
| t17 | 1e6 | 2.1156800757 | 1.7716783775 (p=3 trunc; huge S primes ≈0) | **3.8873584532** | 3.8873612500 | exact; fold p=2 at measured params owed (no measured params yet) |
| t18 | 1e6 | 2.1156800757 | 4.9963232648 (p=3: 4.5391546972, +179, 891571 trunc) | **7.1120033406** | 7.1120033407 | exact; same fold caveat |
| C19 | 1e6 | 2.1156800757 | 1.9388072155 (p=3 trunc 1.7716783775, +433,467,22259) | **4.0544872912** | 4.0544891322 | exact; same fold caveat |

Decomposition checks behind exact rows: Σef = n at every S prime,
disc/index sign match vs export, rest-count checks pass
(t15 rest22, t16 rest39, t17 rest13, t18 rest29, C19 rest32).
t16 in-script s_odd_ideals=18 and S_odd_gain_lb=7.0694 independently
confirm the swarm128 odd-S norm list. Note w(2)=2.1156800757 recurs
because dec2=[(n,1)] (Q=2) at every slice t15–C19 at density params;
it is not a universal constant — it moves with (A,Bt).

## What is actually closed / not

- Closed: δ_unit all slices; δ_class STRONG t9; numeric WEAK gates
  t10, t11, t12, C13, t14 (scorer/pairing margins above).
- Envelope-feasible, witnesses owed: t15 (pairing priced), t16
  (pairing unpriced; rho 0.9485 at (65,60) is a much tighter capture
  fraction than t15's 0.8689 — price before dispatching).
- Open, no live numeric route at frozen caps: t17, t18, C19
  (est margins −18/−26/−30 incl-all-S; crossings 2e8/2.2e9/9.4e9
  are Jason cap decisions, not plans). R6 defer / new method /
  orbit-divisor route carries these slices, not δ.
- Dead, do not re-staff: Route A (reciprocity shave=0, every t),
  immunity R3 (iff δ_class=0), R1/R5 literature routes,
  κ-interval/Louboutin at hard slices, certify past the cliff
  (t10–t12 EXIT:124 @900s, C13 @3600s, pre-registered no-rerun),
  Magma (no licence). Slot V identification pays nothing toward δ.

## Next gates, in order

1. **Poitou formalisation / Lean consumption** — the single gate
   converting t10/t11/t12/C13/t14 numeric margins into
   `delta_paid=1` (WEAK). Includes BDF08 journal eq3/eq16–21/Thm 5.1
   visual verification (Jason waiver-vs-fetch decision owed),
   Miller §4–5 signature, Hughes lemma verbatim, quotient/H_known
   accounting, scorer PAIRED extension (scorer still t9/t12-shaped;
   reproduce t10/t11/C13 margins from banked logs, accept on t12).
   PoitouBDDFCert Lean passed; PoitouGateAndChecker failed, fix owed.
2. **t15 pairing dispatch** as priced (p≤1e6, 16 shards, cap900,
   timeout30, R1.H2 ref, RESULT+EXIT in slot.log), then verifier +
   scorer fold at (58,60). Extension 1e6→2e6 priced +2.70 weight if
   margin < +1. Push producer script before dispatch (swarm122
   precondition); kind pin cited next to command (numpy ⇒ sage).
3. **t16 pairing pricing** (capture-fraction / cutoff / shard sheet
   like swarm129 t15) before any dispatch; rho 0.9485 leaves little
   slack for deg≥2/principal-shape losses. No B0 raise needed —
   envelope pass at frozen 6e6 moots the old 8.1e7 crossing ask.
4. **t14 p=2 fold + t12 W_S exactness** only if incl-all-S margins
   are to be quoted; current lb margins already positive, so this
   is quotability hygiene, not a gate.
5. **t17/t18/C19**: no δ slot at frozen caps. Options are Jason's:
   B0/cap raise toward est crossings (not recommended on current
   pricing), R6 GRH-conditional fallback (default defer), or wait
   on orbit-divisor/cond2 route. A measured envelope at B0=1e6 is
   cheap calibration only; expected to confirm non-rescue, gates
   nothing — run only if a lane is otherwise idle.
6. STRONG anywhere else: only via certify/quotient-certify within
   Jason-approved caps (R4b default authorised 2026-12-21);
   no silent cap growth, no rerun of pre-registered timeouts.

Jason decisions owed touching δ: Poitou journal waiver-vs-fetch;
any B0/cap raise for t17–C19 (none recommended); R6 timing
(default defer). No decision owed for t15 pairing as priced.

RESULT swarm130_delta_summary slices=t9_STRONG_paid,t10_+9.544615_exclS,t11_+3.777349_exclS,t12_+2.183851_inclSlb,C13_+8.647360_exclS,t14_+2.1440_inclSodd_lb,t15_env_+7.2845_incl_actual_pairing_priced,t16_env_+3.0407_incl_actual_pairing_unpriced,t17_est-18.27,t18_est-25.59,C19_est-30.35 WS_exact=t15_6.0884773323,t16_9.1605518339,t17_3.8873584532,t18_7.1120033406,C19_4.0544872912 WS_lb=t12_8.923943,t14odd_3.0085746244 WS_uncomputed=t10,t11,C13 delta_unit=0_all delta_paid_STRONG=1of11 poitou_owed=1 grh=1_except_t9 closes=0 dispatched=0

## Friction footer

- Trouble: δ state is scattered across ~10 sheets at different
  landed states; finish_delta.md still lists t9 among GRH fields
  (pre-certify) and queue sheets staff dead Route A. Re-deriving
  "current" cost most of this lane.
- Rule: this summary is the one δ sheet to cite until a RESULT
  lands; when one does, update the table row + RESULT line here
  same turn, and mark superseded sheets at their head.
- Trouble: W_S quoted without (A,Bt,B0,truncation) invites blind
  folds (density W_S at actual-opt params understates t15/t16 by
  ~0.01–0.03 — small here, sign-flipping at t16 density incl-odd).
- Rule: every W_S/margin quote carries params + B0 + excl/incl-S
  basis in the same line; envelope ≠ pairing ≠ est, labelled.
- Measure: next δ artefact should be Poitou consumption or the t15
  pairing RESULT — 0 further pricing/summary sheets until one lands.
