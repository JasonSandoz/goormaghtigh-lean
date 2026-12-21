# cond2 rollout after t6/t8 — t4 (vacuous, verified) → t5 → remaining Branch A

Date: 2026-12-20 (H2 swarm13 10/10). Disjoint scope: this file only.
No Lean, no git, no heavy CAS by author; nothing
committed/pushed/submitted. Synthesises landed logs/exports only.
Supersedes the *order/N pricing* in `branchA_cond2_rollout.md` /
`branchA_cond2_queue.md` where they conflict with landed t6/t8 runs;
their gates/claims discipline still stand.

## 0. Headline

1. **t4 cond2 is vacuous — verified on the v3 full-basis export, no
   halving slot needed** (§1). It joins C7 as an `im_eq_pi2Gamma`
   curve, and unlike the old v2 exports this is not the s=1
   `<d0>`-only artefact: v3 kerDim genuinely equals 1.
2. **t5 is the next real halving and the cheapest remaining one**:
   s=2, certified unconditional, v3 JSON + verifier PASS already
   landed; only disk pinning, toy/calibration, halving, Q-verifier
   remain (§2).
3. **t6 cond2 PASS landed** (`halving_t6_prod_v6_n610_20261220.log`:
   `RESULT stoll_q t=6 s=3 cond2=1 tag=q_computed depth=4 |Y|=4
   N=610/620 stable=1 constancy=mod4 calib=1`, EXIT:0;
   `stoll_q_t6_verify.log` verifier ok=1). **t8 diag PASS landed**
   (`halving_t8_diag_v6_n1400_20261220.log`: same shape, depth=4,
   |Y|=4, N=1400/1410, constancy=mod4, EXIT:0; diag verifier ok=1),
   but the t8 *prod* rerun (`halving_t8_prod_v6_n1280_20261220.log`,
   restarted 2026-12-20T09:19Z after a truncated attempt) had **no
   RESULT/EXIT at writing** — do not quote t8 as prod-PASS until it
   lands; diag PASS + verifier is the current claim ceiling.
4. **Old N_start table is dead.** Rollout predicted N=100 (t6) /
   120 (t8), depth 1; reality is depth 4, N=610/620 and 1400/1410.
   Every remaining curve must be repriced from the t6/t8 loss/depth
   data before its halving slot is staffed — inheriting rollout §3
   numbers would burn slots on EXIT:4 ladders (§3).

## 1. t4 — vacuity verification (s=1)

Criterion (`cond2_vacuity_screen.md` §1): cond2
`q(i(X)+Γ) ∩ im σ ⊆ π₂(Γ)`, `π₂(Γ)={0,σ(d0)}`, is vacuous iff
`rank σ = 1` with `σ(d0) ≠ 0` (then `im σ = π₂(Γ)`), or rank 0.

Landed evidence, all v3 (full kernel basis):

| item | value | source |
|---|---|---|
| kerDim = s | 1 (threshold 1, slack 0, kerDimUpper 1) | `pari_20261220_t4_selmer_v3.log` RESULT |
| kerSigmaDim | 0 ⇒ rank σ = s − 0 = 1 | `t4_selmer_fast_v3.json` |
| sigmaD0 | `[0,0,0,0,0,0,1,0,1]` ≠ 0 | `t4_selmer_fast_v3.json` |
| kerEqD0 / g0ok / cond1 | 1 / 1 / 1 (sigma_rank 9/9) | v3 RESULT |
| certify | mode=2, result=1, log `pari_20261219_t4_certify2.log` | v3 RESULT + JSON provenance |
| verifier | PASS, 0 errors, 1 warning (quadpair square-in-extension exporter-asserted; beta ∈ Im δ_v not independently rechecked) | `t4_v3_verify.log`, VERIFY_EXIT:0 |
| isoUsed / depUsed | 0 / 0 | v3 RESULT |

Hence `im σ = {0, sigmaD0} = π₂(Γ)`, exclusion set `2^1−2 = 0`,
tag **`im_eq_pi2Gamma`**, q not computed, no halving, no disk/N
question. This is unconditional (bnfcertify=1 merged with log
pointer, not hand-upgraded). Two caveats to carry in every claim
sentence: (i) the verifier's quadpair warning above; (ii) vacuity
is only as strong as the v3 Selmer basis — quote v3 sha/RESULT,
never the v2 export (v2's s=1 was the `<d0>` construction; for t4
kerEqD0=1 makes them coincide in dimension, but v3 is the
full-basis proof). Remaining t4 work is paperwork only: record
tag + this verification in the bridge/status fold-in; no CAS slot.

