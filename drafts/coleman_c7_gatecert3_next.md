# Coleman C7 GateCert3 — next steps (swarm50 7/10)

Date: 2026-12-20. Scope: this file only. No Lean run, no git,
no CAS, no generator work, no bridge work by author; Lean
checks serialized main-only, one heavy CAS at a time.
Nothing committed/pushed/submitted without Jason approval.
This sheet discharges nothing and closes nothing; it is the
ordered C7-only execution list against the landed finite
layer. General theory: `drafts/gatecert3_theory_next.md`
(S1–S5 shape, V0–V7 vanishes); this file instantiates it
at t=7 and records what is still owed before any
"C7 closed" wording.

## 0. Landed state (quote with ceilings, do not upgrade)

- **Finite GateCert3 checked EXIT:0**
  (`drafts/check_20261219_gatecert3_v3.log`, 3s, Lean
  4.34.1): structure `GateCert3`, assembly
  `no_curve_sol_of_gate3` / `no_curve_sol_gate_t7`,
  `gate_root_t7`, margin lemma, and Stage-1 instantiation
  `gateCert7` with holomorphic-truncation row
  `[1,0,0,0,0,0]`, `A(2)=1`, in
  `drafts/h2_coleman_gate_bridge.lean`. `shape` and
  `vanishes` are **abstract theory fields taken as
  arguments** (`gateValue : CurveSol 7 → ℤ` unpinned).
  Green finite layer ≠ C7 closed, ≠ wired into `curve_B`.
- **C7 cond2 vacuous, unconditional.** Tag
  `im_eq_pi2Gamma`: s=1, kerSigmaDim=0, rank σ=1,
  `sigmaD0=e₁₁≠0`, `im σ={0,e₁₁}=π₂(Γ)`; q not needed for
  the inclusion. Validation artefact
  `drafts/stoll_q_c7_export.json` +
  `drafts/stoll_q_c7_validation_20261219.log`
  (`RESULT stoll_q t=7 s=1 cond2=1
  tag=q_computed_validation depth=1 |Y|=4 N=90/100
  stable=1 constancy=mod8 calib=1 GRH=0`, EXIT:0) is
  **VALIDATION-ONLY-NOT-C7-GATE** — plumbing licence,
  never a C7 obligation, never "proved by halving".
  Labels that travel: bnfcertify=1, isoUsed=0, GRH=0,
  cond1=1. C7 is the cleanest Branch B calibration case;
  do not flatten it with C13 (q_computed, GRH, [269]
  audit owed) or C19 (q_computed, GRH, isoUsed=1,
  kerDimUpper=7).
- **Stage-1 Coleman row on disk**
  (`drafts/coleman_t7_p3_logD0_export.json`, Sage 10.10
  prec 10 guard 8): gate row index 0,
  `A_hol(2) mod 3 = A_full(2) mod 3 = 1`,
  `ortho_mod_ok=true`, minor rows [0,1] cols [0,1]
  det_mod=1, full 2g=12 coeffs mod 3^10
  `[1,0,0,0,0,0,0,0,0,0,0,45792]`. Provenance:
  Stage-1 D0-only, necessary-not-sufficient, saturation
  NOT certified. No promotion / true-Ann assembly exists
  for any curve yet (`drafts/coleman_remaining.md` §1);
  C7 promotion is owed, second template after t8 — do
  not parallel-staff a second promotion shape before the
  t8 template lands unless main explicitly reorders.

## 1. Blocking decision first: pin `gateValue` + full row

No discharge work is staffable until both are recorded
(main agent decides, record in OBLIGATIONS.md):

1. **Full 2g row vs truncation.** Orthogonality to
   `log D0` uses the last coefficient; `ω_0` alone does
   not annihilate. Define exact
   `α_7 = ω_0 + c_7·ω_11`, `c_7 ∈ Z_3`,
   `A_full(y)=1+c_7·y^11`, basis `ω_i=y^i dy/W`,
   i=0..11, Sage unit factor `2·4^(i+1-7)` carried
   explicitly. Compatibility with the checked gate:
   `b0 ≡ 2·A_full(2) ≡ 2·A_hol(2)=2 (mod 3)` requires
   exact `c_7 ≡ 0 mod 3` (45792 mod 3^10 is divisible by
   3 — verify from exact lift §2, not the print alone);
   the `3K` tail in `shape` absorbs only that
   difference. If exact `c_7 ≢ 0 mod 3`, stop: replace
   checked row by full-row `A_full(2)` gate and rerun
   finite check (serialized, main) — never absorb a unit
   discrepancy into K. Default: keep checked structure,
   carry `α_7` in discharge header; restating `row` as
   length-2g is a structure change + recheck, not a
   transcription.
