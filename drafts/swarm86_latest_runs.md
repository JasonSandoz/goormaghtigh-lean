# swarm86 latest runs (9/10) — identification + vacuous check
Checked 2026-12-21 ~09:13–09:16 PST via light `gh` only (run list/view/--log).
All: workflow `heavy-slot`, event workflow_dispatch, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, single job `slot`.
Identity from log `TARGET:`/`kind:`/`args:` lines (dispatch inputs are not
exposed by the API; in-progress runs return no log, so their targets are
genuinely unknown here — not guessed).

| run | head | kind / target / args | status (final check) | elapsed/EXIT | RESULT line (verbatim, trimmed) |
|---|---|---|---|---|---|
| 50854715969 | 1e3aa30e | python `drafts/t9_box_search.py --stage B` (timeout 3600) | completed **success** | 11s / 0 | `CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all`; `t9_d1 stage=B scanned=6161972 survivors=2 target_hits=2 offtarget_hits=0 s=4 cond1=0 GRH=1 status=EXHAUSTED exact=1 elapsed=10.4s rate=593425/s` |
| 50854757312 | 78f404a7 | python `drafts/pronic_topo_dispatch.py --run-slot` | completed **failure** | 104s / 1, maxRSS 2.1GB | `BUILD end small_bases_3_4_7 rc=1`; `pronic_topo upto=9 ok=2/9 fail=small_bases_3_4_7`; `pronic_topo_dispatch mode=run_slot ok=0 fail=topo` |
| 50854840015 | 6076f52e | unknown target; PARI/GP installed, no Lean/Sage steps ⇒ kind gp or python | **in_progress** since 17:11:28Z, `Run slot` running | — | no log available yet |
| 50854910017 | 6076f52e | unknown target; PARI/GP only ⇒ gp or python (same head as 50854840015) | **in_progress** since 17:11:49Z, `Run slot` running | — | no log available yet |
| 50855103096 | b78f8eeb | lean `drafts/theory_b2_descent.lean` (timeout 900) | completed **success** | 2s / 0, maxRSS 1.95GB | (Lean: no RESULT line; silent EXIT:0) |
| 50855108386 | b78f8eeb | lean `drafts/theory_c2_disk.lean` (timeout 900) | completed **success** | 1s / 0, maxRSS 1.70GB | (Lean: silent EXIT:0) |
| 50855146595 | 10b5dbcf | sage `drafts/coleman_t10_dispatch.py --run-slot` (timeout 1200), env `COLEMAN_T10_SMOKE_OK=1 COLEMAN_SMOKE_RUN=50854685859` | completed **success** | 42s / 0 | `exit=0 schema=coleman_d0/v2 t=10 p=3 gate=alpha0-unit GRH=1 kernel_dim=17 prec=10 guard_prec=15 stable=1 ortho=1`; validator `pass=1 verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0`; mutation correctly REJECTED (basis collision); export sha256 `013e34e5…b5e0` |
| 50855153856 | 10b5dbcf | sage `drafts/coleman_t5_export.py --prec 10 --guard-prec 15 --internal-guard 8 --out drafts/coleman_t5_p5_logD0_export_gha.json` (timeout 900) | completed **failure** | 9s / 1 | `exit=1 t=5 p=5 gate=alpha0-unit+c0-unit GRH=0 kernel_dim=7 stable=0 ortho=1` (export file written but unstable ⇒ not certified) |
| 50855159344 | 10b5dbcf | sage `drafts/coleman_t6_export.py` (no args) | completed **failure** | 15s / 1 | `exit=1 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=9 stable=0 ortho=1 status=NOT_CERTIFIED_INTERSECTION_EMPTY` |
| 50855166975 | 10b5dbcf | unknown target; Sage installed ⇒ kind sage (same head as Coleman trio above; target not guessed) | **in_progress** since 17:13:08Z | — | no log available yet |

Out of scope but newer at final check: 50855175051/50855181061 completed
failure, 50855187022 in_progress, 50855564578 completed success,
50855570104 in_progress — next sweep should identify these.

## Vacuous check
- **50854715969 NON-vacuous, material:** scanned=6,161,972 equals the full
  stage-B box count (B1+B2+B3 per script header), calibration gate passed
  (D0 and y² all-pass, aux=64) before searching, exact=1, survivors=2 both
  target hits, 0 offtarget. 10.4s at 593k/s is fast but internally
  consistent (sieve, 23MB RSS); not an empty/no-op run. Quotable only with
  its labels: GRH=1, cond1=0, s=4, EXHAUSTED = box exhaustion evidence only.
- **50855103096 / 50855108386 NON-vacuous as elaboration, with caveat:**
  1–2s is explained by narrow imports + cached oleans; maxRSS 1.7–1.95GB
  shows real import loading. Local files are 233/265 lines with real
  theorems (b2: ker_exact_of_localRowsExact, selmer_le_of_upper,
  rank_add_torsion_le_of_upper, upper_of_exact; c2: evalCoeffs_eq,
  value_decomposition, param_dvd_on_slice), no `sorry`/`admit` by local
  grep. Caveats: local copy may differ from head b78f8eeb; no
  `#print axioms` output in log, so axiom-freeness is NOT established by
  these runs; statement strength/triviality not assessed here.
- **50855146595 NON-vacuous:** full Stage-1 export + strict validator PASS
  + mutation reject; but `true_ann=0` (not true-annihilator) and dispatch
  env flags it smoke-gated (`COLEMAN_T10_SMOKE_OK=1`) — do not quote as
  beyond Stage-1.
- **Failures 50854757312 / 50855153856 / 50855159344 NON-vacuous negatives:**
  each ran real work (104s/2.1GB; kernel_dim 7/9 computed) and emitted a
  structured RESULT with the failure reason (small_bases build rc=1;
  stable=0 both Coleman). Not infra/no-op failures; guard/install steps
  all succeeded.
- **50854840015 / 50854910017 / 50855166975 UNCHECKABLE yet:** still
  in_progress, `gh run view --log` returns nothing until completion.
  Vacuity + identity must be re-checked once they finish; the two
  PARI-only runs have been in `Run slot` since 17:11Z (longest-running
  of this set).

Friction: FOLD: (1) in-progress heavy-slot runs expose no target/args via
API or log — identity is only recoverable post-completion from log
TARGET/kind/args lines; dispatchers should record run-id→target in a
drafts ledger at dispatch time. (2) Lean slot EXIT:0 carries no axioms
evidence — add `#print axioms` (or a RESULT echo) to theory_*.lean
targets so a 1s success is self-certifying. (3) Run status flipped
mid-sweep (5 of 10 changed during ~3 min) — timestamp every snapshot;
a single `gh run list` is stale on arrival at this dispatch rate.
