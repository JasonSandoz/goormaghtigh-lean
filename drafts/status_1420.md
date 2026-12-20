# Status update draft — 2026-12-19 14:20 PST

Append-ready block for STATUS.md (after 13:05 update). No Lean/git/heavy CAS run by author; log tails read only.

## Update 2026-12-19 14:20 PST
- C7 fast Selmer exporter: speed problem SOLVED, correctness
  not yet. idealstar structure 10-11ms, Gram setup v=2
  ~9.4s (121 nfhilbert), odd places <0.3s, total fast places
  ~9.7s / 151 calls (fast8 log) vs legacy timeout 1800s.
  Runs fast/fast2 died in oddPrimeSetup: no nonsquare unit
  found p=3 — coordOdd norm-to-F_p Legendre is identically
  square when residue degree f even (f=6 primes above 3);
  residue-field Legendre required. fast3-fast7: beta span
  short. fast8: all spans complete (6/2/2/3, iso-completion
  at v=2 point-families 3/6 and v=3 0/2) but M rank=14 != 17
  FAIL — iso-completed rows do not give expected local
  conditions; rank deficit 3. No matrix/kerDim/sigma/cond1
  quotable; s=1 still NOT computed. fast9 rerun in progress
  at draft time (past ambient basis stage).
- t=20/21 Branch A closed modulo assembly wiring stands
  (finite cert EXIT:0 + constA height bounds); wiring patch
  designed (drafts/t20_t21_wiring.md: curve_A restate t<=19),
  not yet applied/checked. C70 ECM / deg-41 bnfinit off
  critical path.
- Coleman GateCert3 Lean draft ready
  (drafts/coleman_gate_lean_draft.md), unchecked; C7 closure
  still conditional on Selmer s=1 + named row A(2) mod 3 != 0.
- C13/C19 GRH-conditional (certify EXIT:124); quotient after
  export. Everything uncommitted; H2 OPEN: Branch A
  t in {6..18} plus wiring, Branch B {7,13,19}, small-t,
  pronic/assembly.

## Do-not-write
- No "C7 Selmer done / s=1" until RESULT PASS + verifier.
- No "t=20/21 closed" without "modulo assembly wiring".
- fast8 spans 6/2/2/3 are not local-condition correctness:
  rank 14 refutes the iso rows as assembled.

## Friction footer
- Trouble: eight fast iterations in ~1h, each log tail only;
  STATUS 13:05 already stale on exporter state. coordOdd
  even-f norm trap was predictable from f parity — toy t=3
  validation missed it because toy primes had odd f or
  rational nonsquares.
- Rule: exporter toy validation must include an even residue
  degree prime (f even) at an odd place; CAS iteration logs
  get a one-line RESULT/state entry in STATUS same turn,
  not stacked append sheets.
- Expected effect: even-f coordinate bugs caught at toy
  stage; status never >1 iteration behind CAS queue.
