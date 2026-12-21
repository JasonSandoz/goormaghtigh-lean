# swarm93 3/10 — delta_class remaining after t9=0

Scope ONLY this file. Sources: `STATUS.md` head (09:11 fold, pre-t9-cert),
`drafts/delta_certify_verdict.md`, `drafts/design_delta_class_fix.md`,
`drafts/swarm86_delta_all.md`, `drafts/swarm89_delta_bddf.md`,
`drafts/swarm90_jason_bundle.md`, `drafts/swarm92_phase2.md`,
`drafts/swarm92_t12shards.md`, `drafts/bddf_t12_production.py` header.
NO Lean/git/heavy/dispatch.

## Settled input

- **t9 paid STRONG:** run 50854840015, cap1800, EXIT:0,
  `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`;
  `delta_class(t9)=0 <= B=2`, GRH removed at t9 only. Closes no
  curve/leaf alone (cond1=0 enlarged-Γ, Coleman, assembly owed).
  STATUS 09:11 head predates this; verdict sheet supersedes it here.
- Everywhere below: `delta_unit=0`, Slot V `s=0` identification complete
  (pays nothing), computed clgp trivial, **delta_class unbounded,
  GRH-conditional, delta_paid=0**. Honest slack
  `B = (t-3) - kerDimUpper` (design table; kerDim-based B overquotes
  t17/C19 — do not use). No t13 field (C13 is Branch B).
- Ceiling on any WEAK win: `delta_class<=B (B>0)` closes only the
  rank-bound leaf provisionally (B1/B2a injection owed); it never
  de-conditions cond2/sigma. Only `delta_class=0` (certify-class) does.

## Per-curve status

| curve | B | delta_class | certify feasible? | BDDF feasible? |
|---|---:|---|---|---|
| t12 | **2** | open, tightest remaining | **No.** full EXIT:124 @900; diag cap600 (50854910017) Phase 1 5044021/943925415577302 = 0.00053%, bound 9.44e14, ~1e8 s extrapolated. No cap escalation. | **Only live production.** B0=2e6 priced (crossing B0_opt=7.89e5, est. margin ~2.4, density W — not proof). Shards 1–15 landed EXIT:0 `delta_paid=0 grh=1`, union (125000,2e6]; **shard 0 (0,125000] missing**, S_fin 1677323 unexcluded in .gp, alpha witnesses unverified, certified W vs ceiling not yet summed. |
| t11 | 4 | open | No evidence: full EXIT:124 @900, deg21/log10\|d\|=40.43. No diag pricing; t9 success prices nothing at deg≥19 (10–15 orders in \|d\|). | Pricing-script only (`bddf_all_exact.py` t9–19 ceiling exact, W density/rho scenarios unproved, certified=0). No production bundle, no landed BDDF RESULT. Feasibility unclaimed until priced + witnesses. |
| t18 | 4 | open | Never attempted, deg35/77.16 — past cliff on size alone. No slot without diag pricing + Jason cap. | As t11: ceiling pricing only, no bundle/RESULT. |
| t10 | 5 | open | Full EXIT:124 @900; **quotient `bnfcertify(bnf,1)` unattempted** — the one remaining certify option (STRONG class half; with delta_unit=0 gives delta_class=0). Priced cheap optionality, not expected win: quotient expired C13 @3600, t9 @900. | Pricing only, as t11. Quotient dominates BDDF here if Jason spends a slot. |
| t14 | 5 | open | Never attempted, deg27/55.76. No slot w/o diag pricing + Jason cap. | Pricing only. |
| t15 | 7 | open | Never attempted, deg29/60.06. Ditto. (t15 cond2 EXIT:4/N ceiling is a separate Jason item, not delta.) | Pricing only. |
| t17 | 7 | open | Never attempted, deg33/71.72. Ditto. | Pricing only. |
| t16 | 8 | open | Never attempted, deg31/66.34. Ditto. | Pricing only. |
| C13 | 8 | open (Branch B) | **No.** full+quotient EXIT:124 @3600, deg25/45.71. Rerun (old R4e naming) retired, not authorised. GS slot EXIT:124 @600 undecided, shave needed 1, Route 5 largely dead. | Ceiling script covers C13 export; no bundle/RESULT/witnesses. Unclaimed. |
| C19 | 9 | open (Branch B) | Never attempted, deg37/82.64, root disc 171.25 — largest field. No slot w/o diag pricing + Jason cap; none recommended on current pricing. | Ceiling script covers C19 export; no bundle/RESULT. Unclaimed. |

FB-doubling STABLE at t9/t12 and Slot V everywhere are evidence/
identification only (`delta_paid=0 evidence_only=1`), never a bound.
Route A (reciprocity shave) and immunity R3 dead; R2 Slot V pays
nothing; R6 conditional fallback deferred (defaults).

## Jason decisions owed (delta only)

1. **D2/R4d — t10 quotient certify:** cap900 now / after BDDF-t12
   aggregation / refuse (swarm90 §1). Cap >900 needs a new Jason
   decision, priced only if expiry log shows Phase-1 fraction >50%.
   This is the sole live certify decision; D1 (t9 cap1800) is spent
   and must not be re-asked.
2. **No other certify cap is priced or recommended** (t11/t12/t14–t18,
   C13 rerun, C19): any such slot first needs per-field diag pricing
   and a Jason-named cap. Silence = no slot; caps never auto-escalate.
3. **D3/R6 — GRH-conditional fallback leaf:** deferred by defaults;
   triggers only at delta-exhaustion (certify/BDDF routes dead) or
   pre-R3. Not owed now, but it is the terminal decision if BDDF
   fails at t12 and no new method lands — every field above stays
   GRH-labelled until then.
4. **D4 — Tier-1 external-computation certificate as submission
   basis:** only when a leaf is otherwise closed; not owed now.

Not Jason's: t12 BDDF completion under already-priced B0=2e6
(shard 0 accounting/dispatch by main, drop/justify 1677323, exact
alpha-witness verification, certified-W > ceiling aggregation with
RESULT+EXIT acceptance) — that artefact, not another pricing sheet,
is the next delta gate. BDDF bundles for other fields need pricing
first; staffing them is main's sequencing once t12 verdict lands
(success template vs kill).

FOLD: after t9 delta_class=0 (50854840015 cert=1), remaining delta
debt = C13 B=8, C19 B=9, t10 B=5, t11 B=4, t12 B=2 (tightest),
t14 B=5, t15 B=7, t16 B=8, t17 B=7, t18 B=4 — all unbounded/
GRH/delta_paid=0, delta_unit=0, Slot V s=0 pays nothing; certify
dead/infeasible everywhere except unattempted t10 quotient (Jason
D2 cap900 decision, sole live certify ask); BDDF production live
only at t12 (shards 1–15 landed, shard 0 + witnesses + certified
W>ceiling owed, WEAK ceiling whole), all other fields BDDF
pricing-only with feasibility unclaimed; D3/R6 fallback and D4
Tier-1 basis deferred/not-yet-owed; no cap silently extended.
