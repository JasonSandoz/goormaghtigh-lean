# Next slots after bridge68 — t8 promotion → assembly W1/W2 → t15 fork

H2 swarm51 10/10, 2026-12-20. Author: **no Lean, no git, no CAS,
no commit/push/submit.** This file is the only file created. It
orders the serial slots after the landed 68-theorem bridge; it
authorises no run — main/Jason do, in a free serial slot. One
heavy job (CAS or Lean) at a time; Lean checks serialized, main
only; import only what is needed from Mathlib, never wholesale.
Supersedes the slot order in `drafts/next_slots_after_bridge54.md`
(its slot 2, bridge t10/t11, has landed; slots 1 and 3 carry
forward below, renumbered). Nothing committed/pushed/submitted
without Jason approval.

## 0. Predecessor: bridge68 landed (verify, don't assume)

Bridge68 LANDED: `drafts/h2_stoll_cond2_bridge.lean`, **68
theorems**, sha256
`dd0514a37d3a5d298cbc262c327f9880454ee4c270c5ac0c1cfda8675c5cb4dd`,
serialized check EXIT:0 in 35s
(`drafts/check_20261220_cond2_bridge_t10t11.log`, lean_path
`/home/hatch/.elan/bin/lean` pinned in log header), axiom gate
EXIT:0 in 29s, **50 axiom-free / 18 propext-only** (author count
from `drafts/check_20261220_cond2_t10t11_axioms.log`; no
`sorryAx`/`Lean.ofReduceBool`/`Classical.choice`/`Quot.sound`),
mutation controls both EXIT:1 as pre-registered — t10
`sigmaCols10` col1 flip breaks `sigmaD0_t10_eq`, t11 `qSet11`
append col1 breaks `cond2_t11`
(`drafts/check_20261220_cond2_t10t11_mutations.log`). Curves in
bridge: C7, C13, t6, t8, t5, C19, t12, t14, t10, t11. Ceilings
travel with every quote: **t10/t11 GRH-conditional Stage-1 finite
layer only** (t10 s=2, t11 s=4, both isoUsed=0; t11 certify
EXIT:124 @900s on record); t12 amended-gate, t14 benign-tolerance;
t5 zone slice only; C19 GRH+isoUsed=1, kerDimUpper=7; C13 finite
row **not certificate-grade** (Q-verifier + Selmer-FAIL
adjudication still prose-only, §2 lane L1); no curve closed by
this landing, `curve_B` unchanged, H2 open. If the on-disk
sha/count differs at any slot start, stop and re-queue; do not
improvise around drift, and do not let any slot below silently
widen bridge68's scope.

What bridge68 changes structurally: the finite-Lean owed queue is
now **empty** — every CAS-landed cond2 row has a bridge section.
Remaining cond2 gaps are exactly: t9 (cond1=0 route, paircheck
owed), t15 (EXIT:4 fork, Jason decision), t16–t18 (repriced diag
lanes, no rows), C13 certificate-grade recording (§2). Estimate:
bridge68's pre-registered token was **+0/+0** claim hygiene
(`drafts/next_slots_after_bridge54.md` §2 — not the last curve
completing the finite layer while t9/t15 are open), so no rejudge
is owed for this landing; last priced state ~83%/~56% judgement
(`drafts/estimate_rejudge22_20261220.md`, bridge54 token fired)
stands until a slot below with a priced token lands. Do not
re-price bridge68 here.

State the slots below inherit (labels travelling): t8 promotion
step 1 basis-factor/pivot audit **PASS**
(`drafts/t8_pivot_audit.md`, one labelled assumption: exporter
basis identity inherited, not re-derived) and step 2 exact-lift
design landed on paper, α = ω₀ + c·ω₁₃, c ≡ 19980 (mod 3¹⁰),
v₃(c)=3, α a ℚ₃-differential not ℚ (`drafts/t8_exact_lift.md`);
ceiling still whole: "both halves landed, promotion owed".
Assembly wiring landed earlier; `BridgeInputs` 10 fields,
W1 glue fields ready, W2 ready modulo import cost, W3 blocked
(`drafts/assembly_wiring_next.md` §§0–2). t15 fork brief ready for
Jason, recommendation B+C, cap1800 held
(`drafts/t15_decision_brief.md`). Exact queue sheets already on
disk for the light lane: C13 verifier
(`drafts/c13_verifier_next.md`), t9 paircheck cap300s
(`drafts/t9_paircheck_queue.md`), t10 φ cap300s
(`drafts/grh_phi_t10_queue.md`).

