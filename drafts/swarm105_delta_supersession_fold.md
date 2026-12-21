# swarm105 — delta supersession fold (stale-accounting correction)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Sources: `drafts/delta_certify_verdict.md`,
`drafts/delta_t12_certified.md`, `drafts/delta_t11_t13_certified.md`,
`drafts/swarm98_delta_t10_alpha_verify.md`,
`drafts/swarm104_paper3b_odlyzko_t9.md`,
`drafts/swarm103_delta_routes_audit.md` (STALE re t9 — see below),
plus statement shape in `drafts/bddf_poitou_lemma.lean` and scorer
header `drafts/bddf_certified_scorer.py`.

## What is stale, and what supersedes it

1. **swarm103 `delta_paid=0`, "t9 live, D1 owed" — SUPERSEDED.**
   `delta_certify_verdict.md`: t9 diag cap1800 run 50854840015,
   EXIT:0, `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`,
   monitor `delta_paid=1 grh=0`. Hence **bnfcertify=1 at t9,
   delta_class(t9)=0 <= B=2, GRH removed for t9 class group/units.**
   This is STRONG (delta=0), not merely WEAK. Quote the verdict,
   never swarm103, for t9. swarm104 confirms and files 3b/3c
   (Louboutin analytic-index / Odlyzko-degree) as cited kills at t9,
   moot as live work there.
2. **swarm103 "t12 has no live route except R6/new method" —
   SUPERSEDED numerically.** `delta_t12_certified.md`: 16 BDDF shards
   p<=2e6, 148992 records exact-verified bad=0,
   `W_cert_lb=44.605468 ceil=42.421617 margin=+2.183851
   closes_numeric=1 poitou_owed=1 delta_paid=0 grh=1`.
   Full t12 bnfcertify remains infeasible (diag cap600 EXIT:124 at
   0.00053% Phase 1, ~1e8 s extrapolated) — do not re-staff cap
   escalation; BDDF is the t12 path.
3. **swarm103 "t11/t14–t18/C13/C19: no certify slot" — partly
   superseded.** BDDF numeric gate now also closes excl-S at t10,
   t11, C13 (below). t14–t18/C19: no numeric close on record in
   the sources read; swarm103's "unbounded, GRH retained" stands
   for those fields.
4. **Scorer/Poitou headers saying "delta_class<=2 OPEN for both
   t9/t12"** (`bddf_certified_scorer.py`) are stale re t9 for the
   same reason as (1); still correct re t12.

## Per-field delta table (t9–t18, C13, C19)

Honest slack B (design §0 via swarm103): t9/t12=2, t11/t18=4,
t10/t14=5, t15/t17=7, t16/C13=8, C19=9. Forbidden degree
d=2^(B+1). "Numeric closes" = certified BDDF weight exceeds
explicit-formula ceiling; it is **not** delta paid until the
Poitou gate below is discharged. WEAK (delta<=B, B>0) never
de-conditions a cond2 row; only STRONG delta=0 does.
Note t13 = C13 (n=25); there is no separate t13 row.

