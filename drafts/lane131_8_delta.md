# lane131-8 delta hSum/hIdent

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only (1/11),
% unchanged ~86% unconditional / ~60% LTS (judgement).
One fused dispatch target now carries hSum + hAssembly
UNCONDITIONAL at C13 and fPole modulo hIdent ONLY (no
hSum/hAssembly/constant hypotheses left). Lean UNCHECKED
(no local Lean/GHA/commit in lane); python mirror EXIT:0.
delta_paid does not move without Lean EXIT:0 evidence, and
even then hIdent (pin/F2) + m1 (journal gate, Jason's
waiver-vs-fetch decision, not decided here) + arch/l5/
fDom/witnessData remain.**
Head 58a1236, branch Goormaghtigh.goormaghtigh_conjecture.R1.H2.
Caps frozen, no R3/Magma. Read: lane130_6_delta.md,
lane130_3_delta_arch_fix.md (+ their .lean, lane129_3_delta.lean).

## Owned files (only these written)
- `drafts/lane131_8_delta.lean` (535 lines, 27 theorems,
  27 #print axioms, sha256 00c1fe774a9746ad…)
- `drafts/lane131_8_delta.py` (assembler + mirror) / `.log`
  (EXIT:0) / this `.md`. All untracked at 58a1236.

## What is new vs lane130-6
lane130-6 left two targets: main shard (hAssembly from
hypothesis hSum + hypothesised constants) and risk-isolated
assembly shard (hSum itself), with exact constants only in
lane129_3. This lane fuses all three layers into ONE
self-contained target so a single slot verdict settles the
whole hSum/hAssembly chain (lane130 pair remains the
fallback if this fails, localising by theorem name):
- Assembly: `lane131_8_delta.py` extracts the 26 def/theorem
  blocks VERBATIM from lane130_6_delta.lean +
  lane130_6_delta_assembly.lean (no transcription; audit
  asserts no Lane130 residue, single `end`, imports first,
  sorry/admit/native_decide/axiom-decl = 0). Regenerating
  via the .py reproduces the .lean byte-for-byte.
- New glue theorems:
  - `integral_fStep_Ioi_eq_trap`: generic (any M/g/h>0)
    ∫_{Ioi 0} fStep = h·Σ_{k<M}(fRat k+fRat(k+1))/2,
    unconditional — other slices numerify with only their
    own trapNat/R0 decide.
  - `sum_gC13`/`R0_gC13`/`trapNat_c13` (decide +kernel,
    lane129_3 shapes/values).
  - `hAssembly_c13`: ∫_{Ioi 0} fStep 195 gC13 (1/2)
    = 1115465/28428, NO hypotheses.
  - `fPole_c13_of_hIdent_only`: 4·poleIntegral/512
    = poleTerm 195 gC13 (1/2) 512 from hIdent alone.
  - `c13_instantiation_bundle`: under fAnalytic := fStep
    C13, poleIntegral := its Ioi-0 integral, f2 clauses
    hold and hIdent is rfl — hIdent pinned as pin/F2
    identification (`hIdent_of_pointwise` gives the exact
    two inputs), not an analytic theorem owed by linkage
    fields (lane130-6 root cause stands).
- lane130-3 arch/gamma/C13-parse fixes are orthogonal
  (different files); nothing here reintroduces the
  exp_one_gt_d9 decimal defect or missing-Lebesgue-import
  μ defect (Lebesgue.Basic imported; no exp literals).

## Exact recompute (mirror, all PASS)
sum_g=8515, R0=461955, trapNat=72505225=(Σg)²,
autocorr195=0, trapValue=1115465/28428≈39.238251020,
poleTerm=1115465/3638784≈0.306548836, 4/512·trapValue
=poleTerm. Margins: margin=1051592/1048576≈1.002876282,
archUpper=350017/4441875≈0.078799381,
12·archUpper≈0.945592571 < margin, weakened-m1 allowance
= margin−12·archUpper = 11116962729/194068480000
≈0.057283711 (exact identity allowance+12·archUpper=margin
verified). Generic trap identity Σ_{k<M}(autocorr k+
autocorr(k+1))=(Σg)² verified on 200 random cases (shape
for other slices; Lean generic proof NOT attempted —
per-slice decide is the current route). Mutations 8/8
rejected (trap+1, trapValue denom+1, allowance+1/1000,
13·archUpper>margin, d=256, Σg+1, R0+1, h=1).

## Risk / honesty
- Guessed-API surface is the union of both lane130 shards
  (12 inventoried names in .log: integral_congr,
  integral_eq_sub_of_hasDerivAt, intervalIntegrable.congr,
  integral_add_adjacent_intervals,
  intervalIntegrable_iff_integrableOn_Ioc_of_le,
  Set.Ioc_union_Ioi_eq_Ioi, integral_union,
  intervalIntegral.integral_of_le, IntegrableOn.congr_fun,
  setIntegral_congr_fun, intervalIntegrable_refl,
  integrableOn_zero). No Mathlib source on this VM to
  verify signatures; dispatch is the verdict. Known soft
  spots: IntegrableOn.congr_fun EqOn-vs-∀ form (solve121
  precedent uses same lambda shape), fStep_zero_eq_one
  simp normalisation, norm_num Rat-cast closings.
- decide +kernel trapNat (196 autocorr sums) is the only
  potentially slow step; lane129_3 carries the identical
  decide, so no new cost class. If it sinks the slot,
  fall back to dispatching the lane130 pair + lane129_3.
- sorryAx: 0 by construction (no sorry/admit/native_decide
  in source, audited); axiom lines must still be confirmed
  standard [propext, Classical.choice, Quot.sound] subset
  in slot.log — not claimed until then. Statement-only
  fallback: if slot fails, hAssembly_c13/fPole…_only are
  proved-modulo-API-names, delta_paid stays t9 only.

## Dispatch (coordinator; commit first — target untracked)
Dedupe: target is new at 58a1236, no run contains it;
key = target + post-commit head. Commit lane131_8_delta.*
first, then:
```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane131_8_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
repo_deps: NONE (standalone, Mathlib-only imports).
Acceptance: slot.log target/head match committed head,
EXIT:0, error grep 0, 27 axiom lines standard subset,
sorryAx=0 (kind=lean emits EXIT+axioms, no RESULT line).
On PASS: hSum+hAssembly at C13 discharged, fPole modulo
hIdent only; delta_paid still t9 only until hIdent pin/F2,
m1 (Jason journal decision), arch, l5, fDom, witnessData
land. On FAIL: error site names the API/theorem; lane130
pair + lane129_3 remain dispatchable separately.

RESULT lane131_8_delta piece=hSum+hAssembly_uncond+fPole_mod_hIdent_only trapValue=1115465/28428 allowance=11116962729/194068480000 mutations=8/8 verifier_EXIT=0 lean_lines=535 theorems=27 sha256=00c1fe774a9746ad lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: block extraction initially pulled each source
  file's trailing `end Lane130…` + #print axioms tail into
  the fused file (46 axiom prints, stray ends) — caught by
  the audit count check, fixed by truncating chunks at
  `\nend ` and stripping #print lines, plus a no-residue
  assertion. Rule: assemblers that splice Lean blocks must
  assert single-end + axiom-print count == theorem count
  before writing (now in the .py). Measure: audit caught
  it pre-dispatch, cost one rerun.
- Trouble: no Mathlib source on VM, so 12 API signatures
  stay guessed across three consecutive delta lanes.
  Rule: coordinator dispatch verdicts should be fed back
  into the next brief as confirmed/refuted name lists, or
  lanes keep re-guessing the same surface.
- What worked: verbatim block extraction + glue-only new
  theorems keeps the fused file's new-proof surface to
  7 short theorems; exact-margin recompute + mutations in
  the same mirror that assembles the Lean.
