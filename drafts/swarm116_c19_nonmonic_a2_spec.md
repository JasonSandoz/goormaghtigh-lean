# swarm116 — C19 non-monic a=2 cells A+B: exact dispatch spec

Date: 2026-12-21. Light audit/spec only: no script created or
executed, no git/Lean/GHA/CAS run by author; this file is the only
write. Implements step 2 of `swarm116_c19_saturation_next.md` from
the design in `swarm112_c19_R2.md` (theory §2,
`swarm112_c19_theory.md`). H2 OPEN; `delta_paid=0`, `closes=0`.
No Magma (no licence).

## 0. Verdict / dispatch shape

**Dispatch-ready as 2 light slots in parallel, caps frozen
(≤300s hard per lane, 270s projection guard), but only under the
lane definitions below.** One naming trap must be resolved at
dispatch: swarm116 step 2 says "cells A+B", yet its RESULT total
129,319,824 silently includes cells C+C0 (131,936 candidates) from
the R2 design. Strict A+B is 129,187,888. The B lane must run
**C+C0 first, then B** (49,831,520 total, still one light slot):
C/C0 are the sparse low-degree a=2 shapes — the shape of the
crack20 hit itself — and omitting them leaves the highest-prior
territory unsearched for no saving, and the K2a kill statement in
§6 would be false as worded. If main literally dispatches A+B
only, the kill shrinks to §6's A/B clauses and C/C0 remain owed;
do not quote the 129,319,824 total for that run.

State the lanes inherit, ceilings whole: C19 `X^2=f(y)`,
`f=1+4y+…+4y^37`, g=18; computed kernel kerDim=6 with
**kerDimUpper=7, isoUsed=1, GRH=1** (bnfcertify never run); known
span **5/6** (D0, D5, D7, D14 `u=Φ₁₄`, crack20 `u=y^7−y^6−1`
coords `[1,1,1,1,1,1]`), span `={c : c5+c6=0}` (indices 4,5).
**Closing generator ⇔ rational divisor class with c5+c6=1.**
Even a hit is 6/6 only inside a possibly-deficient kernel:
enlarged-Γ cond2 stays iso-gated, landed C19 cond2 (`q_computed`)
must not be displaced. Global kill **K0**: if iso discharge
changes kerDim or the functional before dispatch, re-derive the
target from the then-current export; do not run this spec stale.

## 1. Search object, exact

Primitive `U = 2y^m + Σ_{i<m} c_i y^i`, `c_i ∈ {−2,−1,0,1,2}`,
`c_0 ≠ 0`, weight `w` = number of nonzero lower coeffs (leading
coeff not counted), **at least one lower coeff odd** (odd-present),
such that `f` is a square in `Q[y]/(U)`, i.e. `U | v^2−f` over Q
for some `v ∈ Q[y]`, deg v < m (v denominators unbounded a priori;
§3 exact stage handles them). Then `u=U/2` is the monic Mumford
polynomial, coeffs in `{−1,−1/2,0,1/2,1}`: denominator exactly 2
somewhere, u-height ≤1.

Disjointness: `U` primitive with lc 2 ⇔ ≥1 lower coeff odd. All
`c_i` even ⇒ `U=2u`, u monic integer, already-searched territory,
excluded. Every candidate is therefore outside every monic box
(ternary, sparse |c|≤2/3, cyclotomic — all monic integer u,
deg ≤g), at exactly the monic mirror-cell counts: assignments per
support set `4^w − 2^w` (all nonzero assignments minus all-even
`c_i=±2`), same form as crack25/30's |2|-present.

