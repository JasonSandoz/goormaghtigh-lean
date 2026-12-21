# swarm86 8/10 — Sage smoke PASS evidence + Coleman venue gate

Checked 2026-12-21 ~09:13–09:15 PST, light `gh run list/view --log`
+ local drafts only. NO Lean/git/heavy/dispatch by author.

## Correction to brief head

The Sage smoke PASS is **not** at head `10b5dbc`. It is at head
`1e3aa30e100a49f049173d011447b3ff87ef48b6`, run **50854685859**.
Head `10b5dbcf3bec665489db035311f4d4653f7b6d53` is the subsequent
Coleman *production* dispatch head (see §3). Quote run+head as a
pair; do not fold "smoke PASS @10b5dbc".

## 1. Smoke run identity

- Run: **50854685859**, workflow `heavy-slot`, completed/success,
  created 2026-12-21T17:10:36Z, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- URL: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50854685859
- slot.log header: `kind: sage`,
  `target: drafts/coleman_t8_export_fix.py`, `args:` (empty),
  `head: 1e3aa30e100a49f049173d011447b3ff87ef48b6`,
  `sage_version: 10.10`.
- Prior extraction on disk: `drafts/sage_smoke_result.md`
  (slot.log sha256
  `bf42e82e2ba90b9b9457f3550fc050dc403d3e7dfdb3df387676248f3ddc5a1a`;
  artefact JSON sha256
  `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`,
  byte-identical to landed `drafts/coleman_t8_p3_logD0_export_v2.json`).
  Independently re-grepped from `gh run view 50854685859 --log`
  this turn; lines agree.
- Predecessor failures (not toolchain PASS): 50853830391 EXIT:2
  `sage: error: unrecognized arguments: -python` (exporter never
  ran); 50854319273 EXIT:2 refuse-overwrite on landed export path,
  fixed by `_gha.json` default out, redispatched as 50854685859.

## 2. slot.log RESULT / kernel_dim / alpha0 (verbatim)

```text
prec=10 kernel_dim=13 mv=-1 s=1
guard_prec=15 kernel_dim=13
wrote drafts/coleman_t8_p3_logD0_export_v2_gha.json
RESULT exit=0 schema=coleman_d0/v2 t=8 p=3 gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1 elapsed=14.23
elapsed_seconds: 18
EXIT:0
```

Peak RSS 290,672 kB (per extraction). Conjunctive pre-registered
acceptance all met: EXIT:0 + RESULT present + JSON artefact +
`kernel_dim=13` (prec10 and guard15) + alpha0 pass rows = 1
(RESULT field `alpha0_pass_rows=1`, `gate=alpha0_hol_mod3=1`;
JSON key `alpha0_hol_pass_rows`) + Sage 10.10 + head matches.
**Verdict: PASS, non-vacuous.**

Labels whole: t8 Stage-1 Coleman logD0 reproduction only,
certify-backed, gate = alpha0-unit disjunct (`alpha0_hol_mod3=1`,
c_e polygon not computed/not needed, j0 unused/insufficient),
`kernel_dim=13 = 2g-1` D0-log ≠ Selmer `kerDim=3`. Promotions /
true-Ann / Coleman-closed stay 0 from this run; closes no curve
or leaf; H2 open; δ_class untouched; nothing uploadable.

## 3. Coleman venue gate now? YES — satisfied, production running

Gate 0 ("no production dispatch before Sage-on-GHA t8 smoke PASS
with kernel_dim=13, alpha0 pass rows=1, Sage 10.10", e.g.
`drafts/coleman_t10_dispatch.py` header) is **discharged** by
50854685859. Venue proven end-to-end: micromamba `sage=10.10`,
launch `micromamba run -n sage-env python3 -u <target>`, inner
timeout 900. Do not re-smoke; next Sage artefacts must be Coleman
exporter slot.logs (RESULT+JSON+validator/mutation), 0 new smoke
sheets.

Evidence gate is open in practice — production already dispatched
at head `10b5dbc` (snapshot ~09:15 PST; in-progress targets not
identifiable from API, fold nothing for them yet):

| run | target | result |
|---|---|---|
| 50855146595 | sage `coleman_t10_dispatch.py` | **success EXIT:0** — exporter `RESULT exit=0 … t=10 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=17 alpha0_pass_rows=1 … stable=1 ortho=1`; validator `pass=1 verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0`; mutation rejected `pass=0`; `RESULT coleman_t10_dispatch mode=run_slot ok=1 … validator=pass mutation=rejected GRH=1 stage1=1 true_ann=0`. Full same-slot bundle PASS, Stage-1 only, GRH-conditional, true_ann=0 |
| 50855153856 | sage `coleman_t5_export.py` | failure EXIT:1 — `RESULT exit=1 … t=5 p=5 gate=alpha0-unit+c0-unit alpha0_mod5=-1 c0_mod5=-1,-1 GRH=0 kernel_dim=7 alpha0_pass_rows=1 … stable=0 ortho=1`. Alpha0 gate row exists; stability fails — no export claim |
| 50855159344 | sage `coleman_t6_export.py` | failure EXIT:1 — `RESULT exit=1 t=6 p=5 gate=alpha0_unit+c0_unit kernel_dim=9 … stable=0 ortho=1 status=NOT_CERTIFIED_INTERSECTION_EMPTY`. No claim |
| 50855175051 | sage `coleman_t11_export.py` | failure EXIT:1 — `RESULT exit=1 … t=11 p=3 gate=alpha0-unit alpha0_hol_mod3=1 GRH=1 kernel_dim=19 alpha0_pass_rows=1 … stable=1 ortho=0`. Ortho fails — no claim |
| 50855166975 / 50855181061 / 50855187022 | unknown (in_progress) | no RESULT/EXIT yet; do not fold |

So: venue gate ≠ per-curve acceptance. Smoke PASS unlocks
dispatch; each curve still needs its own EXIT:0 + RESULT +
JSON sha + validator + mutation bundle, gate= alpha0-unit or
c_e Newton polygon (never j0), labels whole. t5/t6/t11 alpha0
rows alone pay nothing while stable/ortho/intersection fail.

FOLD: bank Sage smoke PASS as run 50854685859 @ head 1e3aa30
(NOT 10b5dbc): slot.log RESULT exit=0 t=8 p=3
gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
prec10/guard15 stable=1 ortho=1, EXIT:0, Sage 10.10, JSON
byte-identical to landed t8 export; Coleman venue Gate 0
DISCHARGED, production dispatch open (already running @10b5dbc:
t10 50855146595 full bundle PASS Stage-1/GRH/true_ann=0;
t5 50855153856 EXIT:1 stable=0, t6 50855159344 EXIT:1
NOT_CERTIFIED_INTERSECTION_EMPTY, t11 50855175051 EXIT:1
ortho=0 — alpha0 rows present, no claims); promotions/true-Ann
still 0 from smoke, H2 open.
Friction: brief paired smoke PASS with the wrong head (10b5dbc =
production head, smoke = 1e3aa30) — smallest rule: every PASS
fold quotes run id + head sha + RESULT line as one indivisible
triple, grepped from slot.log, never head from `gh run list`
recency; measure: next fold's run/head/RESULT triples all
slot.log-verbatim, 0 head-only attributions. Also reconfirmed:
acceptance field is RESULT `alpha0_pass_rows` vs JSON
`alpha0_hol_pass_rows` — grep the script's actual RESULT format.
