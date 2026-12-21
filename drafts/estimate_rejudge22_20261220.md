# H2 estimate re-judge 22 — 2026-12-20 (swarm49 8/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge21_20261220.md` at **~83%
unconditional (78–87%) / ~56% LTS-submittable (51–60%)**,
scored ~83.25/~56.0, whose §3 pre-registered: "t12/t14
bridge extension with full L1 predicate (emit counts 54/10
as pre-registered, check EXIT:0 at recorded sha, axioms
⊆ {propext}, mutations EXIT:1) **+~0.25 LTS only, 0
unconditional**"; down "bridge extension check EXIT≠0,
axiom red flag, or mutation EXIT:0 (−~0.5/−~0.75,
retro-impeaches rejudge20 §2)". This sheet prices the one
landing since: **bridge54 landed, predicate met as
written, with one mutation caveat that must travel (§1)**.
Sheets landed alongside (status_2217 fold-in, cond2 rows
v7) are ledger/status sheets with no new RESULT/EXIT row
and are **not** priced (rejudge19–21 rule).

## Headline (judgement)

- **~83% unconditional** (range 78–87%), scored ~83.25 —
  **unchanged**, exactly as pre-registered (0 unconditional).
- **~56% LTS-submittable** (range 51–60%), scored ~56.25.

Net **+0/+~0.25** on 83.25/56.0, single priced part (§1):
the pre-registered fixed token, no within-band judgement
needed (rejudge21 friction rule satisfied — the clause
was a point value, and it fired as a point value). Range
held both ledgers: the retired bridge-failure down-clause
fed a packaging tail already inside the 51 floor, so
retiring it moves the scored point, not the floor;
ceilings held (bridge54 touches none of t9, t15 fork,
GRH removal, theory B1/B2/C1/C2, Coleman). Scored ledger
vs the rejudge12 baseline (82.5/55.0) is now +0.75/+1.25.

## 1. bridge54 landing: pre-registered clause fires, +0/+~0.25

Landed (log/status-read for this note, no Lean re-run):
`drafts/h2_stoll_cond2_bridge.lean`, 8 curves
C7/C13/t6/t8/t5/C19/t12/t14, sha256
`c4ce01802c420cbf211972fef6c6e9719fb941d81bb0aec6246b1b4232d7bf65`
(status_2217 swarm49 head; check log
`drafts/check_20261220_cond2_bridge_t12t14.log`,
2026-12-20T14:47:57Z, Lean 4.34.1, same sha, `EXIT:0`,
elapsed 36s). Predicate audit, element by element:

- **Emit counts 54/10:** 54 `^theorem` lines in the bridge
  file (author grep this turn); header enumerates 10
  generator warnings (8 prior + 2 RREF-span warnings for
  t12/t14, no grh=null warnings — both GRH=true in frozen
  inputs, t12 N=[1970,1980] s=7, t14 N=[2510,2520] s=6,
  certify 0/0 each). Matches queue
  `drafts/bridge_t12t14_queue_exact.md` §3 combined target
  (54 theorems, warnings=10, order C7 C13 t6 t8 t5 C19
  t12 t14) — not a stale 40/8 baseline.
- **Check EXIT:0 at recorded sha:** yes, above; sha in
  check log = sha in axiom log = sha in status head.
- **Axioms ⊆ {propext}:** axiom log
  `drafts/check_20261220_cond2_t12t14_axioms.log`, 54
  entries, EXIT:0, 30s: 40 depend on no axioms, 14 on
  `[propext]` only (the cond2/excluded theorems for the
  seven non-vacuous curves); t12/t14 shape/cond1/ker/
  sigmaD0/enumeration none, `cond2_t12{,_excluded}` and
  `cond2_t14{,_excluded}` propext-only. No sorryAx /
  ofReduceBool / Classical.choice / Quot.sound.
