# H2 estimate re-judge 23 — 2026-12-20 (swarm51 8/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge22_20261220.md` at **~83%
unconditional (78–87%) / ~56% LTS-submittable (51–60%)**,
scored ~83.25/~56.25, whose §3 pre-registered for exactly
this landing: "t10/t11 bridge extension standalone **+0/+0,
not a move** (fixed token carried; template value already
paid at bridge54), unless it is the last curve completing
the finite layer (+~0.25 LTS only)"; down-clause: "bridge
extension check EXIT≠0, axiom red flag, or mutation EXIT:0"
(carried from rejudge21 §3 via rejudge22 §3 ceiling-drop /
predicate language). This sheet prices the one landing
since: **bridge68 landed, predicate met as written, not
last-curve, so the pre-registered +0/+0 fires (§1)**.
Sheets/logs landed alongside are not priced here unless
they carry a new RESULT/EXIT row on a priced gate
(rejudge19–22 rule); this brief was bridge68 only.

## Headline (judgement)

- **~83% unconditional** (range 78–87%), scored ~83.25 —
  **unchanged**.
- **~56% LTS-submittable** (range 51–60%), scored ~56.25 —
  **unchanged**.

Net **+0/+0** on 83.25/56.25. This is not "no progress":
it is the pre-registered price. Template/generator value
was paid at bridge54 (rejudge22 §1, +0/+0.25); paying it
again per curve would double-count. Range held both
ledgers: bridge68 retires no priced tail (t9, t15 fork,
GRH removal, theory B1/B2/C1/C2, Coleman all untouched),
so neither floor nor ceiling moves. Scored ledger vs the
rejudge12 baseline (82.5/55.0) stays +0.75/+1.25.

## 1. bridge68 landing: pre-registered +0/+0 fires

Landed (log/header-read for this note, no Lean re-run):
`drafts/h2_stoll_cond2_bridge.lean`, 10 curves
C7/C13/t6/t8/t5/C19/t12/t14/t10/t11, sha256
`dd0514a37d3a5d298cbc262c327f9880454ee4c270c5ac0c1cfda8675c5cb4dd`
(check log `drafts/check_20261220_cond2_bridge_t10t11.log`,
2026-12-20T14:57:16Z, Lean 4.34.1, same sha, `EXIT:0`,
elapsed 35s). Predicate audit, element by element:

- **Emit counts 68/12:** 68 `^theorem` lines in the bridge
  file (author grep this turn); header enumerates 12
  generator warnings (10 prior + 2 RREF-span warnings for
  t10/t11, no grh=null warnings — both GRH=true in frozen
  inputs, t10 N=[1340,1350] s=2, t11 N=[4030,4040] s=4,
  certify 0/0 each). Matches queue
  `drafts/bridge_t10t11_queue_exact.md` combined target
  (68 theorems, warnings=12, order C7 C13 t6 t8 t5 C19
  t12 t14 t10 t11) — not a stale 54/10 baseline.
- **Check EXIT:0 at recorded sha:** yes, above; sha in
  check log = sha in axiom log.
- **Axioms ⊆ {propext}:** axiom log
  `drafts/check_20261220_cond2_t10t11_axioms.log`, 68
  entries, EXIT:0, 29s: 50 depend on no axioms, 18 on
  `[propext]` only (cond2/excluded for the nine
  non-vacuous curves); t10/t11 shape/cond1/ker/sigmaD0/
  enumeration none, `cond2_t10{,_excluded}` and
  `cond2_t11{,_excluded}` propext-only. No sorryAx /
  ofReduceBool / Classical.choice / Quot.sound.
- **Mutations EXIT:1, binding, named in advance, logged:**
  check-log header pre-registers "t10 sigmaCols10 col1
  flip (selected, d0Coords=[1,1]) expect sigmaD0_t10_eq
  fail; t11 qSet11 append sigmaCols11 col1 expect
  cond2_t11 fail" — exactly the rejudge22 friction rule
  (name binding mutations + expected failing theorems).
  Mutation log `drafts/check_20261220_cond2_t10t11_mutations.log`
  records both `MUT_EXIT 1` with `decide`-failure errors —
  exactly the rejudge22 second friction rule (mutation
  results get a drafts/ log, not status prose only). Both
  rules satisfied on first use; no extra credit — meeting
  the evidence standard is the predicate, not a bonus.
  Down-clause (check EXIT≠0 / axiom red flag / binding
  mutation EXIT:0) does not fire.
- **Not last-curve:** finite layer still owes later curves
  (t15–t18 anchors/fork unresolved, per rejudge22 caps),
  so the "+~0.25 LTS only if last curve" branch does not
  fire. Standalone token +0/+0 stands.

Why no more: finite-layer transcription of two
already-landed, already-priced CAS prod rows (t10 prod
N=1340/1350 benign-loss-shift precedent; t11 prod
benign-tolerance, Lmax=3957) into Lean shape/cond1/ker/
σ(D0)/cond2/enumeration theorems (7 each). It proves no
new mathematics: ceilings travel in-sentence — **GRH-
conditional both curves** (GRH=true, certify 0/0, GRH
removal still owed; header pending gates 8/9 say so),
Stage-1/halving not true-Ann, S1a/S1b/S1c + Coleman
shape/vanishes labelled, `curve_B` unchanged, C13 rows
in the same file still not certificate-grade (gate 2),
t5 zone slice / C19 GRH+iso kerDimUpper=7 ceilings
untouched. Never "t10/t11 closed"; cond2 finite layer
closes no curve. s=2/s=4 are inside the s=7/s=6 envelope
already paid at bridge54, so no new template evidence.

