# swarm119 moonshot144 (swarm117 series) — Heat-kernel / spectral-zeta (Weyl, Minakshisundaram–Pleijel) recovery of the missing generator from J_t(R)

Status: **KILLED (cheap, structural + exact/numeric toy).** No Lean/GHA/git.

## Target recap (self-contained)

Hard slices (t17, t18, C19) have orbit-divisor span gap 1: known
divisors span a codimension-1 subspace of the relevant
$\mathbf{F}_2$-Selmer/kernel space (dims 5, 11, 6 resp.), and one
further generator — a discrete $\mathbf{F}_2$ vector, equivalently a
Mumford pair $(u,v)$, $u\mid v^2-f_t$, surviving all finite prime
screens — is missing. A moonshot must *produce* that vector (or prove
it need not exist), not re-encode known local/archimedean data.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–143 (titles in
`drafts/swarm117_moonshot*.md` grepped; 142/143 were title-only/DRAFT
at check time, so distinctness vs those is by title). Nearest
neighbours, different mechanisms: 38 level-2 theta/Kummer embedding
(evaluating theta characteristics of candidate half-periods), 98
Morse/Witten deformation of Néron–Tate height, 135 Voronoi/Delaunay
of the height lattice, 25 TMF/elliptic cohomology, 36 persistent
homology of the orbit cloud; B-round Arakelov/height bounds
(theories2 t23, theories t20). None uses the Laplace spectrum,
heat trace $ \operatorname{Tr} e^{-t\Delta}$, spectral zeta
$\zeta_\Delta(s)=\sum \lambda_i^{-s}$, or Weyl/Minakshisundaram–
Pleijel asymptotics of the flat real torus $J_t(\mathbf{R})$. This
lane does, and kills it.

## The moonshot (steelman)

$J_t(\mathbf{R})$ with the Néron–Tate (flat) metric is a real torus
$\mathbf{R}^{2g}/\Lambda$. Its heat kernel is a theta function;
half-periods $\tfrac12\Lambda/\Lambda \cong J_t[2]$ are exactly the
kind of 2-torsion the missing generator should halve to. So: compute
the spectrum / heat trace / spectral zeta to high precision, invert
(Weyl law + Poisson summation) to recover $\Lambda$, then read off
the distinguished half-period as an extremum or anomaly of
$a\mapsto K_t(0,a)$ on $\tfrac12\Lambda/\Lambda$, and convert it to
Mumford coordinates — bypassing the coefficient box and the screens.

## Cheap test (run, python3, seconds, EXIT:0)

1. **Unmarked spectrum cannot label a class (invariance kill).**
   $\operatorname{Spec}(\Delta)$, $\operatorname{Tr}e^{-t\Delta}$
   and $\zeta_\Delta$ are functions of the pair
   $(J_t(\mathbf{R}),\text{flat metric})$ alone. They do not take the
   missing Selmer class as input: two scenarios with the same $J_t$
   and different hypothetical complements to the known span have
   *identical* spectral data. A function constant in the unknown
   cannot determine the unknown. Worse, the missing object is a
   global $\mathbf{F}_2$ Selmer class, not a point of
   $J_t(\mathbf{R})$; it has no half-period representative until a
   Kummer lift is chosen — which is the original problem. Circular.
2. **Local spectral invariants are trivial here.** For a flat torus
   the Minakshisundaram–Pleijel coefficients satisfy $a_0=\mathrm{vol}$,
   $a_k=0$ for $k\ge1$ (all curvature invariants vanish), and
   $K_t(x,x)$ is constant in $x$. So the entire small-$t$ heat
   asymptotics — the part spectral geometry actually controls —
   sees only dimension and volume. The eigenvalues
   $4\pi^2|m|^2$, $m\in\Lambda^*$, recover at most the dual lattice
   up to isometry (already known from the period matrix), never a
   marked half-period, and nothing at any finite prime: the screens
   that define a survivor are finite-prime conditions, invisible to
   an archimedean invariant. The archimedean local condition is
   already imposed in the Selmer matrices.
3. **Marked version collapses to moonshot 38, with no selection
   rule.** If one *does* mark candidates and evaluate $K_t(0,a)$ for
   $a\in\tfrac12\Lambda/\Lambda$, that is evaluating theta
   characteristics of enumerated half-periods — moonshot 38's
   mechanism, not spectral inversion — and it presupposes the
   candidate list. No theorem links an extremum/anomaly of
   $a\mapsto K_t(0,a)$ to lying outside the known orbit span or to
   passing finite screens; the steelman's "distinguished" step is
   invented. Toy check (flat $ \mathbf{R}^4/\mathbf{Z}^4$, $g=2$
   model, $t=0.1$, $K_t(0,a)=\sum_n e^{-|n+a|^2/4t}$): the 16
   half-periods take only **5 distinct** $K$-values, by Hamming
   weight $k=0,\dots,4$ with counts $1,4,6,4,1$ and
   $K=1.8374,1.7008,1.5744,1.4574,1.3491$ (within-weight spread
   $<4\times10^{-15}$); Poisson check
   $\operatorname{Tr}e^{-t\Delta}=1.1635401371=
   (4\pi t)^{-2}K_t(0,0)$ to 10 digits. A generic $\Lambda$ breaks
   these collisions, but that only upgrades the marked version to
   "theta values separate already-enumerated candidates" (point 3),
   still with no Selmer selection rule and no Mumford coordinates.

## Verdict

**KILLED.** Spectral/heat/zeta data of $J_t(\mathbf{R})$ are
archimedean, unmarked, and constant in the missing class; on a flat
torus their local invariants are just volume. Marking candidates
turns the idea into theta-characteristic evaluation (moonshot 38)
with no theorem selecting the span complement or certifying finite
screens. No producer, no new constraint, nothing to formalise.
Salvage: none. Do not revisit via Selberg/Ihara zeta of a graph
model, Dirac spectrum, or eta invariants — same archimedean/unmarked
obstruction (and graph-zeta variants re-encode known Frobenius data).

## Friction footer

- Friction: moonshots 141–143 were title-only/DRAFT when checked, so
  distinctness vs the newest lanes is title-level only; a one-line
  title registry would make this O(1). Rule applied: grep all
  `swarm117_moonshot*.md` titles before choosing, write this file's
  title first, then fill.
- No Lean/GHA/git run, per brief; cheap test is pure python3,
  seconds, EXIT:0.
