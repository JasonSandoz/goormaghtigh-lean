# lane121-3 Poitou subset dispatch

**Verdict: slot FAILED EXIT:1 (maxRecDepth at probe400 + check790),
r4 theorems PASS standard axioms, hC NOT discharged, delta_paid=0,
closes=0.** Fix prepared, NOT re-dispatched (once rule).

## Landed + dispatched
- Committed/pushed b90ba1a (on 8ccb50f): lane120_poitou* (6 files,
  strict superset: 790-entry certT10sub margin +1.000858 FP 1049078
  + r4 decomposition) + lane118_poitou_subset* (6 files, superseded
  as dispatch target, landed for provenance) + this file. Both were
  untracked, not lane2-committed. Exact paths, git lock, no pycache.
- Dedupe: target not on ref before b90ba1a, no prior RESULT slot;
  in-progress runs at dispatch had headSha != b90ba1a.
- Dispatched once: heavy-slot run 51161778678, ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2, headSha 972a2b3,
  kind=lean target=drafts/lane120_poitou.lean inner7200 timeout180.
  Target guard ok. Completed failure ~3min; Lean elapsed 9s,
  max RSS 3.55GB. Artifact download failed locally (/tmp 99% full,
  9.4M free) — harvested via `gh run view --log` instead; slot.log
  EXIT lines present there (EXIT:1 x2).

## Slot result (51161778678)
- PASS (no error): length=790, all checkWitnessValid, probes
  checkBDDFMargin (take 100)=false, (take 200)=false.
- FAIL: lane120_poitou.lean:2049:61 maximum recursion depth
  (probe 400 decide); 2053 cascade parse error; 2056:2 maxRecDepth
  (check_certT10sub decide, 790). Default maxRecDepth 512.
- Axioms: gammaLog4piLower_le_of_split, r4_of_ingredients,
  r4_field_t10sub_of_ingredients each exactly
  [propext, Classical.choice, Quot.sound].
  check_certT10sub: [propext, sorryAx, Classical.choice, Quot.sound]
  (sorryAx from failed decide — hC NOT discharged, do not quote).
- subset_lean_checked=0 canonical_patched=0 delta_paid=0.
  Even on PASS delta_paid stays 0: gamma/arch/m1/linkage owed.

## Fix prepared (next lane dispatch)
drafts/lane121_poitou.lean (2233 lines, sha256 37c3e16c...3680,
sorry=0): byte-identical to lane120 except 4 inserted lines
`set_option maxRecDepth 100000 in` before probes 100/200/400 and
check_certT10sub. Rationale: decide cost is cheap (9s total incl.
100/200 probes); only recursion-depth cap binds. Kernel check of
decide proof term is not governed by maxRecDepth, so residual risk
is kernel whnf depth/time at 790 — priced, unknown.
Next dispatch (once, deduped):
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane121_poitou.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180
Acceptance: EXIT:0, 4 axiom lines standard, no sorryAx/ofReduceBool.
If kernel-depth fails: shard fold into chunk lemmas (lane118 plan)
or smaller subset (614-entry margin +0.002735).

RESULT lane121_poitou commit=b90ba1a run=51161778678 headSha=972a2b3 target=drafts/lane120_poitou.lean EXIT:1 probes_pass=100,200 probe400=maxRecDepth check790=maxRecDepth r4_axioms=standard hC_discharged=0 subset_lean_checked=0 canonical_patched=0 fix=drafts/lane121_poitou.lean_maxRecDepth100000 fix_dispatched=0 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:1

## Friction footer
- Trouble: exact-verified subset lanes priced kernel decide time
  but not elaborator maxRecDepth (512 default binds between 200
  and 400 entries) — a 9s slot died on a one-line option. Rule:
  any generated `by decide` over >100-entry literal ships with
  explicit maxRecDepth and the verifier greps for it.
- Trouble: /tmp 99% full (512M tmpfs) broke artifact download;
  gh run view --log carried EXIT/axioms anyway. Rule: harvest
  via --log first, artifact only if log lacks slot.log lines;
  never let /tmp space gate a verdict.
- Measure: lane121 fix slot EXIT:0 + standard axioms discharges
  hC at certT10sub; delta_paid remains 0 until gamma/arch/m1/
  linkage land.
