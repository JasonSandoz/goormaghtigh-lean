# Status 2026-12-19 21:50 PST — certify ladder: t6/t8 unconditional

Supersedes drafts/status_2040.md. All Selmer done (see that sheet
for kerDims); this sheet records GRH-removal progress since.

## Certify ladder results (bnfinit(g,1) then bnfcertify)

- **t6: certify=1** (clgp 1, fu 5), EXIT:0 in <1s.
  Log drafts/pari_20261219_t6_certify.log.
  t6 kerDim=3 zero-slack is now **unconditional** (δ=0 exactly,
  which zero slack required).
- **t8: certify=1** (clgp 1, fu 7), EXIT:0.
  Log drafts/pari_20261219_t8_certify.log.
  t8 kerDim=3 now **unconditional**.
- **t9, t10, t11, t12: full certify EXIT:124** at timeout 900s each.
  Logs drafts/pari_20261219_t{9,10,11,12}_certify.log contain only
  START + clgp line (t9 clgp 2 fu 8; t10 clgp 1 fu 9;
  t11 clgp 1 fu 10; t12 clgp 1 fu 11) — no stage info.
  These remain GRH-conditional. Do not silently extend caps;
  longer runs are a Jason machine-commitment decision.
- t9 quotient bnfcertify(bnf,1) launched, timeout 900s,
  log drafts/pari_20261219_t9_quotient.log (START + clgp 2 so far,
  no RESULT yet at sheet time). Quotient=1 would pay class half
  only; unit defect still owed. Missing RESULT = failure/expiry.

Unconditional curves now: C7 (ker1), t6 (ker3), t8 (ker3).
GRH-conditional: C13 ker2, C19 ker6, t9 ker4, t10 ker2, t11 ker4,
t12 ker7, t14 ker6, t15 ker5, t16 ker3, t17 ker5, t18 ker11
(t19 reuses C19). C13 full+quotient certify EXIT:124 @3600s
precedent stands; certify cliff now mapped between t8 (success)
and t9 (900s expiry).

## Remaining to close H2

1. Coleman true-annihilator assembly: Stoll cond2 halving is the
   critical path (C7 cond2 vacuous, im σ = π₂(Γ); C13 first real
   gate). Stage-1 gate rows Branch B necessary-not-sufficient;
   P₀ gate = α₀-unit / c_e Newton polygon.
2. GRH removal for t9–t18/C13/C19: slack-absorption δ ≤ slack,
   quotient certify + unit-defect routes; iso rows C19/t16/t17
   not critical-path (kerDimUpper 7/5/7 vs thresholds 16/13/14).
3. Lean assembly wiring (curve_A t≤19, t20/21 dispatch), pronic
   bridge (BHV Q≠0 repair), small-t {3,4,5}, GateCert3 check.
4. LTS packaging: bridge notes done; theory fields B1/B2/C1/C2
   blockers; R3 keep H1–H4; spectral labelled leaf.

Estimate ~68% unconditional / ~38% LTS-submittable (judgement;
t6/t8 unconditionality is real but small against Coleman/GRH mass).
Everything uncommitted per Jason decision; nothing pushed/submitted.
5-min keep-working cron h2-keep-working-5m set 21:50 PST.

## Friction footer

- Trouble: t9–t12 expiry logs carry no stage evidence (same flaw
  as C13 logs); ladder caps were improvised in-shell (900s) rather
  than the pre-registered certify_ladder_scripts.md caps.
- Rule: certify briefs state size/slack/target/cap/debug stage
  prints before launch; use the one parametrised certify_one.gp
  with START/stage/RESULT lines, toy rung first.
- Expected effect: expiries localise the cliff stage; no silent
  cap drift between fields.
