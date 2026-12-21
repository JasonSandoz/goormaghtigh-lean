# H2 estimate re-judge 29 — 2026-12-20 (swarm66 1/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge28_20261220.md` at **~83%
unconditional (76–88%) / ~56% LTS-submittable (50–61%)**,
scored ~83.25/~56.25. That 83/56 is treated here as a
**ceiling to score honestly against**, not a floor to
defend: nothing below re-earns it.

## New since rejudge28

1. **Adjudication landed, stronger than the flag priced.**
   `drafts/gs_sign_adjudication.md`, folded in
   `drafts/route_a_death_consequences.md` (swarm65 1/10):
   Route A (u0-line candidate) shave s = 0 is forced at
   **every t, both parities, both branches** — not odd-t
   only. P2 principal ((a_t) = P2, N(a_t) = (−1)^t·2) plus
   the two product-formula pairings (α, −1) and (α, a_t)
   make (i) square ideal + (iii) coord_{P2}(α) = u0
   inconsistent for any α ∈ K×. Corollaries: G2 membership
   predetermined unsolvable everywhere; a "solvable" or
   "sign < 0" outcome at any t is a defect signal, never a
   narrow datum (r1 = 1 ⇒ Cl⁺ = Cl, narrow label vacuous);
   C13 Slot GS and the C19 mirror — the only two shave-1
   slots — are killed as δ slots; t15 (0,2) and t16 (1,1)
   combos dead with it; no even-t escape exists. (★) itself
   is **not** disproved; the only paying candidate line is
   coord = 0, α > 0, which is class-group information of
   exactly the kind δ_class measures.
2. **Alternatives ranked, none yet paying.**
   `drafts/delta_class_alternatives_after_routeA.md`
   (swarm65 10/10) ranks: R1 literature pack (relation
   shave c ≥ 2 at C13 only — c-alone arithmetic pays
   nowhere else with a known mechanism; C19 c ≥ 4 already
   recorded dead, c ≥ 5 is a new theorem, not a search);
   R2 Slot V per field with coord-0 contingency
   pre-registered (light CAS, serial, cap 300 s each;
   contingency of Slot V, not a staffed expectation; s ≤ 2
   conceivable only at C13/C19/t16/t15 and only if ker V is
   unexpectedly large); R3 cond1/cond2 immunity (theory,
   bypasses δ_class for the σ route; δ_class ≤ B only ever
   closes the rank-bound leaf, σ needs δ = 0 total or
   immunity); R4 certify, Jason-gated priced menu, no
   silent cap extension (measured cliff: full certify
   success ≤ log10|d_K| 25.9 at t8; t9 EXIT:124 already);
   R5 re-derivation candidates (paper kills unless
   arithmetic shown); R6 fallback GRH-conditional H2,
   labelled (Jason decision). Every GS-derived number in
   that sheet is conditional on unproved 2-tower finiteness
   and must carry that hypothesis in the same sentence; GS
   trades GRH for a named hypothesis, it does not remove
   the GRH label. δ_class still unbounded at all eleven
   GRH-conditional curves; δ_unit^hi = 0 stands, so the
   per-field close is exactly δ_class^hi ≤ B, B = 2 at
   t9/t12, zero headroom beyond B.
3. **φ split edit landed, unrun.** `drafts/gen_phi_bridge.py`
   now carries the per-row split (per-row `row_ok_i`
   theorems, `rows_ok` assembled by rewriting, no `decide`
   over `certRows.all`, asserted in `check_emitted_text`),
   per `drafts/phi_lean_oom_redesign.md` §2/§6. No new φ
   check log postdates the OOM log
   (`drafts/check_20261220_phi_t10_bridge.log`, EXIT:-9,
   peak ~5.7 GiB): **zero checked bytes still**,
   emitted ≠ checked ≠ submittable, unchanged. The edit is
   real but unexercised; it decides nothing about peak RSS,
   the deg-17 row, or correctness.

No δ_class bound landed; no GRH label moves; no new
RESULT of any kind since rejudge28. Items 1–2 are paper
adjudication/planning; item 3 is an unrun generator edit.

## Headline (judgement)

- **~82% unconditional** (range 74–88%), scored ~82.5 —
  **−0.75 scored** on rejudge28, below the 83 ceiling.
- **~56% LTS-submittable** (range 48–61%), scored ~55.75 —
  **−0.5 scored**, at/below the 56 ceiling (headline rounds
  to 56; the scored number is what moved, and it moved
  down).

