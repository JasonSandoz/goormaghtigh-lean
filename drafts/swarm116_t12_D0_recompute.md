# swarm116 t12 D0 — recompute of orbit+D0 coords/basis/span/w (gate lane)

Date: 2026-12-21. Light audit, one run (timeout 300s, actual <1s),
read-only inputs, `orbit_coords.py` machinery imported verbatim
(LocalRing local square-class log at P2 + exported pairing/sigma
matrices; no CAS/Lean/GHA/git). H2 OPEN; `delta_paid=0`, `closes=0`,
GRH labels whole.

## Verdict first

**t12 known span is 5/7, gap 2 — not 6/7. The 6/7 in
`swarm110_saturation_pricing.md` §1/RESULT was a brief transcription
error: no sixth-generator record `(u,v,coords)` exists on disk, and
the orbit+D0 recompute below gives span 5, matching
`mumford_gap.py`'s header gap-2.** Consequently the annihilator `w`
is 2-dimensional, producer lanes screen by "coords outside the
5-dim base span" (equivalently `w`-evaluation ≠ (0,0) below), and
**two** independent span-raising hits are needed for span-full /
enlarged-Γ cond2 vacuity at t12, not one. Payoff ceiling unchanged
(swarm116 §0: cond2 already landed GRH-conditional; closing buys
S1b retirement only).

## Pinned export

- `drafts/t12_selmer_fast_v3.json`
  sha256=`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`
- t=12, branch A, genus g=11, degree e=23, kerDim=7,
  kerDimUpper=7, isoUsed=0, omittedModelBadPrimes=[],
  certifyMode=0, certifyResult=0 (GRH=1), schema
  `t12-selmer-fast-v2`, gate=`PASS_threshold`, kernelCertOk=1,
  ambientDim=39.
- Consistency asserted in-run: `sigmaMatrix == P*kernelBasis`
  (P=`sigmaPairingMatrix`, 25 rows, sigma rank 7);
  ker(Aamb) ⊆ ker(P) (dim ker(Aamb)=14, local_dim=25), so pairing
  vectors are well-defined. All coords below unique
  (ambiguity_dim=0 everywhere).

## Recomputed coordinates (kernel basis of the pinned export)

Orbit families at t12: A={23}, B={3,7,21}, C={3,6,12,24}
(d=3 is B∩C). Every `u=Phi_d | v²−f₁₂` re-verified exactly per
family (`verify_orbit_divisor`). Coords are F2⁷, 0-indexed positions
0..6:

| gen | fams | φ(d) | coords |
|---|---|---|---|
| D0 | — | — | `[0,0,0,1,0,1,0]` |
| D3 | BC | 2 | `[0,1,0,0,0,0,1]` |
| D6 | C | 2 | `[1,0,0,0,0,0,0]` |
| D7 | B | 6 | `[1,0,1,1,0,1,1]` |
| D12 | C | 4 | `[0,1,0,0,0,0,0]` |
| D21 | B | 12 | `[1,1,1,0,0,0,0]` |
| D23 | A | 22 | `[0,0,0,1,0,1,0]` (= D0) |
| D24 | C | 8 | `[0,0,1,0,0,0,0]` |

Calibrations asserted: D0 recomputed from δ=−z equals exported
`d0Coords=[0,0,0,1,0,1,0]` and pairing equals `sigmaD0`; local-log
basis representatives (1+π^i, i odd <2e) and 5 recover unit coords;
random unit square and global square (1+z)² have zero pairing;
relation A: sum_{d∈{23}} = D0 coords; relation B:
D3+D7+D21 = `[0,0,0,1,0,1,0]` = D0 coords — both also in pairing
and local space.

## Greedy basis, span, annihilator w

Greedy order D0, then d ascending: basis = **{D0, D3, D6, D7, D12}**
(coords as in table; all φ ≤ 6 ≤ g=11, so no Mumford-reduction debt
in this basis — the φ>g members D21 φ=12, D23 φ=22 are non-basis).
Non-basis dependencies (unique): D21 = D0+D3+D7; D23 = D0;
D24 = D0+D3+D6+D7+D12.

- span_kernel = **5/7**, span_local = 5, orbit-only span = 5,
  gap = 2.
- Annihilator (functionals vanishing on the whole span), dim 2,
  basis:
  - `w1 = [0,0,0,0,1,0,0]` (i.e. coordinate c₄; every known gen
    has c₄=0)
  - `w2 = [0,0,0,1,0,1,0]` (i.e. c₃+c₅)
  - Full annihilator: {0, w1, w2, w1+w2=[0,0,0,1,1,1,0]}.
    `w·coords = 0` checked for all 8 named gens, both basis w's.
