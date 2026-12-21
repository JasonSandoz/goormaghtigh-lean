# Branch A cond2 halving rollout — t6/t8 pilot, then t10/t9/…/t18

Date: 2026-12-19 ~23:25 PST (H2 swarm7 5/10). Disjoint scope: this
file only. No Lean, no git, no heavy CAS by author; nothing
committed/pushed/submitted. Synthesises landed logs/exports only;
computes nothing new. Inputs: `drafts/cond2_vacuity_screen.md`,
`drafts/branchB_cond2_summary.md`, `drafts/halving_guard_repricing.md`,
`drafts/branchA_finish.md`, RESULT lines in
`drafts/pari_20261219_t*_selmer_fast*.log`, exports
`drafts/stoll_q_c{7,13}_export.json`.

## 0. Headline

**No Branch A curve can start halving today: there is no Selmer JSON
for any of t6, t8, t9, t10, t11, t12, t14, t15, t16, t17, t18.**
The landed `drafts/t{t}_selmer_fast.gp` scripts compute σ in memory
(`sigStageFast`, RESULT line with cond1=1) but have no JSON tail —
no `writefile`, unlike `c13_selmer_export.gp`. Halving must not
precede the JSON whose `testCoeffs`/`testLabels`/`sigmaMatrix`/
`sigmaD0` it echoes verbatim (standing rule; test elements are never
re-selected). So the rollout is: **JSON export slot → verifier PASS
→ toy/calibration slot → halving slot**, per curve, one heavy CAS
job at a time. Everything else (driver, GP helper, disk config,
trust-floor guard, N ladder) is proven plumbing from C7 validation
(EXIT:0, N=90/100, depth 1, |Y|=4, ~7s) and C13 first real gate
(EXIT:0, N=170/180, depth 1, |Y|=4, ~245s, GRH + [269] attached).
No Branch A curve is vacuous (s ≥ 2 everywhere; C7 was the only
`im_eq_pi2Gamma` curve), so all eleven need `q_computed`. t19
reuses C19 (Branch B sheet, `c19_halving_runbook.md`); t20/t21/t22
need no cond2.

## 1. Selmer JSON availability (checked in drafts/, 2026-12-19)

Present: `c7_selmer_export.json`, `c13_selmer_export.json`
(schema-v2, verifier PASS), `t4_selmer_fast{,_v2}.json` (small-t,
not Branch A endgame). **Absent: every Branch A endgame JSON**
(no `t6/t8/t9/…_selmer*.json`), and no `c19_selmer_export.json`.

Export route per curve (one CAS slot each):

1. Generate exporter with `drafts/make_exporter.py --schema2
   --branch A --expected-ker <s>` from the proven t8 template,
   inputs (amb, S, targets, norm-test sets) **extracted from the
   landed `t{t}_selmer_fast.gp` constants / field-data docs, not
   re-derived**. Certify merge: t6/t8 `--certify-mode 2
   --certify-result 1 --certify-log drafts/pari_20261219_t{6,8}_certify.log`
   (bnfcertify=1 on record; result without log pointer is refused
   by the generator — no hand-upgrade); all other t mode 0,
   GRH-CONDITIONAL. Never in-script certify at these t (a hang
   loses the export; longer certify caps are a Jason decision).
2. Schema-v2 generation requires square M and
   `amb = t+1 + Σ_odd(targets+1)` and fails loudly otherwise.
   If it fails for a curve (watch t6: depUsed=1 reserve row;
   t9: clgp order 2, fakeDim bookkeeping), **stop and port the
   JSON tail from `c13_selmer_export.gp` by hand** — do not force
   dimensions to fit the generator.
3. Acceptance before halving slot is staffed: RESULT line matches
   the landed log (kerDim, sigma_rank=(2t+1)/(2t+1), cond1=1,
   g0ok=1, isoUsed unchanged); `generic_selmer_verifier.py` PASS
   with `--expect-t/--expect-primes`; `omittedModelBadPrimes`
   empty or justified in the export (269 lesson — C13's [269]
   audit debt must not be replicated); sha256 recorded for the
   halving log. The new JSON is then the sole source of truth for
   test elements/σ, even if its basis differs from the log run.
4. Export slot cap: 1800s per curve, heartbeat per place; expiry =
   record + diagnose, never silently extend. (t6's landed stages
   were ~21s for v=2+v=3; no honest per-t total exists until the
   first export rerun — cap is a hang-guard, not a prediction.)

Per-curve flags the JSON must carry verbatim (never upgraded):
t6 depUsed=1 (globally-dependent reserve true row at v=3,
assertTrueBeta passed — flag, not blocker), certify=1;
t8 clean (isoUsed=0, depUsed=0), certify=1;
t9 clgp=[2,[2],…], GRH; t10/t11/t12/t14/t18 isoUsed=0, GRH;
t15 norm-test audit owed (wrong least-nonsquare entries, span
full — audit before its halving trusts im σ); t16/t17 isoUsed=2
(quote kerDimUpper 5/7; iso replacement or B2a justification
before cond2 is trusted, since iso rows can shrink the kernel —
the dangerous direction); t18 s=11.

