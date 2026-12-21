# Branch A cond2 queue — t6/t8 first (unconditional), then GRH-labelled tail

Date: 2026-12-19 ~23:52 PST (H2 swarm9 8/10). Disjoint scope: this
file only. **No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted.** This is the executable queue sheet for
`drafts/branchA_cond2_rollout.md` (rationale, disk/N derivations,
claims discipline live there — do not re-derive here). Branch B
precedent: `drafts/branchB_cond2_summary.md` (C7 validation EXIT:0;
C13 first real gate EXIT:0, GRH + [269] attached). H2 remains OPEN;
a cond2 PASS below closes no curve by itself.

## 0. State at queue head (checked 2026-12-19)

- All eleven Branch A curves have a Selmer RESULT line only
  (`drafts/pari_20261219_t*_selmer_fast*.log`, all cond1=1,
  g0ok=1, σ full rank): t6 s=3 depUsed=1, t8 s=3 clean,
  t9 s=4 clgp order 2, t10 s=2, t11 s=4, t12 s=7, t14 s=6,
  t15 s=5, t16 s=3 isoUsed=2, t17 s=5 isoUsed=2, t18 s=11.
- **No Branch A Selmer JSON exists** (only `t4/t5_selmer_fast*.json`
  small-t and `c7/c13_selmer_export.json`). The `t{t}_selmer_fast.gp`
  scripts have no JSON tail. Therefore every curve's queue entry
  starts with an export slot; halving before JSON + verifier PASS
  is forbidden (test elements/σ are echoed from the JSON verbatim,
  never re-selected).
- t6/t8 are the only unconditional curves (bnfcertify=1 each;
  certify logs `drafts/pari_20261219_t{6,8}_certify.log` — note the
  Selmer RESULT lines still print GRH=1; the export must merge the
  certify result with log pointer, never hand-upgrade). All
  t ≥ 9 entries are GRH-conditional and carry that label in every
  claim. t19 reuses C19 (Branch B); t20/t21/t22 need no cond2.
- No Branch A curve is vacuous (s ≥ 2; C7 was the only
  `im_eq_pi2Gamma` curve): all eleven need `q_computed`.

## 1. Queue order

One heavy CAS job at a time, machine-wide (no parallel GP/Sage;
Lean checks serialized, main agent only, never in a CAS slot).
A curve's slots run in order; the next curve's export may not
jump a failed gate on the current curve without a recorded
diagnosis (rollout §4). Starred curves are gated on a non-CAS
prerequisite — if it is not met when reached, defer that curve
behind the next unstarred one, do not block the queue.

| # | curve | s | excl. 2^s−2 | N_start/stab | label / prerequisite |
|---|---|---|---|---|---|
| 1 | **t6 pilot** | 3 | 6 | 100/110 | unconditional, depUsed=1 flagged; settles disk constancy |
| 2 | **t8** | 3 | 6 | 120/130 | unconditional, clean (isoUsed=0, depUsed=0) |
| 3 | t10 | 2 | 2 | 140/150 | GRH; smallest exclusion set |
| 4 | t9 | 4 | 14 | 130/140 | GRH; clgp order 2 JSON shape |
| 5 | t11 | 4 | 14 | 150/160 | GRH |
| 6 | t16* | 3 | 6 | 200/210 | GRH; *iso rows replaced/justified first |
| 7 | t15* | 5 | 30 | 190/200 | GRH; *norm-test audit first |
| 8 | t17* | 5 | 30 | 210/220 | GRH; *iso rows replaced/justified first |
| 9 | t14 | 6 | 62 | 180/190 | GRH |
| 10 | t12 | 7 | 126 | 160/170 | GRH |
| 11 | t18 | 11 | 2046 | 220/230 | GRH; last (largest s and e=35) |

N_start from rollout §3 (T=4t+8, L_pred≈5.8t−3 two-point fit,
+30 margin, rounded up to 10). N_start/L_pred are starting
guesses, never quoted as measurements; the ladder (§3) is the
guarantee.

## 2. Per-curve slot sequence and gates

