# swarm83 9/10 — pronic / W1 state vs gate B

Scope ONLY this file. NO Lean/git/heavy/dispatch run by this agent.
Measured on disk 2026-12-21T17:00–17:01Z. Sources: `swarm80_pronic_edits.md`
(final tick-list), `swarm80_w1_edits.md` (E1–E5), `swarm82_queue_v3.md`
slots 5–6, `swarm82_head_audit.md`, latest pronic trigger sheets
(`now_pronic.md`/`go_pronic.md`/`next_pronic.md`).

## Verdict

- **Neither lane's edits are applied. Both are edit-ready (anchors exact,
  zero drift), neither is check-ready: gate B FAILS at writing.**
- Edits may proceed below gate (desk work, main-held); Lean checks may
  not (queue v3 slots 5–6). Order: W1 Check A lane (slot 5) before
  pronic apply+checks 1–9 (slot 6), each main-only serialized, swarm
  quiesced, one heavy slot total.
- Nothing here closes a curve/leaf or discharges `pronic_large_t`;
  BHV stays OPEN-PUBLISHED; H2 open, % unchanged, nothing uploadable.

## Gate B (Jason defaults pick 4, B+D — unchanged, not lowered)

Gate: MemAvailable ≥1024 MiB (1,048,576 kB) AND SwapFree ≥512 MiB,
fresh pair at launch minute.

| reading | MemAvailable | SwapFree | verdict |
|---|---|---|---|
| 17:00:53Z | 236,028 kB (~230 MiB) | 763,368 kB (~745 MiB) | FAIL (mem) |
| 17:01:01Z | 441,692 kB (~431 MiB) | 763,516 kB (~746 MiB) | FAIL (mem) |

SwapFree passes; MemAvailable is 2.4–4.4× under floor and oscillating
minute-to-minute (balloon). Worse than swarm80's ~539 MiB. A stale or
single passing reading does not license a launch — re-read at the
launch minute, log the pair. GHA substitution for these local Lean
lanes is not recorded/authorised in queue v3 (slots 5–6 are LOCAL).

## Pronic — NOT applied, anchors exact vs swarm80 §1

- Absent (expected pre-state): `hensel_split.lean`, `h2_pronic_bridge.lean`,
  `.gitignore`, `drafts/h2_check_pre_extension_backup.sh` — Stage A
  harness extension and Stage B rename both unapplied.
- `hensel_split_full.lean`: 2050 lines, sha256 `829eca6d…c192`;
  :12 still `-- import quad_ideal_bridge (concatenated…)` (B1 unapplied).
- `h2_check.sh`: 43 lines, sha256 `38e73f32…7009` (extension unapplied).
- Stale `import qadic_aligned` live ×3: `composite_certs.lean:5`,
  `composite_helpers.lean:8`, `h2_trackB_ruleB.lean:10` (B2–B4 unapplied);
  `import hensel_split` ×7 at carded lines; `import hensel_split_full` /
  `import qadic_aligned_jay` ×0.
- BHV repair unapplied: `Q ≠ 0` count 0 in both
  `h2_pronic_complete_bhv.lean` (271 lines, sha256 `6bb468da…38a`) and
  `h2_pronic_complete_bhv_check.lean` (5678 lines, sha256 `b5fb1384…356f`);
  structure :208, `IsCoprime R Q →` :210, `R - 4 * Q < 0 →` :211,
  call :231–232 — all at swarm80 pins. `BHVOddLehmerHyp` as quantified
  remains false (Q=0 counterexample); label OPEN-PUBLISHED stands.
- Bridge draft `drafts/pronic_general_k_bridge.lean.txt`: 555 lines,
  sha256 `5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5`
  = swarm80 pin, UNCHECKED (34 thm per swarm80, not 36).
- B5 refs unmoved: `README.md:2485`, `OBLIGATIONS.md:2293-2294`,
  `h2_free_aligned.lean:14` still `hensel_split_full.lean`.
- No `drafts/check_20261221_*pronic*` / `*hensel*` logs exist.
- Target mtimes predate today (hensel/BHV/composite 2026-12-19,
  `h2_check.sh` 2026-12-19) — consistent with zero applied diffs.
