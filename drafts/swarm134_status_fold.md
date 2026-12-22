# swarm134 status fold v2 — swarm121–133 (2026-12-22)

Draft fold only: STATUS.md untouched, no Lean/GHA/git write in this
lane. Head at fold: `3204691` (unchanged since swarm123/127
manifests; working tree dirty, ~600 paths incl. pycache churn and
multi-MB shard logs — commit is main's, see Decisions).
Ceilings whole: **H2 OPEN, `delta_paid=0`, `closes=0`, GRH labels
whole.** No leaf closed and no delta paid in swarm121–133, so this
fold makes **no % change**: headline % unconditional / % LTS
judgement carries unchanged from main's last report (~86% / ~60%
per 2026-12-21 evening). What did move is real numeric ground on
δ_class at t15/t16 (below) — progress toward a WEAK bound, not a
close, and not quotable as de-conditioning.

## Headline 1 — δ_class t15/t16: envelope PASSES at frozen caps

The swarm121/125 audits said t15/t16 were blocked for payment at
frozen caps on *estimated* margins (t15 −3.76±1.5, t16 −9.23±1.5
excl-S). Measured envelopes reversed both; the B0/cap raises those
audits priced as Jason decisions are now **moot/withdrawn**
(`B0_raise_moot=1` in both RESULTs).

- **t15 envelope PASS** (`swarm128_delta_t15_envelope.md`,
  `delta_t15_envelope.log`, EXIT:0, 62.4 s of cap900): B0=3e6
  frozen, actual-opt A=58/B_taper=60, W_exclS=49.4730,
  ceil=48.2885, **margin +1.1845 excl-S / +7.2845 incl-S**
  (W_S(p=2,3)=6.1000125633 exact at measured params, swarm127),
  rho_needed incl-S 0.8689. Even density params pass incl-S
  (+6.2100). S weight is margin, not load-bearing for the sign.
- **t16 envelope PASS incl-all-S** (`swarm129_delta_t16_envelope.md`,
  EXIT:0, 139.8 s of cap900): B0=6e6 frozen, actual-opt
  A=65/B_taper=60, W_exclS=49.8466, ceil=55.9937, margin
  −6.1472 excl-S / +0.9222 incl-odd-S / **+3.0407 incl-all-S**
  (W_S(all)=9.1879288114 exact, swarm128), rho_needed 0.9485.
  Here S (and at density params p=2) *is* load-bearing — quote
  all three margins, never incl-all-S alone.
- Calibration lesson, measured twice: anchor estimates
  under-predict W (t15 intercept +3.884, t16 +1.549 vs ±1.5 band).
  t17/t18/C19 remain **est-only and deeply negative** incl-all-S
  (−18.27 / −25.59 / −30.35, swarm130 summary; exact W_S via
  swarm129, envelope unmeasured). A few units of estimate
  pessimism does not rescue them; do not reprice into optimism.
- Envelope ≠ pairing ≠ paid: envelope W assumes every ideal
  norm≤B0 certified split. Payment still needs certified pairing
  witnesses capturing rho of envelope weight, then Poitou
  formalisation/Lean consumption. `delta_paid=0, poitou_owed=1`
  at every slice except t9 (STRONG paid, unchanged). δ_unit=0
  everywhere (unchanged, do not re-staff).

## Headline 2 — pairing shards: t15 4/16 done, t16 0/32 (timeout)

- **t15 pairing priced and running** (swarm129 pricing: truncate
  p≤1e6, 16 shards, need_nonS=42.1885; swarm130/131 script+emit).
  Shards **0–3 complete, 4/16**: all candidates paired, skipped=0
  (6277+5526+5218+5083 = 22,104 paired; shard logs
  `bddf_t15_shard{0..3}.log`, RESULT+EXIT:0 each, 295–431 s vs
  cap900; swarm132/133 sheets). Shard 4 log exists in-flight at
  fold time, no RESULT yet — not counted. Remaining 12 shards,
  then deduped margin verify (acceptance priced +2.4861 incl-S
  at p≤1e6). No Jason decision owed for this dispatch shape.
