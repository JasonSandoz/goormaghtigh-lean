# lane119-4 — Poitou ceiling patch apply scope + subset slot

**Verdict first: do NOT dispatch yet — the subset target is not on
ref, so a slot now would be guard-refused/vacuous. The ceiling
patch is apply-ready and its exact scope is 2 canonical files /
4 hunks; canonical files are still unpatched (defect live at
`PoitouBDDFCert.lean:571-574`), `delta_paid=0`, H2 open, closes=0.**
Brief head `e40beb8`; head moved twice mid-lane by other lanes
(`a5dd1d6`, then `33032e6` at writing) — subset still untracked /
absent from ref at each check, canonical sha unchanged. Scope
written: `drafts/lane119_poitou*` only; canonical and lane118
subset files read-only, no local Lean, no dispatch.

## Artefacts (this lane)

1. `drafts/lane119_poitou_patch.diff` — byte-identical copy of the
   on-ref `drafts/lane118_poitou_patch.diff` (sha256
   `0927e32d…e3f`, 172 lines), staged under lane119 ownership so
   main can apply without depending on the shared lane118
   namespace. `git apply --check` clean against current tree.
   Land ONE copy only; this file is a staging duplicate, not a
   second patch to apply.
2. `drafts/lane119_poitou_verify.py` + `.log` (EXIT:0) — on-ref /
   dedup / scope audit: origin=head, defect present, canonical
   sha pinned (`PoitouBDDFCert.lean` `5e38d819…e68`,
   `PoitouLinkage.lean` `4490a81f…e36`), patch scope exact,
   subset not on ref, subset sha `af63137f…234` / sorry=0,
   banked exact-verify RESULT present, duplicate defs enumerated.

## Exact apply scope

Patch touches exactly:

| file | hunks | change |
|---|---|---|
| `drafts/PoitouBDDFCert.lean` | `@@ -566` | +`gammaLog4piLower=3108/1000`; ceiling gains `-(n:ℚ)*gammaLog4piLower -(r1:ℚ)`; +`marginScale=2^20`, `certWeightLowerFP`, `poitouCeilingUpperFP`, `foldl_floor_le` |
| `drafts/PoitouBDDFCert.lean` | `@@ -581` | `checkBDDFMargin` margin clause → FP integer `<`; `checkBDDFMargin_spec` proof replaced, **statement unchanged** |
| `drafts/PoitouLinkage.lean` | `@@ -236` | `aPin` field type `-1` → `-(cert.r1:ℝ)` + comment (no numeric change: `k2` pins r1=1, but it IS a structure-field type change for any future constructor) |
| `drafts/PoitouLinkage.lean` | `@@ -254` | `r4` comment only (γ-lemma listed as owed ingredient) |

Not touched, and must be handled explicitly at land time:

- **Monolith copies with the defective def inlined**:
  `lane114_poitou.lean:590`, `lane116_poitou.lean:590`,
  `lane117_poitou_t10.lean:590` (all on ref). The patch does not
  cover them; after canonical apply they are stale/defective
  unless regenerated. `lane118_poitou_subset.lean:605` is the
  only patched copy (9 asserted transforms, self-contained).
- **Import consumers**: `PoitouLinkage.lean:1` and
  `PoitouLogSound.lean:1` import `drafts.PoitouBDDFCert`
  (LogSound does not reference ceiling/checker names — grep
  clean — but its import must still elaborate). Heavy slot is
  single-target with no prebuilt `drafts/*.olean`, so dispatching
  canonical `PoitouLinkage.lean`/`PoitouLogSound.lean` directly
  cannot resolve the import on a fresh checkout; canonical
  checking needs a regenerated monolith (the subset is exactly
  that shape) or a prebuild step. Do not dispatch canonical
  files as slot targets expecting a check.
- No cert-literal breakage: no new `BDDFCertData` field, lane117
  `certT10` works unchanged; full-list t10 fixed-point margin
  **+8.884200** (exact +8.887011, lane118), subset (790 entries,
  p≤10091) exact **+1.000858**, FP scaled margin 1049078
  (W_fp=25549730, C_fp=24500652), mutations 5/5 rejected,
  probes 100/200/400 false as priced. All exact-verified,
  Lean-unchecked.

