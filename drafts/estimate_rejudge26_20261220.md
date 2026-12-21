# H2 estimate re-judge 26 — 2026-12-20 (swarm58 5/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge25_20261220.md` at **~85%
unconditional (79–88%) / ~57% LTS-submittable (52–61%)**,
scored ~84.5/~57.0.

## New since rejudge25

Verbatim live-status heading (`drafts/status_2217.md`,
swarm57 fold):

> # Status 2026-12-20 07:32 PST (swarm57) — H2 open; C7 Slot V RESULT rankV=11 kerVdim=7 permBlock=1 unitValsZero=1 decPinned=1 EXIT:0; C7 GS control retry2 RESULT shave=0 reason=u0-not-in-span EXIT:0 (earlier control attempts defective, ceilings below); C13 GS log stops after G0, no RESULT/EXIT = failure/undecided, NOT a shave result, δ_class still unbounded, any eventual GS bound conditional on unproved 2-tower finiteness in the same sentence; GRH labels unchanged

Items priced below: (1) **C7 Slot V PASS + GS negative
control decided shave=0**; (2) **C13 Slot GS silent death,
Route A undecided**; (3) **swarm56/57 design/adjudication
sheets** (listed §3). No δ_class bound landed; no GRH
label moves; δ_class still unbounded at all eleven
GRH-conditional curves.

## Headline (judgement)

- **~85% unconditional** (range 79–88%), scored ~84.5 —
  **unchanged** on rejudge25.
- **~57% LTS-submittable** (range 52–61%), scored ~57.0 —
  **unchanged**.

Breakdown: C7 Slot V/control **+0.25/0**; C13 GS death
**−0.25/0** (rejudge25's pre-registered defect clause,
paid exactly); swarm56/57 designs **0/0**. Ranges held:
the control pass and the silent death are opposite signs
inside the existing δ_class cap, neither opens a new tail
nor touches the LTS binding caps. Scored ledger vs the
rejudge12 baseline (82.5/55.0) stays +2.0/+2.0. An
unchanged headline here is not "nothing happened": a
validated negative control and a dead critical-path CAS
slot happened, and they cancel.

## 1. C7 Slot V + control pass: +0.25/0

What landed, exactly: `RESULT c7_valuations rankV=11
kerVdim=7 permBlock=1 unitValsZero=1 decPinned=1`,
`EXIT:0` (`drafts/pari_20261220_c7_sgen_valuations.log`),
supplying the control fill-ins that blocked Slot GS; then
`RESULT c7_gs_shaving_control shave=0
reason=u0-not-in-span dclass_hi=na finiteness=open`,
`EXIT:0` (`drafts/pari_20261220_c7_gs_control_retry2.log`;
G1a gram_hilbert_ok=1, G1b three_property_ok=1, G2
rankA=7 rankAug=8 solvable=0). Decided shave=0 at the
control is the required negative-control outcome: the GS
script demonstrably *can* return the negative branch for
the right reason (u0 ∉ span), which is what makes a future
C13 shave=1 RESULT discriminating rather than a script
that always says 1. That, plus C7 S-unit identification
pinned, is the +0.25 — same size as C13 Slot V's
shape-confirmation credit in rejudge25, for the same
reason: it retires a defect tail (false-positive GS) on
the critical path without landing any bound.

Why no more, and no LTS credit: C7 was already
unconditional; Slot V/control prove **no δ_class bound
anywhere** (`dclass_hi=na`, `finiteness=open` in the
RESULT itself); rejudge25's armed +~0.5 first-δ_class
clause is untouched and still waits on a C13/C19 GS
RESULT. The two void control attempts are not priced
separately (plumbing, logs preserved) but they cap the
credit: attempt1's broken parse emitted fragmented
spurious `RESULT … shave=0 …trail` lines with `EXIT:0`
despite failure, retry1 died on a `Matrix(...)`
constructor defect — a script family that can print
RESULT-shaped lines while broken is exactly why the
control's decided, internally-consistent retry2 log
(G1a/G1b/G2 stages all present) is the only quotable
one. LTS: log-resident, transcription owed, +0.

## 2. C13 GS death, undecided: −0.25/0

