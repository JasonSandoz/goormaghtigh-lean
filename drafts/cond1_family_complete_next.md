# cond1 family completion — all but t18 measured, t9 sole cond1=0 (H2 swarm32 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Synthesis of
landed v3 RESULT/verifier logs only.

Sources: `drafts/pari_20261220_t{4,5,6,8,9,10,11,12,14,15,16}_selmer_v3.log`,
`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
`drafts/t{4,5,6,8,9,10,11,12,14,15,16,17}_v3_verify.log`,
`drafts/pari_20261220_t18_selmer_v3.log` (START only, no RESULT at
writing), `drafts/cond1_hazard_screen.md` §1 (Branch B cohort),
`drafts/t9_cond1_adjudication.md`, `drafts/t18_halving_diag_pricing.md`.

## 0. Headline

**Every curve in the cond1 family except t18 now has a full-basis
(s = kerDim) cond1 measurement, and t9 is the sole cond1=0.**
The seven-curve unmeasured set of `cond1_hazard_screen.md`
(t11, t12, t14, t15, t16, t17, t18) has shrunk to one: t18,
whose v3 export is running (`START t18 v3 GRH export cap1800
2026-12-20T11:17:09Z cond1 unmeasured s=11`, log tail still at
disc/index/sign lines, no RESULT). Its s=11 measurement is the
last cond1 datum the family owes; §3 states exactly what each
outcome decides. Until that RESULT lands, quote t18 only as
**v3 running / no RESULT, GRH-conditional, cond1 unmeasured at
s=11** — the void s=1 `cond1=1` from 2026-12-19 (σ paired only
against ⟨d0⟩) must not be quoted.

Out of scope, unchanged: t3 (no Selmer data landed), t20/t21
(closed by height+finite certificate), t22 (eliminated) — no
cond1 owed by any of them.

## 1. The measured family

Branch A, v3 full-basis exports (sigmaCols = kerDim = s in every
verifier log; verifier PASS 0 errors in every row):

| curve | s | cond1 | ker/threshold/slack | isoUsed | status |
|---|---|---|---|---|---|
| t4 | 1 | 1 | 1/1/0 | 0 | certify=1, verifier PASS (0/1) |
| t5 | 2 | 1 | 2/2/0 | 0 | certify=1, verifier PASS (0/1) |
| t6 | 3 | 1 | 3/3/0 | 0 | certify=1, depUsed=1, verifier PASS (0/1) |
| t8 | 3 | 1 | 3/5/2 | 0 | certify=1, verifier PASS (0/2) |
| **t9** | **4** | **0** | **4/6/2** | **0** | **GRH-conditional, clgp order 2, verifier PASS (0/2)** |
| t10 | 2 | 1 | 2/7/5 | 0 | GRH-conditional, verifier PASS (0/3) |
| t11 | 4 | 1 | 4/8/4 | 0 | GRH-conditional, verifier PASS (0/2) |
| t12 | 7 | 1 | 7/9/2 | 0 | GRH-conditional, verifier PASS (0/3) |
| t14 | 6 | 1 | 6/11/5 | 0 | GRH-conditional, verifier PASS (0/3) |
| t15 | 5 | 1 | 5/12/7 | 0 | GRH-conditional, verifier PASS (0/3) |
| t16 | 3 | 1 | 3 (upper 5)/13/10 | 2 | GRH-conditional, verifier PASS (0/4) |
| t17 | 5 | 1 | 5 (upper 7)/14/9 | 2 | GRH-conditional, verifier PASS (0/4) |
| t18 | 11 | **unmeasured** | 11/15/4 (expected) | 0 (expected) | v3 running, no RESULT, GRH-conditional |

Branch B (full-basis, from `cond1_hazard_screen.md` §1, unchanged):
C7 s=1 cond1=1 certify=1; C13 s=2 cond1=1 GRH-conditional;
C19 s=6 cond1=1 GRH-conditional, isoUsed=1. All pass.

Family tally at writing: **14 pass / 1 fail / 1 unmeasured**
(12 Branch A + 3 Branch B measured; t18 pending). Every pass has
kerSigmaDim=0; t9 alone has kerSigmaDim=1, ker Σ = ⟨(1,0,1,1)⟩
with σ(d0)≠0 (`t9_cond1_adjudication.md`).

Quote discipline that travels with the table: GRH-conditional
rows stay GRH-conditional (cond1=1 does not upgrade class/unit
data); t16/t17 quote kerDimUpper=5/7, not bare ker3/ker5
(isoUsed=2 each, maximal-isotropic completion); no row here is a
cond2 claim — cond1=1 only licenses staffing cond2/halving work
downstream of that curve.

## 2. What the completed-except-t18 picture says

- **The hazard screen's ranking is retired except its head.**
  t12 (ranked #2, s=7, slack 2) passed at full basis; t17, t14,
  t15, t16, t11 all passed. The screen's exposure logic (more
  untested directions = more chances one is 2-adically trivial)
  produced no second failure in six draws, including the two
  iso-completion rows (t16/t17), whose epistemic caveat now
  attaches to kerDimUpper, not to cond1.
- **t9's discriminator survives.** t9 remains the only measured
  curve with nontrivial class group (order 2); every pass —
  now including s=7 (t12) and s=6 (t14, C19) — has trivial clgp.
  Still one positive, so still a hypothesis, but it has now
  survived six further full-basis tests that could have broken
  it. Failure remains structural (extra class locally trivial
  at 𝔓₂), not a dimension-count accident: Σ is (2t+1)×s with
  2t+1 ≫ s in every row.
- **s alone still does not predict.** Passes now span s=1..7;
  the failure sits mid-range at s=4. This cuts both ways for
  t18: s=11 is beyond every measured precedent (+4 over t12)
  and has the thinnest localDim/s margin (37/11 ≈ 3.4), yet
  nothing in the 14 passes suggests a size-driven failure mode,
  and t18's clgp is trivial (GRH-conditional) — it does not
  carry t9's one observed flag.

## 3. What the t18 s=11 measurement decides

Read cond1 off t18's own RESULT at s=kerDim only; a RESULT with
s≠11, or no RESULT, decides nothing and the quote stays
"unmeasured". Two outcomes:

**If cond1=1 (kerSigmaDim=0):**
1. Family complete: 15 pass / 1 fail, t9 the sole cond1=0 in
   the whole H2 cond1 family. The t9 anomaly is then priced as
   a single-curve repair (enlarged-Γ / adjudication route),
   not a family-wide hazard.
2. The t18 halving-diag veto (`t18_halving_diag_pricing.md` §1)
   loses its cond1 ground; staffing the diag becomes a pure
   cost/gate-checklist question (depth, loss, N pricing at
   e=35, exclusions 2046) rather than a gamble on an unmeasured
   σ. It does not by itself staff anything — the remaining §5
   gates there still apply.
3. cond2 queue has no cond1-blocked curve left except t9's
   special route; every other curve's downstream work is
   gated only by cond2 conditioning, GRH removal, and assembly.

**If cond1=0 (kerSigmaDim≥1):**
1. t9 stops being an anomaly: 14 pass / 2 fail, and the
   clgp discriminator breaks (t18 clgp trivial), forcing a
   re-adjudication of what predicts cond1 failure before any
   further downstream staffing that assumes it.
2. The t18 halving veto stays in force indefinitely — cond2 as
   formulated needs σ injective; t18 would need the t9-style
   enlarged-Γ/adjudication treatment first, at s=11 scale
   (2046 exclusions, no precedent), and its diag pricing sheet
   is void until that route exists.
3. Estimate impact is asymmetric: this is the last unmeasured
   curve and it is on the critical path (no spectral height
   bound, F(18)<0), so a fail reopens a family-level question
   at the worst-positioned curve, while a pass merely closes
   the ledger. Price the RESULT accordingly when it lands —
   do not pre-spend either outcome in estimates before then.

Either way: GRH-conditional label travels (certifyMode=0),
ker/threshold/slack must be read off the RESULT (expected
11/15/4, isoUsed=0 — verify, don't assume; any isoUsed>0 row
quotes kerDimUpper), and verifier PASS on the t18 json is
required before the row joins §1's table.

## 4. Next steps, in order

1. Main: when t18 RESULT lands, fold it into §1's table verbatim
   (s, cond1, kerSigmaDim, kerDimUpper, isoUsed, verifier
   verdict) and retire this file's "unmeasured" language in
   status/estimate sheets in the same fold — no stale quote.
2. If pass: lift cond1 ground of t18 diag veto; re-price diag
   per `t18_halving_diag_pricing.md` gates. If fail: commission
   t18 cond1 adjudication (ker Σ basis, σ(d0) check, clgp
   re-examination) before any t18 downstream slot.
3. t9 remains its own track regardless: sole cond1=0, enlarged-Γ
   route; t18's outcome changes its pricing context (§3), not
   its mathematics.

## Friction footer

- Trouble: t17's RESULT landed after `status_2217.md` quoted it
  running/no-RESULT, and t18 is running now — a family table
  written mid-flight invites both stale "unmeasured" quotes for
  t17 and a pre-claimed t18 row.
- Rule: quote t17 only as v3 retry2 + GRH-conditional +
  ker5/kerDimUpper7/threshold14/slack9 + s=5 + cond1=1/
  kerSigmaDim=0 + isoUsed=2 + verifier PASS (0/4); quote t18
  only as v3 running/no-RESULT, GRH-conditional, cond1
  unmeasured at s=11, until its own RESULT+verifier fold lands.
- Expected effect: the family ledger closes curve-by-curve on
  landed RESULTs only; the last unmeasured curve is neither
  stale-quoted nor double-counted, and t9's sole-fail status is
  stated exactly as far as measurement supports it.
