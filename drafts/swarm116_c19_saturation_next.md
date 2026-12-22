# swarm116 — C19 saturation / Coleman fusion: next exact step

Date: 2026-12-21. Light audit only: no execution/git/Lean/GHA/CAS
run by author; this file is the only write. Sources:
`swarm108_t18_c19_enlarged_feasibility.md`,
`swarm110_saturation_pricing.md`, `swarm112_saturation_next.md`,
`swarm112_c13_R3_design.md`, `swarm112_c19_theory.md`,
`swarm112_c19_R1_ideal.md`, `swarm112_c19_R1_gp_slot2.md`,
`swarm112_c19_R2.md`, `swarm93_c19_ortho.md`,
`swarm116_crack97_full_partition.md`, `swarm116_crack100.md`,
`swarm116_crack101.md`, `swarm116_next_critical.md`.
No Magma (no licence). H2 OPEN; `delta_paid=0`, `closes=0`.

## 0. Headline verdict

**There is no purchasable C19 saturation or Coleman-fusion step
today. Spend on both = 0 until (a) a closing generator with
`c5+c6=1` lands AND (b) the iso row discharges (`isoUsed=1`,
`kerDimUpper=7` → 0/6).** The exhausted crack territories change
nothing about that gating; they only retire monic-integer box
search as the way to get (a). The exact next steps are therefore
upstream of fusion, in §3, and only one of them (the Coleman
ortho re-export retry) is a Coleman artefact at all — Stage-1
only, explicitly not fusion.

## 1. State, with evidence (ceilings whole)

- Span **5/6** in the computed kernel, basis D0, D5, D7, D14
  (`u=Φ₁₄`, `v=1+2y²+2y⁴`), crack20 (`u=y⁷−y⁶−1`, coords
  `[1,1,1,1,1,1]`); span = `{c : c5+c6=0}`, closing test
  `c5+c6=1` (indices 4,5). π₂(Γ_enlarged) index 2 in im σ, so
  enlarged-Γ cond2 vacuity is infeasible; C19 cond2 rests solely
  on the landed `q_computed` row (GRH=1, isoUsed=1) and must not
  be displaced (swarm108 §§2–3,5).
- `isoUsed=1`, `kerDimUpper=7`, GRH=1, bnfcertify never run at
  C19: span is 5 inside a possibly-deficient kernel, potentially
  5/7 against the true one. Never quote bare kerDim=6. Even a
  closing hit gives 6/6 only inside that kernel; the enlarged
  emit refuses at isoUsed≠0 (swarm108 §3, swarm112_c19_theory §0).
- Territories exhausted as producer, span 5/6→5/6 throughout,
  `hits=0 raising_hits=0 delta_paid=0 closes=0 grh=1`:
  crack97/crack81 deg16 w7 |3|-present full 36-cell partition,
  1,319,077,760 tested, every cell RESULT+EXIT:0
  (swarm116_crack97_full_partition); crack100+101 deg14 w7
  |3|-present c0=+1 halves, 2×36,516,480, completing that cell
  (452,255,232 total; quote the pair, each sheet names the other
  half deferred). Earlier dead territory (ternary deg5..18,
  sparse/coeff-2/coeff-3 cells, cyclotomic orbits) is catalogued
  in swarm112_c19_theory §0 — all of it monic integer `u`,
  deg ≤ g, or cyclotomic-shaped. Absence there is a height/shape
  statement, never non-existence: if s=6 is true, Cassels–Tate
  parity gives r=6 and a `c5+c6=1` class exists (labelled bridge).
- Coleman at C19: only legacy `coleman_t19_p3_logD0_export.json`
  in tree; `coleman_c19_p3_logD0_export_v2.json` does not exist
  (checked this slot). Legacy defect is a one-digit precision
  shortfall (kernel row 34 dot `=3^9` mod `3^10`, 34/35 dots
  0 mod `3^10`, gate row clean, A(2)≡1 mod 3) — quote only that
  full form, never bare `ortho_mod_ok=false` (swarm93 §1).
  Stage-1 D0 row only; `true_ann=0`, promotions=0.

