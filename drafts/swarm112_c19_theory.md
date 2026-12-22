# swarm112 — C19 gap-1: theory routes to a c5+c6=1 generator beyond Mumford box search

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS-heavy run by author;
read `swarm108_t18_c19_enlarged_feasibility.md`, `swarm110_saturation_pricing.md`,
`c19_generator_search_design.md`, headers of crack14–16/18–20/22/25/27/30/32–34,
`orbit_coords.py`, `unit_laws.py`, `c19_selmer_export.json` keys/flags.
H2 OPEN; `delta_paid=0`, `closes=0`. Prices in swarm slots (1 slot ≈ one
light subagent run ≤300s), caps frozen, judgement not guarantees.
No Magma anywhere (no licence).

## 0. State and target, exact

C19: `X^2 = f(y)`, `f = 1+4y+…+4y^37`, g=18. Computed kernel
kerDim=6, **kerDimUpper=7, isoUsed=1, GRH=1** (bnfcertify never run,
deg-37 field K, unit rank 18, ambientDim=52). Known span **5/6**,
basis D0, D5, D7, D14 (u=Φ₁₄, v=1+2y²+2y⁴), crack20 hit
(u=y⁷−y⁶−1, coords [1,1,1,1,1,1]); span = {c : c5+c6=0} (indices 4,5).
**Closing generator ⇔ any rational divisor class with c5+c6=1.**
Even then: span 6/6 inside a possibly-deficient kernel — enlarged-Γ
cond2 row stays iso-gated (swarm108 §3); C19 cond2 already landed via
q_computed and must not be displaced. Value of the hit = retiring
S1b/q dependence + Coleman/saturation input, not cond2 itself.
That repricing matters for how much theory spend is rational (§7).

Dead/staffed box territory (do not re-price as new): ternary u every
deg 5..18 (crack19/21/22); sparse w≤4 |c|≤3 deg≤g (crack20);
|c|=2-present sparse deg13..18 w≤6 + w7 deg13..16 (crack25/27);
deg5..12 w5..8 |2|-present, w9, w10 (crack30/32/34), w5..6
|3|-present (crack33); deg≤4 boxes (mumford_gap); cyclotomic orbit
general-v d≤600 norm screen, shifted/scaled orbits m≤240
(crack14–16); small-v factorisation dense deg≤4 / half-int / sparse
(crack18). **Every one of these searches monic integer u of deg ≤ g,
or a cyclotomic-shaped u.** The routes below attack exactly the
complement of that shape assumption, or invert the problem.

Existence prior: span 5 ⇒ r≥5; if computed s=6 is true and
Cassels–Tate parity s−r even (labelled bridge, c19 design §0), then
r=6 and a c5+c6=1 class **exists** — search failure is a height/shape
statement, never non-existence. Conversely if iso discharge finds
s=7, target functional itself changes; every route below must
re-derive its target from the then-current export (kill criterion
K0, global).

## 1. R1 — Inverse descent: α-targeted representative reduction (units) ★ cheapest theory

Invert δ instead of scanning u. The missing coset is a specific
element: α = ambient combination for kernel coords e5 (any rep with
c5+c6=1), read off `c19_selmer_export.json` kernelBasis ×
ambientGeneratorCoeffs — explicit element of K*/squares, S-unit
supported. A closing generator exists iff some square multiple
α·β² (β∈K*) equals (−1)^m u(θ), u monic deg m≤18, **and** f mod u
is a square in Q[y]/(u). Search over β, not u:

- β restricted to the unit lattice first: export already carries 18
  explicit fundamental units (a1..a18, GRH-discovered; verification
  of explicit elements is unconditional, crack23_units_k18 pattern
  at K18). Objective: minimise height/sparsity of α·(unit combo)²
  written in the θ-power basis — LLL/CVP on the 18-dim log-embedding
  lattice plus coefficient-height penalty, then test each reduced
  representative for (i) deg ≤18 in θ (top 19 coeffs vanish — a
  codimension-19 condition, so expect to also vary β over S-unit /
  ideal representatives, not units alone), (ii) monic-up-to-square
  leading coeff, (iii) f-square test exact.
- Honest dimension count: units give 18 dims against 19 vanishing
  conditions + shape constraints — unit-only reduction is
  **generically insufficient**; it is a height-reduction pre-step
  that prices whether α has any small representative at all. The
  full version varies β over principal ideals of small norm
  (class group trivial under GRH; ideal sqrt of (α) up to S-primes):
  β from generators of ideals a with a² ≈ (α)·(S-ideal), a of norm
  ≤ B. That is the classical fake-Selmer→divisor reconstruction and
  the only route here that is *complete in principle* at bounded B.