What landed, exactly: nothing decidable.
`drafts/pari_20261220_c13_gs_shaving.log` stops after
`G0 clgpOrder=1 fu=12` / `stage G0_provenance`; no RESULT,
no `stage FAIL`, no error, no EXIT; no gp process alive
at ~15:33Z, i.e. dead before the cap600 expiry.
`drafts/c13_gs_death_diagnosis.md` (swarm57): Route A is
**undecided** — this log is evidence of nothing about
shave, and the `shave=0` in the wrapper START line is the
control's value, not a C13 result. Death is only bounded
(after ~15:24:13Z, before ~15:33Z); parent-end vs OOM is
undecidable from the log because START carries no
pid/avail/memGate/gp-path and the next stage (G1a: 42
`nfhilbert` calls at the dyadic prime, C13 e=25) prints
nothing until it completes — and that call at e≥13 is
the regime agents.md already bans, priced only by the
deg-13/e=13 control timing.

Why −0.25: rejudge25 pre-registered "Slot GS
defect/timeout −~0.25, no cap extension without Jason",
and this is that predicate. Not the −~0.5 decided
shave=0 clause (Route A is not dead; a retry can still
decide it, and the diagnosis gives the decision tree:
chunked per-call heartbeat retry1, single-call price
probe at e=25, ~120 s/call ends the nfhilbert-calibration
route in favour of norm-image/α0-only redesign). Not
stacked with a separate "silent death" penalty either —
the undecidability is worse than a clean EXIT:124 for
diagnosis, but the estimate consequence is the same lost
slot; double-charging one dead run would break the
never-stack rule. What it does cost beyond the slot:
the first-δ_class +0.5 stays unarmed-by-events, and
every GS number remains conditional on unproved 2-tower
finiteness, hypothesis in the same sentence, permanently
on current knowledge (rejudge25 §3, unchanged). LTS 0:
no quotable form changed; a labelled submission neither
gains nor loses content from an undecided log, provided
nobody quotes the wrapper `shave=0` as a C13 result —
that ceiling-drop is the armed −0.25 LTS clause below.

## 3. Swarm56/57 designs: 0/0

Design/adjudication/exec sheets landed since rejudge25
(swarm55 tail + swarm56 + swarm57, by mtime):
`phi_transcription_prototype_design.md`,
`c7_slot_v_design.md`, `pronic_smallt_next.md`,
`next_slots_after_slotv.md`, `t9_cond1_repair_design.md`,
`t19_t21_assembly_audit.md`, `theory_fields_b1_design.md`,
`c19_ortho_adjudication.md`,
`gen_phi_bridge_design_check.md`, `status_2217.md`
(swarm57 fold), `phi_gen_prototype_exec.md`,
`c19_slot_v_design.md`, `t8_promotion_next_exec.md`,
`c13_gs_death_diagnosis.md`, `w1_preflight_audit.md`.

Priced 0/0 as a class, per the standing rule (design
sheets beyond priced kills are not moves; template value
paid once). Two deserve naming so 0 is not read as
"worthless": `c19_ortho_adjudication.md` shows
`ortho_mod_ok=false` is a one-digit precision shortfall
(34/35 dots 0 mod 3^10, row 34 dot = 3^9, all 35 zero
mod 3^9; gate row exact) — not a gate failure — which
de-risks the C19 promotion transcription blocker named
in rejudge25 cap 5, but the re-export/transcription is
still owed, so the credit stays armed, not paid.
`t8_promotion_next_exec.md` re-pins steps 3–5 (one drift
adjudicated; promotions still 0, Coleman-closed curves
still 0); rejudge25's armed +0.25/+0.25 for t8 promotion
*landing* is unchanged. `c19_slot_v_design.md` staffs
the second shave-1 field; its armed +~0.25 waits on the
expected-shape RESULT, and §2 is a warning that the GS
mirror inherits the G1a calibration problem, not just
the template.

## 4. Caps (why not higher), binding order

