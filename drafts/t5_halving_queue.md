# t5 halving queue — v3 s=2 PASS in hand, diag/prod priced (swarm13 9/10)

Status: **QUEUED, not run.** No `drafts/halving_t5_*` log and no
`drafts/stoll_q_t5_*` export exists yet (checked 2026-12-20).
Main agent only, one heavy CAS at a time machine-wide, Lean
checks serialized separately; nothing committed/pushed/submitted
without Jason approval. This sheet is the exact queue entry; it
claims no cond2 result for t5.

## 0. Input state (landed, quotable)

- `drafts/pari_20261220_t5_selmer_v3.log`:
  `RESULT t5_selmer schemaVersion=2 rank=13 kerDim=2 threshold=2
  slack=0 kerDimUpper=2 gate=PASS_threshold Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=2 certifyResult=1 sigma_rank=11/11 cond1=1
  g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]
  json=drafts/t5_selmer_fast_v3.json` + `EXIT:0`.
  Full kernel basis, s=2=kerDim, kerSigmaDim=0 — cond1=1 is the
  genuine one (swarm10 s=1 void discharged).
- `drafts/t5_v3_verify.log`: `PASS (0 errors, 1 warnings)`,
  `VERIFY_EXIT:0`; notes CERTIFIED (mode=2, result=1),
  ambientDim=15 rank(M)=13 kerDim=2 threshold=2, witness
  families point=9, quadpair=2. The one warning is the standing
  quadpair square-in-extension audit note (exporter-asserted;
  verifier: shape + norm-square + bounded Hensel only) — recorded,
  not a PASS blocker. JSON sha256
  `61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b`
  (re-hash at run time; driver pins it in the q-export).
- Zero slack, second kernel vector still UNIDENTIFIED (never
  label d3 without D3 descent coords). Exclusion set size
  2^s−2 = 2: the two non-{0,σ(d0)} elements of im σ must be
  absent from Y. Unconditional curve (certify=1); the driver's
  RESULT will still print `GRH=unknown` — quote that tag exactly
  and cite unconditionality from the v3 certify/verifier pair,
  as for t6/t8 prod.
- Driver at writing: `drafts/stoll_halving.py` sha256
  `82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd`
  (v6b, pp_trim fix in). Re-hash in every log header; a changed
  driver reprices §1.

## 1. N pricing — interpolation t4/t6, checked against t8

Trust floor T = 4t+8 = **28**; precision floor
max(2e+guard, T) with e=2t−1=9, guard=10 is also 28.
Requirement: N ≥ T + Lmax, Lmax = max `loss_from_N` over the
whole tree incl. the N+10 stability rerun.

Anchors (same driver family, reps 4,8,…,32, disk y≡0 mod 4):

| curve | g | s | measured Lmax | depth | where |
|---|---|---|---|---|---|
| t4 | 3 | 1 | **undefined** | — | v3 PASS s=1=kerDim, ker=⟨d0⟩; cond2 vacuous-shaped, **no halving run exists** |
| t6 | 5 | 3 | **567** | 4 | `halving_t6_diag_v6_n600_20261220.log` RESULT cond2=1; prod N=610 |
| t8 | 7 | 3 | **1225** | 4 | `halving_t8_diag_v6_n1400_20261220.log` RESULT cond2=1; prod N=1280 |

Interpolation as briefed (t5 midway t4→t6): t4 contributes **no
loss measurement** — s=1 vacuity means no tree was needed, not
that a t4 tree would lose 0 bits. Treating it as L=0 anyway
gives the naive midpoint L≈567/2≈**284**. Cross-checks that do
not use the fake anchor:

- Linear in t through (6,567),(8,1225), back-extrapolated:
  L(t5) ≈ 567−329 = **238**.
- Quadratic in genus, L≈a·g² with a=567/25≈22.7 (t6) to
  1225/49=25 (t8): L(g=4) ≈ **363–400**.
- Loss is rep/depth-concentrated, not per-curve uniform
  (`halving_diag_analysis.md`): at t6/t8 the entire Lmax is the
  rep=32 (v₂=5) depth-3 double-back node; v₂=2 reps lose only
  21 (t6) / 27 (t8). So the priced quantity is really "does the
  rep-32 chain survive to depth 4 at g=4", and s=2 vs s=3 does
  not by itself shrink it.

Priced range Lmax(t5) ≈ **240–400**, midpoint ≈320. Hence:

- **Diag N = 460** (one-shot measurement, no-PASS-claim):
  covers top of range + T + ~30 margin (400+28+32). Deliberate
  overshoot: t6 needed 5 diag slots (260→600) and t8 needed 6
  (600→1400) by undershooting, each slot minutes of the single
  heavy-CAS lane; overshoot costs only pairing precision inside
  one run. Diag RESULT, if it lands, is labelled diag exactly
  as t8 N=1400 — never quoted as the prod row.