- **Mutations EXIT:1 — met, with caveat travelling:**
  status_2217 records t12 col4 flip EXIT:1 and t14 qset
  append EXIT:1, both binding (mutated bridge rejected) —
  these are the two mutations queue §5 specified (flip a
  `sigmaCols12` bit; append an excluded element to a
  `qSet14` copy). It also records a col1 flip EXIT:0,
  **non-binding**. That does not fire the down-clause
  ("mutation EXIT:0" in context meant a specified binding
  mutation passing, retro-impeaching the layer; a
  non-binding extra mutation passing impeaches nothing —
  it shows that column's flip is not detected by the
  stated theorems, which is a coverage fact, not a false
  theorem), and it does not discount the +0.25, which was
  priced for the specified predicate. But bare "mutations
  EXIT:1" is an overclaim: quote per-mutation with
  binding/non-binding labels (status_2217 friction rule,
  adopted here). No mutation logs are in drafts/ — the
  mutation evidence is status-recorded, one rung below
  the check/axiom logs; noted, not charged, since main
  ran them serialized and the binding/non-binding
  distinction was volunteered against interest.

Why no more than +0.25 LTS / 0 unconditional: this is
finite-layer transcription of two already-landed,
already-priced CAS prod rows (t12 prod ALLOWED
reconciled-benign, t14 prod benign-tolerance) into Lean
shape/cond1/ker/σ(D0)/cond2/enumeration theorems. It
retires generator-extension and decide-elaboration risk
at s=7/s=6 (the two largest s yet in the bridge — real
template evidence for t10/t11/t16–t18 finite rows, paid
once here, not per future curve), and it is quotable
LTS form. It proves no new mathematics: ceilings travel
in-sentence — **GRH-conditional both curves** (GRH=true,
certify 0/0, GRH removal still owed), Stage-1/halving
not true-Ann, S1a/S1b/S1c + Coleman shape/vanishes
labelled, `curve_B` unchanged, C13 rows in the same file
still not certificate-grade (gate 2), t5 zone slice /
C19 GRH+iso kerDimUpper=7 ceilings untouched. Never
"t12/t14 closed"; cond2 finite layer closes no curve.

Explicitly not credited/charged: 36s check wall (no speed
premium); status/docs fold-in (already inside packaging
cap; status_2217's stale "Estimate ~82%/~55% (rejudge11)"
line is a lagging quote inside a sheet that itself flags
it as pre-those judgement — not the ceiling-drop
down-clause, which requires propagation-then-correction);
commit of landed files (0, bookkeeping).

## 2. Caps (why not higher), binding order

Unchanged in order from rejudge21 except cap 5 narrowed:

1. **t9 rescue execution.** Known-blocked, priced,
   unexecuted. Bridge54 does not touch it.
2. **Cond2 rollout completion + veto + restart cadence +
   conditioning.** t15 cap fork at N≥5190 undecided,
   t16–t18 anchors stale-adverse, silent deaths, veto.
   A Lean-side landing does not make CAS slots cheaper
   or safer.
3. **Cond1 hazard.** t16/t17 iso-replacement re-readings.
   Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. Unchanged — bridge54 transcribes two more
   GRH-conditional rows into Lean; volume, not removal.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~56%, not ~83%. Narrowed only in the
   finite-layer sub-item: t12/t14 finite rows done;
   t10/t11 finite rows still owed (standalone extensions
   +0/+0 per rejudge21 §3 unless last-curve), B1/B2/C1/C2
   + S1*, Coleman promotion, pronic/`curve_B` wiring,
   and packaging volume all stand.

## 3. Next estimate moves (pre-registered)