Explicitly not credited/charged: 35s check wall (no speed
premium); mutation-log hygiene (predicate, above); any
status/docs fold-in or commit of landed files (0,
bookkeeping; packaging cap already charged).

## 2. Caps (why not higher), binding order

Unchanged from rejudge22, cap 5 narrowed by one sub-item:

1. **t9 rescue execution.** Known-blocked, priced,
   unexecuted. Bridge68 does not touch it.
2. **Cond2 rollout completion + veto + restart cadence +
   conditioning.** t15 cap fork at N≥5190 undecided,
   t16–t18 anchors stale-adverse, silent deaths, veto.
   A Lean-side landing does not make CAS slots cheaper
   or safer.
3. **Cond1 hazard.** t16/t17 iso-replacement re-readings.
   Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. Unchanged — bridge68 transcribes two more
   GRH-conditional rows into Lean; volume, not removal.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~56%, not ~83%. Narrowed only in the
   finite-layer sub-item: t10/t11 finite rows now done
   alongside t12/t14; remaining finite rows (last-curve
   +~0.25 LTS token still armed), B1/B2/C1/C2 + S1*,
   Coleman promotion, pronic/`curve_B` wiring, and
   packaging volume all stand.

## 3. Next estimate moves (pre-registered)

Carried from rejudge22 §3 with the bridge68 clauses
retired (up +0/+0 fired §1; last-curve branch and
down-clause retired unfired for this landing, re-armed
for the next bridge extension), slot-order ticked row by
row (rejudge21 rule): t15, veto, restart, t16/t17, t9,
GRH, theory, bridge-finite, t8 promotion — each priced
or not-a-move below.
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
EXIT:0, axioms standard-only) **+~0.5/+~0.5**; next
bridge extension standalone **+0/+0, not a move**, unless
it is the last curve completing the finite layer
(+~0.25 LTS only). Down: t15 EXIT:4 again at N≥5190 or
structural loss superlinear in depth (−~0.75); t15 fork
undecided across further swarms (−~0.25, armed); fourth
main-held silent death (−~0.75); t14 attempt1 cause
confirmed runtime restart (−~0.5, still armed); veto lift
deferred across further swarms (−~0.5); t16/t17 cond1=0
on re-reading (−~2–3 each); t9 exhaustion (−~2–3);
δ>slack at t18 (−~1); t8 promotion audit defect at
S1a/S1b (−~0.25, prices template risk, not just t8);
ceiling-drop in a downstream quote (bridge68 →
"t10/t11 closed/unconditional", bare "mutations EXIT:1"
without binding labels, t11 prod GRH/Stage-1 → "t11
closed", C19 GRH+iso kerDimUpper7 → bare C19) corrected
only after propagation (−~0.25 LTS); next bridge
extension check EXIT≠0, axiom red flag, or named binding
mutation EXIT:0 (−~0.5/−~0.75, retro-impeaches the
finite layer). Not moves: bridge68 quoted as closure/
GRH-removal; 68/12 quoted without GRH/S1/Coleman labels;
design/pricing/ledger/status sheets; docs fold-in or
commit of already-landed work; t15 hidden loss 4024
quoted as Lmax; partial trees quoted as progress.

## Friction footer

- Trouble: this brief ("price bridge68 judgement") named
  no artefact paths and no prior anchor; the first write
  of this file (WRITE FIRST) priced from the stale
  2026-12-19 memory anchor (~68%/~38%) before the author
  read rejudge22 (83.25/56.25) and the bridge68 logs, and
  had to be rewritten wholesale. Smallest fixing rule:
  estimate briefs carry "prior: drafts/estimate_rejudge<N>
  scored X/Y; landing: <log paths>" in the brief itself —
  one line, prevents a confidently wrong first draft that
  could have been integrated if the slot had timed out
  after WRITE FIRST. Measure by whether rejudge24's first
  write already cites the right anchor.
- Kept/working: rejudge22's two new rules both fired
  cleanly at bridge68 (binding mutations named with
  expected failing theorems in the check-log header;
  mutation results in a drafts/ log). Keep both; the
  clause adjudicated itself this time, no intent
  reconstruction needed.
- Guessed: +0/+0 exactly, no hygiene bonus for the
  mutation log and no floor rise for the retired
  down-clause (same reasoning as rejudge22: that tail was
  inside caps already flooring at 78/51); range held.
- Rule: kept from rejudge3–22 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens/ceilings in-sentence, price the predicate not the
  token, overlapping down-clauses for one event never
  stack, clean runs don't retire restart risk, falsified
  anchors carried forward not retro-charged, censored
  losses quoted only as lower bounds with depth, template
  value paid once, ranged clauses carry their within-band
  discriminator, next-moves drafting ticks the slot-order
  table row by row, mutation clauses name binding
  mutations + expected failing theorems, mutation results
  get a drafts/ log. New: estimate briefs state prior
  anchor + landing log paths (above).
