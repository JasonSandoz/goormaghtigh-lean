# swarm108 — delta_class decisions update (post-t9-cert, post-scorer-3/3)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run.
Sources: `drafts/delta_certify_verdict.md`,
`drafts/swarm105_delta_supersession_fold.md`,
`drafts/swarm106_scorer_paired.py` (3/3 margins reproduced;
t10 banked log now present at
`drafts/banked_20261221_t10pairing_50874508993.log`, resolving
that script's missing-log blocker),
`drafts/swarm106_poitou_c0_pole.md`,
`drafts/swarm103_delta_routes_audit.md` (STALE re t9/t12 — do
not quote for current state), `drafts/delta_t12_certified.md`,
`drafts/delta_t11_t13_certified.md`,
`drafts/t10_quotient_certify_wrapper.py`,
`drafts/delta_r6_statement.py`, `drafts/bddf_t14_shards.py`,
`drafts/bddf_plateau_actual_t15_t16.py`,
`drafts/bddf_plateau_actual_t17_t19.py`.
This file authorises nothing and changes no cap.

## delta_paid accounting, exact

Universe: 11 GRH-conditional fields (t9–t12, t14–t18, C13=t13,
C19). Honest slack B: t9/t12=2, t11/t18=4, t10/t14=5,
t15/t17=7, t16/C13=8, C19=9; forbidden degree d=2^(B+1).
WEAK = `delta_class<=B` (rank bound only, never de-conditions
a cond2/sigma row); STRONG = `delta_class=0` (only form that
does). `delta_unit=0` everywhere and Slot V identification are
paid but pay **nothing** toward delta_class.

- **PAID STRONG: 1/11 — t9 only.** bnfcertify diag cap1800,
  run 50854840015, EXIT:0, elapsed 1050s,
  `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`,
  monitor `delta_paid=1 grh=0`. Hence `delta_class(t9)=0<=B=2`,
  GRH removed for t9 class group/units. Closes no curve/leaf
  by itself.
- **Numeric-only, delta_paid=0, grh=1, poitou_owed=1: 4/11.**
  Certified BDDF weight exceeds the explicit-formula ceiling;
  that is **not** delta paid until the Poitou gate discharges.
  - t10 (B=5): 9442 PAIRED exact-verified bad=0,
    W=32.859971 ceil=23.315356 **margin +9.544615** excl-S,
    run 50874508993 EXIT:0; swarm106 scorer reproduced.
  - t11 (B=4): 9322 records bad=0, W=33.708115
    ceil=29.930766 **margin +3.777349** excl-S,
    run 50862580735 EXIT:0 (28s slot); scorer reproduced.
  - t12 (B=2): 148992 records bad=0 (148991 scored, 1 S_fin
    dropped), W_cert_lb=44.605468 ceil=42.421617
    **margin +2.183851** incl-S_lb (W_S_lb=8.923943
    load-bearing); certified scorer. Full bnfcertify
    infeasible: diag cap600 EXIT:124 at 0.00053% Phase 1,
    ~1e8s extrapolated — **no cap-escalation decision owed,
    do not re-staff**.
  - C13 (B=8): 9778 records bad=0, W=35.557513
    ceil=26.910153 **margin +8.647360** excl-S,
    run 50863239138 EXIT:0 (62s slot); scorer reproduced.
  Scorer reproducibility is now 4/4 numeric fields (t12
  REDUCED certified scorer + swarm106 PAIRED 3/3). All four
  margins >1, so all survive even the a=0 real-split fallback
  ceiling (swarm106: gap 1-I_r in (0,1)) — margin arithmetic
  only, delta_paid unchanged.
- **Fully OPEN, delta_paid=0, grh=1: 6/11 — t14, t15, t16,
  t17, t18, C19.** No numeric close on record for any of them.
- Already unconditional before this lane, not counted above,
  do not re-staff: t4, t5, C7, t6, t8 (bnfcertify=1).

Never quote a bare `delta_paid` count: quote field + state
(paid-strong / numeric-only / open) + margin +
`poitou_owed=1 delta_paid=0` for every numeric-only field.

## The gate that blocks the 4 numeric fields (no Jason decision)

One Poitou explicit-formula gate blocks t10/t11/t12/C13
collectively. swarm106 reduced debts 1–2 (constants c0=r1=1,
pole=4∫f, unconditional zero discard, no GRH field) to a
four-item primary-source fetch — (i) BDDF eq.(3) verbatim,
(ii) BDDF eqs.(18)–(20) f-hypotheses, (iii) Miller Acta
Arith. 164 (2014) §§4–5, (iv) Hughes 2612.01388 Lemma —
plus the real-split pin (ordinary=narrow at r1=1; Cl_S
version needs its own pin). Untouched debts: (3)
quotient/H_known accounting (load-bearing for t12's W_S_lb;
t10/t11/C13 excl-S margins do not hinge on it), (4)
class-field step (no degree-d unramified extension =>
delta_class<=B), (5) Lean consumption/compression of
witnesses (t12 alone 148991; transcription is not the plan).
Cost: paper/Lean lane time, zero machine cap, **no Jason
decision** — this is the critical path for 4 fields at once
and outranks every slot below. Until it lands GRH labels stay
whole however large the margins.

## Live routes for the 6 open fields, priced

1. **t14 BDDF pairing shards — ready, cheapest open field.**
   Generator + 32 GP shards emitted (`bddf_t14_shards.py`,
   B0=5,000,000). Actual-envelope pricing: excl-S margin
   **-0.0706**, incl-S-odd **+2.9419**, rho_needed=0.9403,
   ceiling 45.967 at A=B_taper=32.5. S gain is load-bearing
   (unlike t10/t11/C13), so Poitou debt 3 is on t14's
   critical path even if the slot succeeds. Priced ~400s/
   shard (t12's measured 37ms/principal, ~11k candidates/
   shard) inside **frozen cap900/shard**, GHA-parallel x32.
   Default: **proceed under frozen caps — no new Jason cap
   decision**; a Jason decision is owed only for cap>900,
   B0>5e6, or a re-shard campaign after a shortfall. Failure
   reading pre-registered: margin<=0 at rho~1 kills plateau
   at B0=5e6 for t14, no silent B0 raise.
2. **t15/t16 BDDF — price actual before any slot.** No pairing
   generator yet. Density pricing (t15 B0=2.83e5, t16
   B0=2.51e6, A=B_taper=32.5 grid edge) was 6–300x optimistic
   at t9/t12 and must not be quoted as a slot price; actual-
   envelope scripts default B0=3e6 (t15) / 6e6 (t16). Default:
   **actual W/margin/rho_needed measurement first** (main-
   dispatched, frozen caps), then shard pricing in t14 shape.
   No Jason decision until a priced slot exists; then only
   for cap/B0 beyond frozen. Do not conflate with the
   separate t15 N-ceiling (cond2, not delta) Jason item.
3. **t17/t18/C19 BDDF — no priced live slot.** Density B0
   ~1.6e7 / 3.6e8 / 6.0e8 is astronomically optimistic;
   B0=1e6 actual runs only measure margin/slope and
   extrapolate a crossing (labelled). rd=149.03/160.12/
   171.25, the largest fields. Default: **defer**; at most a
   slope measurement under frozen caps. Any large-B0 shard
   campaign here is a named Jason decision with the
   extrapolated crossing and shard count priced first —
   never staffed on density numbers. Realistic closers for
   these three today: Poitou gate + a t14-style campaign if
   slope pricing supports it, a genuinely new method, or R6.
4. **Certify (STRONG) at open fields — dead as priced.**
   t12 diag cap600 expiry (above) kills cap escalation at
   deg>=23 by extrapolation; t14–t18/C19 have no certify
   slot without per-field diag pricing + Jason cap decision,
   and size/shave (not B order) binds. Default: **do not
   staff**. Paper routes 3b/3c (Louboutin/Odlyzko) are filed
   kills, worse at larger rd — do not re-staff anywhere.
   Route A, immunity, R1 literature, all R5 routes: dead
   (swarm103, still correct on these).

## Jason decisions: owed, not owed, defaults if silent

Standing defaults on record (2026-12-21 08:15 PST):
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`. Post-t9 reading:

- **D1 t9 diag cap1800: DONE** (cert=1). Remove from every
  status/decision list. No default needed.
- **D2 t10 quotient certify cap900: formally owed, default
  DEFER/KILL — do not run on silence.** Wrapper is
  fail-closed (`T10_QUOTIENT_AUTHORIZED=1` required, cap is
  a constant, no override). Price if authorised: one GHA
  slot, GP cap900 (inner_timeout 1000, timeout_minutes 45),
  deg 19, clgp trivial, fu=9. Upside is narrow: STRONG
  `delta_class(t10)=0` at t10 alone (class half; with
  delta_unit=0 de-conditions t10's cond2 ambient), closing
  no leaf. It no longer buys the WEAK bound — t10 numeric
  margin +9.544615 (scorer-reproduced) already awaits only
  the Poitou gate shared with t11/t12/C13. Cliff evidence
  against: quotient expired t9 @900 and C13 @3600, full t10
  certify EXIT:124 @900 already recorded. Pre-registered
  readings if run: cert=1 => STRONG t10 only; cert=0 =>
  STOP-and-rederive, no rerun; EXIT:124 => quotient dead at
  deg>=19, and cap>900 is a fresh named decision priced
  only if Phase-1 fraction >50% (quotient mode may print no
  fraction, i.e. not priceable). Recommendation to Jason:
  kill D2 unless STRONG-at-t10 specifically gates a leaf
  that WEAK-via-Poitou cannot; spend the slot on t14 shards
  / Poitou instead.
- **D3 R6 labelled GRH fallback: not yet owed, default
  DEFER (standing default 2).** Trigger re-read post-t9:
  Poitou-gate failure, delta-exhaustion at t17/t18/C19, or
  pre-R3 spend — **not** numeric failure (4 fields now await
  only the gate). Price: zero machine cost; the cost is the
  unconditional claim for every field invoked. Minimal
  surface only, per field: WEAK `delta_class<=B_t` for rank
  rows, STRONG `delta_class=0` for sigma/cond2 rows, never
  bare "assume GRH". Caveat: `delta_r6_statement.py` is
  stale — its field list still includes t9 (now paid) and
  asserts delta_paid=0 globally; it must be regenerated
  excluding t9 (and re-labelled for the 4 numeric fields,
  still conditional until Poitou) before any R6 surface is
  quoted. LTS submission of a conditional leaf needs
  separate Jason approval beyond invoking R6.
- **D4 Tier-1 external certificate: not yet owed.** Only
  when a leaf is otherwise proved. Default: defer.
- **New-cap decisions (the only other Jason delta items):**
  t14 cap>900 or B0>5e6; any t15/t16 slot beyond frozen caps
  once priced; any t17/t18/C19 large-B0 campaign; any
  certify slot at deg>=19 beyond D2 as priced. Default on
  silence for all: **do not run** — caps frozen.
- Not delta, do not bundle: t15 N ceiling, R3 spend
  (default 5:hold-R3), mem gate (default 4:B+D).

## Cheapest next artefacts (no Jason decision needed)

1. Poitou primary fetch (i)–(iv) + real-split pin as cited
   statements — unblocks 4 fields, paper lane only.
2. t14 32-shard dispatch at frozen cap900 (main), scored by
   exact verifier + W_S + ceiling, S-inclusion labelled.
3. t15/t16 actual-envelope margin RESULTs to price (or kill)
   their shard campaigns; t17/t18/C19 slope only.
Do not staff: t9 anything (paid), t12 certify escalation,
3b/3c, same-cap reruns, D2 without explicit Jason yes.

RESULT swarm108_delta_decisions_update delta_paid_strong=1/11_t9 numeric_only=4_t10+9.544615,t11+3.777349,t12+2.183851,C13+8.647360_scorer4/4 open=6_t14,t15,t16,t17,t18,C19 poitou_gate=blocks4_no_Jason t14=32shards_cap900_ready_inclS+2.9419_exclS-0.0706 t15t16=price_actual_first t17t18C19=no_priced_slot D1=done D2_t10_quotient_cap900=default_defer_kill D3_R6=deferred_trigger_poitou_failure_or_preR3 D4=not_owed
EXIT:0

## Friction footer

- Trouble: three delta states (paid-strong / numeric-only /
  open) plus stale artefacts (swarm103 audit, R6 generator
  still listing t9, scorer/Poitou headers pre-t9) keep
  re-asking settled questions — D1 was still quotable as
  owed after cert=1 landed. Rule: every cert/numeric RESULT
  lands with a same-turn supersession line in the latest
  decisions sheet, and any generator whose field list a
  RESULT changes is regenerated or banner-marked stale in
  the same turn.
- Trouble: D2's rationale silently expired when t10's WEAK
  numeric gate closed (+9.54), but the decision stayed on
  the owed list at its old value. Rule: when a field's state
  changes, re-price every pending decision naming that field
  in the same fold; a decision whose upside shrank gets a
  new default, not just a footnote.
- Trouble: density B0 numbers (t15 2.83e5 … C19 6.0e8) sit in
  script headers next to actual-envelope defaults and read
  as slot prices; density was 6–300x optimistic at t9/t12.
  Rule: quote only actual W/margin/rho_needed at stated
  (B0, A, B_taper, S-inclusion); density B0 always labelled
  "density, not a price".
- Measure: next delta artefact is a Poitou fetch RESULT, a
  t14 shard margin, or a t15/t16 actual-margin RESULT;
  D2 answered or explicitly killed; 0 further delta decision
  sheets until one of those lands.
