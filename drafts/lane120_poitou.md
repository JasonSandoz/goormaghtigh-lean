# lane120-5 — Poitou consumption: r4 ingredient decomposition

**Verdict first: next wiring step built + exact-verified, Lean-
unchecked, dispatch NOT-RUN (target not on ref), `delta_paid=0`,
H2 open, closes=0.** Head `caec247` (verified in verifier log).
Scope written: `drafts/lane120_poitou*` only; canonical files,
lane118 subset, lane119 patch read-only; no commit, no local Lean.

**Correction to brief shorthand:** "Poitou Lean PASS" is the
lane114/116 linkage/adapter monolith (GHA 51140578411 / adapter
slot, standard axioms). The priced subset (`certT10sub`, 790
entries, exact margin **+1.000858**, FP scaled margin 1049078) is
still **not on ref** at `caec247` and has never slot-run; canonical
`PoitouBDDFCert.lean`/`PoitouLinkage.lean` are still unpatched
(lane119 patch `git apply --check` clean, re-verified here).

## Artefacts

1. `drafts/lane120_poitou.lean` (2229 lines, sha256
   `8dd4e545…e7f2c`, sorry/admit/native_decide=0) — generated:
   byte-equal prefix = lane118 subset truncated at
   `end Lane118PoitouSubset` (2108 lines; trailing `#print/#eval`
   block dropped, replaced by 4 `#print axioms` incl.
   `check_certT10sub`), plus `Lane120Poitou` section, 3 theorems:
   - `gammaLog4piLower_le_of_split`: component bounds
     `577/1000 ≤ γ`, `2531/1000 ≤ log(4π)` ⇒
     `(gammaLog4piLower:ℝ) ≤ γ + log(4π)`. Split sums exactly
     (577+2531=3108); priced slacks (mpmath 50dps, pricing not
     proof): γ slack 0.000215664902, log slack 0.000024246969,
     total 0.000239911871, ×n=19 ⇒ 0.004558 in ceiling units.
     Neither component proved — the log component is the tight
     one; do not quote the split as discharge.
   - `r4_of_ingredients`: for arbitrary cert, `aPin` + `r1` +
     γ-bound + arch bound + `fPole` ⇒ `A ≤ poitouCeilingUpper`.
     Exact identity: ceiling − A = (logDKUpper − log|discK|)
     + n·((γ+log4π) − gammaLog4piLower)
     + (archUpper − archIntegralOf) + (poleTerm − 4·poleIntegral/d),
     coefficients +1/+n/+1/+1, sign-mutation controls rejected 2/2.
   - `r4_field_t10sub_of_ingredients`: same at `certT10sub` in
     exact r4 field shape `5 < deltaClass → A ≤ ceiling`, ready
     to supply as the `r4` field of a future linkage term.
2. `drafts/lane120_poitou_gen.py` + `_gen.log` (EXIT:0).
3. `drafts/lane120_poitou_verify.py` + `_verify.log` (EXIT:0) —
   on-ref audit, prefix byte-equality, identity exact over
   `Fraction` samples, split arithmetic, banked subset numbers,
   patch apply-check.

## What this buys / does not buy

Buys: r4 is no longer a monolithic owed field — it is exactly
four named ingredients, two of which (`r1`, `fPole`) are already
linkage fields verbatim, leaving γ-bound and arch bound as the
only new analytic content inside r4. Wiring is term-for-term
against `aPin` (incl. `-(cert.r1:ℝ)`), so no shape mismatch can
hide at assembly.

Does not buy: any ingredient discharge. Still owed for
`delta_paid` flip at t10: γ component bounds (log part tight,
slack 2.4e-5 — needs a real π/log bound, not Mathlib crude
bounds), archIntegralOf ≤ archUpper (Hughes/moments), m1 BDF08
journal waiver-vs-fetch (Jason), l5/fDom/witnessData/w5, pinning
fields, canonical patch land. WEAK `deltaClass ≤ 5` only, never
GRH removal by itself.

## Land sequence (main; supersedes lane119 step 1–2 target choice)

`lane120_poitou.lean` is a strict superset of the subset target
(same probes + 790-entry decide + r4 theorems), so dispatch ONE
target only — this one — to avoid paying the kernel decide twice:

1. Commit/push by exact path: `drafts/lane120_poitou.lean`
   (+ gen/verify/md/log if wanted; never glob). Verify on-ref
   via `git ls-tree` at the pushed head; re-run verifier first
   (head moves under parallel lanes).
2. Dispatch once, deduped:
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane120_poitou.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180`
   Acceptance: slot.log `EXIT:0`; 4 axiom lines each exactly
   `[propext, Classical.choice, Quot.sound]` (no
   `Lean.ofReduceBool`); profiler prices probes 100/200/400 vs
   790. That discharges hC at certT10sub and Lean-checks the r4
   decomposition in monolith form; `delta_paid` stays 0.
3. Only after EXIT:0: apply lane119 patch to canonical 2 files
   (one copy only), regenerate/mark stale lane114/116/117
   monoliths, per lane119 land sequence steps 3–4.

RESULT lane120_poitou head=caec247 r4_ingredients=4 theorems_new=3 prefix_byte_equal=1 identity_exact=1 gamma_split=577+2531=3108 slack=0.000239911871 subset_on_ref=0 lane120_on_ref=0 canonical_patched=0 patch_apply_check=1 dispatch=NOT-RUN_target_not_on_ref lean_checked=0 subset_entries=790 margin_exact=+1.000858 fp_scaled_margin=1049078 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: brief "Poitou Lean PASS" conflates the lane114/116
  adapter PASS with the subset, which has never run and is not
  on ref; a lane trusting the shorthand would dispatch/quote hC
  as discharged. Rule: Poitou status lines carry
  `subset_lean_checked=0/1` and `canonical_patched=0/1`
  alongside delta_paid (extends lane116 cert_literal rule).
- Trouble: each consumption lane regenerates a ~2100-line
  monolith superset (lane114→116→117→118→120) because the slot
  cannot resolve `import drafts.PoitouBDDFCert`; supersets make
  earlier targets redundant but nothing marks them superseded,
  risking duplicate decide slots. Rule: land sequence names ONE
  live target (here lane120) and lists superseded targets
  explicitly; main commits only the live one.
- Measure: slot EXIT:0 + standard axioms on lane120 closes hC
  and r4-wiring; next measurable step is a γ/log component bound
  or arch bound landing — until then delta_paid=0 is correct.
