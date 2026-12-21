# Next slots after φ sweep + t8 basis audit

H2 swarm52 10/10, 2026-12-20. Author: **no Lean, no git, no CAS,
no commit/push/submit.** This file is the only file created. It
orders the serial/light slots after (a) the φ (δ_unit) sweep and
(b) the t8 basis-code audit; it authorises no run — main/Jason do,
in a free slot. One heavy job (CAS or Lean) at a time; Lean checks
serialized, main only, swarm quiesced, lean path pinned
(`$HOME/.elan/bin/lean`, resolved path echoed in log header);
import only what is needed from Mathlib, never wholesale. Nothing
committed/pushed/submitted without Jason approval. Supersedes the
slot order in `drafts/next_slots_after_bridge68.md` (its light lane
L1 C13 recording and L3 t10 φ have landed, and φ ran past t10
through the whole queue; its serial slots 1–3 carry forward below,
renumbered, with the bridge gate fold-in inserted at the head).

## 0. Predecessors landed (verify, don't assume)

**φ sweep complete.** Every GRH-conditional field now has
δ_unit^hi = 0 on record (pure python, Pmax=2000, cap300s each,
positive-only, certificate rows in-log; RESULT + EXIT:0 in
`drafts/delta_unit_legendre_<field>_20261220.log`):

| field | rank/t | pmax_used | honest slack = B |
|---|---|---|---|
| t10 | 10/10 | 19 | 5 |
| t11 | 11/11 | 17 | 4 |
| t14 | 14/14 | 31 | 5 |
| t15 | 15/15 | 23 | 7 |
| C19 | 19/19 | 19 | 9 (thr16 − kerDimUpper7) |
| t16 | 16/16 | 29 | 8 (thr13 − upper5) |
| t17 | 17/17 | 29 | 7 (thr14 − upper7) |
| t12 | 12/12 | 31 | 2 |
| t18 | 18/18 | 29 | 4 |
| t9 | 9/9 | 17 | 2 |
| C13 | 13/13 | 19 | 8 (earlier log, same form) |

B = slack − δ_unit^hi = slack everywhere, so **every field clears
the B ≥ 1 gate** for a δ_class design (`drafts/grh_phi_t10_queue.md`
§4 generalised; `drafts/grh_removal_v2.md` §5 table is now stale in
its δ_unit column — update it and `grh_removal_queue.md` in the
swarm that integrates this sheet, supersede in place, no v3).
Ceilings travel with every quote, whole: δ_unit^hi = 0 pays the
**unit half only**; δ_class is still unbounded at every field;
rank-bound close needs δ_class^hi ≤ B and is **provisional until
computed-ambient injection (B1/B2a) is proved**; slack absorption
never de-conditions a cond2 row — the σ/Stoll route still needs
δ = 0 total or a per-field immunity proof, route named in every
claim sentence. No GRH label moved. No certify cap was extended
(all expired caps stand: C13 3600s, t9–t12 900s, etc.).

**t8 basis audit PASS, raw convention** (`drafts/t8_basis_code_audit.md`):
exporter applies basis factors exactly once to the D0 log row,
kernel vectors are already ω-basis coordinates, named row exported
unweighted; **c ≡ 19980 (mod 3¹⁰) stands**, shadows 49707/11880
rejected as double-fold/inverse-fold artefacts. No re-export, no
hand-patch. Residual labels: Sage basis `X^i dX/(2V)` is a repo pin
(a common factor-2 error would cancel in c); L1/L3 untouched.
Ceiling unchanged until slot 2 closes: "both halves landed,
promotion owed" — not true-Ann, not "t8 closed".

