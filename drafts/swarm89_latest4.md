# swarm89 6/10 — latest4 runs identification + RESULT/EXIT/vacuous

Checked 2026-12-21 ~17:26–17:28Z (~09:26–09:28 PST), light `gh run
view/--log` only. All workflow `heavy-slot`, event `workflow_dispatch`,
single job `slot`. Identity from log `kind:/target:/args:/head:` (+`env:`)
lines; the one in-progress run exposes no log/target via API — kind
only, from install steps; target not guessed.

| run | head | kind / target / args | status | RESULT (verbatim, final) / EXIT |
|---|---|---|---|---|
| 50856883906 | 2501fa63 | python `drafts/delta_factorbase_double.py --run-slot --t 9`, env `DELTA_FB_AUTHORIZED=1` (timeout 2700) | completed **success** 17:22:41Z | `RESULT delta_factorbase_double t=9 B=2 verdict=STABLE clgp_seq=2,2,2,2 hR_ratio_max=0 rungs=4 delta_paid=0 grh=1 evidence_only=1`; EXIT:0, slot 7s, maxRSS 416MB |
| 50856895105 | 2501fa63 | python `drafts/delta_factorbase_double.py --run-slot --t 12`, env `DELTA_FB_AUTHORIZED=1` (timeout 3900) | completed **success** 17:24:09Z | `RESULT delta_factorbase_double t=12 B=2 verdict=STABLE clgp_seq=1,1,1,1 hR_ratio_max=0 rungs=4 delta_paid=0 grh=1 evidence_only=1`; EXIT:0, slot 46s, maxRSS 1.88GB |
| 50857142544 | bdb2b27e | gp `drafts/delta_shard_t9_cal.gp` (no args, timeout 300) | completed **success** 17:24:04Z | `RESULT delta_shard_t9 shard=0 lo=2 hi=200000 primes=17984 tested=18472 skip=43314 e0=9206 e1=9266 bad=0 spot_ok=1 clgp=2 fu=8 elapsed_ms=17302`; EXIT:0, slot 18s, maxRSS 22MB |
| 50856555637 | 6f1106bd | sage `drafts/coleman_t14_export.py` (no args, timeout 900) | completed **success** 17:27:02Z | `RESULT exit=0 schema=coleman_d0/v2 t=14 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=25 alpha0_pass_rows=1 A_full_pass_rows=25 A_hol_pass_rows=1 gate_row=0 prec=12 guard_prec=20 stable=1 ortho=1 elapsed=343.35`; EXIT:0, slot 347s, maxRSS 624MB; wrote `drafts/coleman_t14_p3_logD0_export.json` (in runner) |
| 50854840015 | 6076f52e | kind **gp or python** (PARI/GP install success; Lean/Sage/OAI skipped), target unknown | **in_progress** at 17:28:14Z, `Run slot` since 17:11:56Z (>16 min) | no RESULT/EXIT yet; do not fold |

Per-rung lines (delta_fb): t9 rungs c=0.0/0.6/1.2/2.4 all
`clgp=2 cyc=[2] fu=8 reg=436575628.83670325818572052815981599471
hR=873151257.67340651637144105631963198942` (ms 178/710/1714/4155);
t12 all `clgp=1 cyc=[] fu=11
reg=hR=88947716976483.406725767866184523584086` (ms 875/3740/10479/30299).
(`gp=[2, 17, 3]` in START lines is PARI `version()`, not a prime list.)

## Vacuous check

- **50856883906 (delta_fb t9) NON-vacuous evidence, pays nothing:**
  4 real rungs, rung ms strictly growing, baseline provenance assert
  passed (clgp=2, fu=8=t−1), hR identical across rungs. But
  `delta_paid=0 grh=1 evidence_only=1` — quote only as stability
  evidence. Caveat from script header: rung 0 is PARI-default tech,
  explicit rungs are absolute c1=c2=c; if the PARI default exceeds
  2.4 the explicit rungs are weaker than baseline, so STABLE does
  not by itself bound delta_class (a disagreeing rung would have
  been a finding; agreement is weaker). Cross-ref
  `drafts/delta_fb_t9_result.md` (same run, already extracted).
