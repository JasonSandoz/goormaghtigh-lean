# swarm112 — Coleman TierC parallel landing: t12 + t5 artefact/sha inventory + checklist

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS/download/script
execution by author; this file is the only write. Per
`drafts/swarm112_coleman_next.md` §2 "Parallel, not critical —
Tier C landing": land t12+t5 first (shas in hand), ceiling-neutral,
independent of Step A. **t8 labels NOT adopted here** — that is
main-owed (Step A, `gen_t8_promotion.py:150-164`, 11 `None`s);
nothing in this sheet touches, paraphrases, or pre-empts them.
Sources re-read this slot: `swarm112_coleman_next.md`,
`drafts/coleman_results_0920.md` (artefact extraction, full shas),
`drafts/swarm92_coleman_tierc.md`, `drafts/swarm95_coleman_landing_audit.md`,
`drafts/swarm94_coleman_land_prep.py` (ROWS + pipeline, lines 1–180),
banked logs `banked_20261221_coleman_50855166975.log` (t12) and
`banked_20261221_coleman_t5poly_50856229496.log` (t5), in-tree
JSON re-listing + repo-wide `find` for the three scoped names.
H2 OPEN; promotions/true_ann/delta_paid/closes = 0 throughout.

## 1. Artefact / sha inventory (verified this slot)

**Landing state: 0/2 landed.** Repo-wide find for
`coleman_t12_p5_logD0_export.json`,
`coleman_t5_p5_logD0_export*.json`,
`coleman_t10_p3_logD0_export.json` returns nothing — no local
copy of any of the three exists to sha-check. In-tree Coleman
export JSONs are still exactly four:
`coleman_t{7,13,19}_p3_logD0_export.json` +
`coleman_t8_p3_logD0_export_v2.json` (plus
`coleman_t8_vknown_basis_v1.json`, not an export).
Stage-1 = 10/16 artefact-counted / 4/16 in-tree; TierC
unlanded = 5 (t5/t6/t11/t12/t14) + t10 Tier-A JSON. This sheet
scopes only the t12+t5 bundle (+t10 opportunistically).

| row | banked run / head | exporter RESULT (TierC, exporter-only) | artefact JSON name → canonical landed name | sha256 (full, identity) | in-tree? |
|---|---|---|---|---|---|
| t12 | 50855166975 @ `10b5dbcf3bec665489db035311f4d4653f7b6d53`, EXIT:0, 184s, RSS 527072 kB | `schema=coleman_d0/v2 t=12 p=5 gate=alpha0-unit alpha0_hol_mod5=1 GRH=1 kernel_dim=21 alpha0_pass_rows=1 A_full_pass_rows=21 A_hol_pass_rows=1 gate_row=0 prec=10 guard_prec=15 stable=1 ortho=1` | `coleman_t12_p5_logD0_export.json` → same | `6c05ad93fa1d4806ce420f09a0aa14b55a052ead4c6906195082a252a6d0067d` | no |
| t5 poly | 50856229496 @ `983bfd96cf4f1be83f68254483eb15bb9aab38c8`, EXIT:0, 8s, RSS 279340 kB | `schema=coleman_d0/v2 t=5 p=5 gate=alpha0-unit+c0-unit-or-polygon status=PASS_ALPHA0_C0_POLYGON_V1 alpha0_mod5=1 c0_v5=1,1 GRH=0 kernel_dim=7 alpha0_pass_rows=1 prec=10 guard_prec=15 stable=1 ortho=1` | `coleman_t5_p5_logD0_export_gha2.json` → `coleman_t5_p5_logD0_export.json` (drop `_gha2`; content sha is identity, filename is not) | `1f2e994122e088debcc29cc164b4a1f70061a8b3f6c2eb18ef0ccdc455358147` | no |
| t10 (Tier A, optional same slot) | 50855146595 @ `10b5dbc`, EXIT:0 | exporter + in-slot validator `pass=1 verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0` + mutation rejected; `t=10 p=3 gate=alpha0-unit GRH=1 kernel_dim=17 prec=10 guard_prec=15 stable=1 ortho=1` | `coleman_t10_p3_logD0_export.json` → same | `013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0` | no |

Provenance caveats, quoted with the shas wherever they travel:

- **Full shas come from `coleman_results_0920.md` artefact
  extraction, not from the banked slot logs** — both banked logs
  re-read this slot print no sha (t12 log: `wrote
  drafts/coleman_t12_p5_logD0_export.json` + RESULT + EXIT:0;
  t5 log likewise for the `_gha2` name, args `--prec 10
  --guard-prec 15 --internal-guard 8`). The sha is therefore
  single-sourced until landing verifies it against the artefact
  bytes; that verification is checklist step 3, not an assumption.
