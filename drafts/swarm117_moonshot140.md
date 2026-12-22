# swarm119 moonshot140 (swarm117 series) — Tropical / Berkovich skeleton (tropical Jacobian, Zhang admissible pairing) for the missing generator

Status: **KILLED (cheap, structural + exact toy).** No Lean/GHA/git.

## Target recap (self-contained)

Hard slices (t17, t18, C19) have orbit-divisor span gap 1: known
divisors span a codimension-1 subspace of the relevant
$\mathbf{F}_2$-Selmer/kernel space (dims 5, 11, 6 resp.), and one
further generator — a discrete $\mathbf{F}_2$ vector, equivalently a
Mumford pair $(u,v)$, $u\mid v^2-f_t$, surviving all prime screens —
is missing. Any moonshot must *produce* that vector (or a proof it
need not exist), not merely re-encode known local data.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–139 (titles checked in
`drafts/swarm117_moonshot*.md`). Nearest neighbours, all different
mechanisms: 46 Okounkov body/SAGBI (valuative semigroup of *sections*
of $\Theta$, archimedean/flag valuation), 72/77 prismatic/syntomic
($p$-adic cohomology), 36 TDA/persistent homology (point-cloud
topology), 98/135 Néron–Tate height geometry (Morse/Voronoi). None
uses the Berkovich skeleton $\Sigma\subset C_t^{\mathrm{an}}$, the
tropical Jacobian $\mathrm{Jac}(\Sigma)=\mathbf{R}^r/\Lambda$, or
Zhang's admissible pairing. This lane does, and kills it.

## The moonshot (steelman)

Pick a prime $p$. Retract $C_t^{\mathrm{an}}$ (Berkovich) onto its
minimal skeleton $\Sigma$, a metric graph. Tropical Abel–Jacobi
$J_t(\mathbf{Q}_p)\to\mathrm{Jac}(\Sigma)$ is a homomorphism to a real
torus; the missing generator, halved/saturated, should land at a
half-period $\tfrac12\Lambda/\Lambda$, and Zhang's admissible
pairing (tropical Néron–Tate height) should single it out as the
shortest such half-period, whose Mumford coefficients are then read
off from edge lengths / chip-firing on $\Sigma$. Tropicalising
$u\mid v^2-f_t$ gives a piecewise-linear system solvable by
combinatorial algorithms (mean-payoff / tropical linear algebra),
bypassing the coefficient box.

## Cheap test (run, python3, seconds, EXIT:0)

1. **Good prime ⇒ no skeleton.** At any prime of good reduction
   $\Sigma$ is a point, toric rank $r=0$, $\mathrm{Jac}(\Sigma)=0$:
   the tropical map is identically zero. Almost all primes are good,
   so the construction only has content at the finitely many bad
   primes — exactly where the Selmer local conditions already live.
2. **Bad prime ⇒ only the component group.** In general
   $r\le g$ (equality iff totally degenerate reduction; toy:
   $g=5$, $r=0,2,5$ ⇒ tropical dimension $0,2,5$, losing $5,3,0$
   dimensions). The tropical Abel–Jacobi image of a
   $\mathbf{Q}_p$-point factors through the Néron component group /
   toric part of the special fibre. That is precisely the local
   condition already imposed when the Selmer matrices were computed;
   it is a *function of known data*, not a new equation. Worse, the
   missing object is a global $\mathbf{F}_2$ Selmer class, not a
   $\mathbf{Q}_p$-point: it has no tropical image at all until one
   chooses a Kummer lift / local point representing it — which is
   the original missing-generator problem. Circular.
3. **Tropicalisation loses exactly the screened data.** Tropicalising
   keeps only valuations and discards residue-field coefficients —
   the mod-$p$ root/sign data every prime screen tests. Exact toy:
   $u^2+v^2+1=0$ over $\mathbf{Q}_3$. Tropical points in
   $[-2,2]^2$ (min of $2a,2b,0$ attained twice): 7 points
   $(-2,-2),(-1,-1),(0,0),(0,1),(0,2),(1,0),(2,0)$. But
   $(0,1),(1,0),(0,2),(2,0)$ have **no lift**: e.g. $v_3(u)=0$,
   $v_3(v)\ge1$ forces $u^2+1\equiv0\pmod 3$ up to a multiple of 9,
   impossible since squares mod 3 are $\{0,1\}$, so $u^2+1\equiv2$.
   $4/7$ of the tropical solution set is spurious, and the spurious/
   genuine distinction is exactly a residue (screen) condition.
   For $u\mid v^2-f_t$ the same holds coefficientwise: the tropical
   prevariety is a strict, coefficient-blind superset, so solving it
   cannot certify a survivor; intersecting with screens returns the
   original box search.
4. **Height prong is already spent.** Zhang's admissible pairing on
   $\mathrm{Jac}(\Sigma)$ is the tropical shadow of Néron–Tate
   height; "shortest half-period" is a height-lattice shortest-vector
   problem, i.e. moonshots 98/135 territory, and a short vector in
   $\mathbf{R}^r/\Lambda$ still does not lift to a Mumford pair
   (point 3) nor to an $\mathbf{F}_2$ class outside the known span
   (point 2).

## Verdict

**KILLED.** At good primes the skeleton is a point (no information);
at bad primes tropical Abel–Jacobi factors through the already-used
Néron component group and is undefined on the Selmer class itself
without the very lift being sought; tropicalising the Mumford
equations discards the residue data that constitutes the screens
(4/7 spurious in the exact toy). No producer, no new constraint,
nothing to formalise. Salvage: none beyond existing local-condition
bookkeeping. Do not revisit via amoebas, tropical theta, or
chip-firing on $\Sigma$ — same three obstructions.

## Friction footer

- Friction: several moonshot numbers in 132–139 were still
  title-only/DRAFT when checked, so distinctness had to be verified
  against titles rather than bodies; a one-line title registry would
  make this O(1). Rule applied: grep all `swarm117_moonshot*.md`
  titles before choosing, and write this file's title first.
- No Lean/GHA/git run, per brief; cheap test is pure python3/exact
  arithmetic, seconds.
