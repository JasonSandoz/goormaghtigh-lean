# lane125_9 — Coleman fusion Lean cert shard (t8)

Verdict: H2 OPEN, closes=0, **promotions=0**, true_ann=0, t8 not
closed. Fusion finite claims recomputed and certified as a Lean
shard; no label discharged, gate not fully met, so no promotion.

Head verified `d2e1946` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` before work. Shared
tree: only `drafts/lane125_9_fusion.*` written, nothing committed;
`drafts/lane124_4_coleman_fusion.{md,py,lean}` read, not
overwritten. No local Lean, no Magma, caps frozen.

## Recomputation before certifying (EXIT:0)

- `drafts/lane124_4_coleman_fusion.py` rerun read-only
  (`PYTHONDONTWRITEBYTECODE=1`): 40/40, EXIT:0 — all lane124_4
  numeric claims reproduce.
- Own verifier `drafts/lane125_9_fusion.py`: **52/52, EXIT:0**.
  Independent recomputation from source data only (pinned export
  JSON sha `3beb4c57…c768`, lane117 Lean text parsed as data; no
  repo code run), plus binding of every emitted Lean literal to
  source (whitespace-insensitive containment: alpha row, log row,
  all 13 kernel rows, basis_factor pairs, alpha0-per-row, sigma
  cols/D0, qSet, all 11 digests, gate disks, lead coeffs) and
  shard hygiene (no imports, no forbidden tactics, `#print
  axioms` for all 13 theorems).
- New exact facts beyond lane124_4, all recomputed: pivot inverse
  911 mod 3^10 (`44465*911 ≡ 1`, `-40554*911 ≡ 19980`); shadow
  uniqueness brute-forced over all 59049 residues (`[19980]`
  only); L2 cleared-denominator equations
  `40554 + 49707*8192^2*44465 ≡ 0` and
  `8192^2*40554 + 11880*44465 ≡ 0 (mod 3^10)` (8192 unit mod 3,
  so clearing is legitimate); cond2 intersection in qSet order
  exactly `[0, sigmaD0]`; corollary consumption audit
  (vanishes+shape only) re-asserted.

No claim failed recomputation, so certification proceeded.

## Lean shard (UNCHECKED, not dispatched)

`drafts/lane125_9_fusion.lean` (316 lines, sha256
`4a0f4363…035519`, no imports, 9 `decide +kernel` proofs, one
`omega`, `#print axioms` ×13). Exact data embedded: alpha/log
rows, basis_factor, 13 kernel rows, alpha0-per-row, gate disks,
lead coeffs, sigmaCols/sigmaD0/qSet, 11 label digests. Theorems:
shapes; (i) P0 alpha0-unit disjunct bound to row head, unique
pass row, polygon-not-computed record; (ii) plain dot 0, hol dot
40554, all 13 kernel rows dot 0, pivot unit + inverse witness,
`shadow_unique` for any integer c (omega); L2 convention
load-bearing (weighted 49707 / inverse 11880 solve their cleared
equations, fail plain dot 58239 / 32400); mutations bind
(44465 / 22059 / pivot+1 non-unit); (iii) cond2 finite
intersection exactly `{0, sigmaD0}` via computed sigma image;
(iv) label presence 11/11 exact key order, digests distinct
(eraseDup), S1 split, **L2 absent**; `presence_not_promotion` +
`presence_without_vanishing` (presence ≠ promotion, inhabited).

Ceiling stated in-file: exact lift, S1a/S1b/S1c, alpha0-disjunct
sufficiency and every label discharge remain labelled theory;
c_e polygon NOT computed, j0 unused. Risks: `decide +kernel` on
String-digest eraseDup / Bool-list filter (same shapes as banked
lane117); `omega` shadow uniqueness; `List.getLast?`/`contains`
core names. All resolved only by the GHA slot.

## Dispatch (coordinator, after commit)

Target must be on the pushed ref first (guard refuses off-ref
targets; dispatching before commit checks wrong/absent bytes).
Commit/push the three `drafts/lane125_9_fusion.*` files (exclude
pycache/bulk), dedupe by searching recent heavy-slot runs for
this target at the pushed head, then exactly:

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane125_9_fusion.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

(`oai`/`repo_deps` omitted: workflow defaults `false`/empty, and
the shard has no imports.) Acceptance: harvested
`heavy-slot-log/slot.log` shows target + pushed head + `EXIT:0`
(lean kind emits no RESULT line; do not quote one) and 13
`#print axioms` lines with only standard axioms
(propext/Classical.choice/Quot.sound), no `sorryAx`. Even on
EXIT:0, promotions stay 0 — this certifies finite shadows only;
label discharge, exact lift, Lean mutations, row 98 and package
terms remain owed (lane124_4 scoring unchanged).

## Real vs prep

Real: every fusion numeric claim independently recomputed
(52/52) incl. brute-force shadow uniqueness and L2 cleared
equations; Lean literals machine-bound to source data. Prep:
the Lean shard itself (unchecked until GHA), dispatch card.
No math discharged beyond finite shadows, no close.

RESULT lane125_9_fusion checks=52/52 lane124_4_rerun=40/40 plain_dot=0 hol_dot=40554 shadow_c=19980_mod_3pow10_unique pivot_inv=911 kernel_rows=13_dot0 weighted=49707 inverse=11880 cond2_finite=PASS labels=11/11_presence_only L2_field=0 lean_shard=UNCHECKED_316lines_sha4a0f4363 gha_dispatch=NOT-RUN_coordinator_after_commit promotions=0 true_ann=0 closes=0 EXIT:0

## Friction footer
- Trouble: first hygiene check failed on the Lean header naming
  the forbidden tactics in prose; a whole-file forbidden-shape
  scan would flag the same. Rule: never name forbidden tactics
  in a cert shard, even to say they are absent.
- Trouble: qSet[0] emitted as `zeroVec17` (not a literal), so
  literal-binding needed a special case. Rule: emit exact data
  as literals; alias only where the binder is told.
- Guessed: shard compiles (`decide +kernel` String/Bool shapes,
  `omega`, `getLast?`/`contains`). Not verified: label
  mathematics, alpha0-disjunct sufficiency, axioms (until slot),
  Lean mutations, row 98, package layer.
