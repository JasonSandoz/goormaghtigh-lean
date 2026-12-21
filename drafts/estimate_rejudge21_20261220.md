# H2 estimate re-judge 21 — 2026-12-20 (swarm48 8/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; no generator/bridge work; nothing committed/pushed/
submitted. **Judgement estimate, not a result.** H2 remains
**open**. Prior: `drafts/estimate_rejudge20_20261220.md` at
**~82% unconditional (77–87%) / ~55% LTS-submittable
(50–60%)**, scored ~82.5/~55.25, whose §4 pre-registered:
"t11 prod EXIT:0 verifier PASS under amended gate
(+~0.75–1)"; down "t11 prod EXIT:4 or split (−~1)". This
sheet prices the one landing since: **t11 prod landed clean,
exactly on the pre-registered predicate** — the first
clause-fire (not analogy) for a CAS slot since rejudge18.
Sheets landed alongside since (bridge t12/t14 queue-exact,
cond2 rows v6, next-slots-after-L1) are design/ledger sheets
with no RESULT/EXIT row and are **not** priced (rejudge19/20
rule: pricing/design sheets are not moves).

## Headline (judgement)

- **~83% unconditional** (range 78–87%), scored ~83.25.
- **~56% LTS-submittable** (range 51–60%), scored ~56.0.

Net **+~0.75/+~0.75** on 82.5/55.25, single priced part
(§1): the bottom of the pre-registered +0.75–1 band, both
ledgers. Floors +1/+1 (the −1 t11-failure branch is retired
unfired, so the left tail that branch fed is gone); ceilings
held (t11 touches none of t9, GRH removal, theory, Coleman,
t15 fork). Scored ledger vs the rejudge12 baseline
(82.5/55.0) is now +0.75/+1.0: t11 prod more than repays
the t15 EXIT:4 + restart charges (−1.25) that L1 (+0.25)
only partly offset — the first net-positive scored position
since rejudge18, bought with a diag-to-prod conversion, not
new mathematics, which is exactly why it prices at the band
floor and not above it.

## 1. t11 prod landing: pre-registered clause fires, +~0.75/+~0.75

Landed (log-read for this note, no CAS re-run):
`drafts/halving_t11_prod_v7_n4030_20261220.log`, START
14:38:24Z, N=4030/4040, cap1800/gp-timeout600, memGate=PASS
(avail 1843Mi), amended loss gate in header
(`loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-
minprec>=52-Yequal`, queue `drafts/t11_prod_queue_v2.md`):