1. **δ_class unbounded everywhere; first GS slot dead
   undecided.** Sole GRH defect. Control validated (§1)
   but C13 Route A undecided (§2), finiteness hypothesis
   permanent-on-current-knowledge, Route B dead, budgets
   B = 2 at t9/t12, still no δ_class RESULT. Staffed
   paths: C13 GS retry1 (heartbeat/chunked, per-call
   probe), C19 mirror (design landed), (1,1) at t16,
   Jason-gated quotient certify, immunity proofs.
2. **t9 rescue execution.** Unchanged (paircheck owed,
   memory gate; repair design landed, execution owed).
3. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision, default B+C cap 1800 held.
4. **Cond1 hazard (t16/t17 iso).** Unchanged.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest. B1/B2/C1/C2 + S1* (B1 design landed, discharge
   owed), t8 promotion owed (+0.25/+0.25 armed),
   φ/Slot-V transcription debt, C19 ortho re-export owed
   (adjudicated §3, not discharged).

## 5. Next estimate moves (pre-registered)

Up: C13 GS retry1 shave=1 RESULT (δ_class ≤ 8 conditional
on unproved 2-tower finiteness, hypothesis in-sentence)
**+~0.5** (first-δ_class clause; note §2's −0.25 is not
refunded on top — net vs rejudge25 would be +0.25, the
dead slot was a real cost); each further curve
δ_class^hi ≤ B +~0.25; δ_class = 0 outright +~0.75;
C19 Slot V expected shape +~0.25; t8 promotion landing
**+0.25/+0.25**; C19 ortho re-export + transcription
landing +~0.25 LTS-side only if it unblocks a promotion
transcription, else 0; t15 fork resolved + diag finite
Lmax verifier ok=1 (+~0.5); t16 (1,1) both halves (+~0.5);
B1/B2/C1/C2 any one discharged; t9 D1 hit (+~2–3).
Down: C13 GS decided shave=0 −~0.5 (Route A dead at
cheapest field, C19 inherits doubt); second silent GS
death / EXIT:137 / again no EXIT −~0.5 (launch-discipline
failure, not one lost slot — diagnosis §5 stop rule);
G1a per-call price >~120 s forcing calibration redesign
−~0.25 (route as designed dead, redesign unpriced);
δ_class^hi > B proved at t9/t12 −~1 each; clean Slot V
at t10/t15 as GS kill there −~0.25 total; t15 EXIT:4 at
raised N −~0.75; t16/t17 cond1=0 −~2–3 each; ceiling-drop
(wrapper `shave=0` quoted as C13 result, control quoted
as δ_class bound, GS number without finiteness
hypothesis) corrected only after propagation −~0.25 LTS;
bridge EXIT≠0 / axiom red flag / binding mutation EXIT:0
−~0.5/−~0.75. Not moves: further design/exec sheets;
docs fold-in; script-bug retries landing the
pre-registered shape; adjudications that de-risk without
discharging (§3).

## Friction footer

- Trouble: the brief this time *did* mark new-since-
  rejudge25 explicitly (rejudge24/25 friction rule
  finally applied at brief level — measure: adopted,
  keep). Residual friction: "list verbatim that heading"
  was ambiguous between the section heading and the
  status heading; resolved by including both verbatim
  rather than guessing one. Rule: briefs quoting a
  heading should name its source file.
- Kept/working: pre-registered clauses adjudicated both
  priced items (defect −0.25 paid exactly, decided-
  shave=0 −0.5 correctly *not* paid for an undecided
  death; first-δ_class +0.5 correctly not paid for a
  control). The diagnosis sheet's decision tree made
  "undecided ≠ dead" quotable without re-derivation.
- Guessed: +0.25 for control validation (no pre-
  registered number for a negative control; sized by
  analogy to Slot V shape credit); ranges held rather
  than widened despite a silent-death tail.
- Rule: kept from rejudge3–25 — prior number + counted
  scope + pre-registered triggers up front, ceilings
  in-sentence, price the predicate not the token,
  overlapping down-clauses never stack, template value
  paid once, mutation clauses name binding mutations.
  New: a decided negative control earns shape-credit
  (+0.25) only when its log is internally staged
  (calibration + solve stages present); RESULT-shaped
  lines from a broken parse earn nothing and cap the
  credit. A dead slot's −0.25 is not refunded if the
  retry later succeeds — the retry earns its own clause.