- Price: α extraction + unit verification + LLL reduction = 1 light
  slot (exact integer arithmetic, no bnfinit). Ideal-norm sweep
  B≤10⁶-ish in PARI (ideals in deg-37 field, not bnfcertify) =
  1–2 medium slots, needs cap-aware dispatch, not this lane.
- Kill: K1a reduced representatives all have θ-degree ≥19 with
  height not improving over α itself after full unit-lattice LLL ⇒
  unit-only variant dead, do not iterate. K1b ideal sweep to stated
  B finds no β with deg≤18 + f-square ⇒ dead at that B; larger B is
  a new claim requiring re-pricing against §7, not a continuation.
- Payoff if hit: (u,v) exact record + coords c5+c6=1 by construction;
  still iso-gated for cond2, GRH labels whole.

## 2. R2 — Non-monic / denominator u (the box blind spot) ★ cheapest search-shaped

All crack boxes assume u monic in Z[y]. Reduced Mumford u is monic
in **Q**[y]; y-coordinates of the divisor need not be algebraic
integers, so u may have denominators — equivalently primitive
integer U = a·u with leading coeff a>1. Nothing searched touches
a≥2. Screens adapt: simple-bad-root screen unchanged in shape
(root r of U mod p, p∤a·denoms — denominator caveat as crack16,
require ≥3 witness primes or exact survivor check); norm condition
becomes Norm(f mod U) = a^{?}·square — derive exponent once,
assert on planted controls (scale crack20/D14 u by a=2,3 and
recover). Search sparse U, a∈{2,3,4}, deg 5..18, w≤7, coeffs
|c|≤2: count ≈ (a-choices)×(crack25/27-scale cells) — price
2–3 light slots for a=2 w≤6 deg13..18 + deg5..12 w5..8, i.e.
mirror the two cheapest dead monic cells at a=2 first.
Kill: those two cells empty ⇒ a=2 sparse shape dead at that weight;
a≥3 or w≥8 only on a positive height signal from R1 (e.g. reduced
α representative has leading coeff divisible by a²·a′). Do not
blanket-scan a — denominator height is exactly what R1 measures.

## 3. R3 — Unreduced representatives, deg 19..36 sparse

Reduced deg ≤18 always exists but its coefficients can be far larger
than an unreduced representative's (sum of two small orbit-type
divisors, or one deg-19..36 sparse u with u | v²−f, deg v≤18,
quotient deg 37−m). Cyclotomic u in this range is dead (crack15,
φ(d)≤36 screened); sparse non-cyclotomic is not: ternary/sparse
w≤7, |c|≤2, deg19..36 counts are crack25-cell-sized
(C(35,6)·(4⁷−2⁷) is too big at w7/deg36 — cap w≤6 or deg≤28,
price per cell before dispatch, ~1 slot per ~10⁸ candidates at
realised 0.4–1.1M/s). Scoring identical (δ coords, c5+c6 test);
hit owes Mumford reduction only for Coleman logs, not for span
(swarm110 §2 basis-only note). Kill: w≤6 deg19..28 empty ⇒ dead;
deg29..36/w7 only if R1 height data suggests unreduced shape.
Prior: moderate-low — crack20's hit was deg7; but this is the only
deg>g territory not already screened, and cells are cheap.

## 4. R4 — Orbit variants beyond crack14–16

Dead: Φ_d(y), Φ_d(y+c) c=±1..3, Φ_d(cy) c=±2,±3 (m≤240), sparse-v
cyclotomic. Live variants, all exact-screenable by norm-square +
nfeltissquare-style survivor check, 1 light slot total:
(a) Möbius orbits y=(aζ_d+b)/(cζ_d+e), small ints |a|,|b|,|c|,|e|≤2,
    φ(d)≤18 — u = resultant-shaped minimal polynomial, deg φ(d);
(b) composed u=Φ_d(y^k), k=2,3, φ(d)·k≤36 (includes radical-orbit
    shapes not of trinomial form);
(c) v-first structured families crack18 didn't staff: v=2R_k(y)+c
    and v=2(y^k+…+y^l)+c (repunit partial sums — f itself is
    4R₃₈−3, so v²−f factorisation has algebraic reason to split),
    k≤18, c∈{−3..3}: factor v²−f over Z exactly, score factors.