- Labels travel unchanged: **t12 GRH=1** (GRH-conditional),
  **t5 GRH=0** certify-backed ambient, polygon gate
  (`c0_v5=1,1`, c0-unit impossible). Neither row has a schema/prec
  caveat: both v2, prec10/guard15 — unlike t6 (v1 scalar-c0,
  adapter first, never validator-v2-blind) and t11/t14 (prec12,
  no quoted sha, K=12 consumer check). Those three are **not**
  in this bundle; order after t12+t5 stays t11+t14, then t6
  (swarm112 §2 parallel; swarm95 §"Exact next landing step").
- Cond2 halves already present for both rows (t5 certify-backed;
  t12 GRH-conditional, Stage-1 not true-annihilator) — landing +
  TierC→A validation is the only missing input before either row
  can enter true-annihilator intersection recomputation, and that
  recomputation still waits on the t8 template (Step A–E).
  Landing promotes/closes nothing by itself.

Tooling inventory (in-tree, re-hashed this slot, not executed):

- `drafts/swarm94_coleman_land_prep.py` (468 lines,
  sha256 `4010051f0afbd44e0406d50a34eb1073341460ab9be7c9e066080dc969e0bffe`)
  — t12+t5 only; `ROWS` hard-codes both triples + full shas above
  (verified identical to the table this slot). Pipeline per row:
  scoped-basename find under `--src-dir`s (never a glob; multiple
  hits OK iff byte-identical, differing hits = ambiguous
  stale-sibling STOP) → sha256 verify → identity fields
  (t/p/prec/guard/schema `coleman_d0/v2`/kernel_dim) → validator
  `--strict` (exit 0 AND RESULT containing `pass=1
  verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT stage1=1
  true_ann=0`) → binding mutations (alpha_hol[0]+=p,
  alpha_guard[0]+=1, combo[0]+=1, c0[k]+=1; ≥2 binding) + label
  controls (j0 key, membership="true Ann"), ALL must reject →
  only with `--land`, atomic copy to canonical name, refuse
  overwrite of a differing existing file, re-verify landed sha +
  re-validate. Default check-only copies nothing. Exit 0 iff every
  selected row passes; 1 = any row failure; 2 = usage; one RESULT
  per row + summary. Toy-only `--self-test`. **No banked
  self-test or real RESULT exists in drafts** (swarm95; unchanged
  — grep this slot finds no `rows=t12,t5` RESULT outside the
  swarm95 acceptance text). Never downloads, by design.
- `drafts/coleman_validator_v2.py` (620 lines,
  sha256 `772477943aa7131c407169116af630d8368f2ce519aafec45665125f82bcd265`)
  — `[--strict] export.json`; exit 0 iff `PASS_ALL_DISKS` and
  (strict) `FULL_STAGE1_EXPORT`; RESULT last on every path,
  missing RESULT = failure; prints `stage1=1 true_ann=0` always,
  so a validator PASS is never a true-Ann quote. No change needed
  for t12/t5.
- Exporters in-tree (`drafts/coleman_t12_export.py`,
  `drafts/coleman_t5_export.py`) — **not** to be re-run to
  "regenerate" a landing candidate (see §3 stop rule: a fresh
  export is a substitute JSON, whatever its sha).

## 2. Landing checklist (parent/main executes; author ran none of it)

Price: 1 light slot for the bundle, artefact access permitting
(swarm112 §2 parallel). Owner must be named before starting —
this backlog sat at 5 across swarm90→93→112 for want of a
landing-slot owner; if artefact access is the blocker, the
deliverable is naming that owner/blocker, not another recount.

1. **Self-test first, bank it:**
   `python3 drafts/swarm94_coleman_land_prep.py --self-test`
   → bank RESULT in drafts. Self-test FAIL = tooling defect,
   stop; do not hand-roll around it in the same slot.
2. **Serial artefact download** of runs 50855166975 (t12) and
   50856229496 (t5) — serially, never parallel `gh run download`
   (parallel silently truncated 5/6 in the swarm92 extraction;
   bundles carry ~377 stale sibling files, only `slot.log` +
   scoped JSON authoritative). Assert `slot.log` present per run
   and its RESULT/EXIT match §1 triples before proceeding;
   missing `slot.log` = extraction failure, never score from
   workflow conclusion. (+50855146595 t10 only if access allows;
   it needs a `ROWS` entry added first — run/head/sha/p3
   prec10/guard15/kernel_dim=17/GRH=1 in §1 — and re-validation
   on the landed copy despite its in-slot PASS.)
