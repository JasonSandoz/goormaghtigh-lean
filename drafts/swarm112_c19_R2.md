# swarm112 — C19 R2: non-monic / denominator `u`, `a=2` design + pricing

Date: 2026-12-21. Light design only: no git/Lean/GHA/CAS/search run by
author. Per `drafts/swarm112_c19_theory.md` §2 (R2), informed by the
R1 K1a kill (`drafts/swarm112_c19_R1.py`, `drafts/swarm112_c19_R1_lll.py`:
unit-square representatives of the missing coset plateau at height
≥17 bits, target shape unreachable by unit-only β; this sheet does not
re-run that verdict). H2 OPEN; `delta_paid=0`, `closes=0`. Prices in
swarm slots (1 slot ≈ one light subagent run ≤300s), caps frozen,
judgement not guarantees. No Magma anywhere (no licence).

## 0. State and target, exact

C19: `X^2 = f(y)`, `f = 1+4y+…+4y^37`, g=18. Computed kernel
kerDim=6, **kerDimUpper=7, isoUsed=1, GRH=1** (bnfcertify never run,
deg-37 field K, unit rank 18, ambientDim=52). Known span **5/6**
(D0, D5, D7, D14, crack20 hit `u=y^7−y^6−1`, coords `[1,1,1,1,1,1]`);
span = `{c : c5+c6=0}` (indices 4,5). **Closing generator ⇔ any
rational divisor class with c5+c6=1.** Even then span is 6/6 inside a
possibly-deficient kernel: enlarged-Γ cond2 stays iso-gated, C19 cond2
already landed via q_computed and must not be displaced. Value of a
hit = retiring S1b/q dependence + Coleman/saturation input, not cond2
itself (theory §0/§7). Global kill **K0**: if iso discharge changes
kerDim or the functional, every target below is re-derived from the
then-current export before any slot runs.

All dead C19 box territory searches **monic integer** `u`, deg ≤ g
(theory §0 inventory: ternary, sparse `|c|≤2/3`, cyclotomic orbits,
small-v). R2 attacks the shape complement: reduced Mumford `u` is
monic in **Q**[y], but y-coordinates need not be algebraic integers,
so `u` may have denominators. Write the primitive integer form
`U = a·u`, `a = lc(U) > 1`. This sheet designs/prices **`a=2` only**.

## 1. The a=2 box, disjointness, coverage map

Search object: primitive `U = 2y^m + Σ_{i<m} c_i y^i`, `1 ≤ m ≤ 18`,
`c_i ∈ {−2,−1,0,1,2}`, `c_0 ≠ 0`, weight `w` = number of nonzero
lower coeffs (crack25 convention; leading coeff not counted), such
that `f` is a square in `Q[y]/(U)` — equivalently `U | v^2 − f` over
Q for some `v ∈ Q[y]`, deg v < m (v denominators unbounded a priori;
exact reconstruction in §3 handles them). Then `u = U/2` is the monic
Mumford polynomial, coeffs in `{−1,−1/2,0,1/2,1}`: denominator
exactly 2 somewhere, u-height ≤ 1.

Disjointness is one clean condition: `U` primitive with lc 2 ⇔
**at least one lower coeff odd**. If all `c_i` are even, `U = 2u`
with `u` monic integer — already-searched territory, excluded. So
"≥1 odd present" replaces crack25's "≥1 |c|=2 present", and the
assignment count per position set is identical in form:
`4^w − 2^w` (all assignments minus all-even `c_i = ±2`). Every
candidate is therefore genuinely outside every monic box, at exactly
the monic mirror-cell counts. This is the cheapest possible price
for the denominator shape: no count penalty at all.

`c_0 = 0` exclusion, justified as in crack25 and closed under the
coverage map below: `U = y^k U'`, `c_0(U') ≠ 0`, divisor coords of
`U` = coords of `U'` plus `±k·coords(D0)` (root y=0, v(0)=±1), and
D0 lies in the known span (c5+c6=0), so raising status of `U` equals
that of `U'`, which sits in a covered cell of degree `m−k`, same
weight (boundary check: m=13,w=6 → deg12,w6 in cell B; m=18,w=6 →
deg17,w6 in cell A). No raising hit is lost by `c_0 ≠ 0`.

Cells (theory §2 mirror cells, plus one completion the mirror
omits):

| cell | degrees | weights | count |
|---|---|---|---|
| A | 13..18 | w=1..6 | 79,488,304 |
| B | 5..12 | w=5..8 | 49,699,584 |
| C | 5..12 | w=1..4 | 131,392 |
| C0 | 1..4 | dense \|c\|≤2, c₀≠0, ≥1 odd | 544 |

