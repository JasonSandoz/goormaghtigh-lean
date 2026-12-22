# crack104d — t18 enlarged bridge resplit spec (reconciled, dispatch-ready)

Scope: this file only. No Lean run, no GHA dispatch, no git, caps frozen.
Failure to fix: GHA run `50969258636`, target
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`, head
`acb792abf7a683c12f85bda88d98048f481df59e`, created
2026-12-22T04:08:04Z, updated 04:56:21Z (~48 min), conclusion
failure, artifact none, no EXIT line banked
(`drafts/banked_20261221_t18_bridge_50969258636.log`). Void as PASS;
**do not re-dispatch the monolith same-shape.**

## 0. Correction to the brief's census/memory

Memory said "spec file never written, ~58 chunk targets proposed".
That is stale. On disk already:

- `drafts/swarm121_t18_bridge_resplit.md` — prior resplit spec
  (27 targets: A1–A3, B0–B7, C0–C7, D0–D6, AS).
- `drafts/swarm122_t18_chunk_gen.md` + `drafts/t18_chunk_gen.py` +
  `drafts/swarm122_t18_chunk_manifest.json` — generator, `--check`
  PASS banked in that file.
- Emitted chunk files (measured below): core span/cond1, 8 shape
  chunks, 8 equality chunks.
- **Not** emitted: A3 core-shape, D disjoint/sortedness, AS assembly.
- **No banked RESULT/EXIT log for any chunk target** found in
  `drafts/` — chunks exist but, as far as drafts show, none has been
  dispatched/banked yet. This spec therefore does not re-propose
  ~58 targets; it reconciles the existing 27-target plan into a
  dispatch order with exact boundaries and the three missing pieces
  specified. Supersede swarm121 only where §4–§5 say so.

## 1. Bridge file, measured this lane (grep/wc/python only)

`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`:

- **1,157,405 bytes, 5,968 lines, 81 `theorem`, 80 `def`, 0 imports**
  (standalone; header line 312: `decide +kernel`, never
  `native_decide` — the sole `native_decide` string in the file is
  that prohibition), 0 `sorry`, namespace
  `GoormaghtighH2StollCond2` lines 325–5911.
- Pre-t18 part (C7/C13/t6/t8/t5/C19/t12/t14/t10/t11/t4 + enlarged
  C13, t15): lines 1–1738. Not the problem; never bundle it into a
  t18 slot.
- t18 block: lines 1739–5911 = **1,058,466 bytes = 91.5% of file**.
  - `sigmaCols18` def 1739 (11 cols × 37), `sigmaD0_18` 1755,
    `gammaCoords18Enlarged` 1760 (11 × 11),
    `pi2Gamma18Enlarged` 1777 (rows 1779–3826: 2,048 × 37 Bool),
    `imSigma18` 3831 (rows 3833–5880: 2,048 × 37 Bool).
  - Exactly **4 t18 theorems**, all `decide +kernel`:
    1. `shape_t18_enlarged` 5883 — 9 conjuncts incl.
       `pi2Gamma18Enlarged.Nodup`, `imSigma18.Nodup`
       (2,048² kernel row comparisons ×2; prime suspect).
    2. `span_gamma_t18_enlarged_eq_univ` 5894 — `allCoeffs 11`
       (2,048 combos) through `combo gammaCoords18Enlarged`.
    3. `cond1_t18_enlarged` 5899 — same 2,048-combo enumeration.
    4. `cond2_t18_im_eq_pi2Gamma_enlarged` 5907 —
       `imSigma18 = pi2Gamma18Enlarged`, 2,048×37 literal equality.
- Common prelude t18 needs: lines 325–376 only (`xorVec` 330,
  `combo` 336, `allCoeffs` 347, `zero37` 376; other `zero*` defs
  are inert passengers in the emitted core files).

Which of the 4 decides hung/OOMed/timed out is unknown (no
artifact) — fault localisation is the pilot's first job (§5).

## 2. Chunk boundaries, by theorem (existing files measured)

Redefinition principle (swarm121 §2, kept): the two big lists are
concatenations of 8 chunks of 256 rows,
`pi2Gamma18Enlarged = pi18_0 ++ … ++ pi18_7`, likewise `imSigma18`;
chunk *k* = rows 256k…256k+255, order-preserving, generator-emitted
(hand-copying rows banned). **No `decide` ever touches 2,048 rows.**
Python-side already verified (swarm122 `--check`, EXIT:0): rows
bit-exact vs `swarm111_t18_orbit_cond2_verify.json`, pi = im as
ordered lists (hence per chunk), both lists lexicographically
sorted and Nodup, pi chunks pairwise disjoint 28/28, full-list
canonical SHA-256 (both lists)
`8f35bbb44b479c32b64fc0a5f351dd480eb9de0c36ac0b97702fd45edb1f4849`,
per-chunk hashes in `swarm122_t18_chunk_manifest.json`
(pi_sha256 = im_sha256 every chunk).

| id | file (drafts/) | size | theorem boundary |
|---|---|---|---|
| A1 | `swarm121_t18_core_span.lean` | 106 lines / 6,988 B | `span_gamma_t18_enlarged_eq_univ` only (line 101), prelude + `sigmaCols18`/`sigmaD0_18`/`gammaCoords18Enlarged`, namespace-wrapped |
| A2 | `swarm121_t18_cond1.lean` | 106 / 7,001 B | `cond1_t18_enlarged` only (line 101), same core defs |
| A3 | **to emit** `crack104d_t18_core_shape.lean` | ~106 lines | shape conjuncts 1–4 only: `∀ col ∈ sigmaCols18, col.length = 37`, `sigmaCols18.length = 11`, `∀ v ∈ gammaCoords18Enlarged, v.length = 11`, `gammaCoords18Enlarged.length = 11`, by `decide +kernel`; same core defs as A1/A2 |
| B0–B7 | `swarm122_t18_chunk{k}.lean` | 524 lines / 131,112–132,644 B each | `eq_chunk{k} : im18_{k} = pi18_{k}` (line 524) by `decide +kernel`; `pi18_{k}` def line 4, `im18_{k}` line 264, 256×37 each, **no namespace** |
| C0–C7 | `swarm121_t18_shape_chunk{k}.lean` | 536–540 lines / 131,413–133,161 B each | `shape_chunk{k}_lengths` (row lengths 37, lengths 256, both lists), `nodup_pi_chunk{k}`, `nodup_im_chunk{k}`, all `decide +kernel`; same `pi18_{k}`/`im18_{k}` literals, **no namespace** |
| D | **to emit**, see §4 | — | cross-chunk disjointness / sortedness bridge |
| AS | **to emit**, see §4 | — | assembly of `shape_t18_enlarged` + `cond2_t18_im_eq_pi2Gamma_enlarged` from A/B/C/D; re-export span/cond1 |

Theorem coverage check: shape conjuncts 1–4 → A3; conjuncts 5–9
(pi/im row lengths, lengths 2048, Nodups) → C0–C7 + D + AS list
algebra; span → A1; cond1 → A2; cond2 equality → B0–B7 + AS
congruence of `++`. Every monolith t18 theorem is covered exactly
once; nothing else is claimed.

## 3. Known defect to fix before assembly (not before pilot)

B{k} and C{k} both define top-level `pi18_{k}`/`im18_{k}` with no
namespace, and A1/A2/A3 redefine the same core names inside
`GoormaghtighH2StollCond2`. As standalone single-file slots that is
fine; as importable modules for AS it collides. Before AS, main
must pick one (spec recommendation: (a)):

(a) **Merge B{k}+C{k}** into one chunk file per k (eq + lengths +
    both Nodups over the same 256-row literals, ~133 KB, 4 small
    decides) — 8 chunk targets instead of 16, one definition of
    each literal, assembly imports 8 chunk modules + core.
(b) Namespace-wrap each emitted file (`T18Eq{k}`, `T18Shape{k}`,
    core once) and keep 16 chunk targets.

Either way AS needs the heavy-slot workflow to support module
targets + cached `.olean` artefacts; textual concatenation into one
file re-elaborates every chunk `decide` in one process and
recreates the monolith failure. If the workflow only runs
single-file `lean <file>`, A/B/C/D still localise and parallelise,
but AS stays owed — do not fake it by concatenation. Main confirms
workflow capability before Phase 2 (§5); pilot does not wait on it.

## 4. Missing pieces, specified

- **A3** as in §2 table. Emit by copying A1's def block verbatim
  (lines 1–100 shape) and replacing the theorem; no new data.
- **D — prefer sortedness bridge over 28 disjointness decides.**
  swarm122 measured both lists lexicographically sorted. Emit one
  target `crack104d_t18_sorted_bridge.lean`: per chunk, sortedness
  of `pi18_{k}` (256 rows, `decide +kernel` on a `List.Pairwise`
  /adjacent-pair formulation — formulation choice is the emitter's,
  must stay kernel-decidable at 256 rows) plus 7 boundary
  comparisons (last row of chunk k < first row of chunk k+1).
  That yields global Nodup via sortedness in AS. Fallback if the
  sortedness formulation proves awkward in Lean: swarm121's
  D0–D6 (28 pi-chunk disjointness pairs, 4 pairs/target,
  256×256 `decide +kernel` each; im transported via B). Do not
  emit both.
- **AS** `crack104d_t18_assembly.lean`: imports core + chunk (+D)
  modules, **no big literals, no `decide` over >256 rows**.
  Obligations are pure list algebra: length of `++`,
  `∀ v ∈ l₁ ++ l₂`, `List.Nodup_append` (needs C + D) or the
  sortedness route, `++`-congruence over B0–B7 for cond2.
  Restates `shape_t18_enlarged` and
  `cond2_t18_im_eq_pi2Gamma_enlarged` with monolith-identical
  statements (definitions of the full lists as chunk
  concatenations must be proved equal to / defined as such —
  statement drift here voids the whole resplit). If any AS step
  needs a big `decide`, the split has failed: stop and report.

## 5. Dispatch order and acceptance (every slot)

All dispatches `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
(wrong-ref runs are vacuous). Per slot, non-negotiable:

