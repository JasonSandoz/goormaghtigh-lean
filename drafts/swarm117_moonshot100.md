# swarm119 lane11 moonshot100 — Discrete tomography / finite-field Radon transform for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.
Stub was written first per brief, then filled. A killed moonshot is not
progress: H2 OPEN, delta_paid=0, closes=0, GRH labels whole; nothing here
moves span/saturation/Coleman/delta.

## Distinctness

Not in B1–B50 (`drafts/theories/` + `drafts/theories2/`) and not in
swarm117 moonshots 1–99 (titles checked on disk; 99 was a sibling stub,
94–98 are QEC-decoding / permanent / Ehrhart / causal-inference / Morse).
Grep for `Radon|tomography|line sum` over `drafts/*.md`,
`drafts/theories/*.md`, `drafts/theories2/*.md`: no hits for this route
(only unrelated `line sum` strings in two non-moonshot notes). Nearest
neighbours, and why this is not them: moonshot28 (Boolean Fourier/Walsh —
spectrum of the predicate, not geometric projections), moonshot21
(digit DP / transfer matrix — sequential state, not line sums),
moonshot33 (A*/branch-and-bound on the coefficient tree), moonshot58
(Bernstein batch gcd — screening many candidates at once, not aggregating
predicate values over lines), moonshot75 (streaming sketches / random
projections — linear sketches of a known vector, whereas here the unknown
is a point mass and the data would be exact line sums). This lane is
specifically: recover the missing generator's coefficient vector from
Radon-type line/hyperplane sums of the hit predicate over the Mumford box.

## The idea (steelmanned)

Live gap-1 territory per `drafts/swarm116_moonshot_ledger.md`: C19 span
5/6 (missing `c5+c6=1`), with whole boxes already exhausted at hits=0
(e.g. deg12/14/15/16 w7/w9 slices) and the next territory priced but not
executed (deg17 w7 |3| present, box 2,110,524,416). Model the unknown
generator as a point mass `P(u) = 1` at one coefficient vector `u*` in the
box `B ⊂ Z^d`, `P = 0` elsewhere (hit predicate: `u` lifts to a Mumford
divisor whose Selmer coords raise the span). Discrete tomography says a
point mass — indeed any finite set — is recoverable from its line sums
(Radon projections) in enough directions: axis projections alone locate a
single point exactly, and finite-field Radon inversion over `F_p^d`
recovers a function from all line sums by explicit formulas. If line sums
over the coefficient box were cheap aggregate data (the way X-ray
projections are cheap relative to voxel count), `O(d)` directions would
localise `u*` in the unsearched deg17 box without enumerating its
2.1×10^9 points, and the banked hits=0 subbox counts would serve as
already-measured projections.

## Cheap test (run, python3, <1s)

Toy model: `d=3`, coeffs `-2..2`, `|B|=125`, one planted hit.

1. **No aggregate oracle exists, and simulating one is dominated by direct
   search (the kill).** In imaging, a line sum is measured in one shot.
   Here the only access to `P` is pointwise evaluation (the screen:
   does this `u` lift / raise span?), and `P` is a nonlinear arithmetic
   predicate (existence of `v` with the Mumford congruence, plus the
   span-raising coord condition) — there is no formula for
   `Σ_{u∈line} P(u)` cheaper than evaluating the summands; producing one
   would be new arithmetic, not tomography. Pointwise simulation numbers:
   direct scan worst 125 evals (expected 63); all axis Radon projections
   cost **375 = d·|B|** evals and only then localise the point (1 nonzero
   line per direction); one direction costs 125 evals and still leaves a
   full line of 5 candidates. Worse, simulation is *strictly* dominated:
   any line/box sum whose support contains `u*`, computed pointwise,
   evaluates `P(u*)=1` en route — so the moment simulated tomography data
   becomes informative, direct search has already found the generator.
   Tomography adds bookkeeping on top of enumeration, never subtracts.
2. **The banked data are exactly the uninformative projections.** Every
   exhausted box in the ledger has hits=0, i.e. every known subbox sum is
   0. Zero sums on the searched region are consistent with `u*` at *any*
   unsearched point: for the priced deg17 w7 |3| box that is
   2,110,524,416 consistent locations — zero localisation gained from all
   banked projections combined. (This is just restating that exclusion
   ≠ localisation; tomography has no inversion to run on all-zero data
   over a proper subset.)
3. **Even with free projections, uniqueness is fragile beyond the
   point-mass case.** Switching components: `[[1,0],[0,1]]` and
   `[[0,1],[1,0]]` have identical row sums (1,1) and column sums (1,1).
   So if a box contained ≥2 raising hits (not excluded a priori — cf.
   t17's two crack30 hits), axis tomography could not distinguish the
   true configuration from ghosts without extra directions, each of which
   costs another `|B|` simulated evals by point 1. Finite-field Radon
   over `F_p^d` has the same issue in worse form: line sums mod `p`
   cannot even distinguish 0 hits from `p` hits on a line.
4. **The algebraic escape hatch collapses to killed neighbours.** A
   genuinely cheap line sum would need `P` expressed as a low-degree
   polynomial / sparse Fourier expansion over the box so sums collapse
   algebraically. That is precisely moonshot12 (Gröbner/XL on the MQ
   system), moonshot28 (Walsh spectrum / Goldreich–Levin), and
   moonshot44 (slice rank) — all already tested. Tomography itself
   supplies no such expression; it assumes the projections as input.

## Verdict

**KILLED** (structural, cheap test above). Discrete tomography/Radon
inversion is a method for inverting cheap aggregate measurements; this
problem has no aggregate measurement — only a pointwise arithmetic
predicate — and simulating the projections costs `d·|B|` evaluations
while evaluating the hit itself en route, strictly worse than the direct
screens already banked. The existing hits=0 data are all-zero projections
consistent with ~2.1×10^9 locations in the next C19 box. Do not staff
Radon/tomography/projection-inversion variants for the gap-1 slices; the
only live content (cheap algebraic line sums) is already owned by
moonshots 12/28/44. This buys nothing toward closing H2: no generator, no
bound, no certificate — it only closes off one more search formalism.

## Friction footer

- Friction: moonshot numbering on disk is racy under parallel lanes
  (99 still a stub, 101–106 already present while filling 100); title
  scan had to include >100 siblings to avoid collision (phase retrieval
  and cut-and-project were already taken there). Smallest fix: briefs
  should name 2–3 reserved fallback topics or a shared title-claim file
  lanes append to before testing.
- Friction: sibling moonshot95 quotes span state (t18 10/11) that the
  swarm116 ledger supersedes (t18 11/11, t17 5/5 computed); used ledger
  ceilings here. Fix already known: quote ledger, not sibling headers.
- No Lean/GHA/git run; only write is this file. Test was inline python3.