Kill: all three families empty of c5+c6=1 ⇒ orbit-variant route
closed at C19; do not extend coefficient ranges without an identity
reason (that degenerates into box search with worse constants).
Prior: low individually, but (c) is nearly free and D14 itself was
an orbit-variant accident — the family has form.

## 5. R5 — Descent via homogeneous space / twist point search

α (R1) defines a 2-covering homogeneous space; a rational point on
it is the generator. Genus-18 twist point search has no quotient
structure to exploit (only hyperelliptic involution; f has no
reciprocal/shift symmetry — verify automorphism group once, 1 light
slot shared with R4 setup, kill R5-structure hopes if trivial as
expected). Rational-point search on the twist via height scan is
box search in worse coordinates; p-adic lattice (Siksek-style)
descent needs MW lattice + reduction data at several primes and is
a multi-week theory formalisation, not a slot. **Price: do not
staff.** Kill criterion is pre-emptive: staff only if R1 produces a
small α representative making the covering explicitly low-height,
or if iso discharge changes s and reopens the whole slice anyway.

## 6. R6 — Height/regulator bound to price (or kill) all searching

Compute canonical-height pairing of the 5 known generators
(Sage/PARI height machinery on deg-18 Jacobian — medium CAS slot,
cap-aware) and bound the missing generator's height via regulator
lower bounds / lattice determinant given r=6, s=6 parity prior.
Output is not a generator; it is a **stopping rule**: if implied
Mumford coefficient bound is ≫ box frontier (say H≥10 at deg≥13),
all further box cells are irrational spend and R1/R2 are the only
live routes; if bound is small (H≤3), it tells R2/R3 exactly which
cells to staff. Price 1–2 medium slots. Kill: height machinery
fails to converge at g=18 within cap ⇒ record and stop, do not
escalate precision blindly. Note GRH/parity labels ride the bound;
it prices search, it proves nothing about H2.

## 7. Ranking and spend discipline

| route | price | prior | completeness |
|---|---|---|---|
| R1 α+units reduction (then ideal sweep) | 1 light (+1–2 med) | medium | complete in principle at bounded B |
| R2 non-monic a=2 mirror cells | 2–3 light | medium | shape-complete at stated cells |
| R4 orbit variants (a)(b)(c) | 1 light | low | family-complete |
| R3 unreduced sparse deg19..28 w≤6 | 1–2 light | low-med | shape-complete at stated cells |
| R6 height bound | 1–2 med | n/a (pricing) | stopping rule only |
| R5 twist/lattice descent | — | — | do not staff |

Order: R1-light and R4 in parallel (disjoint, both 1 slot) → R2 a=2
cells informed by R1 height data → R3 → R6 only if R1–R4 empty and
box spend is proposed again. Ceiling on total theory spend before
re-decision: ~6 light + 2 medium slots. Rationale for ceiling:
C19 cond2 is already landed (q_computed); this generator retires
S1b dependence and feeds Coleman/saturation, it does not close a
leaf — spend beyond the ceiling needs Jason-level reprioritisation
against t16/t17 cond2 and delta_class, which do gate leaves.
Global kills: K0 iso discharge changes kerDim/functional ⇒ all
targets re-derived before any slot runs. Any hit lands only as
machine-checkable (u, v, coords) record with exact division +
independent coords recomputation (swarm108 friction rule); header-
only hits are not quotable. GRH=1, isoUsed=1, kerDimUpper=7 labels
ride every claim; saturation/Coleman/delta_class owed regardless.

RESULT swarm112_c19_theory span=5/6 closing_test=c5+c6=1 routes=6 staff=R1,R4_then_R2,R3 ceiling=6light+2med do_not_staff=R5 grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: crack30–34 spent five slots widening monic-integer
deg≤g boxes while the shape assumption itself (monic, integral,
reduced) was never priced as a hypothesis — each new cell was
cheaper to staff than the theory question, so the swarm optimised
cell throughput over shape coverage. Smallest fixing rule: before
the third consecutive box cell at one slice, one slot must price
the complement of the box's shape assumptions (denominators,
unreduced degree, inverse-descent target) with kill criteria, as
here. Measure: next gap slice gets its shape-complement sheet by
box cell 3, and no slice accumulates ≥5 same-shape cells without one.