## 2. t5 — next halving (s=2, unconditional)

| item | value | source |
|---|---|---|
| kerDim = s | 2 (threshold 2, slack 0, kerDimUpper 2, kerEqD0=0) | `pari_20261220_t5_selmer_v3.log` RESULT |
| kerSigmaDim / cond1 | 0 / true ⇒ rank σ = 2, \|im σ\|=4 | `t5_selmer_fast_v3.json` |
| sigmaD0 | `[0,0,0,0,0,0,0,0,0,1,0]` ≠ 0 | v3 JSON |
| exclusion set | `2^2−2 = 2` elements — **not vacuous**, tag must be `q_computed` | criterion §1 |
| certify | mode=2, result=1, log `pari_20261219_t5_certify.log` | v3 RESULT |
| verifier | PASS, 0 errors, 1 warning (quadpair, as t4) | `t5_v3_verify.log` |
| isoUsed / depUsed | 0 / 0; sigma_rank 11/11, g0ok=1 | v3 RESULT |
| halving | **none run yet**; no `stoll_q_t5*` export | drafts/ listing |

Rollout for t5 (one heavy CAS at a time; RESULT line or it failed):

1. **Pin the disk first (non-CAS, blocking).** t6/t8 settled
   Branch A constancy at mod 4 (`constancy=mod4`, reps
   4,8,…,32), but no landed doc pins t5's slice/disk — do not
   silently inherit X_A={y≡0 mod 4} or Branch B's y≡4 mod 8.
   Main/bridge owner states t5's disk + reps in the brief; if it
   is X_A, the t6/t8 8-rep set is the precedent and a split by
   mod-8 class triggers partition-union, finer split stops.
2. **Toy + calibration slot** (cap 600s, queue §2T): mu=1→0,
   mu=−z→sigmaD0 from the v3 JSON verbatim (test elements never
   re-selected; JSON sha256 pinned in log).
3. **Halving slot, repriced N.** Do not use rollout-style
   N≈90–110. t6 (s=3) needed 610/620 at depth 4; t5 is smaller
   (t=5, s=2) but depth is the expensive axis and is unmeasured
   at t5. Staff with a diagnostic-first ladder: diag run to
   measure depth/loss, then prod at measured N with N+10
   stability rerun, identical Y required. Pre-register caps in
   the brief; cap expiry = record + diagnose, never silently
   extend (longer = Jason machine-commitment decision).
   `--depth-cap 40` FAIL cap, trust-floor EXIT:4 is the guard
   working, not a cond2 failure.
4. **Q-verifier same turn** (`stoll_q_verifier.py` on the q-export
   + v3 Selmer JSON); until its RESULT, wording is
   "exporter-asserted". Claim then: "t5 cond2 `q_computed` PASS,
   depth d, |Y|=…, N=a/b stable, constancy …, calib=1, EXIT:0 —
   unconditional (bnfcertify=1, isoUsed=0, depUsed=0; quadpair
   verifier warning carried), Q-verifier <status>." Cond2 PASS
   alone closes no curve (bridge fields, Coleman assembly, Lean
   instantiation remain).

## 3. Remaining Branch A after t6/t8 (and t4/t5)

All rows: cond1=1, g0ok=1, σ full rank in landed RESULT lines
(`pari_20261219_t*_selmer_fast*.log`); **no Selmer JSON exists for
any of them** (only t4/t5/t6/t8 v3 + C7/C13/C19), so each starts
with a v3-style full-basis export slot + verifier PASS before any
halving (halving before JSON is forbidden). All are
**GRH-conditional** (GRH=1; certify timeouts on record t9–t12
full EXIT:124 @900s — do not silently extend caps; GRH removal is
the δ≤slack route, not certify). s below = kerDim from RESULT;
rank σ = s is *inferred* (kerSigmaDim=0 not yet JSON-verified for
these curves — the export must confirm it, as v2→v3 did for
t5/t6/t8).

