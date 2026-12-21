# t11 prod decision refresh — after t12/t14 landed, behind t15 diag (swarm44 3/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted without Jason
approval. Sources: `drafts/t11_prod_price.md`,
`drafts/t11_prod_queue_exact.md`, refreshed against
`drafts/cond2_rows_landed_v4.md`, `drafts/t12_loss_shift_reconcile.md`,
`drafts/next_slots_after_t14diag.md`, `drafts/t15_diag_queue_exact.md`,
and the t11/t12/t14 logs re-grepped this turn. This sheet decides
order and gates; it authorises no run — main/Jason do, in a free
serial slot (one heavy CAS at a time, Lean checks main-only
serialised, neither touched here).

## 0. Verdict

**t11 prod is unchanged in price, demoted in order, and amended in
gate.** Np stays **4030/4040** = ceil10(52+3958+15) from its own diag
Lmax; nothing t12/t14/t15 measured reprices t11 (its Lmax=3958 is now
the lane outlier vs t12=1896, t14=2426, and prod re-measures only its
own tree). Order per `next_slots_after_t14diag.md` §1/§5 clean branch:
**t15 diag N=3460 → L1 → t11 prod last/filler** — t11 prod is claim
hygiene only, ~400–456s wall anchor (diag 456s@4200), slot ~8 min;
filler exception: a ≥15 min main hold too short for t15/L1 may run
t11 prod first. Skipping prod outright remains legitimate (diag +
verifier ok=1 already on record); relabelling diag as prod is not.

The one material change since the queue sheet: **its exact-loss
acceptance gate (§3.2, per-depth {259,2153,3377,3919,3958} reproduced
exactly, "any change = precision story broken") is superseded and
must not be launched under.** t12 prod proved tracked-precision loss
shifts benignly downward as N drops; t14 prod retry1 launched and
landed under the pre-registered benign-tolerance form. t11 prod
launches only with the amended gate (§3 below) written into its
START header, exactly as t14's was.

Labels travelling with every t11 number, same sentence:
**GRH-conditional** (certify EXIT:124 @900s on record; driver prints
`GRH=1`), Stage-1/halving, not true-Ann; t=11, s=kerDim=4,
kerSigmaDim=0, rankSigma=4, sigmaD0≠0, isoUsed=0, T=52, e=21, g=10,
reps 4,8,12,16,20,24,28,32, disk y≡0 mod 4, constancy mod4, halve
acceptance driver-trust (cert witnesses unexported). A prod PASS
upgrades none of these: GRH removal, Coleman true-Ann assembly,
theory-bridge fields, and Lean instantiation remain separate gates;
never "t11/Branch A/H2 closed".

## 1. What t12/t14 landing changed (measured, on record)

- **t12 prod LANDED, claim ALLOWED amended**
  (`halving_t12_prod_v7_n1970_20261220.log`): RESULT cond2=1 depth4
  |Y|=4 N=1970/1980 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0,
  EXIT:0; LOSSCHECK per_depth {0:115,1:873,2:1460,3:1869,4:1889}
  Lmax=1889 vs diag 1896 (shift −1…−7, benign direction),
  cert_min=100, REPRO Y_equal=True, acceptance overall True;
  Q-verifier ok=1 VERIFY_EXIT:0
  (`stoll_q_t12_prod_v7_verify_20261220.log`). Exact-loss gate held
  the claim until `t12_loss_shift_reconcile.md` §0/§4 superseded it
  (sqrt-Newton tracked-precision sawtooth; loss is a non-decreasing
  step function of N in every comparable pair on disk) and main
  recorded `claim=quotable_amended` in the log tail.
- **t14 prod retry1 LANDED, quotable benign-tolerance**
  (`halving_t14_prod_v7_n2510_retry1_20261220.log`, START header
  pre-registers `loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-
  minprec>=64-Yequal`): RESULT cond2=1 depth4 |Y|=4 N=2510/2520
  stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0, EXIT:0, wall
  ~681s; LOSSCHECK {0:134,1:1117,2:1891,3:2420,4:2425} Lmax=2425 vs
  diag 2426 (0…−1), minprec=95≥64, Y_equal=True; Q-verifier ok=1
  VERIFY_EXIT:0 (`stoll_q_t14_prod_v7_verify_20261220.log`).
  Attempt1 died with no EXIT/RESULT (harness death, not cond2
  failure) — see §4 hold discipline.
- **t11 itself unchanged:** sole `RESULT stoll_q t=11` on disk is the
  diag (`halving_t11_diag_v7_n4200_20261220.log`: cond2=1 depth4
  |Y|=4 N=4200/4210 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0,
  EXIT:0), Q-verifier ok=1 on the diag export
  (`stoll_q_t11_diag_v7_verify2.log`, VERIFY_EXIT:0; earlier ok=0 was
  the stale doubling rule, kept as record). Prod outputs still
  absent at writing: no `stoll_q_t11_export.json`, no
  `halving_t11_prod*` log. Diag stays diag-labelled forever; verifier
  ok=1 upgraded its verification, not its rung.