- **Producer screening test (verbatim for P-lanes):** a hit with
  kernel coords c raises the span iff `(w1·c, w2·c) ≠ (0,0)`, i.e.
  iff `c[4]=1` or `c[3]^c[5]=1` (0-indexed). One hit ⇒ 6/7;
  span-full 7/7 needs two hits whose (w1,w2)-evaluations span F2².

Mutations: dropping each greedy-basis gen in turn drops span
5→4 (5/5, asserted). δ(D3)·(1+π) changes local coords
(asserted). Bit-0 flips of basis coords stay in span — expected,
since e₀=D6 ∈ span; the screening coordinates are 4 and 3+5, not
bit 0. (Recorded so nobody re-runs that mutation expecting a drop.)

## Sixth-generator record hunt

Grep over `drafts/*.{md,py,log,json}` for t12 6/7 / span-6 /
gap-1 mentions and for `HIT t=12` / t12 `(u,coords)` hit records:
only hits are swarm110's flagged-unverified 6/7 (lines 36, 170,
178) and swarm116's own discussion. **No `(u,v,coords)` record for
a sixth t12 generator exists on disk: sixth_record=missing, and
with span recomputed at 5/7 there is nothing to verify — 6/7 is
rejected as a brief error, not merely unverified.**

## mumford_gap boxes-run adjudication

Not adjudicable from disk, declared unsearched at the larger
reading: no banked `RESULT mumford_gap` log exists in `drafts/`
(grep of `drafts/*.log` for mumford_gap/RESULT mumford_gap: no
run log; only unrelated mentions), so there is no record that
mumford_gap ran at t12 at all, let alone with which boxes.
`mumford_gap.py` constants are BOX2=200, BOX3=16, BOX4=8, BOX5=3;
`crack19.py` header quotes it as deg2≤120, deg3≤8, deg4≤5, no
deg5. Until a banked log appears, treat even the larger boxes
(deg2≤200, deg3≤16, deg4≤8, deg5≤3, v-first small cell) as
**not on record as searched at t12**. swarm116 P-lanes are
disjoint from the larger reading, so they are safe either way;
a future re-run of mumford_gap at t12 would not duplicate them.

## Consequence for swarm116 lanes

D0 gate lands with span=5/7: P1–P4 proceed with the screening
test above against this 5-dim base (basis coords + w verbatim);
all-null still kills only its stated cells, and now even a single
hit leaves gap 1 (6/7) — price a second-hit continuation before
staffing, and keep t12 below t17/t18 gap-1 priority (swarm116 §0).

RESULT swarm116_t12_D0_recompute span=5/7 gap=2 w_basis=[0,0,0,0,1,0,0],[0,0,0,1,0,1,0] screen=c4_or_c3xor_c5 basis=D0,D3,D6,D7,D12 coords_D0=[0,0,0,1,0,1,0] D3=[0,1,0,0,0,0,1] D6=[1,0,0,0,0,0,0] D7=[1,0,1,1,0,1,1] D12=[0,1,0,0,0,0,0] D21=[1,1,1,0,0,0,0] D23=[0,0,0,1,0,1,0] D24=[0,0,1,0,0,0,0] sixth_record=missing_6over7_rejected sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 isoUsed=0 kerDimUpper=7 omittedModelBadPrimes=[] certifyResult=0 GRH=1 mumford_gap_boxes_run=not_on_record_larger_declared_unsearched mutations_drop_basis=5/5 relations_AB=1 d0_calib=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing in the recompute (orbit_coords machinery,
  <1s); all friction was provenance — 6/7 existed only as a flagged
  transcription, and mumford_gap has no banked RESULT log, so its
  t12 boxes-run question is unanswerable from disk.
- Guessed: nothing computational; greedy basis order (D0, then d
  ascending) is a stated convention, and it happens to exclude
  both φ>g gens. Grep scope for the sixth record was
  `drafts/*.{md,py,log,json}` — a record outside drafts/ would
  have been missed, but span=5/7 from the pinned export settles
  the number regardless.
- Rule that would help: (third recurrence, now with a wrong number
  caught) span fractions in briefs cite producing script + basis
  coords + annihilator w + export sha256; search scripts bank
  RESULT + box constants per slice. Had swarm110's 6/7 carried
  that citation, D0 would have been a lookup, not a gate.
