# lane117 — Coleman main-tree emit prep (canonical target NOT on ref; dispatch NOT-RUN)

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann=0.**
Labels 11/11 are presence/digest only, not a promotion; even a
future slot PASS on these bytes would only Lean-check the fused
labelled file — label discharge, row 98, and package terms remain
owed, so promotions stays 0. Fused Lean UNCHECKED as of this lane.

Scope written: only `drafts/lane117_coleman*`. No git writes, no
local Lean, no dispatch, caps frozen, no Magma/R3.

## Ref check (canonical target absent)

- At lane start: branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  HEAD `b314a9f`, origin ref `b314a9f0eae6c5510b9d923a23749f57119fcc8b`.
  `git ls-tree HEAD drafts/h2_coleman_t8_promotion.lean` and the same
  on `origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2`: empty;
  file absent from working tree. Confirms lane116's statement.
- Head moved during this lane (concurrent commit, not this lane):
  `35a99e1` ("Moonshots230-239…"), origin ref
  `35a99e143533e9d8889a6bad90a02e38dd04128c` = local HEAD.
  Rechecked: canonical target still absent from `git ls-tree HEAD`,
  from origin ref tree, and from working tree.
- Therefore dispatch is **NOT-RUN gated**: dispatching
  `drafts/h2_coleman_t8_promotion.lean` now would guard-refuse or
  check wrong/absent bytes (vacuous). No slot was dispatched.

## Emission (canonical content, lane117 scope name)

```
PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane116_coleman.py \
  --out drafts/lane117_coleman_t8_promotion.lean
# WROTE ... (fused layer, UNCHECKED lane116 scope copy; promotion still owed) EXIT:0
PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane116_coleman.py --check \
  --out drafts/lane117_coleman_t8_promotion.lean
# CHECK OK byte-identical EXIT:0   (rerun after head moved to 35a99e1: still OK)
cmp drafts/lane117_coleman_t8_promotion.lean \
    drafts/lane116_coleman_fused.lean.txt
# CMP_BYTE_IDENTICAL
```

- `drafts/lane117_coleman_t8_promotion.lean`: 378 lines, 15559 bytes,
  sha256 `cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b`
  — identical to `drafts/lane116_coleman_fused.lean.txt`.
- `drafts/lane117_coleman_verify.py`: adapted by copy from
  `lane116_coleman_verify.py` (same 74 checks; only docstring,
  FUSED path → lane117 `.lean`, and RESULT name changed; generator
  module remains `lane116_coleman.py`). Light Python rerun:
  `RESULT lane117_coleman_verify checks=74/74 failed=none
  fused_sha256=cdf94c94…ae51b lean_checked=0 promotions=0 EXIT:0`.
  Lane116 verifier also rerun on its own artefacts: 74/74 EXIT:0.
- Header inside the emitted file still says "lane116 scope copy,
  UNCHECKED. GENERATED; do not hand-edit." That is truthful
  provenance for the rename route below; do not hand-edit it.

## Apply-ready rename / commit / dispatch (for main, under approval)

Route A (rename, byte-preserving — the prep this lane made):

```
cp drafts/lane117_coleman_t8_promotion.lean \
   drafts/h2_coleman_t8_promotion.lean
sha256sum drafts/h2_coleman_t8_promotion.lean
# must be cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b
PYTHONDONTWRITEBYTECODE=1 python3 drafts/lane116_coleman.py --check \
  --out drafts/h2_coleman_t8_promotion.lean   # CHECK OK byte-identical
# commit + push drafts/h2_coleman_t8_promotion.lean
# (plus lane117 artefacts if main wants them banked), then GATE:
git fetch origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
git ls-remote origin refs/heads/Goormaghtigh.goormaghtigh_conjecture.R1.H2
git ls-tree origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  drafts/h2_coleman_t8_promotion.lean
# dispatch ONLY if that ls-tree line is non-empty on the pushed ref:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/h2_coleman_t8_promotion.lean \
  -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Route B (canonical generator, lane116's sequence — do not mix with A):
apply the lane116 diff to `drafts/gen_t8_promotion.py`, emit
`drafts/h2_coleman_t8_promotion.lean` from it, `--check`, commit+push,
same ls-tree gate, same dispatch. If header/generator wording changes,
bytes/sha will differ from `cdf94c94…ae51b`: record the new sha and
rerun the 74-check verifier retargeted before dispatch; do not quote
the lane117 sha for Route B bytes.

Acceptance (either route): `slot.log` shows the target
`drafts/h2_coleman_t8_promotion.lean`, the pushed head that contains
it, and `EXIT:0`. Lean kind emits **no RESULT line** — do not invent
or quote one. Wrong-ref or target-absent runs are vacuous, not PASS.
Finite body is byte-unchanged from lane115/116, so Check A
(`drafts/h2_coleman_t8_finite.lean`, same dispatch form) is owed only
if main has no banked finite Lean check at those bytes. Only after
Check B `EXIT:0`: axioms scratch (`#print axioms`, not in emitted
file) + exec §4.2 mutations 1–6 (+ gateE/vKnownDim/deltaR/sign-swap),
each mutation target committed before its own dispatch. Residual
Lean risks from lane116 (omega dvd/cast, `decide +kernel` head?
conjunction, `mul_eq_zero` under Ring/Linarith-only imports, cond2
kernel cost) are exactly what the slot decides; any failure =
fix in generator, regenerate, never hand-edit output.

RESULT lane117_coleman head_start=b314a9f head_recheck=35a99e1 canonical_on_ref=0 canonical_in_tree=0 emitted=drafts/lane117_coleman_t8_promotion.lean lines=378 bytes=15559 sha256=cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b emit=OK check=OK cmp_vs_lane116_fused=byte_identical verify=74/74 lane116_verify_rerun=74/74 gha_dispatch=NOT-RUN_canonical_not_on_pushed_ref lean_checked=0 labels=11/11_presence_only row98_owed=1 true_ann=0 promotions=0 closes=0 EXIT:0

## Friction footer
- Trouble: head moved `b314a9f`→`35a99e1` mid-lane; a ref check quoted
  from lane start would have been stale at report time. Rule: recheck
  `ls-remote` + `ls-tree` on the pushed ref immediately before the
  dispatch decision/report, and quote both heads when they differ.
  Measure: recheck done, canonical still absent, `--check` still OK.
- Trouble: rename route preserves a header saying "lane116 scope
  copy", which looks wrong in the main tree but is the honest
  provenance; hand-editing generated output to fix cosmetics would
  break the byte-check. Rule: either accept the header (Route A) or
  regenerate via canonical generator (Route B) and re-verify new sha;
  never mix.
- Guessed: Route A header acceptable to main for Check B. Not
  verified: Lean compilation, label mathematics, alpha0-disjunct
  sufficiency, package layer, row 98.