Same four steps per curve. RESULT line or it failed — missing
RESULT is failure even on EXIT:0. Cap expiry = record + diagnose,
never silently extend; anything beyond the caps below is a Jason
machine-commitment decision.

### Slot E — Selmer JSON export (cap 1800s)

- Generate exporter via `drafts/make_exporter.py --schema2
  --branch A --expected-ker <s>`, constants extracted from the
  landed `t{t}_selmer_fast.gp` / field-data docs, not re-derived.
  t6/t8: `--certify-mode 2 --certify-result 1 --certify-log
  drafts/pari_20261219_t{6,8}_certify.log`. t ≥ 9: mode 0,
  GRH-CONDITIONAL. Never in-script certify.
- If schema-v2 generation fails loudly (watch t6 depUsed=1
  reserve row; t9 clgp-2/fakeDim bookkeeping): **stop, port the
  JSON tail from `c13_selmer_export.gp` by hand.** Do not force
  dimensions to fit the generator.
- Gate to Slot T (all required): RESULT matches landed log
  (kerDim, sigma_rank=(2t+1)/(2t+1), cond1=1, g0ok=1, isoUsed
  unchanged); `generic_selmer_verifier.py` PASS with
  `--expect-t/--expect-primes`; `omittedModelBadPrimes` empty or
  justified in-export (269 lesson); JSON sha256 recorded.
  Flags carried verbatim, never upgraded: t6 depUsed=1;
  t9 clgp=[2,[2],…]; t15 norm-test audit status; t16/t17
  isoUsed=2 with kerDimUpper 5/7 quoted, never bare kerDim.

### Slot T — toy + calibration (cap 600s)

- `--toy-batch` (mu=1 → 0, mu=−z → sigmaD0), then
  `--calibration-only` at N_start through the production path;
  record p_call/p_start at this t.
- Gate: both PASS. Calibration failure = stop curve, diagnose
  normalisation, no tree. This slot prices GP cost before the
  halving tree is committed.

### Slot H — halving (whole-run cap by curve)

Caps: **900s** t6/t8; **1200s** t9/t10/t11; **1800s**
t12/t14/t15/t16/t17/t18 (pre-registered here). `--gp-timeout`
per batch 300s (t ≤ 11) / 600s (t ≥ 12, C13 precedent);
`--depth-cap 40` as FAIL cap (hit = reported FAIL with partial
path, never truncated Y, never raised to force PASS).
`--sqrt-sign 1 --d0-a 0,1 --d0-b 1` as C7/C13.

