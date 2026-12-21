# Lean assembly next after cond1 complete (swarm34 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Main agent
runs every check below, serialized, one at a time.

## 0. Headline

**Cond1 completion unlocks the finite Lean layer for the whole
family; it discharges no `BridgeInputs` field by itself.**
Family state (STATUS.md top fold, `drafts/status_2217.md`
swarm33, `drafts/cond1_family_complete_next.md`): 15 cond1=1 /
1 fail — t9 sole cond1=0 (genuine, clgp order 2, enlarged-Γ
route); t18 last landing cond1=1 at s=kerDim=11, isoUsed=0,
kerDimUpper=11/threshold15, verifier PASS (0/3),
GRH-conditional. Every other curve full-basis s=kerDim,
verifier PASS: Branch A t4 s1, t5 s2, t6 s3, t8 s3 (all
certify=1 unconditional), t10 s2, t11 s4, t12 s7, t14 s6,
t15 s5, t16 s3/iso2/kerDimUpper5, t17 s5/iso2/kerDimUpper7
(all GRH-conditional); Branch B C7 s1 certify=1, C13 s2,
C19 s6/iso1 (GRH-conditional). Quote GRH/iso labels with
every row; cond1=1 never upgrades them, and no row is a
cond2/Coleman/closure claim.

Already landed, do not redo:

- Bridge wiring: `h2_spectral_bridge_full.lean` `BridgeInputs`
  :3037 already has `closed_small_assembly` + labelled
  `pronic_large_t`, `curve_A` t∈[6,19] :3084 (t20/21/22
  dispatched in `no_rawSol`), `curve_B` t∈{7,13,19},
  `curve_B_small` ≤21; check EXIT:0
  (`drafts/check_20261219_bridge_wiring.log`, 84s).
  `drafts/assembly_next.md` / `assembly_wiring_ready.md`
  pre-landing language is superseded — do not re-apply.
- Cond2 finite bridge: `drafts/h2_stoll_cond2_bridge.lean`,
  26 theorems, curves C7/C13/t6/t8 only
  (`ORDER = ["c7","c13","t6","t8"]` in
  `drafts/gen_cond2_bridge.py:91`), check EXIT:0 in 10s
  (`drafts/check_20261220_cond2_bridge_t6t8.log`), axioms
  propext/none (`drafts/check_20261220_cond2_t6t8_axioms.log`).
  Prelude-only, `decide +kernel`, never `native_decide`,
  no wholesale Mathlib — this is the template for §2.
- GateCert3 finite layer EXIT:0
  (`drafts/check_20261219_gatecert3_root.log`); shape/vanishes
  in `drafts/h2_coleman_gate_bridge.lean` remain labelled
  theory fields, not discharged.

## 1. What can proceed NOW, in queue order

### Q1. Staged t5 + C19 (+ t4 selmer-only) cond2-bridge extension — READY
Execute `drafts/bridge_patch_staged_exec.md` exactly (exec
plan wins on conflict): generator patch → 40 theorems /
warnings=8, both diag exports refuse, `--allow-synthetic` /
`--allow-y-missing-pi2` banned. Inputs already landed:
t5 cond2=1 prod N=900/910 verifier ok=1 (unconditional,
certify v3); C19 cond2=1 prod N=200/210 verifier ok=1
(GRH=1, isoUsed=1 — labels travel); t4 selmer-only
(cond1 finite cert, no qSet, no cond2 claim; t4 cond2 not
run, vacuity screen first per `drafts/pronic_small_next.md`).
This is the smallest, fully-specified Lean step; nothing in
it waits on cond2 queue, v7, or Coleman.