**C13 verifiers PASS on record** (light lane L1 done):
`drafts/stoll_q_verifier_selftest_c13_20261220.log`
(self_test=PASS failures=0, EXIT:0),
`drafts/stoll_q_c13_verify_20261220.log`
(`RESULT stoll_q_verifier t=13 s=2 rankSigma=2 cond2=1 claimed=1
excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0),
`drafts/c13_selmer_verify_20261220.log` (generic Selmer default
mode PASS, VERIFY_EXIT:0, 4 warnings: GRH class/units, omitted
[269], fieldDisc cofactor, exporter-asserted quadpair/divpoly
certs). Do **not** gate on `--canonical` (canonical FAIL = known
[269] completeness debt). Ceilings survive: GRH=1, [269]
completeness open, exporter-asserted residue, S1b, Stage-1 only;
`curve_B` must not shrink on verifier logs alone.

**Bridge68 unchanged**: `drafts/h2_stoll_cond2_bridge.lean`, 68
theorems, sha256
`dd0514a37d3a5d298cbc262c327f9880454ee4c270c5ac0c1cfda8675c5cb4dd`,
check EXIT:0 35s, axioms 50 none / 18 propext-only, mutations
both binding EXIT:1 (per-mutation labels, never bare "mutations
EXIT:1"). Its header gates 1–2 still carry pre-L1 wording — that
staleness is slot 1 below. Estimate stands ~83%/~56% judgement
(rejudge23, +0/+0 token); φ sweep and audit are not re-priced
here — main rejudges if a priced token below lands.

## Slot order (hard)

Serial slots (main only; one heavy CAS *or* Lean check at a time):

| # | Slot | Kind | Gate to start |
|---|------|------|---------------|
| 1 | Bridge C13 gate fold-in + serialized Lean re-check | generator patch (header only) + Lean | bridge68 sha/count verified (§0); C13 logs above on disk |
| 2 | t8 Coleman promotion completion (steps 3–5) | desk + serialized Lean; no CAS by default | slot 1 EXIT recorded (or recorded swap, §1); main pins Lean target + S1a/S1b/S1c, B1/B2/C1/C2 values |
| 3 | Assembly W1 (+W2 only if import cost priced) | serialized Lean, main only | slot 2 exit criterion recorded (either sign); W1 patch sheet current vs field lines |
| 4 | δ_class first slot: C13 GS (Slot V → Slot GS) | GP, caps 300s/600s | slots 1–3 EXITs recorded or recorded swap; `gs_delta_class_c13_exec.md` pins re-verified |
| 5 | t15 fork execution (default B+C) | one CAS slot, cap1800 held | Jason decision recorded pre-launch (§6); never jumps 1–4 on inertia |

Light lane (no serial slot consumed; main-held, never concurrent
with a live heavy CAS or Lean check): **L1 t9 paircheck** — the
only light item left with an exact sheet — fires the first gap
where its memory gate passes (§5). δ_class *design* sheets for
non-C13 fields are swarm-fill (§7), not slots: no δ_class CAS for
any field until its own design is pre-registered (C13 excepted,
design exists). A failure in an earlier slot does not auto-promote
a later slot without re-pricing same turn; skipping a slot never
extends another slot's cap.

## 1. Why this order

Slot 1 is minutes of generator work plus one ~35s check and it
removes the only place where a checked file's own header
contradicts the logs (gates 1–2) — every later quote of the bridge
inherits that contradiction until it is folded. Slot 2 (t8) is
still the first true-Ann template and now has *both* audit halves
closed (pivot audit + basis-code audit + exact lift), so its only
remaining inputs are main-supplied theory labels. Slot 3 (W1)
shrinks `BridgeInputs` so promotions have somewhere to land.
Slot 4 is the first δ_class evidence anywhere; C13 goes first
because its GS design already exists and its budget B=8 is the
second-largest, but it is a 300s+600s GP commitment with a
hypothesis-trade ceiling (§4), so it queues behind the three
cheaper, ceiling-free Lean slots. Slot 5 stays last: its cap
decision must not starve slots whose price already fits, and the
decision is solicited in parallel from now (§6). Main may swap
slots 1/2 or 2/3 (desk work parallelises) — the swap, if taken,
is recorded. Staffing a second promotion shape (C7) before slot
2's exit criterion fires is explicitly out.

## 2. Slot 1 — bridge C13 gate fold-in + Lean re-check

Authority: `drafts/c13_verifier_next.md` §3. **Via generator only**
(`drafts/gen_cond2_bridge.py`), never hand-edit the bridge.

- Patch: header gate 1 — C13 half discharged by the self-test +
  Q-verifier log paths (§0); **C7 half stays open** (no independent
  Q-verifier PASS on the C7 export on record; do not discharge
  gate 1 wholesale). Gate 2 — replaced by the f-truncation
  adjudication + `drafts/c13_selmer_verify_20261220.log` path,
  keeping GRH + [269] + exporter-asserted labels verbatim. No
  theorem, data list, or registry row changes; ORDER, gates 3–9,
  warnings unchanged.
- Preflight: bridge sha = `dd0514a3…cb4dd`, 68 theorems, generator
  `--check` byte-identical before patch; backup generator + bridge
  to /tmp. Post-patch: `--check` PASS byte-identical regeneration,
  diff vs bridge68 confined to header gate text (verify by diff,
  not by eye), theorem count still 68, new sha recorded.
- Re-owed checks (any bridge byte change re-owes both, before
  quoting the new sha): serialized main Lean EXIT:0, lean_path
  pinned + resolved-path token in log header, swarm/heavy CAS
  quiesced; axiom gate EXIT:0 with summary line
  `AXIOMS total=68 none=50 propext=18 other=0` written by the
  wrapper (counts must match bridge68's — header-only change; any
  drift = stop, the patch touched more than the header). Mutation
  controls are **not** re-owed for a header-only diff, and the
  landing note must say so explicitly rather than implying they
  re-ran.
- Fold same turn: `cond2_rows_landed` next version (C13 Q-verifier
  cell ✅ with log path — note swarm51 v9 mistakenly kept ❌;
  finite-Lean cell drops "FAIL unadjudicated", keeps GRH/[269]),
  STATUS/plan/README/OBLIGATIONS/agents.md. Whether the C13 row
  then counts "certificate-grade" is main's explicit call in the
  fold, not automatic; `curve_B` does not shrink.
- Token: +0/+0 hygiene unless the diff shows a data defect (then
  reprice, do not guess). Exit: new bridge sha quotable with
  gates 1(C13)/2 discharged, 1(C7) + 3–9 still labelled.

## 3. Slot 2 — t8 promotion completion, steps 3–5

Authority: `drafts/t8_promotion_queue_exact.md`; inputs banked:
unconditional (bnfcertify=1, kerDim=3, isoUsed=depUsed=0), cond2
prod PASS + verifier ok=1, finite row in bridge, Coleman Stage-1
row (`alpha0_hol_mod3=1`, prec10/guard15), step-1 pivot audit PASS
(labelled exporter-identity assumption), step-2 exact lift
α = ω₀ + c·ω₁₃, c ≡ 19980 (mod 3¹⁰), v₃(c)=3, basis convention
now audited raw (§0).

- Step 3: S1a/S1b/S1c + B1/B2/C1/C2 theory labels — main supplies
  values, never invented, never j0 (α₀-unit/c_e Newton-polygon
  criterion). Step 4: single-row fused certificate, full
  length-14 row mandatory, generator-transcribed, no hand-edited
  JSON/row tables, no vacuous log fill, no two-row rank
  substitution; step-1 labelled assumption travels into the
  certificate. Step 5: serialized Lean instantiation EXIT:0,
  axioms standard-only, lean_path pinned in log header; main pins
  target/command before the check — no sheet guesses them.
- No new CAS/export by default (audit discharged the re-export
  question). If main nonetheless re-exports: own serialized CAS
  slot, cap 900s judgement, validator `--strict` + eyeball pins +
  sha256 same slot; expiry = record + reprice, never silent
  extension. Route B (generator search) only on a logged Route-A
  failure; precision EXIT:4 is not that failure.
- Exit criterion (exactly one): **pass** — t8 true-Ann quotable
  with labels (unconditional, `alpha0_hol_mod3=1`, prec10/guard15),
  still owing bridge/LTS wiring before "t8 closed"; **or logged
  shape defect** repricing later promotions before any start.
  Token (pre-registered, rejudge21): full predicate +~0.5/+~0.5;
  desk work alone, or promotion quoted without S1 labels, is not
  a move. S1a/S1b audit defect ⇒ pause at that gate, finite
  layers stay banked, token −~0.25.

## 4. Slot 3 — assembly W1 (+W2 if priced)

Authority: `drafts/assembly_wiring_next.md` §2 (W1/W2), §1 field
inventory (10 fields + `ht6` arg; update that table in place on
landing).

- W1: copy glue proof bodies into `h2_spectral_bridge_full.lean`
  adapted to real `RawSol` (copy bodies, **do not import**
  `h2_bridge_glue` — duplicate-structure defeq trap), delete
  `prime_factor`, `exists_prime_two_mod_three`, and the `ht6`
  argument of `no_rawSol`, discharging from glue lemmas (check
  EXIT:0 on record; its stale "DRAFT, UNCHECKED" header fixed in
  this slot or recorded why not). A field is deleted only in the
  same landing whose check proves its replacement. One variable
  per serialized check; stop on first non-EXIT:0.
- W2 (`closed_mod4` via `h2_y_mod4_eq2_impossible`) joins only if
  import-closure cost is priced first (minimal imports, never
  wholesale; olean pre-build sha-pinned; `#print axioms` at
  `h2_y_mod4_eq2_kill.lean:1964` flagged for LTS strip). Import
  cost blows cap ⇒ W2 drops to its own slot, recorded, W1 still
  lands. W3 (`closed_small_assembly`, file absent, 323-case cost)
  is **not** in this slot.
