# swarm119 moonshot136 (swarm117 series) — ZX-calculus / categorical quantum mechanics diagrammatic rewriting for the missing generator

Status: **KILLED (cheap test, numeric + structural)** — no Lean/GHA/git used.
closes=0, no change to % unconditional / % LTS.

## Distinctness

Keyword grep 2026-12-21 over swarm117 moonshots + theories/theories2:
`zx-calculus`, `hochschild`, `spectral triple` all 0 hits (ZX chosen).
Nearest neighbours, different mechanisms: moonshot17 tensor-network/TT-cross
(contraction of the box indicator — ZX is a *rewrite calculus* on top of such
diagrams, and the kill below is precisely that rewriting cannot beat the
contraction bound), moonshot42 QUBO/Ising (the energy ZX would encode),
moonshot13/14 quantum search/class-group, moonshot94 QEC decoding,
moonshot115 Yang–Baxter/Bethe, moonshot37 e-graph equality saturation
(generic rewriting; ZX rules are the complete equational theory of qubit
linear maps, with spider fusion / Hopf / bialgebra / local complementation).

## The moonshot as posed

Encode the missing-generator problem (span-gap-1 slices t12 6/7, t17 4/5,
t18 10/11, C19 5/6; Mumford relation v² ≡ f (mod u), norm/square and
bad-root screens) as a ZX diagram: coefficient bits as wires, parity/XOR as
X-spiders, AND/quadratic monomials as Z-spiders joined through Hadamards,
constraints as postselected outputs. Then simplify with ZX rewriting
(spider fusion, π-copy, local complementation, pivoting — as in PyZX) hoping
the diagram collapses exponentially, the way stabilizer diagrams do, and read
the survivor / missing span vector off the reduced diagram.

## Cheap test (run, ~9 s, pure Python, seed 136)

1. **The tractable fragment does not contain the question.** ZX simplification
   is efficient in the stabilizer fragment (phases ∈ (π/2)ℤ, no postselection):
   graph states, local complementation. But extracting a generator is
   postselecting every constraint output and asking for a nonzero amplitude /
   a surviving basis state — computing that amplitude for a quadratic phase
   polynomial is the Ising/MQ partition function, #P-hard in general, and
   finding the survivor is exactly moonshot42's QUBO / moonshot12's MQ system
   in diagram notation. Rewriting rules are tensor equalities: they preserve
   the amplitude and the solution set, so they cannot remove hardness that
   lives in the boundary conditions rather than in diagram size.
2. **Treewidth does not collapse.** A generic quadratic phase polynomial on
   n bits is a CZ graph G(n,½)-like dense graph; local complementation moves
   within its graph-state equivalence class and stays dense. Measured graph
   degeneracy (a lower bound for treewidth, tw ≥ degeneracy; generic
   contraction cost ≳ 2^tw), 20 trials each:
   n=20: degeneracy 6–8; n=40: 13–17; n=80: 30–34 (≳2^30 ≈ 1.1e9);
   n=160: 66–69 (≳2^66 ≈ 7.4e19). Linear-in-n treewidth, no ZX rule changes
   that for a generic dense instance; special structure that would (low
   treewidth / few non-Clifford phases) is exactly structure the Mumford
   system is not known to have — if it had it, moonshot17/33 would already
   exploit it directly.
3. **Toy MQ density.** Random quadratic system over F₂, n=m=18: 1392
   quadratic monomials (77.3/equation of max 153), 1 solution in 262144
   checked. The ZX diagram has Θ(m·n²) monomial spiders before rewriting and
   spider fusion only merges spiders of the same colour joined by plain
   wires — monomial spiders are separated by Hadamards/CZ structure, so there
   is nothing like the massive fusion collapse the moonshot needs.
4. **Integer arithmetic leaves the stabilizer fragment anyway.** Over F₂ the
   Mumford equations are quadratic, but the actual constraints are over ℤ
   (height box, norm = square, bad-root screens): bit-level multiplication
   with carries generically produces cubic-and-higher monomials, i.e.
   Toffoli/CCZ-type non-Clifford phases (π/4), where ZX simplification
   (T-count reduction) is itself the hard optimisation and best contraction
   algorithms remain exponential in the non-Clifford count. So even the
   "Clifford, therefore easy" hope fails on the real encoding; and per (1)
   it would not have answered the postselected question even if it held.

## Verdict

KILLED. ZX-calculus is a notation + rewrite system for the same tensor whose
contraction moonshot17 already bounded and whose ground state moonshot42
already encoded; its efficient fragment excludes postselection, which is the
entire content of "find the missing generator", and its rewrite rules
preserve the amplitude/treewidth obstruction measured above. No generator, no
span vector, no δ_class payment. Do not staff; PyZX-style simplification of an
existing encoding would at most be a constant-factor preprocessing step inside
lanes 12/17/42, not a new route.

## Friction footer

- Friction: numbers 127/135 absent and 132–134 title-stubs at check time, so
  distinctness had to be established by title scan of 1–134 plus keyword grep
  over full texts (the moonshot131 rule), not by trusting the numbering.
- Rule applied: title-first stub written before the test, keyword grep before
  posing; both worked, no collision found. Keep.
- No Lean/GHA/git touched, per brief. Test was local Python, ~9 s.
