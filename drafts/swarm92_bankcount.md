# swarm92 6/10 — banked logs count/list by lane, unbanked genuine remaining

Snapshot 2026-12-21T17:38Z (09:38 PST), local scan only. No Lean/git/heavy/
dispatch/gh by this agent. Method: `drafts/banked_20261221_*.log` filenames
(run id = trailing 11 digits) vs every `508xxxxxxxx` id referenced in
`drafts/*.md`. Caveat: a run referenced in no draft is invisible to this
count; swarm92 peers (t12shards/latest5, in progress at snapshot) own the
newest runs' identity/status.

## Headline

**66 banked files = 56 unique runs banked** (10 duplicate files, see below).
81 run ids referenced in drafts; **25 referenced ids unbanked**, of which
only **11 are genuine/new** (4 completed-genuine + 1 unknown + 6 swarm92-new);
14 are void/vacuous/smoke/artifact-less and need no banking. This inverts
swarm83/84 (0 banked, 21 unbanked at 17:05Z): banking has largely caught up.
Note the count moved during this scan (r4c 50854840015 banked ~17:37Z), so
re-count before quoting.

## Banked by lane (files / unique runs)

| lane | files | unique | runs (ids, filename lane token) |
|---|---|---|---|
| delta (Slot V t10–t18 + t9 shards s00–s15 + deltafb + shardcal) | 37 | 27 | t10 50851706711, t11 50853874604, t12 50853882643, t14 50853889662, t15 50851564083, t16 50851319589, t17 50853698146, t18 50853704748; deltafb t9 50856883906, t12 50856895105; shardcal 50857142544; t9 shards s00–s15: 50857917212, 50857929896, 50857943804, 50857952177, 50857961142, 50857969694, 50857981457, 50857990800, 50858002195, 50858012559, 50858021899, 50858032028, 50858043141, 50858054041, 50858063156, 50858072405 |
| coleman | 11 | 11 | 50855166975, 50855187022, t10 50855146595, t11 50855175051, t11p12 50856548133, t14 50855181061, t14p12 50856555637, t5 50855153856, t5poly 50856229496, t6 50855159344, t6poly 50856235692 |
| pronic | 3 | 3 | 50854066306, pronic2 50855570104, pronic3 50856563133 |
| t9box | 3 | 3 | 50854096868, boxB 50854715969, boxB2 50855564578 |
| assembly | 2 | 2 | assemblyfail 50851678582, assemblykill 50852376977 |
| theory | 2 | 2 | b2 50855103096, c2 50855108386 |
| singles | 8 | 8 | paircheck 50848701579, t3probe 50848709075, r4b 50850919084, t15b 50850926820, sagesmoke 50854685859, r4c_t9 50854840015, t12diag 50854910017, t3selmer 50853898897 |
| **total** | **66** | **56** | |

Duplicate banking: t9 shards s06–s15 each banked twice, as both
`banked_20261221_delta_shard_t9_sNN_<id>.log` and
`banked_20261221_shard_sNN_<id>.log` (same sizes; 10 extra files). Harmless
but inflates file counts — quote 56 unique, not 66. All 56 banked ids are
referenced in drafts (no orphan banked logs).

## Unbanked genuine runs remaining (11)

Completed genuine, bank owed (4):
- **50854709033** t9 box stage A-int, success/EXHAUSTED (extracted in
  `drafts/t9_box_A_result.md`, slot.log sha256 recorded there) — bank it;
  note t9box/boxB/boxB2 siblings are banked, this one was missed.
- **50854757312** pronic_topo_dispatch failure (ok=2/9, small_bases_3_4_7),
  genuine negative superseded in part by banked pronic2/3 — bank as record.
- **50857863325** bddf t9 reduction, success but comparison-bug reduced=0
  (`drafts/delta_gha_0930.md`, sha256 recorded) — bank as bug evidence.
- **50854319273** sage EXIT:2 refuse-overwrite on landed export path —
  genuine failure record; bank or fold-as-recorded (lowest priority).

Unknown (1):
- **50853836543** gp|python, target never identified, was in_progress
  >4 min at 17:11Z; no draft since names it or its outcome. Main: identify
  from dispatch record / check status; if genuine-completed, bank; until
  then fold nothing from it.

New swarm92, presumably in flight / just landed (6) — peers own status:
- t12 shards: 50859041304, 50859131135, 50859137698, 50859145843,
  50859153137 (`drafts/swarm92_t12shards.md`, in progress).
- 50859597247 (`drafts/swarm92_latest5.md`, in progress).

## Unbanked but NOT genuine — no banking owed (14)

Smoke/void/vacuous/artifact-less, fold as void only, never as results:
50845431550 (smoke), 50845845193 (φ SIGTERM 143, no artifact),
50846493139 (t3 cancelled, no artifact), 50846501482 (paircheck 1st, void,
superseded by banked 50848701579), 50847253259 (VOID lean slot, no
artifact; φ t10 still UNCHECKED), 50850933151 (δ t16 EXIT:99 void,
superseded by banked 50851319589), 50853097135/50853104014/50853111127/
50853120304/50853150356 (R1.H1 wrong-branch missing-file vacuous),
50853164265 (sage: command not found, no artifact), 50853710976
(delta_class_t12_probe false-green, gram-diag assert, no RESULT),
50853830391 (sage `-python` rejected EXIT:2, exporter never ran).

FOLD: at 17:38Z banking is 66 files / 56 unique runs (delta 27, coleman 11,
pronic 3, t9box 3, assembly 2, theory 2, singles 8; s06–s15 double-banked);
of 25 referenced-but-unbanked ids only 11 matter — bank 50854709033,
50854757312, 50857863325 (+50854319273 as record), identify/resolve unknown
50853836543, and let swarm92 peers land t12 shards 50859041304…50859153137 +
50859597247; the other 14 are void/vacuous/smoke and owe no log.
Friction: (1) double-banking s06–s15 under two lane names makes raw file
count (66) overstate unique runs (56) by 18% — smallest rule: banked
filename lane token from a fixed lane list, and count unique trailing run
ids, never files. (2) Count moved mid-scan (r4c banked during the check)
and newest ids appear only in peer write-early stubs — a bankcount is a
timestamped snapshot, not a state; pin snapshot time (done above) and
re-count at fold time. (3) 50853836543 remains unidentifiable 27+ min after
dispatch — dispatch one-liner rule (run id + kind/target) still not in
force for it.