- Acceptance: serialized Lean EXIT:0 main only, axiom gate
  standard-only, field count recorded (10 → 8 + ht6 gone, or
  10 → 7 with W2), acceptance greps zero hits for deleted field
  uses, no pre-landing patch text re-applied, `curve_A` never
  restated back to ≤21, dispatch t=20/21/22 untouched. Glue
  `RawSol` copy mismatch ⇒ stop, reconcile definitions on paper,
  never patch around with casts in-slot.
- Token: +0/+~0.25 LTS judgement pre-registered; W1-only pays
  half, recorded as such, not rounded up. No mathematics claim.

## 5. Slot 4 — δ_class first slot (C13 GS) + light lane L1

**Slot 4 authority:** `drafts/gs_delta_class_c13_exec.md` (exact),
`drafts/grh_removal_v2.md` §4. C13: kerDim 2 (upper 2), thr 10,
B = 8, δ_unit^hi = 0 (§0); sole rank-bound debt δ_class ≤ 8.
Certify full+quotient EXIT:124 @3600s stands — no rerun, no cap
extension, no `bnfcertify` anywhere in this slot.

- **Slot V** (shared valuation artefact, nf-only): cap **300s**,
  `timeout 300 gp -q drafts/c13_sgen_valuations.gp`, pins/preflight
  per exec sheet; abort on drift. **Slot GS** (Route A S-quotient
  shave ≥1) only if Slot V lands as expected: cap **600s**,
  `timeout 600 gp -q drafts/c13_gs_shaving.gp`. Timeout at either
  cap = record EXIT:124 + Route A dead/undecided as labelled,
  never a reason to extend the cap, never silent rerun. Route B
  (relation shave ≥2) is literature check only, no slot.
