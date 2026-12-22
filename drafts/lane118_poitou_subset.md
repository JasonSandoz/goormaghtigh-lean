# lane118 lane5 — Poitou consumption: priced subset cert + wiring

**Verdict: consumption file built and exact-verified; Lean-unchecked,
dispatch NOT-RUN (target not on ref), `delta_paid=0`.** H2 open,
closes=0, poitou_owed=1, grh=1. Head `f764d4b` (= origin
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, verified ls-remote).
Scope `drafts/lane118_poitou_subset*` only; no commit, no local Lean,
canonical files and the existing `lane118_poitou.md` untouched.

## Artefacts

1. `drafts/lane118_poitou_subset.lean` (2124 lines, sha256
   `af63137f…44234`, sorry/admit/native_decide=0) — generated, not
   hand-edited. Prefix = `lane116_poitou.lean` (sha-pinned, on ref)
   with the lane118 ceiling/FP patch applied in-copy, each transform
   asserted unique: corrected ceiling
   `logDKUpper − n·(3108/1000) − r1 + pole + arch`, `marginScale=2^20`,
   `certWeightLowerFP`/`poitouCeilingUpperFP`/`foldl_floor_le`,
   `checkBDDFMargin` margin clause = FP integer comparison,
   `checkBDDFMargin_spec` proof replaced (statement unchanged, so
   `PoitouBDDFHyp`, linkage, lane116 adapter consume verbatim),
   linkage `aPin` `−1 → −(cert.r1 : ℝ)`.
2. `drafts/lane118_poitou_subset_gen.py` + `.log` (EXIT:0) — generator;
   sha-pins lane116/lane117 sources, extracts subset byte-verbatim.
3. `drafts/lane118_poitou_subset_verify.py` + `.log` (EXIT:0, ~5s) —
   exact `Fraction` replication + structural checks + mutations.

## Subset certificate + consumption wiring (suffix)

- `certT10sub`: lane117 `certT10` scalar fields verbatim
  (n=19, r1=1, d=64, B=5, logDKUpper=81705625/1000000, M=131, h=1/2,
  logTerms=8), witnesses = first **790** of `witnessesT10`
  (prefix-by-p, p≤10091, mult_sum=1222/9442, byte-prefix asserted).
  Exact: W=24.366500, corrected ceiling=23.365641,
  **margin=+1.000858** (minimal prefix with margin>1; at 789 margin
  +0.994234, margin>0 first at 614). FP 2^20: W_fp=25549730,
  C_fp=24500652 (matches lane118 full-list C_fp), scaled margin
  **1049078** (margin_fp=1.000478, loss bound 0.000754).
- `check_certT10sub : checkBDDFMargin certT10sub = true := by decide`
  — discharges checker hypothesis hC *if* kernel decide completes
  in-slot (cost untested; each witness evaluates two `fStepRat`
  autocorrelations over Fin 131 plus atanh rationals). Probes
  `certT10subTake 100/200/400` decide `= false` (exact margins
  −7.829202/−4.764226/−1.766111) with `set_option profiler true`
  price the scaling in the same slot; trailing `#eval`s print
  compiled-code check/W_fp/C_fp/length/mult for comparison with the
  verifier log even if kernel decide is the bottleneck.
- `margin_certT10sub` (spec), `delta_le_5_of_linkage_t10sub`
  (linkage term at certT10sub → `deltaClass ≤ 5`, hC discharged),
  `budget_t10sub` (`2 + deltaClass ≤ 10 − 3` via lane116 adapter).
  4 `#print axioms`. Linkage fields remain hypotheses — this is
  wiring + hC, **not** a delta discharge.

## Exact verify (EXIT:0)

Structural: subset byte-prefix 790/790, transforms 9/9, sorry=0.
Mutations must-fail **5/5 rejected**: old frozen ceiling, C0=0,
logDKUpper+2, take613, mult collapsed to 1. Probes false as priced.
Sensitivity unchanged from lane118: checker does not pin n, C0, or
logDKUpper soundness — linkage k1/r1 and the owed γ-lemma guard those;
do not quote a checker PASS as validating constants.

## Dispatch: NOT-RUN (target not on ref f764d4b, no-commit scope)

After main commits/pushes `drafts/lane118_poitou_subset*`:

```bash
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane118_poitou_subset.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```

Acceptance: slot.log RESULT+EXIT:0; 4 axiom lines each exactly
[propext, Classical.choice, Quot.sound] (decide must not pull
`Lean.ofReduceBool`); `#eval` lines true / 25549730 / 24500652 / 790 /
1222; profiler lines price probes vs 790. Failure modes priced:
kernel decide timeout at 790 (then shard chunk lemmas or smaller
margin buffer — 614-entry margin +0.002735 still FP-passes, loss
bound 0.000587) vs elaboration error in FP spec proof (lemma names
standard, file unchecked).

## Owed (delta_paid stays 0)

γ+log(4π)≥3108/1000 lemma (inside r4), LogSound L3.4/L3.5, fDom,
witnessData/w5 over the 790 subset, 22 linkage fields, m1 BDF08
journal waiver-vs-fetch, canonical patch application decision,
per-slice literals t11–t14, assembly BridgeInputs identification.
delta flips per slice only after linkage lands Lean-checked; WEAK
`deltaClass ≤ B` only, never GRH removal by itself.

RESULT lane118_poitou_subset cert=certT10sub entries=790 p_max=10091 mult_sum=1222 margin_exact=+1.000858 W_fp=25549730 C_fp=24500652 fp_scaled_margin=1049078 check_exact=1 probes_false=100,200,400 mutations_rejected=5/5 consumption=check+margin+delta_le_5+budget sorry=0 lean_checked=0 dispatch=NOT-RUN_target_not_on_ref_f764d4b delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: brief scope `drafts/lane118_poitou*` already contained the
  previous lane's uncommitted `lane118_poitou.md`/patch; writing the
  natural filename would have clobbered it. Used `lane118_poitou_subset*`
  suffix. Rule: lane briefs should name a fresh suffix when the lane
  number is reused across swarms, or state append-vs-new-file.
- Trouble: "dispatch GHA if on ref" + "no commit" structurally forces
  NOT-RUN for any newly generated target (same friction lane116
  logged). Deliverable is dispatch-ready + exact-verified; main's
  commit is the unblock, command above.
- Measure: slot EXIT:0 with axioms standard and #eval values matching
  verifier log closes hC at t10 subset; delta_paid remains 0 until
  linkage/m1/γ-lemma land.
