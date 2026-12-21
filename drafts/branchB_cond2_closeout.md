# Branch B cond2 closeout — C7 / C13 / C19 state and remaining gates

Date: 2026-12-20 ~01:50 PST (H2 swarm16 9/10). Scope: this file
only. No Lean check, no git, no heavy CAS by author; nothing
committed/pushed/submitted. Synthesis of landed logs/exports only;
computes nothing new. Supersedes the C19/GRH paragraphs of
`drafts/branchB_cond2_summary.md` (2026-12-19 23:20 PST) and the
C19-cond2 lines in `STATUS.md`/`OBLIGATIONS.md` as of 01:30 PST,
which predate the C19 toy/calib/diag logs below. Main agent folds
into STATUS/OBLIGATIONS; do not stack another status sheet.

**Headline.** Cond2 finite evidence now exists at all three Branch
B curves, at three different strengths — do not flatten them:
C7 vacuous + unconditional (gate proper, no q needed); C13
`q_computed` PASS, Q-verifier ok, but GRH-conditional with the
[269] audit still owed; C19 diagnostic `cond2=1` EXIT:0 at N=500
(pricing run, no-PASS-claim by design) with production N=200
in flight and no EXIT/RESULT/verifier row yet at writing time.
No curve is closed: theory-bridge identification (S1a/S1b/S1c,
B1/B2/C1/C2), Coleman true-Ann assembly, GRH removal (C13/C19),
iso row (C19), and Lean wiring into `curve_B` all remain.
Branch B / H3 / H2 remain open.

## 1. Per-curve cond2 state (exact labels, quote whole)

Cond2: `q(i(X)+Γ) ∩ im σ ⊆ π₂(Γ) = {0, σ(d0)}`, Γ = ⟨D0⟩,
X = {y ≡ 4 mod 8}, reps y = 4, 12, 20, 28, halving at p=2.
Cond1 (ker σ ⊆ ⟨d0⟩) + cond2 ⇒ rational endgame points lie in
saturation(⟨D0⟩) ⇒ Stage-1 Coleman D0-log row `[1,0,…,0]`,
A(2)=1 is a true-Ann row for the slice, modulo §3 theory fields.
Stage-1 rows alone are necessary-not-sufficient.

| curve | kerDim (upper) / thr | s | cond2 tag | evidence | labels carried |
|---|---|---|---|---|---|
| C7 | 1 / 4 | 1 | `im_eq_pi2Gamma` (vacuous) | σ 15/15, σ(d0)=e₁₁≠0, im σ = π₂(Γ); validation q-run N=90/100 EXIT:0 | unconditional, bnfcertify=1, isoUsed=0, GRH=0 |
| C13 | 2 / 10 | 2 | `q_computed` PASS | N=170/180 stable, depth 1, \|Y\|=4, calib=1, EXIT:0; Q-verifier ok | **GRH=1**, isoUsed=0, **[269] audit owed** |
| C19 | 6 (**7**) / 16 | 6 | diag `q_computed` cond2=1; production pending | toy+calib PASS; diag N=500/510 EXIT:0 depth 1 \|Y\|=4; prod N=200 started, no EXIT yet | **GRH=1**, **isoUsed=1**, kerDimUpper=7 |

### C7 — done at finite layer, unconditional
- Selmer `RESULT c7_selmer PASS rank=17 kerDim=1 … sigma_rank=15/15
  cond1=1 isoUsed=0` (`drafts/pari_20261219_c7_selmer_fast16.log`),
  bnfcertify=1, JSON verifier PASS.
- Gate is vacuity, not halving: s=1, rank σ=1 ⇒ im σ = {0, σ(d0)}.
  Halving run `drafts/stoll_q_c7_validation_20261219.log`
  (`cond2=1 tag=q_computed_validation N=90/100 stable=1 calib=1
  GRH=0 EXIT:0`, export flag `VALIDATION-ONLY-NOT-C7-GATE`) is
  plumbing licence only — never quote as "C7 gate proved by halving".
- Remaining for C7 is not cond2: theory identification + Coleman
  assembly + Lean `curve_B` instantiation (§3). It is the
  calibration artifact: land fused field first.

### C13 — cond2 computed, GRH + 269 attached
- Selmer rank=43 kerDim=2 σ 27/27 cond1=1 isoUsed=0 GRH=1
  (`drafts/pari_20261219_c13_selmer_fast4.log`); JSON verifier PASS
  post f-truncation fix (finite data only, never upgrades GRH).
- Not vacuous (s=2, |im σ|=4 vs |π₂(Γ)|=2). N=130 EXIT:4 trust-floor
  refusal was the guard working, not a failure. Rerun
  `drafts/stoll_q_c13_20261219_n170.log`: `RESULT stoll_q t=13 s=2
  cond2=1 tag=q_computed depth=1 |Y|=4 N=170/180 stable=1
  constancy=mod8 calib=1 GRH=1 isoUsed=0` + EXIT:0; export
  `drafts/stoll_q_c13_export.json`, Q-verifier ok (STATUS 01:30).