- Honesty gate (quote whole, every time): until a cited
  unconditional 2-tower-finiteness threshold > root discriminant
  67.36 lands, any GS δ_class ≤ 8 is **conditional on unproved
  2-tower finiteness** — it trades GRH for a named hypothesis, it
  does not remove the GRH label; never quote the number without
  that hypothesis in the same sentence. S-unit identification
  (stage V1) owed before δ_unit = 0 and GS halves can be summed.
  Close condition: δ_class^hi ≤ 8 with tower finiteness
  discharged (or δ_class = 0 outright) ⇒ rank-bound leaf closed
  (provisional B1/B2a); σ route still needs δ = 0 or immunity.
- Non-C13 fields: all B ≥ 2 (§0 table) but **no slot staffed**
  until each field's own δ_class design is pre-registered (GS
  arithmetic redone per field: signature, computed clgp,
  S-quotient shave candidate space; C13 numbers never transplant).
  Design order by B descending, thin-slack last: C19 (9), t16 (8),
  t15/t17 (7), t10/t14 (5), t11/t18 (4), t12/t9 (2). t9's σ repair
  (cond1=0, kerSigmaDim=1) is owed regardless of δ outcome; a
  δ ≤ 2 close does not discharge it. Jason decision points,
  explicitly his: longer certify runs (t9 diagnostic first),
  GRH-conditional submission vs waiting, Hecke/KASH install.