- `slot.log` contains `RESULT …` and `EXIT:<code>` lines; a run
  without them is failed/vacuous regardless of GHA colour.
- Artefact upload `if: always()` (slot.log + `.olean` if produced),
  so timeout/OOM still leaves evidence — the 48-min no-artefact
  failure must be impossible by construction.
- Explicit timeout: pilot ≤15 min, fan-out ≤25 min. A shard needing
  longer is mis-sized; learn that in 15 min with a log.
- No `native_decide` substitution, no cap raises (caps frozen).
- Acceptance per target: `RESULT <id> PASS … EXIT:0` banked in
  drafts; only then is that chunk quotable as Lean-checked.
  t18 enlarged bridge is checked only when AS banks PASS; until
  then cond2 t18 remains unquoted, `delta_paid=0`, `closes=0`.

Phases:

1. **Pilot (3 parallel): A1, B0, C0.** Prices the three suspect
   classes (2,048-combo enumeration; 256-row equality; 256-row
   Nodup) before fanning out. Gates: if B0/C0 >~10 min or OOM,
   re-chunk 16×128 (generator parameter, hashes re-pinned) instead
   of dispatching the rest; if A1 alone hangs, span/cond1 need
   their own resplit (split `allCoeffs 11` by first 3 coefficients
   into 8×256 sub-enumerations) — separate spec, do not improvise.
