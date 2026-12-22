# lane114 — PoitouLinkage import fix copy + GHA dispatch attempt

Head `d1b629d` (local = remote R1.H2, verified via gh api).
Scope: `drafts/lane114_poitou.*` only. No git, no local Lean.
Originals `drafts/PoitouLinkage.lean` / `drafts/PoitouBDDFCert.lean`
untouched.

## Fix applied in copy

`drafts/lane114_poitou.lean` (1007 lines, sha256
`7cd1fae1db2ab7c42359794c47347ead34c4e385155d8d97a6c65b603a4ec91f`):
PoitouLinkage body verbatim except the defaults105 3-line fix —

- `Mathlib.MeasureTheory.Integral.SetIntegral` →
  `Mathlib.MeasureTheory.Integral.Bochner.Basic`
- `Mathlib.NumberTheory.NumberField.Embeddings` →
  `Mathlib.NumberTheory.NumberField.InfinitePlace.Basic`
- `NumberField.nrRealPlaces` →
  `NumberField.InfinitePlace.nrRealPlaces` (companion, line 802)

Plus, for GHA checkability: `drafts/PoitouBDDFCert.lean` inlined
verbatim (imports unioned/deduped, 23 total) instead of
`import drafts.PoitouBDDFCert`, because the heavy slot does not
prebuild `drafts/PoitouBDDFCert.olean` and a fresh checkout has
none — the import cannot resolve in-slot. `#print axioms
PoitouLinkageNs.delta_class_le_of_linkage` appended so slot.log
carries the axiom line. Verified programmatically: both bodies
verbatim-in-copy (modulo the 1 symbol rename), sorry count 0,
all 23 imports exist in the Mathlib pin (`~/workspace/mathlib4`,
d13f23b723). This does NOT certify the file checks — remaining
names (Real.sinh/cosh, add_add_add_comm, finrank, cert names)
still keep-unverified per swarm123 until a slot actually runs it.

## Dispatch: REFUSED at guard, no check ran

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane114_poitou.lean -f timeout_minutes=120
```
Run 51136923693, headSha d1b629de9f7d71c49535006f0246b9b35290a6d0,
conclusion failure, guard EXIT:2:
`REFUSE target file not found on this ref: 'drafts/lane114_poitou.lean'`.
No slot.log, no artifact (guard precedes slot-out creation).
This is NOT a Lean result for the fixed file — neither pass nor
fail. Blocker is structural: dispatch requires the target
committed/pushed on R1.H2 (agents.md heavy-slot rule; defaults
authorisation ≠ push approval), and this lane is no-git.

Next (main, after Jason-approved commit/push of lane114 files):
redispatch the exact command above; acceptance = slot.log
EXIT + `#print axioms` line quoted. Only then consider folding
the 3-line fix back into `drafts/PoitouLinkage.lean` itself.

Labels unchanged: delta_paid=0 poitou_owed=1 grh=1. Statement-only
Tier 1; nothing discharged.

RESULT lane114_poitou fix=3lines_defaults105_applied_in_copy copy=drafts/lane114_poitou.lean_1007lines_selfcontained_cert_inlined imports=23/23_exist_vs_pin sorry=0 dispatch=run51136923693_guard_REFUSE_EXIT2_target_not_on_ref_d1b629d slot_log=absent lean_checked=0 delta_paid=0 poitou_owed=1 grh=1

## Friction

- Brief combined "apply fix in scope copy + dispatch GHA + no git":
  impossible as stated — an uncommitted copy cannot be a GHA
  target (guard test -f on the ref), and defaults authorisation
  is not push approval. Smallest fixing rule: dispatch briefs for
  new files must either name an already-committed target, or be
  sequenced commit/push (Jason-approved) → dispatch, or ask only
  for the dispatch-ready command. Cost here: one ~16s guard-failed
  run, no Lean evidence.
- Even committed, the original `PoitouLinkage.lean` cannot check
  in-slot: `import drafts.PoitouBDDFCert` needs a prebuilt olean
  the workflow never makes. Worked around by inlining (copy is
  ~3x the original); alternative is a workflow prebuild step
  (out of lane scope). Import-fix briefs should state which of
  inline-vs-prebuild they want.
