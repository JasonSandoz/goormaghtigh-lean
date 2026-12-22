# swarm119 moonshot160 (swarm117 series) — Petri nets / vector addition systems (Karp–Miller coverability, Dickson well-quasi-order) for the missing generator

Date: 2026-12-21. Scope: one new moonshot, cheap live/killed test only.
No Lean, no GHA, no git.

## Distinctness

Petri-net / vector-addition-system (VAS) reachability and Karp–Miller
coverability are not among B1–B50 or swarm117 moonshots 1–159: a grep for
`Petri|vector addition|Karp.Miller|coverability|Dickson` over
`drafts/*.md`, `drafts/theories/*.md`, `drafts/theories2/*.md` returns
nothing for this technique. Nearest neighbours are different tools:
finite-state digit DP / transfer-matrix automaton (21, a finite automaton
over digits — no well-quasi-order, no monotonicity), ROBDD knowledge
compilation (22, Boolean-function representation), CDCL/SMT bit-blasting
(7, solver search), chip-firing/sandpile (71, a specific dynamical system
on a cube, not reachability theory), abstract interpretation (132/133,
Galois-connection abstraction). None uses Dickson's lemma / monotonicity
of token counts, which is the whole content of the pitch below — and, it
turns out, the whole obstruction.

## The pitch

Target: the gap-1 orbit-span slices (t12 6/7 claimed, t17 4/5, t18 10/11,
C19 5/6 in the banked coordinates), where one more independent generator
(e.g. C19 missing functional `c5+c6=1`) or a saturation certificate is
owed. Encode a Mumford candidate `u` by its coefficient vector
`c ∈ Z^d` (shifted by `+3` to make counters nonnegative, `d ≈ 13–17` at
the hard slices) as a marking of a Petri net with one place per
coefficient. Transitions increment/decrement one coefficient. Then ask
either (a) *coverability*: can a marking `≥` some target be reached
(Karp–Miller tree, decidable by Dickson well-quasi-ordering of `N^d`), or
(b) *exact reachability* of a marking satisfying the missing functional
and all prime screens (VAS reachability, decidable — Leroux — but with
Ackermannian complexity in the dimension; coverability alone is
EXPSPACE-complete). Hope: monotonicity/well-quasi-order finiteness gives
a terminating search or a finite antichain certificate that no missing
generator exists in the box, cheaper than enumerating boxes of size
`10^8–10^9` already killed cell-by-cell.

## Cheap test (executed, toy + structural)

The screens that define a survivor are *periodic*, not monotone: a mod-`p`
screen condition on coefficients repeats with period `p` and is not
upward-closed in the product order. Coverability only ever decides
upward-closed queries (`≥ target`), so it answers the wrong question.
Toy check (pure Python, analogue of one mod-`p` screen on two
coefficients, `P(a,b) : a²+2b+3 ≡ 0 (mod 7)` on a `21×21` box):

```
toy p=7 box=21x21 |P|=63 upward_step_violations=114/123
minimal_elements_in_box [(0, 2), (2, 0)]
upward_closure_size=437 false_positives=374
prod_first10_primes 6469693230
```

Reading: 114 of 123 single-token increments from a passing point leave
the passing set, so `P` is nowhere near upward-closed. Replacing `P` by
the upward closure of its minimal elements — the only thing a
Karp–Miller coverability query can express — covers 437 of 441 box
points, 374 of them false positives. The certificate would "cover"
essentially everything and certify nothing. This is generic, not a toy
artefact: any screen depending on `c mod p` with a step changing the
residue has the same violation at every passing point, in every
coordinate.

The two escapes both collapse to already-owned territory:

1. **Exact VAS reachability with target = survivors.** Circular: the
   target set must be listed to state the query, and listing it *is*
   solving the sieve. If instead the target is only the missing
   functional (a linear equation, e.g. `c5+c6=1`), reachability in the
   coefficient grid is trivial and screen-free — it returns box points,
   not generators.
2. **Encode screens in the net state.** Add places tracking residues
   mod each screen prime. The marking space then contains the product
   of residue systems (first ten primes alone: `6,469,693,230` residue
   combinations, before coefficients), i.e. exactly the finite-state
   sieve automaton of moonshot 21 / the ROBDD of 22, with VAS
   reachability's Ackermann-in-dimension worst case layered on top and
   no monotonicity left to exploit (residue places cycle; incrementing
   a counter can move *out* of the accepting residue, breaking the
   monotonicity Karp–Miller needs). Dickson's lemma gives termination
   of the coverability tree, not a usable bound: antichains in `N^d`
   for `d ≈ 13–17` are astronomically large in the worst case, and
   nothing in the Mumford data bounds the antichain below the box size
   already enumerated.

## Verdict: KILLED

Petri-net/VAS methods cannot produce or certify absence of the missing
generator. Coverability decides upward-closed queries; survivor sets
defined by periodic mod-`p` screens are not upward-closed (114/123 toy
violations; upward closure = 374/441 false positives). Exact
reachability is either circular (target = survivors), trivial
(target = linear functional only), or a re-encoding of the existing
finite-state sieve with worse complexity guarantees. No live residue:
the one thing VAS theory adds — monotonicity via Dickson — is precisely
the property the arithmetic screens lack. Do not revisit unless a future
slice's defining condition is genuinely monotone in some coefficient
order (no mod-`p` screen is), which would be a different problem.

Ceilings unchanged: H2 OPEN, `delta_paid=0`, `closes=0`, GRH labels
whole; this note moves no span, saturation, Coleman, or delta claim.

## Friction footer

- Friction: moonshots 155/157–159 were still being filled in parallel
  lanes during this check (158/159 title-only at read time), so
  distinctness rests on titles 1–159 plus keyword grep, not finished
  texts; a colliding in-flight lane would not be visible. Rule applied:
  write the title file first, grep the series for the technique name,
  then fill — as in moonshot156's footer.
- Friction: "reachability is decidable" sounds like progress until the
  query is stated precisely; the kill only appears once coverability
  (upward-closed) is separated from exact reachability (circular/trivial
  here). Rule: every imported decidability result must state the exact
  query class (cover vs exact vs bounded) and exhibit the target set
  without presupposing the answer, before any complexity claim.
- Cost: one title/grep pass + one 15-line toy enumeration; no
  Lean/GHA/git touched. RESULT moonshot160 verdict=KILLED
  upward_violations=114/123 false_positives=374/441 live=0 EXIT:0
