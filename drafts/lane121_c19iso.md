# lane121-8 — C19 iso/saturation next exact step: preflight + exporter graft

**Verdict: H2 OPEN, closes=0, isoUsed=1 / kerDimUpper=7 UNCHANGED**
(arithmetic; s∈{5,6} step0-verified), span 5/6 gap c5+c6=1,
v2 span 17/18 owed 1 true row, GRH=1, saturation UNKNOWN
(A/B not bought: gap+iso; C 3-sat UNKNOWN/R5; spend=0 until
closing gen + iso0). Prep only — no discharge claimed.
Head caec247 local / remote moved (toy slot head 972a2b3);
target blobs identical caec247↔remote (checked gh api).
Caps frozen, no Magma/R3, no local Lean, scope
`drafts/lane121_c19iso*` only, no commit (no GIT LOCK protocol
in agents.md; shared dirty tree, coordinator lane commits).

## Owed-step audit (grep STATUS/drafts)

Step0 DONE (swarm122 verifier recompute kerDimNoIsoRows=6);
Patch E verifier exact branch DONE (swarm124, 6/6 mutations);
v4 GP constructed inspection-only (swarm123), toy/preflight
swarm122 §7 owed; trap1 JSON-emit unconfirmed; then GHA exact
cap400 = **separate Jason decision** (swarm116 pricing,
defaults105: C19 cap400 not authorised by t17 cap400) — NOT
dispatched. Saturation q-purity extension not staffable:
saturation spend gated upstream (swarm116_saturation_next).

## Executed bounded steps

1. **Toy GHA slot** (dedupe: no prior c19_v4_toy run in drafts;
   blob-identical on ref): `gh workflow run heavy-slot.yml
   --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/c19_selmer_fast_v4.gp -f env=C19V4_TOY=1
   -f inner_timeout_seconds=120 -f timeout_minutes=20`
   Run **51161922372**: `RESULT c19_v4_toy pass=1
   r=[1, 0, 1, 0, 1, 1] tests=6 prec=40 issquareQp0=0
   exactTests=6` + `EXIT:0` (extracted log
   `lane121_c19iso_toy_slot.log`; artifact download failed,
   /tmp 99% full — friction below).
2. **Independent exact verify** `lane121_c19iso_verify.py`
   EXIT:0, 25/25 PASS (`lane121_c19iso_verify.log`): pinned sha
   af8a7938…c3286, dims 52/6/7/6/1, d0, sigma 39×6, wits44,
   controls 12 (m3×9+m4×3 exact set), rank full/noiso 46/46
   ker6, mutations flip loc2_18 col0 rank47 + delete norm_sign
   ker7, MK=0, v4 sha/cap120/3 call sites/no-emit, Patch E +
   step0 present, exporter graft checks below.
3. **Verifier regression**: `--self-test` PASS EXIT:0; pinned
   C19 PASS 0err/4warn, kerDimNoIsoRows recomputed=6
   (`lane121_c19iso_verifier.log`).
4. **Trap1 resolved + exporter graft built**:
   pinned JSON provenance is `c19_exporter_port.gp` (has
   witjson/filewrite; v4-fast base has none), and its
   isoUsed=0 path already handled (betaWitFlag, asserts
   count-generic). Built `lane121_c19iso_exporter_v4.gp`
   (1482 ll, sha256 88e0edd1…ad1e14) via
   `lane121_c19iso_gen.py` (counted replacements, EXIT:0):
   exporter_port + Patch A exact block/toy + B Family-C exact
   (m5/6 routeb, controls, hensel_fail, famCBreak) + C witjson
   certTag (`exact-component ideallog, exporter-asserted` iff
   w[4]=="exact", else Hensel text) + D RESULT exact tokens;
   output redirected `drafts/lane121_c19iso_export.json`
   (pinned never overwritten), cap default 120.
   NOT GP-run: not on pushed ref (dispatch would guard-refuse)
   and no gp on host. Toy+parse owed post-commit, before any
   cap400 ask. A first gen draft duplicated squareInQuad/
   hensel (block anchor matched quad comment) — caught by
   def-count audit, fixed, single-defs verified.

## Next exact step (gated)

Commit scope files (coordinator) → toy slot on
`lane121_c19iso_exporter_v4.gp` (cap120, expect same toy
RESULT) → Jason yes/no on C19 exact cap400 (one GHA slot,
exporter1800/verifier300/inner2400/to60, pool 92+12 then
m5 972/m6 2916, kill pre-registered swarm116 §4) OR closing
generator first (c5+c6=1 + step0 ⇒ s=6, iso moot modulo
emit-rule amendment). Saturation/Coleman fusion still spend 0.

RESULT lane121_c19iso preflight_toy=PASS_run51161922372_RESULT_EXIT0 verify=25of25_EXIT0 verifier_selftest=PASS pinned=PASS_0err4warn trap1=resolved_exporter_port_provenance exporter_v4=built_1482ll_sha88e0edd1_gp_unrun_not_on_ref isoUsed=1 kerDimUpper=7 s_in_5_6 span=5/6 saturation=UNKNOWN_spend0 cap400_C19=JASON_DECISION_not_dispatched grh=1 delta_paid=0 closes=0 git=0 lean_local=0 EXIT:0

## Friction footer
- Slowed: /tmp 99% full (503M/512M) broke artifact download;
  recovered via `gh run view --log` grep. Remote head moved
  twice during lane (caec247→8ccb50f→972a2b3); blob-identity
  check needed before dispatch.
- Guessed: nothing numeric; exporter graft GP behaviour unrun
  (parse/toy owed post-commit), witjson branch inspection-only.
- Rule that would help: gen scripts assert single-def counts
  for every transplanted function (caught duplication here
  only by post-audit); measure: next graft gen fails closed
  on duplicate defs without a separate audit step.