2. **Integer proxy pin.** Coleman value
   `F_α(P) ∈ Q_3` is not an integer; `gateValue` is
   currently abstract. Choose (a) restate
   `shape`/`vanishes` over `Q_3`/`Z_3`
   (`F_α(P)=W·u`, `u≡2 mod 3`; `F_α(P)=0`) and redo
   assembly there — cleanest, largest Lean change, name
   exact PadicInt imports (minimal-import rule); or
   (b) keep ℤ proxy with explicit scaling/rounding
   definition and prove both fields for that definition.
   A proxy defined only up to the two conclusions is
   circular and forbidden. Until pinned, all steps below
   are stated for `F_α(P)` itself.

## 2. Exact lift α_7 (feeds shape S3 and vanishes V5)

- One linear equation `⟨α, log D0⟩=0` over Q_3, pivot
  column 11: exported last log entry 61 with scaling
  exponent −1, i.e. unit after scaling — **re-derive
  pivot/unit from the export, do not trust this
  parenthesis**; account for basis factor
  `2·4^(i+1-7)` explicitly.
- Conclude unique exact `c_7 ∈ Z_3`,
  `c_7 ≡ 45792 (mod 3^10)`, in particular `c_7≡0 mod 3`.
  `ortho_mod_ok` + minor det=1 are finite shadows, not
  the proof.
- Failure routing: if pivot is not a unit after scaling,
  `α` existence with `a_0=1` fails as stated — stop,
  re-choose gate row combination (φ|Ann test,
  `drafts/coleman_gate_general_t.md` §3); do not lower
  precision claims silently, do not queue a CAS rerun
  without a pre-registered cap and main-held slot.

## 3. `shape` discharge at t=7 (S1–S5 instantiated)

Notation: `g_7(y)=4R_14(y)−3=W²`, `W=2x+1`,
`S=(r,−1/2)`, `r∈Z_3`, `r≡2 mod 3`, uniformizer `w=W`,
endgame `y%36=20 ⇒ y≡2 mod 9`, `m=v_3(W)≥1`.

- S1 Hensel: from checked `gate_root_t7`
  (`g_7(2)%3=0`, `g_7'(2)%3=1`) cite unique `r`,
  `g_7(r)=0`, `g_7'(r)` unit `≡1 mod 3`. Exported
  `root_mod_3_12=55487`, `gprime_mod9=1` are consistency
  data only; mod 3 is all that is consumed.
- S2 Series: `y=Y(w²)`, `Y∈Z_3[[u]]` formal inversion
  (`Y(0)=r`, `Y'(0)=1/g_7'(r)`), hence
  `F_α = b0·w + Σ_{k≥1} b_{2k} w^{2k+1}/(2k+1)`,
  `b_{2k}∈Z_3`, `b0=2A_full(r)/g_7'(r)`, written for
  full `A_full` (non-holomorphicity at ∞ irrelevant
  locally at S; `A_full` polynomial, α analytic on
  S-disk). Never quote the truncation's series.
- S3 Lead: `b0≡2 (mod 3)` via `r≡2`, `g_7'(r)≡1`,
  exact `c_7≡0 mod 3` (§2), checked `¬3∣evalCoeffs row 2`.
  Only place the finite gate enters `shape`.
- S4 Basepoint: `F_α(S)=0` under normalisation
  `F_α(P)=⟨α, log[P−∞]⟩`, `[S−∞]` 2-torsion ⇒ log zero.
  State once, cite in S4 and §4 V5; two normalisations
  = gap.
- S5 Margin/tail: derive `m≥1` from `y%36=20` + curve
  equation (write the equation step); tail valuation
  `≥(2k+1)m−v_3(2k+1) ≥ m+1` by checked
  `margin_not_dvd` — cite, do not reprove. Hence
  `F_α(P)/W = b0+3T`, `T∈Z_3`, `v_3(F_α(P))=m` exactly;
  convergence `|w|_3<1` stated, not hand-waved.
- Acceptance: written discharge (paper proof in repo, or
  Lean under §1.2(a)) covering S1–S5 at t=7 with exact
  `α_7`, referencing checked finite lemmas by name.
  Sage series numerics are not a discharge. (Subdisk
  refinement at p=3, `drafts/coleman_subdisk_c7.md`,
  is a different route with a genuine surviving 3-adic
  zero — do not export a C7 lead-gate pass from it and
  do not mix its centres/rows into this GateCert3
  discharge.)

## 4. `vanishes` discharge at t=7 (V0–V7, C7 constructors)

- V0 first (light): independent q-verifier PASS on
  `drafts/stoll_q_c7_export.json` — recompute
  `im_eq_pi2Gamma` from stollSigma, validation Y checked
  as validation only, mutation tests green, exit 0, log
  saved. RESULT booleans are reports, not certificates;
  no vanishes step consumes cond2 before V0. On
  disagreement: stop, plumbing fix, rerun — do not
  proceed on the RESULT line.
- V1 = §2 exact lift. V2 cond1 finite evidence:
  generator-transcribed (never hand-copied) sigmaMatrix
  15×1 column `e₁₁`, finite-check kerSigmaDim=0,
  sigmaD0≠0, d0Coords consistency; label S1a (pairing
  identification via δ_2, bridge B2a).