## 2. Disk X for Branch A (pin before t6 slot, never inherit B)

Branch A slice y ≡ 0 (mod 12); its 2-adic closure is
**X_A = {y ≡ 0 (mod 4)}** (the mod-3 condition has no 2-adic
content), meeting both mod-8 classes (y ≡ 0 and y ≡ 4 mod 8).
Branch B's y ≡ 4 (mod 8) does **not** transfer. μ₂ constancy on
y ≡ 0 (mod 4) is the same valuation computation as Branch B
(`stoll_bypass_design.md` §2, Branch A analogue;
`selmer_mu_restriction.md` §0.3), but q-constancy (Cor 3.2,
labelled S1b) is empirical per disk shape and Branch A has never
run. Driver config is explicit (`--disk-mod/--disk-residue/
--disk-reps` required, no B default):

- **t6 pilot (constancy-settling):** `--disk-mod 4 --disk-residue 0
  --disk-reps 4,8,12,16,20,24,28,32` — 4 reps per mod-8 subclass,
  slice reps 12, 24 included, y=0 known point avoided.
  - Y identical across all 8 ⇒ constancy_at_mod=4; later curves
    drop to 4 slice reps `12,24,36,48` (both mod-8 classes).
  - Y splits exactly by mod-8 class ⇒ `--allow-partition-union`
    with the 8-rep set becomes the Branch A standard; partition
    exported, Y = union. Reprice (reps double ⇒ GP calls double).
  - Y splits finer ⇒ stop rollout, subdivide mod 16, reprice
    before any further slot. Never export a truncated Y.
- `--sqrt-sign 1 --d0-a 0,1 --d0-b 1` as C7/C13. Conjugate-sign
  symmetry (i(P̄) = −i(P), F2 pairing vecs unchanged, halves
  negate) is a theory-field argument for the bridge, not a
  second pilot slot, unless the bridge reviewer demands a spot
  run — record the argument in the t6 export provenance either way.

## 3. N pricing (measured loss, not the old guard=10)

Rule (`halving_guard_repricing.md` §2): trust floor
T = 2e+10, e = 2t−1, i.e. T = 4t+8; require N ≥ T + L where L is
max loss_from_N over the tree; stability rerun N+10, Y identical;
abort ladder N += 40, max 2 reruns, whole tree rerun, no resume
across N, no widened tolerance.

Measured depth-1 Lmax: t=7 → 38 (N=90, margin 16 over T+L=74);
t=13 → 73 (N=130 refused EXIT:4 at min_abs_prec 57 < T=60;
N=170 margin 37 over T+L=133). Linear fit L ≈ 5.8t − 3 is a
two-point interpolation — used below only to set the *starting*
N with +30 margin (depth > 1 and Branch A reps are unmeasured;
the ladder, not the fit, is the guarantee). GP cost is the
N-sensitive part and is unmeasured per t: toy/calibration slot
(§4) prices it before each tree.

| curve | s | excl. 2^s−2 | e | T | L_pred | N_start / stab | flags |
|---|---|---|---|---|---|---|---|
| t6  | 3 | 6    | 11 | 32 | 32  | 100 / 110 | certify=1, depUsed=1, pilot disk |
| t8  | 3 | 6    | 15 | 40 | 44  | 120 / 130 | certify=1, clean |
| t10 | 2 | 2    | 19 | 48 | 55  | 140 / 150 | GRH, smallest exclusion |
| t9  | 4 | 14   | 17 | 44 | 50  | 130 / 140 | GRH, clgp order 2 |
| t11 | 4 | 14   | 21 | 52 | 61  | 150 / 160 | GRH |
| t16 | 3 | 6    | 31 | 72 | 91  | 200 / 210 | GRH, isoUsed=2 first |
| t15 | 5 | 30   | 29 | 68 | 85  | 190 / 200 | GRH, norm-test audit first |
| t17 | 5 | 30   | 33 | 76 | 96  | 210 / 220 | GRH, isoUsed=2 first |
| t14 | 6 | 62   | 27 | 64 | 79  | 180 / 190 | GRH |
| t12 | 7 | 126  | 23 | 56 | 67  | 160 / 170 | GRH |
| t18 | 11| 2046 | 35 | 80 | 102 | 220 / 230 | GRH, last |

N_start = ceil₁₀(T + L_pred + 30). Do not quote L_pred or N_start
as measurements; quote only the run's own RESULT line
(t, s, cond2, tag, depth, |Y|, N pair, stable, constancy, calib,
GRH, isoUsed) plus Lmax/δ from the export tree.

## 4. Order and caps

