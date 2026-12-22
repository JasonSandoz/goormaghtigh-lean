# lane123-8 t18 enlarged bridge/cond2 — A2 cond1 DISCHARGED, A3 emitted

Verdict: H2 OPEN, closes=0, delta_paid=t9 only. Real row closed:
t18 A2 `cond1_t18_enlarged` Lean-checked EXIT:0. This does not
close t18/H2 (A3/D/AS assembly + S1c consumption remain).
Brief state was stale: maxRecDepth chunk0 blocker was already
fixed (B0–B7 8/8, lane117_t18b), nodup_pi 8/8 done (lane122_t18),
A1 span assembly + C-shape 8/8 done (lane117_t18c). Next row was
A2 cond1, on ref but never dispatched — dispatched as-is, no edit.

RESULT lane123_8_t18bridge A2_cond1_run=51174872995_EXIT0_11s head=88b7b30 maxRecDepth_fix=not_needed A3_emitted_NOT_RUN_not_on_ref remaining=A3_dispatch,D,AS closes=0 delta_paid=t9_only EXIT:0

## A2 harvest

- `gh workflow run heavy-slot.yml --ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean
  -f target=drafts/swarm121_t18_cond1.lean
  -f inner_timeout_seconds=720 -f timeout_minutes=15`
  → run 51174872995, head
  `88b7b30458276f634caaedf05414a2ef71d23f66` (= local/remote head),
  created 2026-12-22T21:30:21Z, completed success 21:32:34Z.
  https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/51174872995
- slot.log (via `gh run view --log`): `target:
  drafts/swarm121_t18_cond1.lean`, `head: 88b7b30…`,
  `elapsed_seconds: 11`, `EXIT:0`. Lean kind emits no RESULT
  token (lane117); acceptance = target+head+EXIT:0, satisfied.
  File sha256 `806603cd…25384` = swarm125 pinned value.
- Theorem: `cond1_t18_enlarged : ∀ c ∈ allCoeffs 11,
  combo sigmaCols18 c = zero37 → c ∈ (allCoeffs 11).map
  (combo gammaCoords18Enlarged)` by `decide +kernel`, no
  set_option in file — maxRecDepth was not a blocker here
  (11s; membership search only bites at c=0, first map element).

## Exact rows census (crack104d 21-target resplit)

Done (slot EXIT:0 banked in lane reports):
- A1 span: lane116 a1 inv_eq/inv_len/mem_lemma/assembly 4/4
  (51148525044/51148539183/51148556650/51148574359).
- A2 cond1: 51174872995 (this lane).
- B0–B7 eq_chunk{k} im=pi: 8/8 (lane117_t18b; B0 51140591008,
  B1–B7 51148263484–51148367489).
- C0–C7 shape lengths: 8/8 (51148382244–51148504584).
- C nodup_pi: 8/8 lane122 code-segment form
  (c0 51168286359, c1–c7 51168875296–51168936985, axioms
  [propext, Quot.sound]); nodup_im dropped, follows from B eq.

Remaining:
- A3 core shape (shape conjuncts 1–4): emitted this lane as
  `drafts/lane123_8_t18bridge.lean` (6,826B, sha256
  `3c17b39c…c580c`, defs verbatim slice of cond1 shard,
  `shape_t18_enlarged_core`, scoped `set_option maxRecDepth
  10000`); verifier `drafts/lane123_8_t18bridge.py` EXIT:0
  (sigma 11×37, gamma 11×11). NOT dispatched: not on ref,
  this lane no-commit — coordinator commit + same heavy-slot
  command with `-f target=drafts/lane123_8_t18bridge.lean`.
  Expected seconds (tiny decide, cf. A2 11s).
- D cross-chunk disjointness/sortedness: not emitted. Needed
  only for global `pi2Gamma18Enlarged.Nodup`/`imSigma18.Nodup`
  in AS (chunk nodups alone don't give it). crack104d §4
  sortedness-bridge preferred, D0–D6 fallback.
- AS assembly (`shape_t18_enlarged` +
  `cond2_t18_im_eq_pi2Gamma_enlarged` as single theorems):
  not emitted; cond2 equality content is B0–B7 + append
  congruence, shape content is A3+C+D, but no single Lean
  theorem states either yet, and single-file slots can't
  import the chunk files (no olean/module target) — AS needs
  either workflow module support or a segmented concatenation
  priced against the ~90s SIGTERM pattern. Do not fake by
  monolith redispatch (50969258636, 48min, no artifact).

## Friction footer
- Slowed by: brief census stale in 3 places (maxRecDepth,
  nodup, chunk0) — reconciled from lane117/122 reports before
  dispatching, avoiding duplicate slots. A3 generator first
  verify assert false-failed on `theorem ` count in header
  comment; fixed verifier to line-anchored count.
- Guessed: A3 slot seconds-scale (data 11×37/11×11, A2 analogue
  11s); A2 cost guessed cheap from c=0-only membership — borne
  out (11s).
- Rule that would help: t18 briefs should carry the crack104d
  row census (A1/A2/A3/B/C/D/AS with run ids) updated per lane;
  three lanes have now re-derived it from lane117/122 reports.
  Coordinator: commit lane123_8_t18bridge.lean+.py+.md and
  dispatch A3 same turn (commit-gate has bitten t18 repeatedly).
