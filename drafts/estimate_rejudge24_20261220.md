# H2 estimate re-judge 24 — 2026-12-20 (swarm52 8/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge23_20261220.md` at **~83%
unconditional (78–87%) / ~56% LTS-submittable (51–60%)**,
scored ~83.25/~56.25. Two landings priced since:
(1) **δ_unit = 0 at every GRH-conditional curve** — φ
Legendre full rank at the ten curves not already done
(t9, t10, t11, t12, t14, t15, C19, t16, t17, t18; C13's
rank 13/13 predates rejudge23 and is not re-paid), each
`RESULT delta_unit <curve> rank=t dunit_hi=0
GRH_class=open slack=<honest>` + `EXIT:0` in
`drafts/delta_unit_legendre_<curve>_20261220.log`;
(2) **t8 basis-factor code audit PASS**
(`drafts/t8_basis_code_audit.md`): raw-dot reading holds,
c ≡ 19980 (mod 3¹⁰), shadows 49707/11880 rejected, no
re-export/hand-patch owed. **δ_class is still unbounded
at all eleven curves** — no GRH label moves on either
landing.

## Headline (judgement)

- **~85% unconditional** (range 79–88%), scored ~84.75 —
  **+1.5** on rejudge23.
- **~57% LTS-submittable** (range 52–61%), scored ~57.0 —
  **+0.75** on rejudge23.

Breakdown: δ_unit sweep **+1.25/+0.5**; t8 audit
**+0.25/+0.25**. Scored ledger vs the rejudge12 baseline
(82.5/55.0) now +2.25/+2.0. Range floors rise +1/+1
(a priced tail — δ_unit > slack killing the rank-bound
route at some curve — is retired everywhere, not just
narrowed); ceilings rise +1/+1 only, because the binding
caps below are untouched.

## 1. δ_unit = 0 everywhere: +1.25/+0.5, not more

What landed, exactly: φ rank = t, δ_unit^hi = 0, at
t9 (9/9, slack 2), t10 (10/10, 5), t11 (11/11, 4),
t12 (12/12, 2), t14 (14/14, 5), t15 (15/15, 7),
C19 (19/19, 9), t16 (16/16, 8), t17 (17/17, 7),
t18 (18/18, 4) — honest slack = threshold − kerDimUpper
throughout (t16/t17/C19 use the upper, not bare kerDim).
With C13 (13/13, slack 8, earlier) the φ queue in
`drafts/grh_removal_v2.md` §2 is now **complete**: at
every GRH-conditional curve δ = δ_class + 0, and the
remaining class budget is the full honest slack,
B = slack, everywhere. No curve came back B < 0 or
rank-deficient; the "rank < t is still a result" branch
never fired. Certificate `(p,h,bits)` rows are in the
logs (CERT_JSON), recomputable from g + unit coefficients,
pmax_used ≤ 31 against the pre-registered Pmax=2000.

Why +1.25 unconditional: cap 4 (GRH removal past t8) was
priced as a two-component defect at ~11 curves; one
component is now proved zero at all of them, in the
light lane, with self-verifying certificates. The
rank-bound close condition collapses from
δ_class^hi + δ_unit^hi ≤ slack (two unknowns, either
could bust a slack-2 budget at t9/t12) to the single
inequality δ_class^hi ≤ B with B known per curve. That
retires a whole failure mode — computed units missing a
square-class the φ rows would have caught — at zero
heavy-CAS cost, and it de-risks every downstream
δ_class design (GS arithmetic now targets a known budget
instead of a budget minus an unknown).

Why not more, ceilings in-sentence: **δ_class remains
unbounded at all eleven curves**; every RESULT line
itself says `GRH_class=open`. No curve's GRH label
moves, no cond2 row de-conditions, and the σ/Stoll route
still needs δ = 0 total or a per-field immunity proof —
slack absorption alone never closes σ
(`grh_removal_v2.md` §0). Even the rank-bound route is
only **provisional until computed-ambient injection
(bridge B1/B2a) is proved**, and its tightest budgets
are genuinely tight: B = 2 at t9 and t12, B = 4 at
t11/t18. Full φ rank was also the plausible outcome
(C13 precedent, units usually saturated), so part of
this was already in the 83.25 — paying it as a surprise
would double-count. LTS gets only +0.5: the φ
certificates still owe Lean transcription/packaging
volume before they can sit in a submission, and δ_class
evidence, when it comes, will owe the same.

Explicitly not credited: speed (seconds per curve, no
premium — light-lane cheapness was the design, already
priced); loader patches to `delta_unit_legendre.py`
(bookkeeping); any reading of δ_unit = 0 as "GRH
removed" at any curve (ceiling-drop, down-clause §3).

## 2. t8 basis audit PASS: +0.25/+0.25

`drafts/t8_basis_code_audit.md` discharges the blocking
audit gate pre-registered in `drafts/t8_exact_lift.md`
§5 (label L2): exporter code trace shows `basis_factor`
folded into `D0_log_row_mod` exactly once, `alpha_full`
already in ω-basis coordinates, pairing is the plain
dot, c ≡ 19980 (mod 3¹⁰) stands; 49707/11880 are
double-fold/inverse-fold artefacts. No re-export, no
hand-patch, exact-lift sheet stands as written.

