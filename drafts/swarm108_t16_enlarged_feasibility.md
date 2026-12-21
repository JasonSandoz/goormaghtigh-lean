# swarm108 — t16 enlarged-Γ cond2 vacuity feasibility

Date: 2026-12-21. Scope ONLY this file. Light only: no git/Lean/
heavy/GHA. One light inline computation (~1.6s, EXIT:0) reusing
`drafts/orbit_coords.py` primitives against the in-tree t16 Selmer
export; read `drafts/orbit_cond2.py`,
`drafts/swarm103_orbit_cond2_integration.md`,
`drafts/next_t16_t18_cond2.md`. H2 OPEN; `delta_paid=0`, `closes=0`.

## 0. Headline

**NO — enlarged-Γ cond2 vacuity does not extend to t16, and the
failure is structural, not a data gap.** The orbit divisors at t16
add *zero* new span: span_enlarged = 1 < kerDim = 3 (and <
kerDimUpper = 5), π₂(Γ_enlarged) = π₂(⟨D0⟩) has 2 elements vs
|im(σ)| = 8, so `pi2_eq_im_sigma=0` with 6 im(σ) elements still to
exclude by a computed q/halving. No artefact is missing: the t16
export is in tree and the coordinates compute cleanly (§1). The
C13/t15 route (`tag=im_eq_pi2Gamma_enlarged`, q not computed,
halving_needed=0) is therefore **not available at t16**; t16 cond2
stays on the existing lane — iso discharge first, then halving
(`next_t16_t18_cond2.md` §2), unchanged by this note.

## 1. What was computed (exact)

Export: `drafts/t16_selmer_fast_v3.json`,
sha256 `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`
(the `orbit_coords.EXPORTS[16]` entry). Labels read from the export:
branch A, `kerDim=3`, `kerDimUpper=5`, `isoUsed=2`,
`certifyResult=0` (GRH-conditional ambient), `omittedModelBadPrimes=[]`,
`kerSigmaDim=0`, σ matrix 33×3, `d0Coords=[1,0,0]`.

Chain re-run at t16 exactly as `orbit_cond2.py` does at C13/t15
(local square-class log at the dyadic prime + exported pairing
matrix, no CAS): `sigmaMatrix == P * kernelBasis` ✓;
ker(Aamb) ⊆ ker(P) ✓ (dim ker(Aamb)=23, ambient dim 56);
D0 calibration δ(D0)=−z reproduces `d0Coords=[1,0,0]` and
`sigmaD0` ✓, coordinate ambiguity dim 0; exact identity
Φ_d | v²−f₁₆ over Z verified per family ✓.

Orbit families at t=16 are only two singletons:

- A: d | 2t−1 = 31 (prime) → d=31 only. φ(31)=30, genus g=15.
  `coords(D31) = [1,0,0]`, ambiguity dim 0, pairing = sigmaD0.
- B: d | 2t−3 = 29 (prime) → d=29 only. φ(29)=28 > g=15.
  `coords(D29) = [1,0,0]`, ambiguity dim 0, pairing = sigmaD0.
- C: d | 2t = 32 with 3 | d → none.

Relations A/B (div(X−1), div(X−(2y+1))) assert and hold:
sum_A = coords(D31) = [1,0,0] = d0Coords;
sum_B = coords(D29) = [1,0,0] = d0Coords. This is forced, not
coincidental: with a single divisor per family, each relation
*is* coords(D_d) = d0Coords. Hence

```
gens = D0:[1,0,0]  D29:[1,0,0]  D31:[1,0,0]   (all equal)
span_enlarged = 1   kerDim = 3   kerDimUpper = 5
rank_sigma = 3      kerSigmaDim = 0
|span set| = 2      |pi2_enlarged| = 2   |im_sigma| = 8
pi2_eq_im_sigma = 0   extra im(sigma) elements = 6
cond1_enlarged = 1 (trivially: ker sigma = 0, as at C13/t15)
EXIT:0
```

π₂(Γ_enlarged) = {0, σ(D0)} = π₂(⟨D0⟩): enlargement changes
nothing at the finite layer. Cond2 inclusion
`q(i(X)+Γ) ∩ im(σ) ⊆ π₂(Γ)` is not vacuous for any Γ generated
by D0 + orbit divisors here; the 6 elements of
im(σ) ∖ {0, σ(D0)} still need exclusion from a computed Y.

Note `orbit_cond2.py` cannot be run as-is at t16 and that is by
design, not a missing artefact: `SLICES=(13,15)` is hardcoded and
`slice_check` asserts `kerDim == kerDimUpper` and `isoUsed == 0`,
both false at t16 (3≠5, isoUsed=2). The computation above is the
same chain with those two label asserts read instead of asserted.