3. **Check-only run** (copies nothing):
   `python3 drafts/swarm94_coleman_land_prep.py --src-dir <t12-artefact-dir> --src-dir <t5-artefact-dir>`
   (or `--t12-src PATH --t5-src PATH`; `--only t12|t5` for a
   single row). Per row this must show, in order: scoped find
   unambiguous → **sha256 = §1 full sha exactly** → identity
   fields match banked row → validator `--strict` RESULT with
   all five required fields → all binding + label mutations
   rejected. Any step failing routes to §3; do not proceed to
   `--land` on a partial pass, and do not land one row "while
   debugging" the other under a bundle headline — land per-row
   with per-row RESULT, or not at all.
4. **Land:** same command + `--land`. Acceptance, all required:
   summary `ok=1 rows=t12,t5 land=1`; per-row RESULT quoting
   run/head/sha/validator RESULT/`mutations_rejected` = all/
   `landed=landed`; canonical files in-tree —
   `drafts/coleman_t12_p5_logD0_export.json` (sha `6c05ad93…0067d`)
   and `drafts/coleman_t5_p5_logD0_export.json` (sha
   `1f2e9941…58147`, `_gha2` dropped) — landed sha re-verified +
   re-validated by the script. Missing RESULT anywhere =
   failure, not "probably landed".
5. **Bank + fold same turn:** RESULT lines + shas into drafts;
   TierC 5→3 (+t10 JSON landed if step 2 included it), in-tree
   Coleman JSONs 4→6 (→7 with t10), Stage-1 stays 10/16
   artefact-counted with in-tree count updated; STATUS/plan/
   README/OBLIGATIONS/agents.md superseded in place. Headline
   ceiling in the same sentence: TierC→A Stage-1 only,
   `true_ann=0`, promotions=0, t12 GRH=1 / t5 GRH=0 labels
   unchanged, closes no curve/leaf, **not** promotion progress
   and no bearing on t8 labels (main-owed, Step A).
6. **Then, not in this slot:** t11+t14 (sha from artefact first —
   none quoted anywhere — identity cross-check prec12/guard20/
   kernel_dim 19/25/GRH=1, `ROWS` extension, K=12 consumer
   check), t6 last (verify raw v1 sha `ebcc3e0b…cf85` before
   adapting; adapted sha recorded as a pair, never replacing the
   banked sha). No new Coleman exports while TierC backlog > 0
   unless bundle-shaped in-slot (exporter + validator + mutation
   + JSON sha in RESULT, t10 shape).

## 3. Sha-mismatch stop rule (pre-registered, no discretion in-slot)

**If the artefact JSON's sha256 ≠ the §1 full sha for its row,
STOP that row immediately. Artefact ≠ banked run.** Concretely:

- **Never validate, mutate, land, or quote a substitute JSON
  under the banked run id** — not a same-named sibling from the
  bundle (~377 stale files), not the other row's JSON, not a
  fresh local/GHA re-export, not a "close" file differing only
  in formatting/whitespace/key order. Byte identity is the
  identity; there is no near-miss category.
- **Never edit the expected sha to match the artefact found.**
  The §1 shas are the banked claim (single-sourced from
  `coleman_results_0920.md` extraction, §1 caveat); a mismatch
  falsifies either the extraction or the artefact provenance,
  and resolving which is a new, separately-priced investigation
  (re-extract from the run artefact with slot.log asserted, or
  dated-STOP the row) — not an in-slot patch to `ROWS`, this
  sheet, or the ledger. Same for identity-field mismatch
  (t/p/prec/guard/schema/kernel_dim) even if sha somehow
  matched, and for ambiguous scoped-name hits with differing
  shas (script already STOPs; do not pick a sibling by hand).
- **Scope of the stop:** the mismatched row only. The other row
  may still land if it passes every checklist step on its own
  bytes, quoted per-row; the bundle headline `rows=t12,t5` may
  not be claimed. TierC count drops only by rows actually
  landed. The exporter run stays banked either way (a mismatch
  impeaches the artefact copy/provenance, not the banked
  RESULT/EXIT), Stage-1 count 10/16 unmoved, and the row stays
  TierC until a sha-matching artefact is produced or the row is
  dated-STOPped by main.
- **Record, don't retry blind:** bank the observed sha, artefact
  path, run id, and slot.log presence/RESULT in drafts in the
  same turn; a second download of the same run is allowed once
  to exclude truncation (the known parallel-download failure
  mode), serially, with the first attempt's sha kept on record.
  Two distinct non-matching shas from two serial downloads =
  provenance investigation, not a third try.
