# swarm134 — commit manifest v3 (main executes; author did NOT commit/push)

Date: 2026-12-22 04:04 PST snapshot. Repo `~/workspace/goormaghtigh-lean`, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD `3204691`, dirty 599 entries at snapshot (live peers: count/sizes drift — regenerate or re-verify sizes immediately before committing; crack102/bddf shard logs were still growing during this audit). Supersedes `drafts/swarm127_commit_manifest.md` (v2: 88 files). v3 = v2 set refreshed + swarm127 sheets v2 omitted + swarm128–133 sheets + new code/shard inputs/logs. Excludes all `__pycache__` and shard logs >10,000 B (see Excluded). GHA dispatch after push: `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, require RESULT+EXIT in slot.log.

## A. v2 carryover, sizes refreshed (incl. swarm127 manifest) — 88 files, 2,699,887 B

| status | bytes | path |
|---|---|---|
| M | 26,954 | `drafts/bddf_plateau_actual_t15_t16.py` |
| M | 6,845 | `drafts/bddf_poitou_lemma.lean` |
| M | 71,669 | `drafts/generic_selmer_verifier.py` |
| ?? | 15,634 | `drafts/PoitouLinkage.lean` |
| ?? | 18,275 | `drafts/crack102.py` |
| ?? | 21,518 | `drafts/t12_p2_pilot.py` |
| ?? | 9,911 | `drafts/t18_chunk_gen.py` |
| ?? | 27,524 | `drafts/t12_p2_wrapper.py` |
| ?? | 32,246 | `drafts/t12_hit_verifier.py` |
| ?? | 50,655 | `drafts/c19_selmer_fast_v4.gp` |
| ?? | 7,001 | `drafts/swarm121_t18_cond1.lean` |
| ?? | 6,988 | `drafts/swarm121_t18_core_span.lean` |
| ?? | 133,161 | `drafts/swarm121_t18_shape_chunk0.lean` |
| ?? | 132,435 | `drafts/swarm121_t18_shape_chunk1.lean` |
| ?? | 132,435 | `drafts/swarm121_t18_shape_chunk2.lean` |
| ?? | 131,924 | `drafts/swarm121_t18_shape_chunk3.lean` |
| ?? | 132,437 | `drafts/swarm121_t18_shape_chunk4.lean` |
| ?? | 131,925 | `drafts/swarm121_t18_shape_chunk5.lean` |
| ?? | 131,925 | `drafts/swarm121_t18_shape_chunk6.lean` |
| ?? | 131,413 | `drafts/swarm121_t18_shape_chunk7.lean` |
| ?? | 132,644 | `drafts/swarm122_t18_chunk0.lean` |
| ?? | 132,134 | `drafts/swarm122_t18_chunk1.lean` |
| ?? | 132,134 | `drafts/swarm122_t18_chunk2.lean` |
| ?? | 131,623 | `drafts/swarm122_t18_chunk3.lean` |
| ?? | 132,136 | `drafts/swarm122_t18_chunk4.lean` |
| ?? | 131,624 | `drafts/swarm122_t18_chunk5.lean` |
| ?? | 131,624 | `drafts/swarm122_t18_chunk6.lean` |
| ?? | 131,112 | `drafts/swarm122_t18_chunk7.lean` |
| ?? | 2,038 | `drafts/swarm122_t18_chunk_manifest.json` |
| ?? | 1,699 | `drafts/crack102_cell15_half0.log` |
| ?? | 1,699 | `drafts/crack102_cell15_half1.log` |
| ?? | 1,699 | `drafts/crack102_cell1_half0.log` |
| ?? | 1,699 | `drafts/crack102_cell1_half1.log` |
| ?? | 1,698 | `drafts/crack102_cell23_half0.log` |
| ?? | 1,697 | `drafts/crack102_cell23_half1.log` |
| ?? | 1,699 | `drafts/crack102_cell2_half0.log` |
| ?? | 1,699 | `drafts/crack102_cell2_half1.log` |
| ?? | 1,700 | `drafts/crack102_cell7_half0.log` |
| ?? | 1,700 | `drafts/crack102_cell7_half1.log` |
| ?? | 1,706 | `drafts/crack102_cell8_half0.log` |
| ?? | 1,698 | `drafts/crack102_cell8_half1.log` |
| ?? | 10,747 | `drafts/swarm121_c19_gap1_next.md` |
| ?? | 9,617 | `drafts/swarm121_c19_iso.md` |
| ?? | 9,238 | `drafts/swarm121_coleman_t8_labels.md` |
| ?? | 5,533 | `drafts/swarm121_delta_t15.md` |
| ?? | 6,868 | `drafts/swarm121_poitou_next.md` |
| ?? | 7,999 | `drafts/swarm121_t12_gap2_next.md` |
| ?? | 7,570 | `drafts/swarm121_t17_iso.md` |
| ?? | 8,733 | `drafts/swarm121_t18_bridge_resplit.md` |
| ?? | 5,730 | `drafts/swarm122_c19_crack102.md` |
| ?? | 4,072 | `drafts/swarm122_c19_verifier.md` |
| ?? | 6,170 | `drafts/swarm122_delta_t15_harden.md` |
| ?? | 14,969 | `drafts/swarm122_exact_square_cert_port.md` |
| ?? | 4,987 | `drafts/swarm122_poitou_linkage.md` |
| ?? | 7,198 | `drafts/swarm122_t12_p2.md` |
| ?? | 6,042 | `drafts/swarm122_t18_chunk_gen.md` |
| ?? | 6,008 | `drafts/swarm123_assembly_next.md` |
| ?? | 4,498 | `drafts/swarm123_c19_v4.md` |
| ?? | 6,491 | `drafts/swarm123_commit_manifest.md` |
| ?? | 6,075 | `drafts/swarm123_crack102_review.md` |
| ?? | 5,066 | `drafts/swarm123_poitou_spelling.md` |
| ?? | 7,775 | `drafts/swarm123_t12_fold_audit.md` |
| ?? | 5,849 | `drafts/swarm123_t18_emit.md` |
| ?? | 947 | `drafts/swarm124_crack102_p1.md` |
| ?? | 1,505 | `drafts/swarm124_crack102_p2.md` |
| ?? | 1,682 | `drafts/swarm124_crack102_p3.md` |
| ?? | 660 | `drafts/swarm124_crack102_p4.md` |
| ?? | 3,294 | `drafts/swarm124_patch_e.md` |
| ?? | 4,743 | `drafts/swarm124_t12_patch.md` |
| ?? | 4,403 | `drafts/swarm124_t18_a1.md` |
| ?? | 2,877 | `drafts/swarm124_t18_c0.md` |
| ?? | 8,402 | `drafts/swarm125_assembly_venue.md` |
| ?? | 13,864 | `drafts/swarm125_coleman_emission_prep.md` |
| ?? | 7,083 | `drafts/swarm125_crack102_queue.md` |
| ?? | 7,384 | `drafts/swarm125_delta_t16.md` |
| ?? | 5,631 | `drafts/swarm125_t12_fold.md` |
| ?? | 6,388 | `drafts/swarm125_t12_wrapper.md` |
| ?? | 4,083 | `drafts/swarm125_t18_a2.md` |
| ?? | 4,135 | `drafts/swarm125_t18_bc_gen.md` |
| ?? | 1,283 | `drafts/swarm126_crack102_q1.md` |
| ?? | 1,398 | `drafts/swarm126_crack102_q2.md` |
| ?? | 1,085 | `drafts/swarm126_crack102_q3.md` |
| ?? | 829 | `drafts/swarm126_crack102_q4.md` |
| ?? | 7,012 | `drafts/swarm126_status_fold_draft.md` |
| ?? | 3,462 | `drafts/swarm126_t12_legacy.md` |
| ?? | 6,661 | `drafts/swarm126_t12_verifier.md` |
| ?? | 2,596 | `drafts/swarm126_t18_emit_c.md` |
| ?? | 10,908 | `drafts/swarm127_commit_manifest.md` |

Changed size since v2: `drafts/PoitouLinkage.lean` 14,423→15,634 B, `drafts/crack102.py` 17,639→18,275 B, `drafts/t12_p2_wrapper.py` 23,307→27,524 B, `drafts/t12_hit_verifier.py` 29,533→32,246 B, `drafts/crack102_cell2_half0.log` 481→1,699 B, `drafts/crack102_cell2_half1.log` 481→1,699 B, `drafts/crack102_cell8_half0.log` 183→1,706 B, `drafts/crack102_cell8_half1.log` 481→1,698 B.

## B. swarm127 sheets (omitted by v2) — 7 files, 23,562 B

| status | bytes | path |
|---|---|---|
| ?? | 1,167 | `drafts/swarm127_crack102_q5.md` |
| ?? | 817 | `drafts/swarm127_crack102_q6.md` |
| ?? | 1,791 | `drafts/swarm127_crack102_q7.md` |
| ?? | 1,423 | `drafts/swarm127_crack102_q8.md` |
| ?? | 7,225 | `drafts/swarm127_delta_ws_t15.md` |
| ?? | 5,138 | `drafts/swarm127_t12_coords.md` |
| ?? | 6,001 | `drafts/swarm127_t17_preflight.md` |

## C. swarm128–133 sheets — 48 files, 206,136 B

| status | bytes | path |
|---|---|---|
| ?? | 1,575 | `drafts/swarm128_crack102_cell3h0.md` |
| ?? | 1,784 | `drafts/swarm128_crack102_cell3h1.md` |
| ?? | 1,367 | `drafts/swarm128_crack102_cell9h0.md` |
| ?? | 821 | `drafts/swarm128_crack102_cell9h1.md` |
| ?? | 6,858 | `drafts/swarm128_delta_t15_envelope.md` |
| ?? | 9,999 | `drafts/swarm128_delta_ws_t16.md` |
| ?? | 11,478 | `drafts/swarm128_poitou_r3.md` |
| ?? | 8,115 | `drafts/swarm128_t12_signoff_card.md` |
| ?? | 2,010 | `drafts/swarm129_crack102_cell10h0.md` |
| ?? | 1,452 | `drafts/swarm129_crack102_cell10h1.md` |
| ?? | 1,727 | `drafts/swarm129_crack102_cell4h0.md` |
| ?? | 1,093 | `drafts/swarm129_crack102_cell4h1.md` |
| ?? | 7,560 | `drafts/swarm129_delta_t15_pairing.md` |
| ?? | 6,290 | `drafts/swarm129_delta_t16_envelope.md` |
| ?? | 9,159 | `drafts/swarm129_delta_ws_t17.md` |
| ?? | 9,135 | `drafts/swarm129_delta_ws_t18_c19.md` |
| ?? | 1,791 | `drafts/swarm130_crack102_cell11h0.md` |
| ?? | 1,688 | `drafts/swarm130_crack102_cell11h1.md` |
| ?? | 1,404 | `drafts/swarm130_crack102_cell5h0.md` |
| ?? | 1,630 | `drafts/swarm130_crack102_cell5h1.md` |
| ?? | 11,468 | `drafts/swarm130_delta_summary.md` |
| ?? | 9,287 | `drafts/swarm130_delta_t16_pairing.md` |
| ?? | 7,593 | `drafts/swarm130_poitou_logsound.md` |
| ?? | 7,407 | `drafts/swarm130_t15_shards.md` |
| ?? | 8,307 | `drafts/swarm131_agents_rules.md` |
| ?? | 1,542 | `drafts/swarm131_crack102_cell12h0.md` |
| ?? | 2,034 | `drafts/swarm131_crack102_cell12h1.md` |
| ?? | 1,892 | `drafts/swarm131_crack102_cell6h0.md` |
| ?? | 1,766 | `drafts/swarm131_crack102_cell6h1.md` |
| ?? | 14,048 | `drafts/swarm131_poitou_pinning.md` |
| ?? | 4,870 | `drafts/swarm131_t15_emit.md` |
| ?? | 8,252 | `drafts/swarm131_t16_shards.md` |
| ?? | 1,838 | `drafts/swarm132_crack102_cell13h0.md` |
| ?? | 2,012 | `drafts/swarm132_crack102_cell13h1.md` |
| ?? | 1,640 | `drafts/swarm132_crack102_cell14h0.md` |
| ?? | 1,957 | `drafts/swarm132_crack102_cell14h1.md` |
| ?? | 4,995 | `drafts/swarm132_poitou_pinning_apply.md` |
| ?? | 2,830 | `drafts/swarm132_t15_shard0.md` |
| ?? | 1,735 | `drafts/swarm132_t15_shard1.md` |
| ?? | 4,935 | `drafts/swarm132_t16_emit.md` |
| ?? | 4,075 | `drafts/swarm133_crack102_bank.md` |
| ?? | 1,583 | `drafts/swarm133_crack102_cell16h0.md` |
| ?? | 1,657 | `drafts/swarm133_crack102_cell16h1.md` |
| ?? | 1,858 | `drafts/swarm133_crack102_cell17h0.md` |
| ?? | 2,152 | `drafts/swarm133_crack102_cell17h1.md` |
| ?? | 1,493 | `drafts/swarm133_t15_shard2.md` |
| ?? | 1,403 | `drafts/swarm133_t15_shard3.md` |
| ?? | 4,571 | `drafts/swarm133_t16_shard0.md` |

## D. New code/Lean since v2 — 3 files, 55,924 B

| status | bytes | path |
|---|---|---|
| ?? | 15,470 | `drafts/PoitouLogSound.lean` |
| ?? | 19,320 | `drafts/bddf_t15_shards.py` |
| ?? | 21,134 | `drafts/bddf_t16_shards.py` |

## E. BDDF shard inputs (.gp, t15×16 + t16×32) — 48 files, 99,236 B

| status | bytes | path |
|---|---|---|
| ?? | 2,003 | `drafts/bddf_t15_shard0.gp` |
| ?? | 2,023 | `drafts/bddf_t15_shard1.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard2.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard3.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard4.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard5.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard6.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard7.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard8.gp` |
| ?? | 2,027 | `drafts/bddf_t15_shard9.gp` |
| ?? | 2,032 | `drafts/bddf_t15_shard10.gp` |
| ?? | 2,032 | `drafts/bddf_t15_shard11.gp` |
| ?? | 2,032 | `drafts/bddf_t15_shard12.gp` |
| ?? | 2,032 | `drafts/bddf_t15_shard13.gp` |
| ?? | 2,032 | `drafts/bddf_t15_shard14.gp` |
| ?? | 2,036 | `drafts/bddf_t15_shard15.gp` |
| ?? | 2,058 | `drafts/bddf_t16_shard0.gp` |
| ?? | 2,078 | `drafts/bddf_t16_shard1.gp` |
| ?? | 2,078 | `drafts/bddf_t16_shard2.gp` |
| ?? | 2,078 | `drafts/bddf_t16_shard3.gp` |
| ?? | 2,078 | `drafts/bddf_t16_shard4.gp` |
| ?? | 2,082 | `drafts/bddf_t16_shard5.gp` |
| ?? | 2,086 | `drafts/bddf_t16_shard6.gp` |
| ?? | 2,086 | `drafts/bddf_t16_shard7.gp` |
| ?? | 2,086 | `drafts/bddf_t16_shard8.gp` |
| ?? | 2,086 | `drafts/bddf_t16_shard9.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard10.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard11.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard12.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard13.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard14.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard15.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard16.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard17.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard18.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard19.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard20.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard21.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard22.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard23.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard24.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard25.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard26.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard27.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard28.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard29.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard30.gp` |
| ?? | 2,091 | `drafts/bddf_t16_shard31.gp` |

## F. New logs since v2 (crack102 cells + delta envelopes; each ≤12,572 B) — 29 files, 64,407 B

| status | bytes | path |
|---|---|---|
| ?? | 1,823 | `drafts/crack102_cell10_half0.log` |
| ?? | 1,702 | `drafts/crack102_cell10_half1.log` |
| ?? | 1,723 | `drafts/crack102_cell11_half0.log` |
| ?? | 1,723 | `drafts/crack102_cell11_half1.log` |
| ?? | 1,701 | `drafts/crack102_cell12_half0.log` |
| ?? | 1,840 | `drafts/crack102_cell12_half1.log` |
| ?? | 1,711 | `drafts/crack102_cell13_half0.log` |
| ?? | 1,706 | `drafts/crack102_cell13_half1.log` |
| ?? | 1,701 | `drafts/crack102_cell14_half0.log` |
| ?? | 1,704 | `drafts/crack102_cell14_half1.log` |
| ?? | 1,705 | `drafts/crack102_cell16_half0.log` |
| ?? | 1,724 | `drafts/crack102_cell16_half1.log` |
| ?? | 1,731 | `drafts/crack102_cell17_half0.log` |
| ?? | 1,729 | `drafts/crack102_cell17_half1.log` |
| ?? | 756 | `drafts/crack102_cell18_half1.log` |
| ?? | 579 | `drafts/crack102_cell19_half0.log` |
| ?? | 721 | `drafts/crack102_cell19_half1.log` |
| ?? | 1,697 | `drafts/crack102_cell3_half0.log` |
| ?? | 1,698 | `drafts/crack102_cell3_half1.log` |
| ?? | 1,701 | `drafts/crack102_cell4_half0.log` |
| ?? | 1,727 | `drafts/crack102_cell4_half1.log` |
| ?? | 1,719 | `drafts/crack102_cell5_half0.log` |
| ?? | 1,832 | `drafts/crack102_cell5_half1.log` |
| ?? | 1,722 | `drafts/crack102_cell6_half0.log` |
| ?? | 1,702 | `drafts/crack102_cell6_half1.log` |
| ?? | 1,703 | `drafts/crack102_cell9_half0.log` |
| ?? | 1,696 | `drafts/crack102_cell9_half1.log` |
| ?? | 8,359 | `drafts/delta_t15_envelope.log` |
| ?? | 12,572 | `drafts/delta_t16_envelope.log` |

## Total: 223 files, 3,149,152 B (+ this manifest `drafts/swarm134_commit_manifest.md` = 224 files)

## Excluded

- Shard logs >10,000 B threshold: 6 files, 24,878,831 B total — all excluded (reproducible from section D/E generators+inputs; RESULT lines banked in swarm132/133 sheets; smallest already exceeds threshold and was still growing, so no partial shard log is committed):
  - 10,469,093 B `drafts/bddf_t16_shard0.log`
  - 4,008,608 B `drafts/bddf_t15_shard0.log`
  - 3,536,078 B `drafts/bddf_t15_shard1.log`
  - 3,361,156 B `drafts/bddf_t15_shard2.log`
  - 3,273,566 B `drafts/bddf_t15_shard3.log`
  - 230,330 B `drafts/bddf_t15_shard4.log`
- All 63 `drafts/__pycache__/*.pyc` entries (tracked deletions/modifications + untracked).
- 307 untracked swarm116–120 sheets (incl. ~190 swarm117 moonshots), 2,253,971 B — archival decision separate, as in v1/v2.
- Any swarm134 peer artefacts other than this manifest (snapshot boundary; add explicitly if main wants them in this commit).
- Note both overlapping t18 chunk sets remain in section A (swarm121 shape + swarm122), as flagged in v2 — main may prune one set before committing; dispatch targets must match the kept set.

## Exact git add list

```sh
cd ~/workspace/goormaghtigh-lean
git add \
  drafts/bddf_plateau_actual_t15_t16.py \
  drafts/bddf_poitou_lemma.lean \
  drafts/generic_selmer_verifier.py \
  drafts/PoitouLinkage.lean \
  drafts/crack102.py \
  drafts/t12_p2_pilot.py \
  drafts/t18_chunk_gen.py \
  drafts/t12_p2_wrapper.py \
  drafts/t12_hit_verifier.py \
  drafts/c19_selmer_fast_v4.gp \
  drafts/swarm121_t18_cond1.lean \
  drafts/swarm121_t18_core_span.lean \
  drafts/swarm121_t18_shape_chunk0.lean \
  drafts/swarm121_t18_shape_chunk1.lean \
  drafts/swarm121_t18_shape_chunk2.lean \
  drafts/swarm121_t18_shape_chunk3.lean \
  drafts/swarm121_t18_shape_chunk4.lean \
  drafts/swarm121_t18_shape_chunk5.lean \
  drafts/swarm121_t18_shape_chunk6.lean \
  drafts/swarm121_t18_shape_chunk7.lean \
  drafts/swarm122_t18_chunk0.lean \
  drafts/swarm122_t18_chunk1.lean \
  drafts/swarm122_t18_chunk2.lean \
  drafts/swarm122_t18_chunk3.lean \
  drafts/swarm122_t18_chunk4.lean \
  drafts/swarm122_t18_chunk5.lean \
  drafts/swarm122_t18_chunk6.lean \
  drafts/swarm122_t18_chunk7.lean \
  drafts/swarm122_t18_chunk_manifest.json \
  drafts/crack102_cell15_half0.log \
  drafts/crack102_cell15_half1.log \
  drafts/crack102_cell1_half0.log \
  drafts/crack102_cell1_half1.log \
  drafts/crack102_cell23_half0.log \
  drafts/crack102_cell23_half1.log \
  drafts/crack102_cell2_half0.log \
  drafts/crack102_cell2_half1.log \
  drafts/crack102_cell7_half0.log \
  drafts/crack102_cell7_half1.log \
  drafts/crack102_cell8_half0.log \
  drafts/crack102_cell8_half1.log \
  drafts/swarm121_c19_gap1_next.md \
  drafts/swarm121_c19_iso.md \
  drafts/swarm121_coleman_t8_labels.md \
  drafts/swarm121_delta_t15.md \
  drafts/swarm121_poitou_next.md \
  drafts/swarm121_t12_gap2_next.md \
  drafts/swarm121_t17_iso.md \
  drafts/swarm121_t18_bridge_resplit.md \
  drafts/swarm122_c19_crack102.md \
  drafts/swarm122_c19_verifier.md \
  drafts/swarm122_delta_t15_harden.md \
  drafts/swarm122_exact_square_cert_port.md \
  drafts/swarm122_poitou_linkage.md \
  drafts/swarm122_t12_p2.md \
  drafts/swarm122_t18_chunk_gen.md \
  drafts/swarm123_assembly_next.md \
  drafts/swarm123_c19_v4.md \
  drafts/swarm123_commit_manifest.md \
  drafts/swarm123_crack102_review.md \
  drafts/swarm123_poitou_spelling.md \
  drafts/swarm123_t12_fold_audit.md \
  drafts/swarm123_t18_emit.md \
  drafts/swarm124_crack102_p1.md \
  drafts/swarm124_crack102_p2.md \
  drafts/swarm124_crack102_p3.md \
  drafts/swarm124_crack102_p4.md \
  drafts/swarm124_patch_e.md \
  drafts/swarm124_t12_patch.md \
  drafts/swarm124_t18_a1.md \
  drafts/swarm124_t18_c0.md \
  drafts/swarm125_assembly_venue.md \
  drafts/swarm125_coleman_emission_prep.md \
  drafts/swarm125_crack102_queue.md \
  drafts/swarm125_delta_t16.md \
  drafts/swarm125_t12_fold.md \
  drafts/swarm125_t12_wrapper.md \
  drafts/swarm125_t18_a2.md \
  drafts/swarm125_t18_bc_gen.md \
  drafts/swarm126_crack102_q1.md \
  drafts/swarm126_crack102_q2.md \
  drafts/swarm126_crack102_q3.md \
  drafts/swarm126_crack102_q4.md \
  drafts/swarm126_status_fold_draft.md \
  drafts/swarm126_t12_legacy.md \
  drafts/swarm126_t12_verifier.md \
  drafts/swarm126_t18_emit_c.md \
  drafts/swarm127_commit_manifest.md \
  drafts/swarm127_crack102_q5.md \
  drafts/swarm127_crack102_q6.md \
  drafts/swarm127_crack102_q7.md \
  drafts/swarm127_crack102_q8.md \
  drafts/swarm127_delta_ws_t15.md \
  drafts/swarm127_t12_coords.md \
  drafts/swarm127_t17_preflight.md \
  drafts/swarm128_crack102_cell3h0.md \
  drafts/swarm128_crack102_cell3h1.md \
  drafts/swarm128_crack102_cell9h0.md \
  drafts/swarm128_crack102_cell9h1.md \
  drafts/swarm128_delta_t15_envelope.md \
  drafts/swarm128_delta_ws_t16.md \
  drafts/swarm128_poitou_r3.md \
  drafts/swarm128_t12_signoff_card.md \
  drafts/swarm129_crack102_cell10h0.md \
  drafts/swarm129_crack102_cell10h1.md \
  drafts/swarm129_crack102_cell4h0.md \
  drafts/swarm129_crack102_cell4h1.md \
  drafts/swarm129_delta_t15_pairing.md \
  drafts/swarm129_delta_t16_envelope.md \
  drafts/swarm129_delta_ws_t17.md \
  drafts/swarm129_delta_ws_t18_c19.md \
  drafts/swarm130_crack102_cell11h0.md \
  drafts/swarm130_crack102_cell11h1.md \
  drafts/swarm130_crack102_cell5h0.md \
  drafts/swarm130_crack102_cell5h1.md \
  drafts/swarm130_delta_summary.md \
  drafts/swarm130_delta_t16_pairing.md \
  drafts/swarm130_poitou_logsound.md \
  drafts/swarm130_t15_shards.md \
  drafts/swarm131_agents_rules.md \
  drafts/swarm131_crack102_cell12h0.md \
  drafts/swarm131_crack102_cell12h1.md \
  drafts/swarm131_crack102_cell6h0.md \
  drafts/swarm131_crack102_cell6h1.md \
  drafts/swarm131_poitou_pinning.md \
  drafts/swarm131_t15_emit.md \
  drafts/swarm131_t16_shards.md \
  drafts/swarm132_crack102_cell13h0.md \
  drafts/swarm132_crack102_cell13h1.md \
  drafts/swarm132_crack102_cell14h0.md \
  drafts/swarm132_crack102_cell14h1.md \
  drafts/swarm132_poitou_pinning_apply.md \
  drafts/swarm132_t15_shard0.md \
  drafts/swarm132_t15_shard1.md \
  drafts/swarm132_t16_emit.md \
  drafts/swarm133_crack102_bank.md \
  drafts/swarm133_crack102_cell16h0.md \
  drafts/swarm133_crack102_cell16h1.md \
  drafts/swarm133_crack102_cell17h0.md \
  drafts/swarm133_crack102_cell17h1.md \
  drafts/swarm133_t15_shard2.md \
  drafts/swarm133_t15_shard3.md \
  drafts/swarm133_t16_shard0.md \
  drafts/PoitouLogSound.lean \
  drafts/bddf_t15_shards.py \
  drafts/bddf_t16_shards.py \
  drafts/bddf_t15_shard0.gp \
  drafts/bddf_t15_shard1.gp \
  drafts/bddf_t15_shard2.gp \
  drafts/bddf_t15_shard3.gp \
  drafts/bddf_t15_shard4.gp \
  drafts/bddf_t15_shard5.gp \
  drafts/bddf_t15_shard6.gp \
  drafts/bddf_t15_shard7.gp \
  drafts/bddf_t15_shard8.gp \
  drafts/bddf_t15_shard9.gp \
  drafts/bddf_t15_shard10.gp \
  drafts/bddf_t15_shard11.gp \
  drafts/bddf_t15_shard12.gp \
  drafts/bddf_t15_shard13.gp \
  drafts/bddf_t15_shard14.gp \
  drafts/bddf_t15_shard15.gp \
  drafts/bddf_t16_shard0.gp \
  drafts/bddf_t16_shard1.gp \
  drafts/bddf_t16_shard2.gp \
  drafts/bddf_t16_shard3.gp \
  drafts/bddf_t16_shard4.gp \
  drafts/bddf_t16_shard5.gp \
  drafts/bddf_t16_shard6.gp \
  drafts/bddf_t16_shard7.gp \
  drafts/bddf_t16_shard8.gp \
  drafts/bddf_t16_shard9.gp \
  drafts/bddf_t16_shard10.gp \
  drafts/bddf_t16_shard11.gp \
  drafts/bddf_t16_shard12.gp \
  drafts/bddf_t16_shard13.gp \
  drafts/bddf_t16_shard14.gp \
  drafts/bddf_t16_shard15.gp \
  drafts/bddf_t16_shard16.gp \
  drafts/bddf_t16_shard17.gp \
  drafts/bddf_t16_shard18.gp \
  drafts/bddf_t16_shard19.gp \
  drafts/bddf_t16_shard20.gp \
  drafts/bddf_t16_shard21.gp \
  drafts/bddf_t16_shard22.gp \
  drafts/bddf_t16_shard23.gp \
  drafts/bddf_t16_shard24.gp \
  drafts/bddf_t16_shard25.gp \
  drafts/bddf_t16_shard26.gp \
  drafts/bddf_t16_shard27.gp \
  drafts/bddf_t16_shard28.gp \
  drafts/bddf_t16_shard29.gp \
  drafts/bddf_t16_shard30.gp \
  drafts/bddf_t16_shard31.gp \
  drafts/crack102_cell10_half0.log \
  drafts/crack102_cell10_half1.log \
  drafts/crack102_cell11_half0.log \
  drafts/crack102_cell11_half1.log \
  drafts/crack102_cell12_half0.log \
  drafts/crack102_cell12_half1.log \
  drafts/crack102_cell13_half0.log \
  drafts/crack102_cell13_half1.log \
  drafts/crack102_cell14_half0.log \
  drafts/crack102_cell14_half1.log \
  drafts/crack102_cell16_half0.log \
  drafts/crack102_cell16_half1.log \
  drafts/crack102_cell17_half0.log \
  drafts/crack102_cell17_half1.log \
  drafts/crack102_cell18_half1.log \
  drafts/crack102_cell19_half0.log \
  drafts/crack102_cell19_half1.log \
  drafts/crack102_cell3_half0.log \
  drafts/crack102_cell3_half1.log \
  drafts/crack102_cell4_half0.log \
  drafts/crack102_cell4_half1.log \
  drafts/crack102_cell5_half0.log \
  drafts/crack102_cell5_half1.log \
  drafts/crack102_cell6_half0.log \
  drafts/crack102_cell6_half1.log \
  drafts/crack102_cell9_half0.log \
  drafts/crack102_cell9_half1.log \
  drafts/delta_t15_envelope.log \
  drafts/delta_t16_envelope.log \
  drafts/swarm134_commit_manifest.md
# expect 224 files, ~3.15 MB + manifest
git diff --cached --stat
git commit -m "swarm121-133: t18 chunks, crack102+logs, t12 pilot/wrapper/verifier, PoitouLinkage/LogSound, BDDF t15/t16 shard inputs, sheets"
git push
```

Do NOT `git add -A`: would sweep in pycache, 24.9 MB of shard logs, and swarm116–120 sheets.

## Friction footer

- Friction: brief "shard logs >?" gave no threshold; chose >10,000 B — clean separation (included logs ≤12,572 B are delta envelopes, crack102 ≤1,840 B; smallest shard log 230,330 B and growing). Fix: briefs state the byte threshold.
- Friction: tree is live under parallel swarm134 peers — dirty count moved 595→599 and log/code sizes changed during the audit (see Changed-size note); manifest is a snapshot, main must re-verify `git diff --cached --stat` file count before commit and expect size drift, not file-set drift, unless peers add files.
- Friction: v2 omitted swarm127's own 7 sheets (only its manifest) — v3 section B closes that gap; manifests should include their own swarm's sheets.
- No commit/push, no Lean, by author per brief.

RESULT swarm134_commit_manifest_v3 head=3204691 files=223_plus_manifest bytes=3149152 A_v2=88 B_swarm127=7 C_swarm128_133=48 D_code=3 E_gp_shards=48 F_new_logs=29 shard_logs_excluded=6_24878831B_gt10000 pycache_excluded=63 old116_120_excluded=307 committed=0 pushed=0 EXIT:0