- **Prod N = ceil₁₀(Lmax_diag + T + 15)**, the t6/t8 pattern
  (t6: 567+32+11=610; t8: 1225+40+15=1280). Expected
  ≈ 290–450 depending on measured Lmax; formula, not the
  expectation, is what is queued. Prod may exceed diag N
  (t6 precedent 610>600) — that is fine, it is a fresh tree.
- If diag EXIT:4 (trust-floor refusal = guard working, never a
  cond2 failure): read Lmax from NODE lines, next diag
  N = ceil₁₀(Lmax + T + 60), whole tree rerun, no resume across
  N, **max 2 diag reruns**, then stop and reprice from per-depth
  loss. Do not silently extend caps; beyond-cap is a Jason
  machine-commitment decision.

## 2. Disk gate — read before taking the slot

No doc on disk pins a t5 halving disk (searched zone3/small-t/
status sheets 2026-12-20): Branch A pins y≡0 mod 4 (t6/t8),
Branch B pins y≡4 mod 8 (C7/C13/C19), t5 is small-t/zone3 with
neither inherited. Commands below use the **conservative
superset config** `--disk-mod 4 --disk-residue 0
--disk-reps 4,8,12,16,20,24,28,32` (the t6/t8 config; it
contains the B-disk reps 4,12,20,28 as a subset, and §1 is
priced for the rep-32 chain it includes). Gate: main agent
confirms this disk pinning (or records the derivation for a
narrower disk) in the log header before Slot H. If a narrower
disk is pinned instead, reps shrink to that disk's set and N
reprices down sharply (v₂=2-only reps lost ≤27 at t8) — do not
run the narrower config on this sheet's N without recording
the pinning, and do not run this config while claiming a
narrower disk's constancy. Constancy outcome rules as t6 pilot:
Y identical across reps ⇒ constancy=mod4; split exactly by
mod-8 class ⇒ stop, `--allow-partition-union` only as a
recorded main-agent decision with partition exported; split
finer ⇒ stop, subdivide, reprice. Never export truncated Y.
`--branch zone3` matches the Selmer JSON's branch label;
`--sqrt-sign 1 --d0-a 0,1 --d0-b 1` as every landed run.

## 3. Ordering vs C13 / t8 prod (one heavy CAS)

1. **t8 prod N=1280 finishes first.** It was truncated and
   restarted 2026-12-20T09:19Z
   (`drafts/halving_t8_prod_v6_n1280_20261220.log`, no RESULT/
   EXIT yet at writing); it owns the heavy slot. Do not start
   t5 (or anything heavy) alongside it, and do not claim t8
   prod done until RESULT + EXIT:0 + Q-verifier ok=1 land.
2. **C13 owes no halving slot.** C13 cond2 is done and
   Q-verifier-passed (N=170/180, depth=1); its open items are
   GRH_class (δ_class ≤ slack 8) and PT-269/[269] — theory/
   accounting, not a halving rerun (`drafts/c13_cond2_next.md`).
   So t5 does not queue behind C13 halving. Only if main/Jason
   launch a C13 heavy job instead (enlarged-S run, or certify
   beyond the EXIT:124 @3600s caps — a Jason cap decision) does
   that job take the slot and t5 wait; record that choice, do
   not run both.
3. **t5 toy+calib, then diag, then prod** is therefore the next
   heavy-CAS sequence after t8 prod: minutes-scale expected,
   unconditional, smallest exclusion set (2) of any non-vacuous
   curve. C19 halving (N=230/240, GRH + isoUsed=1 labels) is
   the other queued contender for the same slot; t5 first is
   this sheet's recommendation, main agent arbitrates — either
   way exactly one heavy job runs.

## 4. Exact commands

Pre-flight (every slot; abort if another heavy GP/Sage/Lean job
is live):

```sh
cd ~/workspace/goormaghtigh-lean
free -h
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json
```

Slot T — toy + calibration (cap 600s total; light, but same
lane discipline). Toy drops disk/output; calibration drops
output (driver refuses them otherwise):

```sh
{ echo "START t5 toy v6 $(date -u +%FT%TZ)"; \
  sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json; } \
  > drafts/halving_t5_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --N 100 --guard 10 --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t5_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t5_toy_v6_20261220.log

timeout 600 python3 drafts/stoll_halving.py --calibration-only \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 100 --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  > drafts/halving_t5_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t5_calib_v6_20261220.log
```

Slot H-diag — diagnostic tree N=460 (cap 900s, no-PASS-claim;
export goes to a diag-named file, never the prod name):

```sh
{ echo "START t5 DIAGNOSTIC v6 N460 cap900 $(date -u +%FT%TZ) interp t4/t6 L~240-400 T28 no-PASS-claim"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json; } \
  > drafts/halving_t5_diag_v6_n460_20261220.log
timeout 900 python3 drafts/stoll_halving.py \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 460 --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output drafts/stoll_q_t5_diag_v6_n460_export.json \
  >> drafts/halving_t5_diag_v6_n460_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t5_diag_v6_n460_20261220.log
```

