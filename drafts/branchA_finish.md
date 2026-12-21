# Branch A finish — y≡0 mod 12

Date: 2026-12-19 evening PST. Head 14cc796 pushed. No Lean/git/heavy CAS in this note.

## State

Selmer done all t, σ full rank cond1=1, kerDim under t−3:
t6=3 (zero slack, bnfcertify=1 unconditional), t8=3 (certify=1 unconditional),
t9=4 (clgp order 2), t10=2, t11=4, t12=7, t14=6, t15=5, t16=3 (isoUsed=2),
t17=5 (isoUsed=2), t18=11, t19 reuse C19 ker6 (isoUsed=1).
t20/21 closed modulo wiring (height constA=202/100 + finite cert EXIT:0);
t22 eliminated. Quote kerDimUpper=kerDim+isoUsed for t16/t17 (5/7, slack ≥7);
iso replacement not critical-path.

## Finish order

1. Coleman/Stoll cond2: C7 validation (vacuous, im=π₂Γ) → t10/C13 s=2 gates →
   t6/t8/t16 s=3 → t9/t11 → t15/t17 → t14 → t12 → t18 last (s=11).
   Branch A disk X pinned explicitly; y≡0 mod12 meets both mod-8 classes,
   Branch B y≡4 mod8 does not transfer. JSON+verifier emitted before halving
   per curve (testCoeffs echo). Corrected P₀ gate: α₀ unit or c_e Newton
   polygon; j₀ sets insufficient. 3∤t p=3 two-disk; 3∣t p=5 multi-disk,
   one row gates all unknown disks, intersection dimension reported first.
2. GRH: t9 quotient pending; diag at t9 (smallest expired) before longer runs;
   δ≤slack accounting, quotient≠certified. t9–t12 full certify EXIT:124 @900s.
3. Lean wiring serialized main-only: curve_A restate t≤19 (not ≤21),
   t20/21 height+finite dispatch, GateCert3 check, assembly/pronic/small-t.
4. LTS: freeze leaves, C7 calibration, JSON schema v2, R3 H1–H4 kept.

## Do not

- Quote bare kerDim exact for iso curves; upgrade GRH labels; staff t20/21/22
  Selmer/Coleman; use j₀ gate; commit without Jason approval (14cc796 excepted
  by his instruction).

## Friction footer

Trouble: state scattered across status sheets at different Selmer states.
Rule: one live finish file per branch, superseded in place, dated, with
kerDimUpper/slack/provenance in every RESULT quote. Expected effect: no
re-staffing finished curves, no stale-sheet double-apply.
