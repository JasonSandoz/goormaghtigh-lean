# Swarm117 moonshot132 — Abstract interpretation (Cousot Galois connections, interval/octagon/polyhedra domains, widening) for the Mumford box

Date: 2026-12-21. Scope: design + cheap kill test only; no Lean/GHA/git.
Ceiling: `closes=0 delta_paid=0` — nothing here is banked evidence.

## Idea

Import Cousot–Cousot abstract interpretation (AI): pick an abstract domain
(interval, octagon, convex polyhedra, congruence) with a Galois connection
(α, γ) to the concrete Mumford-coefficient box, propagate the Mumford
relations (u monic, deg v < deg u, u | f_t − v², plus mod-p screens)
through abstract transformers, use widening ∇ to force fixpoint
convergence, and read off either (a) ⊥ (empty) on sub-boxes = certified
pruning of the missing-generator search on the gap-1 slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7), or (b) a narrowed abstract element
whose concretisation is small enough to enumerate for the missing span
vector. Soundness would come free from the Galois connection.

## Distinctness

- Zero hits for `abstract interpretation|cousot|octagon domain|polyhedra
  domain` across `drafts/swarm117_moonshot*.md`, `drafts/theories/`,
  `drafts/theories2/` (grep, 2026-12-21). Not among moonshot titles 1–131
  (nearest neighbours named below) and not a B1–B50 mechanism.
- Nearest neighbours, and why this is not a rename of them *as proposed*:
  moonshot33 (A*/branch-and-bound pruning — search order, no abstract
  domain), moonshot49 (MILP branch-and-cut — LP relaxation of a
  linearisation, no Galois connection/widening), moonshot7 (CDCL/SMT
  bit-blasting — exact boolean encoding), B25 (interval certificate —
  one domain, no transformer/fixpoint framework). The kill below is
  precisely that, on inspection, AI collapses onto those.

## Cheap test (run, python3, seconds)

1. **Mod-p screens: interval/octagon abstraction is ⊤.** An interval of
   width ≥ p hits every residue mod p, so α of any coefficient range
   wider than the screen prime is top and the abstract transformer for
   any mod-p constraint returns ⊤ — zero pruning, for every domain that
   concretises to a union of intervals/polyhedra over ℤ (octagon and
   polyhedra included: their γ-images are convex, hence interval-like
   per coordinate).

   ```
   B=7   width=15   p=3,5,7,11,13: all TOP   p=101: 15/101
   B=15  width=31   p=3..13: all TOP         p=101: 31/101
   B=50  width=101  p=3..101: all TOP        p=1009: 101/1009
   B=500 width=1001 p=3..101: all TOP        p=1009: 1001/1009
   ```
   (B = coefficient half-width; residue coverage computed exactly.)
   Screens only bite for p > box width, where the mod-p condition is
   already an exact integer condition — i.e. where AI has nothing to add
   over direct evaluation. The one domain that survives mod p is the
   congruence domain, whose abstract elements are residue classes —
   that is exactly the existing prime-screen / CRT machinery, not new.

2. **Over ℤ: quadratic relations break the cheap domains.** Interval
   arithmetic on a Mumford-type quadratic term u₀u₂ − u₁², uᵢ ∈ [−B,B],
   gives width 3B² against a true range width ≤ 2B² (B=10: [−200,100]
   width 300; B=100: width 30000) — the dependency problem (u₁ appears
   twice, treated as independent). Octagons/polyhedra only express
   linear (in)equalities, so the quadratic divisibility u | f_t − v²
   must be linearised first — which is moonshot49's LP relaxation /
   moonshot12's XL linearisation, with AI contributing only notation.
   Recovering precision requires subdivision, which is B25 interval
   certification / moonshot33 branch-and-bound.

3. **No fixpoint to compute.** AI's core machinery (widening, narrowing,
   fixpoint iteration over a program's control-flow graph) exists to
   handle loops/recursion. The Mumford constraint system is a finite
   acyclic constraint graph; "abstract fixpoint" here is just constraint
   propagation / arc consistency, already owned by moonshot7 (CDCL/SMT)
   and moonshot33. Widening would only *lose* precision we cannot spare
   on gap-1 slices, where the whole point is distinguishing one missing
   vector from ⊥.

## Verdict: KILLED (as a distinct mechanism)

Every instantiation degenerates: mod p → ⊤ (test 1) or congruence =
existing screens; over ℤ → B25 intervals + subdivision, or linearised =
moonshot49/12; fixpoint layer → arc consistency = moonshot7/33. No
abstract domain is simultaneously (i) closed under the quadratic
Mumford transformers, (ii) non-⊤ mod small screen primes, and
(iii) cheaper than enumeration — and (i)+(ii) together would need a
domain of periodic quadratic sets, i.e. the concrete problem restated.
Do not staff; do not re-propose as "abstract domains / Galois-connection
pruning" without a named domain beating all three horns above.
Buys: nothing toward span gap, saturation, or δ_class. `closes=0`.

## Friction footer

- Friction: first title drafted (Frobenius-twist orbit divisor) sat on
  top of the live orbit-divisor route; caught only by grepping titles
  1–131 + theories before filling. Rule: grep distinctness *before*
  writing the title, not after — title-first workflow makes the grep
  the second step, so keep it mandatory and cheap (one grep, seconds).
- No Lean/GHA/git touched, per brief.
