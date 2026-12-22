# swarm121 t17-iso — audit of iso evidence/gap (span 5/5 crack30; kerDimUpper=7/isoUsed=2 owed)

Scope: light audit of drafts only. No Lean/GHA/git/dispatch/cap raise.
Caps frozen. This file only.

## Verdict

t17 iso is **not discharged** and is the sole blocker between the
crack30 span result and any quotable t17 cond2/enlarged-Γ claim.
Quote **`kerDimUpper=7`, never bare `kerDim=5`**. Route A is
genuinely closed; the exact next step is one pre-priced Route B GHA
slot, gated on the Jason/main exact-test cap **120→400** decision
(still owed; defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` do not
name it). Nothing in swarm119/120 drafts records a Route B run,
`routeb_discharged`, or `isoUsed=0` at t17 — no drift since swarm118.

## Evidence chain (what is actually proved)

1. **Iso debt origin.** t17 Selmer export: `rank=26 kerDim=5
   sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=2 depUsed=0 GRH=1`
   (`pari_20261219_t17_selmer_fast1.log:143`, via
   `drafts/iso_routeA_t16t17_plan.md` §1). Both iso rows at v=2
   only: true certified span 14/16, iso-completed to 16; pool
   35/35, norm test set [-1,2,5], constraint rank 3/3. Iso rows
   are ALGEBRAIC-B2a (maximal-isotropic completion, not proved in
   Im δ₂, never witnesses — `drafts/iso_row_replacement_plan.md` §0).
   Dropping them: `kerDimUpper=kerDim+isoUsed=7` vs threshold 14,
   slack ≥7 — threshold consumers were never blocked; exactness
   consumers (cond2 vacuity, saturation, parity) are.
2. **Span 5/5 is computed-kernel only.** crack30 (EXIT:0, 159.7s):
   two x4=1 hits — deg8 u=[1,-1,-2,1,2,0,-1,0,1] coords
   [1,1,1,1,0]; deg12 coords [1,0,1,1,1] — each raising known span
   4/5→5/5. Independently audited `drafts/swarm112_crack30_audit.md`
   (hits_exact=3/3, separable=3/3, mutations_break=6/6,
   coords_match=3/3, discrepancies=0) and rechecked swarm117/118.
   Caveat load-bearing: span is inside the GRH-conditional computed
   kernel bounded above by kerDimUpper=7; if true s=7, up to 2 more
   independent classes are needed post-discharge. No producer search
   raises 5/5 in present coords (swarm118 |c|=4 hedge box killed:
   7,433,216 tested, separable_hits=0).
3. **Route A closed, genuinely.** Diag GHA run 50900521298, correct
   ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT:0:
   `verdict=genuine_routeA_closed kerDim=5 kerDimUpper=7 isoUsed=2
   exactCertAccepted=0 exactTests=70 exactMs=6888 control=7/7
   reasons={'accept':7,'unit_class':63} GRH=1 closes=0`
   (`drafts/swarm116_t17_gha_audit.md`, `swarm116_t17_routeB_prep.md`).
   All 7 Hensel controls pass exact-component test; all 63 m3/m4
   Hensel-fail candidates reject `unit_class` — not a tooling bug.
   The uncertifiedIndependent signal (m3:27, m4:36) that motivated
   Route A is thereby exhausted at current bounds.
4. **Route B prep landed, not run.** swarm112 impl: exporter p=2
   m5/m6 exact-only (no Hensel), verifier m5/6-at-v=2 branch, driver
   `--run-routeb-slot` sets cap400 in-driver (no env inheritance;
   `--run-slot`/`--run-diag-slot` scrub to 120), pins repinned,
   toy/verifier/driver self-tests PASS, `cap_raised=0
   dispatch_by_author=0`. Spec consolidated
   `drafts/swarm117_t17_routeb_spec.md`; decision card
   `drafts/swarm116_cap400_decision_card.md` §1 (C19 cap400 separate,
   yes to one ≠ yes to other).

## Gap (exact)

- 2 true certified v=2 rows owed: span 14/16 → 16/16.
- Until discharged: no quotable t17 cond2 row from span 5/5;
  enlarged-Γ cond2 vacuity (π₂=im σ, 32=32) only potential;
  `drafts/swarm112_t17_cond2_spec.md` emit_authorised=0,
  iso_gate_shut=1. Saturation/Coleman logs/δ_class/GRH removal
  remain owed even after discharge. `GRH=1, delta_paid=0, closes=0`
  before and after, pass or kill.
- Route C (prove iso β ∈ Im δ₂) unstaffed: needs a named extra
  local condition distinguishing the isotropic lines
  (`iso_row_replacement_plan.md` §2); none on record.

## Exact next discharge step + evidence needed

**Decision first (Jason/main, one line):** approve one t17 Route B
GHA slot at exact cap400, all other caps frozen, kill on
`routeb_exhausted_lt2` only — yes/no. Precondition met ≠ authorised.

**Dispatch (main only, after yes + commit/push of head):**

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-routeb-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

Pool order load-bearing: baseline 70 (63 Hensel-fail + 7 controls),
then m5 (972 tried, Bnd1) before m6 (2916), stop at 16/16. Do not
re-run `--run-diag-slot` (diag semantics describe pre-Route-B pin).
Caps: exact 400 (the decision); frozen toy120/exporter900/
verifier300/inner1500s/timeout60min. Pricing: cap400 leaves 330 for
m5+m6; m5 arrivals ≈62–114 exhausts, m6 ≈187–342 partial-or-full —
cap400 is not a bound; projected exact ≈104s at k=3 (diag mean
98ms/test), ≪ exporter900. Cap120 fallback truncates inside m5,
proves nothing — do not dispatch as substitute.

**Acceptance evidence (`routeb_discharged` only, from slot.log on
correct ref — wrong ref = vacuous, discard):** final
`RESULT … finding=routeb_discharged ok=1 …` **and** `EXIT:0`
(missing RESULT = failure even at EXIT:0); `isoUsed=0`,
`kerDimUpper=kerDim`, `gate=PASS_threshold` (not `_iso_upper`);
v=2 span 16/16 certified, `exactCertAccepted≥1` quoted (≥2 owed
rows); `exactTests≤400`, exactCap token 400, exactDiag lines =
exactTests, `controls=7/7`; verifier PASS 0 errors, no
ALGEBRAIC-B2a, fresh JSON with no iso keys/witnesses. On discharge:
pin re-export sha256 in cond2-spec successor, then staff its
generator slot; if kerDim≠5 or coords moved, cond2 pins void —
stop, re-spec dated, never edit pins to fit.

**Kill:** only `finding=routeb_exhausted_lt2` with capHit=0,
exactErrors=0, controls=7/7, m5=972+m6=2916 fully tried, <2 accepts
→ accept isoUsed=2/kerDimUpper=7, cond2 unstaffed, t17
deprioritised, stop producer spend. Non-kill non-acceptance:
`routeb_truncated_cap` (proves nothing), `routeb_partial1`
(isoUsed=1, upper 6; re-price, no auto tranche),
`routeb_incomplete` (finding, not evidence). Cap>400/bounds/m>6/
second tranche/C19 cap400: each a fresh priced ask.

RESULT swarm121_t17_iso span_computed_kernel=5/5_crack30_audited isoUsed=2 kerDim=5 kerDimUpper=7_quote_upper v2_span_true=14/16 owed_rows=2 routeA=genuine_closed_run50900521298_exactCertAccepted0of70_control7of7 routeB=prep_landed_not_run next=one_gha_routeb_slot_m5_then_m6 decision_owed=exact_cap120to400_jason_main acceptance=routeb_discharged_only_RESULT_plus_EXIT0_correct_ref kill=routeb_exhausted_lt2_only drift_since_swarm118=none GRH=1 delta_paid=0 closes=0 dispatched=0 EXIT:0

## Friction footer

- Trouble: this is the fourth-plus consolidation of the same gate
  (swarm112 iso_next → swarm116 prep/decision card → swarm117 spec →
  swarm118 gap → here); each lane re-derives because briefs name the
  slice, not the decision card. The gate has not moved since the
  diag run — only the span premise around it changed (4/5→5/5).
- Rule: briefs for a gated slice must name the decision card/spec
  and state "audit for drift only; do not re-price"; a no-drift
  audit should be a short RESULT + pointer, and main should either
  put the one-line cap400 ask to Jason or explicitly park t17 so
  lanes stop re-auditing a frozen gate.
- Expected effect: swarm slots go to unpriced work; t17 iso stops
  consuming a lane per round while awaiting a single yes/no.