Slot H-prod — production tree at N from §1 formula (cap 900s;
substitute measured Lmax; example shown for Lmax=320 ⇒ N=370 —
**recompute, do not copy the example**). No `--force`: if
`drafts/stoll_q_t5_export.json` already exists, stop and
diagnose, never overwrite pinned evidence:

```sh
{ echo "START t5 PRODUCTION halving v6 N<prod> cap900 $(date -u +%FT%TZ) Lmax<diag> T28"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json; } \
  > drafts/halving_t5_prod_v6_n<prod>_20261220.log
timeout 900 python3 drafts/stoll_halving.py \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N <prod> --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output drafts/stoll_q_t5_export.json \
  >> drafts/halving_t5_prod_v6_n<prod>_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t5_prod_v6_n<prod>_20261220.log
```

Slot V — Q-verifier (light, same turn prod lands; also run on
the diag export, diag-labelled):

```sh
cd ~/workspace/goormaghtigh-lean
{ sha256sum drafts/stoll_q_t5_export.json; \
  python3 drafts/stoll_q_verifier.py \
    drafts/stoll_q_t5_export.json drafts/t5_selmer_fast_v3.json; \
  echo "VERIFY_EXIT:$?"; } > drafts/stoll_q_t5_verify.log 2>&1
```

(If run on a later date, date the log filenames accordingly;
never reuse/overwrite an existing log or export.)

## 5. Gates and outputs

- Slot T: preflight must read `t=5 s=2 kerDim=2 kerSigmaDim=0
  rankSigma=2 sigmaD0_nonzero=1` (s=1 = wrong/stale JSON, stop
  immediately); toy RESULT `stoll_q_toy t=5 s=2 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=9 newton_f=1 nprimes=1 pass=1`
  + EXIT:0 (newton e=2t−1=9); calibration RESULT `calib=1
  N=100` + EXIT:0, i.e. vec(i(P₄))=σ(d0), vec(i(P₄)+D0)=0 at
  length 11. Either failure = stop curve, diagnose
  normalisation/sign/disk, no tree. EXIT:4 with gp-not-found is
  a PATH failure, never a cond2/trust-floor result.
- Slot H-diag: missing RESULT = failure regardless of EXIT.
  On RESULT `stoll_q t=5 s=2 cond2=1 tag=q_computed depth=<d>
  |Y|=<n> N=460/470 stable=1 constancy=mod4 calib=1
  GRH=unknown isoUsed=0` + EXIT:0: record Lmax (max NODE
  loss_from_N), depth, |Y|; label **diag** in every quote;
  price prod by §1 formula. Depth/|Y| are measurements, not
  expectations (t6/t8 depth=4 |Y|=4 is not a t5 prediction).
  On EXIT:4: §1 rerun rule (max 2), quote nothing as cond2.
  Cap expiry EXIT:124 = record + diagnose, never extend.
- Slot H-prod: RESULT as above with `N=<prod>/<prod+10>
  stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0` +
  EXIT:0, export `drafts/stoll_q_t5_export.json` acceptance
  block all true, `cond2_excluded_in_Y=[]`, Selmer JSON sha256
  pinned in header. Until Slot V lands wording is
  "exporter-asserted", never "verifier-passed".
- Slot V: `RESULT stoll_q_verifier t=5 s=2 rankSigma=2 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1` + `VERIFY_EXIT:0`.
  Only then: "t5 cond2 q_computed PASS, depth=<d>, |Y|=<n>,
  N=<prod>/<prod+10> stable=1, constancy=mod4, calib=1,
  EXIT:0, Q-verifier ok=1, unconditional via v3 certify=1
  (driver tag GRH=unknown), isoUsed=0 depUsed=0" — all labels
  in the same sentence. Cond2 PASS alone closes no curve:
  theory-bridge fields, Coleman true-Ann assembly, second
  kernel vector identification, and Lean instantiation remain.
  Verifier scope limit (S1b) stands: no check of halving
  arithmetic beyond doubling flags, tree completeness, disk
  constancy, σ correctness, or Newton cert.
- Fold-in owed on landing (main agent, not this sheet): live
  status sheet + STATUS/plan/OBLIGATIONS/README/agents.md as
  applicable, citing prod log RESULT + verify log; keep diag
  log/export as provenance, do not delete or rename into prod.

## Friction footer

- Slowed: "interpolate t4/t6" has no t4 loss anchor — t4 is
  s=1 vacuous with no halving run, so the briefed interpolation
  is really t6-anchored extrapolation with a t8 cross-check;
  and no doc pins a t5 disk, forcing the §2 superset-config
  gate instead of a copied config line.
- Guessed: Lmax range 240–400 (three fits, none a measurement);
  diag N=460 is priced to measure, not to pass; depth/|Y|
  deliberately not predicted. Disk config is a stated
  assumption pending main-agent pinning, flagged in §2 rather
  than buried in the command block.
- Rule: queue sheets for a curve's first halving must state
  (a) whether each pricing anchor is a measured Lmax or a
  vacuity/no-run, and (b) the disk pinning source or its
  absence — a copied reps line silently imports another
  branch's disk and another curve's loss shape.
