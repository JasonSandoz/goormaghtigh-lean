# swarm116 — t12 span 6/7 gap-1: next disjoint producer/diagnostic lanes

Date: 2026-12-21. Light audit only: no execution/git/Lean/GHA/CAS by
author; this file only. H2 OPEN; `delta_paid=0`, `closes=0`, GRH labels
whole. Lane budget: every lane below is sized to a hard `<=300s` cap
(timeout = inconclusive for that cell, never a kill of the space).

## 0. Headline / provenance warning

**Do not staff a closing-generator hunt at t12 until Lane D0 lands:
the 6/7 itself is unverified on disk, and the missing functional `w`
(the only screening test a producer can use) is nowhere recorded.**

- `drafts/swarm110_saturation_pricing.md` §1/RESULT: t12 `6/7`
  "(per brief; **not reverified in this slot**)", missing test "not
  screened here", iso/kerUpper "not quoted here".
- `drafts/mumford_gap.py` header (the last script that recomputes
  t12 span from the export): orbit+D0 known span at t12 has
  **gap 2**, i.e. `5/7`, kerDim 7. So 6/7 requires exactly one
  post-orbit span-raising hit record `(u,v,coords)` — and no such
  record was found by grep over `drafts/*.md`/`drafts/*.py` in this
  audit (only swarm110's flagged transcription). Either the hit
  exists unrecorded/unlabelled, or 6/7 is a brief error and the true
  state is 5/7 gap-2. Both branches are handled below; producers are
  scored by *span raise against the D0-recomputed base*, so no lane
  is wasted either way.
- Payoff ceiling, stated before staffing: t12 cond2 already landed
  GRH-conditional (`q_computed` route; swarm110 §1), isoUsed=0,
  kerDim=kerDimUpper=7, rank σ=7 (`cond2_vacuity_screen.md` §2).
  A closing generator buys enlarged-Γ cond2 vacuity
  (`tag=im_eq_pi2Gamma_enlarged`, retiring S1b/q dependence, swarm103
  pattern) + span-full for saturation claim A/B (GRH-labelled,
  swarm110 §2; 3-saturation NOT bought). It does not close t12,
  delta_class (BDDF/Poitou numeric gate closes, formalisation owed),
  Coleman true-Ann, or H2. Priority below t17/t18 gap-1 hunts, whose
  cond2 is unlanded/iso-gated; t12 lanes are filler-parallel only.

## 1. Known base (exact, from headers/exports on disk)

- Slice: t=12, Branch A, g=11, e=23, kerDim=7, isoUsed=0, GRH=1
  (certify=0), export `drafts/t12_selmer_fast_v3.json`
  (`orbit_coords.py` EXPORTS[12]; sha256 not pinned in any note read
  — D0 pins it).
- Orbit families (orbit_coords header): A: d|23 → {23};
  B: d|21 → {3,7,21}; C: d|24, 3|d → {3,6,12,24}.
  Unique d = {3,6,7,12,21,23,24}, plus D0. φ: 2,2,6,4,12,22,8.
  Note φ(21)=12>g=11 and φ(23)=22>g: if either is in the chosen
  basis, Coleman logs owe a Mumford-reduction step (swarm110 §2);
  basis-only Γ definition must prefer φ≤g generators where span
  allows, else price the reduction into the hit record.
- Already-searched at t12 (mumford_gap, *if* its stated boxes are
  what ran — see friction): v-first sparse `c·y^k+d`
  (c∈{±1,±2}, d∈[-2,2], k≤12) + quadratics coeffs[-1,1] + linears
  [-3,3]; deg-2 box; deg-3/4/5 dense boxes. Constants in file:
  BOX2=200, BOX3=16, BOX4=8, BOX5=3 — but crack19's header quotes
  mumford_gap as deg2≤120, deg3≤8, deg4≤5, no deg5. **Which boxes
  actually ran at t12 is not on record**; D0 adjudicates from any
  banked log or declares the larger boxes unsearched. Producer lanes
  below are disjoint from the *larger* reading, so they are safe
  under either.
- Never searched at t12: ternary/sparse/dense Mumford u of degree
  ≥6 (crack19 ternary deg5–12 and crack20 sparse targeted
  t17/t18/C19 only; crack21 ternary deg13–16 > g=11, n/a here).
  That is the producer space partitioned in §3.

## 2. Diagnostic lanes (run first / in parallel, all ≤300s)

| lane | task | size / cap | acceptance |
|---|---|---|---|
| D0 (gate) | Recompute t12 orbit+D0 coords from pinned export (orbit_coords machinery), greedy basis, span, annihilator `w` (1-dim if 6/7, 2-dim if 5/7); hunt disk for the alleged 6th generator record and verify/reject it `(u,v,coords)`, `u\|v²−f₁₂` exact; pin sha256, isoUsed, kerDimUpper, omittedModelBadPrimes, certifyResult; adjudicate mumford_gap boxes-run question | 1 light run, orbit_coords-scale (seconds; cap 300s) | `RESULT … span=<s>/7 w=<vec\|basis> sixth_record=verified\|missing\|rejected sha256=… isoUsed=0 GRH=1`; mutations: drop each basis gen ⇒ span drops; D0 calibration + A/B relations asserted |
| D1 | Hit-record + verifier spec for t12 (swarm103 §4 / swarm108 §4 pattern): JSON schema `(u,v,coords,w·coords,deg,φ/reduction-debt flag,export sha256,labels)`, independent verifier not importing orbit_coords, mutation list | paper slot, no run | spec only; producer hits without this record shape are candidates, not progress |
| D2 | Value/registry audit: confirm landed t12 cond2 row identity, what enlarged row would retire (S1b only), gen_cond2_bridge ENLARGED registry extension cost at s=7 (\|π₂\|=\|im σ\|=128 enumeration, trivial vs t18's 2048) | paper slot | quotable payoff sentence; landed row stays primary until verifier+Lean row land |
| D3 | Saturation/Coleman pricing for t12 basis (swarm110 A/B/C tags): basis-only Γ choice minimising φ>g members, 3-saturation UNKNOWN (R5 default), torsion convention check owed | paper slot | no bare "saturated"; C-claim explicitly not bought by closing gen |

D0 is the only gate: P-lanes may be *coded* in parallel but their
screening test (`w·coords=1` if gap-1; coords outside base span if
gap-2) and base-span calibration come from D0's output, verbatim.

## 3. Producer lanes (disjoint partition, each ≤300s)

Common machinery: crack19 batch norm screen (Norm(f₁₂ mod u) must be
a nonnegative square; F_p determinant screen, 10 primes 101–149) →
exact norm → v reconstruction → exact `u|v²−f₁₂` → coords via
mumford_gap.Slice/orbit_coords → score vs D0 base. Monic u, c₀≠0
(c₀=0 is a D0 component) throughout. Disjointness by priority order
P1 > P2 > P3 > P4 > P5: a u matching an earlier lane's profile is
that lane's, later lanes exclude it by profile predicate (not by
list subtraction). Counts are exact combinatorics (c₀∈{±1} ternary /
{±1,±2} box-2 unless stated); runtimes are judgement from crack19/20
precedent (crack20: 80.5s, 3 slices, sparse space) — the 300s cap is
enforced by timeout, and a timed-out lane reports its tested prefix
count, never "absent".

| lane | space (deg m, profile) | count | notes |
|---|---|---|---|
| P1 | ternary c∈{-1,0,1}, m=6..11 | Σ2·3^(m-1) = 486+1458+4374+13122+39366+118098 = **176,904** | crack19 space, first run at t12; m=11=g included; calibrations: Φ₇,Φ₁₂,Φ₂₄ ternary orbit u must be recovered non-raising |
| P2 | sparse, m=5..11, max\|c\|≥2 or non-ternary: trinomial `y^m+a y^k+b`, a,b∈[-8,8]\{0}; quadrinomial `y^m+a y^k+b y^l+c`, a,b,c∈[-3,3]\{0} (trinomial priority on overlap) | trinomial: (Σ_{m}(m-1)=49)·16²=**12,544**; quadrinomial: (ΣC(m-1,2)=161)·6³=**34,776**; total ≤**47,320** | crack20 space retargeted; calibration Φ₉-style n/a at t12, use Φ₇=y⁶+…+1 (quadrinomial-profile, in-span) |
| P3a | dense box \|c\|≤2, m=6,7, excluding ternary/sparse-≤4-term profiles | raw 4·5⁵+4·5⁶ = 12,500+62,500 = **75,000** (profile exclusions only shrink) | first dense deg≥6 at t12 |
| P3b | dense box \|c\|≤2, m=8, same exclusions | raw 4·5⁷ = **312,500** | largest single lane; shard by c₀ sign (2×156,250) if screen rate < ~1,100 u/s in P3a measurement |
| P4a–d | v-first factor extension: v=c·y^k+d, c∈{±1..±4}, d∈[-8,8], k≤11, minus mumford_gap's c∈{±1,±2},d∈[-2,2] cell; plus v deg≤3 coeffs[-2,2] | sparse-v: 8·17·12=1,632 − 4·5·12=240 ⇒ **1,392**; cubic-v: 5⁴=**625**; total **2,017** factorisations of deg≤23 polys | partition into 4 lanes by (k mod 2, sign c) ≈504 each — factorisation, not norm screen, is the cost driver; calibration: div(X−v)=0 relation per v, orbit families recovered |
| P5 (queue only if P1–P4 null) | dense box \|c\|≤2, m=9, sharded by (c₈,c₇)∈[-2,2]² | raw 4·5⁸=**1,562,500** = 25 shards × 62,500 | m=10 (7,812,500) and m=11 (39,062,500) **not** queued: no ≤300s partition is honest without a measured screen rate from P3b; price after P3b, do not pre-commit |

Total queued producer cells: 176,904 + 47,320 + 75,000 + 312,500 +
2,017 ≈ **613,741** u/v candidates across 8 lanes (P1,P2,P3a,P3b,
P4a–d), each lane ≤300s, all disjoint, none overlapping
mumford_gap's larger-reading boxes (deg≤5 dense, deg2, v-first small
cell) or each other.

