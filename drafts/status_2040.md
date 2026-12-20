# Status 2026-12-19 20:40 PST — all Selmer done

## Selmer: COMPLETE (σ full rank, cond1=1 everywhere)

Branch B: C7 kerDim=1 **unconditional** (bnfcertify=1), C13 kerDim=2,
C19 kerDim=6 (1 iso row to replace). C13/C19 GRH-conditional;
C13 full + quotient bnfcertify each EXIT:124 after 3600s, no rerun.

Branch A kerDims (all ≤ t−3 threshold, GRH-conditional):
t6=3 (zero-slack), t8=3, t9=4 (clgp order 2), t10=2, t11=4,
t12=7, t14=6, t15=5 (c3=4), t16=3 (2 iso rows), t17=5 (2 iso rows),
t18=11 (c3=3). t19 reuses C19. t20/21 closed modulo assembly wiring
(checked height bounds y<1.8×10^6 / y<12800 + finite certificate).
RESULT lines: drafts/pari_20261219_*_selmer_fast*.log.

Caveats: iso-completion rows at C19 (1), t16 (2), t17 (2) are
ALGEBRAIC-B2a, need true-row replacement/B2a justification.
t15 exporter used norm tests [2,p] not least-nonsquare at two primes;
isoUsed=0, span full — flag for verifier, not a span risk.

## Remaining to close H2

1. Coleman true-annihilator assembly (Stage-1 gate rows pass Branch B,
   necessary-not-sufficient; P₀ gate = α₀-unit / c_e Newton polygon,
   j0 criterion insufficient).
2. GRH removal (C13/C19 + Branch A fields).
3. Lean assembly wiring (curve_A t≤19 restatement, t20/21 dispatch),
   pronic bridge (BHV false as quantified, Q≠0 repair owed),
   small-t t∈{3,4,5}, GateCert3 extraction/check.
4. LTS packaging: 10 bridge notes done (drafts/lts_*.md); theory
   fields B1/B2/C1/C2 blockers; R3 keep H1–H4; spectral stays
   labelled leaf (OAI imports).

Estimate ~68% unconditional / ~38% LTS-submittable (judgement).
Everything uncommitted per Jason decision; nothing pushed/submitted.
STATUS.md lags this sheet; trust drafts logs over its body.

## Friction footer

- Trouble: STATUS.md repeatedly lags status sheets; norm-test sets
  hand-copied into exporter launches (t15 [2,p] slip).
- Rule: apply latest status sheet same turn, one live sheet max;
  make_exporter should compute least nonsquare itself, never accept
  hand-typed norm tests.
- Expected effect: no stale-status reads; iso fallback never silently
  under-constrained.
