# swarm117 lane131 moonshot68 — Homogeneous dynamics: Ratner / Margulis unipotent-orbit equidistribution for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
python3). **A killed moonshot is not progress:** H2 OPEN, C19 span
5/6 (missing functional `c5+c6=1`, isoUsed=1, kerDimUpper=7,
GRH=1, per `drafts/swarm117_c19_gap.md`), delta_paid=0, closes=0,
all GRH labels whole.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..62}.md` present at
check time (58, 60, 63–67 absent — presumably in flight),
`theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/` (B1–B50 as represented there and in the
`b26_*.py` headers). Grep for
`ratner|margulis|lindenstrauss|horospherical|homogeneous dynamics|ergodic`
= 0 hits in all of those. `equidistribut*` occurs only in
moonshot23, which is Bilu/Yuan–Zhang small-points equidistribution
for polynomial dynamics on P¹ — a different theorem about a
different space. Nearest neighbours, all different mechanisms:
moonshot6 (expander/affine sieve — spectral gap on a finite graph,
not measure classification), moonshot23 (arithmetic dynamics),
moonshot45 (simulated annealing — stochastic, no rigidity),
moonshot47 (Brandt/isogeny graph). This lane is Ratner's theorem /
Margulis–Dani / Lindenstrauss measure rigidity: closures of
unipotent/diagonal-flow orbits in `SL_n(R)/SL_n(Z)` are algebraic
and equidistributed, plus effective versions (Eskin–Margulis–Mozes,
effective Duke).

## Idea (steelmanned)

C19: known orbit divisors span a hyperplane `S` (dim 5) of the
computed Selmer kernel `K` (dim 6); no generator with `c5+c6=1`
is banked despite ~2.81B dead w7|3| candidates at deg13–16.
Moonshot: stop searching boxes; flow. Embed Mumford coefficient
data `(u,v)` (monic `u`, deg `m ≤ g = 18`, `u | v² − f_19`) into a
homogeneous space — lattices via `SL_{2m}(R)/SL_{2m}(Z)`, or divisor
classes into the real torus `J(R)` — and let a diagonal/unipotent
flow (expanding the "missing" coefficient directions, contracting
the known-span ones) run. Ratner rigidity says the orbit closure
is a homogeneous algebraic piece; effective equidistribution says
the orbit visits every region of it at Haar frequency. So either
(i) the closure is everything and the orbit must produce points
arbitrarily deep in the missing direction, from which an exact
generator with `c5+c6=1` is extracted by rounding/return-time
arguments (the way effective Duke / Linnik-type results extract
arithmetic points from equidistribution), or (ii) the closure is a
proper algebraic subvariety, which would *explain* the gap —
proving the known span is trapped and the computed kernel is one
dimension too big. Either outcome moves C19; same shape at t12.

## Cheap test (run, inline python3, EXIT:0)

```text
|K| 64 |S| 32 quotient 2
m=7  coeff dim 2m=14 Mumford variety dim=m=7  codim=7  eps=1e-3 tube frac ~(2e-3)^7  =1.280e-19 return ~7.812e+18
m=12 coeff dim 2m=24 Mumford variety dim=m=12 codim=12 eps=1e-3 tube frac ~(2e-3)^12 =4.096e-33 return ~2.441e+32
m=18 coeff dim 2m=36 Mumford variety dim=m=18 codim=18 eps=1e-3 tube frac ~(2e-3)^18 =2.621e-49 return ~3.815e+48
J(R) dim18 eps=0.1 ball frac~(2eps)^18=2.621e-13 ; eps=0.01: 2.621e-31 ; eps=0.001: 2.621e-49
exact rational/divisor point: Haar measure 0; finite label set (64) in torus: measure 0
connected R-action on discrete F2 label: image connected => constant; label flips needed 1, possible 0
```

## Why it is killed (structural, three independent reasons)

1. **The target label is finite and discrete; flows are connected.**
   What must change is one bit: `c5+c6 ∈ F2`, on a 64-element set
   `K`. Any continuous action of a connected group (unipotent flow,
   diagonal flow, torus rotation) on a discrete set is constant.
   So the label can only be defined on a discrete subset of the
   homogeneous space (the integral/rational points satisfying the
   Mumford equations), and the flow spends Haar-almost-all its time
   off that subset, where the label does not exist. Ratner
   classifies the closure of the whole orbit; it says nothing
   about which discrete labels occur at the orbit's returns to a
   measure-zero arithmetic subset. Outcome (ii) also fails for the
   same reason: a proper algebraic orbit closure in coefficient
   space would be a statement about real `(u,v)`, not about the
   F2-functional — `S` being a hyperplane in `K` is not an algebraic
   subvariety of anything the flow acts on.
2. **The Mumford locus is thin: codimension `m`, measure zero.**
   `(u,v)` coefficient space has dimension `2m`; the locus
   `u | v² − f_19` is (via Mumford representation) `Sym^m C_19`-like,
   dimension `m`, codimension `m` (test above). Equidistribution in
   the ambient space therefore gives visit frequency ~`ε^m` to an
   `ε`-neighbourhood of the locus — at `m=18`, `ε=10⁻³`, a
   `2.6e-49` fraction, return time ~`3.8e48` — and frequency
   exactly 0 to the locus itself, let alone to rational points on
   it with a prescribed Selmer label. Effective equidistribution
   (Duke/Linnik style) extracts points only when the target is a
   *positive-measure / open* condition or a periodic orbit of a
   torus with controlled discriminant; here the target is a single
   coset in a finite F2-vector space, the opposite extreme. There
   is no rounding step: an approximate real `(u,v)` near the locus
   rounds to an integral pair that generically fails `u | v² − f_19`
   exactly, which is the whole content of being a generator.
3. **There is no group to flow with.** `C_19` has genus `g=18 ≥ 2`,
   so `Aut(C_19)` is finite (Hurwitz) — no positive-dimensional
   group acts on the curve. On `J_19` the connected automorphism
   component is translations; a translation preserving the origin
   and polarization is finite-order, and a general translation
   sends a rational divisor class to a non-rational one (label
   undefined, reason 1), while translation by a *rational* point
   whose class has `c5+c6=1` is exactly the missing generator —
   circular. In the lattice embedding, `SL_{2m}` does not preserve
   the Mumford equations or the Selmer local conditions, so the
   flow has no arithmetic meaning to rigidify; Ratner would
   classify closures of an orbit that was never constrained to the
   problem. Contrast the genuine applications (Oppenheim,
   Ratner–Margulis, effective Duke): there a group action preserves
   the arithmetic structure (a quadratic form, a torus orbit) and
   the conclusion is density/equidistribution of an already-existing
   orbit — here neither the action nor a starting point in the
   missing coset exists.

## Verdict

**KILLED.** Structural: connected flows cannot flip a discrete F2
label, the Mumford locus is codimension-`m` measure-zero so
equidistribution never lands on it (return ~`10^48` even to a
`10⁻³`-tube at `m=18`), and genus ≥ 2 leaves no positive-dimensional
group preserving the curve/Jacobian arithmetic — the only candidate
translation is the missing generator itself. Pays 0 toward span gap
/ delta_class / spectral tail. Do not re-dispatch as
"Ratner / Margulis / Lindenstrauss / horospherical / measure
rigidity / effective Duke" variants; moonshot23 (small-points
equidistribution) and moonshot6 (expander sieve) remain the
distinct, already-killed neighbours.

## Friction footer

- Friction: distinctness required scanning 60+ moonshot titles plus
  theories/theories2 by grep, and moonshots 58, 60, 63–67 were
  absent from `drafts/` at check time, so "distinct from swarm117
  moonshots" is only verifiable against files already landed
  (same friction as moonshots 57/61 — still unfixed).
- Rule that would help: parent appends each dispatched moonshot's
  one-line title+verdict to a single ledger before launching the
  lane; briefs cite the ledger instead of requiring a directory scan.
- No Lean/GHA/git used; only this file written.
