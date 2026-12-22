# swarm121 — t18 enlarged bridge resplit spec

Head: `3204691`. Source inspected (grep/wc only, no Lean/GHA/git):
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`.
Failure to fix: t18 enlarged bridge GHA run ~48 min, no artifact,
no EXIT — so it is unknown which `decide` hung, OOMed, or hit the
job timeout. The resplit's first job is fault localisation; its
second is parallelism. Do NOT re-dispatch the monolith same-shape.

## 1. Anatomy (measured)

- Whole file: 5,968 lines, 1,157,405 bytes, 81 `theorem`, 80 `def`,
  namespace `GoormaghtighH2StollCond2` (line 325–5911).
- Everything before t18 (C7/C13/t6/t8/t5/C19/t12/t14/t10/t11/t4 +
  enlarged C13, t15): lines 1–1738. This part is NOT the problem
  and must not be rechecked in any t18 slot.
- t18 block: lines 1739–5911 = 1,058,466 bytes = **91.5% of file**.
  - `sigmaCols18` 1739, `sigmaD0_18` 1755, `gammaCoords18Enlarged`
    1760, `pi2Gamma18Enlarged` 1777–3830 (~2,054 lines),
    `imSigma18` 3831–5882 (~2,052 lines). The two big defs are
    literal lists of 2,048 rows × 37 `Bool` each.
  - Only 4 t18 theorems, all `decide +kernel` (5883–5909):
    1. `shape_t18_enlarged` — incl. `pi2Gamma18Enlarged.Nodup` and
       `imSigma18.Nodup` (2,048² pairwise row comparisons ×2,
       kernel-side: prime suspect #1).
    2. `span_gamma_t18_enlarged_eq_univ` — `allCoeffs 11` = 2,048
       combos through `combo gammaCoords18Enlarged` (suspect #2).
    3. `cond1_t18_enlarged` — same 2,048-combo enumeration.
    4. `cond2_t18_im_eq_pi2Gamma_enlarged` — `imSigma18 =
       pi2Gamma18Enlarged`, 2,048×37 literal equality (suspect #3;
       cheapest of the four in principle, but kernel must unfold
       both 1 MB literal terms).
- Common prelude actually needed by t18: lines 325–380 only
  (`xorVec`, `combo`, `allCoeffs`, `zero37`). Every shard below
  carries this prelude verbatim; no shard imports the monolith.

## 2. Split design

Redefine the two big lists as concatenations of 8 chunks of 256
rows: `pi2Gamma18Enlarged = pi18_0 ++ … ++ pi18_7`, likewise
`imSigma18 = im18_0 ++ … ++ im18_7`, chunk *k* = rows
256k…256k+255 of the current literal, in order, byte-identical
rows. Then every headline fact is assembled from chunk lemmas by
congruence/list lemmas — **no `decide` ever touches 2,048 rows**.

Shards must be importable modules (or the heavy-slot workflow must
cache/reuse their `.olean`s): if assembly is done by textual
concatenation into one file, all chunk `decide`s re-elaborate in
one process and the monolith failure returns. Main to confirm the
slot workflow supports module targets + olean artefacts before
Phase 1; if it only runs single-file `lean <file>`, shards still
localise failure and parallelise, but assembly (target AS below)
then needs the olean route or stays owed — do not fake it by
concatenation.

### Targets (each = one heavy slot, parallel unless noted)

| id | file (drafts/) | contents | theorem(s) |
|---|---|---|---|
| A1 | `swarm121_t18_core_span.lean` | prelude + `sigmaCols18`,`sigmaD0_18`,`gammaCoords18Enlarged` (1739–1776) | `span_gamma_t18_enlarged_eq_univ` only |
| A2 | `swarm121_t18_core_cond1.lean` | same core defs | `cond1_t18_enlarged` only |
| A3 | `swarm121_t18_core_shape.lean` | same core defs | small shape: col lengths, `sigmaCols18.length=11`, gamma lengths/`=11` |
| B0–B7 | `swarm121_t18_eq_chunk{k}.lean` | prelude-free: `pi18_k`, `im18_k` literals (256×37 each) | `im18_k = pi18_k` by `decide +kernel` |
| C0–C7 | `swarm121_t18_shape_chunk{k}.lean` | `pi18_k`, `im18_k` literals | per chunk: lengths =256, all rows length 37, `pi18_k.Nodup`, `im18_k.Nodup` |
| D0–D6 | `swarm121_t18_disjoint_{j}.lean` | chunk pairs (see below) | pairwise `List.Disjoint` for 4 pairs each |
| AS | `swarm121_t18_assembly.lean` | imports A/B/C/D modules; **no big literals, no big decide** | re-derive `shape_t18_enlarged`, `cond2_t18_im_eq_pi2Gamma_enlarged` from chunk lemmas; re-export span/cond1 |

- D targets: `Nodup` of a concatenation needs chunk-internal
  Nodup (C) + pairwise disjointness of the 8 chunks: 28 pairs per
  list. Since B proves `im18_k = pi18_k`, disjointness for pi
  chunks transports to im chunks — do pi only: 28 pairs, bundled
  4 pairs/target = D0–D6, each pair a 256×256 disjointness
  `decide +kernel`. (If rows turn out globally sorted, a cheaper
  sortedness bridge can replace D entirely — check row order in
  the generator artefact before writing D; do not assume it.)
- AS proof obligations are pure list algebra: length of `++`,
  `∀ v ∈ l₁ ++ l₂`, `List.Nodup_append` (needs C + D),
  congruence of `++` over B0–B7 for cond2 equality. If any AS step
  needs a `decide` over >256 rows, the split has failed — stop
  and report, don't push it through.
- Chunk files B/C/D duplicate literal rows across targets (same
  256 rows appear in B_k, C_k, and D pairs). That duplication is
  deliberate: slots are independent, no slot waits on another's
  olean except AS. Total literal volume across slots ~3× the
  monolith's t18 block, but max single slot ≈ 2×256×37 Bools
  ≈ 1/8 of one big def — well inside slot memory/time if the
  monolith failure was scale, and diagnostic if it wasn't.

## 3. Dispatch order (all `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`)

1. **Pilot (3 parallel): A1, B0, C0.** These price the three
   suspect classes (2,048-combo enumeration; 256-row equality;
   256-row Nodup) before fanning out 26 slots. Gate: if B0 or C0
   exceeds ~10 min or OOMs, re-chunk to 16×128 rows (B/C/D counts
   double, D pairs 120 — then switch D to sortedness bridge or
   16-row sub-chunking) instead of dispatching the rest.
   If A1 alone hangs, span/cond1 need their own resplit
   (split `allCoeffs 11` by first 3 coefficients into 8×256
   sub-enumerations) — separate spec, do not improvise in-slot.
2. **Fan-out (parallel): A2, A3, B1–B7, C1–C7, D0–D6.**
3. **Assembly (last, alone): AS**, only after every A/B/C/D slot
   has banked RESULT+EXIT (below). AS green = t18 enlarged bridge
   checked; only then quote cond2 t18 as Lean-checked.

Per-slot requirements (non-negotiable, from the 48-min no-artefact
failure):
- slot.log must contain `RESULT` and `EXIT:<code>` lines; a run
  without them is vacuous/failed regardless of GHA colour.
- Artefact upload `if: always()` (log + olean if produced), so a
  timeout/OOM still leaves evidence of where it died.
- Explicit per-slot timeout ≤25 min (pilot ≤15 min): a shard that
  needs longer is mis-sized, and finding that out in 15 min with a
  log beats 48 min without one.
- Wrong-ref runs are vacuous: dispatch ref exactly
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- Caps frozen; no `native_decide` substitution to make a shard
  pass (axiom gate would reject it downstream anyway).

## 4. What this does not do

- Does not close t18 mathematically: cond2-as-list-equality still
  needs the S1c layer to become cond2 for every q-set, and
  saturation/iso/Coleman fusion remain owed per STATUS. This spec
  only converts one opaque 48-min failure into ≤27 small,
  individually bankable checks.
- Does not touch the pre-t18 part of the monolith (lines 1–1738);
  if that part still needs a check, it is a separate slot, never
  bundled with a t18 shard.
- Generator: chunk files must be emitted by script from the
  existing literals (row-order preserving), with a row-count +
  hash check per chunk against
  `drafts/swarm111_t18_orbit_cond2_verify.json` pins, so the split
  cannot silently permute rows. Hand-copying 4,096 rows is banned.

## Friction footer

- Slowed by: an `awk` byte-count with a missing filename argument
  blocked on stdin and backgrounded (~12 s lost); recovered via
  poll/kill. Also the monolith's own header already flagged
  "Size risk: 2048x37 enumerations" (line 251) — the risk was
  known, the split just wasn't pre-built before dispatch.
- Guessed: failure is scale/kernel-reduction in one of the 4 t18
  `decide +kernel`s (Nodup most likely), not false data — Python
  verifier artefact exists; pilot A1/B0/C0 is designed to falsify
  this cheaply. Chunk size 256 is a guess priced by the pilot,
  with 128 pre-registered as fallback. Assumed heavy slots can be
  made to emit RESULT+EXIT + always-upload artefacts; if the
  workflow can't, that workflow fix precedes Phase 1.
- Rule that would help: any single Lean file >~250 KB or any
  `decide` over >512-row literals must ship with a pre-written
  shard spec and a pilot slot before its first GHA dispatch; and
  every heavy-slot workflow uploads slot.log `if: always()` —
  a 48-min run with no artefact/EXIT should be impossible by
  construction, not diagnosed after the fact.
