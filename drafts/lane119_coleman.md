# lane119-5 — Coleman canonical 2-file land-ready manifest (no dispatch)

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann=0.
Canonical 2 files are NOT on ref at e40beb8; no slot dispatched.
A canonical slot would in any case be a byte-identical duplicate of
the fused PASS (GHA 51151868211), so no distinct slot is warranted.**
Land-ready manifest below; coordinator lands exactly 2 files.
Labels 11/11 presence/digest only; rows 87–97 OPEN, row 98 absent,
no `T8FusedCert` instance (lane118 gate) — promotions=0 stated and
unchanged by anything here.

Scope: wrote only `drafts/lane119_coleman.md`. No local Lean, no
dispatch, caps frozen, no R3/Magma. `lane118_coleman*` read-only.
Canonical files deliberately NOT landed by this lane: brief's
write-only `drafts/lane119_coleman*` rule + separate-coordinator
shared tree; lane118 item7 assigns the 2-file commit to coordinator.

## Ref check at e40beb8 (2026-12-22 ~20:01Z)

- Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  HEAD `e40beb827ce988caec5b20d101250a4e95c045bb` = `git ls-remote`
  origin ref (same sha).
- `git ls-tree HEAD drafts/h2_coleman_t8_promotion.lean
  drafts/gen_t8_promotion.py drafts/lane118_coleman_t8_promotion.lean
  drafts/lane118_coleman_gen_t8_promotion.py`:
  - `drafts/h2_coleman_t8_promotion.lean`: **absent** (no line;
    also absent from working tree, `git status` clean for it).
  - `drafts/gen_t8_promotion.py`: blob `e3e2f470…` = old refusing
    generator, sha256
    `bc8716b9c886c1cd7a65b647d322f888ad10cdac5a67dd17f077123c44319d93`
    (831 lines, 40283 B) — NOT the fused generator.
  - Staged copies now committed on ref (e40beb8):
    `drafts/lane118_coleman_t8_promotion.lean` blob `a48f2d25…`,
    `drafts/lane118_coleman_gen_t8_promotion.py` blob `f8b026d6…`.
- Therefore dispatch of canonical target now would guard-refuse /
  be vacuous. Dispatch: **NOT-RUN**.
- Head moved `e40beb8 -> a5dd1d6` (lane119-2, other coordinator)
  during this lane; rechecked at `a5dd1d6`: canonical lean still
  absent, `gen_t8_promotion.py` still blob `e3e2f470…`. Verdict
  unchanged.

## Dedup: no distinct slot warranted

Fused PASS already banked: GHA run `51151868211`, head `40163f3`,
target `drafts/lane117_coleman_t8_promotion.lean`, sha256
`cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b`,
slot `EXIT:0` (lane116 dispatch update; not re-proved here).
Canonical file would be byte-identical to those bytes, so a
canonical-name slot adds no Lean evidence — duplicate, do not
dispatch. Distinct future slots (axioms scratch, §4.2 mutations)
need their own committed targets; not this lane.

## Rechecks rerun (light Python only, EXIT:0)

```
PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane118_coleman_verify.py
# RESULT lane118_coleman_verify checks=74/74 failed=none
#   fused_sha256=cdf94c94…ae51b lean_checked=0 promotions=0 EXIT:0
#   (lean_checked=0 is stale Python-only field; fused Lean PASS is
#    GHA 51151868211 at identical sha — do not quote it as unchecked)
PYTHONDONTWRITEBYTECODE=1 python3 \
  drafts/lane118_coleman_gen_t8_promotion.py --check \
  --out drafts/lane118_coleman_t8_promotion.lean
# CHECK OK byte-identical EXIT:0
cmp drafts/lane118_coleman_t8_promotion.lean \
    drafts/lane117_coleman_t8_promotion.lean   # identical
sha256sum drafts/lane118_coleman_t8_promotion.lean \
          drafts/lane118_coleman_gen_t8_promotion.py
# cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b
# 729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b
```

## Exact land-ready 2-file commit list (coordinator)

Commit **exactly these two** canonical files, nothing else in that
commit (no lane118 staging duplicates, no pycache/logs):

1. `drafts/h2_coleman_t8_promotion.lean` — NEW, copy of
   `drafts/lane118_coleman_t8_promotion.lean` (on ref e40beb8),
   sha256 `cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b`,
   378 lines, 15559 B.
2. `drafts/gen_t8_promotion.py` — REPLACE HEAD version
   (sha256 `bc8716b9…19d93`, fused mode refuses) with
   `drafts/lane118_coleman_gen_t8_promotion.py` verbatim,
   sha256 `729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b`,
   1164 lines, 54931 B. File 1 alone would leave a refusing
   generator on ref — do not land it alone.

Coordinator sequence (exact paths, never glob):

```
cp drafts/lane118_coleman_t8_promotion.lean drafts/h2_coleman_t8_promotion.lean
cp drafts/lane118_coleman_gen_t8_promotion.py drafts/gen_t8_promotion.py
sha256sum drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
# cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b
# 729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b
PYTHONDONTWRITEBYTECODE=1 python3 drafts/gen_t8_promotion.py --check \
  --out drafts/h2_coleman_t8_promotion.lean   # CHECK OK byte-identical
PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane118_coleman_verify.py
# checks=74/74 EXIT:0
git add drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
# commit + push under defaults approval; verify on pushed ref:
git ls-tree origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
```

After landing: **do not dispatch** canonical lean slot (duplicate
of 51151868211 at identical sha). Next distinct work: axioms
scratch + §4.2 mutations, each target committed before its own
`heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
dispatch, acceptance = slot.log target+head+`EXIT:0` (lean kind
emits no RESULT; never quote one). Promotions stay 0 until a cert
instance + rows 87–98 discharge exist.

Known cosmetic debt (unchanged, do not fix inside rename): emitted
header says "lane116 scope copy, UNCHECKED"; generator docstring
calls itself refusing skeleton. Fixing either changes hashes and
needs regenerate + `--check` + 74/74 re-record before any dispatch.

RESULT lane119_coleman head=e40beb8 canonical=drafts/h2_coleman_t8_promotion.lean canonical_on_ref=0 gen_on_ref=old_refusing_bc8716b9 staged_on_ref=1 sha256=cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b gen_sha256=729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b verify=74/74 gen_check=OK cmp_lane117=identical fused_pass_run=51151868211 distinct_slot_warranted=0 gha_dispatch=NOT-RUN_canonical_not_on_ref_and_duplicate commit_files=2 promotions=0 true_ann=0 closes=0 EXIT:0

## Friction footer
- Trouble: brief both restricts writes to `drafts/lane119_coleman*`
  and allows canonical landing if unowned; ownership cannot be
  proved against a live separate coordinator (lane119_c19 logs
  appeared during this lane). Rule: when write-scope and landing
  permission conflict under a shared tree, manifest-only is the
  safe branch; coordinator lands. Measure: no canonical files
  touched, status clean for both paths.
- Trouble: verifier RESULT still prints `lean_checked=0` post-PASS;
  quoting it bare underclaims, quoting `promoted_slice=1` (gate)
  overclaims. Rule: cite run 51151868211 + sha for Lean status,
  promotions only from instance/rows conjunction (=0).
- Guessed: coordinator accepts verbatim header/docstring debt.
  Not verified: axioms, mutations, label mathematics, row 98.