- **[269] still owed:** `omittedModelBadPrimes=[269]` (unramified
  index prime, index 2^12·269) carried into the q-export provenance
  as "audit owed/deferred, omission not yet justified"; verifier
  warning "omission must be justified (269 rule) before import"
  (`drafts/c13_verify_report.md`). Discharge = justify under the
  269 rule or include/account for 269. Until then the C13 export
  is not importable as a completed certificate, independent of GRH.

### C19 — diagnostic landed, production in flight (new since STATUS)
- Selmer export2 `RESULT c19_selmer rank=46 kerDim=6
  sigma_rank=39/39 cond1=1 isoUsed=1 GRH=1` + EXIT:0
  (`drafts/pari_20261219_c19_selmer_export2.log`); verifier PASS
  (0 errors, 4 warnings: fieldDisc cofactor, quadpair/divpoly
  exporter-asserted, iso) VERIFY_EXIT:0 (`drafts/c19_verify.log`).
  Quote kerDimUpper=7, never bare 6, while isoUsed=1.
- Toy PASS (`drafts/stoll_q_c19_toy_20261220.log`, mu1_zero=1,
  mu_minus_z_sigmaD0=1, pass=1, EXIT:0; first EXIT:127 was
  `/usr/bin/time` absent, no CAS ran — not a failure) and calib
  PASS (`drafts/stoll_q_c19_calib_20261220.log`, calib=1, N=500,
  EXIT:0), both s=6=kerDim, floor T=84.
- Diagnostic (no-PASS-claim, pricing only, per
  `drafts/c19_halving_reprice.md`; N=230/240 void, never run):
  `drafts/halving_c19_diag_v6_n500_20261220.log`
  `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 |Y|=4
  N=500/510 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`,
  EXIT:0, Lmax=93, 719.5s; export
  `drafts/stoll_q_c19_diag_v6_n500_export.json`. **Diag is pricing
  evidence, not the quoted PASS** (same discipline as t8 diag).
- Production `drafts/halving_c19_prod_v6_n200_20261220.log`
  (N=200 = ceil10(99+93), floor T=84, cap 3600) started
  2026-12-20T09:47:03Z; at writing time the log ends mid-tree
  (depth-0 pairing nodes), **no RESULT, no EXIT, no production
  export, no Q-verifier row**. Next main-agent step when it lands:
  Q-verifier on the production export, then fold RESULT verbatim.
  EXIT:4 = trust-floor guard + reprice, never widen tolerance;
  expiry EXIT:124 = not success; caps not silently extended.

## 2. GRH / iso gates (cond2 pays neither)

- **C13:** full + quotient bnfcertify EXIT:124 @3600s,
  pre-registered no-rerun. Slack 8. δ_unit = 0 landed
  (`drafts/delta_unit_legendre_c13_20261220.log`:
  `RESULT delta_unit C13 rank=13 dunit_hi=0 GRH_class=open
  slack=8 EXIT:0`; units scope, S-unit identification owed).
  δ_class still null/unbounded ⇒ δ_total null, `header.grh`
  stays true, rank-bound closure not established. Closing needs
  δ_class ≤ 8 exactly (zero headroom); GS gives d ≤ 9 conditional
  on unproved 2-tower finiteness — one over budget, trades GRH
  for a named hypothesis, removes nothing
  (`drafts/gs_delta_class_c13_exec.md`, `drafts/lts_delta_c13.md`).
  σ/Stoll route needs δ=0 total or cond1/cond2-immunity proof;
  slack absorption never closes σ. Any δ≤slack close is
  provisional until ambient injection B1/B2a is proved.
- **C19:** certify unattempted; no speculative slot at
  log10|d_K|≈82.6 on C13 precedent (longer caps = Jason
  machine-commitment decision, `certify_one.gp` only). Honest
  slack 9 on kerDimUpper=7 (nominal 10 only once iso row lands);
  δ_class, δ_unit both unbounded. GRH spend waits for a δ method
  proved at C13/smaller or cond2+iso clearing.
- **Iso (C19, 1 row at v=2, ALGEBRAIC-B2a, true span 17/18):**
  not critical-path for the kerDim bound (7 ≪ 16), but critical
  for trusting im σ: an iso-completed row can shrink the exported
  kernel below true Selmer, the direction that voids cond2
  robustness. Replace with a true row or supply B2a justification
  before C19 cond2 is trusted as more than finite data in the
  computed ambient. (t16/t17 iso rows are Branch A, same rule.)
