# Status 18:50 PST 2026-12-19 — H2 open, uncommitted

Estimate (judgement): ~62% unconditional H2 proof in repo, ~35% LTS-submittable.

## Selmer σ cond1=1 done
- Branch B: C7 ker1 unconditional (bnfcertify=1, verifier PASS), C13 ker2 GRH, C19 ker6 GRH (1 iso row). Coleman Stage-1 gate rows pass t7/13/19.
- Branch A: t6 ker3, t8 ker3, t9 ker4 (clgp order 2), t10 ker2, t11 ker4. t14 running at write time.
- t20/21 closed modulo assembly wiring (height + finite cert EXIT:0).

## Left
- Selmer: t12,15,16,17,18 (t19 reuse C19). Worst t18 (no height bound), t17 hardest bnfinit.
- Coleman true-Ann assembly; P₀ gate corrected: α₀ unit or c_e Newton polygon, j₀ sets insufficient (counterexample rows, user_thm1_p0_audit.md).
- p5 collapse verified t12 two-disk (known points), t18 four-disk. Jacobi cut = ½ coprime classes. Cyclotomic coprimality correct with equation hypothesis for p≡1 mod lcm(3,d).
- Assembly/pronic/GateCert3 Lean wiring; GRH removal C13/C19 (certify EXIT:124 both full+quotient C13).
- Nothing committed until both walls finished (Jason).

## Friction footer
- Trouble: status sheets stacking while STATUS.md lags; brief dims encoded as asserts; unmeasured nfhilbert price burned slots.
- Rule: apply latest status to STATUS.md same turn, one live sheet max; ker reported never asserted; call-count × measured per-call price before CAS launch, norm-image Gram default at v=2.