**Light lane L1 — t9 paircheck** (authority
`drafts/t9_paircheck_queue.md`, template/interpretation in
`drafts/t9_paircheck_sheet.md`): one light GP job, main-held,
held-to-EXIT + held-to-verifier same run, cap **300s**
(`/usr/bin/timeout 300`), exactly 38 `nfhilbert` calls, no
`bnfinit`/`bnfsunit`/Gram path (independence is the point), gp via
`$HOME/miniforge3/envs/sage/bin/gp` (never bare PATH). **Memory
gate: launch only if MemAvailable ≥ 2GiB (2097152 kB), reading
logged in START header; below gate = defer, never shrink parisize
(1GB) silently.** (Observed ~0.93GiB at this sheet's writing —
gate not met; recheck at launch minute.) Pins abort-on-drift:
`t9_selmer_fast_v3.json` sha256 `7158fdee…21944`,
`t9_selmer_fast_v3.gp` `791a3df1…9f6df`, v3 RESULT cond1=0
isoUsed=0 EXIT:0, verify PASS 0/2 `sigmaCols=4 kerDim=4 s=4`.
Never concurrent with heavy CAS/Lean. EXIT:124 = record +
diagnose + reprice, never silent cap extension. Ceiling: upgrades
pairing values only — never GRH label, never cond1=0 to 1 (quote
always with s=4=kerDim, isoUsed=0, GRH), closes no row;
halving/cond2 and Γ=⟨D0⟩ stay blocked until enlarged-Γ
adjudication consumes the result.

## 6. Slot 5 — t15 fork (Jason decision solicited now, execution last)

Authorities: `drafts/t15_decision_brief.md`,
`drafts/t15_worst_reps_design.md`, `drafts/t15_structural_diag.md`.
State: diag N=3460 EXIT:4 at rep32 depth1, hidden loss 4024 >
budget 3392, true Lmax ≥ 4024 censored, no RESULT/export;
GRH-conditional (cond1=1, s=kerDim=5, isoUsed=0, kerDimUpper=5,
slack/B=7 — φ now δ_unit^hi=0, §0, which does not touch the
halving fork), Stage-1 diag; **no t15 cond2 claim, EXIT:4 is
never a cond2 failure, no auto-rerun, no +60 ladder, no widened
tolerance/trust floor.**

Jason decision points (record choice pre-launch, never in-slot):

1. **Cap:** hold 1800s (⇒ B+C) or raise to 2700–3600s (⇒ A′ full
   tree N≥5900, prod expected to need the same again — machine
   commitment named as such). A at N=5190/cap1800 is
   worst-of-both (<50% judgement), not queued.
2. **Option B acceptance:** worst-reps diag reps 16,32 only,
   N=6200/6210, cap1800, gp-timeout 600, diag-only, **export
   discarded**, no verifier step, subset RESULT tokens never
   quoted bare, calib at y0=16 is a new gate. EXIT:4 at N=6200
   does not authorise N=6400; EXIT:4/124 returns to this fork
   with the new censored bound. Note the ordering tension the
   decision must resolve: structural sheet recommends rep16-only
   T1 first (discriminates Lmax transfer) vs worst-reps 16+32.
3. **Option C authorisation:** structural desk audit (C1
   class-dedup {4,8,16,32} ≈64% of NODEs, soundness audit before
   any driver patch; patch = new pins + toy/calib rerun, t15+
   only, never retro-applied), parallel, zero CAS slots.
4. **Ordering:** t15 head of serial lane vs parked behind slots
   1–4 while B/C run. **Park (D)** is a recorded decision, not
   drift; t16–t18 Ns stay stale until repriced from own diags.
5. **N ceiling:** above what N is t15 halving abandoned for
   Coleman p=11 backup / other route? Decide before B returns.

Default if Jason does not override: **B + C in parallel**, B
executed in slot 5, cap1800 held. Token (rejudge21): fork
resolved + diag EXIT:0 finite Lmax verifier ok=1 +~0.5 (+~0.25
more inside cap via worst-reps/structural or Lmax ≤ forecast−500);
option B alone pays none of it — it buys the Lmax number,
information not progress; fork undecided across further swarms
−~0.25, armed — soliciting now is what disarms it.

## 7. Swarm-fill (10 disjoint scopes, no Lean/CAS/git, one file each)

