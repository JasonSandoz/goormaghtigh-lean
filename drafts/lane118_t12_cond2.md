# lane118-2 — t12 cond2/saturation next step (both branches)

Date 2026-12-22, head `40163f3`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Writes only
`drafts/lane118_t12_cond2.py/.log/.md`. No local Lean, no commit/push,
caps frozen, no R3/cap/Magma. H2 OPEN, `delta_paid=0`, `closes=0`.

## Verdict first

**Conditional plan ready; nothing promoted here.** Moonshot239 claims
t12 span 5/7→7/7 (40 raising hits, GRH-conditional kerDim=7);
lane118-1 verifies independently in parallel, result unknown to this
lane. My exact checks (`lane118_t12_cond2.py`, EXIT:0, 3.1s) recompute
the finite data the IF-branch consumes and they are internally
consistent: basis rank 7, π₂(Γ_enlarged)=im σ (128=128, localDim 25).
That is plan support, **not** a second verification verdict — promotion
needs lane118-1 + the verifier artefact in §1.3. If 7/7 holds, t12's
next step is cheap and mostly mechanical (128-vector row, cf. t18's
2048); the expensive debts (Coleman fusion, delta_class/GRH) are
unchanged in kind. If rejected, §2 prices the gap hunt.

Context correction worth stating: t12 **already has** a landed
q_computed cond2 row (`cond2_t12`, v8/v10, GRH-conditional, Stage-1,
amended halving gate). So enlarged-Γ vacuity does not create cond2 at
t12; it (a) retires S1b/halving-gate dependence for cond2, and
(b) — the real prize — buys rank=7=kerDim modulo Selmer identification,
which is exactly the Coleman true-annihilator membership input
(Route B, previously "unpriceable" at t12).

## 1. IF 7/7 holds

### 1.1 Enlarged Γ (basis-only, pinned by my run)

Γ_enlarged = ⟨D0, D3, D6, D7, D12, phi14_deg6, mumford_deg4⟩, where
the two new generators are moonshot239's smallest raising divisors
(coeffs low→high, `u | v²−f₁₂` exact, `f₁₂=[1]+[4]*23`, v already
reduced mod u):

| name | u | v | kernel coords | e=(c4,c3⊕c5) |
|---|---|---|---|---|
| `phi14_deg6` | `[1,-1,1,-1,1,-1,1]` (=Φ₁₄, orbit-family shape, not in t12 base) | `[-1,0,-2,0,-2]` | `[1,0,0,0,1,1,1]` | (1,1) |
| `mumford_deg4` | `[1,2,2,1,1]` | `[-5,-4,6,14]` | `[0,1,0,0,1,0,0]` | (1,0) |

Base coords (asserted = swarm116 P4 pins, all e=(0,0)): D0
`[0,0,0,1,0,1,0]`, D3 `[0,1,0,0,0,0,1]`, D6 `[1,0,0,0,0,0,0]`,
D7 `[1,0,1,1,0,1,1]`, D12 `[0,1,0,0,0,0,0]` (rank 5); non-basis
checks D21 `[1,1,1,0,0,0,0]`, D23=D0, D24 `[0,0,1,0,0,0,0]`.
Each new generator is load-bearing (drop either → rank 6, π₂ size
64≠128, asserted). Degrees 6 and 4, both < g=11: **no Mumford
reduction owed** for Coleman logs. The other 38 raising hits are
bank/relation checks only, never generators (basis-only rule).

### 1.2 Saturation: what is owed, exactly (A/B/C split, swarm110)

- **A (rank r=7) + B (2-saturation, index odd): no new computation.**
  Span-full + computed-kernel = true Sel⁽²⁾ + S1a identification ⇒
  r=7, Sha[2]=0, index finite and odd. But the identification is
  GRH-conditional (certifyResult=0; isoUsed=depUsed=0,
  kerDim=kerDimUpper=7, omitted=[] — asserted from export
  `t12_selmer_fast_v3.json` sha256 `b5efe3fd…fb01`). So A+B are
  quotable only as "2-saturation via span-full + Selmer identification
  (GRH-labelled, isoUsed=0); 5-saturation UNKNOWN". The implication is
  a theory-field (S1a/S1c) statement, never folded into the finite
  row's headline. GRH removal = delta_class lane (§1.4), dominant cost,
  not priced here.