- Apply discipline unchanged: manual edits only, `git apply` forbidden
  (B1 corrupt as printed); stage order A → A-checks → B → checks 1–8 →
  C (BHV both copies) → check 9 → grep-clean → md fold; stop on first
  check failure; acceptance RESULT+EXIT:0 log per module 1–9.
  Practically: A2–A4 checks gate Patch B, so either apply edits-only
  now and hold, or wait for a gate-B window and run uninterrupted
  (swarm80 §0 preference).

## W1 — NOT applied, anchors exact vs swarm80_w1_edits

- Snippet `drafts/w1_checka_snippet.lean`: 319 lines, sha256
  `c8ae53a4e33fe57290144b1643b436a2ce72c708977b2a33430fb99b55a96048`
  = swarm79/80 pin (pre-edit). No `^-- ===== INSERT` markers;
  `bridge_full:` count 4 (E2–E5 old-strings still present, e.g.
  `bridge_full:2811-2818` ×1, `prime_factor, bridge_full` ×1).
- Target `h2_spectral_bridge_full.lean`: 3379 lines, sha256
  `72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`
  = pin; `structure BridgeInputs` still :3037; `W1 glue closure`
  count 0 — insert not landed. Glue `h2_bridge_glue.lean` sha256
  `0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b`
  = pin (311 lines).
- No `drafts/check_20261221_*assembly_w1*` log — Check A not run.
- Readiness: E1–E5 copy-ready verbatim, comment-only; byte-exact apply
  must yield 335 lines / sha256 `ea9865e0…c7663`, markers :93/:335,
  241 lines between, target shift +243 (`BridgeInputs` :3037→:3280).
  Any other sha = non-byte-exact apply, investigate before re-pinning.
  Check A then `timeout 900 lean -j1 -s65536`, main-only, gate-B pass
  + quiesced swarm; then B → C (axioms ⊆ standard three) → D, separate
  serial slots; imports only on unknown-identifier failure, one each.

## Head caveat (anchors/shas "at current head")

This agent ran no git (brief forbids), so HEAD is not independently
verified here. Quoted heads in same-hour sheets already disagree
(`now_pronic.md`: `6034bfd`; `go_pronic.md`: `81bb8c3`;
`swarm82_head_audit.md`: HEAD-at-audit `2dfc6e5`, past its audited
`29fb214`) — head moved repeatedly during swarm82/83 sheet production.
Load-bearing fact is disk state: every pronic/W1 anchor and sha above
matches the swarm80 pins exactly, so **no edit in either lane has
landed in the working tree regardless of which quoted head is current**,
and no partial apply needs unwinding. Main should name the head sha in
the fold when edits/checks actually run; do not quote any head above
as containing these edits.

## Next artefact (not another sheet)

Main, in order: (1) optionally apply W1 E1–E5 + pronic manual edits
below gate and record resulting shas; (2) at first launch-minute
gate-B pass with swarm quiesced, run W1 Check A, then pronic stages
per swarm80 tick-list, logging gate pair + RESULT/EXIT + peak RSS per
check; (3) same-turn md fold. Until a check log exists, both lanes
remain unquotable as proved.

FOLD: pronic and W1 edits both UNAPPLIED with all anchors/shas exact vs swarm80 pins (hensel rename/qadic ×3/BHV Q≠0 ×0/bridge 5c124c4c…; W1 snippet c8ae53a4… 319 lines, target 72dc569a… BridgeInputs :3037, no markers/insert, no 20261221 check logs either lane); edits GO below gate (main-held, manual only, W1 slot 5 before pronic slot 6), checks NO-GO — gate B FAIL at 17:00–17:01Z (MemAvailable 236–442k kB ≈230–431 MiB <1024, SwapFree ~745 MiB pass), re-read at launch minute; quoted heads (6034bfd/81bb8c3/2dfc6e5) unverified here (no git) and mutually stale, disk state is authoritative; next artefact must be applied diff + gate log, not another prep sheet.
Friction: pronic lane now has ≥8 prep/trigger sheets (apply/gate/exec/run/do/fold/go/now/next + this state sheet) and W1 ≥3, with zero applied diffs and zero gate logs — the apply is main-held and gate B has been shut at nearly every writing minute, so each swarm re-staffs measurement instead of execution. Rule (restated, smallest): both lanes returned unstaffed after this sheet until an applied diff + RESULT gate log (or dated STOP) lands; freed slots go to gate-ready/GHA lanes; main applies edits below gate so the next gate-B window is spent checking, not editing. Measure next swarm by artefact kind: target ≥1 check log, 0 new pronic/W1 prep sheets.