Order (cheapest + unconditional first; deviates from vacuity
screen §3 only by promoting t6/t8 ahead of t10, because a Branch A
pilot PASS there is GRH-free and settles disk/constancy at the
smallest degree; t9/t10 swap is low-cost if main prefers):

1. **t6 pilot** — JSON export → verifier → toy+calibration →
   halving (8 reps). Settles disk constancy shape for all A.
2. **t8** — same chain; second unconditional PASS, clean flags.
3. **t10** (s=2) → **t9** (s=4, clgp-2 JSON shape) → **t11** (s=4).
4. **t16** (s=3) once iso rows replaced/justified; else defer
   behind t15/t17 without blocking them.
5. **t15** after norm-test audit → **t17** after iso fix →
   **t14** (s=6) → **t12** (s=7) → **t18 last** (s=11, 2046
   exclusions, largest e; depth/|Y| unknown until run).

Per-curve slot sequence (one heavy CAS at a time, RESULT line or
it failed; missing RESULT = failure even on EXIT:0):

- **Export slot** cap 1800s (§1). Light verifier PASS after, no slot.
- **Toy + calibration slot** cap 600s: `--toy-batch` (mu=1 → 0,
  mu=−z → sigmaD0) then `--calibration-only` at N_start through
  the production path; records p_call/p_start at this t/degree.
  Calibration failure = stop, diagnose normalisation, no tree.
- **Halving slot**: whole-run cap 900s (t6/t8), 1200s (t9/t10/t11),
  1800s (t12/t14/t15/t16/t17/t18 — pre-register in the brief;
  anything longer is a Jason machine-commitment decision).
  `--gp-timeout` per batch 300s (t ≤ 11) / 600s (t ≥ 12, C13
  precedent), `--depth-cap 40` as FAIL cap (hit = reported FAIL
  with partial path, never truncated Y, never raise to force PASS).
  Ladder reruns (N += 40, max 2) each get the same cap; a third
  refusal stops the curve for repricing from logged per-depth δ.
- **Q-verifier** (light, same turn as export lands):
  `stoll_q_verifier.py drafts/stoll_q_t{t}_export.json
  drafts/t{t}_selmer_export.json` recomputing cond2 from Y+σ.
  C7/C13 still owe this; do not accumulate the debt on Branch A.
  Until its RESULT exists, wording is "exporter-asserted", never
  "verifier-passed" for the q-export.

Depth expectation: depth 1 at both C7 and C13, |Y|=4; budget
scenarios only (calls ≈ (2t+1)·(3 + 8·(depth+1)) per N run at
4 reps, double reps ⇒ double tree calls). Depth ≥ 2 on Branch A
is a measurement outcome, not a failure; it reprices L via δ.

## 5. Claims discipline

- Allowed after a PASS, labels in the same sentence: "t6/t8 cond2
  `q_computed` PASS, depth d, |Y|=…, N=a/b stable, constancy
  mod4/partition, calib=1, EXIT:0 — unconditional (bnfcertify=1,
  isoUsed=0; t6 depUsed=1 flagged), Q-verifier <status>."
  For t ≥ 9 add "GRH-conditional" (+ iso/norm-audit labels where
  applicable). Cond2 PASS alone closes no curve: theory-bridge
  fields (B2a/B2b/B3/S1a/S1b), Coleman true-Ann assembly, GRH
  removal, and Lean instantiation remain per curve.
- Forbidden: halving before JSON+verifier; re-selected test
  elements; Branch B disk/reps on Branch A; bare kerDim for
  t16/t17 (kerDimUpper 5/7); quoting EXIT:4 trust-floor refusals
  or cap expiries as cond2 failures; extrapolating C7/C13
  depth/N/runtime to Branch A as measurements; any
  commit/push/submit wording without Jason approval.

## Friction footer

- Slowed by: Branch A Selmer "done" in every status sheet means
  RESULT lines only — the t{t} scripts never wrote JSON, so the
  cond2 queue's true head is eleven export reruns, invisible
  until the scripts (not the sheets) were grepped for `writefile`;
  and the Branch A disk is stated three ways across docs
  (y≡0 mod 12 slice / y≡0 mod 4 disk / mod-8 subdisk) with reps
  pinned nowhere.
- Guessed: L_pred linear in t from two points (t7/t13, Branch B
  reps, depth 1); depth stays 1 on Branch A; constancy already
  at mod 4; make_exporter schema-v2 accepts t6/t9 shapes;
  export reruns fit 1800s. Each guess has a named gate above
  (ladder, depth cap, pilot reps, loud generator failure, cap
  expiry = diagnose) so a wrong guess costs one slot, not a claim.
- Rule that would help: a Selmer curve is "done" only when its
  JSON + verifier PASS + sha256 are on record alongside the
  RESULT line — status sheets quote all four or say "log only,
  JSON owed"; and every branch's cond2 disk (congruence, reps,
  sqrt sign) is pinned in one place before its first halving
  brief is staffed.