- Adjacent failure semantics (distinct from sha mismatch, do not
  conflate): validator FAIL on sha-matching bytes demotes that
  row's tier only (exporter run stays banked, Stage-1 unmoved);
  a mutation NOT rejected = binding defect, row does not land,
  logged as such; missing RESULT = failure. None of these
  licenses substituting bytes, and none moves any ceiling:
  `true_ann=0`, promotions=0, closes=0, t8 labels untouched.

RESULT swarm112_coleman_tierC bundle=t12+t5 landed=0/2 intree_coleman_json=4(C7,C13,C19,t8) stage1=10/16artefact,4/16intree tierC_unlanded=5+t10json t12=run50855166975@10b5dbc,p5,prec10/guard15,kernel_dim21,GRH1,EXIT0,sha256=6c05ad93fa1d4806ce420f09a0aa14b55a052ead4c6906195082a252a6d0067d,artefact=coleman_t12_p5_logD0_export.json t5=run50856229496@983bfd9,p5,prec10/guard15,kernel_dim7,PASS_ALPHA0_C0_POLYGON_V1,c0_v5=1,1,GRH0,EXIT0,sha256=1f2e994122e088debcc29cc164b4a1f70061a8b3f6c2eb18ef0ccdc455358147,artefact=coleman_t5_p5_logD0_export_gha2.json>canonical=coleman_t5_p5_logD0_export.json t10_optional=run50855146595,sha256=013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0,needs_ROWS_entry sha_provenance=coleman_results_0920_extraction_only,banked_logs_quote_no_sha,local_copy=none(repo-wide_find_empty) tooling=swarm94_coleman_land_prep.py(468L,sha256=4010051f…bffe,ROWS_verified,no_banked_RESULT)+coleman_validator_v2.py(620L,sha256=77247794…d265,--strict) checklist=self-test_bank>serial_download_assert_slot.log>check-only(sha>identity>validator_strict_RESULT>mutations_all_rejected)>--land(ok=1_rows=t12,t5_land=1,canonical_names,landed_sha_reverified)>bank+docs_same_turn stop=sha_mismatch_STOP_row,artefact_ne_banked_run,no_substitute_JSON_under_run_id,no_expected-sha_edit,no_reexport_substitute,other_row_may_land_per-row_only,one_serial_redownload_max,record_observed_sha validator_FAIL=demote_tier_only mutation_pass=no_land missing_RESULT=failure t8_labels=NOT_adopted,main-owed_StepA ceiling=TierCtoA_Stage1_only,true_ann=0,promotions=0,delta_paid=0,closes=0 price=1light_bundle_artefact_access_permits,named_owner_required next_after=t11+t14(sha_from_artefact,K12)>t6_adapter magma=0 H2_open EXIT:0

## Friction footer

- Trouble: TierC landing has now been inventoried by swarm90,
  92, 93, 95, and 112 with the count unmoved at 5, because the
  binding input is artefact access by a named owner, which no
  light sheet can supply; each recount is correct and none lands
  a byte. Rule applied here: this sheet is the last inventory
  form of the t12+t5 bundle — the next artefact quoting these
  rows must be either the banked landing RESULT (`ok=1
  rows=t12,t5 land=1` or a per-row §3 stop record) or a named
  owner + access blocker; measure = in-tree JSON count, not
  sheet count.
- Trouble: the two full shas that the whole stop rule rests on
  are single-sourced from one extraction sheet, while both
  banked slot logs omit sha — so a landing mismatch cannot
  distinguish extraction error from artefact-provenance error
  in-slot. Rule applied: §3 pre-registers that ambiguity as a
  stop + separately-priced investigation (never an in-slot
  expected-sha edit), and §2 step 6 keeps the t10 bundle rule
  (exporter RESULT prints JSON sha256 in-slot) for every future
  export so this provenance gap stops recurring.
- Guessed: 1-light-slot bundle price (judgement, artefact access
  permitting, caps frozen — not a time guarantee); that the
  swarm94 script's unbanked state means unrun rather than
  run-unbanked (either way no RESULT is quotable). Measured:
  read/grep/find/sha256sum of in-tree files only — swarm112/95/
  92 sheets, extraction sheet, both banked logs, land-prep ROWS,
  in-tree JSON listing, repo-wide scoped-name find (empty).
  Not verified: anything requiring artefact access or execution
  (no download, validator, mutation, self-test, Lean, GHA, or
  CAS run this slot); artefact bytes and their shas remain
  unverified until checklist step 3.