Carried from rejudge21 §3 with the bridge54 clauses
retired (up fired §1; down −0.5/−0.75 retired unfired),
slot-order ticked row by row (rejudge21 rule): t15, veto,
restart, t16/t17, t9, GRH, theory, bridge-finite, t8
promotion — each priced or not-a-move below.
Up: t15 fork resolved + diag EXIT:0 finite Lmax verifier
ok=1 (+~0.5; +~0.25 more if inside cap via worst-reps/
structural route or Lmax ≤ forecast−500 — within-band
discriminator stated, per rejudge21 friction rule); veto
lift taken (+~0.25); checkpoint/resume or
restart-surviving launch proven (+~0.25, only this claws
back restart charges, in part); t16/t17 iso discharge
(+0.25 each); t9 pair-check B PASS (small), D1 hit
(+~2–3); any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any
one discharged; t8 Coleman promotion landing with full
predicate (steps 1–5 written with labels, S1a/S1b/S1c
discharged not sloganed, serialized Lean instantiation
EXIT:0, axioms standard-only) **+~0.5/+~0.5**; t10/t11
bridge extension standalone **+0/+0, not a move** (fixed
token carried; template value already paid at bridge54),
unless it is the last curve completing the finite layer
(+~0.25 LTS only). Down: t15 EXIT:4 again at N≥5190 or
structural loss superlinear in depth (−~0.75); t15 fork
undecided across further swarms (−~0.25, armed); fourth
main-held silent death (−~0.75); t14 attempt1 cause
confirmed runtime restart (−~0.5, still armed); veto lift
deferred across further swarms (−~0.5); t16/t17 cond1=0
on re-reading (−~2–3 each); t9 exhaustion (−~2–3);
δ>slack at t18 (−~1); t8 promotion audit defect at
S1a/S1b (−~0.25, prices template risk, not just t8);
ceiling-drop in a downstream quote (bridge54 →
"t12/t14 closed/unconditional", bare "mutations EXIT:1"
dropping col1 non-binding, t11 prod GRH/Stage-1 → "t11
closed", C19 GRH+iso kerDimUpper7 → bare C19) corrected
only after propagation (−~0.25 LTS). Not moves: bridge54
quoted as closure/GRH-removal; 54/10 or 40/14 quoted
without GRH/S1/Coleman labels; design/pricing/ledger/
status sheets; docs fold-in or commit of already-landed
work; t15 hidden loss 4024 quoted as Lmax; partial trees
quoted as progress.

## Friction footer

- Trouble: rejudge21 §3's mutation element ("mutations
  EXIT:1") did not name which mutations are binding, so
  the col1 EXIT:0 could be read as firing the down-clause
  or voiding the up-clause; adjudicating it here required
  reconstructing intent from queue §5 + status labels.
  Smallest fixing rule: mutation clauses name the exact
  mutations and expected failing theorems (e.g. "col4
  flip ⇒ ker_sigma_t12_trivial fails; qSet14 append ⇒
  cond2_t14 fails"), and state that extra non-binding
  mutations are coverage notes, not predicate failures.
  Measure by whether the next bridge clause fires without
  an intent reconstruction.
- Trouble: mutation evidence lives only in status_2217
  prose, no drafts/ log — one rung below check/axiom
  evidence for the same landing, and this sheet had to
  price on trust-plus-against-interest-labelling. Rule:
  serialized main Lean slots log mutations (command,
  mutation, EXIT) to a drafts/ check log alongside
  check/axiom logs, however short.
- Guessed: full +0.25 LTS despite col1 non-binding and
  status-only mutation evidence (discounting would
  re-price a predicate that was met as specified);
  range held both ledgers with scored point moving
  (floor could arguably rise +0.25 LTS on retired
  down-clause — rejected: that tail was inside the
  packaging cap already flooring at 51).
- Rule: kept from rejudge3–21 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens/ceilings in-sentence, price the predicate not the
  token, overlapping down-clauses for one event never
  stack, clean runs don't retire restart risk, falsified
  anchors carried forward not retro-charged, censored
  losses quoted only as lower bounds with depth, template
  value paid once, ranged clauses carry their within-band
  discriminator, next-moves drafting ticks the slot-order
  table row by row. New: mutation clauses name binding
  mutations + expected failing theorems; mutation results
  get a drafts/ log, not status prose only.
