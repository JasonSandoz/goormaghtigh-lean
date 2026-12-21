# H2 estimate re-judge 20 — 2026-12-20 (swarm47 8/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; no t11 prod logs read; nothing committed/pushed/
submitted. **Judgement estimate, not a result.** H2 remains
**open**. Prior: `drafts/estimate_rejudge19_20261220.md` at
**~82% unconditional (77–87%) / ~55% LTS-submittable
(49–60%)**, scored 82.25/54.75, whose §4 pre-registered
up/down tokens for t15 fork, t11 prod, veto, checkpointing,
iso, t9, δ≤slack, B1/B2/C1/C2, silent deaths — but **no L1
token at all**, even though L1 was the named next serial slot
after t15 (`drafts/lean_L1_after_t15.md`). Same taxonomy gap
rejudge19 owned for t15 EXIT:4, now on the up side. This
sheet prices the L1 landing since, by stated analogy, split
so each part can be audited. The swarm47 design/pricing
sheets landed alongside (t15 structural/worst-reps, bridge
t12/t14 gen design, t16–t18 reprice v2, t9 gamma v2, LTS
packaging v2, GRH removal v2, Coleman true-ann v2) are
**not** priced: pricing/design sheets themselves are not
moves (rejudge19 §4), and none carries a RESULT/EXIT row.

## Headline (judgement)

- **~82% unconditional** (range 77–87%), scored ~82.5.
- **~55% LTS-submittable** (range 50–60%), scored ~55.25.

Net **+~0.25/+~0.5** on 82.25/54.75 (§1 generator+emit+check
+0.25/+0.25; §2 axioms+mutations integrity 0/+0.25). LTS
floor +1, unconditional floor and both ceilings held: L1
retires an assembly/transcription left-tail mode that binds
submission more than truth, and touches none of the ceiling
caps (t9, cond2 rollout conditioning, GRH removal, theory,
Coleman). Scored ledger vs the rejudge12 baseline
(82.5/55.0) is now exactly even unconditional / +0.25 LTS:
the t15 EXIT:4 + restart charges (−1.25) are only partly
paid back by L1 (+0.25) — correctly, since L1 adds no new
mathematical row. That asymmetry is the point of the price.

## 1. L1 generator patch + emit + Lean check green: +~0.25/+~0.25

Landed (verified on disk by sha/grep/log-read for this note,
no Lean re-run): `drafts/h2_stoll_cond2_bridge.lean` sha256
`bfa2782d386a9eb171c285093629e5e46380a6987595397ef5d6460ea8a42f13`,
40 `^theorem` lines (26 → 40), generator
`drafts/gen_cond2_bridge.py` `ORDER = ["c7", "c13", "t6",
"t8", "t5", "c19", "t4"]`; `drafts/check_20261220_cond2_
bridge_t5c19.log` EXIT:0, elapsed 23s, sha in log = sha on
disk, Lean 4.34.1, import-free file class as pre-registered.
Status fold: `drafts/status_2217.md` swarm47 headline.
This is the combined t5 + C19 cond2 bridge extension whose
done-criteria were written before execution
(`drafts/lean_L1_after_t15.md` Stages 0–6: regression
byte-identical, counts 33/7, 33/7, 40/8, refusals exit=1,
existing C7/C13/t6/t8 blocks unchanged) and which had been
deferred as "not cheap" (t12 order-flip, status swarm41).

