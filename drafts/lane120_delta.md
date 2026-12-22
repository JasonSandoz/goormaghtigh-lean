# lane120-6 delta Lean rows (t11/c13) — dispatch blocked: not on ref

Date: 2026-12-22 ~12:10 PST. Repo head (local = remote
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`):
`caec247c901a57c73b04a1f36966b25ceb76c2c0` (verified `git rev-parse HEAD`
and `git ls-remote origin`).

## Verdict

Imports/sorry checks PASS for both files. **No GHA slot dispatched**:
`git ls-tree -r HEAD -- drafts/lane119_delta_t11.lean drafts/lane119_delta_c13.lean`
is empty and both files are untracked (`??`), so they are not on the
R1.H2 ref. Dispatching now would hit the heavy-slot guard
(`REFUSE target file not found on this ref`, exit 2) — vacuous.
No commit (per brief), no local Lean.

## Files

| file | lines | bytes | sha256 |
|---|---:|---:|---|
| drafts/lane119_delta_t11.lean | 7140 | 570608 | 53063b8e9ba73c9053204a115354e0200cdfb7212d99dab61a9e2a09130548e4 |
| drafts/lane119_delta_c13.lean | 7390 | 592496 | 0fdbc2e709a34bf382956669849e3c6cdad7116581b313a685090f5627f7d0c3 |

sha256 match `drafts/lane119_delta_gen.log` (gen RESULT EXIT:0,
lean_checked=0 delta_paid=0 poitou_owed=1 grh=1 closes=0).

## Import / sorry verification (pin Mathlib d13f23b723b8a846827a245b89c10fc7d3f11612)

Local pin tree `~/workspace/mathlib4` HEAD = that sha. Each file has
23 imports, 23 unique, identical sets; every import verified three
ways: source `.lean` present, `.olean` present in
`.lake/build/lib/lean`, and `git cat-file -e HEAD:<path>` in pin tree.
All 23/23 PASS in both files, including the lane114-fixed
`Mathlib.MeasureTheory.Integral.Bochner.Basic` and
`Mathlib.NumberTheory.NumberField.InfinitePlace.Basic`, and
`Mathlib.Basic.Real.Basic`.

Imports: Algebra.BigOperators.Group.Finset.{Basic,Interval},
Algebra.Order.BigOperators.Group.Finset, Algebra.Order.Chebyshev,
Algebra.Order.Field.Basic, Data.Rat.Floor,
Algebra.Order.Archimedean.Real.Basic, Basic.Real.Basic,
NumberTheory.NumberField.Basic, Order.Interval.Finset.Basic,
Tactic.{Linarith,NormNum,Positivity,Ring},
Algebra.Group.Subgroup.Basic, Analysis.SpecialFunctions.Log.Basic,
Analysis.SpecialFunctions.Trigonometric.Basic,
LinearAlgebra.Dimension.Finrank, MeasureTheory.Integral.Bochner.Basic,
MeasureTheory.Measure.Lebesgue.Basic,
NumberTheory.Harmonic.EulerMascheroni,
NumberTheory.NumberField.InfinitePlace.Basic, RingTheory.Ideal.Basic
(all prefixed `Mathlib.`).

Keyword counts per file: sorry=0 admit=0 axiom=0 native_decide=0.

Content shape (tail): full witness lists (t11 5864 entries/mult 9322,
c13 6114/9778), priced subset certs (t11 take 3375, sub margin
1.000054; c13 take 1187, sub margin 1.002876), `decide` examples for
lengths/checkWitnessValid, and 7 `#eval`s each (checkBDDFMargin
full/sub, certWeightLowerFP full/sub, poitouCeilingUpperFP, length,
mult sum). Kernel `decide` on subset margin deliberately not asserted.

## Next step for parent (after commit+push of the two .lean files)

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane119_delta_t11.lean
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane119_delta_c13.lean
```
Then harvest `heavy-slot-log` artefact `slot.log` RESULT+EXIT per
agents.md (run colour alone is not acceptance). Expected #eval:
t11 check full/sub=true, W_fp 34626715/32475945, C_fp 31427312;
c13 check full/sub=true, W_fp 36761328/29297118, C_fp 28245526.
Note ~570-590KB files with 5.9-6.1k-entry literals + decide over all
witnesses: allow generous timeout_minutes if dispatching.

RESULT lane120_delta imports=23/23x2 sorry=0x2 on_ref=0 dispatched=0 lean_checked=0 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction
- Brief said "dispatch if on ref"; files were generated untracked in
  the same swarm round, so the dispatch leg is structurally blocked
  until parent commits/pushes. Sequencing generation -> commit ->
  dispatch across lanes would avoid a dead lane; or brief should say
  up-front "untracked, verify-only".
- Import check via per-import `git cat-file` in mathlib4 backgrounded
  (>10s); batch `git ls-tree` once would be faster.
