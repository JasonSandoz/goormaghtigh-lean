# R1.H1-first 4/10 — t10–t14 close sheet

Jason 2026-12-21: solve one revision/reduction at a time, first first,
keep going until all solved. This sheet covers the t=10,11,12,14
Branch A curves (y≡0 mod 12) within that ordering. No Lean/git/heavy
CAS run for this sheet; state below is grep-verified from landed logs.

## State quotable whole (all GRH-conditional, Stage-1 not true-Ann)

| t | kerDim/thr/slack | cond1 | cond2 prod | Coleman Stage-1 | δ_class ≤ B |
|---|---|---|---|---|---|
| 10 | 2/7/5 | 1 | cond2=1 s=2 N=1340/1350 mod4, verifier ok | none (p3 next) | B=5 |
| 11 | 4/8/4 | 1 | cond2=1 s=4 N=4030/4040 mod4 | none (p3) | B=4 |
| 12 | 7/9/2 | 1 | cond2=1 s=7 N=1970/1980 mod4 | none (p5, Exact-3-shaped) | B=2 tightest |
| 14 | 6/11/5 | 1 | cond2=1 s=6 N=2510/2520 mod4, verifier ok=1, Lmax=2425 | none (p3) | B=5 |

Evidence: `pari_20261220_t{10,11,12,14}_selmer_v3.log` RESULT lines
(schemaVersion=2, isoUsed=0 depUsed=0 clgp trivial, certifyResult=0);
`halving_t{10,11,12,14}_prod*.log` RESULT cond2=1 lines;
exports `stoll_q_t{10,11,12,14}_export.json`. δ_unit=0 everywhere
(sweep done); δ_class unbounded, B = honest slack from
`finish_delta.md`. Cond2 rows for all four are in the 69-thm bridge
(Lean+axioms EXIT:0). φ t10 split bridge emitted (`--check` PASS);
Lean check in flight on GitHub Actions heavy-slot, not landed —
do not quote φ t10 as checked until EXIT:0 log + axioms + mutations.

## What "closed" means per curve (all five, labels whole)
1. Selmer kerDim ≤ threshold with verifier PASS — DONE all four.
2. Stoll cond1=1 + cond2=1 q_computed with verifier ok=1 — DONE all
   four (GRH-conditional, Stage-1).
3. Coleman true-annihilator promotion: Stage-1 D0 export, gate=
   α₀-unit or c_e Newton polygon (never j0), true-Ann intersection,
   fused Lean emit, serialized check EXIT:0, axioms standard-only,
   mutations binding. — OPEN all four; no Stage-1 export exists yet.
4. δ_class ≤ B discharged (R2/R4/R6) or GRH label carried into the
   leaf statement explicitly. — OPEN; t12 B=2 is the binding case.
5. Assembly wiring into curve_A ≤19 dispatch with labels intact.
   — OPEN, gated on 3+4.

## Finish order (serial heavy slots; GHA heavy-slot, one at a time)
1. φ t10 Lean check (in flight) → axioms + M1–M6 mutations → fold.
2. Coleman Stage-1 exports: t10 p3 → t12 p5 → t14 p3 → t11 p3
   (t8 promotion template first; gate= field required in every brief).
3. Promotions in same order; each acceptance = RESULT + export +
   verifier bundle, then serialized Lean check + axioms + mutations.
4. δ_class: R2 Slot V order t16→t15→t10→rest-as-identification;
   t12 B=2 needs a paying route, identification alone pays nothing.
5. Assembly wiring per curve as 3+4 land; docs fold same turn.

## Do-not list
- No closure claim from cond2 alone; Coleman-closed count is 0.
- No silent cap extension; certify t10–t12 already EXIT:124 @900s,
  reruns only under authorised R4 discipline.
- GRH/Stage-1 labels ride every number; never flatten to unconditional.
- j0 gate shorthand banned; briefs without gate= returned unstaffed.

## Friction footer
- Friction: four curves share identical shape (cond2 done, Coleman
  absent, δ open) but prior sheets scattered them across finish_*;
  rule: per-band close sheet opens with one quotable-whole table,
  evidence log names in the same section, in-flight checks labelled
  in-flight not landed.
