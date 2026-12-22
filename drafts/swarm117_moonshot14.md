# swarm117 lane64 moonshot14 — Quantum class-group / principal-ideal algorithm (Hallgren / Biasse–Song) for delta_class

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test inline
python3). **A killed moonshot is not progress:** H2 OPEN,
delta_paid=0, closes=0, all GRH labels whole (t17/t18/C19 delta
still GRH-conditional, C19 span 5/6).

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl. t01's
N01–N25), `drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers),
and `drafts/swarm117_moonshot{1..7,9,10}.md` (8, 11–13 not on disk
at write time) for: `Hallgren`, `Biasse–Song`, `principal ideal
problem`, `quantum class`, `Shor`, `Grover`, `Runge`, `Frey`,
`tropical/Berkovich`. Zero hits for the quantum class-group
mechanism. The only `quantum` hits anywhere are lattice-cryptography
formalisation leads (theories t11 / theories-h2.md:3193 — quasi-poly
quantum algorithms for lattice problems, a Lean-library lead, not a
computation we would run). Adjacent but distinct, already listed:
classical NFS-style index calculus for `Cl(K_t)` (swarm117
moonshot9 — classical smoothness relation collection, killed on
`L_Q` complexity), certified relation-lattice/BKZ (theories2 t17),
Shanks infrastructure (theories2 t01 N11), Runge (N24), tropical
Jacobian (N07), Frey/modular methods (theories t09). This is none
of those: it is a *quantum* algorithm (period-finding on the
ideal-class / unit lattice, Hallgren-style for quadratic fields,
Biasse–Song / Eisenträger–Hallgren–Kitaev–Song generalisations to
general number fields — literature leads from memory, not audited
here) whose whole point is polynomial/subexponential scaling where
moonshot9's classical `L_Q(1/2)`/`L_Q(1/3)` died.

## The moonshot

Hard delta slices t17/t18/C19: `K_t = Q(theta)`, degree
`n = 33/35/37`, `ln|D_K| ~ 165/178/190` (banked pricing, cf.
moonshot9). delta_class there is GRH-conditional; PARI `bnfinit`
is uncertified and `bnfcertify` infeasible at these sizes. A
quantum principal-ideal / class-group algorithm would, in
principle, compute `Cl(K_t)` (hence the 2-part feeding delta)
unconditionally in time polynomial in `log|D_K|`-ish parameters,
bypassing BDDF/Poitou/GRH and moonshot9's classical complexity
wall in one move.

## Cheap test (run here, python3, seconds, EXIT:0)

Two independent kill gates; either suffices.

1. **Hardware scale.** Naive HNF encoding of one ideal of `K_t`
   (n×n matrix, entries up to ~`exp(ln|D|/2)`, i.e.
   ~119/128/137 bits) is already a register of
   ~1.3e5 / 1.6e5 / 1.9e5 logical qubits for t17/t18/C19
   (encoding-dependent, crude — compressed encodings shrink this,
   but the period-finding oracle needs ideal multiplication,
   reduction, and QFT workspace on top of several such registers).
   At surface-code overhead ~1.25e3 physical per logical qubit
   (distance ~25), one C19 register alone is ~2.4e8 physical
   qubits. Available fault-tolerant logical qubits at any scale:
   effectively zero for this purpose; Jason has no quantum
   hardware access in scope, and no vendor run is authorised.
   Even a 100× encoding improvement leaves ~1e6 physical qubits
   and a bespoke oracle circuit nobody has compiled for degree-37
   fields.
2. **Certificate gate (decisive even with hardware).** A quantum
   run returns an *answer*, not a proof. LTS/Lean consumption
   needs a classically checkable certificate that the computed
   class group is complete — which is exactly the
   `bnfcertify`/relation-lattice certification already priced
   infeasible at `ln|D| ~ 190`, and exactly what GRH currently
   substitutes for. Quantum speedup of the search does not shrink
   the verification obligation; an uncertified quantum `Cl(K_t)`
   has the same epistemic status as uncertified `bnfinit` output
   we already have for free. So the moonshot buys nothing toward
   delta_paid even in the counterfactual where the machine exists.

## Verdict: KILLED

Not live, not queued. Revisit only if both (a) fault-tolerant
quantum hardware at ≥1e5 logical qubits is actually accessible,
and (b) someone produces a short classical completeness
certificate for quantum-computed class groups — at which point
(b) alone would likely revive the classical certify route first.
No artefact owed, no dispatch recommended. H2 unchanged: OPEN,
delta_paid=0, closes=0, GRH labels whole.

## Friction footer

- Swarm117 moonshots 8 and 11–13 were not on disk when this lane
  ran, so novelty vs those specific lanes is by title-space grep
  only; parent should re-check on integration. Smallest fixing
  rule: moonshot lanes claim their mechanism keyword in the
  filename or a one-line index before writing, so parallel lanes
  can grep claims, not just finished notes.
- Literature names (Hallgren, Biasse–Song, EHKS) are from memory,
  flagged as leads, not audited; verdict does not depend on their
  exact complexity exponents because both kill gates are
  hardware/certificate-side.
