# swarm88 8/10 — latest3 runs identification + RESULT/EXIT/vacuous

Checked 2026-12-21 17:22–17:24Z (~09:22–09:24 PST; final recheck
17:24:59Z, both in-progress runs unchanged), light `gh run
view/--log` only. All workflow `heavy-slot`, event `workflow_dispatch`,
branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, single job `slot`.
Identity from log `kind:/target:/args:/head:` (+ `env:`) lines;
in-progress runs expose no log/target via API — kind only, from install
steps; targets not guessed for those.

| run | head | kind / target / args | status @17:24:06Z | RESULT (verbatim) / EXIT |
|---|---|---|---|---|
| 50856229496 | 983bfd96 | sage `drafts/coleman_t5_export.py --prec 10 --guard-prec 15 --internal-guard 8 --out drafts/coleman_t5_p5_logD0_export_gha2.json` (timeout 900) | completed **success** 17:19:35Z | `RESULT exit=0 schema=coleman_d0/v2 t=5 p=5 gate=alpha0-unit+c0-unit-or-polygon status=PASS_ALPHA0_C0_POLYGON_V1 alpha0_mod5=1 c0_v5=1,1 GRH=0 kernel_dim=7 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=5.06`; EXIT:0, slot 8s, maxRSS 279MB |
| 50856235692 | 983bfd96 | sage `drafts/coleman_t6_export.py` (no args, timeout 900) | completed **success** 17:19:39Z | `RESULT exit=0 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=9 prec=10 guard_prec=15 stable=1 ortho=1 status=PASS_ALPHA0_C0_POLYGON_V1 elapsed=9.64`; EXIT:0, slot 12s, maxRSS 284MB |
| 50856548133 | 6f1106bd | sage `drafts/coleman_t11_export.py` (no args, timeout 900) | completed **success** 17:23:18Z | `RESULT exit=0 schema=coleman_d0/v2 t=11 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=19 alpha0_pass_rows=1 A_full_pass_rows=19 A_hol_pass_rows=1 gate_row=0 prec=12 guard_prec=20 stable=1 ortho=1 elapsed=116.98`; EXIT:0, slot 120s, maxRSS 429MB; wrote `drafts/coleman_t11_p3_logD0_export.json` (in runner) |
| 50856555637 | 6f1106bd | kind **sage** (Sage install success; Lean/PARI/OAI skipped), target unknown | **in_progress**, `Run slot` since 17:21:10Z | no RESULT/EXIT yet; do not fold |
| 50856563133 | 6f1106bd | python `drafts/pronic_topo_dispatch.py --run-slot` (timeout 10800) | completed **failure** 17:23:04Z | `BUILD end h2_free_kills rc=1 elapsed=2.4s`; `RESULT pronic_topo upto=9 ok=4/9 fail=h2_free_kills`; `RESULT pronic_topo_dispatch mode=run_slot ok=0 fail=topo`; EXIT:1, slot 103s, maxRSS 2.11GB |
| 50854840015 | 6076f52e | kind **gp or python** (PARI/GP install success; Lean/Sage/OAI skipped), target unknown | **in_progress**, `Run slot` since 17:11:56Z (>12 min at check) | no RESULT/EXIT yet; do not fold |
| 50854910017 | 6076f52e | gp `drafts/certify_one.gp`, env `T=12 MODE=diag` (timeout 600) | completed **failure** 17:22:32Z | no `RESULT t12_certify` line; EXIT:124 (timeout), slot 600s, maxRSS 52MB; last progress `passing p = 5024021 / 943925415577302` |

## Vacuous check

- **50856229496 (t5) NON-vacuous, flips prior negative:** kernel_dim=7 at
  both prec=10 (`mv=-1`) and guard_prec=15, alpha0_pass_rows=1,
  alpha0_mod5=1, c0_v5=1,1, stable=1, ortho=1, GRH=0. Contrast
  50855153856 (swarm86) `stable=0` EXIT:1 at head 10b5dbcf — the
  `PASS_ALPHA0_C0_POLYGON_V1` gate at 983bfd96 is what changed, so quote
  only with that status/gate label; this sweep does not audit the
  polygon-gate soundness or the export contents.