Count formula per (m,w): `C(m−1,w−1)·(4^w−2^w)` (c₀ forced nonzero,
choose remaining w−1 support positions from m−1, assignments with
≥1 odd). Cell A total equals crack25's executed core count and
cell B equals crack30's C19 count, as the mirror argument predicts.
Per-degree A: 3.74M, 5.97M, 9.16M, 13.58M, 19.56M, 27.48M
(m=13..18). Per-degree B dominated by m=12 (31.24M) and m=11
(12.47M).

Cell C/C0 are **not** in the theory sheet's mirror pricing and must
be added: crack20's sparse w≤4 search was monic-only, so a=2
trinomial/quadrinomial shapes at deg 5..12 — exactly the shape of
the crack20 hit itself (lower weight 2) — are unsearched, and they
cost 0.13M candidates total. Mirroring only the two dead monic
cells would leave the highest-prior a=2 shapes (sparse, low degree)
uncovered for no saving. With C/C0, coverage is: deg1..4 dense
|c|≤2; deg5..12 w≤8; deg13..18 w≤6. **Uncovered a=2 territory,
stated plainly:** deg5..12 w9..12 (193,777,664), deg13..18 w7..18
(w7 alone 504,456,192), |c|≥3 at any weight, a≥3 at any shape.
Absence in the executed cells proves nothing beyond them.

## 2. What the R1 K1a kill does and does not imply for a=2

R1 extracted α = product of `a_i`, i ∈ [1,2,3,6,7,9,10,13,15,17]
(e5 coset, c5+c6=1), an explicit unit; greedy reduction plateaued at
height_bits=19, deg_z=36, top17 all nonzero; LLL/CVP + anisotropic
height-box enumeration then killed K1a: **no unit-square
representative `α·β²` (β in the unit lattice) has height ≤16 bits**
(modulo GRH completeness of a1..a18), and the rigid target shape
(deg_z≤19, ±1 coeffs) is outside the CVP radius. Unit-only inverse
descent is dead; the live R1 continuation is the ideal sweep.

Three consequences for R2, carefully separated:

1. **K1a does not exclude an a=2 hit.** A raising a=2 divisor has
   δ(D) = (−1)^m U(θ)/2, a representative of height ≤1 bit in
   u-coeffs — but δ(D) = α·γ² with γ ∈ K* generally **non-unit**:
   K1a constrains only the unit-square orbit of α, and γ carries
   the ideal part. The a=2 shape concentrates that non-unitness at
   the prime 2 (leading coeff), which is precisely the part of the
   problem unit reduction cannot see. R2 is not a re-run of a killed
   route in different coordinates; it searches the complement of
   the killed reachable set.
2. **K1a gives no positive signal for a≥3 or larger w.** Theory §2:
   "a≥3 or w≥8 only on a positive height signal from R1 (e.g.
   reduced α representative has leading coeff divisible by a²·a′)".
   K1a is a negative result (plateau, no small representative), so
   that gate stays shut. a=2 mirror cells are staffed because they
   are the cheapest shape-complement cells at monic-mirror counts,
   not because R1 points at denominators. Extension cells (§6)
   need a different signal: ideal-sweep output, R6 height bound,
   or populated a=2 survivor statistics.
3. **Prior stays low-medium, honestly.** α itself is 53 bits,
   reduced plateau ~19 bits: nothing suggests the missing generator
   has u-height ≤1. The a=2 box is optimistic-height. Its defence
   is price (2 light slots, §4) and shape-completeness at the stated
   cells — it closes the denominator blind spot at sparse weight
   permanently, whichever way it lands — inside the theory §7
   ceiling (~6 light + 2 medium total before re-decision).

One correction to carry into implementation, derived here and to be
asserted on controls (§5): R1's header states unit-only β forces
`Res(u,v)=±2`. Under the orbit_coords δ convention
`δ(D)=(−1)^m u(θ)`, θ a root of f (lc f = 4, deg f = 37):
`N(δ) = Res(u,f)/4^m = Res(u,v)^2/4^m` (using `u | v^2−f`), so a
unit representative forces **`|Res(u,v)| = 2^m`**, not 2. This does
not revive K1a (the height-box exclusion is independent of the
resultant value), but it changes the falsifiable prediction on any
R2 hit: if a raising a=2 hit has `|Res(u,v)| ≠ 2^m` (u=U/2), its γ
is provably non-unit, consistent with K1a; if `|Res(u,v)| = 2^m`,
γ has norm ±1 and the hit must be checked against the K1a height
box explicitly (γ ideal nontrivial or GRH-completeness failure are
the only reconciliations). Record `Res(u,v)` on every hit.

