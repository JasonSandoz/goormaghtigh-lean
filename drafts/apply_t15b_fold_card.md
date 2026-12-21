# t15 B fold card — apply when GHA run lands (swarm3 10/10, 2026-12-21)

Scope ONLY this file. NO Lean/git/heavy CAS run by author.
This card tells main exactly how to fold the t15 B subset-diag
result the minute it lands; it folds nothing itself.

## 0. What is in flight (at writing)

- Run **50850926820**: `kind=python
  target=drafts/t15_b_gha_wrapper.py`, timeout_minutes=60
  (job headroom only), dispatched 2026-12-21 ~08:51 PST,
  head `cabb6b7`. Wrapper chain: toy cap600 → calib y0=16
  cap600 → tree reps 16,32 **N=6200 ceiling, cap1800
  frozen**, gp-timeout 600, export DISCARD, no verifier.
- Authorisation: Jason 2026-12-21 08:15 PST "Defaults go"
  (`3:B+C`), N ceiling 6200 set by main on Jason's "Your
  choice". EXIT:4 at 6200 authorises **no** rerun/higher N.
- Labels ride every number, whole: **GRH-conditional**
  (certifyMode=0/certifyResult=0, certify unattempted),
  cond1=1, s=kerDim=5, kerSigmaDim=0, isoUsed=0,
  kerDimUpper=5, slack=7, Stage-1/halving subset-diag,
  not true-Ann. Prior measured: full tree N=3460 EXIT:4,
  rep32 depth1 hidden loss 4024 > budget 3392, true
  Lmax ≥ 4024 censored. No t15 cond2 claim exists. H2 OPEN,
  leaf R1.H2.R1.H1 (Branch A) first; nothing solved,
  nothing uploadable to Left to Solve from this slot.

## 1. Fetch + verify bundle (before quoting anything)

1. `gh run view 50850926820 --json status,conclusion,headSha`
   — headSha must be the dispatch head; conclusion alone is
   **not** acceptance (GP/driver can exit 0 on failure;
   missing RESULT = failure).
2. `gh run download 50850926820 -n heavy-slot-log -D /tmp/t15b`
   Artefact must contain `slot.log` plus wrapper outputs
   `t15b_toy.log`, `t15b_calib.log`, `t15b_tree.log`,
   `stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json`
   (DISCARD may be absent on EXIT:4/124 — absence is data,
   record it, do not treat as artefact loss without checking
   slot.log tail).
3. Grep slot.log for: `head:`, apt gp version line,
   `memGateB=SUBSTITUTED-GHA` readings, pin sha256 lines
   (driver `5aacec3d…a7f9`, helper `a5143aeb…da07`, Selmer
   `ab734961…c3`), `GATE OK cond1=true … GRH-conditional`,
   normAudit ref verbatim, per-step `EXIT:`, tree `RESULT`
   (or its absence), `elapsed_seconds`, peak RSS
   (`Maximum resident set size`).
4. Any pin drift / `GRH=unknown|0` / preflight EXIT:2 =
   provenance drift: quote nothing, adjudicate first; never
   answered by `--force` or editing cond1.

## 2. Extraction (read-only, whatever the EXIT)

From `t15b_tree.log`, exactly as pre-registered in
`drafts/t15_b_launch_exact.md` §3 step 4:

- NODE max `loss_from_N` by rep/stage/depth (top 10);
- deepest depth per rep (rep32 must reach ≥ rep16 terminal
  depth, else binding path unexercised — say so);
- Lmax candidate = max(NODE max, embedded deg_w=14=g
  `loss_from_N=`, 6200 − abs_prec) — **never NODE max
  alone** on EXIT:4;
- Y16 vs Y32, `stable=`, subset depth/|Y| if present;
- wall seconds per step, peak RSS, NODE count.

## 3. Pre-registered readings (do not re-derive in-slot)