| order | curve | s=kerDim | excl. 2^s−2 | cert | blockers / flags |
|---|---|---|---|---|---|
| 1 | t10 | 2 | 2 | GRH | clean (isoUsed=0); smallest exclusion, first after t5 |
| 2 | t9 | 4 | 14 | GRH | clgp order 2 — schema/export shape stress test; hand-port fallback budgeted |
| 3 | t11 | 4 | 14 | GRH | clean |
| 4 | t16* | 3 | 6 | GRH | isoUsed=2: quote kerDimUpper=5, never bare s; iso rows replaced/justified before halving trusted (iso can shrink kernel — dangerous direction) |
| 5 | t15* | 5 | 30 | GRH | norm-test audit owed (wrong least-nonsquare entries, span full) before halving trusts im σ |
| 6 | t17* | 5 | 30 | GRH | isoUsed=2, kerDimUpper=7; same iso gate as t16 |
| 7 | t14 | 6 | 62 | GRH | clean |
| 8 | t12 | 7 | 126 | GRH | clean |
| 9 | t18 | 11 | 2046 | GRH | last: largest s and degree; depth/\|Y\| unknown |
| — | t13=C13 | 2 | 2 | GRH | cond2 already PASS (Branch B sheet); [269] audit debt attached |
| — | t19=C19 | 6 | 62 | GRH | Branch B sheet (`c19_halving_runbook.md`); isoUsed=1 |
| — | t20/t21/t22 | — | — | — | no cond2 needed (height/finite route) |

Starred curves: if the non-CAS prerequisite is unmet when reached,
defer behind the next unstarred curve; do not block the queue.
Per-curve sequence = export slot (cap 1800s, RESULT must match
landed log: kerDim, sigma_rank=(2t+1)/(2t+1), cond1=1, isoUsed
unchanged; `omittedModelBadPrimes` empty or justified — 269
lesson) → verifier PASS → toy/calibration (600s) → halving →
Q-verifier same turn.

**Repricing rule (replaces rollout §3):** depth 4 at both t6/t8,
N=610 (t6) / 1400 (t8) — N grows much faster than the old
T+L_pred fit. No honest N_start exists for t9–t18 until a diag
run measures depth/loss at that t; staff each halving as
diag → prod-at-measured-N → N+10 stability, with caps
pre-registered per curve in its brief (expect ≥ t8 scale for
t ≥ 9; anything beyond pre-registered caps is a Jason decision).
Loss is v₂(rep)- and depth-driven (`halving_diag_analysis.md`),
so diag logs must record per-depth loss, not just EXIT code.
Disk: X_A mod-4 constancy is now measured at t6/t8; reuse the
8-rep set until a curve splits, then partition-union/stop per
queue §2H — never Branch B reps.

Claims discipline unchanged: labels in the same sentence
(GRH-conditional, iso/norm-audit flags, kerDimUpper for t16/t17,
depUsed=1 for t6); EXIT:4/EXIT:124 never quoted as cond2
failures; diag PASS never quoted as prod PASS; cond2 PASS alone
closes no curve.

## Friction footer

- Slowed by: three generations of cond2 docs (vacuity screen →
  rollout/queue → t6/t8 exec) with stale state at each layer —
  rollout says "no Branch A JSON, N≈100, depth 1" while disk now
  has v3 JSONs, depth 4, N=610/1400; t8 prod-vs-diag status is
  only visible by grepping log tails, and t5's disk is pinned
  nowhere. RESULT-line grepping across ~15 log naming schemes
  was the only reliable state source.
- Guessed: t5 depth/N will be ≤ t6 scale (smaller t and s, but
  depth is unmeasured and was the surprise axis twice); t9–t18
  rank σ = s (kerSigmaDim=0 inferred, JSON-unverified); order
  t10→t9→t11 inherited from queue §1 rather than re-derived
  under new N pricing — if diag N at t10 explodes, re-order by
  measured cost, not by s alone.
- Rule that would help: one live cond2 ledger (curve ×
  JSON/verifier/halving/Q-verifier, RESULT line + sha per cell)
  updated in the turn each slot lands, and every halving brief
  quotes measured depth/loss from the nearest landed curve —
  N_start formulas retire once two real points exist.
