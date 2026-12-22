# lane128_9 — Coleman fusion promotion gate audit + C13 saturation witness step

Verdict: **H2 OPEN, closes=0, promotions=0, true_ann=0, logD5=0.**
No slice promotes: at every slice criterion (iv) label discharge
is 0, so every finite PASS below is presence/shadow only.
Cheapest genuine step executed: **C13 saturation (ℓ=3, basis
Γ=⟨D0,D5⟩) in maximal-order witness form** — finite cert
recomputed + Lean shard emitted mirror-verified (UNCHECKED).
Exactly one criterion flips (saturation form, §3); promotions
stay 0 until ALL criteria + Lean EXIT:0.

Head: brief said `6084dae`; actual local HEAD `af24cea` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `6084dae` verified
ancestor. Scope: only `drafts/lane128_9_fusion.*` written; no
commit/dispatch, no local Lean, no Magma, caps frozen.
`drafts/lane128_9_fusion.py` (sage python) **65/65, EXIT:0**,
deterministic rerun byte-identical log+Lean.

## 1. Gate criteria (template §1, never substitutes)

Promotion of a slice = ALL of: **(i)** Stage-1 gate row, gate
certified on the named row (α₀-unit / A(2)-unit / c_e polygon;
never j0, never dimension); **(ii)** exact lift ⟨α,log D0⟩=0 over
ℚ_p via unit pivot (finite shadow ≠ exact lift); **(iii)** Stoll
cond1/cond2 (q_computed+verifier, or genuine vacuity);
**(iv)** labels **discharged**: L1 row=log D0 identification,
L2 basis-factor folded once + Sage-basis pin, L3 plain-dot
pairing, S1a σ identification (GRH/iso/[269] status whole),
S1b halving completeness (or vacuity), S1c Stoll Thm 2.1 +
saturation ⇒ vanishing, shape/series identification;
**(v)** Lean fused cert instance: finite layer + fused labelled
field + corollary, GHA EXIT:0, axioms standard, binding
mutations. Route B (enlarged Γ) additionally: **Ann∩** of all
basis logs (C13: logD5 row + gate row on intersection + 2×2 unit
minor) and **saturation** of basis Γ at Coleman ℓ. Presence of
label fields/digests, a packaging constructor taking labels as
hypotheses, or a finite shadow PASS discharges nothing in (iv).

## 2. Slice-by-slice audit (banked evidence vs presence vs missing)

| slice | (i) gate | (ii) lift | (iii) cond2 | (iv) labels | (v) Lean cert | saturation | Ann∩/Route B |
|---|---|---|---|---|---|---|---|
| t8 | PASS finite α₀-unit; c_e polygon NOT computed, α₀-sufficiency labelled | shadow 19980 unique mod 3¹⁰ (recomputed §3); exact lift LABELLED | finite {0,σD0}; S1a/b/c LABELLED | presence 11/11, **L2 field absent**, discharge 0 | packaging EXIT:0 51151868211 + lane_next 51180705836, axioms std; cert shard lane125_9 UNCHECKED; rows 87–97 open, row98 finite only | sat3=1 CAS lane126_6 basis ⟨D0,D3,D5⟩, no witness/Lean row | enlarged logs D3/D5 missing |
| C13 | PASS finite A(2)-unit (recomputed) | shadow 6354 **mod 3⁸ only**; exact lift LABELLED | q_computed, finite recomputed; GRH+[269] whole | 10 labelled inputs presence; L2 audit PASS finite/code lane126_3 (shard UNCHECKED); discharge 0 | gate packaging EXIT:0 51187575726, axioms std ×4, sorryAx=0; L2 + this shard UNCHECKED | sat3 CAS coord/second-method → **witness form now (§3)** | **logD5=0** (Sage disc EXIT:1×3; F prototype lane125_4/127_3, disc constants owed); Ann∩ missing |
| t12 | MISSING (no Coleman export JSON) | MISSING | enlarged-vacuous EXIT:0 51156480742, GRH, Stage-1 | owed incl. L2 audit | cond2 row checked; fused cert 0 | sat5=1 (+sat3) CAS basis-Γ | s=7 basis logs missing |
| t15 | MISSING export | MISSING | enlarged-vacuous (venue C13+t15), GRH | owed | fused cert 0 | sat5/sat3 CAS basis-Γ | s=5 basis logs missing |
| t17 | MISSING export | MISSING | enlarged-vacuous EXIT:0 51154123260/51154130775, GRH, iso discharged | owed | fused cert 0 | sat3=1 CAS basis-Γ | s=5 basis logs missing |
| t18 | MISSING export | MISSING | vacuous but **NOT quotable** (merged AS+S1c slot NOT_RUN) | owed | A3/D/AS pieces EXIT:0; merged cond2 0 | sat5=1 rank 11/11 CAS basis-Γ | s=11 basis logs missing |
| t5 | Stage-1 PASS polygon-v1 EXIT:0 banked log 50856229496, **export JSON not on disk** | shadow unpinned (no export) | q_computed export on disk | owed incl. L2 audit | fused cert 0; sat shard lane127_6 UNCHECKED | sat3=sat5=1 witness form lane127_6, Lean UNCHECKED | enlarged log D3 missing; Route-A row unpinned |