## On-ref / dedup determination

- On ref (e40beb8 and successors checked): canonical targets,
  `lane118_poitou.md`, `lane118_poitou_patch.diff`,
  `lane118_poitou_fixedpoint.*`, lane114/116/117 monoliths.
- **Not on ref**: all six `lane118_poitou_subset*` files
  (`.lean/.md/_gen.py/_gen.log/_verify.py/_verify.log`),
  untracked in the shared tree. Therefore no prior slot can
  have checked the subset (heavy-slot guard `test -f` on ref),
  and dispatching now is refused/vacuous — dedup is clean
  precisely because nothing has run. Copying the subset under a
  lane119 name to force it on-ref was rejected: it would
  duplicate the other coordinator's target and create the
  two-target dedup hazard lane118 already hit with t17.

## Land sequence (main, in order)

1. Commit/push the subset set by exact path (6 files above;
   never glob, exclude pycache/banked logs), verify
   `git ls-remote` head contains
   `drafts/lane118_poitou_subset.lean` (`git ls-tree`).
2. Dispatch once, deduped:
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane118_poitou_subset.lean -f inner_timeout_seconds=7200 -f timeout_minutes=180`
   Acceptance: slot.log `RESULT`+`EXIT:0`; 4 axiom lines each
   exactly `[propext, Classical.choice, Quot.sound]` (no
   `Lean.ofReduceBool`); `#eval`s `true / 25549730 / 24500652 /
   790 / 1222`; profiler prices probes vs 790. This validates
   ceiling+FP+spec+aPin **in monolith form** and discharges hC
   at certT10sub — it does not by itself Lean-check the
   canonical files, and `delta_paid` stays 0.
3. Only after step 2 EXIT:0 (so a spec-proof/kernel failure
   doesn't land canonical unchecked): `git apply
   drafts/lane119_poitou_patch.diff` (or the identical lane118
   copy — one only), commit exactly
   `drafts/PoitouBDDFCert.lean drafts/PoitouLinkage.lean`,
   push. Regenerate or explicitly mark stale
   lane114/116/117 monoliths in the same land; re-grep
   `def poitouCeilingUpper` and confirm only patched defs are
   live consumers.
4. Still owed after all of the above, `delta_paid=0` until Lean
   consumption: γ+log(4π)≥3108/1000 lemma (inside r4),
   LogSound L3.4/L3.5, fDom, witnessData/w5, 22 linkage fields,
   m1 BDF08 journal waiver-vs-fetch, per-slice literals
   t11–t16, full 5934-entry t10 decide (subset first as
   priced). Checker PASS validates arithmetic only — not n,
   C0, or logDKUpper soundness (linkage k1/r1 + γ-lemma guard
   those).

RESULT lane119_poitou verdict=stage_not_dispatch subset_on_ref=0 patch_on_ref=1 patch_files=2 patch_hunks=4 apply_check=1 canonical_patched=0 monolith_copies_stale=3 subset_entries=790 margin_exact=+1.000858 fp_scaled_margin=1049078 t10_full_margin_fp=+8.884200 dispatch=NOT-RUN_subset_not_on_ref delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: head moved `e40beb8 -> a5dd1d6 -> 33032e6` during a
  ~minutes-long read-only audit (parallel lanes committing);
  any "on ref" claim is perishable. Rule: re-run the on-ref
  check (`lane119_poitou_verify.py`, dynamic head) immediately
  before commit/dispatch, and quote the head it printed.
- Trouble: brief's dispatch condition ("if subset on ref")
  cannot be satisfied by the lane that owns only
  `lane119_poitou*` — the subset lives in another lane's
  untracked namespace, and forcing it on-ref under a new name
  creates a duplicate target. Rule: coordinator landing the
  subset set is the unblock; lanes should stage + price, not
  rename-copy shared targets.
- Measure: subset slot RESULT+EXIT:0 with axioms standard and
  #evals matching verifier log, then canonical apply commit —
  that closes the ceiling-defect item; delta_paid remains 0
  until linkage/m1/γ-lemma land.