2. **Fan-out (parallel): A2, A3, B1–B7, C1–C7** (or merged
   chunk1–7 under §3(a)), **D**. Heavy slots parallel per
   kind+target per standing rule.
3. **Assembly (last, alone): AS**, only after every A/B/C/D slot
   has banked RESULT+EXIT:0 and §3's module/olean question is
   resolved affirmatively.

Target count: 21 (A1–A3, B0–B7, C0–C7, D-sorted, AS) as emitted,
13 under merge §3(a), 27 under D-fallback. Not ~58.

## 6. What this does not do

- Does not close t18 mathematically: cond2-as-list-equality still
  needs the S1c layer to become cond2 for every q-set;
  saturation/iso/Coleman fusion remain owed. This converts one
  opaque 48-min failure into ≤21 small, individually bankable
  checks and localises the fault.
- Does not touch lines 1–1738 of the monolith; if that part still
  needs a check it is a separate slot, never bundled with a t18
  shard.
- No Lean/GHA/git action taken by this lane; dispatch is main's,
  under Jason's standing heavy-slot approval and ref rule.

RESULT crack104d_t18_bridge_resplit SPEC_WRITTEN bridge=1157405B/5968lines/81thms t18_block=91.5% targets=21(13_merged/27_Dfallback) missing=A3,D,AS pilot=A1,B0,C0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: brief/memory census was stale in two places (spec
  "never written" — swarm121 spec + swarm122 generator + 18 chunk
  files already on disk; "~58 targets" — actual plan 21–27), so
  first pass was reconciling existing artefacts instead of writing
  from scratch. Also one measurement script exited 2 on a trailing
  `ls` of the not-yet-emitted files (data unaffected).
- Guessed: failure is scale/kernel reduction in one of the 4 t18
  `decide +kernel`s (Nodup most likely), not false data — Python
  verifier + generator `--check` both pass; pilot A1/B0/C0 falsifies
  cheaply. 256-row chunk size is a guess priced by the pilot, 128
  pre-registered as fallback. Sortedness-bridge formulation assumed
  kernel-decidable at 256 rows; D0–D6 fallback specified if not.
- Rule that would help: swarm briefs should carry a "check drafts/
  for swarmNNN predecessors before writing" line with the newest
  known swarm number — memory census lagged disk by ~10 swarm
  rounds here, and a from-scratch spec would have duplicated
  swarm121/122 and contradicted emitted chunk files. Keep swarm121's
  rule too: any Lean file >~250 KB or `decide` over >512-row
  literals ships with a pre-written shard spec + pilot before first
  dispatch, and heavy slots always upload slot.log `if: always()`.