`c_0=0` exclusion loses no raising hit: `U=y^kU'`, `c_0(U')≠0`,
coords(U) = coords(U') ± k·coords(D0) (root y=0, v(0)=±1), D0 in
known span, so raising status of U equals that of U', which lies
in a covered cell (boundary: m=13,w=6 → deg12,w6 in B; m=18,w=6 →
deg17,w6 in A; likewise C/C0 boundaries). Kill statements in §6
are modulo this D0 reduction and must say so if quoted tightly.

Prior, honestly low-medium: R1 K1a killed unit-only α-reduction
(no unit-square representative ≤16 bits) but does **not** exclude
an a=2 hit — a raising divisor's γ in `δ(D)=α·γ²` is generally
non-unit, and a=2 concentrates that non-unitness at 2, exactly
what unit reduction cannot see. K1a is also **not** a positive
signal for a≥3/w≥8 (§6 extension gate stays shut on K1a alone).
Defence of the spend is price + permanent shape-completeness at
the stated cells, inside the theory ceiling (~6 light + 2 medium
before re-decision).

## 2. Cells and exact counts

Per (m,w): `C(m−1,w−1)·(4^w−2^w)` (c₀ forced nonzero, remaining
w−1 support positions from m−1, ≥1-odd assignments).
Assignment counts by w: w1=2, w2=12, w3=56, w4=240, w5=992,
w6=4,032, w7=16,256, w8=65,280. Executing script asserts generated
count against this closed form per (m,w) subcell; tested +
deferred = cell total, both printed. (Counts below re-derived
from the formula this slot and agree with swarm112_c19_R2 §1 /
crack25 core / crack30 per-slice totals.)

| lane | cell | degrees | weights | count |
|---|---|---|---|---|
| A | A | 13..18 | w=1..6 | 79,488,304 |
| B | C0 | 1..4 | dense \|c\|≤2, c₀≠0, ≥1 odd | 544 |
| B | C | 5..12 | w=1..4 | 131,392 |
| B | B | 5..12 | w=5..8 | 49,699,584 |
| | **total dispatched** | | | **129,319,824** |

Per-degree counts (subcell = one degree, all its weights; argv
must also allow single (m,w) rerun):

- A: m13=3,741,026; m14=5,971,630; m15=9,157,682;
  m16=13,577,438; m17=19,558,530; m18=27,481,998.
  By weight: w1=12, w2=1,044, w3=33,376, w4=615,600,
  w5=7,713,792, w6=71,124,480.
- B: m5=992; m6=8,992; m7=55,328; m8=298,464; m9=1,272,640;
  m10=4,348,608; m11=12,471,744; m12=31,242,816.
  By weight: w5=785,664, w6=3,725,568, w7=12,874,752,
  w8=32,313,600.
- C: m5=1,346; m6=3,022; m7=5,714; m8=9,662; m9=15,106;
  m10=22,286; m11=31,442; m12=42,814.
  By weight: w1=16, w2=720, w3=12,096, w4=118,560.
- C0: m1=2, m2=14, m3=82, m4=446 (dense, not the sparse formula:
  c₀≠0, other c_i ∈ {−2..2} incl. 0, ≥1 odd among lower coeffs).

Coverage if both lanes complete: a=2, |c|≤2, c₀≠0 at deg1..4
dense, deg5..12 w≤8, deg13..18 w≤6. **Uncovered, stated plainly:**
deg5..12 w9..12 (193,777,664), deg13..18 w7..18 (w7 alone
504,456,192), |c|≥3 at any weight, a≥3 at any shape. Absence in
the executed cells proves nothing beyond them.

## 3. Screens and exact decision (four adaptations, rest verbatim)

Reuse crack25/27 sparse generation + screens, crack19 batch
determinant, R4 `square_decision`, orbit_coords scoring; do not
fork screen code. One argv-parameterised script
(`swarm112_c19_R2.py` per design) or one file per lane; deltas:

(a) **Simple-bad-root screen.** Primes 5..101 (24 primes, all
odd; **p=2 forbidden** — a≡0 mod 2 drops degree and voids the
argument; assert exclusion in code, don't assume). If `U | v^2−f`
over Q then U mod p has no simple root r with f(r) a nonzero
non-residue mod p (Hensel lift to Z_p; v denominators irrelevant,
v(α)∈Q_p; multiple bad roots allowed, superset, no hit lost).
Delta vs monic: precompute leading term `2·r^m mod p` instead of
`r^m`; sparse support-only evaluation otherwise identical.

(b) **Norm screen.** `Norm_{Q[y]/(U)}(f)` must be a square in Q
(it is Norm(v)²). `Norm(f mod U) = Res(U,f)/2^37`, so square ⇔
**`Res(U,f)·2` is a square in Q** (multiply by square 2^38) —
exponent derived, not quoted. Mod odd p, run crack19 batch
determinant verbatim on coeffs scaled by inv2 mod p (u=U/2 over
F_p), QR-or-0 test unchanged, primes 101..149. One modular
rescale per candidate batch; no new determinant code.

(c) **Exact survivor decision, per factor.** Factor U over Z
exactly (primitive; irreducible factors have lc 1 or 2). Per
distinct irreducible factor w: f mod w = 0 ⇒ ramified flag;
exact norm `Res(w,f)/lc(w)^37` must be a square in Q; local
obstruction at p ∤ lc(w), w squarefree mod p, f non-square mod
some factor of w mod p ⇒ f non-square in Q[y]/(w); survivors:
Hensel Newton lift + rational reconstruction of v, verified by
exact division `U | v^2−f` over Q (CRT across factors). A
survivor neither killed locally nor reconstructed within the
stated precision cap is **UNRESOLVED, never silently killed**.
Nonseparable U: screens (a)/(b) remain valid necessary conditions
(no separability needed), exact stage factorises, scores the
squarefree cofactor, classifies ramified_square/ramified_other
as crack30/32/34 (repeated factor contributes even coords;
raising status lives in the cofactor). Reducible U with an lc-1
factor: score that factor and label honestly — its coeffs are
not bounded by U's, and a raising lc-1 factor is still a closing
generator, just not a=2-shaped.

(d) **Coordinates — the a-factor is the bug surface.**
δ(D) = (−1)^m u(θ) = (−1)^m U(θ)/2 ≡ (−1)^m·2·z^m·revU(z) in
K*/squares (multiply by a²=4; z=1/θ, revU reciprocal polynomial).
Feed integer coeffs of `(−1)^m·2·z^m·revU(z)` to orbit_coords
`coords_of_poly`. Dropping the factor 2 (monic formula on U) is
the obvious implementation error; §5 mutation control guards it.
Raising test c5+c6=1, asserted equivalent to span 5/6 → 6/6
against the recomputed base (rank 5 asserted, all base coords
c5+c6=0).

Record `Res(u,v)`, u=U/2, on every hit: unit-only representative
forces `|Res(u,v)|=2^m` (N(δ)=Res(u,f)/4^m=Res(u,v)²/4^m; this
corrects R1 header's `±2`). `|Res|≠2^m` ⇒ γ provably non-unit,
consistent with K1a; `|Res|=2^m` ⇒ check hit against K1a height
box explicitly (nontrivial γ ideal or GRH-completeness failure
are the only reconciliations).

## 4. Lane plan, order, caps (frozen)

2 light slots in parallel (degree ranges disjoint), ≤300s hard
cap per lane. Screen cost dominates; exact stage negligible at
monic survivor rates (crack32: 57.6M → 6,879 root → 26 norm → 18
exact passers). Realised monic screen rates 0.36–1.13M/s ⇒
lane A ≈70–221s, lane B (49,831,520) ≈44–138s. Judgement, not
guarantees; caps do not move on a slow lane.

- Lane A order: m=13→18 ascending, so any deferred tail is the
  expensive m17/m18 cells, named as such.
- Lane B order: C0+C first (131,936; highest prior per candidate,
  validates full pipeline on cheapest cells), then B m=5→12
  ascending.
- Time guard: before each degree subcell, if projected
  elapsed + 1.15·count/measured_rate > 270s, defer that subcell
  and name it with its count in RESULT — never silently dropped,
  rerunnable standalone by argv. No subcell started that cannot
  finish inside the 300s hard cap.
- Survivor-rate reserve: root survivors >~10× monic rate
  (>~100k in a lane) ⇒ stop and reprice norm/exact stage before
  continuing; that outcome is itself data (shape populated, §6
  extension gate), not to be absorbed into a timeout.
- Memory: numpy int32 chunked batches as crack27; no CAS except
  exact factorisation/reconstruction on the ~tens of exact
  survivors. No Magma.

## 5. Controls (all asserted before any RESULT is quotable)

1. Planted scaled knowns `2·Φ₁₄` (D14), `2·(y^7−y^6−1)`
   (crack20), `2y` (D0): survive root + norm screens at every
   screen prime, exact decision recovers v, coords reproduce
   known values, c5+c6=0. These are all-even, i.e. excluded by
   odd-present — controls bypass enumeration, test screens/scoring
   only; assert the filter would exclude them (disjointness).
2. a-generality: `3·Φ₁₄` through §3(d) formula with a=3
   reproduces D14 coords (formula not a=2-hardcoded), though a=3
   is not searched.
3. Mutation: scoring planted controls with the a-factor dropped
   changes coords for ≥1 control; f+2y mutation nonsquare at Φ₁₁
   as crack32 (norm 13573979).
4. Screen vs brute: root screen vs direct simple-root condition
   on random in-box U; batch determinant on inv2-scaled coeffs vs
   exact Norm(f mod U) QR on random in-box U; norm identity
   `Norm=Res(U,f)/2^37` and `Res(U,f)·2` square-equivalence
   asserted exactly on random U (exact stage only).
5. Resultant identity `N(δ)=Res(u,v)²/4^m` asserted on D14 and
   crack20 controls (pins `|Res|=2^m` unit prediction).
6. Counts: per-(m,w) generated = closed form (§2); tested +
   deferred = cell total.
7. Base: span rank 5, functional c5+c6, D14/crack20 coords and
   exact divisions recomputed in-slot (crack25 pattern);
   p=2 ∉ screen primes asserted.

Any hit lands only as a machine-checkable record: (U, v∈Q[y]
explicit, factorisation of U, coords, c5+c6, Res(u,v)) with exact
division `U | v^2−f` over Q and independent coords recomputation
(second path through orbit_coords local log). Header-only hits
are not quotable. Non-raising hits recorded with coords (they
populate the shape, feed §6 gate) but move no span.

## 6. Kill criteria and extension gate

- **K0 (global):** iso discharge changes kerDim/functional ⇒
  stop, re-derive target before any lane runs.
- **K2a (the kill):** both lanes complete, deferred=[],
  unresolved=0, controls pass, no raising hit ⇒ **a=2 sparse
  |c|≤2 is dead as producer of the missing generator at
  deg13..18 w≤6 and deg≤12 w≤8 (dense deg≤4)**, c₀≠0 modulo the
  §1 D0 reduction. With the monic inventory, sparse-weight
  Mumford shape at u-height ≤1 is then closed at C19 in both
  integral and denominator-2 forms; remaining shape routes are
  R1 ideal sweep, R3 unreduced deg19..28, R6 pricing.
- **K2b (partial ≠ kill):** any deferred subcell or UNRESOLVED
  survivor ⇒ that cell is **not** killed; RESULT names the
  remainder with its candidate count. No "essentially searched"
  language in any summary.
- **K2c (controls):** any §5 control fails ⇒ no RESULT quotable
  from that lane at all; fix and rerun the cell from zero (counts
  from a broken screen are not partial progress).
- **Extension gate (a≥3, deg13..18 w7+, deg5..12 w9+, |c|≥3):**
  staff only on a named signal — (i) ≥1 non-raising a=2 hit or
  exact-norm passer rate ≫ monic baseline (shape populated at
  denominator 2), or (ii) R1 ideal sweep / R6 height bound naming
  a denominator or weight range. K1a alone is not that signal;
  a≥3/w≥8 blanket scan is a Jason/main decision. For the record:
  deg13..14 w7 = 42,915,840 (1 light slot); deg13..18 w7 =
  504,456,192 (multi-slot, reprice vs theory ceiling);
  deg5..12 w9..12 = 193,777,664; a=3 mirror ≈ `4^w/(4^w−2^w)`×
  a=2 counts, a=4 mirror = a=2 counts. None authorised here.
- **Hit handling:** raising hit ⇒ span 6/6 in computed kernel,
  still GRH=1/isoUsed=1/kerDimUpper=7; iso discharge + saturation
  + Coleman + delta_class owed, C19 cond2 row unchanged until iso
  lands. Nothing here closes C19 or H2 either way.

## 7. RESULT contract (per lane, then folded)

Each lane prints one RESULT line carrying: lane/cells executed,
deferred list with counts, tested, root/norm survivors, exact
passers, hits with (U, v, coords, c5+c6, Res(u,v)), unresolved
count, span before/after, labels `grh=1 isoUsed=1
kerDimUpper=7 delta_paid=0 closes=0`, EXIT. Missing RESULT =
failure, not a quiet pass. Folded summary quotes K2a only if both
lanes satisfy it jointly; otherwise quotes per-cell state with
remainders (K2b).

RESULT swarm116_c19_nonmonic_a2_spec spec_only=1 dispatched=0 lanes=2_parallel_light cap=300s_hard_guard270 laneA=A_deg13_18_w1_6:79488304 laneB=C0:544+C_deg5_12_w1_4:131392+B_deg5_12_w5_8:49699584 total=129319824 strict_AB=129187888 object=U=2y^m+sum_c_i_y^i_|c|le2_c0ne0_odd_present norm_screen=Res(U,f)*2_square coords_beta=(-1)^m*2*z^m*revU(z) p2_forbidden=1 kill=K2a_both_lanes_deferred_empty_unresolved0_no_raising partial_ne_kill=1 extension_gate=signal_required_K1a_not_signal grh=1 isoUsed=1 kerDimUpper=7 span=5/6 closing_test=c5+c6=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: swarm116 step 2's "cells A+B" vs its own RESULT
  total including C+C0 — the 131,936-candidate discrepancy had to
  be reconciled against swarm112_c19_R2 §1/§4 before lane totals
  could be stated, and a literal A+B dispatch would have dropped
  the highest-prior sparse cells while quoting the larger total.
  Counts otherwise re-derived cleanly from
  `C(m−1,w−1)(4^w−2^w)` and agree with crack25/30 mirror totals.
- Guessed: lane runtimes are inherited monic screen rates
  (0.36–1.13M/s), no a=2 run exists; that R2 remains undispatched
  (design sheet says design_only=1, no newer sheet read
  contradicts it — main to confirm before dispatch, and confirm
  K0 target still current).
- Rule that would help: any "cells X+Y" dispatch shorthand must
  carry the folded total with every included subcell named in the
  same sentence, so shorthand can never silently include or drop
  a cell; measure: next multi-cell spec's headline total equals
  the sum of the cells named beside it, checked at write time.
