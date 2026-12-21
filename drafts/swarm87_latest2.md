# swarm87 8/10 — latest2 runs identification + vacuous check

Checked 2026-12-21 17:18–17:19Z (~09:18–09:19 PST), light `gh run
view/--log` only. All workflow `heavy-slot`, single job `slot`.
Identity from slot.log `kind:/target:/args:/head:` lines; in-progress
runs expose no log/target via API (kind only, from install steps) —
targets below not guessed for those.

| run | head | kind / target / args | status @17:19:31Z | RESULT (verbatim) / EXIT |
|---|---|---|---|---|
| 50855175051 | 10b5dbcf | sage `drafts/coleman_t11_export.py` (no args) | completed **failure** | `RESULT exit=1 schema=coleman_d0/v2 t=11 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=19 alpha0_pass_rows=1 A_full_pass_rows=19 A_hol_pass_rows=1 gate_row=0 prec=10 guard_prec=15 stable=1 ortho=0 elapsed=46.61`; EXIT:1, 50s, maxRSS 352MB |
| 50855181061 | 10b5dbcf | sage `drafts/coleman_t14_export.py` (no args) | completed **failure** | `RESULT exit=1 schema=coleman_d0/v2 t=14 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=25 alpha0_pass_rows=1 A_full_pass_rows=25 A_hol_pass_rows=1 gate_row=0 prec=10 guard_prec=15 stable=0 ortho=1 elapsed=131.50`; EXIT:1, 135s, maxRSS 459MB |
| 50855187022 | 10b5dbcf | kind **sage** (Sage install success; Lean/PARI skipped), target unknown | **in_progress**, `Run slot` since 17:13:30Z | no RESULT/EXIT yet; do not fold |
| 50855564578 | 4754ede7 | python `drafts/t9_box_search.py --stage B` | completed **success** | `RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all`; `RESULT t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED cond_hash=2e91be995e2beee6 elapsed=7.9s rate=775897/s exact=1`; EXIT:0, 8s |
| 50855570104 | 4754ede7 | python `drafts/pronic_topo_dispatch.py --run-slot` | completed **failure** | `BUILD end qadic_aligned_jay rc=1 elapsed=4.4s`; `RESULT pronic_topo upto=9 ok=3/9 fail=qadic_aligned_jay`; `RESULT pronic_topo_dispatch mode=run_slot ok=0 fail=topo`; EXIT:1, 128s, maxRSS 2.12GB |
| 50854840015 | 6076f52e | kind **gp or python** (PARI/GP install success; Lean/Sage skipped), target unknown | **in_progress**, `Run slot` since 17:11:28Z | no RESULT/EXIT yet; do not fold |
| 50854910017 | 6076f52e | kind **gp or python** (same as above), target unknown | **in_progress**, `Run slot` since 17:11:49Z | no RESULT/EXIT yet; do not fold |

## Vacuous check

- **50855175051 (t11) NON-vacuous negative:** kernel_dim=19 at both
  prec=10 and guard_prec=15 (`mv=-2 s=2`), alpha0 gate row present
  (alpha0_pass_rows=1, gate_row=0), stable=1 — failure is specifically
  `ortho=0`. Real Coleman computation, no claim bankable; GRH=1 label
  whole. Matches swarm86_sage_pass.md preliminary line.
- **50855181061 (t14) NON-vacuous negative:** kernel_dim=25 at
  prec10/guard15 (`mv=-5 s=5`), alpha0_pass_rows=1, ortho=1 —
  failure is specifically `stable=0`. No claim; GRH=1.
- **50855564578 (t9 stage B) NON-vacuous but DUPLICATE evidence:**
  scanned=6,161,972 (full stage-B box), calibration all-pass,
  exact=1, survivors=2 both target, 0 offtarget — identical
  cond_hash/scanned/survivors to 50854715969 (swarm86_latest_runs.md),
  rerun at head 4754ede7. Confirms reproducibility, adds no new
  coverage; quote only with GRH=1, cond1=0, s=4, EXHAUSTED=box only.
- **50855570104 (pronic) NON-vacuous negative, progress vs prior:**
  ok=3/9 (was 2/9 in 50854757312), failure moved from
  `small_bases_3_4_7` to `qadic_aligned_jay` (BUILD rc=1, 4.4s);
  128s/2.12GB real Lean builds. Still ok=0 dispatch; no pronic claim.
- **50855187022 / 50854840015 / 50854910017 UNCHECKABLE yet:**
  in_progress, no log until completion. The two PARI-only runs are
  now the longest-running (>8 min in `Run slot` at check); identity
  + vacuity must be re-checked post-completion. Do not fold.

FOLD: t11 50855175051@10b5dbcf EXIT:1 ortho=0 (stable=1,
kernel_dim=19, alpha0 row present, GRH=1, no claim); t14
50855181061@10b5dbcf EXIT:1 stable=0 (ortho=1, kernel_dim=25,
alpha0 row present, GRH=1, no claim); t9 stage-B 50855564578@
4754ede7 EXIT:0 EXHAUSTED scanned=6161972 survivors=2/2 target
cond1=0 GRH=1 — duplicate of 50854715969, reproducibility only;
pronic 50855570104@4754ede7 EXIT:1 ok=3/9 fail=qadic_aligned_jay
(progress from 2/9/small_bases); 50855187022 (sage, @10b5dbcf) +
50854840015/50854910017 (gp/python, @6076f52e) still in_progress,
targets unknown, fold nothing. H2 open; no curve/leaf closed by
this set.

Friction: FOLD: (1) third consecutive sweep with in-progress
heavy-slot targets unidentifiable (no API/log exposure) — rule
unchanged and still unapplied: dispatcher records run-id→target in
a drafts ledger at dispatch time; measure: next sweep 0
"target unknown" rows. (2) t9 stage-B and pronic were redispatched
at a new head with no ledger note distinguishing rerun-for-
reproducibility from new coverage — RESULT lines alone look like
fresh evidence; ledger should carry `rerun_of:`/purpose per dispatch.