Breakdown: Route A death confirmed with no paying
replacement line **−0.5/−0.25** (rejudge28 §5/§7
pre-registered clause, at its stated price); death stronger
than priced — every t, t16 (1,1) upside extinguished
**−0.25/−0.25**; alternatives ranked **+0/0** (menu, not
mechanism — see §2); φ split edit landed unrun **+0/0**
(writer-slot uncertainty retired, zero checked bytes —
see §3). Range low ends drop 76→74 / 50→48: the front of
the δ_class queue is now a literature pack plus a
contingency, so the downside tail (R1 fails, ker V small,
certify cliff holds, R6 fallback) is nearer and better
defined; the top does not move because no mathematics got
worse — s = 0 was always true, and (★)/coord-0/immunity/
certify paths were already in the 88. Scored ledger vs the
rejudge12 baseline (82.5/55.0) is now +0.0/+0.75: the
unconditional gains since rejudge12 are fully given back
on paper; what remains above baseline is LTS-side
packaging progress only. Saying "unchanged at 83/56"
would be defending the ceiling, not scoring against it.

## 1. Route A death, confirmed and stronger: −0.75/−0.25

Rejudge28 §5 charged −0.75/−0.25 for the *flag* and
pre-registered −~0.5 further if adjudication confirms
Route A dead a priori with no replacement line, +~0.5
refund if it finds a paying line. The adjudication is the
first branch, in stronger form. Pay the −0.5 at par
(unconditional; LTS −0.25 by the same GRH-critical-path
split as rejudge28 §5 — GRH removal is the LTS bottleneck
and its two shave-1 slots just died).

The extra −0.25/−0.25 is for scope beyond what was priced:
rejudge28 priced two queue heads (C13, C19, odd t). The
adjudication also kills every even-t u0 slot and with it
the t16 (1,1) combo, which rejudge28 §7 carried as a
+~0.5 future clause, and t15 (0,2). Extinguishing a named
upside clause is a real, if second-order, loss — it
removes a path that was staffed in planning, not merely a
hypothetical. Not more: t9/t11/t12/t18 GS was already dead
or combo-only (rows change label, not staffing), certified
fields t5/t6/C7/t8 are untouched as results (δ = 0 by
certify, not by shaving; C7 retry3 u0 ∉ span is now
consistency, not evidence, and was never priced as more),
and no δ_class^hi > B or cond1 = 0 has been proved
anywhere. What died is a witness-exhibition route, not
(★), not δ_class ≤ B itself.

## 2. Alternatives ranked: +0/0, and why that is not harsh

The alternatives sheet is good work and it earns its keep
by *preventing* a larger charge: without it, "Route A dead,
no replacement" would arguably price below the
pre-registered −0.5, because the queue would be undefined.
With it, the next steps are named, costed, and mostly
parallel/paper. But a ranked menu is not a mechanism:

- R1 pays only at C13 (c ≥ 2) and only if the Shafarevich
  refinement arithmetic survives exact-statement checking;
  it is a half-day paper check whose failure mode is
  "correction terms eat the shave," and even success is
  conditional on unproved 2-tower finiteness in the same
  sentence.
- R2's coord-0 line is explicitly a contingency: it needs
  ker V unexpectedly large, which no current datum
  suggests; Slot V itself (S-unit identification) is still
  owed per field before δ halves can be summed.
- R3 immunity is theory that was already the σ-route
  requirement before Route A died; re-ranking it does not
  advance it.
- R4 certify is Jason-gated with a measured cliff and
  standing EXIT:124s; pricing it up now would be pricing
  Jason's unmade decision.
- R5 expected outcome is recorded kills. R6 is a labelled
  fallback, i.e. the downside tail made explicit — useful
  honesty, negative expected value if reached.

So +0, with the credit taken as downside containment
(range low ends fall only 2, not more). First paying
alternative re-arms credit at the pre-registered prices in
§5 below; until then, δ_class remains unbounded everywhere
and any sheet quoting a GS number without the finiteness
hypothesis in-sentence is a ceiling-drop offence, not a
result.

## 3. φ split edit landed, unrun: +0/0

What changed: the redesign stopped being a design sheet.
The generator edit exists in `drafts/gen_phi_bridge.py`
(per-row theorems, assembly by rewriting, forbidden-token
scan intact). That retires the writer slot and the
"will the split be implementable as specified" question,
which is why this is not negative.

Why not positive: rejudge28 §4 revoked the emit credit on
EXIT:-9 and pre-registered re-arming only on "φ split file
Lean EXIT:0 + axioms clean + binding mutations rejected,
peak measured <2 GiB, +0.5/+0.5." None of that predicate
has occurred; there is no new check log, no peak
measurement, no mutation run, and the ≥2 GiB launch gate
from the redesign is untested against the split file. The
whole-structure `decide +kernel` defect class is addressed
in code but not yet shown fixed in behaviour — the deg-17
row alone could still exceed budget, which is exactly
rejudge28 §7's −~0.5 down-clause, still armed. Pricing an
unrun edit at +0.25 would repeat the emit-credit mistake
rejudge28 just corrected. LTS +0 for the same reason: no
quotable φ bytes toward submittable until a split file
checks with measured peak.

## 4. Caps (why not higher), binding order

