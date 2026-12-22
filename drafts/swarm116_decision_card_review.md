# swarm116 decision-card review — adversarial, vs source sheets

Light read-only audit; this note only. No edits/git/Lean/GHA/dispatch.
Card: `drafts/swarm116_cap400_decision_card.md`. Sources:
`swarm116_t17_routeB_prep.md`, `swarm116_t17_gha_audit.md`,
`swarm116_c19_iso_pricing.md`, `swarm116_c19_iso_step0.md`
(+ swarm112 t17 span lines via grep). H2 OPEN; GRH=1,
`delta_paid=0`, `closes=0` — card states this correctly, and
separability / defaults-name-neither / no-leaf-closure are all
faithful to sources. Findings below are where the card over-,
under-, or mis-states costs, kills, ceilings.

## Arithmetic that checks out

- t17: baseline 70, cap400−70=330 for m5+m6; m5 arrivals
  ≈62–114 (exhausts), m6 ≈187–342 (partial-or-full). Caps
  toy120/exporter900/verifier300/inner1500/timeout60 frozen;
  diag run 50900521298 correct-ref EXIT:0, controls 7/7,
  63 non-controls all `unit_class`; span 14/16, 2 rows owed;
  kerDim=5/isoUsed=2/upper7. All as sourced.
- C19: 92+12=104 baseline, cap400−104=296; m5 arrivals
  ≈58–114 (full), m6 ≈175–342 (partial-or-full); span 17/18,
  1 row owed; isoUsed=1/upper7; step-0 rank 46/46 verified,
  s∈{5,6}; caps toy120/exporter1800/verifier300/inner2400/
  timeout60. Remaining cost 1–2 light prep + 1 heavy is right
  now step 0 is done (pricing's "3 light + 1 heavy" included it).

## Material gaps / misstatements

1. **t17 `exactCertAccepted=0/70` conflates controls.** Source:
   0/63 non-control candidates accept; the 7 controls *do*
   exact-accept (`exactControlAccepted=7`, reasons accept=7).
   Card's parenthetical rescues it, but the headline fraction
   reads as 0 of everything tested. Quote 0/63 + controls 7/7.
2. **t17 kill omits `exactErrors=0` and the whole incomplete
   class.** Source kill requires capHit=0, exactErrors=0,
   controls 7/7, m5=972+m6=2916 tried, <2 accepts; errors /
   controls≠7/7 / verifier-fail = `routeb_incomplete`, a
   finding not evidence, with **no** pre-authorised fix-confirm
   rerun (unlike C19's ≤1). Card is silent, so an incomplete
   t17 slot could be misread as covered by the yes. Likewise
   omitted for t17 (present for C19): kerDim≠5 or moved coords
   voids cond2 pins — stop, never edit pins.
3. **C19 kill omits the tried-counts.** Card: "cap400 exhausted
   (capHit=0, controls 12/12) with 0 accepts". Source kill
   logic needs the m5=972/m6=2916 pool actually scanned
   (exact tests only hit arrivals); capHit=0 alone does not
   state pool exhaustion if the exporter stops early for
   another reason. Add tried-counts + exactErrors=0 to the
   kill line, as t17's card line already has "fully tried".
4. **"Ready to dispatch on yes" (t17) drops a precondition:**
   source dispatch is after commit+push of current head, with
   correct-ref + RESULT+EXIT slot.log audit (missing RESULT =
   failure even at EXIT:0; discharge also needs gate
   PASS_threshold not _iso_upper, span 16/16 certified,
   verifier PASS no B2a, fresh JSON, no iso keys). Card's
   ceiling "best case `routeb_discharged`" names the token
   without the audit checklist that makes it quotable. Note
   also a source wobble the card inherits silently:
   routeB_prep acceptance says exactCertAccepted≥1 quoted
   (≥2 owed) while iso_next says ≥2 — span 16/16 is the real
   gate; card should say so.
5. **C19 yes approves a slot shape before prep lands.** Prep
   includes drift checks (testLabels/testCoeffs vs sha
   `af8a7938…c3286`, halving-Y reuse) and the 12 controls are
   pricing's *spec*, not precedent (its friction footer flags
   the count as guessed). If prep finds drift, the approved
   104-baseline/12-control shape is void. Card's "approving
   now removes a future stall" should be conditioned:
   dispatch only if prep preflight passes with pins/drift as
   priced, else re-price. Similarly exporter1800/inner2400:
   pricing §5 flags these as a possible cap decision vs
   precedent; card calls them "frozen per C19 precedent"
   (the ask does include the shape, which resolves it, but
   Jason should see it is 2× t17's exporter900/inner1500,
   justified only by the ~210s field stage in the log).
6. **Wall-clock projections presented without their caveats.**
   t17 ~104s and C19 ~120s both rest on diag mean 98ms/test
   (mean≠median; source asks main to confirm per-test median
   from slot.log before t17 dispatch) and unmeasured k=3
   sensitivity; C19 additionally assumes deg-37 ambient does
   not inflate per-test cost (judgement, per pricing). Margin
   to exporter caps is large, so risk is low — but card
   states projections as priced fact. (Method also differs:
   t17 charges k=3 only on the 330, C19 on all 400.)
7. **Inconclusive-truncation outcome unpriced in the
   recommendation.** Both cap400s can truncate inside m6
   (arrival extrapolations: t17 total ≈319–526, C19
   ≈337–560 exact tests; rates are cert-stage extrapolations,
   not bounds). Truncation proves nothing and no second
   tranche is pre-authorised, so a yes may buy exactly that.
   Card mentions "partial-or-full — not a bound" per slice
   but the recommendation ("t17 cheaper, ready-now") never
   weighs success odds: t17 needs **2** accepts, C19 needs
   **1** — on hit-probability C19 is the easier discharge,
   t17 only the readier. "Cheaper" also elides that both are
   1 heavy slot; C19's extra is 1–2 light prep slots.
8. **C19 ceiling/kill soft-pedals the s=5 branch.** If
   s=5, the closing generator `c5+c6=1` does not exist and
   the generator hunt is futile (pricing §3); card's kill
   ("enlarged route becomes generator-only") and ceiling
   ("value drops if generator lands first") omit that the
   generator-only route may be chasing nothing. Also step-0
   caveats dropped: lower bound s≥5 (known span) was quoted,
   not recomputed in step 0, and the verifier still only
   range-checks `kerDimNoIsoRows` (recomputation + sensitive-
   site mutations not yet landed) — s∈{5,6} is audit-verified,
   not yet verifier-enforced. Card quoting both upper7 and
   s∈{5,6} is correct but should label upper7 arithmetic-only
   in the state line, not only via recommendation.
9. **Minor:** t17 cost line lists m5/m6 pools without the
   70-test baseline it subtracts (arithmetic still right);
   attempts-classify cap20000 (non-binding) unmentioned;
   C19 "no standalone Route A" reasoning is faithfully
   carried, but its 92 baseline candidates riding in-slot
   means a baseline accept discharges without m5/m6 — a
   cheap-win branch the ceiling line doesn't name.

## Verdict

Card is decision-usable after fixes 1–4 (quotable numbers and
kill completeness) and conditioning 5; 6–8 are honesty-of-
pricing edits Jason should see before either yes. No source
contradicts separability, frozen caps, or no-closure framing.

RESULT swarm116_decision_card_review card=usable_after_fixes arithmetic_ok=t17_330_c19_296_baselines70_104 findings=exactCertAccepted_0of70_conflates_controls7of7,t17_kill_omits_exactErrors0_incomplete_class_no_rerun_kerDim_pin_stop,c19_kill_omits_tried972_2916_exactErrors0,t17_ready_omits_commit_push_RESULT_audit_checklist_accept_ge1_vs_ge2_wobble,c19_yes_before_prep_drift_controls12_spec_not_precedent_exp1800_inner2400_2x_t17,wallclock_mean_not_median_k3_unmeasured_c19_deg37_judgement,truncation_inconclusive_unpriced_t17_needs2accepts_c19_needs1,c19_s5_generator_futility_omitted_step0_lowerbound_unrecomputed_verifier_not_landed separable=1 GRH=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

Friction footer: four source sheets agreed on numbers; friction
was omission-asymmetry between the two card halves (C19 half
carries pin-stop/rerun/prec clauses the t17 half lacks, though
sources have them for both) — a shared kill/ceiling template
per slice would prevent re-deriving which clauses apply.
No git/Lean/GHA/dispatch performed; this note only.