- Consequence wording: C13/C19 cond2 is computed inside the
  GRH-conditional ambient and inherits GRH=1 in its own RESULT
  line. A larger true ambient could enlarge s or break cond1 —
  the dangerous direction. Y itself is finite/exact at stated
  precision; its interpretation as cond2 for the true Selmer
  group is conditional until δ discharges or the label is carried
  in the H3 leaf.

## 3. Theory / Lean gates (all three curves)

- Standalone finite layer `drafts/h2_stoll_cond2_bridge.lean`
  (C7/C13/t6/t8) Lean-checked EXIT:0, axioms ⊆ {propext}
  (`drafts/check_20261220_cond2_bridge_t6t8.log`,
  `drafts/check_20261220_cond2_t6t8_axioms.log`; audit
  `drafts/cond2_v3_audit.md`): proves statements about transcribed
  Bool lists only — **finite-data ceiling, not wired into
  `curve_B`**, closes neither C7 nor C13. C19 lists not yet in it.
- Identification owed: transcribed σ/Y/π₂(Γ) = actual Stoll data
  (S1a Stoll Thm 2.1, S1c, S1b + GRH at C13/C19), Q-constancy
  Cor 3.2 label, J(Q₂)[2]=0 Newton cert per curve (e=13/25/37),
  pairing rows THEORY-BRIDGE-B2a, fake-Selmer/kerPsiDim B2b,
  rank bound B3, LTS theory fields B1/B2/C1/C2 — labelled fields,
  proved in-file or carried in the leaf, never transcription-filled.
- Coleman: Stage-1 D0-log rows exist C7/C13/C19; no real Coleman
  true-Ann row assembled yet (validators self-test PASS only);
  precision-to-exactness owed. P₀ gate is α₀-unit / c_e Newton
  polygon (j0 criterion insufficient). GateCert3 finite EXIT:0
  proves finite gate/assembly only; shape/vanishes theory remains.
- Lean landing order: C7 fused `ImEqPi2Gamma` field first
  (calibration), then C13 `QSetInclusion` (σ 27×2, qSet=Y), then
  C19 σ 39×6 after production PASS + Q-verifier + iso disposition.
  Serialized, main agent only, minimal imports, EXIT:0 + standard
  axioms before any closure wording. Nothing committed/pushed/
  submitted without Jason approval (14cc796 approval was that commit).

## 4. Exact claims allowed / forbidden

Allowed (labels in the same sentence):
- "C7 cond2 vacuous (`im_eq_pi2Gamma`), unconditional
  (bnfcertify=1, isoUsed=0); halving validation EXIT:0 cond2=1
  N=90/100, validation-only."
- "C13 cond2 `q_computed` PASS depth 1 |Y|=4 N=170/180 stable
  calib=1 EXIT:0, Q-verifier ok — GRH-conditional, [269] audit
  owed, δ_unit=0, δ_class unbounded, slack 8."
- "C19 Selmer kerDimUpper=7 ≪ thr 16, isoUsed=1, GRH=1; toy+calib
  PASS, diagnostic N=500 cond2=1 EXIT:0 (pricing only), production
  N=200 in flight, no PASS claim yet."

Forbidden:
- "Branch B / H3 / H2 closed", "C13/C19 closed/unconditional",
  dropping GRH=1 / [269] / isoUsed=1 from any C13/C19 sentence;
  bare "C19 kerDim=6"; "C19 cond2 PASS" from the diagnostic log;
  "C7 gate proved by halving"; quoting EXIT:4 refusals or
  EXIT:124 expiries as cond2 failures or partial successes;
  "δ=0 / GRH removed at C13" from δ_unit=0 alone; slack quoted
  without δ status; extrapolating N/depth/timings across curves.

## Friction footer

- Trouble: C19 state moved three times in ~20 minutes (toy
  EXIT:127→PASS, calib, diag cond2=1, production launch) while
  STATUS/OBLIGATIONS still say "cond2 halving unrun, toy queued";
  the diag RESULT line reads exactly like a production PASS
  (`cond2=1 … EXIT:0`) although it is no-PASS-claim pricing, and
  the in-flight production log has no EXIT yet — a grep for
  `cond2=1` now returns C19 and invites a premature PASS claim.
- Rule: every cond2 claim states curve + tag + run kind
  (vacuous / validation / diagnostic-pricing / production) +
  GRH/iso/[269] labels in one sentence; production PASS requires
  RESULT + EXIT:0 + Q-verifier row on the production export,
  quoted from that log, never the diagnostic; in-flight logs are
  reported as "started, no EXIT", with start time.
- Expected effect: C19 progress is banked without upgrading the
  claim early, STATUS fold-in has one unambiguous source, and
  the next swarm prices GRH/iso/theory gates instead of
  re-litigating whether C19 cond2 "passed".