1. **δ_class unbounded everywhere; Route A dead at every
   t.** Sole GRH defect. Front of queue is now R1 (C13
   c ≥ 2 literature) + R2 contingency + R3 immunity theory;
   certify Jason-gated behind a measured cliff; finiteness
   hypothesis permanent-on-current-knowledge for any GS
   number; B = 2 at t9/t12; still no δ_class RESULT
   anywhere. This cap alone forbids returning to 83 until
   something in §5 pays.
2. **φ transcription unchecked.** Split edit landed, zero
   checked bytes; serialized check + axioms + binding
   mutations + measured peak owed before any φ credit
   re-arms.
3. **t9 rescue execution.** Unchanged (paircheck owed;
   cond1 = 0 defect stands, t9 accounting flag stands).
4. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision (worst-reps diag vs full N, cap
   2700–3600 s).
5. **Cond1 hazard (t16/t17 iso).** Unchanged — and note
   t16 has now lost its (1,1) δ upside (§1), so a cond1
   failure there would land on a field with one fewer
   rescue path.
6. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest. B1/B2/C1/C2 + S1*, t8 promotion owed
   (+0.25/+0.25 armed), C19 ortho re-export owed.

## 5. Next estimate moves (pre-registered)

Up: R1 literature pack confirms c ≥ 2 at C13 with exact
statement + correction terms recomputed (bound conditional
on unproved 2-tower finiteness, hypothesis in-sentence)
**+~0.5** — this is the replacement-line refund, paid only
on the arithmetic, not on the reading list; R2 coord-0
witness exhibited at any field (ker V large + Legendre −1
at odd 𝔭 ∈ S_K) **+~0.5**, each further curve
δ_class^hi ≤ B +~0.25; δ_class = 0 outright (certify-class,
Jason-approved caps) +~0.75; R3 immunity discharged at any
field +~0.5; φ split file Lean EXIT:0 + axioms clean +
binding mutations rejected, peak measured <2 GiB
**+0.5/+0.5** (re-arms rejudge28 §4 in full, LTS included
only then); t8 promotion **+0.25/+0.25**; t15 fork resolved
+ diag verifier ok=1 (+~0.5); B1/B2/C1/C2 any one
discharged; t9 D1 hit (+~2–3). Deleted clause: t16 (1,1)
both halves +~0.5 — dead with Route A, do not re-arm under
a new name without new mathematics.
Down: R1 arithmetic fails (c < 2 after correction terms)
**−~0.5** (last named C13 mechanism gone; queue becomes
contingency + gated certify + fallback); Slot V ker V small
at C13/C19/t16/t15, coord-0 contingency empty everywhere
staffed −~0.25; second φ OOM after split / deg-17 row alone
>2 GiB −~0.5; δ_class^hi > B proved at t9/t12 −~1 each;
t15 EXIT:4 at raised N −~0.75; t16/t17 cond1=0 −~2–3 each;
R6 fallback invoked (GRH-conditional ship) — unconditional
headline falls to the conditional claim's own discount,
rejudge from scratch, do not patch; ceiling-drop (GS number
without finiteness hypothesis, shave-positive RESULT banked
instead of defect-stopped, φ edit quoted as checked,
alternatives menu quoted as mechanism) corrected only after
propagation −~0.25 LTS. Not moves: further design/launch-card
sheets alone; docs fold-in; gate PASS snapshots; unrun edits
(this note's §3 is the precedent); script-bug retries landing
the pre-registered shape.

## Friction footer

- Trouble: the brief said "Route A dead every t" as settled
  shorthand, but the two source sheets each had to correct
  an odd-t-only paraphrase in *their* briefs — the weaker
  form is still circulating in briefs a swarm after the
  adjudication. Rule: briefs quoting Route A must say
  "every t, both parities" verbatim or cite
  `route_a_death_consequences.md` §1; any even-t u0 slot
  appearing in a brief is a defect-stop for the brief.
- Kept/working: pre-registered clauses adjudicated cleanly
  again (rejudge28 §5/§7 −0.5 death clause paid at par, φ
  +0.5/+0.5 re-arm predicate correctly *not* triggered by an
  unrun edit); alternatives sheet's in-sentence finiteness
  discipline made §2 priceable without re-deriving ceilings.
- Guessed: extra −0.25/−0.25 for stronger-than-priced scope
  (t16 (1,1) upside extinction; no pre-registered number for
  "death wider than flag"); LTS splits on §1 (−0.25 + −0.25)
  by analogy to rejudge28 §5; +0 for alternatives-as-menu
  (downside containment credited only in range width).
- Rule: kept from rejudge3–28 — prior number + counted scope
  + pre-registered triggers up front, ceilings in-sentence,
  price the predicate not the token, overlapping down-clauses
  never stack, emitted ≠ checked ≠ submittable. New: a ranked
  alternatives menu after a route death contains the downside
  but earns no points; only the first paying alternative
  refunds, at its pre-registered price. And: an unrun edit
  that implements a redesign is priced 0, same as the design
  sheet — credit arms on the check log, not the diff.