Disk (Branch A, never inherit Branch B's y ≡ 4 mod 8):
X_A = {y ≡ 0 mod 4}. Driver config explicit, no B default:
- t6 pilot: `--disk-mod 4 --disk-residue 0
  --disk-reps 4,8,12,16,20,24,28,32` (4 reps per mod-8 subclass,
  slice reps 12/24 included, y=0 avoided).
  - Y identical across all 8 ⇒ constancy_at_mod=4; t8 onward
    drop to 4 slice reps `12,24,36,48`.
  - Y splits exactly by mod-8 class ⇒ `--allow-partition-union`
    with the 8-rep set is the Branch A standard; partition
    exported, Y = union; reprice (reps double ⇒ GP calls double)
    before t8's Slot H.
  - Y splits finer ⇒ **stop the whole queue**, subdivide mod 16,
    reprice before any further slot. Never export truncated Y.
- Record the conjugate-sign symmetry argument (i(P̄) = −i(P),
  F2 pairing unchanged) in the t6 export provenance; a second
  pilot slot only if the bridge reviewer demands a spot run.

N ladder inside Slot H: trust floor T=4t+8, require N ≥ T+L
(L = max loss_from_N over tree); stability rerun at N+10 must
give identical Y; refusal ⇒ N += 40, whole tree rerun, no resume
across N, max 2 ladder reruns each under the same cap; a third
refusal stops the curve for repricing from logged per-depth δ.
EXIT:4 trust-floor refusal is the guard working (C13 N=130
precedent), never quoted as a cond2 failure.

Gate to Slot V: `RESULT stoll_q t=<t> s=<s> cond2=1
tag=q_computed depth=<d> |Y|=<n> N=<a>/<b> stable=1
constancy=<…> calib=1 GRH=<0|1> isoUsed=<n>` + EXIT:0, export
`drafts/stoll_q_t{t}_export.json` with acceptance block all true,
`cond2_excluded_in_Y=[]`, Selmer JSON sha256 pinned. Depth 1 /
|Y|=4 is the C7/C13 observation, not a Branch A expectation —
depth ≥ 2 is a measurement outcome that reprices L via δ, not
a failure.

### Slot V — Q-verifier (light, same turn Slot H lands)

`stoll_q_verifier.py drafts/stoll_q_t{t}_export.json
drafts/t{t}_selmer_export.json` recomputing cond2 from Y+σ.
Until its RESULT exists, wording is "exporter-asserted", never
"verifier-passed" for the q-export (C7/C13 still owe this; do
not accumulate the debt on Branch A). Only after Slot V may the
curve be reported as cond2 PASS, with labels in the same
sentence: curve, tag, depth, |Y|, N pair + stable, constancy
shape, calib=1, EXIT:0, unconditional (t6/t8, t6 depUsed=1
flagged) or GRH-conditional (t ≥ 9, plus iso/norm-audit labels
where applicable), Q-verifier status. Cond2 PASS alone closes
no curve: theory-bridge fields (B2a/B2b/B3/S1a/S1b), Coleman
true-Ann assembly, GRH removal (t ≥ 9), and Lean instantiation
remain per curve.

## 3. Starred prerequisites (non-CAS, staff in parallel swarm slots)

- **t16/t17 iso rows** (isoUsed=2 each): replace with true rows
  or supply B2a justification before Slot H is trusted — iso rows
  can shrink the kernel below true Selmer, the dangerous
  direction. Slot E may run first; Slot H may not. Quote
  kerDimUpper 5 (t16) / 7 (t17) until resolved.
- **t15 norm-test audit**: wrong least-nonsquare entries on
  record (span full); audit before Slot H trusts im σ. Slot E
  carries the audit status verbatim either way.
- **t9 clgp-2 shape**: no prerequisite, but Slot E is the
  schema-v2 stress test — budget the hand-port fallback (§2E)
  in the brief so a loud generator failure is a branch, not a
  stall.

## 4. Pre-flight and stop rules (every heavy slot)

- `free -h`; confirm no other heavy GP/Sage/Lean job running
  (one heavy CAS at a time); script sha256 + env in log;
  `timeout` wrapper at the slot cap; heartbeat per place/stage
  where the script supports it.
- Stop the queue (record + escalate to main, do not improvise):
  t6 disk splits finer than mod 8; any Slot E RESULT mismatch
  vs landed log; calibration failure; depth-cap hit; third
  trust-floor refusal on one curve; cap expiry with no RESULT.
- Forbidden at every step: halving before JSON + verifier PASS;
  re-selected test elements; Branch B disk/reps on Branch A;
  bare kerDim for t16/t17; quoting EXIT:4/EXIT:124 as cond2
  failures; extrapolating C7/C13 depth/N/runtime to Branch A as
  measurements; silently extending any cap; commit/push/submit
  without Jason approval.

## Friction footer

- Slowed by: this queue is the third Branch A cond2 document
  (rollout, landscape/finish sheets) and the head of the queue
  is still eleven export reruns that no status sheet surfaces —
  "Selmer done" in the sheets means RESULT lines only, because
  the t{t} scripts never wrote JSON; a queue sheet that repeats
  the rollout's caps risks drifting from it.
- Guessed: caps and N_start are inherited from rollout §3–§4
  (two-point L fit, depth-1 assumption, 1800s export hang-guard),
  not re-measured; t6-first ordering assumes the pilot settles
  constancy for all of Branch A, which is exactly what the pilot
  has to prove.
- Rule that would help: one queue sheet is the single source for
  order/caps/gates (this file) and the rollout keeps only
  rationale — when a slot lands, tick it here in the same turn
  with its RESULT line, and a Selmer curve counts as "done" only
  with JSON + verifier PASS + sha256 beside the RESULT line.