Why only +0.25 unconditional: the finite-layer content was
already CAS-verifier ok=1 for both curves (t5 prod v6
N=900, C19 prod v6 N=200, per the L1 sheet's pinned RESULTs);
Lean re-checking eliminates generator/transcription risk
and proves the emit template scales to a second kernel
shape (t5 s=2, C19 s=6 with iso completion), but mints no
new cond1/cond2 row, closes neither curve, and discharges
no label. Ceilings travel, stated in-sentence: **t5 zone
slice only** (y>2000, 4∣y, second kernel vector
UNIDENTIFIED, unconditional via certify, quadpair warning
carried); **C19 modulo GRH + ALGEBRAIC-B2a iso row,
kerDimUpper=7, never bare kerDim=6, never at C13 strength**;
cond2 PASS alone closes no curve and no slice; S1a/S1b/S1c
+ Coleman remain labelled. A whole new prod cond2 row was
worth ~+0.5 in the t12+t14 tranche (+1.0 combined); pricing
a Lean re-check of two existing rows above that would be
token-pricing. Template value for the coming t12/t14 bridge
extension is included in this +0.25, not charged again when
that extension lands (§4 prices it at less, accordingly).

## 2. Axiom + mutation integrity: 0/+~0.25 (LTS only)

`drafts/check_20261220_cond2_t5c19_axioms.log` EXIT:0:
30 theorems depend on no axioms, 10 `cond2_*`/
`cond2_*_excluded` depend on `[propext]` only — exactly the
pre-registered expectation, quoted as-is, never rounded to
"no axioms"; no `sorryAx`/`ofReduceBool`/`Classical.choice`/
`Quot.sound`. Mutations 4× EXIT:1 per status fold (sigmaCols
flip and qSet append, each curve) — the bridge theorems
actually bite on their data. This earns nothing
unconditional (integrity of an already-priced artifact is
not new mathematics) and +0.25 LTS: axiom profile +
mutation controls are submission-hygiene evidence an LTS
reviewer can check without trusting the generator, and
their passing first time retires the "bridge is vacuous/
sorry-backed" failure mode for all six curves now in it,
not just t5/C19.

Explicitly not credited/charged: 23s wall (no speed
premium, rejudge18/19 rule; t6t8 precedent was 10s, so if
anything this is unremarkable); the Lean slot surviving
without a silent death (clean runs don't retire restart
risk, rejudge14/16/17/18/19 rule — the −0.75 third-death
charge stands in full); Stage 7 docs — status sheet folded,
but STATUS/plan/OBLIGATIONS/agents fold-in for swarm13–47
is still owed per the status head, so L1 is Stage-6-complete
with Stage 7 partial; completing the fold-in earns no
separate tranche (already-assumed packaging work), and its
absence is not charged again here (already inside the
packaging cap). Nothing is committed: an uncommitted bridge
is priced as landed-on-disk only, and a future commit earns
0 (bookkeeping, not evidence).

## 3. Caps (why not higher), binding order

Unchanged in order from rejudge19 except cap 5 narrowed:

1. **t9 rescue execution.** Known-blocked, priced,
   unexecuted. L1 does not touch it (t9 not in bridge).
2. **Cond2 rollout completion + veto + restart cadence +
   conditioning.** Still binding by the widest margin: t15
   cap fork at N≥5190 undecided, t16–t18 anchors
   stale-adverse, hourly-scale silent deaths, t11 prod
   still ahead. L1 consumed one serial slot cleanly; it
   does not make the next CAS slot cheaper or safer.
3. **Cond1 hazard.** t16/t17 iso-replacement re-readings.
   Unchanged (C19's iso row in the bridge is the labelled
   B2a row, not a discharge of this hazard).
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. Unchanged: C19 enters the bridge GRH-labelled,
   which is the opposite of removal.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~55%, not ~82% — but assembly wiring
   for the finite layer is now partly retired (6 curves
   checked in Lean), leaving theory identification
   B1/B2/C1/C2 + S1*, Coleman true-annihilator promotion,
   pronic/curve_B wiring, and packaging volume as the
   residue. L1 shrinks this cap; it does not lift it.

## 4. Next estimate moves (pre-registered)

Carried from rejudge19 §4, unaltered unless noted. Up: t15
fork resolved + diag EXIT:0 finite Lmax verifier ok=1
(+~0.5; +~0.25 more if inside cap via worst-reps/structural
route or Lmax ≤ forecast−500); t11 prod EXIT:0 verifier PASS
under amended gate (+~0.75–1); veto lift taken (+~0.25);
checkpoint/resume or restart-surviving launch proven
(+~0.25, only this claws back restart charges, in part);
t16/t17 iso discharge (+0.25 each); t9 pair-check B PASS
(small), D1 hit (+~2–3); any δ≤slack GRH removal at t9+;
B1/B2/C1/C2 any one discharged. **New, L1-family:** t12/t14
bridge extension landing with the full L1 predicate (emit
counts as pre-registered, check EXIT:0 at recorded sha,
axioms ⊆ {propext}, mutations EXIT:1) **+~0.25 LTS only, 0
unconditional** — template value was already paid in §1, so
this is integrity/bookkeeping, not a second template
tranche; any further single-curve bridge extension +0/+0
(not a move) unless it is the last curve completing the
finite layer, which is +~0.25 LTS. Down: t15 EXIT:4 again at
N≥5190 or structural loss superlinear in depth (−~0.75);
t15 fork undecided across further swarms (−~0.25, armed
now); fourth main-held silent death (−~0.75); t14 attempt1
cause confirmed runtime restart (−~0.5, still armed); t11
prod EXIT:4 or split (−~1); veto lift deferred across
further swarms (−~0.5); t16/t17 cond1=0 on re-reading
(−~2–3 each); t9 exhaustion (−~2–3); δ>slack at t18 (−~1).
**New, L1-family:** bridge extension check EXIT≠0, axiom
red flag (`sorryAx`/`Classical.choice`/any axiom on
shape/ker/sigmaD0/enumeration), or a mutation EXIT:0
(−~0.5/−~0.75, and it retro-impeaches §2's integrity
tranche — charged then, not pre-charged now); ceiling-drop
in a downstream quote (t5 zone slice → "t5 closed", C19
GRH+iso kerDimUpper7 → bare C19) corrected only after
propagation (−~0.25 LTS, stated now so quote discipline is
priced, not free). Not moves: L1 quoted as t5/C19 closed or
C19 unconditional; 40-theorem count quoted without sha/
ceilings; design/pricing sheets; docs fold-in or commit of
already-landed work; t15 hidden loss 4024 quoted as Lmax;
partial trees quoted as progress.

## Friction footer

- Trouble: rejudge19 §4 repeated the exact failure its own
  friction footer diagnosed — it pre-registered tokens for
  CAS slots but not for L1, the named next serial slot, so
  this landing again prices by analogy instead of clause-
  fire. The queue-taxonomy rule was written for diag/prod
  outcomes and silently scoped to CAS; Lean/assembly slots
  have their own outcome taxonomy (emit counts / check EXIT
  / axiom profile / mutation EXIT / ceiling-drop) and were
  left out. Smallest fixing rule: §4 pre-registration covers
  **every** named next slot in the slot order, CAS or Lean,
  each with its full outcome taxonomy priced or marked
  "not a move". §4 above applies it to the t12/t14 bridge
  extension. Measure by whether the next landing of any
  kind prices by clause-fire.
- Trouble: status head still cites "Estimate ~82%/~55%
  (rejudge11) prices none of … L1-bridge" — three rejudges
  stale as a pointer (rejudge19 already priced t15, this
  sheet prices L1), because the status fold copies the
  estimate line forward instead of updating the pointer.
  Rule: status fold updates the estimate pointer to the
  latest rejudge number + what it does/doesn't price, in
  the same edit that folds a landing.
- Guessed: +0.25/+0.5 split (a reader pricing template
  value at full prod-row weight might say +0.5/+0.75,
  scored 82.75/55.5, unconditional headline flips to ~83%;
  a reader pricing Lean re-checks at zero unconditional
  would hold 82.25 and pay only LTS +0.5 — rejected here
  because generator risk for the s=6 iso curve was real and
  repeatedly deferred as not-cheap); LTS floor +1 with
  unconditional floor held; mutation evidence taken from
  the status fold (4× EXIT:1) without a dedicated mutation
  log on disk to grep — if those controls were not run as
  pre-registered, §2's +0.25 LTS is the part to claw back.
- Rule: kept from rejudge3–19 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens/ceilings in-sentence, price the predicate not the
  token, overlapping down-clauses for one event never
  stack, clean runs don't retire restart risk, falsified
  anchors carried forward not retro-charged, censored
  losses quoted only as lower bounds with depth. New:
  pre-register every named next slot (CAS **and** Lean)
  with its outcome taxonomy; template value for a
  generator/bridge is paid once, at first extension, and
  later extensions price at integrity-only rates stated in
  advance; status fold updates the estimate pointer in the
  same edit as the landing it folds.