- **t16 pairing priced, emitted, shard0 timed out** (swarm130
  pricing: full B0=6e6, 32 shards, need_nonS=46.8058,
  need_frac 0.9390; swarm131/132 script+emit). Shard0 local GP:
  **EXIT:124 at cap900, no RESULT** — 15,552 paired partial,
  last_p=170707 of hi=187500 (`swarm133_t16_shard0.md`).
  Cause priced as contention (two sibling t15 GP lanes on the
  1.5-CPU balloon-tight host; solo rate projects ~760–840 s,
  inside cap — estimate, not a run). Rule from that lane: one
  local GP at a time, or GHA parallel per-target; do not run
  remaining 31 shards 3-wide locally. No cap raise needed if
  run solo/GHA.

## Headline 3 — C19 crack102: 36/72 half-lanes killed, span still 5/6

- crack102 (deg17 w7 |coeff|≤3 box, 36 cells × 2 halves = 72
  half-lanes, 2,110,524,416 total) built swarm122, header review
  PASS swarm123, run swarm124–133: **36/72 half-lanes banked
  kill=1, hits=0, raising_hits=0, EXIT:0** — exactly half the
  box, 1,055,262,208 tested. Fully killed cells 18/36:
  1–17 and 23. Remaining 36 half-lanes / 18 cells:
  0, 18–22, 24–35. (swarm133 bank sheet snapshots 32/72;
  cells 16+17 both halves landed after it — re-grep
  `^RESULT crack102` in `crack102_cell*_half*.log` before
  dispatch; count keyed on RESULT lines, duplicate EXIT lines
  exist.)
- No hit means no progress on the gap itself: **C19 span 5/6,
  c5+c6=1 missing, isoUsed=1, kerDimUpper=7** unchanged. Kills
  are box-elimination bookkeeping, not span progress.
- Adjacent C19 iso work: verifier Step-0 recomputation landed
  (swarm122: kerDimNoIsoRows=6 recomputed, mutations caught),
  exactSquareCert port spec+GP constructed inspection-only
  (swarm122/123, `c19_selmer_fast_v4.gp`, cap default 120),
  verifier Patch E landed in working tree (swarm124, mutations
  6/6). Iso discharge itself still owed, gated on Jason cap400
  decision (below) — separate from t17 cap400.

## Other lanes swarm121–133 (prep/audit unless stated)

- **t12 gap2**: span 5/7, gap 2, claimed 6/7 rejected (unchanged).
  P2 pilot implemented+gated (swarm122), blockers B2–B7 cleared
  across swarm124–127 (patch, fold spec, wrapper E1/E2, legacy
  fields, R10 HIT verifier, coords pass-through); swarm128
  sign-off card: **only blocker now is main signing R1–R10 as
  written** (or decline to E1/E2 pure-A V2 first). No producer
  run yet.
- **t17 iso**: span 5/5 (crack30, audited swarm121), kerDimUpper=7,
  isoUsed=2 owed; Route A genuinely closed (run 50900521298,
  0/70), Route B prep landed, dispatch preflight ready
  (swarm127) except Jason cap120→400 + main push/dispatch.
- **t18 enlarged bridge**: resplit spec (swarm121), chunk
  generator (swarm122), emission A1/A2/B+C/C0–C7 with CHECK PASS
  EXIT:0 Python-side (swarm123–126). No Lean/GHA result yet;
  dispatch owed (needs commit/push first, correct ref,
  RESULT+EXIT in slot.log).
- **Poitou**: `drafts/PoitouLinkage.lean` emitted statement-only
  26/26 fields (swarm122), spelling audit 2 fixes (swarm123),
  R3/L3 next-step priced journal-independently (swarm128),
  `PoitouLogSound.lean` L3.0–L3.5 emitted unchecked (swarm130),
  pinning patch hunks A–F applied verbatim, field count 26
  (swarm131/132). All `lean_run=0, delta_paid=0, poitou_owed=1`;
  serialized Lean check is main's. M1 discharge + label flips
  still gated on Jason BDF08 waiver-vs-fetch.
- **Coleman t8**: labels_missing=11 adoption package ready
  (swarm121), emission prep steps 3–8 ready not adopted
  (swarm125), default-combo only, non-default = STOP/reissue.
  Buys presence flip 11→0 only; true-annihilator/promotions
  still 0.