Rejudge23 §3 priced the full t8 Coleman promotion
landing at +~0.5/+~0.5 and an audit defect at S1a/S1b at
−~0.25 (template risk). This audit is roughly half that
predicate's risk retired — the convention question that
could have invalidated the export is answered from code,
not inferred from the artefact — so +0.25/+0.25 now,
with the remaining +0.25/+0.25 still armed for the
promotion landing itself (steps 3–5, S1a/S1b/S1c
discharged with labels, serialized Lean EXIT:0, axioms
standard-only). Ceilings: audit discharges no promotion
gate by itself (its own header says so); t8 not closed,
not true-Ann; residual pins (Sage basis convention,
producer code version not git-verified) travel with any
quote. Not +0.5: paying the full promotion price for
the audit alone would leave the actual promotion —
the part LTS reviewers see — unpriced.

## 3. Caps (why not higher), binding order

1. **δ_class unbounded everywhere.** Now the sole GRH
   defect, but sole ≠ small: GS route is conditional on
   unproved 2-tower finiteness, budgets B = 2 at t9/t12
   leave almost no room, and no δ_class RESULT exists
   at any curve yet. This replaces the old two-component
   cap 4 and moves to the top of the GRH ledger.
2. **t9 rescue execution.** Known-blocked, priced,
   unexecuted (paircheck still owed; δ_unit = 0 does not
   touch the γ/paircheck gate).
3. **Cond2 rollout completion + veto + restart cadence.**
   t15 cap fork undecided, t16–t18 anchors stale-adverse
   (δ_unit = 0 at t15–t18 does not price their halving
   trees), silent deaths, veto.
4. **Cond1 hazard.** t16/t17 iso-replacement re-readings.
   Unchanged.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~57%, not ~85%. B1/B2/C1/C2 + S1*,
   Coleman promotion (t8 audit done, promotion owed),
   pronic/`curve_B` wiring, φ-certificate transcription,
   packaging volume all stand.

## 4. Next estimate moves (pre-registered)

Up: first δ_class^hi ≤ B RESULT at any curve (rank-bound
leaf, provisional B1/B2a named in-sentence) +~0.5, each
further curve +~0.25, tight-budget curves t9/t12 at the
top of that band; δ_class = 0 outright (quotient
certify or equivalent) at any curve +~0.75 (de-conditions
σ, not just rank-bound); t8 promotion landing with full
predicate **+0.25/+0.25** (remainder of the rejudge23
+0.5/+0.5, audit half paid §2); t15 fork resolved + diag
EXIT:0 finite Lmax verifier ok=1 (+~0.5, +~0.25 more
inside cap / Lmax ≤ forecast−500); veto lift (+~0.25);
restart-surviving launch proven (+~0.25); t16/t17 iso
discharge (+0.25 each); t9 pair-check B PASS (small),
D1 hit (+~2–3); B1/B2/C1/C2 any one discharged; next
bridge extension standalone +0/+0 unless last-curve
(+~0.25 LTS only). Down: δ_class^hi > B proved at t9 or
t12 (−~1 each; rank-bound dead there, σ needs δ = 0 or
immunity); GS tower-finiteness shown false/unprovable in
scope (−~1, kills the staffed δ_class route); t15
EXIT:4 again at N≥5190 or structural loss superlinear
(−~0.75); t15 fork undecided across further swarms
(−~0.25, armed); fourth main-held silent death (−~0.75);
veto lift deferred across further swarms (−~0.5);
t16/t17 cond1=0 on re-reading (−~2–3 each); t9
exhaustion (−~2–3); t8 promotion defect at S1a/S1b/S1c
(−~0.25, template risk); ceiling-drop in a downstream
quote (δ_unit = 0 → "GRH removed/unconditional", t8
audit → "t8 promoted/closed", B = slack quoted without
δ_class-open) corrected only after propagation
(−~0.25 LTS); next bridge extension check EXIT≠0, axiom
red flag, or named binding mutation EXIT:0
(−~0.5/−~0.75). Not moves: δ_unit = 0 quoted as GRH
removal; φ rows quoted without GRH_class=open; design/
pricing/ledger/status sheets; docs fold-in or commit of
already-landed work; partial trees quoted as progress.

## Friction footer

- Trouble: this brief ("delta_unit=0 all curves, t8
  basis audit PASS") carried the prior anchor correctly
  (rejudge23 ~83/56 — that rule worked, first write
  priced from the right baseline), but "all curves" was
  ambiguous: C13's δ_unit = 0 predated rejudge23, so
  paying "all eleven" would have double-counted one
  curve. Caught by checking RESULT timestamps/queue
  state before scoring; smallest fixing rule: estimate
  briefs state landings as "new since rejudge<N>: <list>"
  vs "cumulative: <list>" explicitly. Measure at
  rejudge25.
- Kept/working: pre-registered prices adjudicated both
  landings without intent reconstruction (t8 promotion
  +0.5/+0.5 split cleanly into audit/promotion halves;
  δ≤slack up-clause bounded the δ_unit credit below a
  full GRH-removal price). Keep splitting multi-step
  predicates into per-step prices at pre-registration.
- Guessed: +1.25/+0.5 for the δ_unit sweep (no
  pre-registered number existed for φ-complete alone;
  anchored between "one δ half at 11 curves" and "partly
  expected, δ_class untouched"); floors and ceilings
  both +1/+1.
- Rule: kept from rejudge3–23 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens/ceilings in-sentence, price the predicate not
  the token, overlapping down-clauses never stack, clean
  runs don't retire restart risk, censored losses quoted
  only as lower bounds, template value paid once, ranged
  clauses carry within-band discriminators, mutation
  clauses name binding mutations, estimate briefs state
  prior anchor + landing paths. New: briefs mark
  landings new-since-prior vs cumulative (above).