```
RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4 |Y|=4 N=4030/4040 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
LOSSCHECK per_depth={0: 259, 1: 2153, 2: 3377, 3: 3918, 4: 3957} Lmax=3957 cert_nodes=30 cert_min=90
REPRO depth=4/4 Y_equal=True acceptance={... 'overall': True} excluded=[]
RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

(export `drafts/stoll_q_t11_export.json` sha256
`e0eef35bcf5a4972cfcc9a1d22f426901f78cd44f5009f34dc1a931684314bde`;
verifier log `drafts/stoll_q_t11_prod_v7_verify_20261220.log`.)
Every element of the queue §4 acceptance predicate holds as
written: RESULT verbatim, EXIT:0, Y/depth identical to diag,
acceptance all-True, excluded=[], verifier ok=1 in its own
log. Loss numbers corroborate the benign-tolerance mechanism
rather than merely passing it: Lmax_prod=3957 vs diag 3958,
Δ=−1, inside the pre-registered expected shift [−10,0] and
identical in signature to t14's Δ=−1; cert_min=90 vs
predicted ≈89, gate ≥52; worst consumed min_abs_prec 83 ≥
T=52. No predicate-not-token judgement call needed.

Why the band floor (+0.75) and not +1: everything that would
justify the top of the band was already known when the band
was written and has not improved — diag v7 N=4200 already
landed cond2=1 verifier ok=1, so prod is a diag-to-prod
conversion / claim-hygiene rung (queue v2 §0: "skipping prod
outright remains legitimate"), s=4 not s≥6 (t14's conversion
priced +0.5; t11's larger band presumably prices retiring
the last diag-only Branch-A row below t12, and that is paid
here, not exceeded), and no finite-Lean row exists yet for
t11. A clean gate passage earns the full clause; it does
not earn a premium over it. Ceilings travel, in-sentence:
**GRH-conditional** (`GRH=1`, certify EXIT:124 @900s on
record), Stage-1/halving not true-Ann, isoUsed=0, halve
acceptance driver-trust (cert witnesses unexported),
constancy mod4, reps 4,8,…,32. Quotable wording is the
queue §4 sentence and nothing stronger: never "t11/Branch
A/H2 closed"; GRH removal, Coleman true-Ann assembly,
theory-bridge fields, and Lean instantiation remain
separate gates. Cond2 PASS alone closes no curve.

Explicitly not credited/charged: ~7 min wall (no speed
premium, rejudge18/19/20 rule); the slot surviving without
a silent death (clean runs don't retire restart risk — the
−0.75 third-death charge and armed fourth-death clause
stand in full); docs fold-in (STATUS/plan/OBLIGATIONS/
README/agents + cond2 queue Gate-T11 line owed per queue §4;
completing it earns no tranche, its absence is already
inside the packaging cap); commit of the landed logs (0,
bookkeeping). The verifier's scope honesty is carried:
ok=1 checks claim shape, not halving arithmetic; it is not
independent cert checking, and no part of +0.75 rests on
treating it as such.

## 2. Caps (why not higher), binding order

Unchanged in order from rejudge20 except cap 2 narrowed:

1. **t9 rescue execution.** Known-blocked, priced,
   unexecuted. t11 does not touch it.
2. **Cond2 rollout completion + veto + restart cadence +
   conditioning.** Still binding by the widest margin, but
   one named slot shorter: t11 prod is done; what remains
   is the t15 cap fork at N≥5190 undecided, t16–t18 anchors
   stale-adverse, hourly-scale silent deaths, veto. A clean
   t11 slot does not make the t15/t16–t18 slots cheaper or
   safer — if anything it confirms the lane only at sizes
   that already fit cap.
3. **Cond1 hazard.** t16/t17 iso-replacement re-readings.
   Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. Unchanged: t11 enters the prod ledger
   GRH-labelled, which is the opposite of removal; the
   GRH-conditional prod count growing is volume, not
   progress on this cap.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~56%, not ~83%. t11 adds a CAS prod row
   owed a finite-Lean row and a docs fold-in; it shrinks no
   part of B1/B2/C1/C2 + S1*, Coleman promotion, pronic/
   curve_B wiring, or packaging volume.

## 3. Next estimate moves (pre-registered)

Carried from rejudge20 §4 with the t11 clauses retired
(up fired §1; down −1 retired unfired), plus tokens for
every named next slot per rejudge20's own fixing rule —
including slot 3, which rejudge20 §4 again omitted.
Up: t15 fork resolved + diag EXIT:0 finite Lmax verifier
ok=1 (+~0.5; +~0.25 more if inside cap via worst-reps/
structural route or Lmax ≤ forecast−500); veto lift taken
(+~0.25); checkpoint/resume or restart-surviving launch
proven (+~0.25, only this claws back restart charges, in
part); t16/t17 iso discharge (+0.25 each); t9 pair-check B
PASS (small), D1 hit (+~2–3); any δ≤slack GRH removal at
t9+; B1/B2/C1/C2 any one discharged. Lean/assembly slots:
t12/t14 bridge extension with full L1 predicate (emit
counts 54/10 as pre-registered, check EXIT:0 at recorded
sha, axioms ⊆ {propext}, mutations EXIT:1) **+~0.25 LTS
only, 0 unconditional** (rejudge20 §4, unchanged; folding
a t11 section into that slot — against next-slots §2(c) —
earns no extra tranche, and a standalone t11 bridge
extension is +0/+0, not a move, unless it is the last curve
completing the finite layer, +~0.25 LTS); **new:** t8
Coleman promotion landing with its full predicate (steps
1–5 written with labels, S1a/S1b/S1c discharged not
sloganed, serialized Lean instantiation EXIT:0, axioms
standard-only) **+~0.5/+~0.5** — first true-Ann-on-slice
template, unconditional curve, but one slice of one curve;
desk work alone, or promotion quoted without the S1 labels,
is not a move. Down: t15 EXIT:4 again at N≥5190 or
structural loss superlinear in depth (−~0.75); t15 fork
undecided across further swarms (−~0.25, armed); fourth
main-held silent death (−~0.75); t14 attempt1 cause
confirmed runtime restart (−~0.5, still armed); veto lift
deferred across further swarms (−~0.5); t16/t17 cond1=0 on
re-reading (−~2–3 each); t9 exhaustion (−~2–3); δ>slack at
t18 (−~1); bridge extension check EXIT≠0, axiom red flag,
or mutation EXIT:0 (−~0.5/−~0.75, retro-impeaches rejudge20
§2); t8 promotion audit defect at S1a/S1b (−~0.25, and it
prices the template risk for t6/C7-class promotions, not
just t8); ceiling-drop in a downstream quote (t11 prod
GRH/Stage-1 → "t11 closed", t5 zone slice → "t5 closed",
C19 GRH+iso kerDimUpper7 → bare C19) corrected only after
propagation (−~0.25 LTS). Not moves: t11 quoted as closed
or unconditional; Lmax=3957 quoted without diag 3958/GRH/
Stage-1 labels; design/pricing/ledger sheets; docs fold-in
or commit of already-landed work; t15 hidden loss 4024
quoted as Lmax; partial trees quoted as progress.

## Friction footer

- Trouble: the +0.75–1 t11 band was carried verbatim
  through rejudge18/19/20 without a stated within-band
  discriminator, so this sheet had to invent one post hoc
  (clean gate = full clause, band floor because diag
  pre-existed / s=4 / no Lean row). A reader pricing the
  clean Δ=−1, cert_min-on-prediction landing at the band
  top would score 83.5/56.25. Smallest fixing rule: a
  ranged pre-registration states what selects within the
  range (e.g. "floor if diag already landed, top only if
  prod also mints the Lean row") in the same clause.
  Measure by whether the next ranged clause fires without
  a post-hoc discriminator.
- Trouble: rejudge20 §4 applied its own "every named next
  slot" rule to the t12/t14 bridge but still omitted slot
  3 (t8 promotion) from `next_slots_after_L1.md` — the
  taxonomy gap recurs one slot later each time, because
  §4 is written from the previous §4, not from the slot
  order. Rule: §3/§4 drafting starts by listing the slot
  order table and ticking each row priced-or-not-a-move;
  §3 above does this (t11 retired, bridge, t8, t15).
- Guessed: +0.75 both ledgers (LTS could arguably take
  +1 as the prod rung is the quotable/submittable form —
  rejected: LTS ceiling caps are theory/Coleman/packaging,
  untouched, and symmetric pricing is the ledger's prod-
  conversion precedent, t14 +0.5/+0.5); floors +1/+1 with
  ceilings held; t8 promotion token +0.5/+0.5 set by
  analogy to a prod conversion, no prior clause to fire.
- Rule: kept from rejudge3–20 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens/ceilings in-sentence, price the predicate not the
  token, overlapping down-clauses for one event never
  stack, clean runs don't retire restart risk, falsified
  anchors carried forward not retro-charged, censored
  losses quoted only as lower bounds with depth, template
  value paid once. New: ranged clauses carry their
  within-band discriminator; next-moves drafting ticks
  the slot-order table row by row.