## 3. Screens and exact decision (adaptations, each derived)

Reuse crack25/27 sparse generation + screens, crack19 batch
determinant, R4 `square_decision`, orbit_coords scoring. Exactly
four adaptations; everything else verbatim.

**(a) Simple-bad-root screen — unchanged primes, leading term 2r^m.**
Primes 5..101 (24 primes), all odd, so p ∤ a=2 and deg U mod p = m.
Claim: if `U | v^2−f` over Q (separable or not) then U mod p has no
simple root r with f(r) a nonzero non-residue mod p. Proof as
crack25: simple root lifts by Hensel to α ∈ Z_p (U ∈ Z[y]), then
f(α) = v(α)^2 in Q_p with f(α) ∈ Z_p, f(α) ≢ 0 mod p, so f(r) is a
QR mod p. v denominators are irrelevant (v(α) ∈ Q_p regardless).
Multiple bad roots allowed (superset allowance, no hit lost).
**p=2 is forbidden**: a≡0 mod 2 drops the degree and voids the
argument; existing prime list already excludes it — assert, don't
assume, in code. Implementation delta: precompute `2·r^m mod p`
instead of `r^m`; sparse support-only evaluation otherwise identical
cost.

**(b) Norm screen — exponent derived, implementation is a rescale.**
Necessary condition: `Norm_{Q[y]/(U)}(f)` is a square in Q (it
equals Norm(v)^2, separable or not). With lc(U)=a, deg f=37:
`Norm(f mod U) = Res(U,f)/a^37`. For a=2: square ⇔ `Res(U,f)·2` is
a square in Q (multiply by the square 2^38) — the R4 screen form
`Res(U,f)·lc(U)` square, exponent now derived not quoted. Mod p
(p odd): `Q[y]/(U) ≅ Q[y]/(u)`, u=U/2, and over F_p the same with
u ≡ U·2^{−1} mod p. So the crack19 batch determinant runs verbatim
on coeffs scaled by inv2 mod p, QR-or-0 test unchanged, primes
101..149. No new determinant code; one modular rescale per
candidate batch.

**(c) Exact survivor decision — R4 square_decision per factor.**
Factor U over Z exactly (primitive, so factors primitive, lc product
2: each irreducible factor has lc 1 or 2). Per distinct irreducible
factor w: (1) f mod w = 0 ⇒ ramified flag; (2) exact norm
`Res(w,f)/lc(w)^37` must be a square in Q; (3) local obstruction at
primes p ∤ lc(w), w squarefree mod p, f non-square mod some factor
of w mod p ⇒ f non-square in Q[y]/(w); (4) survivors: Hensel Newton
lift + rational reconstruction of v, verified by exact division
`U | v^2−f` over Q (CRT across factors). A survivor neither killed
locally nor reconstructed within the stated precision cap is
**UNRESOLVED, never silently killed** (R4 rule). Nonseparable U
(gcd(U,U′) ≠ 1): screens (a)/(b) remain valid necessary conditions
(proofs above need no separability), so no hit is lost upstream;
exact stage factorises, scores the squarefree cofactor, and
classifies ramified_square / ramified_other as crack30/32/34 — a
repeated factor contributes even coords, raising status lives in
the cofactor. Reducible U with an lc-1 factor: that factor is a
monic divisor whose coeffs need not lie in any dead box (factor
coeffs are not bounded by U coeffs); score it and label honestly —
a raising lc-1 factor is still a closing generator, just not an
a=2-shaped one.

**(d) Coordinates — the a-factor is the bug surface.** δ(D) =
(−1)^m u(θ) = (−1)^m U(θ)/2. Mod squares (multiply by a²=4):
δ ≡ (−1)^m·2·U(θ) ≡ (−1)^m·2·z^m·revU(z) in K*/squares, z=1/θ,
revU the reciprocal polynomial. Feed integer coeffs of
`(−1)^m·2·z^m·revU(z)` to orbit_coords `coords_of_poly` (local
dyadic log + exported pairing matrix + sigmaMatrix solve), exactly
as R4 does with its `lc(u)^2` scaling — general form
`(−1)^m·a·z^m·revU(z)`. Dropping the factor a (running the monic
formula on U) is the obvious implementation error; §5 mutation
control exists to catch it. Raising test: c5+c6=1, asserted
equivalent to span 5/6 → 6/6 against the recomputed base
(D0+D5+D7+D14+crack20, all c5+c6=0, span rank 5 asserted).

