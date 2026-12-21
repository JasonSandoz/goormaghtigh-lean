# δ R2 Slot V — next gated step, exact

Date: 2026-12-21, H2 swarm74 4/7. Scope: this file only.
No Lean/git/heavy CAS/commit run by this agent; this sheet
authorises no run. Launch is main-held, serial, one heavy
CAS at a time, no concurrent Lean check. Live δ sheet:
`drafts/finish_delta.md`; this is its R2 execution card.

## 0. State, quotable whole

- δ_unit^hi = 0 at every GRH field (t9–t18, C13, C19).
  Remaining debt: δ_class^hi ≤ B, B = (t−3) − kerDimUpper:
  t9/t12 B=2, t11/t18 B=4, t10/t14 B=5, t15/t17 B=7,
  t16/C13 B=8, C19 B=9. Unconditional: t4, t5, t6, C7, t8.
- Slot V (S-unit identification) landed: C7 rankV=11/kerVdim=7,
  C13 32/13, C19 33/19. Owed: t16, t15, t10, then rest.
- **GS is undecided as a computation and dead as a route —
  both, quoted together or not at all.** C13 Slot GS
  retry1 EXIT:124 @cap600, G0 done, zero calib lines, first
  G1a `nfhilbert(nf,-1,-1,P2)` at e=25 never returned
  (`drafts/pari_20261220_c13_gs_shaving_retry1.log`,
  `drafts/c13_gs_death_diagnosis.md`): no RESULT, no shave
  value exists for C13 — the wrapper START `shave=0` is the
  C7 control's, never quote it as C13's. Separately, Route A
  (u0 line) is mathematically dead at every t: reciprocity
  forces shave=0, conditions (i)+(iii) inconsistent at t odd
  (`drafts/gs_sign_adjudication.md`). Undecided ≠ promising;
  do not staff a GS rerun to "settle" a proved-zero shave.
- R2 is the only live GS-adjacent line and is a different
  candidate space: α ∈ ker V, coord_{P2}(α) = 0, α > 0,
  Legendre −1 at some odd 𝔭 ∈ S_K. Expected s = 0
  (ker V = unit span, dyadic injection) — that lands S-unit
  identification, it is not a failure or near-miss. Pays
  toward δ_class only where s-needed ≤ 2: C13/C19 (1),
  t16/t15 (2); elsewhere identification debt only, never
  sold as δ staffing. Any paying shave stays conditional
  on unproved 2-tower finiteness, hypothesis in the same
  sentence as any quote. σ/Stoll rows never de-condition
  on δ_class ≤ B (needs δ = 0 total); B1/B2a provisional
  stands over every rank-bound quote.

## 1. Next gated step: t16 Slot V, exactly as carded

The next R2 slot is **t16**, first in queue order
t16 → t15 → t10 → rest-as-identification. Its exact run
card already exists and is not re-derived here:
`drafts/r2_slotv_t16_run_card.md` (swarm73 10/10) pins
script `drafts/t16_sgen_valuations.gp` sha256 `ac991143…`,
export `drafts/t16_selmer_fast_v3.json` sha256 `dc65c5c4…`,
log `drafts/pari_20261220_t16_sgen_valuations.log`
(`test ! -e` guarded, never overwritten/renamed), field
pins t=16, deg 31, kerDimUpper 5 (isoUsed=2, quote 5 never
bare 3), honest B=8 (export slack=10 nominal, quoting 10
fakes two units), cap **300 s frozen**.

Gates at the launch minute, none inherited:

1. Script + export sha = card pins; drift = stop, re-date
   card, never launch unaudited bytes.
2. Exclusivity: no gp/sage/lean/lake running; main-held
   foreground to EXIT; never setsid/nohup/spawn-and-close.
3. Memory: Jason's defaults (2026-12-21) put variant B+D
   in force — MemAvailable ≥ 1024 MiB **and** SwapFree
   ≥ 512 MiB, read fresh from `/proc/meminfo` by the
   wrapper, logged in START, refusal before log creation
   (log name not burned). At this sheet's writing:
   MemAvailable ≈ 440 MiB, SwapFree ≈ 881 MiB — **gate
   fails on memory**; slot stays queued, swarm fills with
   non-CAS work. Never lower the gate, shrink parisize
   (2,000,000,000 B pinned), or launch-and-hope.