- **EXIT:0 + RESULT `cond2=1 … N=6200/6210 stable=1
  calib=1 GRH=1 isoUsed=0`:** proves ONLY measured Lmax
  over reps 16,32 (both stability trees), Y16=Y32 +
  N/N+10 stability on those reps, subset depth/|Y|.
  Prices prod **Np = ceil10(68 + Lmax + 15)**; full-tree
  wall ~1750–3100s at Np≈5100–5900 ⇒ prod needs cap
  decision (fresh Jason decision) or C1 split-tree/
  per-class-N verify landed first (C1 dedup UNSOUND
  standalone). Does **not** prove t15 cond2, full-disk
  constancy, Lmax_subset = Lmax_full, GRH removal,
  true-Ann, or closure. `cond2=1 constancy=mod4` tokens
  are subset-scoped driver labels — never quoted without
  "subset-diag reps16,32 export-discarded" in the same
  sentence. Successor (direct prod vs full diag) is a
  fresh sheet + decision, never auto-queued; B EXIT:0
  does not authorise Np > 6200.
- **EXIT:4:** hidden loss > 6132; slope-scaled transfer
  (~7000–7500) corroborated, absolute-increment
  (5040–5829) falsified. N ceiling reached: **no rerun
  at higher N under defaults**; structural route / A′
  cap raise / Coleman p=11 backup = fresh Jason decision
  with the extracted number in hand. Precision
  exhaustion, never a cond2 failure.
- **EXIT:124 / missing RESULT:** wall-censored; fold NODE
  max + deepest rep/depth/path as partial censored data;
  C1 split/dedup mandatory before any full-tree attempt;
  no in-slot cap extension, no silent rerun.
- **Y16≠Y32 or stable=0:** stop-and-report, major
  finding; never `--allow-partition-union`; not a cond2
  failure claim (subset scope).
- **Toy/calib failure (pre-tree):** chain stopped;
  reading is pin/calibration normalisation at y0=16,
  not loss/cond2; fallback needs its own sheet, no
  `--disk-reps` improvisation.

## 4. Fold targets (same turn as the reading)

1. `STATUS.md` top fold + `drafts/status_2217.md` (one
   live sheet; supersede in place, do not stack): run id,
   head sha, EXIT, RESULT verbatim, Lmax/depth/per-rep
   losses, wall, peak RSS, labels whole, next decision
   priced. DISCARD export is audit trail, never a STATUS
   cond2 row.
2. `plan.md` / `OBLIGATIONS.md` / `README.md` only if the
   reading moves a queue item or obligation (prod Np
   pricing, C1 gate, structural fork) — material changes
   only, per agents.md.
3. `agents.md` friction line if the fold hit a new trap
   (artefact shape, wrapper exit masking, label leak).
4. Commit/push the fold only within Jason's approval
   scope (continuing authorised H2 queue work); report
   hash. No LTS upload: no leaf is solved by this slot.
5. Replacement work launched same turn (never-stop):
   EXIT:0 → prod/C1 decision sheet + t18 diag arming
   (N band re-fixed from B); EXIT:4/124 → structural-loss
   sheet + t18 leapfrog unchanged; either way δ/Coleman
   lanes continue in parallel.

## 5. Do-not list

- Do not quote subset `cond2=1`/`constancy=mod4` as t15
  cond2; do not run the Q-verifier on the DISCARD export
  to "upgrade" it (no verifier by design).
- Do not raise N/cap, rerun, or queue prod from B alone.
- Do not drop GRH/Stage-1/not-true-Ann labels in any
  fold, status reply, or commit message.
- Do not fold from run conclusion without slot.log
  RESULT/EXIT grep (missing RESULT = failure).

## Friction footer

- Slowed by: fold instructions were split across launch
  card §4, wrapper docstring, and status-fold sheet §3 —
  this card re-chains them so the landing turn is
  mechanical; venue also changed mid-plan (local gate-B
  card → GHA substituted gate), so the fold must record
  which gate actually ran (`memGateB=SUBSTITUTED-GHA`
  readings), not the card's local wording.
- Guessed: artefact file list from wrapper constants
  (unverified until first download); DISCARD presence on
  EXIT:4/124.
- Rule that would help: every dispatched heavy slot ships
  its fold card (fetch → extract → pre-registered reading
  → fold targets) in the same push as the dispatch, so
  landing never waits on sheet archaeology. Measure:
  gate-artefact folds same turn vs prep sheets written.