- **50856235692 (t6) NON-vacuous, flips prior negative:** kernel_dim=9 at
  prec=10 (`mv=-1`) and guard_prec=15, stable=1, ortho=1,
  `PASS_ALPHA0_C0_POLYGON_V1`. Contrast 50855159344
  `stable=0 status=NOT_CERTIFIED_INTERSECTION_EMPTY` EXIT:1. Same
  caveat: RESULT carries no GRH/schema/alpha0-row fields (thinner than
  t5/t11 lines) — do not quote GRH status from this run alone.
- **50856548133 (t11) NON-vacuous, flips prior negative:** kernel_dim=19
  at prec=12 (`mv=-2 s=2`) and guard_prec=20, alpha0_pass_rows=1,
  A_full_pass_rows=19, A_hol_pass_rows=1, gate_row=0, stable=1, ortho=1.
  Contrast 50855175051 (swarm87) prec=10/guard15 `ortho=0` EXIT:1 —
  higher precision (12/20) is the visible change. GRH=1 label whole;
  no true-annihilator/validator line in this log, so Stage-1 export
  only, nothing beyond.
- **50856563133 (pronic) NON-vacuous negative, progress:** ok=4/9 (was
  3/9 `qadic_aligned_jay` in 50855570104, 2/9 `small_bases_3_4_7` in
  50854757312), failure moved to `h2_free_kills` (BUILD rc=1, 2.4s);
  103s/2.11GB real Lean builds. Still dispatch ok=0; no pronic claim.
- **50854910017 (t12 certify diag) NON-vacuous timeout, no claim:**
  full 600s at 100% CPU inside bnfcertify (`passing p` ladder to
  5,024,021 of 943,925,415,577,302), EXIT:124, no RESULT cert line.
  Identity now resolved (was target-unknown in swarm86/87): T=12
  MODE=diag. Consistent with standing t9–t12 certify timeouts; adds a
  diag datapoint only, delta_class unchanged.
- **50856555637 / 50854840015 UNCHECKABLE yet:** in_progress, no log
  until completion. 50854840015 is now >12 min in `Run slot`
  (PARI-only, same head 6076f52e as the t12 diag run — target/env not
  guessed). Re-check identity + vacuity post-completion. Do not fold.

FOLD: t5 50856229496@983bfd96 EXIT:0 PASS_ALPHA0_C0_POLYGON_V1
kernel_dim=7 stable=1 ortho=1 GRH=0 (flips 50855153856 stable=0;
polygon-gate soundness not audited here); t6 50856235692@983bfd96
EXIT:0 PASS_ALPHA0_C0_POLYGON_V1 kernel_dim=9 stable=1 ortho=1
(flips 50855159344; RESULT has no GRH field); t11 50856548133@
6f1106bd EXIT:0 prec12/guard20 kernel_dim=19 stable=1 ortho=1
GRH=1 Stage-1 export only (flips 50855175051 ortho=0 at prec10);
pronic 50856563133@6f1106bd EXIT:1 ok=4/9 fail=h2_free_kills
(progress 2/9→3/9→4/9, dispatch still ok=0); t12 certify diag
50854910017@6076f52e EXIT:124 timeout600 passing-p to 5024021/
943925415577302, no cert, delta unchanged; 50856555637 (sage,
@6f1106bd) + 50854840015 (gp/python, @6076f52e, >12min) still
in_progress, targets unknown, fold nothing. H2 open; no curve/leaf
closed by this set alone.

Friction: FOLD: (1) fourth consecutive sweep with in-progress
heavy-slot targets unidentifiable (no API/log exposure; env T/MODE
only visible post-completion) — rule still unapplied: dispatcher
records run-id→target+env in a drafts ledger at dispatch time;
measure: next sweep 0 "target unknown" rows. (2) t5/t6/t11 each
flipped EXIT:1→0 between heads with the decisive change (polygon
gate / prec 10→12) visible only by cross-sweep RESULT diffing —
ledger should carry `rerun_of:` + what-changed per dispatch so a
flip is attributable without archaeology. (3) t6 RESULT line lacks
GRH/schema/row fields its t5/t11 siblings carry — RESULT schema
drift across coleman_*_export.py; unify before folding t6 anywhere.