## Slot order (hard)

Serial slots (main only; one heavy CAS *or* Lean check at a time,
swarm quiesced for Lean):

| # | Slot | Kind | Gate to start |
|---|------|------|---------------|
| 1 | t8 Coleman promotion completion (steps 3–5) | desk + serialized Lean instantiation; no CAS by default | bridge68 EXIT recorded (§0); main pins Lean target + S1a/S1b/S1c, B1/B2/C1/C2 values |
| 2 | Assembly W1 (+W2 if import cost priced) | serialized Lean check, main only | Slot 1 check EXIT recorded (either exit criterion, §3); W1 patch sheet current vs bridge68-era field lines |
| 3 | t15 fork execution (option B default) | one CAS slot, cap1800, held-to-EXIT + held-to-verifier-or-discard | Jason decision recorded pre-launch (§5); slots 1–2 EXITs recorded or explicitly swapped by main, recorded |

Light lane L (no serial slot consumed; main-held light
python/GP, seconds–300s caps, never concurrent with a live heavy
CAS or Lean check; run in gaps, in this order): **L1** C13
Q-verifier + Selmer adjudication fold-in, **L2** t9 paircheck,
**L3** t10 φ. Each already has an exact queue sheet (§2); none
waits on slots 1–3, and none may be quoted past its sheet's
ceiling. A failure in an earlier slot does not auto-promote a
later slot into its place without re-pricing same turn; skipping
a slot never extends another slot's cap. Main may swap slots 1/2
(W1 is cheap and ungated; slot 1's desk work parallelises) — the
swap, if taken, is recorded. Slot 3 never jumps 1–2 on inertia:
its cap decision must not starve slots whose price already fits.

## 1. Why this order

Bridge68 removed the last finite-layer transcription debt, so the
critical path is no longer "more bridge rows" — it is (a) the
first true-Ann promotion template (t8, unconditional, both halves
banked, steps 1–2 done), (b) shrinking `BridgeInputs` so later
promotions have somewhere to land (W1/W2), and (c) the one
remaining cond2 row whose price is unknown (t15). Everything else
either fills gaps (lane L, swarm §6) or is blocked on a decision
or a predecessor (§7). Staffing a second promotion shape (C7)
before slot 1's exit criterion fires is explicitly out
(`drafts/coleman_c7_gatecert3_next.md` §0: C7 second template
after t8).

## 2. Light lane L — run in gaps, exact sheets on disk

- **L1 C13 recording** (`drafts/c13_verifier_next.md` §1): three
  light-python runs (Q-verifier self-test, Q-verifier on frozen
  pair, generic Selmer verifier default mode), sha pins in §0 of
  that sheet, abort on drift. This is recording debt, not
  mathematics: both adjudications exist in prose, neither binds
  current verifier bytes. Until L1 lands, every C13 quote carries
  "finite row transcribed, not certificate-grade,
  GRH-conditional", and `cond2_c13` must not shrink `curve_B`.
  If L1 finds a data defect, it reprices bridge68's C13 section
  same turn — it does not silently edit the bridge. Token: +0/+0
  hygiene unless defect found (then reprice, do not guess here).
- **L2 t9 paircheck** (`drafts/t9_paircheck_queue.md`): one light
  GP job, cap 300s, MemAvailable ≥ 2GiB gate logged in START
  header, 38 `nfhilbert` calls, independence from fast path is
  the point. Upgrades pairing values only — never the GRH label,
  never cond1=0 to 1 (quote always with s=4=kerDim, isoUsed=0),
  closes no row; halving/cond2 and Γ=⟨D0⟩ stay blocked at t9
  until enlarged-Γ adjudication consumes the result. EXIT:124 =
  record + reprice, never silent cap extension.
- **L3 t10 φ** (`drafts/grh_phi_t10_queue.md`): pure python,
  Pmax=2000, cap 300s, log
  `drafts/delta_unit_legendre_t10_20261220.log` with queue order
  t10→t11→t14→t15→C19→t16→t17→t12→t18→t9 in header. δ_unit^hi =
  10 − rank φ; rank < 10 is still a result, recorded, Pmax/cap not
  raised to chase rank 10. Gate: B = rank − 5; B ≥ 1 staffs a
  t10 δ_class design, B ≤ 0 kills the rank-bound route for t10
  in writing same swarm. Slack absorption never de-conditions
  the t10 cond2 row by itself; σ route still needs δ=0 or an
  immunity proof, named in every claim sentence.

## 3. Slot 1 — t8 promotion completion (authority: `drafts/t8_promotion_queue_exact.md`)

- Inputs banked, quote with labels: t8 unconditional
  (bnfcertify=1, kerDim=3, isoUsed=depUsed=0), cond2 prod PASS +
  verifier ok=1, finite row in bridge68 (`cond2_t8` etc.),
  Coleman Stage-1 row (`alpha0_hol_mod3=1`, prec10/guard15),
  step-1 audit PASS with its one labelled exporter-identity
  assumption, step-2 exact lift c ≡ 19980 (mod 3¹⁰). Ceiling
  until this slot closes, whole: **"both halves landed,
  promotion owed"** — not true-Ann, not "t8 closed".
- Remaining work per authority sheet: S1a/S1b/S1c + B1/B2/C1/C2
  theory labels (main supplies values; never invented, never j0 —
  α₀-unit/c_e Newton-polygon criterion) → single-row fused
  certificate (no vacuous log fill, no two-row rank substitution,
  generator-transcribed, no hand-edited JSON/row tables; the
  step-1 labelled assumption travels into the certificate) →
  serialized Lean instantiation EXIT:0, axioms standard-only,
  lean_path pinned + resolved-path token in log header. No new
  CAS/export slot by default; any re-export is its own serialized
  CAS slot at cap 900s judgement, never silent.
- Why first: cheapest true-Ann-on-slice candidate and the template
  every later promotion copies (C7 second, then GRH curves); a
  shape defect found here is found on an unconditional curve.
  Pre-registered token (rejudge21 §3, carried in
  `drafts/next_slots_after_bridge54.md` §1): full predicate
  +~0.5/+~0.5; desk work alone, or promotion quoted without S1
  labels, is not a move.
- Exit criterion (exactly one): **pass** — t8 true-Ann quotable
  with labels (unconditional, `alpha0_hol_mod3=1`,
  prec10/guard15), still owing bridge/LTS wiring before "t8
  closed"; **or logged shape defect** repricing later promotions
  before any of them start. Anything short leaves ceiling and
  counts unchanged.
- Decision points: (a) main pins Lean target/command + theory
  values before the check — no sheet guesses them; (b) S1a/S1b
  audit defect ⇒ promotion pauses at that gate, finite layers
  stay banked, label travels, token −~0.25 per rejudge21;
  (c) enlarging Γ restates S1c + orthogonality target before any
  consumption; (d) Route B (generator search) only on a logged
  Route-A failure — main/Jason decision; precision EXIT:4 is not
  that failure.

## 4. Slot 2 — assembly W1/W2 (authority: `drafts/assembly_wiring_next.md` §2)

- W1: glue integration deleting `prime_factor`,
  `exists_prime_two_mod_three`, and the `ht6` argument of
  `no_rawSol`, discharging from `h2_bridge_glue.lean` (check
  EXIT:0 on record; its header "DRAFT, UNCHECKED" is stale, log
  wins — fix header in this slot or record why not). A field is
  deleted only in the same landing whose check proves its
  replacement. W2 (`closed_mod4` via `h2_y_mod4_eq2_impossible`)
  joins this slot only if its import-closure cost is priced
  first (minimal imports, never wholesale; `#print axioms` at
  `h2_y_mod4_eq2_kill.lean:1964` is submission hygiene, handled
  here or explicitly deferred). W3 (`closed_small_assembly`,
  file absent, 323-case cost) is **not** in this slot.
- Acceptance: serialized Lean check EXIT:0 main only, swarm/heavy
  CAS quiesced, axiom gate standard-only, field count before/after
  recorded (10 → 8 fields + ht6 arg gone, or 10 → 7 with W2),
  no pre-landing patch text re-applied, `curve_A` never restated
  back to ≤21, dispatch t=20/21/22 untouched. Token: +0/+~0.25
  LTS judgement, pre-registered here as a point value (field
  shrink is packaging progress, not mathematics); W1-only landing
  pays half, recorded as such, not rounded up.
- Decision points: (a) import cost blows cap ⇒ W2 drops back to
  its own slot, recorded, W1 still lands; (b) glue `RawSol` copy
  mismatch vs bridge_full ⇒ stop, reconcile definitions on paper
  first, never patch around with casts in-slot.

## 5. Slot 3 — t15 fork execution (authorities: `drafts/t15_decision_brief.md`, `drafts/t15_worst_reps_design.md`, `drafts/t15_structural_diag.md`)

State: diag N=3460 EXIT:4 at rep32 depth1, hidden loss 4024 >
budget 3392, no RESULT/export — GRH-conditional (cond1=1 at
s=kerDim=5, isoUsed=0, kerDimUpper=5, slack=7), Stage-1 diag;
**no t15 cond2 claim, not a cond2 failure, no auto-rerun.** The
decision is solicited now, in parallel with slots 1–2 and lane L;
CAS execution runs last. Token (rejudge21 §3): fork resolved +
diag EXIT:0 finite Lmax verifier ok=1 +~0.5 (+~0.25 more inside
cap via worst-reps/structural or Lmax ≤ forecast−500); fork
undecided across further swarms −~0.25, armed — soliciting early
is what disarms it. Option B alone (worst-reps, export discarded)
pays **none** of that token: it buys the Lmax number that prices
the full-tree decision, quoted as information, not progress.

Jason decision points (record choice pre-launch, never in-slot;
from `drafts/t15_decision_brief.md`):

1. **Cap:** hold 1800s (⇒ B+C) or raise to 2700–3600s (⇒ A′ full
   tree N≥5900, prod expected to need the same again — a machine
   commitment named as such). A at N=5190/cap1800 is
   worst-of-both (<50% judgement) and is not queued.
2. **Option B acceptance:** worst-reps diag reps 16,32 at
   N=6200/6210, cap1800, gp-timeout 600, diag-only, export
   discarded, no verifier step, subset-scoped RESULT tokens never
   quoted bare, calib at y0=16 is a new gate. EXIT:4 at N=6200
   does not authorise N=6400; EXIT:4/124 returns to this fork
   with the new censored bound.
3. **Option C authorisation:** structural desk audit (C1
   class-dedup {4,8,16,32} ≈64% of NODEs, soundness audit before
   any driver patch; patch = new pins + toy/calib rerun, t15+
   only, never retro-applied) in parallel, zero CAS slots.
4. **Park (D)** is a recorded decision, not drift; t16–t18 Ns
   stay stale until repriced from own diags either way.

Default if Jason does not override: **B + C in parallel**, B
executed in slot 3, cap1800 held.

## 6. Swarm-fill (10 disjoint scopes, no Lean/CAS/git, one file each)

For the next swarm while slots/lane run; each brief: write-first
skeleton, exact log paths, provenance labels, friction footer.

1. `drafts/cond2_rows_landed_v9.md` — bridge68 fold-in (t10/t11
   finite-Lean ✅, owed queue empty, C13/L1 status), naming
   bridge68 sha/count; supersedes v8.
2. `drafts/status_fold_bridge68.md` — status sheet successor
   naming bridge68 + lane-L/slot state (status_2217 head still
   says bridge54).
3. `drafts/t8_fused_cert_design.md` — fused-certificate field
   layout consuming step-1 assumption + step-2 lift, S1 label
   slots left blank for main (never invented).
4. `drafts/assembly_w1_patch_exact.md` — W1 patch text vs current
   field lines, import list minimal, check command pinned.
5. `drafts/t16_t18_diag_queue_v3.md` — reprice t16–t18 diag Ns
   from own-loss analogues post-t15 (1.3× anchor falsified);
   queue sheets only, no CAS.
6. `drafts/t9_enlarged_gamma_v3.md` — enlarged-Γ design updated
   to consume L2 paircheck outcomes (both signs pre-registered).
7. `drafts/grh_phi_t11_queue.md` — t11 φ sheet ready to fire the
   turn L3 lands, gate arithmetic pre-registered like t10's.
8. `drafts/coleman_c7_promotion_design.md` — C7 as second
   template, design only, explicitly gated on slot 1 exit.
9. `drafts/lts_packaging_v4.md` — refresh after bridge68 (finite
   layer complete modulo t9/t15/t16–18; B1/B2/C1/C2 still theory
   fields), no packaging polish beyond blocker removal.
10. `drafts/estimate_rejudge23_20261220.md` — only if a priced
    token lands (slot 1/2/3 or L-defect); otherwise a
    pre-registration sheet for those tokens, scored unchanged.

## 7. After these slots (not ordered here)

Coleman promotions copying slot 1's template (C7, then t6/GRH
curves; only after slot 1 exit criterion fires), t9 enlarged-Γ /
halving after L2, t16–t18 diag→prod lanes after reprice, GRH
removal φ queue t11→t14→t15→C19→t16→t17→t12→t18→t9 + δ_class
designs where B ≥ 1 (certify cliff t8→t9 on record; longer caps
are Jason machine-commitment decisions), assembly W3–W6, small-t
{3,4,5}, GateCert3 wiring into `curve_B`, LTS packaging theory
fields B1/B2/C1/C2. Each gets its own queue sheet when its
predecessor lands; this sheet does not pre-authorise them. Update
STATUS/plan/README/OBLIGATIONS/agents.md on any material change
above; nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: the bridge54-era stale-owed-queue trouble repeated
  exactly: `cond2_rows_landed_v8.md` still lists t10/t11
  finite-Lean as owed and `status_2217.md` head still says
  bridge54, so bridge68's landing had to be reconstructed from
  check/axiom/mutation logs rather than read off one sheet. The
  swarm49 rule (bridge landing + rows sheet name each other's
  sha/count same turn) was written but not yet mechanised.
  Rule: bridge68 fold-in (swarm-fill 1–2) is not optional
  bookkeeping — it is the first swarm-fill item, and a bridge
  landing is not "integrated" until v9 + status successor exist
  naming its sha; next-slots sheets cite those, not raw logs.
- Trouble: bridge68's axiom log has no count summary line, so
  50/18 had to be hand-counted from 68 lines (error-prone, and
  the count is the quotable number). Mutation log, by contrast,
  now exists as its own file with pre-registration in the check
  log — the bridge54 friction rule worked there. Rule: axiom
  gate logs end with one summary line
  `AXIOMS total=<n> none=<n> propext=<n> other=<n>` written by
  the wrapper, and integration greps it before quoting a split.
- Guessed: slot 1 before 2 (t8 template value + priced token
  outweigh W1 cheapness; main may swap, recorded); lane L order
  L1→L2→L3 (C13 recording unblocks quotability of an existing
  row, t9 paircheck gates a design, t10 φ gates only its own
  δ_class queue); W2 token split half for W1-only (point value
  pre-registered to avoid within-band judgement at landing).
- Rule kept: one next-slots sheet per landed predecessor, naming
  slot order, start gates, Jason-vs-main decisions, and a
  pre-registered estimate token or explicit not-a-move for every
  row; soliciting a decision early never moves its execution
  early; a +0/+0 hygiene landing (bridge68) gets no rejudge.