- **C (q-purity at the Coleman prime): genuinely owed, span-blind.**
  t12 Coleman prime is p=5 (2 known disks, Stage-1 export exists), so
  the swarm110 "3-saturation" slot reads **5-saturation** here: index
  prime to 5 / Γ-log lattice primitive mod 5. A generator divisible by
  5 in J(Q) is invisible to every F₂ coord. Default R5: record
  `index_5_part: UNKNOWN`, Coleman rows exported with lead gate
  explicitly conditional; price 0. Positive route (R3-analogue, only
  when Coleman fusion is staffed and basis logs exist): local
  log-lattice primitivity at p=5 against a normalised integral basis —
  1 design slot (normalisation is the content) + 1 CAS slot; local
  index divisible by 5 is inconclusive, fall back to R5, do not
  escalate precision. No Magma saturation (R4 infeasible, R2 dead —
  swarm110, not re-litigated).
- **Torsion convention (cheap, mandatory):** state saturation in
  J(Q)/tors or pin J(Q)_tors by reduction mod two good primes
  (shared Step-0 slot, swarm112); export normalisation already says
  "torsion not subtracted" — do not silently assume tors=0.
- **Cond2 vacuity needs none of A–C.** Do not block §1.3 on saturation.

### 1.3 Cond2 row emission (following gen_cond2_bridge conventions)

Add `"t12"` to `ENLARGED` in `drafts/gen_cond2_bridge.py`
(ENLARGED_ORDER `["c13","t15","t18"]` → append `"t12"`), mirroring the
t18 entry: `key/display/suffix/infix="t12"/"t12"/"12"/"t12"`, t=12,
branch A, local_dim=25, expected_ker_dim=ker_dim_upper=7,
tag=`im_eq_pi2Gamma_enlarged`, expected_selmer_sha256=`b5efe3fd…fb01`
(full pin in P4 spec), expected_omitted=[], iso/dep=0,
certify 0/0, basis/basis_coords/nonbasis_coords per §1.1,
orbit_meta for d∈{3,6,7,12,21,23,24}, mumford_meta pinning both
(u,v) pairs exact (v sign flip = drift, refuse), and
**reuse_sigma=True** (unlike t18: `sigmaCols12`/`sigmaD0_12`/`zero25`
already exist in the landed bridge from the q row — C13 precedent;
generator must refuse name collision / sigma mismatch instead of
emitting fresh copies). Schema work: t18's mumford-kind generalisation
already landed in the generator, so t12 should need **no new schema**
— verify byte-identical C13/t15/t18 regression emits before trusting
that (swarm111 §6.1 gate).