Closest slice: **C13 Route A** (only slice besides t8 with export
+ cond2 + packaging EXIT:0, plus L2 audit done; GRH/[269] and
mod-3⁸ ceiling are its debits vs t8).

## 3. Recomputation (closest slice) + executed step

Independent, from source exports only, no repo code imported
(65/65 in log): C13 export sha `8dd9c0dd…`, 23 kernel rows ortho
23/23 mod 3¹⁰, gate row e₀+19476e₂₃, A(2)≡1, gate dot
=760·3¹⁰ exactly, shadow solutions mod 3⁸ exactly [6354]
(brute-forced; 19476≡6354), **c+3⁸ also solves the reps
equation** (precision ceiling demonstrated, not asserted),
pivot true unit 256, L2 double/inverse shadows 3141/1386 mod 3⁸
recomputed from factor ratio 4^±23, pairwise distinct, plain
dots 37422/9234 ≠0; kernel rank mod 3 =15 by own elimination;
cond2 Y∩span(im σ)=π₂Γ, |π₂Γ|=2, kerSigmaDim=0; GRH/[269] flags
present in export; gate-Lean label presence L1/L2/L3/S1a/S1b/
S1c/ShapeTheory; slot log 51187575726 EXIT:0, no RESULT,
sorryAx absent. t8 headline: plain dot 0, hol dot 40554, 13
kernel rows dot 0, shadow 19980 unique mod 3¹⁰ (brute-forced
all residues), Stage-1-only membership string.

**Executed step — C13 sat3 witness cert.** Own Cantor arithmetic
mirroring emitted Lean incl. fuel (div/xgcd 64, reduction 32,
mul 40): rows ℓ=3, p=3, N=529152, k=1, W=176384, lines
(0,1),(1,1),(1,2); p=7, N=13322040702, k=1, W=4440680234, line
(1,0); all four F₃² lines covered, witness ≠0, ℓW·combo=0,
f₁₃ separable, generator pairs valid; exact u∣v²−f₁₃ over ℤ for
D0/D5; N by PARI `hyperellcharpoly` (labelled engine) +
#X(F_p) point count vs L coefficient + N·R=0 (5 random
divisors/prime); **Sage Jacobian witnesses verbatim + N agree**.
Mutations 5/5 detected (W+1; uncovered (1,0)@p3 and (0,1)@p7
witness=0; generator v-flip; banked-pair flip). p=ℓ=3 is
legitimate: implication needs only good reduction + reduction
hom + N annihilating J(F_p), all labelled transfer fields.
`drafts/lane128_9_fusion.lean` (242 lines, sha256 `cc37271a…`,
no imports, `decide +kernel`, `#print axioms` ×4): witness cert
+ C13 gate-dot/shadow/L2-distinctness theorems +
`SaturationC13` labelled structure, no instance claimed.
**UNCHECKED** — kernel cost of the p=7 row (W≈4.4·10⁹, 33-bit
binary smul, genus 12) is the open risk; mirror passes.