### Q2. t10 cond2-bridge row — audit then same generator path
t10 already has everything Q1's curves had: cond1=1 s=2
GRH-conditional verifier PASS; cond2=1 prod v6 N=1340/1350
stable=1 calib=1 GRH=1 isoUsed=0
(`drafts/halving_t10_prod_v6_n1340_20261220.log`) +
Q-verifier ok=1 (`drafts/stoll_q_t10_verify.log`) +
`drafts/stoll_q_t10_export.json`. It was simply not in the
t5/C19 audit. Next: one audit sheet (sha pins, expected
counts, GRH label handling — header.grh must NOT take the
certify-backed null path, t10 is GRH) then generator row +
check, same shape as Q1. Do not wait for the v7 t10 log
(`drafts/halving_t10_prod_v7_n1340_20261220.log`: no RESULT
at writing) — v6 row is quotable as v6; if v7 lands
identical Y/tree/pairing, record regression identity in
docs, do not regenerate the Lean row from it silently.
(v7 t6 retry N=610 and t8 N=1280 both cond2=1 EXIT:0 —
regression evidence only; existing t6/t8 Lean rows stand.)

### Q3. Cond1-only finite certificates, remaining family — NEW, unlocked by cond1 completion
For t11, t12, t14, t15, t16, t17, t18 (and t10 if Q2 slips):
selmer-only generator rows from the landed
`drafts/t{11,12,14,15,16,17,18}_selmer_fast_v3.json`,
emitting exactly the t4-shape finite theorems — shape
(lengths = localDim), `cond1` (σ injective on the s=kerDim
basis: only zero coeffs map to zero), `ker_sigma_trivial`,
`sigmaD0` value — and **no qSet, no cond2 theorem, generator
refuses cond2 emit without a prod q export + verifier ok=1**.
Why now: cond1 was the only missing datum; these are pure
F₂ finite checks (worst case t18: 2^11 = 2048 combos ×
localDim-length vectors, `decide +kernel`, same cost class
as the 10s Q1-predecessor check). Value: every curve's
cond1 becomes Lean-checked finite data before its cond2
slot, so cond2 landings later add only the qSet row, and a
transcription error surfaces now, not mid-cond2-queue.
Labels in generated docstrings, verbatim per curve:
GRH-conditional (certifyMode=0) for all seven; t16/t17
isoUsed=2, quote kerDimUpper=5/7 never bare kerDim, iso
rows = maximal-isotropic completion (B2a) — the finite
check proves injectivity on the exported basis, it does
not discharge iso; t11 cond2 remains BLOCKED (diag EXIT:4
stop, `drafts/cond2_queue_after_t18.md` Gate T11) — its
cond1 cert must not be quoted as cond2-readiness beyond
cond1. Batching: one generator extension, but check in
two serialized groups (t11/t12/t14, then t15/t16/t17/t18)
so a failure isolates to ≤4 curves; stop on first
non-EXIT:0, fix generator, never hand-edit Bool lists.

### Q4. t9 negative certificate — small, do with Q3 group 1
t9 cond1=0 is measured: ker Σ = ⟨(1,0,1,1)⟩, σ(d0)≠0,
s=kerDim=4, GRH-conditional, clgp order 2
(`drafts/t9_cond1_adjudication.md`). Emit the finite
negative row: that coeff vector maps to zero, d0 does not,
kernel exactly that span (16 combos). This pins the sole
failure as Lean-checked data so the enlarged-Γ repair
later diffs against a frozen baseline, and prevents any
future sheet from re-quoting t9 as cond1-unmeasured or
cond1=1. No cond2/halving queueing for t9 off this.

### Q5. Coleman t8 promotion instantiation — critical path, theory-gated (not cond1-unlocked)
Per `drafts/coleman_assembly_next.md` §1 (its per-curve
table is stale for t9/t14–t18 — use §0 above; its t8 chain
stands): t8 is first true assembly (cond2 PASS, Stage-1
α₀-unit row, unconditional). Lean step only after
basis-factor/pivot audit + exact lift + S1a/S1b/S1c labels
land: single-row fused cert, serialized check, axiom
scratch. Do not parallel-staff a second promotion shape
(C7 calibration second, same sheet §2). This, not Q1–Q4,
is what eventually shrinks `curve_A`/`curve_B` — one curve
slice at a time in dispatch, field restated to the
remaining open set each time, never before the slice's
own EXIT:0.

