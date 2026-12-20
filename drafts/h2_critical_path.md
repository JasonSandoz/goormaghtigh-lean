# H2 critical path — closing R1.H2

Date 2026-12-19. Focus rule: all effort on closing H2; peripheral
work only if it unblocks a node below. Uncommitted until both
walls finished (Jason). STATUS.md is truth; this file is the
dependency graph + queue, not a status claim. Nothing here is
proved by being listed.

## 0. Done nodes (evidence in STATUS/logs)

- D1 Spectral tail unconditional t<=22 / t<=21 (log y>=8.2), hg
  discharged, 798-module closure. Branch A t=22 eliminated.
- D2 R3 reduction glue checked EXIT:0, standard axioms, stubbed
  parent. Leaves H1 tail / H2 Branch A / H3 Branch B / H4 small.
- D3 Wall 2 finite layer checked EXIT:0: h2_selmer_kernel_cert,
  h2_coleman_exact3_bridge, h2_bridge_glue, h2_branchB_certs.
- D4 C7 field: h_K=1 bnfcertify=1 certified. C13/C19 clgp trivial
  GRH-conditional (bnfinit GRH-rigorous), certify pending.
- D5 Field data factored: Branch B t=7,13,19; Branch A t=6,8-15,
  18,19 (t=16,17,20,21 in flight). At most ~6 ramified primes each.
- D6 Designs: Selmer pipelines C7/C13/C19 (matrix sizes/targets),
  Coleman p=3 redesign, closed_small audit, cert shape mapping.

## 1. Graph

```
D1 tail ──────────────┐
D2 R3 leaves ─────────┤
                      ├─> A1 assembly restate ─> A2 bridge wiring ─┐
H4 small/Zone3 ───────┘   (pronic/BHV field)                      │
                                                                  ├─> H2 CLOSED (repo)
Wall1: certify ─> Selmer matrices ─> rank bounds ─┐               │
Wall2: Sage ─> Coleman p3 data ─> bridge inst. ───┴─> per-curve ──┘
Branch A curves t=6,8..12,14..18,20,21: same Wall1+Wall2 pipeline
```

Per-curve closure = Wall1 rank bound + Wall2 Coleman data +
instantiation in checked cert shapes. Curves are independent
given pipeline; pipeline proof-of-concept on C7 gates all others.

Distinct curves: Branch B t=7,13,19 (also Branch A slices);
Branch A new t=6,8,9,10,11,12,14,15,16,17,18,20,21 (13);
small-t t=3,4,5. Total 19 curve closures + assembly.
Note t determines curve; closing curve closes both branch slices.

## 2. Critical path (longest chain, in order)

CP1. bnfcertify C13 (running) -> C19 quotient/full certify.
     Gate G1: h=1 unconditional both, or GRH-labelled fallback
     decision by Jason. Kill: certify >24h or memory blowup ->
     quotient certify bnfcertify(bnf,1) (h=1 only, units subgroup;
     ambient exhaustiveness then needs saturation argument).
CP2. C7 Selmer matrix computation (PARI script from
     wall1_c7_selmer_pipeline.md) -> export JSON -> verifier PASS
     (c7_selmer_export_verifier.py ready) -> Lean instantiation.
     Gate G2: 18x18 rank17 ker=<d0>. Kill/diagnose pre-registered:
     d0=0, d0 not in ker, rank<=16 = pipeline bug, stop and fix
     normalisation before C13/C19 (269 enlarged-S question there).
CP3. Sage install (conda-forge, main background) -> Coleman p=3
     C7 probe: log vector, annihilator rows, lead gate v3(c0)=0.
     Gate G3: lead gate passes at low precision. Kill: gate fails
     -> subdisk refinement mod 9/27 cap 3^4, else p=2 formal-group
     route R2, else Magma access question to Jason. This is the
     single highest-variance node; probe before any C13/C19 promise.