What must be proved (finite layer only): basis coords span F₂⁷ ⇒
π₂(Γ_enlarged)=im σ as sets (128 vectors of length 25 each side,
sorted, nodup) ⇒ cond2 `q(i(X)+Γ)∩im σ ⊆ π₂(Γ)` holds for every
q-set Y; q is not computed for this row, no qSet def may be attached
(S1b not-applicable; attaching the landed halving Y re-imports the
retired obligation). Emitted defs/theorems (t18 naming pattern):
`gammaCoords12Enlarged`, `pi2Gamma12Enlarged`, `imSigma12`;
`shape_t12_enlarged`, `span_gamma_t12_enlarged_eq_univ`,
`cond1_t12_enlarged`, `cond2_t12_im_eq_pi2Gamma_enlarged`
(`imSigma12 = pi2Gamma12Enlarged`), all `by decide +kernel`, no
native_decide, Init.Prelude only. Size is trivial vs t18 (256 lines
of 25-bit vectors vs 4096 of 37-bit): monolith decide risk low, but
pre-register the per-row split fallback anyway (phi-t10/t17 lesson;
~90s SIGTERM canceller per lane117 — split first if in doubt).
Header ceilings verbatim: tag, q_computed=0, GRH=1, isoUsed=depUsed=0,
certify 0/0, kerDim=kerDimUpper=7, kerSigmaDim=0, omitted=[],
Stage-1 not true-annihilator, S1a/S1c outside file, basis named,
non-basis = checks only, "nothing here closes t12", saturation
sentence from §1.2. Quotable form only: `tag=im_eq_pi2Gamma_enlarged,
GRH=1, Stage-1` — never bare "t12 cond2=1" (already true via q row;
the enlarged row's claim is S1b retirement).

Prerequisite artefact (owed, gates quotable PASS): independent
verifier, schema e.g. `lane118_t12_enlarged_verify/v1`,
`imports_orbit_coords_or_cond2=0`, recomputing coords from (u,v)/orbit
data without the producer coords path, exact-division quotients
recorded, mutations rejected ≥1 (flip coord bit, drop a hit → span-6
π₂=64 substitution, old π₂(⟨D0⟩)=2 substitution, v sign flip, label
flips GRH/iso/kerDim, qSet supplied, wrong sha256). Producer
(moonshot239) + this lane's recompute are both self-checks, not
verification. Lane118-1 may already be producing exactly this —
coordinator to dedupe before staffing.

### 1.4 Still owed after the row (unchanged debts, repriced inputs)

- **Coleman fusion (now staffable):** rank 7, g=11 ⇒ Ann dimension 4.
  Owed: p=5 logs of all 7 basis generators (deg<g, no reduction),
  ortho/log matrix, α₀-unit or c_e Newton gate (never j0), promotion
  from Stage-1 (`coleman_t12_export.py` exists; promotions still 0),
  5-saturation conditionality per §1.2-C riding the lead gate.
  Membership is GRH-labelled until delta_class lands.
- **delta_class:** numeric BDDF gate already closes at t12 (margin
  +2.184, 148,992 records exact-verified); owed is Poitou explicit
  formula in Lean + quotient/H_known accounting. `delta_paid=0`,
  GRH label retained until then. 7/7 does not move this.
- **Assembly/LTS wiring** of the enlarged row + S1c restatement
  (basis-only Γ definition per §1.1) — main-agent/coordinator scope.

### 1.5 Dispatch sequence (main agent only)

1. Lane118-1 verdict lands; if 7/7, verifier artefact (§1.3) EXIT:0.
2. Generator edit + regression byte-identical + mutation gate +
   simulation (span 7, π₂=im σ 128, D0 calibration) — light, local.
3. Staging emit only; `--check` PASS; record canonical command +
   expected sha256. Bridge not edited in place; main promotes.
4. Commit on ref (Jason/coordinator decision — not this lane), then
   GHA heavy slot **only** with
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, requiring
   RESULT+EXIT in slot.log (wrong-ref runs vacuous; Lean slots carry
   no RESULT token — acceptance = slot.log target+head+EXIT).
   Dispatching before the target is on the ref is guard-refused /
   vacuous — do not.
5. Axioms slot same ref; then STATUS/OBLIGATIONS fold (span 7/7,
   S1b retired at t12, saturation sentence §1.2) by coordinator.

## 2. IF rejected (span stays 5/7, or only one e-type survives)

Annihilator types still missing: screen e(c)=(c4, c3⊕c5); 7/7 needs
two verified hits of distinct nonzero types among (1,0),(0,1),(1,1).
Full rejection ⇒ both directions missing (gap 2); one type surviving
⇒ 6/7, gap 1, remaining screen is the single functional vanishing on
base+survivor (recompute annihilator before any further producer run;
do not reuse e blindly). Existing q-row cond2 and delta numeric gate
are unaffected either way; Coleman stays Stage-1-only (rank unknown
in [5,7]… precisely r≤7, Γ rank ≥5 conditional).

Next producer spaces, priced, disjoint from killed sparse/cubic/
ring/v-first-ternary (moonshot239 A/B/P killed-or-rejected, P4 cubic
313 killed, sparse rings to d=±10 killed, banked union 1,297):

| space | size | price / note |
|---|---|---|
| sparse ring d=±11, c∈{±1..±4}, k≤11 | 90 new v | ~1 light slot, factor screen; cheapest, low prior |
| c=±5 ring, d∈[−8,8] | 187 v | 1 light slot |
| quintic ternary v, deg≤5 | 240 v | 1 light slot; extends 239's shape downward-dense |
| cubic v coeffs [−3,3] | 854 new v | 1 slot |
| sparse shells d∈±[10,16] / c∈±[5,8] | 623 / 751 v | 1 slot each |
| v-first extension: v=1+2w / 3+2w, w ternary deg 9–11; v=5+2w deg≤7 | 3^9..3^11 — shard | PARI batch, chunk ≤2000 vectors (239 friction); price scoring, not just factorisation |
| P1 ternary monic u deg 6–11 | 176,904 u | spec'd, never run; multi-shard |
| P2 sparse u (trinomial/quadrinomial) | 45,900 assigned | pilot exists, full_run=0, sign-off gated |
| P3a/P3b dense box-2 u deg 6–8 | 71,524 / 306,866 | spec'd, never run; heaviest |
| non-monic a=2 (half-integer u) | unspec'd at t12 | disjoint from all monic lanes; design slot first |

Order: rings/quintic/cubic-widened (cheap v-first, same pipeline as
239) → v-first deg 9–11 shards → P2 (pilot exists) → P1 → non-monic
design → P3. Every hit still owes independent verifier before a span
number is quoted (P4 two-hit rule); no cap raise authorised by this
plan.

## 3. Exact checks run here

`drafts/lane118_t12_cond2.py` (EXIT:0, 3.1s, log alongside): export
sha256 asserted; Slice(12) kerDim 7 / span 5 / localDim 25;
isoUsed=depUsed=0, kerDimUpper=7, omitted=[], certifyResult=0,
kerSigmaDim=0; base coords = P4 pins, all e=(0,0); both hits
`u|v²−f₁₂` exact by own Fraction division, v mod u = v, coords via
`Slice.coords_of_beta(beta_of_u(u))` = 239 pins, e-types (1,1)/(1,0);
rank 5→7, each hit load-bearing; π₂=im σ=128 equal, span-6 π₂=64,
π₂(⟨D0⟩)=2; mutations: v-constant+1 breaks division (×2).

```
RESULT lane118_t12_cond2 conditional_on_moonshot239=1 kerDim=7 span_base=5 span_enlarged=7 basis=D0,D3,D6,D7,D12,phi14_deg6,mumford_deg4 e_types=(1,1),(1,0) pi2_eq_im_sigma=1 enum=128 localDim=25 kerSigmaDim=0 isoUsed=0 GRH=1 cond2_tag_candidate=im_eq_pi2Gamma_enlarged sat_2=free_given_selmer_id sat_3_or_5=UNKNOWN delta_paid=0 closes=0 mutations=3
EXIT:0
```

## Friction footer

- Slowed by: "cond2 vacuity at t12" brief framing vs landed reality —
  t12 already has a q_computed cond2 row, so the enlarged row's value
  (S1b retirement + Coleman rank) had to be re-derived from
  cond2_rows_landed_v10 + coleman_t11_t12_next rather than the brief;
  swarm110's generic "3-saturation" also needed translating to
  5-saturation at t12's Coleman prime.
- Guessed: verifier schema name, reuse_sigma=True correctness
  (inferred from sigmaCols12 already in bridge + C13 precedent —
  generator author must confirm), rejected-branch slot prices
  (judgement from lane117/crack104h counts). Nothing load-bearing in
  §1.1/§3 is guessed; all pins recomputed in-run.
- Rule that would help: briefs for enlarged-Γ rows state whether a
  q-row already exists at that slice and name the Coleman prime, so
  saturation is quoted as q-saturation for the right q first time.