- **Assembly**: BridgeInputs 8 fields, step6/7 applied unchecked,
  step4 blocked on gate+venue (swarm123); exact `repo_deps`
  heavy-slot patch prepped scratch-only, workflow untouched
  (swarm125). Q2 undispatched/unbanked.
- **Commit manifests**: swarm123 (22 files) superseded by
  swarm127 v2 (87 files + manifest, 2,675,026 B, pycache
  excluded); neither executed by author. Head still `3204691`,
  so GHA dispatches depending on pushed shards/chunks remain
  blocked on main commit/push.
- **Moonshots**: 218 `swarm117_moonshot*.md` sheets on disk,
  212 with explicit KILLED verdict; none in this fold evidences
  a live mechanism, none pays delta or closes. Dead-end
  bookkeeping, not progress.
- **agents.md rules**: swarm131 proposes 3 smallest additions
  (W_S precondition, measure-before-pricing, RESULT banking /
  shared header) from swarm121–130 friction; not yet applied.

## Decisions owed

Jason (each one line, no bundling):
1. **t17 Route B exact cap 120→400** — one GHA slot, kill on
   exhaustion; cap>400/second tranche = fresh ask (swarm121/127).
2. **C19 iso exact cap400** — separate decision from t17's
   (swarm121/122); do not bundle.
3. **Coleman t8 labels: adopt default combo or STOP**
   (swarm121/125); partial adoption banned.
4. **Poitou BDF08 journal waiver-vs-fetch** (pp.1188–1197 visual
   read vs explicit waiver) — gates M1/label flips, not the
   Tier-1 emission already done (swarm121).

Withdrawn since swarm121/125: t15 B0>3e6 / cap>900 and t16 B0
raises — envelope passes at frozen caps made them moot. Any
future cap/B0 raise still needs Jason.

Main (no Jason decision needed): sign or decline t12 R1–R10
(swarm128); execute commit manifest v2 + push, then dispatch
t18 chunks / assembly Q2 / t16 shards on GHA with correct ref
and RESULT+EXIT checks; serialized Lean check of
PoitouLinkage/PoitouLogSound; finish t15 shards 4–15 + deduped
margin verify; rerun t16 shard0 solo-local or GHA; continue
crack102 remaining 36 half-lanes; apply/prune swarm131 rules.

## RESULT

`RESULT swarm134_status_fold_v2 scope=swarm121-133 head=3204691 delta_t15_envelope=PASS_margin_inclS+7.2845_B03e6 delta_t16_envelope=PASS_margin_inclAllS+3.0407_B06e6 t15_shards=4of16_paired22104_skipped0 t16_shards=0of32_shard0_EXIT124_contention crack102=36of72_half_lanes_18of36_cells_tested1055262208_hits0 c19_span=5of6 t12_span=5of7_blocker=main_sign_R1_R10 t17_span=5of5_isoUsed2_owed poitou=emitted_unchecked_lean_run0 coleman_t8=labels_missing11_ready_not_adopted assembly=8fields_step4_blocked moonshot_sheets=218_killed212 pct_change=0 delta_paid=0 closes=0 status_md_edited=0 lean_run=0 gha_run=0 git_write=0 EXIT:0`

## Friction footer

- Friction: headline counts moved during the fold itself
  (crack102 bank 32/72 → 36/72 as cells 16/17 landed; t15
  shard4 log appeared in-flight; a swarm134 commit manifest
  landed concurrently). Rule: status folds must state their
  snapshot source per count (grep RESULT lines at fold time)
  and mark in-flight artefacts uncounted, or the next fold
  inherits stale numbers as fact.
- Friction: two estimate-based "blocked, needs Jason cap/B0
  raise" verdicts (swarm121/125) were reversed by cheap
  measured envelopes (~1–2 min each). Rule already proposed
  swarm131 (measure before pricing a raise) — apply it before
  the next decision card reaches Jason.
- Friction: local GP contention silently converted a priced
  in-cap shard (t16 shard0) into an EXIT:124 with 10 MB of
  partial log. Rule: one local GP at a time on this host, or
  GHA; briefs must state the concurrency assumption the cap
  pricing rests on.