CP4. C7 end-to-end: Selmer rank1 + Coleman data + cert
     instantiation checked EXIT:0 standard axioms.
     Gate G4: pipeline proven. No Branch A scale-up before G4.
CP5. C13, C19 Selmer matrices (45x45 rank42 ker3; 52x52 rank46
     ker6 targets; ker<=10/16 already meets Exact-3) + Coleman
     p=3 data genus12/18 + instantiation. Branch B closed.
CP6. Branch A 13 curves: bnfinit/certify each (field data done/
     in flight) -> Selmer matrices -> Coleman data -> instantiate.
     Order by threshold slack: t=11,10,8,14,... last t=6,9,12,15,18
     (3-ramified, zero/low slack). Gate per curve: dim Sel<=t-3.
     Kill per curve: dim Sel>t-3 -> Sha[2]/4-descent or sieve
     supplement; do not block other curves.
CP7. Small-t t=3,4,5 + H4: closed_small restatement (assembly
     concluding t%2520=1 pronic19 + pronic_large_t BHV field),
     hensel_split rename fix, zone exhaustiveness field.
CP8. Assembly wiring: curve_A t<=21, closed_mod4 match, ht6
     deletion (glue checked), prime fields deletion, dispatch.
     Final serialized check + axioms. H2 closed in repo.
CP9. (Post-closure, not critical) LTS packaging: H1 tail
     798-module problem, H4 decide budget, v4.33.1 pin port.
     Only after CP8 or Jason re-scope.

## 3. Serial queues (main agent only)

CAS queue (one heavy job at a time, checkpointed, RESULT line):
1. bnfcertify C13 [running]
2. bnfcertify C19 (quotient first if C13 full is slow)
3. C7 Selmer PARI script
4. C13 Selmer, C19 Selmer
5. Branch A bnfinit/certify batch t=8,11,10,14,6,...
6. Sage Coleman probes interleaved only when CAS idle
   (Sage jobs serialize like CAS, 7.8GiB RAM)

Lean queue (one check at a time, smallest first):
1. Coleman p3 bridge variant draft (when written)
2. C7 Selmer instantiation from export JSON
3. C7 Coleman instantiation, end-to-end assembly
4. C13/C19 instantiations
5. Assembly restate + wiring files
6. Axiom scratch checks per file, unused-import audit

Swarm (parallel, no Lean/heavy CAS): scripts, drafts, field data,
verifiers, per-curve pipeline adaptation. Never idle; next swarm
on integration.

## 4. Gates and kill criteria summary

- G1 certify: unconditional h=1 or Jason GRH decision.
- G2 C7 Selmer rank17/ker1: else normalisation bug, halt scale-up.
- G3 Coleman lead gate v3(c0)=0: else subdisk/p2/Magma decision.
- G4 C7 end-to-end checked: else pipeline redesign, no Branch A.
- Per curve dim Sel<=t-3: else curve-local fallback, others proceed.
- Assembly: closed_small restated, BHV field labelled, never absorbed.
- Dead ends not retried: full bnfcertify as first resort at deg37
  if quotient suffices, analytic h_K, D12 transfer, Theorem 3.3
  formalisation, MW sieve alone, level-4, saturation-first.

## 5. Risks ranked

1. Coleman data existence/tooling (G3) — highest variance.
2. Branch A zero-slack curves t=6 (threshold3), 3-ramified t.
3. bnfcertify runtime C19 deg37.
4. Selmer local-row construction correctness (B2a pairing formula).
5. Assembly decide/memory budget H4.
6. GRH labelling acceptability if certify fails (Jason decision).

## Friction footer
Slowed: STATUS sections out of chronological order, had to
reconcile swarm2/3 tails. Guessed: Branch A curve order by slack,
certify kill threshold 24h. Rule: STATUS appends only at end with
date headers in order; critical-path briefs name current CAS/Lean
queue heads so graph starts from live state.