- **Pins re-verified this turn, no drift:** driver
  `stoll_halving_v7.py` sha256 `5aacec3d…a7f9`, helper
  `stoll_halving_hilbert_fast.gp` `a5143aeb…da07`, Selmer
  `t11_selmer_fast_v3.json` `dc21cc7a…bc28`, verifier
  `stoll_q_verifier.py` `0f864e91…ee97ee` (full hashes in
  `t11_prod_queue_exact.md` §0) — same driver/helper that landed
  t12/t14. Any drift at launch = stop, toy/calib rerun + reprice
  decision, never silent prod on new code.

## 2. Position behind t15: what t15's outcome does/doesn't do to t11

t15 diag (N=3460/3470, queue-ready per `t15_diag_queue_exact.md`,
GRH-conditional, s=kerDim=5, T=68) goes first because it is the only
candidate producing new mathematical information and repricing the
t15–t18 lane; t11 prod produces none. Branch discipline:

- **t15 diag lands clean** (cond2=1, EXIT:0, verifier ok=1): t11
  decision untouched — same N, same amended gate, still behind L1
  except the ≥15 min filler exception. t15's Lmax reprices t15 prod
  and t16–t18 forecasts, never t11.
- **t15 diag cap-expires / saturates / cond2≠1:** that is a t15
  conditioning datum (t11-like outlier branch), not a t11 precision
  break — t11's tree is already measured complete at N=4200. It does
  **not** invalidate the t11 price or gate. But CAS-lane diagnosis
  comes first if the failure mode is harness/driver-shaped (death
  with no EXIT, sha drift, verifier mismatch): t11 prod held until
  main records the mode, since it shares driver/helper/verifier.
  A pure t15 loss-saturation (EXIT:4/124 with RESULT absent but log
  coherent) does not hold t11; filler order may proceed.
- **t15 not yet run / hold fragments:** filler exception stands —
  t11 prod in the first ≥15 min piece, t15 at first ≥25 min hold,
  L1 at first ≥2 h hold (`next_slots_after_t14diag.md` §5).
- Either way, t11 prod never jumps ahead of a *running* heavy CAS,
  and its slot is never used to extend t15/t14 caps: cap expiry
  anywhere is record + diagnose + stop, further rungs are a fresh
  main/Jason machine-commitment decision.

## 3. Gates and ceilings for the t11 prod slot (all required)

Ceilings, unchanged from price/queue sheets, no escalation ladder:
outer `timeout 1800`, `--gp-timeout 600`, depth-cap 40, guard 10
(pair 4030/4040), memGate MemAvailable ≥300 MiB evaluated at launch
minute inside the wrapper (available, not free; refusal = in-log
EXIT:99, driver never started, re-date with fresh log name when avail
recovers). No `--force`, no `--allow-partition-union`, no
tolerance/trust-floor widening, no resume from diag, no overwriting
any existing log/export (re-date filenames if launched on a later
date). Invocation = diag invocation with only N, output, log, START
header changed (exact block: `t11_prod_queue_exact.md` §2, with the
START header amended per below); main confirms CLI parity, invents
no flags.

Preflight (main only, else stop): pins as §1; verifier gate lines
`ok=1` + `VERIFY_EXIT:0` present in
`stoll_q_t11_diag_v7_verify2.log`; no live heavy CAS (`pgrep` clean
and predecessor log shows `EXIT:`); prod log/export/verify-log names
absent; START header carries GRH-conditional, cap1800/gp-timeout600,
avail + memGate=PASS, the three shas, **and the amended loss gate
verbatim in substance**:
`loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=52-Yequal`
(i.e. Lmax_prod ≤ 3973, worst-node min_abs_prec ≥ T=52). Launch
head must read preflight `t=11 s=4 kerDim=4 kerSigmaDim=0
rankSigma=4 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=4030
floor=52 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
`trust_floor T=52 N=4030 loss_budget=3978`; any mismatch = record +
stop, no in-slot relaunch.

Acceptance (same slot, main only, after `EXIT:` appears):

1. RESULT exactly `RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed
   depth=4 |Y|=4 N=4030/4040 stable=1 constancy=mod4 calib=1 GRH=1
   isoUsed=0` and `EXIT:0`. Missing RESULT = failure regardless of
   EXIT; `GRH≠1` = provenance break, stop.
2. **Amended loss gate (supersedes queue §3.2 exact equality):**
   depth/|Y|/Y identical to diag export
   (`stoll_q_t11_diag_v7_n4200_export.json`); per-depth NODE loss
   maxima and Lmax recorded verbatim in the log tail (LOSSCHECK/
   REPRO extraction as queue §3.2); expect Lmax_prod − 3958 ∈
   [−10, 0] typically (t12: −7, t14: −1; t11's ΔN is only −170, so
   0…−few is the expected signature — a prediction, not a gate).
   Gate is: Lmax_prod ≤ 3958+15=3973 **and** worst-node
   min_abs_prec ≥ 52 **and** Y/depth equal. A positive shift eating
   the margin, Lmax beyond tolerance, or Y/depth movement = stop,
   quote neither run as prod until reconciled. Cert nodes =30,
   cert_min ≥52 (predicted ≈89 by 1:1 N-shift from diag min 259;
   gate is ≥52, prediction is not).
3. Export acceptance all true, `cond2_excluded_in_Y=[]`.
4. Q-verifier same slot, new log, never overwriting diag logs:
   `RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1 claimed=1
   excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0. Scope honesty:
   verifier checks claim shape, not halving arithmetic; ok=1 is not
   independent cert checking.