1. `drafts/grh_removal_v2.md` update in place — φ column all
   δ_unit^hi=0, B table from §0, δ_class design order; same for
   `grh_removal_queue.md` rows (one agent, both files named).
2. `drafts/cond2_rows_landed_v10.md` — C13 verifier ✅ + φ sweep
   fold-in, naming bridge68 sha/count and slot-1 pending fold.
3. `drafts/status_fold_phi.md` — status successor naming φ sweep,
   t8 audit, C13 PASS, slot order here.
4. `drafts/t8_fused_cert_design.md` — fused-certificate field
   layout consuming audit + lift, S1 label slots blank for main.
5. `drafts/assembly_w1_patch_exact.md` — W1 patch text vs current
   field lines, minimal imports, check command pinned.
6. `drafts/delta_class_c19_design.md` — first non-C13 δ_class
   design (B=9), GS arithmetic redone for C19, iso row labelled.
7. `drafts/delta_class_t16_design.md` — B=8, kerDimUpper=5
   honest-slack discipline, iso gate labelled.
8. `drafts/t9_enlarged_gamma_v3.md` — enlarged-Γ design consuming
   paircheck outcomes, both signs pre-registered.
9. `drafts/t16_t18_diag_queue_v3.md` — reprice diag Ns from
   own-loss analogues (1.3× anchor falsified at t15); queue only.
10. `drafts/estimate_rejudge24_20261220.md` — only if a priced
    token lands (slot 2/3/5 or a defect); otherwise
    pre-registration sheet, scored unchanged.

## 8. After these slots (not ordered here)

Coleman promotions copying slot 2's template (C7 second — its
gate-1 Q-verifier half also still owed — then t6/GRH curves),
δ_class slots per §5 design order, t9 enlarged-Γ/halving after
L1, t15 full-tree/prod after fork, t16–t18 diag→prod after
reprice (iso gates t16/t17 blocking), assembly W3–W6, small-t
{3,4,5}, GateCert3 wiring into `curve_B`, LTS packaging theory
fields B1/B2/C1/C2. Each gets its own queue sheet when its
predecessor lands; this sheet pre-authorises none of them.
Update STATUS/plan/README/OBLIGATIONS/agents.md on any material
change; nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: the φ sweep outran its queue sheets — φ was queued
  one field at a time (t10 sheet, t11 sheet planned as
  swarm-fill) but executed as a full sweep in one main-held
  sequence, so `grh_removal_v2.md` §5 still reads "δ_unit
  unbounded" for ten fields that are now δ_unit^hi=0, and this
  sheet had to rebuild the B table from eleven RESULT lines.
  Rule: a sweep that lands N fields in one sequence owes the
  per-curve view update (v2 §5 + queue rows) in the same turn,
  not the next swarm; swarm-fill item 1 above is that debt,
  named as such.
- Trouble: bridge68's header gates 1–2 went stale the moment L1
  landed, and nothing mechanised the fold — the same
  landing-not-integrated pattern as bridge54/68 rows sheets.
  Rule: a verifier-log landing that discharges a bridge header
  gate queues the generator fold-in as the next serial slot
  automatically (slot 1 here); a bridge whose header contradicts
  its logs is not quotable past the contradiction.
- Trouble: MemAvailable at writing (~0.93GiB) is less than half
  the t9 paircheck gate (2GiB), so the only light-lane item may
  sit un-runnable through several serial slots while looking
  "queued". Rule: light-lane sheets record the gate reading at
  writing and the deferral is re-checked at every slot boundary,
  not rediscovered; below-gate is a state, not a surprise.
- Guessed: slot 1 before slot 2 (header/log contradiction is
  quotability debt on an existing artifact; t8 desk work
  parallelises behind it — main may swap, recorded); slot 4
  behind slots 1–3 (GS ceiling is a hypothesis trade, Lean slots
  are ceiling-free); δ_class design order by B descending
  (budget size as proxy for close probability — judgement, thin
  slack t12/t9 last despite cheaper fields).
- Rule kept: one next-slots sheet per landed predecessor, slot
  order + start gates + Jason-vs-main decisions + pre-registered
  token or explicit not-a-move for every row; soliciting a
  decision early never moves its execution early; δ claims name
  route + hypotheses in the same sentence.