| field | B | d | status | evidence |
|---|---|---|---|---|
| t9 | 2 | 8 | **PAID, STRONG delta_class=0, grh=0** | bnfcertify cert=1, run 50854840015, EXIT:0, clgp=2 fu=8; monitor delta_paid=1 |
| t10 | 5 | 64 | numeric closes excl-S, delta_paid=0, grh=1 | swarm98: 9442 PAIRED exact-verified bad=0, W=32.859971 ceil=23.315356 margin=+9.544615, run 50874508993 EXIT:0 |
| t11 | 4 | 32 | numeric closes excl-S, delta_paid=0, grh=1 | delta_t11_t13: 9322 records bad=0, W=33.708115 ceil=29.930766 margin=+3.777349, run 50862580735 EXIT:0 |
| t12 | 2 | 8 | numeric closes incl-S_lb, delta_paid=0, grh=1 | delta_t12: 148992 records bad=0 (148991 scored, 1 in S_fin dropped), W_cert_lb=44.605468 ceil=42.421617 margin=+2.183851; bnfcertify infeasible |
| C13 (=t13) | 8 | 512 | numeric closes excl-S, delta_paid=0, grh=1 | delta_t11_t13: 9778 records bad=0, W=35.557513 ceil=26.910153 margin=+8.647360, run 50863239138 EXIT:0 |
| t14 | 5 | 64 | OPEN, no numeric close on record, grh=1 | swarm103 unbounded; no BDDF score in sources read |
| t15 | 7 | 256 | OPEN, grh=1 | as t14 (t15 N-ceiling is a separate non-delta Jason item) |
| t16 | 8 | 512 | OPEN, grh=1 | as t14 |
| t17 | 7 | 256 | OPEN, grh=1 | as t14 |
| t18 | 4 | 32 | OPEN, grh=1 | as t14 |
| C19 | 9 | 1024 | OPEN, grh=1 | as t14; rd=171.3, largest field |

Totals: **delta_paid = 1 field (t9, STRONG). Numeric-only closes:
4 fields (t10, t11, t12, C13), all delta_paid=0. Fully open:
6 fields (t14, t15, t16, t17, t18, C19).** Already unconditional
before this lane (do not re-staff): t4, t5, C7, t6, t8.
`delta_unit=0` everywhere and Slot V identification remain paid
but pay nothing toward delta_class (swarm103, still correct).

## Poitou formula gate — exact statement owed

This single gate blocks all four numeric closes. As isolated in
`drafts/bddf_poitou_lemma.lean` (`PoitouCeiling`, statement only,
no instance constructed, absent from Mathlib at pin), what is
owed is a discharge — formalisation or one isolated named
analytic lemma — of, for signature (1, t-1), n=2t-1, r1=1,
d=2^(B+1), f an autocorrelation test function (f(0)=1, compact
support, fhat>=0), and L a putative unramified (Z/2)^(B+1)
extension of K in which every certified prime ideal splits:

```
W = sum_{split p} sum_{m>=1} 4 log Q/(Q^m+1) * f(m log Q)     (Q = Np)
  <= log|D_K| - n(gamma + log 4pi) - c0
     + integral_0^inf (1-f(x)) H(x) dx + pole/d,
     H(x) = n/sinh x + r1/(1+cosh x)
```

with these exact debts, none dischargeable by the numeric sheets:

- **Constants pinned from primary source**: c0/archTerm
  (= n(gamma+log4pi)+c0 in the Lean structure), pole term, and
  every normalisation transcribed for signature (1,t-1) — the
  Hughes 2612.01388 value is for signature (2,11) and does not
  transfer unchecked. Scorer ceiling used
  `log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + 4 int f/d`;
  the `-r1` vs `-c0` and `4 int f/d` vs `pole/d` identifications
  must be proved to match the cited formula, not assumed.
- **Unconditional zero contribution**: nontrivial-zero terms
  discarded via nonnegativity of the test-function transform on
  the strip, with no GRH hypothesis in the type. BDF08 itself is
  GRH-conditional (small generators) — quoting it as unconditional
  is a labelling error; the route is Miller/Hughes applied to L.
- **Quotient/H_known accounting**: G_S and the putative-L
  splitting argument pinned (S classes vanish in Cl_S, so S
  ideals split in L — load-bearing for t12's W_S_lb=8.923943;
  t10/t11/C13 margins are excl-S and do not hinge on this).
- **Class-field step**: no degree-d unramified extension
  => delta_class <= B, plus factor-base 2-rank already in
  kerDimUpper (odd-order factor base contributes zero).
- **Lean consumption of certificates**: prime-reduction witnesses
  ([p]=0 in Cl_true, a fortiori in G_S+2Cl_S, via exact alpha)
  aggregated/compressed — t12 alone has 148991 witnesses;
  transcription is not the plan. Certified scorer still lacks
  the PAIRED extension (t9/t12 REDUCED only), so t10/t11/C13
  margins are not yet scorer RESULTs.

