# GS script sha diff adjudication — control retry2 `a9318c66…` vs C13 `ab0a6975…`

Date: 2026-12-20 (swarm58 6/10; read-only reconstruction, no
Lean/git/CAS run). Owed item: OBLIGATIONS.md script-identity
caveat — control retry2 ran `drafts/c13_slot_gs.gp` sha256
`a9318c664165ce706f7cfa403632811443ba2b1f292207a5dc3eefb3f147a23f`,
the C13 run pinned
`ab0a6975195347d102e17bb93519bbf17e0bd126dfd813fd99a25fddb7c0a684`
(still current on disk, 36235 B, mtime 2026-12-20T15:24:08Z);
byte-identity was not on record and whether the diff is
spec-only was owed before quoting the control as covering the
C13 script.

## Verdict

**Spec-only — in fact provenance-pin-only. The control is NOT
re-owed on account of this diff.** The diff is reconstructed
byte-exactly below (hash-verified preimage), not inferred.
Separately, the heartbeat edit prescribed in
`drafts/c13_gs_death_diagnosis.md` §4 step 2 supersedes **both**
hashes, so a control re-run is owed anyway before the C13
retry — but that debt comes from the heartbeat edit, not from
`a9318c66… → ab0a6975…`. See §3.

## 1. Reconstruction (exact, hash-verified)

Timeline from log headers/mtimes (all 2026-12-20Z):

- 15:23:59 control retry2 START, script sha `a9318c66…`;
  log mtime 15:24:02 (EXIT:0, RESULT shave=0
  `reason=u0-not-in-span`).
- 15:24:08 script mtime — the edit.
- 15:24:11 C13 START, script sha `ab0a6975…`,
  `control_log_sha256=e0aa2afc…` printed by the script.

The script header pre-registers exactly this edit (lines
11–12): "(C13 only if control RESULT shave=0; then fill
CONTROL_LOG_SHA below from that log and re-pin this script's
sha in the log header before running)". And
`e0aa2afca2dd72eedbd33cc1a8b3bebde82dd2010966840b297f38d20d9e7b17`
is verified as the sha256 of
`drafts/pari_20261220_c7_gs_control_retry2.log` itself — a
value that could not exist before retry2 finished, which is
why the two runs necessarily have different script hashes
under this pinning design.

Candidate-preimage test against the current (`ab0a6975…`)
file, reverting only the two pin literals at lines 86–87:

```
CONTROL_LOG     = "drafts/pari_20261220_c7_gs_control_retry2.log";
                  → "drafts/pari_20261220_c7_gs_control.log"
CONTROL_LOG_SHA = "e0aa2afc…7b17";
                  → ""
```

sha256 of the reverted file =
`a9318c664165ce706f7cfa403632811443ba2b1f292207a5dc3eefb3f147a23f`
— **exact match** to the retry2 header. (Controls: reverting
the sha literal alone gives `c0235b1f…`, reverting both to
empty gives `725ae3f8…`, pointing CONTROL_LOG at retry1 gives
`6e6e5a04…` — none matches, so the path literal is pinned
down too, not just the sha.) A sha256 match on a 36 KB file
is byte-identity for practical purposes: **the complete diff
is those two string literals on lines 86–87, nothing else.**
No spec data (coeffs/coordAll/gram/Vmat/decList), no stage
logic, no assert, no RESULT shape changed between the control
run and the C13 run.

## 2. Why pin-only means the control covers the C13 script

- Both constants are consumed at exactly one site, lines
  417–426, inside `if(MODE == "c13", …)`: refuse if
  `CONTROL_LOG_SHA == ""`, assert the control log's sha256
  matches the pin, assert its `RESULT … shave=0` line is
  present verbatim, print `control_log_sha256=`. In control
  mode neither constant is read at all.
- So the code path retry2 exercised (spec_control, G−1…G2,
  RESULT emission) is byte-identical in the `ab0a6975…` file,
  and the only added behaviour in C13 mode is a provenance
  gate that **passed** in the C13 log (pins printed,
  `stage provenance_pins`, G−1/G0 reached) before the
  unrelated post-G0 death. The gate cannot manufacture or
  alter a shave outcome; it can only abort.
- Therefore retry2's shave=0 may be quoted as the negative
  control for the `ab0a6975…` script, with the usual ceiling:
  pipeline validation only, no δ_class evidence, and the C13
  log itself remains undecided (no RESULT/EXIT; death
  diagnosis stands). The OBLIGATIONS caveat can be retired by
  main citing this file; no re-run is owed to discharge it.

## 3. Heartbeat edit supersedes both hashes

`drafts/c13_gs_death_diagnosis.md` §4 step 2 prescribes a
semantics-preserving observability edit (per-call flushed
`calib j=… k=…` heartbeat lines in G1a/G1b) before any C13
retry, precisely because G1a died silently. That edit changes
executable code in the shared pipeline (not just pins), so:

- Neither `a9318c66…` nor `ab0a6975…` will be the script
  either future run uses; this adjudication is about the
  historical record, not a licence to skip the retry3 control.
- Control re-run (`…c7_gs_control_retry3.log`, cap600,
  `test ! -e` guard) under the heartbeat script **is** owed
  before C13 retry1, with `CONTROL_LOG`/`CONTROL_LOG_SHA`
  re-pinned from retry3 — which will again produce a
  control-vs-C13 hash pair differing by exactly the two pin
  literals. That future diff needs no new adjudication if
  main records the same preimage check (revert pins → retry3
  header hash) in the fold-in; the method in §1 is the
  reusable check, ~3 s of control + one sha256.
- If main instead takes the diagnosis's fallback (external
  heartbeat only, zero script edits), then `ab0a6975…` stays
  current and, per §2, retry2 already covers it — no control
  re-run owed at all. The choice is main's; the diagnosis
  strongly prefers the edit.

## Friction footer

- Trouble: the pin-the-control-log design guarantees
  control and C13 script hashes always differ, yet the
  record carried that as an open "byte-identity not
  established / spec-only?" caveat (OBLIGATIONS) with no
  reconstruction attempted — a permanently regenerating
  doubt, since every future control/C13 pair will differ
  the same way (heartbeat edit + re-pin). The two-literal
  preimage check that settles it took minutes and needed
  no CAS.
- Rule: whenever a script hash changes between a control
  run and the gated run solely to pin the control log,
  fold the preimage check into the same turn as the gated
  launch/fold-in: revert the pin literals, sha256, compare
  to the control header, record "diff = pin literals only,
  hash-verified" next to both hashes. Any mismatch = diff
  is NOT pin-only; adjudicate before quoting the control.
- Expected effect: the script-identity caveat never
  re-opens for retry3/retry1; control coverage is decided
  by a reproducible byte check at fold-in time instead of
  an owed-adjudication debt discovered a swarm later.