## 2. Why saturation/fusion spend is 0 (A/B/C split, swarm110)

- **A (rank r=s) / B (2-saturation, index odd): not bought.**
  Free-given-Selmer-identification only at span-full slices;
  C19 is gap-1 *and* iso-gated, so not even conditionally bought.
  If true s=7, basis/span/any log lattice computed now is scrap.
- **C (3-saturation / Coleman log primitivity): UNKNOWN (R5)**,
  and the priced positive route is dead as a template: swarm112
  C13 R3 design returned **K-design kill** — primitivity against
  the normalised integral lattice `L` proves nothing about
  primitivity in `Λ=log J(Q₃)` (`Λ≠L` in general), and the C13
  pilot was pre-determined inconclusive (`log D0 ∈ 3L`). Do not
  port the L-test to C19, do not compute C19 basis logs "for
  saturation", and do not fan R3 out. A corrected Λ-test (local
  3-divisibility: `J(F₃)` arithmetic at genus 18, lifts, `9L`
  check) is unscoped re-pricing, not a slot (swarm112_c13_R3 §5).
- **Torsion:** `tors: UNPINNED` at C19 (all five slices); state
  everything in `J(Q)/tors`; `J[2](Q)=0` is the only pin on
  record. No torsion-computation escalation (swarm112 Step 0
  ceiling).
- **Coleman fusion proper** needs logs of a full basis of
  Γ_enlarged plus C for primitivity of exported congruences
  (annihilator *span* over Q₃ needs only A; `ortho_mod` at prec
  needs `v₃(index)=0`). C19 has one D0 log, no sixth generator,
  unknown s∈{6,7}: the annihilator of the known five is the
  wrong dimension and any fused row emitted now would be
  conditional on a basis that does not exist. Reject at brief
  stage. Cond2 needs none of A–C, so nothing landed waits on
  this file.

## 3. Exact next steps (upstream, gated, caps frozen)

In parallel where disjoint; each gates only its own successor.

1. **R1 calibration gp slot — the closing-generator critical
   path.** Unit-only α-reduction is killed (K1a, plateau
   ≥17 bits); the live route is the ideal-norm sweep with tiers
   T0 B≤10², T1 ≤5·10³, T2 ≤5·10⁴, ceiling exhausted at T2,
   T3 gated, **T4 = Jason** (swarm112_c19_R1_ideal). Its
   mandatory calibration gate is still `UNDISCHARGED`,
   `dispatched=0`: dispatch exactly the swarm112_c19_R1_gp_slot2
   spec — kind=gp, target `drafts/swarm112_c19_R1_gp_calib2.gp`,
   caps **inner1800 / timeout60 / parisize=2e9 frozen**, kill
   line mean 1.40s per `bnfisprincipal` call, Fincke–Pohst sieve
   (Babai-only is INVALID, false-negative ~1−λ), controls
   in-slot. No T1/T2 sweep before this returns RESULT+EXIT;
   missing RESULT = failure. A hit lands only as exact
   `(u,v,coords c5+c6=1,β,unit exponents)` with independent
   coords recomputation.
2. **R2 non-monic a=2 cells — cheapest search-shaped complement**
   (design only so far, swarm112_c19_R2): cells A deg13..18 w≤6
   (79,488,304) + B deg5..12 w5..8 (49,699,584), odd-present,
   norm screen `Res(U,f)·2` square; 2 light slots in parallel,
   ≤300s/cell cap frozen, one cell per lane. Kill: A+B empty ⇒
   a=2 sparse shape dead at that weight; a≥3 / w≥8 only on a
   positive R1 height signal, never blanket-scan. (R4 orbit
   variants, 1 light slot, and R3 unreduced deg19..28 w≤6 remain
   priced behind these per swarm112_c19_theory §7; total theory
   ceiling ~6 light + 2 medium before re-decision.)
