# crack104g — t17 Route B cap400 ready, fail-closed (lane G)

Caps frozen. t17 Route B cap 120→400 is **Jason's decision, NOT
authorised**; nothing raised or run here. No git, no local
Lean/heavy CAS, no dispatch. H2 OPEN: GRH=1, delta_paid=0,
closes=0; kerDim=5, isoUsed=2, kerDimUpper=7 (quote upper),
2 true v=2 rows owed. Sources: `swarm116_cap400_decision_card.md`
§1, `swarm116_t17_routeB_prep.md`, `swarm127_t17_preflight.md`.

## Verified this lane

- Cap constant 120 present and frozen: wrapper
  `drafts/crack104g_t17_cap400_ready.py:13` `CAP_CURRENT = 120`;
  exporter `drafts/t17_selmer_fast_v4.gp:186` `EXACTCAP=120;`
  (env `T17V4_EXACT_CAP` digits-validated); driver
  `drafts/t17_v4_dispatch.py` sets 400 only inside
  `--run-routeb-slot`, other modes scrub to 120. No cap120
  Route B mode exists — dispatching Route B *is* the cap400
  decision; cap120 truncates inside m5, proves nothing.
- Wrapper fails closed without authorisation env (tested):
  no env → `ok=0 fail=unauthorised … dispatched=0`, EXIT:2;
  wrong value (`=yes`) → same refusal, EXIT:2. Only exact
  `JASON_T17_CAP400_AUTHORISED=1` passes, and even then the
  wrapper **prints only** (`print_only=1 dispatched=0`,
  EXIT:0) — it never executes gh/git/Lean/CAS.
- Projected ~104s at 400 from existing sheets: diag run
  50900521298 exactMs=6888/70 ≈ 98ms/test mean; k=3
  sensitivity 70·98ms + 330·3·98ms = 103.9s ≈ 104s, far
  inside exporter900. Cap400 leaves 330 tests for m5+m6
  (m5 972 tried exhausts, m6 2916 partial-or-full — not a
  bound). Other caps frozen: toy120 / exporter900 /
  verifier300 / inner1500s / timeout60.
- Printed launch matches driver `--print-routeb` verbatim
  (checked this lane, EXIT:0, printed only).

## Exact one command Jason's yes would enable (main runs it)

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/t17_v4_dispatch.py -f args="--run-routeb-slot" -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

Preconditions for main at that moment: pins on that ref
(wrong ref = vacuous), then require RESULT+EXIT in slot.log.
Accept only `finding=routeb_discharged ok=1` + EXIT:0;
kill only `routeb_exhausted_lt2`; truncation/partial1 prove
nothing / re-price, no auto tranche. Ceiling: isoUsed=0,
kerDimUpper=kerDim, unlocks t17 cond2 staffing — no leaf
closure, GRH/delta unchanged. C19 cap400 is a separate ask.

RESULT crack104g_t17_cap400_ready cap_current=120_present_wrapper_and_exporter cap400_authorised=0 wrapper_fail_closed_no_env_EXIT2_wrong_env_EXIT2 authorised_print_only_EXIT0_dispatched0 projected_exact_s=103.9~104_at_k3_mean98ms launch_one_command_matches_print_routeb kerDimUpper=7 isoUsed=2 owed_rows=2 GRH=1 delta_paid=0 closes=0 git=0 lean=0 heavy_cas=0 dispatched=0 EXIT:0

Friction footer: ready state was already fully priced in
swarm116/127; this lane's only new artefact is the fail-closed
env gate so a stray copy-paste cannot dispatch. Rule: gated
slots get a print-only wrapper keyed to a named authorisation
env, so "ready" never means "runnable by accident"; main
should now put the one-line cap400 yes/no to Jason or park t17
— no further t17 prep lanes until he answers.
