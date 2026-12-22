# lane116 — Poitou/delta next formal step: consumption adapter + import-fix patch

Head `7a4d9f3`, lane115 uncommitted. Scope `drafts/lane116_poitou*`
only. No git, no local Lean, no GHA dispatch (target not on pushed
ref — see below). delta_paid=0 except t9; nothing here pays delta.

## Where lane115 left it

GHA 51140578411 PASS: `delta_class_le_of_linkage` compiles in the
self-contained lane114 copy, axioms standard three, sorry=0. But it
is hypothesis-projection (fields l5/m1/r4), consumed nowhere, and
both real inputs are uninstantiated: no `PoitouLinkage` term exists,
and — checked this lane — **no concrete `BDDFCertData` literal
exists anywhere in-repo** (`checkBDDFMargin` occurs only in
PoitouBDDFCert/PoitouLinkage/lane114 copy), so even the checker
hypothesis `hC` has no Lean witness despite the Python margins.

## Next formal step identified + produced (apply-ready scope copies)

1. `drafts/lane116_poitou.lean` (1097 lines, sha256
   `dd6a8c143ae118ebaff9433cb642399e5381c84bb3a81ad38e1664e45f86c7cd`):
   lane114 copy verbatim as prefix (verified byte-prefix) + 90-line
   adapter section, sorry/admit=0, 3 `#print axioms`:
   - `Lane116Poitou.linkage_to_bddfHyp`: linkage → frozen
     `PoitouBDDFHyp` (fields l5/m1/r4 + cast), proving the
     frozen-route equivalence the bridge comment asserted, so
     `delta_class_le_of_bddf_cert` applies verbatim.
   - `Lane116Poitou.budget_of_linkage`: linkage + `hC` + row
     arithmetic `ker + B ≤ t - 3` → `ker + deltaClass ≤ t - 3`,
     the assembly budget shape, ker supplied by caller.
   - Row arithmetic `decide` examples: kerDimUpper+B = t−3
     **exactly** at all five rows (t10 2+5=7, t11 4+4=8, t12 7+2=9,
     C13 2+8=10, t14 6+5=11) — zero slack, B cannot grow anywhere.
   No new hypotheses, no field discharged; adapter is
   statement-wiring only.
2. `drafts/lane116_poitou_importfix.patch`: the slot-validated
   3-line defaults105 fix for the original `drafts/PoitouLinkage.lean`
   (lines 6, 9 imports; k2 `nrRealPlaces` rename). Verified:
   applies cleanly to a temp copy, result byte-identical to the
   intended fixed file, exactly 3 lines changed. Caveat unchanged:
   original still cannot slot-check (`import drafts.PoitouBDDFCert`
   needs a prebuilt olean); the inlined copy remains the checkable
   form. Apply only under main/Jason-approved commit.

## Verify prep / dispatch: NOT-RUN

`drafts/lane116_poitou.lean` is uncommitted, not on ref `7a4d9f3`
(`git ls-tree HEAD` empty for it) — dispatching now would repeat
lane114's guard REFUSE. After an approved commit/push of lane116
files, exact command:

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane116_poitou.lean -f timeout_minutes=120
```

Acceptance: slot.log `EXIT:0` + three axiom lines, each exactly
[propext, Classical.choice, Quot.sound] (no RESULT token in
slot.log — lane115 friction). Expected ~5s check like lane115.
Prep done here: prefix-verbatim, sorry=0, patch dry-run exact,
row arithmetic machine-checked in Python and as Lean `decide`
examples. Adapter Lean itself is UNCHECKED until that slot runs;
risk concentrated in `show`-unfold of `PoitouBDDFHyp` and the
ℚ→ℝ `exact_mod_cast` (both standard shapes, mirrors bridge proof).

## What remains to actually pay delta (unchanged, in order)

1. Emit one concrete cert literal (suggest t10 first: widest
   excl-S margin +9.544615) as `BDDFCertData` + prove
   `checkBDDFMargin cert = true` in-slot — kernel `decide` cost on
   the full witness list is untested; may need sharding/`rfl`
   strategy. This is the next *substantive* formal step.
2. Discharge linkage fields: 22 non-trivial (r2/f3/f4/m2pin are
   `True`); m1 gated on BDF08 journal waiver-vs-fetch (Jason);
   fDom/fPole/l5/r4 steps 8/9, witnessData/w5/d3d5 steps 7/11,
   k1–k3/d1 pinning step 6.
3. Instantiate per slice + consume via `budget_of_linkage` into
   assembly; only then delta_paid flips (per slice, WEAK
   `deltaClass ≤ B` only — never GRH removal by itself).

RESULT lane116_poitou adapter=drafts/lane116_poitou.lean_1097lines_prefix_verbatim sorry=0 importfix_patch=applies_exact_3lines dispatch=NOT-RUN_target_not_on_ref_7a4d9f3 lean_checked=0 consumption_shape=budget_ker+delta_le_t-3 rows_exact_slack0 cert_literal=absent_in_repo delta_paid=0 poitou_owed=1 grh=1

## Friction

- Brief again pairs "produce patch + dispatch GHA if on ref": the
  conditional saved it, but every lane116-style lane structurally
  ends NOT-RUN until main commits. Smallest rule: briefs should
  name the commit that will carry the target, or accept
  dispatch-ready-only as the deliverable (as here).
- Cert-literal absence was not recorded in lane115/STATUS-facing
  notes: margins read as "numeric gates close" while `hC` has no
  Lean witness at any slice. Rule: delta status lines should
  carry `cert_literal=0/1` alongside delta_paid so the checker
  gap is visible.
