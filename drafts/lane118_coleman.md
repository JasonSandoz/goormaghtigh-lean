# lane118-7 — Coleman canonical rename / commit-ready staging (dispatch NOT-RUN)

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann=0.**
Canonical target is determined and staged byte-identically, but it is
**not on the ref**, so no GHA slot was dispatched. Fused Lean remains
UNCHECKED; labels 11/11 are presence/digest only. Even a future slot
`EXIT:0` would only Lean-check this labelled file — label discharge,
row 98, and package terms remain owed, so promotion is not automatic.

Scope written: only `drafts/lane118_coleman_*`. No commit/push, no
local Lean, no dispatch, caps frozen, no R3/Magma.
`drafts/lane116_coleman.md` read only (others' uncommitted mods untouched).

## Canonical filename/location (repo conventions)

**`drafts/h2_coleman_t8_promotion.lean`**

- `drafts/gen_t8_promotion.py` (on HEAD) line 2: "Generate
  `drafts/h2_coleman_t8_promotion.lean`", and its `--out` default
  (line 751) is exactly that path.
- Sibling finite layer on HEAD: `drafts/h2_coleman_t8_finite.lean`;
  same `drafts/h2_*` bridge convention as
  `drafts/h2_coleman_gate_bridge.lean`,
  `drafts/h2_stoll_cond2_bridge.lean`, `drafts/h2_phi_t10_bridge.lean`.
- Not repo root: root `h2_coleman_*_bridge.lean` files are the older
  p3/p5/exact3 bridges; the t8 generator+finite pair lives in `drafts/`.

## Ref check (dispatch gate fails — NOT-RUN)

- Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  HEAD `40163f3bccb1e35587e27d4f14aafc05dc0815ea` = origin ref
  (`git ls-remote` same sha).
- `git ls-tree HEAD drafts/h2_coleman_t8_promotion.lean`: **empty**
  (exit 0, no line); file also absent from working tree.
- Therefore dispatch now would guard-refuse (`test -f` in
  heavy-slot.yml) or be vacuous. **Dispatch: NOT-RUN, canonical not
  on ref.** Promotions stay 0.

## Staging copies (this lane, hash-verified)

| Staged file | Source | sha256 | Size |
|---|---|---|---|
| `drafts/lane118_coleman_t8_promotion.lean` | `drafts/lane117_coleman_t8_promotion.lean` (= lane116 fused txt, both on HEAD, blob `a48f2d25…`) | `cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b` | 378 lines, 15559 B |
| `drafts/lane118_coleman_gen_t8_promotion.py` | `drafts/lane116_coleman.py` verbatim | `729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b` | 1164 lines, 54931 B |
| `drafts/lane118_coleman_verify.py` | lane117 verifier retargeted (FUSED path + RESULT name only; same 74 checks, generator module still lane116) | — | 154 lines, 6433 B |

Checks rerun (light Python, `PYTHONDONTWRITEBYTECODE=1`):

```
cmp lane118 lean vs lane117 lean        # byte-identical
cmp lane118 gen  vs lane116_coleman.py  # byte-identical
python3 drafts/lane118_coleman_verify.py
# RESULT lane118_coleman_verify checks=74/74 failed=none
#   fused_sha256=cdf94c94…ae51b lean_checked=0 promotions=0 EXIT:0
python3 drafts/lane116_coleman_verify.py   # also 74/74 EXIT:0
python3 drafts/lane118_coleman_gen_t8_promotion.py --check \
  --out drafts/lane118_coleman_t8_promotion.lean
# CHECK OK byte-identical EXIT:0
```

Header inside the emitted Lean still says "lane116 scope copy,
UNCHECKED. GENERATED; do not hand-edit." Accept verbatim (honest
provenance, preserves `cdf94c94…`); never hand-edit generated output.

## Exact coordinator commit file list (canonical paths)

Commit **exactly these two** canonical files (under Jason's
commit/push approval; lane118 staging files are not needed for the
slot and are excluded from this list to avoid duplicates):

1. `drafts/h2_coleman_t8_promotion.lean` — new, from
   `drafts/lane118_coleman_t8_promotion.lean`, sha256 `cdf94c94…ae51b`.
