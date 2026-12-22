# swarm119 moonshot171 (swarm117 series) — Mechanism design / VCG auction + revelation principle (Myerson monotonicity) for the missing generator

Status: **KILLED (cheap, exact toy + revelation/support obstruction).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair /
divisor class outside the known span, or a certificate none exists
(saturation). Pitch: cast each prime screen / Coleman disk / parity check
as a bidder with valuation v_i(candidate) = screen score, run a Vickrey–
Clarke–Groves (VCG) mechanism

  a* = argmax_{a in A} sum_i v_i(a),
  p_i = max_{a in A} sum_{k!=i} v_k(a) - sum_{k!=i} v_k(a*)   (externality),

hoping truthfulness (dominant-strategy incentive compatibility, DSIC)
forces screens to "reveal" the missing coset, Myerson monotonicity /
revenue-equivalence gives a canonical allocation, and VCG payments meter
each screen's marginal contribution like a delta_class defect.

Distinct from prior lanes: Shapley/Banzhaf allocation of kills (60 —
cooperative value division, no bids/IC), no-regret/Nash learning (70 —
dynamics, not mechanism design), Arrow/Condorcet/Borda aggregation (86 —
ordinal social choice, no payments/quasilinearity), Gale–Shapley stable
matching (149 — two-sided matching, no valuations), Gittins screen
scheduling (131), Dempster–Shafer fusion (169), and B1–B50 (none is
mechanism design / auction theory). VCG + revelation principle is new here.

## Cheap test (exact, run this lane, <1s Python/Fraction)

Toy: candidates {a=known-span, b=missing, c=other}, 3 screens with
valuations v = [[5,1,2],[1,4,2],[2,1,3]].

1. **VCG allocation is just weighted-sum argmax.** Welfare
   (a,b,c) = (8,6,7), winner a; VCG payments p = (2,0,0). That is exactly
   the existing sieve: score every candidate by summed screen scores and
   take the max. The auction layer adds payments, which are scalars
   computed *after* the winner is known; they cannot change a* or certify
   that b is/isn't a genuine generator. A high welfare for b would mean
   the screens already scored b highest — the sieve already worked.
2. **Support obstruction.** a* in A by definition. If A = enumerated
   candidates and b is missing from A (our actual situation), the winner
   is forced into {a,c} (toy: a, welfare 8 vs 7) no matter the bids,
   payments, or IC properties — a mechanism cannot allocate an outcome
   outside its feasible set. If instead A = whole Mumford box, computing
   argmax_{a in A} sum_i v_i(a) *is* evaluating every screen on every box
   element: the enumeration/saturation we wanted to avoid, now with
   payment bookkeeping on top. No middle ground exists in the formalism.
3. **Revelation principle = no producer power.** The principle says any
   equilibrium outcome of any mechanism is replicated by a direct DSIC
   mechanism reporting types. Contrapositive for us: the set of
   implementable outcome functions f(type profile) is a *subset* of all
   functions of the screen data (DSIC/Myerson monotonicity only restricts
   f). Primes do not have private types and do not misreport — there is
   no strategic agent, so IC is vacuous where it isn't restrictive.
   Hence mechanism design can never output more than an unrestricted
   algorithm reading the same screen outputs; exhibiting an f that
   outputs b is equivalent to already having a search that finds b.
   Data-processing, again: (a*, p) is a function of v, containing no
   information beyond v.
4. **IC actively excludes the rules we want.** Single-parameter DSIC
   requires allocation probability x(theta) nondecreasing in type theta
   (Myerson). Our discriminating rules are typically window/residue
   rules — e.g. "candidate survives iff Coleman log lands in one disk /
   score in an intermediate band" — toy x = (0,1,0) over theta = (0,1,2),
   1 monotonicity violation, hence not DSIC-implementable at any payment
   rule. Imposing mechanism-design axioms throws away exactly the
   non-monotone screens (parity, residue, disk-membership) that do the
   real killing in H2.
5. **Payments are many-to-one, not a defect invariant.** Brute force over
   all 4^6 = 4096 two-screen/three-candidate valuation profiles with
   entries in {0,1,2,3}: only 24 distinct (winner, payments) pairs,
   4072 collisions. So p cannot meter delta_class / saturation defect:
   wildly different screen configurations (different survivor structure)
   give identical payments. Revenue-equivalence makes this structural,
   not a toy artefact — payments are pinned down by the allocation rule
   up to constants, carrying no independent arithmetic content.

## Verdict

KILLED as a producer and as a certificate. VCG = weighted sieve argmax
plus post-hoc scalars; support is confined to the feasible set we must
already enumerate; revelation principle shows IC only shrinks the class
of outcome functions of data we already have; Myerson monotonicity
excludes our actual non-monotone screens; payments are many-to-one and
cannot serve as delta_class. Sole residue — pricing screens by marginal
externality to schedule them — is Shapley (60) / Gittins (131) territory
already covered, and scheduling is not a generator. Do not revive under
auction/mechanism-design/Myerson/VCG names. closes=0, delta_paid=0.

## Friction
- 166 moonshot files present, numbering has gaps (170 absent, 172 is a
  placeholder from a parallel lane); distinctness checked by scanning all
  titles 1-169 plus grep for mechanism/Vickrey/VCG/revelation (no hits)
  rather than trusting the count.
- Nearest neighbours (60 Shapley, 70 Nash, 86 social choice, 149
  Gale-Shapley) are close enough that the distinctness paragraph had to
  be explicit; title-only scanning nearly conflated 60 with this lane.
