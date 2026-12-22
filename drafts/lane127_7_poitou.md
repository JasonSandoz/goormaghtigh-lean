# lane127-7 Poitou ceiling/hC consumption: hMargin variant + quantified arch budget

**Verdict: H2 OPEN, closes=0, consumption still 0 in the
delta_paid sense, delta_paid=t9 only — unchanged. Next exact
consumption step built + exact-verified, Lean-unchecked (no
commit/dispatch per brief): the hMargin variant of
`delta_class_le_of_linkage` owed since lane124_7/125_7, with
the margin quantified so it absorbs a ceiling-side (arch)
error budget `eps < m` per slice. BDF08 journal
waiver-vs-fetch NOT decided; m1 is a named hypothesis only.**

## State read (lane12x dedupe, head 8ff14b7)
- PoitouBDDFCert+import-fix PASS standard axioms; t10sub
  margin +1.000858, FP scaled 1049078, hC discharged
  51171411826 (lane123_2); t11sub hC 51180694468, C13sub hC
  51180700754 (lane124_delta harvest).
- t14 literal hC guard-dead (p<2^20 margin -4802752);
  bin certificate scaled margin 726401 EXIT:0 51186168777
  (lane124_7/125_7), hTerm/hAgg + hMargin consumption owed.
- r4 decomposed lane120; gamma ingredient discharged
  lane126_2 (`gammaLog4pi_ge`, unchecked, not on ref);
  arch/m1/l5/fDom/witnessData owed. No lane12x file proves
  an hMargin consumption variant or quantifies the margin
  as an error budget (grep hMargin: owed mentions only).

## Artefact
- `drafts/lane127_7_poitou.lean` (201 lines, sha256
  f7c033d8…, sorry/admit/native_decide grep 0, imports only
  Mathlib.Tactic.Linarith + Mathlib.Tactic.Ring, 10
  `#print axioms`). Theorems:
  - `delta_le_of_hMargin`: hC replaced by its spec
    consequence `ceiling < W` (all the linkage proof used);
    the consumption form t14 requires.
  - `delta_le_of_quantified_margin`: `ceiling + m <= W`
    absorbs r4 error `eps < m` (strictness load-bearing).
  - `ceiling_slack_of_ingredients`: aPin/ceiling shapes,
    hr1 + hgamma (exact lane126_2 shape `3108/1000 <= gl`)
    + `arch <= archUpper + eps` + hfPole ⇒
    `A <= ceiling + eps`; arch is the only error source.
  - `delta_le_of_ceiling_ingredients`: composition.
  - Slice margins/budgets + t14 (B=5) / t11 (B=4)
    corollaries with margins plugged in.
- `drafts/lane127_7_poitou.py` + `.log` EXIT:0: exact
  Fraction recompute from banked FP integers —
  t10sub 25549730-24500652=1049078 (m=1.000478745),
  t11sub 31590426-31427312=163114 (m=0.155557632, tight:
  eps=1/2 NOT absorbed, eps=1/10 absorbed),
  C13sub 29297118-28245526=1051592 (m=1.002876282),
  t14bin 46647789+2322740-48244128=726401 (m=0.692749977;
  eps=1/2 absorbed). eps=1 absorbed t10/C13 only.
  t10 exact-vs-FP loss 0.000379 < 791/1048576 bound.
  Ceiling identity exact, 200 rational samples.
  Mutations 10/10 rejected: eps=m boundary, eps>m,
  drop l5/m1/r4eps/hMargin (each breaks exactly one
  hypothesis with deltaClass>B counterexample), t14
  drop-S, ceiling+1, t11 eps=1/2, gamma sign flip.
  Structural: lean constants match verifier, imports
  minimal, banned tokens 0.

## What this buys / does not buy
Buys: arch ingredient (iii) no longer needs
`arch <= archUpper` exactly — `arch <= archUpper + eps`
with eps under the slice margin suffices, and the budget
is now an explicit rational per slice (t11 is the binding
one at 0.1556). t14 consumption no longer waits on a
literal hC that cannot exist. Does not buy: any field
discharge — l5, m1 (journal gate), hr1, harch, hfPole,
witnessData, t14 hTerm/hAgg remain owed; hgamma is
lane126_2's theorem shape, still slot-unchecked itself;
quantified margin hypothesis must be instantiated from
hC spec (t10/t11/C13, where spec currently gives only
`ceiling < W` — quantified form needs the FP floor/ceil
argument, priced: W>=W_fp/scale, ceiling<=C_fp/scale) or
bin certificate (t14). delta_paid stays t9 only.

## Dispatch (parent, after commit; not run here)
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane127_7_poitou.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance: slot.log RESULT+EXIT:0, target/head match,
10 axiom lines each standard [propext, Classical.choice,
Quot.sound] or subset, sorryAx=0. Expected seconds-scale
(linarith/norm_num only, no cert literal).

RESULT lane127_7_poitou piece=hMargin_quantified_consumption margins_scaled=t10:1049078,t11:163114,c13:1051592,t14bin:726401 arch_eps_budget=t11_tight_0.155558 verifier_EXIT=0 mutations_rejected=10 lean_lines=201 sha256=f7c033d8 lean_checked=pending_dispatch dispatch=not_run_no_commit_scope m1_journal_decided=0 consumption=0 delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief "ceiling/hC wiring" named no slice/form;
  hC is already discharged t10/t11/C13 and impossible at
  t14, so the executable next step had to be found by
  elimination across lane120-126 (hMargin variant was the
  named owed item). Rule: Poitou briefs name slice +
  consumption form (hC vs hMargin vs quantified).
- Trouble: verifier base assignment initially asserted
  all-hypotheses-hold, which is exactly what the theorem
  forbids; caught by the verifier itself. Rule: mutation
  counterexamples assert exactly-one-broken, never a
  satisfiable base.
- What worked: quantified margin turns four banked FP
  integers into explicit arch budgets with no new
  computation; t11 tightness (0.1556) is now priced
  before anyone proves an eps=1/2 arch bound useless there.