Kill/acceptance, pre-registered per lane:
- Hit = exact `u|v²−f₁₂` + coords outside D0 base span (gap-1:
  `w·coords=1`). Record per D1 schema; independent verifier slot
  before any span number is quoted (t18 deg-15 mismatch precedent).
- Null lane kills only its stated cell. All-null P1–P4 ⇒ "no closing
  generator in ternary/sparse/box-2-deg≤8/v-first-extended spaces at
  t12" — absence is not a height bound; next step is P5 pricing or
  accepting q_computed cond2 as final at t12 (defensible: payoff is
  S1b retirement only, §0), a main-agent call, not a cap raise.
- Any hit with deg u = g or φ>g basis consequence: reduction debt
  for Coleman logs recorded in the hit record, not discovered later.

## 4. Sequence

1. D0 now (gate, minutes). D1–D3 paper lanes in parallel.
2. P1+P2 first (cheapest, crack19/20 machinery verbatim, calibrations
   in-space), P3a/P3b + P4a–d in parallel disjoint slots.
3. On hit: verifier artefact (D1) → basis-only S1c text with
   saturation sentence whole (swarm110 §5) → registry extension (D2)
   → serialized Lean check. On all-null: P5 pricing decision to main.

Nothing here closes t12 or H2; no generator was found or searched
for in this slot.