## 4. Pricing and slot plan

Screen cost dominates; exact stage is negligible at monic survivor
rates (crack32: 57.6M tested → 6,879 root survivors → 26 norm
survivors → 18 exact-norm passers; crack34 similar). Adaptations
(a)/(b) do not change per-candidate cost (precomputed leading term,
one modular rescale); odd-present assignment generation is the same
matrix size as crack25's |2|-present (`4^w−2^w` rows). Realised
monic screen rates: 1.13M/s (crack32), 0.81M/s (crack34), 0.73M/s
(crack25), 0.36–0.38M/s contended (crack27/30).

| slot | cells | candidates | @1.13M/s | @0.73M/s | @0.36M/s |
|---|---|---|---|---|---|
| R2-A | A (deg13..18 w≤6) | 79,488,304 | 70s | 109s | 221s |
| R2-B | B+C+C0 (deg≤12) | 49,831,520 | 44s | 68s | 138s |

**Price: 2 light slots, run in parallel** (degree ranges disjoint),
inside theory §2's 2–3 light estimate and the §7 ceiling. Each slot:
argv-selectable subcells (degree, weight), per-cell generated count
asserted against the closed form, time guard at 270s projected —
a subcell that cannot finish is **deferred and named in RESULT,
never silently dropped** (crack25/27 rule), rerunnable standalone.
Reserve: if root survivors exceed ~10× the monic rate (>~100k in a
slot), norm/exact stage reprices before continuing — that outcome
is itself data (shape populated, §6 extension gate) and must not be
absorbed silently into a timeout. Memory: numpy int32 chunked
batches as crack27; no CAS except exact factorisation/reconstruction
on the ~tens of exact survivors.

Order within R2-B: C+C0 first (0.13M, highest prior per candidate,
validates the full pipeline on the cheapest cells), then B by
ascending degree. R2-A ascending degree (m=13 first) so a deferred
tail is the expensive m=17/18 cells, named as such.

## 5. Controls and self-tests (all asserted before any RESULT)

1. **Planted scaled knowns:** `2·Φ₁₄` (D14), `2·(y^7−y^6−1)`
   (crack20), `2y` (D0): survive root + norm screens at every screen
   prime, exact decision recovers v, coords reproduce known values,
   c5+c6=0. These U are all-even, i.e. excluded by the odd-present
   filter — controls bypass enumeration and test screens/scoring
   only; assert the filter would exclude them (disjointness check).
2. **a-generality control:** `3·Φ₁₄` through the §3(d) formula with
   a=3 reproduces D14 coords (formula is not a=2-hardcoded), even
   though a=3 is not searched.
3. **Mutation:** scoring planted controls with the a-factor dropped
   changes coords for at least one control (guards §3(d) bug);
   f+2y mutation nonsquare at Φ₁₁ as crack32 (norm 13573979).
4. **Screen vs brute:** root screen vs direct simple-root condition
   on random in-box U; batch determinant on inv2-scaled coeffs vs
   exact `Norm(f mod U)` QR on random in-box U; norm identity
   `Norm = Res(U,f)/2^37` and `Res(U,f)·2` square-equivalence
   asserted exactly on random U (sympy resultant, exact stage only).