Claim wording, only after all gates: "t11 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=4030/4040 stable=1, constancy=mod4,
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/halving
not true-Ann, isoUsed=0, halve acceptance driver-trust (cert
witnesses unexported), benign-tolerance loss gate (Lmax_prod vs diag
3958 recorded verbatim)." Fold-in on landing (main):
STATUS/plan/OBLIGATIONS/README/agents.md + cond2 queue Gate-T11 line;
diag log/export and both diag verify logs kept as provenance.
Nothing committed/pushed/submitted without Jason approval.

## 4. Hold discipline (t14 attempt1 lesson)

t14 prod attempt1 died ~34s in with no EXIT/RESULT/export; retry1
main-held landed. t12 attempt1 died the same way earlier. For an
~8 min t11 slot, **main-held foreground is preferred** over the
queue sheet's detached wrapper when main's hold covers the slot —
the log tail is witnessed live and a death is recorded same-turn.
Detached (`setsid`+`nohup`, queue §2) only if the hold might end
mid-tree, and then pid + START timestamp go on the status sheet
until EXIT is recorded. A no-EXIT death is a harness event, not a
cond2 failure: record mode, do not auto-relaunch blind a second
time in-slot; retry is a fresh main decision at same N/caps/gate
with a fresh log name. While running, quote only "t11 prod v7
N=4030/4040 running, GRH-conditional, no RESULT yet"; no wall-clock
promise under the 1800s cap.

## 5. Unknowns (none may be guessed)

1. Whether main/Jason want the prod rung at all — hygiene only,
   N drops 4200→4030 (−4%); skipping is legitimate, relabelling
   diag is not. This sheet's order (last/filler) already prices
   that judgement; it does not override it.
2. Prod Lmax shift within [−10,0] expectation and cert_min
   (≈89 predicted); gates are the tolerance/floor in §3, not the
   predictions.
3. Prod wall-clock at N=4030 (anchor diag 456s@4200; fresh tree,
   not a replay) and slot timing vs t15 diag/L1 — main's call at
   launch minute.
4. t15 diag outcome and its lane-repricing; per §2 it moves t11
   only via shared-harness failure modes, never via its Lmax.

## Friction

- Friction: the exact-loss gate was re-encoded in the t11 queue
  sheet after the C19 §4 fix already existed, then t12 prod landed
  into a held claim needing a reconciliation doc + main NOTE + t14
  hold (`t12_loss_shift_reconcile.md` friction footer). This refresh
  is the third sheet carrying the correction. Rule candidate,
  smallest form: every new queue/pricing sheet greps itself for
  "any change = precision story broken" / exact `Lmax =` equality
  before handoff and replaces with the benign-tolerance gate;
  measure by whether t11 prod passes without a supersession note.
- Friction: "after t15" in this sheet's title invites reading t15
  as landed; it is not — no `halving_t15_*`/`stoll_q_t15_*` on disk
  at writing, t15 diag is queue-ready behind its own gates
  (incl. the unrecorded norm-audit landing discharge). Rule
  candidate: decision-refresh sheets state predecessor landed/
  queued status in the verdict paragraph, not just the title.
- Friction: detached-vs-main-held guidance now differs across
  sheets (queue §2 detached to survive parent death; t14/t15 sheets
  main-held after no-EXIT deaths). §4 reconciles by hold length,
  but the template still carries both. Rule candidate: queue
  template picks launch mode from expected wall vs hold length in
  one line, so each sheet doesn't re-litigate it.
- Guessed: Lmax shift 0…−few at ΔN=−170 (envelope from t12/t14,
  not measured for t11); cert_min ≈89; prod wall ~400–456s.
  Everything else traced to the logs/sheets quoted above.