RESULT swarm116_t12_gap_next t12_span_claimed=6/7_unverified orbit_span_on_disk=5/7 sixth_record=not_found w=unrecorded gate=D0_recompute producers=P1_ternary176904,P2_sparse47320,P3a_box2m67_75000,P3b_box2m8_312500,P4_vfirst2017in4 P5_m9_25shards_queued_only lane_cap_s=300 disjoint=1 cond2_already_landed_grh=1 payoff=S1b_retirement_only isoUsed=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: t12's 6/7 exists only as a flagged brief transcription
  (swarm110) contradicted-by-omission by mumford_gap's gap-2 header;
  no `(u,v,coords)` record, no `w`, no export sha256 pin, and
  mumford_gap's boxes-run at t12 are quoted inconsistently between
  its own constants (200/16/8/5) and crack19's header (120/8/5).
  Partitioning producers was easy; knowing what base they screen
  against was not on disk.
- Guessed: lane runtimes (judgement from crack19/20 rates, hence
  hard 300s caps + tested-prefix reporting); that mumford_gap
  actually ran at t12 at all (header states the design, no banked
  RESULT log found in this audit).
- Rule that would help: span fractions in briefs cite producing
  script + base basis coords + annihilator `w` + export sha256
  (swarm108/110 friction, third recurrence — now at t12); search
  scripts bank their RESULT line + exact box constants to a log
  file per slice, so "already searched" is a lookup, not archaeology.