4. Cap 300 s does not grow in-run or by queue pressure;
   larger cap = fresh pre-registered decision, re-dated card.

Acceptance, pre-registered: RESULT + EXIT lines in the
pinned log, stages V0/V1/V2 in order, ker V basis bit
strings printed verbatim on any shape deviation. Missing
RESULT = failure even on EXIT:0. Expected RESULT shape:
ker V = span{a0..a15}, coord-0 set {1}, s=0 → t16 S-unit
identification discharged, δ_class ≤ 8 untouched, no GRH
label moves, t16 cond2 still owed behind its iso gate.
Only paying surprise: ker V ⊋ span{a0..a15} — then δ
accounting is re-derived before any quote, and a
"solvable u0"/sign<0 outcome is a defect-stop, not a shave.

After t16 lands (either shape): t15 Slot V next (its
cond2 fork B+C, N ceiling 6200/cap1800, is a separate
serial slot — do not conflate or co-launch), then t10,
then remaining fields as identification only. Each gets
its own run card with script/export/log sha pins before
its slot; no card, no launch.

## 2. No-`nfhilbert` redesign — binding constraint

`nfhilbert` at P2 is banned at e ≥ 13 (agents.md;
C13 e=25 first call >600 s, C7 e=13 control 16–397 ms —
e=13 pricing does not transfer). This binds every future
R2/GS-adjacent script, not just a GS rerun:

- Any dyadic pairing/gram/coordinate calibration uses
  norm-image gram + `idealstar`/`ideallog` coords,
  equality-asserted against embedded export data, plus
  the independent reciprocity (product-formula) leg —
  the design in `drafts/gs_g1a_redesign.md` (zero
  `nfhilbert` anywhere; expected G1a-equivalent ~32 s at
  C13 vs >600 s for the first old call). Fixing G1a alone
  is insufficient: G1b/G3 die the same death, all three
  stages are replaced or none runs.
- The redesign is a writer-scope script edit, separate
  from any run slot, and it does **not** resurrect Route A:
  its value is membership decision / narrow datum / C19
  mirror under R2's coord-0 space, and the sign
  adjudication (shave=0 forced) is read before any slot
  is spent. A redesigned script with no R2 consumer is
  not staffed.
- Briefs for any slot at e ≥ 13 state the finite space
  factored through, call-count formula, and measured
  per-call price at target degree/ramification before
  launch; over-cap estimate = redesign, not launch.
  `nfhilbert` appearing in a P2 path at e ≥ 13 is a
  brief-rejection, not a runtime surprise to absorb.
- Log contract for every R2 slot: START with pid,
  resolved gp path/version, avail/memGate figures;
  stage lines with ms; heartbeat on any silent window
  >60 s; RESULT + EXIT. The C13 GS log's missing
  pid/avail/heartbeat is the defect this closes.

## 3. Do-not list

- No GS rerun at cap600 or any cap to chase shave; no
  silent cap extension anywhere in R2.
- No quoting C13 shave, GS bounds without tower-finiteness
  hypothesis in-sentence, nominal slack, or bare kerDim
  where isoUsed > 0.
- No `bnfcertify` in Slot V scripts (nf-only); no Magma;
  no commit/push/submit without Jason approval; R3 held.
- No re-staffing Route A, immunity, R1/R5, φ rollout
  (done), or certify past the cliff (R4b t9 diag is the
  authorised certify spend, a separate serial slot).

## Friction footer
- Trouble: "GS undecided" and "Route A dead" live in
  different sheets, so undecided reads as live and invites
  a rerun slot for a proved-zero shave; meanwhile the
  actual next R2 step (t16) sat carded but gated on memory
  with no single sheet saying both.
- Rule: every R2/δ brief quotes GS status as the pair
  (computation undecided EXIT:124, route dead by
  reciprocity) and names the next gated slot + its
  failing/passing gate with a fresh resource reading;
  a brief proposing GS rerun or `nfhilbert` at P2 e≥13
  is returned unstaffed, logged as rule violation.
- Measure: next swarm's δ briefs cite this sheet +
  `finish_delta.md` only; t16 log artefact (or a dated
  gate-refusal line) is the next R2 artefact — another
  design sheet over zero slot artefacts is the failure mode.