2. `drafts/gen_t8_promotion.py` — replace HEAD version
   (sha256 `bc8716b9…`, fused mode still refuses) with
   `drafts/lane118_coleman_gen_t8_promotion.py` verbatim
   (sha256 `729b8ca9…`), so the canonical file is reproducible on-ref:
   `python3 drafts/gen_t8_promotion.py --check --out drafts/h2_coleman_t8_promotion.lean`
   must print CHECK OK. Committing file 1 alone would dispatch fine
   but leave a refusing generator on the ref — do not do that.

Known cosmetic debt, deliberately not fixed here: the staged
generator's docstring still calls itself a refusing skeleton
(inherited from lane116). Fixing it changes generator sha (not the
emitted Lean, expected) — if coordinator fixes it, re-run `--check`
+ 74/74 verifier and record the new generator sha before dispatch;
do not mix that edit into the byte-identical rename unrecorded.

Coordinator sequence:

```
cp drafts/lane118_coleman_t8_promotion.lean drafts/h2_coleman_t8_promotion.lean
cp drafts/lane118_coleman_gen_t8_promotion.py drafts/gen_t8_promotion.py
sha256sum drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
# cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b
# 729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b
PYTHONDONTWRITEBYTECODE=1 python3 drafts/gen_t8_promotion.py --check \
  --out drafts/h2_coleman_t8_promotion.lean   # CHECK OK byte-identical
git add drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
# commit + push (coordinator, under approval), then GATE below
```

## GHA dispatch — ONLY after canonical lands on the pushed ref

```
git fetch origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
git ls-tree origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  drafts/h2_coleman_t8_promotion.lean drafts/gen_t8_promotion.py
# dispatch ONLY if both lines are non-empty on the pushed ref:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/h2_coleman_t8_promotion.lean \
  -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: `slot.log` shows target
`drafts/h2_coleman_t8_promotion.lean`, the pushed head containing it,
and `EXIT:0`. Lean kind emits no RESULT line — do not quote one.
Wrong-ref/target-absent runs are vacuous, not PASS. Residual Lean
risks the slot decides (lane116): `omega` dvd/cast, `decide +kernel`
head? conjunction, `mul_eq_zero` under Ring/Linarith-only imports,
cond2 kernel cost; alpha0-unit/c_e polygon gate is label theory
(alpha0 disjunct only, c_e polygon not computed/claimed), not
discharged by this file. Any slot failure = fix generator, regenerate,
never hand-edit. Only after `EXIT:0`: axioms scratch + exec §4.2
mutations, each target committed before its own dispatch.
Promotions=0 until then — and not automatic after (see verdict).

RESULT lane118_coleman head=40163f3 canonical=drafts/h2_coleman_t8_promotion.lean canonical_on_ref=0 canonical_in_tree=0 staged_lean=drafts/lane118_coleman_t8_promotion.lean lines=378 bytes=15559 sha256=cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b cmp_vs_lane117=byte_identical staged_gen_sha256=729b8ca9b23ffb0b69a659edcc6a86eee207810898907d9f4853435eaa63ae3b gen_check=OK verify=74/74 lane116_verify_rerun=74/74 commit_files=2 gha_dispatch=NOT-RUN_canonical_not_on_ref lean_checked=0 labels=11/11_presence_only row98_owed=1 true_ann=0 promotions=0 closes=0 EXIT:0

## Friction footer
- Trouble: lane117 already staged this rename; lane118's value is
  only the fresh ref check at `40163f3` + the 2-file commit list
  (lane117 Route A was 1-file, leaving the refusing generator).
  Rule: rename plans must include the generator that reproduces the
  canonical bytes, or state the reproducibility gap explicitly.
  Measure: staged gen `--check` OK against staged lean.
- Trouble: canonical name had to be re-derived from generator
  docstring/default + sibling finite file; no single registry.
  Rule: quote those two pins in every rename plan (done above).
- Guessed: coordinator accepts "lane116 scope copy" header +
  stale generator docstring verbatim for this commit. Not verified:
  Lean compilation, label mathematics, alpha0-disjunct sufficiency,
  package layer, row 98.
