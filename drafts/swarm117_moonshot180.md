# swarm119 moonshot180 (swarm117 series) — Queueing theory (M/M/1 birth–death, Little's law, Jackson product-form, PASTA) for the missing generator

Status: **KILLED (cheap, exact; free-parameter / assumption-level obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: model Mumford-box candidates as jobs arriving to a queueing network
whose servers are the prime screens (arrival rate λ, service rates μ_p,
utilisation ρ = λ/μ). Hope: M/M/1 birth–death stationary law
π_n = (1−ρ)ρⁿ, Little's law L = λW, PASTA, Burke's theorem, and Jackson
product-form π(n₁,…,n_k) = ∏ᵢ πᵢ(nᵢ) might turn many local screens into a
global statement — e.g. stability ρ<1 / P(queue empty)=1−ρ as a saturation
signal, mean queue length L = ρ/(1−ρ) as a survivor count, or product-form
factorisation as the joint pass probability over primes, without enumerating
the box.

Distinct from prior lanes: grep `queueing|M/M/1|Jackson network|Little`
over swarm117_moonshot*.md (1–179, title list checked) and theories-h2.md =
no hits before this file. Nearest neighbours are different mechanisms:
Gittins optimal stopping / screen allocation (131 — bandit index, no
stationary queue law), A*/branch-and-bound ordering (33), belief propagation
(24), hard-core cluster expansion (119), Galton–Watson survivor tree (163 —
branching extinction, no servers/service), thermodynamic Gibbs state (123).
None is a queueing network. B1–B50 / theories contain no queueing mechanism.

## Cheap test (exact, run this lane, <1s Python)

1. **ρ is a free dial, not an arithmetic invariant.** The Mumford box is a
   finite deterministic set; screens are deterministic predicates. There is
   no arrival process, no service time, no clock. λ and μ must be invented,
   and every headline quantity depends only on their invented ratio:
   ρ=1/2 ⇒ P(empty)=1/2, L=1; ρ=9/10 ⇒ P(empty)=1/10, L=9;
   ρ=99/100 ⇒ P(empty)=1/100, L=99 (exact, π₀=1−ρ, L=ρ/(1−ρ)).
   Same curve, same box, same (unknown) missing generator — conclusions
   from "probably saturated, ~1 survivor" to "99 expected survivors" by
   relabelling rates. Adding servers does the same: at offered load
   a=λ/μ=0.9, M/M/c P₀ = 0.1000, 0.3793, 0.4035, 0.4066 for c=1,2,3,10.
   A quantity movable at will by modelling choices cannot equal the fixed
   F₂ gap kerDim − span = 1, nor certify it is 0.
2. **The assumptions are false for screens, not merely unproved.**
   Jackson/Burke/PASTA need Poisson exogenous arrivals, exponential
   (memoryless) service, Markov routing, quasi-reversibility. A prime
   screen is a deterministic AND-factor: pass/fail is fixed by the
   candidate, the conjunction over primes is commutative and idempotent,
   and "service" has hazard 0 or a point mass, never Exp. Toy: Exp(1)
   gives P(T>2 | T>1)=e⁻¹=0.368 and P(T>1/2)=0.607; deterministic T=1
   gives 0 and 1 respectively. Memorylessness — the engine of every
   product-form proof — fails maximally. PASTA likewise needs Poisson
   arrivals seeing time averages; box candidates arrive in whatever order
   we enumerate them, so "what an arrival sees" is our enumeration order.
3. **Product-form = assuming the independence that is the hard part.**
   Forcing rates from empirical marginal pass fractions makes Jackson
   predict joint pass = product of marginals. Toy with perfectly
   correlated screens (patterns 00, 11, each prob. 1/2): marginals 1/2, 1/2,
   product prediction 1/4, true joint pass 1/2 — factor-2 error, exact.
   Prime screens on one candidate are correlated through the candidate
   itself (its Frobenius/divisor data across primes); proving enough
   independence to factorise is sieve/BDDF-type work already in the main
   line, and estimating the true joint law is enumeration of the box.
   Queueing adds the factorisation as an *assumption*, paying nothing.
4. **Wrong output type, wrong horizon.** Queue length N(t) is a count with
   no Mumford coordinates: N≥1 never exhibits a divisor class outside the
   span. And steady state is an infinite-horizon notion with arrivals
   continuing forever — a momentarily empty queue does not imply no
   missing generator exists (next arrival is already scheduled by the
   model), while a queue that empties because we stopped feeding it is
   just completed enumeration, the expensive step the pitch meant to
   avoid. Little's law L=λW is an accounting identity relating two
   invented quantities; it contains no curve arithmetic to exploit.
   Stability ρ<1 vs ρ≥1 is a threshold in the invented load, with no map
   to F₂-dimension; rescaling μ crosses it without touching C_t.

## Verdict

**KILLED.** Queueing theory's conclusions are functions of invented
(λ, μ, c) — dialable from L=1 to L=99 on identical arithmetic input
(exact toy above) — under assumptions (Poisson arrivals, memoryless
service, Markov routing) that deterministic prime screens violate
maximally, and its product-form merely assumes the cross-prime
independence whose proof/estimation is the actual sieve problem.
Its outputs (stationary counts, empty-queue probabilities over an
infinite horizon) are neither a Mumford generator nor a saturation
certificate. No live sub-variant: M/M/c, M/G/1 (Pollaczek–Khinchine),
G/G/1 Kingman heavy-traffic diffusion, Erlang loss, priority/preemptive
disciplines, and closed Gordon–Newell networks all still need an arrival/
service process the box does not have and still output counts, not divisor
classes; using queueing only to *schedule* screens by expected cost is
ordinary ordering heuristics, already covered by 131/33, and proves
nothing about the gap. Do not re-run under "birth–death / Jackson /
Little's law / PASTA / Burke" names.

## Friction footer

- Friction: distinctness check needed title-list scan of 1–179 plus keyword
  grep (both clean for queueing); nearest-neighbour risk was 163
  (Galton–Watson survivor tree) and 131 (Gittins screen allocation) —
  branching extinction and bandit indices are not server/service stationary
  laws; noted in-file. Missing numbers in the series (76, 79, 85, 175 at
  check time) are in-flight/absent lanes, so distinctness vs those rests
  on the title list on disk.
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