- **50856895105 (delta_fb t12) NON-vacuous evidence, pays nothing:**
  same shape, clgp=1/fu=11 at all 4 rungs, hR_ratio_max=0,
  `delta_paid=0 grh=1 evidence_only=1`, same weaker-than-baseline
  caveat. t9+t12 are the B=2 tightest-slack pair, so this is the
  right pair to have probed; still not a delta payment.
- **50857142544 (delta_shard t9 shard0) NON-vacuous, partial:**
  spot identity verified (`spot_ok=1`, e0=[0]~), 18,472 prime ideals
  tested with both classes populated (e0=9206, e1=9266), bad=0,
  clgp/fu provenance assert passed. But range is only p∈[2,200000]
  of BOUND=47685028, shard 0 only; per script header "Shard complete
  != cert=1; Phase 2 owed; delta_paid=0". RESULT line itself carries
  no delta_paid/grh/cert fields — do not quote it as certification.
- **50856555637 (coleman t14) NON-vacuous, flips prior negative:**
  kernel_dim=25 at both prec=12 (`mv=-5 s=5`) and guard_prec=20,
  alpha0_pass_rows=1, A_full_pass_rows=25, A_hol_pass_rows=1,
  gate_row=0, stable=1, ortho=1. Contrast 50855181061 (swarm87)
  prec=10/guard15 `stable=0` EXIT:1 — higher precision (12/20, same
  fix as t11 in swarm88) is the visible change. GRH=1 label whole;
  no true-annihilator/validator line in this log, Stage-1 export only.
- **50854840015 UNCHECKABLE yet:** in_progress >16 min in `Run slot`,
  no log until completion; target/env unknown for the fourth
  consecutive sweep (swarm86/87/88/89). Re-check post-completion.
  Do not fold.

FOLD: delta_fb t9 50856883906@2501fa63 EXIT:0 verdict=STABLE
clgp_seq=2,2,2,2 hR_ratio_max=0 delta_paid=0 grh=1 evidence_only=1
(weaker-than-baseline caveat if PARI default c>2.4); delta_fb t12
50856895105@2501fa63 EXIT:0 verdict=STABLE clgp_seq=1,1,1,1
delta_paid=0 grh=1 evidence_only=1 (same caveat); delta_shard t9
shard0 50857142544@bdb2b27e EXIT:0 p∈[2,200000]/BOUND47685028
tested=18472 e0=9206 e1=9266 bad=0 spot_ok=1, Phase 2 owed, not
cert=1, delta_paid=0; coleman t14 50856555637@6f1106bd EXIT:0
prec12/guard20 kernel_dim=25 stable=1 ortho=1 GRH=1 Stage-1 export
only (flips 50855181061 stable=0 at prec10); 50854840015 (gp/python,
@6076f52e, >16min) still in_progress, target unknown, fold nothing.
H2 open; no delta paid, no curve/leaf closed by this set alone.

Friction: FOLD: (1) 50854840015 target unknown for 4th consecutive
sweep — dispatcher run-id→target+env ledger at dispatch time still
unapplied; measure: next sweep 0 "target unknown" rows. (2) RESULT
schema drift again: delta_shard RESULT lacks the delta_paid/grh
fields delta_fb/coleman carry, so its not-a-cert status lives only
in the .gp header — require delta_paid=/grh= on every delta RESULT.
(3) `gp=[2, 17, 3]` START field is PARI version() masquerading as a
prime list — rename to gp_version= before someone folds it as a
factor base. (4) `gh run list` returned HTTP 500 once this sweep;
per-id `gh run view` worked — prefer per-id views in briefs.