3. **Coleman ortho re-export retry — only Coleman step staffable,
   Stage-1 ceiling.** One retry of `drafts/coleman_c19_reexport.py`
   with `--prec 12 --guard-prec 20 --internal-guard 16`
   (internal_guard knob only; prec/guard settled, do not touch),
   kind=sage, **inner cap 1800 frozen** (failed attempt
   50855187022: 344s, `RESULT exit=1`, precision 11<12, honest
   refusal, no JSON). Acceptance, all required: `RESULT exit=0`,
   landed v2 JSON + sha256, validator recomputing all dots from
   bytes (expect `ortho_mod_ok=true`, worst dot valuation named),
   binding mutation, legacy cross-check `c≡28917 (mod 3^5)`,
   A(2)≡1 mod 3. If guard16 still refuses below prec12: stop,
   record the deficit, re-price — do not iterate blindly or
   lower prec. Payoff even on PASS: conforming Stage-1 export
   only; promotion/true-Ann/fusion still owed, GRH/iso labels
   unchanged, closes nothing.
4. **Price the C19 iso discharge (1 light design slot, no CAS).**
   No priced C19 iso route exists in the sources read (t17's
   Route A/B pricing does not transfer by assertion). Until
   isoUsed=0 is priced and run, even a closing hit cannot unlock
   enlarged cond2, saturation A/B, or fusion — so this design
   slot is on the critical path *before* any of those spends,
   and its output must state s=6-vs-7 decision procedure, caps,
   and kill lines, or record iso as unpriced-blocked.

## 4. Jason flags (nothing below is authorised by this note)

- R1 tier T4 (and T3 gate), any cap raise (gp inner1800,
  sage inner1800, 300s cells), prec>12, a≥3/w≥8 blanket scan,
  theory spend past ~6 light + 2 medium: **Jason/main decision**.
- Corrected R3 Λ-test in any form: fresh Jason/main re-pricing
  with swarm112_c13_R3_design in hand; R5 (UNKNOWN, conditional
  rows) is the default until then.
- Saturation/Coleman-fusion spend before closing gen + iso=0:
  not a Jason ask — refused on the evidence above, price 0.
- R6 (delta) stays deferred, R3-leaf held last, per standing
  defaults; nothing here moves % unconditional / % LTS.

RESULT swarm116_c19_saturation_next span=5/6 closing_test=c5+c6=1 isoUsed=1 kerDimUpper=7 grh=1 territories_exhausted=crack97_deg16w7_36cells_1319077760,crack100_101_deg14w7_cell_452255232 saturation_A_B=not_bought_gap1_iso C_3sat=UNKNOWN_R5 R3_Ltest=K-design_kill_do_not_port tors=UNPINNED_J(Q)/tors coleman=D0_stage1_only_ortho_prec_shortfall_v2_absent fusion_spend=0_until_closing_gen+iso0 next=R1_gp_calib_slot(inner1800_timeout60_kill_mean1.40s_gate_UNDISCHARGED_dispatched0),R2_a2_cellsAB_129319824_2light,coleman_reexport_retry(prec12_guard20_internal_guard16_inner1800),price_C19_iso_discharge_1light jason=R1_T4,cap_raises,prec_gt12,theory_ceiling,R3_Lambda_reprice delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: "territories exhausted" in the brief is true only
  cell-by-cell (crack97 full partition; crack100/101 pair each
  naming the other half deferred) — STATUS head (12:15) predates
  both, so coverage had to be re-derived from swarm116 sheets;
  and no source prices C19 iso discharge, the actual gate behind
  the generator hunt.
- Guessed: that R1 calibration + R2 a=2 remain undispatched
  (their sheets say `dispatched=0`/`design_only=1`; no newer
  sheet read contradicts it — main to confirm before dispatch);
  slot prices are inherited judgement, no runs.
- Rule that would help: every "saturation/Coleman next" brief
  tags A/B/C and names the iso status at first use (swarm110
  rule, still not followed), and complementary-half crack pairs
  are folded together with summed totals so "exhausted" is
  quotable without re-audit.