- V3 cond2 constructor: `ImEqPi2Gamma` only — V2 data
  alone (colspace `={0,sigmaD0}`); **no qSet field, no
  placeholder Y**. S1b explicitly not-applicable at C7,
  vacuity criterion recorded. (C13's `QSetInclusion`
  constructor must not be templated back onto C7.)
- V4 Stoll Thm 2.1 (label S1c): Γ=⟨D0⟩,
  X={y≡4 mod 8}, Branch B slice `y%36=20` lands in X
  (write inclusion), cond1+cond2 ⇒ rational endgame
  `i(P)∈Γ̄` saturation. Cite Thm 2.1 form used;
  endgame class = σ(d0), calibration
  vec_i_P = sigmaD0. Conclusion is saturation
  membership, not disk-empty, not `i(P)∈Γ` on the nose.
- V5 Saturation ⇒ vanishing: `n·i(P)=m·D0`, n≠0 ⇒
  `n·F_α(P)=m·⟨α_7,log D0⟩=0` (§2, S4 normalisation)
  ⇒ `F_α(P)=0`. No MW generators, no saturation index,
  no 3-saturation question enters; a draft needing one
  has left the Stoll route — stop and re-brief.
- V6 Labels travelling with the field: unconditional
  (bnfcertify=1, isoUsed=0, GRH=0); S1a + S1c only.
  Never quote C7 vanishes with C13's GRH/[269] labels
  or vice versa.
- V7 Lean consumption (main, serialized): one labelled
  field `annihilator_vanishes_of_stoll` consuming
  V2/V3 finite checks + V1 ortho finite shadow
  (ortho_mod at stated precision, exactness labelled
  V1), doc comment citing Thm 2.1, Γ=⟨D0⟩,
  saturation⇒vanishing, tag `im_eq_pi2Gamma`.
  Generator-transcribed matrices, minimal imports only,
  serialized check EXIT:0 + axioms scratch (standard
  only) + binding-mutation spot check. C7 end-to-end
  first as unconditional calibration artefact, then C13
  instantiates the same structure. Checked V7 with
  S1a/S1c still labelled = progress, not closure.

## 5. Order, acceptance, do-not-write

Order: (1) §1 decisions recorded; (2) V0 verifier;
(3) §2 exact-lift writeup; (4) §3 shape writeup;
(5) §4 V2–V6 vanishes writeup; (6) V7 Lean fused field
→ serialized check + axioms + mutation; (7) only then
assembly wiring into `curve_B` (separate scope, not
this sheet) and C13 instantiation reusing the shape.

Acceptance for "C7 GateCert3 discharged": §1 pin
recorded + shape S1–S5 + vanishes V0–V7 all written
against the same `α_7` and same basepoint/proxy
normalisation + serialized Lean EXIT:0 with standard
axioms only. Anything less is interim wording:
"GateCert3 finite layer EXIT:0; C7 cond2 vacuous
`im_eq_pi2Gamma` unconditional (validation Y only);
Stage-1 row banked, promotion/shape/vanishes owed per
`drafts/coleman_c7_gatecert3_next.md`."

Do not write at any intermediate stage: "C7 closed",
"GateCert3 closes C7/H2", "cond2 PASS ⇒ vanishes"
(skips V0–V5), "Stage-1 row is true-Ann" unqualified
(slice-vanishing via Stoll is the statement), "C7 proved
by halving", or any % bump from this sheet alone.

## Friction footer

- Trouble: C7 facts are split across three strengths of
  artefact that look alike — checked finite layer
  (EXIT:0, theory fields abstract), vacuous cond2 with a
  validation Y that mimics a real qSet, and a Stage-1
  row whose orthogonality lives in the discarded
  12th coefficient. Each alone reads as "done"; none is.
  Second trouble: `gateValue` integer proxy unpinned and
  full-vs-truncation row mismatch are invisible in
  briefs that only say "shape/vanishes remain", so
  discharge work staffed before §1 would prove fields
  against different proxies.
- Guessed: nothing numeric; all values quoted from
  files read this turn (`gatecert3_theory_next.md`,
  `coleman_remaining.md`, `coleman_subdisk_c7.md`,
  bridge defs, gatecert3 v3 log). Judgement calls:
  §1.2(a) recommended over (b); V0 before lift/shape
  staffing; C7 as calibration before C13 but after t8
  promotion template per `coleman_remaining.md`.
- Rule: every C7 GateCert3 brief states up front
  (i) exact row (full `α_7=ω_0+c_7ω_11` vs truncation,
  basis, pivot unit), (ii) proxy/basepoint pin shared
  by shape and vanishes, (iii) cond2 tag
  `im_eq_pi2Gamma` + validation-Y ceiling + verifier
  status, (iv) unconditional labels (bnfcertify=1,
  isoUsed=0, GRH=0, S1a/S1c only). A brief that cannot
  fill these four lines is not ready to staff.