Criterion flipped, precisely: saturation(C13, ℓ=3, basis
Γ=⟨D0,D5⟩) from CAS-coord-only (H/3H rows, realisation
external, no Lean row) to witness-form finite cert with emitted
Lean shard. Nothing else flips: (iv) discharge still 0, logD5/
Ann∩ still missing, shard EXIT:0 still owed ⇒ **promotions=0**.

Coordinator dispatch (after commit/push, dedupe recent
heavy-slot runs for this target at pushed head first — note
lane125_9/126_3/127_3/127_6 shards are tracked at local HEAD
but their slot status was not harvested this lane; on-ref ≠
checked, do not quote any as Lean-checked):

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane128_9_fusion.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log target+head+`EXIT:0` (lean kind, no
RESULT — never quote one), 4 axiom lines standard-only,
sorryAx=0. Even on PASS promotions=0.

## 4. Presence-as-promotion overclaims killed

- **K1** STATUS top "Coleman: t8 cert 51180705836 EXIT:0" — that
  run is `lane_next_coleman.lean` packaging with labels as
  hypotheses (lane124_coleman.md §1); cert instances at
  discharged strength =0. "Cert EXIT:0" ≠ promotion.
- **K2** `slice_true_ann=1` / `promoted_slice_true_ann=1`
  naming (lane123_1_integrate.md; solve121_coleman.md friction
  footer): finite-modulo-labels only; quote whole or not at all.
- **K3** Any "C13 shadow c≡19476 mod 3¹⁰": overstates by 3²;
  c+3⁸ solves the same reps equation (§3). Certified: mod 3⁸.
- **K4** "All five full-span slices Coleman-ℓ saturated"
  (solve121_sat/STATUS): basis-Γ, CAS-only; Route A does not
  consume it, Route B still needs every basis log (missing at
  t12/t15/t17/t18); C19 full-Γ saturation NA (span 5/6).
  Saturation presence ≠ fusion progress at those slices.
- **K5** t5 "sat3=sat5=1 + Stage-1 PASS" as near-promotion:
  export JSON absent from disk, α₀ sign flips between banked
  runs (−1 EXIT:1 50855153856 vs +1 EXIT:0 50856229496) so no
  pinned row, sat Lean UNCHECKED, labels/L2 owed.
- **K6** C13 export provenance "saturation NOT certified" is
  stale in the opposite direction (sat3 CAS + now witness
  form); its "necessary-not-sufficient pending true-Ann
  intersection" remains binding for the gate row itself.

## Real vs prep

Real: gate audit with per-slice evidence classes; C13/t8 finite
claims independently recomputed (65/65); C13 saturation
witness cert executed and Sage-cross-checked, flipping the
saturation-form criterion. Prep: Lean shard (UNCHECKED),
dispatch card. No label discharged, no logD5, no promotion,
no close.

```
RESULT lane128_9_fusion checks=65/65 closest=C13_routeA c13_kernel_ortho=23of23 shadow=6354_mod3pow8_unique gate_dot=760_3pow10 L2_shadows=6354_3141_1386_distinct_mod3pow8 cond2_finite=PASS slot51187575726=EXIT0_axioms_std t8_plain_dot=0 shadow19980_unique_mod3pow10 step=C13_sat3_witness_form p3_lines01_11_12_W176384 p7_line10_W4440680234 sage_crosscheck=1 mutations=5/5 lean_shard=UNCHECKED_shacc37271a labels_discharged=0 logD5=0 promotions=0 true_ann=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: brief head `6084dae` already superseded (`af24cea`,
  ancestor-verified). Rule: quote actual HEAD + ancestor check,
  never brief head as current.
- Trouble: first emitted Lean header named a forbidden tactic
  in prose (lane125_9 friction, repeated). Rule: hygiene-grep
  the emitted shard for forbidden shapes before banking; fixed
  and rerun, grep count 0.
- Trouble: p=ℓ witness row invites convention rejection despite
  valid implication. Rule: state the three consumed inputs
  (good reduction, reduction hom, N-annihilator) wherever a
  p=ℓ row is banked.
- Guessed: Lean shard compiles within slot (p=7 W 33-bit smul
  kernel cost). Not verified: label mathematics, logD5, Ann∩
  gate row existence, slot status of lane125_9/126_3/127_3/
  127_6 shards, pushed-ref currency.