## 2. Ceilings (whole, riding every claim)

- **GRH ambient**: `certifyResult=0`, δ_class owed, `delta_paid=0`.
  Span/π₂ statements are relative to the exported σ / computed
  (fake) Selmer kernel; if the true Selmer group exceeds it
  (kerDimUpper=5 already signals the gap), nothing here bounds
  rank, Sha[2], or saturation. The negative verdict is however
  *stronger* than the labels: span 1 < 3 already in the computed
  kernel, and enlarging the kernel only widens the deficit.
- **isoUsed=2 stands**: t16 remains iso-gated for cond2 halving
  (`next_t16_t18_cond2.md` §2: Route A exact square cert, swap 2
  iso witnesses, re-export isoUsed=0; Route C acceptance is a
  Jason/main decision). Enlarged-Γ was never a way around this
  gate even had span been full — `orbit_cond2.py` pins isoUsed=0.
- **Stage-1, not true-Ann**: no Coleman annihilator content;
  φ(29)=28, φ(31)=30 ≫ g=15 would owe Mumford reduction for
  D29/D31 as Jacobian generators, for zero span gain — do not
  define Γ with them, do not compute their Coleman logs for
  cond2. S1a identification / S1c Γ-restatement questions are
  moot at t16 since Γ_enlarged = ⟨D0⟩ at the π₂ level.
- **No q computed, no halving retired, nothing closes**:
  `q_computed=0`, `halving_needed=1` (after iso discharge),
  `closes=0`. Do not quote "t16 cond2 vacuous/enlarged" in any
  queue sheet; the correct line is span 1/3, π₂ 2 vs im 8.

## 3. What would have to change (priced honestly)

Vacuity at t16 would need known rational divisor classes whose
δ-coordinates span the 2 missing dimensions of F₂³ beyond
⟨[1,0,0]⟩ — i.e. genuinely new Γ generators, not orbit divisors
(the orbit family is exhausted and relation-collapsed at t16).
No such generators are in tree, and this note does not price a
search for them; the staffed route (iso discharge → halving,
6 exclusions, own-Lmax pricing per `next_t16_t18_cond2.md`) is
the cond2 lane. If a future known-span computation at any slice
finds span = kerDim with isoUsed=0 and kerDim=kerDimUpper, the
C13/t15 vacuity machinery (export + independent verifier + Lean
row, swarm103 §4–§5) applies unchanged; t16 fails the span test
before any of that is owed.

## 4. Pre-screen for remaining slices (generalisable)

Before computing coordinates at any slice, the family structure
bounds the gain: each of relations A/B is one F₂-linear constraint
on that family's coords, and a singleton family contributes
exactly d0Coords (zero new span). Slices where 2t−1 and 2t−3 are
both prime and no C divisor exists (t16: 31, 29) have
span_enlarged = 1 automatically — no computation, no slot. The
screen that matters per slice is: #(orbit d with φ(d) even) and
family sizes vs kerDim, then coords/span/π₂ vs im(σ) only where
the count can plausibly reach kerDim. (t17/t18 were not computed
here; this note makes no claim about them.)

RESULT swarm108_t16_enlarged_feasibility t16_span_enlarged=1 t16_kerDim=3 t16_kerDimUpper=5 basis_t16=D0_only coords_D29_D31_eq_d0=1 pi2_enlarged=2 im_sigma=8 pi2_eq_im_sigma=0 extra_old=6 cond1_enlarged_trivial=1 cond2_vacuous_enlarged=0 tag=none q_computed=0 halving_needed=1 isoUsed=2 certifyResult=0 GRH=1 omitted=[] missing_artefact=none delta_paid=0 closes=0 EXIT:0

Friction footer: the C13/t15 vacuity win invites a blanket
"run enlarged-Γ everywhere" reflex; at t16 that would have spent
a slot (and possibly Mumford/Coleman work on φ=28/30 divisors)
to rediscover span 1, when the family count alone settles it —
2t−1 and 2t−3 prime, no C family, singleton relations force
coords = d0Coords. Smallest fixing rule: enlarged-Γ feasibility
starts with the arithmetic pre-screen (family sizes vs kerDim,
singleton-collapse check) before any coordinate computation or
generator work; vacuity is a property of (curve, Γ) *and* of the
divisor-family arithmetic at that t. Measure: next cond2 queue
sheet quotes span_enlarged/kerDim (or the pre-screen bound) per
curve, and no enlarged-Γ slot is staffed where the bound is
already < kerDim.