5. **Resultant identity:** `N(δ)=Res(u,v)^2/4^m` asserted on D14
   and crack20 controls (pins the §2 correction `|Res|=2^m` for
   unit representatives against R1's `±2`).
6. **Counts:** per-cell generated = closed form; tested + deferred
   = cell total, both printed.
7. **Base:** span rank 5, functional c5+c6, D14/crack20 coords and
   exact divisions recomputed in-slot (crack25 pattern).

Any hit lands only as a machine-checkable record: (U, v ∈ Q[y]
explicit, factorisation of U, coords, c5+c6, Res(u,v)) with exact
division `U | v^2−f` over Q and independent coords recomputation
(second path through orbit_coords local log). Header-only hits are
not quotable (theory §7 / swarm108 friction rule).

## 6. Kill criteria and extension gate

- **K0 (global):** iso discharge changes kerDim/functional ⇒ stop,
  re-derive target before any slot.
- **K2a (the kill):** R2-A and R2-B both complete with deferred=[]
  and no raising hit ⇒ **a=2 sparse |c|≤2 is dead as producer of
  the missing generator at deg13..18 w≤6 and deg≤12 w≤8 (dense
  deg≤4)**. Combined with the monic inventory, sparse-weight
  Mumford shape at height ≤1 (u-coeffs) is then closed at C19 in
  both integral and denominator-2 forms; remaining shape routes
  are R3 (unreduced deg19..36), R1 ideal sweep, R6 pricing.
- **K2b (partial ≠ kill):** any deferred subcell or UNRESOLVED
  survivor ⇒ the corresponding cell is **not** killed; RESULT names
  the remainder with its candidate count. No partial-completion
  language ("essentially searched") in any summary.
- **K2c (controls):** any §5 control fails ⇒ no RESULT is quotable
  from that slot at all; fix screens/scoring and rerun the cell
  from zero (counts from a broken screen are not partial progress).
- **Extension gate (a≥3, w7+ deg13..18, w9+ deg5..12, |c|≥3):**
  staff only on a named signal — (i) ≥1 non-raising a=2 hit or
  exact-norm passer rate ≫ monic baseline (shape populated at
  denominator 2, extension is then height/weight continuation), or
  (ii) R1 ideal sweep / R6 height bound naming a denominator or
  weight range. K1a alone is not that signal (§2.2). Extension
  counts for the record: deg13..14 w7 = 42,915,840 (1 light slot);
  deg13..18 w7 = 504,456,192 (~8–23 min screen, multi-slot, needs
  re-pricing against §7 ceiling); deg5..12 w9..12 = 193,777,664;
  a=3 mirror cells cost ~`4^w/(4^w−2^w)`× the a=2 counts
  (primitivity automatic at |c|≤2), a=4 mirror counts equal a=2.
  None of these is authorised by this sheet.
- **Hit handling:** raising hit ⇒ span 6/6 in the computed kernel,
  still GRH=1/isoUsed=1/kerDimUpper=7, iso discharge + saturation +
  Coleman + delta_class owed, C19 cond2 row unchanged until iso
  lands. Non-raising hits are recorded with coords (they populate
  the shape and feed the extension gate) but move no span.

## 7. Implementation delta (for the executing slots)

New file per slot or one argv-parameterised `swarm112_c19_R2.py`;
import crack25/27 generation+screen constants, crack19 batch
determinant, R4 square_decision, orbit_coords — do not fork the
screen code. Deltas: (1) leading coeff 2 in root evaluation
(precompute 2r^m); (2) assignment matrix = ≥1-odd assignments
(same size as crack25's); (3) norm-screen coeffs ×inv2 mod p;
(4) exact stage = R4 per-factor decision + CRT v reconstruction;
(5) scoring beta `(−1)^m·2·z^m·revU(z)`; (6) §5 controls asserted
up front, including p=2 exclusion and the Res identity. RESULT line
must carry: cells executed, deferred list with counts, tested,
root/norm survivors, exact passers, hits with (U,v,coords,c5+c6,
Res(u,v)), unresolved count, span before/after, labels
grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0, EXIT.

RESULT swarm112_c19_R2 design_only=1 a=2 cells=A_deg13_18_wle6:79488304,B_deg5_12_w5_8:49699584,C_deg5_12_wle4:131392,C0_deg1_4_dense:544 total=129319824 price=2light_parallel disjoint=odd_present norm_screen=Res(U,f)*2_square coords_beta=(-1)^m*2*z^m*revU(z) unit_only_Res_correction=|Res(u,v)|=2^m K1a_excludes_a2=0 extension_gate=signal_required grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: the theory sheet priced R2 as "mirror the two
cheapest dead monic cells", but a literal mirror would have missed
the a=2 sparse w≤4 deg5..12 shapes — the exact shape of the crack20
hit — because the monic cell that killed them (crack20) was staffed
under a different cell decomposition than the later coeff-2 boxes.
Mirror pricing inherits the dead search's cell boundaries, not its
coverage. Smallest fixing rule: when pricing a shape-complement
search by mirroring dead cells, first write the coverage map of the
union (degree × weight × shape) and price the complement's own
cheapest cells explicitly; any cell in the complement cheaper than
1% of the mirror total is staffed by default. Measure: next
shape-complement design (R3 unreduced, a≥3 if gated open) ships
with a coverage map and no unstaffed sub-1% cells. Second friction:
R1's `Res(u,v)=±2` reachable-set claim survived two slots un-derived
because it was quoted from the header, not recomputed from the δ
convention; rule: any norm/resultant constraint quoted across slots
gets re-derived in the consuming sheet (§2/§3(b) here) and asserted
on a control before it prices anything.
