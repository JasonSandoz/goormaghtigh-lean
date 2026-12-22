# lane124-6 Poitou core: next module theorem Lean check

**Verdict: EXECUTED, EXIT:0. `drafts/bddf_poitou_lemma.lean`
(the BDDF/Poitou statement-shape module, 145 lines, on ref,
never previously slot-targeted — grep of drafts/*.log and
drafts/*.md RESULT lines: 0 hits) checked on GHA heavy-slot
run 51183161395, head 03f0dea (= local = remote
Goormaghtigh.goormaghtigh_conjecture.R1.H2), Lean elapsed 1s,
max RSS 1771568 kB, only diagnostic a deprecated-import
warning (`Mathlib.Data.Real.Basic` → `Mathlib.Basic.Real.Basic`,
:1). Both theorems compile sorry-free:
`no_unramified_degree` (ceiling + prime-sum lower bound ⇒ ¬U,
by linarith) and `delta_le_of_exclusion` (deltaClass ≤ B
projection). This is statement-shape/projection only:
consumption=0, delta_paid still t9 only, closes=0. It pins
that the `BddfExclusion`/`PoitouCeiling` field structure other
lanes quote actually elaborates at the pin — nothing more.
No #print axioms in file, so no axiom lines exist to quote;
sorry/admit/native_decide grep 0.**

## Why this module (and not PoitouLogSound)
- Moment x/sinh = π²/4 already PASS (solve121, 51170253391
  EXIT:0), consumption 0; t10 hC/r4 PASS (51171411826).
- The real next core module is `drafts/PoitouLogSound.lean`
  (L3 log soundness), but its priced 3-line patch (lane_next:
  :92 congr, :131 dsimp, :278 simp) is still NOT applied on
  ref (verified this lane: all 3 lines unchanged at 03f0dea),
  and this lane has no-commit scope, so a fixed target cannot
  reach a slot — redispatching the known-EXIT:1 file would
  waste a slot. Parent: apply lane_next patch + 3 #print
  axioms, commit, redispatch once (repo_deps=
  drafts/PoitouBDDFCert.lean).
- `bddf_poitou_lemma.lean` was the remaining on-ref Poitou
  module with theorems and no banked check; dispatch needed
  no commit and no repo_deps (imports Mathlib only).

## Dispatch (once, deduped)
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/bddf_poitou_lemma.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Run 51183161395, created 2026-12-22T22:11:23Z, completed
success. slot.log harvested from artifact heavy-slot-log
(TMPDIR under ~/workspace; scratch deleted after harvest).

## slot.log key lines (verbatim)
```
kind: lean
target: drafts/bddf_poitou_lemma.lean
head: 03f0deadc58242ab12ceedea30969e510191e923
drafts/bddf_poitou_lemma.lean:1:0: warning:
'Mathlib.Data.Real.Basic' has been deprecated
Maximum resident set size (kbytes): 1771568
elapsed_seconds: 1
EXIT:0
```

## Next priced (not executed, needs commit to dispatch)
- PoitouLogSound patch above: highest-value next Poitou slot.
- Moment 2/4 candidate: ∫₀^∞ x²/(1+cosh x) dx = π²/3
  ≤ c_x2_1cosh_upper = 32899/10000 (π<3.1416 ⇒ π²/3 <
  3.28988352, slack 1.6e-5). Series route mirrors solve121:
  x>0, 1/(1+cosh x) = 2∑_{k≥1} (-1)^{k+1} k e^{-kx};
  termwise ∫x²e^{-kx}=2/k³ gives 4∑(-1)^{k+1}/k² = π²/3;
  norm integrals 4/k² summable, so
  integral_tsum_of_summable_integral_norm applies (unlike
  x/(1+cosh), whose norm series is harmonic). Alternating
  zeta-two split still to formalise; pricing only, unproved.

RESULT lane124_poitou run=51183161395 headSha=03f0dea target=drafts/bddf_poitou_lemma.lean EXIT:0 lean_elapsed_seconds=1 maxRSS_kB=1771568 warnings=1_deprecated_import errors=0 sorry=0 axioms_printed=0 theorems_checked=2_projection_only consumption=0 moment=1/4 logsound_checked=0 logsound_patch_applied=0 delta_paid=t9_only poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer
- Trouble: brief "next Poitou module theorem Lean check"
  named no module; the obvious candidate (PoitouLogSound)
  is blocked on an uncommitted patch + this lane's no-commit
  scope, so the executable next module had to be found by
  elimination (grep RESULT/slot logs per on-ref Poitou file).
  Rule: Poitou briefs name the module + whether its fix is
  on ref; a no-commit lane can only check on-ref targets
  (extends solve121 field-naming rule).
- Trouble: file has no #print axioms, so EXIT:0 carries no
  axiom audit (same gap lane_next flagged for LogSound).
  Rule: every drafts/*.lean theorem file carries #print
  axioms for its headline theorems before first dispatch.
- What worked: dedupe grep + single dispatch priced the
  module in a 1s slot; artifact harvest via
  TMPDIR=~/workspace avoided the full-/tmp failure.