### Independent, unchanged by cond1 (queue behind Q1–Q4, gap-fill only)
- `closed_small_assembly`: `h2_closed_small_assembly.lean`
  still absent; field stays. Pronic: `pronic_large_t`
  stays labelled; m=1 bridge owed, BHV never wired
  unrepaired (`drafts/pronic_small_next.md` queue).
- `closed_small_t` (t≤5): t4/t5 cond1 (+t5 cond2) landed,
  t3 untouched (genus2 rank1) — field does not shrink
  until t3/t4 slices discharge; Q1's t4/t5 rows are
  finite-layer only.
- `closed_mod4`, `prime_factor`,
  `exists_prime_two_mod_three`, `hg`: separate discharge
  patches, none cond1-gated; do not bundle into Q1–Q4
  checks (one variable per serialized slot).

## 2. Serialized check queue (main agent only)

Rules: one Lean at a time, swarm/heavy CAS quiesced
(~7.8 GiB RAM; cond2-bridge check peaked near-full),
smallest first, stop on first non-EXIT:0, no silent
timeout raises, log = command + sha256 of generated file
+ EXIT + elapsed, axioms scratch after each green check
(standard three only; `#` commands scratch-only), docs
(STATUS/plan/README/OBLIGATIONS/agents.md) same turn as
EXIT:0 and never before, no % bump from finite-layer
wiring alone. Bridge file is NOT rechecked for Q1–Q4
(no bridge edit); recheck only when a field actually
shrinks (Q5 slices, closed-small/pronic discharges),
with olean prebuild topo-order + source-hash pins per
agents.md.

| slot | check | gate to enter | acceptance |
|---|---|---|---|
| L1 | Q1 generator emit + `h2_stoll_cond2_bridge.lean` (40 thms) | staged-exec Stages 0–5 gates exact | EXIT:0, warnings=8, axioms propext/none |
| L2 | Q2 t10 audit → emit → same file recheck | audit sheet pins shas/counts, GRH path explicit | EXIT:0, t10 row GRH-labelled, no certify-backed wording |
| L3 | Q3 group 1 (t11/t12/t14) + Q4 t9 negative | generator selmer-only refuse-cond2 gate tested (diag/no-q input refuses) | EXIT:0, no cond2 theorem emitted for these curves (grep) |
| L4 | Q3 group 2 (t15/t16/t17/t18) | L3 green | EXIT:0, t16/t17 docstrings kerDimUpper=5/7 + isoUsed=2, t18 s=11 |
| L5 | Q5 t8 Coleman instantiation | promotion chain labels landed in writing | EXIT:0 + axiom scratch; only then dispatch slice + bridge recheck slot |
| L6+ | per-curve cond2 rows as `cond2_queue_after_t18.md` lands them (t12→t14→t15→[t16/t17 iso-gated]→t18, t11 stop) | prod RESULT cond2=1 stable=1 calib=1 + Q-verifier ok=1, v7 gates cleared | one curve per slot, qSet row added to its Q3 cond1 row |

Each L-slot that lands retires its sheet language in the
same docs fold (no stale "unmeasured/running" quotes).

## Friction footer
- Trouble: three stale layers invite rework — pre-landing
  assembly sheets (bridge wiring already EXIT:0),
  `coleman_assembly_next.md` table (t14 "running",
  t15–t18 "no v3", t9 "export defect" — all superseded by
  cond1 completion), and v7 t10 log with no RESULT sitting
  next to a quotable v6 t10 cond2 PASS. Also cond1-complete
  is easily misread as field discharge.
- Rule: quote assembly state only as §0 (bridge fields as
  in file :3037–3101, finite bridge = C7/C13/t6/t8 26 thms
  until L1 lands, cond1 15/1 with GRH/iso labels, t9 sole
  fail); every Lean brief names its L-slot, gate, and
  acceptance grep before the main agent queues it.
- Expected effect: no re-applied wiring, no waiting on v7
  for already-landed v6 rows, cond2 landings become
  one-row additions to pre-checked cond1 certificates.