Until all five land: delta_paid stays 0 at t10/t11/t12/C13 and
GRH labels stay whole, however large the margins.

## Jason decisions actually remaining

- **D1 t9 diag cap1800: DONE, no longer owed** (cert=1 above).
  Remove from every status list.
- **D2 t10 quotient certify cap900: still formally owed, value
  now much lower.** It was the cheapest STRONG test; t10's WEAK
  numeric gate now closes with margin +9.54, so D2 would only
  buy STRONG delta=0 at t10 alone (de-conditioning its cond2
  ambient), against cliff evidence (quotient expired C13 @3600,
  t9 @900). Recommendation to put to Jason: defer/kill D2 unless
  STRONG-at-t10 specifically gates a leaf; do not run on the old
  rationale. Any cap >900 remains a further named decision.
- **D3 R6 labelled GRH fallback: not yet owed** (deferred by
  standing defaults; trigger = delta-exhaustion or pre-R3).
  Note exhaustion has receded: 4 fields now await only the
  Poitou gate, so R6's trigger should be re-read as Poitou-gate
  failure, not numeric failure.
- **D4 Tier-1 external certificate: not yet owed** (only when a
  leaf is otherwise proved).
- **No cap decision owed for t12** (bnfcertify infeasible, BDDF
  numeric done) and **none for t11/C13** (numeric done excl-S).
  t14–t18/C19 pairing runs are same-shape BDDF slots; whether
  they need a Jason cap decision depends on slot caps, not on
  delta theory — main to price, not assumed here.
- Not delta, do not conflate: t15 N ceiling, R3 spend.

## Cheapest next artefact

**Certified-scorer PAIRED extension** (light, no GHA/CAS/Lean,
no Jason decision): extend `drafts/bddf_certified_scorer.py`
beyond t9/t12 REDUCED to reproduce, from banked logs, the
t10/t11/C13 W_paired and margins above as scorer RESULTs with
mutation controls (double-count S, unverified alpha, dedupe).
This converts three hand-scored margins into one reproducible
gate and is a prerequisite for Lean consumption. In parallel
(light paper lane): pin c0/pole normalisation for signature
(1,t-1) from the primary Miller/Hughes source — the first
Poitou-gate debt — as a cited statement, not a formalisation.
Do not staff: t9 anything (paid), 3b/3c anywhere (filed kills,
worse at larger rd), t12 certify escalation, same-cap reruns.

RESULT swarm105_delta_supersession_fold t9=paid_strong_delta0 delta_paid_fields=1 numeric_only=t10,t11,t12,C13 open=t14,t15,t16,t17,t18,C19 poitou_gate=owed_all_numeric D1=done D2=t10_quotient_cap900_owed_low_value D3_R6=deferred next=scorer_paired_extension
EXIT:0

## Friction footer

- Trouble: swarm103 (`delta_paid=0`, D1 owed, t12 no route) was
  still the quotable audit after t9 cert=1 and four BDDF numeric
  closes landed; each new sheet corrected its own field but no
  sheet folded the whole table, so status kept re-asking settled
  questions. Rule: every cert/numeric RESULT lands with a
  one-line supersession in the latest audit same turn; quote
  per-field table + date, never a bare `delta_paid` count.
- Trouble: "numeric closes" vs "delta_paid" vs "STRONG" are
  three different states now coexisting across fields, and
  briefs collapse them. Rule: always quote field + state
  (paid-strong / numeric-only / open) + margin; a margin is
  never quoted without `poitou_owed=1 delta_paid=0` until the
  gate discharges.
- Measure: next delta artefact is scorer PAIRED extension
  reproducing t10/t11/C13 margins from banked logs; D2 answered
  or explicitly killed; 0 further delta audit sheets until one
  of those lands.
