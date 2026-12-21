# swarm96 — non-md dim2/C13 artefact inventory (filenames only)

- Date: 2026-12-21 (light EXECUTE; no git/Lean/heavy/GHA/downloads; no content read)
- Method: `find . -path ./.git -prune -o -type f ! -name '*.md' -print | grep -iE 'c13|dim.?2'`, sizes via `stat -c%s`. Filename match only — artefacts covering C13 under generic names (e.g. branchB/LTS files) are **not** captured and were not content-grepped.
- Result: **35 files, 502,504 bytes total**, all under `drafts/`. By extension: 2 json, 5 gp, 1 py, 27 log. **0 `.lean` files and 0 `dim2`-named files/dirs matched**; no `c13`/`dim2`/`export` directories exist.

## Exports / JSON (2)

| Path | Size (bytes) |
|---|---:|
| drafts/c13_selmer_export.json | 80645 |
| drafts/stoll_q_c13_export.json | 159174 |

## GP scripts (5) + Python (1)

| Path | Size (bytes) |
|---|---:|
| drafts/branchB_c13_269_audit.py | 3116 |
| drafts/c13_selmer_export.gp | 29157 |
| drafts/c13_selmer_fast.gp | 42672 |
| drafts/c13_selmer_fast_json.gp | 56449 |
| drafts/c13_sgen_valuations.gp | 17356 |
| drafts/c13_slot_gs.gp | 47452 |

## Logs (27)

| Path | Size (bytes) |
|---|---:|
| drafts/c13_selmer_verify_20261220.log | 1237 |
| drafts/check_20261220_cond2_bridge_c13gate.log | 467 |
| drafts/check_20261220_cond2_c13gate_axioms.log | 5153 |
| drafts/delta_unit_legendre_c13_20261220.log | 2700 |
| drafts/halving_c13_toy_fast.log | 438 |
| drafts/halving_c13_validation_2248.log | 254 |
| drafts/pari_20261219_c13_bnfcertify.log | 92 |
| drafts/pari_20261219_c13_bnfinit.log | 348 |
| drafts/pari_20261219_c13_quotient.log | 104 |
| drafts/pari_20261219_c13_selmer_fast1.log | 2490 |
| drafts/pari_20261219_c13_selmer_fast2.log | 4791 |
| drafts/pari_20261219_c13_selmer_fast3.log | 15894 |
| drafts/pari_20261219_c13_selmer_fast4.log | 16478 |
| drafts/pari_20261219_halving_gp_calib_c13.log | 330 |
| drafts/pari_20261219_halving_gp_fast_calib_c13.log | 504 |
| drafts/pari_20261220_c13_gs_shaving.log | 845 |
| drafts/pari_20261220_c13_gs_shaving_retry1.log | 1101 |
| drafts/pari_20261220_c13_sgen_valuations.log | 659 |
| drafts/pari_20261220_c13_sgen_valuations_pathfail.log | 188 |
| drafts/pari_20261220_c13_sgen_valuations_retry1.log | 743 |
| drafts/pari_20261220_c13_sgen_valuations_retry2.log | 706 |
| drafts/pari_20261220_c13_sgen_valuations_retry3.log | 638 |
| drafts/pari_20261220_c13_sgen_valuations_retry4.log | 5364 |
| drafts/stoll_q_c13_20261219.log | 614 |
| drafts/stoll_q_c13_20261219_n170.log | 470 |
| drafts/stoll_q_c13_verify_20261220.log | 513 |
| drafts/stoll_q_verifier_selftest_c13_20261220.log | 3362 |

## Notes

- Lean side: no C13/dim2-named `.lean` file exists in the repo tree (filename check over all `.lean`); any C13 Lean content lives inside generically named files, out of scope for this filename-only pass.
- Largest artefacts: `stoll_q_c13_export.json` (159,174 B) and `c13_selmer_export.json` (80,645 B) — the only two JSON exports.

## Friction footer

- Friction: first `find` without `.git` prune matched 13 `.git/objects` hashes containing `c13` as a substring (48 vs true 35) — always prune `.git` before filename greps in this repo. Prior swarm96 attempt timed out; this light filename-only scope completed in 3 short shell calls, no content reads.
