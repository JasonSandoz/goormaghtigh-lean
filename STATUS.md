# Status — R1_H2

Single source of truth. Update on every material change; README/plan.md link here, never contradict it.

- **Exact statement:** (copy from Left-to-Solve step page verbatim)
- **State:** OPEN / CONDITIONAL (list hypotheses) / PROVED (check log + axioms) / DISPROVED
- **Last verified check:** file, command, date, exit code, log path
- **Open obligations:** numbered, each with owner agent + discharge route
- **Next action:** one concrete step
- **Definition of done:** exact statement kernel-checked, no sorry, standard axioms only, minimal imports, pushed with detailed message, then Left-to-Solve submission

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled in README, plan.md, and Lean structures. GRH-conditional computations are hypotheses, never absorbed.

## Update 2026-12-19 overnight (hg + t22 verified)
- hg closure build 798/798 EXIT:0 (~/workspace/hg_closure_build.log; 243 built + 555 skipped on resume).
- `h2_spectral_hg_full.lean` CHECKED EXIT:0, log `h2_spectral_hg_check.log`: `hg_proved : Global Shape.Local`, `t_le_22_unconditional`, `t_le_21_unconditional` (log y ≥ 8.2), axioms propext/Classical.choice/Quot.sound only. Spectral tail is now UNCONDITIONAL on slice 4∣y, y>2000, y%12∈{0,8}, t≥6.
- `h2_t22_finite.lean` CHECKED EXIT:0 (drafts/check_logs_overnight/t22v2.log): t=22 branch-A eliminated, 137 candidates sieve p=5,7,11,13,17. Branch A remainder t∈{6..21}.
- Adapter v2 (13 nlinarith replaced) CHECKED EXIT:0; bridge full (adapter+bridge dispatch, labelled BridgeInputs) CHECKED EXIT:0.
- R1.H2 still OPEN: finite curves t∈{6..21} branch A / {7,13,19} branch B, closed_small 52-base gap, Zone3 conditional. No Left-to-Solve submission (exact statement not proved).
- closed_small_52 CHECKED EXIT:0 (closed52v4.log): 33 bases killed all t, 19 pronic reduced t%2520=1 (t≥2521).
- Check queue: run1 19/75 PASS -> import fixes (4 slices) -> run2 57/75 -> run3/4/5 remaining PASS. All 75 pass except h2_trackB_check (stale, retired) and 3 lab/tree OMAReductions external-module files. BHV Q≠0 repair applied + checked PASS.
- Push queued: connector approval expired overnight (Jason asleep); local commits e28d083 (main) / 0b94b14 (R1_H2) + this commit await approval. Do not claim pushed.
- closed_small_52 CHECKED EXIT:0 (closed52v4.log): 33 bases killed all t, 19 pronic reduced t%2520=1 (t≥2521).
- Check queue green except h2_trackB_check (stale) + 3 lab/tree OMAReductions. BHV Q≠0 repair checked PASS.
- Push queued: connector approval expired; local commits await approval.
