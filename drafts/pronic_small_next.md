# Pronic + small-t next (2026-12-20)

No Lean/git/heavy CAS by author. Supersedes routing in
`pronic_queue_next.md`/`small_t_next.md` only where state moved;
design detail stays there. H2 open.

## State

- Pronic: target `pronic_large_t` (19 bases, t≥2521) NOT
  discharged. Sequence kill unconditional; BHV false as
  quantified (Q=0), never cite. 134 = 38 k-split + 88 u-order
  + 4 collapse survivors.
- Small-t: t4 ker1, t5 ker2, both bnfcertify=1 unconditional,
  v3 full-basis verifier PASS. t5 cond2=1 verified (prod
  N=900). t4 cond2 not run (s=1: vacuity screen first).
  t3 untouched: genus2 rank1, p13 MW-sieve+Coleman route.

## Next queue

1. t4 cond2 vacuity screen; halving only if screen fails.
2. t3 probe+certify (deg5, cap, RESULT required), pin S/amb
   from probe, fast export; reconcile jac tables; p13 Coleman
   calibration (α₀-unit/c_e gate, never j0).
3. Pronic: hensel rename+extension → general-k bridge check →
   BHV Q≠0 repair (discipline only) → u-order abstract lemma →
   ONE split ClassEq format gate → bulk 44 certs → collapse
   survivors → assembly wiring (even-t routing check).
   Lean serialized main-only, minimal imports, axioms scratch.
4. Closed-small wiring with `closed_small_assembly` +
   `pronic_large_t` fields; t=2 leaf scoped explicitly.
5. Update STATUS/plan/README/OBLIGATIONS same turn each gate
   passes. Nothing committed/pushed without Jason approval.

## Friction footer

- Trouble: pronic and small-t queues in separate sheets at
  different states; t4/t5 completion not reflected in
  small_t_next routing. Rule: one combined live sheet for
  H4-adjacent work, superseded in place when a gate passes;
  state lines carry kerDim/certify/cond2 together.
